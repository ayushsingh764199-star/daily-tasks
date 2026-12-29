class_name Underworld extends Node3D
## The Crystal Underworld, the fifth land: Prismhold on its terraces, the gorge, three lift engines, three galleries, Prismwater and the Hanging Labyrinth. Loaded the first time somebody goes there.
static var I: Underworld
static var data := {}
const X := -6000.
const GATE := Vector3(X, 0, 178)
const HALL := Vector2(X, -300)
var land: Land
var dust: CPUParticles3D
var stone_t := 20.
static func here(x: float) -> bool:
	return x < -5000. and x > -7000.
static func town(p: Vector3) -> bool:
	return absf(p.x - X) < 60 and p.z > -44 and p.z < 100
static func open() -> Underworld:
	if is_instance_valid(I):
		return I
	I = Underworld.new()
	Game.I.add_child(I)
	return I
func _ready():
	name = "UnderRealm"
	if data.is_empty():
		data = JSON.parse_string(FileAccess.get_file_as_string("res://game/under.json"))
		data.treesize = [5.79, 4.59, 5.7]
	land = Land.new()
	land.id = 3
	land.near_g = Game.land.near_g
	Lands.awake[3] = true
	add_child(land)
	land.open(data)
	I = self
	Lands.build(3)
	Power.thin(land)
	dust = Caldera.puff(70, Vector3(15, 6, 15), .030, Color(.80, .74, 1., .8), 7.)
	dust.gravity = Vector3(.02, -.03, .01)
	dust.direction = Vector3(.3, .3, .2)
	add_child(dust)
	for q in [[X, 36, 24., "#7cc4ff", 1.7], [data.lakes[0][0], data.lakes[0][1], 26., "#6ab0ff", 1.3], [data.lakes[1][0], data.lakes[1][1], 28., "#6ab0ff", 1.3], [data.lakes[2][0], data.lakes[2][1], 28., "#8a7aff", 1.3], [data.lakes[3][0], data.lakes[3][1], 30., "#8a7aff", 1.3], [X, -58, 15., "#6ab0ff", 1.], [X, -214, 24., "#a07aff", 1.6], [X + 16, -300, 22., "#a06aff", 1.6], [X - 16, -300, 22., "#a06aff", 1.6], [X, -322, 22., "#e07ab8", 1.3], [X + 17, 1., 12., "#ffd090", 1.4]]:
		var l := OmniLight3D.new()
		l.light_color = Color(q[3])
		l.light_energy = q[4]
		l.omni_range = q[2]
		l.position = Vector3(q[0], Game.H(q[0], q[1]) + 3.4, q[1])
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
func show_(on: bool):
	if visible == on and dust.emitting == on:
		return
	visible = on
	dust.emitting = on
	land.visible = on
	RenderingServer.global_shader_parameter_set("eye", Game.I.cam.global_position)
func follow(p: Vector3, all := false):
	land.follow(p, all)
	dust.position = p + Vector3(0, 3., 0)
	dust.visible = Game.I.home == null and not Game.I.cfg.gfx in ["Low", "Very low"]
## The rock is old: now and then a piece of the ceiling comes down. It trickles first.
func _physics_process(dt: float):
	var G := Game.I
	var P := Game.P
	if not visible or P == null or G.state != "play" or G.boss or G.mini or G.home or not G.fight.is_empty() or P.dead > 0 or G.party.guest():
		return
	if town(P.position) or P.speed < .5:
		return
	stone_t -= dt
	if stone_t <= 0.:
		stone_t = randf_range(26., 55.)
		fall_stone(P.position + P.vel * randf_range(.6, 1.6))
func fall_stone(p: Vector3):
	var y := Game.H(p.x, p.z)
	Game.fx.play("dodge", .6)
	for i in 3:
		get_tree().create_timer(i * .3).timeout.connect(func(): Game.fx.burst(Vector3(p.x, y + 9., p.z), 8, "#a49cac", .6, -3., .08, 1., 6))
	Game.fx.warn(0, p.x, p.z, 1.9, 0, 1.7, 1, func():
		Game.fx.play("slam", 1.2)
		Game.I.shake(.25)
		Game.fx.burst(Vector3(p.x, y + .3, p.z), 34, "#a49cac", 6, 1.4, .2, .9, 7)
		Game.I.blow(0, p.x, p.z, 1.9, 0, 1, Game.stat().hp * .16, p), "#c8c0d8")

# --- the people of Prismhold ---
const BODY := {"m": ["u00", "u04", "u06"], "f": ["u01", "u05", "u03"]}
const OLD := {"Dorthe Lund": "u07", "Osric Penn": "u02", "Anselm Royd": "u02", "Petra Hoss": "u07", "Otto Kehl": "u02", "Jory Finch": "u04", "Vera Oslund": "u03", "Lars Quorn": "u06"}
const PLACE := {"Vera Oslund": 4, "Petra Hoss": 3, "Osric Penn": 8, "Hanne Vik": 12, "Dorthe Lund": 18, "Runa Tisk": 6}
var first_ := 0
func people():
	var L := Game.life
	first_ = L.homes.size()
	for p in data.places:
		match p[0]:
			"lamp":
				Game.I.lamp(p[1], p[3], p[2], "#8cc8ff", .8, true)
				L.nodes.append(Vector3(p[1], 0, p[3]))
			"smoke": pass
			_:
				if p[0] == "inn5":
					while L.inns.size() < 5:
						L.inns.append(null)
					L.inns[4] = [Vector3(p[1], 0, p[3]), p[4]]
				L.homes.append([Vector3(p[1], 0, p[3]), p[4]])
	L.smoke(data.places.filter(func(q): return q[0] == "smoke").map(func(q): return Vector3(q[1], q[2], q[3])))
	for z in range(-36, 96, 9):
		L.nodes.append(Vector3(X, 0, z))
	Game.I.doors_.more(data.doors)
	var r := RandomNumberGenerator.new()
	r.seed = 63
	var n := {"m": 0, "f": 0}
	var free_ := range(L.homes.size() - first_).filter(func(i): return not i in PLACE.values())
	var i := 0
	for s in Deep.SOULS:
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
	for s in Deep.KIDS:
		var f := L.add(["f17", "f16", "f18"][j], X + 1.2 + j * .9, 30. + j, j * 1.3, {"job": "kid", "walk": true, "kid": true, "soul": s, "s": [.66, .64, .62][j]})
		f.door = L.homes[first_ + j][0]
		j += 1
	j = 0
	for s in Deep.WATCH:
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
	for q in Deep.PEOPLE:
		var o := Folk.new().setup(q[0], q[1], q[2], q[3], {"job": q[4], "story": true})
		Game.I.add_child(o)
		o.soul = [{"nell": "f"}.get(q[0], "m"), Deep.TALK[q[0]].name, Deep.TALK[q[0]].job]
		o.door = o.position
		Game.I.folk[q[0]] = o
# --- the way there and back ---
static func roads():
	var G := Game.I
	if not G.props.any(func(p): return p.o.has("pass4")):
		G.prop(22.4, -10.2, "Ride to the Crystal Underworld", func(_p): ride_over(), {"pass4": 1, "mark": false})
	if is_instance_valid(Caldera.I) and not G.props.any(func(p): return p.o.has("pass5")):
		G.prop(Caldera.GATE.x, Caldera.GATE.z + 6., "Ride to the Crystal Underworld", func(_p): ride_over(), {"pass5": 1, "mark": false})
	if is_instance_valid(I) and not G.props.any(func(p): return p.o.has("back4")):
		G.prop(GATE.x + 2.6, GATE.z + 3., "Ride back to Hearthcross", func(_p): Valley.ride_back(), {"back4": 1, "mark": false})
		G.prop(GATE.x - 2.6, GATE.z + 3., "Ride to the Lava Caldera", func(_p): Caldera.ride_over(), {"back5": 1, "mark": false})
static func first_stone() -> int:
	return Game.data.shrines.size() - Last.SHRINES.size() - Ash.SHRINES.size() - Winter.SHRINES.size() - Marsh.SHRINES.size() - Sand.SHRINES.size() - Deep.SHRINES.size()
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
		if not "film:under" in Game.S.met and not G.testing:
			Game.S.met.append("film:under")
			Film.run(Loom.arrive(), func(): G.music(); Game.ui.tip("under"))
		else:
			G.music())
# --- the parts of the story that only this land knows ---
const LIFTS := ["west", "north-east", "south-east"]
const FREED := [["Pavel", "u00", "“Don’t sing. Please. Is that you? You’re… you’re made of tin. Oh, thank God. She never thought of tin.”"], ["Sanna", "u05", "“I kept my lamp lit. The whole time. My arm’s gone to sleep. Is it Tuesday?”"], ["Jory", "u04", "“I’m not stuck. I’m resting. …I’m stuck.”"]]
const DARK := [1, 4] # the threads that do not glow
func setup(a: Dictionary):
	var G := Game.I
	match a.kind:
		"lift":
			for i in 3:
				if not i in G.S.prog and not float(i) in G.S.prog:
					G.prop(a.at[i][0] + 1.9, a.at[i][1] + 1.9, "Start the %s engine" % LIFTS[i], engine.bind(i), {"q": 1, "y": 2.4, "c": "#8cc8ff"})
		"miners":
			for i in 3:
				if not i in G.S.prog and not float(i) in G.S.prog:
					G.prop(a.at[i][0], a.at[i][1], "Cut %s free" % FREED[i][0], free_.bind(i), {"q": 1, "y": 2.3, "node": caught(i)})
		"web":
			for i in 5:
				var n := Node3D.new()
				var dark := i in DARK
				if not (i in G.S.prog or float(i) in G.S.prog):
					for k in 3:
						var c := CylinderMesh.new()
						c.top_radius = .035
						c.bottom_radius = .05
						c.height = 11.
						c.radial_segments = 5
						var m := G.shape(c, load("res://mat/dark.tres") if dark else Boss.glow("#c8a8ff", 2.2), Vector3([-.3, .3, 0][k], 6.4, [.2, .2, -.35][k]))
						m.rotation = Vector3([.05, -.04, .06][k], 0, [.06, -.05, .02][k])
						n.add_child(m)
					G.prop(a.at[i][0] + (1.5 if a.at[i][0] < X else -1.5), a.at[i][1], "Cut this thread", cut.bind(i), {"q": 1, "y": 1.6, "node": n, "c": "#c8b8ff"})
	roads()
## Somebody wrapped up in thread, sitting against the rock.
func caught(i: int) -> Node3D:
	var n := Node3D.new()
	var a := Actor.new(FREED[i][1], Color.WHITE, false)
	n.add_child(a)
	a.play("CrouchIdle")
	a.rotation.y = [.5, -.6, 2.6][i]
	for k in 7:
		var t := TorusMesh.new()
		t.inner_radius = .30 + .05 * sin(k * 1.7)
		t.outer_radius = t.inner_radius + .035
		t.rings = 14
		t.ring_segments = 4
		var m := Game.I.shape(t, load("res://mat/web.tres"), Vector3(0, .30 + k * .11, .04))
		m.rotation = Vector3(.25 * sin(k * 2.3), 0, .25 * cos(k * 1.9))
		n.add_child(m)
	return n
func ambush(l: Array, lv: int):
	var G := Game.I
	var c: Vector3 = G.party.actor().position
	for k in l.size():
		var w := k * TAU / l.size() + .6
		var x := c.x + sin(w) * 7.
		var z := c.z + cos(w) * 7.
		Game.fx.burst(Vector3(x, Game.H(x, z) + 5., z), 14, "#d8ccff", 1.2, -2., .1, 1., 2)
		G.spawn(l[k], x, z, G.foe_level(lv), true)
func engine(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	S.prog.append(i)
	Game.fx.play("anvil")
	Game.fx.play("slam", .7)
	G.shake(.3)
	Game.fx.burst(p.pos + Vector3.UP * 1.6, 40, "#8cc8ff", 4, 2.4, .16, 1.2, 1)
	G.party.tell(["It sticks. You hit it. Somewhere over your head, a wheel says ‘oh, all right then’.", "It coughs out a nest, and the nest is not empty.", "It starts at the first pull, as if it had been waiting for somebody to ask."][i], 5)
	if i < 2:
		ambush([["threadling", "threadling"], ["threadling", "threadling", "threadling"]][i], 33)
	G.save()
	if S.prog.size() >= 3:
		G.party.shout("The lift is running", "Prismhold can hear the big wheel", 4)
		G.advance()
func free_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	S.prog.append(i)
	Game.fx.play("swing")
	Game.fx.burst(p.pos + Vector3.UP, 40, "#e6dcff", 3.4, 1.8, .12, 1.1, 2)
	G.party.tell("%s: %s" % [FREED[i][0], FREED[i][2]], 6)
	ambush([["threadling", "sentinel"], ["threadling", "threadling", "threadling"], ["sentinel", "cwolf", "threadling"]][i], 34)
	G.save()
	if S.prog.size() >= 3:
		G.advance()
func cut(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	if i in DARK:
		G.unprop(p)
		S.prog.append(i)
		Game.fx.play("gem", .7)
		Game.fx.burst(p.pos + Vector3.UP * 2., 40, "#8a5cf0", 4, 2., .15, 1.1, 1)
		G.party.tell("The dark thread falls without a sound. Far away, in the vault, something lifts one hand." if S.prog.size() < 2 else "The second one falls. And all at once every other thread in the cavern goes slack.", 5)
		G.save()
		if S.prog.size() >= 2:
			G.advance()
	else:
		Game.fx.play("bad")
		G.party.tell("This one glows. It was bait. Something heard it break.", 4)
		ambush(["threadling", "threadling", "threadling"], 34)
