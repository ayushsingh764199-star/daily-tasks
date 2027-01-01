extends SceneTree
## Checks every place a quest uses, then plays all forty side quests from the first word to the reward. -- --test [ids]
var g; var bad := 0; var U; var S
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func fail(t: String): bad += 1; print("BAD ", t)
func wait(n: int): for i in n: await physics_frame
func spot_ok(p, what: String, wet_ok := .5):
	var x: float = p[0]; var z: float = p[1]; if absf(x - Lands.X[Lands.of(x)]) > 330 or z > 204 or z < -460: fail(what + " outside the land")
	if g.wet(x, z) > wet_ok: fail("%s in deep water %.1f" % [what, g.wet(x, z)])
	var q := PhysicsShapeQueryParameters3D.new(); q.shape = SphereShape3D.new(); q.shape.radius = .25; q.collision_mask = 2; q.transform = Transform3D(Basis(), Vector3(x, g.H(x, z) + 1., z))
	if not g.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty(): return "inside"
	return ""
func clear_(p):
	for r in [1., 1.6, 2.2, 3., 4.]:
		for k in 16:
			var q := [snappedf(p[0] + sin(k * TAU / 16) * r, .1), snappedf(p[1] + cos(k * TAU / 16) * r, .1)]; if spot_ok(q, '', 9) == '' and spot_ok([q[0] + .5, q[1]], '', 9) == '' and spot_ok([q[0] - .4, q[1]], '', 9) == '' and g.wet(q[0], q[1]) < .1: return q
	return []
func press(w: Array) -> bool:
	for t in w: if U.press_first(t): return true
	return false
func chat(max_ := 24):
	for i in max_:
		if g.state != "talk": return
		if not press(["It’s done", "I’m here about something", "I’ll do it", "Next"]):
			var bs = U.talkbox.find_children("*", "Button", true, false) if U.talkbox else []; var ok := false
			for b in bs: if not b.disabled and not b.is_queued_for_deletion() and b.text not in ["Who are you?", "What’s on your mind?", "Any news?", "Not now"]: b.pressed.emit(); ok = true; break
			if not ok: press(["Goodbye"])
		await wait(1)
func to(p: Vector3): g.P.position = Vector3(p.x, g.H(p.x, p.z), p.z); g.P.set_meta("ok", g.P.position); g.P.vel = Vector3.ZERO; await wait(2)
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; U = g.ui; var a := OS.get_cmdline_user_args(); var only := a.slice(a.find("--test") + 1); var s = g.FRESH.duplicate(true); s.step = g.at("ch01_5"); s.level = 47 if only.size() and only[0][0] == "y" else 33 if only.size() and only[0][0] in ["k", "i", "p", "y"] else 14; s.weapon = 2 if s.level > 30 else 1; s.armour = 2; s.horse = true; s.pos = [0, 15]; s.time = 10.; g.begin(s); S = g.S; g.Engine if false else null; await wait(5)
	var Q = g.quests; Valley.open(); Caldera.open(); Underworld.open(); Desert.open(); Swamp.open(); Frost.open(); Waste.open(); for b in Lands.EXTRA: Wildland.open(b.N).back()
	await wait(3)
	for id in Q.all:
		var q: Dictionary = Q.all[id]; if not q.has("hero") and Q.person(q.by) == null: fail(id + " giver missing " + q.by)
		var it: String = q.get("item", ""); if it != "":
			var k := it.get_slice(":", 0); var v := it.get_slice(":", 1); if not {"c": Side.CHARMS, "t": Side.TRAILS, "h": Side.COATS, "r": Side.RELICS, "p": {v: 1}, "o": {v: 1}}[k].has(v): fail(id + " item " + it)
		for st in q.steps:
			var pts := []; if st.has("at") and st.at is Array: pts = st.at if st.at[0] is Array else [st.at]
			for p in pts: if spot_ok(p, "%s %s %s" % [id, st.k, p], 1.0) == "inside" and st.k not in ["hold", "kill"]: fail("%s %s %s inside something, try %s" % [id, st.k, p, clear_(p)]) if st.get("look", "none") not in ["none", "rune"] else 0
			if st.has("good"): if st.good.any(func(i): return st.looks[i] != st.looks[st.good[0]]): fail(id + " calls the wrong ones good")
			for p in st.get("pts", []): if spot_ok(p, "%s %s %s" % [id, st.k, p], .9) == "inside": fail("%s point %s inside something" % [id, p])
			if st.get("npc") and Q.person(st.npc) == null: fail(id + " person " + st.npc)
	var W = g.wilds
	for p in W.chests_: if spot_ok(p, "chest %s" % [p], .6) == "inside": fail("chest %s inside, try %s" % [p, clear_(p)])
	for p in W.candles_: if spot_ok(p, "candle %s" % [p], .3) == "inside": fail("candle %s inside, try %s" % [p, clear_(p)])
	for p in W.camps_: spot_ok(p, "camp %s" % [p], .4)
	for h in Side.HERMITS: if spot_ok([h[1], h[2]], "hermit %s" % h[5][1], .2) == "inside": fail("hermit %s inside, try %s" % [h[5][1], clear_([h[1], h[2]])])
	for h in g.data.shrines: spot_ok([h[0] + sin(h[2]) * 2.2, h[1] + cos(h[2]) * 2.2], "stone %s" % [h], .2)
	print("places checked, bad ", bad)
	var order: Array = Q.all.keys(); order.erase("w20"); order.append("w20"); for v in ["v19", "v20", "e19", "e20", "u19", "u20", "d19", "d20", "r19", "r20", "f19", "f20", "a19", "a20"]: order.erase(v); order.append(v)
	order.erase("w18"); order.insert(order.size() - 1, "w18")
	if only.has("bounty"):
		order = []; only = []
		for d in 40: for i in 3: order.append("b%d_%d" % [d + 1, i])
	for id in order:
		if id[0] == "b":
			S.day = int(id.substr(1).get_slice("_", 0)); g.state = "play"; S.level = 4 + randi() % 30; Q.take_bounty(id)
			for st in Q.all[id].steps: for p in (st.at if st.at[0] is Array else [st.at]): if spot_ok(p, id, .3) == "inside": fail("%s %s inside" % [id, p])
		if only.size() and not id in only or id.begins_with("h_"): continue # personal quests: t_oaths.gd
		if id[0] != "b": S.track = "main"
		var q: Dictionary = Q.all[id]
		if id == "w20": S.gems = ["emerald"]
		if id[0] == "v": S.step = g.at("ch02_5"); S.level = maxi(S.level, 20)
		if id[0] == "e": S.step = g.at("ch03_5"); S.level = maxi(S.level, 29)
		if id[0] == "u": S.step = g.at("ch04_5"); S.level = maxi(S.level, 34)
		if id[0] == "d": S.step = g.at("ch05_5"); S.level = maxi(S.level, 40)
		if id[0] == "a": S.step = g.at("ch08_4"); S.level = maxi(S.level, 61)
		if id[0] == "f": S.step = g.at("ch07_5"); S.level = maxi(S.level, 54)
		if id[0] == "r": S.step = g.at("ch06_5"); S.level = maxi(S.level, 47)
		if id in ["m15", "m16", "n15", "n16", "k15", "k16", "i15", "i16", "p15", "p16", "y15", "y16"] and Q.person(q.by) == null: S.sqd.append(id[0] + "05"); Wildland.at[{"m": 9, "n": 10, "k": 11, "i": 12, "p": 13, "y": 14}[id[0]]].setup({})
		if id[0] == "m": S.level = maxi(S.level, 14)
		if id[0] in ["k", "i", "p", "y"]: S.step = maxi(S.step, g.at("ch02_5")); S.level = maxi(S.level, int(q.lv))
		if id[0] == "n": S.step = g.at("ch02_5"); S.level = maxi(S.level, 24); S.weapon = maxi(S.weapon, 1)
		if id in ["u19", "u20"]: S.gems = ["emerald", "moonstone", "topaz", "amethyst"]
		if id in ["d19", "d20"]: S.gems = ["emerald", "moonstone", "topaz", "amethyst", "sapphire"]
		if id in ["a19", "a20"]: S.gems = Lands.GEM.duplicate()
		if id in ["f19", "f20"]: S.gems = Lands.GEM.duplicate()
		if id in ["r19", "r20"]: S.gems = ["emerald", "moonstone", "topaz", "amethyst", "sapphire", "garnet"]
		if id in ["e19", "e20"]: S.gems = ["emerald", "moonstone", "topaz"]
		if id in ["v19", "v20"]: S.gems = ["emerald", "moonstone"]
		for n in q.get("after", []): if not n in ["boss", "bride", "toll", "thread", "crown"] and not Q.fin(n): S.sqd.append(n)
		if id[0] != "b":
			if not Q.can(id): fail(id + " can not be taken"); continue
			S.time = 10.; g.life.n = 0.; var f = Q.person(q.by); if f == null: fail("%s: %s is not there" % [id, q.by]); continue
			f.inside = false; f.off = false; f.a.visible = true; await to(f.position + Vector3(1.6, 0, .8)); g.P.hp = g.stat().hp
			(U.meet(f) if f.soul.size() > 9 else U.talk(key_(q.by))); await wait(2); if f.soul.size() < 10: for z in 12: if press(["Next"]): await wait(1)
			if not press(["Can I help?"]): fail(id + " no offer from " + q.by); U.talk_done(); continue
			await chat(); if not Q.on(id): fail(id + " not taken"); continue
		var guard := 0; var last := -1; var stuck := 0
		while Q.on(id) and guard < 9000:
			guard += 1; g.P.hp = g.stat().hp; g.P.dead = 0
			if g.state == "talk": await chat(); continue
			var st: Dictionary = Q.step(id); var L = Q.live.get(id, {}); if Q.at(id) != last: last = Q.at(id); stuck = 0
			stuck += 1; if stuck > 700: fail("%s stuck at step %d %s" % [id, last, st.k]); print(g.P.position, Q.target(id), L.get("go"), L.get("npc", []).map(func(b): return [b.position, b.sp])); break
			if st.get("night"): S.time = 23.; g.life.n = 1.
			match st.k:
				"turn": # walk to each stone and turn it, along the shortest way there is
					var todo := [[S.sq[id].got.map(func(v): return int(v)), []]]; var seen := {}; var way := []
					while todo.size():
						var c: Array = todo.pop_front(); if c[0].all(func(v): return v == 0): way = c[1]; break
						if seen.has(str(c[0])): continue
						seen[str(c[0])] = 1
						for k in st.at.size():
							var m: Array = c[0].duplicate(); for z in [k] + st.link[k]: m[z] = (m[z] + 1) % int(st.n)
							todo.append([m, c[1] + [k]])
					if way.is_empty(): await wait(60); continue
					await to(Vector3(st.at[way[0]][0] + .9, 0, st.at[way[0]][1] + .5)); var tn = g.nearest(); if tn.is_empty(): fail("%s no stone %d" % [id, way[0]]); break
					tn.go.call(); await wait(20)
				"find", "use", "order", "talk", "fish", "race":
					if st.has("npc"):
						var o = Q.person(st.npc); o.inside = false; o.hide = false; o.a.visible = true; await to(o.position + Vector3(1.5, 0, .8)); (U.meet(o) if o.soul.size() > 9 else U.talk(key_(st.npc))); await wait(2); if o.soul.size() < 10: for z in 12: if press(["Next"]): await wait(1)
						if not press(["I’m here about something"]): fail(id + " nothing to say to " + st.npc); break
						await chat(); continue
					if st.k == "race" and L.t > 0: await to(Q.target(id)); continue
					var t: Vector3 = Q.target(id); await to(t + Vector3(.9, 0, .5)); var n = g.nearest(); if n.is_empty() or n.label not in [st.get("act", ""), "Fish", "Start the race"] and not n.label.begins_with("Talk to"): fail("%s nothing to press at %s, found %s" % [id, t, n.get("label", "none")]); break
					n.go.call(); await wait(1)
					if g.state == "fish":
						for k in 400:
							var F = U.fishing; if F.is_empty(): break
							if F.s == "bite": U.fish_tap()
							elif F.s == "pull" and absf(U.needle() - F.z) < F.w / 2: U.fish_tap()
							elif F.s == "wait": F.t = minf(F.t, .1)
							await process_frame
				"kill", "hold", "go", "back":
					await to(Q.target(id)); await wait(3)
					if L.has("foes"): for e in L.foes: if is_instance_valid(e) and e.hp > 0: e.die()
					if st.k == "back":
						var o = Q.person(q.by); o.inside = false; o.a.visible = true; await to(o.position + Vector3(1.5, 0, .8)); (U.meet(o) if o.soul.size() > 9 else U.talk(key_(q.by))); await wait(2); if o.soul.size() < 10: for z in 12: if press(["Next"]): await wait(1)
						if not press(["It’s done"]): fail(id + " cannot finish"); break
						await chat()
				"lead":
					if not L.get("go"):
						await to(Q.target(id) + Vector3(.8, 0, .4)); var n = g.nearest()
						if n.is_empty() or not n.label.begins_with("Lead"):
							fail("%s nobody to lead, found %s" % [id, n.get("label", "none")]); break
						n.go.call()
					else:
						var d: Vector3 = Q.target(id) - g.P.position; d.y = 0; await to(g.P.position + d.limit_length(9)); await wait(6)
						for e in L.foes:
							if is_instance_valid(e) and e.hp > 0: e.die()
				"chase": await to(Q.target(id)); await wait(8)
				"duel":
					await to(Q.target(id) + Vector3(0, 0, 9)); await wait(4)
					if g.film: g.film.skip(); await wait(3)
					if g.mini and g.mini.hp > 0: g.mini.cool = 0.; g.mini.hp = 0.; g.mini.die(); await wait(60)
				"film": await to(Q.target(id) + Vector3(0, 0, 6)); await wait(3); if g.film: await wait(5); g.film.skip(); await wait(3)
			await wait(1)
		if not Q.fin(id) and not id in S.bdone: fail(id + " not finished"); if Q.on(id): Q.stop(id); S.sq.erase(id)
		else: print("ok ", id, " ", q.t)
	print("finished ", S.sqd.size(), " bad ", bad, " gold ", S.gold, " level ", S.level, " charms ", S.charms.size(), " trails ", S.trails, " coats ", S.coats); quit()
func key_(n: String) -> String: # Sister Elara is "elara" in the lists
	for k in g.D.TALK: if g.D.TALK[k].name == n: return k
	return n.to_lower()
