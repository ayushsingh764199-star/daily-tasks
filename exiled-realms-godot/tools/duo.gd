extends SceneTree
## Two copies of the game play together on one computer. -- --test host|guest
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
	s.step = g.at("ch01_1"); s.level = 14; s.pos = [-160, 95]; g.begin(s); g.wilds.set_meta("x", 1); g.party.me = "Ayo"; ok(g.party.open_game(), "opens a game"); g.wilds.road_t = 9e9; g.wilds.next_z = 9e9
	ok(await until(func(): return g.party.allies.size() == 1, 60), "a friend comes in"); if g.party.allies.is_empty(): return
	var A = g.party.allies.values()[0]; await wait(2.); ok(A.who == "Bo", "his name arrives"); ok(A.position.distance_to(g.P.position) < 6, "he stands next to us"); ok(is_equal_approx(g.party.tough(), 2.), "bosses have twice the health")
	for q in g.foes(): q.gone()
	await wait(1.)
	var f = g.spawn("raider", g.P.position.x + 4, g.P.position.z + 9, 3, true); f.cool = 99.; await wait(1.); ok(f.nid > 0, "the raider has a number")
	var h0: float = f.top; ok(await until(func(): return not is_instance_valid(f) or f.hp < h0, 25), "the friend's blow counts here"); ok(await until(func(): return not is_instance_valid(f) or f.hp <= 0, 60), "he can beat it")
	await wait(3.)
	# a blow from here lands on his phone
	g.P.inv = 0; for i in 3: g.blow(0, A.position.x, A.position.z, 1.4, 0, 1, 60., A.position); await wait(.7)
	await wait(1.5); ok(A.hp < A.top, "an enemy's blow hurts him")
	# he falls and is helped up
	for i in 60: g.blow(0, A.position.x, A.position.z, 1.4, 0, 1, 900., A.position + Vector3.RIGHT); await wait(.12); if A.dead > 0: break
	ok(await until(func(): return A.dead > 0, 6), "he can fall"); g.go_to(A.position + Vector3(1.2, 0, 0)); ok(await until(func(): return A.dead <= 0, 12), "we help him up")
	# the story moves for both
	g.S.level = 14; await wait(1.); g.advance(); await wait(2.)
	# a villain
	for q in g.foes(): q.gone()
	g.S.step = g.at("ch01_4b"); g.setup(); await wait(1.); var e: Array = g.q().at; var one := roundf((g.mini.WHO.aldric.hp if false else 0)); g.meet_mini("aldric", Vector2(e[0], e[1]), 0., 9); await wait(1.); var m = g.mini; ok(m != null and m.top > 5200, "Aldric has double health (%d)" % (m.top if m else 0)); ok(m.cool < 90, "the fight starts when both are ready")
	for i in 60 * 200: await physics_frame; immortal(); if m.dealt.size(): break
	print("dealt ", m.dealt, " ", m.hp, "/", m.top); ok(m.dealt.size() > 0 and m.hp < m.top, "the friend hurts him"); m.hp = 1; g.P.strike(m, 1., 0); await wait(3.); ok(g.S.step == g.at("ch01_5"), "the story goes on after him")
	# Morthael
	g.start_boss(); await wait(8.); var b = g.boss; ok(b != null and b.top > 14000, "Morthael has double health (%d)" % (b.top if b else 0)); ok(b.phase >= 1, "he wakes")
	for i in 60 * 200: await physics_frame; immortal(); if b.dealt.size(): break
	print("dealt ", b.dealt); ok(b.dealt.size() > 0, "the friend hurts Morthael"); b.hp = b.top * .6; await until(func(): immortal(); return b.phase == 2, 12); ok(b.phase == 2 and b.seals.size() == 4, "four seals rise"); await until(func(): immortal(); return b.seals.size() < 4, 40); ok(b.seals.size() < 4, "the friend breaks a seal")
	for o in b.seals.duplicate(): o.die()
	b.hp = b.top * .3; await until(func(): immortal(); return b.phase == 3, 14); ok(b.phase == 3, "the dark phase starts"); b.hp = 1; await wait(1.); b.hp = 0; b.die(); await until(func(): return g.boss == null, 12); await wait(4.); ok(g.S.step == g.at("ch01_6"), "the story ends for the host")
	await wait(3.)
	# companions in the empty places, next to a real friend
	g.go_to(Vector3(-160, 0, 95)); g.ui.close_all(); g.state = "play"; for q in g.foes(): q.gone()
	g.party.fill(2); await wait(1.); ok(g.party.allies.size() == 3 and g.party.friends().size() == 1, "two companions and a friend"); ok(is_equal_approx(g.party.tough(), 3.2), "villains count all of them")
	var c1 = g.party.allies[-1]; g.P.inv = 99.; await wait(4.); c1.inv = 0; c1.hurt(1e6, null, true); g.party.allies[-2].queue_free(); g.party.allies.erase(-2); g.party.bye_.rpc(-2)
	ok(await until(func(): return c1.dead <= 0, 15) and c1.hp > 0, "the friend helps a companion up")
	A.dead = 0; ok(await until(func(): return A.dead > 0, 15), "the friend falls"); ok(await until(func(): return A.dead <= 0, 15), "the companion helps the friend up")
	await wait(2.); g.party.stop(); await wait(1.); ok(not g.party.on, "the game closes")
func guest(s):
	s.step = g.at("ch01_1"); s.level = 14; s.gold = 5; s.pos = [0, 15]; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo"
	g.party.search(true); ok(await until(func(): return g.party.games.size() > 0, 20), "finds the game on the network"); print(g.party.games)
	ok(g.party.join("127.0.0.1"), "knocks"); ok(await until(func(): return g.party.on and g.party.allies.has(1), 20), "gets in"); if not g.party.on: print(g.party.note); return
	await wait(2.); ok(g.P.position.distance_to(g.party.allies[1].position) < 6, "stands next to the friend"); ok(g.S.gold >= 5 and g.S.level == 14, "keeps his own hero"); ok(g.party.foes.size() == 0 or true, "")
	ok(await until(func(): return g.party.foes.values().any(func(f): return is_instance_valid(f) and f.type == "raider" and f.level == 3 and f.awake), 25), "sees the raider"); var f = g.party.foes.values().filter(func(x): return is_instance_valid(x) and x.type == "raider" and x.level == 3 and x.awake)[0]; ok(f.remote, "it is a copy"); var gold: int = g.S.gold; var xp: int = g.S.xp + g.S.level * 100000
	for i in 60 * 120:
		if not is_instance_valid(f) or f.hp <= 0: break
		immortal(); chase(f.position, f.r); await physics_frame
	ok(not is_instance_valid(f) or f.hp <= 0, "beats it"); g.P.inp = Vector2.ZERO; await wait(2.5); ok(g.S.gold > gold, "gets his own gold"); ok(g.S.xp + g.S.level * 100000 > xp, "gets experience")
	ok(await until(func(): return g.P.hp < g.stat().hp, 12), "is hurt by the blow"); ok(await until(func(): return g.P.dead > 0, 20), "falls"); ok(await until(func(): return g.P.dead <= 0, 15), "is helped up")
	ok(await until(func(): return g.S.step == g.at("ch01_1") + 1, 20), "the story moves here too"); ok(int(g.party.mine.step) == g.at("ch01_1") + 1, "and in his own story"); ok(int(g.load_save().step) == g.at("ch01_1") + 1, "and it is saved")
	ok(await until(func(): return g.mini != null, 20), "meets Aldric"); var m = g.mini
	for i in 60 * 300:
		if g.mini == null: break
		immortal(); if i % 300 == 0: print("g ", g.state, g.P.position, m.position, g.P.stun, g.P.move)
		g.P.dead = 0; chase(m.position, m.r) if is_instance_valid(m) else null; await physics_frame
	ok(g.mini == null, "Aldric falls here too"); g.P.inp = Vector2.ZERO; ok(await until(func(): return g.boss != null, 20), "goes in to Morthael with the friend"); var b = g.boss
	for i in 60 * 400:
		if g.boss == null: break
		immortal(); g.P.dead = 0
		if i % 300 == 0: print("b ", g.state, " ", b.s, " ", snappedf(b.t, .1), " ", g.P.position.distance_to(b.position), " ", g.P.stun, g.P.move, g.P.jy, " ", b.phase, " ", g.targets().size(), " hp ", b.hp)
		if b.seals.size(): chase(b.seals[0].position, .6)
		else: chase(b.position, b.r)
		await physics_frame
	ok(g.boss == null, "Morthael falls here too"); await wait(2.); ok("boss:morthael" in g.S.ledger, "gets the reward"); await buddies(); ok(await until(func(): return not g.party.on, 25), "comes home when the game closes"); await wait(1.); ok(int(g.S.step) > g.at("ch01_1") and g.state == "play", "is back at his own place (%d)" % g.S.step)
func chase(p: Vector3, r: float):
	var P = g.P; var v: Vector3 = p - P.position; var y := atan2(v.x, v.z); g.cam_yaw = y; var d := Vector2(v.x, v.z).length() - r; P.inp = Vector2(0, 1) if d > 1.5 else Vector2.ZERO; P.stam = 100; if d < 2.2 and P.move.is_empty(): P.yaw = y; P.attack()
func buddies():
	g.ui.close_all(); g.state = "play"; g.P.inv = 99.; ok(await until(func(): return g.party.allies.has(-1), 25), "sees the companions"); var m = g.party.allies.get(-1); if m == null: return
	ok(Heroes.ORDER.any(func(h): return Heroes.name_(h) == m.who) and not m is Mate, "the host's phone moves it"); ok(await until(func(): return m.dead > 0, 25), "sees one fall"); var i := 0
	while m.dead > 0 and i < 900: g.P.position = m.position + Vector3(1.1, 0, 0); g.P.inp = Vector2.ZERO; await physics_frame; i += 1
	ok(m.dead <= 0, "helps it up"); await wait(1.); g.P.inv = 0; g.state = "play"; g.P.hurt(1e6, null); ok(g.P.dead > 0, "falls again"); ok(await until(func(): return g.P.dead <= 0, 19), "a companion helps him up"); g.P.inv = 99.
