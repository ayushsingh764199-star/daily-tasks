class_name Caldera extends Node3D
## The Lava Caldera, the fourth land: Emberforge, three old bells, Ashen Falls and the Basalt Citadel. Loaded the first time somebody goes there.
static var I: Caldera
static var data := {}
const X := -4000.
const GATE := Vector3(X, 0, 178)
const HALL := Vector2(X, -300)
var land: Land
var ash: CPUParticles3D
var steam := [] # [particles, place]
var vent_t := 0.
var burn_t := 0.
static func here(x: float) -> bool:
	return x < -3000. and x > -5000.
static func town(p: Vector3) -> bool:
	return absf(p.x - X) < 56 and p.z > -24 and p.z < 100
static func open() -> Caldera:
	if is_instance_valid(I):
		return I
	I = Caldera.new()
	Game.I.add_child(I)
	return I
func _ready():
	name = "CalderaRealm"
	if data.is_empty():
		data = JSON.parse_string(FileAccess.get_file_as_string("res://game/caldera.json"))
		data.treesize = [6.46, 7.29, 6.38]
	land = Land.new()
	land.id = 2
	land.near_g = Game.land.near_g
	Lands.awake[2] = true
	add_child(land)
	land.open(data)
	I = self
	Lands.build(2)
	Power.thin(land)
	ash = puff(90, Vector3(17, 6, 17), .035, Color(1., .55, .22), 6.)
	ash.gravity = Vector3(.10, .12, .05)
	ash.direction = Vector3(.6, 1, .3)
	add_child(ash)
	for q in data.vents:
		var s := puff(22, Vector3(.5, .1, .5), 1.5, Color(.75, .72, .70, .20), 2.4)
		s.direction = Vector3.UP
		s.spread = 14.
		s.initial_velocity_min = 1.8
		s.initial_velocity_max = 3.2
		s.gravity = Vector3(.3, .2, .1)
		s.position = Vector3(q[0], Game.H(q[0], q[1]) + .2, q[1])
		s.emitting = false
		add_child(s)
		steam.append(s)
	for q in [[X, -37, 11.], [data.lakes[0][0], data.lakes[0][1], 24.], [data.lakes[1][0], data.lakes[1][1], 26.], [X + 14, -266, 22.], [X - 14, -266, 22.], [X, -334, 26.], [data.fall[0] + 8, data.fall[1], 24.], [X + 17.6, 3., 9.]]:
		var l := OmniLight3D.new()
		l.light_color = Color("#ff7a2c")
		l.light_energy = 1.5
		l.omni_range = q[2]
		l.position = Vector3(q[0], .8, q[1])
		l.distance_fade_enabled = true
		l.distance_fade_begin = 60.
		add_child(l)
	show_(false)
	people()
	if Game.I.state != "load":
		Game.I.places()
		Game.I.wilds.begin()
		Game.I.quests.all_start()
		if Game.I.boss == null and Game.I.state != "title": # the things of the story that lie in this land
			Game.I.setup.call_deferred()
static var soft: GradientTexture2D
static func puff(n: int, ext: Vector3, size: float, c: Color, life_: float) -> CPUParticles3D:
	if soft == null:
		var g := Gradient.new()
		g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
		soft = GradientTexture2D.new()
		soft.gradient = g
		soft.fill = GradientTexture2D.FILL_RADIAL
		soft.fill_from = Vector2(.5, .5)
		soft.fill_to = Vector2(.5, 0.)
		soft.width = 64
		soft.height = 64
	var p := CPUParticles3D.new()
	p.amount = n
	p.lifetime = life_
	p.preprocess = life_
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = ext
	p.initial_velocity_min = .2
	p.initial_velocity_max = .9
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var m := StandardMaterial3D.new()
	m.albedo_texture = soft
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	q.material = m
	p.mesh = q
	p.scale_amount_min = .6
	p.scale_amount_max = 1.5
	return p
func show_(on: bool):
	if visible == on and ash.emitting == on:
		return
	visible = on
	ash.emitting = on
	land.visible = on
	RenderingServer.global_shader_parameter_set("eye", Game.I.cam.global_position)
func follow(p: Vector3, all := false):
	land.follow(p, all)
	ash.position = p + Vector3(0, 3., 0)
	ash.visible = Game.I.home == null and not Game.I.cfg.gfx in ["Low", "Very low"]
## Lava burns, and the vents breathe: twelve seconds, and the last three of them are steam.
func _physics_process(dt: float):
	var G := Game.I
	var P := Game.P
	if not visible or P == null or not G.state in ["play", "cine"]:
		return
	vent_t = fmod(vent_t + dt, 12.)
	burn_t -= dt
	for i in steam.size():
		var s: CPUParticles3D = steam[i]
		var t := fmod(vent_t + i * 3.7, 12.)
		var near: bool = s.position.distance_squared_to(P.position) < 6400.
		s.emitting = near and t > 7.6 and t < 11.4
		if near and t > 9. and t < 11.6 and burn_t <= 0 and P.dead <= 0 and P.jy < 2. and Vector2(P.position.x - s.position.x, P.position.z - s.position.z).length() < 1.5:
			burn(.09, "Steam! Watch the vents. They hiss before they blow.")
	if P.dead <= 0 and burn_t <= 0 and P.jy < .5 and G.home == null and Game.wet(P.position.x, P.position.z) > .22:
		burn(.20, "Lava! Get back on the stone!")
		if P.mounted:
			P.unride()
		var o: Vector3 = P.get_meta("dry", P.position)
		P.position = Vector3(o.x, Game.H(o.x, o.z), o.z)
		P.set_meta("ok", P.position)
		P.settle()
		P.vel = Vector3.ZERO
		P.reset_physics_interpolation()
	elif P.jy < .1 and Game.H(P.position.x, P.position.z) > -.1:
		P.set_meta("dry", P.position)
func burn(part: float, t: String):
	var P := Game.P
	burn_t = 1.2
	if P.inv > 1.:
		return
	var d := maxi(1, roundi(Game.stat().hp * part))
	Game.fx.play("hurt")
	Game.fx.burst(P.position + Vector3.UP * .5, 34, "#ff8a3a", 4, 1.6, .14, .9, 4)
	Game.ui.num(P.position + Vector3.UP * 2.1, str(d), "#ff9a4a")
	Game.ui.hurt = .6
	Game.ui.say(t, 2.6)
	P.hp -= d
	if P.hp <= 0:
		P.hp = 1.
		P.hurt(9999., null, true)

# --- the people of Emberforge ---
const BODY := {"m": ["e00", "e04", "e06"], "f": ["e01", "e05", "e03"]}
const OLD := {"Nanna Quist": "e07", "Pell Durrow": "e02", "Jarl Fenn": "e02", "Hedda Kole": "e07", "Kettil Roe": "e06", "Joss Tarrant": "e04", "Liv Anders": "e05", "Ragna Voss": "e03", "Gunnar Wick": "e06"}
const PLACE := {"Kettil Roe": 4, "Hedda Kole": 4, "Joss Tarrant": 9, "Ivo Lund": 11, "Agda Brill": 13, "Nanna Quist": 19}
var first_ := 0
func people():
	var L := Game.life
	first_ = L.homes.size()
	for p in data.places:
		match p[0]:
			"lamp":
				Game.I.lamp(p[1], p[3], p[2], "#ff9a4a", .8, true)
				L.nodes.append(Vector3(p[1], 0, p[3]))
			"smoke": pass
			_:
				if p[0] == "inn4":
					while L.inns.size() < 4:
						L.inns.append(null)
					L.inns[3] = [Vector3(p[1], 0, p[3]), p[4]]
				L.homes.append([Vector3(p[1], 0, p[3]), p[4]])
	L.smoke(data.places.filter(func(q): return q[0] == "smoke").map(func(q): return Vector3(q[1], q[2], q[3])))
	for z in range(-18, 96, 9):
		L.nodes.append(Vector3(X, 0, z))
	Game.I.doors_.more(data.doors)
	var r := RandomNumberGenerator.new()
	r.seed = 41
	var n := {"m": 0, "f": 0}
	var free_ := range(L.homes.size() - first_).filter(func(i): return not i in PLACE.values())
	var i := 0
	for s in Ember.SOULS:
		var k: String = OLD.get(s[1], BODY[s[0]][n[s[0]] % 3])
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
	for s in Ember.KIDS:
		var f := L.add(["f17", "f16", "f18"][j], X + 1.2 + j * .9, 30. + j, j * 1.3, {"job": "kid", "walk": true, "kid": true, "soul": s, "s": [.66, .64, .62][j]})
		f.door = L.homes[first_ + j][0]
		j += 1
	j = 0
	for s in Ember.WATCH:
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
	for q in Ember.PEOPLE:
		var o := Folk.new().setup(q[0], q[1], q[2], q[3], {"job": q[4], "story": true})
		Game.I.add_child(o)
		o.soul = [{"sena": "f"}.get(q[0], "m"), Ember.TALK[q[0]].name, Ember.TALK[q[0]].job]
		o.door = o.position
		Game.I.folk[q[0]] = o
# --- the way there and back ---
static func roads():
	var G := Game.I
	if not G.props.any(func(p): return p.o.has("pass2")):
		G.prop(19.4, -10.2, "Ride to the Lava Caldera", func(_p): ride_over(), {"pass2": 1, "mark": false})
	if is_instance_valid(Valley.I) and not G.props.any(func(p): return p.o.has("pass3")):
		G.prop(Valley.GATE.x - 2.6, Valley.GATE.z + 3., "Ride to the Lava Caldera", func(_p): ride_over(), {"pass3": 1, "mark": false})
	if is_instance_valid(I) and not G.props.any(func(p): return p.o.has("back2")):
		G.prop(GATE.x + 2.6, GATE.z + 3., "Ride back to Hearthcross", func(_p): Valley.ride_back(), {"back2": 1, "mark": false})
		G.prop(GATE.x - 2.6, GATE.z + 3., "Ride to Cherry Blossom Valley", func(_p): Valley.ride_over(), {"back3": 1, "mark": false})
static func first_stone() -> int:
	return Game.data.shrines.size() - Last.SHRINES.size() - Ash.SHRINES.size() - Winter.SHRINES.size() - Marsh.SHRINES.size() - Sand.SHRINES.size() - Deep.SHRINES.size() - Ember.SHRINES.size()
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
		if not "film:caldera" in Game.S.met and not G.testing:
			Game.S.met.append("film:caldera")
			Film.run(Cinder.arrive(), func(): G.music(); Game.ui.tip("caldera"))
		else:
			G.music())
# --- the parts of the story that only this land knows ---
const SIGN := ["Wake", "Down", "Run"]
func setup(a: Dictionary):
	var G := Game.I
	match a.kind:
		"forge":
			G.prop(a.at[0][0], a.at[0][1], "Tell Brann to begin", func(p):
				G.unprop(p)
				G.P.unride()
				G.fight = {"w": 0, "t": 0., "gate": false, "at": Vector2(a.at[0][0] - 8, a.at[0][1]), "lv": a.level, "waves": a.waves}
				Game.fx.play("bell")
				G.voice(G.folk.brann, "Brann", "Right. I hit, you hit. Don’t let them near the fire.", false)
				Game.ui.toast("Protect the forge", "Three waves", 4)
				G.wave()
				G.music(), {"q": 1, "y": 2.6, "c": "#ff9a4a"})
		"bells":
			for i in 3:
				if not i in a.get("rung", []):
					G.prop(a.at[i][0] + 1., a.at[i][1] + 1., "Ring the %s bell" % ["river", "mine", "road"][i], ring.bind(i), {"q": 1, "y": 3., "c": "#ffb84a"})
	roads()
func ring(_p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	Game.fx.play("bell", [1., .8, 1.25][i])
	G.shake(.2)
	if S.prog.size() == i:
		S.prog.append(i)
		G.party.tell(["“Wake.” Far away, on the wall of the fortress, something lifts its head.", "“Down.” The ground hums under your feet, all the way to the river.", "“Run.” And with a sound like the end of the world, the drawbridge comes down."][i], 6)
		G.save()
		if S.prog.size() == 3:
			G.advance()
	elif i < S.prog.size():
		G.party.tell("That one has already answered.", 3)
	else:
		S.prog.clear()
		Game.fx.play("bad")
		G.party.tell("That was the wrong signal. The old shift comes to see who is ringing.", 5)
		for k in 3:
			var w := k * TAU / 3
			G.spawn("crawler" if k else "sentry", G.party.actor().position.x + sin(w) * 9., G.party.actor().position.z + cos(w) * 9., G.foe_level(28), true)
## Over the lava only by the bridges: which one comes first on the way there.
static func river(x: float) -> float:
	var L: Array = data.get("stream", [])
	for i in range(1, L.size()):
		if x <= L[i][0]:
			return lerpf(L[i - 1][1], L[i][1], clampf((x - L[i - 1][0]) / maxf(.1, L[i][0] - L[i - 1][0]), 0., 1.))
	return -40.
static func way(c: Array, p: Vector3) -> Array:
	if c.is_empty() or data.is_empty():
		return c
	var to: Vector3 = c[0]
	var on := absf(p.x - X) < 3. # already in line with the bridge
	var in_p := Vector2(p.x, p.z).distance_to(HALL) < 35. and p.z < -263.
	var in_t := Vector2(to.x, to.z).distance_to(HALL) < 35. and to.z < -263.
	if in_p and not in_t:
		c.push_front(Vector3(X, 0, -248. if on else -280.))
	elif in_t and not in_p and p.z < -52.:
		c.push_front(Vector3(X, 0, -284. if on and p.z < -240. else -244.))
	elif (p.z > river(p.x)) != (to.z > river(to.x)) and not (absf(p.x - X) < 5. and p.z < -22. and p.z > -52.):
		c.push_front(Vector3(X, 0, -23. if p.z > river(p.x) else -51.))
	elif (absf(p.x - X) < 5. and p.z < -22. and p.z > -52.) and absf(to.x - X) > 5.:
		c.push_front(Vector3(X, 0, -52.6 if to.z < river(to.x) else -21.4))
	return c
