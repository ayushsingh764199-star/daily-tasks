extends SceneTree
## What costs time on the processor, in milliseconds a frame. -- --test
var acc := {}
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func t(n: String, f: Callable, k := 60):
	var a := Time.get_ticks_usec(); for i in k: f.call()
	print("COST %-18s %.3f ms" % [n, (Time.get_ticks_usec() - a) / 1000. / k])
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch01_2"); s.level = 9; s.weapon = 1; s.armour = 1; s.time = 13.; s.pos = [2, 14]; g.begin(s)
	for i in 120: await physics_frame
	var dt := 1 / 60.; g.P.inp = Vector2(0, 1)
	for q in [["town", Vector3(2, 0, 14)], ["forest", Vector3(0, 0, -112)], ["fields", Vector3(-100, 0, 40)]]:
		g.go_to(q[1]); for i in 30: await physics_frame
		print("COST == ", q[0], " foes ", g.foes().size())
		t("physics all", func(): g._physics_process(dt)); t("process all", func(): g._process(dt))
		t("hero", func(): g.P.tick(dt)); t("life", func(): g.life.tick(dt)); t("folk", func(): for f in g.folk.values() + g.crowd: f.tick(dt)); t("foes", func(): for f in g.foes(): f.tick(dt)); t("ui", func(): g.ui.tick(dt)); t("nearest", func(): g.nearest()); t("quests", func(): g.quests.tick(dt)); t("wilds", func(): g.wilds.tick(dt)); t("spoils", func(): g.spoils.tick(dt)); t("steps", func(): g.steps(dt)); t("way", func(): g.way(dt)); t("look", func(): g.look(0, 0, 0, 0)); t("story_goals", func(): g.story_goals()); t("land.follow", func(): g.land.follow(g.P.position)); t("stat", func(): g.stat()); t("bound", func(): g.bound(g.P)); t("fx", func(): g.fx.tick(dt))
		var sum := 0.; var n := 60; var a0 := Performance.get_monitor(Performance.TIME_PROCESS)
		for i in n: await process_frame; sum += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.
		print("COST frame process %.2f physics %.2f nodes %d objects %d" % [sum / n, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000., Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT)])
	quit()
