extends SceneTree
## Pictures of the caldera's people and of the Bellkeeper's fight. -- --test prefix
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func shot(n: String):
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_cmdline_user_args()[1], n])
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch03_2"); s.level = 28; s.weapon = 1; s.armour = 2; s.temper = 13; s.horse = true; s.gems = ["emerald", "moonstone"]; s.pos = [-3993., 6.]; s.time = 13.; g.begin(s); g.cam_yaw = 1.4; g.P.yaw = 1.4
	for i in 50: await physics_frame
	await shot("brann"); g.ui.screen("map"); for i in 4: await process_frame
	await shot("map"); g.ui.close_all(); g.state = "play"; g.go_to(Vector3(-4001, 0, 47), PI); for i in 40: await physics_frame
	await shot("town"); var f = g.spawn("sentry", -4003, -62, 27, true); var h = g.spawn("crawler", -3998.6, -62.5, 27, true); f.cool = 9.; h.cool = 9.; g.go_to(Vector3(-4001, 0, -56), PI); g.P.inv = 9.; for i in 25: await physics_frame
	await shot("foes"); for zz in g.foes(): zz.gone()
	g.S.step = g.at("ch03_5"); g.setup(); g.start_boss(true); for i in 270: await physics_frame
	await shot("intro"); while g.boss.s == "intro": await physics_frame
	var B = g.boss; g.P.inv = 99.; B.cool = 99.
	for n in ["slam", "final"]:
		B.clear_warn(); B.later.clear(); B.s = "move"
		for k in 80:
			B.clear_warn(); B.later.clear(); B.phase = 3 if n == "final" else 1; B.recent = []; B.choose(6., B.yaw, 1.)
			if B.s == n: break
		B.phase = 1; for i in (118 if n == "slam" else 90): B.cool = 99.; g.P.inv = 9.; await physics_frame
		await shot(n)
	B.clear_warn(); B.s = "move"; B.shift(2); for i in 260: B.cool = 99.; g.P.inv = 9.; await physics_frame
	await shot("pillars"); B.hp = B.top * .3; B.shift(3); for i in 300: B.cool = 99.; g.P.inv = 9.; await physics_frame
	await shot("floor"); quit()
