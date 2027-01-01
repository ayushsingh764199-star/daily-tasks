class_name King extends Boss
## The Forgotten King, the Crown Without a Kingdom. First his great sword, his statues, and stone guards of whom only one matters;
## then three standards, while an army that nobody remembers marches through the hall; then his armour is sand, and he judges you.
const HUE := "#ffc85a"
const BLUE := "#6aa8ff"
const HIT := 246.
## A stone guard who stands up at the king's word. Only the one with the burning crown is real.
class Guard extends Boss.Seal:
	var real := false
	var up := 0.
	var body: Node3D
	func _ready():
		add_to_group("seal")
		h = 2.4
		r = .7
		body = Node3D.new()
		add_child(body)
		var st: Material = load("res://mat/marble.tres")
		var G := Game.I
		for q in [[.34, .52, 1.5, Vector3(0, .75, 0)], [.16, .36, .55, Vector3(0, 1.75, 0)]]:
			var c := CylinderMesh.new()
			c.top_radius = q[0]
			c.bottom_radius = q[1]
			c.height = q[2]
			c.radial_segments = 9
			body.add_child(G.shape(c, st, q[3]))
		var s := SphereMesh.new()
		s.radius = .19
		s.height = .44
		s.radial_segments = 10
		s.rings = 6
		body.add_child(G.shape(s, st, Vector3(0, 2.16, 0)))
		var p := CylinderMesh.new()
		p.top_radius = .03
		p.bottom_radius = .03
		p.height = 2.9
		p.radial_segments = 5
		body.add_child(G.shape(p, load("res://mat/iron.tres") if ResourceLoader.exists("res://mat/iron.tres") else st, Vector3(.55, 1.45, .1)))
		gem = MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = .26 if real else .17
		t.outer_radius = .44 if real else .27
		t.rings = 12
		t.ring_segments = 5
		gem.mesh = t
		gem.material_override = Boss.glow("#ffb63a" if real else "#3c4658", 3.4 if real else 1.)
		gem.position.y = 2.46
		body.add_child(gem)
		if real:
			var l := OmniLight3D.new()
			l.light_color = Color("#ffc85a")
			l.light_energy = 2.4
			l.omni_range = 5.
			l.position = Vector3(0, 2.9, .5)
			body.add_child(l)
		body.position.y = -2.6
	func _process(dt):
		up = minf(1., up + dt * 1.6)
		body.position.y = -2.6 * (1. - smoothstep(0., 1., up))
	func on_hit(_s):
		Game.fx.play("block", 1.1 if real else .7)
		if not real:
			b.wrong(self)
	func crumble():
		Game.fx.burst(position + Vector3.UP * 1.2, 34, "#d8ccb4", 4, 1.6, .2, 1., 7)
		remove_from_group("seal")
		b.seals.erase(self)
		queue_free()
	func die():
		if not real:
			crumble()
			return
		Game.fx.play("slam", 1.2)
		Game.fx.burst(position + Vector3.UP * 2., 50, "#ffc85a", 7, 1.6, .18, 1., 1)
		crumble()
		for o in b.seals.duplicate():
			o.crumble()
		b.stagger(5.)
		Game.ui.say("The one with the crown was the real one. He has lost his guard. Strike now!", 3)
var act := ""
var step_t := 0.
var guard_t := 7.
var mark := 0
var ring_a := 0.
var wrong_t := 0.
var march := {} # the forgotten army: where it is going, where the gap is
var march_t := 6.
var army: MultiMeshInstance3D
var struck_ := []
var judged := [] # the crown signs you may stand in
var sand := 0.
var signs := []
func _ready():
	add_to_group("boss")
	a = Actor.new("king")
	a.scale = Vector3.ONE * 1.62
	add_child(a)
	h = 3.4
	r = 1.5
	def = 72.
	lv = int(Trials.again.get("lv", Game.met(43, 4)))
	hard = (1. + .03 * (lv - 43)) * Trials.HARD.king * Trials.reborn("king") * Gear.par_hit(lv)
	top = float(2500 + 230 * lv) * 1.50 * Trials.HARD.king * Trials.reborn("king") * Trials.learned() * Gear.par_hp(lv) * (1. + .15 * int(Game.S.get("exile", 0))) * Game.I.party.tough()
	hp = top
	core = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = .26
	sm.height = .52
	core.mesh = sm
	core.material_override = glow("#ffc85a", 4)
	core.visible = false
	add_child(core)
	var l := OmniLight3D.new() # moonlight on the bare face
	l.light_color = Color("#dfe6ff")
	l.light_energy = 1.7
	l.omni_range = 4.5
	l.light_specular = .3
	l.shadow_enabled = false
	l.position = Vector3(0, .2, 1.2)
	a.hold("head", l)
	position = Vector3(Game.AR.x, Game.H(Game.AR.x, Game.AR.y - 7), Game.AR.y - 7)
	raise_army()
	court(0.)
	play("HeavyIdle", .1)
	Game.fx.play("heavy", .5)
	get_tree().create_timer(2.6).timeout.connect(func(): Game.fx.play("slam", .6); Game.I.shake(.5))
func play(n: String, blend := .3, speed := 1., from := 0.):
	if act != n or not n in ["HeavyIdle", "HeavyWalking"]:
		act = n
		a.play(n, blend, speed, from)
## --- the army. Shapes of blue light with helmets and spears, all one mesh.
func raise_army():
	var st := SurfaceTool.new()
	for q in [[.17, .27, .95, Vector3(0, .50, 0)], [.23, .17, .50, Vector3(0, 1.20, 0)], [.07, .23, .12, Vector3(0, 1.50, 0)], [.015, .13, .26, Vector3(0, 1.93, 0)], [.13, .09, .24, Vector3(0, 1.68, 0)], [.02, .02, 2.7, Vector3(.40, 1.35, .12)], [.0, .06, .3, Vector3(.40, 2.82, .12)]]:
		var c := CylinderMesh.new()
		c.top_radius = q[0]
		c.bottom_radius = q[1]
		c.height = q[2]
		c.radial_segments = 12
		c.rings = 1
		st.append_from(c, 0, Transform3D(Basis(), q[3]))
	var sh := ShaderMaterial.new()
	sh.shader = Shader.new()
	sh.shader.code = "shader_type spatial;render_mode unshaded,blend_add,cull_back,depth_draw_never,shadows_disabled;varying float y;void vertex(){y=VERTEX.y;}void fragment(){float f=1.-abs(dot(normalize(NORMAL),normalize(VIEW)));ALBEDO=vec3(.36,.62,1.35)*(.10+1.05*f*f)*smoothstep(0.,.5,y);}"
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = st.commit()
	mm.instance_count = 14
	army = MultiMeshInstance3D.new()
	army.multimesh = mm
	army.material_override = sh
	army.top_level = true
	army.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	army.custom_aabb = AABB(Vector3(-24, -3, -24), Vector3(48, 12, 48))
	army.visible = false
	add_child(army)
	army.global_position = Vector3(Game.AR.x, 0, Game.AR.y)
## At his entrance they stand along the carpet, and then they kneel.
func court(k: float):
	army.visible = true
	for i in 14:
		var x := -5.4 if i % 2 else 5.4
		var z := 8. - (i / 2) * 2.7
		var b_ := Basis(Vector3.UP, PI / 2 * -signf(x)) * Basis(Vector3.RIGHT, .34 * k)
		army.multimesh.set_instance_transform(i, Transform3D(b_, Vector3(x, Game.H(Game.AR.x + x, Game.AR.y + z) - .62 * k, z)))
func go_march(q: float, gap: float, lead: float):
	march = {"q": q, "gap": gap, "t": -lead}
	struck_ = []
	Game.fx.play("heavy", .7)
	var d := Vector3(sin(q), 0, cos(q))
	var s_ := Vector3(cos(q), 0, -sin(q))
	var from := Vector3(Game.AR.x, 0, Game.AR.y) - d * 16. + s_ * gap
	if not remote:
		w(2, from.x, from.z, 32., q, lead + 5.2, .064, func(): pass, BLUE)
const PACE := 6.4
func step_army(dt: float):
	if march.is_empty():
		return
	march.t += dt
	var u: float = -16. + maxf(0., march.t) * PACE
	var q: float = march.q
	var d := Vector3(sin(q), 0, cos(q))
	var s_ := Vector3(cos(q), 0, -sin(q))
	army.visible = true
	var n := 0
	for i in 14:
		var x := -15.6 + i * 2.4
		var on := absf(x - float(march.gap)) > 2.1
		var p := d * u + s_ * x
		var y := Game.H(Game.AR.x + p.x, Game.AR.y + p.z) + .10 * absf(sin(march.t * 6.2 + i % 2 * .3))
		var k := smoothstep(-1.2, 0., march.t) * (1. - smoothstep(15., 17., u)) if on else 0.
		army.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, q).scaled(Vector3.ONE * maxf(.001, k * 1.12)), Vector3(p.x, y, p.z)))
		n += 1
	if march.t > 0. and not remote:
		for h_ in Game.I.heroes():
			if not is_instance_valid(h_) or h_.dead > 0 or h_ in struck_:
				continue
			var o := Vector3(h_.position.x - Game.AR.x, 0, h_.position.z - Game.AR.y)
			if absf(o.dot(d) - u) < .75 and absf(o.dot(s_) - float(march.gap)) > 1.95 and (h_.get("dodge") == null or h_.dodge <= 0.):
				struck_.append(h_)
				Game.I.blow(0, h_.position.x, h_.position.z, .7, 0, 1, HIT * hard * .72, h_.position - d * 2.)
	if fmod(march.t, .5) < dt and march.t > 0.:
		Game.fx.play("step", .7)
	if u > 17.:
		march = {}
		army.visible = false
## --- the guards
func call_guards(m: int, q0: float):
	mark = m
	ring_a = q0
	guard_t = 30.
	wrong_t = 14.
	Game.fx.play("slam", .8)
	Game.ui.say("Four guards, and one of them wears a burning crown. Break only that one.", 4)
	for i in 4:
		var o := Guard.new()
		o.b = self
		o.i = i
		o.real = i == m
		var q := q0 + i * PI / 2
		var x := Game.AR.x + sin(q) * 9.4
		var z := Game.AR.y + cos(q) * 9.4
		o.position = Vector3(x, Game.H(x, z), z)
		o.rotation.y = q + PI
		Game.I.add_child(o)
		seals.append(o)
		Game.fx.burst(o.position, 24, "#d8c49a", 4, 1.6, .22, 1., 5)
## Somebody hit a guard who does not matter: he answers.
func wrong(o):
	if remote or over:
		return
	var p: Vector3 = o.position
	o.hp = 4.
	Game.ui.say("Not that one.", 1.4)
	w(0, p.x, p.z, 3.6, 0, .95, 1, func(): Game.fx.play("slam"); Game.fx.burst(Vector3(p.x, Game.H(p.x, p.z) + .3, p.z), 36, "#e8d8b0", 7, 1.6, .2, .9, 5); Game.I.blow(0, p.x, p.z, 3.6, 0, 1, HIT * hard * .6, p), HUE)
func sealed() -> bool:
	return phase == 2 and graves.any(func(g): return g.visible)
func stagger(sec: float):
	exposed = sec
	s = "down"
	t = sec
	later.clear()
	clear_warn()
	judged.clear()
	Game.fx.play("block", .6)
	Game.I.shake(.5)
func die():
	if over:
		return
	over = true
	s = "dead"
	t = 0
	Game.P.lock = null
	Game.P.inv = 9
	for f in Game.I.foes():
		f.die()
	for o in seals.duplicate():
		o.crumble()
	clear_warn()
	later.clear()
	judged.clear()
	march = {}
	army.visible = false
	Game.fx.sing("")
	Game.fx.play("die")
	Game.I.stop = .5
	Game.I.shake(.7)
	Game.I.voice(self, "The Forgotten King", "Idris. …Yes. That was it. She used to shout it down the stairs.", false)
func summon(i: int):
	if remote:
		return
	var q := randf() * TAU
	var x := Game.AR.x + sin(q) * 11.5
	var z := Game.AR.y + cos(q) * 11.5
	Game.fx.burst(Vector3(x, Game.H(x, z), z), 20, "#d8c49a", 3, 2., .2, 1., 5)
	var f := Game.I.spawn("husk" if i % 2 == 0 else "sandsentry", x, z, Game.I.foe_level(39), true)
	f.top = roundf(f.top * .5)
	f.hp = f.top
func dust_(x: float, z: float, n := 20, c := "#d8c49a"):
	Game.fx.burst(Vector3(x, Game.H(x, z) + .3, z), n, c, 6, 1.7, .2, .9, 5)
func tick(dt: float):
	if s != "intro":
		Words.chatter(self, "king", dt)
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
	step_army(dt)
	show_signs()
	if s == "intro": # they kneel, and he walks between them
		var q := 6.4 - t
		court(ss(1.8, 3.2, q) * (1. - .0 * q))
		sp = 1.0 if q > 2.4 and q < 4.6 else 0.
		play("HeavyWalking" if sp > 0 else "HeavyIdle", .4, .7)
		if q > 4.2 and not said:
			said = true
			Game.ui.toast("The Forgotten King", "The Crown Without a Kingdom", 3)
			Game.I.voice(self, "The Forgotten King", "A king is remembered. Why am I not?", false)
		if t <= 0:
			army.visible = false
			s = "move"
			phase = maxi(phase, 1)
			cool = 1.3
			Game.I.end_cine()
			Game.fx.sing("king")
			Game.P.lock = self
	elif s == "dead":
		var q := -t
		if act != "CrouchIdle":
			play("CrouchIdle", 1.2)
		a.mesh.transparency = ss(3.4, 6., q)
		if q < 5.6 and randf() < .7: # he runs out like sand
			Game.fx.burst(position + Vector3(randf_range(-.8, .8), randf() * 3., randf_range(-.8, .8)), 7, "#e8cf94" if q < 3. else "#fff0c8", 1.2, .3 if q < 3. else 1.8, .15, 1.8, 5 if q < 3. else -1)
		if q > 6.2:
			Game.I.finish_boss()
			return
	else:
		var f := hp / top
		if not remote and f < .13 and not wrath and phase == 3:
			wrath = true
			Game.I.voice(self, "The Forgotten King", "Who am I? WHO AM I? Will somebody PLEASE tell me who I AM?", false)
			Words.next_ = 10.
		var ph := 1 if f > .70 else 2 if f > .35 else 3
		if not remote and ph > phase and s in ["move", "down"] and exposed <= 0.:
			shift(ph)
		if not remote and s != "shift":
			if phase == 1:
				guard_t -= dt
				if guard_t <= 0. and seals.is_empty() and s == "move":
					call_guards(randi() % 4, randf() * TAU)
				if seals.size():
					wrong_t -= dt
					if wrong_t <= 0.: # nobody chose, so all of them strike
						for o in seals.duplicate():
							var p: Vector3 = o.position
							w(0, p.x, p.z, 5., 0, 1.3 * W, 1, func(): dust_(p.x, p.z, 30); Game.fx.play("slam"); Game.I.blow(0, p.x, p.z, 5., 0, 1, HIT * hard * .7, p), HUE)
							o.crumble()
						guard_t = 9.
			elif phase == 2:
				march_t -= dt
				if march_t <= 0. and march.is_empty():
					march_t = 8.6 * W
					go_march([0., PI / 2, PI, -PI / 2][randi() % 4], randf_range(-8., 8.), 1.5 * W)
		match s:
			"move":
				yaw += angle_difference(yaw, py) * minf(1, dt * 2.6)
				sp = (2.7 if phase < 3 else 3.7) if d > 4.6 else 0.
				play("HeavyWalking" if sp > 0 else "HeavyIdle", .35, .9 if phase < 3 else 1.2)
				cool -= dt
				if not remote and cool <= 0 and (Game.I.state == "play" or Game.I.party.on):
					choose(d, py, W)
			"arc", "cleave", "lunge", "blades", "statues", "judge":
				if s in ["arc", "cleave"] and t > T * .4:
					yaw += angle_difference(yaw, py) * minf(1, dt * 1.8)
				if s == "lunge" and t < 0 and t > -.42:
					sp = 19.
				if t < (-1.3 if s in ["cleave", "judge"] else -.8) and s != "down":
					s = "move"
					rest()
			"shift":
				play("HeavyIdle", .4)
				if t <= 0:
					s = "move"
					cool = .9
			"down":
				if act != "CrouchIdle":
					play("CrouchIdle", .35)
				if t <= 0:
					s = "move"
					cool = .8
			"summon":
				if t <= 0:
					summon(0)
					summon(1)
					s = "move"
					cool = 1.3
	if phase == 3 and not over:
		sand = move_toward(sand, 1., dt * .5)
		if randf() < .35: # what is left of the armour runs down him
			Game.fx.burst(position + Vector3(randf_range(-.6, .6), randf_range(1., 3.), randf_range(-.6, .6)), 2, "#e0c488", .8, .1, .12, 1.1, 5)
	if sp > 0 and s == "move":
		step_t -= dt
		if step_t <= 0:
			step_t = .66
			Game.fx.play("heavy", .5)
	position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
	var e := Vector2(position.x - Game.AR.x, position.z - Game.AR.y)
	if e.length() > 12.5:
		position.x -= e.x * dt * 1.6
		position.z -= e.y * dt * 1.6
	position.y = Game.H(position.x, position.z)
	a.position.y = 0.
	a.rotation = Vector3(0, yaw, 0)
	core.visible = not over and exposed > 0
	if core.visible:
		core.global_position = a.at("chest", Vector3(0, .12, .24))
		core.scale = Vector3.ONE * (1 + .15 * sin(tm * 9))
func status() -> String:
	return "He can be hurt now" if exposed > 0 else "Claim the three standards. Stand in the gap when the army comes" if sealed() else "Break only the guard with the burning crown" if seals.size() else "When he judges you, stand on a crown sign" if phase == 3 else ""
func grave_word() -> String:
	return "Claim the standard"
func shift(ph: int):
	for o in seals.duplicate():
		o.crumble()
	later.clear()
	clear_warn()
	judged.clear()
	phase = ph
	s = "shift"
	t = 2.6
	exposed = 0
	Game.fx.play("bell", .6)
	Game.I.shake(.6)
	if not remote:
		for f in Game.I.foes():
			f.die()
	if ph == 2:
		Game.P.lock = null
		march_t = 4.
		Game.I.voice(self, "The Forgotten King", "My banners. My people. March.", false)
		Game.ui.say("Three standards keep him safe. Claim them. When his army marches, stand on the blue road.", 6)
		for i in 3:
			var q := i * TAU / 3.
			var o := standard()
			var x := Game.AR.x + sin(q) * 10.4
			var z := Game.AR.y + cos(q) * 10.4
			o.position = Vector3(x, Game.H(x, z), z)
			o.rotation.y = q + PI
			Game.I.add_child(o)
			graves.append(o)
	else:
		for o in graves:
			o.visible = false
		march = {}
		army.visible = false
		Game.I.dark_to = .5
		Game.ui.say("His armour is turning to sand. When he lifts the sword to judge you, stand on a crown sign.", 6)
## A tall banner with a crown on it, and no name.
func standard() -> Node3D:
	var n := Node3D.new()
	var G := Game.I
	var c := CylinderMesh.new()
	c.top_radius = .05
	c.bottom_radius = .07
	c.height = 4.6
	c.radial_segments = 6
	n.add_child(G.shape(c, load("res://mat/dark.tres"), Vector3(0, 2.3, 0)))
	var bar := CylinderMesh.new()
	bar.top_radius = .04
	bar.bottom_radius = .04
	bar.height = 1.5
	bar.radial_segments = 6
	var m := G.shape(bar, load("res://mat/dark.tres"), Vector3(0, 4.3, .05))
	m.rotation.z = PI / 2
	n.add_child(m)
	var q := QuadMesh.new()
	q.size = Vector2(1.35, 2.5)
	var red := StandardMaterial3D.new()
	red.albedo_color = Color("#5a1714")
	red.roughness = .95
	red.cull_mode = BaseMaterial3D.CULL_DISABLED
	n.add_child(G.shape(q, red, Vector3(0, 3.0, .08)))
	for k in 5: # the crown on the cloth
		var p := PrismMesh.new()
		p.size = Vector3(.16, .5 if k == 2 else .38, .03)
		n.add_child(G.shape(p, Boss.glow("#6aa8ff", 1.8), Vector3((k - 2) * .17, 3.2 + (.06 if k == 2 else 0.), .11)))
	var l := OmniLight3D.new()
	l.light_color = Color("#7ab0ff")
	l.light_energy = 1.6
	l.omni_range = 6.
	l.position = Vector3(0, 2.6, 1.)
	n.add_child(l)
	return n
func cleanse(g):
	g.visible = false
	Game.fx.play("ward")
	Game.fx.burst(g.position + Vector3.UP * 2.6, 46, BLUE, 5, 2, .18, 1)
	var n := graves.filter(func(q): return q.visible).size()
	if n:
		Game.ui.say("%d standards left." % n if n > 1 else "One more standard.", 2)
	else:
		stagger(6.5)
		Game.ui.say("His army has nobody to follow. He is alone. Strike now!", 3)
func choose(d: float, py: float, W: float):
	var o := {"arc": 0. if d > 8. else 1.35, "cleave": 1.05 if d < 12. else .3, "lunge": 1.1 if d > 6. else .25, "blades": .85, "statues": .7}
	if phase == 3:
		o.judge = .85 if wrath else .6
		o.statues = .35
	if phase == 2:
		o.statues = .25 # the army is enough
	if Game.I.foes().is_empty() and seals.is_empty() and march.is_empty():
		o.summon = .24
	if who.get("pot") != null and who.pot > 24.:
		o = {"lunge": 1., "blades": 1.}
	var all := 0.
	for k in o:
		var ago := recent.rfind(k)
		if ago >= 0:
			o[k] *= .12 if ago == recent.size() - 1 else .5
		all += o[k]
	var r_ := randf() * all
	var n := "cleave"
	for k in o:
		r_ -= o[k]
		if r_ <= 0:
			n = k
			break
	recent.append(n)
	if recent.size() > 2:
		recent.pop_front()
	if n in ["arc", "cleave"] and randf() < .4:
		W *= randf_range(1.12, 1.38) # held back, to catch an early roll
	last = n
	s = n
	var x0 := position.x
	var z0 := position.z
	yaw = py
	var open := func(sec: float): exposed = maxf(exposed, sec if not sealed() and chain <= 0 else 0.)
	match n:
		"arc": # the great sword, once or twice, the second from the other side
			T = 1.2 * W
			t = T
			var wide := randf() < .35
			var two := phase > 1 and randf() < .5
			play("HeavyCharge" if wide else "Heavy2", .25, (.9 if wide else .55) / T)
			w(1, x0, z0, 7.2, py, T, 3.1 if wide else 1.1, func(): play("HeavySpin" if wide else "Heavy2", .06, 1.15, .4 if wide else .3); Game.fx.play("heavy"); Game.I.shake(.3); open.call(0. if two else 1.7); Game.I.blow(1, x0, z0, 7.2, py, 3.1 if wide else 1.1, HIT * hard * .9, position, true))
			if two:
				t = T + .75 * W
				later.append([T + .04, func():
					var y2 := atan2(who.position.x - position.x, who.position.z - position.z)
					var p := position
					yaw = y2
					w(1, p.x, p.z, 7.2, y2, .72 * W, 1.1, func(): play("Heavy1", .06, 1.2, .5); Game.fx.play("heavy"); open.call(1.7); Game.I.blow(1, p.x, p.z, 7.2, y2, 1.1, HIT * hard * .85, p, true))])
		"cleave":
			T = 1.5 * W
			t = T
			play("HeavyCharge", .3, .8 / T)
			var c := Vector3(x0 + sin(py) * minf(d, 5.), 0, z0 + cos(py) * minf(d, 5.))
			w(0, c.x, c.z, 3.4, 0, T, 1, func(): play("HeavyJumpAttack", .08, 1.1, .55); Game.fx.play("slam"); Game.I.shake(.7); dust_(c.x, c.z, 60); open.call(2.4); Game.I.blow(0, c.x, c.z, 3.4, 0, 1, HIT * hard * 1.1, position, true))
			for i in 3: # and the floor splits towards you
				w(2, c.x, c.z, 13., py + (i - 1) * .55, T + .28, .06, func(): row_(c.x, c.z, py + (i - 1) * .55, 13.); Game.I.blow(2, c.x, c.z, 13., py + (i - 1) * .55, .06, HIT * hard * .6, c), HUE)
		"lunge":
			T = 1.2 * W
			t = T
			play("HeavyCharge", .3, .8 / T)
			w(2, x0, z0, 13., py, T, .12, func(): play("HeavyUppercut", .06, 1.1, .4); Game.fx.play("heavy"); Game.I.shake(.4); open.call(1.9); Game.I.blow(2, x0, z0, 13., py, .12, HIT * hard, position, true))
		"blades": # swords of light rise where you are going
			var N := 3 + phase
			var lead := 1.1 * W
			T = lead + N * .36
			t = T
			play("HeavyRelease", .3, .5)
			for i in N:
				later.append([i * .36, func():
					var g: Vector3 = who.position + (who.vel * randf_range(.1, .8) if who.get("vel") is Vector3 else Vector3.ZERO)
					w(0, g.x, g.z, 2.3, 0, lead, 1, func(): Game.fx.play("crit", .6); Game.fx.burst(Vector3(g.x, Game.H(g.x, g.z) + .3, g.z), 30, HUE, 3, 4., .16, .7, 1); Game.I.blow(0, g.x, g.z, 2.3, 0, 1, HIT * hard * .62, g), HUE)])
		"statues": # the statues along the walls bring down their hands: three lanes, and then the other three
			T = 1.7 * W
			t = T + 1.1 * W
			play("HeavyRelease", .4, .4)
			var off := randi() % 2
			lanes(off, T)
			later.append([T * .72, func(): lanes(1 - off, 1.35 * W)])
		"judge":
			T = 3.1 * W
			t = T
			play("HeavyCharge", .4, .5 / T)
			Game.fx.play("bell", .5)
			if randf() < .4 and not Voice.talking():
				Game.I.voice(self, "The Forgotten King", "I judge you. Forgotten.", false)
			judged.clear()
			var q0 := randf() * TAU
			w(0, x0, z0, 17., 0, T, 1, func(): verdict(x0, z0), "#ff4a26")
			for i in (3 if not wrath else 2):
				var q := q0 + i * TAU / (3. if not wrath else 2.)
				var c := Vector3(Game.AR.x + sin(q) * 7.6, 0, Game.AR.y + cos(q) * 7.6)
				judged.append(c)
				w(0, c.x, c.z, 2.7, 0, T, 1, func(): Game.fx.burst(Vector3(c.x, Game.H(c.x, c.z) + .4, c.z), 26, BLUE, 2, 3., .16, .9, 1), BLUE)
		"summon":
			T = 1.3
			t = T
			Game.fx.play("bell", .9)
func row_(x: float, z: float, q: float, L_: float):
	for j in range(1, 9):
		dust_(x + sin(q) * j * L_ / 9., z + cos(q) * j * L_ / 9., 5)
func lanes(off: int, lead: float):
	for k in 6:
		if k % 2 == off:
			continue
		var z: float = Game.AR.y + 15. - k * 6.
		var side := 1. if (k / 2) % 2 else -1.
		var x: float = Game.AR.x + side * 19.
		var q := -PI / 2 * side
		w(2, x, z, 38., q, lead, .050, func(): row_(x, z, q, 38.); Game.fx.play("slam", 1.1); Game.I.shake(.25); Game.I.blow(2, x, z, 38., q, .050, HIT * hard * .74, Vector3(x, 0, z), true), HUE)
## The crown signs stand in the air, so that no red floor can hide them: a blue ring, a pillar of light and a crown.
static var beam: ShaderMaterial
func show_signs():
	if judged.is_empty():
		for n in signs:
			n.queue_free()
		signs.clear()
		return
	if signs.size():
		for n in signs:
			n.get_child(1).rotate_y(.03)
		return
	if beam == null:
		beam = ShaderMaterial.new()
		beam.shader = Shader.new()
		beam.shader.code = "shader_type spatial;render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,fog_disabled,shadows_disabled;void fragment(){ALBEDO=vec3(.30,.62,1.5);ALPHA=.70*pow(clamp(UV.y*2.,0.,1.),2.2);}"
		beam.render_priority = 4
	for c in judged:
		var n := Node3D.new()
		var t := CylinderMesh.new()
		t.top_radius = 2.7
		t.bottom_radius = 2.7
		t.height = 2.6
		t.cap_top = false
		t.cap_bottom = false
		t.radial_segments = 28
		n.add_child(Game.I.shape(t, beam, Vector3(0, 1.32, 0)))
		var k := Node3D.new()
		k.position.y = 2.9
		n.add_child(k)
		for i in 7:
			var p := PrismMesh.new()
			p.size = Vector3(.34, .95 if i % 2 == 0 else .62, .06)
			var m := Game.I.shape(p, Boss.glow("#6ab4ff", 2.2), Vector3(sin(i * TAU / 7.) * .62, 0, cos(i * TAU / 7.) * .62))
			m.rotation.y = i * TAU / 7.
			k.add_child(m)
		n.position = Vector3(c.x, Game.H(c.x, c.z), c.z)
		Game.I.add_child(n)
		signs.append(n)
## The sword comes down on everybody who does not stand on a crown sign. If it finds nobody, his arms are too tired to lift it again.
func verdict(x: float, z: float):
	play("HeavyRelease", .08, 1.)
	Game.fx.play("slam")
	Game.fx.play("bell", .5)
	Game.I.shake(.9)
	Game.fx.burst(Vector3(x, Game.H(x, z) + 2, z), 90, "#ffe0a0", 15, 1.4, .24, 1., 1)
	if remote:
		return
	var found := false
	for q in Game.I.heroes():
		if not is_instance_valid(q) or q.dead > 0 or judged.any(func(c): return Vector2(q.position.x - c.x, q.position.z - c.z).length() < 2.8):
			continue
		if q.get("dodge") == null or q.dodge <= 0.:
			found = true
		Game.I.blow(0, q.position.x, q.position.z, .7, 0, 1, HIT * hard * 1.2, Vector3(x, 0, z))
	judged.clear()
	if not found:
		stagger(5.)
		Game.ui.say("The judgment finds nobody. He is empty. Strike now!", 3)
func leave():
	judged.clear()
	show_signs()
	for o in seals:
		o.queue_free()
	seals.clear()
	super()
func tell() -> Array:
	var l := super()
	l.append_array([mark, ring_a, march.duplicate(), judged.duplicate()])
	return l
func hear(d: Array):
	if not over and s != "intro" and d[0] in ["arc", "cleave", "lunge", "blades", "statues", "judge"] and d[0] != s:
		play("HeavyCharge", .25, .7)
	if d.size() >= 18 and not over and s != "intro":
		if d[12].size() and seals.is_empty() and int(d[9]) == 1:
			call_guards(int(d[14]), float(d[15]))
		var left: Array = d[12].map(func(q): return int(q[0]))
		for o in seals.duplicate():
			if not o.i in left:
				o.crumble()
		judged = d[17] if d[0] == "judge" else []
		if march.is_empty() and not d[16].is_empty() and float(d[16].t) < 1.:
			go_march(float(d[16].q), float(d[16].gap), 0.)
			march.t = float(d[16].t)
	super(d)
