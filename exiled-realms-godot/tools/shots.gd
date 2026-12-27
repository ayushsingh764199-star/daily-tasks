extends SceneTree
## Pictures of the game as it is played. -- --test prefix [names]
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; var a := OS.get_cmdline_user_args(); var only := a.slice(2); g.testing = true
	var snap := func(n): 
		for i in 2: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s_%s.png" % [a[1], n]); print("shot ", n)
	var st := func(step, w, ar, pos, t := 9.): var s = g.FRESH.duplicate(true); s.step = step; s.level = 5 + step / 2; s.weapon = w; s.armour = ar; s.pos = pos; s.time = t; s.horse = step > 7; s.gold = 640; s.dia = 2; s.met = ["garrick"]; g.begin(s)
	var wait := func(n): # drawing is off while time passes; needs --fixed-fps 60, and must go if the game gets GPU particles
		RenderingServer.render_loop_enabled = false
		for i in n:
			if i == n - 6: RenderingServer.render_loop_enabled = true
			await physics_frame
		RenderingServer.render_loop_enabled = true
	for n in only:
		match n:
			"start": st.call(1, -2, 0, [0, 15]); await wait.call(50); g.P.inp = Vector2(0, .8); await wait.call(40)
			"ride": st.call(9, 0, 1, [-1, 26]); await wait.call(20); g.horse.position = g.P.position; g.horse.yaw = PI; g.P.ride(g.horse); g.P.inp = Vector2(0, 1); g.cam_yaw = PI - .7; await wait.call(50); g.P.yaw = PI
			"raid": st.call(9, 0, 1, [-7, -24], 22.6); await wait.call(20); g.start_raid(); await wait.call(330); g.P.attack(); await wait.call(14)
			"garrick": st.call(6, 0, 1, [-8, -26], 23.); await wait.call(20); g.meet_mini("garrick", Vector2(-8.95, -33.5), 0., 5); g.fight = {}; await wait.call(110)
			"boss": st.call(15, 1, 2, [0, -176]); await wait.call(5); g.start_boss(); await wait.call(560)
			"mates": st.call(11, 0, 2, [-160, 95]); g.wilds.road_t = 9e9; g.party.fill(3); g.ui.close_all(); g.state = "play"; await wait.call(30); g.P.inp = Vector2(0, 1); await wait.call(150); g.P.inp = Vector2.ZERO; await wait.call(50); g.cam_yaw = g.P.yaw + 2.7; await wait.call(50)
			"matefight": st.call(g.at("prologue_4c"), 0, 1, [-8, -26], 9.); g.party.fill(2); g.ui.close_all(); await wait.call(20); g.meet_mini("garrick", Vector2(-8.95, -33.5), 0., 5); g.fight = {}; g.P.inv = 9.; await wait.call(170)
			"door", "door2", "door3": st.call(9, 0, 1, [0, 15], 10.); await wait.call(10); var H: Array = g.life.homes[{"door": 3, "door2": 20, "door3": 40}[n]]; g.P.position = Vector3(H[0].x + sin(H[1]) * 5., 0, H[0].z + cos(H[1]) * 5.); g.cam_yaw = H[1] + PI + .25; g.P.yaw = H[1] + PI; await wait.call(60)
			"blood":
				st.call(g.at("ch01_1"), 1, 1, [-160, 95]); g.wilds.road_t = 9e9; await wait.call(10); for q in g.foes(): q.gone()
				for j in 3: var f = g.spawn(["raider", "z1", "z1"][j], -160 - 2 + j * 2, 91.5, 9, true); f.cool = 99.
				await wait.call(5); g.P.yaw = PI; g.cam_yaw = PI + .5
				for j in 4: g.P.attack(); await wait.call(22)
			"party": st.call(9, 0, 1, [0, 15]); g.party.fill(2); await wait.call(20); g.ui.screen("friends"); await wait.call(20)
			"talk", "ask": st.call(9, 0, 1, [0, 15]); await wait.call(20); var f = g.life.folk.filter(func(x): return x.roam and not x.kid and x.soul.size())[3 if n == "talk" else 6]; g.P.position = f.position + Vector3(2.6, 0, .6); g.P.reset_physics_interpolation(); await wait.call(6); g.ui.meet(f); await wait.call(130); if n == "ask": g.ui.worry(f, []); await wait.call(60); g.ui.press_first("Next"); await wait.call(100)
			"rowan": st.call(9, 0, 1, [-7, 4]); await wait.call(20); g.ui.talk("rowan"); await wait.call(120)
			"horsemeet": st.call(9, 0, 1, [17, -8]); g.cam_yaw = 2.6; await wait.call(60)
			var _x when n.begins_with("film_"): st.call(9, 1, 1, [0, 15])
			_: st.call(9, 0, 1, [0, 15]); await wait.call(10); g.ui.inn = 0; g.ui.screen(n)
		if n.begins_with("film_"): # film_<name>: every picture of it, two thirds of the way through
			var F := Film.run(Epilogue.film(n.substr(5)), func(): pass); var N := F.shots.size()
			for j in N: await wait.call(int(F.T * 60 * .86)); await snap.call("%s_%d" % [n, j]); if j < N - 1: F.next(); F.aim(0)
			F.skip()
			continue
		await snap.call(n); g.P.inp = Vector2.ZERO
		if g.boss: g.end_boss()
		if g.mini: g.mini.gone(); g.mini = null
		g.fight = {}; g.life.alarm = false; g.ui.shut(); g.state = "play"
	quit()
