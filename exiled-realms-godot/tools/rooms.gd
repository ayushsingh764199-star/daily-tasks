extends SceneTree
## Pictures inside the houses. -- --test prefix index,x,z,yaw,time ...
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; var a := OS.get_cmdline_user_args(); g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("prologue_3c"); s.level = 4; s.weapon = 0; s.armour = 1; s.pos = [0, 15]; g.begin(s); g.ui.hud.visible = true
	for w in a.slice(2):
		var q := w.split(","); var i := int(q[0]); s.step = g.at(q[5]) if q.size() > 5 else g.at("ch01_1"); g.S.time = float(q[4]); g.life.n = 1. if float(q[4]) > 19 else 0.
		if q[0].is_valid_int() == false:
			for n in g.life.homes.size(): if Home.which(g.life.homes[n][0]) == q[0] or (q[0] == "inn" and g.life.inns[0][0] == g.life.homes[n][0]): i = n
		g.leave_home(); g.go_in(i); g.life.n = 1. if float(q[4]) > 19 else 0.; g.P.position += Vector3(float(q[1]), 0, float(q[2])); g.P.yaw = float(q[3]); g.P.reset_physics_interpolation(); g.cam_yaw = float(q[3]); for k in 26: await physics_frame
		if i == 20: print("cam ", g.cam.global_position, " foc ", g.focus.position, " spring ", g.pc.spring_length, " cine ", g.cine.priority, " st ", g.state)
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s%s.jpg" % [a[1], q[0]], .9); print(q[0], " ", g.home.owner_, " folk ", g.home.folk.size())
	quit()
