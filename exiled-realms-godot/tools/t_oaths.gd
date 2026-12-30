extends RefCounted
## Tests for the eight personal quests: each one is played from the first step to the last by its own hero. tests.gd calls run().
var T; var g
func ok(b: bool, s: String): T.ok(b, s)
func wait(n: int): for i in n: g.P.inv = 9.; g.P.hp = g.stat().hp; await T.physics_frame
func solve(s: Dictionary) -> Array: # the shortest way through a puzzle, by trying
	var st: Array = s.at.map(func(q): return int(q[2])); var seen := {str(st): []}; var open := [st]
	while open.size():
		var c: Array = open.pop_front(); var way: Array = seen[str(c)]
		if c.all(func(x): return x == 0): return way
		for i in c.size():
			var n := c.duplicate(); for k in [i] + s.link[i]: n[k] = (n[k] + 1) % int(s.n)
			if not seen.has(str(n)): seen[str(n)] = way + [i]; open.append(n)
	return [-1]
func run(t):
	T = t; g = t.current_scene; var Q = g.quests; var ids := {}
	for q in Oaths.LIST:
		ids[q.hero] = 1; ok(Side.CHARMS.has(q.item.substr(2)) and q.steps[-1].k == "film" and q.steps.size() >= 5, q.t + " is complete")
		ok(Oaths.film(q.id).size() == 6 if Oaths.reached(q.land) else true, q.t + " has a memory")
		for s in q.steps: ok(Guide.HOW.has(s.k), "%s: %s has instructions" % [q.id, s.k])
	ok(ids.size() == 8, "one for each of the eight")
	for q in Oaths.LIST:
		var s = g.FRESH.duplicate(true); s.step = g.at("ch09_0"); s.level = q.lv - 1; s.weapon = 5; s.armour = 2; s.temper = 29; s.hero = "lyra" if q.hero != "lyra" else "kael"; s.pos = Oaths.STAGE[q.id].duplicate(); g.begin(s); await wait(30); g.P.hp = g.stat().hp
		ok(not Q.can(q.id), q.id + ": not for somebody else"); g.become(q.hero); ok(not Q.can(q.id), q.id + ": not before its level"); g.S.level = q.lv; ok(Q.can(q.id), q.id + ": now"); var sp0: int = g.S.sp; var gold: int = g.S.gold
		Q.take(q.id); ok(Quests.on(q.id) and g.S.track == q.id, q.id + " begins"); await wait(2)
		g.become("lyra" if q.hero != "lyra" else "kael"); await wait(3); ok(Q.live[q.id].props.is_empty() and Q.words(q.id)[0].begins_with("Change to"), q.id + " waits for its hero"); g.become(q.hero); await wait(2)
		for i in q.steps.size():
			var st: Dictionary = q.steps[i]; if not Quests.on(q.id) or Q.at(q.id) != i: ok(false, "%s stands at step %s, not %d" % [q.id, Q.at(q.id) if Quests.on(q.id) else "-", i]); break
			var to: Vector3 = Q.target(q.id); ok(Lands.of(to.x) == q.land, "%s %d points into its land" % [q.id, i]); g.state = "play"; g.ui.close_all(); g.state = "play"
			if st.k != "sneak": g.go_to(Vector3(to.x + 1., 0, to.z + 1.)); await wait(3)
			g.S.level = 90
			match st.k:
				"find": for n in st.at.size(): var ps: Array = Q.live[q.id].props.filter(func(p): return p.label != null); ps[0].use.call(ps[0]); await wait(2)
				"use": Q.live[q.id].props[0].use.call(Q.live[q.id].props[0])
				"order": for k in st.right: Q.tune(q.id, k); await wait(2)
				"turn":
					var way := solve(st); ok(way != [-1] and way.size() >= 4, "%s: the puzzle can be solved, in %d turns" % [q.id, way.size()]); var L = Q.live[q.id]; Q.turn(q.id, way[0]); ok(g.S.sq[q.id].got != st.at.map(func(x): return int(x[2])), "a stone turns"); for k in way.slice(1): Q.turn(q.id, k)
					ok(L.props.all(func(p): return p.g.get_node("arm/lit").visible), q.id + ": every one glows"); for k in 90: await wait(1); if Q.at(q.id) != i: break
				"talk":
					var f = Q.live[q.id].npc[0]; Q.speak(q.id, f); await wait(2); g.ui.talk_done() if g.ui.has_method("talk_done") else null; g.state = "play"
					if st.has("right"): ok(Q.at(q.id) == i, "waits for the answer")
					Q.next(q.id)
				"kill", "hold":
					for k in 60 * 40:
						await wait(1); if not Quests.on(q.id) or Q.at(q.id) != i: break
						if st.has("herd") and k == 5: ok(Q.live[q.id].npc.size() == 5, "five deer")
						for f in Q.live[q.id].foes: if is_instance_valid(f) and f.hp > 0 and k % 20 == 0: f.hp = 0.; f.die()
				"lead":
					var p = Q.live[q.id].props[0]; p.use.call(p); await wait(5); var L = Q.live[q.id]; g.go_to(Vector3(st.to[0], 0, st.to[1]))
					for k in 60 * 30:
						await wait(1); if Q.at(q.id) != i: break
						for f in L.foes: if is_instance_valid(f) and f.hp > 0: f.hp = 0.; f.die()
				"chase": for p in st.pts: for k in 60 * 12: g.P.position = Vector3(Q.live[q.id].o.position.x, g.P.position.y, Q.live[q.id].o.position.z) if Q.live.has(q.id) and Q.live[q.id].has("o") else g.P.position; await wait(1); if Q.at(q.id) != i: break
				"sneak":
					var L = Q.live[q.id]; g.go_to(Vector3(st.from[0], 0, st.from[1])); await wait(4); var b = L.npc[0]; var fw := Vector3(sin(b.yaw), 0, cos(b.yaw)); g.P.crouch = false; g.P.position = b.position + fw * 6.; for k in 60: await wait(1); if not is_same(Q.live[q.id], L): break
					ok(not is_same(Q.live[q.id], L) and g.P.position.distance_to(Vector3(st.from[0], g.P.position.y, st.from[1])) < 4., "a guard sees him, and he has to begin again"); L = Q.live[q.id]; b = L.npc[0]; fw = Vector3(sin(b.yaw), 0, cos(b.yaw)); g.P.crouch = true; g.P.position = b.position + fw * 7.; await wait(8); ok(L.see < .1, "crouching in the grass, he is not seen"); g.P.position = b.position - fw * 3.; g.P.crouch = false; await wait(10); ok(L.see < .1, "nor behind their backs")
					L.props[0].use.call(L.props[0])
				"film":
					for k in 200: await wait(1); if g.film: break
					ok(g.film != null and g.film.shots.size() == 6, q.id + ": he remembers"); if g.film: for sh in g.film.shots.size(): await wait(3); if g.film: g.film.next()
			await wait(4)
			if st.k != "film": ok(Quests.on(q.id) and Q.at(q.id) == i + 1, "%s step %d (%s) can be done" % [q.id, i, st.k])
		await wait(10); ok(Quests.fin(q.id) and not Quests.on(q.id), q.id + " is finished"); ok(g.S.sp >= sp0 + 1 and g.S.gold > gold, q.id + " pays"); ok(q.item.substr(2) in g.S.charms or g.S.spoil.any(func(x): return x[0] == q.item) or g.spoils.get_child_count() > 0 or g.props.any(func(p): return p.o.has("spoil")), q.id + ": its keepsake is somewhere"); ok(not Q.can(q.id), q.id + ": only once"); g.wilds.clear()
