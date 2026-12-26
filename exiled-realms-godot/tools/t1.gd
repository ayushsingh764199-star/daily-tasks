extends SceneTree
# loads the real game, starts it, runs steps from a file of commands
var g; var out := ""
func _initialize():
	var a := OS.get_cmdline_user_args(); out = a[1]; change_scene_to_file("res://main.tscn"); go(a[2])
func snap(n: String):
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s%s.png" % [out, n])
func go(what: String):
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; print("ready, state ", g.state)
	for w in what.split("+"):
		var p := w.split(":")
		match p[0]:
			"title": await snap("title")
			"new": var s = g.FRESH.duplicate(true); s.step = int(p[1]); s.level = int(p[2]); s.pos = [float(p[3]), float(p[4])]; s.met = g.D.TALK.keys(); g.begin(s); await wait(int(p[5]) if p.size() > 5 else 20)
			"yaw": g.cam_yaw = float(p[1])
			"in": g.P.inp = Vector2(float(p[1]), float(p[2]))
			"wait": await wait(int(p[1]))
			"do": g.P.call(p[1])
			"skill": g.P.skill(int(p[1]))
			"ui": g.ui.screen(p[1]); await wait(4)
			"edit": g.ui.edit_open(); await wait(4)
			"boss": g.start_boss(); await wait(int(p[1]))
			"snap": await snap(p[1])
			"info": print(p[1], " pos ", g.P.position.snappedf(.01), " cam ", g.cam.global_position.snappedf(.01), " foes ", g.foes().size(), " prims ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), " calls ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	quit()
func wait(n: int): for i in n: await physics_frame
