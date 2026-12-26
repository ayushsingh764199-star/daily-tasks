class_name Actor extends Node3D
## A person or creature: model, motions (Cat's template + KayKit, fitted to our skeleton) and a cloak that swings by itself.
var ap: AnimationPlayer
var sk: Skeleton3D
var mesh: MeshInstance3D
var mat: ShaderMaterial
var cur := ""
var bones := {}
var kind := ""
var springs: SpringBoneSimulator3D
static var lib: AnimationLibrary
var mats := []
var acc := 0.
var skip := 0
var armed: Node3D
func _init(k: String, tint := Color.WHITE, cloak := true):
	kind = k
	var m: Node3D = load("res://char/%s.scn" % k).instantiate()
	add_child(m)
	m.name = "Model"
	sk = m.get_node("Skeleton3D")
	mesh = sk.get_node("Mesh")
	for i in mesh.mesh.get_surface_count():
		var q: ShaderMaterial = mesh.get_surface_override_material(i).duplicate()
		if i == 0:
			q.set_shader_parameter("tint", tint)
			mat = q
		mesh.set_surface_override_material(i, q)
		mats.append(q)
	for i in sk.get_bone_count():
		bones[sk.get_bone_name(i)] = i
	if k not in ["morthael", "deer", "horse", "wolf", "wolf2", "dog", "sheep", "boar"]:
		if lib == null:
			lib = load("res://anim/people.res")
			stand("w_stand", {"uaL": Vector3(.04, 0, .05), "uaR": Vector3(.04, 0, -.05), "faL": Vector3(-.10, 0, 0), "faR": Vector3(-.10, 0, 0)}, {"chest": Vector3(.022, .05, .012), "head": Vector3(.03, .30, .02), "hips": Vector3(0, .02, .014), "uaL": Vector3(.03, 0, .015), "uaR": Vector3(.03, 0, -.015), "thL": Vector3(0, 0, -.014), "thR": Vector3(0, 0, -.014)})
			stand("w_fold", {"uaL": Vector3(-.42, 0, -.10), "uaR": Vector3(-.42, 0, .10), "faL": Vector3(-1.35, 0, -.75), "faR": Vector3(-1.45, 0, .75), "chest": Vector3(-.03, 0, 0)}, {"chest": Vector3(.02, .04, .01), "head": Vector3(.03, .34, .02), "hips": Vector3(0, .02, .012)})
			stand("w_mourn", {"uaL": Vector3(-.30, 0, -.06), "faL": Vector3(-1.1, 0, -.55), "uaR": Vector3(-.10, 0, -.10), "faR": Vector3(-.25, 0, 0), "chest": Vector3(.10, 0, 0), "head": Vector3(.22, 0, .10)}, {"chest": Vector3(.03, .05, .02), "head": Vector3(.05, .14, .05), "hips": Vector3(0, .02, .014)})
		ap = AnimationPlayer.new()
		m.add_child(ap)
		ap.root_node = NodePath("..")
		ap.add_animation_library("", lib)
		if not cloak:
			return
		springs = SpringBoneSimulator3D.new()
		sk.add_child(springs)
		springs.setting_count = 2
		for i in 2:
			springs.set_root_bone_name(i, ["cp1", "sk"][i])
			springs.set_end_bone_name(i, ["cp2", "sk"][i])
			springs.set_extend_end_bone(i, true)
			springs.set_end_bone_length(i, [.75, .5][i])
			springs.set_end_bone_direction(i, SkeletonModifier3D.BONE_DIRECTION_FROM_PARENT if i == 0 else SkeletonModifier3D.BONE_DIRECTION_MINUS_Y)
			springs.set_stiffness(i, [1.6, 2.6][i])
			springs.set_drag(i, [.42, .5][i])
			springs.set_gravity(i, [3.4, 2.6][i])
			springs.set_gravity_direction(i, Vector3.DOWN)
## A quiet standing motion: a resting pose, plus slow breathing and looking about.
static func stand(n: String, base: Dictionary, sway: Dictionary):
	if lib.has_animation(n):
		return
	var m := Animation.new()
	m.length = 9.
	m.loop_mode = Animation.LOOP_LINEAR
	for b in ["hips", "chest", "head", "uaL", "faL", "haL", "uaR", "faR", "haR", "thL", "shL", "thR", "shR", "ftL", "ftR"]:
		var t := m.add_track(Animation.TYPE_ROTATION_3D)
		m.track_set_path(t, "Skeleton3D:" + b)
		var o: Vector3 = base.get(b, Vector3.ZERO)
		var w: Vector3 = sway.get(b, Vector3.ZERO)
		for i in 19:
			var q := i / 18. * TAU
			m.rotation_track_insert_key(t, i * .5, Quaternion.from_euler(o + Vector3(w.x * sin(q * 2.), w.y * (sin(q) * .7 + .5 * sin(q * 3. + 1.) - .5 * sin(1.)), w.z * sin(q + .6))))
	lib.add_animation(n, m)
func play(n: String, blend := .18, speed := 1.0, from := 0.0, again := false):
	if cur == n and not again:
		ap.speed_scale = speed
		return
	cur = n
	ap.speed_scale = speed
	if again and ap.current_animation == n:
		ap.stop(true)
	ap.play(n, blend)
	if from > 0:
		ap.seek(from)
func shadow(on: bool):
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func flash(v: float):
	for q in mats:
		q.set_shader_parameter("flash", v * (.3 if Game.I.cfg.calm else 1.))
## Far away people move their joints less often. Nobody can see it, and the phone stays cool.
func crowd():
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
func step(dt: float, every: int):
	acc += dt
	skip += 1
	if skip >= every:
		ap.advance(acc)
		acc = 0
		skip = 0
## Put a weapon in the right hand, or take it away with "".
func arm(k: String):
	if armed:
		armed.queue_free()
		armed = null
	if k != "":
		var n: Node3D = load("res://char/%s.scn" % k).instantiate()
		n.position = Vector3(.007, -.085, .034)
		armed = hold("haR", n)
func at(bone: String, off := Vector3.ZERO) -> Vector3:
	return sk.global_transform * (sk.get_bone_global_pose(bones[bone]) * off)
func hold(bone: String, n: Node3D) -> BoneAttachment3D:
	var b := BoneAttachment3D.new()
	b.bone_name = bone
	sk.add_child(b)
	b.add_child(n)
	return b
## For Morthael and the deer: turn bones toward a pose worked out in code.
func pose(p: Dictionary, k: float):
	for n in bones:
		var e = p.get(n)
		sk.set_bone_pose_rotation(bones[n], sk.get_bone_pose_rotation(bones[n]).slerp(Quaternion(Basis.from_euler(Vector3(e[0], e[1], e[2]), EULER_ORDER_YXZ)) if e else Quaternion.IDENTITY, k))
