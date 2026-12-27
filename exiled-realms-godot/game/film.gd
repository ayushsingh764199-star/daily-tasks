class_name Film extends CanvasLayer
## Plays a story film with the game's own people and places: black bars, words, and a Skip button.
var shots := []
var done: Callable
var i := -1
var t := 0.
var cast := []
var movers := []
var words: Label
var big: Label
var sub: Label
var veil: ColorRect
var white: ColorRect
var look := [0., 0., 0., 0.]
var act_on: Actor
var over := false
var later := [] # what happens in the middle of a picture: [seconds, what]
var tag := {} # people of the film who speak
var T := 5. # how long this picture stays: at least as long as the words take
static func run(s: Array, fin: Callable, who: Actor = null) -> Film:
	var f := Film.new()
	f.shots = s
	f.done = fin
	f.act_on = who
	Game.I.add_child(f)
	return f
func _ready():
	layer = 8
	var G := Game.I
	G.film = self
	G.state = "film"
	G.ui.shut()
	G.ui.drop_fingers()
	G.ui.hud.visible = false
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = G.ui.th
	add_child(root)
	veil = ColorRect.new()
	veil.color = Color.BLACK
	white = ColorRect.new()
	white.color = Color(1, .96, .9, 0)
	for c in [white, veil]:
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(c)
	var v: Vector2 = root.get_viewport_rect().size
	for q in [[0., 92.], [v.y - 150, 150.]]:
		var b := ColorRect.new()
		b.color = Color.BLACK
		b.position = Vector2(0, q[0])
		b.size = Vector2(v.x, q[1])
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(b)
	words = G.ui.soft(G.ui.label("", 36))
	big = G.ui.soft(G.ui.label("", 76, Ui.INK, true))
	sub = G.ui.soft(G.ui.label("", 36, Ui.GOLD))
	for l in [words, big, sub]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(l)
	words.position = Vector2(0, v.y - 146)
	words.size = Vector2(v.x, 140)
	big.position = Vector2(0, v.y * .56)
	big.size = Vector2(v.x, 90)
	sub.position = Vector2(0, v.y * .56 + 88)
	sub.size = Vector2(v.x, 50)
	var s := G.ui.button("Skip", skip)
	s.name = "Skip"
	root.add_child(s)
	s.reset_size()
	s.custom_minimum_size = Vector2(150, 72)
	s.position = Vector2(v.x - 176 - G.ui.safe.z, 10)
	G.P.visible = false
	G.cine.tween_resource.duration = .01
	G.cine.priority = 30
	next()
func next():
	i += 1
	t = 0
	if i >= shots.size():
		finish()
		return
	var s: Dictionary = shots[i]
	later.clear()
	if s.has("do"):
		s.do.call(self)
	if s.has("song"):
		Game.fx.sing(s.song)
	if s.has("sound"):
		Game.fx.play(s.sound)
	if s.has("act") and act_on:
		act_on.play(s.act, .2, .8, 0, true)
	look = s.look
	var past: bool = s.get("alone", false)
	Game.life.visible = not past and not s.get("empty", false)
	if act_on and is_instance_valid(act_on):
		act_on.visible = not past
	for p in Game.I.party.allies.values():
		p.visible = false
	Voice.hush()
	var line: String = s.get("say", s.text)
	var on: String = s.get("on", "")
	var who: Actor = act_on if on == "him" else tag.get(on)
	var by: String = s.get("by", "Story")
	T = s.t
	if line != "":
		var l := Voice.speak(who, by, line, {"far": 40.}) if who else Voice.tell(by, line)
		if l > 0:
			T = l + 1.1
	words.text = s.text
	big.text = s.title[0] if s.has("title") else ""
	sub.text = s.title[1] if s.has("title") else ""
	aim(0)
func ground(p: Vector3) -> Vector3:
	return Vector3(p.x, p.y + Game.H(p.x, p.z), p.z)
func aim(k: float):
	var s: Dictionary = shots[i]
	var e := k * k * (3 - 2 * k) * .5 + k * .5
	Game.I.cine.position = ground(s.a[0]).lerp(ground(s.b[0]), e)
	Game.I.cine.look_at(ground(s.a[1]).lerp(ground(s.b[1]), e))
func tick(dt: float):
	if over:
		return
	var s: Dictionary = shots[i]
	t += dt
	for q in later.duplicate():
		if t >= q[0]:
			later.erase(q)
			if q[1].is_valid():
				q[1].call()
	for m in movers:
		m[0].position.z = move_toward(m[0].position.z, m[1], dt * (m[2] if m.size() > 2 else 1.35))
		m[0].position.y = Game.H(m[0].position.x, m[0].position.z)
		if absf(m[0].position.z - m[1]) < .02:
			m[0].play("w_stand", .3)
	for c in cast:
		if c is Actor and c.kind == "morthael":
			var q := Time.get_ticks_msec() * .001
			c.pose({"chest": [.10 + .03 * sin(q * 1.1), .05 * sin(q * .6), 0], "head": [.22 + .05 * sin(q * .7), .16 * sin(q * .5), 0], "uaL": [-.35, 0, .16], "uaR": [-.25, 0, -.16], "faL": [-.25, 0, 0], "faR": [-.2, 0, 0], "haL": [.2, 0, 0], "haR": [.1, 0, 0], "hips": [0, 0, 0], "cp1": [.06 * sin(q), 0, .03], "cp2": [.1 * sin(q * 1.3), 0, 0]}, .08)
	aim(clampf(t / T, 0, 1))
	var a := minf(clampf(t / .7, 0, 1), clampf((T - t) / .6, 0, 1))
	veil.color.a = 1 - a
	white.color.a = clampf((t - T + 1.4) / 1.1, 0, 1) if s.has("white") else 0.
	if s.has("white"):
		veil.color.a = clampf(1 - t / .7, 0, 1)
	for l in [words, big, sub]:
		l.modulate.a = minf(clampf((t - .5) / .8, 0, 1), clampf((T - t) / .5, 0, 1))
	if t >= T:
		next()
func skip():
	finish()
func finish():
	if over:
		return
	over = true
	Voice.hush()
	clear()
	for p in Game.I.party.allies.values():
		p.visible = true
	if act_on and is_instance_valid(act_on):
		act_on.visible = true
	var G := Game.I
	G.film = null
	G.cine.priority = 0
	G.P.visible = true
	Game.life.visible = true
	G.state = "play"
	G.ui.hud.visible = true
	G.pc.teleport_position()
	queue_free()
	done.call()
# --- actors and props that only live in the film ---
func put(k: String, x: float, z: float, yaw: float, an := "", s := 1.0, arm := "", from := 0.) -> Actor:
	var a := Actor.new(k, Color.WHITE, false)
	Game.I.add_child(a)
	a.position = Vector3(x, Game.H(x, z), z)
	a.rotation.y = yaw
	a.scale = Vector3.ONE * s
	a.reset_physics_interpolation()
	if an != "":
		a.play(an, 0, 1, 0)
		if from > 0:
			a.ap.seek(a.ap.current_animation_length - .02, true)
			a.ap.pause()
	if arm != "":
		a.arm(arm)
	cast.append(a)
	return a
## People who walk away together. The little ones hold on to the big ones.
func drag(l: Array, size: Array, x: float, z0: float, z1: float, side := false):
	for j in l.size():
		var a := put(l[j], x + (j - (l.size() - 1) / 2.) * .82, z0 - (0. if side else .5 * (j % 2)), PI, "LightWalking", size[j])
		movers.append([a, z1])
func rush(l: Array, x: float, z0: float, z1: float):
	for j in l.size():
		var a := put(l[j], x + ((j * 5) % 7 - 3) * .42, z0 - j * 1.1, 0., "LightRunning", .68 if l[j] in ["f17", "f18"] else 1.)
		movers.append([a, z1 - j * .3, 4.2])
func crowd_up(l: Array, x: float, z: float):
	for j in l.size():
		var w := j * TAU / l.size() + .3
		var a := put(l[j], x + sin(w) * 2.6, z + cos(w) * 2.2, w + PI, "k_Cheer" if j % 4 != 1 else "w_mourn")
		if j % 4 != 1:
			a.ap.seek(.45 + .02 * j, true)
			a.ap.speed_scale = .05
func graves(n: int, o: Vector3):
	for j in n:
		var s := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(.55, .95, .16)
		s.mesh = b
		s.material_override = load("res://mat/dstone.tres")
		var x := o.x - 5.5 + j * 1.05
		s.position = Vector3(x, Game.H(x, o.z) + .4, o.z - .2)
		s.rotation = Vector3(-.06, .05 * (j % 3 - 1), .03 * (j % 2))
		Game.I.add_child(s)
		cast.append(s)
## A name on a grave stone.
func carve(t: String, p: Vector3):
	var l := Label3D.new()
	l.text = t
	l.font = Game.I.ui.big
	l.font_size = 64
	l.pixel_size = .0026
	l.outline_size = 0
	l.modulate = Color("#b9b09c")
	l.position = Vector3(p.x, Game.H(p.x, p.z) + .58, p.z + .125)
	l.rotation.x = -.06
	Game.I.add_child(l)
	cast.append(l)
func ghost(a: Actor):
	for q in a.mats:
		q.set_shader_parameter("tint", Color(.55, .75, 1.15))
		q.set_shader_parameter("flash", .06)
func host(n: int, c: Vector3):
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for j in n:
		var w := r.randf_range(-1.3, 1.3)
		var d := r.randf_range(2.5, 9.)
		var x := c.x + sin(w) * d + 1.5
		var z := c.z + 1. - cos(w) * d * .8
		ghost(put("f%02d" % [0, 1, 2, 3, 5, 7, 8, 9, 10, 11, 13][j % 11], x, z, r.randf_range(-.4, .4), "w_stand" if j % 3 else "w_mourn"))
	glow(c.x + 1, c.z + 2, 2.5, "#9fc4ff", 2.4, 11.)
func walkers(l: Array, x: float, z0: float, z1: float, back := false):
	for j in l.size():
		var a := put(l[j], x + (j - (l.size() - 1) / 2.) * 1.7, z0 - (j % 2) * 1.6, PI if back else 0., "LightWalking", 1.)
		movers.append([a, z1 - (j % 2) * 1.6])
## Blossom on the wind.
func petals(x: float, z: float):
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(.075, .05)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#f4b3c4")
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = m
	p.mesh = q
	p.amount = 130
	p.lifetime = 7.
	p.preprocess = 7.
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(7, .5, 9)
	p.direction = Vector3(.5, -1, .1)
	p.spread = 25.
	p.initial_velocity_min = .6
	p.initial_velocity_max = 1.1
	p.gravity = Vector3(.05, -.05, 0)
	p.angular_velocity_min = -160.
	p.angular_velocity_max = 160.
	p.particle_flag_rotate_y = true
	p.position = Vector3(x - 1.5, Game.H(x, z) + 5.2, z)
	Game.I.add_child(p)
	cast.append(p)
func glow(x: float, z: float, y: float, c: String, e: float, r: float):
	var l := OmniLight3D.new()
	l.light_color = Color(c)
	l.light_energy = e
	l.omni_range = r
	l.position = Vector3(x, Game.H(x, z) + y, z)
	Game.I.add_child(l)
	cast.append(l)
func candles(x: float, z: float):
	for q in [[-3, 2], [3.5, 1], [0, 4]]:
		glow(x + q[0], z + q[1], .7, "#ffb060", 1.4, 6)
func fire(x: float, z: float):
	glow(x, z, 1.2, "#ff8a3a", 2.6, 9)
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.7, 2.6)
	m.mesh = q
	m.material_override = Life.fire_mat()
	m.position = Vector3(x, Game.H(x, z) + 1.2, z)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Game.I.add_child(m)
	cast.append(m)
func clear():
	for c in cast:
		if is_instance_valid(c):
			c.queue_free()
	cast.clear()
	movers.clear()
