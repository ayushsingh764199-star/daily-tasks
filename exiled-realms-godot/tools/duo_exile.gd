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
	s.step = g.at("ch09_1"); s.level = 67; s.gems = Lands.GEM.slice(0, 8); s.weapon = 1; s.temper = 29; s.armour = 2; s.pos = [-15998, 90]; Gear.expect(s); g.begin(s); g.go_to(Vector3(-15998, 0, 90)); g.party.me = "Ayo"; ok(Lands.now() == 8, "is in the exile"); ok(g.party.open_game(), "opens a game"); g.wilds.road_t = 9e9; g.wilds.next_z = 9e9
	ok(await until(func(): return g.party.allies.size() == 1, 90), "a friend comes in"); if g.party.allies.is_empty(): return
	var A = g.party.allies.values()[0]; await wait(3.); ok(A.position.distance_to(g.P.position) < 7, "he stands next to us %s" % [A.position]); ok(A.gear.count("/") == 3 and int(A.gear.get_slice("/", 3)) > 0, "and we see his armour and his blade: " + A.gear)
	g.S.step = g.at("ch09_2"); g.setup(); await wait(1.); use("Call the eight"); await wait(3.); ok(g.q().id == "ch09_3" and g.party.mates().size() == 6, "two players and six companions: %d" % g.party.mates().size()); var w := {}; for p in g.heroes(): w[p.hero] = 1
	ok(w.size() == 8, "all eight heroes, each once: %s" % [w.keys()]); for i in 8: use("Wake the platform"); await wait(.6)
	await wait(1.); ok(g.q().id == "ch09_4", "eight platforms"); g.start_boss(); await wait(9.); var b = g.boss; ok(b != null and b is Aurevon, "Aurevon comes"); if b == null: return
	for i in 60 * 300: await physics_frame; immortal(); if b.dealt.size(): break
	ok(b.dealt.size() > 0, "the friend hurts him"); b.hp = b.top * .7; ok(await until(func(): immortal(); return b.phase == 2 and b.seals.size() == 2, 60), "two echoes"); await wait(4.)
	for i in 60 * 90:
		if b.phase != 2: break
		await physics_frame; immortal(); if i % 240 == 0: 
			b.hp = minf(b.hp, b.top * .5)
			for o in b.seals.duplicate(): o.hp = 0.; o.die()
	ok(await until(func(): immortal(); b.hp = minf(b.hp, b.top * .5); return b.phase == 3, 60), "the third part"); await wait(4.); b.crack(); await wait(1.); g.P.position = Vector3(b.anchor(0).x, g.P.position.y, b.anchor(0).z)
	for i in 60 * 36: await physics_frame; immortal(); g.P.inp = Vector2.ZERO; if b.fract <= 0.: break
	ok(b.breaks == 1, "time holds, with a friend on a platform"); b.breaks = 2; b.hp = b.top * .25; ok(await until(func(): immortal(); b.hp = minf(b.hp, b.top * .25); return b.phase == 4, 90), "the last part"); await wait(4.)
	ok(await until(func(): immortal(); return b.sent, 60), "the companions are taken"); ok(await until(func(): immortal(); return not b.sent, 90), "and called back"); b.hp = b.top * .02; ok(await until(func(): immortal(); b.hp = minf(b.hp, b.top * .02); return b.last_, 60), "only all eight can end it")
	for i in 60 * 60:
		if b == null or not is_instance_valid(b) or b.over: break
		await physics_frame; immortal(); g.P.position = Vector3(b.mark(Heroes.ORDER.find(Heroes.mine())).x, g.P.position.y, b.mark(Heroes.ORDER.find(Heroes.mine())).z); if i % 60 == 0: g.P.attack()
	ok(await until(func(): return g.boss == null, 40), "he falls"); await wait(4.); ok(g.q().id == "ch09_5", "the way home is open"); if g.film: g.film.skip()
	await wait(8.); g.party.stop()
func use(t: String):
	for p in g.props.duplicate(): if p.label is String and p.label == t: p.use.call(p); return
	print("host has no ", t, " only ", g.props.map(func(p): return p.label))
func guest(s):
	s.step = g.at("ch01_1"); s.level = 67; s.weapon = 1; s.temper = 29; s.armour = 2; s.gold = 5; Gear.expect(s); s.hero = "seraphina"; s.pos = [0, 15]; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo"
	await wait(20.); g.party.search(true); ok(await until(func(): return g.party.games.size() > 0, 40), "finds the game")
	ok(g.party.join("127.0.0.1"), "knocks"); ok(await until(func(): return g.party.on and g.party.allies.has(1), 20), "gets in"); if not g.party.on: return
	await wait(2.); ok(Lands.now() == 8 and g.P.position.distance_to(g.party.allies[1].position) < 7, "stands in the exile next to the friend %s" % g.P.position)
	ok(await until(func(): return g.boss != null, 500), "goes in to Aurevon"); var b = g.boss; var seen := {}
	for i in 60 * 600:
		if g.boss == null: break
		immortal(); g.P.dead = 0; await physics_frame
		if not is_instance_valid(b): continue
		seen[b.phase] = 1; if b.seals.size(): seen.echoes = 1
		if b.sent: seen.taken = 1
		if b.last_: seen.circle = 1; g.P.inp = Vector2.ZERO; var m = near_mark(b); g.P.position = Vector3(m.x, g.P.position.y, m.z); continue
		if b.fract > 0.: seen.time = 1; g.P.inp = Vector2.ZERO; g.P.position = Vector3(b.anchor(5).x, g.P.position.y, b.anchor(5).z); continue
		chase(b.position, b.r)
	print("guest saw ", seen); ok(g.boss == null and seen.has(4) and seen.has("echoes") and seen.has("time") and seen.has("taken") and seen.has("circle"), "sees every part, and he falls here too"); g.P.inp = Vector2.ZERO; await wait(3.); ok("boss:aurevon" in g.S.ledger, "gets the reward"); ok(g.S.guards == 1 and g.S.seals == 8 and g.S.bag.size() + g.S.stash.size() >= 0, "a relic and the seals: %d %d" % [g.S.guards, g.S.seals]); ok(await until(func(): return not g.party.on, 200), "comes home"); await wait(3.); ok(g.S.step == g.at("ch01_1"), "his own story has not moved")
func near_mark(b) -> Vector3:
	return b.mark(Heroes.ORDER.find(Heroes.mine()))
func chase(p: Vector3, r: float):
	var P = g.P; var v: Vector3 = p - P.position; var y := atan2(v.x, v.z); g.cam_yaw = y; var d := Vector2(v.x, v.z).length() - r; P.inp = Vector2(0, 1) if d > 1.5 else Vector2.ZERO; P.stam = 100; if d < 2.2 and P.move.is_empty(): P.yaw = y; P.attack()
