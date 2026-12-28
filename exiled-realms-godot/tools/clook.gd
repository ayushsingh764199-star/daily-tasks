extends SceneTree
## Pictures of the valley. -- --test prefix hour name:x,y,z,tx,ty,tz ... (x from the middle of the valley, y above the ground)
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; var a := OS.get_cmdline_user_args(); g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch01_6"); s.level = 16; s.weapon = 1; s.armour = 1; s.pos = [-4000, 60]; s.time = float(a[2]); var t := Time.get_ticks_msec(); g.begin(s); print("open ", Time.get_ticks_msec() - t); g.state = "play"; g.ui.hud.visible = false; g.cine.priority = 60
	g.life.n = 1. if s.time > 20 else 0.; g.P.visible = false
	for q in a.slice(3):
		var k := q.split(":"); var v := k[1].split_floats(","); var p := Vector3(v[0] - 4000, 0, v[2]); p.y = g.H(p.x, p.z) + v[1]; var to := Vector3(v[3] - 4000, 0, v[5]); to.y = g.H(to.x, to.z) + v[4]; g.P.position = Vector3(p.x, g.H(p.x, p.z), p.z); g.cine.position = p; g.cine.look_at(to); g.grounds(p, true)
		for i in 5: await process_frame; g.S.time = float(a[2])
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s_%s.png" % [a[1], k[0]]); print(k[0], " ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, "k ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	quit()
