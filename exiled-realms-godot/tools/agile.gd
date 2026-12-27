extends SceneTree
## Climbing, swimming and doors, filmed as a row of pictures. -- --test prefix [pics]
var g; var P; var bad := 0; var pics := false; var pre := ""; var n := 0
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func ok(c: bool, t: String): print("AGILE ", "ok   " if c else "FAIL ", t); if not c: bad += 1
func put(x: float, z: float, yaw: float): P.settle(); P.air = false; P.jy = 0; g.go_to(Vector3(x, 0, z), yaw); g.state = "play"; P.stam = 100; P.move = {}; P.a.play("h_stand", 0); for i in 8: await physics_frame
func snap(t: String): if pics: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s%02d_%s.jpg" % [pre, n, t], .9); n += 1
func hold(sec: float, v := Vector2(0, 1)): for i in int(sec * 60): P.inp = v; await physics_frame
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; P = g.P; g.testing = true; var a := OS.get_cmdline_user_args(); pre = a[1] if a.size() > 1 else ""; pics = a.size() > 2; var s = g.FRESH.duplicate(true); s.step = g.at("ch01_2"); s.level = 12; s.weapon = 1; s.armour = 1; s.time = 12.; s.tips = Guide.TIPS.keys(); g.begin(s); g.ui.hud.visible = not pics
	# a house wall: jump, catch, climb, stand on the roof
	var st := Vector3.ZERO; var side := Vector3.ZERO
	for h in g.data.solids:
		if side == Vector3.ZERO and h[2] == 0 and h[3] > 1.6 and h[4] > 1.6 and absf(h[0]) < 40 and h[1] > -30 and h[1] < 40:
			for q in [[Vector3(-h[6], 0, h[5]), h[4]], [Vector3(h[6], 0, -h[5]), h[4]], [Vector3(h[5], 0, h[6]), h[3]], [Vector3(-h[5], 0, -h[6]), h[3]]]:
				var c := Vector3(h[0], 0, h[1]); var L := Walls.ledge(c + q[0] * (q[1] + .45), -q[0], 0., 1.15); var p: Vector3 = c + q[0] * (q[1] + 1.)
				if L.size() and L.gain > 2.6 and L.gain < 4.9 and range(1, 14).all(func(k): var p2: Vector3 = c + q[0] * (q[1] + .5 + k * .5); return Walls.push(p2, .42).distance_to(p2) < .01) and not g.doors_.list.any(func(dd): return Vector2(dd[0], dd[2]).distance_to(Vector2(c.x + q[0].x * q[1], c.z + q[0].z * q[1])) < 3.): side = q[0]; st = p; break
	await put(st.x, st.z, atan2(-side.x, -side.z))
	await hold(.4); ok(P.jy < .2, "a wall stops him"); P.jump(); var top := 0.; var over := false
	for i in 60 * 9:
		P.inp = Vector2(0, 1) if P.climb.size() or P.air else Vector2.ZERO; await physics_frame; top = maxf(top, P.jy); if P.climb.get("m") == "over": over = true
		if i in [14, 60, 110]: await snap("climb")
		if over and P.climb.get("t", 9.) > .35 and P.climb.get("t", 9.) < .37: await snap("over")
		if over and P.climb.is_empty(): break
	ok(over and P.jy > 2., "he climbs a house and stands on the roof (%.1f m up)" % P.jy); await hold(.5, Vector2.ZERO); await snap("roof")
	await hold(2.5, Vector2(0, -1)); await hold(1.5, Vector2.ZERO); ok(P.jy < .3 and not P.air, "and can walk off and land (%.1f)" % P.jy)
	# something low
	var low = g.data.solids.filter(func(q): return q[2] > .3 and Walls.top(q[0], q[1]) > .6 and Walls.top(q[0], q[1]) < 1.2 and absf(q[0]) < 60 and q[1] > -60); print("AGILE low things ", low.size())
	var q0: Array = low[0]; await put(q0[0], q0[1] + q0[2] + 1.2, PI); await hold(.35); P.jump(); await hold(.9); ok(P.jy > .5 or P.position.z < q0[1], "he jumps on something low (%.1f)" % P.jy); await snap("low")
	# the lake
	await put(177, 84, PI / 2); var L = g.data.lakes[0]; put(L[0] - L[2] - 4, L[1], PI / 2); for i in 10: await physics_frame
	for i in 60 * 30: P.inp = Vector2(0, 1); g.cam_yaw = PI / 2; await physics_frame; if P.swim and P.position.x > L[0] - 12: break
	ok(P.swim, "he swims"); g.cam_pitch = .22; await hold(1.5); await snap("swim"); g.cam_yaw = PI / 2 + 1.3; for i in 40: P.inp = Vector2(-.96, .27); await physics_frame
	await snap("swimside"); g.cam_yaw = PI / 2; ok(P.jy > .5 and P.under < .1, "on top of the water"); await hold(1.2, Vector2.ZERO); await snap("tread")
	P.toggle_crouch(); P.toggle_crouch(); await hold(2.2); ok(P.under > .9, "he dives (%.1f m)" % P.under); g.cam_pitch = .1; await hold(.5); await snap("under"); P.jump(); P.jump(); await hold(2.); ok(P.under < .1, "and comes up")
	P.dive = 2.; await hold(1., Vector2.ZERO); P.breath = 0.; var hp: float = P.hp; await hold(1.5, Vector2.ZERO); ok(P.hp < hp, "without air he is hurt"); P.dive = 0; P.breath = 1.
	for i in 60 * 60:
		P.inp = Vector2(0, 1); g.cam_yaw = -PI / 2; await physics_frame
		if not P.swim: break
	for i in 5: await process_frame
	ok(not P.swim and P.a.armed.visible, "he walks out again with his blade (%s %s %s)" % [P.swim, P.back_, P.position])
	# doors
	var i0 := 20; var H: Array = g.life.homes[i0]; await put(H[0].x + sin(H[1]) * 3., H[0].z + cos(H[1]) * 3., H[1] + PI)
	for i in 120: P.inp = Vector2(0, 1); g.cam_yaw = H[1] + PI; await physics_frame; if g.home: break
	ok(g.home != null, "walking into a door goes in"); P.inp = Vector2.ZERO; for i in 100: await physics_frame
	g.cam_yaw = 0.; for i in 120: P.inp = Vector2(0, 1); g.cam_yaw = 0.; await physics_frame; if g.home == null: break
	ok(g.home == null, "walking to the door goes out"); for i in 80: P.inp = Vector2.ZERO; await physics_frame
	ok(g.home == null, "and he stays out"); print("AGILE bad ", bad); quit()
