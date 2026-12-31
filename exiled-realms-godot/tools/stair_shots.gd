extends SceneTree
## Pictures of the Stair. -- out n n n …   (software OpenGL is enough)
var g
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func hold(k: int):
	RenderingServer.render_loop_enabled = false # needs --fixed-fps 60
	for i in k: await physics_frame
	RenderingServer.render_loop_enabled = true
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var a := OS.get_cmdline_user_args(); var s = g.FRESH.duplicate(true); s.step = g.at("ch02_5"); s.level = 60; s.weapon = 2; s.armour = 2; s.stair = 299; s.pos = [2, 14]; s.time = 12.; g.begin(s); for q in a: if q.begins_with("gfx="): g.cfg.gfx = q.substr(4); g.apply_gfx()
	await hold(40)
	var k := 0
	for q in Array(a.slice(1)).filter(func(w): return not w.begins_with("gfx=")):
		if q == "page": g.ui.screen("stair")
		elif q == "inn": g.ui.inn = 0; g.ui.screen("inn")
		else:
			var x = g.deep
			if x == null: x = Stair.new(); g.add_child(x); x.from = Vector3(2, 0, 14); x.enter(int(q))
			else: x.step_(int(q))
			if q.ends_with("e"): await hold(130); x.done_ = 0.; for f in x.foes: f.die(); x.waves = []; g.mini = null
		await hold(150); root.get_texture().get_image().save_jpg("%s/st_%02d.jpg" % [a[0], k], .9); k += 1; print("pic ", q, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		if g.ui.open: g.ui.close_all(); g.state = "play"
	quit()
