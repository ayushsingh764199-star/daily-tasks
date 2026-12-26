extends SceneTree
## Do people and villains stand out? Village by day and night, and each villain at his own place. -- --test prefix
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func shot(n: String):
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s_%s.png" % [OS.get_cmdline_user_args()[1], n])
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch01_2"); s.level = 9; s.weapon = 1; s.armour = 1; s.pos = [2, 12]; s.time = 10.; s.met = ["garrick", "orsa", "aldric"]; g.begin(s); g.state = "play"
	var cam := func(at: Vector3, yaw: float, d: float): g.cine.position = at + Vector3(sin(yaw) * d, 1.7, cos(yaw) * d); g.cine.look_at(at + Vector3.UP * 1.1); g.cine.priority = 60
	for t in [["day", 10.], ["night", 23.]]:
		g.S.time = t[1]; for i in 60: await physics_frame
		var l = g.life.folk.filter(func(f): return f.a.visible and not f.inside); l.sort_custom(func(a, b): return a.position.length() < b.position.length())
		cam.call(l[0].global_position, l[0].a.global_rotation.y + .5, 6.); for i in 60: await physics_frame
		await shot(t[0])
	for k in Trials.LIST:
		var a = Trials.READY[k].at; g.S.ledger = ["mini:" + k, "boss:" + k]; g.go_to(Vector3(a[0], 0, a[1] + 8), PI); Trials.fight(k, 9)
		for i in 170 if k == "morthael" else 40: await physics_frame; g.P.hp = 9999.
		var b = g.boss if g.boss else g.mini; cam.call(b.global_position, b.rotation.y + b.get("yaw") + .5, 7.); for i in 20: await physics_frame; g.P.hp = 9999.
		cam.call(b.global_position, b.yaw + .5, 7.); for i in 8: await physics_frame
		await shot(k); g.end_boss() if g.boss else null; g.setup(); Trials.again = {}
		if g.mini: g.mini.queue_free(); g.mini = null
	quit()
