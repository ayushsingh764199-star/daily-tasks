extends SceneTree
## Pictures of Nyx: coming down, on the roof, anchored, on the floor, open, dying; and of the creatures and films of the underworld. -- --test prefix
func _initialize(): change_scene_to_file("res://main.tscn"); go()
var g
func shot(n: String):
	RenderingServer.render_loop_enabled = true # works only with --fixed-fps; the game has no GPU particles
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s_%s.jpg" % [OS.get_cmdline_user_args()[1], n], .9); RenderingServer.render_loop_enabled = false
func go():
	RenderingServer.render_loop_enabled = false; await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch04_5"); s.level = 36; s.weapon = 1; s.armour = 2; s.gems = ["emerald", "moonstone", "topaz"]; s.pos = [-5999, -250]; s.time = 10.; g.begin(s); g.state = "play"; var P = g.P
	var only := OS.get_cmdline_user_args().slice(2)
	if only.is_empty() or "boss" in only:
		g.start_boss(true); for i in 250: await physics_frame; P.inv = 9.
		await shot("a_intro"); for i in 180: await physics_frame; P.inv = 9.; P.hp = 9999.
		var b = g.boss; var cam := func(d: float, h: float, side: float, up := 0.): g.cine.priority = 60; g.cine.position = b.position + Vector3(sin(b.yaw + side) * d, h, cos(b.yaw + side) * d); g.cine.look_at(b.position + Vector3.UP * (b.a.position.y + 2. + up))
		await shot("b_roof"); cam.call(8., 2., .5); for i in 4: await physics_frame
		await shot("c_under"); g.cine.priority = 0; b.pounce(.5, 3.5, .1, true); b.s = "drop"; b.t = 1.; for i in 36: await physics_frame
		await shot("d_fall"); for i in 30: await physics_frame; b.cool = 9.
		cam.call(8., 3., .7); for i in 4: await physics_frame; b.cool = 9.
		await shot("e_open"); g.cine.priority = 0; b.exposed = 0.; b.s = "move"; b.t = 0; b.hp = b.top * .6; for i in 170: await physics_frame; P.hp = 9999.
		await shot("f_anchor"); for o in b.seals.duplicate(): o.die()
		for i in 60: await physics_frame
		b.s = "move"; b.t = 0; b.hp = b.top * .3; for i in 200: await physics_frame; P.hp = 9999.; P.inv = 9.
		b.s = "move"; b.cool = 99.; b.clear_warn(); cam.call(9., 2.4, .5); for i in 40: await physics_frame; P.hp = 9999.; b.cool = 9.
		cam.call(8.5, 2.0, .45); await shot("g_floor"); b.last = ""; b.s = "rake"; b.T = 1.; b.t = 1.; for i in 40: await physics_frame
		await shot("h_rake"); cam.call(3.2, 1.6, .15, -1.); for i in 3: await physics_frame
		await shot("i_face"); g.cine.priority = 0; g.end_boss(); g.state = "play"
	if only.is_empty() or "foes" in only:
		g.setup(); g.go_to(Vector3(-6000, 0, -190), PI); for i in 20: await physics_frame
		for q in [["threadling", -2.2], ["cwolf", 0.], ["sentinel", 2.2], ["threadling", 4.]]: g.spawn(q[0], -6000 + q[1], -196, 33, false).yaw = 0.
		g.cine.priority = 60; g.cine.position = Vector3(-5998.6, g.H(-6000, -190) + 1.5, -190.6); g.cine.look_at(Vector3(-5999.4, g.H(-6000, -196) + .8, -196)); for i in 6: await physics_frame
		for f in g.foes(): f.position.y = g.H(f.position.x, f.position.z)
		await shot("j_foes"); g.cine.priority = 0; for f in g.foes(): f.gone()
	if only.is_empty() or "films" in only:
		var k := 0; P.visible = true
		for F in [Loom.arrive(), Loom.guide(), Loom.meet("quill", Vector3(-5998, 0, -104), 0.), Loom.meet("radek", Vector3(-6142, 0, -152), 0.), Loom.meet("isolde", Vector3(-6000, 0, -243), 0.), Loom.web(), Loom.isolde(), Loom.under()]:
			Film.run(F, func(): pass); var j := 0
			while g.film:
				for i in 95: await physics_frame; if not g.film: break
				if not g.film: break
				await shot("k%d_%d" % [k, j]); j += 1; g.film.next(); await process_frame
			k += 1; g.state = "play"
	quit()
