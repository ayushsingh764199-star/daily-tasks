extends SceneTree
## Two copies of the game play together in the Mushroom Grove. -- --test host|guest
var g; var bad := 0; var n := 0; var side := ""
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func ok(c: bool, t: String):
	n += 1; print("%s %s: %s" % [side, "ok" if c else "FAIL", t]); if not c: bad += 1
func wait(s: float): for i in int(s * 60): await physics_frame
func until(f: Callable, s: float) -> bool:
	for i in int(s * 60):
		if f.call(): return true
		await physics_frame
	return false
func go():
	var a := OS.get_cmdline_user_args(); side = a[a.find("--test") + 1]; await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; g.land.set_process(true); var s = g.FRESH.duplicate(true); s.weapon = 1; s.armour = 1; s.seeded = true; s.time = 12.
	if side == "host": await host(s)
	else: await guest(s)
	print("%s DONE %d checks, %d failed" % [side, n, bad]); quit()
func host(s):
	s.step = g.at("ch01_1"); s.level = 12; s.temper = 6; s.pos = [-18000, 60]; s.sqd = ["m02", "m03"]; g.begin(s); g.wilds.set_meta("quiet", true); g.party.me = "Ayo"; ok(g.party.open_game(), "opens a game in the grove"); g.wilds.road_t = 9e9; g.wilds.next_z = 9e9; var Q = g.quests
	ok(await until(func(): return g.party.allies.size() == 1, 90), "a friend comes in"); if g.party.allies.is_empty(): return
	Q.take("m01"); ok(await until(func(): return Q.step("m01").k == "back", 400), "the friend picked the three right ones"); Q.finish("m01"); await wait(4.)
	g.S.sqd.append("m04"); Q.take("m05"); g.S.sq["m05"] = {"i": 2, "got": []}; g.go_to(Vector3(-18000, 0, -250)); Q.start("m05"); ok(await until(func(): return g.mini != null, 20), "Osmund is there"); if g.film: g.film.finish()
	await wait(12.); ok(g.mini != null, "and he fights both"); if g.film: g.film.finish()
	if g.mini: g.mini.cool = 0.; g.mini.hp = 0.; g.mini.die()
	ok(await until(func(): return Q.at("m05") == 3, 30), "beaten"); await wait(6.); var p = Q.live.m05.props[0]; p.use.call(p); ok(await until(func(): return g.film != null, 20), "they wake up"); await wait(3.); if g.film: g.film.finish()
	ok(await until(func(): return Q.step("m05").k == "back", 20), "and it goes on"); Q.finish("m05"); ok(Q.person("Ada Hollis") != null, "Ada is home"); await wait(20.); g.party.stop()
func guest(s):
	s.step = g.at("ch01_1"); s.level = 12; s.pos = [0, 15]; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo"; var Q = g.quests
	await wait(20.); g.party.search(true); ok(await until(func(): return g.party.games.size() > 0, 40), "finds the game"); ok(g.party.join("127.0.0.1"), "knocks"); ok(await until(func(): return g.party.on and g.party.allies.has(1), 20), "gets in"); if not g.party.on: return
	ok(await until(func(): return Q.live.has("m01") and Q.live.m01.props.size() == 6, 200), "sees six mushrooms"); g.go_to(Vector3(-18130, 0, -108)); await wait(2.); ok(Lands.now() == 9 and Lands.realm(9).visible, "walks in the grove")
	Q.touch(Q.live.m01.props[1]); ok(await until(func(): return Q.live.has("m01") and Q.live.m01.props.size() == 5 and Q.at("m01") == 0, 20), "a wrong one is gone and does not count")
	for k in 6:
		if not Quests.on("m01") or Q.step("m01").k != "find": break
		var left: Array = Glow.SIDE[0].steps[0].good.filter(func(i): return not i in g.S.sq.m01.got and not float(i) in g.S.sq.m01.got); if left.is_empty(): await wait(1.); continue
		var at_: Array = Glow.SIDE[0].steps[0].at[left[0]]; for p in Q.live.m01.props: if Vector2(p.pos.x - at_[0], p.pos.z - at_[1]).length() < .5: Q.touch(p); break
		await wait(3.)
	ok(await until(func(): return "m01" in g.S.sqd, 60), "it is finished for him too"); ok(await until(func(): return g.mini != null, 90), "sees Osmund"); if g.film: g.film.finish()
	ok(await until(func(): return g.mini == null, 90), "and sees him rest"); ok(await until(func(): return g.film != null, 90), "sees them wake up"); await wait(2.); if g.film: g.film.finish()
	ok(await until(func(): return "m05" in g.S.sqd, 60), "it is over for both"); ok(await until(func(): return not g.party.on, 100), "comes home"); await wait(2.); ok("m01" in g.S.sqd and "m05" in g.S.sqd and "mini:osmund" in g.S.ledger, "and keeps it all")
