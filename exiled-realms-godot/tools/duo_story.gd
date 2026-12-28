extends SceneTree
## A visiting friend does the quiet steps of the main story: talks, finds, lanterns, mirrors, bells, visits. -- --test host|guest
const KINDS := ["talk", "collect", "use", "lanterns", "mirrors", "poem", "bells", "visit"]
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
	g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.weapon = 1; s.armour = 2; s.seeded = true; s.time = 12.; s.level = 40; s.horse = true
	if side == "host": await host(s)
	else: await guest(s)
	print("%s DONE %d checks, %d failed" % [side, n, bad]); quit()
func host(s):
	s.pos = [0, 14]; g.begin(s); g.party.me = "Ayo"; g.party.open_game(); Lands.open(-2000.); Lands.open(-4000.); await until(func(): return g.party.friends().size() == 1, 60); await wait(3.)
	for i in g.D.QUEST.size() - 1:
		var q: Dictionary = g.D.QUEST[i]; if not q.kind in KINDS: continue
		g.party.clear_foes(); g.S.step = i; g.S.prog = []; g.S.seen["three bells"] = 1; g.S.time = 12.; g.state = "play"; g.ui.shut(); g.setup(); ok(await until(func(): g.P.inv = 9.; return g.S.step > i or g.party.friends().is_empty(), 45), "%s (%s)" % [q.id, q.kind]); await wait(1.); if g.party.friends().is_empty(): break
	await wait(1.); g.party.stop(); await wait(2.)
func guest(s):
	s.pos = [0, 15]; g.S = s; g.state = "play"; g.write_save(s); g.S = {}; g.state = "title"; g.party.me = "Bo"; g.party.search(true); await until(func(): return g.party.games.size() > 0, 40); g.party.join("127.0.0.1"); await until(func(): return g.party.on and g.party.allies.has(1), 20)
	while g.party.on:
		await wait(.6); if not g.party.on: break
		g.P.inv = 9.; g.P.hp = g.stat().hp; g.P.dead = 0; g.ui.close_all(); if g.state == "talk": g.end_talk()
		g.state = "play"; var q: Dictionary = g.q()
		if q.id.begins_with("ch02") and Lands.now() != 1: g.go_to(Vector3(-2000, 0, 58))
		if q.id.begins_with("ch03") and Lands.now() != 2: g.go_to(Vector3(-4000, 0, 58))
		match q.kind:
			"talk": for w in q.who: if not w in g.S.prog: g.party.met.rpc_id(1, w); break
			"visit": g.party.wish.rpc_id(1, "visit", q.home, 0)
			"poem": g.party.wish.rpc_id(1, "poem", "", 0)
			"collect", "use", "lanterns", "mirrors", "bells":
				var l: Array = g.props.filter(func(p): return p.o.has("q") and p.label != null); if l.is_empty(): continue
				var p: Dictionary = l[2] if q.kind == "mirrors" and l.size() == 3 else l[mini(g.S.prog.size(), l.size() - 1)] if q.kind == "bells" else l.pick_random(); g.go_to(p.pos); await wait(.3); g.party.ask.rpc_id(1, p.pos)
