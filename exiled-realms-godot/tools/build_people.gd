extends SceneTree
## Turns the people from er_src/out (.json, .bin, .png) into Godot scenes. -- name [name…]; "name:9000" also keeps at most about 9000 triangles.
const SRC := "/home/claude/er_src/out/"
const FMT := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
func _init():
	for a in OS.get_cmdline_user_args(): var p := a.split(":"); build(p[0], int(p[1]) if p.size() > 1 else 0)
	quit()
func build(name: String, limit: int):
	var J = JSON.parse_string(FileAccess.get_file_as_string(SRC + name + ".json")); var f := FileAccess.get_file_as_bytes(SRC + name + ".bin"); var sk := Skeleton3D.new(); sk.name = "Skeleton3D"; var names := []; var pos := {}
	for r in J.bones: names.append(r[0]); pos[r[0]] = Vector3(r[2][0], r[2][1], r[2][2]); sk.add_bone(r[0])
	for r in J.bones: if r[1] != null: sk.set_bone_parent(names.find(r[0]), names.find(r[1]))
	for r in J.bones: sk.set_bone_rest(names.find(r[0]), Transform3D(Basis(), pos[r[0]] - (pos[r[1]] if r[1] != null else Vector3.ZERO)))
	sk.reset_bone_poses(); var im := ImporterMesh.new(); var total := 0; var tt := 0
	for s in J.surf: tt += int(s.t)
	for s in J.surf:
		var g := func(k: String) -> PackedByteArray: return f.slice(int(s[k][0]), int(s[k][0]) + int(s[k][1]))
		var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = g.call("P").to_vector3_array(); A[Mesh.ARRAY_NORMAL] = g.call("N").to_vector3_array(); A[Mesh.ARRAY_COLOR] = g.call("C").to_color_array(); A[Mesh.ARRAY_CUSTOM0] = wide(g.call("K")); A[Mesh.ARRAY_CUSTOM1] = g.call("R").to_float32_array(); A[Mesh.ARRAY_TEX_UV] = g.call("UV").to_vector2_array(); A[Mesh.ARRAY_BONES] = g.call("BI").to_int32_array(); A[Mesh.ARRAY_WEIGHTS] = g.call("BW").to_float32_array(); A[Mesh.ARRAY_INDEX] = g.call("I").to_int32_array()
		if limit and not s.skin and s.t > limit: A = thin(A, limit)
		total += A[Mesh.ARRAY_INDEX].size() / 3
		# eyes and brows are never simplified: a missing point there ruins a face
		var all: PackedInt32Array = A[Mesh.ARRAY_INDEX]; var fine := PackedInt32Array(); var rest := all
		if not s.keep.is_empty():
			rest = PackedInt32Array(); var at := 0
			for i in range(0, s.keep.size(), 2): rest.append_array(all.slice(at, int(s.keep[i]) * 3)); fine.append_array(all.slice(int(s.keep[i]) * 3, int(s.keep[i + 1]) * 3)); at = int(s.keep[i + 1]) * 3
			rest.append_array(all.slice(at))
		var B := A.duplicate(); B[Mesh.ARRAY_INDEX] = rest; var tmp := ImporterMesh.new(); tmp.add_surface(Mesh.PRIMITIVE_TRIANGLES, B, [], {}, null, "x", FMT); tmp.generate_lods(60, 0, []); var lods := {}
		for i in tmp.get_surface_lod_count(0): var q := tmp.get_surface_lod_indices(0, i); q.append_array(fine); lods[tmp.get_surface_lod_size(0, i)] = q
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, A, [], lods, null, "skin" if s.skin else "body", FMT)
	var m := im.get_mesh(); var root: Node3D = Node3D.new(); root.name = name.capitalize(); root.add_child(sk); sk.owner = root; var mi := MeshInstance3D.new(); mi.name = "Mesh"; mi.mesh = m; sk.add_child(mi); mi.owner = root; mi.skeleton = NodePath(".."); mi.skin = sk.create_skin_from_rest_transforms(); var h: float = J.top; mi.custom_aabb = AABB(Vector3(-h, -.5, -h), Vector3(h * 2, h * 1.6, h * 2))
	for i in J.surf.size():
		if J.surf[i].skin: var sm := ShaderMaterial.new(); sm.shader = load("res://char/skin.gdshader"); sm.set_shader_parameter("face", load("res://char/%s.png" % name)); mi.set_surface_override_material(i, sm)
		else: mi.set_surface_override_material(i, load("res://char/character.tres"))
	if J.bones.size() == 1: # a weapon: no bones needed
		var w := MeshInstance3D.new(); w.name = name.capitalize(); w.mesh = m; w.set_surface_override_material(0, load("res://char/character.tres")); root = w
	var ps := PackedScene.new(); ps.pack(root); var e := ResourceSaver.save(ps, "res://char/%s.scn" % name, ResourceSaver.FLAG_COMPRESS); print(name, " ", total, " tris, height ", snappedf(h, .01), " err ", e)
## Keep one simpler version of a surface and drop the points it no longer uses.
func thin(A: Array, want: int) -> Array:
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, null, "x", FMT); im.generate_lods(60, 0, []); var best: PackedInt32Array = A[Mesh.ARRAY_INDEX]
	for i in im.get_surface_lod_count(0): var q := im.get_surface_lod_indices(0, i); if best.size() / 3 > want * 1.3: best = q
	var mp := {}; var keep := PackedInt32Array(); var ix := PackedInt32Array()
	for v in best: if not mp.has(v): mp[v] = keep.size(); keep.append(v)
	for v in best: ix.append(mp[v])
	var o := A.duplicate(); var n: int = A[Mesh.ARRAY_VERTEX].size()
	for k in Mesh.ARRAY_INDEX:
		if A[k] == null: continue
		var w: int = A[k].size() / n; var src = A[k]; var dst = src.duplicate(); dst.resize(keep.size() * w)
		for i in keep.size(): for j in w: dst[i * w + j] = src[keep[i] * w + j]
		o[k] = dst
	o[Mesh.ARRAY_INDEX] = ix; return o
## The byte format reads as nothing in the simple graphics mode on phones, so store floats.
func wide(b: PackedByteArray) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(b.size())
	for i in b.size(): o[i] = b[i] / 255.
	return o
