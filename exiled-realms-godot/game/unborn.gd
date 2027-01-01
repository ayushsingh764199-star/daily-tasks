class_name Unborn extends Boss
## The Unborn God. It was made before the sky, and put down, and nobody came back. First its waves leave one ring of ground in two alone;
## then it takes the ground away, and four anchors give it back, bridge by bridge; then its rings close, and open, and close.
const HUE := "#ff8a3a"
const VOID := "#a890ff"
const HIT := 252.
const SIZE := 1.75
const HIGH := 5.9
## Something that still holds the terrace to the world. Strike it, and the next bridge comes back.
class Anchor extends Boss.Seal:
	var light: OmniLight3D
	var spin := 0.
	func _ready():
		add_to_group("seal")
		h = 2.4
		r = .75
		gem = MeshInstance3D.new()
		var m := SphereMesh.new()
		m.radius = .42
		m.height = 1.5
		m.radial_segments = 4
		m.rings = 1
		gem.mesh = m
		gem.material_override = Boss.glow("#8a6aff", 1.25)
		gem.position.y = 1.9
		add_child(gem)
		for j in 3:
			var c := BoxMesh.new()
			c.size = Vector3([1.3, .95, .65][j], .5, [1.3, .95, .65][j])
			add_child(Game.I.shape(c, load("res://mat/dstone.tres"), Vector3(0, .2 + .42 * j, 0)))
		light = OmniLight3D.new()
		light.light_color = Color(VOID)
		light.light_energy = 3.
		light.omni_range = 7.
		light.position.y = 2.2
		add_child(light)
	func _process(dt):
		spin += dt * (1. + 2. * float(b.next_() == i))
		gem.rotation.y = spin
		gem.position.y = 1.9 + .12 * sin(spin * 1.3)
		var on: bool = b.next_() == i
		light.light_energy = 5. if on else 1.2
	func on_hit(_s):
		Game.fx.play("gem", 1.3)
		Game.fx.burst(position + Vector3.UP * 1.8, 14, VOID, 5, .8, .13, .7, 1)
	func gone(loud := true):
		if is_queued_for_deletion():
			return
		remove_from_group("seal")
		b.seals.erase(self)
		if loud:
			Game.fx.burst(position + Vector3.UP * 1.6, 60, "#d8c8ff", 8, 2., .18, 1.1, 1)
			Game.fx.play("ward", 1.1)
		queue_free()
	func die():
		gone()
		b.held()
var rings := [] # broken circles of stone that go round it
var eye: MeshInstance3D # the eclipse
var hole: MeshInstance3D # the ground that is not there
var hole_k := 0. # 0: a floor, 1: islands
var order := [0, 1, 2, 3]
var lit := 0 # how many bridges are back
var away := false # the ground is gone
var fall_t := 0.
var grow_t := 0.
var open_t := 7. # last part: until the rings open
var high := 9.
var spin := 1.
var reach := 0. # the arms: 0 hanging, 1 stretched out
var tight := 0. # the arms folded over the eye
var small := 1. # at the end it is not big at all
var wave_n := 0
func _ready():
	add_to_group("boss")
	a = Actor.new("unborn", Color(1.25, 1.32, 1.60))
	add_child(a)
	h = 4.2
	r = 2.0
	def = 92.
	lv = int(Trials.again.get("lv", Game.met(64, 7)))
	hard = (1. + .03 * (lv - 64)) * Trials.HARD.unborn * Gear.par_hit(lv)
	top = float(2500 + 230 * lv) * .98 * Trials.HARD.unborn * Trials.learned() * Gear.par_hp(lv) * (1. + .15 * int(Game.S.get("exile", 0))) * Game.I.party.tough()
	hp = top
	core = MeshInstance3D.new()
	core.visible = false
	add_child(core)
	eye = Waste.eclipse(.62)
	add_child(eye)
	for i in 3:
		rings.append(ring_(3.7 + 1.1 * i, i))
		add_child(rings[i])
	var l := OmniLight3D.new()
	l.light_color = Color("#ffb070")
	l.light_energy = 6.
	l.omni_range = 15.
	l.shadow_enabled = false
	l.position = Vector3(0, 4.4, 4.)
	add_child(l)
	var l2 := OmniLight3D.new() # from behind, so that its edge stands out against the dark
	l2.light_color = Color("#b8a0ff")
	l2.light_energy = 7.
	l2.omni_range = 11.
	l2.shadow_enabled = false
	l2.position = Vector3(0, 8.6, -3.6)
	add_child(l2)
	hole = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(40.4, 40.4)
	q.orientation = PlaneMesh.FACE_Y
	hole.mesh = q
	var g := ShaderMaterial.new()
	g.shader = Shader.new()
	g.shader.code = "shader_type spatial;render_mode unshaded,blend_mix,depth_draw_never,shadows_disabled,cull_disabled;uniform float k=0.;uniform vec4 lit=vec4(0.);uniform vec4 ang=vec4(0.);float hs(vec2 p){return fract(sin(dot(p,vec2(41.3,289.1)))*43758.5);}void fragment(){vec2 p=(UV*2.-1.)*20.2;float w=.35*sin(atan(p.x,p.y)*9.+TIME*.4)+.2*sin(p.x*2.1+p.y*1.7);float d=length(p)-5.2-w;for(int i=0;i<4;i++){vec2 c=vec2(sin(ang[i]),cos(ang[i]));d=min(d,length(p-c*13.4)-4.-w);float t=dot(p,c);float s=abs(p.x*c.y-p.y*c.x);float on=lit[i];float b=max(s-1.55*on-w*.3,max(4.-t,t-11.));if(on>.02)d=min(d,b);}float rim=length(p)-20.;if(rim>0.)discard;float o=smoothstep(0.,.25,d);vec2 q=floor(p*3.);float st=step(.965,hs(q))*smoothstep(.5,.0,length(fract(p*3.)-.5))*(.5+.5*sin(TIME*2.+hs(q)*30.));vec3 c=vec3(.010,.008,.020)+vec3(.06,.04,.12)*(.5+.5*sin(length(p)*1.4-TIME*.8))*.5+vec3(.7,.6,1.)*st;float e=smoothstep(.55,.0,abs(d));ALBEDO=mix(c,vec3(.85,.62,1.3),e*.9);ALPHA=clamp(max(o*.985,e*.9),0.,1.)*k;}"
	hole.material_override = g
	hole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hole.visible = false
	Game.I.add_child(hole)
	hole.position = Vector3(Game.AR.x, Game.H(Game.AR.x, Game.AR.y) + .16, Game.AR.y)
	position = Vector3(Game.AR.x, Game.H(Game.AR.x, Game.AR.y - 9.), Game.AR.y - 9.)
	Game.fx.play("whisper", .4)
## One broken circle of worked stone.
static func ring_(rr: float, i: int) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g := RandomNumberGenerator.new()
	g.seed = i * 17 + 3
	var n := 18 + 5 * i
	for j in n:
		if j % 9 == 4 + i or j % 13 == 7:
			continue
		var q := j * TAU / n
		var b := BoxMesh.new()
		b.size = Vector3(rr * TAU / n * .93, g.randf_range(.30, .46), g.randf_range(.42, .66))
		st.append_from(b, 0, Transform3D(Basis(Vector3.BACK, -q) * Basis(Vector3.RIGHT, g.randf_range(-.12, .12)), Vector3(sin(q) * rr, cos(q) * rr, 0)))
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var g_ := StandardMaterial3D.new()
	g_.albedo_color = Color("#b8b0b8")
	g_.albedo_texture = load("res://tex/dstone_a.png")
	g_.uv1_triplanar = true
	g_.uv1_scale = Vector3.ONE * .6
	g_.emission_enabled = true
	g_.emission = Color("#3c3a48")
	g_.emission_energy_multiplier = .55
	g_.roughness = .85
	m.material_override = g_
	return m
func next_() -> int:
	return order[lit] if lit < 4 else -1
func ang(i: int) -> float:
	return i * PI / 2. + .785
## Is this place only sky?
func gap(p: Vector3) -> bool:
	if not away or hole_k < .8:
		return false
	var v := Vector2(p.x - Game.AR.x, p.z - Game.AR.y)
	if v.length() < 5.5 or v.length() > 20.:
		return false
	for i in 4:
		var c := Vector2(sin(ang(i)), cos(ang(i)))
		if v.distance_to(c * 13.4) < 4.3:
			return false
		if order.slice(0, lit + 1).has(i) and absf(v.x * c.y - v.y * c.x) < 1.9 and v.dot(c) > 3.:
			return false
	return true
## --- the anchors
func anchor(i: int) -> Anchor:
	var o := Anchor.new()
	o.b = self
	o.i = i
	o.hp = 3.
	var x: float = Game.AR.x + sin(ang(i)) * 14.4
	var z: float = Game.AR.y + cos(ang(i)) * 14.4
	o.position = Vector3(x, Game.H(x, z), z)
	Game.I.add_child(o)
	seals.append(o)
	return o
func take_ground():
	order = [0, 1, 2, 3]
	order.shuffle()
	lit = 0
	away = true
	for i in 4:
		anchor(i)
	Game.fx.play("slam", .5)
	Game.I.shake(.8)
	Game.ui.say("The ground goes away. Follow the bridge of light, and strike the anchor at its end.", 5)
func held(): # an anchor has been struck
	if over:
		return
	lit += 1
	if lit >= 4 or seals.is_empty():
		away = false
		grow_t = 17.
		open_up(6.4, "The terrace holds. It has lost its balance. Strike now!")
	else:
		Game.ui.say("The next bridge is back.", 2)
func open_up(sec: float, t_: String):
	if over:
		return
	exposed = sec
	s = "down"
	t = sec
	later.clear()
	clear_warn()
	Game.fx.play("bell", .6)
	Game.I.shake(.4)
	Game.ui.say(t_, 3)
func sealed() -> bool:
	return phase >= 2 and exposed <= 0. and (phase == 3 or away)
func on_hit(_s):
	fl_t = .1
func die():
	if over:
		return
	over = true
	s = "dead"
	t = 0
	away = false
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
	Game.I.voice(self, "The Unborn God", "…Oh. Is that what it is for? You hold ON?", false)
func summon(i: int):
	if remote:
		return
	var q := randf() * TAU
	var x := Game.AR.x + sin(q) * 11.
	var z := Game.AR.y + cos(q) * 11.
	Game.fx.burst(Vector3(x, Game.H(x, z) + 1., z), 30, VOID, 4, 1., .2, 1., 3)
	var f := Game.I.spawn("voidling" if i % 2 == 0 else "wisp", x, z, Game.I.foe_level(60), true)
	f.top = roundf(f.top * .5)
	f.hp = f.top
func ground(dt: float):
	var P := Game.P
	hole_k = move_toward(hole_k, 1. if away else 0., dt * 1.1)
	hole.visible = hole_k > .01
	if hole.visible:
		var m: ShaderMaterial = hole.material_override
		m.set_shader_parameter("k", hole_k)
		m.set_shader_parameter("ang", Vector4(ang(0), ang(1), ang(2), ang(3)))
		var L := Vector4.ZERO
		for i in 4:
			if order.slice(0, lit + 1).has(i):
				L[i] = 1.
		var now: Vector4 = m.get_shader_parameter("lit") if m.get_shader_parameter("lit") is Vector4 else Vector4.ZERO
		m.set_shader_parameter("lit", now.lerp(L, 1. - exp(-5. * dt)) if L != Vector4.ZERO else L)
	if P.dead > 0 or s == "intro" or over:
		return
	var e := Vector2(P.position.x - Game.AR.x, P.position.z - Game.AR.y) # nobody falls off the terrace
	if e.length() > 19.3 and e.length() < 27.:
		e = e.limit_length(19.3)
		P.position.x = Game.AR.x + e.x
		P.position.z = Game.AR.y + e.y
	if gap(P.position) and not P.air and P.dodge <= 0.:
		fall_t += dt
		if randf() < dt * 20.:
			Game.fx.burst(P.position + Vector3(0, .2, 0), 4, VOID, 2.5, 1.2, .14, .7, -1)
		if fall_t > .45:
			fall_t = -.25
			Game.fx.play("whisper", .7)
			P.hurt(HIT * hard * .26, null)
	else:
		fall_t = minf(fall_t, 0.) if fall_t < 0. else 0.
## A stone from its rings, thrown in a line.
func throw(x: float, z: float, q: float):
	Game.fx.play("heavy", .8)
	for j in 6:
		var u := 2.5 + j * 2.8
		Game.fx.burst(Vector3(x + sin(q) * u, Game.H(x + sin(q) * u, z + cos(q) * u) + .5, z + cos(q) * u), 8, "#8a84a0", 5, 1.4, .22, .7, 6)
func tick(dt: float):
	if s != "intro":
		Words.chatter(self, "unborn", dt)
	who_t -= dt
	if who_t <= 0 or not is_instance_valid(who):
		who_t = randf_range(1.5, 4.)
		who = Game.I.closest(position, who if is_instance_valid(who) else null)
	ground(dt)
	for q in later.duplicate():
		q[0] -= dt
		if q[0] <= 0:
			later.erase(q)
			if not over and s != "shift":
				q[1].call()
	var P = who
	var tm := Time.get_ticks_msec() * .001
	var v: Vector3 = P.position - position
	var d := Vector2(v.x, v.z).length()
	var py := atan2(v.x, v.z)
	var W: float = Game.D.DIFF[Game.S.diff][1] * (1. if phase < 2 else .95) * (.87 if wrath else 1.) * (.86 if chain > 0 else 1.)
	var sp := 0.
	t -= dt
	exposed = maxf(0, exposed - dt)
	fl_t = maxf(0, fl_t - dt)
	a.flash(fl_t * 4)
	var hg := HIGH
	var rc := .15
	var tg := .55 if sealed() else 0.
	var sw := 1.4 if phase == 3 and exposed <= 0. else .55 if exposed <= 0. else .15
	if s == "intro": # the stones stop falling; something opens
		var q := 6.4 - t
		hg = lerpf(15., HIGH, ss(.3, 4.2, q))
		tg = 1. - ss(3.6, 4.8, q)
		rc = .9 * ss(4.2, 5., q) * (1. - ss(5.6, 6.4, q))
		if q > 4.4 and not said:
			said = true
			Game.ui.toast("The Unborn God", "The Void That Watches", 3)
			Game.I.voice(self, "The Unborn God", "I was made before your sky.", false)
			Game.fx.play("bell", .5)
			Game.I.shake(.6)
		if t <= 0:
			s = "move"
			phase = maxi(phase, 1)
			cool = 1.4
			Game.I.end_cine()
			Game.fx.sing("unborn")
			Game.P.lock = self
			Game.ui.say("Its waves leave one ring of ground in two alone. Stand where nothing glows.", 4.5)
	elif s == "dead": # everything that made it look big falls off
		var q := -t
		small = lerpf(1., .12, ss(1., 4.6, q))
		hg = lerpf(HIGH, .75, ss(.6, 4.8, q))
		tg = ss(2., 4., q)
		sw = .1
		if q < 5. and randf() < .5:
			Game.fx.burst(position + Vector3(randf_range(-2, 2), randf() * 5., randf_range(-2, 2)), 5, "#1c1a26" if q < 2.6 else "#ffd8a0", 1.4, -1. if q < 2.6 else 1.2, .22, 1.8, 3 if q < 2.6 else -1)
		if q > 6.2:
			Game.I.finish_boss()
			return
	else:
		var f := hp / top
		if not remote and f < .13 and not wrath and phase == 3:
			wrath = true
			Game.I.voice(self, "The Unborn God", "Do not put me down. Do not put me DOWN.", false)
			Words.next_ = 10.
		var ph := 1 if f > .70 else 2 if f > .35 else 3
		if not remote and ph > phase and s in ["move", "down"] and not away:
			shift(ph)
		if not remote and away and seals.is_empty(): # nothing left to strike: the ground comes back
			away = false
		if not remote and phase == 2 and not away and s == "move" and exposed <= 0.:
			grow_t -= dt
			if grow_t <= 0.:
				take_ground()
		if not remote and phase == 3 and s == "move":
			open_t -= dt
		match s:
			"move":
				yaw += clampf(angle_difference(yaw, py), -1.7 * dt, 1.7 * dt)
				sp = 0. if away else 2.7 if d > 7. else -1.3 if d < 2.6 else 0.
				cool -= dt
				if P.get("pot") != null and P.pot > 24.4 and d < 14.:
					cool = minf(cool, .05)
				if not remote and cool <= 0 and P.dead <= 0:
					if phase == 3 and open_t <= 0.:
						open_t = 6.5
						open_up(5.6, "The rings stand still. Strike the light, now!")
					else:
						choose(d, py, W)
			"wave", "arms", "stones", "grav", "reach", "wheel":
				var u := 1. - clampf(t / maxf(.01, T), 0., 1.)
				var after := clampf(-t * 3., 0., 1.)
				rc = u * (1. - after)
				if s == "reach":
					hg = HIGH + 1.2 * u if t > 0. else lerpf(1.9, HIGH, after)
					yaw += clampf(angle_difference(yaw, py), -.5 * dt, .5 * dt)
				elif s == "wave":
					hg = HIGH - 1.4 * u
					tg = u if t > 0. else 0.
					rc = 0. if t > 0. else 1. - after
				elif s == "wheel":
					sw = 3.
					hg = HIGH + .6
				if t < -.7:
					if s == "reach" and exposed > 0.:
						s = "down"
						t = exposed
					else:
						s = "move"
						rest()
						if away:
							chain = 0
							cool = randf_range(1.8, 2.8)
			"shift":
				rc = 1.
				hg = HIGH + 1.5
				if t <= 0:
					s = "move"
					cool = .9
			"down":
				hg = 3.9
				rc = .1
				if t <= 0:
					s = "move"
					cool = .8
			"summon":
				rc = .8
				if t <= 0:
					summon(0)
					if phase > 1:
						summon(1)
					s = "move"
					cool = 1.3
	position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
	var e := Vector2(position.x - Game.AR.x, position.z - Game.AR.y)
	if e.length() > 10. or away and e.length() > .4:
		var k_ := dt * (1.6 if not away else 2.4)
		position.x -= e.x * k_
		position.z -= e.y * k_
	position.y = Game.H(position.x, position.z)
	high = lerpf(high, hg, 1. - exp(-(2.2 if s in ["intro", "dead"] else 9. if s == "reach" and t <= 0. else 4.) * dt))
	reach = lerpf(reach, rc, 1. - exp(-8. * dt))
	tight = lerpf(tight, tg, 1. - exp(-5. * dt))
	spin = lerpf(spin, sw, 1. - exp(-3. * dt))
	pose(a, reach, tight, dt, vel_)
	a.scale = Vector3.ONE * SIZE * small
	a.position.y = high + .18 * sin(tm * .9)
	a.rotation.y = yaw
	eye.position = a.position + Vector3(sin(yaw), 0, cos(yaw)) * .98 * SIZE * small + Vector3.UP * .03
	eye.rotation.y = yaw
	eye.scale = Vector3.ONE * SIZE * maxf(.35, small) * (1. + .05 * sin(tm * 2.3) - .45 * tight * float(not over))
	eye.material_override.set_shader_parameter("hot", 1. + 1.6 * float(exposed > 0.) + 1.2 * fl_t * 8.)
	eye.material_override.set_shader_parameter("open", 1. if exposed > 0. else 0.)
	for i in 3:
		var m: MeshInstance3D = rings[i]
		var way := -1. if i % 2 else 1.
		m.position = a.position
		m.scale = Vector3.ONE * lerpf(1., .3, 1. - small) * (1. if small > .6 else small / .6)
		var flat := smoothstep(0., 1., clampf(exposed * 1.5, 0., 1.)) # when it is open they all stand still, side on
		m.rotation = Vector3(lerpf([1.25, .5, -.7][i], 1.45, flat), m.rotation.y + dt * spin * way * [.9, .7, .5][i], lerpf([.2, -.5, .45][i], 0., flat))
		m.visible = small > .15
## The body: eight arms that do not know what they are for. out: stretched towards you. shut: folded over the eye.
static func pose(A: Actor, out: float, shut: float, dt: float, vel: Dictionary):
	var tm := Time.get_ticks_msec() * .001 + A.get_instance_id() % 91
	for k in A.bones:
		var e := Vector3.ZERO
		var c: String = k[0]
		if k.length() == 3 and c in "abc":
			var i := int(k[1])
			var s := 1. if k[2] == "L" else -1.
			var j := "abc".find(c)
			var w := sin(tm * (.8 + .11 * i) + i * 1.7 + j * 1.1 + s * .6)
			e = Vector3(.12 * w - .35 * out * (1. if j == 0 else .5), s * (.16 * w * (1 + j) - .55 * out - .75 * shut * (1. if j < 2 else .6)), s * (.12 * cos(tm * .7 + i + j) + [.1, .05, -.05, -.12][i] * out * 2. - [.35, .1, -.1, -.35][i] * shut))
		elif k == "tail" or k == "tip":
			e = Vector3(.10 * sin(tm * .8 + .8 * float(k == "tip")) + .25 * out, 0, .09 * sin(tm * .63))
		elif k == "head":
			e = Vector3(.05 * sin(tm * .7) - .15 * out + .2 * shut, 0, .04 * sin(tm * .5))
		var b: int = A.bones[k]
		A.sk.set_bone_pose_rotation(b, A.sk.get_bone_pose_rotation(b).slerp(Quaternion(Basis.from_euler(e, EULER_ORDER_YXZ)), 1. - exp(-7. * dt)))
func status() -> String:
	return "It can be hurt now" if exposed > 0 else "Follow the bridge of light and strike the anchors (%d left)" % seals.size() if away else "Stay alive until the rings stand still" if phase == 3 else "It will take the ground away again" if phase == 2 else "Stand where nothing glows"
func shift(ph: int):
	for o in seals.duplicate():
		o.gone(false)
	away = false
	later.clear()
	clear_warn()
	phase = ph
	s = "shift"
	t = 2.6
	exposed = 0
	chain = 0
	Game.fx.play("roar", .45)
	Game.I.shake(.7)
	if not remote:
		for f in Game.I.foes():
			f.die()
	if ph == 2:
		Game.P.lock = null
		grow_t = .6
	else:
		open_t = 6.5
		Game.I.dark_to = .5
		Game.ui.say("The rings close round it. Every few moments they stand still, and then you can reach it.", 5)
func choose(d: float, py: float, W: float):
	var o := {"wave": 1.1, "arms": 1.1 if d < 11. else .5, "stones": 1. if d > 5. else .6, "grav": .8, "reach": 1.2 if d < 12. else .6}
	if away: # the ground is trouble enough
		o = {"stones": 1., "grav": 1.}
	elif phase == 3:
		o = {"wave": 1., "wheel": 1.3, "stones": .7, "grav": .8, "arms": .7 if d < 11. else .3}
	if Game.I.foes().is_empty() and (phase > 1 or hp < top * .85):
		o.summon = .28
	var all := 0.
	for k in o:
		var ago := recent.rfind(k)
		if ago >= 0:
			o[k] *= .10 if ago == recent.size() - 1 else .5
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
	if n in ["reach", "arms"] and randf() < .4:
		W *= randf_range(1.12, 1.4)
	last = n
	s = n
	var x0 := position.x
	var z0 := position.z
	var open := func(sec: float): exposed = maxf(exposed, sec if not sealed() and chain <= 0 and phase < 3 else 0.)
	match n:
		"wave": # rings of ground: every second one is left alone, and then the others
			T = 1.45 * W
			t = T
			var odd := randi() % 2
			band(x0, z0, odd, T)
			if phase > 1 or randf() < .35:
				t = T + .95 * W
				later.append([T * .72, func(): band(x0, z0, 1 - odd, 1.25 * W)])
		"arms": # four arms, and then the other four
			T = 1.2 * W
			t = T
			var q0 := py + (0. if randf() < .6 else PI / 4.)
			var fan := func(q1: float, lead: float, m: float):
				for i in 4:
					var q: float = q1 + i * PI / 2.
					w(1, x0, z0, 12., q, lead, .40, func(): if i == 0: Game.fx.play("heavy", .6); Game.I.shake(.5); open.call(1.6)
					, HUE)
					later.append([lead, func(): Game.I.blow(1, x0, z0, 12., q, .40, HIT * hard * m, Vector3(x0, 0, z0), true)])
			fan.call(q0, T, .95)
			if phase > 1 or randf() < .4:
				t = T + .75 * W
				later.append([T * .66, func(): fan.call(q0 + PI / 4., 1.0 * W, .8)])
		"stones": # its own rings, thrown
			var N := 2 if away else 3 + phase
			T = 1.05 * W + .22 * N
			t = T
			for i in N:
				later.append([i * .22, func():
					var g: Vector3 = Game.I.heroes().pick_random().position
					var q := atan2(g.x - x0, g.z - z0) + (0. if i == 0 else randf_range(-.5, .5))
					w(2, x0, z0, 21., q, 1.05 * W, .065, func(): throw(x0, z0, q); Game.I.blow(2, x0, z0, 21., q, .065, HIT * hard * (.45 if away else .7), Vector3(x0, 0, z0), true), VOID)])
		"grav": # places where the ground pulls, and then lets go
			var N := 1 if away else 2 + phase
			T = 1.5 * W
			t = T
			for i in N:
				var c: Vector3 = Game.I.heroes().pick_random().position + (Vector3.ZERO if i == 0 else Vector3(randf_range(-8, 8), 0, randf_range(-8, 8)))
				var rr := 2.4 if away else 3.2
				w(0, c.x, c.z, rr, 0, T + .12 * i, 1, func(): burst_(c); if i == 0: open.call(1.2)
				, VOID)
				later.append([T + .12 * i, func(): Game.I.blow(0, c.x, c.z, rr, 0, 1, HIT * hard * (.45 if away else .65), c, true)])
				for k in (0 if away else 10):
					later.append([T * .1 * k, func(): tug(c, rr + 2.6, .30)])
		"reach": # it bends down, with everything, to where you are. It only wants to see
			T = 1.35 * W
			t = T
			var g: Vector3 = who.position
			var e := Vector2(g.x - x0, g.z - z0).limit_length(8.)
			var c := Vector3(x0 + e.x, 0, z0 + e.y)
			w(0, c.x, c.z, 4.4, 0, T, 1, func():
				Game.fx.play("slam", .7)
				Game.I.shake(.8)
				Game.fx.burst(Vector3(c.x, Game.H(c.x, c.z) + .3, c.z), 70, "#8a84a0", 11, 1.6, .24, 1., 7)
				open.call(2.6)
				Game.I.blow(0, c.x, c.z, 4.4, 0, 1, HIT * hard * 1.1, c, true), HUE)
		"wheel": # two spokes that go round: go round with them
			var N := 9
			var way := 1. if randf() < .5 else -1.
			var q0 := py + way * .7
			T = 1.0 * W + N * .26
			t = T
			for i in N:
				later.append([i * .26, func():
					for h_ in 2:
						var q: float = q0 + way * i * .36 + h_ * PI
						w(2, x0, z0, 19., q, .95 * W, .075, func(): Game.I.blow(2, x0, z0, 19., q, .075, HIT * hard * .7, Vector3(x0, 0, z0), true); if h_ == 0: Game.fx.play("crit", .5)
						, HUE)])
		"summon":
			T = 1.3
			t = T
			Game.fx.play("whisper", .7)
func band(x: float, z: float, odd: int, lead: float):
	Game.fx.play("bell", .7)
	for i in 5:
		if i % 2 != odd:
			continue
		var r0 := i * 4.0
		var r1 := r0 + 4.0
		var ty := 0 if i == 0 else 3
		w(ty, x, z, r1, 0, lead, 1. if i == 0 else r0 / r1, func():
			if i < 2:
				Game.fx.play("slam", 1.1)
				Game.I.shake(.4)
			for k in 8:
				var q := k * TAU / 8. + i
				Game.fx.burst(Vector3(x + sin(q) * (r0 + 2.), Game.H(x, z) + .3, z + cos(q) * (r0 + 2.)), 6, VOID, 4, 2., .16, .7, 0)
			Game.I.blow(ty, x, z, r1, 0, 1. if i == 0 else r0 / r1, HIT * hard * .85, Vector3(x, 0, z), true), VOID)
## The ground leans towards a place. Only the hero of this phone is moved.
func tug(c: Vector3, rr: float, m: float):
	var P := Game.P
	if P.dead > 0 or P.dodge > 0. or P.air:
		return
	var v := Vector3(c.x - P.position.x, 0, c.z - P.position.z)
	if v.length() < rr and v.length() > .6:
		P.position += v.normalized() * m
func burst_(c: Vector3):
	Game.fx.play("crit", .5)
	Game.fx.burst(Vector3(c.x, Game.H(c.x, c.z) + .4, c.z), 40, VOID, 8, 2.2, .20, .9, 2)
func leave():
	for o in seals:
		o.queue_free()
	seals.clear()
	if is_instance_valid(hole):
		hole.queue_free()
	super()
func _exit_tree():
	if is_instance_valid(hole):
		hole.queue_free()
func tell() -> Array:
	var l := super()
	l.append_array([away, order, lit, seals.map(func(o): return o.i)])
	return l
func hear(d: Array):
	if d.size() >= 18 and not over and s != "intro":
		order = d[15]
		if int(d[16]) != lit:
			lit = int(d[16])
		away = d[14]
		for o in seals.duplicate():
			if not o.i in d[17] and not float(o.i) in d[17]:
				o.gone()
		if away:
			for i in d[17]:
				if not seals.any(func(o): return o.i == int(i)):
					anchor(int(i))
		var q: Array = d.duplicate()
		if not away:
			q[12] = []
		super(q)
		return
	super(d)
