extends SceneTree
func _initialize(): go()
func go():
	var w := Node3D.new(); root.add_child(w); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(.2, .21, .24); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(.8, .85, 1); e.environment.ambient_light_energy = .65; e.environment.tonemap_mode = Environment.TONE_MAPPER_ACES; e.environment.tonemap_white = 6.; w.add_child(e)
	RenderingServer.global_shader_parameter_set("fill", .25); var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 35, 0); s.light_energy = 1.25; w.add_child(s); var c := Camera3D.new(); w.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 3.; c.position = Vector3(3.9, 1.2, 9)
	for i in 4: var a := Actor.new(["horse", "horse1", "horse2", "horse3"][i]); w.add_child(a); a.position.x = i * 2.6; a.rotation.y = .9
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("/tmp/s/horses.png"); quit()
