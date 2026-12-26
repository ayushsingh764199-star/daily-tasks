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
func _init(k: String, tint := Color.WHITE):
	kind = k
	var m: Node3D = load("res://char/%s.scn" % k).instantiate()
	add_child(m)
	m.name = "Model"
	sk = m.get_node("Skeleton3D")
	mesh = sk.get_node("Mesh")
	mat = load("res://char/character.tres").duplicate()
	mat.set_shader_parameter("tint", tint)
	mesh.set_surface_override_material(0, mat)
	for i in sk.get_bone_count():
		bones[sk.get_bone_name(i)] = i
	if k not in ["morthael", "deer"]:
		if lib == null:
			lib = load("res://anim/people.res")
		ap = AnimationPlayer.new()
		m.add_child(ap)
		ap.root_node = NodePath("..")
		ap.add_animation_library("", lib)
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
	mat.set_shader_parameter("flash", v * (.3 if Game.I.cfg.calm else 1.))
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
