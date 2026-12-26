class_name Flow extends SkeletonModifier3D
## Makes one motion run into the next. When the motion changes, the difference between the old and the new pose fades away
## instead of the pose jumping. On top of that: leaning into speed, twisting at the waist, looking at things, and taking a hit.
const N := ["hips", "chest", "head", "uaL", "faL", "haL", "uaR", "faR", "haR", "thL", "shL", "ftL", "thR", "shR", "ftR"]
var ids := []
var out: Array[Quaternion] = []
var off: Array[Quaternion] = []
var hip := Vector3.ZERO # where the hips were
var hoff := Vector3.ZERO
var wait := 0. # a change is due, over this many seconds
var t := 1.
var T := 1.
var ready_ := false
var pitch := 0. # lean forward
var twist := 0. # legs turn one way, chest stays
var look := Vector2.ZERO # head: turn, nod
var hit := Vector3.ZERO # how far the body is thrown by a blow
var hv := Vector3.ZERO
var sway := 0. # breathing
var jaw := 0. # how loud this one is speaking: the head goes with the words
var nod := 0.
var level := 0. # people who stand and talk hold their heads up
var lev := 0.
func _ready():
	var s := get_skeleton()
	for n in N:
		ids.append(s.find_bone(n))
		out.append(Quaternion.IDENTITY)
		off.append(Quaternion.IDENTITY)
func start(s: float):
	wait = maxf(.04, s)
func blow(v: Vector3): # v: push direction in the body's own space
	hv += v
func _process_modification_with_delta(dt: float):
	var s := get_skeleton()
	if s == null or ids.is_empty() or ids[0] < 0:
		return
	hv += (-hit * 190. - hv * 17.) * minf(dt, .03)
	hit += hv * minf(dt, .03)
	var p := s.get_bone_pose_position(ids[0])
	if wait > 0 and ready_:
		T = wait
		t = 0.
		hoff = hip - p
		for i in 15:
			var q := out[i] * s.get_bone_pose_rotation(ids[i]).inverse()
			off[i] = q if q.w >= 0 else -q
	wait = 0.
	var k := 0.
	if t < T:
		t += dt
		var u := clampf(1. - t / T, 0, 1)
		k = u * u * u * (u * (u * 6. - 15.) + 10.)
	var base := []
	for i in 15:
		var q := s.get_bone_pose_rotation(ids[i])
		if k > .001:
			q = Quaternion.IDENTITY.slerp(off[i], k) * q
		out[i] = q
		base.append(q)
	hip = p + hoff * k
	ready_ = true
	var bend := hit.length_squared() > .00001
	if absf(twist) > .01:
		base[0] = Quaternion(Vector3.UP, twist) * base[0]
		base[1] = base[0].inverse() * Quaternion(Vector3.UP, -twist * .85) * base[0] * base[1]
	if absf(pitch) > .004:
		base[1] = Quaternion(Vector3.RIGHT, pitch) * base[1]
		base[2] = Quaternion(Vector3.RIGHT, -pitch * .7) * base[2]
	if bend:
		var h := hit.limit_length(.9)
		base[1] = Quaternion.from_euler(Vector3(h.z, h.y, -h.x)) * base[1]
		base[2] = Quaternion.from_euler(Vector3(h.z * .8, h.y * .6, -h.x * .8)) * base[2]
	if look.length_squared() > .0004:
		base[1] = Quaternion(Vector3.UP, look.x * .25) * base[1]
		base[2] = Quaternion.from_euler(Vector3(-look.y, look.x * .75, 0)) * base[2]
	lev = move_toward(lev, level, dt * 2.2)
	if lev > .01:
		var up: Quaternion = base[0] * base[1]
		var G: Quaternion = (up * base[2]).normalized()
		var f := G * Vector3.BACK
		base[2] = up.inverse() * G.slerp(Quaternion(Vector3.UP, atan2(f.x, f.z) * .6), lev)
	nod = lerpf(nod, jaw, minf(1, dt * 7))
	if nod > .02:
		base[2] = Quaternion.from_euler(Vector3(nod * .10, sin(Time.get_ticks_msec() * .0021) * nod * .07, 0)) * base[2]
	for i in 15:
		s.set_bone_pose_rotation(ids[i], base[i])
	s.set_bone_pose_position(ids[0], hip)
