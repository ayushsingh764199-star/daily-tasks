extends SceneTree
## Pictures of Abaddon: his entrance, the run, the crystals, the end; and of the creatures, the town and the films of Frost Peaks. -- --test prefix
func _initialize(): change_scene_to_file("res://main.tscn"); go()
var g
func shot(n: String):
	RenderingServer.render_loop_enabled = true # works only with --fixed-fps; the game has no GPU particles
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s_%s.jpg" % [OS.get_cmdline_user_args()[1], n], .9); RenderingServer.render_loop_enabled = false
func go():
	RenderingServer.render_loop_enabled = false; await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch07_5"); s.level = 55; s.weapon = 1; s.armour = 2; s.gems = ["emerald", "moonstone", "topaz", "amethyst", "sapphire", "garnet"]; s.pos = [-11999, -240]; s.time = 10.; g.begin(s); g.state = "play"; var P = g.P
	var only := OS.get_cmdline_user_args().slice(2)
	if only.is_empty() or "boss" in only:
		g.start_boss(true); for i in 100: await physics_frame; P.inv = 9.
		await shot("a_intro"); for i in 180: await physics_frame; P.inv = 9.
		await shot("a_intro2"); for i in 200: await physics_frame; P.inv = 9.; P.hp = 9999.
		var b = g.boss; var cam := func(d: float, h: float, side: float, up := 0.): g.cine.priority = 60; g.cine.position = b.position + Vector3(sin(b.yaw + side) * d, h, cos(b.yaw + side) * d); g.cine.look_at(b.position + Vector3.UP * (2.2 + up))
		b.s = "move"; b.cool = 9.; await shot("b_move"); cam.call(8.5, 2.6, .5); for i in 4: await physics_frame; b.cool = 9.
		await shot("b_side"); cam.call(5.6, 2.4, .35, .6); for i in 4: await physics_frame; b.cool = 9.
		await shot("e_face"); g.cine.priority = 0; b.loud[P.get_instance_id()] = 1.; b.ear = P.position; b.call_ = null; b.charge(1.); for i in 50: await physics_frame; P.hp = 9999.
		await shot("c_charge"); for i in 60: await physics_frame; P.hp = 9999.; P.inv = 9.
		await shot("c_after"); b.exposed = 0.; b.s = "move"; b.cool = 9.; b.later.clear(); b.last = "stomp"; b.s = "stomp"; b.T = 1.5; b.t = 1.5; for i in 80: await physics_frame; P.hp = 9999.
		cam.call(10., 3.2, .9); for i in 3: await physics_frame
		await shot("d_stomp"); g.cine.priority = 0; b.s = "move"; b.phase = 1; b.rush = {}; b.exposed = 0.; b.hp = b.top * .6; for i in 330: await physics_frame; P.hp = 9999.; P.inv = 9.; b.cool = 9.
		await shot("f_crystals"); if b.seals.size(): b.seals[0].on_hit(0)
		for i in 50: await physics_frame; P.hp = 9999.; P.inv = 9.
		await shot("g_rang"); for i in 80: await physics_frame; P.hp = 9999.; P.inv = 9.
		await shot("h_down"); b.exposed = 0.; b.s = "move"; b.rush = {}; b.phase = 2; b.hp = b.top * .3; for i in 200: await physics_frame; P.hp = 9999.; P.inv = 9.; b.cool = 9.
		g.cine.priority = 60; g.cine.position = Vector3(g.AR.x, g.H(g.AR.x, g.AR.y) + 13, g.AR.y + 17); g.cine.look_at(Vector3(g.AR.x, 3, g.AR.y)); for i in 5: await physics_frame
		await shot("i_hall"); g.cine.priority = 0; b.hp = 0.; b.die(); for i in 200: await physics_frame
		await shot("l_end"); g.end_boss(); g.state = "play"
	if only.is_empty() or "places" in only:
		g.end_boss() if g.boss else null; g.setup(); var j2 := 0
		for q in [[0, 128, PI], [0, 76, PI], [0, 30, PI], [-6, 60, .4], [0, -30, PI], [118, 4, 2.0], [136, 12, 2.6], [-140, -108, -2.6], [80, -150, 1.9], [-20, -106, PI], [186, 92, .8], [0, -184, PI], [0, -214, PI], [0, -252, PI], [0, -284, PI]]:
			g.go_to(Vector3(-12000 + q[0], 0, q[1]), q[2]); for i in 90: await physics_frame
			await shot("p%d" % j2); j2 += 1
	if only.is_empty() or "foes" in only:
		g.setup(); g.go_to(Vector3(-12000, 0, -150), PI); for i in 20: await physics_frame
		for q in [["hound", -2.2], ["wail", 0.], ["rime", 2.2], ["ibex", 4.]]: g.spawn(q[0], -12000 + q[1], -156, 33, false).yaw = 0.
		g.cine.priority = 60; g.cine.position = Vector3(-11998.6, g.H(-12000, -150) + 1.5, -150.6); g.cine.look_at(Vector3(-11999.4, g.H(-12000, -156) + .8, -156)); for i in 6: await physics_frame
		for f in g.foes(): f.position.y = g.H(f.position.x, f.position.z)
		await shot("j_foes"); g.cine.priority = 0; for f in g.foes(): f.gone()
	if only.is_empty() or "films" in only:
		var k := 0; P.visible = true
		for F in [Hush.arrive(), Hush.maw(), Hush.meet("torvald", Vector3(-12000, 0, -120), 0.), Hush.meet("sunniva", Vector3(-12000, 0, -200), 0.), Hush.meet("halvard", Vector3(-12000, 0, -240), 0.), Hush.torvald(), Hush.sunniva(), Hush.pass_(), Hush.halvard(), Hush.loud()]:
			Film.run(F, func(): pass); var j := 0
			while g.film:
				for i in 95: await physics_frame; if not g.film: break
				if not g.film: break
				await shot("k%d_%d" % [k, j]); j += 1; g.film.next(); await process_frame
			k += 1; g.state = "play"
	quit()
