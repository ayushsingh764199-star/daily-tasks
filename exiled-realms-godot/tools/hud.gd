extends SceneTree
## Pictures of the playing screen for a new player, in a fight, in the water and of the main pages. -- --test prefix
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func shot(n: String):
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_cmdline_user_args()[1], n])
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.pos = [3.5, 20]; g.begin(s); g.state = "play"
	for i in 200: await physics_frame
	await shot("new")
	s = g.FRESH.duplicate(true); s.step = g.at("ch01_2"); s.level = 9; s.weapon = 1; s.armour = 1; s.gold = 840; s.pos = [3.5, 20]; s.met = ["garrick", "orsa"]; s.ledger = ["mini:garrick"]; g.begin(s); g.state = "play"
	for i in 200: await physics_frame
	await shot("mid"); g.S.time = 23.; g.go_to(Vector3(-100, 0, 40)); g.wilds.raise_herd(Vector2(-97, 43), 5, true)
	for i in 90: await physics_frame; g.P.hp = 700.
	await shot("fight"); g.wilds.clear(); Trials.last = "orsa"
	for p in ["menu", "more", "journal", "fallen"]: g.ui.screen(p); for i in 40: await process_frame; if i == 39: await shot(p); g.ui.close_all(); g.state = "play"
	quit()
