extends SceneTree
## Two copies of the game play together in the Blackwater Swamp. -- --test host|guest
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
	s.step = g.at("ch06_1"); s.level = 49; s.gems = ["emerald", "moonstone", "topaz", "amethyst", "sapphire"]; s.weapon = 1; s.temper = 21; s.armour = 2; s.pos = [-9998, 20]; g.begin(s); g.go_to(Vector3(-9998, 0, 20)); g.wilds.set_meta("x", 1); g.party.me = "Ayo"; ok(Lands.now() == 5, "is in the swamp"); ok(g.party.open_game(), "opens a game"); g.wilds.road_t = 9e9; g.wilds.next_z = 9e9
	ok(await until(func(): return g.party.allies.size() == 1, 90), "a friend comes in"); if g.party.allies.is_empty(): return
	var A = g.party.allies.values()[0]; await wait(3.); ok(A.position.distance_to(g.P.position) < 7, "he stands next to us %s" % [A.position])
	for k in ["pike", "hobb"]:
		for q in g.foes(): q.gone()
		var st: String = {"pike": "ch06_1b", "hobb": "ch06_4b"}[k]; g.S.step = g.at(st); g.setup(); await wait(1.); var e: Array = g.q().at; g.go_to(Vector3(e[0], 0, e[1] + 9)); g.meet_mini(k, Vector2(e[0], e[1]), 0., 45); await wait(1.); var m = g.mini; ok(m != null, "%s comes" % k); if m == null: continue
		for i in 60 * 90: await physics_frame; immortal(); if m.dealt.size(): break
		ok(m.dealt.size() > 0 and m.hp < m.top, "the friend hurts %s" % k); m.hp = 1; g.P.strike(m, 1., 0); await wait(5.); ok(g.S.step == g.at(st) + 1, "the story goes on after %s" % k); await wait(4.)
	g.S.step = g.at("ch06_5"); g.setup(); await wait(1.); g.start_boss(); await wait(9.); var b = g.boss; ok(b != null and b is Puppeteer, "the Puppeteer comes"); if b == null: return
	for i in 60 * 120: await physics_frame; immortal(); if b.dealt.size(): break
	ok(b.dealt.size() > 0, "the friend hurts the Puppeteer"); b.hp = b.top * .6; ok(await until(func(): immortal(); return b.phase == 2, 40), "his anchors rise"); await wait(3.); for i in 60 * 30: await physics_frame; immortal()
	b.hp = b.top * .25; for o in b.seals.duplicate(): if o.kind == 1: o.die()
	ok(await until(func(): immortal(); b.hp = minf(b.hp, b.top * .25); return b.phase == 3, 60), "the last act starts"); await wait(3.); b.hp = 0; b.die(); await until(func(): return g.boss == null, 20); await wait(4.); ok(g.S.step > g.at("ch06_5"), "the story goes on after him")
	await wait(8.); g.party.stop()
func guest(s):
	s.step = g.at("ch01_1"); s.level = 49; s.weapon = 1; s.temper = 21; s.armour = 2; s.gold = 5; s.pos = [0, 15]; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo"
	await wait(20.); g.party.search(true); ok(await until(func(): return g.party.games.size() > 0, 40), "finds the game")
	ok(g.party.join("127.0.0.1"), "knocks"); ok(await until(func(): return g.party.on and g.party.allies.has(1), 20), "gets in"); if not g.party.on: return
	await wait(2.); ok(Lands.now() == 5 and g.P.position.distance_to(g.party.allies[1].position) < 7, "stands in the swamp next to the friend %s" % g.P.position)
	for k in ["pike", "hobb"]:
		ok(await until(func(): return g.mini != null, 60), "meets %s" % k); var m = g.mini
		for i in 60 * 150:
			if g.mini == null: break
			immortal(); g.P.dead = 0; if is_instance_valid(m): chase(m.position, m.r)
			await physics_frame
		ok(g.mini == null, "%s falls here too" % k); g.P.inp = Vector2.ZERO
	ok(await until(func(): return g.boss != null, 60), "goes in to the Puppeteer"); var b = g.boss; var seen := {}
	for i in 60 * 400:
		if g.boss == null: break
		immortal(); g.P.dead = 0; if is_instance_valid(b): chase(b.position, b.r); seen[b.phase] = 1; if b.seals.size(): seen["thing%d" % b.seals[0].kind] = 1
		if is_instance_valid(b) and not b.bind.is_empty(): seen.bind = 1
		await physics_frame
	print("guest saw ", seen); ok(g.boss == null and seen.has(3), "the Puppeteer falls here too"); g.P.inp = Vector2.ZERO; await wait(3.); ok("boss:puppeteer" in g.S.ledger, "gets the reward"); ok(await until(func(): return not g.party.on, 200), "comes home"); await wait(1.); ok(int(g.S.step) == g.at("ch01_1"), "his own story is where he left it (%d)" % g.S.step)
func chase(p: Vector3, r: float):
	var P = g.P; var v: Vector3 = p - P.position; var y := atan2(v.x, v.z); g.cam_yaw = y; var d := Vector2(v.x, v.z).length() - r; P.inp = Vector2(0, 1) if d > 1.5 else Vector2.ZERO; P.stam = 100; if d < 2.2 and P.move.is_empty(): P.yaw = y; P.attack()
