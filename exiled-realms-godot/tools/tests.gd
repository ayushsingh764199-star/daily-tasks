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
	await fingers(g)
	print("%d checks, %d failed" % [n, bad]); quit(1 if bad else 0)

# Real touches on the glass, the same events a phone sends.
func down(i: int, p: Vector2, on := true): var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = on; root.push_input(e, true)
func drag(i: int, p: Vector2, r: Vector2): var e := InputEventScreenDrag.new(); e.index = i; e.position = p; e.relative = r; root.push_input(e, true)
func fingers(g):
	var u = load("res://game/ui.gd").I if "I" in load("res://game/ui.gd") else g.ui
	g.state = "play"; await process_frame; await process_frame
	var v: Vector2 = u.root.get_viewport_rect().size; var st: Vector2 = u.spot("stick").p
	u.touch.clear(); down(0, st); ok(u.stick_id == 0 and u.touch.is_empty(), "a finger on the stick takes the stick and no button")
	drag(0, st + Vector2(0, -80), Vector2(0, -80)); ok(g.P.inp.y > .8 and u.touch.is_empty(), "pushing the stick up walks forward")
	var a: Vector3 = g.P.position; for q in 60: await physics_frame
	ok(a.distance_to(g.P.position) > 1.5, "the hero really moves (%.2f m in a second)" % a.distance_to(g.P.position))
	var free := Vector2(v.x * .60, v.y * .42); down(1, free); ok(u.look_id == 1 and u.touch.is_empty(), "empty screen turns the camera and never attacks"); var y: Vector2 = g.turn; drag(1, free + Vector2(40, 0), Vector2(40, 0)); ok(g.turn != y, "dragging on empty screen turns the camera"); down(1, free, false)
	ok(u.stick_id == 0 and g.P.inp.y > .8, "walking goes on while the other hand is used")
	for k in u.PAD:
		var b = u.spot(k); if b.hide or (k == "lock" and u.calm < .5): continue
		u.touch.clear(); down(2, b.p); ok(u.touch.size() == 1 and u.touch.get(2) == k, "button %s presses itself, not %s" % [k, u.touch.get(2)]); down(2, b.p, false); ok(not u.touch.has(2), "button %s lets go" % k)
		if g.state != "play": g.state = "play"
		await process_frame
	down(0, st, false); ok(u.stick_id == -1 and g.P.inp == Vector2.ZERO, "letting go stops the hero")
