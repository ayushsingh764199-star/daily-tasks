class_name Puppeteer extends Boss
## The Puppeteer, the Master of Strings. First he plays with his marionettes, and one of them is about to do something terrible;
## then he ties you to his stage, and you must cut yourself loose; then there are three of him, and only one has a shadow.
const HUE := "#ff5a6a"
const GOLD_ := "#ffc878"
const HIT := 268.
const SIZE := 2.05
## Everything of his that can be struck. kind 0: a marionette, 1: an anchor of the stage, 2: a false Puppeteer.
class Thing extends Boss.Seal:
	var kind := 0
	var real := false # the marionette that is about to finish the act
	var doll: Actor
	var up := 0.
	var age := 0.
	func _ready():
		add_to_group("seal")
		var G := Game.I
		gem = MeshInstance3D.new()
		match kind:
			0:
				h = 2.
				r = .6
				doll = Actor.new("marion", Color.WHITE if not real else Color(1.35, .72, .66))
				doll.scale = Vector3.ONE * 1.08
				add_child(doll)
				doll.play("w_hang")
				if real:
					var l := OmniLight3D.new()
					l.light_color = Color(HUE)
					l.light_energy = 2.6
					l.omni_range = 5.
					l.position = Vector3(0, 1.6, .8)
					add_child(l)
					var t := TorusMesh.new()
					t.inner_radius = .34
					t.outer_radius = .46
					t.rings = 18
					t.ring_segments = 5
					gem.mesh = t
					gem.material_override = Boss.glow(HUE, 3.)
					gem.position.y = 2.75
			1:
				h = 2.2
				r = .8
				var wood: Material = load("res://mat/timber.tres")
				var iron: Material = load("res://mat/iron.tres")
				var c := CylinderMesh.new()
				c.top_radius = .42
				c.bottom_radius = .42
				c.height = 1.5
				c.radial_segments = 14
				var m := G.shape(c, wood, Vector3(0, 1.0, 0))
				m.rotation.z = PI / 2
				add_child(m)
				for s in [-1, 1]:
					var b := BoxMesh.new()
					b.size = Vector3(.16, 1.7, .9)
					add_child(G.shape(b, wood, Vector3(s * .82, .85, 0)))
					var w := TorusMesh.new()
					w.inner_radius = .44
					w.outer_radius = .56
					w.rings = 14
					w.ring_segments = 5
					var q := G.shape(w, iron, Vector3(s * .95, 1.0, 0))
					q.rotation.z = PI / 2
					add_child(q)
				var g := TorusMesh.new()
				g.inner_radius = .38
				g.outer_radius = .60
				g.rings = 16
				g.ring_segments = 6
				gem.mesh = g
				gem.material_override = Boss.glow(GOLD_, 1.6)
				gem.position.y = 1.0
				gem.rotation.z = PI / 2
				gem.scale = Vector3(1.15, 1.7, 1.15)
				var l := OmniLight3D.new()
				l.light_color = Color(GOLD_)
				l.light_energy = 2.4
				l.omni_range = 4.2
				l.position = Vector3(0, 2.1, 1.1)
				add_child(l)
			2:
				h = 3.6
				r = 1.1
				doll = Actor.new("puppeteer", Color(.96, .94, 1.))
				doll.scale = Vector3.ONE * SIZE
				doll.find_children("*", "MeshInstance3D", true, false).map(func(x): x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
				for x in doll.get_children():
					if x.is_in_group("blob"):
						x.queue_free()
				add_child(doll)
		add_child(gem)
	func _process(dt):
		age += dt
		up = minf(1., up + dt * 1.5)
		if kind == 0:
			doll.position.y = 3.2 * (1. - smoothstep(0., 1., up)) + .10 * sin(age * 3. + i)
			doll.rotation.z = .10 * sin(age * 2.1 + i * 2.)
			gem.rotation.y += dt * 3.
		elif kind == 1:
			doll = null
			position.y = Game.H(position.x, position.z) - 1.8 * (1. - smoothstep(0., 1., up))
			gem.material_override = Boss.glow("#ff6a7a" if b.bind.get("i", -1) == i else GOLD_, 3. if b.bind.get("i", -1) == i else 1.4)
	func on_hit(_s):
		Game.fx.play("block" if kind == 1 else "root", 1.2)
		if kind == 0 and not real and hp < 3.:
			b.answer(self, 2.8, .45)
	func gone(loud := true):
		remove_from_group("seal")
		b.seals.erase(self)
		if loud:
			Game.fx.burst(position + Vector3.UP * 1.3, 36, "#c8a070", 5, 1.8, .16, 1., 7)
			Game.fx.play("root", 1.3)
		queue_free()
	func die():
		var B: Puppeteer = b
		match kind:
			0:
				gone()
				if real:
					for o in B.seals.duplicate():
						o.gone()
					B.open_up(5., "The act falls apart, and he drops his hands. Strike now!")
			1:
				gone()
				if B.bind.get("i", -1) == i:
					B.bind = {}
					B.bind_t = 2.6
				var n := B.seals.filter(func(o): return o.kind == 1).size()
				if n:
					Game.ui.say("%d anchors left." % n if n > 1 else "One more anchor.", 2)
				else:
					B.bind = {}
					B.open_up(6.5, "Nothing holds him up any more. Strike now!")
			2:
				gone()
				Game.ui.say("Only wood. Look for the shadow.", 1.8)
				B.answer(self, 3.4, .55)
var bind := {} # the string on a hero: which anchor, whose, how long it still is
var bind_t := 3.
var act_t := 6. # until the next number with the marionettes
var act_left := 0.
var swap_t := 4.
var swap_left := 0.
var found := false
var lift := 6.
var lift_to := .55
var arms := 0. # 0 hanging, 1 spread
var reach := 0.
var strings: MultiMeshInstance3D
var cast_ := [] # three marionettes that only hang there
var act := ""
var shade: MeshInstance3D
func _ready():
	add_to_group("boss")
	a = Actor.new("puppeteer")
	a.scale = Vector3.ONE * SIZE
	add_child(a)
	h = 4.
	r = 1.5
	def = 80.
	lv = int(Trials.again.get("lv", Game.met(50, 5)))
	hard = (1. + .03 * (lv - 50)) * Trials.HARD.puppeteer * Gear.par_hit(lv)
	top = float(2500 + 230 * lv) * 1.54 * Trials.HARD.puppeteer * Trials.learned() * Gear.par_hp(lv) * (1. + .15 * int(Game.S.get("exile", 0))) * Game.I.party.tough()
	hp = top
	core = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = .24
	sm.height = .48
	core.mesh = sm
	core.material_override = glow(HUE, 4)
	core.visible = false
	add_child(core)
	var l := OmniLight3D.new() # a footlight that follows him
	l.light_color = Color("#ffe2c0")
	l.light_energy = 3.6
	l.omni_range = 8.
	l.light_specular = .3
	l.shadow_enabled = false
	l.position = Vector3(0, -.2, 1.9)
	a.hold("chest", l)
	shade = MeshInstance3D.new() # his shadow, on every graphics level: the only thing he cannot fake
	var q := QuadMesh.new()
	q.size = Vector2(4.6, 4.6)
	q.orientation = PlaneMesh.FACE_Y
	shade.mesh = q
	var sh := ShaderMaterial.new()
	sh.shader = Shader.new()
	sh.shader.code = "shader_type spatial;render_mode unshaded,blend_mix,depth_draw_never,shadows_disabled,fog_disabled,cull_disabled;void vertex(){vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.);v.xyz*=.985;POSITION=PROJECTION_MATRIX*v;}void fragment(){float r=length(UV*2.-1.);ALBEDO=vec3(0.);ALPHA=.80*smoothstep(1.,.35,r);}"
	shade.material_override = sh
	shade.top_level = true
	add_child(shade)
	threads()
	for i in 3:
		var d := Actor.new("marion", Color(.62, .60, .62))
		d.scale = Vector3.ONE * [1.05, .96, 1.1][i]
		d.top_level = true
		add_child(d)
		d.play("w_hang", 0., 1., i * 2.)
		cast_.append(d)
	position = Vector3(Game.AR.x, Game.H(Game.AR.x, Game.AR.y - 9), Game.AR.y - 9)
	Game.fx.play("whisper", .6)
	get_tree().create_timer(2.2).timeout.connect(func(): Game.fx.play("door", .5))
func threads():
	var c := CylinderMesh.new()
	c.top_radius = .011
	c.bottom_radius = .011
	c.height = 1.
	c.radial_segments = 4
	c.rings = 1
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = c
	mm.instance_count = 18
	strings = MultiMeshInstance3D.new()
	strings.multimesh = mm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	strings.material_override = m
	strings.top_level = true
	strings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	strings.custom_aabb = AABB(Vector3(-24, -4, -24), Vector3(48, 30, 48))
	add_child(strings)
	strings.global_position = Vector3(Game.AR.x, 0, Game.AR.y)
func thread(i: int, p: Vector3, q: Vector3, w_ := 1., c := Color(.82, .76, .64)):
	var o := strings.global_position
	var d := q - p
	var L_ := d.length()
	if L_ < .05:
		strings.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .0001), Vector3.ZERO))
		return
	var y := d / L_
	var x := y.cross(Vector3.FORWARD if absf(y.z) < .9 else Vector3.RIGHT).normalized()
	strings.multimesh.set_instance_transform(i, Transform3D(Basis(x * w_, y * L_, x.cross(y) * w_), (p + q) * .5 - o))
	strings.multimesh.set_instance_color(i, c)
func hands_(S: String, k: int) -> Vector3:
	return a.at("ha" + S, Vector3((k - 1) * .10, -.34, .06 + .05 * (k % 2)))
func hang_all(dt: float, tm: float):
	var show: bool = not over and s != "intro" or lift < 5.
	for i in 3:
		var d: Actor = cast_[i]
		d.visible = show and exposed <= 0. and swap_left <= 0. and not Game.I.cfg.gfx == "Very low"
		var b_ := Basis(Vector3.UP, yaw)
		var o := position + b_ * Vector3([-2.3, 2.3, .4][i], 0, [1.1, 1.3, -1.6][i])
		var y := Game.H(o.x, o.z) + .25 + .12 * sin(tm * 1.7 + i * 2.)
		var to_ := Vector3(o.x, y, o.z)
		d.global_position = to_ if d.global_position.distance_to(to_) > 6. else d.global_position.lerp(to_, 1. - exp(-3. * dt))
		d.rotation = Vector3(0, yaw + .5 * sin(tm * .6 + i), .16 * sin(tm * 1.1 + i * 1.7))
		var S := "L" if i == 1 else "R" if i == 0 else "L"
		for j in 3:
			var end := d.at("head", Vector3(0, .16, 0)) if j == 1 else d.at("ha" + ("L" if j else "R"))
			if d.visible:
				thread(i * 3 + j, hands_(S, j) if i < 2 else hands_(["R", "L", "L"][j], 1), end)
			else:
				thread(i * 3 + j, Vector3.ZERO, Vector3.ZERO)
	for j in 6: # the strings he is held by himself
		var p := a.at("chest", Vector3((j - 2.5) * .22, .25, -.10))
		thread(9 + j, p, p + Vector3((j - 2.5) * .5, 13., -.5)) if exposed <= 0. and not over else thread(9 + j, Vector3.ZERO, Vector3.ZERO)
	var h_ := bound()
	if h_ and not bind.is_empty() and anchor():
		var A: Vector3 = anchor().position + Vector3.UP * 1.0
		var c := Color(2.6, .7, .8) if fmod(tm, .5) < .25 else Color(1.8, 1.2, .8)
		thread(15, A, h_.position + Vector3.UP * 1.25, 3.2, c)
		thread(16, A, h_.position + Vector3.UP * .5, 2., c)
	else:
		thread(15, Vector3.ZERO, Vector3.ZERO)
		thread(16, Vector3.ZERO, Vector3.ZERO)
	thread(17, Vector3.ZERO, Vector3.ZERO)
## --- the string on a hero
func anchor() -> Node3D:
	for o in seals:
		if o.kind == 1 and o.i == int(bind.get("i", -1)):
			return o
	return null
func me() -> int:
	return Game.I.party.multiplayer.get_unique_id() if Game.I.party.on else 1
func bound() -> Node3D:
	if bind.is_empty():
		return null
	if int(bind.id) == me():
		return Game.P
	return Game.I.party.allies.get(int(bind.id))
func tie():
	var l: Array = seals.filter(func(o): return o.kind == 1)
	if l.is_empty():
		return
	var ids := []
	if Game.P.dead <= 0:
		ids.append(me())
	for k in Game.I.party.allies:
		if Game.I.party.allies[k].dead <= 0:
			ids.append(k)
	if ids.is_empty():
		return
	bind = {"i": l.pick_random().i, "id": ids.pick_random(), "len": 13., "t": 0.}
	Game.fx.play("root", 1.4)
	Game.ui.say("He has tied you to his stage! Break the anchor that glows red." if int(bind.id) == me() else "Your friend is on a string! Break the anchor that glows red.", 3)
func step_bind(dt: float):
	if phase != 2 or over or s == "shift":
		bind = {}
		return
	if bind.is_empty():
		if not remote:
			bind_t -= dt
			if bind_t <= 0.:
				bind_t = 3.
				tie()
		return
	bind.t = float(bind.t) + dt
	bind.len = maxf(3.2, 13. - float(bind.t) * 1.15)
	var A := anchor()
	if A == null:
		bind = {}
		return
	if int(bind.id) == me(): # he is only pulled when he strains at the string: he can always move, dodge and strike
		var P := Game.P
		var v := Vector2(P.position.x - A.position.x, P.position.z - A.position.z)
		if v.length() > float(bind.len) and P.dead <= 0:
			var n := v.normalized() * float(bind.len)
			var to_ := Vector3(A.position.x + n.x, P.position.y, A.position.z + n.y)
			P.position = P.position.lerp(to_, 1. - exp(-5. * dt))
			P.set_meta("ok", P.position)
	if not remote and float(bind.t) > 9.: # nobody cut it: the act ends badly, and he starts again
		var p: Vector3 = A.position
		w(0, p.x, p.z, 5.4, 0, 1.3, 1, func(): Game.fx.play("slam"); Game.I.shake(.5); Game.fx.burst(Vector3(p.x, Game.H(p.x, p.z) + .4, p.z), 46, HUE, 8, 1.6, .2, 1., 1); Game.I.blow(0, p.x, p.z, 5.4, 0, 1, HIT * hard * .85, p, true), HUE)
		bind = {}
		bind_t = 4.
## --- the marionettes
func thing(kind: int, i: int, x: float, z: float, real: bool) -> Thing:
	var o := Thing.new()
	o.b = self
	o.i = i
	o.kind = kind
	o.real = real
	o.hp = [4., 4., 1.][kind]
	o.position = Vector3(x, Game.H(x, z), z)
	o.rotation.y = atan2(Game.AR.x - x, Game.AR.y - z)
	Game.I.add_child(o)
	seals.append(o)
	return o
func act_():
	act_left = 9.
	var m := randi() % 3
	var q0 := randf() * TAU
	for i in 3:
		var q := q0 + i * TAU / 3.
		thing(0, i, Game.AR.x + sin(q) * 8.4, Game.AR.y + cos(q) * 8.4, i == m)
	Game.fx.play("bell", 1.5)
	Game.ui.say("Three marionettes. The one with the red ring is about to end the act. Break it first!", 4)
## The wooden thing you struck strikes back.
func answer(o, size: float, part: float):
	if remote or over:
		return
	var p: Vector3 = o.position
	w(0, p.x, p.z, size, 0, .9, 1, func(): Game.fx.play("slam", 1.2); Game.fx.burst(Vector3(p.x, Game.H(p.x, p.z) + .4, p.z), 34, "#d8a868", 7, 1.6, .16, .9, 7); Game.I.blow(0, p.x, p.z, size, 0, 1, HIT * hard * part, p), GOLD_)
## --- three of him
func swap():
	swap_left = 10.
	found = false
	var q0 := randf() * TAU
	var m := randi() % 3
	for i in 3:
		var q := q0 + i * TAU / 3.
		var x := Game.AR.x + sin(q) * 8.6
		var z := Game.AR.y + cos(q) * 8.6
		Game.fx.burst(Vector3(x, Game.H(x, z) + 1.6, z), 30, "#2a2028", 4, 1.4, .34, 1., 2)
		if i == m:
			position = Vector3(x, Game.H(x, z), z)
		else:
			thing(2, 20 + i, x, z, false)
	Game.fx.play("whisper", .7)
	Game.P.lock = null
	Game.ui.say("Three of him, and one shadow. Strike the one with the shadow.", 3.4)
	s = "move"
	cool = 1.
func swap_end():
	swap_left = 0.
	swap_t = 9.
	for o in seals.duplicate():
		if o.kind == 2:
			o.gone()
func on_hit(_s):
	fl_t = .1
	if swap_left > 0. and not found and not remote:
		found = true
		swap_end()
		open_up(4.6, "That is the real one. Strike now!")
func sealed() -> bool:
	return phase == 2 and seals.any(func(o): return o.kind == 1)
func open_up(sec: float, t_: String):
	if over:
		return
	exposed = sec
	s = "down"
	t = sec
	later.clear()
	clear_warn()
	Game.fx.play("slam", .8)
	Game.I.shake(.5)
	Game.ui.say(t_, 3)
func die():
	if over:
		return
	over = true
	s = "dead"
	t = 0
	bind = {}
	Game.P.lock = null
	Game.P.inv = 9
	for f in Game.I.foes():
		f.die()
	for o in seals.duplicate():
		o.gone()
	clear_warn()
	later.clear()
	Game.fx.sing("")
	Game.fx.play("die")
	Game.I.stop = .5
	Game.I.shake(.6)
	Game.I.voice(self, "The Puppeteer", "Is that… the end? Oh. …They are clapping. Listen. They are all out of time.", false)
func summon(i: int):
	if remote:
		return
	var q := randf() * TAU
	var x := Game.AR.x + sin(q) * 11.5
	var z := Game.AR.y + cos(q) * 11.5
	Game.fx.burst(Vector3(x, Game.H(x, z) + 2., z), 20, "#c8a070", 3, -1., .16, 1., 7)
	var f := Game.I.spawn("marion" if i % 2 == 0 else "drowner", x, z, Game.I.foe_level(46), true)
	f.top = roundf(f.top * .5)
	f.hp = f.top
func tick(dt: float):
	if s != "intro":
		Words.chatter(self, "puppeteer", dt)
	who_t -= dt
	if who_t <= 0 or not is_instance_valid(who):
		who_t = randf_range(2., 4.)
		who = Game.I.closest(position, who if is_instance_valid(who) else null)
	var P = who
	for q in later.duplicate():
		q[0] -= dt
		if q[0] <= 0:
			later.erase(q)
			if not over and s != "shift":
				q[1].call()
	var tm := Time.get_ticks_msec() * .001
	var v: Vector3 = P.position - position
	var d := Vector2(v.x, v.z).length()
	var py := atan2(v.x, v.z)
	var W: float = Game.D.DIFF[Game.S.diff][1] * (1. if phase < 2 else .93) * (.86 if wrath else 1.) * (.82 if chain > 0 else 1.)
	var sp := 0.
	t -= dt
	exposed = maxf(0, exposed - dt)
	fl_t = maxf(0, fl_t - dt)
	a.flash(fl_t * 4)
	var spread := .75 + .10 * sin(tm * .9)
	var jab := 0.
	var bow := 0.
	lift_to = .55 + .16 * sin(tm * 1.1)
	if s == "intro": # out of the dark over the stage he comes down, and the hands come first
		var q := 6.4 - t
		lift = lerpf(8.5, .6, ss(.8, 4.4, q))
		lift_to = lift
		spread = 1.
		if q > 4.2 and not said:
			said = true
			Game.ui.toast("The Puppeteer", "The Master of Strings", 3)
			Game.I.voice(self, "The Puppeteer", "How many of your choices were yours?", false)
		if t <= 0:
			s = "move"
			phase = maxi(phase, 1)
			cool = 1.4
			Game.I.end_cine()
			Game.fx.sing("puppeteer")
			Game.P.lock = self
	elif s == "dead":
		var q := -t
		lift_to = 0.
		bow = ss(.4, 2.6, q)
		spread = 1. - ss(0., 2., q)
		a.mesh.transparency = ss(3.8, 6., q)
		if a.face_:
			a.face_.transparency = ss(3.0, 4.4, q)
		if q < 5.6 and randf() < .5:
			Game.fx.burst(position + Vector3(randf_range(-1.2, 1.2), randf() * 3.4, randf_range(-1.2, 1.2)), 5, "#ffd8a0" if q > 2. else "#c8b8a0", 1.2, 1.2, .13, 1.8, -1)
		if q > 6.2:
			Game.I.finish_boss()
			return
	else:
		var f := hp / top
		if not remote and f < .13 and not wrath and phase == 3:
			wrath = true
			Game.I.voice(self, "The Puppeteer", "Sit down. SIT DOWN! Nobody leaves! It is NOT OVER!", false)
			Words.next_ = 10.
		var ph := 1 if f > .70 else 2 if f > .35 else 3
		if not remote and ph > phase and s in ["move", "down"] and exposed <= 0.:
			shift(ph)
		if not remote and s != "shift":
			if phase == 1:
				if act_left > 0.:
					act_left -= dt
					if seals.is_empty():
						act_left = 0.
						act_t = 13.
					elif act_left <= 0.: # nobody stopped it
						act_t = 11.
						for o in seals.duplicate():
							var p: Vector3 = o.position
							if o.real:
								w(0, p.x, p.z, 8.5, 0, 1.6 * W, 1, func(): Game.fx.play("slam"); Game.fx.play("bell", 1.6); Game.I.shake(.8); Game.fx.burst(Vector3(p.x, Game.H(p.x, p.z) + .6, p.z), 80, HUE, 13, 1.6, .22, 1., 1); Game.I.blow(0, p.x, p.z, 8.5, 0, 1, HIT * hard * 1.1, p, true), HUE)
							o.gone(false)
				else:
					act_t -= dt
					if act_t <= 0. and s == "move":
						act_()
			elif phase == 3:
				if swap_left > 0.:
					swap_left -= dt
					if swap_left <= 0.:
						swap_end()
				else:
					swap_t -= dt
					if swap_t <= 0. and s == "move" and exposed <= 0.:
						swap()
		match s:
			"move":
				yaw += angle_difference(yaw, py) * minf(1, dt * 2.4)
				sp = (2.6 if phase < 3 else 3.4) if d > 5.4 and swap_left <= 0. else -1.4 if d < 2.6 and swap_left <= 0. and exposed <= 0. else 0.
				cool -= dt
				if not remote and cool <= 0 and (Game.I.state == "play" or Game.I.party.on):
					choose(d, py, W)
			"slap", "pull", "rain", "comb", "clap":
				if s == "slap" and t > T * .4:
					yaw += angle_difference(yaw, py) * minf(1, dt * 1.8)
				var u := 1. - clampf(t / maxf(.01, T), 0., 1.)
				jab = (u if t > 0. else maxf(0., 1. + t * 2.)) * (1. if s in ["slap", "clap", "comb"] else .5)
				spread = 1.1 if t > 0. else .2
				if t < (-1.2 if s in ["slap", "clap"] else -.8) and s != "down":
					s = "move"
					rest()
			"shift":
				spread = 1.2
				lift_to = 2.2
				if t <= 0:
					s = "move"
					cool = .9
			"down":
				bow = 1.
				spread = .05
				lift_to = 0.
				if t <= 0:
					s = "move"
					cool = .8
			"summon":
				if t <= 0:
					summon(0)
					summon(1)
					s = "move"
					cool = 1.3
	position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
	var e := Vector2(position.x - Game.AR.x, position.z - Game.AR.y)
	if e.length() > 12.:
		position.x -= e.x * dt * 1.6
		position.z -= e.y * dt * 1.6
	position.y = Game.H(position.x, position.z)
	lift = lerpf(lift, lift_to, 1. - exp(-(3. if s != "intro" else 30.) * dt))
	a.position.y = lift - .75 * bow
	a.rotation = Vector3(.06 * sin(tm * .8) - .0 * bow, yaw, .03 * sin(tm * 1.3))
	shade.global_position = Vector3(position.x, position.y + .07, position.z)
	shade.visible = not over and lift < 6.
	pose_(tm, spread, jab, bow, dt)
	step_bind(dt)
	hang_all(dt, tm)
	for o in seals: # the false ones move as he moves, a little too exactly
		if o.kind == 2 and is_instance_valid(o.doll):
			o.rotation.y = atan2(P.position.x - o.position.x, P.position.z - o.position.z)
			o.doll.position.y = lift
			for n in ["uaL", "uaR", "faL", "faR", "haL", "haR", "head", "neck", "chest", "ab"]:
				if a.bones.has(n):
					o.doll.sk.set_bone_pose_rotation(o.doll.bones[n], a.sk.get_bone_pose_rotation(a.bones[n]))
	core.visible = not over and exposed > 0
	if core.visible:
		core.global_position = a.at("chest", Vector3(0, .12, .30))
		core.scale = Vector3.ONE * (1 + .15 * sin(tm * 9))
## The long arms: spread over everything, or reaching down.
func pose_(tm: float, spread: float, jab: float, bow: float, dt: float):
	arms = lerpf(arms, spread, 1. - exp(-5. * dt))
	reach = lerpf(reach, jab, 1. - exp(-(7. if jab > reach else 14.) * dt))
	hold_(a, tm, arms, reach, bow)
static func hold_(A: Actor, tm: float, arms_: float, reach_: float, bow_: float):
	var B := func(n: String, x: Vector3):
		if A.bones.has(n):
			A.sk.set_bone_pose_rotation(A.bones[n], Quaternion(Basis.from_euler(x, EULER_ORDER_YXZ)))
	for q in [["L", 1.], ["R", -1.]]:
		var i: float = .5 * (1. + q[1])
		var w_ := .10 * sin(tm * (1.3 + .3 * i) + i * 2.)
		B.call("ua" + q[0], Vector3(-.50 * arms_ - 1.1 * reach_ - .15 * bow_, 0, q[1] * (1.05 * arms_ + w_) * (1. - .5 * reach_)))
		B.call("fa" + q[0], Vector3(-.55 * arms_ + .25 * reach_ - .10 * bow_, 0, q[1] * .10 * arms_))
		B.call("ha" + q[0], Vector3(.95 * arms_ - .6 * reach_ + .12 * sin(tm * 3.1 + i * 1.4), 0, q[1] * -.55 * arms_))
	B.call("chest", Vector3(.10 + .30 * reach_ + .55 * bow_, .06 * sin(tm * .7), 0))
	B.call("ab", Vector3(.05 + .35 * bow_, 0, 0))
	B.call("neck", Vector3(.12 + .25 * bow_, .10 * sin(tm * .5), 0))
	B.call("head", Vector3(.12 + .25 * bow_, .14 * sin(tm * .5), .22 * sin(tm * .43)))
func status() -> String:
	return "He can be hurt now" if exposed > 0 else "Break the anchors of the stage (%d left)" % seals.filter(func(o): return o.kind == 1).size() if sealed() else "Break the marionette with the red ring" if act_left > 0. and seals.size() else "Strike the one with the shadow" if seals.any(func(o): return o.kind == 2) else ""
func shift(ph: int):
	for o in seals.duplicate():
		o.gone(false)
	later.clear()
	clear_warn()
	bind = {}
	act_left = 0.
	swap_left = 0.
	phase = ph
	s = "shift"
	t = 2.6
	exposed = 0
	Game.fx.play("door", .5)
	Game.fx.play("bell", 1.7)
	Game.I.shake(.5)
	if not remote:
		for f in Game.I.foes():
			f.die()
	if ph == 2:
		Game.P.lock = null
		bind_t = 3.
		Game.I.voice(self, "The Puppeteer", "Do not wander off. I will hold you. I have you.", false)
		Game.ui.say("Four anchors hold him over the stage. When he ties you to one, break that one.", 5)
		if not remote:
			for i in 4:
				var q := i * TAU / 4. + .78
				thing(1, 10 + i, Game.AR.x + sin(q) * 10.2, Game.AR.y + cos(q) * 10.2, false)
	else:
		swap_t = 1.4
		Game.I.dark_to = .5
		Game.ui.say("He lets go of the strings. Watch the floor: only one of them has a shadow.", 5)
func choose(d: float, py: float, W: float):
	var o := {"slap": 0. if d > 9. else 1.35, "pull": 1.1 if d > 5. else .35, "rain": .95, "comb": .85, "clap": 1. if d < 7. else .3}
	if swap_left > 0.:
		o = {"comb": 1.}
	elif Game.I.foes().is_empty() and seals.is_empty():
		o.summon = .24
	if who.get("pot") != null and who.pot > 24. and swap_left <= 0.:
		o = {"pull": 1., "rain": .6}
	var all := 0.
	for k in o:
		var ago := recent.rfind(k)
		if ago >= 0 and o.size() > 1:
			o[k] *= .12 if ago == recent.size() - 1 else .5
		all += o[k]
	var r_ := randf() * all
	var n := "rain"
	for k in o:
		r_ -= o[k]
		if r_ <= 0:
			n = k
			break
	recent.append(n)
	if recent.size() > 2:
		recent.pop_front()
	if n in ["slap", "clap"] and randf() < .4:
		W *= randf_range(1.12, 1.4) # held back, to catch an early roll
	last = n
	s = n
	var x0 := position.x
	var z0 := position.z
	yaw = py
	var open := func(sec: float): exposed = maxf(exposed, sec if not sealed() and chain <= 0 and swap_left <= 0. else 0.)
	match n:
		"slap": # one hand comes down, and sometimes the other hand is faster
			T = 1.35 * W
			t = T
			var g: Vector3 = who.position
			w(0, g.x, g.z, 3.5, 0, T, 1, func(): Game.fx.play("slam"); Game.I.shake(.6); Game.fx.burst(Vector3(g.x, Game.H(g.x, g.z) + .3, g.z), 50, "#d8b890", 9, 1.6, .18, .9, 7); open.call(2.2); Game.I.blow(0, g.x, g.z, 3.5, 0, 1, HIT * hard, g, true), HUE)
			if phase > 1 and randf() < .55:
				t = T + .5 * W
				later.append([T * .55, func():
					var g2: Vector3 = who.position
					w(0, g2.x, g2.z, 2.9, 0, .92 * W, 1, func(): Game.fx.play("slam", 1.2); Game.I.shake(.4); Game.I.blow(0, g2.x, g2.z, 2.9, 0, 1, HIT * hard * .8, g2, true), HUE)])
		"pull": # a string takes hold of whoever stands on the line, and brings him in
			T = 1.15 * W
			t = T + .9 * W
			w(2, x0, z0, 17., py, T, .075, func(): Game.fx.play("root", 1.3); yank(x0, z0, py); Game.I.blow(2, x0, z0, 17., py, .075, HIT * hard * .5, Vector3(x0, 0, z0)), HUE)
			later.append([T * .8, func(): w(0, x0, z0, 4.6, 0, .2 * T + .95 * W, 1, func(): Game.fx.play("slam"); Game.I.shake(.5); open.call(2.3); Game.I.blow(0, x0, z0, 4.6, 0, 1, HIT * hard * .95, Vector3(x0, 0, z0), true), HUE)])
		"rain": # sandbags from the flies
			var N := 4 + phase
			var lead := 1.1 * W
			T = lead + N * .32
			t = T
			for i in N:
				later.append([i * .32, func():
					var g: Vector3 = who.position + (who.vel * randf_range(.1, .85) if who.get("vel") is Vector3 else Vector3.ZERO) + (Vector3(randf_range(-2.6, 2.6), 0, randf_range(-2.6, 2.6)) if i % 2 else Vector3.ZERO)
					w(0, g.x, g.z, 2.2, 0, lead, 1, func(): Game.fx.play("heavy", .8); Game.fx.burst(Vector3(g.x, Game.H(g.x, g.z) + .3, g.z), 26, "#d8c8a0", 5, 1.6, .18, .8, 5); Game.I.blow(0, g.x, g.z, 2.2, 0, 1, HIT * hard * .6, g), GOLD_)])
		"comb": # five fingers, five lines. When there are three of him, all three do it
			T = 1.5 * W
			t = T
			fingers(x0, z0, py, T, .72)
			for q in seals:
				if q.kind == 2:
					fingers(q.position.x, q.position.z, atan2(who.position.x - q.position.x, who.position.z - q.position.z), T, .5)
		"clap":
			T = 1.45 * W
			t = T
			w(1, x0, z0, 8.4, py, T, 1.15, func(): Game.fx.play("slam", 1.1); Game.fx.play("bell", 1.8); Game.I.shake(.5); open.call(2.); Game.I.blow(1, x0, z0, 8.4, py, 1.15, HIT * hard * .92, position, true), HUE)
		"summon":
			T = 1.3
			t = T
			Game.fx.play("bell", 1.4)
func fingers(x: float, z: float, q0: float, lead: float, part: float):
	for i in 5:
		var q := q0 + (i - 2) * .30
		w(2, x, z, 17., q, lead, .046, func():
			if i == 2:
				Game.fx.play("root", 1.1)
				Game.I.shake(.25)
			for j in range(1, 10):
				Game.fx.burst(Vector3(x + sin(q) * j * 1.8, Game.H(x + sin(q) * j * 1.8, z + cos(q) * j * 1.8) + .3, z + cos(q) * j * 1.8), 3, "#e8dcc0", 2., 2.2, .10, .6, 3)
			Game.I.blow(2, x, z, 17., q, .046, HIT * hard * part, Vector3(x, 0, z), true), GOLD_)
func yank(x: float, z: float, q: float):
	var P := Game.P
	if P.dead > 0 or not Fx.inside(2, x, z, 17., q, .075, P.position) or (P.get("dodge") != null and P.dodge > 0.):
		return
	var v := Vector3(x - P.position.x, 0, z - P.position.z)
	var L_ := maxf(0., v.length() - 3.2)
	var tw := create_tween()
	var from := P.position
	tw.tween_method(func(k: float):
		if is_instance_valid(P) and P.dead <= 0:
			var p := from + v.normalized() * L_ * k
			P.position = Vector3(p.x, maxf(P.position.y, Game.H(p.x, p.z)), p.z)
			P.set_meta("ok", P.position), 0., 1., .28)
func leave():
	for o in seals:
		o.queue_free()
	seals.clear()
	super()
func tell() -> Array:
	var l := super()
	l.append_array([seals.map(func(o): return [o.kind, o.i, o.position.x, o.position.z, o.real]), bind.duplicate(), act_left, swap_left])
	return l
func hear(d: Array):
	var pull_: bool = d[0] == "pull" and s != "pull"
	if d.size() >= 18 and not over and s != "intro":
		var have := {}
		for o in seals.duplicate():
			var stays: bool = d[14].any(func(q): return int(q[1]) == o.i and int(q[0]) == o.kind)
			if not stays:
				o.gone()
			else:
				have[o.i] = 1
		for q in d[14]:
			if not have.has(int(q[1])):
				thing(int(q[0]), int(q[1]), float(q[2]), float(q[3]), bool(q[4]))
		var was: int = int(bind.get("i", -1))
		bind = d[15].duplicate()
		if bind.size() and int(bind.i) != was and int(bind.id) == me():
			Game.ui.say("He has tied you to his stage! Break the anchor that glows red.", 3)
		act_left = d[16]
		swap_left = d[17]
	super(d)
	if pull_ and not over:
		var x := position.x
		var z := position.z
		var q := yaw
		later.append([maxf(.05, float(d[2])), func(): yank(x, z, q)])
