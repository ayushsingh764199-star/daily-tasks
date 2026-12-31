extends "res://tools/bot.gd"
## The proof that every step of the Stair can be done: the simple test player goes down with exactly the gear that `Stair.need(n)` names, and three potions. It misses one warning in four.
## godot --headless --fixed-fps 60 -s tools/stair_bot.gd -- --test <first> <last> [every=1] [tries=6] [need=1] [easy=.4] [hard=.86] [hero=kael]
## Prints one line for each step, and at the end the steps that nobody managed.
func arg(k: String, d: float) -> float:
	for x in OS.get_cmdline_user_args():
		if x.begins_with(k + "="): return float(x.substr(k.length() + 1))
	return d
func dress(n: int):
	var q := Stair.need(n); var S = g.S
	S.level = q.level; S.weapon = q.weapon; S.temper = q.temper; S.armour = q.armour; S.xp = 0; S.tree = {}; S.wear = ["", "", "", "", ""]; S.charms = []; S.worn = []; S.hero = want
	if q.level >= 20: Gear.expect(S)
	S.pots.health_small = 3; S.stair = n - 1; Gear.fresh(); g.gear(); g.P.hp = g.stat().hp
func run():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true
	for x in OS.get_cmdline_user_args(): if x.begins_with("hero="): want = x.substr(5)
	var a := OS.get_cmdline_user_args(); var s = g.FRESH.duplicate(true); s.step = g.at("ch02_5"); s.pos = [0, 15]; s.weapon = 1; s.armour = 2; s.level = 20; g.begin(s); await physics_frame; await process_frame; g.set_process(false) # nobody is looking
	Stair.EASY = arg("easy", Stair.EASY); Stair.HARD = arg("hard", Stair.HARD); Stair.CROWD = arg("crowd", Stair.CROWD); Stair.BOSS = arg("boss", Stair.BOSS)
	var no := []; var n := int(a[1])
	while n <= int(a[2]):
		var won := 0; var tries := 0; var l := []; dress(n); var x := Stair.new(); g.add_child(x); x.from = Vector3(0, 0, 15); x.enter(n)
		while tries < int(arg("tries", 6)) and won < int(arg("need", 1)):
			if tries: dress(n); x.step_(n)
			tries += 1; low = 1.; var rest := 1.
			while x.done_ <= 0.:
				await physics_frame; t += 1 / 60.; low = minf(low, g.P.hp / g.stat().hp)
				if x.t <= 0. and g.P.dead <= 0.: rest = x.left()
				if g.state != "play": g.ui.close_all(); g.state = "play"
				if g.P.dead > 0.: x.fell(); break
				if x.t <= 0.:
					if not x.allows("skill"): g.P.mana = 0.
					think()
			won += 1 if x.won_ else 0; l.append("%s%d:%d" % ["+" if x.won_ else "-", x.time_, 100 * low if x.won_ else 100 * rest])
		print("STEP %d lv %d m %.2f %s: %s in %d | %s | %s" % [n, x.plan_.lv, x.m_, x.plan_.type + str(x.plan_.rules), "won" if won else "NOT WON", tries, " ".join(l), Stair.title(n)])
		if won == 0: no.append(n)
		x.clear(); g.deep = null; x.rest(false); x.queue_free(); await physics_frame
		n += int(arg("every", 1))
	print("NOT WON: ", no); quit()
