class_name Home extends Node3D
## The inside of a house: a furnished room that stands far away from the valley. The door in the village leads here.
const FAR := 1000. # everything east of 900 is indoors
var i := 0 # which house
var door := Vector3.ZERO # where the hero stands when he comes out
var out := 0. # which way he faces then
var kind := "" # "", "inn", "smith", "vane", "orsa"
var W := 4.4 # half the width
var D := 3.7 # half the depth
var folk := []
var fire: OmniLight3D
var win: OmniLight3D
var glass: StandardMaterial3D
var parts := {} # material -> triangles
var body: StaticBody3D
var rng := RandomNumberGenerator.new()
var dark := false # a house in the forest
var warm := false
var t := 0.
var owner_ := "" # their trade
static func mid(n: int) -> Vector3:
	return Vector3(FAR + n * 40., 0, FAR)
static func which(p: Vector3) -> String:
	for k in Words.VISIT:
		var v: Array = Words.VISIT[k].at
		if Vector2(p.x - v[0], p.z - v[1]).length() < 1.2:
			return k
	return ""
# --- a tiny kit of shapes: everything with the same material becomes one mesh ---
func box(m: String, c: Vector3, s: Vector3, b := Basis(), tone := 1., uv := .7):
	var st: SurfaceTool = tool_(m)
	var h := s * .5
	var shift := rng.randf()
	for ax in 3:
		for sg in [-1., 1.]:
			var n := Vector3.ZERO
			n[ax] = sg
			var u := Vector3.ZERO
			var v := Vector3.ZERO
			u[(ax + 1) % 3] = 1
			v[(ax + 2) % 3] = 1
			if u.cross(v).dot(n) < 0:
				var x := u
				u = v
				v = x
			var hu := absf(u.dot(h))
			var hv := absf(v.dot(h))
			var o := n * absf(h[ax])
			for q in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]:
				var p: Vector3 = o + u * hu * q[0] + v * hv * q[1]
				# the grain runs along the longest side
				var g := Vector2(q[0] * hu, q[1] * hv) if hu >= hv else Vector2(q[1] * hv, q[0] * hu)
				st.set_color(Color(tone, tone, tone))
				st.set_uv(g * uv + Vector2(shift * 3., shift * 7.))
				st.set_normal(b * n)
				st.add_vertex(c + b * p)
func tube(m: String, c: Vector3, r0: float, r1: float, h: float, tone := 1., b := Basis(), n := 12, cap := true):
	var st: SurfaceTool = tool_(m)
	for k in n:
		var a := k * TAU / n
		var e := (k + 1) * TAU / n
		var A := Vector3(sin(a), 0, cos(a))
		var E := Vector3(sin(e), 0, cos(e))
		var pt := [A * r0, E * r0, E * r1 + Vector3.UP * h, A * r1 + Vector3.UP * h]
		for q in [0, 2, 1, 0, 3, 2]:
			st.set_color(Color(tone, tone, tone))
			st.set_uv(Vector2((k + (1 if q in [1, 2] else 0)) * r0 * TAU / n, 0. if q < 2 else h) * .8)
			st.set_normal(b * (A if q in [0, 3] else E))
			st.add_vertex(c + b * pt[q])
		if cap:
			for q in [Vector3.UP * h, E * r1 + Vector3.UP * h, A * r1 + Vector3.UP * h]:
				st.set_color(Color(tone, tone, tone))
				st.set_uv(Vector2(q.x, q.z) * .8)
				st.set_normal(b * Vector3.UP)
				st.add_vertex(c + b * q)
func tool_(m: String) -> SurfaceTool:
	if not parts.has(m):
		parts[m] = SurfaceTool.new()
		parts[m].begin(Mesh.PRIMITIVE_TRIANGLES)
	return parts[m]
func finish():
	for m in parts:
		var st: SurfaceTool = parts[m]
		st.generate_tangents()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = mat(m)
		add_child(mi)
	parts.clear()
static var mats := {}
static func mat(m: String) -> Material:
	if mats.has(m):
		return mats[m]
	var r: Material
	if m.begins_with("#"): # plain painted things: jars, bread, plates
		var s := StandardMaterial3D.new()
		s.albedo_color = Color(m)
		s.roughness = .7
		s.vertex_color_use_as_albedo = true
		r = s
	elif m == "plaster": # clean lime wash, a little uneven under the hand
		var s := StandardMaterial3D.new()
		s.albedo_color = Color("#8d7c60")
		s.vertex_color_use_as_albedo = true
		s.normal_enabled = true
		s.normal_texture = load("res://tex/plaster_n.png")
		s.normal_scale = .45
		s.roughness = .95
		r = s
	else:
		r = load("res://mat/%s.tres" % m)
		if r is ShaderMaterial: # no rain and no moss in here
			r = r.duplicate()
			r.set_shader_parameter("moss", 0.)
			r.set_shader_parameter("grime", .10)
			r.set_shader_parameter("deep", .55 if m in ["plaster", "ochre"] else 1.1)
			if m == "plaster":
				r.set_shader_parameter("tint", Color("#d8c6a6"))
	mats[m] = r
	return r
func wall(c: Vector3, s: Vector3, b := Basis()):
	if body == null:
		body = StaticBody3D.new()
		body.collision_layer = 2
		body.collision_mask = 0
		add_child(body)
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = s
	cs.shape = bx
	cs.transform = Transform3D(b, c)
	body.add_child(cs)
func light(p: Vector3, c: String, e: float, r: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = Color(c)
	l.light_energy = e
	l.omni_range = r
	l.omni_attenuation = 1.1
	l.position = p
	add_child(l)
	return l
func flame(p: Vector3, w: float, h: float):
	var q := QuadMesh.new()
	q.size = Vector2(w, h)
	var m := MeshInstance3D.new()
	m.mesh = q
	m.material_override = Life.fire_mat()
	m.position = p + Vector3.UP * h * .5
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
func candle(p: Vector3, lit := true):
	tube("#e8dcc0", p, .025, .022, .12)
	tube("iron", p - Vector3.UP * .012, .06, .06, .012)
	if lit:
		flame(p + Vector3.UP * .11, .07, .14)
# --- the room ---
func build(n: int, k: String, trade: String, forest: bool):
	i = n
	kind = k
	owner_ = trade
	dark = forest
	rng.seed = 77 + n * 13
	if k == "inn":
		W = 6.4
		D = 4.8
	position = mid(n)
	var H := 3.1 if k != "inn" else 3.5
	var wood := "wood" if not dark else "dwall"
	# floor boards, each a little different
	var x := -W
	while x < W - .01:
		var w := minf(rng.randf_range(.22, .34), W - x)
		var z0 := -D
		while z0 < D - .01:
			var l := minf(rng.randf_range(1.6, 3.2), D - z0)
			box(wood, Vector3(x + w * .5, -.03, z0 + l * .5), Vector3(w - .012, .06, l - .012), Basis(), rng.randf_range(.50, .78))
			z0 += l
		x += w
	box("earth", Vector3(0, -.09, 0), Vector3(W * 2, .04, D * 2), Basis(), .2)
	# walls with timber in them. The door is in the south wall, two windows in the east and one in the north
	var pl := "plaster" if not dark else "dwall"
	var tone := 1. if not dark else .8
	var hole := func(a: Vector3, along: Vector3, len_: float, cuts: Array): # cuts: [middle, half width, from, to]
		var at := -len_
		var inn := along.cross(Vector3.UP)
		var piece := func(m: float, hw: float, y0: float, y1: float):
			if hw > .005 and y1 - y0 > .005:
				var s := along.abs() * hw * 2 + Vector3.UP * (y1 - y0) + inn.abs() * .16
				box(pl, a + along * m + Vector3.UP * (y0 + y1) * .5, s, Basis(), tone, .4)
		for c in cuts:
			piece.call((at + c[0] - c[1]) * .5, (c[0] - c[1] - at) * .5, 0., H)
			piece.call(c[0], c[1], 0., c[2])
			piece.call(c[0], c[1], c[3], H)
			at = c[0] + c[1]
		piece.call((at + len_) * .5, (len_ - at) * .5, 0., H)
	hole.call(Vector3(0, 0, D + .08), Vector3.RIGHT, W, [[0., .55, 0., 2.1]])
	hole.call(Vector3(0, 0, -D - .08), Vector3.RIGHT, W, [[W * .45, .5, 1.05, 2.05]])
	hole.call(Vector3(-W - .08, 0, 0), Vector3.BACK, D, [])
	hole.call(Vector3(W + .08, 0, 0), Vector3.BACK, D, [[-D * .4, .5, 1.05, 2.05], [D * .45, .5, 1.05, 2.05]])
	for s in [[Vector3(0, H * .5, D + .1), Vector3(W * 2, H, .3)], [Vector3(0, H * .5, -D - .1), Vector3(W * 2, H, .3)], [Vector3(-W - .1, H * .5, 0), Vector3(.3, H, D * 2)], [Vector3(W + .1, H * .5, 0), Vector3(.3, H, D * 2)], [Vector3(0, H + .1, 0), Vector3(W * 2, .2, D * 2)]]:
		wall(s[0], s[1])
	for sx in [-1., 1.]:
		for sz in [-1., 1.]:
			box("timber", Vector3(sx * (W - .06), H * .5, sz * (D - .06)), Vector3(.2, H, .2), Basis(), .8)
	for q in [-.5, 0., .5]:
		if absf(q) > .1:
			box("timber", Vector3(W * q * 1.1, H * .5, -D + .04), Vector3(.16, H, .1), Basis(), .75)
			box("timber", Vector3(W * q * 1.1, H * .5, D - .04), Vector3(.16, H, .1), Basis(), .75)
	for z in [-D + .03, D - .03]:
		box("timber", Vector3(0, H - .12, z), Vector3(W * 2, .2, .14), Basis(), .7)
		if z < 0:
			box("timber", Vector3(0, .1, z), Vector3(W * 2, .2, .08), Basis(), .7)
	for s in [-W + .03, W - .03]:
		box("timber", Vector3(s, H - .12, 0), Vector3(.14, .2, D * 2), Basis(), .7)
		box("timber", Vector3(s, .1, 0), Vector3(.08, .2, D * 2), Basis(), .7)
	# ceiling
	x = -W
	while x < W - .01:
		box(wood, Vector3(x + .2, H + .02, 0), Vector3(.39, .04, D * 2), Basis(), rng.randf_range(.30, .45))
		x += .4
	for k2 in 4:
		box("timber", Vector3(0, H - .1, lerpf(-D + .8, D - .8, k2 / 3.)), Vector3(W * 2, .2, .17), Basis(), .62)
	# the door
	box("door", Vector3(0, 1.03, D + .1), Vector3(1.08, 2.06, .07), Basis(), .8)
	for y in [.45, 1.6]:
		box("iron", Vector3(-.12, y, D + .055), Vector3(.8, .06, .02))
	tube("iron", Vector3(.40, 1.0, D + .03), .035, .035, .03, 1., Basis(Vector3.RIGHT, PI / 2))
	for s in [[-.62, 1.08, .14, 2.16], [.62, 1.08, .14, 2.16]]:
		box("timber", Vector3(s[0], s[1], D + .02), Vector3(s[2], s[3], .24), Basis(), .7)
	box("timber", Vector3(0, 2.18, D + .02), Vector3(1.4, .16, .24), Basis(), .7)
	# windows: bright by day, blue by night
	glass = StandardMaterial3D.new()
	glass.emission_enabled = true
	glass.roughness = .3
	for w in [[Vector3(W * .45, 1.55, -D - .1), 0.], [Vector3(W + .1, 1.55, -D * .4), PI / 2], [Vector3(W + .1, 1.55, D * .45), PI / 2]]:
		var b := Basis(Vector3.UP, w[1])
		var pm := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1., 1., .02)
		pm.mesh = bm
		pm.material_override = glass
		pm.transform = Transform3D(b, w[0])
		add_child(pm)
		var in_ := Vector3(-signf(w[0].x) if w[1] else 0., 0, 0 if w[1] else 1)
		for s in [-.5, 0., .5]:
			box("timber", w[0] + b * Vector3(s, 0, 0) + in_ * .06, Vector3(.06 if s else .035, 1.06, .10), b, .7)
			box("timber", w[0] + b * Vector3(0, s, 0) + in_ * .06, Vector3(1.06, .06 if s else .035, .10), b, .7)
		box("wood", w[0] + Vector3(0, -.56, 0) + in_ * .14, Vector3(1.2, .05, .22), b, .8)
		for s in [-.62, .62]: # curtains
			box(["red", "green", "cloth"][n % 3], w[0] + b * Vector3(s, -.02, 0) + in_ * .17, Vector3(.20, 1.25, .04), b * Basis(Vector3.UP, .25 * signf(s)), .75)
	win = light(Vector3(W - 1.1, 1.9, -D * .1), "#cfe0ff", 1., 7.)
	win.light_specular = .2
	hearth(H)
	match kind:
		"inn":
			inn()
		"vane":
			bed(Vector3(W - 1., 0, -D + 1.0), .72, "cloth", true)
			bed(Vector3(W - 2.6, 0, -D + .85), .58, "cloth", true)
			for s in [[-.35, "#31506f"], [.45, "#31506f"]]:
				coat(Vector3(-W + 2.9 + s[0], 1.5, -D + .10), s[1], .62 if s[0] < 0 else .5)
			table(Vector3(-.6, 0, .4), 1.3)
			candle(Vector3(-.6, .80, .4), true)
			light(Vector3(-.6, 1.15, .4), "#ffb765", 1.3, 6)
			shelf(Vector3(-1.6, 1.5, -D + .16))
			trunk(Vector3(-W + .7, 0, D - .6))
		"orsa":
			bed(Vector3(W - 1.05, 0, -D + 1.1), 1., "green", true)
			bed(Vector3(W - 2.9, 0, -D + .8), .55, "red", true)
			coat(Vector3(.4, 1.35, -D + .10), "#7a4a2a", .42)
			table(Vector3(-.5, 0, .5), 1.35)
			for s in [[-.9, .3], [-.1, .75], [-.4, .15]]:
				plate(Vector3(s[0], .79, s[1]), s[0] > -.2)
			candle(Vector3(-.5, .80, .6), true)
			light(Vector3(-.5, 1.15, .6), "#ffb765", 1.3, 6)
			for y in 14: # the rope she rang
				tube("cloth", Vector3(-W + .9 + .02 * sin(y * 2.), y * .2, D - .9), .022, .022, .21, .7, Basis(), 6)
			shelf(Vector3(-1.6, 1.5, -D + .16))
		_:
			rooms()
	finish()
	set_people()
func hearth(H: float):
	var x := -W + .42
	var z := -D * .15
	var st := "stone" if not dark else "dstone"
	for s in [-.78, .78]:
		box(st, Vector3(x, .6, z + s), Vector3(.84, 1.2, .34), Basis(), .9, .55)
	box(st, Vector3(x + .02, 1.32, z), Vector3(.9, .26, 1.94), Basis(), .95, .55)
	box("timber", Vector3(x + .06, 1.49, z), Vector3(.98, .1, 2.1), Basis(), .8)
	box(st, Vector3(x - .10, H * .5 + .75, z), Vector3(.64, H - 1.5, 1.4), Basis(), .8, .55)
	box("dstone", Vector3(-W + .06, .62, z), Vector3(.1, 1.24, 1.3), Basis(), .16)
	box(st, Vector3(x + .25, .04, z), Vector3(1.3, .10, 1.9), Basis(), .7, .55)
	wall(Vector3(x, 1., z), Vector3(.9, 2., 1.95))
	for q in [[0., .13, .2], [-.12, .13, -.25], [.08, .24, .1]]:
		tube("log", Vector3(x + q[0], q[1], z - .36), .07, .07, .72, .5, Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.FORWARD, q[2]), 8)
	if kind != "vane":
		flame(Vector3(x + .06, .12, z), .85, 1.0)
		flame(Vector3(x + .16, .10, z + .2), .5, .7)
		fire = light(Vector3(x + .75, .75, z), "#ff9440", 2.6, 8.5)
		tube("iron", Vector3(x + .05, .62, z), .10, .19, .12, .6)
		tube("iron", Vector3(x + .05, .74, z), .19, .17, .16, .6)
	for q in 3: # things on the mantel
		tube(["#6d4a35", "#8a8f7a", "#c9b48a"][q], Vector3(x + .2, 1.54, z - .6 + q * .5), .06, .045, .14 + q * .03)
func table(c: Vector3, l: float, stools := true):
	for k in 4:
		box("wood", c + Vector3(0, .77, -.33 + k * .22), Vector3(l, .05, .205), Basis(), rng.randf_range(.7, .95))
	for sx in [-1., 1.]:
		for sz in [-1., 1.]:
			box("timber", c + Vector3(sx * (l * .5 - .12), .37, sz * .32), Vector3(.09, .75, .09), Basis(), .8)
		box("timber", c + Vector3(sx * (l * .5 - .12), .66, 0), Vector3(.07, .1, .7), Basis(), .8)
	wall(c + Vector3(0, .45, 0), Vector3(l, .9, .9))
	if stools:
		for s in [-1., 1.]:
			stool(c + Vector3(s * (l * .5 + .32), 0, rng.randf_range(-.15, .15)))
func stool(c: Vector3):
	tube("wood", c + Vector3.UP * .42, .19, .19, .05, .85)
	for k in 3:
		var a := k * TAU / 3 + .4
		tube("timber", c + Vector3(sin(a) * .16, 0, cos(a) * .16), .025, .025, .43, .7, Basis(Vector3(cos(a), 0, -sin(a)), -.12), 6)
func plate(c: Vector3, empty := false):
	tube("#a89a80", c, .13, .15, .02)
	if not empty:
		tube("#b98046", c + Vector3.UP * .02, .09, .05, .06)
	tube("wood", c + Vector3(.21, 0, .05), .045, .05, .12, .7)
func bed(c: Vector3, w: float, cloth_: String, made := false):
	var l := 1.95 if w > .7 else 1.6
	for s in [-1., 1.]:
		box("timber", c + Vector3(s * w * .5, .3, 0), Vector3(.07, .22, l), Basis(), .8)
	box("wood", c + Vector3(0, .5, -l * .5), Vector3(w + .1, 1.0, .07), Basis(), .8)
	box("wood", c + Vector3(0, .32, l * .5), Vector3(w + .1, .6, .07), Basis(), .8)
	box("linenw", c + Vector3(0, .43, 0), Vector3(w - .05, .18, l - .08), Basis(), .6)
	box(cloth_, c + Vector3(0, .47, l * .14), Vector3(w + .03, .17, l * .68), Basis() if made else Basis(Vector3.UP, .05), .8)
	box("linenw", c + Vector3(0, .57, -l * .36), Vector3(w * .7, .11, .32), Basis(Vector3.RIGHT, .12), .85)
	wall(c + Vector3(0, .4, 0), Vector3(w + .1, .8, l + .1))
func shelf(c: Vector3):
	for y in [0., .42]:
		box("wood", c + Vector3(0, y, 0), Vector3(1.5, .045, .26), Basis(), .8)
		var x := -.62
		while x < .62:
			var r := rng.randf_range(.045, .075)
			var h := rng.randf_range(.10, .24)
			var m: String = ["#6d4a35", "#8a8f7a", "#a9803f", "#59636b", "#7d3b30", "#c9b48a", "#40503a"][rng.randi() % 7]
			tube(m, c + Vector3(x, y + .02, rng.randf_range(-.03, .03)), r, r * rng.randf_range(.6, 1.), h, rng.randf_range(.7, 1.))
			tube("wood", c + Vector3(x, y + .02 + h, 0), r * .5, r * .45, .03, .6)
			x += r * 2 + rng.randf_range(.03, .14)
	for s in [-.6, .6]:
		box("timber", c + Vector3(s, .15, .02), Vector3(.05, .75, .2), Basis(), .7)
func trunk(c: Vector3):
	box("wood", c + Vector3(0, .25, 0), Vector3(.95, .46, .52), Basis(), .75)
	box("timber", c + Vector3(0, .51, 0), Vector3(1., .08, .56), Basis(), .8)
	for s in [-.3, .3]:
		box("iron", c + Vector3(s, .28, 0), Vector3(.06, .56, .57))
	wall(c + Vector3(0, .3, 0), Vector3(1., .6, .6))
func barrel(c: Vector3):
	tube("wood", c, .26, .32, .42, .75)
	tube("wood", c + Vector3.UP * .42, .32, .26, .42, .75)
	for y in [.1, .40, .72]:
		tube("iron", c + Vector3.UP * y, .30 + .022 * (1 if y == .40 else 0) - .01, .30 + .022 * (1 if y == .40 else 0), .045, 1., Basis(), 14, false)
	wall(c + Vector3(0, .45, 0), Vector3(.6, .9, .6))
func sack(c: Vector3):
	tube("cloth", c, .22, .26, .26, .8, Basis(), 10)
	tube("cloth", c + Vector3.UP * .26, .26, .07, .22, .75, Basis(), 10)
	tube("cloth", c + Vector3.UP * .47, .07, .11, .06, .8, Basis(), 10)
func coat(c: Vector3, m: String, s: float):
	tube("iron", c + Vector3(0, .02, -.05), .015, .015, .1, 1., Basis(Vector3.RIGHT, PI / 2), 6)
	tube(m, c + Vector3(0, -1.0 * s, .06), .30 * s, .17 * s, .95 * s, .9, Basis().scaled(Vector3(1, 1, .45)), 12)
	for q in [-1., 1.]:
		tube(m, c + Vector3(q * .19 * s, -.12 * s, .06), .055 * s, .075 * s, .62 * s, .8, Basis(Vector3.BACK, PI - q * .22), 8)
	for q in [-1., 1.]:
		box(m, c + Vector3(q * .14 * s, -.68 * s, .06 + .11 * s), Vector3(.15, .13, .02) * s, Basis(), .65)
func herbs(c: Vector3):
	tube("cloth", c, .012, .012, .2, .7, Basis(), 5)
	for k in 7:
		tube(["#56683c", "#6d7441", "#7a5a34"][k % 3], c + Vector3(rng.randf_range(-.05, .05), -.32, rng.randf_range(-.05, .05)), .035, .012, .34, rng.randf_range(.7, 1.), Basis(Vector3(rng.randf() - .5, 0, rng.randf() - .5).normalized(), .15), 5)
func rug(c: Vector3, s: Vector2, m: String):
	box(m, c + Vector3(0, .012, 0), Vector3(s.x, .02, s.y), Basis(), .7)
	box("cloth", c + Vector3(0, .018, 0), Vector3(s.x - .3, .02, s.y - .3), Basis(), .6)
func rooms():
	var flip: bool = rng.randf() < .5
	rug(Vector3(-.5, 0, .5), Vector2(2.9, 2.0), ["red", "green", "cloth"][i % 3])
	table(Vector3(-.4, 0, .45), 1.4)
	for q in 1 + rng.randi() % 3:
		plate(Vector3(-.8 + q * .42, .80, .3 + .28 * (q % 2)), rng.randf() < .4)
	candle(Vector3(-.35, .80, .5))
	light(Vector3(-.35, 1.2, .5), "#ffb765", 1.5, 6.5)
	bed(Vector3(W - (.95 if flip else 1.1), 0, -D + 1.15), 1.05, ["red", "green", "cloth"][(i + 1) % 3])
	shelf(Vector3(-W * .28, 1.45, -D + .16))
	if rng.randf() < .6:
		shelf(Vector3(-W * .28, 2.2, -D + .16))
	trunk(Vector3(W - .75, 0, D - .55))
	barrel(Vector3(-W + .5, 0, D - .5))
	if rng.randf() < .7:
		barrel(Vector3(-W + 1.15, 0, D - .45))
	for q in 1 + rng.randi() % 3:
		sack(Vector3(-W + .45 + q * .46, 0, -D + .45))
	for q in 2 + rng.randi() % 3:
		herbs(Vector3(-W * .7 + q * .55, 2.72, -D * .4 + rng.randf() * .4))
	coat(Vector3(1.05, 1.65, D - .10), ["#5a4632", "#44503c", "#5a3034"][i % 3], .95)
	var T := owner_
	if T.containsn("weav") or T.containsn("seam") or T.containsn("dye"):
		for s in [-.8, .8]:
			box("timber", Vector3(W - .5, .9, .75 + s * .75), Vector3(.1, 1.8, .1), Basis(), .8)
		for y in [.4, 1.7]:
			box("timber", Vector3(W - .5, y, .75), Vector3(.09, .09, 1.3), Basis(), .8)
		box("green", Vector3(W - .5, .85, .75), Vector3(.02, .85, 1.1), Basis(), .9)
		wall(Vector3(W - .5, .9, .75), Vector3(.3, 1.8, 1.5))
		if T.containsn("seam"):
			coat(Vector3(1.9, 1.65, -D + .1), "#31506f", .7)
			coat(Vector3(2.5, 1.55, -D + .1), "#31506f", .58)
	elif T.containsn("carp") or T.containsn("carver") or T.containsn("coffin"):
		box("wood", Vector3(W - .75, .28, .7), Vector3(.6, .1, 1.), Basis(), .95)
		for s in [-1., 1.]:
			box("wood", Vector3(W - .75 + s * .3, .45, .7), Vector3(.05, .4, 1.), Basis(Vector3.BACK, -s * .15), .95)
			box("wood", Vector3(W - .75, .48, .7 + s * .5), Vector3(.62, .46, .05), Basis(), .9)
		wall(Vector3(W - .75, .4, .7), Vector3(.7, .8, 1.1))
	elif T.containsn("bak") or T.containsn("cook") or T.containsn("mill"):
		for q in 5:
			tube("#b98046", Vector3(-.9 + q * .24, .80, .72), .10, .06, .08, rng.randf_range(.8, 1.))
		for q in 3:
			sack(Vector3(W - .5, 0, .2 + q * .5))
	elif T.containsn("candle") or T.containsn("lantern") or T.containsn("lamp"):
		for q in 7:
			candle(Vector3(-W * .28 - .55 + q * .18, 1.09, -D + .2), q % 2 == 0)
		box("wood", Vector3(-W * .28, 1.05, -D + .18), Vector3(1.5, .045, .3), Basis(), .8)
	elif T.containsn("herb") or T.containsn("heal") or T.containsn("garden"):
		for q in 8:
			herbs(Vector3(W - 1.2, 2.72, -.5 + q * .28))
	else:
		sack(Vector3(W - .5, 0, .4))
		barrel(Vector3(W - .5, 0, 1.1))
func inn():
	rug(Vector3(-2.8, 0, -.6), Vector2(3.2, 2.4), "red")
	for c in [Vector3(-2.6, 0, 1.9), Vector3(.2, 0, .7), Vector3(-.4, 0, 3.1)]:
		table(c, 1.7)
		for q in 3:
			plate(c + Vector3(-.5 + q * .5, .80, .2 * (1 if q % 2 else -1)), q == 1)
		candle(c + Vector3(.1, .80, 0))
	light(Vector3(-1., 1.6, 2.2), "#ffb765", 1.8, 8)
	light(Vector3(3.4, 2.2, -1.4), "#ffb765", 1.9, 8)
	# the bar
	box("wood", Vector3(3.3, .55, -1.5), Vector3(.5, 1.1, 4.2), Basis(), .7)
	box("timber", Vector3(3.3, 1.13, -1.5), Vector3(.72, .08, 4.4), Basis(), .95)
	wall(Vector3(3.3, .6, -1.5), Vector3(.75, 1.2, 4.4))
	for q in 5:
		tube("wood", Vector3(3.2, 1.17, -3.2 + q * .8), .05, .055, .14, .8)
	for q in 3:
		barrel(Vector3(W - .5, 0, -3.9 + q * .75))
	for y in [1.2, 1.9]:
		box("wood", Vector3(W - .2, y, -1.2), Vector3(.3, .05, 2.6), Basis(), .8)
		for q in 11:
			tube(["#6d4a35", "#40503a", "#59636b", "#7d3b30"][q % 4], Vector3(W - .2, y + .02, -2.4 + q * .24), .055, .035, rng.randf_range(.18, .28))
	for q in 2:
		bed(Vector3(-1.2 + q * 1.5, 0, -D + 1.1), .95, ["red", "green"][q])
	box("wood", Vector3(-3.6, 1.6, -D + .06), Vector3(1.3, .95, .06), Basis(), .6) # the board with work on it
	for q in 6:
		box("#d8c9a2", Vector3(-4.0 + (q % 3) * .4, 1.8 - (q / 3) * .42, -D + .10), Vector3(.28, .34, .01), Basis(Vector3.BACK, rng.randf_range(-.08, .08)), 1.)
# --- the people at home ---
func set_people():
	var G := Game.I
	var who := []
	if Words.VISIT.has(kind):
		var v: Array = Words.VISIT[kind].who
		if G.q().get("home", "") == kind:
			var f := person(v[0], ["", v[1]], Vector3(.7, 0, -1.3), .3, "w_stand", 1.03)
			f.speaks = false
			f.set_meta("scene", true)
		return
	if kind == "inn" and not Valley.here(door.x):
		var far: bool = dark
		var host := person("mara" if far else "rowan", [], Vector3(4.4, 0, -1.4), -PI / 2, "w_stand", 1.)
		host.set_meta("host", true)
	for f in G.life.folk:
		if f.soul.size() and Vector2(f.door.x - door.x, f.door.z - door.z).length() < 3. and not f.guard and who.size() < (3 if kind != "inn" else 4):
			who.append(f)
	var spots := [[Vector3(-W + 1.75, 0, -D * .15 + .9), -2.3, "w_stand"], [Vector3(1.75, 0, -.6), -1.2, "w_fold"], [Vector3(-1.5, 0, 1.9), 2.6, "w_talk"]] if kind != "inn" else [[Vector3(-3.6, 0, 2.9), 2.6, "w_talk"], [Vector3(-3.2, 0, -.2), -1.6, "w_stand"], [Vector3(1.6, 0, -.3), .8, "w_fold"], [Vector3(1.3, 0, 3.6), -1.9, "w_talk"]]
	for k in who.size():
		var f: Folk = who[k]
		var s: Array = spots[k]
		var p := person(f.a.kind, f.soul, s[0], s[1], "w_sweep" if f.job == "w_sweep" and k == 1 else s[2], f.a.scale.x)
		p.kid = f.kid
		p.a.mat.set_shader_parameter("tint", f.a.mat.get_shader_parameter("tint"))
func person(k: String, soul: Array, p: Vector3, yw: float, job: String, s: float) -> Folk:
	var f := Folk.new().setup(k, position.x + p.x, position.z + p.z, yw, {"job": job, "soul": soul, "s": s})
	f.top_level = true
	f.home = Vector3(door.x, 0, door.z) # greetings go by the village they live in
	f.y0 = yw
	add_child(f)
	f.reset_physics_interpolation()
	folk.append(f)
	return f
func tick(dt: float):
	t += dt
	for f in folk:
		f.tick(dt)
	if fire:
		fire.light_energy = 2.5 + .35 * sin(t * 9.) + .25 * sin(t * 23. + 1.) + .2 * sin(t * 5.3)
	mood()
## No sky and no sun in here: only the fire, the candles and what comes through the window.
func mood():
	var G := Game.I
	var n: float = G.life.n if not dark else maxf(G.life.n, .75)
	G.sun.visible = false
	var e: Environment = G.env
	e.ambient_light_sky_contribution = 0
	e.ambient_light_color = Color("#c9b9a2").lerp(Color("#8d8f9c"), n)
	e.ambient_light_energy = lerpf(1.5, 1.15, n) * (.8 if dark else 1.)
	e.fog_density = 0
	e.fog_height_density = 0
	e.tonemap_exposure = 1.25
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#050506")
	RenderingServer.global_shader_parameter_set("fill", .42)
	RenderingServer.global_shader_parameter_set("dusk", 0.)
	win.light_energy = lerpf(2.6, .5, n)
	win.light_color = Color("#fff0d8").lerp(Color("#7f9fe0"), n)
	glass.albedo_color = Color("#e8eef2").lerp(Color("#101a30"), n)
	glass.emission = Color("#fff3dc").lerp(Color("#35507f"), n)
	glass.emission_energy_multiplier = lerpf(1.5, .5, n)
## Keep the hero between the walls.
func bound(b: Node3D):
	b.position.x = clampf(b.position.x, position.x - W + .35, position.x + W - .35)
	b.position.z = clampf(b.position.z, position.z - D + .35, position.z + D - .35)
	for f in folk:
		var v := Vector2(b.position.x - f.position.x, b.position.z - f.position.z)
		var l := v.length()
		if l < .72 and l > .001:
			b.position.x = f.position.x + v.x / l * .72
			b.position.z = f.position.z + v.y / l * .72
## How far back the camera can go before it touches a wall.
func room_for(f: Vector3, back: Vector3) -> float:
	var l := 2.7
	var a := f - position
	var lim := [[W - .3, W - .3], [2.85 if kind != "inn" else 3.2, -.3], [D - .3, D - .3]]
	for ax in 3:
		if back[ax] > .001:
			l = minf(l, (lim[ax][0] - a[ax]) / back[ax])
		elif back[ax] < -.001:
			l = minf(l, (a[ax] + lim[ax][1]) / -back[ax])
	return maxf(.35, l)
func keep_in(f: Vector3) -> Vector3:
	return Vector3(clampf(f.x, position.x - W + .4, position.x + W - .4), f.y, clampf(f.z, position.z - D + .4, position.z + D - .4))
