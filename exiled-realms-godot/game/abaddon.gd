class_name Abaddon extends Boss
## Abaddon, the Blind Beast. He cannot see: he goes for whatever he heard last. Let him run into a pillar;
## then let the echo crystals call him, and he breaks his own ice; then he runs twice, and has to breathe.
const HUE := "#ff5a4a"
const ICE := "#8ad8ff"
const HIT := 282.
const SIZE := 1.88
const PILLARS := 6
## An echo crystal. Strike it, and it plays back everything it ever heard, and he comes.
class Crystal extends Boss.Seal:
	var up := 0.
	var sing := 0.
	var light: OmniLight3D
	func _ready():
		add_to_group("seal")
		h = 2.
		r = .7
		gem = MeshInstance3D.new()
		for j in 5:
			var m := CylinderMesh.new()
			m.top_radius = .03
			m.bottom_radius = [.34, .20, .18, .16, .15][j]
			m.height = [2.3, 1.4, 1.2, 1.0, .9][j]
			m.radial_segments = 6
			m.rings = 1
			var w := j * 1.57
			var q := Game.I.shape(m, Boss.glow("#7ad0f0", 1.5), Vector3(sin(w) * .34 * float(j > 0), m.height * .46, cos(w) * .34 * float(j > 0)))
			q.rotation = Vector3(cos(w) * .30, 0, -sin(w) * .30) * float(j > 0)
			gem.add_child(q)
		add_child(gem)
		light = OmniLight3D.new()
		light.light_color = Color(ICE)
		light.light_energy = 2.2
		light.omni_range = 5.5
		light.position.y = 1.6
		add_child(light)
	func _process(dt):
		up = minf(1., up + dt * .9)
		gem.scale = Vector3(1, smoothstep(0., 1., up), 1)
		if sing > 0.:
			sing -= dt
			gem.rotation.z = .05 * sin(sing * 90.)
			light.light_energy = 5. + 3. * sin(sing * 40.)
			if randf() < dt * 14.:
				Game.fx.burst(position + Vector3.UP * randf_range(.6, 2.), 4, ICE, 4, .2, .14, .7, 1)
	func on_hit(_s):
		if sing <= 0.:
			sing = 5.
			Game.fx.play("gem", 1.5)
			b.rang(self)
		hp = maxf(hp, 1.)
	func gone(loud := true):
		if is_queued_for_deletion():
			return
		remove_from_group("seal")
		b.seals.erase(self)
		if loud:
			Game.fx.burst(position + Vector3.UP * 1.2, 50, "#c8f0ff", 8, 2., .18, 1.1, 7)
			Game.fx.play("gem", .8)
		queue_free()
	func die(): # only he can break it
		hp = 1.
		on_hit(0)
var pil := [] # the pillars: {"n": Node3D, "x", "z", "up": 0..1, "t": until it grows again}
var loud := {} # how loud every hero is
var was_ := {} # where every hero was a moment ago
var ear := Vector3.ZERO # the last thing he heard
var ear_t := 0. # how long ago
var rush := {} # {"x", "z", "x1", "z1", "t", "len", "hit"}
var call_: Crystal # the crystal he is going for
var grow_t := 0.
var puff_t := 5. # until he runs twice
var runs := 0
var gait := {"ph": 0., "g": 0.}
var jaw := 0.
var rear := 0. # 0 on four feet, 1 standing up
var low := 0.
var mark: MeshInstance3D # what he hears
var snow_: CPUParticles3D
func _ready():
	add_to_group("boss")
	a = Actor.new("abaddon", Color(.76, .80, .88))
	a.scale = Vector3.ONE * SIZE
	add_child(a)
	h = 3.8
	r = 2.1
	def = 86.
	lv = int(Trials.again.get("lv", Game.met(57, 6)))
	hard = (1. + .03 * (lv - 57)) * Trials.HARD.abaddon * Gear.par_hit(lv)
	top = float(2500 + 230 * lv) * 1.60 * Trials.HARD.abaddon * Trials.learned() * Gear.par_hp(lv) * (1. + .15 * int(Game.S.get("exile", 0))) * Game.I.party.tough()
	hp = top
	core = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = .26
	sm.height = .52
	core.mesh = sm
	core.material_override = glow(HUE, 4)
	core.visible = false
	add_child(core)
	var l := OmniLight3D.new()
	l.light_color = Color("#cfe4ff")
	l.light_energy = 3.4
	l.omni_range = 10.
	l.light_specular = .3
	l.shadow_enabled = false
	l.position = Vector3(0, 4.6, 3.4)
	add_child(l)
	mark = Frost.ring(HUE)
	mark.top_level = true
	mark.visible = false
	add_child(mark)
	for i in PILLARS:
		var q := (i + .5) * TAU / PILLARS
		pillar(i, Game.AR.x + sin(q) * 11.4, Game.AR.y + cos(q) * 11.4)
	position = Vector3(Game.AR.x, Game.H(Game.AR.x, Game.AR.y - 10), Game.AR.y - 10)
	ear = position + Vector3(0, 0, 8)
	Game.fx.play("whisper", .5)
func pillar(i: int, x: float, z: float):
	var n := Node3D.new()
	var g := RandomNumberGenerator.new()
	g.seed = i * 31 + 5
	for j in 4:
		var m := CylinderMesh.new()
		m.bottom_radius = [.95, .5, .42, .36][j]
		m.top_radius = m.bottom_radius * [.62, .2, .15, .1][j]
		m.height = [6.4, 3., 2.3, 1.7][j]
		m.radial_segments = 7
		m.rings = 1
		var w := j * 2.1 + i
		var q := Game.I.shape(m, load("res://mat/glac.tres"), Vector3(sin(w) * .8 * float(j > 0), m.height * .5 - .3, cos(w) * .8 * float(j > 0)))
		q.rotation = Vector3(g.randf_range(-.08, .08), g.randf() * 6., g.randf_range(-.08, .08))
		n.add_child(q)
	n.position = Vector3(x, Game.H(x, z), z)
	Game.I.add_child(n)
	pil.append({"n": n, "x": x, "z": z, "up": 1., "t": 0.})
func crash(i: int):
	var p: Dictionary = pil[i]
	if p.t > 0.:
		return
	p.t = 20.
	var c := Vector3(p.x, Game.H(p.x, p.z), p.z)
	Game.fx.play("slam", .8)
	Game.fx.play("gem", .6)
	Game.I.shake(.9)
	for k in 4:
		Game.fx.burst(c + Vector3.UP * (.8 + k * 1.4), 40, ["#d8f2ff", "#8ac8e8"][k % 2], 9, 2.4, .26, 1.2, 7)
func step_pillars(dt: float):
	var P := Game.P
	if not over and s != "intro" and P.dead <= 0: # nobody is thrown behind the ice at the rim
		var e := Vector2(P.position.x - Game.AR.x, P.position.z - Game.AR.y)
		if e.length() > 18.5 and e.length() < 26.:
			e = e.limit_length(18.5)
			P.position.x = Game.AR.x + e.x
			P.position.z = Game.AR.y + e.y
	for p in pil:
		if p.t > 0.:
			p.t -= dt
		p.up = move_toward(p.up, 1. if p.t <= 0. else 0., dt * (.6 if p.t <= 0. else 7.))
		p.n.visible = p.up > .02
		p.n.scale = Vector3(1, maxf(.02, smoothstep(0., 1., p.up)), 1)
		if p.up > .5 and P.dead <= 0: # nobody walks through it
			var v := Vector2(P.position.x - p.x, P.position.z - p.z)
			if v.length() < 1.45 and v.length() > .01:
				var q := v.normalized() * 1.45
				P.position.x = p.x + q.x
				P.position.z = p.z + q.y
## --- what he hears
## How much noise one hero makes, from 0 to 1. Standing still and creeping are nearly silent. A blow is not.
func listen(dt: float):
	var best: Node3D = null
	var bl := .22
	for k in Game.I.heroes():
		if k.dead > 0:
			continue
		var id: int = k.get_instance_id()
		var n := 0.
		if k == Game.P:
			n = Frost.noise(Game.P)
		else:
			var o: Vector3 = was_.get(id, k.position)
			n = clampf(Vector2(k.position.x - o.x, k.position.z - o.z).length() / maxf(dt, .001) / 6.2, 0., 1.)
		was_[id] = k.position
		var l: float = loud.get(id, 0.)
		l = lerpf(l, n, 1. - exp(-(9. if n > l else 2.2) * dt))
		loud[id] = l
		if l > bl:
			bl = l
			best = k
	ear_t += dt
	if best and call_ == null:
		ear = best.position
		ear_t = 0.
		who = best
	elif not is_instance_valid(who) or who.dead > 0:
		who = Game.I.closest(position, null)
func struck_by_noise(): # a blow on his own hide tells him where you are
	for k in Game.I.heroes():
		if k.dead <= 0 and Vector2(k.position.x - position.x, k.position.z - position.z).length() < 6.:
			loud[k.get_instance_id()] = 1.
func on_hit(_s):
	fl_t = .1
	struck_by_noise()
## --- the crystals
func crystal(i: int, x: float, z: float) -> Crystal:
	var o := Crystal.new()
	o.b = self
	o.i = i
	o.hp = 4.
	o.position = Vector3(x, Game.H(x, z), z)
	Game.I.add_child(o)
	seals.append(o)
	return o
func sprout():
	for i in 4:
		var q := i * TAU / 4. + .26
		crystal(i, Game.AR.x + sin(q) * 14.2, Game.AR.y + cos(q) * 14.2)
	Game.fx.play("gem", .6)
	Game.ui.say("Echo crystals grow out of the ice. Strike one, and get out of the way.", 4)
func rang(o: Crystal):
	if remote or over or phase != 2 or call_ != null or exposed > 0. or s == "shift":
		return
	call_ = o
	rush = {}
	ear = o.position
	ear_t = 0.
	later.clear()
	clear_warn()
	chain = 0
	Game.ui.say("He hears it. Out of the way!", 2.4)
	charge(1.15)
## --- he runs
func charge(W: float):
	s = "charge"
	last = "charge"
	T = 1.25 * W
	t = T
	yaw = atan2(ear.x - position.x, ear.z - position.z)
	Game.fx.play("roar", 1.15)
	var x0 := position.x
	var z0 := position.z
	var q := yaw
	var dir := Vector2(sin(q), cos(q))
	var len_ := 24.
	var e := Vector2(x0 - Game.AR.x, z0 - Game.AR.y) # as far as the wall
	var bq := e.dot(dir)
	len_ = minf(len_, -bq + sqrt(maxf(0., bq * bq - e.length_squared() + 16.6 * 16.6)))
	var hit := -1
	if call_ == null:
		for i in pil.size():
			var p: Dictionary = pil[i]
			if p.t > 0.:
				continue
			var v := Vector2(p.x - x0, p.z - z0)
			var al := v.dot(dir)
			if al > 2.6 and al < len_ and absf(v.x * dir.y - v.y * dir.x) < 2.:
				len_ = al - 1.6
				hit = i
	else:
		len_ = maxf(3., Vector2(call_.position.x - x0, call_.position.z - z0).length() - 1.2)
	len_ = maxf(3., len_)
	spot = Vector3(x0 + dir.x * len_, 0, z0 + dir.y * len_)
	w(2, x0, z0, len_ + 1.6, q, T, minf(.5, 1.75 / (len_ + 1.6)), func():
		Game.fx.play("heavy", .7)
		Game.I.shake(.6)
		rush = {"x": x0, "z": z0, "x1": spot.x, "z1": spot.z, "t": 0., "len": clampf(len_ / 30., .18, .7), "hit": hit}
		Game.I.blow(2, x0, z0, len_ + 1.6, q, minf(.5, 1.75 / (len_ + 1.6)), HIT * hard * 1.05, Vector3(x0, 0, z0), true), HUE)
func arrive(): # he has run as far as he could
	var hit: int = rush.hit
	rush = {}
	Game.fx.burst(position + Vector3.UP * .5, 60, "#e8f4ff", 8, 1.4, .24, 1.1, 3)
	if remote:
		return
	if call_ != null:
		var o := call_
		call_ = null
		if is_instance_valid(o):
			o.gone()
		grow_t = 9.
		open_up(5.6, "He has broken his own ice. Strike now!")
	elif hit >= 0:
		crash(hit)
		open_up(4.6, "He ran into the pillar. Strike now!")
	elif phase == 3 and runs > 0:
		runs -= 1
		if runs == 0:
			puff_t = 9.
			open_up(5.2, "He is out of breath, and his side is open. Strike now!")
		else:
			s = "move"
			cool = .25
	else:
		exposed = maxf(exposed, 1.2 if not sealed() else 0.)
		s = "move"
		rest()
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
func sealed() -> bool:
	return phase == 2 and exposed <= 0.
func die():
	if over:
		return
	over = true
	s = "dead"
	t = 0
	call_ = null
	rush = {}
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
	Game.I.voice(self, "Abaddon", "(a child’s voice) …Abba? You can stop now. We’re here. We were here the whole time.", false)
func summon(i: int):
	if remote:
		return
	var q := randf() * TAU
	var x := Game.AR.x + sin(q) * 13.
	var z := Game.AR.y + cos(q) * 13.
	Game.fx.burst(Vector3(x, Game.H(x, z) + 1., z), 30, "#d8f0ff", 4, 1., .2, 1., 3)
	var f := Game.I.spawn("hound" if i % 2 == 0 else "wail", x, z, Game.I.foe_level(53), true)
	f.top = roundf(f.top * .5)
	f.hp = f.top
func tick(dt: float):
	if s != "intro":
		Words.chatter(self, "abaddon", dt)
	listen(dt)
	step_pillars(dt)
	for q in later.duplicate():
		q[0] -= dt
		if q[0] <= 0:
			later.erase(q)
			if not over and s != "shift":
				q[1].call()
	var tm := Time.get_ticks_msec() * .001
	var v: Vector3 = ear - position
	var d := Vector2(v.x, v.z).length()
	var py := atan2(v.x, v.z)
	var W: float = Game.D.DIFF[Game.S.diff][1] * (1. if phase < 2 else .94) * (.86 if wrath else 1.) * (.84 if chain > 0 else 1.)
	var sp := 0.
	t -= dt
	exposed = maxf(0, exposed - dt)
	fl_t = maxf(0, fl_t - dt)
	a.flash(fl_t * 4)
	var jw := .25 + .08 * sin(tm * 1.6)
	var rr := 0.
	var lw := 0.
	var bite := 0.
	var sniff := .35 + .2 * sin(tm * .9)
	if s == "intro": # out of the dark; he stops, and tilts his head
		var q := 6.4 - t
		if q < 3.6:
			sp = 1.5
			position.z += dt * 1.5
			yaw = .0
		else:
			sniff = -.2
			jw = lerpf(.1, 1.2, ss(4.6, 5.2, q))
		if q > 4.4 and not said:
			said = true
			Game.ui.toast("Abaddon", "The Blind Beast", 3)
			Game.I.voice(self, "Abaddon", "(A distant breath. Then silence.)", false)
			get_tree().create_timer(.4).timeout.connect(func(): Game.fx.play("roar", .7); Game.I.shake(.7))
		if t <= 0:
			s = "move"
			phase = maxi(phase, 1)
			cool = 1.4
			Game.I.end_cine()
			Game.fx.sing("abaddon")
			Game.P.lock = self
			Game.ui.say("He hunts by sound. Creep or stand still, and he loses you.", 4.5)
	elif s == "dead": # he does not die: he lies down
		var q := -t
		lw = ss(.4, 2.4, q)
		jw = .6 * (1. - ss(0., 2., q))
		sniff = ss(1., 3., q)
		if q < 5.6 and randf() < .5:
			Game.fx.burst(position + Vector3(randf_range(-1.6, 1.6), randf() * 3., randf_range(-1.8, 1.8)), 5, "#1a2030" if q < 2.6 else "#ffe8c0", 1.2, 1.6, .22, 1.8, -1)
		if q > 6.2:
			Game.I.finish_boss()
			return
	else:
		var f := hp / top
		if not remote and f < .13 and not wrath and phase == 3:
			wrath = true
			Game.I.voice(self, "Abaddon", "(a child’s voice) Where did everybody go?", false)
			Words.next_ = 10.
		var ph := 1 if f > .70 else 2 if f > .35 else 3
		if not remote and ph > phase and s in ["move", "down"] and rush.is_empty():
			shift(ph)
		if not remote and phase == 2 and seals.is_empty() and s != "shift":
			grow_t -= dt
			if grow_t <= 0.:
				sprout()
		if not remote and phase == 3 and s == "move":
			puff_t -= dt
		match s:
			"move":
				rush = {}
				var lost := ear_t > 1.2
				yaw += angle_difference(yaw, py) * minf(1, dt * (2.2 if not lost else 1.1))
				sp = (3.2 if phase < 3 else 4.) if d > 5.4 else -1.2 if d < 2.8 and exposed <= 0. else 0.
				if lost and d < 4.5: # he has reached the place, and there is nobody there
					sp = 0.
					sniff = .8
					yaw += sin(tm * 1.3) * dt * .8
				cool -= dt * (.55 if lost else 1.)
				if not remote and cool <= 0 and (Game.I.state == "play" or Game.I.party.on):
					if phase == 3 and puff_t <= 0.:
						runs = 2 if runs <= 0 else runs
						chain = 0
						charge(W * (.95 if runs == 2 else .72))
					else:
						choose(d, py, W)
			"charge":
				if rush.is_empty():
					var u := 1. - clampf(t / maxf(.01, T), 0., 1.)
					lw = u * .9
					jw = u
					sniff = -.1
					if randf() < dt * 20.:
						Game.fx.burst(position + Vector3(0, .3, 0), 5, "#e8f4ff", 3, 1., .2, .8, 3)
					if t < -.6 and not remote:
						s = "move"
						rest()
				else:
					rush.t += dt
					var k := clampf(rush.t / rush.len, 0., 1.)
					sp = 9.
					jw = 1.
					if not remote:
						position.x = lerpf(rush.x, rush.x1, k)
						position.z = lerpf(rush.z, rush.z1, k)
					Game.fx.burst(position + Vector3(0, .4, 0), 6, "#e8f4ff", 5, 1., .26, .9, 3)
					if k >= 1.:
						arrive()
			"swipe", "stomp", "howl", "leap":
				var u := 1. - clampf(t / maxf(.01, T), 0., 1.)
				var after := clampf(-t * 3., 0., 1.)
				if s == "stomp":
					rr = u if t > 0. else maxf(0., 1. - after * 1.6)
					jw = u
				elif s == "swipe":
					lw = .5 * u * (1. - after)
					bite = (1. - after) if t <= 0. else 0.
					rr = .25 * u * (1. - after)
					jw = u
				elif s == "leap":
					lw = u * float(t > T * .25)
					jw = .8
					if t < T * .28 and t > 0. and not remote:
						var k := 1. - t / (T * .28)
						position.x = lerpf(position.x, spot.x, clampf(k * k, 0., 1.) * .5)
						position.z = lerpf(position.z, spot.z, clampf(k * k, 0., 1.) * .5)
						rr = .6
				else:
					sniff = -.9 * u
					jw = 1.3 * u
				if t < -.9:
					s = "move"
					rest()
			"shift":
				sniff = -.9
				jw = 1.3
				if t <= 0:
					s = "move"
					cool = .9
			"down":
				lw = 1.
				jw = .7 + .3 * sin(tm * 7.)
				sniff = .5
				if t <= 0:
					s = "move"
					cool = .9
			"summon":
				sniff = -.9
				jw = 1.2
				if t <= 0:
					summon(0)
					summon(1)
					s = "move"
					cool = 1.3
	if rush.is_empty() and s != "intro":
		position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
	var e := Vector2(position.x - Game.AR.x, position.z - Game.AR.y)
	if e.length() > 12.5 and rush.is_empty():
		position.x -= e.x * dt * 1.4
		position.z -= e.y * dt * 1.4
	position.y = Game.H(position.x, position.z)
	jaw = lerpf(jaw, jw, 1. - exp(-9. * dt))
	rear = lerpf(rear, rr, 1. - exp(-(8. if rr > rear else 16.) * dt))
	low = lerpf(low, lw, 1. - exp(-7. * dt))
	stand_(a, gait, absf(sp), dt, sniff, low, bite, jaw, rear)
	a.rotation.y = yaw
	mark.visible = not over and s != "intro" and ear_t < 6. and exposed <= 0.
	mark.global_position = Vector3(ear.x, Game.H(ear.x, ear.z) + .06, ear.z)
	mark.scale = Vector3.ONE * (1.5 + .2 * sin(tm * 6.))
	core.visible = not over and exposed > 0
	if core.visible:
		core.global_position = a.at("hips", Vector3(.30, .10, .30))
		core.scale = Vector3.ONE * (1 + .15 * sin(tm * 9))
## The whole beast. sniff: head up (-1) or down (1). low: crouched. jaw: 0 shut, 1 wide open. rear: 1 on his hind legs.
static func stand_(A: Actor, st: Dictionary, sp: float, dt: float, sniff: float, low_: float, bite: float, jaw_: float, rear_: float):
	Beast.legs(A, st, sp, dt, 0., low_ * .75, bite)
	var add := func(n: String, x: Vector3):
		if A.bones.has(n):
			A.sk.set_bone_pose_rotation(A.bones[n], A.sk.get_bone_pose_rotation(A.bones[n]) * Quaternion(Basis.from_euler(x, EULER_ORDER_YXZ)))
	A.sk.set_bone_pose_rotation(A.bones.jaw, Quaternion(Vector3.RIGHT, lerpf(-.62, .10, clampf(jaw_, 0., 1.4))))
	add.call("neck", Vector3(.30 * sniff, 0, 0) * minf(1., dt * 13.))
	add.call("head", Vector3(.22 * sniff, 0, .10 * sin(Time.get_ticks_msec() * .0006)) * minf(1., dt * 13.))
	for S in ["L", "R"]:
		add.call("fu" + S, Vector3(-1.1 * rear_, 0, (.25 if S == "L" else -.25) * rear_) * minf(1., dt * 13.))
		add.call("fm" + S, Vector3(.5 * rear_, 0, 0) * minf(1., dt * 13.))
	A.rotation.x = -.62 * rear_
	A.position.y += -.62 * low_ + .55 * rear_
func status() -> String:
	return "He can be hurt now" if exposed > 0 else "Strike an echo crystal and let him run into it (%d left)" % seals.size() if phase == 2 and seals.size() else "Stay away from him until the crystals grow" if phase == 2 else "Let him run into a pillar" if phase == 1 else "Let him run twice"
func shift(ph: int):
	for o in seals.duplicate():
		o.gone(false)
	later.clear()
	clear_warn()
	rush = {}
	call_ = null
	runs = 0
	phase = ph
	s = "shift"
	t = 2.6
	exposed = 0
	Game.fx.play("roar", .6)
	Game.I.shake(.7)
	if not remote:
		for f in Game.I.foes():
			f.die()
	if ph == 2:
		Game.P.lock = null
		grow_t = 1.2
		Game.ui.say("Ice closes over his hide. Nothing gets through it but his own weight.", 5)
	else:
		puff_t = 4.
		Game.I.dark_to = .45
		Game.ui.say("The cave goes silent. He is going to run, twice, and then he has to breathe.", 5)
func choose(d: float, py: float, W: float):
	var o := {"charge": 1.35 if d > 5. else .7, "swipe": 0. if d > 8. else 1.25, "stomp": 0. if d > 8. else 1., "leap": 1. if d > 5. else .3, "howl": .35 if phase == 1 else .95}
	if phase == 3:
		o.charge = 0. # he keeps his breath for the two long ones
	if Game.I.foes().is_empty() and phase > 1:
		o.summon = .24
	if ear_t > 1.2: # he is guessing
		o = {"swipe": 1., "howl": .8, "stomp": .8} if d < 8. else {"leap": 1., "howl": 1.}
	var all := 0.
	for k in o:
		var ago := recent.rfind(k)
		if ago >= 0 and o.size() > 1:
			o[k] *= .12 if ago == recent.size() - 1 else .5
		all += o[k]
	var r_ := randf() * all
	var n := "howl"
	for k in o:
		r_ -= o[k]
		if r_ <= 0:
			n = k
			break
	recent.append(n)
	if recent.size() > 2:
		recent.pop_front()
	if n == "charge":
		charge(W)
		return
	if n in ["swipe", "stomp"] and randf() < .4:
		W *= randf_range(1.12, 1.4) # held back, to catch an early roll
	last = n
	s = n
	yaw = py
	var x0 := position.x
	var z0 := position.z
	var open := func(sec: float): exposed = maxf(exposed, sec if not sealed() and chain <= 0 else 0.)
	match n:
		"swipe": # a hand like a door; later in the fight the other hand follows
			T = 1.15 * W
			t = T
			w(1, x0, z0, 7.4, py, T, 1.15, func(): Game.fx.play("heavy", .8); Game.I.shake(.5); open.call(1.8); Game.I.blow(1, x0, z0, 7.4, py, 1.15, HIT * hard * .95, position, true), HUE)
			if phase > 1 and randf() < .6:
				t = T + .5 * W
				later.append([T * .62, func():
					var q := atan2(ear.x - position.x, ear.z - position.z)
					w(1, x0, z0, 7.4, q, .88 * W, 1.15, func(): Game.fx.play("heavy", .9); Game.I.shake(.4); Game.I.blow(1, x0, z0, 7.4, q, 1.15, HIT * hard * .8, position, true), HUE)])
		"stomp": # up on his hind legs, and down with everything
			T = 1.5 * W
			t = T
			w(0, x0, z0, 6.4, 0, T, 1, func():
				Game.fx.play("slam", .8)
				Game.I.shake(.9)
				Game.fx.burst(Vector3(x0, Game.H(x0, z0) + .3, z0), 80, "#e8f4ff", 12, 1.6, .24, 1., 7)
				open.call(2.2)
				Game.I.blow(0, x0, z0, 6.4, 0, 1, HIT * hard * 1.05, Vector3(x0, 0, z0), true), HUE)
			if phase > 1: # and the ice cracks away from him in four lines
				var q0 := randf() * TAU
				later.append([T * .55, func():
					for i in 4:
						var q := q0 + i * TAU / 4.
						w(2, x0, z0, 17., q, .95 * W, .07, func(): Game.I.blow(2, x0, z0, 17., q, .07, HIT * hard * .6, Vector3(x0, 0, z0), true), ICE)])
		"leap":
			T = 1.35 * W
			t = T
			spot = ear
			var g := ear
			w(0, g.x, g.z, 4.6, 0, T, 1, func(): Game.fx.play("slam"); Game.I.shake(.7); Game.fx.burst(Vector3(g.x, Game.H(g.x, g.z) + .3, g.z), 60, "#e8f4ff", 10, 1.6, .22, 1., 7); open.call(1.9); Game.I.blow(0, g.x, g.z, 4.6, 0, 1, HIT * hard, g, true), HUE)
		"howl": # he calls, and the roof answers
			var N := 5 + phase
			var lead := 1.2 * W
			T = lead + N * .26
			t = T
			Game.fx.play("roar", .8)
			for i in N:
				later.append([i * .26, func():
					var c: Vector3 = Game.I.heroes().pick_random().position if i % 2 == 0 else ear + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
					w(0, c.x, c.z, 2.3, 0, lead, 1, func(): fall(c); Game.I.blow(0, c.x, c.z, 2.3, 0, 1, HIT * hard * .6, c, true), ICE)])
		"summon":
			T = 1.3
			t = T
			Game.fx.play("roar", 1.4)
## An icicle comes down.
func fall(c: Vector3):
	Game.fx.play("gem", .7)
	Game.fx.burst(Vector3(c.x, Game.H(c.x, c.z) + .5, c.z), 34, "#c8ecff", 6, 1.8, .22, .9, 7)
func leave():
	for o in seals:
		o.queue_free()
	seals.clear()
	for p in pil:
		p.n.queue_free()
	pil.clear()
	super()
func _exit_tree():
	for p in pil:
		if is_instance_valid(p.n):
			p.n.queue_free()
func tell() -> Array:
	var l := super()
	l.append_array([seals.map(func(o): return [o.i, o.position.x, o.position.z, o.sing]), [ear.x, ear.z, ear_t], pil.map(func(p): return p.t > 0.), [] if rush.is_empty() else [rush.t, rush.len, rush.hit], call_.i if call_ != null and is_instance_valid(call_) else -1])
	return l
func hear(d: Array):
	if d.size() >= 19 and not over and s != "intro":
		for o in seals.duplicate():
			if not d[14].any(func(q): return int(q[0]) == o.i):
				o.gone()
		for q in d[14]:
			var have: Array = seals.filter(func(o): return o.i == int(q[0]))
			if have.is_empty():
				have = [crystal(int(q[0]), float(q[1]), float(q[2]))]
			have[0].sing = maxf(have[0].sing, float(q[3]))
		if int(d[9]) == phase and d[12].size(): # his own way of counting: the crystals above are the truth
			for q in d[12]:
				for o in seals:
					if o.i == int(q[0]):
						o.hp = q[1]
		ear = Vector3(d[15][0], 0, d[15][1])
		ear_t = d[15][2]
		for i in mini(pil.size(), d[16].size()):
			if d[16][i] and pil[i].t <= 0.:
				crash(i)
			elif not d[16][i]:
				pil[i].t = 0.
		if d[17].is_empty():
			rush = {}
		elif rush.is_empty():
			rush = {"x": position.x, "z": position.z, "x1": position.x, "z1": position.z, "t": d[17][0], "len": d[17][1] + .3, "hit": -1}
	super(d)
