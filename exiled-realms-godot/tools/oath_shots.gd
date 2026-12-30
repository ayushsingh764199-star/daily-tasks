extends SceneTree
## Pictures of the hero quests: every memory, and the things you find. -- dir hero,hero [films|world]
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var a := OS.get_cmdline_user_args(); var o := a[0]; RenderingServer.render_loop_enabled = false # needs --fixed-fps 60: nothing is drawn while it waits
	var what := a[2] if a.size() > 2 else "films"
	for h in a[1].split(","):
		var q := Oaths.of(h); var c: Array = Oaths.STAGE[q.id]; var s = g.FRESH.duplicate(true); s.step = g.at("ch09_0"); s.level = 60; s.weapon = 2; s.armour = 2; s.hero = h; s.pos = [c[0], c[1]]; s.time = 11.; g.begin(s); for i in 40: await process_frame
		if what == "films":
			var f = Film.run(Oaths.film(q.id), func(): pass)
			for i in f.shots.size():
				f.T = 1000.; f.t = 0.; for k in 3: await process_frame
				f.t = 700.; f.aim(.7); f.veil.color.a = 0.; RenderingServer.render_loop_enabled = true; for k in 4: await process_frame; f.t = 700.
				await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/o_%s_%d.jpg" % [o, h, i], .85); RenderingServer.render_loop_enabled = false; if g.film: f.next()
			for k in 5: await process_frame
			continue
		var Q = g.quests; Q.take(q.id); var had := {}
		for i in q.steps.size() - 1:
			g.S.sq[q.id] = {"i": i, "got": []}; Q.start(q.id); var st: Dictionary = q.steps[i]; if had.has(st.k): continue
			had[st.k] = 1; var to: Vector3 = Q.target(q.id); if st.k == "sneak": to = Q.live[q.id].npc[1].position
			g.P.inv = 9e9; g.go_to(Vector3(to.x + 1.9, 0, to.z + 3.4)); g.P.yaw = PI; g.cam_yaw = PI; for k in 45: await process_frame
			RenderingServer.render_loop_enabled = true; for k in 5: await process_frame
			await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/w_%s_%d.jpg" % [o, h, i], .85); RenderingServer.render_loop_enabled = false
	quit()
