extends Node3D
## Builds the village, forest, land and collisions from the exported data. Run once: godot res://tools/build_world.tscn
var J; var B: PackedByteArray; var root: Node3D
const TEX := {"stone": .55, "dstone": .45, "wood": .75, "timber": .95, "roof": .62, "droof": .50, "moss": .52, "thatch": .62, "plaster": .36, "ochre": .34, "dwall": .62, "red": .42, "green": .42, "cloth": .42}
const AWN := {"red": "awn_red", "green": "awn_green", "cloth": "awn_cloth"}
const SAME := {"door": ["wood", "#c98a5e"], "door2": ["dwall", "#d8c2a8"], "shutg": ["dwall", "#6f9a72"], "shutr": ["dwall", "#c0604f"], "shutb": ["dwall", "#7f9cb8"], "log": ["bark", "#c9b49c"], "hay": ["thatch", "#ffe0a0"], "earth": ["bark", "#7a6048"], "ridge": ["ochre", "#c4683c"], "bone": ["plaster", "#cfc4a6"]}
func v3(a) -> PackedVector3Array:
	var f := B.slice(a[0], a[0] + a[1] * 4).to_float32_array(); var o := PackedVector3Array(); o.resize(f.size() / 3)
	for i in o.size(): o[i] = Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2])
	return o
func f1(a) -> PackedFloat32Array: return B.slice(a[0], a[0] + a[1] * 4).to_float32_array()
func own(n: Node): n.owner = root; return n
func tex(n): return load("res://tex/%s.png" % n)
func mat(k: String) -> Material:
	var p := "res://mat/%s.tres" % k; if ResourceLoader.exists(p) and k in ["leaf", "fir", "grass"]: return load(p)
	if (TEX.has(k) or SAME.has(k) or k in ["bark", "root", "treebark"]) and not AWN.has(k): # photo material with stains, streaks and moss
		var t: String = "bark" if k in ["root", "treebark"] else SAME[k][0] if SAME.has(k) else k; var b := ShaderMaterial.new(); b.shader = load("res://mat/tree.gdshader" if k == "treebark" else "res://mat/build.gdshader"); b.set_shader_parameter("albedo", tex(t + "_a")); b.set_shader_parameter("bump", tex(t + "_n")); b.set_shader_parameter("orm", tex(t + "_orm")); b.set_shader_parameter("stain", tex("stain")); b.set_shader_parameter("tint", Color(SAME[k][1]) if SAME.has(k) else Color.WHITE)
		b.set_shader_parameter("grime", {"plaster": .85, "ochre": .75, "door": .35, "hay": .3}.get(k, .55)); b.set_shader_parameter("moss", {"plaster": .12, "ochre": .10, "stone": .55, "dstone": .75, "roof": .45, "droof": .55, "moss": .9, "thatch": .35, "bark": .5, "treebark": .5, "root": .7, "log": .5, "ridge": .4, "timber": .10, "wood": .15, "dwall": .20}.get(k, 0.)); ResourceSaver.save(b, p); return load(p)
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; var tint_ := Color.WHITE
	if SAME.has(k): tint_ = Color(SAME[k][1])
	if k == "rock":
		var t: String = {"root": "bark", "rock": "rock"}.get(k, SAME[k][0] if SAME.has(k) else k); m.albedo_color = tint_; m.albedo_texture = tex("rock_a" if t == "rock" else t + "_a"); m.normal_enabled = true; m.normal_texture = tex("rock_n" if t == "rock" else t + "_n"); m.normal_scale = 1.1
		if t != "rock": m.orm_texture = null; m.roughness_texture = tex(t + "_orm"); m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN; m.ao_enabled = true; m.ao_texture = tex(t + "_orm"); m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED; m.ao_light_affect = .4
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; m.metallic_specular = .35
		if k == "rock": m.roughness = .9; m.uv1_triplanar = true; m.uv1_world_triplanar = true; m.uv1_scale = Vector3.ONE * .35
	else:
		var c: String = {"lit": "#ffb765", "ember": "#ff6a1c", "flame": "#ffc070", "flame2": "#ffb765", "iron": "#4c4e55", "red": "#5a2a26", "green": "#465040", "gold": "#9a7a3e", "cloth": "#b9a582", "wax": "#e9dcc0", "pane": "#1d252c", "flr": "#7c2f2c", "fly": "#b89a52", "leafg": "#48602f", "linenw": "#d9d2c2"}.get(k, "#888888"); m.albedo_color = Color(c); m.roughness = .85
		if k in ["lit", "ember", "flame", "flame2"]: m.emission_enabled = true; m.emission = Color(c); m.emission_energy_multiplier = {"lit": 1.9, "ember": 5., "flame": 5., "flame2": 4.}[k]; m.vertex_color_use_as_albedo = false
		if k == "pane": m.roughness = .12; m.metallic_specular = .8
		if k == "iron": m.metallic = .8; m.roughness = .45
		if AWN.has(k): m.albedo_color = Color(1.5, 1.5, 1.5); m.albedo_texture = tex(AWN[k]); m.normal_enabled = true; m.normal_texture = tex("awn_n"); c = "#6a5a44"
		if k in ["flr", "fly", "leafg", "gold"]: m.roughness = .5; m.metallic_specular = .4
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
	if k in ["flr", "fly", "leafg", "gold"]: st.generate_normals()
	st.index(); st.generate_tangents(); var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays()); im.generate_lods(45, 0, []); return im.get_mesh()
func leaves(o, pine: bool, dead: bool) -> Mesh:
	var P := v3(o.P); var N := v3(o.N); var C := v3(o.C); var A := f1(o.A); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var r := RandomNumberGenerator.new(); r.seed = 5
	if pine: # each branch is six points along a line: put a fir twig picture on it
		for b in P.size() / 6:
			var i := b * 6
			if b % 2: continue
			var root_ := P[i]; var tip := P[i + 5]; var side := (P[i + 1] - P[i + 2]).normalized(); var ln := (tip - root_).length(); var w := ln * .52; var c := C[i]; var cen := (P[i + 1] + P[i + 2]) * .5; var n := N[i]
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
			elif k in ["timber", "wood", "log", "red", "green", "cloth", "hay", "bone"]: mi.visibility_range_end = 230.
		elif nm == "WAY": var mi := MeshInstance3D.new(); mi.name = "Waystone"; mi.mesh = boxuv(o, "stone"); mi.material_override = mat("stone"); mi.position = Vector3(J.way.p[0], J.way.p[1], J.way.p[2]); mi.quaternion = Quaternion(J.way.q[0], J.way.q[1], J.way.q[2], J.way.q[3]); root.add_child(mi); own(mi)
		elif nm == "R": trees["rock"] = boxuv(o, "rock")
		elif nm.begins_with("T|"):
			var p := nm.split("|"); var key: String = p[1]; var dead := key in ["d1", "d3"]; trees[key + p[2]] = boxuv(o, "bark") if p[2] == "trunk" else leaves(o, key[0] == "d" and not dead, dead)
	var tm := {"kinds": ["g0", "g1", "g2", "d0", "d1", "d2", "d3", "d4"]}
	for k in tm.kinds:
		for part in ["trunk", "leaves"]:
			var me: ArrayMesh = trees[k + part]; me.surface_set_material(0, mat("treebark") if part == "trunk" else load("res://mat/%s.tres" % ("leaf" if k[0] == "g" or k in ["d1", "d3"] else "fir"))); ResourceSaver.save(me, "res://world/tree_%s_%s.res" % [k, part], ResourceSaver.FLAG_COMPRESS)
	trees.rock.surface_set_material(0, mat("rock")); ResourceSaver.save(trees.rock, "res://world/rock.res", ResourceSaver.FLAG_COMPRESS)
	var wt := []; for t in J.trees: for l in t.l: wt.append([(3 if t.dark else 0) + int(str(t.kind).split("|")[1]), snappedf(l[0], .01), snappedf(l[1], .01), snappedf(l[2], .01), snappedf(l[3], .01), snappedf(l[4], .001)])
	for t in J.wtrees: wt.append([(3 if t[0] else 0) + int(t[1]), snappedf(t[2], .01), snappedf(t[3], .01), snappedf(t[4], .01), snappedf(t[5], .01), snappedf(t[6], .001)])
	var rk := []; for l in J.rocks + J.wrocks: rk.append([snappedf(l[0], .01), snappedf(l[1], .01), snappedf(l[2], .01), snappedf(l[3], .01), snappedf(l[4], .001)])
	var so := []; for q in J.solids: so.append([snappedf(q.x, .01), snappedf(q.z, .01), snappedf(q.r, .01)] if q.has("r") and q.r else [snappedf(q.x, .01), snappedf(q.z, .01), 0, snappedf(q.hx, .01), snappedf(q.hz, .01), snappedf(q.c, .0001), snappedf(q.s, .0001)])
	var ps := PackedScene.new(); ps.pack(root); print("world ", ResourceSaver.save(ps, "res://world/world.scn", ResourceSaver.FLAG_COMPRESS))
	await land(); var f := FileAccess.open("res://game/data.json", FileAccess.WRITE); f.store_string(JSON.stringify({"D": J.D, "solids": so, "trees": wt, "rocks": rk, "sites": J.sites, "roads": J.roads, "lakes": J.lakes, "stream": J.stream, "fires": J.fires, "shrines": J.shrines, "places": J.places.filter(func(q): return q[0] != "wild")})); f.close(); get_tree().quit()
var hh: PackedFloat32Array
func gh(x: float, z: float) -> float:
	if hh.is_empty(): hh = f1(J.h)
	var a := x + 384; var b := z + 512; var i := int(a); var j := int(b); var u := a - i; var v := b - j; return lerpf(lerpf(hh[j * 768 + i], hh[j * 768 + i + 1], u), lerpf(hh[(j + 1) * 768 + i], hh[(j + 1) * 768 + i + 1], u), v)
func land():
	gh(0, 0); var w := f1(J.w); var hi := Image.create_empty(768, 768, false, Image.FORMAT_RF); var ci := Image.create_empty(768, 768, false, Image.FORMAT_RF); var co := Image.create_empty(768, 768, false, Image.FORMAT_RGBA8); var clear := PackedFloat32Array(); clear.resize(768 * 768)
	for ij in 768 * 768: # 0 meadow, 1 forest floor, 2 rock, 3 cobbles, 4 earth
		var i := ij % 768; var j := ij / 768; var k := ij; var h := hh[k]; hi.set_pixel(i, j, Color(h, 0, 0)); var road := w[k * 4]; var fo := w[k * 4 + 1]; var ar := w[k * 4 + 2]; var n := w[k * 4 + 3]; var z := j - 512; var x := i - 384
		var sl := 0.
		if i > 0 and j > 0 and i < 767 and j < 767: sl = Vector2(hh[k + 1] - hh[k - 1], hh[k + 768] - hh[k - 768]).length() * .5
		var base := 0 if fo < .5 else 1; var over := 1 if fo < .5 else 0; var bl := clampf((fo if fo < .5 else 1. - fo) * 1.6 + (n - .5) * .5 * (1. - absf(fo * 2. - 1.)), 0, 1); var rock := smoothstep(.75, 1.15, sl)
		if rock > .02: over = 2; bl = rock
		if h < -.3: over = 4; bl = smoothstep(-.3, -.55, h)
		if ar > .05: over = 3; bl = ar * clampf(.55 + (n - .47) * 3., .25, 1.)
		if road > .04: over = 3 if absf(x) < 62 and (z > -50 or z < -95) and z > -200 and z < 60 else 4; bl = road if over == 4 else clampf(road * 1.1, 0, 1)
		var c := Terrain3DUtil.enc_base(base) | Terrain3DUtil.enc_overlay(over) | Terrain3DUtil.enc_blend(int(bl * 255)); ci.set_pixel(i, j, Color(Terrain3DUtil.as_float(c), 0, 0)); var tn := .58 + .34 * n; co.set_pixel(i, j, Color(clampf(tn * lerpf(1., .85, fo), 0, 1), clampf(tn * lerpf(1., .92, fo), 0, 1), clampf(tn, 0, 1), .5)); clear[k] = (1. - road) * (1. - ar) * (1. - rock) * (1. if h > -.4 else 0.) * lerpf(1., .45, fo)
	var T := Terrain3D.new(); T.name = "Land"; var cam_ := Camera3D.new(); add_child(cam_); cam_.position = Vector3(0, 30, 0); add_child(T); T.set_camera(cam_); T.region_size = Terrain3D.SIZE_256; T.material.world_background = Terrain3DMaterial.NONE
	var A := Terrain3DAssets.new(); var i := 0
	for t in [["grass", .16], ["forest", .15], ["rock", .07], ["cobble", .40], ["dirt", .22]]: var ta := Terrain3DTextureAsset.new(); ta.name = t[0]; ta.id = i; ta.albedo_texture = tex(t[0] + "_ah"); ta.normal_texture = tex(t[0] + "_nr"); ta.uv_scale = t[1]; ta.normal_depth = 1.2; ta.detiling_rotation = .12 if t[0] in ["grass", "forest"] else 0.; A.set_texture_asset(i, ta); i += 1
	T.assets = A; T.data.import_images([hi, ci, co], Vector3(-384, 0, -512), 0, 1); await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://world/land")); print("regions ", T.data.get_region_locations())
	for rl in T.data.get_region_locations(): var rg = T.data.get_region(rl); rg.modified = true; print(rl, " ", rg.save("res://world/land/" + Terrain3DUtil.location_to_filename(rl), true))
	A.save("res://world/land_assets.tres"); T.material.save("res://world/land_material.tres"); print(DirAccess.get_files_at("res://world/land"))
