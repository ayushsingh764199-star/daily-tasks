class_name Frost extends Node3D
## Frost Peaks, the eighth land: Snowwatch, the ship in the Frozen Mirror, three ward stones, the Silent Pass and the Silent Maw. Loaded the first time somebody goes there.
static var I: Frost
static var data := {}
const X := -12000.
const GATE := Vector3(X, 0, 178)
const HALL := Vector2(X, -300)
var land: Land
var flakes: CPUParticles3D
var drift: CPUParticles3D # snow that the wind lifts off the ground
var ring_: MeshInstance3D # how far the hero can be heard
var heard := 0. # 0: he has heard nothing. 1: he has
var quiet_ := 0. # the loudness of the hero, smoothed
var gust := 0. # seconds of wind left: it covers every sound
var gust_t := 6.
var times := 0
var told := 0
static func here(x: float) -> bool:
	return x < -11000. and x > -13000.
static func town(p: Vector3) -> bool:
	return absf(p.x - X) < 56 and p.z > -38 and p.z < 105
static func open() -> Frost:
	if is_instance_valid(I):
		return I
	I = Frost.new()
	Game.I.add_child(I)
	return I
func _ready():
	name = "FrostRealm"
	if data.is_empty():
		data = JSON.parse_string(FileAccess.get_file_as_string("res://game/frost.json"))
		data.treesize = [13.66, 5.66, 7.6]
	land = Land.new()
	land.id = 6
	land.near_g = Game.land.near_g
	Lands.awake[6] = true
	add_child(land)
	land.open(data)
	I = self
	Lands.build(6)
	Power.thin(land)
	flakes = Caldera.puff(170, Vector3(15, 6, 15), .055, Color(1.1, 1.15, 1.25, .95), 5.)
	flakes.direction = Vector3(.35, -1, .15)
	flakes.initial_velocity_min = .9
	flakes.initial_velocity_max = 1.7
	flakes.gravity = Vector3(.05, -.10, 0)
	add_child(flakes)
	drift = Caldera.puff(18, Vector3(17, .5, 17), 6., Color(.90, .95, 1., .075), 6.)
	drift.direction = Vector3(1, .03, .3)
	drift.initial_velocity_min = 1.6
	drift.initial_velocity_max = 3.
	drift.gravity = Vector3.ZERO
	add_child(drift)
	ring_ = ring("#8ad8ff")
	ring_.visible = false
	add_child(ring_)
	for p in data.places:
		if p[0] == "glow":
			lamp_(p[1], p[2], p[3], "#7ad0ff", 2.4, 11.)
	for q in [[X, 9., -323., "#a8d8ff", 1.8, 19.], [X + 12, 8., -312., "#8ac0ff", 1.1, 14.], [X - 12, 8., -312., "#8ac0ff", 1.1, 14.], [X, 13., -300., "#d8ecff", 1.3, 24.], [X, 6., -274., "#ffc890", 1.0, 11.]]:
		lamp_(q[0], q[1], q[2], q[3], q[4], q[5])
	for w in data.wards:
		lamp_(w[0] + sin(w[2]) * 1.8, Game.H(w[0], w[1]) + 3., w[1] + cos(w[2]) * 1.8, "#8ad8ff", 1.6, 8.)
	show_(false)
	people()
	if Game.I.state != "load":
		Game.I.places()
		Game.I.wilds.begin()
		Game.I.quests.all_start()
		if Game.I.boss == null and Game.I.state != "title": # the things of the story that lie in this land
			Game.I.setup.call_deferred()
func show_(on: bool):
	if visible == on and flakes.emitting == on:
		return
	visible = on
	flakes.emitting = on
	drift.emitting = on
	if not on:
		ring_.visible = false
	land.visible = on
	RenderingServer.global_shader_parameter_set("eye", Game.I.cam.global_position)
func follow(p: Vector3, all := false):
	land.follow(p, all)
	flakes.position = p + Vector3(-2, 5., 0)
	drift.position = p + Vector3(-4, .5, 0)
	var small: bool = Game.I.cfg.gfx in ["Low", "Very low"]
	flakes.visible = Game.I.home == null and Game.I.cfg.gfx != "Very low"
	drift.visible = Game.I.home == null and not small
static func lamp_(x: float, y: float, z: float, c: String, e: float, rr: float):
	var l := OmniLight3D.new()
	l.light_color = Color(c)
	l.light_energy = e
	l.omni_range = rr
	l.position = Vector3(x, y, z)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.
	I.add_child(l) if is_instance_valid(I) else null
## --- the noise of a hero
## 0 is silence, 1 is a blow with a sword. Creeping and slow steps stay under .22, and that is what he cannot hear.
static func noise(P) -> float:
	if P.dead > 0:
		return 0.
	if not P.move.is_empty() or P.air:
		return 1.
	if P.dodge > 0.:
		return .85
	var n: float = clampf(P.speed / 6.2, 0., 1.)
	return n * .5 if P.crouch else n
## A flat ring on the ground, one metre wide in every direction. Scale it to show how far something is heard.
static func ring(c: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	q.orientation = PlaneMesh.FACE_Y
	m.mesh = q
	var g := ShaderMaterial.new()
	g.shader = Shader.new()
	g.shader.code = "shader_type spatial;render_mode unshaded,blend_mix,depth_draw_never,shadows_disabled,fog_disabled,cull_disabled;uniform vec4 col:source_color;void vertex(){vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.);v.xyz*=.975;POSITION=PROJECTION_MATRIX*v;}void fragment(){vec2 p=UV*2.-1.;float r=length(p);float e=smoothstep(.90,.95,r)*smoothstep(1.,.97,r);float w=smoothstep(.06,.0,abs(fract(r*3.-TIME*.8)-.5)-.42)*.0;ALBEDO=col.rgb;ALPHA=(e*.85+w+.10*smoothstep(.2,1.,r)*step(r,1.))*col.a;}"
	g.set_shader_parameter("col", Color(c))
	m.material_override = g
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
## Is the hero in the Silent Pass while the story wants him to be quiet there?
func hushed() -> bool:
	var P := Game.P
	return Game.I.q().kind == "hush" and absf(P.position.x - X) < 14. and P.position.z < -184. and P.position.z > -256. and Game.I.home == null
func covered(p: Vector3) -> bool:
	return data.cover.any(func(c): return Vector2(p.x - c[0], p.z - c[1]).length() < 2.9)
func _physics_process(dt: float):
	var G := Game.I
	var P := Game.P
	if not visible or P == null or G.state != "play" and G.state != "boss" or G.home:
		if ring_:
			ring_.visible = false
		return
	var n := noise(P)
	quiet_ = lerpf(quiet_, n, 1. - exp(-(10. if n > quiet_ else 3.) * dt))
	var in_ := hushed()
	var fight: bool = is_instance_valid(G.boss) and G.boss is Abaddon and not G.boss.over
	ring_.visible = in_ or fight
	if ring_.visible:
		ring_.position = Vector3(P.position.x, Game.H(P.position.x, P.position.z) + .05, P.position.z)
		var s := .9 + 6.5 * quiet_
		ring_.scale = Vector3(s, 1, s)
		var c := Color("#8ad8ff").lerp(Color("#ff5a4a"), smoothstep(.2, .55, quiet_))
		c.a = .55 + .35 * quiet_
		ring_.material_override.set_shader_parameter("col", c)
	if in_:
		pass_(dt)
	else:
		heard = maxf(0., heard - dt * .3)
		gust = 0.
## The Silent Pass. Noise fills him up; stones and the wind hide it. When he has heard enough, the snow comes down.
func pass_(dt: float):
	var G := Game.I
	var P := Game.P
	if told == 0:
		told = 1
		Game.ui.say("The ring is how far you can be heard. Keep it blue. Creep, hide behind the stones, or run while the wind howls.", 6.5)
	gust_t -= dt
	gust = maxf(0., gust - dt)
	if gust_t <= 0.:
		gust_t = randf_range(10., 13.)
		gust = 3.8
		Game.fx.play("whisper", .45)
		Game.ui.say("The wind howls. Run now!", 2.2)
	if gust > 0. and randf() < dt * 30.:
		Game.fx.burst(P.position + Vector3(randf_range(-7, 7), randf_range(.3, 3.), randf_range(-7, 7)), 5, "#eaf4ff", 7, .3, .18, .8, 0)
	var hide_ := covered(P.position)
	if quiet_ > .24 and gust <= 0.:
		heard += (quiet_ - .1) * dt * (.55 if hide_ else 1.05)
	else:
		heard = maxf(0., heard - dt * (.55 if hide_ else .28))
	if told == 1 and P.position.z < -220.:
		told = 2
		Game.fx.play("roar", .5)
		G.shake(.35)
		G.party.tell("(High up, something enormous stops breathing, so that it can hear better.)", 5)
	if heard >= 1.:
		heard = .3
		times += 1
		G.party.tell(["(A head turns, up in the dark.)", "(Snow begins to slide.)", "(He has heard you.)"][times % 3], 3)
		Game.fx.play("roar", .7)
		slide(P.position)
		if times % 2 == 0:
			ambush(["wail", "wail"], 52)
	if P.position.z < float(G.q().at[1][1]) + 2.:
		G.party.shout("Out of the Silent Pass", "He does not know that you are here" if times == 0 else "He knows that you are here", 4)
		G.advance()
func slide(p: Vector3):
	for i in 3:
		var c := p + Vector3([0., -3.4, 3.2][i], 0, [0., 2.6, -2.8][i])
		var d: float = Game.stat().hp * .16
		Game.fx.warn(0, c.x, c.z, 3., 0, 1.35 + .18 * i, 1., func():
			Game.fx.play("slam", .9)
			Game.I.shake(.4)
			for k in 3:
				Game.fx.burst(Vector3(c.x, Game.H(c.x, c.z) + 3. - k, c.z), 36, "#f0f6ff", 6, -1., .34, 1., 3)
			Game.I.blow(0, c.x, c.z, 3., 0, 1, d, c, true), "#ff5a4a")

# --- the people of Reedhaven ---
const BODY := {"m": ["w00", "w04", "w06", "w02"], "f": ["w01", "w05", "w03", "w07"]}
const OLD := {"Gudrun Myhre": "w07", "Mikkel Dahl": "w02", "Rolf Eng": "w02", "Magnus Hjort": "w02", "Ingeborg Sæther": "w07", "Oda Brekke": "w07", "Fredrik Solli": "w02", "Unn Dalgaard": "w01", "Solveig Hammer": "w05", "Halfdan Moe": "w06"}
const PLACE := {"Marit Sölvberg": 4, "Einar Strand": 3, "Fredrik Solli": 18, "Vigdis Berg": 7, "Magda Rust": 9}
var first_ := 0
func people():
	var L := Game.life
	first_ = L.homes.size()
	for p in data.places:
		match p[0]:
			"lamp":
				Game.I.lamp(p[1], p[3], p[2], "#ffb870", 1.05, true)
				L.nodes.append(Vector3(p[1], 0, p[3]))
			"smoke", "glow": pass
			_:
				if p[0] == "inn8":
					while L.inns.size() < 8:
						L.inns.append(null)
					L.inns[7] = [Vector3(p[1], 0, p[3]), p[4]]
				L.homes.append([Vector3(p[1], 0, p[3]), p[4]])
	L.smoke(data.places.filter(func(q): return q[0] == "smoke").map(func(q): return Vector3(q[1], q[2], q[3])))
	for z in range(-36, 96, 9):
		L.nodes.append(Vector3(X, 0, z))
	Game.I.doors_.more(data.doors)
	var r := RandomNumberGenerator.new()
	r.seed = 97
	var n := {"m": 0, "f": 0}
	var free_ := range(L.homes.size() - first_).filter(func(i): return not i in PLACE.values())
	var i := 0
	for s in Winter.SOULS:
		var k: String = OLD.get(s[1], BODY[s[0]][n[s[0]] % 4])
		n[s[0]] += 1
		var h: int = PLACE.get(s[1], free_[i % free_.size()])
		if not PLACE.has(s[1]):
			i += 1
		var d: Array = L.homes[first_ + h]
		var walks: bool = i > free_.size() - 1 and not PLACE.has(s[1])
		var q: float = d[1] + r.randf_range(-.6, .6)
		var p: Vector3 = d[0] + Vector3(sin(q), 0, cos(q)) * r.randf_range(1.9, 3.)
		if walks:
			p = L.nodes[-1 - (i * 3) % 12] + Vector3(r.randf_range(-1.5, 1.5), 0, 1)
		var o := {"job": "walk" if walks else ["w_sweep", "w_hammer", "w_draw", "w_stand", "w_talk", "w_carry"][(i + h) % 6], "soul": s, "s": r.randf_range(.94, 1.03), "tint": Color.from_hsv(r.randf(), r.randf_range(0, .10), r.randf_range(.82, 1.06))}
		if walks:
			o.walk = true
		var f := L.add(k, p.x, p.z, d[1] + r.randf_range(-.8, .8), o)
		f.door = d[0]
	var j := 0
	for s in Winter.KIDS:
		var f := L.add(["f17", "f16", "f18"][j], X + 1.2 + j * .9, 30. + j, j * 1.3, {"job": "kid", "walk": true, "kid": true, "soul": s, "s": [.66, .64, .62][j]})
		f.door = L.homes[first_ + j][0]
		j += 1
	j = 0
	for s in Winter.WATCH:
		var f := L.add("f12", X + [-2.4, 2.4][j], 98., 0., {"job": "w_stand", "guard": true, "soul": s, "s": 1.02})
		f.guard = true
		f.door = L.homes[first_][0]
		j += 1
	for f in L.folk:
		if here(f.home.x) and not f.has_meta("late"):
			f.set_meta("late", r.randf())
			Game.I.push_out(f, .5)
			f.position.y = Game.H(f.position.x, f.position.z)
			f.reset_physics_interpolation()
	for q in Winter.PEOPLE:
		var o := Folk.new().setup(q[0], q[1], q[2], q[3], {"job": q[4], "story": true})
		Game.I.add_child(o)
		o.soul = [{"inga": "f"}.get(q[0], "m"), Winter.TALK[q[0]].name, Winter.TALK[q[0]].job]
		o.door = o.position
		Game.I.folk[q[0]] = o
# --- the way there and back ---
static func roads():
	var G := Game.I
	if not G.props.any(func(p): return p.o.has("passA")):
		G.prop(30.6, -7.6, "Ride to Frost Peaks", func(_p): ride_over(), {"passA": 1, "mark": false})
	if is_instance_valid(Swamp.I) and not G.props.any(func(p): return p.o.has("passB")):
		G.prop(Swamp.GATE.x, Swamp.GATE.z + 6., "Ride to Frost Peaks", func(_p): ride_over(), {"passB": 1, "mark": false})
	if is_instance_valid(I) and not G.props.any(func(p): return p.o.has("backA")):
		G.prop(GATE.x + 2.6, GATE.z + 3., "Ride back to Hearthcross", func(_p): Valley.ride_back(), {"backA": 1, "mark": false})
		G.prop(GATE.x - 2.6, GATE.z + 3., "Ride to Blackwater Swamp", func(_p): Swamp.ride_over(), {"backB": 1, "mark": false})
static func first_stone() -> int:
	return Game.data.shrines.size() - Last.SHRINES.size() - Ash.SHRINES.size() - Winter.SHRINES.size()
static func ride_over():
	var G := Game.I
	Game.fx.play("ui", 1.6)
	Game.ui.fade_in(func():
		open()
		if not first_stone() in Game.S.lit:
			Game.S.lit.append(first_stone())
			Game.S.altar = first_stone()
		G.go_to(GATE + Vector3(0, 0, -6), PI)
		G.wilds.begin()
		G.setup()
		if not "film:frost" in Game.S.met and not G.testing:
			Game.S.met.append("film:frost")
			Film.run(Hush.arrive(), func(): G.music(); Game.ui.tip("frost"))
		else:
			G.music())
# --- the parts of the story that only this land knows ---
const PRINTS := ["As wide as a cartwheel. All the weight is on the outside of the left front foot. It has been broken, and nobody has set it.", "The snow round this one is melted. He stood here for a long time. In front of it, in a straight line, are the lights of the village.", "Four prints, very deep, side by side. He lay down here. And next to them, neat and small, two hollows, as if somebody in a long coat had been sitting beside him."]
const ECHOES := ["A child, out of breath, laughing: ‘Abba! Wait for me!’ And something very heavy, slowing down, to wait.", "A whole class, singing about a fox. And behind them, always off the beat, a tail.", "A tall, polite voice, very close: ‘You hear that? That is somebody coming for them.’ And a small silver sound, like a tear being taken out of a bell."]
const RINGS := ["Wake the stone with one ring", "Wake the stone with two rings", "Wake the stone with three rings"]
const NOTES := ["A note so low that you feel it in your boots.", "A second note, on top of the first. The snow on the branches trembles, and stays.", "Three notes. For a moment it sounds like people."]
func left(i: int) -> bool:
	return not i in Game.S.prog and not float(i) in Game.S.prog
func setup(a: Dictionary):
	var G := Game.I
	match a.kind:
		"tracks":
			for i in 3:
				if left(i):
					G.prop(a.at[i][0], a.at[i][1], "Read the print", print_.bind(i), {"q": 1, "y": 1.6, "c": "#a8e0ff", "node": paw()})
		"echoes":
			for i in 3:
				if left(i):
					G.prop(a.at[i][0], a.at[i][1], "Take the echo crystal", echo_.bind(i), {"q": 1, "y": 2.2, "c": "#8ad8ff", "node": shard()})
		"wards":
			for i in 3:
				if left(i):
					G.prop(a.at[i][0], a.at[i][1], RINGS[i], ward_.bind(i), {"q": 1, "y": 3.2, "c": "#8ad8ff"})
	roads()
## One paw print of his: a pad and four toes, pressed into the snow.
static func paw() -> Node3D:
	var n := Node3D.new()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#5a6a7c")
	m.roughness = 1.
	for q in [[0., 0., .95, .75], [-.85, -.95, .30, .42], [-.30, -1.25, .32, .46], [.32, -1.25, .32, .46], [.88, -.92, .30, .42]]:
		var c := CylinderMesh.new()
		c.top_radius = 1.
		c.bottom_radius = 1.
		c.height = .05
		c.radial_segments = 18
		c.rings = 1
		var o := Game.I.shape(c, m, Vector3(q[0], .04, q[1]))
		o.scale = Vector3(q[2], 1, q[3])
		n.add_child(o)
	return n
static func shard() -> Node3D:
	var n := Node3D.new()
	for j in 4:
		var c := CylinderMesh.new()
		c.top_radius = .02
		c.bottom_radius = [.20, .12, .11, .10][j]
		c.height = [1.3, .8, .7, .6][j]
		c.radial_segments = 6
		c.rings = 1
		var w := j * 2.1
		var o := Game.I.shape(c, Boss.glow("#7ad0f0", 1.6), Vector3(sin(w) * .22 * float(j > 0), c.height * .45, cos(w) * .22 * float(j > 0)))
		o.rotation = Vector3(cos(w) * .35, 0, -sin(w) * .35) * float(j > 0)
		n.add_child(o)
	return n
func ambush(l: Array, lv: int):
	var G := Game.I
	var c: Vector3 = G.party.actor().position
	for k in l.size():
		var w := k * TAU / l.size() + .6
		var x := c.x + sin(w) * 7.
		var z := c.z + cos(w) * 7.
		Game.fx.burst(Vector3(x, Game.H(x, z) + .5, z), 24, "#d8f0ff", 3, 2.4, .2, 1., 3)
		G.spawn(l[k], x, z, G.foe_level(lv), true)
func print_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	S.prog.append(i)
	Game.fx.play("whisper", .8)
	G.party.tell(PRINTS[mini(S.prog.size() - 1, 2)], 8)
	ambush([["hound", "hound"], ["hound", "wail"], ["hound", "hound", "hound"]][S.prog.size() - 1], 50)
	G.save()
	if S.prog.size() >= 3:
		G.party.shout("He walks round the village", "Every night. And he never comes in", 4)
		G.advance()
func echo_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	S.prog.append(i)
	Game.fx.play("gem", .8)
	G.party.tell(ECHOES[mini(S.prog.size() - 1, 2)], 8)
	ambush([["wail", "wail"], ["rime", "wail"], ["wail", "rime", "wail"]][S.prog.size() - 1], 51)
	G.save()
	if S.prog.size() >= 3:
		G.party.shout("Three echo crystals", "They have kept everything that they ever heard", 4)
		G.advance()
func ward_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	if i != S.prog.size(): # you do not wake a mountain by shouting at it
		Game.fx.play("bad")
		G.party.tell("Too loud. The stone shudders, and goes dark, and so do the others. ‘Begin with the quietest,’ he said.", 5)
		S.prog = []
		ambush([["rime", "wail"], ["rime", "hound", "wail"]][mini(i, 2) - 1] if i > 0 else ["wail", "wail"], 52)
		G.save()
		G.setup.call_deferred()
		return
	G.unprop(p)
	S.prog.append(i)
	Game.fx.play("ward", [.6, .8, 1.][i])
	Game.fx.burst(p.pos + Vector3.UP * 2.4 if p.has("pos") else Game.P.position + Vector3.UP * 2., 50, "#8ad8ff", 5, 1.8, .16, 1.2, 1)
	G.party.tell(NOTES[i], 5)
	G.save()
	if S.prog.size() >= 3:
		G.party.shout("The three wards are awake", "Bjorne has lifted the gate. The pass is open", 4)
		G.advance()
