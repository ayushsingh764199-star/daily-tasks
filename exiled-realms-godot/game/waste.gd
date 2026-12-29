class_name Waste extends Node3D
## The Cursed Wasteland, the ninth land: Lastlight, the Fallen Archive, the Waving Field, the seven seals, the Street of Doors and the Hollow Sky Terrace. Loaded the first time somebody goes there.
static var I: Waste
static var data := {}
const X := -14000.
const GATE := Vector3(X, 0, 178)
const HALL := Vector2(X, -300)
var land: Land
var flakes: CPUParticles3D
var drift: CPUParticles3D # snow that the wind lifts off the ground
var doors := [] # the open doors: {"n": Node3D, "at": Vector3, "s": which way it looks, "l": OmniLight3D}
var pull := 0. # how strongly a door calls, 0 to 1
var call_t := 2.
var gate: MeshInstance3D # what stands in the ring when eight stones are set
var stones := []
var safe_ := Vector3.ZERO
var times := 0
var told := 0
static func here(x: float) -> bool:
	return x < -13000. and x > -15000.
static func town(p: Vector3) -> bool:
	return absf(p.x - X) < 53 and p.z > -38 and p.z < 105
static func open() -> Waste:
	if is_instance_valid(I):
		return I
	I = Waste.new()
	Game.I.add_child(I)
	return I
func _ready():
	name = "WasteRealm"
	if data.is_empty():
		data = JSON.parse_string(FileAccess.get_file_as_string("res://game/waste.json"))
		data.treesize = [12.47, 4.79, 5.85]
	land = Land.new()
	land.id = 7
	land.near_g = Game.land.near_g
	Lands.awake[7] = true
	add_child(land)
	land.open(data)
	I = self
	Lands.build(7)
	Power.thin(land)
	flakes = Caldera.puff(110, Vector3(15, 6, 15), .050, Color(.52, .50, .50, .85), 7.)
	flakes.direction = Vector3(.5, -.6, .2)
	flakes.initial_velocity_min = .4
	flakes.initial_velocity_max = 1.0
	flakes.gravity = Vector3(.06, .02, 0)
	add_child(flakes)
	drift = Caldera.puff(18, Vector3(17, .5, 17), 6., Color(.46, .42, .44, .11), 6.)
	drift.direction = Vector3(1, .03, .3)
	drift.initial_velocity_min = 1.6
	drift.initial_velocity_max = 3.
	drift.gravity = Vector3.ZERO
	add_child(drift)
	for p in data.places:
		if p[0] == "glow":
			lamp_(p[1], p[2], p[3], "#ffc880", 3.2, 17.)
		if p[0] == "ember":
			lamp_(p[1], p[2], p[3], "#ff6a9a", 2.4, 13.)
	for q in [[X, 15., -318., "#ffa860", 1.6, 20.], [X + 14, 14., -306., "#8a90c0", 1.0, 15.], [X - 14, 14., -306., "#8a90c0", 1.0, 15.], [X, 20., -300., "#c8c4e0", 1.2, 24.], [X, 11., -272., "#ffc890", 1.0, 11.]]:
		lamp_(q[0], q[1], q[2], q[3], q[4], q[5])
	for q in data.open:
		doors.append(warm(Vector3(q[0], Game.H(q[0], q[1]), q[1]), q[2] * PI / 2.))
	doors.append(warm(Vector3(data.field[0], Game.H(data.field[0], data.field[1]) + .10, data.field[1] - 1.), 0.))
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
## --- the doors
## A door that stands by itself, with a warm room behind it. turn: the way it looks. There is never a shadow under the table.
func warm(p: Vector3, turn: float) -> Dictionary:
	var n := Threshold.room()
	n.position = p
	n.rotation.y = turn
	add_child(n)
	for q in n.get_children():
		q.visibility_range_end = 75.
	var l := OmniLight3D.new()
	l.light_color = Color("#ffb860")
	l.light_energy = 3.
	l.omni_range = 8.
	l.position = p + Vector3(sin(turn), 0, cos(turn)) * 1.4 + Vector3.UP * 1.7
	l.distance_fade_enabled = true
	l.distance_fade_begin = 50.
	add_child(l)
	return {"n": n, "at": p, "s": turn, "l": l}
## Is the hero in the Street of Doors while the story wants him to walk past them?
func street() -> bool:
	var P := Game.P
	return Game.I.q().kind == "street" and absf(P.position.x - X) < 14. and P.position.z < -184. and P.position.z > -256. and Game.I.home == null
func holding(p: Vector3) -> bool:
	return data.safe.any(func(c): return Vector2(p.x - c[0], p.z - c[1]).length() < 1.75)
func _process(_dt: float):
	if not visible:
		return
	var done_: bool = Ash.after()
	for i in doors.size():
		var d: Dictionary = doors[i]
		var on: bool = not done_ and not (i == doors.size() - 1 and int(Game.S.step) > Game.I.at("ch08_2b"))
		d.n.visible = on
		d.l.visible = on
	if gate:
		gate.visible = Game.S.step > Game.I.at("ch08_5") and Game.I.at("ch08_5") > 0
func _physics_process(dt: float):
	var G := Game.I
	var P := Game.P
	if not visible or P == null or G.state != "play" or G.home:
		return
	if street():
		walk_(dt)
	else:
		pull = 0.
## The Street of Doors. Now and then the nearest door calls, and the ground leans towards it. A post holds you; so does walking away.
func walk_(dt: float):
	var G := Game.I
	var P := Game.P
	if told == 0:
		told = 1
		Game.ui.say("When a door calls, the ground leans towards it. Walk away from it, or hold on to a post.", 6.5)
	if P.position.z < float(G.q().at[1][1]) + 2.:
		G.party.shout("Out of the Street of Doors", "You did not go in" if taken_ == 0 else "You came out again. Nobody else has", 4)
		G.advance()
		return
	call_t -= dt
	if call_t <= 0.:
		call_t = 4.6
		pull = 1.
		Game.fx.play("whisper", .8)
		times += 1
		G.party.tell(["‘There you are. You’re late. Come in.’", "‘It’s only on the table a minute ago.’", "‘Wipe your feet, love. No. You needn’t.’", "‘Somebody is asking for you.’", "‘You look cold.’"][times % 5], 2.6)
	elif call_t < 1.8:
		pull = 0.
	var best := {}
	for d in doors.slice(0, 4):
		var z: float = absf(P.position.z - d.at.z)
		if z < 7.2 and (best.is_empty() or z < absf(P.position.z - best.at.z)):
			best = d
		d.l.light_energy = 3. + 5. * pull * float(z < 7.2)
	if best.is_empty():
		safe_ = Vector3(X, 0, P.position.z)
		return
	if pull > 0. and not holding(P.position) and P.dodge <= 0. and not P.air:
		var v: Vector3 = best.at - P.position
		v.y = 0
		var s := 3.3 * (1. - v.length() / 26.)
		var to := P.position + v.normalized() * s * dt
		P.position.x = to.x
		P.position.z = to.z
		if randf() < dt * 16.:
			Game.fx.burst(P.position + Vector3(randf_range(-1, 1), randf_range(.1, 1.8), randf_range(-1, 1)), 3, "#ffc880", 2.5, .2, .10, .7, 0)
	if absf(P.position.x - best.at.x) < 1.6 and absf(P.position.z - best.at.z) < 1.1:
		home_(best)
		return
var taken_ := 0
const HOMES := ["It is warm. The lamp is lit. She says, ‘Sit down, it’ll go cold.’ You look under the table. There are no shadows there.", "There is soup. It is exactly right. Nobody has ever got it exactly right.", "Your chair does not creak. It always creaked. You stand up."]
## He has gone in. It is not a wound. It only takes something, and lets him go.
func home_(d: Dictionary):
	var G := Game.I
	var P := Game.P
	taken_ += 1
	pull = 0.
	call_t = 3.4
	var back := Vector3(X, 0, minf(-187., d.at.z + 9.))
	P.position = Vector3(back.x, Game.H(back.x, back.z), back.z)
	P.reset_physics_interpolation()
	P.speed = 0.
	P.hp = maxf(1., P.hp - Game.stat().hp * .18)
	Game.fx.play("door", .7)
	Game.ui.fade_in(func(): pass)
	G.party.tell(HOMES[taken_ % 3], 7)
	if taken_ % 2 == 0:
		ambush(["withered", "withered"], 58)
# --- the parts of the story that only this land knows ---
const PAGE := ["The first page is the terrace, drawn very small. Somebody has written ‘HERE’ and, next to it, ‘sorry’.", "The second page has two ways out on it. One says ‘Home’, in a lovely round hand. The other says nothing.", "The third page has a drawing of a table. There are four chairs. Whoever drew it did not know what goes under a table."]
const SET := ["Set the emerald", "Set the moonstone", "Set the topaz", "Set the amethyst", "Set the sapphire", "Set the garnet", "Set the frost diamond"]
const TOLD := ["Green. The grave opens, and is only a garden.", "White. A veil, and a face under it that has stopped crying.", "Gold. One bell, and nobody runs.", "Violet. Eight legs, folded, asleep.", "Blue. An old man says his own name.", "Red. A doll takes a bow.", "Ice. Somebody shouts, on a mountain, for joy. And the seventh seal lets go."]
func left(i: int) -> bool:
	return not i in Game.S.prog and not float(i) in Game.S.prog
func setup(a: Dictionary):
	var G := Game.I
	match a.kind:
		"pages":
			for i in 3:
				if left(i):
					G.prop(a.at[i][0], a.at[i][1], "Take the page", page_.bind(i), {"q": 1, "y": 1.9, "c": "#ffd8a0", "node": leaf_()})
		"seals":
			for i in 7:
				if left(i):
					G.prop(a.at[i][0], a.at[i][1], SET[i], seal_.bind(i), {"q": 1, "y": 3.1, "c": Lands.GLOW[i]})
		"gate":
			G.prop(a.at[0][0], a.at[0][1], "Set the eight stones", gate_, {"q": 1, "y": 2.4, "c": "#ffc880"})
	roads()
	for n in stones:
		if is_instance_valid(n):
			n.queue_free()
	stones = []
	var n_: int = Game.S.prog.size() if a.kind == "seals" else 7 if Game.S.step > G.at("ch08_3") else 0
	var at_: Array = G.D.QUEST[G.at("ch08_3")].at
	for i in n_:
		stone(Vector3(at_[i][0], Game.H(at_[i][0], at_[i][1]) + 2.2, at_[i][1]), Lands.GLOW[i], .20)
	if Game.S.step > G.at("ch08_5"):
		open_gate()
## A stone in its place, with a little light of its own.
func stone(p: Vector3, c: String, r: float):
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.4
	m.radial_segments = 6
	m.rings = 2
	var n := G_shape(m, c)
	n.position = p
	add_child(n)
	stones.append(n)
func G_shape(m: Mesh, c: String) -> MeshInstance3D:
	return Game.I.shape(m, Boss.glow(c, 2.2))
func open_gate():
	var c := Vector3(data.gate[0], data.gate[1], data.gate[2])
	for i in 8:
		var q := i * TAU / 8. + .3927
		stone(c + Vector3(sin(q) * 6.6, cos(q) * 6.6, 1.0), (Lands.GLOW + ["#c8a0ff"])[i], .34)
	if gate == null:
		gate = eclipse(5.7)
		add_child(gate)
	gate.position = c + Vector3(0, 0, .2)
## A black disc with a ring of fire: the heart of the Unborn God, and what stands in the gate.
static func eclipse(r: float, face := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2) * r * 1.5
	m.mesh = q
	var g := ShaderMaterial.new()
	g.shader = Shader.new()
	g.shader.code = "shader_type spatial;render_mode unshaded,blend_mix,depth_draw_never,shadows_disabled,cull_disabled;uniform float hot=1.;uniform float open=0.;void fragment(){vec2 p=(UV*2.-1.)*1.5;float r=length(p);float a=atan(p.y,p.x);float w=.030*sin(a*7.+TIME*1.7)+.022*sin(a*13.-TIME*2.3)+.016*sin(a*29.+TIME*3.1);float e=smoothstep(.80,.86,r)*exp(-max(0.,r-.88-w)*mix(15.,7.,open));float k=1.-smoothstep(.84,.90,r);vec3 c=mix(vec3(1.,.36,.08),vec3(1.,.82,.52),smoothstep(.45,1.,e));vec3 s=vec3(.012,.010,.018)+vec3(.05,.04,.09)*smoothstep(.55,.86,r)*(.6+.4*sin(r*30.-TIME*2.));ALBEDO=mix(s,c*(1.1+1.5*e)*hot,clamp(e*1.6,0.,1.));ALPHA=clamp(k+e*1.35,0.,1.);}"
	m.material_override = g
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
## One sheet of the chart, turning in the air.
static func leaf_() -> Node3D:
	var n := Node3D.new()
	for j in 3:
		var b := BoxMesh.new()
		b.size = Vector3(.42, .56, .012)
		var o := Game.I.shape(b, Boss.glow(["#f0dcb0", "#e4cc98", "#d8bc84"][j], .85), Vector3(.10 * j - .1, 1.2 + .07 * j, .05 * j))
		o.rotation = Vector3(.25 * j - .2, .5 * j, .18 * j - .1)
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
func page_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	S.prog.append(i)
	Game.fx.play("ui", .7)
	G.party.tell(PAGE[mini(S.prog.size() - 1, 2)], 8)
	ambush([["withered", "withered"], ["voidling", "withered"], ["graven", "withered", "voidling"]][S.prog.size() - 1], 57)
	G.save()
	if S.prog.size() >= 3:
		G.party.shout("The three pages of the chart", "Two ways out. Only one of them is real", 4)
		G.advance()
func seal_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	if i != S.prog.size():
		Game.fx.play("bad")
		G.party.tell("The stone will not sit. The others go dark, one by one. ‘In the order that you won them,’ Varric said. ‘It’s only manners.’", 6)
		S.prog = []
		ambush(["voidling", "voidling"] if i < 4 else ["voidling", "graven", "voidling"], 59)
		G.save()
		G.setup.call_deferred()
		return
	G.unprop(p)
	S.prog.append(i)
	stone(p.pos + Vector3.UP * 2.2, Lands.GLOW[i], .20)
	Game.fx.play("ward", .6 + .09 * i)
	Game.fx.burst(p.pos + Vector3.UP * 2.2, 50, Lands.GLOW[i], 5, 1.8, .16, 1.2, 1)
	G.party.tell(TOLD[i], 4.5)
	G.save()
	if S.prog.size() >= 7:
		G.party.shout("The seven seals are open", "And something behind them has noticed", 4)
		G.advance()
func gate_(p: Dictionary):
	var G := Game.I
	G.unprop(p)
	open_gate()
	gate.visible = true
	Game.fx.play("ward", .5)
	Game.fx.play("bell", .5)
	G.shake(.8)
	for i in 8:
		var q := i * TAU / 8.
		Game.fx.burst(Vector3(data.gate[0] + sin(q) * 6., data.gate[1] + cos(q) * 6., data.gate[2] + 1.), 24, (Lands.GLOW + ["#c8a0ff"])[i], 5, 1.4, .18, 1.4, 0)
	G.party.shout("The gate of eight stones", "It is open. It has always been a lock", 5)
	G.advance()
# --- the people of Lastlight ---
const BODY := {"m": ["x00", "x04", "x06", "x02"], "f": ["x01", "x05", "x03", "x07"]}
const OLD := {"Old Barnaby Stitch": "x02", "Winifred Aske": "x07", "Cassius Hale": "x02", "Ignatius Bloom": "x06", "Wilhelmina Crane": "x07", "Leopold Hartz": "x06", "Rosalind Achterberg": "x03", "Verity Strand": "x05", "Sergius Holt": "x00", "Clementine Dray": "x01"}
const PLACE := {"Hesper Lowe": 4, "Tobiah Reck": 3, "Leopold Hartz": 18, "Junia Farrow": 7, "Mercy Tollund": 9}
var first_ := 0
func people():
	var L := Game.life
	first_ = L.homes.size()
	for p in data.places:
		match p[0]:
			"lamp":
				Game.I.lamp(p[1], p[3], p[2], "#ffb870", 1.05, true)
				L.nodes.append(Vector3(p[1], 0, p[3]))
			"smoke", "glow", "ember": pass
			_:
				if p[0] == "inn9":
					while L.inns.size() < 9:
						L.inns.append(null)
					L.inns[8] = [Vector3(p[1], 0, p[3]), p[4]]
				L.homes.append([Vector3(p[1], 0, p[3]), p[4]])
	L.smoke(data.places.filter(func(q): return q[0] == "smoke").map(func(q): return Vector3(q[1], q[2], q[3])))
	for z in range(-36, 96, 9):
		L.nodes.append(Vector3(X, 0, z))
	Game.I.doors_.more(data.doors)
	var r := RandomNumberGenerator.new()
	r.seed = 131
	var n := {"m": 0, "f": 0}
	var free_ := range(L.homes.size() - first_).filter(func(i): return not i in PLACE.values())
	var i := 0
	for s in Ash.SOULS:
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
		var o := {"job": "walk" if walks else ["w_sweep", "w_stand", "w_talk", "w_hammer", "w_mourn", "w_carry"][(i + h) % 6], "soul": s, "s": r.randf_range(.94, 1.03), "tint": Color.from_hsv(r.randf(), r.randf_range(0, .10), r.randf_range(.76, 1.0))}
		if walks:
			o.walk = true
		var f := L.add(k, p.x, p.z, d[1] + r.randf_range(-.8, .8), o)
		f.door = d[0]
	var j := 0
	for s in Ash.KIDS:
		var f := L.add(["f17", "f16", "f18"][j], X + 1.2 + j * .9, 30. + j, j * 1.3, {"job": "kid", "walk": true, "kid": true, "soul": s, "s": [.66, .64, .62][j]})
		f.door = L.homes[first_ + j][0]
		j += 1
	j = 0
	for s in Ash.WATCH:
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
	for q in Ash.PEOPLE:
		var o := Folk.new().setup(q[0], q[1], q[2], q[3], {"job": q[4], "story": true})
		Game.I.add_child(o)
		o.soul = [{"varric": "m"}.get(q[0], "f"), Ash.TALK[q[0]].name, Ash.TALK[q[0]].job]
		o.door = o.position
		Game.I.folk[q[0]] = o
# --- the way there and back ---
static func roads():
	var G := Game.I
	if not G.props.any(func(p): return p.o.has("doorA")):
		G.prop(30.6, -10.4, "Ride to the Cursed Wasteland", func(_p): ride_over(), {"doorA": 1, "mark": false})
	if is_instance_valid(Frost.I) and not G.props.any(func(p): return p.o.has("doorB")):
		G.prop(Frost.GATE.x, Frost.GATE.z + 6., "Ride to the Cursed Wasteland", func(_p): ride_over(), {"doorB": 1, "mark": false})
	if is_instance_valid(I) and not G.props.any(func(p): return p.o.has("homeA")):
		G.prop(GATE.x + 2.6, GATE.z + 3., "Ride back to Hearthcross", func(_p): Valley.ride_back(), {"homeA": 1, "mark": false})
		G.prop(GATE.x - 2.6, GATE.z + 3., "Ride to Frost Peaks", func(_p): Frost.ride_over(), {"homeB": 1, "mark": false})
static func first_stone() -> int:
	return Game.data.shrines.size() - Last.SHRINES.size() - Ash.SHRINES.size()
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
		if not "film:waste" in Game.S.met and not G.testing:
			Game.S.met.append("film:waste")
			Film.run(Threshold.arrive(), func(): G.music(); Game.ui.tip("waste"))
		else:
			G.music())
