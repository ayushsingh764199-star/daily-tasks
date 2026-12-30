extends SceneTree
## Two copies of the game play together in Sovereign's Exile. -- --test host|guest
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
func immortal(): g.P.hp = g.stat().hp; g.P.dead = 0
func host(s):
	s.step = g.at("ch03_1"); s.level = 20; s.hero = "draven"; s.weapon = 1; s.armour = 2; s.temper = 9; s.pos = [222, -206]; g.begin(s); g.wilds.set_meta("quiet", true); g.party.me = "Ayo"; ok(g.party.open_game(), "opens a game"); g.wilds.road_t = 9e9; g.wilds.next_z = 9e9; var Q = g.quests
	ok(await until(func(): return g.party.allies.size() == 1, 90), "a friend comes in"); if g.party.allies.is_empty(): return
	Q.take("h_draven"); g.S.sq["h_draven"] = {"i": 1, "got": []}; Q.start("h_draven"); ok(await until(func(): return Q.at("h_draven") == 2, 400), "the friend turned the stones"); await wait(14.)
	ok(Q.at("h_draven") == 2, "guards walk"); g.S.sq["h_draven"] = {"i": 5, "got": []}; g.go_to(Vector3(200, 0, -188)); Q.start("h_draven"); ok(await until(func(): return g.film != null, 20), "the memory begins"); await wait(3.); if g.film: g.film.finish()
	ok(await until(func(): return Quests.fin("h_draven"), 20), "it is finished"); await wait(20.); g.party.stop()
func use(t: String):
	for p in g.props.duplicate(): if p.label is String and p.label == t: p.use.call(p); return
	print("host has no ", t, " only ", g.props.map(func(p): return p.label))
func guest(s):
	s.step = g.at("ch02_1"); s.level = 20; s.weapon = 1; s.hero = "kael"; s.pos = [0, 15]; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo"; var Q = g.quests
	await wait(20.); g.party.search(true); ok(await until(func(): return g.party.games.size() > 0, 40), "finds the game"); ok(g.party.join("127.0.0.1"), "knocks"); ok(await until(func(): return g.party.on and g.party.allies.has(1), 20), "gets in"); if not g.party.on: return
	ok(not Q.can("h_draven"), "Kael cannot begin Draven’s story"); ok(await until(func(): return Q.live.has("h_draven") and Q.live.h_draven.props.size() == 4, 200), "sees four stones"); var way := [0, 0, 0, 0]
	for n in 40:
		if Q.at("h_draven") != 1: break
		var got: Array = g.S.sq["h_draven"].got; var i := -1
		for k in [3, 2, 1, 0]: if got.size() == 4 and int(got[k]) != 0: i = k; break
		if i >= 0: Q.touch(Q.live.h_draven.props[i])
		await wait(1.5)
	ok(await until(func(): return Quests.on("h_draven") and Q.at("h_draven") == 2, 40), "the stones are right here too"); await wait(1.); var b = Q.live.h_draven.npc; ok(b.size() == 4, "sees four guards"); var p0 = b[0].position; await wait(5.); ok(Q.live.h_draven.npc[0].position.distance_to(p0) > .5, "and they walk")
	var sp: int = g.S.sp; ok(await until(func(): return g.film != null, 200), "sees the memory as well"); await wait(2.); if g.film: g.film.finish()
	ok(await until(func(): return g.S.sp == sp + 1, 60), "gets a skill point too"); await wait(3.); ok(await until(func(): return not g.party.on, 100), "comes home"); await wait(2.); ok("h_draven" in g.S.sqd and g.S.sp == sp + 1, "and keeps it")
func near_mark(b) -> Vector3:
	return b.mark(Heroes.ORDER.find(Heroes.mine()))
func chase(p: Vector3, r: float):
	var P = g.P; var v: Vector3 = p - P.position; var y := atan2(v.x, v.z); g.cam_yaw = y; var d := Vector2(v.x, v.z).length() - r; P.inp = Vector2(0, 1) if d > 1.5 else Vector2.ZERO; P.stam = 100; if d < 2.2 and P.move.is_empty(): P.yaw = y; P.attack()
