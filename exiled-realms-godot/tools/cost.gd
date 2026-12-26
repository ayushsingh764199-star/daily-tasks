extends SceneTree
## What costs the most in one street picture.
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var s = g.FRESH.duplicate(true); s.pos = [3.5, 20]; s.step = 8; g.begin(s); g.ui.hud.visible = false
	for i in 30: await physics_frame
	g.state = "paused"; var pr := func(n): 
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw; print(n, " ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, "k tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " draws")
	await pr.call("all"); g.life.visible = false; await pr.call("no people"); g.land.get_node("Grass").visible = false; await pr.call("no grass"); g.land.visible = false; await pr.call("no land"); g.sun.shadow_enabled = false; await pr.call("no sun shadow"); 
	for l in [2., 4.]: root.mesh_lod_threshold = l; await pr.call("lod %s" % l)
	var by := {}
	for m in g.world.find_children("*", "GeometryInstance3D", true, false):
		var k: String = str(m.name).rstrip("0123456789_-"); var t := 0
		if m is MultiMeshInstance3D: t = m.multimesh.mesh.get_faces().size() / 3 * m.multimesh.instance_count
		elif m is MeshInstance3D and m.mesh: t = m.mesh.get_faces().size() / 3
		by[k] = by.get(k, 0) + t
	var ks := by.keys(); ks.sort_custom(func(a, b): return by[a] > by[b]); for k in ks.slice(0, 25): print("  ", k, " ", by[k] / 1000, "k")
	quit()
