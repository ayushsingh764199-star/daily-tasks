extends SceneTree
## Real frame cost while he runs, nothing else going on.
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch01_2"); s.level = 9; s.weapon = 1; s.armour = 1; s.time = 13.; s.pos = [2, 14]; g.begin(s)
	for q in [["town", Vector3(2, 0, 14)], ["forest", Vector3(0, 0, -112)], ["fields", Vector3(-100, 0, 40)]]:
		g.go_to(q[1]); for i in 90: await process_frame
		g.P.inp = Vector2(0, 1); var a := []; var b := []; var c := []; var t0 := Time.get_ticks_usec()
		for i in 300: await process_frame; a.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.); b.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.); var t1 := Time.get_ticks_usec(); c.append((t1 - t0) / 1000.); t0 = t1; g.P.hp = 9999.
		for l in [a, b, c]: l.sort()
		print("COST %s process med %.2f max %.2f | physics med %.2f max %.2f | frame med %.2f p95 %.2f max %.2f" % [q[0], a[150], a[299], b[150], b[299], c[150], c[285], c[299]])
	quit()
