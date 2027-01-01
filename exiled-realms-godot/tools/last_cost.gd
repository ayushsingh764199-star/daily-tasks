extends SceneTree
## What the last battle costs with all eight heroes: triangles, draws and the time of the game's own sums, on each setting.
## godot --path . -s tools/last_cost.gd --fixed-fps 60 --resolution 480x222 -- --test [level,level]
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var a := OS.get_cmdline_user_args(); var levels: Array = Array(a[1].split(",")) if a.size() > 1 else Power.LEVELS
	var s = g.FRESH.duplicate(true); s.step = g.at("ch09_4"); s.level = 67; s.weapon = 1; s.armour = 2; s.temper = 29; s.gems = Lands.GEM.slice(0, 8); s.pos = [-16000, 100]; s.time = 10.; g.begin(s); g.state = "play"; var P = g.P
	g.start_boss(true); for i in 500: await physics_frame; P.hp = 9999.; P.inv = 9.
	var bad := 0
	for lv in levels:
		g.cfg.gfx = lv; g.apply_gfx(); root.mesh_lod_threshold *= root.size.y / 1080.
		var tris := 0; var draws := 0; var ms := 0.; var worst := 0.
		for turn in 4:
			g.cam_yaw = turn * PI / 2.; RenderingServer.render_loop_enabled = false
			for i in 40:
				P.hp = 9999.; P.inv = 9.; var t := Time.get_ticks_usec(); await physics_frame; var d := (Time.get_ticks_usec() - t) / 1000.; ms += d; worst = maxf(worst, d)
			RenderingServer.render_loop_enabled = true; for i in 2: await process_frame
			await RenderingServer.frame_post_draw
			tris = maxi(tris, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); draws = maxi(draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		var vm := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576; var L: Array = Power.LIMIT[lv]; var over: bool = tris > L[0] * 1000 or draws > L[1] or vm > L[2]
		if over: bad += 1
		print("LAST %-9s heroes %d  %dk of %dk triangles  %d of %d draws  %d of %d MB  sums %.1f ms, worst %.1f %s" % [lv, g.heroes().size(), tris / 1000, L[0], draws, L[1], vm, L[2], ms / 160., worst, "OVER" if over else ""])
	print("LAST %d over the limit" % bad); quit(1 if bad else 0)
