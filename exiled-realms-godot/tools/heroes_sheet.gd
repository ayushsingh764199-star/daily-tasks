extends SceneTree
## Every hero at the moment each blow lands. -- out.png [names] [yaw]
func _initialize(): go()
func go():
	var a := OS.get_cmdline_user_args(); var w := Node3D.new(); root.add_child(w); RenderingServer.global_shader_parameter_set("fill", .25)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(.20, .21, .24); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(.8, .85, 1); e.environment.ambient_light_energy = .65; e.environment.tonemap_mode = Environment.TONE_MAPPER_ACES; e.environment.tonemap_white = 6.; w.add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 35, 0); s.light_energy = 1.25; w.add_child(s)
	var names: Array = a[1].split(",") if a.size() > 1 else Heroes.ORDER.slice(1); var y := float(a[2]) if a.size() > 2 else .9
	var c := Camera3D.new(); w.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = names.size() * 2.35; c.position = Vector3(6.9, (names.size() - 1) * -1.175 + 1., 12); c.near = .1
	for j in names.size():
		var i := 0; var L := ["idle", "run", "a1", "a2", "a3", "heavy"]; for q in Heroes.skills(names[j]): L.append(q.id)
		for m in L:
			var k := Actor.new(names[j]); w.add_child(k); k.scale = Vector3.ONE * Heroes.size(names[j]); k.position = Vector3(i * 1.55, -j * 2.35, 0); k.rotation.y = y; Heroes.arm(k, names[j], j % 6)
			for g in k.gear: if g is Heroes.Float: g.position = g.at; g.set_process(false)
			if m == "idle": k.play(Heroes.anim(names[j], "HeavyIdle"), 0); k.ap.seek(.4, true)
			elif m == "run": k.play(Heroes.anim(names[j], "HeavyRunning"), 0); k.ap.seek(.22, true)
			else: var M: Dictionary = Heroes.moves(names[j], m); k.play(M.an, 0); k.ap.seek(M.from + M.hit[0] * M.sp + .02, true)
			k.ap.speed_scale = 0; k.flow.queue_free(); i += 1
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[0]); quit()
