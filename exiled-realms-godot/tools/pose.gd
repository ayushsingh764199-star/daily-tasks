extends SceneTree
## People in given motions: pose.gd out.png who:motion:time[:weapon] ...
func _initialize(): go()
func go():
	var a := OS.get_cmdline_user_args(); var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#565b64"); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#aab4c4"); env.ambient_light_energy = .7; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 6.
	var we := WorldEnvironment.new(); we.environment = env; root.add_child(we); var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 35, 0); s.light_energy = 1.6; root.add_child(s); var n := a.size() - 1; var A = load("res://game/actor.gd")
	for i in n:
		var q := a[i + 1].split(":"); var k = A.new(q[0], Color.WHITE, false); root.add_child(k); k.position.x = (i - (n - 1) / 2.) * 1.7; k.rotation.y = .5
		if q[1] != "": k.play(q[1], 0); k.ap.seek(float(q[2]), true); k.ap.pause()
		if q.size() > 3: k.arm(q[3])
	var c := Camera3D.new(); c.keep_aspect = 0; c.fov = 72; root.add_child(c); c.position = Vector3(0, 1.5, 1.18 * n + .2); c.current = true; c.rotation_degrees.x = -4
	for q in 6: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[0]); quit()
