class_name Folk extends Node3D
## People of the realm: story characters who talk, villagers at work, and deer.
var id := ""
var a: Actor
var job := "w_talk"
var path := []
var yaw := 0.
var y0 := 0.
var line := ""
var r := .4
var i := 1
var wait := 0.
var sp := 0.
var hide := false
var story := false
var ph := 0.
var g := 0.
var home := Vector3.ZERO
var to := Vector3.ZERO
var run := 0.
var clang := 0.
var follow := false
var ambush := false
func setup(kind: String, x: float, z: float, yw: float, o := {}) -> Folk:
	id = kind
	position = Vector3(x, Game.H(x, z), z)
	home = position
	to = position
	yaw = yw
	y0 = yw
	job = o.get("job", "w_talk")
	path = o.get("path", [])
	line = o.get("line", "")
	story = o.get("story", false)
	a = Actor.new(kind, o.get("tint", Color.WHITE))
	a.scale = Vector3.ONE * o.get("s", 1.)
	add_child(a)
	var wood: Material = load("res://mat/wood.tres")
	var add := func(bone: String, m: Mesh, p: Vector3, rx := 0.):
		var n := MeshInstance3D.new()
		n.mesh = m
		n.material_override = wood
		n.position = p
		n.rotation.x = rx
		a.hold(bone, n)
	if job in ["w_sweep", "w_dig"]:
		var c := CylinderMesh.new()
		c.top_radius = .018
		c.bottom_radius = .018
		c.height = 1.45
		add.call("haR", c, Vector3(.05, -.10, .10), -.5)
		var e := CylinderMesh.new()
		e.top_radius = .03
		e.bottom_radius = .14 if job == "w_sweep" else .11
		e.height = .32 if job == "w_sweep" else .05
		add.call("haR", e, Vector3(.05, -.76, .46), -.5)
	if job == "w_carry":
		var b := BoxMesh.new()
		b.size = Vector3(.52, .36, .38)
		add.call("chest", b, Vector3(0, .08, .46))
	return self
func face(p: Vector3, dt: float, k := 4.):
	yaw += angle_difference(yaw, atan2(p.x - position.x, p.z - position.z)) * minf(1, dt * k)
func tick(dt: float):
	if hide:
		a.visible = false
		return
	var P := Game.P
	var d := position.distance_to(P.position)
	a.visible = d < 58
	if d >= 58:
		return
	a.shadow(d < 24)
	if id == "deer":
		deer(d, dt)
		return
	if follow:
		go(P.position, dt, d, 2.6, minf(5, 1.6 + d * .6))
		a.play("k_Unarmed_Idle" if sp < .3 else "LightWalking" if sp < 2.4 else "LightRunning", .2, 1. if sp < .3 else sp / (1.4 if sp < 2.4 else 4.2))
	elif not path.is_empty() and d > 2.2:
		var p := Vector3(path[i][0], 0, path[i][1])
		if wait > 0:
			wait -= dt
			sp = lerpf(sp, 0, minf(1, dt * 6))
		else:
			go(p, dt, Vector2(p.x - position.x, p.z - position.z).length(), .5, 1.25)
			if Vector2(p.x - position.x, p.z - position.z).length() < .6:
				i = (i + 1) % path.size()
				wait = randf_range(.6, 2.4)
		a.play(("w_carry" if job == "w_carry" else "LightWalking") if sp > .25 else ("w_sell" if job == "w_carry" else "k_Unarmed_Idle"), .25, maxf(.4, sp / 1.3) if sp > .25 else 1.)
	else:
		var near := d < (4.5 if story and job != "w_hammer" else 2.4)
		if near:
			face(P.position, dt, 3)
		else:
			yaw += angle_difference(yaw, y0) * minf(1, dt * 2)
		a.play("w_talk" if near or not path.is_empty() else job, .3)
		if job == "w_hammer" and not near:
			clang += dt
			if clang > 1.5:
				clang = 0
				if d < 22:
					Game.fx.play("anvil")
					Game.fx.burst(a.at("haR", Vector3(0, 0, .4)), 10, "#ffb347", 2.4, 1.2, .05, .5)
	position.y = Game.H(position.x, position.z)
	a.rotation.y = yaw
func go(p: Vector3, dt: float, d: float, near: float, v: float):
	sp = lerpf(sp, v if d > near else 0., minf(1, dt * 5))
	if d > near:
		face(p, dt, 5)
	position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
	Game.I.push_out(self, .35)
func deer(d: float, dt: float):
	var P := Game.P
	if d < (2.6 if P.crouch else 8.) and P.speed > .4 and sp < 4:
		var q := atan2(position.x - P.position.x, position.z - P.position.z) + randf_range(-.5, .5)
		to = Vector3(clampf(position.x + sin(q) * 17, -52, 52), 0, clampf(position.z + cos(q) * 17, -46, 40))
		run = 3
		wait = 0
	run = maxf(0, run - dt)
	var l := Vector2(to.x - position.x, to.z - position.z).length()
	var want := 0.
	if wait > 0:
		wait -= dt
	elif l < 1:
		wait = randf_range(3, 9)
		to = Vector3(clampf(home.x + randf_range(-11, 11), -52, 52), 0, clampf(home.z + randf_range(-11, 11), -44, 38))
	else:
		want = 6.5 if run > 0 else 1.1
		face(to, dt, 5. if run > 0 else 1.6)
	sp = lerpf(sp, want, minf(1, dt * 4))
	var o := position
	position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
	Game.I.push_out(self, .6)
	if sp > .5 and position.distance_to(o) < sp * dt * .3 and run <= 0:
		to = home
		wait = 1
	position.y = Game.H(position.x, position.z)
	a.rotation.y = yaw
	ph += dt * (2.6 + sp * 1.25)
	var rr := clampf((sp - 2) / 3, 0, 1)
	var w := clampf(sp, 0, 1)
	var A := lerpf(.36, .62, rr) * w
	var off := [0, .5, PI, PI + .5] if rr > .5 else [0, PI, PI * 1.5, PI * .5]
	var L := {}
	g += ((1. if wait > 1.2 else 0.) - g) * minf(1, dt * 1.6)
	var tm := Time.get_ticks_msec() * .001
	var n := 0
	for b in [["fuR", "fmR", "fdR"], ["fuL", "fmL", "fdL"], ["buR", "bmR", "bdR"], ["buL", "bmL", "bdL"]]:
		var p: float = ph + off[n]
		var c := maxf(0, cos(p)) * w
		L[b[0]] = [-sin(p) * A, 0, 0]
		L[b[1]] = [(.9 if n < 2 else -.5) * c * A, 0, 0]
		L[b[2]] = [(.8 if n < 2 else 1.5) * c * A, 0, 0]
		n += 1
	L["neck"] = [.03 * sin(ph * 2) * w + 1.05 * g, .12 * sin(tm * .5 + home.x) * (1 - g), 0]
	L["head"] = [.42 * g + .05 * sin(tm * 5) * g, .10 * sin(tm * .7), 0]
	a.pose(L, 1 - exp(-12 * dt))
	a.position.y = .05 * absf(sin(ph)) * rr
