extends SceneTree
## The pages where a hero is chosen. -- --test prefix
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func shot(n: String):
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_cmdline_user_args()[1], n])
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch01_2"); s.level = 9; s.weapon = 1; s.armour = 1; s.pos = [2, 12]; s.time = 10.; s.met = ["garrick", "orsa"]; g.begin(s); g.state = "play"
	g.ui.screen("roster"); await shot("roster"); g.ui.screen("hero:lyra"); await shot("lyra"); g.ui.take_hero("lyra"); g.ui.screen("menu"); for i in 30: await process_frame
	await shot("menu"); g.ui.close_all(); g.state = "play"; g.party.fill(3); g.S.time = 11.; for i in 100: await physics_frame
	var p = g.P.position; var i := 0
	for m in g.party.mates(): m.position = p + Vector3(-2.4 + 1.7 * i, 0, -2.2 + .4 * absf(i - 1)); m.yaw = PI * .9 + i * .1; m.a.rotation.y = m.yaw; i += 1
	g.cine.position = p + Vector3(-1.0, 1.55, -6.6); g.cine.look_at(p + Vector3(-.6, 1.05, -1.5)); g.cine.priority = 60; for k in 40: await process_frame
	await shot("group"); quit()
