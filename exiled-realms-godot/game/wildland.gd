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
var rain: CPUParticles3D
var loops := [] # rain on the leaves, and the jungle when it is glad
var cat: Beast # whose house this is
var cat_t := 30.
var cat_o := Vector3.ZERO
var rock_t := 26.
var ear_t := {} # which stones are awake, and for how long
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
	if B.CFG.has("rain"):
		weather()
	if B.CFG.has("mine"):
		canyon()
	if B.CFG.has("tide"):
		loop_(["shell", "waves"])
		sea(1. if B.after() else 0., 0.)
	if B.CFG.has("herd"):
		loop_(["breeze", "hooves"])
		herd()
	if B.CFG.has("ice"):
		loop_(["icewind", "note"])
		ice()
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
	for l in loops:
		l.stream_paused = not on
	RenderingServer.global_shader_parameter_set("eye", Game.I.cam.global_position)
func follow(p: Vector3, all := false):
	land.follow(p, all)
	dust.position = p + Vector3(0, 2.6, 0)
	dust.visible = Game.I.home == null and Game.I.cfg.gfx != "Very low"
	if rain:
		rain.position = p + Vector3(0, 7.5, 0)
		rain.visible = Game.I.home == null
func _physics_process(dt: float):
	if not visible or Game.I.state == "paused" or Game.P == null:
		return
	for b in pets:
		b.tick(dt)
	haze = move_toward(haze, 0., dt * .22)
	if B.CFG.has("spores"):
		spores(dt)
	if B.CFG.has("rain"):
		sound(dt)
		current(dt)
		prowl(dt)
	if B.CFG.has("mine"):
		hum(dt)
		rockfall(dt)
		ears(dt)
	if B.CFG.has("tide"):
		surf(dt)
	if B.CFG.has("herd"):
		graze(dt)
	if B.CFG.has("ice"):
		frost(dt)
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
# --- the jungle: rain, a river that pulls, and somebody else's house ---
static func fallen(x: float) -> float: # how far the river has gone down since the wheel was turned
	return .5 if x < -19000. and x > -21000. and Canopy.after() else ebb if x < -23000. and x > -25000. else 0.
static var ebb := 3.2 # how far out the sea is, in the islands
func weather():
	rain = CPUParticles3D.new()
	rain.amount = 90 if Game.I.cfg.gfx == "Very low" else 170 if Game.I.cfg.gfx == "Low" else 320
	rain.lifetime = .62
	rain.preprocess = .6
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(9, .6, 9)
	rain.direction = Vector3(.05, -1, .03)
	rain.spread = 1.
	rain.gravity = Vector3.ZERO
	rain.initial_velocity_min = 13.
	rain.initial_velocity_max = 16.
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var q := QuadMesh.new()
	q.size = Vector2(.012, .62)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(.82, .92, .90, .34)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA # nothing thick right before the eyes
	m.distance_fade_min_distance = 1.5
	m.distance_fade_max_distance = 5.
	q.material = m
	rain.mesh = q
	add_child(rain)
	loop_(["rain", "jungle"])
	for f in data_[id].falls:
		fall_(f)
	calm(B.after())
## Sounds that go on all the time, and water that can be heard from far away.
func loop_(names: Array):
	for n in names:
		var a := AudioStreamPlayer.new()
		var s: AudioStreamOggVorbis = load("res://audio/sfx/x_%s.ogg" % n)
		s.loop = true
		a.stream = s
		a.bus = "Sfx"
		a.volume_db = -60.
		add_child(a)
		a.play()
		loops.append(a)
func fall_(f: Array):
	var a := AudioStreamPlayer3D.new()
	var s: AudioStreamOggVorbis = load("res://audio/sfx/x_falls.ogg")
	s.loop = true
	a.stream = s
	a.bus = "Sfx"
	a.unit_size = 9.
	a.max_distance = 80.
	a.position = Vector3(f[0], 4., f[1])
	a.set_meta("hall", f[1] < -300.)
	add_child(a)
	a.play()
	loops.append(a)
## The wheel has been turned: no rain, no falls over the Sanctuary, and half a metre less river.
func calm(on: bool):
	if rain:
		rain.emitting = not on
	for l in loops:
		if l.has_meta("hall") and l.get_meta("hall") and on:
			l.stop()
	var t := get_node_or_null("Built")
	if t:
		for m in t.get_children():
			if m is MeshInstance3D and m.material_override == load("res://mat/fall.tres") and m.position.z + m.get_aabb().get_center().z < -300.:
				m.visible = not on
	for w in land.get_children():
		if w.has_meta("water"):
			w.position.y = -.5 if on else 0.
	var c := get_node_or_null("Crack")
	if on and c == null:
		add_child(crack(X(id) + 204., 2.))
## Where the river goes now.
static func crack(x: float, z: float) -> Node3D:
	var n := Node3D.new()
	n.name = "Crack"
	for band in [[-1., 1.], [-1.5, -.98], [1.5, .98]]: # the dark in the middle, and an edge that glows and fades into the earth
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 27:
			var k := i / 26.
			var w := .04 + .62 * sin(k * PI) * (.72 + .30 * sin(i * 2.7) + .16 * sin(i * 5.3))
			var a := (k - .5) * 9.6
			var b := .55 * sin(i * .6) + .22 * sin(i * 1.7)
			for e in band:
				var p := Vector2(x + a * .55 + (e * w + b) * .83, z + a * .83 - (e * w + b) * .55)
				st.set_color(Color("#040203") if band[0] == -1. else Color("#ff6a2a", .85 if absf(e) < 1. else 0.))
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(p.x, Game.H(p.x, p.y) + .05, p.y))
		var m := MeshInstance3D.new()
		m.mesh = st.commit()
		var t := StandardMaterial3D.new()
		t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		t.vertex_color_use_as_albedo = true
		if band[0] != -1.:
			t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		t.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.material_override = t
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(m)
	var l := OmniLight3D.new()
	l.light_color = Color("#ff6a30")
	l.light_energy = 2.4
	l.omni_range = 9.
	l.position = Vector3(x, Game.H(x, z) + .8, z)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.
	n.add_child(l)
	var d := Caldera.puff(14, Vector3(1.6, .1, 2.6), .9, Color("#c0603a", .20), 3.4)
	d.direction = Vector3(.1, 1, 0)
	d.gravity = Vector3(.1, .5, 0)
	d.position = l.position - Vector3(0, .5, 0)
	n.add_child(d)
	return n
func sound(dt: float):
	var on: bool = Game.I.home == null
	loops[0].volume_db = move_toward(loops[0].volume_db, -60. if not rain.emitting else -15. if on else -27., dt * 30.)
	loops[1].volume_db = move_toward(loops[1].volume_db, (-24. if rain.emitting else -14.) if on else -34., dt * 14.)
## In the river it carries you along, towards the crack in the east.
func current(dt: float):
	var P := Game.P
	if P.air or P.dead > 0 or Game.I.state != "play" or Game.I.home or Game.wet(P.position.x, P.position.z) < .35:
		return
	var l: Array = data_[id].stream
	var k := -1
	var best := 81.
	for i in l.size() - 1:
		var d: float = Vector2(l[i][0] - P.position.x, l[i][1] - P.position.z).length_squared()
		if d < best:
			best = d
			k = i
	if k < 0:
		return
	var v := Vector2(l[k + 1][0] - l[k][0], l[k + 1][1] - l[k][1]).normalized() * dt * (.5 if B.after() else 1.3)
	P.position += Vector3(v.x, 0, v.y)
	Game.I.bound(P)
## A leopard. It says 'go away' once, and it means it. Whoever walks out of the ring is let go.
func prowl(dt: float):
	var G := Game.I
	var P := Game.P
	if cat:
		if cat.hold:
			cat.a.rotation.y = lerp_angle(cat.a.rotation.y, atan2(P.position.x - cat.position.x, P.position.z - cat.position.z), minf(1., dt * 5.))
			Beast.legs(cat.a, cat.st, 0., dt, 0., 1.)
		else:
			cat.tick(dt)
			if cat.position.distance_to(P.position) > 26.:
				cat.queue_free()
				cat = null
		return
	if G.state != "play" or G.boss or G.mini or G.home or not G.fight.is_empty() or P.dead > 0 or G.party.guest() or P.mounted or town(P.position) or P.position.z < -240. or P.speed < .5 or G.foes().any(func(f): return f.hp > 0 and f.position.distance_to(P.position) < 26.):
		return
	cat_t -= dt
	if cat_t <= 0.:
		cat_t = randf_range(70., 130.)
		crouch(atan2(P.vel.x, P.vel.z) + randf_range(-.6, .6))
func crouch(yaw_: float, need := 5.):
	var P := Game.P
	var p := P.position + Vector3(sin(yaw_), 0, cos(yaw_)) * 6.4
	if Game.wet(p.x, p.z) > .1 or absf(Game.H(p.x, p.z) - Game.H(P.position.x, P.position.z)) > 3.:
		return
	cat = Beast.new().setup("leopard", p)
	cat.hold = true
	add_child(cat)
	cat_o = P.position + (p - P.position) * .35
	Game.fx.play("growl", .7)
	Game.ui.tip(B.CFG.tip)
	Game.fx.warn(0, cat_o.x, cat_o.z, 6.6, 0, need, 1, func():
		if not is_instance_valid(cat) or not cat.hold:
			return
		cat.hold = false
		if Vector2(P.position.x - cat_o.x, P.position.z - cat_o.z).length() < 6.6 and P.dead <= 0 and Game.I.state == "play" and Game.I.film == null:
			Game.I.spawn("leopard", cat.position.x, cat.position.z, Game.I.foe_level(Lands.FOE[id]), true)
			cat.queue_free()
			cat = null
			Game.fx.play("roar", 1.5)
		else:
			cat.to = cat.position + (cat.position - P.position).normalized() * 30.
			cat.run = 3., "#d8e850")
# --- the badlands: a canyon that holds its breath ---
func canyon():
	loop_(["canyon", "tools"])
	for f in data_[id].falls:
		fall_(f)
func hum(dt: float):
	var on: bool = Game.I.home == null
	loops[0].volume_db = move_toward(loops[0].volume_db, -13. if on else -30., dt * 20.)
	loops[1].volume_db = move_toward(loops[1].volume_db, (-15. if town(Game.P.position) else -27.) if on and B.after() else -60., dt * 20.)
## Dust first, then a ring on the ground, and then the rocks.
func rockfall(dt: float):
	var G := Game.I
	var P := Game.P
	if G.state != "play" or G.boss or G.mini or G.home or not G.fight.is_empty() or P.dead > 0 or G.party.guest() or town(P.position) or P.speed < .5:
		return
	rock_t -= dt
	if rock_t <= 0.:
		rock_t = randf_range(26., 55.)
		drop(P.position + P.vel * randf_range(.6, 1.4))
		if randf() < .5:
			drop(P.position + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)))
func drop(p: Vector3, need := 1.7):
	var y := Game.H(p.x, p.z)
	var l := []
	for k in 5: # they are there from the start, only very high up
		var m := MeshInstance3D.new()
		m.mesh = load("res://world/rock.res")
		m.scale = Vector3.ONE * randf_range(.35, .8)
		m.rotation = Vector3(randf() * 6., randf() * 6., randf() * 6.)
		m.position = Vector3(p.x + randf_range(-1.3, 1.3), y + 24. + k * 1.6, p.z + randf_range(-1.3, 1.3))
		add_child(m)
		l.append(m)
		var t := m.create_tween()
		t.tween_interval(maxf(.01, need - .55 + k * .05))
		t.tween_property(m, "position:y", y + .1, .55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.tween_interval(2.4)
		t.tween_property(m, "position:y", y - 1.2, 1.)
		t.tween_callback(m.queue_free)
	Game.fx.play("stone" if Game.fx.has_method("stone") else "slam", 1.7)
	Game.fx.burst(Vector3(p.x, y + 7., p.z), 40, "#d0a080", 1.2, 1.4, .16, 2.4, 2)
	Game.fx.warn(0, p.x, p.z, 2.5, 0, need, 1, func():
		Game.fx.play("slam", .8)
		Game.fx.burst(Vector3(p.x, y + .4, p.z), 60, "#c89070", 3.4, 1.2, .24, 1.6, 3)
		if Vector2(Game.P.position.x - p.x, Game.P.position.z - p.z).length() < 2.5:
			Game.ui.tip(B.CFG.tip)
		Game.I.blow(0, p.x, p.z, 2.5, 0, 1, Game.stat().hp * .16, p), "#ffb070")
## Whoever runs past a stone that listens, wakes it. Whoever creeps does not. When the five are home, nobody listens any more.
func ears(dt: float):
	var G := Game.I
	var P := Game.P
	for k in ear_t.keys():
		ear_t[k] -= dt
		if ear_t[k] <= 0.:
			ear_t.erase(k)
	if B.after() or G.state != "play" or G.boss or G.mini or G.home or P.dead > 0 or G.party.guest() or P.speed < 3.2 or P.crouch:
		return
	for k in B.EARS.size():
		if not ear_t.has(k) and Vector2(P.position.x - B.EARS[k][0], P.position.z - B.EARS[k][1]).length() < 11.:
			wake(k)
func wake(k: int):
	var e: Array = B.EARS[k]
	ear_t[k] = 150.
	Game.ui.tip(B.CFG.tip)
	Game.fx.play("whisper", .6)
	Game.fx.burst(Vector3(e[0], Game.H(e[0], e[1]) + 2.6, e[1]), 40, "#ffb070", 1.6, 1.2, .14, 1.6, 0)
	var to := Vector2(Game.P.position.x - e[0], Game.P.position.z - e[1]).normalized() * 2.4
	Game.I.spawn("orer", e[0] + to.x, e[1] + to.y, Game.I.foe_level(Lands.FOE[id]), true)
## Two rails that go into the hill, and a cart that nobody has fetched.
static func rails_(d: Array) -> Node3D:
	var n := Node3D.new()
	var o := Vector3(d[1], Game.H(d[1], d[2]), d[2])
	var put := func(size: Vector3, mat: String, p: Vector3, r := Vector3.ZERO):
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = size
		m.mesh = b
		m.material_override = load("res://mat/%s.tres" % mat)
		m.position = p
		m.rotation = r
		n.add_child(m)
	for k in 11:
		var z := (k - 5) * .8
		put.call(Vector3(1.7, .10, .24), "timber", Vector3(0, Game.H(o.x, o.z + z) - o.y + .05, z), Vector3(0, .06 * sin(k * 2.1), 0))
	for k in 5:
		var a := (k - 2.5) * 1.6
		var ya := Game.H(o.x, o.z + a) - o.y
		var yb := Game.H(o.x, o.z + a + 1.6) - o.y
		for s in [-1., 1.]:
			put.call(Vector3(.08, .10, 1.64), "iron", Vector3(s * .52, (ya + yb) / 2 + .14, a + .8), Vector3(-atan2(yb - ya, 1.6), 0, 0))
	for s in [-1., 1.]:
		put.call(Vector3(.3, 3.4, .3), "timber", Vector3(s * 1.7, 1.5, -4.2), Vector3(0, 0, s * .06))
	put.call(Vector3(4.2, .34, .36), "timber", Vector3(0, 3.2, -4.2), Vector3(0, 0, .03))
	put.call(Vector3(3.0, 3.0, .2), "dark", Vector3(0, 1.5, -4.5))
	put.call(Vector3(1.1, .7, 1.6), "iron", Vector3(2.6, .55, -1.), Vector3(.1, .7, .5))
	var l := OmniLight3D.new()
	l.light_color = Color("#ffc47a")
	l.light_energy = 2.2
	l.omni_range = 9.
	l.position = Vector3(0, 2.2, -2.8)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.
	n.add_child(l)
	return n
# --- the islands: a sea that has gone out ---
var tide_t := 40.
var roll: MeshInstance3D # the wave that is on its way
var roll_v := 0.
var hit_ := false
## 0: it is kept behind the bronze door. 1: it is back. The boats that lie on the sand and the boats that float are two sets.
func sea(k: float, need := 5.):
	var to: float = B.CFG.tide * (1. - k)
	if need <= 0.:
		level(to)
	else:
		var t := create_tween()
		t.tween_method(level, ebb, to, need).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
func level(q: float):
	ebb = q
	for w in land.get_children():
		if w.has_meta("water"):
			w.position.y = -q
	var t := get_node_or_null("Built")
	if t:
		var up := [load("res://mat/hullup.tres"), load("res://mat/sailup.tres")]
		var low := [load("res://mat/hull.tres"), load("res://mat/sailc.tres")]
		for m in t.get_children():
			if m is MeshInstance3D and m.material_override in up:
				m.visible = q < .9
			elif m is MeshInstance3D and m.material_override in low:
				m.visible = q >= .9
func surf(dt: float):
	var G := Game.I
	var P := Game.P
	var on: bool = B.after()
	if G.state == "play" and absf(ebb - (0. if on else float(B.CFG.tide))) > .01 and G.film == null: # another save, or the film is over
		sea(1. if on else 0., 0.)
	loops[0].volume_db = move_toward(loops[0].volume_db, -80. if on else -14. if G.home == null else -30., dt * 24.)
	loops[1].volume_db = move_toward(loops[1].volume_db, -80. if not on else -13. if G.home == null else -28., dt * 24.)
	if roll:
		roll.position.z += roll_v * dt
		roll.position.y = -.9 + .25 * sin(Time.get_ticks_msec() * .004)
		if not hit_ and roll.position.z > P.position.z - .6:
			hit_ = true
			if G.home == null and absf(roll.position.x - P.position.x) < 48. and P.jy + Game.H(P.position.x, P.position.z) < .45 and not P.air:
				Game.fx.play("splash", .8)
				Game.fx.burst(P.position + Vector3(0, .6, 0), 60, "#d8f4f4", 3., 1.2, .2, 2., 2)
				G.blow(0, P.position.x, P.position.z, 2., 0, 1, Game.stat().hp * .14, P.position - Vector3(0, 0, 3.))
		if roll.position.z > roll.get_meta("end"):
			roll.queue_free()
			roll = null
	if P.dead > 0 or G.home or G.state != "play":
		return
	if Lands.of(P.position.x) != id: # he has travelled on: this sea has no say there
		return
	if absf(P.position.x - X(id)) > 322. or P.position.z > 206. or P.position.z < -448.: # deep water brings everybody back
		Game.ui.say("The current is stronger than you are. It carries you home.") if Game.ui.has_method("say") else null
		G.go_to(Vector3(Lands.HOME[id].x, 0, Lands.HOME[id].y), PI)
		return
	if on or roll or G.boss or G.mini or not G.fight.is_empty() or G.party.guest() or town(P.position) or P.speed < .5 or Game.H(P.position.x, P.position.z) > .45:
		return
	tide_t -= dt
	if tide_t <= 0.:
		tide_t = randf_range(45., 80.)
		wave()
func wave(far := 78., v := 15.):
	var P := Game.P
	Game.ui.tip(B.CFG.tip)
	for k in 3:
		get_tree().create_timer(.7 * k).timeout.connect(func(): Game.fx.play("bell", .9))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pt := func(i: int, j: int) -> Vector3: # a long back, and a lip that falls over
		var a := j / 7.
		return Vector3((i - 24) * 2., 2.4 * sin(a * 2.3) * (1. - .22 * absf(sin(i * .37))), -3.4 + 4.6 * a - .8 * maxf(0., a - .75) * 4. + 1.4 * sin(i * .21))
	for i in 48:
		for j in 7:
			for q in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				st.set_color(Color(1. if j > 4 else .62, 1, 1))
				st.set_uv(Vector2((i + q[0]) * 2., (j + q[1]) * .7))
				st.add_vertex(pt.call(i + q[0], j + q[1]))
	st.generate_normals()
	roll = MeshInstance3D.new()
	roll.mesh = st.commit()
	roll.material_override = load("res://mat/fall.tres")
	roll.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	roll.position = Vector3(P.position.x, -.9, P.position.z - far)
	roll.set_meta("end", P.position.z + 46.)
	roll_v = v
	hit_ = false
	add_child(roll)
## A small boat that lies in the sand, a long way from any water, with its lantern lit.
static func boat_(d: Array) -> Node3D:
	var n := Node3D.new()
	var put := func(size: Vector3, mat: String, p: Vector3, r := Vector3.ZERO):
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = size
		m.mesh = b
		m.material_override = load("res://mat/%s.tres" % mat)
		m.position = p
		m.rotation = r
		n.add_child(m)
	for s in [-1., 1.]:
		for k in 5:
			var z := (k - 2) * .92
			var w: float = [.52, .74, .80, .66, .30][k]
			for q in 3:
				put.call(Vector3(.07, .27, 1.02), "wood", Vector3(s * (w * (.62 + .19 * q)), .18 + .24 * q, z), Vector3(0, s * [-.24, -.12, .06, .26, .40][k], -s * (.62 - .2 * q)))
		put.call(Vector3(.08, .08, 3.6), "azure", Vector3(s * .74, .84, -.2), Vector3(0, s * .04, 0))
	put.call(Vector3(.8, .08, 4.2), "timber", Vector3(0, .10, 0))
	for z in [-1.0, .5]:
		put.call(Vector3(1.42, .06, .28), "wood", Vector3(0, .58, z))
	put.call(Vector3(.10, 2.3, .10), "timber", Vector3(0, 1.2, 1.9), Vector3(-.1, 0, 0))
	put.call(Vector3(.20, .28, .20), "lit", Vector3(0, 2.15, 1.74))
	n.rotation = Vector3(.04, .5, .16)
	var l := OmniLight3D.new()
	l.light_color = Color("#a8f0ff")
	l.light_energy = 2.0
	l.omni_range = 8.
	l.position = Vector3(0, 2.0, 1.5)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.
	n.add_child(l)
	return n
# --- the savanna: ten thousand and four ---
var stand := [] # [multimesh, [[angle, radius, scale, phase], …]] for every kind
var go_ := false # do they walk?
var rush_t := 0.
var rush := [] # those who have been startled
var whirl: Node3D
var whirl_t := 45.
var whirl_v := Vector3.ZERO
func herd():
	var h: Dictionary = B.HERD
	var R := RandomNumberGenerator.new()
	R.seed = 1004
	for k in h.kinds:
		var n := int(h.n * k[1] * (.55 if Game.I.cfg.gfx == "Very low" else 1.))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = load("res://world/savanna/herd_%s.res" % k[0])
		mm.instance_count = n
		var l := []
		for i in n:
			var a := R.randf() * TAU
			while absf(sin(a)) < .20 and cos(a) > 0.: # the road stays free
				a = R.randf() * TAU
			l.append([a, sqrt(lerpf(h.r[0] * h.r[0], h.r[1] * h.r[1], R.randf())), R.randf_range(.86, 1.12), R.randf()])
		var m := MultiMeshInstance3D.new()
		m.multimesh = mm
		var sm := ShaderMaterial.new()
		sm.shader = load("res://mat/herd.gdshader")
		sm.set_shader_parameter("tall", 2.0 if k[0] == "antelope" else 4.4)
		m.material_override = sm
		m.name = "Herd_" + k[0]
		m.custom_aabb = AABB(Vector3(h.at[0] - 130., -4., h.at[1] - 130.), Vector3(260., 24., 260.))
		m.visibility_range_end = 190.
		add_child(m)
		stand.append([mm, l])
	herd_go(B.after())
## Before: they stand in a ring, and all of them look at the tree. After: they walk round it, on the oldest path.
func herd_go(on: bool):
	go_ = on
	for q in stand:
		for i in q[1].size():
			q[0].set_instance_color(i, Color.WHITE)
			q[0].set_instance_custom_data(i, Color(q[1][i][3], .92 if on else 0., 0, 0))
	step_(0.)
func step_(dt: float):
	var h: Dictionary = B.HERD
	for q in stand:
		for i in q[1].size():
			var e: Array = q[1][i]
			var r: float = e[1] + (22. if go_ else 0.)
			if go_:
				e[0] = fposmod(e[0] + dt * 1.5 / r, TAU)
			var x: float = h.at[0] + sin(e[0]) * r
			var z: float = h.at[1] + cos(e[0]) * r
			var y_: float = e[0] + (PI / 2 if go_ else PI + .10 * sin(e[3] * 40.))
			q[0].set_instance_transform(i, Transform3D(Basis(Vector3.UP, y_).scaled(Vector3.ONE * e[2]), Vector3(x, Game.H(x, z), z)))
func graze(dt: float):
	var G := Game.I
	var P := Game.P
	loops[0].volume_db = move_toward(loops[0].volume_db, -13. if G.home == null else -30., dt * 20.)
	var d := Vector2(P.position.x - B.HERD.at[0], P.position.z - B.HERD.at[1]).length()
	loops[1].volume_db = move_toward(loops[1].volume_db, (-10. - maxf(0., d - 100.) * .10 if G.home == null else -40.) if go_ else -80., dt * 24.)
	if G.film == null and G.state == "play" and go_ != B.after():
		herd_go(B.after())
	if go_ and d < 210.:
		step_(dt)
	for r in rush.duplicate():
		r.n.position += r.v * dt
		r.n.position.y = Game.H(r.n.position.x, r.n.position.z)
		Beast.legs(r.a, r.s, 6.5, dt)
		r.t -= dt
		if not r.hit and Vector2(r.n.position.x - P.position.x, r.n.position.z - P.position.z).length() < 1.3 and not P.air:
			for w in rush:
				w.hit = true
			G.blow(0, P.position.x, P.position.z, 1.6, 0, 1, Game.stat().hp * .13, r.n.position - r.v * .2)
		if r.t <= 0.:
			r.n.queue_free()
			rush.erase(r)
	rush_t = maxf(0., rush_t - dt)
	spin(dt)
	if G.state != "play" or G.home or P.dead > 0:
		return
	if d < 130.: # nobody walks through a giraffe
		for q in stand:
			for e in q[1]:
				var r2: float = e[1] + (22. if go_ else 0.)
				var o := Vector2(P.position.x - B.HERD.at[0] - sin(e[0]) * r2, P.position.z - B.HERD.at[1] - cos(e[0]) * r2)
				var l := o.length()
				if l < .75 and P.jy < 1.2:
					var to := Walls.push(P.position + Vector3(o.x, 0, o.y).normalized() * (.75 - l), .4)
					P.position.x = to.x
					P.position.z = to.z
				if l < 6. and not go_ and rush_t <= 0. and P.speed > 3.2 and not P.crouch and G.boss == null and G.mini == null and G.fight.is_empty() and not G.party.guest():
					bolt(Vector3(P.position.x, 0, P.position.z), e[0])
## The nearest ones start. You hear them first, and you see where they will come through.
func bolt(p: Vector3, a: float):
	rush_t = 16.
	Game.ui.tip(B.CFG.tip)
	Game.fx.play("heavy" if ResourceLoader.exists("res://audio/sfx/x_heavy.ogg") else "slam", 1.3)
	var v := Vector3(cos(a), 0, -sin(a)) * 11. # along the ring, not towards the tree
	var q := p + Game.P.vel * .5
	Game.fx.warn(2, q.x - v.x * 1.4, q.z - v.z * 1.4, 30., atan2(v.x, v.z), 1.3, .075, func(): pass, "#ffd070")
	for k in 5:
		var n := Node3D.new()
		add_child(n)
		var s := v.cross(Vector3.UP).normalized() * randf_range(-1.7, 1.7)
		n.position = q - v * (1.55 + .16 * k) + s
		n.rotation.y = atan2(v.x, v.z)
		var c := Actor.new("antelope")
		n.add_child(c)
		rush.append({"n": n, "a": c, "s": {"ph": randf() * 6., "g": 0.}, "v": v * randf_range(.95, 1.05), "t": 4.2, "hit": false})
## A whirl of dust that goes for a walk. It means no harm, but it does not look where it is going.
func spin(dt: float):
	var G := Game.I
	var P := Game.P
	if whirl:
		whirl.position += whirl_v * dt
		whirl.position.y = Game.H(whirl.position.x, whirl.position.z)
		whirl.rotation.y += dt * 5.
		whirl_v = whirl_v.rotated(Vector3.UP, sin(Time.get_ticks_msec() * .0009) * dt * .9)
		var d := Vector2(whirl.position.x - P.position.x, whirl.position.z - P.position.z).length()
		var left: float = whirl.get_meta("left") - dt
		whirl.set_meta("left", left)
		if d < 1.9 and not whirl.get_meta("hit") and G.home == null and P.dead <= 0:
			whirl.set_meta("hit", true)
			haze = 1.
			Game.ui.tip(B.CFG.tip)
			Game.fx.play("dodge", .6)
			G.blow(0, P.position.x, P.position.z, 1.9, 0, 1, Game.stat().hp * .06, whirl.position)
		if left <= 0. or town(whirl.position):
			for c in whirl.get_children():
				if c is CPUParticles3D:
					c.emitting = false
			var w := whirl
			whirl = null
			get_tree().create_timer(2.).timeout.connect(func(): if is_instance_valid(w): w.queue_free())
		return
	if G.state != "play" or G.boss or G.mini or G.home or not G.fight.is_empty() or P.dead > 0 or G.party.guest() or town(P.position) or P.speed < .5:
		return
	whirl_t -= dt
	if whirl_t <= 0.:
		whirl_t = randf_range(50., 90.)
		var a := randf() * TAU
		twist(P.position + Vector3(sin(a), 0, cos(a)) * 17., -Vector3(sin(a), 0, cos(a)) * 2.6)
func twist(p: Vector3, v: Vector3):
	whirl = Node3D.new()
	whirl.position = Vector3(p.x, Game.H(p.x, p.z), p.z)
	whirl.set_meta("left", 15.)
	whirl.set_meta("hit", false)
	whirl_v = v
	for k in 3: # narrow below, wide above
		var c := Caldera.puff(26, Vector3(.25 + .45 * k, .8, .25 + .45 * k), .55 + .35 * k, Color("#d8b070", .30), 1.1)
		c.position.y = .7 + 1.5 * k
		c.gravity = Vector3(0, 1.2, 0)
		c.orbit_velocity_min = 0.
		c.tangential_accel_min = 7.
		c.tangential_accel_max = 11.
		c.radial_accel_min = -7.
		c.radial_accel_max = -4.
		c.preprocess = 0.
		c.visible = true
		whirl.add_child(c)
	add_child(whirl)
	Game.fx.play("whisper", .7)
## Ten thousand hoof prints that go over the ridge, and a gourd with a light in it.
static func prints_(d: Array) -> Node3D:
	var n := Node3D.new()
	var o := Vector3(d[1], Game.H(d[1], d[2]), d[2])
	var R := RandomNumberGenerator.new()
	R.seed = 7
	var cm := CylinderMesh.new()
	cm.top_radius = .07
	cm.bottom_radius = .07
	cm.height = .02
	cm.radial_segments = 7
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = cm
	mm.instance_count = 180
	for k in 180:
		var x := R.randf_range(-1.7, 1.7)
		var z := R.randf_range(-6., 6.)
		mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3(1., 1., 1.5)), Vector3(x, Game.H(o.x + x, o.z + z) - o.y + .03, z)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color("#5a3c20")
	sm.roughness = 1.
	mi.material_override = sm
	n.add_child(mi)
	var put := func(size: Vector3, mat: String, p: Vector3, r := Vector3.ZERO):
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = size
		m.mesh = b
		m.material_override = load("res://mat/%s.tres" % mat)
		m.position = p
		m.rotation = r
		n.add_child(m)
	for s in [-1., 1.]:
		put.call(Vector3(.14, 2.9, .14), "timber", Vector3(s * 2.3, 1.3, -2.), Vector3(0, 0, s * .06))
		for k in 3:
			put.call(Vector3(.20, .10, .20), "red", Vector3(s * 2.3, 1.9 + .28 * k, -2.))
	put.call(Vector3(5.2, .10, .10), "timber", Vector3(0, 2.7, -2.))
	put.call(Vector3(.24, .30, .24), "lit", Vector3(0, 2.35, -2.))
	var l := OmniLight3D.new()
	l.light_color = Color("#ffd080")
	l.light_energy = 2.0
	l.omni_range = 8.
	l.position = Vector3(0, 2.0, -1.4)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.
	n.add_child(l)
	return n
# --- the frozen sea: one note, and a great many words ---
var crack_t := 20.
var storm := 0. # 0: clear. 1: he can see as far as his hand
var storm_t := 80.
var storm_left := 0.
var cold_t := 0.
var drift: CPUParticles3D
var sky_: MeshInstance3D # the northern lights
var said := [] # [node, line, seconds until it is there again]
var note_ := true
var hole: Node3D
func ice():
	var n := 60 if Game.I.cfg.gfx == "Very low" else 120 if Game.I.cfg.gfx == "Low" else 220
	drift = Caldera.puff(n, Vector3(13, 4, 13), .10, Color(1.05, 1.1, 1.2, .9), 1.3)
	drift.direction = Vector3(1, -.12, .35)
	drift.spread = 6.
	drift.initial_velocity_min = 12.
	drift.initial_velocity_max = 17.
	drift.gravity = Vector3.ZERO
	drift.emitting = false
	add_child(drift)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3: # three curtains, one behind the other
		for i in 48:
			for q in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				var u: float = (i + q[0]) / 48.
				st.set_uv(Vector2(u, q[1]))
				st.set_color(Color(k / 3., 1, 1))
				st.add_vertex(Vector3((u - .5) * 620., 62. + 16. * k + 58. * q[1], -170. - 50. * k + 26. * sin(u * 9. + k * 2.) + 12. * sin(u * 23. + k)))
	sky_ = MeshInstance3D.new()
	sky_.mesh = st.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://mat/aurora.gdshader")
	sky_.material_override = m
	sky_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sky_)
	for w in B.WORDS:
		var o := Node3D.new()
		o.position = Vector3(w[0], Game.H(w[0], w[1]) + w[2], w[1])
		o.add_child(lump_(.55 + .25 * fmod(absf(w[0] * .37), 1.), int(w[1])))
		add_child(o)
		said.append([o, w[3], 0.])
	hold_(not B.after())
## A word, the way it looks when it has got stuck.
static func lump_(s: float, sd: int) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var R := RandomNumberGenerator.new()
	R.seed = sd
	for k in 9: # splinters that all grow out of one place
		var d := Vector3(R.randfn(), R.randfn() * .7, R.randfn()).normalized()
		var a := d.cross(Vector3(.3, 1., .2)).normalized()
		var b := d.cross(a)
		var l := R.randf_range(.45, 1.) * s
		var r := l * R.randf_range(.16, .26)
		for i in 5:
			var p0 := (a * cos(i * TAU / 5) + b * sin(i * TAU / 5)) * r + d * l * .25
			var p1 := (a * cos((i + 1) * TAU / 5) + b * sin((i + 1) * TAU / 5)) * r + d * l * .25
			for q in [[p0, p1, d * l], [p1, p0, -d * l * .1]]:
				for z in q:
					st.set_color(Color.WHITE)
					st.set_uv(Vector2(z.x + z.z, z.y))
					st.add_vertex(z)
	st.generate_normals()
	st.generate_tangents()
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = load("res://mat/held.tres")
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end = 90.
	return n
## The rings that hang round the rock, and the words along the roads: as long as she sings.
func hold_(on: bool):
	note_ = on
	var t := get_node_or_null("Built")
	if t:
		for m in t.get_children():
			if m is MeshInstance3D and m.material_override == load("res://mat/held.tres"):
				m.visible = on
	for w in said:
		w[0].visible = on
		w[2] = 0.
	if sky_:
		sky_.material_override.set_shader_parameter("alive", 0. if on else 1.)
	if not on and get_node_or_null("Stair") == null:
		add_child(stair_())
	if get_node_or_null("Stair"):
		get_node("Stair").visible = not on
## Under the clearest ice of all: steps that go round and down, smaller and smaller, and a light where they end.
func stair_() -> Node3D:
	var n := Node3D.new()
	n.name = "Stair"
	var c: Array = B.STAIR
	n.position = Vector3(c[0], Game.H(c[0], c[1]) + .03, c[1])
	var disc := func(r: float, y: float, m: Material):
		var d := MeshInstance3D.new()
		var q := CylinderMesh.new()
		q.top_radius = r
		q.bottom_radius = r
		q.height = .02
		q.radial_segments = 28
		d.mesh = q
		d.material_override = m
		d.position.y = y
		n.add_child(d)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("#0a2a40")
	dark.roughness = .05
	dark.metallic_specular = .8
	disc.call(3.3, 0., dark)
	for k in 46:
		var f := k / 46.
		var r := 2.9 * pow(1. - f, 1.35) + .22
		var b := MeshInstance3D.new()
		var q := BoxMesh.new()
		q.size = Vector3(1.0 * (r / 3.) + .05, .012, .42 * (r / 3.) + .02)
		b.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color("#9cc4d8").lerp(Color("#ffe8b8"), f * f).darkened(.10 + .35 * sin(f * PI))
		b.material_override = m
		b.position = Vector3(r * .82 * sin(k * .42), .018 + .0004 * k, r * .82 * cos(k * .42))
		b.rotation.y = k * .42
		n.add_child(b)
	disc.call(.20, .05, Boss.glow("#ffe8b0", 2.4))
	var l := OmniLight3D.new()
	l.light_color = Color("#ffe0a8")
	l.light_energy = 1.6
	l.omni_range = 7.
	l.position.y = 1.
	l.distance_fade_enabled = true
	l.distance_fade_begin = 50.
	n.add_child(l)
	return n
func safe_(p: Vector3) -> bool: # where a storm cannot get at him: by a lamp, in the lee of a house, by a fire
	return town(p) or data_[id].places.any(func(q): return Vector2(q[1] - p.x, q[3] - p.z).length() < 8.5) or data_[id].spots.any(func(q): return Vector2(q[0] - p.x, q[1] - p.z).length() < 8.)
func flagged(p: Vector3) -> bool: # Tor’s paths hold
	for r in data_[id].roads:
		for q in r:
			if Vector2(q[0] - p.x, q[1] - p.z).length_squared() < 30.:
				return true
	return false
func frost(dt: float):
	var G := Game.I
	var P := Game.P
	var in_: bool = G.home != null
	if G.film == null and G.state == "play" and note_ == B.after(): # another save, or the film is over
		hold_(not B.after())
	loops[0].volume_db = move_toward(loops[0].volume_db, lerpf(-15., -5., storm) if not in_ else -30., dt * 20.)
	loops[1].volume_db = move_toward(loops[1].volume_db, -80. if not note_ else -38. if in_ else -30. + 14. * clampf(1. - (P.position.z + 330.) / 420., 0., 1.), dt * 24.)
	if sky_:
		sky_.visible = not in_
		sky_.position = Vector3(P.position.x * .85 + X(id) * .15, 0, P.position.z)
		sky_.material_override.set_shader_parameter("bright", (.34 + .66 * clampf(Game.life.n, 0., 1.)) * (1. - storm))
	for w in said:
		if w[2] > 0.:
			w[2] -= dt
			if w[2] <= 0. and note_:
				w[0].visible = true
			continue
		if not w[0].visible:
			continue
		w[0].rotation.y += dt * .25
		if G.state == "play" and not in_ and Vector2(w[0].position.x - P.position.x, w[0].position.z - P.position.z).length() < 2.3:
			w[2] = 240.
			w[0].visible = false
			Game.fx.play("bell", 1.7)
			Game.fx.burst(w[0].position, 34, "#c8f0ff", 1.6, 1., .10, 1.4, 1)
			Game.ui.say(w[1], 5.)
	blow_(dt)
	if hole:
		var l: float = hole.get_meta("left") - dt
		hole.set_meta("left", l)
		if l <= 0.:
			hole.queue_free()
			hole = null
	if G.state != "play" or G.boss or G.mini or in_ or not G.fight.is_empty() or P.dead > 0 or G.party.guest() or town(P.position) or P.speed < .5:
		return
	crack_t -= dt
	if crack_t <= 0.:
		crack_t = randf_range(13., 24.)
		if P.position.z < -50. and Game.H(P.position.x, P.position.z) < 1.4 and not flagged(P.position):
			split(P.position + P.vel * randf_range(.5, 1.1))
## You hear it first. Then you see where it will break.
func split(p: Vector3, need := 1.7):
	if Game.wet(p.x, p.z) > .1:
		return
	Game.ui.tip(B.CFG.tip)
	Game.fx.play("crack")
	Game.fx.warn(0, p.x, p.z, 2.5, 0, need, 1, func():
		var y := Game.H(p.x, p.z)
		Game.fx.play("splash", .7)
		Game.fx.burst(Vector3(p.x, y + .3, p.z), 60, "#d0ecf8", 3., 1.2, .18, 2., 2)
		if hole:
			hole.queue_free()
		hole = Node3D.new()
		hole.set_meta("left", 7.)
		hole.position = Vector3(p.x, y, p.z)
		var m := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 1.7
		c.bottom_radius = 1.7
		c.height = .04
		m.mesh = c
		m.material_override = load("res://mat/pane.tres")
		m.position.y = .05
		hole.add_child(m)
		for k in 8:
			var b := MeshInstance3D.new()
			var q := BoxMesh.new()
			q.size = Vector3(1.1, .22, .8)
			b.mesh = q
			b.material_override = load("res://mat/glac.tres")
			b.position = Vector3(1.9 * sin(k * .785), .18, 1.9 * cos(k * .785))
			b.rotation = Vector3(.45 * cos(k * 2.), k * .785, .4 * sin(k * 1.7))
			hole.add_child(b)
		add_child(hole)
		Game.I.blow(0, p.x, p.z, 2.5, 0, 1, Game.stat().hp * .15, p), "#8ae0ff")
## A white wall that hums. By a lamp it only looks at him.
func blow_(dt: float):
	var G := Game.I
	var P := Game.P
	if storm_left > 0. and (B.after() or G.boss or G.mini or G.film):
		storm_left = 0.
	storm = move_toward(storm, 1. if storm_left > 0. else 0., dt * (.22 if storm_left > 0. else .5))
	drift.emitting = storm > .15 and G.home == null
	drift.position = P.position + Vector3(-7., 2.4, -2.)
	if storm_left > 0.:
		if G.state != "play":
			return
		storm_left -= dt
		cold_t -= dt
		if storm > .95 and cold_t <= 0. and G.home == null and P.dead <= 0 and not safe_(P.position):
			cold_t = 1.5
			if P.hp > Game.stat().hp * .30: # it hurts, but it does not kill
				P.hp -= Game.stat().hp * .03
				Game.fx.play("whisper", 1.4)
		return
	if B.after() or G.state != "play" or G.boss or G.mini or G.home or not G.fight.is_empty() or P.dead > 0 or town(P.position) or P.speed < .5:
		return
	storm_t -= dt
	if storm_t <= 0.:
		gale()
func gale(sec := 22.):
	storm_t = randf_range(110., 170.)
	storm_left = sec
	cold_t = 3.
	Game.ui.tip(B.CFG.tip)
	Game.ui.say("A storm. Get to a lamp, or behind a wall." )
	Game.fx.play("whisper", .5)
## Five words that somebody has dropped on the way, one after the other.
static func words_(d: Array) -> Node3D:
	var n := Node3D.new()
	var o := Vector3(d[1], Game.H(d[1], d[2]), d[2])
	for k in 5:
		var m := lump_(.5 + .09 * k, k + 3)
		var x := (k - 2) * 1.15
		var z := .7 * sin(k * 1.4)
		m.position = Vector3(x, Game.H(o.x + x, o.z + z) - o.y + 1.1 + .22 * sin(k * 2.2), z)
		m.visibility_range_end = 60.
		n.add_child(m)
	for s in [-1., 1.]:
		var p := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(.10, 2.6, .10)
		p.mesh = b
		p.material_override = load("res://mat/timber.tres")
		p.position = Vector3(s * 3.2, 1.1, -.6)
		p.rotation.z = s * .05
		n.add_child(p)
		var f := MeshInstance3D.new()
		var q := BoxMesh.new()
		q.size = Vector3(.5, .32, .02)
		f.mesh = q
		f.material_override = load("res://mat/red.tres")
		f.position = Vector3(s * 3.2 + .30, 2.2, -.6)
		n.add_child(f)
	var l := OmniLight3D.new()
	l.light_color = Color("#a8e8ff")
	l.light_energy = 2.4
	l.omni_range = 9.
	l.position.y = 1.5
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.
	n.add_child(l)
	return n
## Two wet feet, again and again, off between the ferns.
static func steps_(d: Array) -> Node3D:
	var n := Node3D.new()
	var o := Vector3(d[1], Game.H(d[1], d[2]), d[2])
	for k in 9:
		var z := (k - 4) * .8
		var x := .30 if k % 2 else -.10
		for q in [[.13, .21], [.17, -.15]]: # larger than life: they have to be seen between the ferns
			var m := MeshInstance3D.new()
			var c := CylinderMesh.new()
			c.top_radius = q[0]
			c.bottom_radius = q[0]
			c.height = .015
			m.mesh = c
			m.material_override = Boss.glow("#9affc8", 2.2)
			m.position = Vector3(x, Game.H(o.x + x, o.z + z + q[1]) - o.y + .16, z + q[1])
			n.add_child(m)
	for k in 6:
		var x := (1.3 + .3 * (k % 3)) * (1. if k % 2 else -1.)
		var z := (k - 2.5) * 1.1
		for t in ["trunk", "leaves"]:
			var m := MeshInstance3D.new()
			m.mesh = load("res://world/jungle/tree_j2_%s.res" % t)
			m.scale = Vector3.ONE * (.42 + .08 * (k % 3))
			m.position = Vector3(x, Game.H(o.x + x, o.z + z) - o.y - .05, z)
			m.rotation.y = k * 1.9
			n.add_child(m)
	var l := OmniLight3D.new()
	l.light_color = Color("#8fffc0")
	l.light_energy = 3.0
	l.omni_range = 10.
	l.position.y = 1.4
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.
	n.add_child(l)
	return n
## What a cloud does to the eyes: for a few seconds there is only light.
func veil(G: Game):
	if haze > 0.:
		G.env.fog_density = lerpf(G.env.fog_density, .16, haze)
		G.env.fog_light_color = G.env.fog_light_color.lerp(Color("#8a78c8"), haze * .8)
	if storm > 0.:
		G.env.fog_density = lerpf(G.env.fog_density, .085, storm)
		G.env.fog_light_color = G.env.fog_light_color.lerp(Color("#c4d2de").lerp(Color("#2c3a50"), clampf(Game.life.n, 0., 1.)), storm * .85)
func setup(_a: Dictionary):
	roads()
	if B.CFG.has("ice") and B.after() and not Game.I.props.any(func(p): return p.o.has("stair")):
		Game.I.prop(B.STAIR[0], B.STAIR[1], "Go down the stair", func(_p): Stair.pick = 0; Game.ui.screen("stair"), {"stair": 1, "mark": false})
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
	if B.CFG.has("rain"):
		calm(true)
	var odd: Array = B.HOME.filter(func(q): return B.CFG.get("home", {}).has(q[1]))
	small(B.HOME.filter(func(q): return not q in odd), 42.)
	for q in odd: # they look like themselves
		var f := Game.life.add(B.CFG.home[q[1]][0], X(id) + 3.4, 44., 1., {"job": "walk", "walk": true, "soul": q, "s": B.CFG.home[q[1]][1]})
		f.door = Game.life.homes[first_][0]
	settle()
	Game.I.quests.all_start()
# --- the way there and back ---
static func roads():
	var G := Game.I
	for b in Lands.EXTRA:
		var i: int = b.N
		for n in b.CFG.door.size():
			var d: Array = b.CFG.door[n]
			var key := "wild%d" % i if n == 0 else "wild%d_%d" % [i, n]
			if n and not Lands.EXTRA[Lands.of(d[1]) - Lands.STORY].after(): # another save may have opened it
				for p in G.props.filter(func(p): return p.o.has(key)):
					G.unprop(p)
				continue
			if G.S.step < G.at("prologue_2") or not Lands.ready_(d[1]) or G.props.any(func(p): return p.o.has(key)):
				continue
			var o := {key: 1, "mark": true, "y": 2.2, "c": Lands.GLOW[i]}
			if n == 0:
				o.node = rails_(d) if b.CFG.has("mine") else boat_(d) if b.CFG.has("tide") else prints_(d) if b.CFG.has("herd") else words_(d) if b.CFG.has("ice") else steps_(d) if b.CFG.has("rain") else trail(d)
			G.prop(d[1], d[2], d[3], func(_p): ride_over(i), o)
		var d0: Array = b.CFG.door[0]
		if is_instance_valid(at.get(i)) and not G.props.any(func(p): return p.o.has("back%d" % (20 + i))):
			G.prop(Lands.GATE[i].x + 2.6, Lands.GATE[i].z + 3., "Ride back to Hearthcross", func(_p): Valley.ride_back(), {"back%d" % (20 + i): 1, "mark": false})
			G.prop(Lands.GATE[i].x - 2.6, Lands.GATE[i].z + 3., b.CFG.get("from", "Go back to the Haunted Forest"), func(_p): Game.ui.fade_in(func(): G.go_to(Vector3(d0[1], 0, d0[2] + 4.), 0.); G.setup(); G.music()), {"back%d" % (20 + i): 1, "mark": false})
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
