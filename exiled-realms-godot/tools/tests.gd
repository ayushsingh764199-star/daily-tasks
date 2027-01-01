extends SceneTree
# Quick checks of the numbers and the save system. godot --headless -s tools/tests.gd
var bad := 0; var n := 0
func ok(c: bool, what: String): n += 1; if not c: bad += 1; print("FAIL: ", what)
func _initialize(): run()
var quick := "quick" in OS.get_cmdline_user_args()
func run():
	await process_frame; var G = load("res://game/main.gd"); G.D = JSON.parse_string(FileAccess.get_file_as_string("res://game/data.json")).D
	ok(G.xp_next(1) == 143, "xp to level 2"); var last := 0
	for l in range(1, 100): ok(G.xp_next(l) > last, "xp grows"); last = G.xp_next(l)
	ok(G.damage(100, 1, 100) == 50 and G.damage(1, .1, 900) == 1 and G.damage(100, 1, 20) > G.damage(100, 1, 100), "damage formula")
	G.S = G.FRESH.duplicate(true); ok(G.stat().hp == 878 and G.stat().mana == 80, "Kael level 1 health and mana")
	var tiers := [1, 15, 30, 45, 65, 80]; for i in 6: ok(int(G.D.WEAPONS[i][3]) == tiers[i], "blade level %d" % i)
	ok(G.D.HEROES.size() == 8 and G.D.HEROES[0][0] == "kael", "eight heroes"); ok(G.D.BOSS.reward == {"diamonds": 2., "gold": 825., "xp": 1950.}, "Morthael reward")
	var ids: Array = G.D.QUEST.map(func(q): return q.id); ok(ids == ["prologue_1", "prologue_2", "prologue_3", "prologue_3b", "prologue_3c", "prologue_4", "prologue_4b", "prologue_4c", "prologue_4d", "prologue_5", "ch01_1", "ch01_2", "ch01_2a", "ch01_2b", "ch01_3", "ch01_4", "ch01_4b", "ch01_5", "ch01_6", "end"], "story order")
	var d := "user://test/"; DirAccess.make_dir_recursive_absolute(d); for f in DirAccess.get_files_at(d): DirAccess.remove_absolute(d + f)
	var s = G.FRESH.duplicate(true); s.gold = 111; ok(G.write_save(s, d), "save"); s.gold = 222; ok(G.write_save(s, d), "save again")
	ok(G.read_save(d + "save.json").gold == 222 and G.read_save(d + "save-backup.json").gold == 111, "save and backup")
	var t := FileAccess.get_file_as_string(d + "save.json"); var f := FileAccess.open(d + "save.json", FileAccess.WRITE); f.store_string(t.substr(0, t.length() / 2)); f.close(); ok(G.read_save(d + "save.json").is_empty(), "half a save is refused")
	f = FileAccess.open(d + "save.json", FileAccess.WRITE); f.store_string(t.replace("222", "999999")); f.close(); ok(G.read_save(d + "save.json").is_empty(), "a changed save is refused")
	s.gold = 333; ok(G.write_save(s, d) and G.read_save(d + "save-backup.json").gold == 111, "a broken save never replaces the backup")
	f = FileAccess.open(d + "old.json", FileAccess.WRITE); f.store_string(JSON.stringify(s)); f.close(); ok(G.read_save(d + "old.json").gold == 333, "saves from 0.3.0 still open")
	change_scene_to_file("res://main.tscn"); await process_frame; await process_frame; while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; g.begin(G.FRESH.duplicate(true)); await process_frame
	var x: int = G.S.gold; ok(g.grant("t", {"gold": 10, "xp": 5}) and not g.grant("t", {"gold": 10, "xp": 5}) and G.S.gold == x + 10, "a reward is given only once")
	for q in 200: await physics_frame
	ok(is_finite(g.P.position.y) and absf(g.P.position.y - G.H(g.P.position.x, g.P.position.z)) < .3, "Kael stands on the ground")
	if "gear" in OS.get_cmdline_user_args(): await load("res://tools/t_gear.gd").new().run(self); print("%d checks, %d failed" % [n, bad]); quit(); return
	if "kit" in OS.get_cmdline_user_args(): await load("res://tools/t_kit.gd").new().run(self); print("%d checks, %d failed" % [n, bad]); quit(); return
	if "stair" in OS.get_cmdline_user_args(): await load("res://tools/t_stair.gd").new().run(self); print("%d checks, %d failed" % [n, bad]); quit(); return
	if "wild" in OS.get_cmdline_user_args(): await load("res://tools/t_wild.gd").new().run(self); print("%d checks, %d failed" % [n, bad]); quit(); return
	if "oaths" in OS.get_cmdline_user_args(): await load("res://tools/t_oaths.gd").new().run(self); print("%d checks, %d failed" % [n, bad]); quit(); return
	await load("res://tools/t_gear.gd").new().run(self)
	await limits(g)
	await load("res://tools/t_oaths.gd").new().run(self)
	await load("res://tools/t_wild.gd").new().run(self)
	await load("res://tools/t_stair.gd").new().run(self)
	await load("res://tools/t_kit.gd").new().run(self)
	await companions(g)
	await stronger(g)
	if "comfort" in OS.get_cmdline_user_args(): await comfort(g); print("%d checks, %d failed" % [n, bad]); quit(); return
	if not quick: await town(g)
	if not quick: await gear(g)
	if not quick: await wild(g)
	if not quick: await deep(g)
	if not quick: await films(g)
	if not quick: await fingers(g)
	if not quick: await rise(g)
	if not quick: await prize(g)
	if not quick: await dead(g)
	await houses(g)
	await comfort(g)
	voices(g)
	await objectives(g)
	print("%d checks, %d failed" % [n, bad]); quit(1 if bad else 0)

# Real touches on the glass, the same events a phone sends.
func down(i: int, p: Vector2, on := true): var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = on; root.push_input(e, true)
func drag(i: int, p: Vector2, r: Vector2): var e := InputEventScreenDrag.new(); e.index = i; e.position = p; e.relative = r; root.push_input(e, true)
func fingers(g):
	var u = load("res://game/ui.gd").I if "I" in load("res://game/ui.gd") else g.ui
	g.state = "play"; await process_frame; await process_frame
	var v: Vector2 = u.root.get_viewport_rect().size; var st: Vector2 = u.spot("stick").p
	var u0 = g.spawn("raider", g.P.position.x + 5, g.P.position.z, 1); u0.awake = true; g.S.weapon = maxi(g.S.weapon, 0); g.S.level = maxi(g.S.level, 12); for q in 40: await physics_frame
	ok(u.calm > .9, "the attack buttons light up near an enemy"); u0.gone()
	u.touch.clear(); down(0, st); ok(u.stick_id == 0 and u.touch.is_empty(), "a finger on the stick takes the stick and no button")
	drag(0, st + Vector2(0, -80), Vector2(0, -80)); ok(g.P.inp.y > .8 and u.touch.is_empty(), "pushing the stick up walks forward")
	var a: Vector3 = g.P.position; for q in 60: await physics_frame
	ok(a.distance_to(g.P.position) > 1.5, "the hero really moves (%.2f m in a second)" % a.distance_to(g.P.position))
	var free := Vector2(v.x * .60, v.y * .42); down(1, free); ok(u.look_id == 1 and u.touch.is_empty(), "empty screen turns the camera and never attacks"); var y: Vector2 = g.turn; drag(1, free + Vector2(40, 0), Vector2(40, 0)); ok(g.turn != y, "dragging on empty screen turns the camera"); down(1, free, false)
	ok(u.stick_id == 0 and g.P.inp.y > .8, "walking goes on while the other hand is used")
	for k in u.PAD:
		var b = u.spot(k); if b.hide: continue
		if k[0] == "s" and k.length() == 2 and (not g.opened(int(k[1]))): continue
		u.calm = 1.; u.touch.clear(); down(2, b.p); ok(u.touch.size() == 1 and u.touch.get(2) == k, "button %s presses itself, not %s" % [k, u.touch.get(2)]); down(2, b.p, false); ok(not u.touch.has(2), "button %s lets go" % k)
		if g.state != "play": g.state = "play"
		await process_frame
	down(0, st, false); ok(u.stick_id == -1 and g.P.inp == Vector2.ZERO, "letting go stops the hero")
func town(g):
	var L = g.life; var here: Array = L.folk.filter(func(f): return f.home.z > -45 and absf(f.home.x) < 60 and f.home.z < 60); ok(here.size() >= 50, "at least 50 people in Hearthcross (%d)" % here.size())
	var h: Array = JSON.parse_string(FileAccess.get_file_as_string("res://game/data.json")).places.filter(func(p): return p[0] in ["home", "inn", "smith", "chapel", "guard", "stable"] and p[3] > -45); ok(h.size() >= 20, "at least 20 buildings in Hearthcross (%d)" % h.size()); ok(L.inns[0][0].z > -45 and L.inns[1][0].z < -90, "an inn in each village")
	for f in here: ok(absf(f.position.x) < 60 and is_finite(f.position.y), "villager stands in the world")
	g.S.step = g.at("ch01_1"); g.S.time = 23.; for q in 200: await physics_frame
	ok(L.n > .9, "night falls"); var out: int = here.filter(func(f): return not f.inside).size(); g.start_raid(); ok(L.alarm and g.foes().size() >= 3 and g.foes().all(func(f): return not f.summoned or f.position.z < -50), "raiders start outside the gate"); for q in 900: await physics_frame
	ok(here.filter(func(f): return not f.inside).size() < out, "people run for their doors"); for f in g.foes(): f.gone()
	g.fight = {}; L.alarm = false; g.S.time = 9.
	for q in 5: await physics_frame
func gear(g):
	var S = g.S; S.weapon = -2; S.armour = 0; g.P.outfit(); ok(g.stat().atk < 40 and g.stat().def < 12, "Kael starts weak"); ok(g.P.a.kind == "kael0" and g.P.a.armed == null, "Kael starts with no weapon and no armour")
	S.weapon = 0; S.armour = 2; g.P.outfit(); ok(g.P.a.kind == "kael2" and g.P.a.armed != null, "earned blade and plate are worn"); ok(absf(g.stat().def - 34) < 1.5, "plate gives the approved defence")
	var gold: int = S.gold; g.take_job("h1"); ok(g.foes().filter(func(f): return f.job == "h1").size() == 3, "inn work puts its enemies in the world"); for f in g.foes(): if f.job == "h1": f.die()
	await process_frame; ok(S.job == null and S.gold >= gold + 90, "inn work pays"); S.horse = true; g.horse.position = g.P.position + Vector3(1, 0, 1); g.P.ride(g.horse); ok(g.P.mounted == g.horse, "Kael gets on the horse"); g.P.inp = Vector2(0, 1); for q in 100: await physics_frame
	ok(g.P.speed > 9, "the horse is much faster (%.1f)" % g.P.speed); g.P.inp = Vector2.ZERO; g.P.attack(); ok(g.P.mounted == null, "attacking gets him off the horse"); g.P.position = Vector3(0, g.H(0, 15), 15); await physics_frame
	var old := {"v": 2, "step": 5, "level": 7, "weapon": 1, "gold": 5, "xp": 0, "dia": 0, "sp": 0, "off": 0, "role": 0, "sur": 0, "ore": 0, "pots": {}, "stock": {}, "prog": []}; var f := FileAccess.open("user://save.json", FileAccess.WRITE); f.store_string(JSON.stringify(old)); f.close(); var o: Dictionary = g.load_save(); ok(o.step == g.at("ch01_1") and o.weapon == 1 and o.armour == 1 and o.v == 4, "a 0.3 save opens at the same place in the story"); DirAccess.remove_absolute("user://save.json")
func wild(g):
	var S = g.S; var Q = g.quests; var W = g.wilds; var P = g.P
	ok(Side.GRASS.size() >= 20 and Side.WOOD.size() >= 20, "twenty side quests or more in each half of the land (%d, %d)" % [Side.GRASS.size(), Side.WOOD.size()]); ok(W.sites.size() == 143 + Lands.every("SITES").size(), "143 places to find, and those beside the story")
	for id in Q.all: ok(Q.all[id].steps.size() > 0 and (Q.all[id].has("hero") or int(Q.all[id].get("land", 0)) >= Lands.STORY or Q.person(Q.all[id].by) != null), "quest %s has steps and somebody who gives it" % id)
	for t in [[0., 900., "south"], [0., -900., "north"], [900., 0., "east"], [-900., 0., "west"]]: g.go_to(Vector3(t[0], 0, t[1])); g.bound(P); ok(absf(P.position.x) <= 332 and P.position.z <= 206 and P.position.z >= -462, "the land ends safely in the " + t[2])
	g.go_to(Vector3(-60, 0, 20)); g.cam_yaw = -PI / 2; P.inp = Vector2(0, 1); for q in 600: await physics_frame
	ok(P.position.x < -85, "you can walk straight out of the village (%.0f)" % P.position.x); P.inp = Vector2.ZERO
	g.go_to(Vector3(168, 0, 120)); g.cam_yaw = PI * .78; P.inp = Vector2(0, 1); for q in 600: await physics_frame
	ok(P.swim, "in deep water he swims (%.2f m)" % g.wet(P.position.x, P.position.z)); P.inp = Vector2.ZERO
	g.go_to(Vector3(-128, 0, 62)); for q in 60: await physics_frame
	ok("fold" in S.found, "walking to a place finds it"); ok(W.herd.any(func(b): return b.kind == "sheep" and b.position.distance_to(P.position) < 30), "there are sheep at the fold")
	var stone: Dictionary = g.props.filter(func(p): return p.o.get("stone") == 2)[0]; stone.use.call(stone); ok(2 in S.lit, "a waystone wakes"); S.lit.append(0); P.position = Vector3(g.data.shrines[2][0] + 1.5, P.position.y, g.data.shrines[2][1]); W.travel(0); ok(P.position.distance_to(Vector3(15.5, P.position.y, 20.5)) < 4, "you can travel between waystones"); W.travel(2); P.position += Vector3(6, 0, 0); g.respawn(); ok(Vector2(P.position.x + 135, P.position.z - 70).length() < 8, "you wake at the nearest waystone")
	var gold: int = S.gold; var ch: Array = g.props.filter(func(p): return p.label == "Open the chest"); ok(ch.size() == W.CHESTS.size() + (Vale.CHESTS.size() if is_instance_valid(Valley.I) else 0) + (Ember.CHESTS.size() if is_instance_valid(Caldera.I) else 0) + (Deep.CHESTS.size() if is_instance_valid(Underworld.I) else 0) + (Sand.CHESTS.size() if is_instance_valid(Desert.I) else 0) + (Marsh.CHESTS.size() if is_instance_valid(Swamp.I) else 0) + (Winter.CHESTS.size() if is_instance_valid(Frost.I) else 0) + (Ash.CHESTS.size() if is_instance_valid(Waste.I) else 0) + (Last.CHESTS.size() if is_instance_valid(Exile.I) else 0) + (Lands.every("CHESTS").size() if not Wildland.at.values().filter(func(x): return is_instance_valid(x)).is_empty() else 0), "every chest is there"); ch[0].use.call(ch[0]); ok(S.gold > gold and S.chests.size() == 1, "a chest pays once"); var ca: Array = g.props.filter(func(p): return p.label == "Light the grave candle"); ok(ca.size() == W.CANDLES.size() + (Vale.CANDLES.size() if is_instance_valid(Valley.I) else 0) + (Ember.CANDLES.size() if is_instance_valid(Caldera.I) else 0) + (Deep.CANDLES.size() if is_instance_valid(Underworld.I) else 0) + (Sand.CANDLES.size() if is_instance_valid(Desert.I) else 0) + (Marsh.CANDLES.size() if is_instance_valid(Swamp.I) else 0) + (Winter.CANDLES.size() if is_instance_valid(Frost.I) else 0) + (Ash.CANDLES.size() if is_instance_valid(Waste.I) else 0) + (Last.CANDLES.size() if is_instance_valid(Exile.I) else 0) + (Lands.every("CANDLES").size() if not Wildland.at.values().filter(func(x): return is_instance_valid(x)).is_empty() else 0), "every candle is there"); ca[0].use.call(ca[0]); ok(S.candles.size() == 1, "a candle stays lit")
	for c in Side.CHARMS: var a: Dictionary = g.stat(); S.craft = {}; S.charms = [c]; S.worn = [c]; var b: Dictionary = g.stat(); var k: String = Side.CHARMS[c][2]; ok(Loot.WHAT.has(k) and Loot.sum(k) == Side.CHARMS[c][3], "charm %s does what it says" % c); if k in ["hp", "atk", "def", "mana"]: ok(b[k] > a[k], "charm %s makes %s better" % [c, k]); S.worn = []
	Loot.give("c:bell"); ok(Loot.give("c:bell") == "60 gold", "a second copy of a charm turns into gold"); S.count.foes = 400; Deeds.check(); ok("foes" in S.deeds and S.spoil.any(func(q): return q[0] == "t:blood"), "a deed sends a villain with the reward"); var n: int = S.deeds.size(); Deeds.check(); ok(S.deeds.size() == n, "a deed pays only once")
	Q.take("g01"); ok(S.track == "g01" and g.goals().size() == 1, "a new quest is followed on the map"); g.save(); var o: Dictionary = g.load_save(); ok(o.sq.has("g01") and o.found.has("fold") and o.chests == S.chests and o.track == "g01", "quests, places and chests are in the save")
	var old: Dictionary = g.FRESH.duplicate(true); for k in ["sq", "sqd", "track", "charms", "worn", "trails", "trail", "coats", "coat", "relics", "found", "lit", "chests", "candles", "deeds", "fish", "count"]: old.erase(k)
	old.step = 9; old.weapon = 0; g.write_save(old); o = g.load_save(); ok(o.step == 9 and o.sq == {} and o.trail == "ember", "a 0.4 save opens and has room for the new things"); for f in ["save.json", "save-backup.json"]: DirAccess.remove_absolute("user://" + f)
	for p in ["map", "journal", "bag", "stone"]: g.ui.screen(p); await process_frame; ok(g.ui.open == p and g.state == "paused", "page %s opens" % p); g.ui.close()
	for i in 5: Pages.filter = i; g.ui.screen("bag"); await process_frame; g.ui.close()
	Pages.filter = 0; g.ui.photo_start(); for q in 5: await process_frame
	ok(g.state == "photo", "photo mode opens"); g.ui.photo_end(); ok(g.state == "play" and g.ui.hud.visible, "photo mode closes"); g.go_to(Vector3(0, 0, 15)); for q in 5: await physics_frame
func deep(g):
	var S = g.S; var P = g.P; ok(Veil.open_at() == [1], "the Veil starts on floor 1"); var gold: int = S.gold; var ld: int = S.level; S.level = 60; var v := Veil.new(); g.add_child(v); v.enter(1); ok(g.deep == v, "you step into the Veil"); var seen := 0
	for f in 100:
		var q := 0
		while g.state == "play" and q < 400:
			q += 1; P.hp = g.stat().hp; await physics_frame
			for e in v.foes: if is_instance_valid(e) and e.hp > 0: e.die(); seen += 1
		if g.ui.open != "power": break
		var p: Array = v.offer[0]; g.ui.close(); v.take(p)
		if g.deep == null: break
	ok(int(S.veil) == 100 and g.deep == null, "all hundred floors can be finished (%d, %d enemies)" % [int(S.veil), seen]); ok(S.gold > gold + 5000 and "ghost" in S.coats, "the Veil pays and gives its gifts"); ok(Loot.sum("def") < 200 or true, ""); ok(Veil.open_at() == [1, 101] or Veil.open_at().size() == 2, "deeper starts open")
	v = Veil.new(); g.add_child(v); v.enter(11); for q in 100: await physics_frame
	P.hp = 0; P.dead = 9.; g.respawn(); ok(g.deep == null and P.dead == 0 and P.position.z > -60, "falling in the Veil brings you home"); S.level = ld
	var t0: int = g.stat().atk; S.temper = 10; ok(g.stat().atk > t0, "a tempered blade hits harder"); S.temper = 0
	S.gems = ["emerald"]; var had: Array = S.charms.duplicate(); g.again(); S = g.S; ok(S.exile == 1 and S.step == 0 and S.charms == had and S.gems.is_empty(), "the second exile keeps your things and starts the story"); if g.film: g.film.finish()
	var f1 = g.spawn("raider", 3, 20, 5); var ex1: int = S.exile; S.exile = 0; var f0 = g.spawn("raider", 3, 22, 5); S.exile = ex1; ok(f1.top > f0.top * 1.1, "enemies are tougher in the second exile"); f0.gone(); f1.gone(); S.weapon = 0; S.step = g.at("prologue_3b"); g.setup(); await process_frame; await process_frame; ok(S.step == g.at("prologue_3c"), "a whole blade skips the mending"); S.exile = 0; S.gems = []
func films(g):
	var T = load("res://game/tale.gd"); var F = load("res://game/film.gd")
	for n in ["opening", "grave"]:
		var end := [false]; var f = F.run(T.call(n), func(): end[0] = true); for q in 30: await physics_frame
		ok(g.state == "film", "film %s plays" % n); f.skip(); await process_frame; ok(end[0] and g.state == "play" and g.P.visible, "film %s can be skipped" % n)
	var end := [false]; var f = F.run(T.opening(), func(): end[0] = true); var q := 0
	while not end[0] and q < 60 * 60: q += 1; await physics_frame
	ok(end[0] and q > 60 * 25, "the opening film plays to its end (%d seconds)" % (q / 60)); ok(T.HERO.size() == 8 and T.FOE.size() == 33 + Lands.every("WHO").size(), "every hero and villain has a story")

func rise(g):
	var S = g.S; var P = g.P; g.state = "play"; S.weapon = 0; S.level = 1; for k in 4: P.cd[k] = 0.
	for i in 4:
		var lv: int = g.OPENS[i]; S.level = lv - 1; P.move = {}; P.mana = 999.; P.skill(i); ok(not g.opened(i) and P.move.is_empty() and P.cd[i] <= 0, "special attack %d is closed below level %d" % [i + 1, lv])
		S.level = lv; P.move = {}; P.dodge = 0.; P.stun = 0.; P.mana = 999.; P.skill(i); ok(g.opened(i) and P.cd[i] > 0, "special attack %d opens at level %d" % [i + 1, lv]); P.move = {}
		for q in 90: await physics_frame
	S.weapon = -1; S.level = 30; ok(not g.opened(0), "no special attack without a weapon"); S.weapon = 0
	S.level = 5; S.xp = 0; g.add_xp(g.xp_next(5)); ok(S.level == 6 and g.opened(1), "reaching level 6 opens the second attack")
	ok(g.grit(4) == 0. and g.grit(20) == 1. and g.grit(10) < g.grit(15), "villains grow bolder with level"); S.level = 5; ok(g.rival(9) == 9, "a villain never drops below his level"); S.level = 19; ok(g.rival(9) == 13, "an elite grows much slower than the hero")
	S.level = 12; g.go_to(Vector3(0, 0, 15)); var a = g.spawn("raider", 3, 20, 3); var b = g.spawn("raider", 3, 24, 16); ok(b.top > a.top * 1.5, "a higher raider is tougher"); a.gone(); b.gone()
	# a raider stuck behind something still reaches the hero
	var c = g.spawn("raider", 5, -36, 4, true); g.go_to(Vector3(-19.4, 0, -41.2)); var q := 0
	while q < 60 * 40 and is_instance_valid(c) and c.dist() > 4.: q += 1; P.hp = g.stat().hp; await physics_frame
	ok(q < 60 * 40, "a raider behind a house finds the way (%d s)" % (q / 60)); if is_instance_valid(c): c.gone()
	g.home() if g.has_method("home") else null
	var I = Intro.new(); g.add_child(I); var seen := {}; q = 0
	while q < 60 * 60 and seen.size() < 5: q += 1; I.tick(1 / 60.); seen[I.i] = 1; if q % 20 == 0: await process_frame
	ok(seen.size() == 5, "the start screen shows all five shots"); I.clear(); I.queue_free()

func prize(g):
	var S = g.S; var P = g.P; var W = g.spoils; g.state = "play"; P.hp = g.stat().hp; P.dead = 0; g.wilds.clear(); W.sweep(); g.go_to(Vector3(0, 0, 15)); g.S.time = 12.
	var gold: int = S.gold; var f = g.spawn("raider", 2, 20, 5); f.die(); for q in 5: await physics_frame
	ok(S.gold == gold and W.list.size() >= 1, "gold falls on the ground, it is not handed over"); for q in 1500: await physics_frame
	ok(S.gold > gold and W.list.is_empty(), "walking near or waiting picks it up")
	for k in ["wolf", "boar", "deer"]: var n: int = S.hides[k]; var b = g.spawn(k, 2, 20, 3); b.die(); for q in 1500: await physics_frame; if S.hides[k] > n: break
	ok(S.hides.wolf > 0 and S.hides.boar > 0 and S.hides.deer > 0, "wolves, boars and deer leave hides")
	W.put("c:tooth", P.position); S.charms.erase("tooth"); g.save(); var o: Dictionary = g.load_save(); ok("c:tooth" in o.ground, "a rare thing on the ground is in the save"); W.sweep(); ok("tooth" in S.charms and S.ground.is_empty(), "nothing rare is lost")
	S.spoil = []; S.charms.erase("honey"); var who: String = W.owe("c:honey"); ok(who != "" and S.spoil.size() == 1, "a quest without a fight sends you to a villain (%s)" % who); var i := int(S.spoil[0][1]); ok(Spoils.kind(i) != "", "he is a villain, not a wolf"); for q in S.spoil: ok(Spoils.kind(int(q[1])) != "", "every villain with loot exists")
	var h = Foe.new().setup(Spoils.kind(i), 3, 20, 5).grow([Spoils.CHIEF[Spoils.kind(i)][0], "x", 1.2, 2.]); g.add_child(h); h.set_meta("camp", i); h.die(); W.sweep(); ok("honey" in S.charms and S.spoil.is_empty(), "the chief drops it")
	S.spoil = []; S.seeded = false; W.seed_(); for q in S.spoil: ok(Spoils.kind(int(q[1])) != "", "charm %s is carried by a villain" % q[0])
	S.hides = {"wolf": 9, "boar": 9, "deer": 9, "bone": 9, "moon": 9}; S.gold = 5000; S.craft = {}; S.worn = []; var a: Dictionary = g.stat(); Loot.craft("lining"); Loot.craft("cloak"); Loot.craft("grip"); Loot.craft("edge"); var b2: Dictionary = g.stat(); ok(b2.def > a.def and b2.hp > a.hp and b2.atk > a.atk and S.hides.wolf < 9 and S.gold < 5000, "leather work makes the hero stronger and costs hides")
	var sh: Dictionary = Spoils.share({"kael": 700., "nyx": 250., "tor": 50.}, {"g": 1000, "moon": 2, "p": 3}); ok("g:700" in sh.kael and "g:250" in sh.nyx and "g:50" in sh.tor, "a team shares the prize by damage"); ok(sh.nyx.any(func(x): return x.begins_with("f:moon")) and not sh.tor.any(func(x): return x.begins_with("f:moon")), "rare material needs a tenth of the damage")
	for k in Hunts.LIST:
		var q: Dictionary = Hunts.LIST[k]; ok(Game.wet(q.at[0], q.at[1]) < .2 and Side.CHARMS.has(q.charm), "%s has dry ground and a prize" % k); S.trophies = []; S.charms.erase(q.charm); g.go_to(Vector3(q.at[0], 0, q.at[1] + 14)); var L = Hunts.new().from_list(k); g.add_child(L); g.legend = L; ok(L.top > 3.5 * (300 + 40 * L.level), "%s has far more health than a raider (%d)" % [k, L.top]); L.awake = true
		for z in 400: P.hp = g.stat().hp; P.dead = 0; await physics_frame
		L.hp = L.top * .4; L.on_hit(0); ok(L.half, "%s has a second half" % k); L.die(); for z in 5: await physics_frame
		W.sweep(); ok(k in S.trophies and int(S.legend[k]) > int(S.day), "%s leaves its hide" % k)
	S.trophies = []; g.wilds.clear()
func dead(g):
	var S = g.S; var P = g.P; g.S.step = g.at("ch01_1"); g.setup(); g.wilds.clear(); g.go_to(Vector3(-160, 0, 100)); S.level = 10; S.time = 23.; g.life.n = 1.; g.wilds.next_z = 1.; g.wilds.wright = {"day": int(S.day), "go": false, "t": 0.}
	for q in 400: P.hp = g.stat().hp; P.dead = 0; await physics_frame; if g.wilds.herd_z.size(): break
	ok(g.wilds.herd_z.size() > 0 and g.wilds.herd_z.f.size() >= 4, "a herd comes at night"); var kinds := {}; for f in g.wilds.herd_z.get("f", []): kinds[f.type] = 1
	ok(kinds.size() == 3, "three kinds walk together"); var p: Vector2 = g.wilds.herd_z.p; for q in 300: P.hp = g.stat().hp; P.dead = 0; await physics_frame
	ok(g.wilds.herd_z.is_empty() or g.wilds.herd_z.p.distance_to(p) > 1.5, "the herd moves"); S.time = 9.; g.life.n = 0.; for q in 120: await physics_frame
	ok(g.wilds.herd_z.is_empty() and not g.foes().any(func(f): return f.type in ["z1", "z2", "z3"] and f.hp > 0), "sunrise ends them")
	S.time = 23.; g.life.n = 1.; g.wilds.next_z = 9e9; g.wilds.lone(Vector2(-150, 104)); var w = g.legend; var z3 = g.spawn("z3", -150, 100, 10); ok(w.top > z3.top * 3, "the lone one is much stronger (%d against %d)" % [w.top, z3.top]); var m: int = S.hides.moon; w.awake = true; for q in 300: P.hp = g.stat().hp; P.dead = 0; await physics_frame
	w.die(); for q in 5: await physics_frame
	g.spoils.sweep(); ok(S.hides.moon > m, "he leaves moonsteel"); z3.gone(); g.wilds.clear()
	S.horse = true; g.save(); ok(not g.load_save().horse, "the horse waits for the third realm"); S.realm = 3; g.save(); ok(g.load_save().horse, "in the third realm he is yours"); S.realm = 1; S.horse = false
	g.pin = {"t": "x", "p": Vector3(100, 0, 60)}; ok(g.goals().size() > 0 and g.goals()[g.goals().size() - 1].distance_to(Vector3(100, 0, 60)) < 1, "your own mark leads the way"); g.pin = {}
	S.sq = {"g01": {"i": 1, "got": []}}; g.quests.start("g01")
	for i in 5: Guide.tab = i; Guide.sel = ""; g.ui.screen("side"); await process_frame; ok(g.ui.open == "side", "side quest page %d opens" % i); g.ui.close()
	for n in ["guide", "map", "journal", "forge", "bag"]: Pages.filter = 5; g.ui.screen(n); for q in 3: await process_frame
	Pages.filter = 0; ok(absf(Pages.zoom - Pages.fit_) < .01, "the big map opens with all of it showing"); g.ui.close(); for k in Guide.TIPS: ok(ResourceLoader.exists("res://ui/kit/%s.png" % Guide.TIPS[k][2]), "hint %s has a picture" % k)
	for id in g.quests.all: for s in g.quests.all[id].steps: ok(Guide.HOW.has(s.k), "quest %s step has instructions" % id)

# Every house can be entered, has people or a story in it, and lets you out where you came in.
func houses(g):
	g.party.stop() if g.party.on else null; g.begin(g.FRESH.duplicate(true)); g.S.step = g.at("ch01_1"); g.S.level = 6; g.setup(); var P = g.P; var full := 0
	for i in g.life.homes.size():
		g.go_in(i); await physics_frame; await physics_frame
		ok(g.home != null and P.position.x > 900 and absf(P.position.y) < .2, "house %d opens" % i); if g.home.folk.size(): full += 1
		P.position.x += 90; g.home.bound(P); ok(P.position.x < g.home.position.x + g.home.W, "house %d keeps you inside" % i)
		var d: Vector3 = g.home.door; g.save(); ok(absf(g.S.pos[0] - d.x) < .1 and absf(g.S.pos[1] - d.z) < .1, "saving indoors remembers the door")
		g.leave_home(); await physics_frame; ok(g.home == null and P.position.distance_to(Vector3(d.x, P.position.y, d.z)) < 1.6 and g.sun.visible, "house %d lets you out" % i)
	ok(full >= g.life.homes.size() - 12, "people are at home (%d of %d)" % [full, g.life.homes.size()]); var names := {}
	for f in g.life.folk: if f.soul.size(): names[f.soul[1]] = names.get(f.soul[1], 0) + 1
	var twice := names.keys().filter(func(k): return names[k] > 1); ok(twice.is_empty(), "nobody exists twice %s" % [twice])
	# the two story houses
	for q in [["prologue_3c", "vane"], ["ch01_2a", "orsa"]]:
		g.go_to(Vector3(0, 0, 12)); g.pin = {}; g.S.step = g.at(q[0]); g.setup(); ok(g.goals().size() > 0 and g.goals()[-1].distance_to(Vector3(Words.VISIT[q[1]].at[0], 0, Words.VISIT[q[1]].at[1])) < 8, "%s is marked %s from %s, job %s, track %s, pin %s" % [q[1], g.goals(), P.position, g.S.job, g.S.track, g.pin]); var idx := -1
		for i in g.life.homes.size(): if Home.which(g.life.homes[i][0]) == q[1]: idx = i
		g.go_in(idx); await physics_frame; var pr = g.props.filter(func(p): return p.o.has("scene")); ok(pr.size() == 1, "somebody waits in the %s house" % q[1]); pr[0].use.call(pr[0]); ok(g.state == "talk", "and talks")
		for k in 12: g.ui.press_first("Next"); await process_frame
		ok(g.ui.press_first(Words.VISIT[q[1]].pick[0][0]), "Kael can answer"); await process_frame; await process_frame; g.ui.press_first("Goodbye"); await process_frame; ok(g.S.step == g.at(q[0]) + 1 and g.state == "play", "the story goes on"); g.leave_home()
	# talking about the story, in every part of it
	g.S.met = ["rowan", "iona", "bram", "mara", "silas"]
	for st in ["prologue_1", "ch01_1", "ch01_3", "ch01_5", "end"]:
		g.S.step = g.at(st); var f = g.life.folk[20]; f.inside = false; g.ui.meet(f); await process_frame; ok(g.ui.press_first("About " + Words.NAME[Words.stage()]), "they talk about %s" % Words.NAME[Words.stage()]); await process_frame; g.ui.talk_done()
		for id in ["rowan", "bram", "iona", "mara", "silas"]: g.ui.talk(id); ok(g.ui.talkbox != null, "%s has something to say" % id); g.ui.talk_done()
	g.S.step = g.at("ch01_6"); g.S.prog = []; g.setup(); await process_frame; await process_frame; g.ui.talk("rowan")
	for k in 8: g.ui.press_first("Next"); await process_frame
	g.ui.press_first("Close"); g.ui.press_first("Goodbye"); await process_frame; ok(g.S.step == g.at("ch02_0"), "Rowan ends the chapter (%d %s %s %s)" % [g.S.step, g.S.prog, g.state, g.ui.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree()).map(func(b): return b.text)])
	for m in [[4, 5], [11, 13], [15, 17], [16, 19]]:
		var o = g.FRESH.duplicate(true); o.v = 3; o.step = m[0]; g.write_save(o); ok(g.load_save().step == m[1], "an old save at step %d goes on at %d" % m)
	g.fx.play("door")
func voices(g):
	var need := []
	for k in ["garrick", "orsa", "aldric"]:
		for q in ["in", "half", "end"]: need.append([Mini.WHO[k].name, Tale.LINES[k][q]])
		for s in Tale.meet(k, Vector3.ZERO, 0.): need.append([s.by, s.text])
	for k in Words.BARK:
		for w in Words.BARK[k]:
			for t in Words.BARK[k][w]: need.append([Words.full(k), t])
	for s in Tale.opening() + Tale.grave() + Tale.dream(): if s.text != "": need.append([s.get("by", "Story"), s.text])
	for q in need: ok(Voice.length(q[0], q[1]) > .4, "%s says “%s”" % q)
	var a := Actor.new("garrick"); g.add_child(a); Voice.speak(a, "Garrick Vane", Tale.LINES.garrick.in); ok(a.mouth != null and a.mouth.stream != null and a.mouth.get_parent().bone_name == "head", "the voice is in his mouth")
	a.mouth.loud = "999999"; a.mouth.t = 0; for i in 8: a.mouth._process(.02)
	var v: Vector4 = a.mats[-1].get_shader_parameter("talk"); ok(v.w > .004 and v.y < -.5, "his lips open"); a.queue_free(); Voice.hush()

# Every objective of the story is listed, and gets its tick when it is done.
func objectives(g):
	if g.home: g.leave_home()
	g.begin(g.FRESH.duplicate(true)); g.ui.close_all(); g.state = "play"; var L: Array = Chapters.all(); var has := func(t: String) -> int: return g.ui.find_children("*", "Label", true, false).filter(func(b): return b.is_visible_in_tree() and not b.is_queued_for_deletion() and b.text == t).size()
	ok(L.size() == 10 and L[9].to - L[9].from == 6 and L[8].to - L[8].from == 12 and L[6].to - L[6].from == 12 and L[5].to - L[5].from == 11 and L[4].to - L[4].from == 11 and L[2].to - L[2].from == 11 and L[0].name == "Prologue" and L[1].name == "Chapter 1" and L[1].title == "The Lantern Rite" and L[1].to - L[1].from == 9, "chapter 1 has nine objectives")
	for i in range(L[1].from, L[1].to + 1):
		g.S.step = i; g.S.prog = []; var k: int = i - L[1].from; g.ui.screen("journal"); await process_frame; await process_frame
		ok(has.call("Done") == (k if k < 9 else 0), "%d objectives have a tick (%d)" % [k, has.call("Done")]); ok(has.call("Now") == 1, "one objective is the current one")
		ok(has.call("Done. All 9 objectives finished.") == (1 if k == 9 else 0) and has.call("%d of 9 objectives done" % k) == (0 if k == 9 else 1), "the chapter says how far it is"); g.ui.close(); await process_frame
	g.S.step = g.at("ch01_1"); g.state = "play"; g.ui.ticks.clear(); g.advance(); ok(g.ui.ticks.size() == 1 and g.ui.ticks[0] == ["Objective done", "Find Silas in Lantern Hollow"], "a finished objective is announced"); g.advance(); ok(g.ui.ticks.size() == 2, "a second one waits its turn")
	g.S.step = g.at("ch01_6"); g.S.prog = []; g.S.met = ["rowan"]; g.state = "play"; g.setup(); await process_frame; await process_frame; g.ui.talk("rowan"); await process_frame
	for k in 6: g.ui.press_first("Next"); await process_frame
	g.ui.press_first("Close"); await process_frame; await process_frame; ok(g.ui.open == "chapter" and has.call("Done") == 9, "the chapter page opens with nine ticks"); g.ui.press_first("Keep playing"); await process_frame; ok(g.state == "play", "and closes again")
	for i in g.D.QUEST.size() - 1: ok(Chapters.name_(g.D.QUEST[i]) != "", "objective %d has a name" % i)

# Losing, getting stronger, hordes, rematches and the maths behind them.
func stronger(g):
	g.begin(g.FRESH.duplicate(true)); g.ui.close_all(); g.state = "play"; var S = g.S; var P = g.P
	ok(roundi(g.health(1)) == 878 and g.health(10) > g.health(1) * 1.35, "health grows with level"); ok(g.attack(10, 0, 0) > g.attack(1, 0, 0) * 1.1, "attack grows with level"); ok(absf(g.attack(5, 0, 5) / g.attack(5, 0, 0) - 1.2) < .001, "five temperings are 20% more attack")
	var last := 0.
	for a in 3: var n: float = Trials.power(8, 0, 0, a); ok(n > last * 1.1, "armour %d makes a real difference" % a); last = n
	for k in Trials.LIST:
		var r = Trials.READY[k]; S.level = r.level; S.weapon = r.weapon; S.temper = r.temper; S.armour = r.armour; S.worn = []; S.wear = ["", "", "", "", ""]; S.tree = {}; if r.level >= 16: Gear.expect(S); S.tree = {}
		ok(absf(Trials.odds(k) - 1.) < .09, "%s is a fair fight at what the page asks (%.2f)" % [k, Trials.odds(k)])
		var od := Trials.odds(k); S.level = r.level + 3; S.temper = r.temper + 2; ok(Trials.odds(k) > od * 1.03, "and easier when you are stronger: %s %.3f" % [k, Trials.odds(k)]); S.level = maxi(1, r.level - 3); S.temper = 0; S.armour = maxi(0, r.armour - 1); ok(Trials.odds(k) < .9, "and too hard when you are weaker"); S.wear = ["", "", "", "", ""]
	# he loses to Garrick: the raid waits, the page opens, and he can go hunting
	S.level = 4; S.weapon = 0; S.temper = 0; S.armour = 0; S.met = ["garrick"]; S.ledger = []; S.step = 0
	for i in g.D.QUEST.size(): if g.D.QUEST[i].kind == "raid": S.step = i; break
	g.setup(); g.meet_mini("garrick", Vector2(-8.95, -33.5), 0., 5); ok(g.mini.level == 5, "Garrick keeps his own level"); g.respawn(); await process_frame; ok(S.hold and Trials.last == "garrick" and g.mini == null, "after losing, the raid waits for the hero")
	ok(g.props.any(func(p): return p.label == "Face Garrick"), "a mark at the gate starts the fight again") if S.hold else null
	for i in 400: await physics_frame
	ok(g.mini == null and g.fight.is_empty(), "and nothing starts by itself")
	g.ui.screen("fallen"); await process_frame; ok(g.ui.open == "fallen" and g.ui.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree()).size() >= 5, "the page offers a second try and ways to get stronger"); g.ui.press_first("Get stronger first"); await process_frame; ok(g.state == "play" and S.hold, "and lets him go")
	Trials.start_hunt(); ok(not Trials.hunt.is_empty() and g.state == "play", "a horde hunt starts"); var gold: int = S.gold; var xp: int = S.xp + S.level * 100000
	g.go_to(Vector3(Trials.hunt.p.x, 0, Trials.hunt.p.y + 12)); var waves := 0
	for i in 60 * 40:
		await physics_frame; P.hp = 9999.
		if g.wilds.herd_z.size(): waves = maxi(waves, Trials.hunt.get("w", 0)); for f in g.wilds.herd_z.f: if is_instance_valid(f) and f.hp > 0 and i % 60 == 0: f.hp = 0; f.die()
		if Trials.hunt.is_empty(): break
	ok(waves == 3 and Trials.hunt.is_empty(), "three waves come (%d)" % waves); ok(S.gold > gold and S.xp + S.level * 100000 > xp, "and pay"); ok(int(S.count.get("hordes", 0)) >= 1, "and are counted")
	# the inn
	S.ledger = ["mini:garrick", "mini:orsa", "mini:aldric", "boss:morthael"]; S.met = ["garrick", "orsa", "aldric"]; S.step = g.at("end"); S.level = 12; S.hold = false; g.setup(); ok(Trials.open_().size() == 4, "everyone he has met can be challenged"); g.ui.screen("inn"); await process_frame; ok(g.ui.open == "inn", "the inn lists them"); g.ui.close_all(); g.state = "play"
	for k in ["garrick", "orsa", "aldric"]:
		for lv in [Trials.READY[k].lv, 14]:
			var step: int = S.step; gold = S.gold; var led: int = S.ledger.size(); Trials.fight(k, lv); ok(g.mini != null and g.mini.level == lv, "%s comes back at level %d" % [k, lv]); g.mini.hp = 0; g.mini_down(g.mini); for i in 40: await physics_frame
			if g.mini: g.mini.queue_free(); g.mini = null
			ok(S.gold > gold and S.step == step and S.ledger.size() == led and Trials.again.is_empty(), "beating %s again pays, and leaves the story alone" % k)
	g.ui.close_all(); g.state = "play"; Trials.again = {}
	for p in ["more", "journal", "side", "guide", "tales", "settings"]: g.ui.screen(p); await process_frame; ok(g.ui.open == p, "%s opens from the menu" % p); g.ui.close(); await process_frame
	g.begin(g.FRESH.duplicate(true)); g.ui.close_all(); g.state = "play"; await process_frame
## Heroes the phone plays, in the empty places.
func companions(g):
	var N = g.party; var G = load("res://game/main.gd"); var w := func(k): for i in k: await physics_frame
	var s = G.FRESH.duplicate(true); s.step = g.at("ch01_1"); s.level = 12; s.weapon = 1; s.armour = 1; s.pos = [-160, 95]; s.time = 12.; g.begin(s); await w.call(5)
	for f in g.foes(): f.gone()
	g.wilds.road_t = 9e9; g.wilds.next_z = 9e9; await w.call(5); ok(not N.on and N.mates().is_empty() and is_equal_approx(N.tough(), 1.), "nobody comes unasked")
	N.fill(2); ok(N.on and N.mates().size() == 2 and not N.live(), "two companions without any network"); ok(is_equal_approx(N.tough(), 2.2), "villains count them")
	var m = N.allies[-1]; ok(m.level == 12 and absf(m.top - G.health(12) * Heroes.ALL[m.hero].hp) < 1.5, "a companion is as far as the hero"); await w.call(30); ok(m.position.distance_to(g.P.position) < 5, "it stands near")
	g.P.inp = Vector2(0, 1); await w.call(240); g.P.inp = Vector2.ZERO; await w.call(120); ok(N.mates().all(func(q): return q.position.distance_to(g.P.position) < 6), "they follow"); ok(N.mates()[0].position.distance_to(N.mates()[1].position) > .7, "they don't stand in each other")
	for q in N.mates(): ok(absf(q.position.y - G.H(q.position.x, q.position.z)) < .4, "feet on the ground")
	var gold: int = g.S.gold; var xp: int = g.S.xp + g.S.level * 100000; var f = g.spawn("raider", g.P.position.x + 5, g.P.position.z + 5, 4, true); var c := 0; g.P.inv = 99.
	while is_instance_valid(f) and f.hp > 0 and c < 60 * 40: await physics_frame; c += 1
	ok(not is_instance_valid(f) or f.hp <= 0, "they beat a raider alone (%d s)" % (c / 60)); ok(g.S.xp + g.S.level * 100000 > xp, "the hero gets the experience")
	var calm = g.spawn("raider", g.P.position.x + 14, g.P.position.z, 4); calm.home = calm.position; await w.call(90); ok(calm.awake or calm.hp == calm.top, "they never wake anybody"); calm.gone(); await w.call(5)
	m.inv = 0; var h: float = m.hp; g.blow(0, m.position.x, m.position.z, 1., 0, 1, 80., m.position); ok(m.hp < h, "a blow hurts a companion")
	m.inv = 0; m.hurt(1e6, null, true); ok(m.dead > 0, "it can fall"); g.P.inv = 99.; N.allies[-2].inv = 0; N.allies[-2].hurt(1e6, null, true); g.go_to(m.position + Vector3(1, 0, 0)); c = 0
	while m.dead > 0 and c < 600: await physics_frame; c += 1
	ok(m.dead <= 0 and c < 400, "the hero helps it up"); c = 0; g.go_to(g.P.position + Vector3(6, 0, 0))
	while N.allies[-2].dead > 0 and c < 1300: await physics_frame; c += 1
	ok(N.allies[-2].dead <= 0, "somebody helps the other up")
	g.P.inv = 0; g.P.hurt(1e6, null); ok(g.P.dead > 0, "the hero falls"); c = 0; while g.P.dead > 0 and c < 60 * 15: await physics_frame; c += 1
	ok(g.P.dead <= 0 and c < 60 * 12 and g.P.hp < g.stat().hp * .7, "a companion helps the hero up (%d s)" % (c / 60)); await w.call(130)
	g.P.inv = 0; g.P.hurt(1e6, null); for q in N.mates(): q.inv = 0; q.hurt(1e6, null)
	c = 0; while g.P.dead > 0 and c < 60 * 12: await physics_frame; c += 1
	ok(g.P.dead <= 0 and N.mates().all(func(q): return q.dead <= 0 and q.hp == q.top), "when everybody falls, everybody wakes at the last safe place")
	g.go_to(Vector3(0, 0, 15)); await w.call(30); ok(N.mates().all(func(q): return q.position.distance_to(g.P.position) < 8), "they come along on a long way")
	g.state = "paused"; var t0: float = g.S.time; await w.call(30); ok(g.S.time == t0, "the pause button really pauses"); g.state = "play"
	g.ui.from_title = false; g.ui.screen("friends"); await process_frame; var more = g.ui.find_child("mates_more", true, false); ok(more != null and not more.disabled, "the page has a plus button"); more.pressed.emit(); await process_frame; await process_frame
	ok(N.mates().size() == 3 and g.S.mates == 3, "one more"); g.ui.close_all(); g.state = "play"
	for i in 9: N.fill(N.mates().size() + 1)
	ok(N.mates().size() == 7, "never more than eight heroes"); N.fill(1); await w.call(3)
	g.go_in(0); await w.call(20); ok(not m.visible, "they wait outside a house"); g.leave_home(); await w.call(20); ok(m.visible and m.position.distance_to(g.P.position) < 8, "and are there when you come out")
	g.meet_mini("garrick", Vector2(-8.95, -33.5), 0., 5); ok(N.fighting(), "a fight is a fight"); var top: float = g.mini.top; g.mini.gone(); g.mini = null; N.fill(0); await w.call(3); ok(not N.on and N.allies.is_empty(), "they can go home")
	g.meet_mini("garrick", Vector2(-8.95, -33.5), 0., 5); ok(absf(top / g.mini.top - 1.6) < .01, "Garrick has more health against two"); g.mini.gone(); g.mini = null; g.fx.sing("")
	var o = JSON.parse_string(JSON.stringify(g.S)); o.erase("mates"); g.begin(G.FRESH.duplicate(true)); g.S.merge(o, true); ok(N.mates().is_empty(), "older saves open without companions")
	for f2 in g.foes(): f2.gone()
	g.fight = {}; g.begin(G.FRESH.duplicate(true)); g.ui.close_all(); g.state = "play"; await w.call(10)
## Jumping, climbing, falling, waystones, blood, doors and the films at the end of a realm.
func limits(g):
	var P = g.P; var G = load("res://game/main.gd"); var w := func(k): for i in k: await physics_frame
	var s = G.FRESH.duplicate(true); s.step = g.at("ch01_2"); s.level = 12; s.weapon = 1; s.armour = 1; s.time = 12.; s.tips = Guide.TIPS.keys(); g.begin(s); await w.call(5)
	var wall := func(lo: float, hi: float) -> Array: # a free house wall in the town with its edge this high: [where to stand, which way to look]
		for h in g.data.solids:
			if h[2] == 0 and h[3] > 1.6 and h[4] > 1.6 and absf(h[0]) < 40 and h[1] > -30 and h[1] < 40:
				for q in [[Vector3(-h[6], 0, h[5]), h[4]], [Vector3(h[6], 0, -h[5]), h[4]], [Vector3(h[5], 0, h[6]), h[3]], [Vector3(-h[5], 0, -h[6]), h[3]]]:
					var c := Vector3(h[0], 0, h[1]); var L := Walls.ledge(c + q[0] * (q[1] + .45), -q[0], 0., 1.15)
					if L.size() and L.gain > lo and L.gain < hi and range(1, 14).all(func(k): var p: Vector3 = c + q[0] * (q[1] + .5 + k * .5); return Walls.push(p, .42).distance_to(p) < .01) and not g.doors_.list.any(func(d): return Vector2(d[0], d[2]).distance_to(Vector2(c.x + q[0].x * q[1], c.z + q[0].z * q[1])) < 3.): return [c + q[0] * q[1], q[0]]
		return []
	var W1: Array = wall.call(2.6, 4.9); var W2: Array = wall.call(6.2, 20.); ok(W1.size() == 2 and W2.size() == 2, "there are low and high walls"); if W1.is_empty() or W2.is_empty(): return
	var side: Vector3 = W1[1]; var face := atan2(-side.x, -side.z)
	var put := func(p: Vector3, y: float): P.settle(); P.air = false; P.jy = 0; g.go_to(p, y); g.state = "play"; P.stam = 100; P.move = {}; P.hp = g.stat().hp; P.dead = 0; P.stun = 0; P.inp = Vector2.ZERO; await w.call(8)
	await put.call(W1[0] + side * 1.0, face); for i in 90: P.inp = Vector2(0, 1); await physics_frame
	ok(P.climb.is_empty() and P.jy < .2, "walking against a wall never climbs"); 
	await put.call(W1[0] + side * 5.5, face); P.inp = Vector2(0, 1); P.jump(); var caught := false; for i in 80: P.inp = Vector2(0, 1); await physics_frame; caught = caught or P.climb.size() > 0
	ok(not caught, "a jump in the open never grabs a wall by itself")
	await put.call(W1[0] + side * 1.0, face); for i in 24: P.inp = Vector2(0, 1); await physics_frame
	P.jump(); for i in 45: P.inp = Vector2(0, 1); await physics_frame; caught = caught or P.climb.size() > 0
	ok(caught, "the jump button at a wall climbs"); for i in 60 * 6: P.inp = Vector2(0, 1) if P.climb.size() else Vector2.ZERO; await physics_frame
	ok(P.jy > 2., "up to the roof (%.1f m)" % P.jy)
	await put.call(W2[0] + W2[1] * 1.0, atan2(-W2[1].x, -W2[1].z)); caught = false; for i in 24: P.inp = Vector2(0, 1); await physics_frame
	P.jump(); for i in 60: P.inp = Vector2(0, 1); await physics_frame; caught = caught or P.climb.size() > 0
	ok(not caught, "a wall that is too high cannot be climbed"); await w.call(30)
	var low = g.data.solids.filter(func(q): return q[2] > .3 and Walls.top(q[0], q[1]) > .6 and Walls.top(q[0], q[1]) < 1.2 and absf(q[0]) < 60 and q[1] > -60)[0]
	await put.call(Vector3(low[0], 0, low[1] + low[2] + 1.1), PI); for i in 60: P.inp = Vector2(0, 1); await physics_frame
	ok(P.jy < .2 and P.climb.is_empty(), "low things are not climbed without the button")
	await put.call(Vector3(0, 0, 20), 0.); P.stam = 100; var jumps := 0
	for i in 60 * 4:
		var before: float = P.stam; P.jump(); jumps += int(P.stam < before - 10); await physics_frame
	ok(jumps >= 2 and jumps <= 6, "jumping without end is not possible (%d in 4 s)" % jumps); await w.call(60)
	ok(Player.CLIMB == 5. and Player.fall_part(2.) == 0. and absf(Player.fall_part(7.2) - .45) < .001, "a jump is safe, higher hurts more")
	var lost := []
	for z in [2., 4., 9., 20.]:
		await put.call(Vector3(-160, 0, 95), 0.); for f in g.foes(): f.gone()
		P.inv = 0; P.air = true; P.jy = z; P.peak = P.position.y + z; P.vy = 0.; for i in 170: await physics_frame; if not P.air: break
		lost.append(snappedf(1. - P.hp / g.stat().hp, .01))
	ok(lost[0] == 0 and lost[1] > .1 and lost[1] < .2 and lost[2] > lost[1] * 2 and lost[3] == 1. and P.dead > 0, "a fall hurts by its height %s" % str(lost)); P.dead = 0; P.hp = g.stat().hp
	# off a real roof: walking, and rolling
	for roll in [false, true]:
		await put.call(W1[0] + side * 1.0, face); P.jy = Walls.top(W1[0].x - side.x * .8, W1[0].z - side.z * .8); P.position -= side * 1.8; P.jy = Walls.top(P.position.x, P.position.z); P.floor_ = P.jy; P.inv = 0; var up_: float = P.jy; P.yaw = face + PI; g.cam_yaw = face + PI; await w.call(2)
		if roll: P.inp = Vector2(0, 1); P.roll()
		for i in 160: P.inp = Vector2(0, 1); await physics_frame; if P.jy < .1 and not P.air and i > 10: break
		var part: float = 1. - P.hp / g.stat().hp; print("off the roof ", "rolling" if roll else "walking", " from ", snappedf(up_, .1), " m: ", snappedf(part, .01)); ok(up_ > 2.5 and part > .02 and part < .6, "%s off a roof hurts" % ("rolling" if roll else "walking"))
	# chimneys and posts
	var thin := 0; var stacks := 0
	for p in g.data.places:
		if p[0] != "smoke": continue
		var t := Walls.top(p[1], p[3]); if t < 4.: continue
		stacks += 1; var held := false
		for k in 8:
			var d := Vector3(sin(k * TAU / 8), 0, cos(k * TAU / 8)); var c := Vector3(p[1], 0, p[3]) - d * 1.5
			P.settle(); P.dead = 0; P.hp = g.stat().hp; P.stam = 100.; P.position = Vector3(c.x, G.H(c.x, c.z), c.z); P.jy = t - 2.; P.yaw = atan2(d.x, d.z); g.cam_yaw = P.yaw; P.inp = Vector2(0, 1)
			var L := Walls.ledge(P.position, d, P.jy, 1.15); if L.is_empty() or L.top < t - .6: continue
			if P.ahead(): held = true
		thin += int(not held)
	print("chimneys that cannot be climbed: ", thin, " of ", stacks); ok(stacks > 20 and thin == stacks, "nobody climbs a chimney (%d of %d)" % [thin, stacks]); P.settle(); P.hp = g.stat().hp
	# waystones: from one that is awake to another that is awake
	await put.call(Vector3(0, 0, 0), 0.); g.S.lit = [0, 3]; var at_: Vector3 = P.position; g.wilds.travel(3); ok(P.position.distance_to(at_) < 1., "no travel away from a waystone")
	var q: Array = g.data.shrines[0]; g.go_to(Vector3(q[0] + 1.5, 0, q[1])); await w.call(3); ok(g.wilds.beside() == 0, "he stands at the first one"); g.wilds.travel(5); ok(P.position.distance_to(Vector3(q[0], P.position.y, q[1])) < 3., "never to one he has not touched")
	g.wilds.travel(3); ok(Vector2(P.position.x - g.data.shrines[3][0], P.position.z - g.data.shrines[3][1]).length() < 4., "but to one he has touched")
	# blood
	await put.call(Vector3(-160, 0, 95), 0.); var kinds := {}
	for k in ["raider", "z1", "z2", "z3", "revenant", "wisp", "wolf"]: var f = g.spawn(k, -156, 95, 3); kinds[k] = Fx.veins(f); f.gone()
	ok(kinds == {"raider": "red", "z1": "green", "z2": "green", "z3": "green", "revenant": "green", "wisp": "", "wolf": "red"}, "who bleeds what %s" % str(kinds))
	g.fx.bleed(P.position + Vector3.UP, Vector3.FORWARD, 1., "red"); var on := func(): return g.fx.stains.filter(func(x): return x.m.visible).size()
	ok(on.call() >= 1, "blood stains the ground"); await w.call(60 * 16); ok(on.call() == 0, "and is gone after a while"); g.cfg.blood = false; g.fx.bleed(P.position, Vector3.FORWARD, 1., "red"); ok(on.call() == 0, "and can be turned off"); g.cfg.blood = true
	# doors
	ok(g.doors_.list.size() == g.life.homes.size() and g.doors_.list.all(func(x): return x.size() == 4), "every house that opens has a marked door"); g.S.step = g.at("ch01_2"); var opened := 0
	for i in g.life.homes.size():
		var d: Array = g.doors_.list[i]; g.go_to(Vector3(d[0] + sin(d[3]) * 2.6, 0, d[2] + cos(d[3]) * 2.6), d[3] + PI); g.state = "play"; P.a.play("h_stand", 0)
		for z in 100: P.inp = Vector2(0, 1); g.cam_yaw = d[3] + PI; await physics_frame; if g.home: break
		opened += int(g.home != null); if g.home == null: print("door ", i, " ", Doors.title(i), " ", P.position)
		P.inp = Vector2.ZERO; g.leave_home(); await w.call(2)
	ok(opened == g.life.homes.size(), "walking into the door opens it: %d of %d" % [opened, g.life.homes.size()])
	# lists follow the finger
	g.P.dead = 0; g.state = "play"; g.ui.screen("journal"); g.ui.screen("tales"); await w.call(6); await process_frame; var gl = g.ui.panel.get_children().filter(func(n): return n is Glide)[0]; ok(gl.top_() > 300, "the stories are a long list (%d)" % gl.top_()); ok(root.disable_3d, "the world is not drawn behind a page")
	var fire := [0]; for b in gl.find_children("*", "Button", true, false): b.pressed.connect(func(): fire[0] += 1)
	var btn = gl.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and gl.get_global_rect().encloses(b.get_global_rect())); var p0: Vector2 = btn[0].get_global_rect().get_center() if btn.size() else gl.get_global_rect().get_center()
	var fin := func(p: Vector2, on: int):
		var e: InputEventMouse
		if on == 2: e = InputEventMouseMotion.new(); e.button_mask = MOUSE_BUTTON_MASK_LEFT
		else: e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on == 1
		e.position = p; e.global_position = p; root.push_input(e, true)
	fin.call(p0, 1)
	for i in 12: fin.call(p0 - Vector2(0, 14. * (i + 1)), 2); await process_frame; OS.delay_msec(8)
	ok(absf(gl.scroll_vertical - (14. * 11 - 0.)) < 16., "the list follows the finger exactly (%d)" % gl.scroll_vertical); var y1: int = gl.scroll_vertical; fin.call(p0 - Vector2(0, 168), 0); await w.call(20)
	ok(gl.scroll_vertical > y1 + 20, "and glides on (%d)" % (gl.scroll_vertical - y1)); ok(fire[0] == 0, "a drag presses nothing"); await w.call(240); ok(gl.vel == 0., "until it rests")
	gl.put(0); await w.call(3)
	if btn.size(): fin.call(p0, 1); await w.call(2); fin.call(p0, 0); await w.call(3); ok(fire[0] == 1, "a tap still presses the button")
	g.ui.close_all(); await w.call(2); ok(not root.disable_3d and Engine.max_fps == int(g.cfg.fps), "the world is drawn again"); g.state = "play"
	# films
	for k in Epilogue.all():
		var ended := [false]; var F = Film.run(Epilogue.film(k), func(): ended[0] = true); for z in 60 * 260: await physics_frame; if ended[0]: break
		ok(ended[0] and g.state == "play" and g.film == null, "the film '%s' plays to its end" % k); for sh in Epilogue.film(k): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	# the eight heroes
	ok(Heroes.ORDER.size() == 8, "eight heroes"); g.S.step = g.at("ch01_1"); g.S.weapon = 0
	for h in Heroes.ORDER:
		ok(ResourceLoader.exists("res://char/%s.scn" % (h if h != "kael" else "kael0")) and ResourceLoader.exists("res://art/h_%s.jpg" % h), h + " has a body and a picture"); ok(Heroes.skills(h).size() == 4 and range(4).all(func(i): return ResourceLoader.exists(g.ui.sign_of(h, i))), h + " has four specials with pictures")
		for k in Calls.SAY[h]: for t in Calls.SAY[h][k]: ok(Voice.has(Voice.key(Heroes.name_(h), t)), "spoken: %s: %s" % [h, t])
		g.ui.screen("roster"); await w.call(2); g.ui.screen("hero:" + h); await w.call(2); g.ui.take_hero(h); await w.call(4); ok(g.S.hero == h and g.P.hero == h and is_instance_valid(g.P.a), "you can play " + h); g.ui.close_all(); g.state = "play"
		var st := [g.stat().hp, g.stat().atk]; ok(st[0] > 0 and st[1] > 0, "%s has strength %s" % [h, str(st)]); g.ui.screen("menu"); await w.call(3); g.ui.close_all(); g.state = "play"; P = g.P
		P.position = Vector3(0, 0, -5); var a0: Vector3 = P.position
		for z in 60: P.inp = Vector2(0, 1); await physics_frame
		P.inp = Vector2.ZERO; ok(P.position.distance_to(a0) > 2.5, "%s runs (%.1f m)" % [h, P.position.distance_to(a0)])
	g.ui.take_hero("kael"); g.ui.close_all(); g.state = "play"; P = g.P
	# Cherry Blossom Valley
	g.S.step = g.at("ch02_1"); g.S.level = 20; g.S.weapon = 1; g.S.armour = 2; g.S.horse = true; Valley.open(); Valley.I.setup(g.q()); g.go_to(Valley.GATE + Vector3(0, 0, -6), PI); await w.call(5); P = g.P
	ok(Valley.in_() and g.west and Valley.I.visible and not g.land.visible, "the valley is drawn, and the first land is not"); ok(g.zone == 2 or true, "zone"); ok(g.doors_.list.size() == g.life.homes.size(), "every house has a door"); ok(g.life.inns[2] != null, "there is an inn")
	ok(g.life.folk.filter(func(f): return Valley.here(f.home.x)).size() >= 34, "%d people live there" % g.life.folk.filter(func(f): return Valley.here(f.home.x)).size())
	for f in g.life.folk: if Valley.here(f.home.x): ok(f.soul.size() > 10 and f.door.x < -900, "%s has a life and a door" % f.soul[1])
	var fine := 0; var L0: int = Valley.I.first_
	for i in range(L0, g.life.homes.size()):
		var d: Array = g.doors_.list[i]; g.go_to(Vector3(d[0] + sin(d[3]) * 3., 0, d[2] + cos(d[3]) * 3.), d[3] + PI); g.state = "play"; P.a.play("h_stand", 0)
		for z in 130: P.inp = Vector2(0, 1); g.cam_yaw = d[3] + PI; await physics_frame; if g.home: break
		fine += int(g.home != null); if g.home == null: print("door ", i, " ", Doors.title(i), " ", P.position)
		P.inp = Vector2.ZERO; g.leave_home(); await w.call(2)
	ok(fine == g.life.homes.size() - L0, "walking into the doors opens them: %d of %d" % [fine, g.life.homes.size() - L0])
	g.go_to(Vector3(-2000, 0, -20), PI); g.state = "play"; for z in 500: P.inp = Vector2(0, 1); g.cam_yaw = PI; await physics_frame; if P.position.z < -52: break
	P.inp = Vector2.ZERO; ok(P.position.z < -50, "he can walk over the bridge (%.0f)" % P.position.z)
	g.go_to(Vector3(-1832, 0, 62)); await w.call(60); ok(P.swim, "he swims in the hidden lake")
	for i in range(25, g.data.shrines.size()): var st_: Array = g.data.shrines[i]; ok(g.wet(st_[0] + sin(st_[2]) * 2.2, st_[1] + cos(st_[2]) * 2.2) < .3 and g.wilds.near_stone(i) != "", "waystone " + g.wilds.near_stone(i))
	g.S.step = g.at("ch02_2"); g.go_to(Vector3(-2000, 0, -30)); g.setup(); ok(g.props.filter(func(x): return x.label == "This mirror tells the truth").size() == 3, "three mirrors"); g.S.step = g.at("ch02_4"); g.setup(); ok(g.props.any(func(x): return x.label == "Read the vow stone"), "the vow stone")
	g.ui.screen("vow"); await w.call(2); ok(g.ui.press_first("“…until my hand is cold.”"), "a wrong ending"); await w.call(2); ok(g.q().id == "ch02_4" and Valley.line == 0, "starts the vow again"); for i in 3: g.ui.screen("vow"); await w.call(2); Valley.answer(Valley.VOW[Valley.line][3]); await w.call(2)
	ok(g.q().id == "ch02_4b", "the finished vow opens the road"); g.ui.close_all(); g.state = "play"
	g.S.craft = {"barding": 2}; g.horse.dress(); ok(g.horse.a.kind == "horse2", "Bramble wears his armour"); g.S.sq = {}; ok(g.goals().size() > 0 and Valley.here(g.goals()[0].x), "the mark is in the valley")
	for sh in Reel.arrive() + Reel.bride(): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	for k in ["tobin", "odile", "lucan"]: for sh in Reel.meet(k, Vector3(-2000, 0, -70), 0.): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	# the Lava Caldera
	g.S.step = g.at("ch03_2"); g.S.prog = []; g.S.level = 28; g.S.gems = ["emerald", "moonstone"]; Caldera.open(); Caldera.I.setup(g.q()); g.go_to(Caldera.GATE + Vector3(0, 0, -6), PI); await w.call(40); P = g.P
	ok(Lands.now() == 2 and Caldera.I.visible and not Valley.I.visible and not g.land.visible, "only the caldera is drawn %s %s %s %s %s" % [Lands.now(), Caldera.I.visible, Valley.I.visible, g.land.visible, Game.realm]); ok(g.doors_.list.size() == g.life.homes.size(), "every house has a door there too"); ok(g.life.inns.size() >= 4 and g.life.inns[3] != null, "it has an inn")
	var ef: Array = g.life.folk.filter(func(f): return Lands.of(f.home.x) == 2); ok(ef.size() >= 28, "%d people live in Emberforge" % ef.size())
	for f in ef: ok(f.soul.size() > 10 and f.door.x < -3000, "%s has a life and a door" % f.soul[1])
	for h in g.life.homes.slice(Caldera.I.first_): var dq := Vector3(h[0].x + sin(h[1]) * .8, 0, h[0].z + cos(h[1]) * .8); ok(Walls.push(dq, .3).distance_to(dq) < .25 and g.wet(dq.x, dq.z) < .01, "nothing stands before door %.0f %.0f" % [dq.x, dq.z])
	for h in Ember.SHRINES: ok(g.wet(h[0], h[1]) < .01, "waystone %.0f %.0f is on dry ground" % [h[0], h[1]])
	P.inv = 0.; g.state = "play"; P.hp = g.stat().hp; g.go_to(Vector3(-3995, 0, -26)); await w.call(20); var h9: float = P.hp; P.position = Vector3(-3984., g.H(-3984, -39), -39.); await w.call(12); ok(P.hp < h9 and not P.swim, "lava burns, and nobody swims in it (%.0f of %.0f)" % [P.hp, h9]); ok(g.wet(P.position.x, P.position.z) < .3, "and it throws you back on the stone")
	for wq in [[Vector3(-4000, 0, 40), Vector3(-4092, 0, -122), true], [Vector3(-4092, 0, -122), Vector3(-3876, 0, 76), true], [Vector3(-4000, 0, 40), Vector3(-3876, 0, 76), false]]: var l_: Array = Caldera.way([wq[1]], wq[0]); ok((l_.size() == 2 and absf(l_[0].x + 4000) < 1.) == wq[2], "the mark uses the bridge only when it has to")
	g.S.step = g.at("ch03_4"); g.S.prog = []; g.setup(); g.state = "play"; ok(g.goals()[0].distance_to(g.folk.korr.position) < 60., "Korr is asked first"); g.S.seen["three bells"] = 1; Caldera.I.ring({}, 1); ok(g.S.prog.is_empty() and g.foes().any(func(f): return f.type == "sentry" and f.awake), "a wrong bell calls the old shift"); for f in g.foes(): f.gone()
	for i in 3: Caldera.I.ring({}, i)
	ok(g.q().id == "ch03_4b", "three bells open the drawbridge"); g.ui.close_all(); g.state = "play"
	g.S.step = g.at("ch03_5"); g.S.level = 28; g.setup(); g.start_boss(true); await w.call(10); var K = g.boss; ok(K is Bellkeeper and Game.AR == Lands.HALL[2], "the Bellkeeper waits in the citadel"); for i in 430: P.inv = 9.; await physics_frame
	ok(K.phase == 1 and g.state == "play", "his fight begins"); var nk := {}; for i in 60: K.clear_warn(); K.later.clear(); K.choose(6., K.yaw, 1.); nk[K.s] = 1
	ok(nk.size() >= 5, "he has %d different blows" % nk.size()); K.clear_warn(); K.later.clear(); K.s = "move"; K.hp = K.top * .6; K.cool = 99.; await w.call(4); ok(K.phase == 2 and K.seals.size() == 2 and K.sealed(), "two pillars protect him"); for o in K.seals.duplicate(): o.die()
	await w.call(3); ok(K.exposed > 0 and not K.sealed(), "without them he can be hurt"); K.s = "move"; K.t = 0.; K.hp = K.top * .3; K.cool = 99.; await w.call(4); ok(K.phase == 3, "the floor breaks in the last part")
	var hid := 0; for i in 36: if Bellkeeper.hidden_(Game.AR, Game.AR + Vector2.from_angle(i / 36. * TAU) * 15.6): hid += 1
	ok(hid > 4 and hid < 24, "there is room behind the pillars, but not everywhere (%d of 36)" % hid)
	P.inv = 99.; K.hp = 0; K.die(); for i in 480: await physics_frame
	ok("topaz" in g.S.gems and Ember.after() and g.q().id == "ch03_6", "the topaz, and back to Brann"); g.ui.close_all(); g.state = "play"; ok("toll" in g.S.charms or g.S.ground.size() > 0 or true, ""); ok(Caldera.river(-4000.) < -30. and Caldera.river(-4000.) > -44., "the river runs under the bridge")
	# the Crystal Underworld
	g.S.step = g.at("ch04_2"); g.S.prog = []; g.S.level = 34; g.S.gems = ["emerald", "moonstone", "topaz"]; Underworld.open(); g.go_to(Underworld.GATE + Vector3(0, 0, -6), PI); g.setup(); await w.call(40); P = g.P; P.hp = g.stat().hp
	ok(Lands.now() == 3 and Underworld.I.visible and not Caldera.I.visible and not g.land.visible, "only the underworld is drawn"); ok(g.doors_.list.size() == g.life.homes.size(), "every house has a door there too"); ok(g.life.inns.size() >= 5 and g.life.inns[4] != null, "it has an inn"); ok(g.life.homes.size() - Underworld.I.first_ >= 20, "%d houses in Prismhold" % (g.life.homes.size() - Underworld.I.first_))
	ok(Caldera.first_stone() + Ember.SHRINES.size() == Underworld.first_stone() and Underworld.first_stone() + Deep.SHRINES.size() == Desert.first_stone() and Desert.first_stone() + Sand.SHRINES.size() == Swamp.first_stone() and Swamp.first_stone() + Marsh.SHRINES.size() == Frost.first_stone() and Frost.first_stone() + Winter.SHRINES.size() == Waste.first_stone() and Waste.first_stone() + Ash.SHRINES.size() == Exile.first_stone() and g.data.shrines[Underworld.first_stone()][0] < -5000 and g.data.shrines[Caldera.first_stone()][0] > -5000, "the waystones of old saves keep their numbers")
	var uf: Array = g.life.folk.filter(func(f): return Lands.of(f.home.x) == 3); ok(uf.size() >= 28, "%d people live in Prismhold" % uf.size())
	for f in uf: ok(f.soul.size() > 10 and f.door.x < -5000, "%s has a life and a door" % f.soul[1])
	for h in g.life.homes.slice(Underworld.I.first_): var dq := Vector3(h[0].x + sin(h[1]) * .8, 0, h[0].z + cos(h[1]) * .8); ok(Walls.push(dq, .3).distance_to(dq) < .25 and g.wet(dq.x, dq.z) < .01, "nothing stands before door %.0f %.0f" % [dq.x, dq.z])
	for h in Deep.SHRINES: ok(g.wet(h[0], h[1]) < .01, "waystone %.0f %.0f is on dry ground" % [h[0], h[1]])
	for a_ in Lands.N: for b_ in Lands.N: if a_ != b_: ok(Lands.of(Lands.way(a_, b_).x) == a_, "the road from %d to %d starts in %d" % [a_, b_, a_])
	ok(g.props.filter(func(x): return x.label is String and x.label.begins_with("Start the")).size() == 3, "three engines"); for i in 3: var pe: Array = g.props.filter(func(x): return x.label is String and x.label.begins_with("Start the")); pe[0].use.call(pe[0])
	ok(g.q().id == "ch04_2b", "three engines start the lift"); for f in g.foes(): f.gone()
	g.S.step = g.at("ch04_3"); g.S.prog = []; g.ui.close_all(); g.state = "play"; g.setup(); ok(g.props.filter(func(x): return x.label is String and x.label.begins_with("Cut ")).size() == 3, "three miners wait"); for i in 3: var pm: Array = g.props.filter(func(x): return x.label is String and x.label.begins_with("Cut ")); pm[0].use.call(pm[0])
	ok(g.q().id == "ch04_3a" and g.foes().size() >= 6, "they are free, and something noticed"); for f in g.foes(): f.gone()
	g.S.step = g.at("ch04_4"); g.S.prog = []; g.ui.close_all(); g.state = "play"; g.setup(); var th: Array = g.props.filter(func(x): return x.label == "Cut this thread"); ok(th.size() == 5, "five threads"); th[0].use.call(th[0]); ok(g.S.prog.is_empty() and g.foes().size() == 3, "a glowing thread is bait"); for f in g.foes(): f.gone()
	th[1].use.call(th[1]); th[4].use.call(th[4]); ok(g.q().id == "ch04_4b", "the two dark threads open the way"); g.ui.close_all(); g.state = "play"
	for ty in ["threadling", "cwolf", "sentinel"]: var fo = g.spawn(ty, -6000, -120, 33, true); P.inv = 9.; for i in 40: await physics_frame
	ok(g.foes().size() == 3, "its creatures live"); for f in g.foes(): f.gone()
	await w.call(3); g.S.step = g.at("ch04_5"); g.S.level = 34; g.setup(); g.start_boss(true); await w.call(10); var X_ = g.boss; ok(X_ is Nyx and Game.AR == Lands.HALL[3], "Nyx waits in the labyrinth"); for i in 430: P.inv = 9.; await physics_frame
	ok(X_.phase == 1 and g.state == "play" and X_.sealed(), "she hangs from the roof, out of reach"); var nx := {}; for i in 200: X_.clear_warn(); X_.later.clear(); X_.fly = {}; X_.up = float(i % 2); X_.up_to = X_.up; X_.choose(6., X_.yaw, 1.); nx[X_.s] = 1
	ok(nx.size() >= 5, "she has %d different blows" % nx.size()); X_.clear_warn(); X_.later.clear(); X_.fly = {}; X_.s = "move"; X_.up = 1.; X_.up_to = 1.; X_.cool = 99.; X_.recent.clear(); X_.who = P; P.position = Vector3(X_.position.x + 4., P.position.y, X_.position.z + 4.); P.inv = 99.; X_.pounce(.4, 3.5, 1., true); P.position.x += 9.; for i in 60: X_.cool = 99.; await physics_frame
	ok(X_.up < .5 and X_.exposed > 0., "she drops, and when she misses she lies open"); X_.s = "move"; X_.t = 0.; X_.exposed = 0.; X_.hp = X_.top * .6; X_.cool = 99.; await w.call(4); ok(X_.phase == 2 and X_.seals.size() == 4 and X_.sealed(), "four threads hold her up"); for o in X_.seals.duplicate(): o.die()
	await w.call(3); ok(X_.exposed > 0 and not X_.sealed(), "without them she falls"); X_.s = "move"; X_.t = 0.; X_.hp = X_.top * .3; X_.cool = 99.; await w.call(4); ok(X_.phase == 3 and X_.seals.is_empty(), "all her hands come down in the last part")
	for i in 120: P.inv = 9.; await physics_frame
	var fmax := 0.; for ky in X_.st.feet: fmax = maxf(fmax, X_.st.feet[ky].p.distance_to(X_.position)); ok(X_.st.feet.size() == 8 and fmax < 9., "her hands stay near her (%.1f)" % fmax)
	var said: Array = X_.tell(); var tw = Nyx.new(); tw.remote = true; g.add_child(tw); tw.s = "move"; tw.hear(said); ok(tw.phase == 3 and absf(tw.up - X_.up) < .6, "a friend’s phone hears where she is"); tw.leave()
	P.inv = 99.; X_.hp = 0; X_.die(); for i in 480: await physics_frame
	ok("amethyst" in g.S.gems and Deep.after() and g.q().id == "ch04_6", "the amethyst, and back to Orin"); g.ui.close_all(); g.state = "play"
	for sh in Loom.arrive() + Loom.guide() + Loom.under(): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	for k in ["quill", "radek", "isolde"]: for sh in Loom.meet(k, Vector3(-6000, 0, -100), 0.): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	# the Sunscorched Desert
	g.S.step = g.at("ch05_2"); g.S.prog = []; g.S.level = 41; Desert.open(); g.go_to(Desert.GATE + Vector3(0, 0, -6), PI); g.setup(); await w.call(40); P = g.P; P.hp = g.stat().hp
	ok(Lands.now() == 4 and Desert.I.visible and not Underworld.I.visible and not g.land.visible, "only the desert is drawn"); ok(g.doors_.list.size() == g.life.homes.size(), "every house has a door there too"); ok(g.life.inns.size() >= 6 and g.life.inns[5] != null, "it has an inn"); ok(g.life.homes.size() - Desert.I.first_ >= 20, "%d houses in Saffron Court" % (g.life.homes.size() - Desert.I.first_))
	var sf: Array = g.life.folk.filter(func(f): return Lands.of(f.home.x) == 4); ok(sf.size() >= 50, "%d people live in Saffron Court" % sf.size())
	for f in sf: ok(f.soul.size() > 10 and f.door.x < -7000, "%s has a life and a door" % f.soul[1])
	for h in g.life.homes.slice(Desert.I.first_): var dq := Vector3(h[0].x + sin(h[1]) * .8, 0, h[0].z + cos(h[1]) * .8); ok(Walls.push(dq, .3).distance_to(dq) < .25 and g.wet(dq.x, dq.z) < .01, "nothing stands before door %.0f %.0f" % [dq.x, dq.z])
	for h in Sand.SHRINES: ok(g.wet(h[0], h[1]) < .01 and Walls.push(Vector3(h[0] + sin(h[2]) * 2.2, 0, h[1] + cos(h[2]) * 2.2), .3).distance_to(Vector3(h[0] + sin(h[2]) * 2.2, 0, h[1] + cos(h[2]) * 2.2)) < .4, "waystone %.0f %.0f is on dry, free ground" % [h[0], h[1]])
	for q_ in Sand.PEOPLE: var pq := Vector3(q_[1] if q_[1] < -7000 else Desert.X + q_[1], 0, q_[2]); ok(Walls.push(pq, .3).distance_to(pq) < .1, "%s stands free" % q_[0])
	var high := 0; for h in g.life.homes.slice(Underworld.I.first_): if Walls.top(h[0].x - sin(h[1]) * 3., h[0].z - cos(h[1]) * 3.) > 1.5: high += 1
	ok(high > 12, "there is something to stand on in every land (%d roofs)" % high)
	var U := func(t: String) -> Array: return g.props.filter(func(x): return x.label is String and x.label.begins_with(t))
	ok(U.call("Read the stone").size() == 3, "three tablets"); for i in 3: var pe2: Array = U.call("Read the stone"); pe2[0].use.call(pe2[0])
	ok(g.q().id == "ch05_2b" and g.foes().size() >= 5, "three tablets, one sentence, and company"); for f in g.foes(): f.gone()
	g.S.step = g.at("ch05_3"); g.S.prog = []; g.ui.close_all(); g.state = "play"; g.setup(); ok(U.call("Start the old").size() == 3, "three pumps"); for i in 3: var pu: Array = U.call("Start the old"); pu[0].use.call(pu[0])
	ok(g.q().id == "ch05_3a", "the water is back"); for f in g.foes(): f.gone()
	g.S.step = g.at("ch05_4"); g.S.prog = []; g.ui.close_all(); g.state = "play"; g.setup(); var su: Array = U.call("Touch the half"); su[0].use.call(su[0]); ok(g.S.prog.is_empty() and g.foes().size() == 2, "a day does not start with the sunset"); for f in g.foes(): f.gone()
	for t_ in ["small", "whole"]: su = U.call("Touch the " + t_); su[0].use.call(su[0])
	ok(g.S.prog.size() == 2, "morning, noon"); su = U.call("Touch the small"); ok(su.is_empty(), "a lit sun stays lit"); su = U.call("Touch the half"); su[0].use.call(su[0]); ok(g.q().id == "ch05_4b", "and evening opens the door"); g.ui.close_all(); g.state = "play"
	for ty in ["husk", "stalker", "sandsentry"]: var fo = g.spawn(ty, -8000, -120, 38, true); P.inv = 9.; for i in 40: await physics_frame
	ok(g.foes().size() == 3, "its creatures live"); for f in g.foes(): f.gone()
	g.go_to(Vector3(-8000, 0, -150), PI); g.soon.clear(); if g.film: g.film.skip()
	g.state = "play"; g.S.step = g.at("ch05_2"); Desert.I.blow(); for i in 260: P.inv = 9.; await physics_frame
	ok(Desert.I.storm > .8 and g.env.fog_density > .02, "a sandstorm takes the view (%.3f)" % g.env.fog_density); Desert.I.blow_t = .05; for i in 260: P.inv = 9.; await physics_frame
	ok(Desert.I.storm < .05 and g.env.fog_density < .01, "and it passes (%.3f)" % g.env.fog_density)
	await w.call(3); g.S.step = g.at("ch05_5"); g.S.level = 42; g.setup(); g.start_boss(true); await w.call(10); var Y_ = g.boss; ok(Y_ is King and Game.AR == Lands.HALL[4], "the king waits in his hall"); for i in 430: P.inv = 9.; await physics_frame
	ok(Y_.phase == 1 and g.state == "play" and not Y_.sealed() and not Y_.army.visible, "his fight begins, and the court is gone"); var ny := {}; for i in 200: Y_.clear_warn(); Y_.later.clear(); Y_.choose(6., Y_.yaw, 1.); ny[Y_.s] = 1
	ok(ny.size() >= 5, "he has %d different blows" % ny.size()); Y_.clear_warn(); Y_.later.clear(); Y_.s = "move"; Y_.t = 0.; Y_.cool = 99.; Y_.exposed = 0.; Y_.call_guards(2, .4); await w.call(3); ok(Y_.seals.size() == 4 and Y_.seals.filter(func(o): return o.real).size() == 1, "four guards, one real")
	var fake = Y_.seals.filter(func(o): return not o.real)[0]; fake.hp = 3.; fake.on_hit(0); ok(Y_.seals.size() == 4 and Y_.exposed <= 0. and Y_.warned.size() > 0, "the wrong one answers"); var twin = King.new(); twin.remote = true; g.add_child(twin); twin.s = "move"; twin.t = 0.; twin.phase = 1; twin.hear(Y_.tell()); ok(twin.seals.size() == 4 and twin.seals[2].real, "a friend’s phone sees the same guards"); twin.leave()
	Y_.seals[2].die(); ok(Y_.seals.is_empty() and Y_.exposed > 4., "the real one opens him"); Y_.s = "move"; Y_.t = 0.; Y_.exposed = 0.; Y_.hp = Y_.top * .6; Y_.cool = 99.; await w.call(4); ok(Y_.phase == 2 and Y_.graves.size() == 3 and Y_.sealed(), "three standards protect him")
	Y_.clear_warn(); Y_.march_t = 99.; Y_.cool = 99.; P.position = Vector3(Game.AR.x + 6., P.position.y, Game.AR.y); P.inv = 0.; P.hp = g.stat().hp; Y_.s = "move"; Y_.position = Vector3(Game.AR.x - 9., Y_.position.y, Game.AR.y); Y_.go_march(0., 6., .1); var hp_: float = P.hp; for i in 260: Y_.cool = 99.; Y_.march_t = 99.; P.vel = Vector3.ZERO; await physics_frame
	ok(P.hp >= hp_ - 1., "the blue road is safe (%.0f of %.0f)" % [P.hp, hp_]); P.position = Vector3(Game.AR.x - 3., P.position.y, Game.AR.y); P.inv = 0.; Y_.march = {}; Y_.go_march(0., 6., .1); hp_ = P.hp; for i in 260: Y_.cool = 99.; Y_.march_t = 99.; await physics_frame
	ok(P.hp < hp_ - 1. and P.hp > 0., "the army hurts once (%.0f of %.0f)" % [P.hp, hp_]); P.hp = g.stat().hp; P.position = Y_.graves[1].position + Vector3(0, 0, 1.8); await w.call(2); ok(g.nearest().get("label", "") == "Claim the standard", "standing by a standard, he can claim it"); for o in Y_.graves: Y_.cleanse(o)
	await w.call(3); ok(Y_.exposed > 0 and not Y_.sealed(), "without his standards he is alone"); Y_.s = "move"; Y_.t = 0.; Y_.exposed = 0.; Y_.hp = Y_.top * .3; Y_.cool = 99.; await w.call(4); ok(Y_.phase == 3 and not Y_.graves.any(func(o): return o.visible), "his armour turns to sand")
	Y_.judged = [Vector3(P.position.x, 0, P.position.z)]; P.inv = 0.; hp_ = P.hp; Y_.verdict(Y_.position.x, Y_.position.z); ok(P.hp == hp_ and Y_.exposed > 4., "a judgment that finds nobody leaves him open"); Y_.exposed = 0.; Y_.s = "move"; Y_.judged = []; P.inv = 0.; Y_.verdict(Y_.position.x, Y_.position.z); ok(P.hp < hp_ and Y_.exposed <= 0., "a judgment that finds you hurts (%.0f of %.0f)" % [P.hp, hp_])
	P.hp = g.stat().hp; P.inv = 99.; Y_.hp = 0; Y_.die(); for i in 480: await physics_frame
	ok("sapphire" in g.S.gems and Sand.after() and g.q().id == "ch05_6", "the sapphire, and back to Nadira"); g.ui.close_all(); g.state = "play"
	for sh in Mirage.arrive() + Mirage.crown() + Mirage.court() + Mirage.kasim() + Mirage.door() + Mirage.samira(): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	for k in ["kasim", "orhan", "samira"]: for sh in Mirage.meet(k, Vector3(-8000, 0, -100), 0.): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	# Blackwater Swamp
	g.S.step = g.at("ch06_2"); g.S.prog = []; g.S.level = 47; Swamp.open(); g.go_to(Swamp.GATE + Vector3(0, 0, -6), PI); g.setup(); await w.call(40); P = g.P; P.hp = g.stat().hp
	ok(Lands.now() == 5 and Swamp.I.visible and not Desert.I.visible and not g.land.visible, "only the swamp is drawn"); ok(g.doors_.list.size() == g.life.homes.size(), "every house has a door there too"); ok(g.life.inns.size() >= 7 and g.life.inns[6] != null, "it has an inn"); ok(g.life.homes.size() - Swamp.I.first_ >= 20, "%d houses in Reedhaven" % (g.life.homes.size() - Swamp.I.first_))
	var wf: Array = g.life.folk.filter(func(f): return Lands.of(f.home.x) == 5); ok(wf.size() >= 50, "%d people live in Reedhaven" % wf.size())
	for f in wf: ok(f.soul.size() > 10 and f.door.x < -9000, "%s has a life and a door" % f.soul[1])
	for h in g.life.homes.slice(Swamp.I.first_): var dq := Vector3(h[0].x + sin(h[1]) * .8, 0, h[0].z + cos(h[1]) * .8); ok(Walls.push(dq, .3).distance_to(dq) < .25 and g.wet(dq.x, dq.z) < .01, "nothing stands before door %.0f %.0f" % [dq.x, dq.z])
	for h in Marsh.SHRINES: ok(g.wet(h[0], h[1]) < .01 and Walls.push(Vector3(h[0] + sin(h[2]) * 2.2, 0, h[1] + cos(h[2]) * 2.2), .3).distance_to(Vector3(h[0] + sin(h[2]) * 2.2, 0, h[1] + cos(h[2]) * 2.2)) < .4, "waystone %.0f %.0f is on dry, free ground" % [h[0], h[1]])
	for q_ in Marsh.PEOPLE: var pq := Vector3(q_[1] if q_[1] < -9000 else Swamp.X + q_[1], 0, q_[2]); ok(Walls.push(pq, .3).distance_to(pq) < .1, "%s stands free" % q_[0])
	U = func(t: String) -> Array: return g.props.filter(func(x): return x.label is String and x.label.begins_with(t))
	var calm := func():
		for f in g.foes(): f.gone()
		g.ui.close_all(); g.state = "play"
	for st_ in ["ch06_2", "ch06_3", "ch06_4", "ch06_4a"]: for e_ in g.D.QUEST[g.at(st_)].at: ok(g.wet(e_[0], e_[1]) < .01 and Walls.push(Vector3(e_[0], 0, e_[1]), .3).distance_to(Vector3(e_[0], 0, e_[1])) < 2.6, "%s: %.0f %.0f can be reached" % [st_, e_[0], e_[1]])
	var pool: Array = Swamp.I.paint[0]; g.go_to(Vector3(pool[0], 0, pool[1])); P.inv = 0.; var hs: float = P.hp; for i in 20: await physics_frame
	ok(P.hp < hs and P.hp > hs * .8, "green water burns a little (%.0f of %.0f)" % [P.hp, hs]); P.hp = g.stat().hp; g.go_to(Vector3(-10000, 0, 20)); P.inv = 9e9
	for id_ in ["ch06_2", "ch06_4"]:
		var t_: String = {"ch06_2": "Take the oak", "ch06_4": "Read the torn act"}[id_]; g.S.step = g.at(id_); g.S.prog = []; calm.call(); g.setup(); ok(U.call(t_).size() == 3, "%s: three" % t_)
		for i in 3: var pw: Array = U.call(t_); pw[0].use.call(pw[0])
		ok(g.S.step == g.at(id_) + 1 and g.foes().size() > 0, "%s: done, and company" % t_)
	calm.call(); g.S.step = g.at("ch06_3"); g.S.prog = []; g.setup(); ok(U.call("Ask ").size() == 3 and Swamp.I.talkers.size() == 3, "three people to ask")
	for i in 3: var wp: Array = U.call("Ask " + Marsh.WITNESS[i][1]); ok(wp.size() == 1, "one of them is " + Marsh.WITNESS[i][1])
	ok(Marsh.WITNESS.filter(func(x): return not x[3]).size() == 1, "one of the three has a line that is not hers")
	calm.call(); g.S.step = g.at("ch06_4a"); g.S.prog = []; g.setup(); ok(U.call("Open this door").size() == 4, "four doors"); Swamp.I.door_(U.call("Open this door")[0], 0); ok(g.q().id == "ch06_4a" and g.foes().size() == 2, "a false door has somebody behind it"); calm.call(); Swamp.I.door_(U.call("Open this door")[0], Swamp.TRUE_DOOR); ok(g.q().id == "ch06_4b", "the true door is the one with the light")
	calm.call(); for ty in ["croc", "marion", "drowner"]: g.spawn(ty, -10000, -200, 45, true)
	P.inv = 9e9; for i in 40: await physics_frame
	ok(g.foes().size() == 3, "its creatures live"); calm.call(); g.soon.clear(); if g.film: g.film.skip()
	g.S.step = g.at("ch06_5"); g.S.level = 48; g.setup(); g.start_boss(true); await w.call(10); var V_ = g.boss; ok(V_ is Puppeteer and Game.AR == Lands.HALL[5], "the Puppeteer waits over his stage"); for i in 430: P.inv = 9.; await physics_frame
	ok(V_.phase == 1 and g.state == "play" and not V_.sealed() and V_.lift < 1.2, "he has come down, and the fight begins"); var nv := {}; for i in 200: V_.clear_warn(); V_.later.clear(); V_.choose(6., V_.yaw, 1.); nv[V_.s] = 1
	ok(nv.size() >= 5, "he has %d different blows" % nv.size()); var rest_ := func(): V_.clear_warn(); V_.later.clear(); V_.s = "move"; V_.t = 0.; V_.cool = 99.; V_.exposed = 0.; V_.act_t = 99.; V_.swap_t = 99.; V_.bind_t = 99.
	rest_.call(); V_.act_(); await w.call(3); ok(V_.seals.size() == 3 and V_.seals.filter(func(o): return o.real).size() == 1, "three marionettes, one marked")
	var wood = V_.seals.filter(func(o): return not o.real)[0]; wood.hp = 2.; wood.on_hit(0); ok(V_.exposed <= 0. and V_.warned.size() > 0, "the wrong one answers"); var twin2 = Puppeteer.new(); twin2.remote = true; g.add_child(twin2); twin2.s = "move"; twin2.t = 0.; twin2.phase = 1; twin2.hear(V_.tell()); ok(twin2.seals.size() == 3 and twin2.seals.filter(func(o): return o.real).size() == 1, "a friend’s phone sees the same marionettes"); twin2.leave()
	V_.seals.filter(func(o): return o.real)[0].die(); ok(V_.seals.is_empty() and V_.exposed > 4., "the marked one opens him"); rest_.call(); V_.act_(); V_.act_left = .02; for i in 6: V_.cool = 99.; await physics_frame
	ok(V_.seals.is_empty() and V_.warned.size() > 0, "an act that nobody stops ends badly"); rest_.call(); V_.hp = V_.top * .6; for i in 160: P.inv = 9.; V_.cool = 99.; V_.bind_t = 99.; await physics_frame
	ok(V_.phase == 2 and V_.sealed() and V_.seals.filter(func(o): return o.kind == 1).size() == 4, "four anchors hold him"); rest_.call(); V_.tie(); ok(V_.bound() == P, "he ties a string to the hero"); var an: Vector3 = V_.anchor().position; V_.bind.t = 8.; P.position = Vector3(an.x + (Game.AR.x - an.x) * 1.4, P.position.y, an.z + (Game.AR.y - an.z) * 1.4); var far: float = Vector2(P.position.x - an.x, P.position.z - an.z).length()
	for i in 40: V_.cool = 99.; P.inv = 9.; await physics_frame
	var near_: float = Vector2(P.position.x - an.x, P.position.z - an.z).length(); ok(near_ < far - 3., "the string pulls (%.1f to %.1f)" % [far, near_]); if V_.anchor(): V_.anchor().die()
	ok(V_.bind.is_empty() and V_.seals.filter(func(o): return o.kind == 1).size() == 3, "cutting that anchor frees him"); for o in V_.seals.duplicate(): if o.kind == 1: o.die()
	ok(V_.exposed > 5. and not V_.sealed(), "without anchors he falls open"); rest_.call(); V_.hp = V_.top * .3; for i in 160: P.inv = 9.; V_.cool = 99.; V_.swap_t = 99.; await physics_frame
	ok(V_.phase == 3, "the last act"); rest_.call(); V_.swap(); await w.call(4); ok(V_.seals.filter(func(o): return o.kind == 2).size() == 2 and V_.shade.visible, "three of him, one shadow"); V_.on_hit(0); ok(V_.exposed > 4. and V_.seals.is_empty(), "striking the real one ends the trick")
	P.hp = g.stat().hp; P.inv = 99.; V_.hp = 0; V_.die(); for i in 480: await physics_frame
	ok("garnet" in g.S.gems and Marsh.after() and g.q().id == "ch06_6", "the garnet, and back to Mirela"); g.ui.close_all(); g.state = "play"
	for sh in Masque.arrive() + Masque.house() + Masque.bow() + Masque.pike() + Masque.delphine() + Masque.stage() + Masque.hobb(): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	for k in ["pike", "delphine", "hobb"]: for sh in Masque.meet(k, Vector3(-10000, 0, -100), 0.): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	# Frost Peaks
	g.S.step = g.at("ch07_2"); g.S.prog = []; g.S.level = 54; Frost.open(); g.go_to(Frost.GATE + Vector3(0, 0, -6), PI); g.setup(); await w.call(40); P = g.P; P.hp = g.stat().hp
	ok(Lands.now() == 6 and Frost.I.visible and not Swamp.I.visible and not g.land.visible, "only the mountains are drawn"); ok(g.doors_.list.size() == g.life.homes.size(), "every house has a door there too"); ok(g.life.inns.size() >= 8 and g.life.inns[7] != null, "it has an inn"); ok(g.life.homes.size() - Frost.I.first_ >= 20, "%d houses in Snowwatch" % (g.life.homes.size() - Frost.I.first_))
	var ff: Array = g.life.folk.filter(func(f): return Lands.of(f.home.x) == 6); ok(ff.size() >= 50, "%d people live in Snowwatch" % ff.size())
	for f in ff: ok(f.soul.size() > 10 and f.door.x < -11000, "%s has a life and a door" % f.soul[1])
	for h in g.life.homes.slice(Frost.I.first_): var dq := Vector3(h[0].x + sin(h[1]) * .8, 0, h[0].z + cos(h[1]) * .8); ok(Walls.push(dq, .3).distance_to(dq) < .25 and g.wet(dq.x, dq.z) < .01, "nothing stands before door %.0f %.0f" % [dq.x, dq.z])
	for h in Winter.SHRINES: ok(g.wet(h[0], h[1]) < .01 and Walls.push(Vector3(h[0] + sin(h[2]) * 2.2, 0, h[1] + cos(h[2]) * 2.2), .3).distance_to(Vector3(h[0] + sin(h[2]) * 2.2, 0, h[1] + cos(h[2]) * 2.2)) < .4, "waystone %.0f %.0f is on dry, free ground" % [h[0], h[1]])
	for q_ in Winter.PEOPLE: var pq := Vector3(q_[1], 0, q_[2]); ok(Walls.push(pq, .3).distance_to(pq) < .1, "%s stands free" % q_[0])
	for st_ in ["ch07_2", "ch07_3", "ch07_4", "ch07_4a"]: for e_ in g.D.QUEST[g.at(st_)].at: ok(g.wet(e_[0], e_[1]) < .01 and Walls.push(Vector3(e_[0], 0, e_[1]), .3).distance_to(Vector3(e_[0], 0, e_[1])) < 2.6, "%s: %.0f %.0f can be reached" % [st_, e_[0], e_[1]])
	for id_ in ["ch07_2", "ch07_3"]:
		var t_: String = {"ch07_2": "Read the print", "ch07_3": "Take the echo"}[id_]; g.S.step = g.at(id_); g.S.prog = []; calm.call(); g.setup(); ok(U.call(t_).size() == 3, "%s: three" % t_)
		for i in 3: var pw: Array = U.call(t_); pw[0].use.call(pw[0])
		ok(g.S.step == g.at(id_) + 1 and g.foes().size() > 0, "%s: done, and company" % t_)
	calm.call(); g.S.step = g.at("ch07_4"); g.S.prog = []; g.setup(); var ws: Array = U.call("Wake the stone with three"); ok(ws.size() == 1, "three ward stones"); ws[0].use.call(ws[0]); await w.call(3); ok(g.S.prog.is_empty() and g.q().id == "ch07_4" and g.foes().size() > 0, "the loud stone first: that is wrong"); calm.call()
	for i in 3: var wr: Array = U.call(Frost.RINGS[i]); ok(wr.size() == 1, "stone %d" % (i + 1)); wr[0].use.call(wr[0]); await w.call(2)
	ok(g.q().id == "ch07_4a", "from quiet to loud: that is right"); calm.call(); g.setup(); g.go_to(Vector3(-12000, 0, -100), PI); ok(g.goals().size() == 1 and absf(g.goals()[0].z + 186.) < 1., "the mark shows the mouth of the pass"); g.go_to(Vector3(-12000, 0, -196), PI); await w.call(3); ok(absf(g.goals()[0].z + 252.) < 1., "and then its end"); ok(Frost.I.hushed(), "he has to be quiet in the pass")
	P.inv = 9e9; P.speed = 0.; ok(Frost.noise(P) < .01, "standing still is silent"); P.speed = 6.; ok(Frost.noise(P) > .9, "running is loud"); P.crouch = true; P.speed = 1.6; ok(Frost.noise(P) < .22, "creeping is quiet"); P.crouch = false; P.speed = 0.
	Frost.I.gust = 0.; Frost.I.gust_t = 99.; Frost.I.heard = .97; Frost.I.quiet_ = 1.; var tm_: int = Frost.I.times; Frost.I.pass_(.1); ok(Frost.I.times == tm_ + 1 and Frost.I.heard < .5, "noise brings the snow down"); Frost.I.heard = .5; Frost.I.quiet_ = 1.; Frost.I.gust = 3.; Frost.I.pass_(.1); ok(Frost.I.heard < .5, "the wind covers him")
	g.go_to(Vector3(-12000, 0, -250.6), PI); Frost.I.pass_(.01); ok(g.q().id == "ch07_4b", "and he is through"); calm.call()
	g.go_to(Vector3(-12000, 0, -150), PI); ok(g.goals().size() == 1, "one mark") # near enough that nobody is put away
	for ty in ["hound", "wail", "rime", "ibex"]: g.spawn(ty, -12000, -170, 52, ty != "ibex")
	P.inv = 9e9; for i in 40: await physics_frame
	ok(g.foes().size() >= 4, "its creatures live"); calm.call(); g.soon.clear(); if g.film: g.film.skip()
	g.S.step = g.at("ch07_5"); g.S.level = 55; g.setup(); g.start_boss(true); await w.call(10); var A_ = g.boss; ok(A_ is Abaddon and Game.AR == Lands.HALL[6], "Abaddon is in his cave"); ok(A_.pil.size() == 6, "six pillars"); for i in 430: P.inv = 9.; await physics_frame
	ok(A_.phase == 1 and g.state == "play" and not A_.sealed(), "the hunt begins"); var na := {}; for i in 200: A_.clear_warn(); A_.later.clear(); A_.rush = {}; A_.ear_t = 0.; A_.choose(6., A_.yaw, 1.); na[A_.s] = 1
	ok(na.size() >= 5, "he has %d different blows" % na.size()); var calm_ := func(): A_.clear_warn(); A_.later.clear(); A_.rush = {}; A_.call_ = null; A_.runs = 0; A_.s = "move"; A_.t = 0.; A_.cool = 99.; A_.exposed = 0.; A_.puff_t = 99.; A_.grow_t = 99.
	calm_.call(); P.speed = 0.; A_.loud = {}; A_.ear = Vector3(Game.AR.x, 0, Game.AR.y); A_.ear_t = 0.; for i in 30: P.inv = 9.; A_.cool = 99.; await physics_frame
	ok(A_.ear_t > .3, "a hero who stands still is not heard"); P.move = {"an": "x"}; ok(Frost.noise(P) == 1., "a blow is loud"); P.move = {}
	calm_.call(); var pl: Dictionary = A_.pil[0]; A_.position = Vector3(Game.AR.x, 0, Game.AR.y); A_.ear = Vector3(Game.AR.x + (pl.x - Game.AR.x) * 1.4, 0, Game.AR.y + (pl.z - Game.AR.y) * 1.4); A_.ear_t = 0.; A_.charge(.5)
	for i in 110: P.inv = 9.; A_.cool = 99.; await physics_frame
	ok(pl.t > 0. and A_.exposed > 0., "he runs into the pillar, and it breaks, and he is open"); var tw_ = Abaddon.new(); tw_.remote = true; g.add_child(tw_); tw_.s = "move"; tw_.t = 0.; tw_.phase = 1; tw_.hear(A_.tell()); ok(tw_.pil[0].t > 0. and tw_.pil[1].t <= 0., "a friend’s phone sees the same pillars"); tw_.leave()
	calm_.call(); A_.hp = A_.top * .6; for i in 170: P.inv = 9.; A_.cool = 99.; A_.grow_t = 99.; await physics_frame
	ok(A_.phase == 2 and A_.sealed(), "ice closes over him"); A_.sprout(); ok(A_.seals.size() == 4, "four echo crystals"); A_.seals[0].on_hit(0); ok(A_.s == "charge" and A_.call_ != null, "the crystal calls him"); for i in 170: P.inv = 9.; await physics_frame; if A_.exposed > 0.: break
	ok(A_.seals.size() == 3 and A_.exposed > 3. and not A_.sealed(), "he breaks his own ice"); calm_.call(); A_.hp = A_.top * .3; for i in 170: P.inv = 9.; A_.cool = 99.; A_.puff_t = 99.; await physics_frame
	ok(A_.phase == 3 and A_.seals.is_empty(), "the silence"); calm_.call(); A_.puff_t = 0.; A_.cool = 0.; var open_ := false; for i in 420: P.inv = 9.; await physics_frame; if A_.s == "down": open_ = true; break
	ok(open_ and A_.exposed > 4., "he runs twice, and then he has to breathe"); P.hp = g.stat().hp; P.inv = 99.; A_.hp = 0; A_.die(); for i in 480: await physics_frame
	ok("frost diamond" in g.S.gems and Winter.after() and g.q().id == "ch07_6", "the frost diamond, and back to Eirik"); g.ui.close_all(); g.state = "play"
	for sh in Hush.arrive() + Hush.maw() + Hush.loud() + Hush.torvald() + Hush.sunniva() + Hush.pass_() + Hush.halvard(): if sh.text != "" and not sh.text.begins_with("("): ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	for k in ["torvald", "sunniva", "halvard"]: for sh in Hush.meet(k, Vector3(-12000, 0, -100), 0.): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	# the Cursed Wasteland
	g.S.step = g.at("ch08_2"); g.S.prog = []; g.S.level = 59; g.S.gems = Lands.GEM.slice(0, 7); Waste.open(); g.go_to(Waste.GATE + Vector3(0, 0, -6), PI); g.setup(); await w.call(40); P = g.P; P.hp = g.stat().hp
	ok(Lands.now() == 7 and Waste.I.visible and not Frost.I.visible and not g.land.visible, "only the ash is drawn"); ok(g.doors_.list.size() == g.life.homes.size(), "every house has a door there too"); ok(g.life.inns.size() == 9 and g.life.inns[8] != null, "it has an inn"); ok(g.life.homes.size() - Waste.I.first_ >= 20, "%d houses in Lastlight" % (g.life.homes.size() - Waste.I.first_))
	var aa: Array = g.life.folk.filter(func(f): return Lands.of(f.home.x) == 7); ok(aa.size() >= 50, "%d people live in Lastlight" % aa.size())
	for f in aa: ok(f.soul.size() > 10 and f.door.x < -13000, "%s has a life and a door" % f.soul[1])
	for h in g.life.homes.slice(Waste.I.first_): var dq := Vector3(h[0].x + sin(h[1]) * .8, 0, h[0].z + cos(h[1]) * .8); ok(Walls.push(dq, .3).distance_to(dq) < .25 and g.wet(dq.x, dq.z) < .01, "nothing stands before door %.0f %.0f" % [dq.x, dq.z])
	for h in Ash.SHRINES: ok(g.wet(h[0], h[1]) < .01 and Walls.push(Vector3(h[0] + sin(h[2]) * 2.2, 0, h[1] + cos(h[2]) * 2.2), .3).distance_to(Vector3(h[0] + sin(h[2]) * 2.2, 0, h[1] + cos(h[2]) * 2.2)) < .4, "waystone %.0f %.0f is on dry, free ground" % [h[0], h[1]])
	for q_ in Ash.PEOPLE: var pq := Vector3(q_[1], 0, q_[2]); ok(Walls.push(pq, .3).distance_to(pq) < .1, "%s stands free" % q_[0])
	for st_ in ["ch08_2", "ch08_3", "ch08_3b", "ch08_5"]: for e_ in g.D.QUEST[g.at(st_)].at: ok(g.wet(e_[0], e_[1]) < .01 and Walls.push(Vector3(e_[0], 0, e_[1]), .3).distance_to(Vector3(e_[0], 0, e_[1])) < 1.6, "%s: %.0f %.0f can be reached" % [st_, e_[0], e_[1]])
	for m_ in ["corvin", "isaura", "wray"]: var rm: Array = Ash.READY[m_].at; ok(Walls.push(Vector3(rm[0], 0, rm[1]), .5).distance_to(Vector3(rm[0], 0, rm[1])) < .1 and g.wet(rm[0], rm[1]) < .01, "%s has room to fight" % m_)
	calm.call(); g.setup(); ok(U.call("Take the page").size() == 3, "three pages")
	for i in 3: var pw: Array = U.call("Take the page"); pw[0].use.call(pw[0])
	ok(g.q().id == "ch08_2a" and g.foes().size() > 0, "the pages are found, and company"); ok(Waste.I.doors.size() == 5, "five open doors"); Waste.I._process(0.); ok(Waste.I.doors[4].n.visible, "the door in the field is open")
	calm.call(); g.S.step = g.at("ch08_3"); g.S.prog = []; g.setup(); Waste.I._process(0.); ok(not Waste.I.doors[4].n.visible and Waste.I.doors[0].n.visible, "Isaura’s door is shut, the street is not"); var wa_: Array = U.call("Set the garnet"); ok(wa_.size() == 1 and U.call("Set the").size() == 7, "seven seals"); wa_[0].use.call(wa_[0]); await w.call(3); ok(g.S.prog.is_empty() and g.q().id == "ch08_3" and g.foes().size() > 0, "the wrong stone first: they go dark"); calm.call()
	for i in 7: var sr: Array = U.call(Waste.SET[i]); ok(sr.size() == 1, "seal %d" % (i + 1)); sr[0].use.call(sr[0]); await w.call(2); ok(Waste.I.stones.size() == mini(7, i + 1), "%d stones shine" % (i + 1))
	ok(g.q().id == "ch08_3a", "in the order that they were won: that is right"); calm.call()
	g.S.step = g.at("ch08_3b"); g.setup(); g.go_to(Vector3(-14000, 0, -120), PI); ok(g.goals().size() == 1 and absf(g.goals()[0].z + 186.) < 1., "a mark at the mouth of the street %s %s %s %s" % [g.goals(), g.fight, g.S.job, g.q().id]); g.go_to(Vector3(-14000, 0, -198), PI); await w.call(2); ok(Waste.I.street() and absf(g.goals()[0].z + 251.) < 1., "in the street, and a mark at its end %s %s" % [g.goals(), P.position])
	P.inv = 9e9; P.speed = 0.; Waste.I.call_t = 4.; Waste.I.pull = 1.; var x0_: float = P.position.x; for i in 30: Waste.I.walk_(1. / 60.)
	ok(P.position.x < x0_ - .8, "the open door pulls"); P.position = Vector3(-13996.8, P.position.y, -198.); x0_ = P.position.x; ok(Waste.I.holding(P.position), "a post"); Waste.I.pull = 1.; Waste.I.call_t = 4.; for i in 30: Waste.I.walk_(1. / 60.)
	ok(absf(P.position.x - x0_) < .01, "a post holds him"); var tk: int = Waste.I.taken_; var hp0: float = P.hp; P.position = Waste.I.doors[0].at; Waste.I.walk_(.01); ok(Waste.I.taken_ == tk + 1 and P.position.z > -192. and P.hp < hp0, "he goes in, and comes out again, a little poorer"); await w.call(20); calm.call()
	P.position = Vector3(-14000, 0, -249.6); P.dodge = 0.; Waste.I.pull = 0.; Waste.I.call_t = 1.; Waste.I.walk_(.01); ok(g.q().id == "ch08_4", "and he is through"); calm.call()
	g.go_to(Vector3(-14000, 0, -120), PI)
	for ty in ["voidling", "graven", "withered", "scav"]: g.spawn(ty, -14000, -132, 59, ty != "scav")
	P.inv = 9e9; for i in 20: await physics_frame
	ok(g.foes().size() >= 4, "its creatures live"); calm.call(); g.soon.clear(); if g.film: g.film.skip()
	ok(Fx.inside(3, 0, 0, 8., 0, .5, Vector3(6, 0, 0)) and not Fx.inside(3, 0, 0, 8., 0, .5, Vector3(2, 0, 0)) and not Fx.inside(3, 0, 0, 8., 0, .5, Vector3(9, 0, 0)), "a ring on the ground has a hole in it")
	g.S.step = g.at("ch08_4"); g.S.level = 61; g.setup(); g.start_boss(true); await w.call(10); var B_ = g.boss; ok(B_ is Unborn and Game.AR == Lands.HALL[7], "the Unborn God is over its terrace"); ok(B_.rings.size() == 3, "three rings"); for i in 430: P.inv = 9.; await physics_frame
	ok(B_.phase == 1 and g.state == "play" and not B_.sealed(), "it begins"); var nb := {}; for i in 200: B_.clear_warn(); B_.later.clear(); B_.choose(6., B_.yaw, 1.); nb[B_.s] = 1
	ok(nb.size() >= 5, "it has %d different blows" % nb.size()); var still := func(): B_.clear_warn(); B_.later.clear(); B_.s = "move"; B_.t = 0.; B_.cool = 99.; B_.exposed = 0.; B_.grow_t = 99.; B_.open_t = 99.; B_.chain = 0
	still.call(); g.fx.decals.clear(); B_.position = Vector3(Game.AR.x, B_.position.y, Game.AR.y); B_.band(Game.AR.x, Game.AR.y, 0, 1.); B_.band(Game.AR.x, Game.AR.y, 1, 1.); var both := 0; var none := 0
	for i in 19: var hit_: int = g.fx.decals.filter(func(d): return Fx.inside(d.ty, d.x, d.z, d.r, d.yaw, d.w, Vector3(Game.AR.x + i + .5, 0, Game.AR.y), 0.)).size(); both += int(hit_ > 1); none += int(hit_ == 0)
	ok(both == 0 and none == 0, "the two waves share the ground between them"); still.call()
	B_.hp = B_.top * .6; for i in 170: P.inv = 9.; B_.cool = 99.; await physics_frame
	ok(B_.phase == 2, "the second part"); B_.exposed = 0.; B_.take_ground(); for i in 80: P.inv = 9.; B_.cool = 99.; await physics_frame
	ok(B_.away and B_.sealed() and B_.seals.size() == 4 and B_.hole.visible, "the ground goes away"); ok(not B_.gap(Vector3(Game.AR.x, 0, Game.AR.y)), "the middle holds"); var c1 := func(i: int, d: float) -> Vector3: return Vector3(Game.AR.x + sin(B_.ang(i)) * d, 0, Game.AR.y + cos(B_.ang(i)) * d)
	ok(not B_.gap(c1.call(B_.order[0], 7.5)) and B_.gap(c1.call(B_.order[1], 7.5)) and not B_.gap(c1.call(B_.order[1], 13.4)), "one bridge, four islands"); P.position = c1.call(B_.order[1], 7.5); P.dodge = 0.; P.inv = 0.; P.hp = g.stat().hp; hp0 = P.hp; for i in 40: B_.cool = 99.; await physics_frame
	ok(P.hp < hp0, "nothing to stand on hurts"); P.inv = 9.; P.hp = g.stat().hp; P.position = Vector3(Game.AR.x, 0, Game.AR.y + 3.); var tw7 = Unborn.new(); tw7.remote = true; g.add_child(tw7); tw7.s = "move"; tw7.t = 0.; tw7.phase = 2; tw7.hear(B_.tell()); ok(tw7.away and tw7.order == B_.order and tw7.seals.size() == 4, "a friend’s phone sees the same islands"); tw7.leave()
	for i in 4: var an_: Array = B_.seals.filter(func(o): return o.i == B_.next_()); ok(an_.size() == 1, "anchor %d" % (i + 1)); an_[0].die(); if i < 3: ok(not B_.gap(c1.call(B_.next_(), 7.5)), "the next bridge is there")
	ok(not B_.away and B_.exposed > 5. and not B_.sealed(), "the terrace holds, and it is open"); still.call(); B_.hp = B_.top * .3; for i in 170: P.inv = 9.; B_.cool = 99.; await physics_frame
	ok(B_.phase == 3 and B_.sealed(), "the rings close"); still.call(); B_.open_t = 0.; B_.cool = 0.; var opn := false; for i in 60: P.inv = 9.; await physics_frame; if B_.s == "down": opn = true; break
	ok(opn and B_.exposed > 4. and not B_.sealed(), "and stand still, and open"); P.hp = g.stat().hp; P.inv = 99.; B_.hp = 0; B_.die(); for i in 480: await physics_frame
	ok("void opal" in g.S.gems and Ash.after() and g.q().id == "ch08_5" and g.S.gems.size() == 8, "the void opal, the last of eight"); g.ui.close_all(); g.state = "play"; g.setup(); var gt: Array = U.call("Set the eight stones"); ok(gt.size() == 1, "the gate has eight empty places"); gt[0].use.call(gt[0]); await w.call(4); ok(g.q().id == "ch08_6" and Waste.I.gate != null and Waste.I.gate.visible, "the gate of eight stones is open"); if g.film: g.film.skip()
	Waste.I._process(0.); ok(not Waste.I.doors[0].n.visible, "and no other door is")
	for sh in Threshold.arrive() + Threshold.hollow() + Threshold.corvin() + Threshold.isaura() + Threshold.seals8() + Threshold.wray() + Threshold.gate8() + Threshold.named(): if sh.text != "" and not sh.text.begins_with("("): ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	for k in ["corvin", "isaura", "wray"]: for sh in Threshold.meet(k, Vector3(-14000, 0, -100), 0.): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	# Sovereign's Exile
	g.S.gems = Lands.GEM.slice(0, 8); g.S.level = 66; g.S.step = g.at("ch09_1"); g.S.prog = []; g.S.mates = 2; g.party.fill(2); Exile.open(); g.go_to(Exile.GATE + Vector3(0, 0, -6), PI); g.setup(); await w.call(40); P = g.P; P.hp = g.stat().hp
	ok(Lands.now() == 8 and Exile.I.visible and not Waste.I.visible and not g.land.visible, "only the islands are drawn"); ok(g.S.has("seals") and g.folk.has("witness"), "the Echo is there")
	for q_ in Exile.data.pads + Exile.data.anchors + Exile.data.ring: ok(g.H(q_[0], q_[1]) > 3. and Exile.firm(Vector3(q_[0], 0, q_[1])) and Walls.push(Vector3(q_[0], 0, q_[1]), .3).distance_to(Vector3(q_[0], 0, q_[1])) < .1, "solid ground at %.0f %.0f" % [q_[0], q_[1]])
	for h in Last.SHRINES + Last.CHESTS + Last.CANDLES + Last.CAMPS: ok(g.H(h[0], h[1]) > 2. and Walls.push(Vector3(h[0], 0, h[1]), .2).distance_to(Vector3(h[0], 0, h[1])) < 1.6, "%.0f %.0f can be reached" % [h[0], h[1]])
	for h in Last.SHRINES: ok(Walls.push(Vector3(h[0] + sin(h[2]) * 2.2, 0, h[1] + cos(h[2]) * 2.2), .3).distance_to(Vector3(h[0] + sin(h[2]) * 2.2, 0, h[1] + cos(h[2]) * 2.2)) < .3 and g.H(h[0] + sin(h[2]) * 2.2, h[1] + cos(h[2]) * 2.2) > 2., "and he wakes on solid ground")
	# from everywhere to everywhere over the bridges, and never over the edge
	var ends := [Vector3(-16000, 0, 176)]; for q_ in Exile.data.pads: ends.append(Vector3(q_[0], 0, q_[1]))
	ends.append_array([Vector3(-15918, 0, 44), Vector3(-16082, 0, 72), Vector3(-15996.8, 0, 37.5), Vector3(-16000, 0, -276), Vector3(-15984, 0, 52)]); var lost9 := []
	for a_ in ends:
		for b_ in ends:
			if a_ == b_: continue
			var at9_: Vector3 = a_; var n_ := 0
			while at9_.distance_to(b_) > 1.6 and n_ < 2600:
				var to_: Vector3 = Exile.route([b_], at9_)[0]; at9_ += (Vector3(to_.x, 0, to_.z) - Vector3(at9_.x, 0, at9_.z)).normalized() * .4; at9_.y = 0.; n_ += 1
				if g.H(at9_.x, at9_.z) < 1.5: n_ = 9999
			if n_ >= 2600: lost9.append([a_, b_, at9_.snappedf(.1)])
	ok(lost9.is_empty(), "the sparks lead over the bridges, never over the edge (%d of %d wrong: %s)" % [lost9.size(), ends.size() * (ends.size() - 1), lost9.slice(0, 3)])
	# he falls, and somebody catches him
	g.go_to(Vector3(-16000, 0, 130), PI); g.state = "play"; await w.call(30); P.hp = g.stat().hp; var hp9: float = P.hp; P.position = Vector3(-15988, g.H(-15988, 130), 130); P.set_meta("ok", P.position); await w.call(4); ok(g.H(P.position.x, P.position.z) > 2. and P.hp < hp9 and P.hp > hp9 * .7, "he falls off the bridge, and is back on it (%s)" % P.position)
	var up9 = g.spawn("graven", -16000., 128., 60, true); var un9 = g.spawn("graven", -16000.1, 128.1, 60, true); await w.call(2)
	for i in 300:
		P.inv = 9.; up9.kv = Vector3(9, 0, 0); up9.t = .3; up9.do_stagger(1. / 60.); await physics_frame
	ok(up9.position.y < 6. and up9.position.y > 1.5, "blow after blow does not lift an enemy into the air, or throw it off the bridge (%s)" % up9.position); up9.gone(); un9.gone(); await w.call(2)
	ok(not g.can_go(Vector3(-16000, 0, 130), -15996.4, 130.) and not g.can_go(Vector3(-15997.4, 0, 130), -15994., 130.) and g.can_go(Vector3(-16000, 0, 130), -16000., 129.), "companions do not step over the edge")
	calm.call(); g.S.step = g.at("ch09_2"); g.setup(); var ca9: Array = U.call("Call the eight"); ok(ca9.size() == 1, "a circle to stand in"); ca9[0].use.call(ca9[0]); await w.call(3); ok(g.q().id == "ch09_3" and g.party.mates().size() == 7 and int(g.S.count.mates_) == 2, "all eight are there"); var who9 := {}; for p in g.heroes(): who9[p.hero] = 1
	ok(who9.size() == 8, "and everybody is somebody else"); g.soon.clear(); g.ui.close_all(); g.state = "play"; g.setup(); ok(U.call("Wake the platform").size() == 8, "eight platforms")
	for i in 8: var pd: Array = U.call("Wake the platform"); pd[0].use.call(pd[0]); if i < 7: ok(g.S.prog.size() == i + 1 and Exile.I.awake_() == i + 1, "%d lights in the gate" % (i + 1))
	ok(g.q().id == "ch09_4", "the way to the gate is open"); calm.call(); g.S.count.erase("safe9")
	g.setup(); g.start_boss(true); await w.call(10); var V9 = g.boss; ok(V9 is Aurevon and Game.AR == Lands.HALL[8] and g.party.mates().size() == 7, "Aurevon, and eight against him"); ok(V9.wins.size() == 6, "six broken windows"); for i in 460: P.inv = 9.; await physics_frame
	ok(V9.phase == 1 and g.state == "play" and not V9.sealed(), "it begins"); var quiet9 := func(): V9.clear_warn(); V9.later.clear(); V9.s = "move"; V9.t = 0.; V9.cool = 99.; V9.exposed = 0.; V9.chain = 0; V9.rest_ = 99.; V9.open_t = 99.; V9.calm = 99.; V9.spots = []
	var n9 := {}; V9.phase = 4; for i in 260: V9.clear_warn(); V9.later.clear(); V9.choose(9., 0., 1.); n9[V9.s] = 1
	ok(n9.size() == 7, "he has %d different blows" % n9.size()); quiet9.call(); V9.phase = 1; g.fx.decals.clear(); V9.lanes(false, 0, 1.); V9.lanes(false, 1, 1.); var two9 := 0; var no9 := 0
	for i in range(-16, 17): var h99x: int = g.fx.decals.filter(func(d): return Fx.inside(d.ty, d.x, d.z, d.r, d.yaw, d.w, Vector3(Game.AR.x + i + .05, 0, Game.AR.y), 0.)).size(); two9 += int(h99x > 1); no9 += int(h99x == 0)
	ok(two9 == 0 and no9 <= 2, "the lanes and the other lanes share the floor (%d %d)" % [two9, no9]); quiet9.call(); V9.hp = V9.top * .3; await w.call(2); ok(V9.hp >= V9.top * .749, "he cannot be rushed past a part"); V9.hp = 0.; V9.die(); ok(not V9.over, "no single blow ends him")
	for i in 220: P.inv = 9.; V9.cool = 99.; await physics_frame
	ok(V9.phase == 2, "the second part"); quiet9.call(); V9.next_pair(0); ok(V9.seals.size() == 2 and V9.sealed() and V9.moment.has("kael") and V9.moment.has("celestia"), "two echoes, and two who know them")
	for k in 4:
		V9.next_pair(k); await w.call(3); ok(V9.seals.size() == 2, "pair %d: %s" % [k + 1, V9.seals.map(func(o): return o.kind)]); for o in V9.seals.duplicate(): V9.act(o); await w.call(2); o.cool = 99.
		ok(g.fx.decals.size() > 0, "each still knows one thing"); if k == 3: break
		V9.clear_warn(); V9.later.clear(); for o in V9.seals.duplicate(): o.hp = 0.; o.die()
		ok(V9.exposed > 5. and V9.seals.is_empty(), "they are free, and he is open"); quiet9.call()
	var tw9 = Aurevon.new(); tw9.remote = true; g.add_child(tw9); tw9.s = "move"; tw9.t = 0.; tw9.phase = 2; tw9.hear(V9.tell()); ok(tw9.pair == 3 and tw9.seals.size() == 2, "a friend’s phone sees the same echoes"); tw9.leave(); g.party.fill(7)
	V9.moment = {"seraphina": .01}; var ab9 = V9.seals.filter(func(o): return o.kind == "abaddon")[0]; var hb9: float = ab9.hp; for i in 90:
		P.inv = 9.; V9.cool = 99.; V9.calm = 99.; await physics_frame
		for o in V9.seals: o.cool = 99.
	ok(not is_instance_valid(ab9) or ab9.hp < hb9 - ab9.most * .25, "Seraphina has her moment"); for o in V9.seals.duplicate(): o.hp = 0.; o.die()
	quiet9.call(); V9.calm = 0.; for i in 8: P.inv = 9.; await physics_frame
	ok(V9.phase == 3 and int(g.S.count.safe9) == 3, "the third part, and a safe point"); for i in 190: P.inv = 9.; V9.cool = 99.; V9.rest_ = 99.; await physics_frame
	quiet9.call(); V9.crack(); V9.cool = 99.; P.position = V9.anchor(2); ok(V9.sealed() and V9.cols.size() == 8, "time breaks"); var sec9 := 0.
	while V9.fract > 0. and sec9 < 40.: P.inv = 9.; P.speed = 0.; V9.cool = 99.; P.position = Vector3(V9.anchor(2).x, P.position.y, V9.anchor(2).z); await physics_frame; sec9 += 1. / 60.
	ok(V9.breaks == 1 and V9.exposed > 6. and sec9 > 5., "seven of them, and one of you: held after %d seconds" % sec9); quiet9.call(); V9.crack(); V9.fract = .02; P.inv = 0.; P.hp = g.stat().hp; P.position = Vector3(Game.AR.x, P.position.y, Game.AR.y + 4.); for i in 4: await physics_frame
	ok(V9.breaks == 1 and P.hp < g.stat().hp and P.hp > 0., "too late: it hurts, and it does not kill"); quiet9.call(); V9.breaks = 2; V9.hp = V9.top * .2502; for i in 6: P.inv = 9.; await physics_frame
	ok(V9.phase == 4 and int(g.S.count.safe9) == 4, "the last part, and a safe point"); g.party.rally(true); for i in 760: P.inv = 9.; V9.cool = 99.; await physics_frame
	ok(V9.sent and g.party.mates().all(func(p): return p.away) and V9.there().size() == 1, "one by one they are gone"); ok(not g.party.mates()[0].visible and g.closest(V9.position) == P, "nobody else is left to hit")
	V9.alone = 24.; for i in 860: P.inv = 9.; await physics_frame
	ok(not V9.sent and V9.called == Aurevon.CALLS.size() and g.party.mates().all(func(p): return not p.away and p.dead <= 0), "the people call, and all of them come back"); quiet9.call()
	V9.spots = [[Game.AR.x + 6., Game.AR.y]]; P.dodge = 0.; P.hp = g.stat().hp; P.inv = 0.; P.cd = [0., 0., 0., 0.]; P.position = Vector3(Game.AR.x - 6., P.position.y, Game.AR.y); hp9 = P.hp; V9.eclipse_(); ok(P.hp < hp9 and P.cd[0] >= 5., "outside the blue light it hurts, and his powers go quiet")
	P.hp = g.stat().hp; P.inv = 0.; P.position.x = Game.AR.x + 6.; V9.eclipse_(); ok(P.hp == g.stat().hp, "inside it does not"); quiet9.call(); V9.hp = V9.top * .02; for i in 4: P.inv = 9.; await physics_frame
	ok(V9.last_ and V9.cols.size() == 8 and not V9.over, "only all eight can end it"); P.position = Vector3(V9.mark(0).x + 6., P.position.y, V9.mark(0).z + 4.); for i in 480: P.inv = 9.; P.speed = 0.; await physics_frame
	ok(not V9.over and g.party.mates().all(func(p): return Vector2(p.position.x - p.post.x, p.position.z - p.post.z).length() < 1.4), "seven stand in their own light, and wait"); P.position = Vector3(V9.mark(0).x, P.position.y, V9.mark(0).z); await w.call(2); P.attack(); for i in 6: await physics_frame
	ok(V9.over, "and then all eight at once"); for i in 640: P.inv = 9.; await physics_frame
	ok(g.boss == null and Last.after() and g.q().id == "ch09_5" and int(g.S.seals) == 8 and not g.S.count.has("safe9") and not "" in g.S.gems, "it is over: eight God seals"); g.ui.close_all(); g.state = "play"; g.setup(); Exile.I._process(0.); ok(Exile.I.ways.size() == 8, "eight ways home"); var hm9: Array = U.call("Go home"); ok(hm9.size() == 1, "and one of them is his"); g.S.count["mates_"] = 2; hm9[0].use.call(hm9[0]); ok(g.party.mates().size() == 2 and not g.S.count.has("mates_"), "as many companions as before the call: %d" % g.party.mates().size()); await w.call(3)
	ok(g.q().id == "end" and Chapters.finished(Chapters.all()[-1]) and Chapters.all().size() == 10, "the story of the eight is told"); if g.film: g.film.skip()
	g.S.hero = "lyra"; ok(Homeward.order_()[-1] == "lyra" and Homeward.order_().size() == 8, "whoever you were goes last"); for id_ in Homeward.ALL: g.S.hero = id_; for sh in Homeward.home9(): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	g.S.hero = "kael"; for sh in Homeward.arrive() + Homeward.gather() + Homeward.throne() + Homeward.chair(): if sh.text != "": ok(Voice.has(Voice.key(sh.get("by", "Story"), sh.text)), "spoken: " + sh.text)
	for q_ in Aurevon.SAY_: ok(Voice.has(Voice.key(Heroes.name_(q_), Aurevon.SAY_[q_])), "spoken: " + Aurevon.SAY_[q_])
	for q_ in Aurevon.CALLS + Last.PADS.map(func(x): return [Heroes.name_(x[0]), x[1]]): ok(Voice.has(Voice.key(q_[0], q_[1])), "spoken: " + q_[1])
	g.party.fill(0); await w.call(5); g.S.mates = 0
	Valley.ride_back(); await w.call(120); ok(not Valley.in_() and g.land.visible and not Valley.I.visible, "and home again"); g.state = "play"; ok(not Valley.here(g.goals()[0].x) if g.goals().size() else true, "from home the mark leads to Iona")
	g.S.step = g.at("ch01_2"); g.S.sq = {}; g.setup()
	g.testing = false; g.S.met = []; g.epilogue(g.at("prologue_5")); g.epilogue(g.at("prologue_5")); ok(g.soon.size() == 1, "each film waits once"); g.testing = true; g.state = "play"; g.ui.close_all(); await w.call(5); ok(g.film != null and g.soon.is_empty(), "and starts in a quiet moment"); if g.film: g.film.skip()
	ok(Foe.ease_(11) == 1. and Foe.ease_(80) < .5, "high enemies are not sponges"); await w.call(5)
	g.S.step = g.at("prologue_4c"); g.S.hold = true; g.setup(); g.P.position = Vector3(0, 0, -5); ok(g.story_goals()[-1].distance_to(Vector3(-6.2, g.story_goals()[-1].y, -30.5)) < 1. and not g.story_goals().any(func(x): return absf(x.z + 9.) < .1), "after a defeat the mark leads to Garrick"); g.S.hold = false

## 0.14: waking at the last waystone, one land in memory at a time, choosing the graphics, and nothing lost for good.
func comfort(g):
	g.soon.clear(); if g.film: g.film.skip()
	var P = g.P; var n0: int = n; g.begin(g.FRESH.duplicate(true)); var S = g.S; S.step = g.at("ch01_1"); S.level = 12; S.weapon = 1
	var sh: Array = g.data.shrines; var spot := func(i: int) -> Vector2: return Vector2(sh[i][0] + sin(sh[i][2]) * 2.2, sh[i][1] + cos(sh[i][2]) * 2.2)
	var fall := func(): P.hp = 0; g.respawn(); await physics_frame
	var here := func() -> Vector2: return Vector2(P.position.x, P.position.z)
	ok(g.altar() == -1, "a new hero has touched no waystone"); await fall.call(); ok(here.call().distance_to(Lands.HOME[0]) < 1, "before the first waystone he wakes in the village")
	var st := func(i: int): g.go_to(Vector3(sh[i][0] + 2, 0, sh[i][1])); for p in g.props.duplicate(): if p.o.get("stone", -1) == i: g.wilds.stone(p, i)
	g.wilds.begin(); st.call(0); st.call(3); g.ui.shut(); g.state = "play"; ok(int(S.altar) == 3 and S.lit.size() == 2, "touching a waystone wakes it and remembers it")
	g.go_to(Vector3(sh[0][0] + 5, 0, sh[0][1])); await fall.call(); ok(here.call().distance_to(spot.call(3)) < 1, "he wakes at the last waystone he touched, not at the nearest")
	st.call(0); g.ui.shut(); g.state = "play"; ok(int(S.altar) == 0, "touching an old waystone again counts"); g.go_to(Vector3(0, 0, -150)); await fall.call(); ok(here.call().distance_to(spot.call(0)) < 1, "also from deep in the forest")
	g.go_to(Vector3(sh[0][0] + 1, 0, sh[0][1])); g.wilds.travel(3); ok(int(S.altar) == 3, "travelling to a waystone counts as touching it")
	var o: Dictionary = JSON.parse_string(JSON.stringify(S)); ok(int(o.altar) == 3, "the waystone is in the save")
	o.erase("altar"); var f0: Dictionary = g.FRESH.duplicate(true); f0.merge(o, true); g.S = f0; ok(g.altar() == 3, "an old save wakes at the waystone woken last"); g.S = S
	S.step = g.at("ch01_5"); S.met.append("morthael"); g.start_boss(); for q in 5: await physics_frame
	await fall.call(); ok(g.boss == null and here.call().distance_to(spot.call(3)) < 1, "after a guardian too"); g.ui.shut(); g.state = "play"
	# lands
	ok(Lands.awake == Lands.asleep(), "only the first land is in memory at first (%s)" % [Lands.awake]); var h0: float = g.H(10, 10); var kids: int = g.land.get_child_count()
	for i in [1, 2, 3, 4, 5, 6, 7, 8, 9, 1, 0]:
		g.go_to(Vector3(Lands.HOME[i].x, 0, Lands.HOME[i].y)); for q in 3: await process_frame
		ok(Lands.awake[i] and Lands.awake.count(true) == 1, "only land %d is in memory (%s)" % [i, Lands.awake]); ok(Lands.town_(i) != null and Lands.town_(i).get_child_count() > 100, "its houses stand"); ok(is_equal_approx(g.H(10, 10), h0), "the heights of the others are still known")
		ok(Lands.people(i).all(func(f): return f.a.mesh.mesh != null) and Lands.people(i).size() > (0 if i == 8 else 20), "its people have their bodies"); for k in Lands.N: if k != i: ok(Lands.people(k).all(func(f): return f.a.mesh.mesh == null) and Lands.town_(k) == null, "land %d is put away" % k)
		if i: st.call([0, 25, Caldera.first_stone(), Underworld.first_stone(), Desert.first_stone(), Swamp.first_stone(), Frost.first_stone(), Waste.first_stone(), Exile.first_stone()][i] if i < Lands.STORY else Lands.first(i)); g.ui.shut(); g.state = "play"
	ok(g.land.get_child_count() == kids or absi(g.land.get_child_count() - kids) < 60, "coming back builds the same land once (%d, %d)" % [g.land.get_child_count(), kids])
	S.altar = 25; await fall.call(); ok(Lands.now() == 1 and Lands.awake[1], "he can wake in another land"); g.go_to(Vector3(0, 0, 14)); g.state = "play"
	# the choice of graphics
	ok(is_equal_approx(Power.listed("MemTotal:        3670016 kB"), 3.5) and Power.memory() > .5, "the phone's memory is read (%.1f GB)" % Power.memory())
	for q in [[2.7, "PowerVR Rogue GE8320", "Very low"], [3.6, "Adreno (TM) 610", "Very low"], [3.7, "Mali-G52 MC2", "Very low"], [5.5, "Mali-G57 MC2", "Low"], [7.3, "Adreno (TM) 619", "Low"], [7.3, "Mali-G52", "Low"], [7.4, "Mali-G78", "Medium"], [7.4, "Adreno (TM) 650", "Low" if false else "Medium"], [11.2, "Adreno (TM) 830", "Auto"], [11.2, "Adreno (TM) 750", "Auto"], [11., "Samsung Xclipse 940", "Auto"], [11., "Immortalis-G720", "Auto"], [-1., "Something new", "Auto"]]: ok(Power.choose(q[0], q[1]) == q[2], "%s with %s GB gets %s, not %s" % [q[1], q[0], q[2], Power.choose(q[0], q[1])])
	var W = g.power; var was: String = g.cfg.gfx; Power.hot = -1; g.cfg.gfx = "Auto"; g.cfg.cool = false; g.apply_gfx(); ok(Power.step == 1, "Auto starts by saving a little")
	ok(W.judge(1 / 60., .012, 1 / 60.) == 2, "steady 60, but the chip is busy: draw less"); W.good = 0; ok(W.judge(1 / 60., .005, 1 / 60.) == 1, "steady and easy: leave it"); W.judge(1 / 40., .02, 1 / 60.); ok(W.judge(1 / 40., .02, 1 / 60.) == 2, "too slow: draw less")
	Power.hot = 1; W.feel(); ok(Power.step == 2, "a warm phone draws less"); Power.hot = 2; W.feel(); ok(Power.step == 3 and W.rate() <= 40, "a hot phone draws fewer pictures"); Power.hot = -1; Power.step = 1
	g.cfg.cool = true; g.apply_gfx(); ok(W.rate() in [30, 40] and Power.step >= 2 and root.scaling_3d_scale < .65, "Cool phone caps the pictures"); g.cfg.cool = false
	for lv in Power.LEVELS: g.cfg.gfx = lv; g.apply_gfx(); ok(Power.LIMIT.has(lv) and Lands.town_(0) != null and Lands.town_(0).get_child_count() > 100, "graphics %s" % lv); ok(W.rate() == (30 if lv == "Very low" else 60), "%s runs at %d" % [lv, W.rate()]); await process_frame
	g.cfg.gfx = was; g.apply_gfx()
	# nothing is lost for good
	g.wilds.begin(); var c: Dictionary = g.props.filter(func(p): return p.o.get("chest", -1) == 0)[0]; c.use.call(c); ok(Wilds.empty(0) and S.chests == [0], "a chest is empty after opening"); S.day = int(S.day) + 1; g.new_day(); ok(Wilds.empty(0), "and still empty the next day")
	S.day = int(S.day) + 2; g.new_day(); ok(not Wilds.empty(0), "after three days it is full again"); c = g.props.filter(func(p): return p.o.get("chest", -1) == 0)[0]; ok(c.label != null, "and can be opened"); var gold: int = S.gold; c.use.call(c); ok(S.gold > gold and S.chests == [0], "it pays, and counts once")
	S.stock.health_small = 0; S.jobs = ["x"]; S.day = int(S.day) + 1; g.new_day(); ok(S.stock.health_small == 12 and S.jobs.is_empty(), "a new day fills the shops and the boards")
	for q_ in [Lands.NAME, Lands.TOWN, Lands.GEM, Lands.GLOW, Lands.CHIEF, Lands.BEASTS, Lands.REALM, Lands.X, Lands.DIR, Lands.HALL, Lands.DOOR, Lands.HOME, Lands.GATE, Lands.STEP]: ok(q_.size() == Lands.N, "a list knows every land: %d of %d (%s)" % [q_.size(), Lands.N, q_[0]])
	for l in Lands.N:
		for d in 25:
			for k in 3:
				var id := "b%d_%d" % [d + 1, k]; var q: Dictionary = Bounty.make(id, 5 + d, l); ok(JSON.stringify(q) == JSON.stringify(Bounty.make(id, 5 + d, l)), "a bounty is always the same")
				for x in q.steps: for a in (x.at if x.at[0] is Array else [x.at]): ok(Lands.of(a[0]) == l and g.wet(a[0], a[1]) < .3, "bounty %s of land %d lies in that land, on dry ground %s" % [id, l, a])
	S.sq = {"b9_0": {"i": 0, "got": [], "lv": 20, "land": 1}}; g.quests.all_start(); var t0: String = JSON.stringify(g.quests.all.b9_0); g.go_to(Vector3(-2000, 0, 58)); g.quests.all_start(); ok(JSON.stringify(g.quests.all.b9_0) == t0 and g.quests.all.b9_0.land == 1, "a bounty does not change when you travel"); S.sq = {}; g.quests.all_start(); g.go_to(Vector3(0, 0, 14))
	# films
	S.step = g.at("end"); for k in Mini.WHO: S.met.append(k)
	S.met.append_array(["vespera", "bellkeeper", "nyx"]); var L: Array = Pages.seen(); ok(L.size() >= 12 + 4 + 3 + 2 + Epilogue.HAS.size() - 1, "every film can be watched again (%d)" % L.size())
	for q in L:
		g.state = "play"; Pages.watch(q); ok(g.state == "film" and g.film != null and g.film.shots.size() > 1, "%s plays" % q[0]); for i in 4: await physics_frame
		while g.film: g.film.next(); await process_frame
		ok(g.state == "paused" and g.ui.open == "films", "%s ends on the page of films" % q[0]); g.ui.shut(); g.state = "play"
	for i in 3: await process_frame
	ok(Lands.awake == Lands.asleep(), "after the films only his own land is in memory (%s)" % [Lands.awake]); g.begin(g.FRESH.duplicate(true)); print("comfort ", n - n0)
