extends SceneTree
## Pictures of playing together. -- --test host prefix | --test guest
var g
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func wait(s: float): for i in int(s * 60): await physics_frame
func pic(n: String):
	RenderingServer.render_loop_enabled = true
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg(OS.get_cmdline_user_args()[2] + n + ".jpg", .9); RenderingServer.render_loop_enabled = false; print("pic ", n)
func go():
	var a := OS.get_cmdline_user_args(); await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.weapon = 1; s.armour = 2; s.seeded = true; s.time = 12.; s.level = 20; s.step = g.at("ch01_2"); s.pos = [0, 14]
	if a[1] == "host":
		RenderingServer.render_loop_enabled = false # nothing to see yet; keep --fixed-fps
		g.begin(s); g.party.me = "Ayo"; await wait(1.); g.ui.screen("friends"); await pic("before"); g.ui.shut(); g.state = "play"; g.party.open_game()
		for i in 60 * 200: await physics_frame; if g.party.friends().size(): break
		await wait(3.); var w = g.party.allies.values()[0]; var v: Vector3 = w.position - g.P.position; g.cam_yaw = atan2(v.x, v.z); await wait(1.); await pic("play"); g.ui.screen("friends"); await wait(.3); await pic("open"); g.ui.shut(); g.state = "play"; g.ui.screen("map"); await wait(.3); await pic("map"); g.party.stop()
	else:
		s.hero = "seraphina"; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo"; g.party.search(true)
		for i in 60 * 200: await physics_frame; if g.party.games.size(): break
		g.party.join("127.0.0.1"); await wait(2.); g.go_to(Vector3(6, 0, 8), 2.); await wait(1.); g.party.shout_.rpc(0)
		for i in 60 * 40: await physics_frame; if not g.party.on: break
	quit()
