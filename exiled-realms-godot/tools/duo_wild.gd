extends SceneTree
## Two copies of the game play together in a land beside the story. -- --test host|guest [9|10|11|12|13|14]
var J := false; var LN := 9; var one := "m01"; var end := "m05"; var foe := "osmund"; var duel := 2; var look_ := [-18130, -108]; var who := "Ada Hollis"; var b0 := 0; var lv := 12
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
	var a := OS.get_cmdline_user_args(); side = a[a.find("--test") + 1]; J = "10" in a; if J: LN = 10; one = "n02"; end = "n05"; foe = "teague"; duel = 1; look_ = [-20150, 92]; who = "Robin Marlow"; lv = 24
	if "14" in a: LN = 14; one = "y02"; end = "y05"; foe = "eira"; duel = 1; b0 = 2; look_ = [Hark.SIDE[1].steps[2].at[0][0] - 3., Hark.SIDE[1].steps[2].at[0][1] - 3.]; who = "Elias Vintersang"; lv = 48
	if "13" in a: LN = 13; one = "p02"; end = "p05"; foe = "sefu"; duel = 1; b0 = 1; look_ = [Drummer.SIDE[1].steps[1].at[0][0] - 3., Drummer.SIDE[1].steps[1].at[0][1] - 3.]; who = "Baraka Nnadi"; lv = 40
	if "12" in a: LN = 12; one = "i02"; end = "i05"; foe = "marisol"; duel = 1; b0 = 1; look_ = [Ebb.SIDE[1].steps[1].at[0][0] + 5., Ebb.SIDE[1].steps[1].at[0][1] + 4.]; who = "Jem Quay"; lv = 36
	if "11" in a: LN = 11; one = "k02"; end = "k05"; foe = "ephraim"; duel = 1; b0 = 1; look_ = [Copper.SIDE[1].steps[1].at[0][0], Copper.SIDE[1].steps[1].at[0][1] + 6.]; who = "Briony Coll"; lv = 32
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; g.land.set_process(true); var s = g.FRESH.duplicate(true); s.weapon = 1; s.armour = 1; s.seeded = true; s.time = 12.
	if side == "host": await host(s)
	else: await guest(s)
	print("%s DONE %d checks, %d failed" % [side, n, bad]); quit()
func host(s):
	s.step = g.at("ch01_1"); s.level = lv; s.temper = 6; s.pos = [Lands.X[LN], 60]; s.sqd = ["y01", "y03"] if LN == 14 else ["p01", "p03"] if LN == 13 else ["i01", "i03"] if LN == 12 else ["k01", "k03"] if LN == 11 else ["n01", "n03"] if J else ["m02", "m03"]; g.begin(s); g.wilds.set_meta("quiet", true); g.party.me = "Ayo"; ok(g.party.open_game(), "opens a game there"); g.wilds.road_t = 9e9; g.wilds.next_z = 9e9; var Q = g.quests
	ok(await until(func(): return g.party.allies.size() == 1, 90), "a friend comes in"); if g.party.allies.is_empty(): return
	Q.take(one); if b0: g.S.sq[one] = {"i": b0, "got": []}; Q.start(one); await wait(2.); if g.film: g.film.finish()
	ok(await until(func(): return Q.at(one) == b0 + 1 or Q.step(one).k == "back", 400), "the friend picked the three right ones"); while Quests.on(one) and Q.step(one).k == "find": Q.found(one, range(3).filter(func(x): return not x in g.S.sq[one].got and not float(x) in g.S.sq[one].got)[0]); await wait(1.)
	Q.finish(one); await wait(4.)
	g.S.sqd.append(end[0] + "04"); Q.take(end); g.S.sq[end] = {"i": duel, "got": []}; g.go_to(Vector3(Lands.X[LN], 0, -262 if LN > 9 else -250)); Q.start(end); ok(await until(func(): return g.mini != null, 20), "the villain is there"); if g.film: g.film.finish()
	await wait(12.); ok(g.mini != null, "and he fights both"); if g.film: g.film.finish()
	if g.mini: g.mini.cool = 0.; g.mini.hp = 0.; g.mini.die()
	ok(await until(func(): return Q.at(end) == duel + 1, 30), "beaten"); await wait(6.); if J: for x in [1, 0, 3, 2]: Q.tune(end, x); await wait(.6)
	if LN >= 11: # three places to dig, one is right, and then the noise brings them all
		g.go_to(Vector3(Lands.X[LN], 0, -312.)); await wait(1.)
		if LN in [11, 13, 14]:
			for x in Q.step(end).good: Q.found(end, x); await wait(.5)
		else: Q.stop(end); g.S.sq[end] = {"i": 3, "got": []}; Q.start(end); g.party.boards() if g.party.has_method("boards") else null
		ok(await until(func(): return Q.at(end) == 3, 20), "the right place is found")
		for k in 90:
			if Q.at(end) != 3 or not Quests.on(end): break
			for f in g.foes(): if f.hp > 0: f.hp = 0.; f.die()
			g.P.hp = g.stat().hp; await wait(1.)
		ok(Q.at(end) == 4 or g.film != null, "and hold it")
	await wait(2.); if LN < 11: Q.live[end].props[0].use.call(Q.live[end].props[0])
	ok(await until(func(): return g.film != null, 20), "they wake up"); await wait(3.); if g.film: g.film.finish()
	ok(await until(func(): return Q.step(end).k == "back", 20), "and it goes on"); Q.finish(end); ok(Q.person(who) != null, who + " is home"); await wait(20.); g.party.stop()
func guest(s):
	s.step = g.at("ch01_1"); s.level = 12; s.pos = [0, 15]; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo"; var Q = g.quests
	await wait(20.); g.party.search(true); ok(await until(func(): return g.party.games.size() > 0, 40), "finds the game"); ok(g.party.join("127.0.0.1"), "knocks"); ok(await until(func(): return g.party.on and g.party.allies.has(1), 20), "gets in"); if not g.party.on: return
	var n0: int = Lands.book(LN).SIDE[1 if LN > 9 else 0].steps[b0].at.size()
	ok(await until(func(): return Q.live.has(one) and Q.at(one) == b0 and Q.live[one].props.size() == n0, 200), "sees all of them (%s, live %s)" % [g.S.sq, Q.live.keys()]); g.go_to(Vector3(look_[0], 0, look_[1])); await wait(2.); ok(Lands.now() == LN and Lands.realm(LN).visible, "walks there")
	var wr: int = range(n0).filter(func(i): return not i in Lands.book(LN).SIDE[1 if LN > 9 else 0].steps[b0].good)[0]; Q.touch(Q.live[one].props[wr]); ok(await until(func(): return Q.live.has(one) and Q.live[one].props.size() == n0 - 1 and Q.at(one) == b0, 20), "a wrong one is gone and does not count")
	for k in 6:
		if not Quests.on(one) or Q.step(one).k != "find": break
		var left: Array = Lands.book(LN).SIDE[1 if LN > 9 else 0].steps[b0].good.filter(func(i): return not i in g.S.sq[one].got and not float(i) in g.S.sq[one].got); if left.is_empty(): await wait(1.); continue
		var at_: Array = Lands.book(LN).SIDE[1 if LN > 9 else 0].steps[b0].at[left[0]]; for p in Q.live[one].props: if Vector2(p.pos.x - at_[0], p.pos.z - at_[1]).length() < .5: Q.touch(p); break
		await wait(3.)
	ok(await until(func(): return one in g.S.sqd, 60), "it is finished for him too"); ok(await until(func(): return g.mini != null, 90), "sees the villain"); if g.film: g.film.finish()
	ok(await until(func(): return g.mini == null, 90), "and sees him rest"); ok(await until(func(): return g.film != null, 90), "sees them wake up"); await wait(2.); if g.film: g.film.finish()
	ok(await until(func(): return end in g.S.sqd, 60), "it is over for both"); ok(await until(func(): return not g.party.on, 100), "comes home"); await wait(2.); ok(one in g.S.sqd and end in g.S.sqd and "mini:" + foe in g.S.ledger, "and keeps it all")
