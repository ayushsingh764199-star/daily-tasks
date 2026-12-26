extends SceneTree
## Turns the sculpted characters (.bin + rigs.json) into Godot scenes with a skeleton, feet and level-of-detail.
const SRC := "/home/claude/game/play/m/"
func _init():
	var rigs = JSON.parse_string(FileAccess.get_file_as_string(SRC + "rigs.json"))
	for n in rigs: build(n, rigs[n])
	quit()
func ss(a, b, x): var t = clampf((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
func build(name: String, rig: Array):
	var f := FileAccess.open(SRC + name + ".bin", FileAccess.READ); f.get_32()
	var n := f.get_32(); var ni := f.get_32(); var big := f.get_32(); var lo := Vector3(f.get_float(), f.get_float(), f.get_float()); var sz := f.get_float()
	var q := f.get_buffer(n * 8); var nn := f.get_buffer(n * 4); var cc := f.get_buffer(n * 4); var pp := f.get_buffer(n * 4); var bi := f.get_buffer(n * 4); var bw := f.get_buffer(n * 4); var ib := f.get_buffer(ni * (4 if big else 2))
	var human := rig.size() == 16 and name != "deer"; var names := []; var pos := {}
	var sk := Skeleton3D.new(); sk.name = "Skeleton3D"
	for r in rig: names.append(r[0]); pos[r[0]] = Vector3(r[2][0], r[2][1], r[2][2]); sk.add_bone(r[0])
	for r in rig: if r[1] != null: sk.set_bone_parent(names.find(r[0]), names.find(r[1]))
	for r in rig: sk.set_bone_rest(names.find(r[0]), Transform3D(Basis(), pos[r[0]] - (pos[r[1]] if r[1] != null else Vector3.ZERO)))
	if human:
		for s in ["L", "R"]: names.append("ft" + s); sk.add_bone("ft" + s); sk.set_bone_parent(names.size() - 1, names.find("sh" + s)); var a := Vector3(pos["sh" + s].x * 1.06, .085, -.005); sk.set_bone_rest(names.size() - 1, Transform3D(Basis(), a - pos["sh" + s]))
	sk.reset_bone_poses()
	var P := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var K := PackedByteArray(); var B := PackedFloat32Array(); var BI := PackedInt32Array(); var BW := PackedFloat32Array(); var I := PackedInt32Array()
	P.resize(n); N.resize(n); C.resize(n); K = pp.duplicate(); B.resize(n * 3); BI.resize(n * 4); BW.resize(n * 4); I.resize(ni)
	for i in n:
		var p := Vector3(lo.x + q.decode_u16(i * 8) / 65535. * sz, lo.y + q.decode_u16(i * 8 + 2) / 65535. * sz, lo.z + q.decode_u16(i * 8 + 4) / 65535. * sz); P[i] = p; N[i] = Vector3(nn.decode_s8(i * 4), nn.decode_s8(i * 4 + 1), nn.decode_s8(i * 4 + 2)).normalized(); C[i] = Color8(cc[i * 4], cc[i * 4 + 1], cc[i * 4 + 2], cc[i * 4 + 3]); B[i * 3] = p.x; B[i * 3 + 1] = p.y; B[i * 3 + 2] = p.z
		var t := 0.; for k in 4: BI[i * 4 + k] = bi[i * 4 + k]; BW[i * 4 + k] = bw[i * 4 + k] / 255.; t += BW[i * 4 + k]
		if t > 0: for k in 4: BW[i * 4 + k] /= t
		if human and p.y < .16:
			var u: float = 1. - ss(.06, .14, p.y)
			for k in 4:
				var nm = names[BI[i * 4 + k]]
				if (nm == "shL" or nm == "shR") and BW[i * 4 + k] > 0:
					var w := BW[i * 4 + k]; var e := -1
					for m in 4: if BW[i * 4 + m] < .004 and m != k: e = m; break
					if e < 0: e = (k + 1) % 4
					BW[i * 4 + k] = w * (1. - u); BI[i * 4 + e] = names.find("ftL" if nm == "shL" else "ftR"); BW[i * 4 + e] = w * u; break
	for i in range(0, ni, 3): # three.js winds the other way round
		for k in 3: var o: int = i + [0, 2, 1][k]; I[i + k] = ib.decode_u32(o * 4) if big else ib.decode_u16(o * 2)
	if name == "kael": # the approved board: black-steel helm and crown, bronze oath mark, charcoal cloak, oxblood tabard
		for i in n:
			var c := C[i]; var p := P[i]; var red := c.r > c.g * 1.22 and c.r > c.b * 1.1 and K[i * 4 + 1] < 90; var gold := c.r > c.b * 1.35 and K[i * 4 + 1] >= 90 and K[i * 4 + 2] < 60; var o := c
			if gold: o = Color("#3a3b40") if p.y > 1.62 else Color("#7a6644")
			elif red and K[i * 4 + 2] < 60:
				var l := clampf(c.get_luminance() * 5., .6, 1.35)
				if p.z < -.02 or p.y > 1.3: o = Color("#2c2a2d").lerp(Color("#3d2226"), ss(.75, .15, p.y) * .7)
				elif absf(p.x) < .15: o = Color("#4a1d21")
				elif c.g < c.r * .62: o = Color("#33272a")
				else: o = Color("#3b2c22")
				o = Color(o.r * l, o.g * l, o.b * l)
			elif K[i * 4 + 1] >= 90 and c.get_luminance() < .2 and K[i * 4 + 2] < 60: o = c.lerp(Color("#55565c"), .6)
			o.a = c.a; C[i] = o
	if name == "morthael": # weathered bone and tarnished bells
		for i in n:
			var c := C[i]; var o := c
			if K[i * 4 + 2] < 60:
				if K[i * 4 + 1] >= 90 and c.r > c.b * 1.3: o = Color(c.r * .55, c.g * .52, c.b * .6)
				elif c.get_luminance() > .5: o = Color("#6f685c").lerp(Color("#413c36"), ss(3.3, 2.0, P[i].y))
			o.a = c.a; C[i] = o
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = P; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_CUSTOM0] = K; A[Mesh.ARRAY_CUSTOM1] = B; A[Mesh.ARRAY_BONES] = BI; A[Mesh.ARRAY_WEIGHTS] = BW; A[Mesh.ARRAY_INDEX] = I
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, null, "body", (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	im.generate_lods(60, 0, []); var m := im.get_mesh()
	var root := Node3D.new(); root.name = name.capitalize(); root.add_child(sk); sk.owner = root; var mi := MeshInstance3D.new(); mi.name = "Mesh"; mi.mesh = m; sk.add_child(mi); mi.owner = root; mi.skeleton = NodePath(".."); mi.skin = sk.create_skin_from_rest_transforms(); mi.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 7, 6)) if name == "morthael" else AABB(Vector3(-2, -1, -2), Vector3(4, 4, 4))
	mi.set_surface_override_material(0, load("res://char/character.tres"))
	var ps := PackedScene.new(); ps.pack(root); var e := ResourceSaver.save(ps, "res://char/%s.scn" % name, ResourceSaver.FLAG_COMPRESS); print(name, " ", n, " verts ", ni / 3, " tris, lods ", im.get_surface_lod_count(0), " err ", e)
func sk_rest(sk): var a := []; for i in sk.get_bone_count(): a.append(sk.get_bone_global_rest(i)); return a
