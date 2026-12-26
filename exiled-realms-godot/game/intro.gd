class_name Intro extends Node3D
## The moving picture behind the start menu: the game's own land, people and Morthael, in short shots that fade into each other for as long as the menu is open.
const FADE := .9
var i := -1
var t := 0.
var len_ := 8.
var cast := []
var rider: Mount
var knight: Actor
var veil := 1. # how dark the picture is while it changes, read by the menu
var art := 1.  # how much of the painted title is showing
var god: Actor
var walk: Actor
func _ready():
	name = "Intro"
	Game.I.cine.tween_resource.duration = .01
	Game.I.cine.priority = 30
	Game.I.P.visible = false
	Game.I.horse.visible = false
	next()
func clear():
	for c in cast:
		if is_instance_valid(c):
			c.queue_free()
	cast = []
	rider = null
	knight = null
	god = null
	walk = null
func put(k: String, x: float, z: float, yaw: float, an := "", s := 1., arm := "") -> Actor:
	var a := Actor.new(k)
	add_child(a)
	a.position = Vector3(x, Game.H(x, z), z)
	a.rotation.y = yaw
	a.scale = Vector3.ONE * s
	if an != "":
		a.play(an, 0)
	if arm != "":
		a.arm(arm)
	a.reset_physics_interpolation()
	cast.append(a)
	return a
func next():
	clear()
	i = (i + 1) % 5 if i >= 0 else 0
	t = 0.
	len_ = [7.5, 8.5, 9., 8.5, 9.][i]
	match i:
		1: # over the roofs of Hearthcross at dawn
			pass
		2: # riding by the lake at sunset
			rider = Mount.new()
			add_child(rider)
			rider.ridden = true
			cast.append(rider)
			knight = put("kael2", 112, 40, 0., "", 1.075)
			knight.ap.stop()
		3: # alone on the forest road
			walk = put("kael2", 0, 0, PI, "HeavyWalking", 1.075, "w1")
		4: # he is waiting
			god = put("morthael", Game.AR.x, Game.AR.y - 5, 0., "", 1.45)
			put("kael2", Game.AR.x + 4.3, Game.AR.y + 6.6, PI, "HeavyIdle", 1.075, "w1")
	frame(0.)
	Game.I.land.follow(Game.I.cine.position, true)
func g(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, Game.H(x, z) + y, z)
func frame(dt: float):
	var k := t / len_
	var e := k * .75 + .25 * k * k * (3 - 2 * k)
	var c: PhantomCamera3D = Game.I.cine
	match i:
		0, 1:
			if i == 0:
				Game.I.look(0., 0., 0., 0.)
			else:
				Game.I.look(0., 0., 0., 0.)
			c.position = g(.6, 0, 27).lerp(g(-2.2, 0, 17.5), e) + Vector3.UP * lerpf(6.2, 3.0, e)
			c.look_at(g(-2.4, lerpf(2.7, 2.5, e), 2))
		2:
			Game.I.look(0., 0., .0, .12)
			var a := Vector2(118, 46).lerp(Vector2(143, 74), k)
			var d := (Vector2(150, 82) - Vector2(118, 46)).normalized()
			var yw := atan2(d.x, d.y)
			rider.position = g(a.x, 0, a.y)
			rider.yaw = yw
			rider.sp = 7.2
			rider.a.rotation.y = yw
			rider.legs(dt)
			knight.position = rider.position + Vector3.UP * (.66 + rider.a.position.y)
			knight.rotation.y = yw
			var b := .06 * sin(rider.ph * 2)
			knight.pose({"hips": [0, 0, 0], "chest": [.20 + b, 0, 0], "head": [-.12 - b, 0, 0], "thL": [-1.05, 0, .62], "thR": [-1.05, 0, -.62], "shL": [1.05, 0, -.10], "shR": [1.05, 0, .10], "ftL": [.1, 0, 0], "ftR": [.1, 0, 0], "uaL": [-.55 - b, 0, -.10], "uaR": [-.55 - b, 0, .10], "faL": [-.45, 0, 0], "faR": [-.45, 0, 0]}, .35 if dt > 0 else 1.)
			var side := Vector2(-d.y, d.x) * lerpf(5.4, 4.2, e) + d * lerpf(3.4, -1.2, e)
			var q := a - side if (a - side).distance_to(Vector2(206, 96)) > (a + side).distance_to(Vector2(206, 96)) else a + side
			c.position = g(q.x, 0, q.y) + Vector3.UP * 1.5
			c.look_at(rider.position + Vector3.UP * 1.75)
		3:
			Game.I.look(1., 0., 0., 0.)
			var z := -74. - t * 1.35
			walk.position = g(Game.road(z), 0, z)
			walk.rotation.y = atan2(Game.road(z - 1) - Game.road(z), -1.)
			var cz := z + lerpf(4.4, 3.2, e)
			c.position = g(Game.road(cz) + lerpf(1.7, 1.0, e), 0, cz) + Vector3.UP * lerpf(.8, 1.7, e)
			c.look_at(walk.position + Vector3(-.5, 1.5, -2.))
		4:
			Game.I.look(1., 1., 0., 0.)
			var s := Time.get_ticks_msec() * .001
			god.position.y = Game.H(god.position.x, god.position.z) + .1 + .12 * sin(s)
			god.pose({"chest": [.10 + .04 * sin(s * 1.1), .06 * sin(s * .6), 0], "head": [.24 + .05 * sin(s * .7), .16 * sin(s * .5), 0], "uaL": [-.45, 0, .3 + .05 * sin(s)], "uaR": [-.35, 0, -.3 - .05 * sin(s)], "faL": [-.25, 0, 0], "faR": [-.2, 0, 0], "haL": [.2, 0, 0], "haR": [.1, 0, 0], "hips": [0, 0, 0], "cp1": [.06 * sin(s), 0, .03], "cp2": [.1 * sin(s * 1.3), 0, 0]}, .08 if dt > 0 else 1.)
			c.position = g(Game.AR.x + lerpf(3.4, 2.4, e), 0, Game.AR.y + lerpf(13.2, 10.6, e)) + Vector3.UP * lerpf(.8, 1.3, e)
			c.look_at(Vector3(Game.AR.x - 3.4, Game.H(Game.AR.x, Game.AR.y) + 3.9, Game.AR.y - 5))
func tick(dt: float):
	t += dt
	frame(dt)
	var L := Game.life
	L.shine(0. if i < 3 else 1.)
	if i < 2: # the village goes about its morning
		for f in L.folk:
			if not f.has_meta("t0"):
				f.set_meta("t0", 1)
				f.a.play(f.job if f.job in ["w_sweep", "w_fold", "w_draw", "w_dig", "w_sell", "w_talk", "k_Sit_Floor_Idle"] else "w_stand", 0)
			var d: float = f.position.distance_to(Game.I.cine.position)
			f.a.visible = d < 46
			if d < 46:
				f.a.rotation.y = f.yaw
				f.a.step(dt, 1 if d < 24 else 3)
	art = 1. - smoothstep(len_ - 2.2, len_ - .4, t) if i == 0 else 0.
	veil = maxf(1. - smoothstep(0., FADE, t), smoothstep(len_ - FADE, len_, t)) if i > 0 else 0.
	if i == 0 and t >= len_: # the painting melts straight into the living village
		i = 1
		t = 0.
		len_ = 8.5
		art = 0.
	elif t >= len_:
		next()
	if i == 1 and t < FADE:
		veil = 0.
func stop():
	clear()
	Game.I.cine.priority = 0
	Game.I.P.visible = true
	for f in Game.life.folk:
		f.a.visible = true
	Game.I.intro = null
	queue_free()
