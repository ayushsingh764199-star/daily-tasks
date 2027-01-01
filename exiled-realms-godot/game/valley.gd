class_name Valley extends Node3D
## Cherry Blossom Valley, the third realm. It lies far to the west of the first land and is loaded the first time somebody goes there.
static var I: Valley
static var data := {}
const X := -2000.
const GATE := Vector3(X, 0, 178) # where the road comes over the pass
const SHRINE := Vector3(X, 0, -134)
const HALL := Vector2(X, -300) # Moonveil Cathedral
var land: Land
var petals: CPUParticles3D
var fall: MeshInstance3D
static func here(x: float) -> bool:
	return x < -900. and x > -3000.
## Is the hero there now?
static func in_() -> bool:
	return Game.P != null and here(Game.here().x)
static func town(p: Vector3) -> bool:
	return absf(p.x - X) < 54 and p.z > -26 and p.z < 100
static func open() -> Valley:
	if is_instance_valid(I):
		return I
	I = Valley.new()
	Game.I.add_child(I)
	return I
func _ready():
	name = "ValleyRealm"
	if data.is_empty():
		data = JSON.parse_string(FileAccess.get_file_as_string("res://game/valley.json"))
		data.treesize = [9.15, 6.91, 10.94, 7.23, 6.31, 9.11, 10.39, 11.66]
	land = Land.new()
	land.id = 1
	land.near_g = Game.land.near_g
	Lands.awake[1] = true
	add_child(land)
	land.open(data)
	I = self
	Lands.build(1)
	Power.thin(land)
	petals = CPUParticles3D.new()
	petals.amount = 110
	petals.lifetime = 7.
	petals.preprocess = 6.
	petals.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	petals.emission_box_extents = Vector3(17, 5, 17)
	petals.direction = Vector3(1, -.3, .4)
	petals.spread = 40.
	petals.initial_velocity_min = .3
	petals.initial_velocity_max = 1.1
	petals.gravity = Vector3(.10, -.16, .05)
	petals.angle_max = 360.
	petals.angular_velocity_min = -90.
	petals.angular_velocity_max = 90.
	petals.scale_amount_min = .6
	petals.scale_amount_max = 1.3
	petals.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var q := QuadMesh.new()
	q.size = Vector2(.055, .075)
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://tex/petal.png")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.roughness = .9
	q.material = m
	petals.mesh = q
	add_child(petals)
	show_(false)
	people()
	if Game.I.state != "load":
		Game.I.places()
		Game.I.wilds.begin()
		Game.I.quests.all_start()
		if Game.I.boss == null and Game.I.state != "title": # the things of the story that lie in this land
			Game.I.setup.call_deferred()
func show_(on: bool):
	if visible == on and petals.emitting == on:
		return
	visible = on
	petals.emitting = on
	land.visible = on
	RenderingServer.global_shader_parameter_set("eye", Game.I.cam.global_position)
func follow(p: Vector3, all := false):
	land.follow(p, all)
	petals.position = p + Vector3(0, 4., 0)
	petals.visible = Game.I.home == null and not Game.I.cfg.gfx in ["Low", "Very low"]

# --- the people of Moonpetal ---
const BODY := {"m": ["v00", "v04", "v06", "v02"], "f": ["v01", "v05", "v03", "v07"]}
const OLD := {"Old Corwen": "v02", "Osric Vane-Hill": "v06", "Hesper Lunt": "v07", "Toller Reeve": "v06", "Alder Crewe": "v06", "Nell Brandy": "v07", "Ines Marlow": "v03", "Greta Holm": "v07", "Rosa Hallam": "v01", "Dov Hallam": "v00", "Wilda Thorne": "v03", "Lowell Finn": "v00", "Coral Strand": "v05"}
const PLACE := {"Nell Brandy": 4, "Jory Pell": 10, "Asha": 3, "Greta Holm": 22, "Alder Crewe": 23, "Merrin Oake": 24, "Dov Hallam": 5, "Rosa Hallam": 5}
var first_ := 0 # the first of the valley's houses in Life.homes
func people():
	var L := Game.life
	first_ = L.homes.size()
	for p in data.places:
		match p[0]:
			"lamp":
				Game.I.lamp(p[1], p[3], p[2], "#ffc98a", .7, true)
				L.nodes.append(Vector3(p[1], 0, p[3]))
			"smoke": pass
			_:
				if p[0] == "inn3":
					L.inns[2] = [Vector3(p[1], 0, p[3]), p[4]]
				L.homes.append([Vector3(p[1], 0, p[3]), p[4]])
	L.smoke(data.places.filter(func(q): return q[0] == "smoke").map(func(q): return Vector3(q[1], q[2], q[3])))
	for z in range(-22, 96, 9):
		L.nodes.append(Vector3(X, 0, z))
	Game.I.doors_.more(data.doors)
	var r := RandomNumberGenerator.new()
	r.seed = 23
	var n := {"m": 0, "f": 0}
	var free_ := range(L.homes.size() - first_).filter(func(i): return not i in PLACE.values())
	var i := 0
	for s in Vale.SOULS:
		var k: String = OLD.get(s[1], BODY[s[0]][n[s[0]] % 3])
		n[s[0]] += 1
		var h: int = PLACE.get(s[1], free_[i % free_.size()])
		if not PLACE.has(s[1]):
			i += 1
		var d: Array = L.homes[first_ + h]
		var walks: bool = i > free_.size() - 6 and not PLACE.has(s[1])
		var q: float = d[1] + r.randf_range(-.6, .6)
		var p: Vector3 = d[0] + Vector3(sin(q), 0, cos(q)) * r.randf_range(1.9, 3.)
		if walks:
			p = L.nodes[-1 - (i * 3) % 12] + Vector3(r.randf_range(-1.5, 1.5), 0, 1)
		var o := {"job": "walk" if walks else ["w_sweep", "w_fold", "w_draw", "w_stand", "w_talk", "w_carry"][(i + h) % 6] if not s[1] in ["Rosa Hallam"] else "w_fold", "soul": s, "s": r.randf_range(.94, 1.02), "tint": Color.from_hsv(r.randf(), r.randf_range(0, .14), r.randf_range(.80, 1.08))}
		if walks:
			o.walk = true
		var f := L.add(k, p.x, p.z, d[1] + r.randf_range(-.8, .8), o)
		f.door = d[0]
	var j := 0
	for s in Vale.KIDS:
		var f := L.add(["f17", "f16", "f19", "f18"][j], X + 1.2 + j * .9, 30. + j, j * 1.3, {"job": "kid", "walk": true, "kid": true, "soul": s, "s": [.62, .66, .74, .60][j]})
		f.door = L.homes[first_ + j][0]
		j += 1
	j = 0
	for s in Vale.WATCH:
		var f := L.add("f12", X + [-2.2, 2.2][j], 101., 0., {"job": "w_stand", "guard": true, "soul": s, "s": 1.02})
		f.guard = true
		f.door = L.homes[first_][0]
		j += 1
	for f in L.folk:
		if here(f.home.x) and not f.has_meta("late"):
			f.set_meta("late", r.randf())
			Game.I.push_out(f, .5)
			f.position.y = Game.H(f.position.x, f.position.z)
			f.reset_physics_interpolation()
	for q in Vale.PEOPLE:
		var o := Folk.new().setup(q[0], q[1], q[2], q[3], {"job": q[4], "story": true})
		o.soul = [{"ren": "m"}.get(q[0], "f"), Game.D.TALK[q[0]].name, Game.D.TALK[q[0]].job]
		Game.I.add_child(o)
		Game.I.folk[q[0]] = o
# --- the way there and back ---
static func roads():
	var G := Game.I
	if not G.props.any(func(p): return p.o.has("pass")):
		var a: Vector3 = Vector3(16.4, 0, -10.2)
		G.prop(a.x, a.z, "Ride to Cherry Blossom Valley", func(_p): ride_over(), {"pass": 1, "mark": false})
	if is_instance_valid(I) and not G.props.any(func(p): return p.o.has("back")):
		G.prop(GATE.x + 2.6, GATE.z + 3., "Ride back to Hearthcross", func(_p): ride_back(), {"back": 1, "mark": false})
static func ride_over():
	var G := Game.I
	Game.fx.play("whistle" if ResourceLoader.exists("res://audio/sfx/x_whistle.ogg") else "ui", 1.6)
	Game.ui.fade_in(func():
		open()
		Game.arrive(25)
		G.go_to(GATE + Vector3(0, 0, -6), PI)
		G.wilds.begin()
		G.setup()
		if not "film:valley" in Game.S.met and not G.testing:
			Game.S.met.append("film:valley")
			Film.run(Reel.arrive(), func(): G.music(); Game.ui.tip("valley"))
		else:
			G.music())
static func ride_back():
	Game.ui.fade_in(func(): Game.I.go_to(Vector3(15., 0, -8.), 2.4); Game.I.setup(); Game.I.music())
# --- the parts of the story that only this land knows ---
func setup(a: Dictionary):
	match a.kind:
		"mirrors":
			for i in 3:
				mirror(i)
		"poem":
			Game.I.prop(a.at[0][0], a.at[0][1], a.act, func(_p): Game.ui.screen("vow"), {"q": 1, "y": 2.8, "c": "#ffb3cc", "mine": 1})
	roads()
const TRUE_ := 2 # the northern pond
## A mirror by a pond. In front of it petals drift past; in the glass they should drift the same way.
func mirror(i: int):
	var q: Array = data.ponds[i]
	var n := Node3D.new()
	n.rotation.y = q[2]
	var side := 1. if i != 1 else -1.
	var air := drift(Vector3(2.2, .9, .3), Vector3(side, -.12, 0), 34)
	air.position = Vector3(0, 1.7, 1.1)
	n.add_child(air)
	var glass := drift(Vector3(.42, .62, .01), [Vector3(-side, -.12, 0), Vector3(0, 1, 0), Vector3(side, -.12, 0)][i], 22, .55, .45)
	glass.position = Vector3(0, 1.35, .17)
	n.add_child(glass)
	Game.I.prop(q[0] + sin(q[2]) * 1.5, q[1] + cos(q[2]) * 1.5, "This mirror tells the truth", choose.bind(i), {"q": 1, "y": 3., "node": n, "c": "#cfe4ff"})
	n.position -= Vector3(sin(q[2]), 0, cos(q[2])) * 1.5
func drift(ext: Vector3, dir: Vector3, n: int, size := 1.3, sp := .8) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var q: QuadMesh = petals.mesh.duplicate()
	q.material = petals.mesh.material.duplicate()
	q.material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.material.albedo_color = Color(1., .62, .74)
	p.mesh = q
	p.amount = n
	p.lifetime = 1.7
	p.preprocess = 1.7
	p.local_coords = true
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = ext
	p.direction = dir
	p.spread = 6.
	p.initial_velocity_min = sp * .7
	p.initial_velocity_max = sp
	p.gravity = Vector3.ZERO
	p.angle_max = 360.
	p.scale_amount_min = size
	p.scale_amount_max = size * 1.5
	return p
func choose(p: Dictionary, i: int):
	var G := Game.I
	if i == TRUE_:
		Game.fx.play("gem")
		Game.fx.burst(p.pos + Vector3.UP * 1.5, 60, "#ffd9e4", 4, 2, .14, 1.4, -.5)
		G.party.tell("The glass clears. A child is walking in front of a procession, and there are two doors. The child has seen both.", 8)
		G.advance()
		return
	G.unprop(p)
	Game.fx.play("bad")
	G.party.tell(["In the glass the petals blow the other way. The mirror is lying, and now it is angry.", "In the glass the petals fall upwards. The mirror is lying, and now it is angry."][i], 5)
	for k in 3:
		var w := k * TAU / 3
		G.spawn("echo" if k else "hollow", p.pos.x + sin(w) * 5., p.pos.z + cos(w) * 5., G.foe_level(18), true)
## The vow stone: three lines, and how each of them ends.
const VOW := [
	["“My hand in yours,…”", "Tobin’s speech knew this one.", ["and I will hold on tight.", "until my hand is cold.", "and in the other hand, my sword."], 0],
	["“My name with yours,…”", "It is written inside the ring.", ["until the snow comes.", "until the doors open.", "until somebody forgets it."], 1],
	["“And if one day I am late,…”", "Nobody has told you this one. Think of what she has been doing for eleven years, and what it did to her.", ["then wait for me.", "then come and find me.", "then go in without me, and be happy."], 2]]
static var line := 0
static func vow(u: Ui, v: VBoxContainer):
	var q: Array = VOW[line]
	v.add_child(u.label(q[0], 44, Ui.INK, true))
	var h := u.label(q[1], 28, Ui.DIM)
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(h)
	for i in 3:
		var b := u.button("“…" + q[2][i] + "”", answer.bind(i))
		b.name = "vow%d" % i
		v.add_child(b)
static func answer(i: int):
	if i != VOW[line][3]:
		Game.fx.play("bad")
		line = 0
		Game.ui.close()
		Game.ui.say("The words fade off the stone. That was not what she promised. Read it again from the beginning.", 5)
		return
	Game.fx.play("ward")
	line += 1
	if line < 3:
		Game.ui.screen("vow")
		return
	line = 0
	Game.ui.close()
	Game.fx.burst(Vector3(X, Game.H(X, -131.) + 1.8, -131.), 80, "#ffd9e4", 5, 2.4, .16, 1.6, -.6)
	Game.ui.say("The stone drinks the ring like water. Up the hill, where there were only trees, a bell begins to ring.", 7)
	if Game.I.party.guest():
		Game.I.party.wish.rpc_id(1, "poem", "", 0)
	Game.I.advance()
