extends SceneTree
## Pictures of the Unborn God: its entrance, the waves, the islands, the end; and of the creatures, the town and the films of the Cursed Wasteland. -- --test prefix
func _initialize(): change_scene_to_file("res://main.tscn"); go()
var g
func shot(n: String):
	RenderingServer.render_loop_enabled = true # works only with --fixed-fps; the game has no GPU particles
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s_%s.jpg" % [OS.get_cmdline_user_args()[1], n], .9); RenderingServer.render_loop_enabled = false
func go():
	RenderingServer.render_loop_enabled = false; await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch08_4"); s.level = 61; s.weapon = 1; s.armour = 2; s.gems = ["emerald", "moonstone", "topaz", "amethyst", "sapphire", "garnet", "frost diamond"]; s.pos = [-13999, -240]; s.time = 10.; g.begin(s); g.state = "play"; var P = g.P
	var only := OS.get_cmdline_user_args().slice(2)
	if only.is_empty() or "boss" in only:
		g.start_boss(true); for i in 330: await physics_frame; P.inv = 9.
		await shot("a_intro"); for i in 200: await physics_frame; P.inv = 9.; P.hp = 9999.
		var b = g.boss; var hold := func(n: int): for i in n: await physics_frame; P.hp = 9999.; P.inv = 9.
		var cam := func(d: float, h: float, side: float, up := 0.): g.cine.priority = 60; g.cine.position = b.position + Vector3(sin(b.yaw + side) * d, h, cos(b.yaw + side) * d); g.cine.look_at(b.position + Vector3(0, 4.6 + up, 0))
		b.s = "move"; b.cool = 9.; await hold.call(30); await shot("b_move"); cam.call(13., 3.2, .5); b.cool = 9.; await hold.call(5)
		await shot("b_side"); cam.call(8.5, 2.2, .15); b.cool = 9.; await hold.call(5)
		await shot("b_face"); g.cine.priority = 0
		for k in ["wave", "arms", "grav", "stones", "reach", "wheel"]:
			b.clear_warn(); b.later.clear(); b.s = "move"; b.recent = ["wave", "arms", "stones", "grav", "reach", "wheel"].filter(func(x): return x != k); for z in 400:
				b.s = "move"; b.clear_warn(); b.later.clear(); b.phase = 3 if k == "wheel" else 1; b.choose(9., b.yaw, 1.)
				if b.s == k: break
			await hold.call(62); await shot("c_" + k)
		b.clear_warn(); b.later.clear(); b.exposed = 0.; b.phase = 2; b.s = "move"; b.cool = 99.; b.take_ground(); await hold.call(90); b.cool = 99.
		await shot("d_islands"); b.seals.filter(func(o): return o.i == b.next_())[0].die(); await hold.call(60); b.cool = 99.
		g.cine.priority = 60; g.cine.position = Vector3(g.AR.x, g.H(g.AR.x, g.AR.y) + 24, g.AR.y + 21); g.cine.look_at(Vector3(g.AR.x, 9, g.AR.y)); await hold.call(5)
		await shot("d_above"); g.cine.priority = 0
		while b.seals.size(): b.seals.filter(func(o): return o.i == b.next_())[0].die()
		await hold.call(50); await shot("e_open"); b.phase = 3; b.exposed = 0.; b.s = "move"; b.hp = b.top * .3; b.cool = 99.; await hold.call(60); await shot("f_shut")
		b.hp = 0.; b.die(); for i in 300: await physics_frame
		await shot("l_end"); g.end_boss(); g.state = "play"
	if only.is_empty() or "places" in only:
		g.end_boss() if g.boss else null; g.setup(); var j2 := 0
		for q in [[0, 128, PI], [0, 76, PI], [0, 40, PI], [-6, 60, .4], [0, -30, PI], [-120, -13, -1.57], [-134, -14, -1.57], [126, -114, 1.75], [140, -118, 1.57], [-108, 92, -1.5], [-118, -142, -2.4], [0, -124, PI], [0, -184, PI], [0, -222, PI], [0, -258, PI], [0, -284, PI], [204, 60, -2.0], [148, 22, 1.3]]:
			g.go_to(Vector3(-14000 + q[0], 0, q[1]), q[2]); for i in 90: await physics_frame
			await shot("p%02d" % j2); j2 += 1
	if only.is_empty() or "foes" in only:
		g.setup(); g.go_to(Vector3(-14000, 0, -120), PI); for i in 20: await physics_frame
		for q in [["voidling", -2.2], ["graven", 0.], ["withered", 2.2], ["scav", 4.]]: g.spawn(q[0], -14000 + q[1], -126, 33, false).yaw = 0.
		g.cine.priority = 60; g.cine.position = Vector3(-13998.6, g.H(-14000, -120) + 1.5, -120.6); g.cine.look_at(Vector3(-13999.4, g.H(-14000, -126) + .8, -126)); for i in 6: await physics_frame
		for f in g.foes(): f.position.y = g.H(f.position.x, f.position.z)
		await shot("j_foes"); g.cine.priority = 0; for f in g.foes(): f.gone()
	if only.is_empty() or "films" in only:
		var k := 0; P.visible = true; var L_ := [Threshold.arrive(), Threshold.hollow(), Threshold.meet("corvin", Vector3(-13996, 0, -100), 0.), Threshold.meet("isaura", Vector3(-14122, 0, 104), 0.), Threshold.meet("wray", Vector3(-13876, 0, -114), -1.5), Threshold.corvin(), Threshold.isaura(), Threshold.seals8(), Threshold.wray(), Threshold.gate8(), Threshold.named()]
		var a_ := 0; var z_ := 99
		for q in only: if q.begins_with("k="): a_ = int(q.substr(2)); z_ = a_ + 5
		for F in L_:
			if k < a_ or k > z_: k += 1; continue
			Film.run(F, func(): pass); var j := 0
			while g.film:
				for i in 95: await physics_frame; if not g.film: break
				if not g.film: break
				await shot("k%02d_%d" % [k, j]); j += 1; g.film.next(); await process_frame
			k += 1; g.state = "play"
	quit()
