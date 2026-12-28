extends SceneTree
## One open world, two players who go their own ways. -- --test host|guest  (give each copy its own XDG_DATA_HOME)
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
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.weapon = 1; s.armour = 1; s.seeded = true; s.time = 12.; s.level = 14
	if side == "host": await host(s)
	else: await guest(s)
	print("%s DONE %d checks, %d failed" % [side, n, bad]); quit()
func say(i: int): g.party.shout_.rpc(i) # signals between the two copies: a called-out word
func heard(i: int, sec := 120.) -> bool:
	var w: String = Party.SHOUT[i]; var r := await until(func(): return g.party.allies.values().any(func(p): return p.word == w), sec); for p in g.party.allies.values(): p.word = ""
	return r
func fr(): return g.party.allies.values()[0] if g.party.allies.size() else null
func host(s):
	s.step = g.at("ch01_2"); s.pos = [0, 14]; s.gold = 100; g.begin(s); g.party.me = "Ayo"; ok(g.party.open_game(), "opens his world"); g.wilds.road_t = 9e9
	ok(await until(func(): return g.party.friends().size() == 1, 60), "a friend comes in"); if fr() == null: return
	await heard(0); ok(fr().out.distance_to(g.P.position) > 120, "the friend walks off alone (%s)" % fr().out); var gold: int = g.S.gold
	ok(await until(func(): return g.wilds.camps.values().any(func(c): return c.f.any(func(f): return is_instance_valid(f) and f.position.distance_to(fr().out) < 70)), 20), "a camp wakes up around him")
	var h: int = range(g.life.homes.size()).filter(func(i): return Lands.of(g.life.homes[i][0].x) == 0)[0]; g.go_in(h); ok(g.home != null, "the host sits in a house"); say(0)
	ok(await heard(1), "the friend has fought"); ok(g.S.gold == gold and g.home != null, "his gold is his own"); ok(Quests.on("g01"), "he took a quest in this world, while the host was indoors"); say(1)
	ok(await until(func(): return Quests.fin("g01"), 90), "and finished it"); ok(g.S.gold > gold, "the host is paid too"); g.leave_home(); g.ui.shut(); g.state = "play"
	ok(await heard(2), "the friend goes to the valley"); ok(await until(func(): return Lands.ready_(-2000.), 10) and Lands.of(fr().out.x) == 1 and Lands.now() == 0, "they are in two different lands")
	ok(await until(func(): return g.foes().any(func(f): return Lands.of(f.position.x) == 1), 25), "enemies wake up there too"); ok(Lands.awake == [true, false, false], "but the host's phone only holds its own land"); say(2)
	ok(await heard(3), "the friend fell and woke up"); ok(await until(func(): return g.S.guests.size() == 1, 5), "the world remembers his place %s" % g.S.guests)
	var id: int = g.party.friends()[0]; var where: Vector3 = fr().out; g.party.peer.disconnect_peer(id); ok(await until(func(): return g.party.friends().is_empty(), 10), "the line breaks"); ok(await until(func(): return g.party.friends().size() == 1, 60), "he comes back by himself"); await wait(2.); ok(fr() != null and fr().out.distance_to(where) < 12, "to the place where he was (%s, %s)" % [where, fr().out if fr() else 0])
	g.S.met.append("orsa"); g.S.step = g.at("ch01_2b"); g.setup(); await wait(1.); var e: Array = g.q().at; g.meet_mini("orsa", Vector2(e[0], e[1]), 0., 8); await wait(4.); ok(fr().out.distance_to(g.P.position) < 25, "a villain calls him from far away"); g.P.inv = 999.; await heard(4, 20); g.mini.hp = 1; g.P.strike(g.mini, 1., 0); await wait(6.)
	g.S.ledger.append("boss:morthael"); g.S.met.append("morthael"); g.S.step = g.at("ch02_0"); g.setup(); await wait(1.); gold = g.S.gold; Trials.fight("morthael", 18); await wait(9.); ok(g.boss != null, "a guardian can be fought again together"); say(5); ok(await heard(5), "he is in the fight"); g.boss.phase = 3; g.boss.hp = 0; g.boss.die(); await until(func(): return g.boss == null, 20); await wait(4.); ok(g.S.gold > gold and g.S.step == g.at("ch02_0"), "the prize, and the story stays where it was")
	g.ui.close_all(); g.state = "play"; await wait(2.); g.save(); g.party.stop(); g.party.refill(); await wait(1.); ok(not g.party.on and g.load_save().guests.size() == 1, "the world is closed and saved with his place"); await wait(5.)
func guest(s):
	s.step = g.at("prologue_3"); s.gold = 5; s.pos = [0, 15]; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo"; g.party.search(true)
	ok(await until(func(): return g.party.games.size() > 0, 40), "sees the world"); g.party.join("127.0.0.1"); ok(await until(func(): return g.party.on and g.party.allies.has(1), 20), "gets in"); if not g.party.on: return
	await wait(2.); ok(g.S.step == g.at("ch01_2") and int(g.party.mine.step) == g.at("prologue_3"), "the friend's story here, his own story kept"); g.P.inv = 9999.
	g.go_to(Vector3(-160, 0, 120)); await wait(1.); say(0); await heard(0); g.go_to(Vector3(-150, 0, 150)); var got: int = g.S.gold; var xp: int = g.S.xp + g.S.level * 100000
	ok(await until(func(): return g.foes().any(func(f): return f.position.distance_to(g.P.position) < 60 and not f.c.get("prey")), 25), "sees enemies far from the host"); var f = g.foes().filter(func(x): return x.position.distance_to(g.P.position) < 60 and not x.c.get("prey"))
	if f.size():
		f = f[0]
		for i in 60 * 90:
			if not is_instance_valid(f) or f.hp <= 0: break
			g.P.inv = 9.; chase(f.position, f.r); if i % 400 == 0: g.P.position = f.position + Vector3(1.5, 0, 0)
			await physics_frame
		g.P.inp = Vector2.ZERO; await wait(3.); ok(g.S.xp + g.S.level * 100000 > xp, "beats one alone and learns from it (gold %d to %d)" % [got, g.S.gold])
	ok(g.quests.can("g01"), "the first side quest is open"); g.quests.take("g01"); ok(await until(func(): return Quests.on("g01"), 5), "takes a side quest here"); say(1); await heard(1); got = g.S.gold
	for k in 12: # do every step as a player would: go there and touch, or fight
		if not Quests.on("g01"): break
		var st: Dictionary = g.quests.step("g01"); print("guest step ", st.k, " ", st.t)
		match st.k:
			"back": g.quests.finish("g01")
			"talk": g.go_to(Vector3(st.at[0], 0, st.at[1]) if st.has("at") else g.quests.spot(st.npc)); g.S.sq.g01.pick = 0; g.quests.next("g01")
			"find", "use", "order": var p: Vector3 = g.quests.target("g01"); g.go_to(p); await wait(.3); g.party.ask.rpc_id(1, p)
			"lead":
				var p0: Vector3 = g.quests.target("g01"); g.go_to(p0); await wait(.5); g.party.ask.rpc_id(1, p0); ok(await until(func(): return g.quests.live.g01.get("go", false), 5), "somebody follows him"); var p1: Vector3 = g.quests.target("g01"); for z in 40: g.go_to(g.P.position.move_toward(p1, 9.)); await wait(.5); if not Quests.on("g01") or g.quests.step("g01").k != "lead": break
			"kill":
				g.go_to(Vector3(st.at[0] + 8, 0, st.at[1])); await wait(1.5)
				for i in 60 * 120:
					var l: Array = g.foes().filter(func(x): return x.hp > 0 and not x.c.get("prey") and x.position.distance_to(Vector3(st.at[0], g.H(st.at[0], st.at[1]), st.at[1])) < 40)
					if l.is_empty() and i > 200 or not Quests.on("g01") or g.quests.step("g01").k != "kill": break
					g.P.inv = 9.; if l.size(): chase(l[0].position, l[0].r); if i % 500 == 0: g.P.position = l[0].position + Vector3(1.4, 0, 0)
					await physics_frame
				g.P.inp = Vector2.ZERO
			_: g.go_to(Vector3(st.at[0], 0, st.at[1]))
		await wait(1.2)
	ok(Quests.fin("g01") and g.S.gold > got, "finishes it and is paid"); ok("g01" in g.party.mine.sqd and "g01" in g.load_save().sqd, "it counts in his own story, and is saved")
	g.go_to(Vector3(-2000, 0, -70)); g.S.altar = 25; await wait(2.); say(2); ok(Lands.awake[1] and not Lands.awake[0], "his phone holds only the valley"); ok(await until(func(): return g.foes().any(func(x): return Lands.of(x.position.x) == 1), 40), "enemies wake up around him there"); await heard(2)
	g.P.inv = 0; g.P.hurt(1e6, null); ok(g.P.dead > 0, "falls, with nobody near"); ok(await until(func(): return g.P.dead <= 0, 8), "wakes up by himself"); ok(Vector2(g.P.position.x + 2000, g.P.position.z).distance_to(Vector2(g.data.shrines[25][0] + 2000, g.data.shrines[25][1])) < 4, "at his own last waystone"); await wait(1.); say(3)
	var was: Vector3 = g.P.position; ok(await until(func(): return not g.party.on, 20), "the line breaks"); ok(not g.party.back.is_empty() and int(g.S.step) == g.at("prologue_3"), "home for a moment, still knocking"); ok(await until(func(): return g.party.on and g.party.allies.has(1), 60), "is let in again"); await wait(1.); ok(g.P.position.distance_to(was) < 6, "where he left"); await wait(2.)
	g.P.inv = 9999.; ok(await until(func(): return g.mini != null, 30), "is called to the villain"); await wait(5.); say(4); ok(await until(func(): return g.mini == null, 40), "she falls here too"); ok(await until(func(): return g.boss != null, 40), "is called to the guardian"); await heard(5); say(5); got = g.S.gold; ok(await until(func(): return g.boss == null, 40), "he falls here too"); await wait(3.); ok(g.S.gold > got, "the prize"); ok(await until(func(): return not g.party.on, 60), "the world closes"); await wait(2.); ok(g.party.back.is_empty() and int(g.S.step) == g.at("prologue_3"), "home, and nobody knocks at a closed door (%d)" % g.S.step); ok(g.S.level >= 14 and g.S.gold > 5, "with everything he won")
func chase(p: Vector3, r: float):
	var P = g.P; var v: Vector3 = p - P.position; var y := atan2(v.x, v.z); g.cam_yaw = y; var d := Vector2(v.x, v.z).length() - r; P.inp = Vector2(0, 1) if d > 1.5 else Vector2.ZERO; P.stam = 100; if d < 2.2 and P.move.is_empty(): P.yaw = y; P.attack()
