class_name Vespera extends Boss
## Vespera, the Mourning Bride. First her doubles, which cast no petals; then the mirror shield and six bells, of which three are true;
## then the dark, where only silver footprints show where she is, and three vow candles that hold her up.
class Bell extends Boss.Seal:
	var real := true
	func _ready():
		add_to_group("seal")
		gem = MeshInstance3D.new()
		var s := CylinderMesh.new()
		s.top_radius = .16
		s.bottom_radius = .42
		s.height = .72
		gem.mesh = s
		gem.material_override = load("res://mat/gold.tres")
		gem.position.y = 1.75
		add_child(gem)
		for x in [-.62, .62]:
			var m := MeshInstance3D.new()
			m.mesh = Quests.bx(.12, 2.5, .12)
			m.material_override = load("res://mat/dstone.tres")
			m.position = Vector3(x, 1.25, 0)
			add_child(m)
		var t := MeshInstance3D.new()
		t.mesh = Quests.bx(1.5, .14, .16)
		t.material_override = load("res://mat/dstone.tres")
		t.position.y = 2.45
		add_child(t)
		if real: # petals fall only on the true ones
			var c := Vespera.fall(1.3, 26)
			c.position.y = 3.2
			add_child(c)
	func on_hit(_s):
		Game.fx.play("bell" if real else "bad")
		gem.rotation.z = randf_range(-.4, .4)
		if not real:
			hp = 4.
			if b.cross_t <= 0:
				b.cross_t = 3.
				Game.ui.say("That bell has no voice. Look for the ones the petals fall on.", 3)
				b.punish(position)
	func die():
		if not real:
			hp = 4.
			return
		Game.fx.burst(position + Vector3.UP * 1.7, 40, "#ffd9e4", 6, 1.5, .16)
		Game.fx.play("bell")
		remove_from_group("seal")
		b.seals.erase(self)
		if b.seals.filter(func(o): return o.real).is_empty():
			for o in b.seals.duplicate():
				o.remove_from_group("seal")
				b.seals.erase(o)
				o.queue_free()
			b.exposed = 6.
			b.s = "down"
			b.t = 6.
			b.later.clear()
			b.clear_warn()
			Game.ui.say("The mirror breaks. She can be hurt. Strike now!", 3)
		else:
			Game.ui.say("%d more." % b.seals.filter(func(o): return o.real).size(), 2)
		queue_free()
## A little snow of petals.
static func fall(wide: float, n: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = n
	p.lifetime = 2.6
	p.preprocess = 2.
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(wide * .5, .2, wide * .5)
	p.direction = Vector3(.2, -1, 0)
	p.initial_velocity_min = .5
	p.initial_velocity_max = .9
	p.gravity = Vector3(.1, -.3, 0)
	p.angle_max = 360.
	p.angular_velocity_max = 120.
	if is_instance_valid(Valley.I):
		p.mesh = Valley.I.petals.mesh
	p.scale_amount_min = 1.2
	p.scale_amount_max = 2.
	return p
var doubles := []
var act := ""
var cross_t := 0.
var step_t := 0.
var glide := Vector3.ZERO
const HUE := "#ffb3cc"
const FALSE_ := "#8fb4d8"
const HIT := 170.
func _ready():
	add_to_group("boss")
	a = Actor.new("vespera")
	a.scale = Vector3.ONE * 1.45
	add_child(a)
	h = 3.
	r = .9
	def = 50.
	lv = int(Trials.again.get("lv", Game.risen(23)))
	hard = (1. + .03 * (lv - 23)) * Trials.HARD.vespera * Gear.par_hit(lv)
	top = float(2500 + 230 * lv) * 1.30 * Trials.HARD.vespera * Trials.learned() * Gear.par_hp(lv) * (1. + .15 * int(Game.S.get("exile", 0))) * Game.I.party.tough()
	hp = top
	core = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = .20
	sm.height = .4
	core.mesh = sm
	core.material_override = glow("#ff9ac0", 4)
	core.visible = false
	add_child(core)
	position = Vector3(Game.AR.x, Game.H(Game.AR.x, Game.AR.y - 5), Game.AR.y - 5)
	y_ = -4.
	a.position.y = y_
	play("w_mourn", .1)
	if is_instance_valid(Valley.I):
		Valley.I.petals.speed_scale = 0. # the petals stop in the air
	Game.fx.play("whisper")
func play(n: String, blend := .25, speed := 1., from := 0.):
	if act != n or n.begins_with("k_"):
		act = n
		a.play(n, blend, speed, from, n.begins_with("k_"))
func sealed() -> bool:
	return seals.any(func(o): return o.real)
func die():
	if over:
		return
	over = true
	s = "dead"
	t = 0
	Game.P.lock = null
	Game.P.inv = 9
	undouble()
	a.mesh.transparency = 0.
	for f in Game.I.foes():
		f.die()
	clear_warn()
	later.clear()
	Game.fx.sing("")
	Game.fx.play("die")
	Game.I.stop = .5
	Game.I.shake(.6)
	Game.I.voice(self, "Vespera", "The doors… they’re opening. Lucan, you’re late. You’re always late.", false)
func summon(i: int):
	if remote:
		return
	var q := randf() * TAU
	var f := Game.I.spawn("echo" if i % 2 == 0 else "hollow", Game.AR.x + sin(q) * 11, Game.AR.y + cos(q) * 11, Game.I.foe_level(18), true)
	f.top = roundf(f.top * .55)
	f.hp = f.top
## Two false brides. They look and move like her, but nothing they do can hurt, and no petals fall around them.
func double(n: int):
	undouble()
	for i in n:
		var d := Actor.new("vespera")
		d.scale = a.scale
		d.play("w_mourn", 0)
		Game.I.add_child(d)
		d.mesh.transparency = .25
		doubles.append(d)
func undouble():
	for d in doubles:
		if is_instance_valid(d):
			Game.fx.burst(d.position + Vector3.UP * 1.6, 16, "#cfe0f4", 2.4, 1.2, .13, .8, -1)
			d.queue_free()
	doubles = []
func punish(p: Vector3):
	if remote:
		return
	w(0, p.x, p.z, 4.6, 0, 1.1, 1, func(): Game.fx.play("slam"); Game.fx.burst(p + Vector3.UP * .4, 40, FALSE_, 7, 1.4, .18, .9, 4); Game.I.blow(0, p.x, p.z, 4.6, 0, 1, HIT * hard * .7, p))
	summon(0)
func tick(dt: float):
	if s != "intro":
		Words.chatter(self, "vespera", dt)
	who_t -= dt
	cross_t -= dt
	if who_t <= 0 or not is_instance_valid(who):
		who_t = randf_range(1.5, 4.)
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
	var W: float = Game.D.DIFF[Game.S.diff][1] * (.92 if phase < 2 else .86) * (.85 if wrath else 1.) * (.80 if chain > 0 else 1.)
	var y := .55 + .16 * sin(tm * 1.1) # she never touches the floor
	var k := 1 - exp(-4 * dt)
	var sp := 0.
	var side := 0.
	var lean := 0.
	t -= dt
	exposed = maxf(0, exposed - dt)
	fl_t = maxf(0, fl_t - dt)
	a.flash(fl_t * 4)
	if s == "intro":
		var q := 6.4 - t
		y = L(-4., .8, ss(1.2, 4., q))
		a.mesh.transparency = 1. - ss(1.4, 3.6, q)
		if q > 1. and q < 4. and randf() < .5:
			Game.fx.burst(position + Vector3.UP * randf() * 3., 5, "#f4d4de", 1.4, 1.2, .12, 1.4, -.5)
		if q > 3.3 and not said:
			said = true
			play("k_Spellcast_Raise", .5, .7)
			Game.ui.toast("Vespera", "The Mourning Bride", 3)
			Game.I.voice(self, "Vespera", "I waited. The world forgot to return.", false)
		if t <= 0:
			s = "move"
			phase = maxi(phase, 1)
			cool = 1.2
			a.mesh.transparency = 0.
			Game.I.end_cine()
			Game.fx.sing("bride")
			Game.P.lock = self
	elif s == "dead":
		var q := -t
		play("w_mourn", .8)
		y = L(.6, .1, ss(0., 2., q)) + ss(2.6, 5.8, q) * 3.4
		a.mesh.transparency = ss(3., 5.6, q)
		if is_instance_valid(Valley.I):
			Valley.I.petals.speed_scale = 1.
		if q < 5.4 and randf() < .6:
			Game.fx.burst(position + Vector3.UP * (y + randf() * 2.6), 7, "#ffd9e4" if q > 1.5 else "#cfe0f4", 2, 2, .16, 1.8, -1)
		if q > 5.8:
			Game.I.finish_boss()
			return
	else:
		var f := hp / top
		if not remote and f < .14 and not wrath and phase == 3:
			wrath = true
			Game.fx.play("roar")
			Game.I.voice(self, "Vespera", "Don’t open them. Please. Not yet. Not without him.", false)
			Words.next_ = 10.
		var ph := 1 if f > .70 else 2 if f > .35 else 3
		if not remote and ph > phase and s == "move":
			shift(ph)
		if phase == 3: # in the dark she is almost nothing; her footprints are not
			var see := 1. if exposed > 0 or s == "down" else .34 if s == "move" else .62
			a.mesh.transparency = move_toward(a.mesh.transparency, 1. - see, dt * 1.6)
			step_t -= dt
			if step_t <= 0 and s != "down":
				step_t = .34
				var o := Vector3(cos(yaw), 0, -sin(yaw)) * (.22 if randf() < .5 else -.22)
				Game.fx.burst(position + o + Vector3.UP * .06, 5, "#e8f2ff", .25, .1, .15, 1.8, 0)
		else:
			a.mesh.transparency = move_toward(a.mesh.transparency, 0., dt * 2.)
		match s:
			"move":
				yaw += angle_difference(yaw, py) * minf(1, dt * 3.4)
				play("w_mourn", .4)
				sp = 2.6 if d > 8. else -1.8 if d < 3.6 else .3
				side = sin(tm * .37) * 2.2
				cool -= dt
				if not remote and cool <= 0 and (Game.I.state == "play" or Game.I.party.on):
					choose(d, py, W)
			"sweep": # a long gliding claw
				lean = .35
				if t > T * .35:
					yaw += angle_difference(yaw, py) * minf(1, dt * 2.)
				if t < 0 and t > -.35:
					sp = 9.
				if t < -.7:
					s = "move"
					rest()
			"mirage":
				if t < T * .5 and doubles.size() and glide != Vector3.ZERO:
					pass
				if t < -.25:
					sp = 0.
				if t < -.9:
					undouble()
					s = "move"
					rest()
			"wail", "rings", "petals", "veil":
				y += .7 * ss(0., .5, T - t)
				if t < -.6:
					s = "move"
					rest()
			"blink":
				a.mesh.transparency = clampf(1. - absf(t - T * .45) * 3., a.mesh.transparency, 1.)
				if t < T * .45 and spot != Vector3.ZERO and not remote:
					position = spot
					spot = Vector3.ZERO
					yaw = atan2(P.position.x - position.x, P.position.z - position.z)
					reset_physics_interpolation()
					Game.fx.burst(position + Vector3.UP * 1.6, 30, "#f4d4de", 3, 1.5, .14, .9, -1)
				if t < -.6:
					s = "move"
					rest()
			"shift":
				y = 1.6
				play("k_Spellcasting", .4)
				if randf() < .4:
					Game.fx.burst(position + Vector3.UP * 2, 6, "#f4d4de", 4, 2, .14, .9, -1)
				if t <= 0:
					s = "move"
					cool = .8
			"down": # she comes down to the floor, and can be reached
				y = .02
				k = 1 - exp(-8 * dt)
				play("CrouchIdle", .3)
				if t <= 0:
					s = "move"
			"summon":
				play("k_Spellcast_Raise", .3)
				if t <= 0:
					summon(0)
					if phase > 1:
						summon(1)
					s = "move"
					cool = 1.4
		for g in graves:
			if g.visible:
				g.scale.y = 1. + .06 * sin(tm * 7. + g.position.x)
	position += (Vector3(sin(yaw), 0, cos(yaw)) * sp + Vector3(cos(yaw), 0, -sin(yaw)) * side) * dt
	var e := Vector2(position.x - Game.AR.x, position.z - Game.AR.y)
	if e.length() > 11.5:
		position.x -= e.x * dt * 1.4
		position.z -= e.y * dt * 1.4
	position.y = Game.H(position.x, position.z)
	y_ = lerpf(y_, y, k)
	a.position.y = y_
	a.rotation = Vector3(lerpf(a.rotation.x, lean + clampf(sp * .02, -.1, .2), k), yaw, lerpf(a.rotation.z, -side * .04, k))
	for i in doubles.size():
		if is_instance_valid(doubles[i]):
			doubles[i].position.y = Game.H(doubles[i].position.x, doubles[i].position.z) + y_
	core.visible = not over and exposed > 0
	if core.visible:
		core.global_position = a.at("chest", Vector3(0, .14, .20))
		core.scale = Vector3.ONE * (1 + .15 * sin(tm * 9))
		if randf() < .25:
			Game.fx.burst(core.global_position, 3, "#ff9ac0", 1.4, 1, .12, .5, 0)
func status() -> String:
	return "She can be hurt now" if exposed > 0 else "Ring the three bells the petals fall on" if sealed() else "Follow the silver footprints. Put out the vow candles" if phase == 3 and graves.any(func(g): return g.visible) else ""
func grave_word() -> String:
	return "Put out the vow candle"
func shift(ph: int):
	later.clear()
	undouble()
	phase = ph
	s = "shift"
	t = 2.4
	exposed = 0
	Game.fx.play("bell")
	Game.fx.sing("bride")
	Game.I.shake(.35)
	if not remote:
		for f in Game.I.foes():
			f.die()
	if ph == 2:
		Game.P.lock = null
		Game.ui.say("A mirror protects her. Petals fall on three of the six bells. Ring those three.", 6)
		for i in 6:
			var q := i * TAU / 6 + .5
			var x := Game.AR.x + sin(q) * 12.6
			var z := Game.AR.y + cos(q) * 12.6
			var o := Bell.new()
			o.b = self
			o.i = i
			o.real = i in [[0, 2, 3], [1, 3, 4], [0, 4, 5], [1, 2, 5]][int(Game.S.day) % 4]
			o.position = Vector3(x, Game.H(x, z), z)
			o.rotation.y = q
			Game.I.add_child(o)
			seals.append(o)
	else:
		for o in seals.duplicate():
			o.remove_from_group("seal")
			o.queue_free()
		seals.clear()
		Game.I.dark_to = 1.
		Game.ui.say("She is almost invisible. Follow the silver footprints, and put out the three vow candles.", 6)
		for q in [.6, 2.7, 4.8]:
			var x: float = Game.AR.x + sin(q) * 13
			var z: float = Game.AR.y + cos(q) * 13
			var n := Node3D.new()
			n.position = Vector3(x, Game.H(x, z), z)
			var c := CylinderMesh.new()
			c.top_radius = .13
			c.bottom_radius = .16
			c.height = 1.3
			n.add_child(Game.I.shape(c, load("res://mat/jplast.tres"), Vector3(0, .65, 0)))
			n.add_child(Game.I.shape(Quests.ball(.12), glow("#ffc27a", 6), Vector3(0, 1.45, 0)))
			var l := OmniLight3D.new()
			l.light_color = Color("#ffb070")
			l.light_energy = 3.
			l.omni_range = 8.
			l.position.y = 1.6
			n.add_child(l)
			Game.I.add_child(n)
			graves.append(n)
		summon(0)
func cleanse(g):
	g.visible = false
	Game.fx.play("ward")
	Game.fx.burst(g.position + Vector3.UP * 1.4, 40, "#ffd9a8", 5, 2, .14, 1)
	exposed = 5
	s = "down"
	t = 5
	later.clear()
	clear_warn()
	undouble()
	Game.ui.say("The candle goes out, and she falls. Strike now!", 3)
func choose(d: float, py: float, W: float):
	var o := {"sweep": 0. if d > 10 else 1.3, "wail": 1.1 if d < 6 else .2, "petals": .9, "veil": .8, "mirage": .9 if phase < 3 else .5, "blink": .9 if d > 6 else .35, "rings": 0. if phase < 2 else .8}
	if Game.I.foes().size() < 1:
		o.summon = .35
	if who.get("pot") != null and who.pot > 24.:
		o = {"blink": 1., "sweep": 1.}
	var all := 0.
	for k in o:
		var ago := recent.rfind(k)
		if ago >= 0:
			o[k] *= .12 if ago == recent.size() - 1 else .5
		all += o[k]
	var r_ := randf() * all
	var n := "sweep"
	for k in o:
		r_ -= o[k]
		if r_ <= 0:
			n = k
			break
	recent.append(n)
	if recent.size() > 2:
		recent.pop_front()
	if n in ["sweep", "wail"] and randf() < .4:
		W *= randf_range(1.12, 1.4) # held back, to catch an early roll
	last = n
	s = n
	var x0 := position.x
	var z0 := position.z
	yaw = py
	match n:
		"sweep":
			T = 1.15 * W
			t = T
			play("k_Spellcast_Raise", .2, 1. / T)
			var yw := py
			w(1, x0, z0, 7.4, yw, T, .85, func(): play("k_Spellcast_Shoot", .06, 1.5); Game.fx.play("heavy"); exposed = maxf(exposed, 1.8 if not sealed() and chain <= 0 else 0.); Game.I.blow(1, x0, z0, 7.4, yw, .85, HIT * hard, position, true))
		"wail":
			T = 1.35 * W
			t = T
			play("k_Spellcasting", .2, 1.)
			Game.fx.play("whisper")
			w(0, x0, z0, 6.6, 0, T, 1, func(): play("k_Spellcast_Raise", .06, 1.6, .3); Game.fx.play("roar", 1.6); Game.I.shake(.5); Game.fx.burst(Vector3(x0, Game.H(x0, z0) + 1.4, z0), 60, "#f4d4de", 10, 1.4, .2, .9, 2); exposed = maxf(exposed, 2.2 if not sealed() and chain <= 0 else 0.); Game.I.blow(0, x0, z0, 6.6, 0, 1, HIT * hard * 1.05, position, true))
		"petals": # a trail of circles that follows you
			var N := 5 + phase * 2
			var lead := 1. * W
			T = lead + N * .19
			t = T
			play("k_Spellcast_Long", .2, 1.)
			for i in N:
				later.append([i * .19, func():
					var g: Vector3 = who.position + (who.vel * randf_range(.1, .7) if who.get("vel") is Vector3 else Vector3.ZERO)
					var e := Vector2.from_angle(randf() * TAU) * randf_range(0, 1.8)
					var x := g.x + e.x
					var z := g.z + e.y
					w(0, x, z, 2., 0, lead, 1, func(): Game.fx.play("crit", .6); Game.fx.burst(Vector3(x, Game.H(x, z) + .3, z), 22, "#ffc4d6", 5, 2.4, .13, .8, 2); Game.I.blow(0, x, z, 2., 0, 1, HIT * hard * .68, Vector3(x, 0, z)), HUE)])
		"veil": # torn bands of the veil, thrown along the floor
			T = 1.1 * W
			t = T
			play("k_Spellcast_Long", .2, 1.)
			Game.fx.play("whisper")
			var N := 3 if phase == 1 else 5
			for i in N:
				var q := py + (i - (N - 1) / 2.) * .40
				w(2, x0, z0, 18, q, T, .05, func(): band(i, x0, z0, q), HUE)
		"rings": # turning light
			var N := 6 + 2 * phase
			var lead := .95 * W
			T = lead + N * .16
			t = T
			play("k_Spellcasting", .2, 1.)
			var a0 := randf() * TAU
			var dir_ := 1. if randf() < .5 else -1.
			for i in N:
				later.append([i * .16, func():
					for q in [0., PI]:
						var yw: float = a0 + dir_ * i * .40 + q
						w(2, x0, z0, 16, yw, lead, .05, func(): band(i, x0, z0, yw), HUE)])
		"mirage": # three brides, one of them real
			T = 1.5 * W
			t = T
			double(2)
			glide = Vector3.ONE
			Game.fx.play("whisper")
			var spots := []
			var a0 := randf() * TAU
			for i in 3:
				var q := a0 + i * TAU / 3
				var c := Vector2(who.position.x + sin(q) * 7., who.position.z + cos(q) * 7.) - Game.AR
				c = c.limit_length(12.)
				spots.append(Vector3(Game.AR.x + c.x, 0, Game.AR.y + c.y))
			position = Vector3(spots[0].x, Game.H(spots[0].x, spots[0].z), spots[0].z)
			reset_physics_interpolation()
			play("k_Spellcast_Raise", .2, .8 / T)
			for i in 3:
				var p: Vector3 = spots[i]
				var yw := atan2(who.position.x - p.x, who.position.z - p.z)
				if i:
					var D_: Actor = doubles[i - 1]
					D_.position = Vector3(p.x, Game.H(p.x, p.z), p.z)
					D_.rotation.y = yw
					D_.play("k_Spellcast_Raise", .2, .8 / T)
					w(2, p.x, p.z, 14, yw, T, .10, func(): Game.fx.burst(p + Vector3.UP * 1.5, 14, FALSE_, 3, 1., .12, .6, 0), FALSE_)
				else:
					yaw = yw
					Game.fx.burst(p + Vector3.UP * 2.6, 40, "#ffc4d6", 1.6, .4, .14, 2.2, 1.2) # the petals know her
					w(2, p.x, p.z, 14, yw, T, .10, func(): play("k_Spellcast_Shoot", .06, 1.5); band(0, p.x, p.z, yw); exposed = maxf(exposed, 2. if not sealed() else 0.), "#ff4a26")
		"blink":
			T = 1.25 * W
			t = T
			Game.fx.play("whisper")
			Game.fx.burst(position + Vector3.UP * 1.6, 30, "#f4d4de", 3, 1.5, .14, .9, -1)
			var c := Vector2(who.position.x + sin(who.yaw + PI) * 2.4, who.position.z + cos(who.yaw + PI) * 2.4) - Game.AR
			c = c.limit_length(12.)
			spot = Vector3(Game.AR.x + c.x, 0, Game.AR.y + c.y)
			var p := spot
			w(0, p.x, p.z, 4., 0, T, 1, func(): play("k_Spellcast_Shoot", .05, 1.6); Game.fx.play("slam"); Game.I.shake(.4); Game.fx.burst(Vector3(p.x, Game.H(p.x, p.z) + .6, p.z), 40, "#f4d4de", 7, 1.3, .16, .8, 3); exposed = maxf(exposed, 1.6 if not sealed() and chain <= 0 else 0.); Game.I.blow(0, p.x, p.z, 4., 0, 1, HIT * hard * .9, p, true))
		"summon":
			T = 1.3
			t = T
			Game.fx.play("whisper")
func band(i: int, x: float, z: float, q: float):
	if i == 0:
		Game.fx.play("heavy")
	for j in range(1, 10):
		Game.fx.burst(Vector3(x + sin(q) * j * 1.7, Game.H(x + sin(q) * j * 1.7, z + cos(q) * j * 1.7) + .5, z + cos(q) * j * 1.7), 5, "#f4e4ea", 2.4, 1.4, .15, .6, 1)
	Game.I.blow(2, x, z, 17, q, .06, HIT * hard * .74, Vector3(x, 0, z), true)
func hear(d: Array):
	if not over and s != "intro" and d[0] in ["sweep", "wail", "petals", "veil", "rings", "mirage", "blink"] and d[0] != s:
		play("k_Spellcast_Raise", .2, .9)
	super(d)
func leave():
	undouble()
	if is_instance_valid(Valley.I):
		Valley.I.petals.speed_scale = 1.
	super()
