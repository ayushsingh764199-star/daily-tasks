extends SceneTree
## Turns the Terrain3D land into three pictures (height, ground layers, tint and water depth), the plant list and the map, which game/land.gd draws from.
const N := 768
func _initialize():
	var hh := PackedFloat32Array(); hh.resize(N * N); var ww := PackedByteArray(); ww.resize(N * N * 4); var tt := PackedByteArray(); tt.resize(N * N * 4); var got := 0
	for f in DirAccess.get_files_at("res://world/land"):
		if not f.ends_with(".res"): continue
		var r = load("res://world/land/" + f); var at := Vector2i(r.location) * 256; var hd: PackedFloat32Array = r.height_map.get_data().to_float32_array(); var cd: PackedInt32Array = r.control_map.get_data().to_int32_array(); var ci: Image = r.color_map; ci.convert(Image.FORMAT_RGBA8); if ci.has_mipmaps(): ci.clear_mipmaps()
		var td := ci.get_data()
		for y in 256:
			for x in 256:
				var i := at.x + x + 384; var j := at.y + y + 512
				if i < 0 or j < 0 or i >= N or j >= N: continue
				var k := j * N + i; var q := y * 256 + x; var h := hd[q]; hh[k] = h; got += 1
				var c := cd[q]; var bl := Terrain3DUtil.get_blend(c); var a := Terrain3DUtil.get_base(c); var o := Terrain3DUtil.get_overlay(c)
				if a > 0: ww[k * 4 + a - 1] += 255 - bl
				if o > 0: ww[k * 4 + o - 1] += bl
				for e in 3: tt[k * 4 + e] = td[q * 4 + e]
				tt[k * 4 + 3] = int(clampf((-.55 - h) / 1.6, 0, 1) * 255)
	print("points ", got)
	ResourceSaver.save(Image.create_from_data(N, N, false, Image.FORMAT_RF, hh.to_byte_array()), "res://world/heights.res", ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, ww), "res://world/layers.res", ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, tt), "res://world/tint.res", ResourceSaver.FLAG_COMPRESS)
	for far in 2:
		var m := ShaderMaterial.new(); m.shader = load("res://mat/land.gdshader"); var i := 0
		for t in ["grass", "forest", "rock", "cobble", "dirt"]: m.set_shader_parameter("a%d" % i, load("res://tex/%s_ah.png" % t)); m.set_shader_parameter("n%d" % i, load("res://tex/%s_nr.png" % t)); i += 1
		m.set_shader_parameter("stain", load("res://tex/stain.png")); m.set_shader_parameter("far_land", float(far)); ResourceSaver.save(m, "res://mat/%s.tres" % ["land", "land_far"][far])
	var gm := ShaderMaterial.new(); gm.shader = load("res://mat/grass.gdshader"); gm.set_shader_parameter("sheet", load("res://tex/plants.png")); ResourceSaver.save(gm, "res://mat/grass.tres"); gm = load("res://mat/grass.tres")
	for l in 3: var tm := cards(l); tm.surface_set_material(0, gm); ResourceSaver.save(tm, "res://world/tuft%d.res" % l)
	var pl := Image.new(); var b := FileAccess.get_file_as_bytes("/home/claude/er_raw/plants.bin"); var w := 2048; b.resize(int(ceil(b.size() / 4. / w)) * w * 4); pl = Image.create_from_data(w, b.size() / 4 / w, false, Image.FORMAT_RGBA8, b); ResourceSaver.save(pl, "res://world/plants.res", ResourceSaver.FLAG_COMPRESS)
	quit()
## A tuft: crossed picture cards, plus real blades in the closest version.
func cards(l: int) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var r := RandomNumberGenerator.new(); r.seed = 3
	var put := func(p: Vector3, uv: Vector2, n: Vector3, fine: float): st.set_normal(n); st.set_uv(uv); st.set_uv2(Vector2(fine, 0)); st.set_color(Color.WHITE); st.add_vertex(p)
	var cn: int = [3, 2, 2][l]; var hw: float = [.58, .70, 1.0][l]
	for i in cn:
		var a := i * PI / cn + .3; var x := Vector3(cos(a), 0, sin(a)) * hw; var f := Vector3(-sin(a), 0, cos(a)); var y: float = [1., 1., 1.12][l]; var o := f * (.10 if l == 0 else 0.) * (i - 1)
		for t in [[-1, 0], [1, 0], [-1, 1], [1, 0], [1, 1], [-1, 1]]: put.call(o + x * t[0] + Vector3(0, y * t[1], 0) + f * .10 * t[1], Vector2(t[0] * .5 + .5, 1. - t[1]), (Vector3.UP + f * .4).normalized(), 0.)
	if l == 0:
		for i in 7:
			var a := r.randf() * TAU; var d := sqrt(r.randf()) * .52; var c := Vector3(cos(a) * d, 0, sin(a) * d); var y := r.randf() * TAU; var x := Vector3(cos(y), 0, sin(y)); var f := Vector3(-x.z, 0, x.x) * r.randf_range(.08, .34); var h := r.randf_range(.30, .72); var w := r.randf_range(.010, .017)
			for t in [[c - x * w, 0.], [c + x * w, 0.], [c + f * .35 + Vector3(0, h * .55, 0) - x * w * .7, .55], [c + x * w, 0.], [c + f * .35 + Vector3(0, h * .55, 0) + x * w * .7, .55], [c + f * .35 + Vector3(0, h * .55, 0) - x * w * .7, .55], [c + f * .35 + Vector3(0, h * .55, 0) - x * w * .7, .55], [c + f * .35 + Vector3(0, h * .55, 0) + x * w * .7, .55], [c + f + Vector3(0, h, 0), 1.]]: put.call(t[0], Vector2(.5, 1. - t[1]), (Vector3.UP + f).normalized(), 1.)
	st.index(); return st.commit()
