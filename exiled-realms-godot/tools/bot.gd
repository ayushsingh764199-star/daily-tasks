extends SceneTree
# A simple player that follows the story and fights. godot --headless --fixed-fps 60 -s tools/bot.gd -- --test <step> <level> <seconds>
var g
var t := 0.
var log_t := 0.
var step := -1
var deaths := 0
var dd := false
var stuck := 0.
var lp := Vector2.ZERO
var side := 0.
var want := "kael"
func _initialize():
	change_scene_to_file("res://main.tscn")
	run()
func run():
	await process_frame
	await process_frame
	while current_scene == null or current_scene.state == "load":
		await process_frame
	g = current_scene
	var a := OS.get_cmdline_user_args()
	var s = g.FRESH.duplicate(true)
	s.step = int(a[1])
	s.level = int(a[2])
	if s.step >= g.at("ch01_1"): s.pos = [2, -100]
	if s.step >= g.at("ch01_5"): s.pos = [0, -172]
	if s.step >= g.at("ch01_6"): s.pos = [12, -6]; s.gems = ["emerald"]; s.horse = s.step > g.at("ch02_0")
	if s.step >= g.at("ch02_1"): s.pos = [-2000, 60]; s.lit = [25, 26]
	if s.step >= g.at("ch02_4b"): s.pos = [-2000, -230]
	if g.D.QUEST[int(a[1])].id.begins_with("ch03") and g.D.QUEST[int(a[1])].id > "ch03_1": s.pos = [-4000, 20]; s.gems = ["emerald", "moonstone"]
	if g.D.QUEST[int(a[1])].id.begins_with("ch04") and g.D.QUEST[int(a[1])].id > "ch04_1": s.pos = [-6000, 20]; s.gems = ["emerald", "moonstone", "topaz"]
	if g.D.QUEST[int(a[1])].id.begins_with("ch05"): s.pos = [-8000, 20]; s.altar = Desert.first_stone() + 1; s.lit = [s.altar]; s.gems = ["emerald", "moonstone", "topaz", "amethyst"]
	if g.D.QUEST[int(a[1])].id.begins_with("ch09"): s.pos = [-16000, 88]; s.altar = Exile.first_stone() + 1; s.lit = [s.altar]; s.gems = Lands.GEM.slice(0, 8)
	if g.D.QUEST[int(a[1])].id == "ch09_0": s.pos = [-14000, 70]; s.altar = Waste.first_stone() + 1; s.lit = [s.altar]
	if g.D.QUEST[int(a[1])].id.begins_with("ch08"): s.pos = [-14000, 20]; s.altar = Waste.first_stone() + 1; s.lit = [s.altar]; s.gems = ["emerald", "moonstone", "topaz", "amethyst", "sapphire", "garnet", "frost diamond"]
	if g.D.QUEST[int(a[1])].id in ["ch08_0", "ch08_1"]: s.pos = [-12000, 20]; s.altar = Frost.first_stone() + 1; s.lit = [s.altar]
	if g.D.QUEST[int(a[1])].id.begins_with("ch07"): s.pos = [-12000, 20]; s.altar = Frost.first_stone() + 1; s.lit = [s.altar]; s.gems = ["emerald", "moonstone", "topaz", "amethyst", "sapphire", "garnet"]
	if g.D.QUEST[int(a[1])].id in ["ch07_0", "ch07_1"]: s.pos = [-10000, 20]; s.altar = Swamp.first_stone() + 1; s.lit = [s.altar]
	if g.D.QUEST[int(a[1])].id.begins_with("ch06"): s.pos = [-10000, 20]; s.altar = Swamp.first_stone() + 1; s.lit = [s.altar]; s.gems = ["emerald", "moonstone", "topaz", "amethyst", "sapphire"]
	if g.D.QUEST[int(a[1])].id in ["ch06_0", "ch06_1"]: s.pos = [-8000, 20]; s.altar = Desert.first_stone() + 1; s.lit = [s.altar]
	if g.D.QUEST[int(a[1])].id in ["ch05_0", "ch05_1"]: s.pos = [-6000, 20]
	if a.size() > 5: s.weapon = int(a[4]); s.armour = int(a[5])
	for x in a: if x.begins_with("x="): for z in Trials.HARD: Trials.HARD[z] = float(x.substr(2))
	for x in a: if x.begins_with("hero="): s.hero = x.substr(5); want = s.hero
	for x in a: if x.begins_with("exile="): s.exile = int(x.substr(6))
	for x in a: if x.begins_with("temper="): s.temper = int(x.substr(7))
	if int(s.level) >= 20 and not a.has("plain"): Gear.expect(s) # the gear and the skills that a hero of this level is expected to have
	s.pots.health_small = maxi(s.pots.health_small, 3)
	for x in a: if x.begins_with("skill="): skill = float(x.substr(6))
	for x in a: if x.begins_with("mates="): s.mates = int(x.substr(6))
	for x in a:
		if x.begins_with("resume="):
			s = g.FRESH.duplicate(true); DirAccess.copy_absolute(x.substr(7), "user://save.json"); DirAccess.remove_absolute("user://save-backup.json"); s = g.load_save() if g.has_method("load_save") else s
	g.begin(s)
	if "veil" in a: var v = Veil.new(); g.add_child(v); v.enter(1)
	var duel := ""
	for x in a: if x.begins_with("duel="): duel = x.substr(5)
	if duel in ["garrick", "orsa", "aldric", "morthael", "tobin", "odile", "lucan", "vespera", "hask", "wenna", "dorn", "bellkeeper", "quill", "radek", "isolde", "nyx", "kasim", "orhan", "samira", "king", "pike", "delphine", "hobb", "puppeteer", "torvald", "sunniva", "halvard", "abaddon", "osmund", "teague", "ephraim", "marisol", "sefu", "eira", "corvin", "isaura", "wray", "unborn", "aurevon"]: # a story villain, again and again
		await physics_frame; var won := 0; var N := 8; for x in a: if x.begins_with("n="): N = int(x.substr(2))
		for n in N:
			g.S.step = g.at({"osmund": "ch01_1", "teague": "ch01_1", "ephraim": "ch02_5", "marisol": "ch02_5", "sefu": "ch02_5", "eira": "ch02_5", "garrick": "prologue_4c", "orsa": "ch01_2b", "aldric": "ch01_4b", "morthael": "ch01_5", "tobin": "ch02_1b", "odile": "ch02_2b", "lucan": "ch02_4b", "vespera": "ch02_5", "hask": "ch03_1b", "wenna": "ch03_2b", "dorn": "ch03_4b", "bellkeeper": "ch03_5", "quill": "ch04_1b", "radek": "ch04_2b", "isolde": "ch04_4b", "nyx": "ch04_5", "kasim": "ch05_1b", "orhan": "ch05_2b", "samira": "ch05_4b", "king": "ch05_5", "pike": "ch06_1b", "delphine": "ch06_3b", "hobb": "ch06_4b", "puppeteer": "ch06_5", "torvald": "ch07_1b", "sunniva": "ch07_3b", "halvard": "ch07_4b", "abaddon": "ch07_5", "corvin": "ch08_1b", "isaura": "ch08_2b", "wray": "ch08_3a", "unborn": "ch08_4", "aurevon": "ch09_4"}[duel]); g.setup(); g.S.level = int(a[2]); g.S.xp = 0; g.falls = [-1, 0]; g.S.hold = false; g.S.met = [duel]; g.S.pots.health_small = 5; g.P.dead = 0; g.P.hp = g.stat().hp; g.party.rally(true); g.P.mana = 80; g.S.ledger = []; g.fight = {}
			if duel in Lands.BOSS: g.start_boss()
			else: g.meet_mini(duel, Vector2(Trials.READY[duel].at[0], Trials.READY[duel].at[1]), 0., Trials.READY[duel].lv)
			var t1 := 0.; var left := 1.
			while t1 < (900 if duel == "aurevon" else 400) and g.heroes().any(func(h): return h.dead <= 0) and (g.mini or g.boss): # a fallen hero can be helped up
				await physics_frame; t1 += 1 / 60.; t += 1 / 60.; think(); var v = g.mini if g.mini else g.boss; low = minf(low, g.P.hp / g.stat().hp)
				if v and is_instance_valid(v) and g.P.dead <= 0: left = v.hp / v.top
				if v is Aurevon and int(t1 * 60) % 1800 == 0: print("  .%d part %d %s hp %.3f last %s %.1f out %s fract %.1f pair %d seals %d me %d%% dead %.1f down %d" % [t1, v.phase, v.s, v.hp / v.top, v.last_, v.last_t, v.sent, v.fract, v.pair, v.seals.size(), 100 * g.P.hp / g.stat().hp, g.P.dead, g.party.mates().filter(func(p): return p.dead > 0).size()])
				if v is Aurevon and g.P.hp < hp_ - 1.: hits_.append("%s:%d" % [v.last, 100 * (hp_ - g.P.hp) / g.stat().hp])
				hp_ = g.P.hp
				if v is Aurevon: last_au = [v.log_.duplicate(), int(100 * v.dealt.get("kael", 0) / v.top), int(100 * v.by_them / v.top)]
			var w: bool = g.mini == null and g.boss == null; won += 1 if w else 0
			if last_au: print("  hits ", hits_); print("  parts ", last_au[0], " by the player ", last_au[1], "% by the others ", last_au[2], "%")
			print("DUEL %s level %d: %s after %ds, he has %d%%, hero %d%%" % [duel, g.S.level, "won" if w else "lost", t1, 100 * left if not w else 0, 100 * low]); low = 1.
			g.state = "play"; g.ui.close_all()
			for z in 30: await physics_frame
			if g.mini or g.boss: g.respawn()
			for z in 330 if w else 20: await physics_frame
			g.ui.close_all(); g.state = "play"
		print("WON %d of %d" % [won, N]); quit(); return
	if duel != "": # one legendary animal or herd, again and again
		await physics_frame; g.S.step = g.at("ch01_1"); g.setup(); g.S.time = 1.; g.S.legend = {}; var n := 0; var won := 0
		while n < 6:
			n += 1; g.wilds.clear(); g.S.day += 4; g.P.dead = 0; g.P.hp = g.stat().hp; g.P.mana = 80; g.S.pots.health_small = 5; g.S.time = 1.; g.wilds.next_z = 9e9; g.wilds.wright = {"day": g.S.day, "go": false, "t": 9e9}
			var q: Vector2 = Vector2(Hunts.LIST[duel].at[0], Hunts.LIST[duel].at[1]) if Hunts.LIST.has(duel) else Vector2(-160, 100)
			if a.size() > 2: g.S.level = int(a[2])
			g.go_to(Vector3(q.x + 12, 0, q.y)); await physics_frame
			if Hunts.LIST.has(duel): var f = Hunts.new().from_list(duel); g.add_child(f); g.legend = f; f.awake = true
			elif duel == "wright": g.wilds.lone(q); g.legend.awake = true
			else: g.wilds.raise_herd(q); for f in g.wilds.herd_z.f: f.awake = true
			var t1 := 0.; var left := 1.
			while t1 < 240 and g.P.dead <= 0 and g.foes().any(func(f): return f.hp > 0 and f.awake):
				await physics_frame; t1 += 1 / 60.; think(); g.S.time = 12. if duel == "goldhorn" else 1.
				if is_instance_valid(g.legend) and g.P.dead <= 0: left = g.legend.hp / g.legend.top
			if g.P.dead <= 0 and is_instance_valid(g.legend) and g.legend.hp > 0: print("  it gave up")
			for z in 90: await physics_frame
			print("DUEL %s level %d: %s after %ds, %d%% left, hero %d%%" % [duel, g.S.level, "won" if g.P.dead <= 0 else "lost", t1, 100 * left if g.P.dead > 0 else 0, 100 * g.P.hp / g.stat().hp]); won += 1 if g.P.dead <= 0 else 0
			await physics_frame
		print("hides ", g.S.hides, " trophies ", g.S.trophies); quit(); return
	var end := float(a[3])
	full = "full" in a # one run through the whole story: it buys and learns with what it has earned, and says when it needed help
	if full: g.S.pots.health_small = int(g.FRESH.pots.health_small)
	while t < end and g.S.step < g.at("ch01_6" if not full and (a.size() < 2 or int(a[1]) < g.at("ch01_6")) else "end"):
		await physics_frame
		t += 1 / 60.
		think()
		if full: care()
		if int(t * 60) % 1200 == 0:
			print("F ", g.foes().filter(func(f): return Lands.of(f.position.x) == Lands.now()).map(func(f): return [f.type, f.position.snappedf(1), f.awake, f.via.size()]), "mini ", [g.mini.hp, g.mini.top, g.mini.position.snappedf(.1)] if g.mini else 0, " ", g.ui.open, " ", g.deep, g.S.prog, " ", g.goals(), " st ", g.P.move);print('  ..%d %s pos %s hp %d boss %s foes %d near %s' % [t, g.state, g.P.position.snappedf(.1), g.P.hp, ([g.boss.phase, int(g.boss.hp), g.boss.s, g.boss.seals.size()] if g.boss else null), g.foes().size(), g.nearest().get('label')])
	if full and "ngplus" in a and g.S.step >= g.at("end"): # and then all of it again
		print("FIRST ROUND done at %d s, level %d, %d deaths, helped %s" % [t, g.S.level, deaths, jumps]); g.state = "play"; g.ui.close_all(); g.again(); await physics_frame; was_ = -1; step = -1
		print("SECOND ROUND begins: exile %d, step %s, level %d" % [g.S.exile, g.q().id, g.S.level])
		while t < end and g.S.step < g.at("end"):
			await physics_frame; t += 1 / 60.; think(); care()
	print("END t=%d step=%d level=%d deaths=%d state=%s" % [t, g.S.step, g.S.level, deaths, g.state])
	if full: print("FULL %s helped over a bad spot %d times %s, side quests needed %d, weapon %d +%d, worn %s, gold %d" % ["reached the end" if g.S.step >= g.at("end") else "DID NOT REACH THE END", jumps.size(), jumps, sides, g.S.weapon, g.S.temper, g.S.wear, g.S.gold])
	quit()
func n_at(_n) -> Vector3: # where the nearest thing to use is
	var b: Vector3 = g.P.position; var bd := 9.
	for p in g.props: if p.label == "Cut this thread" and Vector2(p.pos.x - g.P.position.x, p.pos.z - g.P.position.z).length() < bd: bd = Vector2(p.pos.x - g.P.position.x, p.pos.z - g.P.position.z).length(); b = p.pos
	return b
var full := false
var step_t := 0.
var was_ := -1
var lost := 0
var jumps := []
var sides := 0
var here_ := Vector3.ZERO
func care():
	var S = g.S
	if was_ != S.step:
		was_ = S.step; step_t = t; lost = deaths
		FileAccess.open("user://bot.json", FileAccess.WRITE).store_string(JSON.stringify(S)) # to go on from here: resume=<file>
	if g.state != "play" or g.P.dead > 0 or g.home or g.deep: return
	if deaths - lost >= 4: # a player who loses this often does a few side quests first: he gets what three of them pay, each only once
		lost = deaths
		var n := 0
		for id in g.quests.all:
			var q = g.quests.all[id]
			if n < 3 and not id in S.sqd and not q.has("hero") and q.lv <= S.level + 2 and q.lv >= S.level - 9:
				S.sqd.append(id); S.gold += int(q.gold); g.add_xp(int(q.xp)); n += 1; sides += 1
		print("  did %d side quests at %s, now level %d" % [n, g.q().id, S.level])
	if S.weapon >= 0 and int(t * 60) % 300 == 0 and absf(g.P.position.x + 2000. * Lands.now()) < 110. and g.P.position.z > -70. and g.boss == null and g.mini == null: # in town
		Gear.best()
		while S.weapon >= 0 and S.weapon < 5 and S.level >= Gear.LEVEL[S.weapon + 1] and (Gear.has(Gear.FORGE[S.weapon]) and Gear.forge() or Gear.FORGE[S.weapon][5] and Gear.has(Gear.FORGE[S.weapon], true) and Gear.forge(true)): print("  forged tier %d" % S.weapon)
		while S.armour < 2 and S.step >= g.at("ch01_1") and S.gold >= Tale.PRICE[S.armour][0] and S.ore >= Tale.PRICE[S.armour][1] and S.dia >= Tale.PRICE[S.armour][2] and S.level >= Tale.PRICE[S.armour][3]: S.gold -= Tale.PRICE[S.armour][0]; S.ore -= Tale.PRICE[S.armour][1]; S.dia -= Tale.PRICE[S.armour][2]; S.armour += 1
		while S.pots.health_small < 6 and S.gold >= 45 and S.stock.health_small > 0: S.gold -= 45; S.stock.health_small -= 1; S.pots.health_small += 1
		for i in 5:
			if S.wear[i] == "":
				var c := [60 + 12 * int(S.level), 1, 0, 0, 0, 0]
				if Gear.pay(c): S.wear[i] = "a:%d:%d:%s" % [i, mini(Gear.tier_of(S.level), 1), ["hp", "atk", "cool", "stam", "run"][i]]; Gear.fresh()
			elif Gear.tier(S.wear[i]) < 5 and S.level >= Gear.LEVEL[Gear.tier(S.wear[i]) + 1]: Gear.lift(i)
		while S.weapon >= 0 and S.temper < 50 and S.gold >= Game.temper_cost()[0] and S.ore >= Game.temper_cost()[1]: var c2 = Game.temper_cost(); S.gold -= c2[0]; S.ore -= c2[1]; S.temper += 1
		if S.weapon >= 0 and S.ore < Game.temper_cost()[1] and S.gold > 250 + Game.temper_cost()[0] and S.stock.rare_ore > 0: S.gold -= 250; S.stock.rare_ore -= 1; S.ore += 1
		g.gear()
	if int(t * 60) % 300 == 0:
		for q in Tree_.nodes(Heroes.mine()).reduce(func(x, y): return x + y):
			while Tree_.left() > 0 and Tree_.can(q): Tree_.learn(q)
	if int(t * 60) % 1200 == 0: here_ = g.P.position
	if (t - step_t > 300. or t - step_t > 90. and int(t * 60) % 1200 == 1190 and here_.distance_to(g.P.position) < .6) and g.boss == null and g.mini == null and g.goals().size():
		var q2: Vector3 = g.goals()[0]
		if g.q().kind == "web":
			for i in Underworld.DARK: if not i in g.S.prog and not float(i) in g.S.prog: q2 = Vector3(g.q().at[i][0] + (1.5 if g.q().at[i][0] < -6000. else -1.5), 0, g.q().at[i][1])
		jumps.append(g.q().id); step_t = t - 200.
		print("  helped at %s: from %s to %s" % [g.q().id, g.P.position.snappedf(.1), q2.snappedf(.1)]); g.go_to(Vector3(q2.x + 1.5, 0, q2.z + 1.5), 0.)
var last_au = null
var low := 1. # the least health he had in this fight
var hits_ := []
var hp_ := 0.
var skill := .75 # how many warnings it answers in time: skill=.4 plays like somebody who is new
func press(n: String) -> bool:
	for b in g.ui.find_children("*", "BaseButton", true, false):
		if b.is_visible_in_tree() and ((b is Button and b.text == n) or b.name == n):
			b.pressed.emit()
			return true
	return false
func think():
	if step != g.S.step:
		step = g.S.step
		print("%ds -> %s level %d gold %d" % [t, g.q().id, g.S.level, g.S.gold])
	if g.state == "talk":
		if g.q().kind == "arm" and g.S.gold >= 80 and press("Forge"): return
		if not press("Next") and not press("Goodbye"):
			if g.q().kind == "witness":
				var near := 0
				for i in Swamp.I.talkers.size(): if Swamp.I.talkers[i].position.distance_to(g.P.position) < Swamp.I.talkers[near].position.distance_to(g.P.position): near = i
				press((Marsh.VERDICT.yes if Marsh.WITNESS[near][3] else Marsh.VERDICT.freed)[0])
			elif not press("Close") and g.q().kind == "visit": press(Words.VISIT[g.q().home].pick[0][0])
		return
	if g.state == "film":
		g.film.skip(); return
	if g.state == "paused":
		if g.ui.open == "vow": press("vow%d" % Valley.VOW[Valley.line][3]); return
		if g.ui.open == "power": var x = g.deep; print("  floor %d done at %ds hp %d/%d" % [x.floor_, t, g.P.hp, g.stat().hp]); g.ui.close(); x.take(x.offer[0]); return
		if not press("Enter") and not press("take_" + want) and not press("pick_" + want) and not (g.ui.open == "inn" and press("Rest")) and not (g.ui.open == "forge" and g.S.gold >= 80 and press("Mend")):
			g.ui.close()
		return
	if g.state == "fish": g.ui.fish_end()
	if g.state != "play":
		return
	var P = g.P
	if g.home:
		for p in g.props:
			if p.o.has("scene") or p.o.has("goal_in"): p.use.call(p); return
		g.leave_home(); return
	if g.q().kind == "visit" and g.goals().size() and P.position.distance_to(g.goals()[-1]) < 5:
		for i in g.life.homes.size():
			if Home.which(g.life.homes[i][0]) == g.q().home: g.go_in(i); return
	if g.q().kind == "inn" and g.goals().size() and P.position.distance_to(g.goals()[0]) < 4:
		for i in g.life.homes.size():
			if g.life.inns[0] and g.life.homes[i][0] == g.life.inns[0][0]: g.go_in(i); return
	if g.S.step >= g.at("ch01_1") and g.S.armour == 0 and g.S.gold >= 220 and g.S.dia >= 1: g.S.gold -= 220; g.S.dia -= 1; g.S.armour = 1; g.gear(); print("  bought mail")
	if P.dead > 0:
		if not dd and g.deep: print("  fell on floor ", g.deep.floor_)
		if not dd:
			dd = true
			deaths += 1
			print("  died t=%d at %s level %d villain %s" % [t, g.q().id, g.S.level, ("%d%%" % (100 * g.mini.hp / g.mini.top)) if g.mini else ("%d%%" % (100 * g.boss.hp / g.boss.top)) if g.boss else "-"])
		return
	dd = false
	P.inp = Vector2.ZERO
	if P.hp < g.stat().hp * .55:
		P.potion()
	var T = null
	var tp := Vector3.ZERO
	var bd := 1e9
	var B = g.boss
	for f in g.targets():
		if (f is Vespera.Bell or f is King.Guard or f is Puppeteer.Thing and f.kind != 1) and not f.real: continue
		var d: float = f.global_position.distance_to(P.position) - (6. if f.is_in_group("seal") else 0.)
		if B and B.sealed() and not f.is_in_group("seal"): continue
		if f.awake and d < bd and (d < 12 or B):
			bd = d
			T = f
	if B and (B.phase == 3 or B is King and B.phase == 2) and B.exposed <= 0:
		for q in B.graves:
			if q.visible:
				T = null
				tp = q.position
				break
	var dodge := false
	for d in g.fx.decals:
		if not d.has("seen") and d.T - d.t < .30 and Fx.inside(d.ty, d.x, d.z, d.r, d.yaw, d.w, P.position, .5):
			d.seen = true # it sees each warning once, and is in time for three in four
			dodge = randf() < skill
	if B is Unborn: # over the bridge of light to the next anchor; in the last part, keep going round until the rings stand still
		if B.away:
			for f in B.seals: if f.i == B.next_(): T = f
			if T and T.is_in_group("seal"):
				var me_ := Vector2(P.position.x, P.position.z) - Game.AR; var c_ := Vector2(sin(B.ang(T.i)), cos(B.ang(T.i)))
				if absf(me_.x * c_.y - me_.y * c_.x) > 1.2 and me_.distance_to(c_ * 13.4) > 3.8: # not on the bridge yet: back to the middle first
					var on_ := -1
					for i in 4: if me_.distance_to(Vector2(sin(B.ang(i)), cos(B.ang(i))) * 13.4) < 4.6 or me_.length() > 4.5 and me_.normalized().dot(Vector2(sin(B.ang(i)), cos(B.ang(i)))) > .9: on_ = i
					tp = Vector3(Game.AR.x, 0, Game.AR.y) if me_.length() > 1.6 else Vector3(Game.AR.x + c_.x * 4., 0, Game.AR.y + c_.y * 4.)
					T = null
		elif B.sealed() and T == null:
			var w2 := t * .35; tp = Vector3(Game.AR.x + sin(w2) * 9., 0, Game.AR.y + cos(w2) * 9.)
	if B is Aurevon: # a platform while time is broken, a blue light in the eclipse, his own light at the end
		if B.last_:
			tp = B.mark(Heroes.ORDER.find(P.hero)); T = null
			if Vector2(tp.x - P.position.x, tp.z - P.position.z).length() < 1.6: P.attack(); return
		elif B.s == "eclipse" and B.t > 0. and B.spots.size():
			var bs_: Array = B.spots[0]
			for q in B.spots: if Vector2(q[0] - P.position.x, q[1] - P.position.z).length() < Vector2(bs_[0] - P.position.x, bs_[1] - P.position.z).length(): bs_ = q
			tp = Vector3(bs_[0], 0, bs_[1]); T = null; dodge = dodge and Vector2(tp.x - P.position.x, tp.z - P.position.z).length() > 3.
		elif B.fract > 0.:
			var k_ := -1
			for i in 8: if B.held[i] < 1. and (k_ < 0 or B.anchor(i).distance_to(P.position) < B.anchor(k_).distance_to(P.position)): k_ = i
			if k_ >= 0: tp = B.anchor(k_); T = null
		elif B.sent:
			var w3 := t * .4; tp = Vector3(Game.AR.x + sin(w3) * 8., 0, Game.AR.y + 3. + cos(w3) * 8.); T = null
	if T:
		tp = T.global_position
	elif tp == Vector3.ZERO:
		var go: Array = g.goals()
		if go.is_empty():
			return
		else:
			tp = go[0]
			if g.q().kind == "web": # it looks for the threads that do not glow
				for i in Underworld.DARK:
					if not i in g.S.prog and not float(i) in g.S.prog: var wb: Array = g.q().at[i]; tp = Vector3(wb[0] + (1.5 if wb[0] < -6000. else -1.5), 0, wb[1])
			if g.q().kind in ["wards", "seals"] and g.S.prog.size() < g.q().at.size(): var wa: Array = g.q().at[g.S.prog.size()]; tp = Vector3(wa[0], 0, wa[1]) # one ring, two, three
			if g.q().kind == "suns" and g.S.prog.size() < 3: var su: Array = g.q().at[g.S.prog.size()]; tp = Vector3(su[0], 0, su[1])
	if B is Bellkeeper: # behind a pillar for the final toll
		if B.s == "final" and B.t > 0:
			for i in 6:
				var w_ := i / 6. * TAU + PI / 6.; var c_: Vector2 = Game.AR + Vector2(sin(w_), cos(w_)) * 13.4; var o_ := (c_ - Vector2(B.position.x, B.position.z)).normalized(); var p_ := c_ + o_ * 1.9
				if i == 0 or p_.distance_to(Vector2(P.position.x, P.position.z)) < Vector2(tp.x, tp.z).distance_to(Vector2(P.position.x, P.position.z)): tp = Vector3(p_.x, 0, p_.y)
			T = null
	if B is Puppeteer and not B.bind.is_empty() and B.anchor(): T = B.anchor(); tp = T.position # the anchor that holds him first
	if B is King: # on the blue road while the army comes, on a crown sign when he judges
		if not B.march.is_empty() and B.march.t > -1.2 and B.march.t < 5.:
			var dr := Vector2(sin(B.march.q), cos(B.march.q)); var sd := Vector2(cos(B.march.q), -sin(B.march.q)); var me := Vector2(P.position.x, P.position.z) - Game.AR; var u: float = -16. + maxf(0., B.march.t) * King.PACE
			if absf(me.dot(sd) - B.march.gap) > 1.3 and me.dot(dr) > u - 1.: var pt: Vector2 = Game.AR + dr * me.dot(dr) + sd * B.march.gap; tp = Vector3(pt.x, 0, pt.y); T = null
		if B.s == "judge" and B.t > 0 and B.judged.size():
			var near_: Vector3 = B.judged[0]
			for c in B.judged: if c.distance_to(P.position) < near_.distance_to(P.position): near_ = c
			tp = near_; T = null; dodge = false
	if B is Nyx and T == null and B.sealed() and B.seals.is_empty(): # she hangs from the roof: keep moving, out of the way
		T = null
		var w1 := t * .35; tp = Vector3(Game.AR.x + sin(w1) * 8., 0, Game.AR.y + cos(w1) * 8.)
	var v := Vector2(tp.x - P.position.x, tp.z - P.position.z)
	var d: float = v.length() - (T.r if T else 0.)
	var y := atan2(v.x, v.y)
	g.cam_yaw = y + side
	if dodge and P.dodge <= 0:
		P.inp = Vector2(1. if randf() < .5 else -1., .45 if d > 5. else -.1)
		P.roll()
		return
	var n: Dictionary = g.nearest()
	if not T and not n.is_empty() and not (n.label.begins_with("Touch the ") and g.q().kind == "suns" and n.label != "Touch the %s sun" % Desert.SUN[mini(2, g.S.prog.size())]) and not (n.label == "Cut this thread" and Vector2(n_at(n).x - tp.x, n_at(n).z - tp.z).length() > 1.4) and n.label not in ["Greet", "Fish", "Go in", "Ride back to Hearthcross", "Ride to Cherry Blossom Valley", "Go back to Hearthcross", "Go back to Lastlight"] and not (n.label == "Step through the gate" and Lands.now() == 7 and not g.q().id.begins_with("ch09")) and not (n.label == "Ride to the Lava Caldera" and Lands.now() >= 2) and not (n.label == "Ride to the Crystal Underworld" and Lands.now() == 3) and not (n.label == "Ride to the Sunscorched Desert" and Lands.now() == 4) and not (n.label in ["Ride to Blackwater Swamp", "Ride to Frost Peaks", "Ride to the Cursed Wasteland"] and Lands.now() >= 5 and not (n.label == "Ride to the Cursed Wasteland" and Lands.now() == 6 and g.q().id.begins_with("ch08")) and not (n.label == "Ride to Frost Peaks" and Lands.now() == 5 and g.q().id.begins_with("ch07"))) and not (n.label in Waste.SET and n.label != Waste.SET[mini(6, g.S.prog.size())]) and not (n.label.begins_with("Wake the stone") and n.label != Frost.RINGS[mini(2, g.S.prog.size())]) and not (n.label.begins_with("Ride to") and not g.q().id.substr(0, 4) == ("ch08" if "Wasteland" in n.label else "ch07" if "Frost" in n.label else "ch06" if "Swamp" in n.label else "ch05" if "Desert" in n.label else "ch04" if "Underworld" in n.label else "ch03" if "Caldera" in n.label else "ch02")) and (d < 2.6 or n.label in ["Cleanse the grave", "Claim the standard", "Put out the vow candle"]):
		n.go.call()
		return
	if d > (1.6 if T else .8):
		P.inp = Vector2(0, 1)
		if Frost.I and not T and Frost.I.hushed(): # creep; stand still behind a stone when he has heard too much; run in the wind
			P.inp = Vector2(0, 1. if Frost.I.gust > .3 else .3 if Frost.I.heard < .6 else 0.)
	if Game.realm == 2 and side == 0 and P.inp.y > .5 and Game.wet(P.position.x + sin(y) * 3.4, P.position.z + cos(y) * 3.4) > .05:
		var l_ := 1. if Game.wet(P.position.x + sin(y + 1.2) * 4., P.position.z + cos(y + 1.2) * 4.) < .05 else -1.
		side = 1.35 * l_; log_t = t + .8; g.cam_yaw = y + side
	if not T and g.q().kind == "arm" and g.S.gold < 80 and g.S.job == null: g.take_job("h1")
	if T and d < 2.4 and g.S.weapon < 0: P.attack(); return
	if T and d < 2.4:
		if P.hero != "kael":
			for i in [3, 0, 1, 2]:
				if P.move.is_empty() and g.opened(i) and P.cd[i] <= 0 and P.mana > 30 and randf() < .3 and Heroes.skills()[i].id not in ["icestep", "wildstep", "feint"]:
					P.skill(i); return
			P.attack()
		elif g.opened(1) and P.cd[1] <= 0 and P.mana > 30:
			P.skill(1)
		elif g.opened(3) and P.cd[3] <= 0 and P.mana > 40 and B:
			P.skill(3)
		else:
			P.attack()
	var p2 := Vector2(P.position.x, P.position.z)
	if P.inp.y > .2 and p2.distance_to(lp) < (.02 if P.inp.y > .5 else .005) and P.move.is_empty():
		stuck += 1 / 60.
	else:
		stuck = maxf(0, stuck - .005)
	lp = p2
	if stuck > .5 or fmod(t, 45.) < .02:
		side = randf_range(1.0, 2.8) * (1 if randf() < .5 else -1)
		stuck = 0
		log_t = t + 1.2
	if side != 0 and t > log_t:
		side = 0
