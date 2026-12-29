extends SceneTree
## Pictures of Sovereign's Exile: the places, the last battle, the films. -- --test prefix [places] [boss] [films] [k=0,1…]
func _initialize(): change_scene_to_file("res://main.tscn"); go()
var g
var n_ := 0
func shot(n: String):
	RenderingServer.render_loop_enabled = true # drawing is off between the pictures; this needs --fixed-fps
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s_%02d_%s.jpg" % [OS.get_cmdline_user_args()[1], n_, n], .9); n_ += 1; RenderingServer.render_loop_enabled = false
func go():
	RenderingServer.render_loop_enabled = false; await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch09_4"); s.level = 67; s.weapon = 1; s.armour = 2; s.temper = 29; s.gems = Lands.GEM.slice(0, 8); s.pos = [-16000, 100]; s.time = 10.; g.begin(s); g.state = "play"; var P = g.P
	var only := Array(OS.get_cmdline_user_args().slice(2)); var all: bool = not only.any(func(q): return q in ["places", "boss", "films", "ways"])
	var hold := func(n: int): for i in n: await physics_frame; P.hp = 9999.; P.inv = 9.
	if all or "places" in only:
		for q in [["gate", 0., 172., PI], ["way", 0., 122., PI], ["rest", 0., 84., PI], ["altar", 0., 50., PI], ["table", 10., 62., 1.9], ["bridge", 0., 6., PI], ["disc", 0., -62., PI], ["pad", -24., -70., -1.6], ["near", 0., -246., PI], ["hall", 0., -284., PI], ["side", 60., 48., 1.7], ["back", 0., -300., 0.]]:
			g.go_to(Vector3(-16000. + q[1], 0, q[2]), q[3]); g.state = "play"; await hold.call(70); await shot("p_" + q[0])
	if all or "boss" in only:
		g.start_boss(true); await hold.call(180); await shot("a_down"); await hold.call(150); await shot("a_intro"); await hold.call(170)
		var b = g.boss; await shot("b_stand")
		for k in (["panels", "rows", "clock", "palm", "rain", "seam", "eclipse"] if not only.has("late") else []): # late: only what comes after the first part
			b.clear_warn(); b.later.clear(); b.chain = 0; for z in 600:
				b.s = "move"; b.clear_warn(); b.later.clear(); b.recent = []; b.phase = 4 if k == "eclipse" else 1; b.choose(9., 0., 1.)
				if b.s == k: break
			await hold.call(62 if k != "rain" else 90); await shot("c_" + k); await hold.call(40); if k in ["panels", "palm"]: await shot("c_" + k + "2")
		b.phase = 1; b.clear_warn(); b.later.clear(); b.shift(2); await hold.call(200)
		for i in 4: b.next_pair(i); b.cool = 99.; await hold.call(100); await shot("d_pair%d" % i); await hold.call(110); await shot("d_act%d" % i)
		b.shift(3); await hold.call(180); b.crack(); b.cool = 99.; await hold.call(200); await shot("e_pads"); await hold.call(200); await shot("e_pads2"); b.mend(true); await hold.call(40); await shot("e_open")
		b.shift(4); await hold.call(420); await shot("f_going"); await hold.call(360); await shot("f_alone"); b.alone = 60.; b.called = 99; await hold.call(40); await shot("f_back"); await hold.call(200)
		b.exposed = 0.; b.finale(); await hold.call(260); await shot("g_circle"); b.blow_(); await hold.call(12); await shot("g_blow"); await hold.call(150); await shot("g_fall"); await hold.call(240); await shot("g_fall2")
		if g.boss: g.end_boss()
	if all or "boss" in only or "ways" in only:
		g.state = "play"; g.S.ledger.append("boss:aurevon"); g.S.step = g.at("ch09_5"); g.setup(); g.go_to(Vector3(-16000, 0, -286), PI); await hold.call(60); await shot("h_ways"); g.ui.screen("roster"); await shot("h_roster"); g.ui.close(); g.S.step = g.at("ch09_4"); g.S.ledger.erase("boss:aurevon"); g.ui.screen("ready"); await shot("h_ready"); g.ui.close()
	if all or "films" in only:
		var L := [Homeward.arrive(), Homeward.gather(), Homeward.throne(), Homeward.chair(), Homeward.home9()]; var ks := range(L.size()); for q in only: if q.begins_with("k="): ks = Array(q.substr(2).split(",")).map(func(x): return int(x))
		for k in ks:
			var f = Film.run(L[k], func(): pass)
			for i in L[k].size():
				if only.has("odd") and k == 4 and (i > 3 and i < 21 and i % 2 == 0): f.next(); continue
				for z in 100: await physics_frame
				await shot("f%d_%02d" % [k, i])
				if is_instance_valid(f) and not f.over: f.next()
				await physics_frame
			if is_instance_valid(f) and not f.over: f.skip()
			await physics_frame; g.state = "play"
	quit()
