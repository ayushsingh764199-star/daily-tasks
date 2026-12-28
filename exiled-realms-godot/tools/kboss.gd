extends SceneTree
## Pictures of the Forgotten King: his entrance, the guards, the army, the judgment, the end; and of the creatures, the town and the films of the desert. -- --test prefix
func _initialize(): change_scene_to_file("res://main.tscn"); go()
var g
func shot(n: String):
	RenderingServer.render_loop_enabled = true # works only with --fixed-fps; the game has no GPU particles
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s_%s.jpg" % [OS.get_cmdline_user_args()[1], n], .9); RenderingServer.render_loop_enabled = false
func go():
	RenderingServer.render_loop_enabled = false; await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch05_5"); s.level = 44; s.weapon = 1; s.armour = 2; s.gems = ["emerald", "moonstone", "topaz", "amethyst"]; s.pos = [-7999, -240]; s.time = 10.; g.begin(s); g.state = "play"; var P = g.P
	var only := OS.get_cmdline_user_args().slice(2)
	if only.is_empty() or "boss" in only:
		g.start_boss(true); for i in 150: await physics_frame; P.inv = 9.
		await shot("a_intro"); for i in 90: await physics_frame; P.inv = 9.
		await shot("a_intro2"); for i in 190: await physics_frame; P.inv = 9.; P.hp = 9999.
		var b = g.boss; var cam := func(d: float, h: float, side: float, up := 0.): g.cine.priority = 60; g.cine.position = b.position + Vector3(sin(b.yaw + side) * d, h, cos(b.yaw + side) * d); g.cine.look_at(b.position + Vector3.UP * (1.7 + up))
		b.s = "move"; b.cool = 9.; await shot("b_move"); b.call_guards(1, .3); for i in 60: await physics_frame; b.cool = 9.; P.hp = 9999.
		cam.call(13., 5., .5); for i in 3: await physics_frame
		await shot("c_guards"); g.cine.priority = 0; b.lanes(0, 1.); for i in 40: await physics_frame; b.cool = 9.; P.hp = 9999.
		await shot("d_lanes"); for i in 60: await physics_frame; b.cool = 9.; P.hp = 9999.
		cam.call(3.4, 2.7, .3, .9); for i in 4: await physics_frame; b.cool = 9.
		await shot("e_face"); g.cine.priority = 0; b.s = "move"; b.hp = b.top * .6; for i in 220: await physics_frame; P.hp = 9999.; b.cool = 9.; b.march_t = 99. if i > 160 else b.march_t
		b.march = {}; b.go_march(PI, 3., .2); for i in 60: await physics_frame; P.hp = 9999.; b.cool = 9.
		await shot("f_army"); cam.call(12., 5., 2.6); for i in 30: await physics_frame; b.cool = 9.; P.hp = 9999.
		await shot("g_standards"); g.cine.priority = 0; for o in b.graves: b.cleanse(o)
		for i in 20: await physics_frame; P.hp = 9999.
		await shot("h_down"); b.exposed = 0.; b.s = "move"; b.hp = b.top * .3; for i in 200: await physics_frame; P.hp = 9999.; b.cool = 9.
		b.recent = ["arc", "cleave"]; b.s = "judge"; b.T = 3.; b.t = 3.; b.judged = [Vector3(g.AR.x, 0, g.AR.y + 7), Vector3(g.AR.x - 6, 0, g.AR.y - 4)]; b.w(0, b.position.x, b.position.z, 17., 0, 3., 1, func(): pass); for c in b.judged: b.w(0, c.x, c.z, 2.7, 0, 3., 1, func(): pass, b.BLUE)
		for i in 60: await physics_frame; P.hp = 9999.
		await shot("i_judge"); g.go_to(Vector3(g.AR.x + 7, 0, g.AR.y + 10), PI + .5); for i in 30: await physics_frame; P.hp = 9999.
		await shot("i_judge2"); g.cine.priority = 0; g.end_boss(); g.state = "play"
	if only.is_empty() or "places" in only:
		g.end_boss() if g.boss else null; g.setup(); var j2 := 0
		for q in [[0, 96, PI], [0, 30, PI], [-6, 60, .4], [104, 14, PI], [-140, -112, PI + .3], [0, -190, PI], [0, -236, PI], [0, -284, PI], [60, 128, 2.4]]:
			g.go_to(Vector3(-8000 + q[0], 0, q[1]), q[2]); for i in 90: await physics_frame
			await shot("p%d" % j2); j2 += 1
		Desert.I.blow(); g.go_to(Vector3(-8000, 0, -70), 0.); Desert.I.blow(); for i in 300: await physics_frame
		await shot("p9_storm")
	if only.is_empty() or "foes" in only:
		g.setup(); g.go_to(Vector3(-8000, 0, -150), PI); for i in 20: await physics_frame
		for q in [["husk", -2.2], ["stalker", 0.], ["sandsentry", 2.2], ["husk", 4.]]: g.spawn(q[0], -8000 + q[1], -156, 33, false).yaw = 0.
		g.cine.priority = 60; g.cine.position = Vector3(-7998.6, g.H(-8000, -150) + 1.5, -150.6); g.cine.look_at(Vector3(-7999.4, g.H(-8000, -156) + .8, -156)); for i in 6: await physics_frame
		for f in g.foes(): f.position.y = g.H(f.position.x, f.position.z)
		await shot("j_foes"); g.cine.priority = 0; for f in g.foes(): f.gone()
	if only.is_empty() or "films" in only:
		var k := 0; P.visible = true
		for F in [Mirage.arrive(), Mirage.crown(), Mirage.meet("kasim", Vector3(-8000, 0, -84), 0.), Mirage.meet("orhan", Vector3(-8128, 0, -116), 0.), Mirage.meet("samira", Vector3(-8000, 0, -240), 0.), Mirage.kasim(), Mirage.door(), Mirage.samira(), Mirage.court()]:
			Film.run(F, func(): pass); var j := 0
			while g.film:
				for i in 95: await physics_frame; if not g.film: break
				if not g.film: break
				await shot("k%d_%d" % [k, j]); j += 1; g.film.next(); await process_frame
			k += 1; g.state = "play"
	quit()
