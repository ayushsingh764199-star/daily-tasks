extends Node3D
## Turns what tools/make/valley.py and blossom.py wrote into the files the game loads: world/valley/*. Run once: godot res://tools/build_valley.tscn
var land: String = "seaice" if "seaice" in OS.get_cmdline_user_args() else "savanna" if "savanna" in OS.get_cmdline_user_args() else "atoll" if "atoll" in OS.get_cmdline_user_args() else "badland" if "badland" in OS.get_cmdline_user_args() else "jungle" if "jungle" in OS.get_cmdline_user_args() else "grove" if "grove" in OS.get_cmdline_user_args() else "exile" if "exile" in OS.get_cmdline_user_args() else "waste" if "waste" in OS.get_cmdline_user_args() else "frost" if "frost" in OS.get_cmdline_user_args() else "swamp" if "swamp" in OS.get_cmdline_user_args() else "desert" if "desert" in OS.get_cmdline_user_args() else "under" if "under" in OS.get_cmdline_user_args() else "caldera" if "caldera" in OS.get_cmdline_user_args() else "valley"
var lava: bool = land == "caldera"
var V: String = {"valley": "/home/claude/vraw/", "caldera": "/home/claude/craw/", "under": "/home/claude/uraw/", "desert": "/home/claude/draw/", "swamp": "/home/claude/braw/", "frost": "/home/claude/fraw/", "waste": "/home/claude/araw/", "exile": "/home/claude/xraw/", "grove": "/home/claude/graw/", "jungle": "/home/claude/jraw/", "badland": "/home/claude/kraw/", "atoll": "/home/claude/iraw/", "savanna": "/home/claude/praw/", "seaice": "/home/claude/yraw/"}[land]
var W: String = "res://world/%s/" % land
var B: PackedByteArray
func v3(a) -> PackedVector3Array:
	var f := B.slice(a[0], a[0] + a[1] * 4).to_float32_array(); var o := PackedVector3Array(); o.resize(f.size() / 3)
	for i in o.size(): o[i] = Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2])
	return o
func v2(a) -> PackedVector2Array:
	var f := B.slice(a[0], a[0] + a[1] * 4).to_float32_array(); var o := PackedVector2Array(); o.resize(f.size() / 2)
	for i in o.size(): o[i] = Vector2(f[i * 2], f[i * 2 + 1])
	return o
func grey(a) -> PackedColorArray:
	var f := B.slice(a[0], a[0] + a[1] * 4).to_float32_array(); var o := PackedColorArray(); o.resize(f.size())
	for i in o.size(): o[i] = Color(f[i], f[i], f[i])
	return o
func mesh(P, N, U, C, I, lods := true) -> Mesh:
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = P; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I
	var st := SurfaceTool.new(); st.create_from_arrays(A); st.index(); st.generate_tangents()
	if not lods: return st.commit()
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays()); im.generate_lods(45, 0, []); return im.get_mesh()
func mat(k: String) -> Material:
	var made := {"reed": ["thatch", "#8c8568", .55, .22], "jplast": ["plaster", "#f2e6d2", .16, .03], "lacq": ["timber", "#a8392c", .35, .05], "jroof": ["droof", "#7f97a6", .5, .4], "basalt": ["dstone", "#8c8486", .55, 0.], "astone": ["dstone", "#a09c9e", .62, 0.], "slab": ["dstone", "#7a7270", .6, 0.], "banner": ["plaster", "#5c201c", .8, 0.], "slate": ["droof", "#565c66", .6, 0.], "adobe": ["plaster", "#dcbd96", .16, 0.], "adobe2": ["plaster", "#e8d6b8", .14, 0.], "sandst": ["stone", "#e8c088", .30, 0.], "marble": ["dstone", "#d8c8b0", .35, 0.], "lime": ["stone", "#d8d0d8", .35, 0.], "lroof": ["droof", "#a4a2bc", .45, 0.]}
	var p := "res://mat/%s.tres" % k
	if made.has(k):
		var m: ShaderMaterial = load("res://mat/%s.tres" % made[k][0]).duplicate(); m.set_shader_parameter("tint", Color(made[k][1]) * {"lacq": 1.9, "jplast": 1.35}.get(k, 1.25 if k in ["basalt", "slate", "slab", "banner", "lime", "lroof", "adobe", "adobe2"] else 1.7 if k == "marble" else 1.5)); m.set_shader_parameter("grime", made[k][2]); m.set_shader_parameter("moss", made[k][3]); ResourceSaver.save(m, p); return load(p)
	if k in ["snow", "ice", "glac"]: # what winter is made of
		var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.normal_enabled = true
		if k == "snow": m.albedo_color = Color("#e6ecf4"); m.albedo_texture = load("res://tex/snow_ah.png"); m.normal_texture = load("res://tex/snow_nr.png"); m.roughness = .82; m.cull_mode = BaseMaterial3D.CULL_DISABLED
		else: m.albedo_color = Color("#86b4cc" if k == "ice" else "#6aa2c4"); m.albedo_texture = load("res://tex/snow_ah.png"); m.normal_texture = load("res://tex/rock_n.png"); m.normal_scale = .35 if k == "ice" else .8; m.roughness = .10 if k == "ice" else .22; m.emission_enabled = true; m.emission = Color("#1c4a66" if k == "ice" else "#154566"); m.emission_energy_multiplier = .35; m.metallic_specular = .8; m.cull_mode = BaseMaterial3D.CULL_DISABLED
		ResourceSaver.save(m, p); return load(p)
	if k == "cliff": # sandstone in the open
		var m := StandardMaterial3D.new(); m.albedo_color = Color("#e0a472"); m.albedo_texture = load("res://tex/rock_ah.png"); m.normal_enabled = true; m.normal_texture = load("res://tex/rock_n.png"); m.roughness = .95; m.vertex_color_use_as_albedo = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; ResourceSaver.save(m, p); return load(p)
	if k == "cave": # the bare rock, laid on by its place in the world
		var m := StandardMaterial3D.new(); m.albedo_color = Color("#ece6f0"); m.albedo_texture = load("res://tex/rock_ah.png"); m.normal_enabled = true; m.normal_texture = load("res://tex/rock_n.png"); m.emission_enabled = true; m.emission = Color("#8a86b0"); m.emission_texture = load("res://tex/rock_ah.png"); m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY; m.emission_energy_multiplier = .36; m.roughness = .92; m.vertex_color_use_as_albedo = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; ResourceSaver.save(m, p); return load(p)
	if k == "web":
		var m := StandardMaterial3D.new(); m.albedo_color = Color("#c9c6d8"); m.emission_enabled = true; m.emission = Color("#5a5478"); m.emission_energy_multiplier = .5; m.roughness = .4; ResourceSaver.save(m, p); return load(p)
	if k.begins_with("cap_"):
		var m := ShaderMaterial.new(); m.shader = load("res://mat/mushroom.gdshader"); m.set_shader_parameter("hue_a", Color({"cap_v": "#7a44d8", "cap_t": "#24a6c4", "cap_r": "#c04a9a"}[k])); m.set_shader_parameter("warm", 1. if k == "cap_v" else 0.); ResourceSaver.save(m, p); return load(p)
	if k == "stem": # pale flesh, a little light in it
		var m := StandardMaterial3D.new(); m.albedo_color = Color("#c9bcd6"); m.albedo_texture = load("res://tex/rock_ah.png"); m.normal_enabled = true; m.normal_texture = load("res://tex/rock_n.png"); m.normal_scale = .35; m.emission_enabled = true; m.emission = Color("#2c2450"); m.emission_energy_multiplier = .55; m.roughness = .8; m.vertex_color_use_as_albedo = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; ResourceSaver.save(m, p); return load(p)
	if k.begins_with("crys_"):
		var m := ShaderMaterial.new(); m.shader = load("res://mat/crystal.gdshader"); m.set_shader_parameter("hue_a", Color({"crys_v": "#8a5cf0", "crys_c": "#58b4f0", "crys_r": "#e070b0"}[k])); ResourceSaver.save(m, p); return load(p)
	if k == "magma":
		var m := ShaderMaterial.new(); m.shader = load("res://mat/lava.gdshader"); m.set_shader_parameter("falls", 1.); m.set_shader_parameter("st", load("res://tex/stain.png")); m.set_shader_parameter("n1", load("res://tex/rock_n.png")); ResourceSaver.save(m, p); return load(p)
	if k in ["dark", "silver", "moonw"]:
		var m := StandardMaterial3D.new(); m.albedo_color = Color({"dark": "#1d1917", "silver": "#b9c4cc", "moonw": "#dfe8f4"}[k]); m.roughness = {"dark": .7, "silver": .08, "moonw": 1.}[k]; m.metallic = 1. if k == "silver" else 0.
		if k == "moonw": m.emission_enabled = true; m.emission = Color("#9fb6d8"); m.emission_energy_multiplier = 1.4
		ResourceSaver.save(m, p); return load(p)
	return load("res://mat/%s.tres" % {"cloth_r": "red", "cloth_b": "cloth", "lattice": "timber"}.get(k, k))
func _ready():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(W)); var J = JSON.parse_string(FileAccess.get_file_as_string(V + "mesh.json")); B = FileAccess.get_file_as_bytes(V + "mesh.bin")
	var root := Node3D.new(); root.name = land.capitalize(); var mats := {}
	for o in J.meshes:
		if not mats.has(o.mat): mats[o.mat] = mat(o.mat)
		var mi := MeshInstance3D.new(); mi.name = o.mat; mi.mesh = mesh(v3(o.P), v3(o.N), v2(o.U), grey(o.A), B.slice(o.I[0], o.I[0] + o.I[1] * 4).to_int32_array()); mi.material_override = mats[o.mat]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if o.mat in ["lit", "flame", "moonw", "gold", "iron", "silver", "lattice", "magma", "web", "vine", "fall", "cave", "crys_v", "crys_c", "crys_r"] else GeometryInstance3D.SHADOW_CASTING_SETTING_ON; root.add_child(mi, true); mi.owner = root
		if o.mat in ["gold", "iron", "flame", "cloth_r", "cloth_b"]: mi.visibility_range_end = 110.
		if o.mat in ["web", "vine"]: mi.visibility_range_end = 90.
		if o.mat == "lattice": mi.visibility_range_end = 55.
	var ps := PackedScene.new(); ps.pack(root); print("valley ", ResourceSaver.save(ps, W + land + ".scn", ResourceSaver.FLAG_COMPRESS))
	for q in [["heights", 768, Image.FORMAT_RF], ["layers", 768, Image.FORMAT_RGBA8], ["tint", 768, Image.FORMAT_RGBA8], ["tops", 3072, Image.FORMAT_R8]]: ResourceSaver.save(Image.create_from_data(q[1], q[1], false, q[2], FileAccess.get_file_as_bytes(V + q[0] + ".bin")), W + q[0] + ".res", ResourceSaver.FLAG_COMPRESS)
	var pl := FileAccess.get_file_as_bytes(V + "plants.bin"); var wd := 4096; pl.resize(ceili(pl.size() / float(wd)) * wd); ResourceSaver.save(Image.create_from_data(wd, pl.size() / wd, false, Image.FORMAT_R8, pl), W + "plants.res", ResourceSaver.FLAG_COMPRESS)
	if land in ["exile", "seaice"]: get_tree().quit(); return # it borrows the trees of the wasteland
	B = FileAccess.get_file_as_bytes(V + "trees.bin"); var lm: ShaderMaterial = load("res://mat/leaf.tres").duplicate(); var ln: String = {"valley": "blossom", "caldera": "cinder", "under": "crystal", "desert": "palm", "swamp": "cypress", "frost": "snowfir", "waste": "gnarl", "grove": "shroom", "jungle": "jungle", "badland": "juniper", "atoll": "coconut", "savanna": "acacia"}[land]
	if land == "under": lm = ShaderMaterial.new(); lm.shader = load("res://mat/crystal.gdshader"); lm.set_shader_parameter("mixed", 1.); lm.set_shader_parameter("hue_a", Color("#8a5cf0")); lm.set_shader_parameter("hue_b", Color("#58b4f0"))
	elif land == "grove": lm = ShaderMaterial.new(); lm.shader = load("res://mat/mushroom.gdshader"); lm.set_shader_parameter("mixed", 1.); lm.set_shader_parameter("hue_a", Color("#7a44d8")); lm.set_shader_parameter("hue_b", Color("#24a6c4"))
	else: lm.set_shader_parameter("tex", load("res://tex/%s.png" % ln))
	ResourceSaver.save(lm, "res://mat/%s.tres" % ln); lm = load("res://mat/%s.tres" % ln); var tn: String = {"valley": "tree_b%d", "caldera": "tree_c%d", "under": "tree_u%d", "desert": "tree_s%d", "swamp": "tree_w%d", "frost": "tree_f%d", "waste": "tree_a%d", "grove": "tree_g%d", "jungle": "tree_j%d", "badland": "tree_k%d", "atoll": "tree_i%d", "savanna": "tree_p%d"}[land]; var i := 0
	for t in JSON.parse_string(FileAccess.get_file_as_string(V + "trees.json")):
		var a: ArrayMesh = mesh(v3(t.P), v3(t.N), v2(t.U), grey(t.A), B.slice(t.I[0], t.I[0] + t.I[1] * 4).to_int32_array()); a.surface_set_material(0, mat("stem") if land == "grove" else load("res://mat/cave.tres" if land == "under" else "res://mat/treebark.tres")); ResourceSaver.save(a, W + tn % i + "_trunk.res", ResourceSaver.FLAG_COMPRESS)
		var f := B.slice(t.LC[0], t.LC[0] + t.LC[1] * 4).to_float32_array(); var c := PackedColorArray(); for k in f.size() / 4: c.append(Color(f[k * 4], f[k * 4 + 1], f[k * 4 + 2], f[k * 4 + 3]))
		a = mesh(v3(t.LP), v3(t.LN), v2(t.LU), c, B.slice(t.LI[0], t.LI[0] + t.LI[1] * 4).to_int32_array(), false); a.surface_set_material(0, lm); ResourceSaver.save(a, W + tn % i + "_leaves.res", ResourceSaver.FLAG_COMPRESS); i += 1
	get_tree().quit()
