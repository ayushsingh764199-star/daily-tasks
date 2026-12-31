extends RefCounted
## The Stair of 300 steps, and the second exile. Started by tests.gd (and alone: tests.gd -- stair).
var T; var g
func ok(c: bool, t: String): T.ok(c, t)
func ok2(c: bool, t: String): if not c: T.ok(false, t)
func wait(n: int): for i in n: await T.process_frame
func run(t):
	T = t; g = Game.I; var S = g.S
	# --- the numbers: every step asks for more than the one before
	var last := -1e9; var bad := 0; var names := {}; var kinds := {}; var rules := {}; var folk := {}
	for n in range(1, Stair.LAST + 1):
		var a := Stair.asks(n); if a <= last: bad += 1
		last = a; var p := Stair.plan(n); names[Stair.title(n)] = 1; kinds[p.type] = 1
		for x in p.rules: rules[x] = 1
		for w in p.waves: for k in w: if not Foe.KIND.has(k): ok(false, "step %d: nobody is called %s" % [n, k])
		if p.type == "boss": folk[p.who] = 1
		if str(p) != str(Stair.plan(n)): ok(false, "step %d is not the same twice" % n)
		if Stair.fix(n) < .2 or Stair.fix(n) > 6.: ok(false, "step %d has a strange correction: %f" % [n, Stair.fix(n)])
	ok(bad == 0, "every one of the 300 steps asks for more than the one before (%d do not)" % bad); ok(Stair.fixes.size() == Stair.LAST, "every step has been weighed"); ok(names.size() > 110, "many different steps (%d)" % names.size()); ok(kinds.size() == Stair.TYPES.size() and rules.size() == Stair.RULES.size(), "every kind and every rule is used"); ok(folk.size() == 30, "thirty old acquaintances, each of them once (%d)" % folk.size())
	ok(Stair.level(1) == 3. and Stair.level(300) == 100., "from level 3 to level 100"); var q0 := Stair.need(1); for n in range(2, 301): var q := Stair.need(n); ok2(not (q.level < q0.level or q.weapon < q0.weapon or q.armour < q0.armour or q.temper < q0.temper or q.temper > 50), "step %d wants less gear than the one before" % n); q0 = q
	for n in Stair.GIFTS: var w: String = Stair.GIFTS[n]; ok({"c": Side.CHARMS, "t": Side.TRAILS, "h": Side.COATS}.get(w[0], {w.get_slice(":", 1): 1}).has(w.get_slice(":", 1)), "the gift of step %d exists" % n)
	# --- one step, from the page to the prize
	S.step = maxi(S.step, g.at("ch02_5")); S.weapon = maxi(1, S.weapon); S.armour = 2; S.level = 40; S.stair = 0; S.stair_t = {}; g.go_to(Vector3(2, 0, 14)); await wait(3)
	g.ui.inn = 0; g.ui.screen("inn"); await wait(2); ok(g.ui.find_child("stair_open", true, false) != null, "the inn knows the door"); g.ui.screen("stair"); await wait(2); var b = g.ui.find_child("stair_go", true, false); ok(b != null and not b.disabled, "and the way down is open")
	b.pressed.emit(); await wait(4); ok(g.deep is Stair and g.deep.floor_ == 1 and g.P.position.x > 900., "he stands on step 1"); ok(not g.land.visible, "nothing of the village can be seen"); var gold: int = S.gold; var x = g.deep
	g.P.position = Vector3(Stair.HUB.x + 60., 0, Stair.HUB.y); x.bound(g.P); ok(Vector2(g.P.position.x, g.P.position.z).distance_to(Stair.HUB) <= Stair.R, "nobody walks off the edge")
	g.save(); ok(absf(S.pos[0] - 2.) < 3., "the save says that he is in the village"); x.tick(2.); ok(x.foes.size() >= 3, "somebody is there"); ok(x.foes.all(func(f): return f.position.distance_to(Vector3(Stair.HUB.x, 0, Stair.HUB.y)) < Stair.R), "on the floor")
	for f in x.foes: f.die()
	await wait(3); x.tick(.1); ok(x.won_ and int(S.stair) == 1 and S.gold > gold, "won, and paid"); ok(S.stair_t.has("1"), "with a time"); for i in 12: x.tick(.2)
	ok(g.ui.open == "stair_end", "the page comes by itself (%s)" % g.ui.open); g.ui.close_all(); g.state = "play"; var p1 := Stair.prize(1); ok(p1.gold < Stair.prize(2).gold, "a second time pays less")
	# --- a villain, a fall, and the way back
	S.stair = 9; x.step_(10); await wait(2); x.tick(2.); ok(g.mini != null and g.mini.type == Stair.villains()[0], "an old acquaintance on step 10"); var led: int = S.ledger.size(); g.mini.hp = 0.; g.mini_down(g.mini); await wait(3); x.tick(.1); ok(x.won_ and int(S.stair) == 10 and g.mini == null, "he is beaten"); ok(S.ledger.size() == led, "and the story does not hear of it")
	g.ui.close_all(); g.state = "play"; x.step_(11); await wait(2); x.tick(2.); g.P.hp = 0.; g.P.dead = 3.7; g.respawn(); ok(g.deep == x and g.P.dead <= 0. and not x.won_ and int(S.stair) == 10, "whoever falls loses nothing, and stays"); for i in 5: x.tick(.2)
	g.ui.close_all(); g.state = "play"
	# --- the rules
	var with := func(r: String) -> int: return range(1, 301).filter(func(n): return r in Stair.plan(n).rules and Stair.plan(n).type != "boss")[0]
	S.stair = 299; x.step_(with.call("dry")); g.P.hp = g.stat().hp * .4; g.P.pot = 0.; S.pots.health_small = 3; g.P.potion(); ok(S.pots.health_small == 3, "no potions on a dry step"); x.step_(with.call("hush")); g.P.mana = g.stat().mana; g.P.cd = [0., 0., 0., 0.]; g.P.skill(1); ok(g.P.move.is_empty(), "no special attacks on a silent one")
	x.step_(with.call("clock")); await wait(2); x.tick(2.); ok(x.left_ > 60., "a clock"); x.left_ = .05; x.tick(.1); ok(not x.won_ and x.done_ > 0., "and it closes the door"); x.step_(with.call("ring")); await wait(2); x.tick(2.); for i in 60: x.tick(.5); if x.done_ > 0.: break
	ok(x.rad < Stair.R, "a floor that shrinks (%.1f)" % x.rad); x.step_(with.call("stones")); await wait(2); x.tick(2.); g.P.inv = 0.; g.P.hp = g.stat().hp; x.stone_t = 0.; var d0: int = g.fx.decals.size(); x.tick(.05); ok(g.fx.decals.size() > d0, "a ring where the stone will fall")
	x.step_(with.call("swift")); await wait(2); x.tick(2.); ok(x.foes[0].c.sp > Foe.KIND[x.foes[0].type].sp * 1.2, "faster ones"); x.step_(with.call("mourn")); await wait(2); x.tick(2.); x.tick(.01); var f0 = x.foes[-1]; var d1: float = f0.c.dmg; x.foes[0].hp = 0.; x.tick(.01); ok(f0.c.dmg > d1, "and angrier ones")
	for i in 15: x.step_(i * 20 + 1); await wait(1); x.tick(2.); ok(x.look_ == Stair.ORDER[i] and x.foes.size() > 0, "a floor that remembers %s" % Lands.NAME[Stair.ORDER[i]]); x.mood()
	x.step_(300); ok(x.end_film().size() == 4, "the bottom has a film"); x.leave(); await wait(3); ok(g.deep == null and Vector2(g.P.position.x - 2., g.P.position.z - 14.).length() < 4., "back where he came from"); ok(g.land.visible and g.life.folk.all(func(f): return f.process_mode == Node.PROCESS_MODE_INHERIT), "and the village goes on")
	# --- the second exile
	S.exile = 0; S.level = 70; ok(Game.risen(5) == 5 and g.foe_level(4) == 4, "in the first exile everybody is what he is"); S.exile = 1; ok(Game.risen(5) >= 60 and Game.risen(5) < 70, "in the second, the first raider is nearly as strong as the hero (%d)" % Game.risen(5)); var r0 := 0; for l in range(1, 101): ok2(Game.risen(l) >= r0 and Game.risen(l) >= l, "risen(%d) falls" % l); r0 = Game.risen(l)
	ok(g.foe_level(4) >= 60, "also out in the fields"); ok(Game.pay(100, .1) > 400 and Game.pay(0, .1) == 0, "and it pays"); g.meet_mini("garrick", Vector2(-8.95, -33.5), 0., 5); await wait(2); ok(g.mini.level >= 60, "Garrick has grown as well (%d)" % g.mini.level); g.mini.gone(); g.mini = null; S.level = 1; ok(Game.risen(5) == 5, "but never for a beginner"); S.exile = 0; S.level = 40
	S.stair = 37; S.stair_t = {"5": 12.5}; S.gems = ["emerald"]; g.again(); ok(int(g.S.get("stair", 0)) == 37 and g.S.stair_t.has("5"), "the stair goes with him into the second exile"); if g.film: g.film.finish()
	await wait(2); g.S.exile = 0
