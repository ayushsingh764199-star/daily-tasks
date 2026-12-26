extends SceneTree
# Quick checks of the numbers and the save system. godot --headless -s tools/tests.gd
var bad := 0; var n := 0
func ok(c: bool, what: String): n += 1; if not c: bad += 1; print("FAIL: ", what)
func _initialize(): run()
func run():
	await process_frame; var G = load("res://game/main.gd"); G.D = JSON.parse_string(FileAccess.get_file_as_string("res://game/data.json")).D
	ok(G.xp_next(1) == 143, "xp to level 2"); var last := 0
	for l in range(1, 100): ok(G.xp_next(l) > last, "xp grows"); last = G.xp_next(l)
	ok(G.damage(100, 1, 100) == 50 and G.damage(1, .1, 900) == 1 and G.damage(100, 1, 20) > G.damage(100, 1, 100), "damage formula")
	G.S = G.FRESH.duplicate(true); ok(G.stat().hp == 878 and G.stat().mana == 80, "Kael level 1 health and mana")
	var tiers := [1, 15, 30, 45, 65, 80]; for i in 6: ok(int(G.D.WEAPONS[i][3]) == tiers[i], "blade level %d" % i)
	ok(G.D.HEROES.size() == 8 and G.D.HEROES[0][0] == "kael", "eight heroes"); ok(G.D.BOSS.reward == {"diamonds": 2., "gold": 825., "xp": 1950.}, "Morthael reward")
	var ids: Array = G.D.QUEST.map(func(q): return q.id); ok(ids == ["prologue_1", "prologue_2", "prologue_3", "prologue_4", "prologue_5", "ch01_1", "ch01_2", "ch01_3", "ch01_4", "ch01_5", "end"], "story order")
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
	print("%d checks, %d failed" % [n, bad]); quit(1 if bad else 0)
