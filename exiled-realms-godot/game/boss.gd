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
func _ready():
	add_to_group("boss")
	a = Actor.new("morthael")
	a.scale = Vector3.ONE * 1.45
	add_child(a)
	lv = maxi(int(Game.D.BOSS.level), int(Game.S.level)) # he is never weaker than you
	hard = 1. + .03 * (lv - 15)
	top = float(2500 + 230 * lv) * 1.28 * (1. + .35 * int(Game.S.get("exile", 0)))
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
	Game.fx.sing("")
	Game.fx.play("die")
	Game.fx.play("roar")
	Game.I.stop = .5
	Game.I.shake(.8)
	Game.ui.say("“…I remember. Aurevon. He told me they would stay.”", 6)
func clear_warn():
	for d in warned:
		Game.fx.drop(d)
	warned.clear()
func w(ty, x, z, size, yw, time, wd, fn, c := "#ff4a26"):
	warned = warned.filter(func(q): return Game.fx.decals.has(q))
	warned.append(Game.fx.warn(ty, x, z, size, yw, time, wd, fn, c))
func summon(i: int):
	var q := randf() * TAU
	var f := Game.I.spawn("wisp" if i % 2 or phase == 3 else "revenant", Game.AR.x + sin(q) * 11, Game.AR.y + cos(q) * 11, Game.I.foe_level(9), true)
	f.top = roundf(f.top * .6)
	f.hp = f.top
static func L(x, y, k):
	return lerpf(x, y, clampf(k, 0, 1))
func ss(x, y, v) -> float:
	return smoothstep(x, y, v)
func tick(dt: float):
	var P := Game.P
	var tm := Time.get_ticks_msec() * .001
	var v := P.position - position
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
			Game.ui.say("“" + Game.D.BOSS.line + "”", 4)
		if t <= 0:
			s = "move"
			phase = 1
			cool = 1.2
			Game.I.end_cine()
			Game.fx.sing("boss1")
			P.lock = self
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
		if f < .14 and not wrath and phase == 3:
			wrath = true
			Game.fx.play("roar")
			Game.I.shake(.6)
			Game.ui.say("“Stay. STAY. You will all stay with me.”", 4)
		var ph := 1 if f > .70 else 2 if f > .35 else 3
		if ph > phase and s == "move":
			shift(ph)
		match s:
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
				if cool <= 0 and P.dead <= 0:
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
	a.pose(G, k)
	core.visible = not over and exposed > 0
	if core.visible:
		core.global_position = a.at("chest", Vector3(0, .65, .47))
		core.scale = Vector3.ONE * (1 + .15 * sin(tm * 9))
		if randf() < .25:
			Game.fx.burst(core.global_position, 3, "#ffb05a", 1.4, 1, .14, .5, 0)
func status() -> String:
	return "His heart is open" if exposed > 0 else "Protected by root seals" if sealed() else "Cleanse the marked graves" if phase == 3 and graves.any(func(g): return g.visible) else ""
func shift(ph: int):
	phase = ph
	s = "shift"
	t = 2.4
	exposed = 0
	Game.fx.play("roar")
	Game.fx.sing("boss%d" % ph)
	Game.I.shake(.5)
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
	clear_warn()
	Game.ui.say("The grave answers. His heart is open.", 3)
## Between blows. Later in the fight one blow often runs straight into the next.
func rest():
	if chain > 0:
		chain -= 1
		cool = .12
	elif randf() < [.25, .25, .42, .60][phase]:
		chain = 1 if phase < 3 else randi_range(1, 2)
		cool = .15
	else:
		cool = randf_range(.6, 1.15) / (1.35 if phase == 3 else 1.)
func choose(d: float, py: float, W: float):
	var P := Game.P
	var o := ["roots", "slam", "roots"] if d > 9 else ["sweep", "slam", "roots" if phase > 1 else "sweep"]
	if Game.I.foes().size() < 1 and randf() < .16 and last != "summon":
		o.append_array(["summon", "summon"])
	var n: String = o.pick_random()
	if n == last:
		n = o.pick_random()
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
			w(1, x0, z0, 8.2, yw, T, 1.25, func(): Game.fx.play("heavy"); if Fx.inside(1, x0, z0, 8.2, yw, 1.25, P.position): P.hurt(DMG * hard, position, true))
		"slam":
			T = 1.2 * W * (.88 if phase == 3 else 1.)
			t = T
			var rr := minf(d, 9)
			var x := x0 + sin(py) * rr
			var z := z0 + cos(py) * rr
			yaw = py
			var open := not sealed()
			w(0, x, z, 3.1, 0, T, 1, func(): Game.fx.play("slam"); Game.I.shake(.6); Game.fx.burst(Vector3(x, Game.H(x, z) + .2, z), 36, "#b9a88a", 7, 1.2, .24, .9, 7); exposed = 2.7 if open and chain <= 0 else exposed; if Fx.inside(0, x, z, 3.1, 0, 1, P.position): P.hurt(DMG * hard * 1.15, Vector3(x, 0, z), true))
		"roots":
			T = 1.15 * W
			t = T
			Game.fx.play("root")
			var N := 3 if phase == 1 else 5
			for i in N:
				var q := py + (i - (N - 1) / 2.) * .42
				w(2, x0, z0, 19, q, T, .045, func(): root_line(i, x0, z0, q), "#7dff9a")
		"summon":
			T = 1.3
			t = T
			Game.fx.play("whisper")
func root_line(i: int, x: float, z: float, q: float):
	if i == 0:
		Game.fx.play("slam")
	for j in range(2, 13):
		Game.fx.erupt(x + sin(q) * j * 1.45, z + cos(q) * j * 1.45)
	if Fx.inside(2, x, z, 19, q, .045, Game.P.position):
		Game.P.hurt(DMG * hard * .8, Vector3(x, 0, z), true)
func leave():
	clear_warn()
	for o in seals:
		o.queue_free()
	for g in graves:
		g.queue_free()
	queue_free()
