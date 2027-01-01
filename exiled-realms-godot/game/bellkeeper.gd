class_name Bellkeeper extends Boss
## The Bellkeeper, Herald of the Final Toll. Slow, enormous, and always on the beat. First the hammer and the rings that run along the floor;
## then two pillars that ring with him; then the floor itself, which burns, and only some of the stones are safe.
class Pillar extends Boss.Seal:
	func _ready():
		add_to_group("seal")
		h = 3.
		r = .8
		var c := CylinderMesh.new()
		c.top_radius = .55
		c.bottom_radius = .75
		c.height = 3.4
		c.radial_segments = 8
		add_child(Game.I.shape(c, load("res://mat/basalt.tres"), Vector3(0, 1.7, 0)))
		gem = MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = .62
		t.outer_radius = .86
		gem.mesh = t
		gem.material_override = Boss.glow("#ff8a2a", 3.)
		gem.position.y = 2.1
		add_child(gem)
	func _process(_dt):
		gem.position.y = 1.9 + .6 * sin(Time.get_ticks_msec() * .0025 + i * 2.)
	func on_hit(_s):
		Game.fx.play("bell", 1.4)
		gem.scale = Vector3.ONE * (.7 + .3 * hp / 4)
	func die():
		Game.fx.burst(position + Vector3.UP * 1.6, 50, "#ffb04a", 7, 1.6, .18, 1.)
		Game.fx.play("slam")
		remove_from_group("seal")
		b.seals.erase(self)
		if b.seals.is_empty():
			b.stagger(6.)
			Game.ui.say("The echo breaks, and he loses the beat. Strike now!", 3)
		else:
			Game.ui.say("One more pillar.", 2)
		queue_free()
const HUE := "#ff8a2a"
const HIT := 205.
var act := ""
var beat := 0.
var floor_t := 0.
var safe := []
var step_t := 0.
func _ready():
	add_to_group("boss")
	a = Actor.new("bellkeeper")
	a.scale = Vector3.ONE * 2.5
	add_child(a)
	h = 5.2
	r = 1.8
	def = 58.
	lv = int(Trials.again.get("lv", Game.risen(31)))
	hard = (1. + .03 * (lv - 31)) * Trials.HARD.bellkeeper * Gear.par_hit(lv)
	top = float(2500 + 230 * lv) * 1.42 * Trials.HARD.bellkeeper * Trials.learned() * Gear.par_hp(lv) * (1. + .15 * int(Game.S.get("exile", 0))) * Game.I.party.tough()
	hp = top
	core = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = .32
	sm.height = .64
	core.mesh = sm
	core.material_override = glow("#ffb040", 4)
	core.visible = false
	add_child(core)
	position = Vector3(Game.AR.x, Game.H(Game.AR.x, Game.AR.y - 7), Game.AR.y - 7)
	a.rotation.y = 0.
	play("HeavyIdle", .1)
	Game.fx.play("bell", .5)
	get_tree().create_timer(2.4).timeout.connect(func(): Game.fx.play("bell", .5); Game.I.shake(.6))
func play(n: String, blend := .3, speed := 1., from := 0.):
	if act != n or not n in ["HeavyIdle", "HeavyWalking"]:
		act = n
		a.play(n, blend, speed, from)
func stagger(sec: float):
	exposed = sec
	s = "down"
	t = sec
	later.clear()
	clear_warn()
	Game.fx.play("bell", .7)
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
	clear_warn()
	later.clear()
	Game.fx.sing("")
	Game.fx.play("die")
	Game.I.stop = .5
	Game.I.shake(.9)
	Game.I.voice(self, "The Bellkeeper", "She… came up? The little one… came up. Then I can… stop.", false)
func summon(i: int):
	if remote:
		return
	var q := randf() * TAU
	var f := Game.I.spawn("sentry" if i % 2 == 0 else "crawler", Game.AR.x + sin(q) * 13, Game.AR.y + cos(q) * 13, Game.I.foe_level(28), true)
	f.top = roundf(f.top * .5)
	f.hp = f.top
## A ring of fire that runs outwards along the floor. It hurts only where it is, so it can be jumped or rolled through.
func wave_(x: float, z: float, lead: float, n := 5):
	var part := hard * HIT * .62
	for i in n:
		var r0 := 2.6 + i * 2.7
		w(0, x, z, r0 + 1.3, 0, lead + i * .30, 1, func():
			for k in 22:
				var q := k * TAU / 22.
				Game.fx.burst(Vector3(x + sin(q) * r0, Game.H(x + sin(q) * r0, z + cos(q) * r0) + .2, z + cos(q) * r0), 2, HUE, 1.2, 1.8, .16, .5, 3)
			Game.fx.play("heavy")
			band_(x, z, r0, part), HUE if i == 0 else "#7a2c0c")
## Everybody on this ring who has his feet on the floor is hit.
func band_(x: float, z: float, r0: float, part: float):
	if remote:
		return
	for q in Game.I.heroes():
		if not is_instance_valid(q) or q.dead > 0:
			continue
		var d := Vector2(q.position.x - x, q.position.z - z).length()
		if absf(d - r0) < 1.35 and (q.get("jy") == null or q.jy < .55):
			Game.I.blow(0, q.position.x, q.position.z, .7, 0, 1, part, Vector3(x, 0, z))
func tick(dt: float):
	if s != "intro":
		Words.chatter(self, "bellkeeper", dt)
	who_t -= dt
	if who_t <= 0 or not is_instance_valid(who):
		who_t = randf_range(2., 4.5)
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
	var W: float = Game.D.DIFF[Game.S.diff][1] * (1. if phase < 2 else .93) * (.88 if wrath else 1.) * (.82 if chain > 0 else 1.)
	var k := 1 - exp(-4 * dt)
	var sp := 0.
	t -= dt
	exposed = maxf(0, exposed - dt)
	fl_t = maxf(0, fl_t - dt)
	a.flash(fl_t * 4)
	if s == "intro":
		var q := 6.4 - t
		if q < 3. and randf() < .5: # dust falls from the walls at every toll
			var e := randf() * TAU
			Game.fx.burst(Vector3(Game.AR.x + sin(e) * 15., position.y + 6., Game.AR.y + cos(e) * 15.), 6, "#8a7a70", 1.2, .3, .16, 1.6, 3)
		sp = 1.1 if q > 1.4 and q < 4. else 0.
		play("HeavyWalking" if sp > 0 else "HeavyIdle", .4, .7)
		if q > 3.9 and not said:
			said = true
			Game.ui.toast("The Bellkeeper", "Herald of the Final Toll", 3)
			Game.fx.play("bell", .5)
			Game.I.shake(.7)
			Game.I.voice(self, "The Bellkeeper", "Hear… the end… of your journey.", false)
		if t <= 0:
			s = "move"
			phase = maxi(phase, 1)
			cool = 1.4
			Game.I.end_cine()
			Game.fx.sing("bell")
			Game.P.lock = self
	elif s == "dead":
		var q := -t
		if act != "CrouchIdle":
			play("CrouchIdle", 1.2)
		a.mesh.transparency = ss(3.2, 5.8, q)
		if q < 5.4 and randf() < .6:
			Game.fx.burst(position + Vector3(randf_range(-1, 1), randf() * 4., randf_range(-1, 1)), 7, "#ffc27a" if q > 1.5 else "#ff8a2a", 2, 2, .18, 1.8, -1)
		if q > 1.6 and q - dt <= 1.6 or q > 3.4 and q - dt <= 3.4:
			Game.fx.play("bell", .6 if q < 3 else .9)
		if q > 6.:
			Game.I.finish_boss()
			return
	else:
		var f := hp / top
		if not remote and f < .13 and not wrath and phase == 3:
			wrath = true
			Game.I.voice(self, "The Bellkeeper", "Forty-one… forty-one… why does nobody… answer?", false)
			Words.next_ = 10.
		var ph := 1 if f > .70 else 2 if f > .35 else 3
		if not remote and ph > phase and s == "move":
			shift(ph)
		if phase == 2 and seals.size() and s != "shift": # the pillars answer him on the beat
			beat -= dt
			if beat <= 0 and not remote:
				beat = 5.4 * W
				var o = seals[randi() % seals.size()]
				Game.fx.play("bell", 1.2)
				wave_(o.position.x, o.position.z, 1.3 * W, 3)
		if phase == 3 and not remote and s != "shift":
			floor_t -= dt
			if floor_t <= 0:
				floor_t = 9.5 * W
				burn_floor(2.3 * W)
		match s:
			"move":
				yaw += angle_difference(yaw, py) * minf(1, dt * 2.4)
				sp = 2.5 if d > 5.4 else 0.
				play("HeavyWalking" if sp > 0 else "HeavyIdle", .35, .9)
				cool -= dt
				if not remote and cool <= 0 and (Game.I.state == "play" or Game.I.party.on):
					choose(d, py, W)
			"swing", "slam", "toll", "charge", "chain", "final":
				if s in ["swing", "slam"] and t > T * .4:
					yaw += angle_difference(yaw, py) * minf(1, dt * 1.6)
				if s == "charge" and t < 0 and t > -.5:
					sp = 15.
				if t < (-1.5 if s in ["slam", "final"] else -.9):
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
					cool = 1.4
	if sp > 0 and s == "move" or s == "intro" and sp > 0:
		step_t -= dt
		if step_t <= 0:
			step_t = .72
			Game.fx.play("heavy", .6)
			Game.I.shake(.10)
	position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
	var e := Vector2(position.x - Game.AR.x, position.z - Game.AR.y)
	if e.length() > 11.5:
		position.x -= e.x * dt * 1.6
		position.z -= e.y * dt * 1.6
	position.y = Game.H(position.x, position.z)
	a.position.y = 0.
	a.rotation = Vector3(0, yaw, 0)
	core.visible = not over and exposed > 0
	if core.visible:
		core.global_position = a.at("chest", Vector3(0, .16, .26))
		core.scale = Vector3.ONE * (1 + .15 * sin(tm * 9))
func status() -> String:
	return "He can be hurt now" if exposed > 0 else "Break the two ringing pillars" if seals.size() else "Stand on the dark stones when the floor lights up" if phase == 3 else ""
func shift(ph: int):
	later.clear()
	clear_warn()
	phase = ph
	s = "shift"
	t = 2.6
	exposed = 0
	Game.fx.play("bell", .5)
	Game.I.shake(.7)
	if not remote:
		for f in Game.I.foes():
			f.die()
	if ph == 2:
		Game.P.lock = null
		beat = 4.
		Game.ui.say("Two pillars ring with him, and nothing gets through. Break them between the rings of fire.", 6)
		for i in 2:
			var q := [1.1, 4.2][i] as float
			var o := Pillar.new()
			o.b = self
			o.i = i
			var x := Game.AR.x + sin(q) * 9.6
			var z := Game.AR.y + cos(q) * 9.6
			o.position = Vector3(x, Game.H(x, z), z)
			Game.I.add_child(o)
			seals.append(o)
	else:
		for o in seals.duplicate():
			o.remove_from_group("seal")
			o.queue_free()
		seals.clear()
		floor_t = 3.4
		Game.I.dark_to = .6
		Game.ui.say("The floor is giving way. When it lights up, get to the dark stones.", 6)
## The whole floor burns, except for three lanes of stone.
func burn_floor(lead: float):
	var n := 6
	var off := randi() % 2
	var a0 := randf() * TAU
	Game.fx.play("bell", .8)
	for i in n:
		if i % 2 == off:
			continue
		var q := a0 + i * TAU / n
		w(1, Game.AR.x, Game.AR.y, 17., q, lead, TAU / n / 2. - .02, func():
			for j in 18:
				var e := q + randf_range(-.5, .5)
				var L_ := randf_range(3, 16)
				Game.fx.burst(Vector3(Game.AR.x + sin(e) * L_, Game.H(Game.AR.x, Game.AR.y) + .2, Game.AR.y + cos(e) * L_), 7, "#ff7a1c", 2.4, 3.4, .22, .9, 3)
			Game.fx.play("slam")
			Game.I.shake(.4)
			Game.I.blow(1, Game.AR.x, Game.AR.y, 17., q, TAU / n / 2. - .02, HIT * hard * .74, Vector3(Game.AR.x, 0, Game.AR.y), true), "#ff5a12")
func choose(d: float, py: float, W: float):
	var o := {"swing": 0. if d > 8.5 else 1.3, "slam": 1.1 if d < 13 else .4, "toll": .9, "charge": 1.1 if d > 7 else .15, "chain": .7}
	if phase == 3 and not wrath:
		o.final = .35
	elif wrath:
		o.final = .7
	if Game.I.foes().is_empty():
		o.summon = .28
	if who.get("pot") != null and who.pot > 24.:
		o = {"charge": 1., "chain": 1.}
	var all := 0.
	for k in o:
		var ago := recent.rfind(k)
		if ago >= 0:
			o[k] *= .12 if ago == recent.size() - 1 else .5
		all += o[k]
	var r_ := randf() * all
	var n := "slam"
	for k in o:
		r_ -= o[k]
		if r_ <= 0:
			n = k
			break
	recent.append(n)
	if recent.size() > 2:
		recent.pop_front()
	if n in ["swing", "slam"] and randf() < .4:
		W *= randf_range(1.12, 1.4)
	last = n
	s = n
	var x0 := position.x
	var z0 := position.z
	yaw = py
	match n:
		"swing":
			T = 1.35 * W
			t = T
			var wide := randf() < .4
			play("HeavyCharge" if wide else "Heavy2", .25, (.9 if wide else .55) / T)
			var yw := py
			w(1, x0, z0, 7.6, yw, T, 3.1 if wide else 1.0, func(): play("HeavySpin" if wide else "Heavy2", .06, 1.1, .4 if wide else .3); Game.fx.play("heavy"); Game.I.shake(.35); exposed = maxf(exposed, 1.8 if not sealed() and chain <= 0 else 0.); Game.I.blow(1, x0, z0, 7.6, yw, 3.1 if wide else 1.0, HIT * hard, position, true))
		"slam": # the hammer comes down, and the floor answers
			T = 1.6 * W
			t = T
			play("HeavyCharge", .3, .8 / T)
			var c := Vector3(x0 + sin(py) * minf(d, 5.4), 0, z0 + cos(py) * minf(d, 5.4))
			w(0, c.x, c.z, 3.6, 0, T, 1, func(): play("HeavyJumpAttack", .08, 1.1, .55); Game.fx.play("slam"); Game.fx.play("bell", .6); Game.I.shake(.8); Game.fx.burst(Vector3(c.x, Game.H(c.x, c.z) + .3, c.z), 60, HUE, 9, 1.6, .2, .9, 5); exposed = maxf(exposed, 2.6 if not sealed() else 0.); Game.I.blow(0, c.x, c.z, 3.6, 0, 1, HIT * hard * 1.1, c); wave_(c.x, c.z, .55, 3 + phase))
		"toll":
			T = 1.5 * W
			t = T
			play("HeavyIdle", .3)
			Game.fx.play("bell", .5)
			w(0, x0, z0, 4.6, 0, T, 1, func(): Game.fx.play("bell", .5); Game.I.shake(.6); Game.I.blow(0, x0, z0, 4.6, 0, 1, HIT * hard * .8, position); wave_(x0, z0, .5, 5))
		"charge":
			T = 1.4 * W
			t = T
			play("HeavyCharge", .3, .8 / T)
			var yw := py
			w(2, x0, z0, 14., yw, T, .13, func(): play("HeavyUppercut", .06, 1.1, .4); Game.fx.play("heavy"); Game.I.shake(.5); exposed = maxf(exposed, 2. if not sealed() else 0.); Game.I.blow(2, x0, z0, 14., yw, .13, HIT * hard * 1.05, position, true))
		"chain": # chains strike the floor where you are, one after another
			var N := 3 + phase
			var lead := 1.15 * W
			T = lead + N * .42
			t = T
			play("HeavyRelease", .3, .5)
			for i in N:
				later.append([i * .42, func():
					var g: Vector3 = who.position + (who.vel * randf_range(.1, .6) if who.get("vel") is Vector3 else Vector3.ZERO)
					w(0, g.x, g.z, 2.4, 0, lead, 1, func(): Game.fx.play("block"); Game.fx.burst(Vector3(g.x, Game.H(g.x, g.z) + .3, g.z), 26, HUE, 6, 2., .14, .8, 4); Game.I.blow(0, g.x, g.z, 2.4, 0, 1, HIT * hard * .66, g), HUE)])
		"final": # the final toll: everywhere except close to a pillar of stone, and then he can hardly stand
			T = 3.4 * W
			t = T
			play("HeavyCharge", .4, .5 / T)
			Game.fx.play("bell", .4)
			Game.ui.say("The final toll! Get behind a pillar.", 3)
			w(0, x0, z0, 17., 0, T, 1, func(): play("HeavyRelease", .08, 1.); Game.fx.play("bell", .4); Game.fx.play("slam"); Game.I.shake(1.); Game.fx.burst(Vector3(x0, Game.H(x0, z0) + 2, z0), 90, "#ffd08a", 16, 1.4, .24, 1., 1); final_(x0, z0); stagger(5.), "#ffb84a")
		"summon":
			T = 1.4
			t = T
			Game.fx.play("bell", .9)
## Whoever has one of the six stone pillars between himself and the bell hears nothing.
func final_(x: float, z: float):
	if remote:
		return
	for q in Game.I.heroes():
		if not is_instance_valid(q) or q.dead > 0 or hidden_(Vector2(x, z), Vector2(q.position.x, q.position.z)):
			continue
		Game.I.blow(0, q.position.x, q.position.z, .7, 0, 1, HIT * hard * 1.25, Vector3(x, 0, z))
static func hidden_(from: Vector2, p: Vector2) -> bool:
	for i in 6:
		var a_ := i / 6. * TAU + PI / 6.
		var c := Game.AR + Vector2(sin(a_), cos(a_)) * 13.4
		var v := p - from
		var u := clampf((c - from).dot(v) / maxf(.01, v.length_squared()), 0., 1.)
		if u < 1. and (from + v * u).distance_to(c) < 1.35:
			return true
	return false
func hear(d: Array):
	if not over and s != "intro" and d[0] in ["swing", "slam", "toll", "charge", "chain", "final"] and d[0] != s:
		play("HeavyCharge", .25, .7)
	super(d)
