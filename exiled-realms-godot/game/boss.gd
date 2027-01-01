class_name Boss extends Node3D
## Morthael, the Grave God. Three phases: his own strength, four root seals, then darkness and the marked graves.
class Seal extends Node3D:
	var hp := 4.
	var r := .6
	var h := 2.
	var def := 1.
	var exposed := 0.
	var awake := true
	var gem: MeshInstance3D
	var i := 0
	var b
	func _ready():
		add_to_group("seal")
		gem = MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = .42
		s.height = 1.
		s.radial_segments = 4
		s.rings = 1
		gem.mesh = s
		gem.material_override = Boss.glow("#6affa8", 2.5)
		gem.position.y = 1.35
		add_child(gem)
		for j in 5:
			var m := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0
			cm.bottom_radius = .16
			cm.height = 1.9
			cm.radial_segments = 5
			m.mesh = cm
			m.material_override = load("res://mat/root.tres")
			m.position = Vector3(sin(j * 1.256) * .5, .6, cos(j * 1.256) * .5)
			m.rotation = Vector3(cos(j * 1.256) * -.4, 0, sin(j * 1.256) * .4)
			add_child(m)
	func on_hit(_s):
		Game.fx.play("block")
		gem.scale = Vector3.ONE * (.55 + .45 * hp / 4)
	func die():
		Game.fx.burst(position + Vector3.UP, 40, "#6affa8", 6, 1.5, .16)
		Game.fx.play("gem")
		remove_from_group("seal")
		b.seals.erase(self)
		if b.seals.is_empty():
			b.exposed = 5
			b.s = "down"
			b.t = 5
			Game.ui.say("His guard is broken. Strike now.", 3)
		queue_free()
static func glow(c: String, e := 3.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var k := Color(c)
	m.albedo_color = Color(k.r * e, k.g * e, k.b * e)
	return m
var a: Actor
var core: MeshInstance3D
var yaw := 0.
var hp := 1.
var top := 1.
var def := 46.
var r := 1.75
var h := 5.
var phase := 0
var s := "intro"
var t := 6.4
var exposed := 0.
var awake := true
var seals := []
var graves := []
var cool := 1.
var over := false
var last := ""
var sd := 1.
var T := 1.
var said := false
var fl_t := 0.
var y_ := -6.5
var warned := []
const DMG := 132.
var lv := 15
var hard := 1.
var chain := 0 # blows still to come without a rest
var wrath := false
var who: Node3D = Game.P
var who_t := 0.
var recent := []
var trick := 0. # he drops the blow when this much time is left
var later := [] # things that happen soon: [seconds, what]
var spot := Vector3.ZERO
var vel_ := {} # how fast each joint is moving, so no pose ever snaps
var dealt := {}
var remote := false # another phone is thinking for him
func _ready():
	add_to_group("boss")
	a = Actor.new("morthael")
	a.scale = Vector3.ONE * 1.45
	add_child(a)
	lv = int(Trials.again.get("lv", Game.risen(Game.D.BOSS.level))) # his strength is his own: every upgrade you earn counts
	hard = (1. + .03 * (lv - 15)) * Trials.HARD.morthael * Gear.par_hit(lv)
	top = float(2500 + 230 * lv) * 1.28 * Trials.HARD.morthael * Trials.learned() * Gear.par_hp(lv) * (1. + .15 * int(Game.S.get("exile", 0))) * Game.I.party.tough()
	hp = top
	core = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = .3
	sm.height = .6
	core.mesh = sm
	core.material_override = glow("#ffa040", 4)
	core.visible = false
	add_child(core)
	position = Vector3(Game.AR.x, Game.H(Game.AR.x, Game.AR.y - 5), Game.AR.y - 5)
	a.position.y = y_
	Game.fx.play("bell")
	get_tree().create_timer(2.6).timeout.connect(func(): Game.fx.play("roar"))
func sealed() -> bool:
	return not seals.is_empty()
func on_hit(_s):
	fl_t = .1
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
	Game.fx.play("roar")
	Game.I.stop = .5
	Game.I.shake(.8)
	Game.I.voice(self, "Morthael", "…I remember. Aurevon. He told me they would stay.", false)
func clear_warn():
	for d in warned:
		Game.fx.drop(d)
	warned.clear()
func w(ty, x, z, size, yw, time, wd, fn, c := "#ff4a26"):
	warned = warned.filter(func(q): return Game.fx.decals.has(q))
	warned.append(Game.fx.warn(ty, x, z, size, yw, time, wd, fn, c))
func summon(i: int):
	if remote:
		return
	var q := randf() * TAU
	var f := Game.I.spawn("wisp" if i % 2 or phase == 3 else "revenant", Game.AR.x + sin(q) * 11, Game.AR.y + cos(q) * 11, Game.I.foe_level(9), true)
	f.top = roundf(f.top * .6)
	f.hp = f.top
static func L(x, y, k):
	return lerpf(x, y, clampf(k, 0, 1))
func ss(x, y, v) -> float:
	return smoothstep(x, y, v)
func tick(dt: float):
	if s != "intro":
		Words.chatter(self, "morthael", dt)
	who_t -= dt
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
	var W: float = Game.D.DIFF[Game.S.diff][1] * (.90 if phase < 2 else .84) * (.85 if wrath else 1.) * (.78 if chain > 0 else 1.)
	var sway := sin(tm * .9)
	var G := {"hips": [0, 0, .02 * sway], "chest": [.06 + .03 * sin(tm * 1.1), .04 * sway, 0], "head": [.12, .10 * sin(tm * .6), .04 * sway], "uaL": [-.10, 0, .10 + .04 * sway], "uaR": [-.10, 0, -.10 + .04 * sway], "faL": [-.10, 0, 0], "faR": [-.10, 0, 0], "haL": [.1, 0, 0], "haR": [.1, 0, 0], "cp1": [.05 * sin(tm * 1.3), 0, .03 * sin(tm)], "cp2": [.10 * sin(tm * 1.5), 0, .05 * cos(tm)]}
	var k := 1 - exp(-6 * dt)
	var y := .12 + .10 * sin(tm * 1.2)
	var sp := 0.
	t -= dt
	exposed = maxf(0, exposed - dt)
	fl_t = maxf(0, fl_t - dt)
	a.flash(fl_t * 4)
	if s == "intro":
		var q := 6.4 - t
		y = L(-6.5, .1, ss(.6, 3.4, q))
		G.head = [L(.8, .05, ss(2.6, 4, q)), 0, 0]
		G.uaL = [L(0, -.7, ss(3, 4, q)), 0, L(.1, .9, ss(3, 4, q))]
		G.uaR = [L(0, -.7, ss(3, 4, q)), 0, -L(.1, .9, ss(3, 4, q))]
		if q > .8 and q < 3.2:
			Game.I.shake(.10)
			if randf() < .3:
				Game.fx.burst(position, 8, "#6a5a48", 5, 1.5, .3, 1, 5)
		if q > 3.3 and not said:
			said = true
			Game.ui.toast("Morthael", "The Grave God", 3)
			Game.I.voice(self, "Morthael", Game.D.BOSS.line, false)
		if t <= 0:
			s = "move"
			phase = maxi(phase, 1)
			cool = 1.2
			Game.I.end_cine()
			Game.fx.sing("boss1")
			Game.P.lock = self
	elif s == "dead":
		var q := -t
		G.chest = [L(0, .7, ss(0, 2.5, q)), 0, 0]
		G.head = [.6, 0, 0]
		G.uaL = [-.5, 0, .2]
		G.uaR = [-.5, 0, -.2]
		y = -ss(2.2, 5.5, q) * 7.5
		if q < 5.4 and randf() < .4:
			Game.fx.burst(position + Vector3.UP * randf() * 5, 8, "#6affa8" if q > 2.5 else "#c8d8ff", 3, 3, .22, 1.4, -2)
		if q > 5.8:
			Game.I.finish_boss()
			return
	else:
		var f := hp / top
		if not remote and f < .14 and not wrath and phase == 3:
			wrath = true
			Game.fx.play("roar")
			Game.I.shake(.6)
			Game.I.voice(self, "Morthael", "Stay. STAY. You will all stay with me.", false)
			Words.next_ = 10.
		var ph := 1 if f > .70 else 2 if f > .35 else 3
		if not remote and ph > phase and s == "move":
			shift(ph)
		if not remote and trick > 0 and s in ["sweep", "slam"] and t < trick:
			trick = 0
			clear_warn()
			s = "move"
			cool = randf_range(.04, .3)
			chain = maxi(chain, 1)
		match s:
			"sink":
				var q := 1. - t / T
				if t > 0:
					G.chest = [.5, 0, 0]
					G.uaL = [-1.2, 0, .5]
					G.uaR = [-1.2, 0, -.5]
					y = -7.
					k = 1 - exp(-5 * dt)
					if q > .3:
						if q < .58:
							spot = P.position + (P.vel * .25 if P.get("vel") is Vector3 else Vector3.ZERO)
							var e2 := Vector2(spot.x - Game.AR.x, spot.z - Game.AR.y).limit_length(12.5)
							spot = Vector3(Game.AR.x + e2.x, 0, Game.AR.y + e2.y)
						elif spot != Vector3.ZERO and not remote:
							position = spot
							yaw = py
							var x := spot.x
							var z := spot.z
							spot = Vector3.ZERO
							w(0, x, z, 4.4, 0, t, 1, func(): Game.fx.play("slam"); Game.fx.play("root"); Game.I.shake(.7); Game.fx.burst(Vector3(x, Game.H(x, z) + .3, z), 50, "#8a7a5a", 9, 1.5, .28, 1., 7); Game.I.blow(0, x, z, 4.4, 0, 1, DMG * hard * 1.1, Vector3(x, 0, z), true))
						if randf() < .5:
							Game.fx.burst(position, 5, "#6a5a48", 3, 1, .22, .7, 4)
				else:
					y = .9
					G.chest = [-.3, 0, 0]
					G.uaL = [-2.2, 0, .7]
					G.uaR = [-2.2, 0, -.7]
					k = 1 - exp(-14 * dt)
				if t < -.8:
					s = "move"
					rest()
			"rain":
				G.chest = [-.35, 0, 0]
				G.head = [-.6, 0, 0]
				G.uaL = [-2.6, 0, .7]
				G.uaR = [-2.6, 0, -.7]
				y = .6
				if t < -.4:
					s = "move"
					rest()
			"spiral":
				G.chest = [.2, sd * .4 * sin(tm * 3.), 0]
				G.uaL = [-1.4, 0, .9]
				G.uaR = [-1.4, 0, -.9]
				if t < -.5:
					s = "move"
					rest()
			"shift":
				G.chest = [-.25, 0, 0]
				G.head = [-.4, 0, 0]
				G.uaL = [-1.0, 0, 1.2]
				G.uaR = [-1.0, 0, -1.2]
				y = .5
				if randf() < .3:
					Game.fx.burst(position + Vector3.UP * 2, 6, "#6affa8", 4, 2, .16, .8, -1)
				if t <= 0:
					s = "move"
					cool = .8
			"down":
				G.chest = [.62, 0, 0]
				G.head = [.55, 0, 0]
				G.uaL = [-.9, 0, .1]
				G.uaR = [-.9, 0, -.1]
				y = -.55
				if t <= 0:
					s = "move"
					exposed = 0
					cool = .7
			"move":
				yaw += clampf(angle_difference(yaw, py), -1.5 * dt, 1.5 * dt)
				if d > 4.2:
					sp = 2.6 if phase == 3 else 1.9
				cool -= dt
				if P.get("pot") != null and P.pot > 24.4 and d < 14.: # he sees you drink
					cool = minf(cool, .05)
				if not remote and cool <= 0 and P.dead <= 0:
					choose(d, py, W)
			"sweep":
				var q := 1 - t / T
				var ua := "uaR" if sd > 0 else "uaL"
				var fa := "faR" if sd > 0 else "faL"
				if t > 0:
					G.chest = [.10, -sd * .75 * ss(0, .7, q), 0]
					G[ua] = [-1.0, sd * -.9, sd * -1.0]
					G[fa] = [-.3, 0, 0]
					G.head = [.1, sd * .5, 0]
				else:
					G.chest = [.35, sd * .95, 0]
					G[ua] = [-1.25, sd * .7, sd * .35]
					G[fa] = [-.1, 0, 0]
					k = 1 - exp(-16 * dt)
				if t < -.55:
					s = "move"
					rest()
			"slam":
				if t > 0:
					G.chest = [-.30, 0, 0]
					G.uaL = [-2.5, 0, .25]
					G.uaR = [-2.5, 0, -.25]
					G.faL = [-.5, 0, 0]
					G.faR = [-.5, 0, 0]
					y = .5
				else:
					G.chest = [.75, 0, 0]
					G.head = [.3, 0, 0]
					G.uaL = [-1.0, 0, .05]
					G.uaR = [-1.0, 0, -.05]
					G.faL = [.1, 0, 0]
					G.faR = [.1, 0, 0]
					y = -.35
					k = 1 - exp(-20 * dt)
				if t < -.4 and exposed > 0:
					s = "down"
					t = exposed
				elif t < -.9:
					s = "move"
					rest()
			"roots":
				G.chest = [.35, 0, 0]
				G.uaL = [-.9, 0, .5]
				G.uaR = [-.9, 0, -.5]
				if t < -.6:
					s = "move"
					rest()
			"summon":
				G.chest = [-.15, 0, 0]
				G.uaL = [-1.3, 0, .8]
				G.uaR = [-1.3, 0, -.8]
				G.head = [-.3, 0, 0]
				if t <= 0:
					summon(0)
					if phase > 1:
						summon(1)
				if t <= 0:
					s = "move"
					cool = 1.4
		for g in graves:
			if g.visible:
				g.rotate_y(dt)
	position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
	var e := Vector2(position.x - Game.AR.x, position.z - Game.AR.y)
	if e.length() > 11:
		position.x -= e.x * dt
		position.z -= e.y * dt
	position.y = Game.H(position.x, position.z)
	y_ = lerpf(y_, y, k)
	a.position.y = y_
	a.rotation.y = yaw
	flow(G, k, dt)
	core.visible = not over and exposed > 0
	if core.visible:
		core.global_position = a.at("chest", Vector3(0, .65, .47))
		core.scale = Vector3.ONE * (1 + .15 * sin(tm * 9))
		if randf() < .25:
			Game.fx.burst(core.global_position, 3, "#ffb05a", 1.4, 1, .14, .5, 0)
## Every joint is pulled to its pose by a spring: it starts softly, moves fast, and settles.
func flow(G: Dictionary, k: float, dt: float):
	var w_ := clampf(-log(maxf(.02, 1. - k)) / maxf(dt, .001) * 1.7, 9., 34.)
	var h_ := minf(dt, .03)
	for n in a.bones:
		var i: int = a.bones[n]
		var e = G.get(n)
		var to := Quaternion(Basis.from_euler(Vector3(e[0], e[1], e[2]), EULER_ORDER_YXZ)) if e else Quaternion.IDENTITY
		var now := a.sk.get_bone_pose_rotation(i)
		if now.dot(to) < 0:
			to = -to
		var x := (to * now.inverse()).normalized()
		var ang := x.get_angle()
		var v: Vector3 = vel_.get(n, Vector3.ZERO)
		var pull := x.get_axis() * wrapf(ang, -PI, PI) if ang > .0001 else Vector3.ZERO
		v += (pull * w_ * w_ - v * 2. * w_ * .92) * h_
		v = v.limit_length(30.)
		vel_[n] = v
		var st := v * h_
		if st.length() > .00001:
			now = (Quaternion(st.normalized(), st.length()) * now).normalized()
		a.sk.set_bone_pose_rotation(i, now)
## What the host's phone says about him, about thirteen times a second.
func tell() -> Array:
	return [s, t, T, sd, yaw, position.x, position.z, hp, top, phase, exposed, wrath, seals.map(func(o): return [o.i, o.hp]), graves.map(func(g): return g.visible)]
func hear(d: Array):
	if s == "intro" and d[0] == "intro":
		return
	if s == "intro" and t > 0 and d[0] != "dead":
		return
	if int(d[9]) > phase and int(d[9]) >= 2:
		shift(int(d[9]))
	if d[0] == "dead":
		if not over:
			hp = 0
			die()
		return
	s = d[0]
	t = d[1]
	T = d[2]
	sd = d[3]
	yaw = lerp_angle(yaw, d[4], .5)
	var p := Vector3(d[5], position.y, d[6])
	position = position.lerp(p, .35) if position.distance_to(p) < 5 else p
	hp = maxf(1, d[7])
	top = d[8]
	exposed = d[10]
	wrath = d[11]
	var left := {}
	for q in d[12]:
		left[int(q[0])] = q[1]
	for o in seals.duplicate():
		if left.has(o.i):
			if o.hp != left[o.i]:
				o.hp = left[o.i]
				o.on_hit(0)
		elif phase == 2:
			o.die()
	for i in mini(graves.size(), d[13].size()):
		graves[i].visible = d[13][i]
func status() -> String:
	return "His heart is open" if exposed > 0 else "Protected by root seals" if sealed() else "Cleanse the marked graves" if phase == 3 and graves.any(func(g): return g.visible) else ""
func grave_word() -> String:
	return "Cleanse the grave"
func shift(ph: int):
	later.clear()
	phase = ph
	s = "shift"
	t = 2.4
	exposed = 0
	Game.fx.play("roar")
	Game.fx.sing("boss%d" % ph)
	Game.I.shake(.5)
	if not remote:
		for f in Game.I.foes():
			f.die()
	if ph == 2:
		Game.P.lock = null
		Game.ui.say("Four root seals protect him. Break the seals.", 5)
		for i in 4:
			var q := i * PI / 2 + .785
			var x := Game.AR.x + sin(q) * 11.5
			var z := Game.AR.y + cos(q) * 11.5
			var o := Seal.new()
			o.b = self
			o.i = i
			o.position = Vector3(x, Game.H(x, z), z)
			Game.I.add_child(o)
			seals.append(o)
	else:
		for o in seals.duplicate():
			o.queue_free()
		seals.clear()
		Game.I.dark_to = 1.
		Game.ui.say("Cleanse the marked graves. Their light opens his heart.", 5)
		var bm := ShaderMaterial.new()
		bm.shader = Shader.new()
		bm.shader.code = "shader_type spatial;render_mode unshaded,blend_add,fog_disabled,cull_disabled,depth_draw_never;void fragment(){float f=abs(dot(normalize(NORMAL),normalize(VIEW)));ALBEDO=vec3(.35,1.5,.75)*pow(max(UV.y*2.,0.),1.6)*.5*f*f*(.6+.2*sin(UV.y*20.+TIME*4.));}"
		for q in [.9, 3.0, 5.1]:
			var x: float = Game.AR.x + sin(q) * 13
			var z: float = Game.AR.y + cos(q) * 13
			var m := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = .55
			cm.bottom_radius = .35
			cm.height = 7
			cm.cap_top = false
			cm.cap_bottom = false
			m.mesh = cm
			m.material_override = bm
			m.position = Vector3(x, Game.H(x, z) + 3.4, z)
			Game.I.add_child(m)
			graves.append(m)
		summon(0)
		summon(1)
func cleanse(g):
	g.visible = false
	Game.fx.play("ward")
	Game.fx.burst(g.position - Vector3.UP * 2, 40, "#6affa8", 5, 2, .18, 1)
	exposed = 5
	s = "down"
	t = 5
	later.clear()
	clear_warn()
	Game.ui.say("The grave answers. His heart is open.", 3)
## Between blows. Later in the fight one blow often runs straight into the next.
func rest():
	if chain > 0:
		chain -= 1
		cool = .12
	elif randf() < ([.25, .25, .42, .60][phase] if not sealed() else .15):
		chain = 1 if phase < 3 else randi_range(1, 2)
		cool = .15
	else:
		cool = randf_range(.75, 1.5) / (1.4 if phase == 3 else 1.) * (1.7 if sealed() else 1.) # while the seals stand, there is time to reach one
func choose(d: float, py: float, W: float):
	var P = who
	# every blow has a weight; what he did lately counts against it
	var o := {"roots": 1.2 if d > 9 else .55, "slam": 1., "sweep": 0. if d > 9 else 1.3, "rain": .5 if phase == 1 else .8, "sink": .0 if phase == 1 and hp > top * .85 else .75 if d > 7 else .4, "spiral": 0. if phase < 2 else .6}
	if Game.I.foes().size() < 1:
		o.summon = .45
	if P.get("pot") != null and P.pot > 24.:
		o = {"roots": 1., "sink": 1., "slam": 1.}
	var all := 0.
	for k in o:
		var ago := recent.rfind(k)
		if ago >= 0:
			o[k] *= [.5, .12][ago - recent.size() + 2] if recent.size() > 1 else .12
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
	var h_ := randf()
	trick = 0.
	if n in ["sweep", "slam"]:
		if h_ < .10 + .07 * phase:
			trick = .55 * W
		elif h_ < .45:
			W *= randf_range(1.15, 1.42) # held back, to catch an early roll
		elif h_ > .85 and phase > 1:
			W *= .84
	last = n
	s = n
	sd = 1. if randf() < .5 else -1.
	var x0 := position.x
	var z0 := position.z
	match n:
		"sweep":
			T = 1.25 * W * (.88 if phase == 3 else 1.)
			t = T
			var yw := yaw
			w(1, x0, z0, 8.2, yw, T, 1.25, func(): Game.fx.play("heavy"); Game.I.blow(1, x0, z0, 8.2, yw, 1.25, DMG * hard, position, true))
		"slam":
			T = 1.2 * W * (.88 if phase == 3 else 1.)
			t = T
			var rr := minf(d, 9)
			var x := x0 + sin(py) * rr
			var z := z0 + cos(py) * rr
			yaw = py
			var open := not sealed()
			w(0, x, z, 3.1, 0, T, 1, func(): Game.fx.play("slam"); Game.I.shake(.6); Game.fx.burst(Vector3(x, Game.H(x, z) + .2, z), 36, "#b9a88a", 7, 1.2, .24, .9, 7); exposed = 2.7 if open and chain <= 0 else exposed; Game.I.blow(0, x, z, 3.1, 0, 1, DMG * hard * 1.15, Vector3(x, 0, z), true))
		"roots":
			T = 1.15 * W
			t = T
			Game.fx.play("root")
			var N := 3 if phase == 1 else 5
			for i in N:
				var q := py + (i - (N - 1) / 2.) * .42
				w(2, x0, z0, 19, q, T, .045, func(): root_line(i, x0, z0, q), "#7dff9a")
		"sink":
			T = 2.1 * W
			t = T
			spot = Vector3.ZERO
			Game.fx.play("root")
		"rain":
			T = 1.0 * W + .15 * (4 + 2 * phase)
			t = T
			Game.fx.play("bell")
			var lead := 1.0 * W
			for i in 4 + 2 * phase: # each one falls where you are going, not where you were
				later.append([i * .2, func():
					var g: Vector3 = who.position + (who.vel * randf_range(.2, .9) if who.get("vel") is Vector3 else Vector3.ZERO)
					var e := Vector2.from_angle(randf() * TAU) * randf_range(0, 2.6)
					var x := g.x + e.x
					var z := g.z + e.y
					w(0, x, z, 2.1, 0, lead, 1, func(): Game.fx.play("crit", .6); Game.fx.burst(Vector3(x, Game.H(x, z) + .3, z), 20, "#bfe0c8", 5, 2.4, .15, .7, 3); Game.I.blow(0, x, z, 2.1, 0, 1, DMG * hard * .75, Vector3(x, 0, z)), "#7dff9a")])
		"spiral":
			var N := 7 + 2 * phase
			T = .95 * W + N * .17
			t = T
			var a0 := randf() * TAU
			var lead := .95 * W
			var both := phase == 3 or randf() < .4
			for i in N:
				later.append([i * .17, func():
					for q in ([0., PI] if both else [0.]):
						var y_w: float = a0 + sd * i * .42 + q
						w(2, x0, z0, 17, y_w, lead, .05, func(): root_line(i, x0, z0, y_w), "#7dff9a")])
		"summon":
			T = 1.3
			t = T
			Game.fx.play("whisper")
func root_line(i: int, x: float, z: float, q: float):
	if i == 0:
		Game.fx.play("slam")
	for j in range(2, 13):
		Game.fx.erupt(x + sin(q) * j * 1.45, z + cos(q) * j * 1.45)
	Game.I.blow(2, x, z, 19, q, .045, DMG * hard * .8, Vector3(x, 0, z), true)
func leave():
	clear_warn()
	for o in seals:
		o.queue_free()
	for g in graves:
		g.queue_free()
	queue_free()
