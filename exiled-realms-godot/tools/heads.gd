extends Node3D
# close-ups of faces: godot res://tools/heads.tscn -- out.png name,name open
func _ready():
	var a := OS.get_cmdline_user_args(); var l := a[1].split(","); var o := float(a[2]) if a.size() > 2 else 0.
	RenderingServer.global_shader_parameter_set("fill", .25)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(.3, .32, .36); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(.8, .85, 1); e.environment.ambient_light_energy = .7; add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-35, 35, 0); s.light_energy = 1.5; add_child(s)
	var c := Camera3D.new(); add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = .36 if a.size() > 4 else .72; c.position = Vector3((l.size() - 1) * (.1 if a.size() > 4 else .2), 0, 5); c.near = .1
	for i in l.size():
		for j in 2:
			var k: Node3D = load("res://char/%s.scn" % l[i]).instantiate(); var sk: Skeleton3D = k.get_node("Skeleton3D"); var m: MeshInstance3D = sk.get_node("Mesh"); add_child(k); var y := sk.get_bone_global_rest(sk.find_bone("head")).origin.y; var z := 1.
			k.scale = Vector3.ONE * z; k.rotation.y = -.7 * j; k.position = Vector3(i * (.2 if a.size() > 4 else .4) + (j * 1.6 - .6 if l[0] == "morthael" else 0.), (.05 if a.size() > 4 else .16) - (0 if l[0] == "morthael" else j) * .18 * (1 if a.size() > 4 else 2) - (y + (.0 if z < 1 else .06)) * z, 0)
			for q in m.mesh.get_surface_count(): m.get_surface_override_material(q).set_shader_parameter("talk", Vector4(0, -1, .25, o)); if a.size() > 3: m.get_surface_override_material(q).set_shader_parameter("lips", Vector2(float(a[3].split(",")[i]), .155) if q > 0 else (Vector4(3.463, .45, 3.35, .16) if l[i] == "morthael" else Vector4(float(a[3].split(",")[i]) - .022, .155, 1.45, .085)))
	if l[0] == "morthael": c.size = 2.2; c.position = Vector3(.2, .3, 8)
	for i in 5: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(a[0]); get_tree().quit()
