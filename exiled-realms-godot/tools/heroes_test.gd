extends SceneTree
## Every hero, every blow, every special attack, alone and as a companion. -- --test [picture prefix] [names]
var bad := 0; var n := 0
func ok(c: bool, t: String):
	n += 1
	if not c: bad += 1; print("FAIL: ", t)
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func shot(t: String):
	RenderingServer.render_loop_enabled = true; await process_frame; await process_frame; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg(t + ".jpg", .9); RenderingServer.render_loop_enabled = false
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; RenderingServer.render_loop_enabled = false; var a := OS.get_cmdline_user_args(); var pic := a[1] if a.size() > 1 else ""
	var s = g.FRESH.duplicate(true); s.step = g.at("ch01_2"); s.level = 14; s.weapon = 2; s.armour = 2; s.pos = [-60, 40]; s.time = 11.; s.met = ["garrick"]; s.ledger = ["mini:garrick"]; s.count = {"b_attack": 9, "b_roll": 9, "b_jump": 9, "b_crouch": 9}; g.begin(s); g.state = "play"
	var P = g.P; var names: Array = a[2].split(",") if a.size() > 2 else Heroes.ORDER.slice(1)
	for h in names:
		g.become(h); await physics_frame
		ok(P.hero == h and P.a.kind == h and Heroes.mine() == h, "%s is played" % h); ok(P.a.gear.size() >= 1, "%s carries a weapon" % h); ok(g.S.level == 14 and g.stat().hp > 300, "%s keeps the level" % h)
		for i in 50: await physics_frame
		var L := ["a1", "a2", "a3", "heavy", "air"]; for q in Heroes.skills(h): L.append(q.id)
		for m in L:
			for f in g.foes(): f.free()
			Heroes.clear(); P.position = Vector3(-60, g.H(-60, 40), 40); P.yaw = 0.; g.cam_yaw = 0.7; P.move = {}; P.stun = 0; P.dodge = 0; P.veil = 0; P.hp = g.stat().hp * .5; P.mana = 200; P.inv = 0; P.absorb = 0.; P.jy = 0; P.air = false; P.lock = null; P.vel = Vector3.ZERO
			var far: float = 5. if h in ["azrael", "lyra"] else 2.4
			var F := []; for i in 3: F.append(g.spawn("raider", -60 + (i - 1) * 1.4, 40 + far + .3 * absi(i - 1), 14, true)); F[i].cool = 99.; F[i].hp = 5000.; F[i].top = 5000.
			await physics_frame; P.position = Vector3(-60, g.H(-60, 40), 40); var sum := 15000.; var hp0: float = P.hp
			var si := -1; for i in 4: if Heroes.skills(h)[i].id == m: si = i
			if si >= 0:
				P.cd[si] = 0.; P.skill(si); ok(P.move.get("n") == m, "%s starts %s" % [h, m])
			else: P.go(m)
			var held := false; var mk := false; var sh := false; var snap := false; var M: Dictionary = Heroes.moves(h, m)
			for i in 330 if si >= 0 else 100:
				await physics_frame; g.stop = 0.; P.inv = 1.; held = held or F.any(func(f): return is_instance_valid(f) and Heroes.pace(f) < 1.); mk = mk or F.any(func(f): return Heroes.has(f, "mark")); sh = sh or P.absorb > 0 or P.ward_t > 0 or P.buff > 0
				if pic != "" and not snap and i == int((M.hit[0] + (.10 if si < 0 else .28)) * 60) and m in ["a1", "a3", "heavy"] + L.slice(5): snap = true; await shot("%s_%s_%s" % [pic, h, m])
				if i > 100 and si >= 0 and P.move.is_empty() and Heroes.zones.is_empty() and Heroes.later.is_empty() and Heroes.bolts.is_empty(): break
			var left := 0.; for f in F: left += f.hp if is_instance_valid(f) else 0.
			var dealt := sum - left; var want: bool = m not in ["feint", "stone", "prism", "glacial", "bloodless", "mend", "gild", "icestep"]
			ok(not want or dealt > 20, "%s: %s does damage (%d)" % [h, m, dealt])
			if m in ["seal", "lattice", "icestep", "snare", "bindlight", "bind", "well", "verdict"]: ok(held, "%s: %s slows or holds" % [h, m])
			if m in ["mark", "bind"]: ok(mk, "%s: %s marks" % [h, m])
			if m in ["stone", "prism", "glacial", "bloodless", "gild"]: ok(sh, "%s: %s protects" % [h, m])
			if m in ["mend", "daybreak", "requiem", "tether"]: ok(P.hp > hp0 * 1.02, "%s: %s heals (%d -> %d)" % [h, m, hp0, P.hp])
			ok(P.move.is_empty(), "%s: %s ends" % [h, m]); ok(P.position.distance_to(Vector3(-60, P.position.y, 40)) < 16, "%s: %s stays near" % [h, m])
			if a.has("dps"): print("  %s %s %d" % [h, m, dealt])
	# as companions
	for f in g.foes(): f.free()
	Heroes.clear(); g.become("kael"); g.party.fill(7); await physics_frame
	var who: Array = g.party.mates().map(func(p): return p.hero); who.sort(); var all := Heroes.ORDER.filter(func(x): return x != "kael"); all.sort(); ok(who == all, "seven companions are the other seven heroes %s" % [who])
	g.become("lyra"); await physics_frame; ok("kael" in g.party.mates().map(func(p): return p.hero) and not "lyra" in g.party.mates().map(func(p): return p.hero), "Kael takes the place of the hero you play")
	for p in g.party.mates(): p.spell = 0.; p.rally(true)
	P.position = Vector3(-60, g.H(-60, 40), 40); var X := []; for i in 6: X.append(g.spawn("raider", -60 + (i - 3) * 2., 49., 14, true)); X[i].hp = 9000.; X[i].top = 9000.; X[i].elite = []
	var cast := {}; var moved := {}
	for i in 60 * 22:
		await physics_frame; P.inv = 1.
		for p in g.party.mates(): if not p.move.is_empty(): cast[p.hero + ":" + str(p.move.get("n"))] = 1; moved[p.hero] = 1
		if pic != "" and i in [240, 700]: await shot("%s_team%d" % [pic, i])
	ok(moved.size() == 7, "all seven fight (%s)" % [moved.keys()]); print("  used: ", cast.keys()); var lost := 0.; for f in X: lost += (f.top - f.hp) if is_instance_valid(f) else 0.
	ok(lost > 3000, "together they do damage (%d)" % lost); g.party.fill(0)
	print("%d hero checks, %d failed" % [n, bad]); quit()
