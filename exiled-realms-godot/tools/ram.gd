extends SceneTree
## Runs, rolls, jumps and strikes into every house from eight sides, and reports where he gets inside. -- --test
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func inside(s: Array, p: Vector3) -> float: # how deep inside the walls, in metres
	var d := Vector2(p.x - s[0], p.z - s[1]); var c: float = s[5]; var q: float = s[6]; var u := absf(d.x * c + d.y * q); var v := absf(-d.x * q + d.y * c); return minf(s[3] - u, s[4] - v)
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch01_2"); s.level = 12; s.weapon = 1; s.armour = 1; g.begin(s); var P = g.P; var bad := 0; var n := 0; var worst := {}
	for h in g.data.solids:
		if h[2] > 0 or h[3] < 1.8: continue
		n += 1
		for how in ["run", "roll", "jump", "hit"]:
			var deep := -9.
			for k in 6:
				var w := k * TAU / 6 + .3; g.state = "play"; P.position = Vector3(h[0] + sin(w) * (h[3] + h[4] + .6), 0, h[1] + cos(w) * (h[3] + h[4] + .6)); P.position.y = g.H(P.position.x, P.position.z); P.set_meta("ok", P.position); P.vel = Vector3.ZERO; P.hp = 9e9; P.stam = 100; P.move = {}; P.dodge = 0; P.stun = 0; P.dead = 0; P.air = false; P.jy = 0; P.settle(); g.door_t = 9
				for i in 56:
					g.cam_yaw = atan2(h[0] - P.position.x, h[1] - P.position.z); P.inp = Vector2(0, 1); P.stam = 100
					if i % 14 == 9 and how != "run": P.call({"roll": "roll", "jump": "jump", "hit": "attack"}[how])
					P.tick(1 / 60.); if i % 8 == 0: await physics_frame
					deep = maxf(deep, inside(h, P.position) if P.jy < .4 and P.climb.is_empty() else -9.)
				P.inp = Vector2.ZERO; if g.home: g.leave_home()
			if deep > .05:
				bad += 1; worst[how] = maxf(worst.get(how, 0.), deep); if bad < 12: print("RAM ", how, " house at ", h[0], ",", h[1], " deep ", snappedf(deep, .01))
	print("RAM houses ", n, " got in ", bad, " ", worst); quit()
