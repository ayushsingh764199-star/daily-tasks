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
var after: Node3D # whom he follows, if it is not the hero of this phone
var ambush := false
var guard := false
var soul := []
var talking := false # in a conversation with the hero
var speaks := true
var chat := -30. # seconds left with a neighbour, then a rest until the next one
var mate: Folk
var word := ""
var word_t := 0.
var seen := -20.
var door := Vector3.ZERO
var roam := false
var kid := false
var mob := false
var off := false
var was := Vector3.ZERO
var inside := false
var lost := 0.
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
	soul = o.get("soul", [])
	story = o.get("story", false)
	mob = o.get("crowd", false)
	roam = o.get("walk", false)
	kid = o.get("kid", false)
	a = Actor.new(kind, o.get("tint", Color.WHITE), not mob)
	if mob:
		a.crowd()
		a.play("w_stand", 0, randf_range(.85, 1.1))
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
	if mob:
		town(dt, d)
		return
	if d >= 58:
		return
	a.shadow(d < (24. if Power.now().far > .7 else 12.))
	if talking:
		stand_talk(dt)
		if mob:
			a.step(dt, 1)
		return
	if id == "deer":
		deer(d, dt)
		return
	if follow:
		if Game.I.party.guest(): # the host leads him
			return
		var L: Node3D = after if is_instance_valid(after) else P
		d = position.distance_to(L.position)
		go(L.position, dt, d, 2.6, minf(5, 1.6 + d * .6))
		a.play("w_stand" if sp < .3 else "LightWalking" if sp < 2.4 else "LightRunning", .2, 1. if sp < .3 else sp / (1.4 if sp < 2.4 else 4.2))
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
		a.play(("w_carry" if job == "w_carry" else "LightWalking") if sp > .25 else ("w_sell" if job == "w_carry" else "w_stand"), .25, maxf(.4, sp / 1.3) if sp > .25 else 1.)
	elif job.begins_with("k_Sit"):
		a.play(job, .3)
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
## Stop, turn round and give the hero your full attention.
func stand_talk(dt: float):
	sp = lerpf(sp, 0, minf(1, dt * 9))
	face(Game.P.position, dt, 6)
	a.visible = true
	a.play("w_talk" if speaks else "w_stand", .35)
	position.y = Game.H(position.x, position.z)
	a.rotation.y = yaw
func hail(o: Folk, t: float, w: String, late: float):
	mate = o
	chat = t
	word = w
	word_t = late
## One of the fifty: does a job, walks the lanes, goes home at night and runs when the bell rings.
func town(dt: float, d: float):
	var L := Game.life
	var far := position.distance_to(Game.I.cam.global_position)
	var late: bool = L.n > .25 + .5 * float(get_meta("late", .5)) and get_meta("late", .5) > .22
	var shelter: bool = (L.alarm or late or off) and not guard
	if inside:
		a.visible = false
		if not shelter and randf() < dt * .4:
			inside = false
			position = Vector3(door.x, 0, door.z)
			to = home
			reset_physics_interpolation()
		else:
			return
	a.visible = far < 52
	if far >= 90 and not shelter:
		return
	a.shadow(far < (16. if Power.now().far > .7 else 9.))
	var P := Game.P
	if shelter:
		var q := Vector2(door.x - position.x, door.z - position.z).length()
		lost += dt
		if q < 1.1 or off or lost > 25 or far > 60:
			inside = true
			lost = 0
			sp = 0
			return
		go(door, dt, q, .8, 4.4 if L.alarm else 1.5)
		a.play("LightRunning" if sp > 2.4 else "LightWalking", .2, maxf(.5, sp / (4.2 if sp > 2.4 else 1.4)))
	elif chat > 0 and is_instance_valid(mate):
		chat -= dt
		word_t -= dt
		if word_t <= 0 and word != "":
			Game.ui.hail(self, word)
			word = ""
		sp = lerpf(sp, 0, minf(1, dt * 8))
		if sp > .3:
			position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
		face(mate.position, dt, 5)
		a.play("w_talk" if fmod(chat + float(get_meta("late", 0.)) * 3., 3.) < 1.6 else "w_stand", .4)
		if chat <= 0:
			chat = -1
	elif roam:
		lost = 0
		chat = maxf(-31., chat - dt)
		seen -= dt
		# somebody walks up to them: they stop and nod
		if not kid and d < 2.7 and seen < -20. and Game.I.state == "play" and P.speed < 3. and not P.mounted:
			seen = 3.2
			Game.ui.hail(self, "Good day, sir knight." if Game.S.get("known", {}).get(soul[1] if soul.size() else "", 0) == 0 else "Good to see you again.")
		if kid and d < 9 and d > 2.4 and Game.I.state == "play" and Game.P.speed > .5 and not Game.P.mounted:
			go(P.position, dt, d, 2.2, 3.6)
		elif seen > 0:
			sp = lerpf(sp, 0, minf(1, dt * 7))
			face(P.position, dt, 5)
		elif wait > 0:
			wait -= dt
			sp = lerpf(sp, 0, minf(1, dt * 6))
		else:
			var q := Vector2(to.x - position.x, to.z - position.z).length()
			if q < .8 or to == home and q < 2:
				var o := was
				was = to
				to = L.next_node(position, o)
				wait = randf_range(0, .4) if kid else randf_range(.5, 5)
			else:
				var o := position
				go(to, dt, q, .5, 3.4 if kid else 1.3)
				if sp > .5 and position.distance_to(o) < sp * dt * .25:
					ph += dt
					if ph > .6:
						ph = 0
						to = L.next_node(position, was)
		if sp > .25:
			a.play("w_carry" if job == "w_carry" else "LightRunning" if sp > 2.4 else "LightWalking", .25, sp / (4.2 if sp > 2.4 else 1.3))
		else:
			if d < 2.6:
				face(P.position, dt, 3)
			a.play("w_talk" if d < 2.6 else "w_stand", .3)
	else:
		lost = 0
		var q := Vector2(home.x - position.x, home.z - position.z).length()
		if q > .9:
			go(home, dt, q, .5, 1.4)
			a.play("LightWalking", .25, maxf(.4, sp / 1.3))
		elif guard and L.alarm:
			sp = 0
			yaw += angle_difference(yaw, PI) * minf(1, dt * 4)
			a.play("k_Block", .25)
		else:
			sp = 0
			var near := d < 2.4
			if near and job != "k_Sit_Floor_Idle":
				face(P.position, dt, 3)
			else:
				yaw += angle_difference(yaw, y0) * minf(1, dt * 2)
			a.play("w_talk" if near and job != "k_Sit_Floor_Idle" else job, .3)
	position.y = Game.H(position.x, position.z)
	a.rotation.y = yaw
	if a.visible:
		a.step(dt, 1 if far < 14 else 2 if far < 26 else 4)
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
		to = Vector3(position.x + sin(q) * 17, 0, position.z + cos(q) * 17)
		run = 3
		wait = 0
	run = maxf(0, run - dt)
	var l := Vector2(to.x - position.x, to.z - position.z).length()
	var want := 0.
	if wait > 0:
		wait -= dt
	elif l < 1:
		wait = randf_range(3, 9)
		to = Vector3(home.x + randf_range(-11, 11), 0, home.z + randf_range(-11, 11))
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
