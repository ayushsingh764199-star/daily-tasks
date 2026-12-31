extends SceneTree
## Stores the shapes of figures and lands in half the space: positions in 16 bits, directions folded into two numbers. Nobody can see the difference (1/30 of a millimetre on a person).
## godot --headless --path . -s tools/build_small.gd -- <out folder or "here"> file.scn [file.scn …]
const C := Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
var done := {}
func small(m: ArrayMesh) -> ArrayMesh:
	if done.has(m): return done[m]
	var n := m.get_surface_count(); var yes := false
	for i in n: if m.surface_get_format(i) & C == 0 and m.surface_get_format(i) & Mesh.ARRAY_FORMAT_NORMAL: yes = true
	if not yes or m.get_blend_shape_count(): done[m] = null; return null
	var a := ImporterMesh.from_mesh(m); var b := ImporterMesh.new()
	for i in n:
		var l := {}; for k in a.get_surface_lod_count(i): l[a.get_surface_lod_size(i, k)] = a.get_surface_lod_indices(i, k)
		var A := a.get_surface_arrays(i); var f: int = m.surface_get_format(i); var keep := f & ((Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
		b.add_surface(m.surface_get_primitive_type(i), A, [], l, m.surface_get_material(i), m.surface_get_name(i), keep | C)
	var o := b.get_mesh(); o.resource_name = m.resource_name; o.custom_aabb = m.custom_aabb; done[m] = o; return o
func _initialize():
	var a := OS.get_cmdline_user_args(); var was := 0; var now := 0
	for p in a.slice(1):
		done = {}; var r = load("res://" + p); var o: Resource
		if r is PackedScene:
			var s: Node = r.instantiate(PackedScene.GEN_EDIT_STATE_DISABLED); var l := [s]; var n := 0
			while l.size():
				var q = l.pop_back(); l.append_array(q.get_children())
				if q is MeshInstance3D and q.mesh is ArrayMesh:
					var mats := []; for i in q.get_surface_override_material_count(): mats.append(q.get_surface_override_material(i))
					var m := small(q.mesh)
					if m: q.mesh = m; n += 1; for i in mats.size(): q.set_surface_override_material(i, mats[i])
			if n == 0: s.free(); continue
			o = PackedScene.new(); o.pack(s); s.free()
		elif r is ArrayMesh: o = small(r)
		if o == null: continue
		var to: String = "res://" + p if a[0] == "here" else a[0] + "/" + p.replace("/", "_"); var b0 := FileAccess.get_file_as_bytes("res://" + p).size(); var e := ResourceSaver.save(o, to, ResourceSaver.FLAG_COMPRESS); var b1 := FileAccess.get_file_as_bytes(to).size(); was += b0; now += b1; print("%s %d -> %d k%s" % [p, b0 / 1024, b1 / 1024, "" if e == OK else " ERROR"])
	print("ALL %d -> %d MB" % [was >> 20, now >> 20]); quit()
