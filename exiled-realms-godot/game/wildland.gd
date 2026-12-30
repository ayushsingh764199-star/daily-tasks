class_name Wildland extends Node3D
## The regions beside the story: one script for all of them. What is different in each stands in its book (Glow for the Mushroom Grove, …), in CFG.
static var at := {} # number of the land -> the land itself, once somebody has been there
static var data_ := {}
var id := 9
var B # the book
var land: Land
var dust: CPUParticles3D
var first_ := 0
var pets := [] # animals that belong here
var haze := 0. # 1: he can hardly see
var puff_t := 14.
var home_ := false # are the ones who came back already here?
static func X(i: int) -> float:
	return Lands.X[i]
static func town(p: Vector3) -> bool:
	var i := Lands.of(p.x)
	return i >= Lands.STORY and absf(p.x - X(i)) < Lands.book(i).CFG.land.x and p.z > -44 and p.z < Lands.book(i).CFG.land.y
static func open(i: int) -> Wildland:
	if is_instance_valid(at.get(i)):
		return at[i]
	var w := Wildland.new()
	w.id = i
	w.B = Lands.book(i)
	Game.I.add_child(w)
	return w
func _ready():
	name = "Wild%d" % id
	if not data_.has(id):
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://game/%s.json" % B.CFG.file))
		d.treesize = B.CFG.size
		data_[id] = d
	var data: Dictionary = data_[id]
	land = Land.new()
	land.id = id
	land.near_g = Game.land.near_g
	Lands.awake[id] = true
	add_child(land)
	land.open(data)
	at[id] = self
	Lands.build(id)
	Power.thin(land)
	var u: Array = B.CFG.dust
	dust = Caldera.puff(u[2], Vector3(15, 6, 15), u[1], Color(u[0], .85), 8.)
	dust.gravity = Vector3(.02, .03, .01)
	dust.direction = Vector3(.3, .4, .2)
	add_child(dust)
	for q in B.CFG.lights:
		var l := OmniLight3D.new()
		l.light_color = Color(q[3])
		l.light_energy = q[4]
		l.omni_range = q[5]
		l.position = Vector3(X(id) + q[0], maxf(0., Game.H(X(id) + q[0], q[1])) + q[2], q[1])
		l.distance_fade_enabled = true
		l.distance_fade_begin = 60.
		add_child(l)
	show_(false)
	people()
	if Game.I.state != "load":
		Game.I.places()
		Game.I.wilds.begin()
		Game.I.quests.all_start()
		if Game.I.boss == null and Game.I.state != "title":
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
	dust.position = p + Vector3(0, 2.6, 0)
	dust.visible = Game.I.home == null and Game.I.cfg.gfx != "Very low"
func _physics_process(dt: float):
	if not visible or Game.I.state == "paused" or Game.P == null:
		return
	for b in pets:
		b.tick(dt)
	haze = move_toward(haze, 0., dt * .22)
	if B.CFG.has("spores"):
		spores(dt)
## A cap that has been waiting for somebody to walk past. You see where it will go off. The blue ones only cloud the air; the pink ones sting as well.
func spores(dt: float):
	var G := Game.I
	var P := Game.P
	if G.state != "play" or G.boss or G.mini or G.home or not G.fight.is_empty() or P.dead > 0 or G.party.guest() or town(P.position) or P.speed < .5:
		return
	puff_t -= dt
	if puff_t <= 0.:
		puff_t = randf_range(24., 50.)
		puff(P.position + P.vel * randf_range(.5, 1.5), randf() < .5)
func puff(p: Vector3, sting: bool):
	var y := Game.H(p.x, p.z)
	var c := "#ff8ac8" if sting else "#8fb8ff"
	Game.fx.play("whisper", 1.5)
	Game.fx.warn(0, p.x, p.z, 2.8, 0, 1.6, 1, func():
		Game.fx.play("dodge", .7)
		Game.fx.burst(Vector3(p.x, y + .4, p.z), 70, c, 2.4, 2.0, .30, 2.6, 0)
		if Vector2(Game.P.position.x - p.x, Game.P.position.z - p.z).length() < 2.8:
			haze = 1.
			Game.ui.tip(B.CFG.tip)
		if sting:
			Game.I.blow(0, p.x, p.z, 2.8, 0, 1, Game.stat().hp * .12, p), c)
## What a cloud does to the eyes: for a few seconds there is only light.
func veil(G: Game):
	if haze > 0.:
		G.env.fog_density = lerpf(G.env.fog_density, .16, haze)
		G.env.fog_light_color = G.env.fog_light_color.lerp(Color("#8a78c8"), haze * .8)
func setup(_a: Dictionary):
	roads()
	if B.after() and not home_:
		back()
# --- the people ---
func people():
	var L := Game.life
	var C: Dictionary = B.CFG
	first_ = L.homes.size()
	for p in data_[id].places:
		match p[0]:
			"lamp":
				Game.I.lamp(p[1], p[3], p[2], C.lamp, .8, true)
				L.nodes.append(Vector3(p[1], 0, p[3]))
			"smoke": pass
			_:
				if p[0].begins_with("inn"):
					while L.inns.size() <= C.inn:
						L.inns.append(null)
					L.inns[C.inn] = [Vector3(p[1], 0, p[3]), p[4]]
				L.homes.append([Vector3(p[1], 0, p[3]), p[4]])
	L.smoke(data_[id].places.filter(func(q): return q[0] == "smoke").map(func(q): return Vector3(q[1], q[2], q[3])))
	for z in range(-36, 96, 9):
		L.nodes.append(Vector3(X(id), 0, z))
	Game.I.doors_.more(data_[id].doors)
	var r := RandomNumberGenerator.new()
	r.seed = 63 + id
	var n := {"m": 0, "f": 0}
	var free_ := range(L.homes.size() - first_).filter(func(i): return not i in C.place.values())
	var i := 0
	for s in B.SOULS:
		var k: String = C.old.get(s[1], C.body[s[0]][n[s[0]] % C.body[s[0]].size()])
		n[s[0]] += 1
		var h: int = C.place.get(s[1], free_[i % free_.size()])
		if not C.place.has(s[1]):
			i += 1
		var d: Array = L.homes[first_ + h]
		var walks: bool = i > free_.size() - 1 and not C.place.has(s[1])
		var q: float = d[1] + r.randf_range(-.6, .6)
		var p: Vector3 = d[0] + Vector3(sin(q), 0, cos(q)) * r.randf_range(1.9, 3.)
		if walks:
			p = L.nodes[-1 - (i * 3) % 12] + Vector3(r.randf_range(-1.5, 1.5), 0, 1)
		var o := {"job": "walk" if walks else ["w_sweep", "w_hammer", "w_draw", "w_stand", "w_talk", "w_carry"][(i + h) % 6], "soul": s, "s": r.randf_range(.94, 1.03), "tint": Color.from_hsv(r.randf(), r.randf_range(0, .10), r.randf_range(.82, 1.06))}
		if walks:
			o.walk = true
		var f := L.add(k, p.x, p.z, d[1] + r.randf_range(-.8, .8), o)
		f.door = d[0]
	small(B.KIDS, 24.)
	var j := 0
	for s in B.WATCH:
		var f := L.add("f12", X(id) + [-2.4, 2.4][j], C.land.y, 0., {"job": "w_stand", "guard": true, "soul": s, "s": 1.02})
		f.guard = true
		f.door = L.homes[first_][0]
		j += 1
	settle()
	for q in B.PETS:
		var b := Beast.new().setup(q[0], Vector3(q[1], 0, q[2]), q[3])
		add_child(b)
		pets.append(b)
	for q in C.story:
		var o := Folk.new().setup(q[0], X(id) + q[1], q[2], q[3], {"job": q[4], "story": true})
		Game.I.add_child(o)
		o.soul = [C.sex.get(q[0], "m"), B.TALK[q[0]].name, B.TALK[q[0]].job]
		o.door = o.position
		Game.I.folk[q[0]] = o
func small(l: Array, z: float):
	for j in l.size():
		var f := Game.life.add(["f17", "f16", "f18"][j % 3], X(id) + 2.4 + (j % 3) * .9, z + j, j * 1.3, {"job": "kid", "walk": true, "kid": true, "soul": l[j], "s": [.66, .64, .62][j % 3]})
		f.door = Game.life.homes[first_ + j][0]
func settle():
	for f in Game.life.folk:
		if Lands.of(f.home.x) == id and not f.has_meta("late"):
			f.set_meta("late", randf())
			Game.I.push_out(f, .5)
			f.position.y = Game.H(f.position.x, f.position.z)
			f.reset_physics_interpolation()
## The ones who came home at the end of the story.
func back():
	home_ = true
	small(B.HOME, 42.)
	settle()
	Game.I.quests.all_start()
# --- the way there and back ---
static func roads():
	var G := Game.I
	for b in Lands.EXTRA:
		var d: Array = b.CFG.door[0]
		var i: int = b.N
		if not G.props.any(func(p): return p.o.has("wild%d" % i)) and G.S.step >= G.at("prologue_2"):
			var o := {"wild%d" % i: 1, "mark": false}
			if Lands.of(d[1]) == 0:
				o.merge({"mark": true, "y": 2.2, "c": "#b088ff", "node": b.CFG.sign.call(d) if b.CFG.has("sign") else trail(d)}, true)
			G.prop(d[1], d[2], d[3], func(_p): ride_over(i), o)
		if is_instance_valid(at.get(i)) and not G.props.any(func(p): return p.o.has("back%d" % (20 + i))):
			G.prop(Lands.GATE[i].x + 2.6, Lands.GATE[i].z + 3., "Ride back to Hearthcross", func(_p): Valley.ride_back(), {"back%d" % (20 + i): 1, "mark": false})
			G.prop(Lands.GATE[i].x - 2.6, Lands.GATE[i].z + 3., "Go back to the Haunted Forest", func(_p): Game.ui.fade_in(func(): G.go_to(Vector3(d[1], 0, d[2] + 4.), 0.); G.setup(); G.music()), {"back%d" % (20 + i): 1, "mark": false})
## A row of small lights that lead off between the trees.
static func trail(d: Array) -> Node3D:
	var n := Node3D.new()
	var at_ := Vector3(d[1], Game.H(d[1], d[2]), d[2])
	for k in 15:
		var x := (k - 7) * .75 + .3 * sin(k * 2.1)
		var z := 1.2 * sin(k * .9) - .6
		var m := MeshInstance3D.new()
		m.mesh = load("res://world/grove/tree_g1_leaves.res") if k % 3 else load("res://world/grove/tree_g2_leaves.res")
		m.scale = Vector3.ONE * (.16 + .05 * ((k * 7) % 4))
		m.position = Vector3(x, Game.H(at_.x + x, at_.z + z) - at_.y - .06, z)
		m.rotation.y = k * 1.7
		n.add_child(m)
		var t := MeshInstance3D.new()
		t.mesh = load("res://world/grove/tree_g1_trunk.res") if k % 3 else load("res://world/grove/tree_g2_trunk.res")
		t.transform = m.transform
		n.add_child(t)
	var l := OmniLight3D.new()
	l.light_color = Color("#a08cff")
	l.light_energy = 2.2
	l.omni_range = 9.
	l.position.y = 1.4
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.
	n.add_child(l)
	return n
static func ride_over(i: int):
	var G := Game.I
	var b = Lands.book(i)
	Game.fx.play("ui", 1.6)
	Game.ui.fade_in(func():
		open(i)
		var s := Lands.first(i)
		if not s in Game.S.lit:
			Game.S.lit.append(s)
			Game.S.altar = s
		G.go_to(Lands.GATE[i] + Vector3(0, 0, -6), PI)
		G.wilds.begin()
		G.setup()
		if not b.CFG.film in Game.S.met and not G.testing:
			Game.S.met.append(b.CFG.film)
			Film.run(Lands.reel(i).arrive(), func(): G.music(); Game.ui.tip(b.CFG.tip))
		else:
			G.music())
## Everything a book adds to the game, once, at the start.
static func join():
	Wilds.fill()
	for b in Lands.EXTRA:
		Game.D.TALK.merge(b.TALK)
		Game.data.shrines.append_array(b.SHRINES)
		Game.data.sites.append_array(b.SITES)
		if Mini.WHO.has(b.WHO.keys()[0] if b.WHO.size() else "") or Side.CHARMS.has(b.CHARMS.keys()[0]):
			continue
		Words.BARK.merge(b.BARK)
		Words.REPLY.merge(b.REPLY)
		Words.KEEP.merge(b.KEEP)
		Tale.LINES.merge(b.LINES)
		Tale.STAGE.merge(b.STAGE)
		Mini.WHO.merge(b.WHO)
		Trials.READY.merge(b.READY)
		Trials.HARD.merge(b.HARD)
		Trials.LIST.append_array(b.WHO.keys())
		Side.CHARMS.merge(b.CHARMS)
		Side.COATS.merge(b.COATS)
		Vale.GIFT.merge(b.GIFT)
		Tale.FOE.append_array(b.FOE)
		for k in b.FOES:
			var f: Dictionary = Foe.KIND[b.FOES[k][0]].duplicate()
			f.merge(b.FOES[k][1], true)
			Foe.KIND[k] = f
