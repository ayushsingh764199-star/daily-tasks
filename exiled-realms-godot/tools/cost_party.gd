extends SceneTree
## What the companions cost to load and to draw, all of them in the picture.
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch01_2"); s.level = 9; s.weapon = 1; s.armour = 1; s.pos = [2, 12]; s.time = 11.; g.begin(s); g.state = "play"; g.ui.hud.visible = false
	for n in [0, 3, 7]:
		var t := Time.get_ticks_usec(); g.party.fill(n); print("load ", n, " ", (Time.get_ticks_usec() - t) / 1000, " ms"); var i := 0
		for m in g.party.mates(): m.position = g.P.position + Vector3(-3.9 + 1.3 * i, 0, -4.5 - (i % 2)); m.yaw = 0.; m.a.rotation.y = 0.; i += 1
		for z in 4: await process_frame
		await RenderingServer.frame_post_draw; print(n, " companions: ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, "k triangles, ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " draws, textures ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576, " MB")
		if n == 7: root.get_texture().get_image().save_png("/tmp/s/party7.png")
	quit()
