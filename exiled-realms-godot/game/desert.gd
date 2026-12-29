class_name Desert extends Node3D
## The Sunscorched Desert, the sixth land: Saffron Court, the oasis, three ruins, the great sundial and the throne that the dunes have swallowed. Loaded the first time somebody goes there.
static var I: Desert
static var data := {}
const X := -8000.
const GATE := Vector3(X, 0, 178)
const HALL := Vector2(X, -300)
var land: Land
var dust: CPUParticles3D
var gust: CPUParticles3D
var storm := 0. # 0 clear, 1 thick
var storm_t := 70. # until the next one
var blow_t := 0. # how long this one still lasts
var camels := []
var water: Array = []
static func here(x: float) -> bool:
	return x < -7000. and x > -9000.
static func town(p: Vector3) -> bool:
	return absf(p.x - X) < 60 and p.z > -44 and p.z < 104
static func open() -> Desert:
	if is_instance_valid(I):
		return I
	I = Desert.new()
	Game.I.add_child(I)
	return I
func _ready():
	name = "DesertRealm"
	if data.is_empty():
		data = JSON.parse_string(FileAccess.get_file_as_string("res://game/desert.json"))
		data.treesize = [7.73, 7.08, 5.14]
	land = Land.new()
	land.id = 4
	land.near_g = Game.land.near_g
	Lands.awake[4] = true
	add_child(land)
	land.open(data)
	I = self
	Lands.build(4)
	Power.thin(land)
	dust = Caldera.puff(60, Vector3(16, 4, 16), .035, Color(1., .88, .62, .7), 6.)
	dust.gravity = Vector3(.25, -.01, .1)
	dust.direction = Vector3(1., .1, .3)
	add_child(dust)
	gust = Caldera.puff(46, Vector3(16, 3.5, 16), 3.6, Color(.86, .66, .40, .20), 2.6)
	gust.direction = Vector3(1., .05, .25)
	gust.spread = 12.
	gust.initial_velocity_min = 7.
	gust.initial_velocity_max = 12.
	gust.gravity = Vector3.ZERO
	gust.emitting = false
	add_child(gust)
	for q in [[X, -319.5, 17., "#a8c0ff", 1.5], [X + 15, -300, 16., "#ffc070", 1.1], [X - 15, -300, 16., "#ffc070", 1.1], [X, -284, 15., "#ffc070", .9]]:
		var l := OmniLight3D.new()
		l.light_color = Color(q[3])
		l.light_energy = q[4]
		l.omni_range = q[2]
		l.position = Vector3(q[0], Game.H(q[0], q[1]) + 4., q[1])
		l.distance_fade_enabled = true
		l.distance_fade_begin = 60.
		add_child(l)
	for q in [[-14., 92., .4], [-19., 96., 1.9], [16., 94., -1.2], [98., 6., .8], [122., -4., 2.6]]:
		var b := Beast.new().setup("camel", Vector3(X + q[0], 0, q[1]), randf_range(.94, 1.06))
		b.yaw = q[2]
		b.hold = true
		add_child(b)
		camels.append(b)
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
	if not on:
		storm = 0.
		blow_t = 0.
		gust.emitting = false
	RenderingServer.global_shader_parameter_set("eye", Game.I.cam.global_position)
func follow(p: Vector3, all := false):
	land.follow(p, all)
	dust.position = p + Vector3(0, 2.4, 0)
	dust.visible = Game.I.home == null and not Game.I.cfg.gfx in ["Low", "Very low"]
	gust.position = p + Vector3(-9., 2.2, -2.)
	gust.visible = Game.I.home == null and Game.I.cfg.gfx != "Very low"
## The wind gets up now and then. It takes away the view, not the way: lamps and waystones still shine through.
func _physics_process(dt: float):
	var G := Game.I
	var P := Game.P
	if not visible or P == null:
		return
	for b in camels:
		b.tick(dt)
	storm = move_toward(storm, 1. if blow_t > 0. else 0., dt * .30)
	if G.state != "play":
		return
	if blow_t > 0.:
		blow_t -= dt
		if G.boss or G.mini or G.home or town(P.position):
			blow_t = minf(blow_t, .1)
		if blow_t <= 0.:
			gust.emitting = false
		return
	if G.boss or G.mini or G.home or not G.fight.is_empty() or P.dead > 0 or town(P.position) or Vector2(P.position.x - HALL.x, P.position.z - HALL.y).length() < 46.:
		return
	storm_t -= dt
	if storm_t <= 0.:
		blow()
func blow():
	storm_t = randf_range(80., 150.)
	blow_t = randf_range(14., 22.)
	gust.emitting = true
	Game.fx.play("howl", .45)
	Game.ui.say("A sandstorm! Follow the lamps and the standing stones.", 4)
## The sky of a storm, laid over whatever the sky is.
func veil(G: Game):
	if storm <= .001:
		return
	var k := smoothstep(0., 1., storm)
	var c := Color("#c79a5e").lerp(Color("#2c2a30"), G.life.n * .85)
	G.env.fog_light_color = G.env.fog_light_color.lerp(c, k)
	G.env.fog_density = lerpf(G.env.fog_density, .036, k)
	G.env.fog_sky_affect = maxf(G.env.fog_sky_affect, k * .92)
	G.sun.light_energy *= 1. - .55 * k

# --- the people of Saffron Court ---
const BODY := {"m": ["s00", "s04", "s06", "s02"], "f": ["s01", "s05", "s03", "s07"]}
const OLD := {"Abla Renn": "s07", "Rukia Moss": "s07", "Sufyan Grail": "s02", "Dawud Vane": "s02", "Zayd Marrow": "s02", "Walid Strand": "s02", "Karim Dost": "s04", "Emir Castro": "s04", "Farah Stone": "s01", "Yasmin Orre": "s05", "Layan Price": "s05"}
const PLACE := {"Samir Holt-Bey": 4, "Suha Lark": 3, "Abla Renn": 18, "Safiya Voll": 7, "Rashid Tamm": 9}
var first_ := 0
func people():
	var L := Game.life
	first_ = L.homes.size()
	for p in data.places:
		match p[0]:
			"lamp":
				Game.I.lamp(p[1], p[3], p[2], "#ffc070", .9, true)
				L.nodes.append(Vector3(p[1], 0, p[3]))
			"smoke": pass
			_:
				if p[0] == "inn6":
					while L.inns.size() < 6:
						L.inns.append(null)
					L.inns[5] = [Vector3(p[1], 0, p[3]), p[4]]
				L.homes.append([Vector3(p[1], 0, p[3]), p[4]])
	L.smoke(data.places.filter(func(q): return q[0] == "smoke").map(func(q): return Vector3(q[1], q[2], q[3])))
	for z in range(-36, 96, 9):
		L.nodes.append(Vector3(X, 0, z))
	Game.I.doors_.more(data.doors)
	var r := RandomNumberGenerator.new()
	r.seed = 71
	var n := {"m": 0, "f": 0}
	var free_ := range(L.homes.size() - first_).filter(func(i): return not i in PLACE.values())
	var i := 0
	for s in Sand.SOULS:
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
	for s in Sand.KIDS:
		var f := L.add(["f17", "f16", "f18"][j], X + 1.2 + j * .9, 30. + j, j * 1.3, {"job": "kid", "walk": true, "kid": true, "soul": s, "s": [.66, .64, .62][j]})
		f.door = L.homes[first_ + j][0]
		j += 1
	j = 0
	for s in Sand.WATCH:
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
	for q in Sand.PEOPLE:
		var o := Folk.new().setup(q[0], q[1], q[2], q[3], {"job": q[4], "story": true})
		Game.I.add_child(o)
		o.soul = [{"farid": "m"}.get(q[0], "f"), Sand.TALK[q[0]].name, Sand.TALK[q[0]].job]
		o.door = o.position
		Game.I.folk[q[0]] = o
# --- the way there and back ---
static func roads():
	var G := Game.I
	if not G.props.any(func(p): return p.o.has("pass6")):
		G.prop(25.4, -10.2, "Ride to the Sunscorched Desert", func(_p): ride_over(), {"pass6": 1, "mark": false})
	if is_instance_valid(Underworld.I) and not G.props.any(func(p): return p.o.has("pass7")):
		G.prop(Underworld.GATE.x, Underworld.GATE.z + 6., "Ride to the Sunscorched Desert", func(_p): ride_over(), {"pass7": 1, "mark": false})
	if is_instance_valid(I) and not G.props.any(func(p): return p.o.has("back6")):
		G.prop(GATE.x + 2.6, GATE.z + 3., "Ride back to Hearthcross", func(_p): Valley.ride_back(), {"back6": 1, "mark": false})
		G.prop(GATE.x - 2.6, GATE.z + 3., "Ride to the Crystal Underworld", func(_p): Underworld.ride_over(), {"back7": 1, "mark": false})
static func first_stone() -> int:
	return Game.data.shrines.size() - Last.SHRINES.size() - Ash.SHRINES.size() - Winter.SHRINES.size() - Marsh.SHRINES.size() - Sand.SHRINES.size()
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
		if not "film:desert" in Game.S.met and not G.testing:
			Game.S.met.append("film:desert")
			Film.run(Mirage.arrive(), func(): G.music(); Game.ui.tip("desert"))
		else:
			G.music())
# --- the parts of the story that only this land knows ---
const TAB := ["“▬▬▬▬▬ loved his people. He knew the name of every camel.” Five letters have been scratched out.", "“▬▬▬▬▬ was afraid.” And under it, much smaller, in chalk: “of the dark. So I hold his hand.”", "“▬▬▬▬▬ sold them.” The last word has been scratched out, too. And then somebody has written it back in."]
const PUMPS := ["It groans. It shakes. You kick it, and you say sorry. Water!", "A frog looks out of the pipe. It looks offended. After it comes the water.", "The last one starts by itself, as if it did not want to be the only one who was not joining in."]
const SUN := ["small", "whole", "half"]
func setup(a: Dictionary):
	var G := Game.I
	match a.kind:
		"tablets":
			for i in 3:
				if not i in G.S.prog and not float(i) in G.S.prog:
					G.prop(a.at[i][0], a.at[i][1], "Read the stone tablet", read_.bind(i), {"q": 1, "y": 2.2, "c": "#ffd27a"})
		"pumps":
			for i in 3:
				if not i in G.S.prog and not float(i) in G.S.prog:
					G.prop(a.at[i][0] + 2.2, a.at[i][1] + 2.2, "Start the old pump", pump.bind(i), {"q": 1, "y": 2.2, "c": "#6ac8ff"})
		"suns":
			for i in 3:
				if not i in G.S.prog and not float(i) in G.S.prog:
					G.prop(a.at[i][0], a.at[i][1], "Touch the %s sun" % SUN[i], sun_.bind(i), {"q": 1, "y": 1.9, "c": "#ffc85a"})
	roads()
func ambush(l: Array, lv: int):
	var G := Game.I
	var c: Vector3 = G.party.actor().position
	for k in l.size():
		var w := k * TAU / l.size() + .6
		var x := c.x + sin(w) * 7.
		var z := c.z + cos(w) * 7.
		Game.fx.burst(Vector3(x, Game.H(x, z) + .2, z), 26, "#e0c088", 4, 2.2, .2, 1., 5)
		G.spawn(l[k], x, z, G.foe_level(lv), true)
func read_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	S.prog.append(i)
	Game.fx.play("gem", .7)
	Game.fx.burst(p.pos + Vector3.UP * 1.4, 34, "#ffd27a", 3, 2., .14, 1.1, 1)
	G.party.tell(TAB[i], 7)
	ambush([["husk", "husk"], ["sandsentry", "husk"], ["stalker", "stalker", "stalker"]][i], 38)
	G.save()
	if S.prog.size() >= 3:
		G.party.shout("One sentence, and no subject", "Somebody cut the same five letters out of all three", 4)
		G.advance()
func pump(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	S.prog.append(i)
	Game.fx.play("anvil")
	Game.fx.play("splash")
	G.shake(.2)
	for k in 5:
		get_tree().create_timer(k * .22).timeout.connect(func(): Game.fx.burst(p.pos + Vector3.UP * 1.2, 22, "#8ad4ff", 3.4, 3.4, .16, .9, 6))
	G.party.tell(PUMPS[mini(S.prog.size() - 1, 2)], 5)
	if S.prog.size() < 3:
		ambush([["stalker", "stalker", "husk"], ["husk", "sandsentry"]][S.prog.size() - 1], 38)
	G.save()
	if S.prog.size() >= 3:
		G.party.shout("The water is back", "The whole of Saffron Court can hear it", 4)
		G.advance()
func sun_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	if i == S.prog.size(): # sunrise, noon, sunset
		G.unprop(p)
		S.prog.append(i)
		Game.fx.play("ward")
		Game.fx.burst(p.pos + Vector3.UP * 1.2, 44, "#ffc85a", 4, 2.2, .16, 1.2, 1)
		G.party.tell(["The small sun grows warm. It is morning.", "The whole sun shines. The shadow of the pointer jumps to noon.", "The half sun goes out, gently. And far to the north, under the sand, a door remembers that it is a door."][i], 5)
		G.save()
		if S.prog.size() >= 3:
			G.shake(.6)
			Game.fx.play("slam", .6)
			G.advance()
	else:
		Game.fx.play("bad")
		G.party.tell("The day does not go like that. The suns grow cold, and the sand moves.", 4)
		S.prog.clear()
		ambush(["husk", "stalker"], 38)
		G.setup()
