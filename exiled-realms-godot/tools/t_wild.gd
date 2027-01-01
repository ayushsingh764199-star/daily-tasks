extends RefCounted
## Tests for the lands beside the story: the land, its people, its quests from first to last, the villain, the children who come home, and old saves. tests.gd calls run().
var T; var g
func ok(b: bool, s: String): T.ok(b, s)
func wait(n: int): for i in n: g.P.inv = 9.; g.P.hp = g.stat().hp; await T.physics_frame
func free_(x: float, z: float, r := .3) -> bool: var v := Vector3(x, 0, z); return Walls.push(v, r).distance_to(v) < .4
func run(t):
	T = t; g = t.current_scene
	for b in Lands.EXTRA: await land(b)
	# the sea of the islands must not pull back a hero who has travelled on to another land
	g.state = "play"; g.go_to(Vector3(Lands.HOME[12].x, 0, Lands.HOME[12].y), PI); await wait(10)
	g.P.position = Vector3(Lands.HOME[13].x, 0, Lands.HOME[13].y); g.P.set_meta("ok", g.P.position); await wait(10)
	ok(Lands.of(g.P.position.x) == 13, "the sea lets a hero go who has travelled on")
func land(b):
	var i: int = b.N; var X: float = Lands.X[i]; var Q = g.quests; var nm: String = Lands.NAME[i]; var s = g.FRESH.duplicate(true); s.step = g.at("ch01_1"); s.level = Lands.LEVEL[i]; s.weapon = 0; s.armour = 1; s.temper = 4; s.pos = [b.CFG.door[0][1], b.CFG.door[0][2] + 3.]; s.time = 12.; g.begin(s); await wait(20)
	# the way in, and old saves
	var from: int = Lands.of(b.CFG.door[0][1]); var d: Array = g.props.filter(func(p): return p.o.has("wild%d" % i)); ok(d.size() == 1 and free_(b.CFG.door[0][1], b.CFG.door[0][2] + 1.5) and g.wet(b.CFG.door[0][1], b.CFG.door[0][2]) < .1, nm + ": there is one way in")
	ok(Lands.stones() + Lands.every("SHRINES").size() == g.data.shrines.size() and Exile.first_stone() + Last.SHRINES.size() == Lands.stones() and Lands.of(g.data.shrines[Lands.first(i)][0]) == i, nm + ": the waystones of old saves keep their numbers"); ok(Wilds.chests_.slice(0, Wilds.CHESTS.size()) == Wilds.CHESTS and Lands.of(Wilds.chests_[-1][0]) >= Lands.STORY, "and the chests too")
	d[0].use.call(d[0]); await wait(30); ok(Lands.now() == i and Lands.realm(i).visible and not g.land.visible and Lands.first(i) in g.S.lit, nm + ": you arrive, and the first waystone is awake"); var W = Lands.realm(i)
	ok(Lands.way(i, from) != Vector3.INF and Lands.of(Lands.way(from, i).x) == from and Lands.of(Lands.way(7, i).x) == 7, nm + ": the yellow mark knows the way there and back"); ok(g.fx.song == b.CFG.file or g.fx.song == "fight", nm + ": it has its own music (%s)" % g.fx.song)
	# the village
	ok(g.life.homes.size() - W.first_ >= 20, "%s: %d houses to enter" % [Lands.TOWN[i], g.life.homes.size() - W.first_]); ok(g.doors_.list.size() == g.life.homes.size(), "every house has a door"); var fk: Array = g.life.folk.filter(func(f): return Lands.of(f.home.x) == i); ok(fk.size() + b.CFG.story.size() >= 50, "%s: %d people" % [Lands.TOWN[i], fk.size() + b.CFG.story.size()])
	var names := {}; for f in fk: names[f.soul[1]] = 1; ok(f.soul.size() == 11 and Lands.of(f.door.x) == i, "%s has a life and a door" % f.soul[1])
	ok(names.size() == fk.size(), "nobody has the name of somebody else")
	for h in g.life.homes.slice(W.first_): var q := Vector3(h[0].x + sin(h[1]) * .8, 0, h[0].z + cos(h[1]) * .8); ok(free_(q.x, q.z, .28) and g.wet(q.x, q.z) < .01, "nothing stands before door %.0f %.0f" % [q.x, q.z])
	for q in b.CFG.story: ok(free_(X + q[1], q[2]) and g.folk.has(q[0]), q[0] + " is there and stands free")
	for h in b.SHRINES: ok(g.wet(h[0], h[1]) < .01 and free_(h[0] + sin(h[2]) * 2.2, h[1] + cos(h[2]) * 2.2), "waystone %.0f %.0f is on dry, free ground" % [h[0], h[1]])
	for h in b.CHESTS + b.CANDLES + b.CAMPS: ok(g.wet(h[0], h[1]) < .3 and Walls.push(Vector3(h[0], 0, h[1]), .2).distance_to(Vector3(h[0], 0, h[1])) < 1.6 and g.H(h[0], h[1]) < 30., "%.0f %.0f can be reached" % [h[0], h[1]])
	for h in b.SITES: ok(Lands.of(h[2]) == i, h[1] + " lies in the land")
	var inn: Array = g.life.inns[b.CFG.inn]; var k_ := range(g.life.homes.size()).filter(func(n): return g.life.homes[n][0] == inn[0]); ok(k_.size() == 1 and Doors.title(k_[0]) == Doors.INNS[b.CFG.inn], "it has an inn: " + Doors.title(k_[0])); g.go_in(k_[0]); await wait(20)
	ok(g.home != null and g.props.any(func(p): return p.label is String and p.label.begins_with("Beds")), "and you can sleep there"); g.ui.inn = b.CFG.inn; g.ui.screen("inn"); await wait(2); g.ui.shut(); g.leave_home(); g.state = "play"; await wait(3)
	if b.CFG.has("spores"):
		g.go_to(Vector3(X, 0, 150.)); await wait(3); g.P.inv = 0.; W.puff(g.P.position, true); for k in 130: await T.physics_frame
		ok(W.haze > .3 and g.P.hp < g.stat().hp, "a pink cloud hides everything and stings (%.2f, %.2f)" % [W.haze, g.P.hp / g.stat().hp]); W.haze = 0.; g.P.hp = g.stat().hp; W.puff(g.P.position + Vector3(9, 0, 0), true); for k in 130: await T.physics_frame
		ok(W.haze == 0. and g.P.hp >= g.stat().hp * .99, "whoever walks away is not touched")
	if b.CFG.has("rain"):
		ok(W.rain.emitting and W.loops.size() == 2 + Wildland.data_[i].falls.size(), "it rains, and the falls can be heard"); var st: Array = Wildland.data_[i].stream; var mid: int = st.size() / 2 + 6
		g.go_to(Vector3(st[mid][0], 0, st[mid][1])); await wait(10); var x0: float = g.P.position.x; await wait(60); ok(g.P.position.x - x0 > .8, "the river carries him to the east (%.1f m)" % (g.P.position.x - x0))
		g.go_to(Vector3(X - 6., 0, -150.)); await wait(5); for f in g.foes(): f.gone()
		W.crouch(PI, 1.5); ok(W.cat != null, "a leopard crouches"); await wait(110); ok(g.foes().any(func(f): return f.type == "leopard"), "whoever stays in its house has to fight"); for f in g.foes(): f.gone()
		g.go_to(Vector3(X - 6., 0, -150.)); W.crouch(PI, 1.5); ok(W.cat != null, "it says so again"); g.P.position += Vector3(0, 0, 14.); await wait(110); ok(not g.foes().any(func(f): return f.type == "leopard") and (W.cat == null or not W.cat.hold), "whoever walks out of the ring is let go"); if W.cat: W.cat.queue_free(); W.cat = null
	if b.CFG.has("mine"):
		ok(W.loops.size() == 2 + Wildland.data_[i].falls.size(), "the canyon and the falls can be heard"); g.go_to(Vector3(X - 6., 0, -150.)); await wait(5); for f in g.foes(): f.gone()
		g.P.inv = 0.; W.drop(g.P.position, 1.2); for k in 100: await T.physics_frame
		ok(g.P.hp < g.stat().hp and g.P.hp > g.stat().hp * .5, "falling rocks hurt, but not much (%.2f)" % (g.P.hp / g.stat().hp)); g.P.hp = g.stat().hp; W.drop(g.P.position + Vector3(9, 0, 0), 1.2); for k in 100: await T.physics_frame
		ok(g.P.hp >= g.stat().hp * .99, "whoever steps out of the ring is not touched"); await wait(200)
		ok(b.EARS.size() >= 5 and b.EARS.all(func(e): return g.wet(e[0], e[1]) < .1 and g.H(e[0], e[1]) < 30.), "%d stones that listen" % b.EARS.size()); var e: Array = b.EARS[0]; W.ear_t.clear(); for f in g.foes(): f.gone()
		g.go_to(Vector3(e[0], 0, e[1] + 6.)); await wait(3); g.P.crouch = true; g.P.speed = 6.; W.ears(.1); ok(W.ear_t.is_empty(), "whoever creeps past wakes nobody"); g.P.crouch = false; g.P.speed = 2.; W.ears(.1); ok(W.ear_t.is_empty(), "whoever walks softly wakes nobody")
		g.P.speed = 6.; W.ears(.1); ok(W.ear_t.has(0) and g.foes().any(func(f): return f.type == "orer"), "whoever runs past wakes the stone"); var c0: int = g.foes().size(); W.ears(.1); ok(g.foes().size() == c0, "but only one of them"); for f in g.foes(): f.gone()
	if b.CFG.has("tide"):
		ok(W.loops.size() == 2, "the shell and the waves can be heard"); ok(absf(Wildland.ebb - b.CFG.tide) < .01 and g.wet(X + 66., 40.) < .01, "the bay is dry"); var bl: Node = W.get_node("Built"); ok(bl.get_children().any(func(m): return m is MeshInstance3D and m.material_override == load("res://mat/hull.tres") and m.visible) and not bl.get_children().any(func(m): return m is MeshInstance3D and m.material_override == load("res://mat/hullup.tres") and m.visible), "the boats lie on the sand")
		for f in g.foes(): f.gone()
		g.go_to(Vector3(X + 66., 0, 44.)); await wait(5); ok(g.H(g.P.position.x, g.P.position.z) < .3, "he stands on the floor of the sea"); g.P.hp = g.stat().hp; g.P.inv = 0.; W.wave(12., 15.); for k in 90: await T.physics_frame
		ok(g.P.hp < g.stat().hp and g.P.hp > g.stat().hp * .5, "the wave hurts, but not much (%.2f)" % (g.P.hp / g.stat().hp)); for k in 260: await T.physics_frame
		ok(W.roll == null, "and it is gone afterwards"); g.go_to(Vector3(X + 92., 0, -40.)); await wait(5); g.P.hp = g.stat().hp; g.P.inv = 0.; W.wave(12., 15.); for k in 90: await T.physics_frame
		ok(g.P.hp >= g.stat().hp * .99, "whoever stands on an island is not touched"); for k in 260: await T.physics_frame
		g.go_to(Vector3(X + 328., 0, -60.)); await wait(20); ok(absf(g.P.position.x - X) < 100., "whoever walks out to the end is carried home")
	if b.CFG.has("ice"):
		ok(W.said.size() == 14 and W.said.all(func(w): return w[0].visible), "the words hang in the air"); ok(W.note_ and W.get_node("Built").get_children().any(func(m): return m is MeshInstance3D and m.material_override == load("res://mat/held.tres") and m.visible), "and so does her note")
		var w0 = W.said[1]; g.go_to(Vector3(w0[0].position.x, 0, w0[0].position.z)); await wait(4); W.frost(.01); ok(not w0[0].visible and w0[2] > 100., "whoever walks up to one hears it"); w0[2] = .005; W.frost(.02); ok(w0[0].visible, "and later it is there again")
		for w in W.said: ok(Game.wet(w[0].position.x, w[0].position.z) < .1 and Walls.push(Vector3(w[0].position.x, 0, w[0].position.z), .4).distance_to(Vector3(w[0].position.x, 0, w[0].position.z)) < .3, "a word can be reached: " + w[1])
		ok(W.flagged(Vector3(X - 7., 0, -104.)) and not W.flagged(Vector3(X - 40., 0, -160.)), "the flagged paths hold"); ok(W.safe_(Vector3(X + 3., 0, -116.)) and not W.safe_(Vector3(X - 40., 0, -160.)), "a lamp is shelter, the open ice is not")
		g.go_to(Vector3(X - 40., 0, -160.)); await wait(4); for f in g.foes(): f.gone()
		g.P.hp = g.stat().hp; g.P.inv = 0.; W.split(g.P.position, .4); for k in 50: await T.physics_frame
		ok(g.P.hp < g.stat().hp and g.P.hp > g.stat().hp * .6 and W.hole != null, "cold water hurts, but not much (%.2f)" % (g.P.hp / g.stat().hp)); g.P.hp = g.stat().hp; g.P.inv = 0.; var p0: Vector3 = g.P.position; W.split(p0, .4); g.P.position = p0 + Vector3(5., 0, 0); for k in 50: await T.physics_frame
		ok(g.P.hp == g.stat().hp, "whoever gets out of the ring stays dry"); W.hole.set_meta("left", 0.); W.frost(.01); ok(W.hole == null, "and it freezes over again")
		W.gale(30.); W.storm = 1.; W.cold_t = 0.; for k in 20: W.blow_(.1)
		ok(g.P.hp < g.stat().hp and g.P.hp > g.stat().hp * .85, "the storm bites"); g.P.hp = g.stat().hp * .31; W.storm_left = 90.; for k in 600: W.blow_(.1)
		ok(g.P.hp > g.stat().hp * .25, "but it does not kill (%.2f)" % (g.P.hp / g.stat().hp)); g.go_to(Vector3(X + 3., 0, -116.)); await wait(3); g.P.hp = g.stat().hp; W.gale(30.); W.storm = 1.; W.cold_t = 0.; for k in 30: W.blow_(.1)
		ok(g.P.hp == g.stat().hp, "by a lamp it only looks at him"); W.storm_left = 0.; for k in 40: W.blow_(.1)
		ok(W.storm == 0., "and it passes"); W.storm_t = 999.; W.crack_t = 999.
	if b.CFG.has("herd"):
		ok(W.stand.size() == 2 and W.stand[0][1].size() + W.stand[1][1].size() >= 75, "the herd is there"); ok(not W.go_, "and it stands");
		ok(W.stand[0][1].all(func(e): return absf(sin(e[0]) * e[1]) > 7. or cos(e[0]) < 0.), "the road between them is free"); var e: Array = W.stand[0][1][0]; g.go_to(Vector3(b.HERD.at[0] + sin(e[0]) * (e[1] - 3.), 0, b.HERD.at[1] + cos(e[0]) * (e[1] - 3.))); await wait(4); for f in g.foes(): f.gone()
		W.rush_t = 0.; g.P.crouch = true; g.P.speed = 6.; W.graze(.01); ok(W.rush.is_empty(), "whoever creeps past frightens nobody"); g.P.crouch = false; g.P.speed = 2.; W.graze(.01); ok(W.rush.is_empty(), "whoever walks frightens nobody"); g.P.speed = 6.; W.graze(.01); ok(W.rush.size() == 5, "whoever runs past starts them"); g.P.speed = 0.; g.P.vel = Vector3.ZERO; g.P.hp = g.stat().hp; g.P.inv = 0.
		for r in W.rush: r.v = Vector3(0, 0, 11.); r.n.position = g.P.position - Vector3(0, 0, 9.)
		for k in 80: await T.physics_frame
		ok(g.P.hp < g.stat().hp and g.P.hp > g.stat().hp * .5, "being run over hurts, but not much (%.2f)" % (g.P.hp / g.stat().hp)); for k in 260: await T.physics_frame
		ok(W.rush.is_empty(), "and they are gone afterwards"); g.go_to(Vector3(X - 60., 0, -100.)); await wait(4); g.P.hp = g.stat().hp; g.P.inv = 0.; W.twist(g.P.position + Vector3(3., 0, 0), Vector3(-3., 0, 0)); for k in 70: await T.physics_frame
		ok(g.P.hp < g.stat().hp and g.P.hp > g.stat().hp * .8 and W.haze > 0., "the whirl only ruffles his hair"); W.whirl.set_meta("left", 0.); await T.physics_frame; ok(W.whirl == null, "and it goes away")
	# a night attack
	g.go_to(Vector3(X, 0, 30.)); g.start_raid(); await wait(5); ok(g.fight.size() and int(g.fight.land) == i and g.foes().filter(func(f): return f.hp > 0).size() >= 3, "%s can be attacked at night" % Lands.TOWN[i]); for k in 60 * 40:
		await wait(1); if g.fight.is_empty(): break
		if k % 20 == 0: for f in g.foes(): if f.hp > 0: f.hp = 0.; f.die()
	ok(g.fight.is_empty(), "and saved")
	# the quests, one after another
	var step0: int = g.S.step
	for q in b.SIDE:
		g.state = "play"; g.ui.close_all(); g.state = "play"; g.S.level = maxi(g.S.level, q.lv); ok(Q.can(q.id), "%s: “%s” can begin" % [q.id, q.t]); ok(Q.person(q.by) != null, q.by + " asks for it"); if q.has("item"): ok({"c": Side.CHARMS, "h": Side.COATS, "t": Side.TRAILS, "p": {}, "o": {}}[q.item[0]].has(q.item.substr(2)) or q.item[0] in ["p", "o"], q.id + " has a reward")
		Q.take(q.id); await wait(2)
		for n in q.steps.size():
			var st: Dictionary = q.steps[n]; if not Quests.on(q.id) or Q.at(q.id) != n: ok(false, "%s stands at step %s, not %d" % [q.id, Q.at(q.id) if Quests.on(q.id) else "-", n]); break
			ok(Guide.HOW.has(st.k), st.k + " has instructions"); var to: Vector3 = Q.target(q.id); ok(Lands.of(to.x) == i and g.wet(to.x, to.z) < (3. if st.k == "fish" else .5), "%s %d is on dry ground in its land" % [q.id, n]); if st.k != "duel": g.go_to(Vector3(to.x + 1., 0, to.z + 1.)) # there he is already
			await wait(3); g.S.level = 60
			if st.has("look") and st.look != "none" and st.k != "fish" and Q.live.has(q.id) and Q.live[q.id].has("props"): ok(Q.live[q.id].props.all(func(p): return not p.o.has("node") or not is_instance_valid(p.o.node) or p.o.node.get_child_count() > 0), "%s %d: every object can be seen (%s)" % [q.id, n, st.look])
			match st.k:
				"find":
					if st.has("good"):
						ok(st.good.size() < st.at.size() and st.good.all(func(x): return st.looks[x] == st.looks[st.good[0]]) and range(st.at.size()).all(func(x): return x in st.good or st.looks[x] != st.looks[st.good[0]]), q.id + ": the right ones look different from the wrong ones"); var w: int = range(st.at.size()).filter(func(x): return not x in st.good)[0]; Q.found(q.id, w); await wait(1); ok(Q.at(q.id) == n, "a wrong one does not count"); for x in st.good: Q.found(q.id, x); await wait(1)
					else: for x in st.at.size(): var ps: Array = Q.live[q.id].props.filter(func(p): return p.label != null); ps[0].use.call(ps[0]); await wait(2)
				"use": Q.live[q.id].props[0].use.call(Q.live[q.id].props[0])
				"order": for x in st.right: Q.tune(q.id, x); await wait(2)
				"turn":
					for x in st.at.size(): ok(Q.live[q.id].props.size() == st.at.size(), "a stone to turn")
					var seen := {}; var todo := [[st.at.map(func(p): return int(p[2])), []]]; var way = null # find the shortest way
					while todo.size() and way == null:
						var c: Array = todo.pop_front()
						if c[0].all(func(v): return v == 0): way = c[1]; break
						if seen.has(str(c[0])): continue
						seen[str(c[0])] = 1
						for k in st.at.size():
							var m: Array = c[0].duplicate(); for z in [k] + st.link[k]: m[z] = (m[z] + 1) % int(st.n)
							todo.append([m, c[1] + [k]])
					ok(way != null, "%s: the stones can be solved" % q.id)
					if way != null: for k in way: Q.turn(q.id, k)
					await wait(90)
				"talk": ok(Q.person(st.npc) != null, st.npc + " can be asked"); Q.next(q.id)
				"fish": for x in st.n: Q.fished(q.id); await wait(1)
				"kill", "hold":
					for k in 60 * 40:
						await wait(1); if not Quests.on(q.id) or Q.at(q.id) != n: break
						for f in Q.live[q.id].foes: if is_instance_valid(f) and f.hp > 0 and k % 20 == 0: f.hp = 0.; f.die()
				"lead":
					var p = Q.live[q.id].props[0]; p.use.call(p); await wait(5); var L = Q.live[q.id]; g.go_to(Vector3(st.to[0], 0, st.to[1]))
					for k in 60 * 30:
						await wait(1); if Q.at(q.id) != n: break
						for f in L.foes: if is_instance_valid(f) and f.hp > 0: f.hp = 0.; f.die()
				"race":
					var p = Q.live[q.id].props[0]; p.use.call(p); await wait(1); for r in st.pts: g.P.position = Vector3(r[0], g.H(r[0], r[1]), r[1]); await wait(3)
				"chase": for p in st.pts: for k in 60 * 12: g.P.position = Vector3(Q.live[q.id].o.position.x, g.P.position.y, Q.live[q.id].o.position.z) if Q.live.has(q.id) and Q.live[q.id].has("o") else g.P.position; await wait(1); if Q.at(q.id) != n: break
				"duel":
					for k in 90: await wait(1); if g.mini: break
					ok(g.mini != null and g.mini.type == st.who, "%s: %s is waiting (%s, film %s, home %s, fight %s, w %s, at %s, d %.1f)" % [q.id, st.who, g.state, g.film, g.home, g.fight.size(), Q.live[q.id].w if Q.live.has(q.id) else "-", Q.at(q.id), g.P.position.distance_to(to)]); if g.film: g.film.skip(); await wait(5)
					g.respawn(); await wait(10); ok(Q.at(q.id) == n and g.mini == null, "whoever loses can come back"); g.ui.shut(); g.ui.close_all(); g.state = "play"; g.go_to(Vector3(to.x, 0, to.z + 40.)); await wait(5); g.go_to(Vector3(to.x, 0, to.z + 8.)); for k in 60: await wait(1); if g.mini: break
					ok(g.mini != null, "and he is there again"); if g.film: g.film.skip(); await wait(5)
					if g.mini: g.mini.cool = 0.; g.mini.hp = 0.; g.mini.die()
					for k in 60 * 10: await wait(1); if Q.at(q.id) != n: break
				"go": if Q.at(q.id) == n: g.go_to(Vector3(st.at[0], 0, st.at[1])); await wait(3)
				"film":
					for k in 200: await wait(1); if g.film: break
					ok(g.film != null and g.film.shots.size() >= 3, "%s: the film “%s” plays" % [q.id, st.film]); if g.film: for x in g.film.shots.size(): await wait(3); if g.film: g.film.next()
			await wait(4); ok(not Quests.on(q.id) or Q.at(q.id) == n + 1, "%s step %d (%s) can be done" % [q.id, n, st.k])
		Q.finish(q.id); await wait(4); ok(Quests.fin(q.id), q.id + " is finished")
	ok(g.S.step == step0, "the story itself has not moved"); ok(b.after() and b.stage() == 2, nm + ": it is over"); ok(b.HOME.all(func(x): return Q.person(x[1]) != null), "whoever was away has come home"); if b.CFG.has("rain"): ok(not W.rain.emitting and g.wet(X + 8., -319.) < .3 and Wildland.fallen(X) > .4, "the rain has stopped and the river is lower"); if b.CFG.has("mine"): W.ear_t.clear(); g.go_to(Vector3(b.EARS[0][0], 0, b.EARS[0][1] + 6.)); await wait(3); g.P.speed = 6.; W.ears(.1); ok(W.ear_t.is_empty(), "nobody listens any more")
	if b.CFG.has("ice"): W._physics_process(.02); ok(not W.note_ and W.said.all(func(w): return not w[0].visible), "the note is gone, and every word has been said"); W.storm_t = 0.; g.P.speed = 5.; W.blow_(.1); ok(W.storm_left <= 0., "and there are no more storms"); g.P.speed = 0.
	if b.CFG.has("herd"): W._physics_process(.02); ok(W.go_, "the herd walks"); g.go_to(Vector3(b.HERD.at[0], 0, b.HERD.at[1] + 20.)); await wait(3); var a0: float = W.stand[0][1][1][0]; await wait(60); ok(absf(angle_difference(a0, W.stand[0][1][1][0])) * W.stand[0][1][1][1] > .8, "round the tree")
	if b.CFG.has("tide"): W._physics_process(.02); ok(Wildland.ebb < .01 and g.wet(X + 66., 40.) > .5, "the sea is back (%.2f)" % g.wet(X + 66., 40.)); var bl2: Node = W.get_node("Built"); ok(bl2.get_children().any(func(m): return m is MeshInstance3D and m.material_override == load("res://mat/hullup.tres") and m.visible) and not bl2.get_children().any(func(m): return m is MeshInstance3D and m.material_override == load("res://mat/hull.tres") and m.visible), "and the boats float")
	if b.CFG.door.size() > 1: g.go_to(Vector3(b.CFG.door[1][1] + 2., 0, b.CFG.door[1][2] + 2.)); await wait(30); ok(free_(b.CFG.door[1][1], b.CFG.door[1][2] + 1.5) and g.wet(b.CFG.door[1][1], b.CFG.door[1][2]) < .1, nm + ": the second way in stands free"); W.roads(); var d1: Array = g.props.filter(func(p): return p.o.has("wild%d_1" % i)); ok(d1.size() == (1 if Lands.book(Lands.of(b.CFG.door[1][1])).after() else 0), "it opens when the other land is saved"); g.S.sqd.append(Lands.book(Lands.of(b.CFG.door[1][1])).SIDE[4].id); W.roads(); d1 = g.props.filter(func(p): return p.o.has("wild%d_1" % i)); ok(d1.size() == 1, "and there it is"); if d1.size(): d1[0].use.call(d1[0]); await wait(30); ok(Lands.now() == i, "and it leads here")
	ok(b.WHO.keys().all(func(x): return Trials.beaten(x) and x in Trials.open_()), "the villain can be challenged again")
	for f in fk: ok(Lands.book(i).AFTER.size() == 8 and Lands.book(i).TOPIC[1].size() == 6, "people talk about it afterwards"); break
	var L: Array = Pages.seen(); for k in b.FILMS: ok(L.any(func(x): return x[0] == b.FILMS[k][0]), "“%s” can be watched again" % b.FILMS[k][0])
	for sh in Lands.reel(i).arrive() + b.FILMS.keys().reduce(func(a, k): return a + Lands.reel(i).film(k), []) + b.WHO.keys().reduce(func(a, k): return a + Lands.reel(i).meet(k, Vector3(X, 0, 0), 0.), []): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	for q in b.SIDE.slice(0, 5): for x in [q.ask, q.yes, q.thx]: ok(Voice.has(Voice.key(q.by, Voice.clean(x))), "spoken: " + x)
	# the save
	g.save(); var o: Dictionary = g.load_save(); ok(o.sqd.has(b.SIDE[0].id) and Lands.of(float(o.pos[0])) == i, "the save knows all of it"); g.begin(o); await wait(20); ok(Lands.now() == i and b.HOME.all(func(x): return Q.person(x[1]) != null or g.quests.person(x[1]) != null), "and it opens in the same place, with everybody at home")
	if FileAccess.file_exists("user://save.json"): DirAccess.remove_absolute("user://save.json")
