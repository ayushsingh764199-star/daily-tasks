extends SceneTree
## Pictures of the gear pages, and of the best gear in the world. -- dir
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var o: String = OS.get_cmdline_user_args()[0]; RenderingServer.render_loop_enabled = false # needs --fixed-fps 60
	var s = g.FRESH.duplicate(true); s.step = g.at("ch08_0"); s.level = 66; s.weapon = 3; s.armour = 2; s.temper = 20; s.gold = 9000; s.ore = 40; s.dia = 7; s.marks = 5; s.guards = 3; s.gems = Lands.GEM.slice(0, 7); s.pos = [3.5, 20]; s.time = 11.; s.sp = 33; Tree_.fill(s, "kael", 26)
	s.wear = ["a:0:3:hp", "a:1:4:atk", "a:2:2:cool", "a:3:3:run", ""]; for i in 9: s.bag.append("a:%d:%d:%s" % [(i * 2) % 5, i % 5, Gear.TRAIT.keys()[i % 8]])
	g.begin(s); for i in 60: await physics_frame
	var shot := func(n: String): RenderingServer.render_loop_enabled = true; for i in 5: await process_frame
	var snap := func(n: String): await shot.call(n); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg(o + "/" + n + ".jpg", .9); RenderingServer.render_loop_enabled = false
	for q in []: Pages.filter = 6; g.ui.screen(q); for i in 12: await process_frame; await snap.call("p_" + q)
	for sc in g.ui.find_children("*", "ScrollContainer", true, false): sc.scroll_vertical = 700; if sc.has_method("put"): sc.put(700)
	for i in 30: await process_frame
	g.ui.close_all(); g.state = "play"
	for h in Heroes.ORDER:
		g.S.weapon = 5; for i in 5: g.S.wear[i] = "a:%d:%d:hp" % [i, 5]
		g.become(h); g.ui.visible = false; g.cam_yaw = 0.; g.P.yaw = 0.; for i in 20: await physics_frame
		RenderingServer.render_loop_enabled = true; for i in 75: await process_frame
		await snap.call("w_" + h)
	quit()
