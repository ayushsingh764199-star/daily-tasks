extends SceneTree
## A visiting friend does side quests of every kind in somebody else's world, alone, while the host stands at home. -- --test host|guest [count]
var g; var bad := 0; var n := 0; var side := ""
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func ok(c: bool, t: String): n += 1; if not c: bad += 1; print("%s FAIL: %s" % [side, t])
func wait(s: float): for i in int(s * 60): await physics_frame
func until(f: Callable, s: float) -> bool:
	for i in int(s * 60):
		if f.call(): return true
		await physics_frame
	return false
func go():
	var a := OS.get_cmdline_user_args(); side = a[a.find("--test") + 1]; await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.weapon = 1; s.armour = 2; s.seeded = true; s.time = 12.; s.level = 60; s.step = g.at("end"); s.horse = true; s.gems = ["emerald", "moonstone", "topaz"]
	if side == "host": await host(s)
	else: await guest(s)
	print("%s DONE %d checks, %d failed" % [side, n, bad]); quit()
func host(s):
	s.pos = [0, 14]; g.begin(s); g.party.me = "Ayo"; g.party.open_game(); Lands.open(-2000.); Lands.open(-4000.); g.wilds.next_z = 9e9; await until(func(): return g.party.friends().size() == 1, 60)
	while g.party.friends().size(): # quest enemies fall by themselves: this test is about the steps
		await wait(.5); g.P.inv = 9.; g.P.dead = 0; g.P.hp = g.stat().hp
		for L in g.quests.live.values(): for f in L.foes: if is_instance_valid(f) and f.hp > 0: f.die()
		var night := false
		for id in g.quests.live: if g.quests.step(id).get("night"): night = true
		g.S.time = 23. if night else 12.; g.life.n = 1. if night else 0.
func guest(s):
	s.pos = [0, 15]; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo"; g.party.search(true); await until(func(): return g.party.games.size() > 0, 40); g.party.join("127.0.0.1"); await until(func(): return g.party.on and g.party.allies.has(1), 20); await wait(2.)
	var Q = g.quests; var kinds := {}; var a := OS.get_cmdline_user_args(); var most: int = int(a[2]) if a.size() > 2 else 99; var done := 0
	var all_: Array = Q.all.keys(); if a.has("back"): all_.reverse()
	for id in all_:
		if done >= most: break
		var fresh_ := false
		for st in Q.all[id].steps: if not kinds.has(st.k) or most == 99: fresh_ = true
		if not fresh_ or not Q.can(id): continue
		done += 1; var gold: int = g.S.gold; Q.take(id); if not await until(func(): return Quests.on(id), 6): ok(false, id + " is not taken"); continue
		var t := 0
		while Quests.on(id) and t < 40:
			t += 1; g.P.inv = 9.; g.P.hp = g.stat().hp; g.P.dead = 0; var i0: int = Q.at(id); var got0: int = g.S.sq[id].got.size(); var st: Dictionary = Q.step(id); kinds[st.k] = 1
			match st.k:
				"back": Q.finish(id)
				"talk": g.go_to(Q.target(id)); await wait(.3); g.S.sq[id].pick = 0; Q.next(id)
				"find", "use", "order": g.go_to(Q.target(id)); await wait(.25); press(id)
				"fish": Q.fished(id)
				"chase": if Q.live.has(id) and Q.live[id].has("o"): var o: Node3D = Q.live[id].o; g.go_to(o.position); await wait(.4)
				"race":
					if Q.live[id].t <= 0: var p2 := Vector3(st.at[0], 0, st.at[1]); g.go_to(p2); await wait(.4); press(id); await until(func(): return Q.live.has(id) and Q.live[id].t > 0, 4)
					for z in 60:
						if not Q.live.has(id) or Q.step(id).k != "race" or Q.live[id].t <= 0: break
						var r: Array = st.pts[mini(Q.live[id].n, st.pts.size() - 1)]; g.go_to(Vector3(r[0], 0, r[1])); await wait(.35)
				"lead":
					if not Q.live[id].get("go"): var p3: Vector3 = Q.target(id); g.go_to(p3); await wait(.4); press(id); ok(await until(func(): return Q.live.has(id) and Q.live[id].get("go", false), 5), id + ": nobody follows")
					for z in 90:
						if not Q.live.has(id) or Q.step(id).k != "lead": break
						g.go_to(g.P.position.move_toward(Q.target(id), 14.)); await wait(.35)
				_: g.go_to(Vector3(st.at[0], 0, st.at[1])); await wait(1.)
			await until(func(): return not Quests.on(id) or Q.at(id) != i0 or g.S.sq[id].got.size() != got0, 12 if st.k in ["hold", "go", "kill"] else 3)
		ok(not Quests.on(id) and Quests.fin(id), "%s stops at step %s" % [id, Q.step(id) if Quests.on(id) else "?"]); ok(g.S.gold > gold, id + " does not pay")
		if Quests.on(id): break
	await wait(1.); print("guest finished ", done, " quests with ", kinds.keys()); g.party.stop()
func press(id: String): # the nearest thing of this quest
	var b := {}; var bd := 1e9
	if not g.quests.live.has(id): return
	for q in g.quests.live[id].props:
		var d: float = q.pos.distance_to(g.P.position)
		if q.label != null and d < bd: bd = d; b = q
	if b.size(): g.quests.touch(b)
