extends SceneTree
## Pictures of the Puppeteer: his entrance, the act, the strings, the three of him, the end; and of the creatures, the town and the films of the swamp. -- --test prefix
func _initialize(): change_scene_to_file("res://main.tscn"); go()
var g
func shot(n: String):
	RenderingServer.render_loop_enabled = true # works only with --fixed-fps; the game has no GPU particles
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s_%s.jpg" % [OS.get_cmdline_user_args()[1], n], .9); RenderingServer.render_loop_enabled = false
func go():
	RenderingServer.render_loop_enabled = false; await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch06_5"); s.level = 48; s.weapon = 1; s.armour = 2; s.gems = ["emerald", "moonstone", "topaz", "amethyst", "sapphire"]; s.pos = [-9999, -240]; s.time = 10.; g.begin(s); g.state = "play"; var P = g.P
	var only := OS.get_cmdline_user_args().slice(2)
	if only.is_empty() or "boss" in only:
		g.start_boss(true); for i in 150: await physics_frame; P.inv = 9.
		await shot("a_intro"); for i in 110: await physics_frame; P.inv = 9.
		await shot("a_intro2"); for i in 190: await physics_frame; P.inv = 9.; P.hp = 9999.
		var b = g.boss; var cam := func(d: float, h: float, side: float, up := 0.): g.cine.priority = 60; g.cine.position = b.position + Vector3(sin(b.yaw + side) * d, h, cos(b.yaw + side) * d); g.cine.look_at(b.position + Vector3.UP * (2.4 + up))
		b.s = "move"; b.cool = 9.; await shot("b_move"); b.act_(); for i in 60: await physics_frame; b.cool = 9.; P.hp = 9999.
		cam.call(13., 5., .5); for i in 3: await physics_frame
		await shot("c_act"); cam.call(3.6, 3.2, .3, 1.4); for i in 4: await physics_frame; b.cool = 9.
		await shot("e_face"); g.cine.priority = 0; for i in 40: await physics_frame; b.cool = 9.; P.hp = 9999.
		await shot("e_play"); for o in b.seals.duplicate(): o.gone()
		b.s = "move"; b.hp = b.top * .6; for i in 250: await physics_frame; P.hp = 9999.; b.cool = 9.
		if b.bind.is_empty(): b.tie()
		for i in 40: await physics_frame; P.hp = 9999.; b.cool = 9.
		await shot("f_bind"); cam.call(14., 6., 2.6); for i in 4: await physics_frame; b.cool = 9.; P.hp = 9999.
		await shot("g_anchors"); g.cine.priority = 0; for o in b.seals.duplicate(): if o.kind == 1: o.hp = 0.; o.die()
		for i in 20: await physics_frame; P.hp = 9999.
		await shot("h_down"); b.exposed = 0.; b.s = "move"; b.hp = b.top * .3; for i in 200: await physics_frame; P.hp = 9999.; b.cool = 9.
		b.swap(); for i in 60: await physics_frame; P.hp = 9999.; b.cool = 9.
		await shot("i_three"); g.cine.priority = 60; g.cine.position = Vector3(g.AR.x, g.H(g.AR.x, g.AR.y) + 13, g.AR.y + 17); g.cine.look_at(Vector3(g.AR.x, 1, g.AR.y)); for i in 5: await physics_frame
		await shot("i_three2"); g.cine.priority = 0; b.swap_end(); b.hp = 0.; b.die(); for i in 170: await physics_frame
		await shot("l_end"); g.end_boss(); g.state = "play"
	if only.is_empty() or "places" in only:
		g.end_boss() if g.boss else null; g.setup(); var j2 := 0
		for q in [[0, 128, PI], [0, 76, PI], [0, 30, PI], [-6, 60, .4], [0, -30, PI], [0, -80, 0.], [60, -18, 1.8], [-140, -122, PI + .3], [136, -142, 2.2], [-146, 92, -1.2], [0, -190, PI], [0, -226, PI], [0, -262, PI], [0, -284, PI], [-60, -100, 2.4]]:
			g.go_to(Vector3(-10000 + q[0], 0, q[1]), q[2]); for i in 90: await physics_frame
			await shot("p%d" % j2); j2 += 1
	if only.is_empty() or "foes" in only:
		g.setup(); g.go_to(Vector3(-10000, 0, -150), PI); for i in 20: await physics_frame
		for q in [["marion", -2.2], ["croc", 0.], ["drowner", 2.2], ["marion", 4.]]: g.spawn(q[0], -10000 + q[1], -156, 33, false).yaw = 0.
		g.cine.priority = 60; g.cine.position = Vector3(-9998.6, g.H(-10000, -150) + 1.5, -150.6); g.cine.look_at(Vector3(-9999.4, g.H(-10000, -156) + .8, -156)); for i in 6: await physics_frame
		for f in g.foes(): f.position.y = g.H(f.position.x, f.position.z)
		await shot("j_foes"); g.cine.priority = 0; for f in g.foes(): f.gone()
	if only.is_empty() or "films" in only:
		var k := 0; P.visible = true
		for F in [Masque.arrive(), Masque.house(), Masque.meet("pike", Vector3(-10000, 0, -120), 0.), Masque.meet("delphine", Vector3(-10000, 0, -200), 0.), Masque.meet("hobb", Vector3(-10000, 0, -240), 0.), Masque.pike(), Masque.delphine(), Masque.stage(), Masque.hobb(), Masque.bow()]:
			Film.run(F, func(): pass); var j := 0
			while g.film:
				for i in 95: await physics_frame; if not g.film: break
				if not g.film: break
				await shot("k%d_%d" % [k, j]); j += 1; g.film.next(); await process_frame
			k += 1; g.state = "play"
	quit()
