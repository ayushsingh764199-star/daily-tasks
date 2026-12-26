extends SceneTree
## Runs the hero across the land and lists every frame that took too long, by script or physics time.
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; var s = g.FRESH.duplicate(true); s.pos = [3.5, 20]; s.step = 12; s.weapon = 0; s.time = 21.; g.begin(s)
	g.S.met = ["garrick"]; g.testing = true; g.state = "play"
	var P = g.P; var L := []; var last := Time.get_ticks_usec(); var way := [[3.5, 40.], [40., 45.], [60., 10.], [20., -20.], [0., -60.], [0., -120.], [30., -130.], [0., -40.], [0., 20.]]; var i := 0
	for f in 60 * 75:
		if i < way.size():
			var q := Vector2(way[i][0] - P.position.x, way[i][1] - P.position.z)
			if q.length() < 4: i += 1
			else:
				P.position += Vector3(q.x, 0, q.y).normalized() * .13; P.position.y = g.H(P.position.x, P.position.z)
		await process_frame
		var n := Time.get_ticks_usec(); L.append([(n - last) / 1000., f, Vector2(P.position.x, P.position.z).round(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000]); last = n
	var A := L.map(func(x): return x[0]); A.sort(); print("median ", A[A.size() / 2], " p95 ", A[int(A.size() * .95)], " p99 ", A[int(A.size() * .99)], " max ", A[-1])
	L.sort_custom(func(a, b): return a[0] > b[0]); for x in L.slice(0, 14): print(x)
	quit()
