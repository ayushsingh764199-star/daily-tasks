extends SceneTree
## Four copies in one world. -- --test host | --test guest <number>
var g; var bad := 0; var n := 0; var side := ""
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func ok(c: bool, t: String): n += 1; print("%s %s: %s" % [side, "ok" if c else "FAIL", t]); if not c: bad += 1
func wait(s: float): for i in int(s * 60): await physics_frame
func until(f: Callable, s: float) -> bool:
	for i in int(s * 60):
		if f.call(): return true
		await physics_frame
	return false
func go():
	var a := OS.get_cmdline_user_args(); side = a[a.find("--test") + 1]; await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.weapon = 1; s.armour = 2; s.seeded = true; s.time = 12.; s.level = 20; s.step = g.at("ch02_0"); s.gems = ["emerald"]; s.pos = [0, 14]
	if side == "host": await host(s)
	else: side += a[2]; await guest(s, int(a[2]))
	print("%s DONE %d checks, %d failed" % [side, n, bad]); quit()
func host(s):
	g.begin(s); g.party.me = "Ayo"; g.party.open_game(); g.party.fill(2); ok(await until(func(): return g.party.friends().size() == 3, 120), "three friends and two companions"); var N = g.party; await wait(6.)
	ok(N.friends().all(func(k): return N.allies[k].out.distance_to(g.P.position) > 60), "each of them goes somewhere else"); await wait(12.)
	for k in N.friends(): var o: Vector3 = N.allies[k].out; ok(g.wilds.camps.values().any(func(c): return c.f.any(func(f): return is_instance_valid(f) and f.position.distance_to(o) < 80)), "a camp is awake near %s" % N.allies[k].who)
	print("foes ", g.foes().size(), " nodes ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT)); var t := Time.get_ticks_usec(); for i in 120: g._physics_process(0.); 
	print("host step %.2f ms" % ((Time.get_ticks_usec() - t) / 120000.))
	ok(await until(func(): return N.friends().size() == 2, 60), "one leaves"); g.S.met.append("morthael"); g.S.ledger.append("boss:morthael"); Trials.fight("morthael", 15); await wait(3.); ok(g.boss != null, "a guardian's fight begins with those who are here"); g.P.inv = 999.
	ok(await until(func(): return N.friends().size() == 3, 60), "somebody comes in during the fight"); await wait(10.); ok(N.friends().all(func(k): return N.allies[k].out.distance_to(g.P.position) < 40), "and stands in it"); g.boss.phase = 3; g.boss.hp = 0; g.boss.die(); await wait(9.); N.stop(); await wait(2.)
func guest(s, i: int):
	s.step = 2; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo%d" % i; await come(); var at: Array = Wilds.CAMPS[[0, 3, 8][i]]; await wait(2.); g.P.inv = 9999.; g.go_to(Vector3(at[0] + 34, 0, at[1])); await wait(16.)
	ok(g.foes().any(func(f): return f.position.distance_to(g.P.position) < 60), "sees his camp"); ok(g.party.allies.size() == 5, "sees everybody (%d)" % g.party.allies.size())
	if i == 2: await wait(8.); g.party.goodbye("bye"); ok(int(g.S.step) == 2, "goes home"); await wait(14.); await come(); ok(await until(func(): return g.boss != null, 20), "is taken into the fight"); ok(await until(func(): return g.boss != null and g.state == "play", 20), "and can move")
	else: ok(await until(func(): return g.party.allies.size() == 4, 60), "hears that one left"); ok(await until(func(): return g.boss != null, 60), "is called to the guardian")
	ok(await until(func(): return g.boss == null, 90), "he falls"); ok(await until(func(): return not g.party.on, 40), "the world closes"); await wait(1.); ok(int(g.S.step) == 2, "back in his own world")
func come(): g.party.search(true); await until(func(): return g.party.games.size() > 0, 40); g.party.join("127.0.0.1"); ok(await until(func(): return g.party.on and g.party.allies.has(1), 30), "gets in")
