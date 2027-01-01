class_name Fauna extends Node3D
## The animals of the eight lands of the story, as the kit names them: hares, ravens and the Wraith-Stag, cranes and foxes and koi, ember salamanders, desert foxes, frogs, herons and the Reedback, ibex and snow leopards, ashwing ravens.
## Nobody has to fight them. The lands beside the story have their own (PETS in their books).
## kind, place, size, colour over the coat, light at the edge ("#rrggbb:strength" or ""), what it is
const LIST := [
	[["hare", 58., 84., 1., "", "", ""], ["hare", -86., 44., .95, "", "", ""], ["hare", 96., 66., 1.05, "", "", ""], ["hare", -64., 92., .9, "", "", ""], ["hare", 150., 20., 1., "", "", ""], ["crane", 126., 150., 1., "", "", ""], ["crane", -40., 184., .95, "", "", ""],
		["vulture", 26., -164., .5, "#3a3c48", "", "raven"], ["vulture", -34., -190., .46, "#3a3c48", "", "raven"], ["vulture", 90., -226., .5, "#3a3c48", "", "raven"], ["vulture", -12., -88., .46, "#3a3c48", "", "raven"], ["deer", -112., -214., 1.35, "#b8dcff*3.2", "#bfe4ff:1.4", "ghost"], ["deer", 74., -250., 1.35, "#b8dcff*3.2", "#bfe4ff:1.4", "ghost"]],
	[["crane", -2114., -22., 1., "", "", ""], ["crane", -2110., 8., .94, "", "", ""], ["crane", -1912., -86., 1., "", "", ""], ["crane", -1880., -122., .92, "", "", ""], ["crane", -2078., -174., 1., "", "", ""], ["redfox", -2060., 66., 1., "", "", ""], ["redfox", -1944., 92., .9, "", "", ""], ["redfox", -2030., -150., .95, "", "", ""]],
	[["lizard", -3962., -106., 1.5, "#ff7a48", "#ff5a1e:1.3", ""], ["lizard", -4030., 112., 1.3, "#ff7a48", "#ff5a1e:1.3", ""], ["lizard", -3958., 124., 1.6, "#ff7a48", "#ff5a1e:1.3", ""], ["lizard", -4066., -40., 1.4, "#ff7a48", "#ff5a1e:1.3", ""], ["lizard", -3920., 30., 1.2, "#8a8078", "", ""], ["lizard", -4090., 70., 1.2, "#8a8078", "", ""], ["gull", -3984., 62., 1.2, "#5a5458", "", ""], ["gull", -4012., -74., 1.1, "#5a5458", "", ""]],
	[["lizard", -6054., 96., 1.1, "#b8d8ff", "#8ac8ff:.8", ""], ["lizard", -5944., 60., 1.0, "#b8d8ff", "#8ac8ff:.8", ""], ["lizard", -6040., -96., 1.1, "#b8d8ff", "#8ac8ff:.8", ""]],
	[["redfox", -8048., 84., .8, "#ffeccc*1.5", "", ""], ["redfox", -7930., 66., .78, "#ffeccc*1.5", "", ""], ["redfox", -8070., -90., .8, "#ffeccc*1.5", "", ""], ["lizard", -7976., 74., 1.1, "#e8c890", "", ""], ["lizard", -8036., -40., 1.2, "#e8c890", "", ""], ["vulture", -7950., -70., .6, "#b89068", "", ""], ["vulture", -8090., 30., .6, "#b89068", "", ""]],
	[["frog", -9990., 62., 1.5, "", "", ""], ["frog", -10012., 30., 1.3, "", "", ""], ["frog", -9968., -4., 1.5, "", "", ""], ["frog", -10040., 74., 1.4, "", "", ""], ["frog", -9950., 84., 1.5, "", "", ""], ["crane", -9930., 44., .95, "#8a98a8", "", ""], ["crane", -10074., 26., .95, "#8a98a8", "", ""], ["crane", -10060., -96., 1., "#8a98a8", "", ""], ["croc", -10092., 96., 2.7, "#7a9a5a", "", "reed"]],
	[["ibex", -12070., 88., 1., "", "", ""], ["ibex", -12078., 92., .9, "", "", ""], ["ibex", -12066., 97., .62, "", "", ""], ["ibex", -11910., -60., 1.05, "", "", ""], ["leopard", -12130., -140., 1.05, "#f0f2ff*9", "", ""], ["leopard", -11880., 60., 1., "#f0f2ff*9", "", ""], ["gull", -12010., 74., 1.3, "#c8d0e0", "", ""], ["hare", -12036., -70., 1.1, "#e0ecff*2.6", "", ""], ["hare", -11960., 90., 1.1, "#e0ecff*2.6", "", ""]],
	[["vulture", -13984., 84., .52, "#34343c", "#ff7a3a:.8", "raven"], ["vulture", -14040., 60., .5, "#34343c", "#ff7a3a:.8", "raven"], ["vulture", -13950., -30., .55, "#34343c", "#ff7a3a:.8", "raven"], ["vulture", -14070., -90., .5, "#34343c", "#ff7a3a:.8", "raven"], ["vulture", -13930., 110., .5, "#34343c", "#ff7a3a:.8", "raven"]]]
## Fish under the water: land, place, how wide they swim, how many, two colours, size.
const FISH := [[1, -2128., -6., 9., 9, "#ff7a2a", "#fff0e0", .66], [1, -1896., -104., 10., 9, "#ff7a2a", "#fff0e0", .66], [1, -2076., -196., 8., 7, "#ff7a2a", "#fff0e0", .66]]
var land := 0
var all: Array[Beast] = []
var shoals := []
var t := 0.
static func add(i: int) -> Fauna:
	var f := Fauna.new()
	f.land = i
	f.name = "Fauna%d" % i
	Game.I.add_child(f)
	return f
## Dry, even ground near the place that the list gives.
static func dry(p: Vector3) -> Vector3:
	for k in 90:
		var r := .55 * sqrt(float(k)) * 2.
		var q := p + Vector3(sin(k * 2.4) * r, 0, cos(k * 2.4) * r)
		if Game.wet(q.x, q.z) < .03 and absf(Game.H(q.x + .8, q.z) - Game.H(q.x - .8, q.z)) < .8 and absf(Game.H(q.x, q.z + .8) - Game.H(q.x, q.z - .8)) < .8 and Walls.push(q, .8).distance_to(q) < .05:
			return q
	return p
func _ready():
	for q in LIST[land] if land < LIST.size() else []:
		var b := Beast.new().setup(q[0], dry(Vector3(q[1], 0, q[2])), q[3])
		add_child(b)
		b.set_meta("what", q[6])
		for m in b.a.mats:
			if q[4] != "":
				var k := float(q[4].get_slice("*", 1)) if "*" in q[4] else 1. # more than one: a light coat over a dark one
				var w := Color(q[4].get_slice("*", 0))
				m.set_shader_parameter("tint", Color(w.r * k, w.g * k, w.b * k))
			if q[5] != "":
				var c := Color(q[5].get_slice(":", 0)).srgb_to_linear()
				m.set_shader_parameter("edge", Vector4(c.r, c.g, c.b, float(q[5].get_slice(":", 1))))
		if q[6] == "reed":
			reeds(b)
		all.append(b)
	for s in FISH:
		if s[0] == land:
			shoal(s)
## The Reedback carries a piece of the swamp on his back. He has not moved since the theatre sank.
func reeds(b: Beast):
	b.hold = true
	var m := load("res://mat/reed.tres")
	for k in 26:
		var c := CylinderMesh.new()
		c.top_radius = .002
		c.bottom_radius = .010
		c.height = .26 + .16 * fmod(k * .618, 1.)
		c.radial_segments = 4
		c.rings = 1
		var n: MeshInstance3D = Game.I.shape(c, m, Vector3(.13 * sin(k * 2.4) * (1. - .02 * k), .50 + c.height * .4, -.42 + .034 * k))
		n.rotation = Vector3(.14 * sin(k * 1.7), 0, .2 * cos(k * 2.9))
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.a.add_child(n)
static func fish_mesh(a: String, c: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prof := [[.50, .0, .0], [.40, .055, .075], [.18, .085, .125], [-.08, .070, .110], [-.28, .030, .050], [-.34, .018, .040], [-.52, .004, .13]]
	for i in prof.size() - 1:
		for k in 8:
			for v in [[i, k], [i + 1, k], [i, k + 1], [i, k + 1], [i + 1, k], [i + 1, k + 1]]:
				var q: Array = prof[v[0]]
				var w: float = v[1] / 8. * TAU
				var patch: bool = cos(w) > -.3 and not v[0] in [3, 5]
				st.set_color(Color(a if patch else c))
				st.set_normal(Vector3(sin(w), cos(w), 0))
				st.add_vertex(Vector3(sin(w) * q[1], cos(w) * q[2], q[0]))
	st.index()
	return st.commit()
func shoal(s: Array):
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = fish_mesh(s[5], s[6])
	mm.instance_count = s[4]
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end = 46.
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = .35
	n.material_override = m
	n.custom_aabb = AABB(Vector3(-s[3] - 1., -2., -s[3] - 1.), Vector3(2. * s[3] + 2., 4., 2. * s[3] + 2.))
	n.position = Vector3(s[1], 0, s[2])
	add_child(n)
	shoals.append([mm, s, n])
func _process(dt: float):
	var g := Game.I
	visible = Lands.now() == land and g.home == null and g.deep == null
	if not visible or g.state != "play":
		return
	t += dt
	var P := Game.P
	for b in all:
		var what: String = b.get_meta("what")
		if what == "ghost": # he is only there at night, and never near
			var d := b.position.distance_to(P.position)
			b.hide = Game.life.n < .55 or d < 9.
			if b.hide and b.a.visible and d < 9.:
				Game.fx.burst(b.position + Vector3.UP * 1.2, 40, "#d8f0ff", 1.6, 1.6, .08, 1.4, -.6)
				b.position = dry(b.home + Vector3(randf_range(-26, 26), 0, randf_range(-26, 26)))
				b.reset_physics_interpolation()
		b.tick(dt)
	for q in shoals:
		var s: Array = q[1]
		if Vector2(P.position.x - s[1], P.position.z - s[2]).length() > s[3] + 46.:
			continue
		for k in int(s[4]):
			var w := t * (.16 + .03 * (k % 3)) * (1. if k % 2 else -1.) + k * 2.4
			var r: float = s[3] * (.35 + .6 * fmod(k * .618, 1.)) + .7 * sin(t * .5 + k)
			var p := Vector3(sin(w) * r, 0, cos(w) * r)
			var deep := Game.wet(s[1] + p.x, s[2] + p.z)
			p.y = Game.H(s[1] + p.x, s[2] + p.z) + maxf(.12, deep - .012 + .012 * sin(t * .9 + k * 1.9))
			var yaw := w + (PI / 2. if k % 2 else -PI / 2.) + .25 * sin(t * 5. + k)
			q[0].set_instance_transform(k, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s[7] * (.8 + .4 * fmod(k * .37, 1.)) * (1. if deep > .2 else .001)), p))
