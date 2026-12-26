extends Node3D
## Builds the village, forest, land and collisions from the exported data. Run once: godot res://tools/build_world.tscn
var J; var B: PackedByteArray; var root: Node3D
const TEX := {"stone": .55, "dstone": .45, "wood": .75, "timber": .95, "roof": .62, "droof": .50, "moss": .52, "thatch": .62, "plaster": .36, "ochre": .34, "dwall": .62}
const SAME := {"door": ["wood", "#c98a5e"], "door2": ["dwall", "#d8c2a8"], "shutg": ["dwall", "#6f9a72"], "shutr": ["dwall", "#c0604f"], "shutb": ["dwall", "#7f9cb8"], "log": ["bark", "#c9b49c"], "hay": ["thatch", "#ffe0a0"], "earth": ["bark", "#7a6048"], "ridge": ["ochre", "#c4683c"]}
func v3(a) -> PackedVector3Array:
	var f := B.slice(a[0], a[0] + a[1] * 4).to_float32_array(); var o := PackedVector3Array(); o.resize(f.size() / 3)
	for i in o.size(): o[i] = Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2])
	return o
func f1(a) -> PackedFloat32Array: return B.slice(a[0], a[0] + a[1] * 4).to_float32_array()
func own(n: Node): n.owner = root; return n
func tex(n): return load("res://tex/%s.png" % n)
func mat(k: String) -> Material:
	var p := "res://mat/%s.tres" % k; if ResourceLoader.exists(p) and k in ["leaf", "fir", "grass"]: return load(p)
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; var tint_ := Color.WHITE
	if SAME.has(k): tint_ = Color(SAME[k][1])
	if TEX.has(k) or SAME.has(k) or k == "bark" or k == "root" or k == "rock":
		var t: String = {"root": "bark", "rock": "rock"}.get(k, SAME[k][0] if SAME.has(k) else k); m.albedo_color = tint_; m.albedo_texture = tex("rock_a" if t == "rock" else t + "_a"); m.normal_enabled = true; m.normal_texture = tex("rock_n" if t == "rock" else t + "_n"); m.normal_scale = 1.1
		if t != "rock": m.orm_texture = null; m.roughness_texture = tex(t + "_orm"); m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN; m.ao_enabled = true; m.ao_texture = tex(t + "_orm"); m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED; m.ao_light_affect = .4
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; m.metallic_specular = .35
		if k == "rock": m.roughness = .9; m.uv1_triplanar = true; m.uv1_world_triplanar = true; m.uv1_scale = Vector3.ONE * .35
	else:
		var c: String = {"lit": "#ffb765", "ember": "#ff6a1c", "flame": "#ffc070", "flame2": "#ffb765", "iron": "#4c4e55", "red": "#5a2a26", "green": "#465040", "gold": "#9a7a3e", "cloth": "#b9a582", "wax": "#e9dcc0", "pane": "#1d252c", "flr": "#7c2f2c", "fly": "#b89a52", "leafg": "#48602f", "linenw": "#d9d2c2"}.get(k, "#888888"); m.albedo_color = Color(c); m.roughness = .85
		if k in ["lit", "ember", "flame", "flame2"]: m.emission_enabled = true; m.emission = Color(c); m.emission_energy_multiplier = {"lit": 1.9, "ember": 5., "flame": 5., "flame2": 4.}[k]; m.vertex_color_use_as_albedo = false
		if k == "pane": m.roughness = .12; m.metallic_specular = .8
		if k == "iron": m.metallic = .8; m.roughness = .45
		if k in ["red", "green", "cloth", "linenw"]: m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(c) * .5
	ResourceSaver.save(m, p); return load(p)
func boxuv(o, k: String) -> Mesh:
	var P := v3(o.P); var N := v3(o.N); var A = f1(o.A) if o.has("A") else null; var L = v3(o.L) if o.has("L") else P; var M = v3(o.M) if o.has("M") else N; var idx := PackedInt32Array()
	if o.has("I"): idx = B.slice(o.I[0], o.I[0] + o.I[1] * 4).to_int32_array()
	var s: float = TEX.get(SAME[k][0] if SAME.has(k) else k, .7); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var nt := (idx.size() if idx.size() else P.size()) / 3
	for t in nt:
		var q := [0, 0, 0]
		for c in 3: q[c] = idx[t * 3 + c] if idx.size() else t * 3 + c
		var m := (M[q[0]] + M[q[1]] + M[q[2]] as Vector3).abs(); var ax := 0 if m.x > m.y and m.x > m.z else 1 if m.y > m.z else 2; var up := 1.
		if ax == 1 and (k.contains("roof") or k in ["moss", "thatch", "hay"]):
			for c in 3:
				var d: Vector3 = L[q[(c + 1) % 3]] - L[q[c]]; var e: Vector3 = P[q[(c + 1) % 3]] - P[q[c]]
				if absf(d.x) > .05 and absf(d.z) < absf(d.x) * .2: up = signf(e.y / d.x); break
		for c in [0, 2, 1]:
			var i: int = q[c]; var l: Vector3 = L[i]; var uv := Vector2(l.z, -l.y) if ax == 0 else (Vector2(l.z, l.x * up) if (k.contains("roof") or k in ["moss", "thatch", "hay"]) else Vector2(l.x, l.z)) if ax == 1 else Vector2(l.x, -l.y)
			var a: float = clampf(.35 + .65 * A[i], 0, 1) if A else 1.; st.set_color(Color(a, a, a)); st.set_uv(uv * s); st.set_normal(N[i]); st.add_vertex(P[i])
	st.index(); st.generate_tangents(); var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays()); im.generate_lods(45, 0, []); return im.get_mesh()
func leaves(o, pine: bool, dead: bool) -> Mesh:
	var P := v3(o.P); var N := v3(o.N); var C := v3(o.C); var A := f1(o.A); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var r := RandomNumberGenerator.new(); r.seed = 5
	if pine: # each branch is six points along a line: put a fir twig picture on it
		for b in P.size() / 6:
			var i := b * 6
			if b % 2: continue
			var root_ := P[i]; var tip := P[i + 5]; var side := (P[i + 1] - P[i + 2]).normalized(); var ln := (tip - root_).length(); var w := ln * .40; var c := C[i]; var cen := (P[i + 1] + P[i + 2]) * .5; var n := N[i]
			var pt := [root_ - side * w * .7, root_ + side * w * .7, cen - side * w, cen + side * w, tip - side * w * .55 + (tip - cen) * .18, tip + side * w * .55 + (tip - cen) * .18]; var uv := [Vector2(0, 0), Vector2(0, 1), Vector2(.45, 0), Vector2(.45, 1), Vector2(1, 0), Vector2(1, 1)]
			for t in [0, 1, 2, 1, 3, 2, 2, 3, 4, 3, 5, 4]: st.set_color(Color(sqrt(c.x), sqrt(c.y), sqrt(c.z), clampf(A[i + 1] + .25 * uv[t].x, 0, 1))); st.set_uv(uv[t]); st.set_normal(n); st.add_vertex(pt[t])
	else:
		var step := 7 if not dead else 6; var sz := .46 if not dead else .34
		for b in range(0, P.size() / 4, step):
			var i := b * 4; var c := (P[i] + P[i + 2]) * .5; var n := N[i]; var k := C[i]; var x := Vector3(r.randf() - .5, r.randf() - .5, r.randf() - .5).normalized(); var y := x.cross(Vector3(r.randf() - .5, r.randf() - .5, r.randf() - .5)).normalized(); var s := sz * r.randf_range(.75, 1.3); var q := [c - x * s - y * s, c + x * s - y * s, c + x * s + y * s, c - x * s + y * s]; var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
			for t in [0, 1, 2, 0, 2, 3]: st.set_color(Color(sqrt(k.x), sqrt(k.y), sqrt(k.z), A[i])); st.set_uv(uv[t]); st.set_normal(n); st.add_vertex(q[t])
	st.index(); return st.commit()
func _ready():
	J = JSON.parse_string(FileAccess.get_file_as_string("/home/claude/er_raw/world.json")); B = FileAccess.get_file_as_bytes("/home/claude/er_raw/world.bin")
	for k in ["rock"]: # plain copies of the land rock for boulders
		var im := Image.load_from_file("res://tex/rock_ah.png"); im.convert(Image.FORMAT_RGB8); im.save_png("res://tex/rock_a.png"); im = Image.load_from_file("res://tex/rock_nr.png"); im.convert(Image.FORMAT_RGB8); im.save_png("res://tex/rock_n.png")
	for l in [["leaf", "leaf", .055], ["fir", "fir", .035]]: var m := ShaderMaterial.new(); m.shader = load("res://mat/leaf.gdshader"); m.set_shader_parameter("tex", tex(l[1])); m.set_shader_parameter("sway", l[2]); ResourceSaver.save(m, "res://mat/%s.tres" % l[0])
	var gm := ShaderMaterial.new(); gm.shader = load("res://mat/grass.gdshader"); ResourceSaver.save(gm, "res://mat/grass.tres")
	root = Node3D.new(); root.name = "World"; var town := Node3D.new(); town.name = "Built"; root.add_child(town); own(town); var trees := {}
	for o in J.meshes:
		var nm: String = o.name
		if nm.begins_with("B|"):
			var k: String = o.mat; var mi := MeshInstance3D.new(); mi.name = k; mi.mesh = boxuv(o, k); mi.material_override = mat(k); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if k in ["lit", "ember", "flame", "flame2"] else GeometryInstance3D.SHADOW_CASTING_SETTING_ON; town.add_child(mi, true); own(mi)
			if k in ["flr", "fly", "leafg", "earth", "gold", "iron", "shutg", "shutr", "shutb", "linenw", "wax"]: mi.visibility_range_end = 95.; mi.visibility_range_end_margin = 5.
		elif nm == "WAY": var mi := MeshInstance3D.new(); mi.name = "Waystone"; mi.mesh = boxuv(o, "stone"); mi.material_override = mat("stone"); mi.position = Vector3(J.way.p[0], J.way.p[1], J.way.p[2]); mi.quaternion = Quaternion(J.way.q[0], J.way.q[1], J.way.q[2], J.way.q[3]); root.add_child(mi); own(mi)
		elif nm == "R": trees["rock"] = boxuv(o, "rock")
		elif nm.begins_with("T|"):
			var p := nm.split("|"); var key: String = p[1]; var dead := key in ["d1", "d3"]; trees[key + p[2]] = boxuv(o, "bark") if p[2] == "trunk" else leaves(o, key[0] == "d" and not dead, dead)
	var col := StaticBody3D.new(); col.name = "Walls"; col.collision_layer = 2; col.collision_mask = 0; root.add_child(col); own(col)
	for s in J.solids:
		var cs := CollisionShape3D.new(); var y := gh(s.x, s.z)
		if absf(s.x) > 78: continue
		if s.has("r") and s.r: cs.shape = CylinderShape3D.new(); cs.shape.radius = s.r; cs.shape.height = 5; cs.position = Vector3(s.x, y + 2, s.z)
		else: cs.shape = BoxShape3D.new(); cs.shape.size = Vector3(s.hx * 2, 7, s.hz * 2); cs.position = Vector3(s.x, y + 3, s.z); cs.rotation.y = atan2(s.s, s.c)
		col.add_child(cs); own(cs)
	var wood := Node3D.new(); wood.name = "Trees"; root.add_child(wood); own(wood)
	for t in J.trees:
		var key: String = ("d" if t.dark else "g") + str(t.kind).split("|")[1]
		for part in ["trunk", "leaves"]:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = trees[key + part]; mm.instance_count = t.l.size()
			for i in t.l.size():
				var l = t.l[i]; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, l[3]).scaled(Vector3.ONE * l[4]), Vector3(l[0], l[1], l[2])))
			var mi := MultiMeshInstance3D.new(); mi.name = key + part; mi.multimesh = mm; mi.material_override = mat("bark") if part == "trunk" else load("res://mat/%s.tres" % ("leaf" if key[0] == "g" or key in ["d1", "d3"] else "fir")); mi.visibility_range_end = 130; wood.add_child(mi, true); own(mi)
	var rm := MultiMesh.new(); rm.transform_format = MultiMesh.TRANSFORM_3D; rm.mesh = trees.rock; rm.instance_count = J.rocks.size()
	for i in J.rocks.size():
		var l = J.rocks[i]; rm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, l[3]).scaled(Vector3.ONE * l[4]), Vector3(l[0], l[1], l[2])))
	var ri := MultiMeshInstance3D.new(); ri.name = "Rocks"; ri.multimesh = rm; ri.material_override = mat("rock"); root.add_child(ri); own(ri)
	var ps := PackedScene.new(); ps.pack(root); print("world ", ResourceSaver.save(ps, "res://world/world.scn", ResourceSaver.FLAG_COMPRESS))
	await land(); var f := FileAccess.open("res://game/data.json", FileAccess.WRITE); f.store_string(JSON.stringify({"D": J.D, "solids": J.solids, "lanterns": J.lanterns, "road": J.road, "places": J.places})); f.close(); get_tree().quit()
var hh: PackedFloat32Array
func gh(x: float, z: float) -> float:
	if hh.is_empty(): hh = f1(J.h)
	var a := x + 256; var b := z + 384; var i := int(a); var j := int(b); var u := a - i; var v := b - j; return lerpf(lerpf(hh[j * 512 + i], hh[j * 512 + i + 1], u), lerpf(hh[(j + 1) * 512 + i], hh[(j + 1) * 512 + i + 1], u), v)
func land():
	gh(0, 0); var w := f1(J.w); var hi := Image.create_empty(512, 512, false, Image.FORMAT_RF); var ci := Image.create_empty(512, 512, false, Image.FORMAT_RF); var co := Image.create_empty(512, 512, false, Image.FORMAT_RGBA8); var clear := PackedFloat32Array(); clear.resize(512 * 512)
	for ij in 512 * 512: # 0 meadow, 1 forest floor, 2 rock, 3 cobbles, 4 earth
		var i := ij % 512; var j := ij / 512; var k := ij; var h := hh[k]; hi.set_pixel(i, j, Color(h, 0, 0)); var road := w[k * 4]; var fo := w[k * 4 + 1]; var ar := w[k * 4 + 2]; var n := w[k * 4 + 3]; var z := j - 384
		var sl := 0.
		if i > 0 and j > 0 and i < 511 and j < 511: sl = Vector2(hh[k + 1] - hh[k - 1], hh[k + 512] - hh[k - 512]).length() * .5
		var base := 0 if fo < .5 else 1; var over := 1 if fo < .5 else 0; var bl := clampf((fo if fo < .5 else 1. - fo) * 1.6 + (n - .5) * .5 * (1. - absf(fo * 2. - 1.)), 0, 1); var rock := smoothstep(.75, 1.15, sl)
		if rock > .02: over = 2; bl = rock
		if h < -.3: over = 4; bl = smoothstep(-.3, -.55, h)
		if ar > .05: over = 3; bl = ar * clampf(.55 + (n - .47) * 3., .25, 1.)
		if road > .04: over = 3 if (z > -50 or z < -95) else 4; bl = road if z <= -50 and z >= -95 else clampf(road * 1.1, 0, 1)
		var c := Terrain3DUtil.enc_base(base) | Terrain3DUtil.enc_overlay(over) | Terrain3DUtil.enc_blend(int(bl * 255)); ci.set_pixel(i, j, Color(Terrain3DUtil.as_float(c), 0, 0)); var tn := .58 + .34 * n; co.set_pixel(i, j, Color(clampf(tn * lerpf(1., .85, fo), 0, 1), clampf(tn * lerpf(1., .92, fo), 0, 1), clampf(tn, 0, 1), .5)); clear[k] = (1. - road) * (1. - ar) * (1. - rock) * (1. if h > -.4 else 0.) * lerpf(1., .45, fo)
	var T := Terrain3D.new(); T.name = "Land"; var cam_ := Camera3D.new(); add_child(cam_); cam_.position = Vector3(0, 30, 0); add_child(T); T.set_camera(cam_); T.region_size = Terrain3D.SIZE_256; T.material.world_background = Terrain3DMaterial.NONE
	var A := Terrain3DAssets.new(); var i := 0
	for t in [["grass", .16], ["forest", .15], ["rock", .07], ["cobble", .40], ["dirt", .22]]: var ta := Terrain3DTextureAsset.new(); ta.name = t[0]; ta.id = i; ta.albedo_texture = tex(t[0] + "_ah"); ta.normal_texture = tex(t[0] + "_nr"); ta.uv_scale = t[1]; ta.normal_depth = 1.2; ta.detiling_rotation = .12 if t[0] in ["grass", "forest"] else 0.; A.set_texture_asset(i, ta); i += 1
	var gs := Node3D.new(); gs.name = "Clump"
	for q in 3:
		var mi := MeshInstance3D.new(); mi.name = "ClumpLOD%d" % q; mi.mesh = clump([16, 8, 4][q], q); mi.mesh.surface_set_material(0, load("res://mat/grass.tres")); gs.add_child(mi); mi.owner = gs
	var ps := PackedScene.new(); ps.pack(gs); ResourceSaver.save(ps, "res://world/clump.scn"); var ma := Terrain3DMeshAsset.new(); ma.name = "Grass"; ma.id = 0; ma.scene_file = load("res://world/clump.scn"); ma.cast_shadows = RenderingServer.SHADOW_CASTING_SETTING_OFF; ma.lod0_range = 14; ma.lod1_range = 28; ma.lod2_range = 52; A.set_mesh_asset(0, ma)
	T.assets = A; T.data.import_images([hi, ci, co], Vector3(-256, 0, -384), 0, 1); await get_tree().process_frame
	var xf: Array[Transform3D] = []; var cs := PackedColorArray(); var r := RandomNumberGenerator.new(); r.seed = 9; var inside := func(x, z):
		for s in J.solids:
			if s.has("r") and s.r:
				if Vector2(x - s.x, z - s.z).length() < s.r + .12: return true
			elif absf((x - s.x) * s.c - (z - s.z) * s.s) < s.hx + .1 and absf((x - s.x) * s.s + (z - s.z) * s.c) < s.hz + .1: return true
		return false
	for z in range(int(-236 / .42), int(64 / .42)):
		for x in range(int(-70 / .42), int(70 / .42)):
			var px := x * .42 + r.randf() * .42; var pz := z * .42 + r.randf() * .42; var k := (int(floor(pz)) + 384) * 512 + int(floor(px)) + 256; var cl := clear[k]; var n := w[k * 4 + 3]; var fo := w[k * 4 + 1]
			if r.randf() > cl * smoothstep(.22, .46, n + .06) or (cl < .97 and r.randf() < .5) or inside.call(px, pz): continue
			var s := r.randf_range(.70, 1.35); var y := gh(px, pz); xf.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(s, s * r.randf_range(.8, 1.25), s)), Vector3(px, y - .03, pz))); var d := Color(.075, .135, .028).lerp(Color(.24, .24, .07), pow(r.randf(), 1.7) * .9 + .1 * n); var nt := Color(.040, .062, .040).lerp(Color(.085, .085, .055), r.randf()); cs.append(d.lerp(nt, fo))
	T.instancer.add_transforms(0, xf, cs, true); print("grass clumps ", xf.size())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://world/land")); print("regions ", T.data.get_region_locations())
	for rl in T.data.get_region_locations(): var rg = T.data.get_region(rl); rg.modified = true; print(rl, " ", rg.save("res://world/land/" + Terrain3DUtil.location_to_filename(rl), true))
	A.save("res://world/land_assets.tres"); T.material.save("res://world/land_material.tres"); print(DirAccess.get_files_at("res://world/land"))
	var small := Image.create_empty(277, 120, false, Image.FORMAT_RGB8) # the little picture used by the map
	for jx in 120:
		for ix in 277:
			var x := jx - 60; var z := 50 - ix; var k := (z + 384) * 512 + x + 256; var h := hh[k]; var l := clampf(1 + (h - hh[k + 512 * 2 - 2]) * .5, .55, 1.5); var fo := w[k * 4 + 1]; var c := Color8(116, 134, 78).lerp(Color8(46, 66, 58), fo) * l
			if w[k * 4 + 2] > .5: c = Color8(98, 104, 118)
			if w[k * 4] > .5: c = Color8(176, 152, 112)
			if h < -.55: c = Color8(58, 108, 128)
			c.a = 1; small.set_pixel(ix, jx, c)
	small.save_png("res://ui/land.png")
func clump(n: int, seed_: int) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var r := RandomNumberGenerator.new(); r.seed = 3
	for i in n:
		var a := r.randf() * TAU; var d := sqrt(r.randf()) * .34; var c := Vector3(cos(a) * d, 0, sin(a) * d); var y := r.randf() * TAU; var x := Vector3(cos(y), 0, sin(y)); var f := Vector3(-x.z, 0, x.x) * r.randf_range(.05, .20); var h := r.randf_range(.17, .36); var w := r.randf_range(.006, .010) * (1. + .8 * seed_); var p := [c - x * w, c + x * w, c - x * w * .75 + f * .35 + Vector3(0, h * .55, 0), c + x * w * .75 + f * .35 + Vector3(0, h * .55, 0), c + f + Vector3(0, h, 0)]; var v := [0., 0., .55, .55, 1.]
		for t in [0, 1, 2, 1, 3, 2, 2, 3, 4]: st.set_normal((Vector3(0, 1, 0) + f * 2).normalized()); st.set_uv(Vector2(.5, v[t])); st.set_color(Color.WHITE); st.add_vertex(p[t])
	st.index(); return st.commit()
