extends SceneTree
# look.gd <who> <out.png>: a character from the front, side, back and close up, in neutral light
func _initialize(): go()
func go():
	var a := OS.get_cmdline_user_args(); var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#454a52"); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#aab4c4"); env.ambient_light_energy = .5; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 6.
	var we := WorldEnvironment.new(); we.environment = env; root.add_child(we); var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 35, 0); s.light_energy = 1.3; root.add_child(s)
	var i := 0; var hgt := 1.95 if a.size() < 3 else float(a[2])
	for yaw in [0., PI * .5, PI, -.6]:
		var n: Node3D = load("res://char/%s.scn" % a[0]).instantiate(); n.position.x = i * hgt * .46; n.rotation.y = yaw; root.add_child(n); i += 1
	var c := Camera3D.new(); c.fov = 22; root.add_child(c); c.position = Vector3(hgt * .69, hgt * .58, hgt * 2.9); c.look_at(Vector3(hgt * .69, hgt * .49, 0)); c.current = true
	for q in 8: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[1])
	c.position = Vector3(.0, hgt * .92, hgt * .75); c.look_at(Vector3(0, hgt * .87, 0)); for q in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[1].replace(".png", "_h.png")); quit()
