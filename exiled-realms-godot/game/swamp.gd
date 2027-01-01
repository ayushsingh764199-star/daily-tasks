class_name Swamp extends Node3D
## Blackwater Swamp, the seventh land: Reedhaven on its planks, the ferry, seven green pools, crocodile country and the Drowned Theatre. Loaded the first time somebody goes there.
static var I: Swamp
static var data := {}
const X := -10000.
const GATE := Vector3(X, 0, 178)
const HALL := Vector2(X, -300)
var land: Land
var flies: CPUParticles3D # small lights over the water
var mist: CPUParticles3D
var burn_t := 0.
var bub := 0.
var paint := [] # the green pools
var talkers := [] # the three who are asked about the river
static func here(x: float) -> bool:
	return x < -9000. and x > -11000.
static func town(p: Vector3) -> bool:
	return absf(p.x - X) < 56 and p.z > -38 and p.z < 104
static func open() -> Swamp:
	if is_instance_valid(I):
		return I
	I = Swamp.new()
	Game.I.add_child(I)
	return I
func _ready():
	name = "SwampRealm"
	if data.is_empty():
		data = JSON.parse_string(FileAccess.get_file_as_string("res://game/swamp.json"))
		data.treesize = [11.86, 6.93, 6.21]
	land = Land.new()
	land.id = 5
	land.near_g = Game.land.near_g
	Lands.awake[5] = true
	add_child(land)
	land.open(data)
	I = self
	Lands.build(5)
	Power.thin(land)
	flies = Caldera.puff(44, Vector3(15, 2.2, 15), .075, Color(.80, 1.3, .55, .95), 5.)
	flies.gravity = Vector3(0, .02, 0)
	flies.direction = Vector3(.4, .5, .3)
	flies.spread = 180.
	add_child(flies)
	mist = Caldera.puff(20, Vector3(17, .5, 17), 6.5, Color(.62, .72, .68, .085), 9.)
	mist.direction = Vector3(1, 0, .3)
	mist.gravity = Vector3.ZERO
	add_child(mist)
	var g := ShaderMaterial.new()
	g.shader = Shader.new()
	g.shader.code = "shader_type spatial;render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;void fragment(){vec2 p=UV*2.-1.;float r=length(p);float a=sin(p.x*9.+TIME*.7+sin(p.y*7.-TIME*.5)*1.6)*sin(p.y*8.-TIME*.6+sin(p.x*6.+TIME*.4)*1.4);vec3 c=mix(vec3(.05,.13,.03),vec3(.30,.62,.10),smoothstep(-.3,1.,a));c+=vec3(.5,.7,.35)*smoothstep(.86,.98,a);ALBEDO=c;ALPHA=.93*smoothstep(1.,.86,r+.05*sin(atan(p.y,p.x)*7.));}"
	for q in data.pools:
		var m := MeshInstance3D.new()
		var s := QuadMesh.new()
		s.size = Vector2.ONE * float(q[2]) * 2.15
		s.orientation = PlaneMesh.FACE_Y
		m.mesh = s
		m.material_override = g
		m.position = Vector3(q[0], .36, q[1])
		m.visibility_range_end = 130.
		add_child(m)
		var l := OmniLight3D.new()
		l.light_color = Color("#9aff5a")
		l.light_energy = 1.2
		l.omni_range = 10.
		l.position = Vector3(q[0], 2., q[1])
		l.distance_fade_enabled = true
		l.distance_fade_begin = 50.
		add_child(l)
		paint.append([q[0], q[1], q[2]])
	for q in [[X, -323., 17., "#ffb070", 1.6, 4.], [X + 13, -314, 13., "#ff8a70", 1.1, 5.], [X - 13, -314, 13., "#ff8a70", 1.1, 5.], [X + 20, -296, 15., "#ffc080", .9, 5.], [X - 20, -296, 15., "#ffc080", .9, 5.], [X + 4, -300, 20., "#a8c0ff", .8, 9.]]:
		var l := OmniLight3D.new()
		l.light_color = Color(q[3])
		l.light_energy = q[4]
		l.omni_range = q[2]
		l.position = Vector3(q[0], .6 + q[5], q[1])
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
	if visible == on and flies.emitting == on:
		return
	visible = on
	flies.emitting = on
	mist.emitting = on
	land.visible = on
	RenderingServer.global_shader_parameter_set("eye", Game.I.cam.global_position)
func follow(p: Vector3, all := false):
	land.follow(p, all)
	flies.position = p + Vector3(0, 1.6, 0)
	mist.position = p + Vector3(-3, .4, 0)
	var small: bool = Game.I.cfg.gfx in ["Low", "Very low"]
	flies.visible = Game.I.home == null and not small
	mist.visible = flies.visible
## The green pools are greasepaint and river water, and they do not wash off.
func _physics_process(dt: float):
	var G := Game.I
	var P := Game.P
	if not visible or P == null or G.state != "play" or G.home:
		return
	burn_t -= dt
	bub -= dt
	for q in paint:
		var d := Vector2(P.position.x - q[0], P.position.z - q[1]).length()
		if d < 40. and bub <= 0.:
			bub = randf_range(.3, .9)
			var w := randf() * TAU
			var r: float = randf() * q[2] * .8
			Game.fx.burst(Vector3(q[0] + sin(w) * r, .42, q[1] + cos(w) * r), 5, "#b8f07a", .6, 1.4, .14, .7, 3)
		if d < float(q[2]) * .92 and P.jy < .4 and P.dead <= 0 and burn_t <= 0.:
			poison()
func poison():
	var P := Game.P
	burn_t = 1.
	if P.inv > 1. or P.clean > 0.:
		return
	if Game.S.pots.antidote > 0:
		Game.S.pots.antidote -= 1
		P.clean = 20.
		Game.fx.play("pick")
		Game.ui.say("The antidote works. You have 20 seconds.", 2.6)
		return
	var d := maxi(1, roundi(Game.stat().hp * .07))
	Game.fx.play("hurt")
	Game.fx.burst(P.position + Vector3.UP * .5, 24, "#a8f05a", 3, 1.6, .14, .9, 3)
	Game.ui.num(P.position + Vector3.UP * 2.1, str(d), "#b8f07a")
	Game.ui.say("Green water! Get out of the paint.", 2.4)
	P.hp = maxf(1., P.hp - d)

# --- the people of Reedhaven ---
const BODY := {"m": ["b00", "b04", "b06", "b02"], "f": ["b01", "b05", "b03", "b07"]}
const OLD := {"Amos Thistlewood": "b02", "Hester Plume": "b07", "Isadora Finn": "b07", "Rosalind Pike-Moss": "b07", "Thaddeus Wick": "b02", "Ephraim Lodge": "b02", "Tabby Sallow": "b03", "Noah Pilcher": "b04", "Clementine Ashby-Rill": "b05", "Beatrix Lull": "b05"}
const PLACE := {"Hepzibah Quoin": 4, "Thaddeus Wick": 3, "Amos Thistlewood": 18, "Lavinia Stook": 7, "Dunstan Crake": 9}
var first_ := 0
func people():
	var L := Game.life
	first_ = L.homes.size()
	for p in data.places:
		match p[0]:
			"lamp":
				Game.I.lamp(p[1], p[3], p[2], "#ffb060", .95, true)
				L.nodes.append(Vector3(p[1], 0, p[3]))
			"smoke": pass
			_:
				if p[0] == "inn7":
					while L.inns.size() < 7:
						L.inns.append(null)
					L.inns[6] = [Vector3(p[1], 0, p[3]), p[4]]
				L.homes.append([Vector3(p[1], 0, p[3]), p[4]])
	L.smoke(data.places.filter(func(q): return q[0] == "smoke").map(func(q): return Vector3(q[1], q[2], q[3])))
	for z in range(-36, 96, 9):
		L.nodes.append(Vector3(X, 0, z))
	Game.I.doors_.more(data.doors)
	var r := RandomNumberGenerator.new()
	r.seed = 83
	var n := {"m": 0, "f": 0}
	var free_ := range(L.homes.size() - first_).filter(func(i): return not i in PLACE.values())
	var i := 0
	for s in Marsh.SOULS:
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
	for s in Marsh.KIDS:
		var f := L.add(["f17", "f16", "f18"][j], X + 1.2 + j * .9, 30. + j, j * 1.3, {"job": "kid", "walk": true, "kid": true, "soul": s, "s": [.66, .64, .62][j]})
		f.door = L.homes[first_ + j][0]
		j += 1
	j = 0
	for s in Marsh.WATCH:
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
	for q in Marsh.PEOPLE:
		var o := Folk.new().setup(q[0], q[1], q[2], q[3], {"job": q[4], "story": true})
		Game.I.add_child(o)
		o.soul = [{"halen": "m"}.get(q[0], "f"), Marsh.TALK[q[0]].name, Marsh.TALK[q[0]].job]
		o.door = o.position
		Game.I.folk[q[0]] = o
# --- the way there and back ---
static func roads():
	var G := Game.I
	if not G.props.any(func(p): return p.o.has("pass8")):
		G.prop(28.4, -10.2, "Ride to Blackwater Swamp", func(_p): ride_over(), {"pass8": 1, "mark": false})
	if is_instance_valid(Desert.I) and not G.props.any(func(p): return p.o.has("pass9")):
		G.prop(Desert.GATE.x, Desert.GATE.z + 6., "Ride to Blackwater Swamp", func(_p): ride_over(), {"pass9": 1, "mark": false})
	if is_instance_valid(I) and not G.props.any(func(p): return p.o.has("back8")):
		G.prop(GATE.x + 2.6, GATE.z + 3., "Ride back to Hearthcross", func(_p): Valley.ride_back(), {"back8": 1, "mark": false})
		G.prop(GATE.x - 2.6, GATE.z + 3., "Ride to the Sunscorched Desert", func(_p): Desert.ride_over(), {"back9": 1, "mark": false})
static func first_stone() -> int:
	return Lands.stones() - Last.SHRINES.size() - Ash.SHRINES.size() - Winter.SHRINES.size() - Marsh.SHRINES.size()
static func ride_over():
	var G := Game.I
	Game.fx.play("ui", 1.6)
	Game.ui.fade_in(func():
		open()
		Game.arrive(first_stone())
		G.go_to(GATE + Vector3(0, 0, -6), PI)
		G.wilds.begin()
		G.setup()
		if not "film:swamp" in Game.S.met and not G.testing:
			Game.S.met.append("film:swamp")
			Film.run(Masque.arrive(), func(): G.music(); Game.ui.tip("swamp"))
		else:
			G.music())
# --- the parts of the story that only this land knows ---
const OAK := ["Good oak. There is a little duck carved on it, or perhaps a goose.", "Two of the logs next to it blink.", "The last load. Somebody has written on it in chalk: ‘THIS WAY UP’, and an arrow that points down."]
const ACTS := ["The first act. “A duke finds a boy in a ditch. ‘You are not a thief,’ he says.” In the margin: ‘Hobb laughed here. Keep it.’", "The second act. “They are all together. Nobody is missing.” It goes on like that for forty pages.", "The third act. It has been torn up and glued together eleven times. “And then they” — and then nothing. And at the bottom, very small: ‘The true door has a light under it.’"]
const TRUE_DOOR := 1
const DOORS_ := ["It opens. Behind it there is swamp. And somebody with a wooden smile, holding a tray.", "", "It is only paint. Somebody has painted a keyhole, and an eye in the keyhole. The eye blinks.", "It opens, and there you are, in armour, standing in front of a door. He looks round a moment after you do."]
func setup(a: Dictionary):
	var G := Game.I
	for f in talkers:
		if is_instance_valid(f):
			f.queue_free()
	talkers.clear()
	match a.kind:
		"planks":
			for i in 3:
				if not i in G.S.prog and not float(i) in G.S.prog:
					G.prop(a.at[i][0], a.at[i][1], "Take the oak", oak.bind(i), {"q": 1, "y": 1.7, "c": "#ffd27a", "node": pile()})
		"witness":
			for i in 3:
				var w: Array = Marsh.WITNESS[i]
				var f := Folk.new().setup(w[0], a.at[i][0], a.at[i][1], [1.2, -1.4, 1.5][i], {"job": "w_stand", "story": true})
				f.soul = [w[2], w[1], "Lives in Reedhaven"]
				f.door = f.position
				add_child(f)
				talkers.append(f)
				if not i in G.S.prog and not float(i) in G.S.prog:
					G.prop(a.at[i][0], a.at[i][1], "Ask %s about the river" % w[1], ask_.bind(i), {"q": 1, "y": 2.5})
		"scripts":
			for i in 3:
				if not i in G.S.prog and not float(i) in G.S.prog:
					G.prop(a.at[i][0], a.at[i][1], "Read the torn act", act_.bind(i), {"q": 1, "y": 1.8, "c": "#ffe0b0"})
		"doors":
			for i in 4:
				if not i in G.S.prog and not float(i) in G.S.prog:
					var n := Node3D.new()
					if i == TRUE_DOOR: # a light under it, as he wrote
						var l := OmniLight3D.new()
						l.light_color = Color("#ffc070")
						l.light_energy = 3.2
						l.omni_range = 4.4
						l.position = Vector3(0, .35, .7)
						n.add_child(l)
						var b := BoxMesh.new()
						b.size = Vector3(1.4, .09, .08)
						n.add_child(G.shape(b, Boss.glow("#ffc878", 3.), Vector3(0, .14, -1.35)))
						n.rotation.y = data.four[i][2]
					G.prop(a.at[i][0] + sin(data.four[i][2]) * 1.5, a.at[i][1] + cos(data.four[i][2]) * 1.5, "Open this door", door_.bind(i), {"q": 1, "y": 3.4, "node": n})
	roads()
func pile() -> Node3D:
	var n := Node3D.new()
	for k in 6:
		var b := BoxMesh.new()
		b.size = Vector3(2.4 + .2 * (k % 3), .12, .30)
		var m := Game.I.shape(b, load("res://mat/wood.tres"), Vector3(.06 * (k % 2), .12 + .13 * (k / 3), -.36 + .36 * (k % 3)))
		m.rotation.y = .06 * sin(k * 2.)
		n.add_child(m)
	return n
func ambush(l: Array, lv: int):
	var G := Game.I
	var c: Vector3 = G.party.actor().position
	for k in l.size():
		var w := k * TAU / l.size() + .6
		var x := c.x + sin(w) * 7.
		var z := c.z + cos(w) * 7.
		Game.fx.burst(Vector3(x, maxf(-.4, Game.H(x, z)) + .4, z), 24, "#8ab8a0", 3, 2.4, .2, 1., 6)
		G.spawn(l[k], x, z, G.foe_level(lv), true)
func oak(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	S.prog.append(i)
	Game.fx.play("root", 1.2)
	G.party.tell(OAK[mini(S.prog.size() - 1, 2)], 5)
	if S.prog.size() < 3:
		ambush([["croc", "croc"], ["marion", "croc", "marion"]][S.prog.size() - 1], 44)
	G.save()
	if S.prog.size() >= 3:
		Game.fx.play("anvil")
		G.party.shout("The ferry floats", "Mirela has called it the ‘Second Night’", 4)
		G.advance()
func ask_(p: Dictionary, i: int):
	var G := Game.I
	var S := Game.S
	var w: Array = Marsh.WITNESS[i]
	var f: Folk = talkers[i] if i < talkers.size() and is_instance_valid(talkers[i]) else null
	if f == null:
		return
	var V := Marsh.VERDICT
	var pick := [[V.yes[0], V.yes[1] if w[3] else V.no[1]], [V.freed[0], V.no[1] if w[3] else V.freed[1]]]
	Game.ui.scene(f, w[1], w[4], pick, func(k: int):
		if (k == 0) != bool(w[3]):
			Game.fx.play("bad")
			ambush(["marion", "marion"], 44)
			return
		if i in S.prog:
			return
		G.unprop(p)
		S.prog.append(i)
		if not w[3]:
			Game.fx.play("slam", 1.6)
			Game.fx.burst(f.position + Vector3.UP * 3., 26, "#fff0d0", 2, 3., .10, 1., 2)
		else:
			Game.fx.play("ward")
		G.save()
		if S.prog.size() >= 3:
			G.party.shout("Two memories, and one line", "Lettice is asking for a cup of tea. Rudely", 4)
			G.advance())
func act_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	S.prog.append(i)
	Game.fx.play("gem", .7)
	G.party.tell(ACTS[mini(S.prog.size() - 1, 2)], 8)
	ambush([["marion", "drowner"], ["marion", "marion", "drowner"], ["drowner", "marion", "drowner"]][i], 45)
	G.save()
	if S.prog.size() >= 3:
		G.party.shout("Three acts, and no ending", "He never could write one", 4)
		G.advance()
func door_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	Game.fx.play("door")
	if i == TRUE_DOOR:
		G.party.shout("The stage door", "It smells of dust, and candles, and river", 4)
		G.advance()
	else:
		S.prog.append(i)
		G.party.tell(DOORS_[i], 6)
		ambush([["marion", "marion"], [], ["drowner", "marion"], ["marion", "drowner", "marion"]][i], 45)
		G.save()
