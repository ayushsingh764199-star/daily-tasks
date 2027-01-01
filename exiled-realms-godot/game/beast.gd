class_name Beast extends Node3D
## Animals. The walking is worked out in code, so one motion fits wolves, dogs, sheep, boars and deer.
var a: Actor
var kind := ""
var st := {"ph": 0., "g": 0.}
var yaw := 0.
var sp := 0.
var home := Vector3.ZERO
var to := Vector3.ZERO
var wait := 1.
var run := 0.
var r := .5
var hide := false
var hold := false # stands still
## b: bend of the head (0 up, 1 grazing), low: crouch before a leap, bite: the lunge itself
static func legs(a: Actor, s: Dictionary, sp: float, dt: float, b := 0., low := 0., bite := 0.):
	if a.kind == "threadling":
		Spider.legs(a, s, sp, dt, low, bite)
		return
	var dog := a.kind in ["wolf", "wolf2", "dog", "cwolf", "stalker", "croc", "abaddon", "hound", "scav", "fox", "leopard", "monkey", "lizard", "lioness", "jackal", "hare", "frog", "redfox"]
	s.ph = fmod(s.ph + dt * (2.8 + sp * (1.5 if dog else 1.9)) * clampf(sp * 3, 0, 1), TAU * 8)
	s.g = lerpf(s.g, b, minf(1, dt * 1.8))
	var ph: float = s.ph
	var rr := clampf((sp - 2.4) / 2.6, 0, 1)
	var w := clampf(sp, 0, 1)
	var A := lerpf(.38, .72, rr) * w
	var off := [0, .5, PI, PI + .5] if rr > .5 else [0, PI, PI * 1.5, PI * .5]
	var tm := Time.get_ticks_msec() * .001 + a.get_instance_id() % 97
	var L := {}
	var n := 0
	for q in [["fuR", "fmR", "fdR"], ["fuL", "fmL", "fdL"], ["buR", "bmR", "bdR"], ["buL", "bmL", "bdL"]]:
		var p: float = ph + off[n]
		var c := maxf(0, cos(p)) * w
		var f := n < 2
		L[q[0]] = [-sin(p) * A + (.55 * low if f else -.35 * low) - (.9 * bite if f else -.5 * bite), 0, 0]
		L[q[1]] = [(.9 if f else -.6) * c * A + (-.9 * low if f else .8 * low) + (.5 * bite if f else 0.), 0, 0]
		L[q[2]] = [(.7 if f else 1.3) * c * A + (.35 * low if f else -.6 * low), 0, 0]
		n += 1
	var g: float = s.g
	L["neck"] = [.03 * sin(ph * 2) * w + (1.05 if not dog else .85) * g + .35 * low + (.25 * rr if dog else 0.) - .30 * bite, .16 * sin(tm * .5) * (1 - g) * (1 - rr), 0]
	L["head"] = [.35 * g + .05 * sin(tm * 5) * g - .25 * low + .35 * bite, .14 * sin(tm * .7) * (1 - rr), 0]
	L["chest"] = [.05 * sin(ph) * rr + .10 * low, .03 * sin(ph) * w, 0]
	L["tail"] = [.25 * rr - .2 * low, (.5 if a.kind == "dog" else .16) * sin(tm * (9. if a.kind == "dog" else 2.)), 0]
	a.pose(L, 1 - exp(-13 * dt))
	a.position.y = .06 * absf(sin(ph)) * rr - .10 * low + .22 * sin(PI * clampf(bite, 0, 1)) * bite
func setup(k: String, p: Vector3, s := 1.) -> Beast:
	kind = k
	position = Vector3(p.x, Game.H(p.x, p.z), p.z)
	home = position
	to = position
	yaw = randf() * TAU
	a = Actor.new(k)
	a.scale = Vector3.ONE * s
	add_child(a)
	wait = randf() * 6
	return self
func tick(dt: float):
	if hide:
		a.visible = false
		return
	var P := Game.P
	var d := position.distance_to(P.position)
	a.visible = d < 62
	if d > 80:
		return
	a.shadow(d < 22)
	var scare := 2.2 if kind == "sheep" else 8. if not P.crouch else 3.
	if d < scare and P.speed > .4 and run <= 0 and not hold and kind != "dog" and kind != "camel":
		var q := atan2(position.x - P.position.x, position.z - P.position.z) + randf_range(-.5, .5)
		to = position + Vector3(sin(q), 0, cos(q)) * (6 if kind == "sheep" else 18)
		run = 1.6 if kind == "sheep" else 3.
		wait = 0
	run = maxf(0, run - dt)
	var l := Vector2(to.x - position.x, to.z - position.z).length()
	var want := 0.
	if hold or wait > 0:
		wait -= dt
	elif l < .8:
		wait = randf_range(3, 11)
		to = home + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)) if kind == "sheep" else home + Vector3(randf_range(-14, 14), 0, randf_range(-14, 14))
	else:
		want = (3.2 if kind == "sheep" else 7.) if run > 0 else .8 if kind == "sheep" else 1.2
		yaw += angle_difference(yaw, atan2(to.x - position.x, to.z - position.z)) * minf(1, dt * (6. if run > 0 else 1.8))
	go(want, dt)
	legs(a, st, sp, dt, 1. if wait > 1.4 and not hold else 0.)
func go(want: float, dt: float):
	sp = lerpf(sp, want, minf(1, dt * 4))
	var o := position
	position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
	if Game.wet(position.x, position.z) > .3:
		position = o
		to = home
	Game.I.push_out(self, .45)
	if sp > .5 and position.distance_to(o) < sp * dt * .3 and run <= 0:
		to = home
		wait = 1
	position.y = Game.H(position.x, position.z)
	a.rotation.y = yaw
## Walks with the hero.
func follow(dt: float, P: Node3D = Game.P):
	var d := position.distance_to(P.position)
	a.visible = true
	if d > 2.4:
		yaw += angle_difference(yaw, atan2(P.position.x - position.x, P.position.z - position.z)) * minf(1, dt * 6)
	go(0. if d < 2.4 else minf(12, 1.4 + d * .9), dt)
	legs(a, st, sp, dt)
