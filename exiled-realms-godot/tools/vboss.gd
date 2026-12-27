extends SceneTree
## Pictures of the valley's people and of Vespera's fight. -- --test prefix
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func shot(n: String):
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_cmdline_user_args()[1], n])
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch02_2"); s.level = 21; s.weapon = 1; s.armour = 2; s.temper = 9; s.horse = true; s.craft = {"barding": 3}; s.pos = [-2000.6, 47.5]; s.time = 15.; g.begin(s); g.cam_yaw = PI; g.P.yaw = PI
	for i in 50: await physics_frame
	await shot("town"); g.ui.screen("map"); for i in 4: await process_frame
	await shot("map"); g.ui.close_all(); g.state = "play"
	var q: Array = Valley.data.ponds[2]; g.go_to(Vector3(q[0] + sin(q[2]) * 4.4 + 1., 0, q[1] + cos(q[2]) * 4.4), q[2] + PI); for i in 40: await physics_frame
	await shot("mirror")
	g.horse.position = g.P.position; g.P.ride(g.horse); g.go_to(Vector3(-2000, 0, -100), PI); g.P.ride(g.horse); g.cam_yaw = PI - .7; for i in 40: g.P.inp = Vector2(0, 1); await physics_frame
	await shot("ride"); g.P.inp = Vector2.ZERO; g.P.unride()
	g.S.step = g.at("ch02_5"); g.setup(); g.start_boss(true); for i in 240: await physics_frame
	await shot("intro"); while g.boss.s == "intro": await physics_frame
	for i in 30: await physics_frame
	g.P.inv = 99.; g.boss.choose(6., g.boss.yaw, 1.); g.boss.clear_warn(); g.boss.later.clear(); g.boss.recent = ["sweep", "wail"]
	for k in 40:
		if g.boss.s == "mirage": break
		g.boss.clear_warn(); g.boss.undouble(); g.boss.later.clear(); g.boss.choose(6., g.boss.yaw, 1.)
	for i in 45: await physics_frame
	await shot("mirage"); g.boss.shift(2); for i in 170: g.P.inv = 9.; await physics_frame
	g.cam_yaw = PI; await shot("bells"); g.boss.hp = g.boss.top * .3; g.boss.shift(3); for i in 190: g.P.inv = 9.; await physics_frame
	await shot("dark"); quit()
