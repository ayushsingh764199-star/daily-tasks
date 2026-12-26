extends SceneTree
## Movement, frame by frame. -- --test <prefix|-> <weapon> : start, run, turn right round, stop, three blows, roll. Prints how much the joints jump.
var g; var last := []; var lv := []; var peak := {}; var phase := ""; var n := 0; var pre := ""; var cam: Camera3D
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	var a := OS.get_cmdline_user_args(); a = a.slice(a.find("--test") + 1); await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; pre = a[0]; var s = g.FRESH.duplicate(true); s.step = 12; s.weapon = int(a[1]); s.armour = 1 if s.weapon >= 0 else 0; s.level = 12; s.time = 13.; s.pos = [-160, 95]; g.begin(s); g.wilds.set_process(false); g.ui.hud.visible = false
	for i in 40: await physics_frame
	cam = Camera3D.new(); root.add_child(cam); cam.fov = 34; cam.current = true; var P = g.P; g.P.yaw = PI / 2
	await run_("stand", 40, 40, Vector2.ZERO); await run_("start", 40, 8, Vector2(1, 0)); await run_("run", 50, 10, Vector2(1, 0)); await run_("turn", 40, 8, Vector2(-1, 0)); await run_("stop", 30, 6, Vector2.ZERO)
	for k in 3: P.attack(); await run_("blow%d" % k, 24, 6, Vector2.ZERO)
	await run_("end", 40, 20, Vector2.ZERO); P.inp = Vector2(1, 0); P.roll(); await run_("roll", 40, 10, Vector2(1, 0))
	print(peak); quit()
func run_(k: String, frames: int, every: int, i: Vector2):
	phase = k; peak[k] = 0.
	for f in frames:
		g.cam_yaw = 0.; g.P.inp = i; g.P.hp = g.stat().hp; await physics_frame; await process_frame
		var P = g.P; cam.position = P.position + Vector3(0, 1.5, -6.2); cam.look_at(P.position + Vector3.UP * 1.0)
		if P.a.flow:
			var now := []
			for b in 15: now.append(P.a.flow.out[b])
			if last.size():
				var v := []
				for b in 15: v.append(now[b].angle_to(last[b]) * 60)
				if lv.size():
					for b in 15: peak[k] = maxf(peak[k], absf(v[b] - lv[b]))
				lv = v
			last = now
		if pre != "-" and f % every == every - 1: await RenderingServer.frame_post_draw; var m := root.get_texture().get_image(); m = m.get_region(Rect2i(m.get_width() / 2 - m.get_height() * .36, 0, m.get_height() * .72, m.get_height())); m.save_png("%s_%02d.png" % [pre, n]); n += 1
