extends SceneTree
# cam.gd <out prefix> <px,pz,step> x,y,z,tx,ty,tz ... : free pictures of the world (heights are above the ground)
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; var a := OS.get_cmdline_user_args(); a = a.slice(a.find("--test") + 1); g.testing = true; var s = g.FRESH.duplicate(true); var q := a[1].split_floats(","); s.pos = [q[0], q[1]]; s.step = int(q[2]); if q.size() > 3 and s.has("clock"): s.clock = q[3]
	g.begin(s); g.ui.hud.visible = false
	for i in 40: await physics_frame
	g.state = "paused"; var c := Camera3D.new(); root.add_child(c); c.fov = 55; c.far = 420; c.current = true; var n := 0
	for v in a.slice(2):
		var p := v.split_floats(","); c.position = Vector3(p[0], g.H(p[0], p[2]) + p[1], p[2]); c.look_at(Vector3(p[3], g.H(p[3], p[5]) + p[4], p[5])); for i in 4: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s%d.png" % [a[0], n]); print("pic ", n, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); n += 1
	quit()
