class_name Spider
## Eight long limbs that find their own footing. The big one plants each hand and steps over it; the small ones scuttle on a beat.
static func rest_(a: Actor) -> Dictionary: # where every joint is when she stands still
	if a.has_meta("limbs"):
		return a.get_meta("limbs")
	var o := {}
	for i in 4:
		for S in ["L", "R"]:
			var p := []
			for k in ["a", "b", "c"]:
				p.append(a.sk.get_bone_global_rest(a.bones["l%d%s%s" % [i, k, S]]).origin)
			o["%d%s" % [i, S]] = p
	a.set_meta("limbs", o)
	return o
static func quat(from: Vector3, to: Vector3) -> Quaternion:
	return Quaternion(from.normalized(), to.normalized()) if from.normalized().dot(to.normalized()) > -.999 else Quaternion(Vector3.FORWARD, PI)
## One limb: shoulder, elbow, wrist. "to" is where the wrist should be, "up" which way the elbow points.
static func limb(a: Actor, key: String, to: Vector3, up: Vector3, hand := Quaternion.IDENTITY):
	var p: Array = rest_(a)[key]
	var n := "l" + key[0]
	var S := key[1]
	var par := a.sk.get_bone_parent(a.bones[n + "a" + S])
	var B := a.sk.get_bone_global_pose(par)
	var R := a.sk.get_bone_global_rest(par)
	var s: Vector3 = B * (R.affine_inverse() * p[0])
	var l1: float = p[0].distance_to(p[1])
	var l2: float = p[1].distance_to(p[2])
	var v := to - s
	var d := clampf(v.length(), absf(l1 - l2) + .02, (l1 + l2) * .995)
	var u := v.normalized()
	var along := (l1 * l1 - l2 * l2 + d * d) / (2. * d)
	var bend := sqrt(maxf(0., l1 * l1 - along * along))
	var side := (up - u * up.dot(u)).normalized()
	var e := s + u * along + side * bend
	var w := s + u * d
	var qa := quat(p[1] - p[0], e - s)
	var qb := quat(p[2] - p[1], w - e)
	var qp := B.basis.get_rotation_quaternion()
	a.sk.set_bone_pose_rotation(a.bones[n + "a" + S], qp.inverse() * qa)
	a.sk.set_bone_pose_rotation(a.bones[n + "b" + S], qa.inverse() * qb)
	a.sk.set_bone_pose_rotation(a.bones[n + "c" + S], qb.inverse() * hand)
## The small ones. low: gathers itself; bite: the leap.
static func legs(a: Actor, st: Dictionary, sp: float, dt: float, low := 0., bite := 0.):
	st.ph = fmod(st.ph + dt * (3. + sp * 3.4) * clampf(sp * 3., 0., 1.), TAU * 8.)
	var tm := Time.get_ticks_msec() * .001 + a.get_instance_id() % 97
	var w := clampf(sp, 0., 1.)
	var q := func(n: String, e: Vector3): a.sk.set_bone_pose_rotation(a.bones[n], a.sk.get_bone_pose_rotation(a.bones[n]).slerp(Quaternion.from_euler(e), 1. - exp(-12. * dt)))
	q.call("chest", Vector3(.10 * sin(tm * 1.3) * (1. - w) - .35 * bite, 0, 0))
	q.call("head", Vector3(.15 * sin(tm * 2.1), .25 * sin(tm * .9) * (1. - w), .3 * sin(tm * .6)))
	q.call("ab", Vector3(.10 * sin(tm * 1.7) + .5 * low - .3 * bite, .06 * sin(st.ph), 0))
	var sink := .16 * low
	for i in 4:
		for S in ["L", "R"]:
			var key := "%d%s" % [i, S]
			var p: Array = rest_(a)[key]
			var x := 1. if S == "L" else -1.
			var f: float = st.ph + (PI if (i % 2 == 0) == (S == "L") else 0.) + i * .35
			var to: Vector3 = p[2] + Vector3(0, maxf(0., cos(f)) * .20 * w + sink, -sin(f) * .20 * w)
			if i == 0: # the front pair lifts before a leap, and reaches in it
				to += Vector3(-x * .10, .55, .10) * low + Vector3(0, .20, .30) * bite
			elif bite > 0.:
				to += Vector3(x * .10, .10, -.25) * bite
			limb(a, key, to, Vector3(x * .5, 1., 0))
	a.position.y = -.05 * low + .55 * sin(PI * clampf(bite, 0., 1.)) * minf(1., bite * 2.) + .02 * sin(tm * 3.)
## The big one: "feet" keeps the place of every hand in the world. up 0: she stands on the ground. up 1: she hangs from the roof at the height "roof".
static func climb(a: Actor, st: Dictionary, dt: float, up: float, roof: float, floor_: Callable, reach := {}):
	if not st.has("feet"):
		st.feet = {}
	var T := a.sk.global_transform
	var inv := T.affine_inverse()
	var k := T.basis.get_scale().x
	var moving := 0
	for f in st.feet.values():
		if f.t < 1.:
			moving += 1
	for i in 4:
		for S in ["L", "R"]:
			var key := "%d%s" % [i, S]
			var p: Array = rest_(a)[key]
			var x := 1. if S == "L" else -1.
			var want: Vector3 = T * Vector3(p[2].x * (1. - .12 * up), 0., p[2].z * (1. - .12 * up))
			want.y = floor_.call(want.x, want.z) + p[2].y * k if up < .5 else roof - p[2].y * k * .8
			if reach.has(key): # this hand does something else
				want = reach[key]
			if not st.feet.has(key):
				st.feet[key] = {"p": want, "a": want, "b": want, "t": 1.}
			var f: Dictionary = st.feet[key]
			var far: float = f.p.distance_to(want)
			if reach.has(key):
				f.p = f.p.lerp(want, 1. - exp(-16. * dt))
				f.t = 1.
			elif f.t >= 1.:
				if far > 6. * k:
					f.p = want
				elif far > .55 * k and (moving < 4 or far > 1.6 * k):
					f.a = f.p
					f.b = want + (want - f.p).limit_length(.45 * k) * .8
					f.b.y = want.y
					f.t = 0.
					moving += 1
			else:
				f.t = minf(1., f.t + dt * (6.5 + far * .8))
				f.b = f.b.lerp(want, minf(1., dt * 5.))
				f.p = f.a.lerp(f.b, smoothstep(0., 1., f.t)) + Vector3.UP * sin(f.t * PI) * .55 * k * (1. if up < .5 else -1.)
				if f.t >= 1. and st.get("loud"):
					Game.fx.play("hit", .5) if randf() < .25 else null
			var hand := Quaternion.IDENTITY if up < .5 and not reach.has(key) else Quaternion(Vector3.BACK, PI) if not reach.has(key) else Quaternion(Vector3.RIGHT, -.9)
			limb(a, key, inv * f.p, Vector3(x * .75, 1. if up < .5 else -.25, 0), hand)
