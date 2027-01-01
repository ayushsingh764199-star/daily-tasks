class_name Nyx extends Boss
## Nyx, the Ceiling Dweller. She guided people through the dark, and she has never let go of the rope.
## First she hangs from the roof and drops on you. Then she climbs out of reach, and four web anchors hold her there. Then all eight hands come down to the floor.
class Anchor extends Boss.Seal:
	func _ready():
		add_to_group("seal")
		h = 3.
		r = .8
		for j in 4:
			var c := CylinderMesh.new()
			c.top_radius = 0.
			c.bottom_radius = [.42, .26, .24, .20][j]
			c.height = [2.6, 1.5, 1.3, 1.1][j]
			c.radial_segments = 6
			var m := Game.I.shape(c, load("res://mat/crys_v.tres"), Vector3(sin(j * 2.1) * .3 * signf(j), c.height * .46, cos(j * 2.1) * .3 * signf(j)))
			m.rotation = Vector3(cos(j * 2.1), 0, -sin(j * 2.1)) * .35 * signf(j)
			add_child(m)
		gem = MeshInstance3D.new()
		var s := CylinderMesh.new()
		s.top_radius = .03
		s.bottom_radius = .05
		s.height = 14.
		s.radial_segments = 5
		gem.mesh = s
		gem.material_override = Boss.glow("#e8dcff", 2.4)
		gem.position.y = 8.6
		add_child(gem)
	func on_hit(_s):
		Game.fx.play("gem", 1.3)
		gem.material_override = Boss.glow("#ff9ad0", 2. + 4 - hp)
	func die():
		Game.fx.burst(position + Vector3.UP * 1.6, 50, "#c8a0ff", 7, 1.6, .18, 1.)
		Game.fx.play("slam", 1.4)
		remove_from_group("seal")
		b.seals.erase(self)
		if b.seals.is_empty():
			b.fall_()
			Game.ui.say("The last thread snaps, and she falls. Strike now!", 3)
		else:
			Game.ui.say("%d anchors left." % b.seals.size() if b.seals.size() > 1 else "One more anchor.", 2)
		queue_free()
const HUE := "#b98aff"
const HIT := 232.
const ROOF := 13.
var st := {"ph": 0., "loud": true}
var up := 1. # 1 on the roof, 0 on the floor
var up_to := 1.
var high := 9.
var sp := 0.
var aim_ := Vector3.ZERO
var fly := {} # a leap on its way
var time_up := 0.
var beat := 3.
var reach := {}
var grab := 0.
var lean := 0.
var swing := 0.
var called := 0
func _ready():
	add_to_group("boss")
	a = Actor.new("nyx")
	a.scale = Vector3.ONE * 1.28
	add_child(a)
	h = 3.
	r = 1.7
	def = 64.
	lv = int(Trials.again.get("lv", Game.met(37, 3)))
	hard = (1. + .03 * (lv - 37)) * Trials.HARD.nyx * Gear.par_hit(lv)
	top = float(2500 + 230 * lv) * 1.46 * Trials.HARD.nyx * Trials.learned() * Gear.par_hp(lv) * (1. + .15 * int(Game.S.get("exile", 0))) * Game.I.party.tough()
	hp = top
	core = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = .34
	sm.height = .68
	core.mesh = sm
	core.material_override = glow("#ff7aa0", 4)
	core.visible = false
	add_child(core)
	var l := OmniLight3D.new() # a pale light on the face, so that it is the first thing you see
	l.light_color = Color("#e6deff")
	l.light_energy = 2.6
	l.omni_range = 5.5
	l.light_specular = .4
	l.shadow_enabled = false
	l.position = Vector3(0, .35, 1.5)
	a.hold("head", l)
	position = Vector3(Game.AR.x, Game.H(Game.AR.x, Game.AR.y - 7), Game.AR.y - 7)
	Game.fx.play("whisper", .7)
	get_tree().create_timer(2.2).timeout.connect(func(): Game.fx.play("whisper", .6))
func ground_y() -> float:
	return Game.H(position.x, position.z)
func on_hit(_s):
	fl_t = .1
## Out of reach of a sword while she hangs from the roof.
func sealed() -> bool:
	return not seals.is_empty() or up > .5
func fall_():
	up_to = 0.
	up = minf(up, .45)
	stagger(6.)
	Game.fx.play("slam")
	Game.I.shake(.8)
	Game.I.blow(0, position.x, position.z, 3.4, 0, 1, HIT * hard * .6, position, true) if not remote else null
func stagger(sec: float):
	exposed = sec
	s = "down"
	t = sec
	later.clear()
	clear_warn()
	fly = {}
	Game.fx.play("roar", 1.5)
func die():
	if over:
		return
	over = true
	s = "dead"
	t = 0
	up_to = 0.
	fly = {}
	Game.P.lock = null
	Game.P.inv = 9
	for f in Game.I.foes():
		f.die()
	clear_warn()
	later.clear()
	Game.fx.sing("")
	Game.fx.play("die")
	Game.I.stop = .5
	Game.I.shake(.6)
	Game.I.voice(self, "Nyx", "All eight? …You have got them? Then my hands are tired. My hands are so tired.", false)
func summon(i: int):
	if remote:
		return
	var q := randf() * TAU
	var x := Game.AR.x + sin(q) * 11.
	var z := Game.AR.y + cos(q) * 11.
	Game.fx.burst(Vector3(x, Game.H(x, z) + 5., z), 14, "#d8ccff", 1.2, -2., .1, 1., 2)
	var f := Game.I.spawn("threadling" if i % 3 < 2 else "cwolf", x, z, Game.I.foe_level(34), true)
	f.top = roundf(f.top * .5)
	f.hp = f.top
func ring_(x: float, z: float, r0: float, n: int, hue := HUE):
	for k in n:
		var q := k * TAU / n
		Game.fx.burst(Vector3(x + sin(q) * r0, Game.H(x + sin(q) * r0, z + cos(q) * r0) + .2, z + cos(q) * r0), 2, hue, 1.4, 1.8, .15, .6, 3)
## Web shots: they fall where you are, or where you are going.
func webs(n: int, lead: float, size := 2.3):
	for i in n:
		later.append([i * .34, func():
			var v: Vector3 = who.vel * randf_range(.0, .9) if who.get("vel") is Vector3 else Vector3.ZERO
			var g: Vector3 = who.position + v + (Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5)) if i % 2 else Vector3.ZERO)
			Game.fx.play("whisper", 1.4)
			w(0, g.x, g.z, size, 0, lead, 1, func(): Game.fx.play("hit", .7); Game.fx.burst(Vector3(g.x, Game.H(g.x, g.z) + .3, g.z), 26, "#e6dcff", 5, 1.6, .13, .8, 4); Game.I.blow(0, g.x, g.z, size, 0, 1, HIT * hard * .56, g), HUE)])
## A drop from the roof, or a pounce along the floor. The circle follows you, then it stops. If she misses, she lies open.
func pounce(lead: float, size: float, part: float, last_: bool):
	var v: Vector3 = who.vel * randf_range(.15, .55) if who.get("vel") is Vector3 else Vector3.ZERO
	var g: Vector3 = who.position + v
	var c := Vector2(g.x - Game.AR.x, g.z - Game.AR.y).limit_length(15.)
	g = Vector3(Game.AR.x + c.x, 0, Game.AR.y + c.y)
	fly = {"a": position, "b": g, "t": -lead, "from": up, "last": last_, "size": size, "part": part}
	w(0, g.x, g.z, size, 0, lead, 1, Callable(), "#ff4a6a")
	Game.fx.play("whisper", .8)
func land_():
	var g: Vector3 = fly.b
	var hit := false
	Game.fx.play("slam")
	Game.I.shake(.7)
	ring_(g.x, g.z, fly.size * .8, 16)
	Game.fx.burst(Vector3(g.x, Game.H(g.x, g.z) + .3, g.z), 50, "#cdbcff", 8, 1.6, .18, .9, 5)
	if not remote:
		for q in Game.I.heroes():
			if is_instance_valid(q) and q.dead <= 0 and Vector2(q.position.x - g.x, q.position.z - g.z).length() < fly.size and (q.get("dodge") == null or q.dodge <= 0.):
				hit = true
		Game.I.blow(0, g.x, g.z, fly.size, 0, 1, HIT * hard * fly.part, g, true)
	up = 0.
	up_to = 0.
	time_up = randf_range(6., 9.)
	if fly.last:
		if not hit:
			exposed = maxf(exposed, 2.8 if phase < 3 else 2.2)
			s = "rise"
			t = exposed
			if called < 3:
				called += 1
				Game.ui.say("She missed. Her underside is open. Strike!", 2)
		else:
			s = "rise"
			t = .7
	fly = {}
## Many hands: lines that go out from her, with room to stand between them.
func hands(n: int, lead: float, wide: float, turn: float, part: float):
	var x := position.x
	var z := position.z
	for i in n:
		var q := turn + i * TAU / n
		w(2, x, z, 17., q, lead, wide, func():
			if i == 0:
				Game.fx.play("slam")
				Game.I.shake(.4)
			for j in range(2, 12):
				Game.fx.burst(Vector3(x + sin(q) * j * 1.45, Game.H(x + sin(q) * j * 1.45, z + cos(q) * j * 1.45) + .2, z + cos(q) * j * 1.45), 3, "#d8ccff", 2.2, 2.2, .13, .6, 3)
			Game.I.blow(2, x, z, 17., q, wide, HIT * hard * part, Vector3(x, 0, z), true), HUE)
func tick(dt: float):
	if s != "intro":
		Words.chatter(self, "nyx", dt)
	who_t -= dt
	if who_t <= 0 or not is_instance_valid(who):
		who_t = randf_range(2., 4.)
		who = Game.I.closest(position, who if is_instance_valid(who) else null)
	for q in later.duplicate():
		q[0] -= dt
		if q[0] <= 0:
			later.erase(q)
			if not over and s != "shift":
				q[1].call()
	var tm := Time.get_ticks_msec() * .001
	var v: Vector3 = who.position - position
	var d := Vector2(v.x, v.z).length()
	var py := atan2(v.x, v.z)
	var W: float = Game.D.DIFF[Game.S.diff][1] * (1. if phase < 2 else .94) * (.86 if wrath else 1.) * (.80 if chain > 0 else 1.)
	var go := 0.
	var way := py
	t -= dt
	exposed = maxf(0, exposed - dt)
	fl_t = maxf(0, fl_t - dt)
	a.flash(fl_t * 4)
	reach = {}
	var low := 0.
	if s == "intro": # she comes down behind the crystals, a hand at a time, and then the face
		var q := 6.4 - t
		high = lerpf(12.5, 5.2, ss(.6, 4.6, q))
		if randf() < .3:
			Game.fx.burst(Vector3(position.x + randf_range(-4, 4), ground_y() + 11., position.z + randf_range(-4, 4)), 3, "#9a90b0", .6, -1., .1, 1.6, 2)
		if q > 3.6 and not said:
			said = true
			Game.ui.toast("Nyx", "The Ceiling Dweller", 3)
			Game.I.voice(self, "Nyx", "You never look above.", false)
		if t <= 0:
			s = "move"
			phase = maxi(phase, 1)
			cool = 1.2
			Game.I.end_cine()
			Game.fx.sing("nyx")
			Game.P.lock = self
	elif s == "dead":
		var q := -t
		up = move_toward(up, 0., dt * 1.4)
		low = ss(.4, 2.2, q)
		a.mesh.transparency = ss(3.4, 6., q)
		if q < 5.4 and randf() < .5:
			Game.fx.burst(position + Vector3(randf_range(-2, 2), randf() * 3., randf_range(-2, 2)), 6, "#e0d4ff", 1.6, 1.6, .15, 2., -1)
		if q > 6.2:
			Game.I.finish_boss()
			return
	else:
		var f := hp / top
		if not remote and f < .13 and not wrath and phase == 3:
			wrath = true
			Game.I.voice(self, "Nyx", "Who let go? WHO LET GO? Hold on! Everybody hold ON!", false)
			Words.next_ = 10.
		var ph := 1 if f > .70 else 2 if f > .35 else 3
		if not remote and ph > phase and s in ["move", "rise"] and fly.is_empty():
			shift(ph)
		match s:
			"move":
				yaw += angle_difference(yaw, py) * minf(1, dt * (2.2 if up > .5 else 3.4))
				if up > .5: # she follows you along the roof
					go = 3.4 if d > 4. else 0.
					if phase == 1:
						high = lerpf(high, 7.6 + .5 * sin(tm * .8), minf(1., dt))
				else:
					go = (4.6 if phase == 3 else 2.8) if d > 5.2 else 0.
					time_up -= dt
				cool -= dt
				if not remote and cool <= 0 and (Game.I.state == "play" or Game.I.party.on):
					if up < .5 and phase < 3 and time_up <= 0. and seals.is_empty():
						s = "climb"
						t = 1.6
						up_to = 1.
						Game.fx.play("whisper", .9)
					else:
						choose(d, py, W)
			"climb":
				if t <= 0:
					s = "move"
					cool = .8
			"drop", "leap":
				if fly.is_empty() and t < 0:
					s = "move"
					rest()
			"rake", "web", "hold", "voice":
				if s == "rake" and t > T * .4:
					yaw += angle_difference(yaw, py) * minf(1, dt * 2.)
				if s == "rake":
					var u := 1. - clampf(t / T, 0., 1.)
					for S in ["L", "R"]:
						var x := 1. if S == "L" else -1.
						var b := Basis(Vector3.UP, yaw)
						reach["0" + S] = position + b * (Vector3(x * (1.2 + u), 4.4 + u, 1.6) if t > 0 else Vector3(-x * 1.4, .8, 4.4))
				low = .5 if s == "hold" else 0.
				if t < -.7:
					s = "move"
					rest()
			"rise": # after a landing
				low = 1. if exposed > 0 else .4
				if t <= 0:
					s = "move"
					rest()
			"shift":
				if t <= 0:
					s = "move"
					cool = 1.
			"down":
				low = 1.
				if t <= 0:
					s = "move"
					cool = .8
					time_up = 9.
			"summon":
				if t <= 0:
					summon(0)
					summon(randi() % 3)
					s = "move"
					cool = 1.2
	if not fly.is_empty(): # through the air
		fly.t += dt
		if fly.t < 0.:
			yaw += angle_difference(yaw, atan2(fly.b.x - position.x, fly.b.z - position.z)) * minf(1, dt * 5.)
			low = .7 if up < .5 else 0.
			go = 0.
		else:
			var L_ := .40
			var u := minf(1., fly.t / L_)
			position.x = lerpf(fly.a.x, fly.b.x, u)
			position.z = lerpf(fly.a.z, fly.b.z, u)
			up = lerpf(fly.from, 0., u * u)
			up_to = 0.
			if u >= 1.:
				land_()
	else:
		up = move_toward(up, up_to, dt * (.75 if up_to > up else 2.2))
	if s != "move":
		go = minf(go, 0.)
	sp = move_toward(sp, go, dt * 9.)
	position += Vector3(sin(way), 0, cos(way)) * sp * dt
	var e := Vector2(position.x - Game.AR.x, position.z - Game.AR.y)
	if e.length() > 14.5 and fly.is_empty():
		position.x -= e.x * dt * 1.6
		position.z -= e.y * dt * 1.6
	position.y = ground_y()
	# the body: how high it hangs, how it sways
	var hop := 0.
	if not fly.is_empty() and fly.t > 0. and fly.from < .5:
		hop = sin(minf(1., fly.t / .40) * PI) * 3.
	lean = lerpf(lean, low, 1. - exp(-7. * dt))
	var body := lerpf(-.35 - 1.35 * lean + .06 * sin(tm * 1.9), high - 2.35 * 1.28 + .15 * sin(tm * 1.1), smoothstep(0., 1., up)) + hop
	a.position.y = body
	a.rotation = Vector3(-.28 * lean * (1. if exposed > 0 and not over else -.2), yaw, .05 * sin(tm * .9) * up)
	st.loud = up < .5
	Spider.climb(a, st, dt, up if fly.is_empty() or fly.t < 0 else 0., position.y + ROOF, Game.H, reach)
	var B := func(n: String, x: Vector3): a.sk.set_bone_pose_rotation(a.bones[n], a.sk.get_bone_pose_rotation(a.bones[n]).slerp(Quaternion.from_euler(x), 1. - exp(-6. * dt)))
	var look_y := clampf(angle_difference(yaw, py), -.9, .9)
	B.call("neck", Vector3(.25 * up + .15 * sin(tm * .7), look_y * .5, .10 * sin(tm * .53)))
	B.call("head", Vector3(.30 * up - .25 * lean, look_y * .5, .55 * sin(tm * .37) * (1. if s != "down" else .2)))
	B.call("ab", Vector3(.12 * sin(tm * 1.3) + (.55 if exposed > 0 else 0.), .10 * sin(tm * .8), 0))
	B.call("ab2", Vector3(.15 * sin(tm * 1.7 + 1.), 0, 0))
	core.visible = not over and exposed > 0
	if core.visible:
		core.global_position = a.at("ab2", Vector3(0, -.30, -.1))
		core.scale = Vector3.ONE * (1 + .15 * sin(tm * 9))
func status() -> String:
	return "She can be hurt now" if exposed > 0 else "Cut the web anchors (%d left)" % seals.size() if seals.size() else "She is on the roof. Watch the circle on the floor" if up > .5 else "Make her miss, then strike" if phase == 3 else ""
func shift(ph: int):
	later.clear()
	clear_warn()
	phase = ph
	s = "shift"
	t = 2.6
	exposed = 0
	fly = {}
	Game.fx.play("roar", 1.4)
	Game.I.shake(.5)
	if not remote:
		for f in Game.I.foes():
			f.die()
	if ph == 2:
		up_to = 1.
		high = 10.4
		Game.P.lock = null
		Game.ui.say("She has climbed out of reach. Four threads hold her there. Cut them where they are tied, or shoot them.", 6)
		for i in 4:
			var q := i * TAU / 4. + .6
			var o := Anchor.new()
			o.b = self
			o.i = i
			var x := Game.AR.x + sin(q) * 10.2
			var z := Game.AR.y + cos(q) * 10.2
			o.position = Vector3(x, Game.H(x, z), z)
			Game.I.add_child(o)
			seals.append(o)
	else:
		for o in seals.duplicate():
			o.remove_from_group("seal")
			o.queue_free()
		seals.clear()
		up_to = 0.
		Game.I.dark_to = .6
		Game.ui.say("All eight hands are on the floor now. Make her miss.", 5)
func choose(d: float, py: float, W: float):
	var o := {}
	if up > .5 and seals.size(): # from the roof, while the anchors hold
		o = {"web": 1.2, "voice": .5, "hold": .5}
		if Game.I.foes().is_empty():
			o.summon = .5
	elif up > .5:
		o = {"drop": 1.5, "web": .7}
		if last == "web":
			o.web = .1
	else:
		o = {"rake": 1.5 if d < 7. else 0., "leap": 1.1 if d > 4. else .5, "web": .45, "hold": .55 if phase == 3 or d < 6. else .3}
		if phase == 3:
			o.leap += .6
			if Game.I.foes().is_empty():
				o.summon = .2
	if who.get("pot") != null and who.pot > 24. and seals.is_empty(): # she smells it
		o = {"drop" if up > .5 else "leap": 1.}
	var all := 0.
	for k in o:
		var ago := recent.rfind(k)
		if ago >= 0:
			o[k] *= .15 if ago == recent.size() - 1 else .55
		all += o[k]
	var r_ := randf() * all
	var n: String = o.keys()[0]
	for k in o:
		r_ -= o[k]
		if r_ <= 0:
			n = k
			break
	recent.append(n)
	if recent.size() > 2:
		recent.pop_front()
	last = n
	s = n
	yaw = py if up < .5 else yaw
	match n:
		"drop":
			T = 1.5 * W * randf_range(.85, 1.25)
			t = T + .5
			pounce(T, 3.5, 1.1, true)
		"leap": # one, two or three in a row
			var N := 1 if phase < 3 else randi_range(1, 3) if not wrath else randi_range(2, 3)
			T = 1.05 * W
			t = T * N + .5 * (N - 1) + .5
			pounce(T, 3.2, .95, N == 1)
			for i in range(1, N):
				later.append([i * (T + .5), func(): if s == "leap": pounce(T * .86, 3.2, .9, i == N - 1)])
		"rake":
			T = 1.1 * W * (randf_range(1.15, 1.4) if randf() < .35 else 1.)
			t = T
			var x0 := position.x
			var z0 := position.z
			var wide := randf() < .35
			Game.fx.play("growl", 1.3)
			w(1, x0, z0, 7., py, T, 3.1 if wide else 1.05, func(): Game.fx.play("heavy"); Game.I.shake(.3); exposed = maxf(exposed, 1.4 if chain <= 0 else 0.); Game.I.blow(1, x0, z0, 7., py, 3.1 if wide else 1.05, HIT * hard * .92, position, true))
		"web":
			var N := 3 + phase
			T = .5 + N * .34
			t = T
			webs(N, 1.1 * W)
		"hold": # eight hands, eight lines; then they turn
			T = 1.7 * W
			t = T + (.9 if phase > 1 else 0.)
			Game.I.voice(self, "Nyx", "Hold on to me. Whatever happens. Hold on to me.", false) if randf() < .3 and not Voice.talking() else null
			var q0 := randf() * TAU
			hands(8, T, .062, q0, .8)
			if phase > 1:
				later.append([T * .62, func(): hands(8, 1.05 * W, .062, q0 + PI / 8., .7)])
		"voice": # somebody you miss is calling, from behind you
			T = 1.2
			t = T
			Game.I.voice(null, "Nyx", "Kael. Kael. It is Seraphina. I am down here. Come and find me.", false)
			var b := who.position - Vector3(sin(who.yaw), 0, cos(who.yaw)) * 2.4 if who.get("yaw") != null else who.position
			w(0, b.x, b.z, 3.2, 0, 1.6 * W, 1, func(): Game.fx.play("crit", .7); ring_(b.x, b.z, 2.4, 12, "#ff8ab0"); Game.I.blow(0, b.x, b.z, 3.2, 0, 1, HIT * hard * .8, b), "#ff8ab0")
		"summon":
			T = 1.2
			t = T
			Game.fx.play("whisper", .7)
func tell() -> Array:
	var l := super()
	l.append_array([up, up_to, high, fly.duplicate()])
	return l
func hear(d: Array):
	var was := s
	super(d)
	if over or was == "intro" or d.size() < 18:
		return
	up_to = d[15]
	if absf(up - float(d[14])) > .5:
		up = d[14]
	high = d[16]
	var f: Dictionary = d[17]
	if fly.is_empty() and not f.is_empty() and f.t < .1:
		fly = f
