extends SceneTree
## Every hero in every tier of armour and with every blade. -- out.png [heroes] [yaw]
func _initialize(): go()
func go():
	var a := OS.get_cmdline_user_args(); var w := Node3D.new(); root.add_child(w); RenderingServer.global_shader_parameter_set("fill", .25)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(.20, .21, .24); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(.6, .66, .8); e.environment.ambient_light_energy = .7; w.add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 35, 0); s.light_energy = 1.25; w.add_child(s)
	var names: Array = a[1].split(",") if a.size() > 1 else Heroes.ORDER; var y := float(a[2]) if a.size() > 2 else .5
	var c := Camera3D.new(); w.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = names.size() * 2.5; c.position = Vector3(5.2, (names.size() - 1) * -1.25 + 1., 12); c.near = .1
	Game.S = {"weapon": 1, "hero": "kael"}
	for j in names.size():
		for t in 7:
			var k := Actor.new(Heroes.model(names[j], 2)); w.add_child(k); k.scale = Vector3.ONE * Heroes.size(names[j]); k.position = Vector3(t * 1.75, -j * 2.5, 0); k.rotation.y = y; Heroes.arm(k, names[j], maxi(0, t - 1))
			for g in k.gear: if g is Heroes.Float: g.position = g.at; g.set_process(false)
			var n := 0; for i in 5: n = n * 7 + t
			Gear.paint(k, n); k.play(Heroes.anim(names[j], "HeavyIdle"), 0); k.ap.seek(.4, true); k.ap.speed_scale = 0; k.flow.queue_free()
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[0]); quit()
