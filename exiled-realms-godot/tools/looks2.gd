extends SceneTree
## Pictures of the objectives: in play, the banner, the journal and the finished chapter.
func _initialize(): change_scene_to_file("res://main.tscn"); go()
var P0 := ""
func snap(n: String): await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s%s.jpg" % [P0, n], .92)
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; P0 = OS.get_cmdline_user_args()[1]; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("prologue_1"); s.prog = ["rowan"]; s.tips = Guide.TIPS.keys(); s.level = 9; s.weapon = 1; s.armour = 1; s.time = 13.; s.pos = [2, 20]; g.begin(s)
	for i in 40: await physics_frame
	g.ui.screen("journal"); for i in 8: await process_frame
	await snap("start"); g.ui.close(); g.S.step = g.at("ch01_1"); g.setup(); g.ui.toast_n = 0; g.ui.say_t = 0; g.advance(); g.S.prog = [0]; var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1600: await process_frame
	await snap("banner"); g.S.step = g.at("ch01_2"); g.ui.screen("journal"); for i in 8: await process_frame
	await snap("mid"); g.ui.close(); g.S.step = g.at("end"); g.ui.screen("chapter"); for i in 8: await process_frame
	await snap("end"); quit()
