extends SceneTree
## Pictures from a film. -- --test <opening|garrick|orsa|aldric|grave> prefix [seconds into each picture, 0-1]
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	var a := OS.get_cmdline_user_args(); await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; var s = g.FRESH.duplicate(true); s.step = 6 if a[1] == "garrick" else 1; s.weapon = 1 if a[1] != "opening" else -2; s.armour = 0 if a[1] == "opening" else 1; if a[1] in ["orsa", "aldric", "grave"]: s.step = 12; s.pos = [0, -120]
	if a[1] == "garrick": s.time = 23.
	g.begin(s); var T = load("res://game/tale.gd"); var F = load("res://game/film.gd"); var act = null; var sh = T.opening() if a[1] == "opening" else T.grave() if a[1] == "grave" else T.dream() if a[1] == "dream" else []
	if sh.is_empty():
		var at := {"garrick": Vector3(-8.95, 0, -33.5), "orsa": Vector3(-6, 0, -134), "aldric": Vector3(0, 0, -175)}
		var m = load("res://game/mini.gd").new().born(a[1], at[a[1]].x, at[a[1]].z, 5, 0.); g.add_child(m); m.a.rotation.y = 0; m.a.play("w_fold" if a[1] == "x" else m.c.idle, 0); act = m.a; sh = T.meet(a[1], at[a[1]], 0.); g.mini = m
	var f = F.run(sh, func(): pass, act); var k := float(a[3]) if a.size() > 3 else .5; var i := 0
	while i < sh.size():
		while f.i < i: await physics_frame
		f.t = maxf(f.t, f.T * k - .25); while f.t < f.T * k and f.i == i: await process_frame
		for q in 2: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s_%d.jpg" % [a[2], i]); print("shot ", i, " ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); i += 1; f.t = f.T - .02
	quit()
