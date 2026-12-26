extends SceneTree
# Turns the Terrain3D land into plain meshes, so the phone never has to run the add-on. godot --headless -s tools/bake_land.gd
const N := 512; const O := Vector2(-256, -384)
var hh := PackedFloat32Array(); var ww: Array[Color] = []; var tt: Array[Color] = []
func h(i: int, j: int) -> float: return hh[clampi(j, 0, N - 1) * N + clampi(i, 0, N - 1)]
func _initialize():
	hh.resize(N * N); ww.resize(N * N); tt.resize(N * N); var root := Node3D.new(); root.name = "Land"; var cells := {}
	for f in DirAccess.get_files_at("res://world/land"):
		if not f.ends_with(".res"): continue
		var r = load("res://world/land/" + f); var at := Vector2i(r.location) * 256
		for y in 256:
			for x in 256:
				var i := at.x + x + 256; var j := at.y + y + 384
				if i < 0 or j < 0 or i >= N or j >= N: continue
				var k := j * N + i; hh[k] = r.height_map.get_pixel(x, y).r
				var c: int = Terrain3DUtil.as_uint(r.control_map.get_pixel(x, y).r); var v := [0., 0., 0., 0., 0.]; var bl := Terrain3DUtil.get_blend(c) / 255.; v[Terrain3DUtil.get_base(c)] += 1. - bl; v[Terrain3DUtil.get_overlay(c)] += bl
				ww[k] = Color(v[1], v[2], v[3], v[4]); tt[k] = r.color_map.get_pixel(x, y)
		if r.instances.has(0):
			for cell in r.instances[0]:
				var t = r.instances[0][cell]
				for q in t[0].size():
					var xf: Transform3D = t[0][q]; xf.origin += Vector3(at.x, 0, at.y); var key := Vector2i((Vector2(xf.origin.x, xf.origin.z) / 16.).floor()); if not cells.has(key): cells[key] = [[], []]
					cells[key][0].append(xf); cells[key][1].append(t[1][q])
	var img := Image.create_from_data(N, N, false, Image.FORMAT_RF, hh.to_byte_array()); ResourceSaver.save(img, "res://world/heights.res", ResourceSaver.FLAG_COMPRESS)
	var m := ShaderMaterial.new(); m.shader = load("res://mat/land.gdshader"); var i := 0
	for t in ["grass", "forest", "rock", "cobble", "dirt"]: m.set_shader_parameter("a%d" % i, load("res://tex/%s_ah.png" % t)); m.set_shader_parameter("n%d" % i, load("res://tex/%s_nr.png" % t)); i += 1
	ResourceSaver.save(m, "res://mat/land.tres"); m = load("res://mat/land.tres")
	var ground := Node3D.new(); ground.name = "Ground"; root.add_child(ground); ground.owner = root; var tris := 0
	for ty in N / 32:
		for tx in N / 32:
			for l in 3:
				var mi := MeshInstance3D.new(); mi.name = "g%d_%d_%d" % [tx, ty, l]; mi.mesh = tile(tx * 32, ty * 32, 1 << (l if l < 2 else 3)); mi.material_override = m; mi.position = Vector3(O.x + tx * 32, 0, O.y + ty * 32); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_begin = [0., 62., 150.][l]; mi.visibility_range_end = [62., 150., 0.][l]; ground.add_child(mi); mi.owner = root
	var body := StaticBody3D.new(); body.name = "Solid"; body.collision_layer = 1; body.collision_mask = 0; var cs := CollisionShape3D.new(); var hs := HeightMapShape3D.new(); hs.map_width = N; hs.map_depth = N; hs.map_data = hh; cs.shape = hs; body.position = Vector3(O.x + 255.5, 0, O.y + 255.5); root.add_child(body); body.owner = root; body.add_child(cs); cs.owner = root
	var grass := Node3D.new(); grass.name = "Grass"; root.add_child(grass); grass.owner = root; var cl = load("res://world/clump.scn").instantiate(); var total := 0
	for key in cells:
		var c := Vector3(key.x * 16 + 8, 0, key.y * 16 + 8); var a: Array = cells[key][0]; total += a.size(); c.y = a[0].origin.y
		var mm0: MultiMesh
		for l in 3:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = cl.get_child(l).mesh; mm.instance_count = a.size()
			for q in a.size(): var xf: Transform3D = a[q]; xf.origin -= c; mm.set_instance_transform(q, xf); mm.set_instance_color(q, cells[key][1][q])
			var mi := MultiMeshInstance3D.new(); mi.name = "c%d_%d_%d" % [key.x, key.y, l]; mi.multimesh = mm; mi.position = c; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_meta("l", l); grass.add_child(mi); mi.owner = root
	var ps := PackedScene.new(); ps.pack(root); print("saved ", ResourceSaver.save(ps, "res://world/land.scn", ResourceSaver.FLAG_COMPRESS), " grass ", total, " cells ", cells.size()); quit()
func tile(ax: int, ay: int, s: int) -> ArrayMesh:
	var n := 32 / s + 1; var V := PackedVector3Array(); var NN := PackedVector3Array(); var C := PackedColorArray(); var W := PackedByteArray(); var I := PackedInt32Array()
	var put := func(x: int, y: int, dn: float):
		var i := ax + x * s; var j := ay + y * s; var k := clampi(j, 0, N - 1) * N + clampi(i, 0, N - 1); V.append(Vector3(x * s, h(i, j) - dn, y * s)); NN.append(Vector3(h(i - 1, j) - h(i + 1, j), 2, h(i, j - 1) - h(i, j + 1)).normalized()); C.append(tt[k]); var c := ww[k]; W.append_array([int(c.r * 255), int(c.g * 255), int(c.b * 255), int(c.a * 255)])
	for y in n:
		for x in n: put.call(x, y, 0.)
	for y in n - 1:
		for x in n - 1: var a := y * n + x; I.append_array([a, a + 1, a + n, a + 1, a + n + 1, a + n])
	for e in 4: # short walls under the edges hide the seams between detail levels
		for q in n:
			var x: int = [q, n - 1, n - 1 - q, 0][e]; var y: int = [0, q, n - 1, n - 1 - q][e]; put.call(x, y, 0.); put.call(x, y, 1.2)
			if q: var b := V.size() - 4; I.append_array([b, b + 1, b + 2, b + 1, b + 3, b + 2])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = NN; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_CUSTOM1] = wide(W); A[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT); return m

## The byte format reads as nothing in the simple graphics mode on phones, so store floats in the second slot.
func wide(b: PackedByteArray) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(b.size())
	for i in b.size(): o[i] = b[i] / 255.
	return o
