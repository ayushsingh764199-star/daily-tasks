extends SceneTree
## The same places at different graphics levels. -- --test prefix "level,level" name:x,z,yaw,hour ... (Power.lite can be forced with lite=_lite)
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; var a := OS.get_cmdline_user_args(); g.testing = true; var s = g.FRESH.duplicate(true); s.step = 15; s.level = 12; s.weapon = 1; s.armour = 2; g.begin(s)
	for lv in a[2].split(","):
		for w in a.slice(3):
			if w.begins_with("lite="): continue
			var p := w.get_slice(":", 1).split_floats(","); RenderingServer.render_loop_enabled = false; g.cfg.gfx = lv; g.apply_gfx()
			for q in a: if q.begins_with("lite="): Power.lite = q.substr(5); Lands.rebuild()
			g.S.time = p[3]; g.life.n = 1. if p[3] > 20 else 0.; g.go_to(Vector3(p[0], 0, p[1]), p[2]); g.S.time = p[3]; g.P.a.rotation.y = p[2]; g.cam_yaw = p[2]; g.cam_pitch = .1
			for i in 60: await physics_frame
			RenderingServer.render_loop_enabled = true; for i in 3: await process_frame
			await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s_%s_%s.jpg" % [a[1], w.get_slice(":", 0), lv.replace(" ", "")], .9); print("pic ", w, lv)
	quit()
