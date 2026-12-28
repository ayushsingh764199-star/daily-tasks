extends SceneTree
## What costs the most in one picture: everything is hidden, one kind of thing after another.
## godot --path . --fixed-fps 60 --resolution 480x222 -s tools/cost.gd -- --test level x z yaw
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; var a := OS.get_cmdline_user_args(); g.testing = true; var s = g.FRESH.duplicate(true); s.pos = [3.5, 20]; s.step = 15; s.level = 20; s.weapon = 1; s.armour = 2; s.time = 12.; g.begin(s); g.cfg.gfx = a[1]; g.apply_gfx(); root.mesh_lod_threshold *= root.size.y / 1080.
	g.go_to(Vector3(float(a[2]), 0, float(a[3])), float(a[4])); RenderingServer.render_loop_enabled = false
	for i in 60: await physics_frame
	RenderingServer.render_loop_enabled = true; g.state = "paused"; g.ui.hud.visible = false
	var last := [0, 0]
	var pr := func(n):
		for i in 2: await process_frame
		await RenderingServer.frame_post_draw; var t := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); var d := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		print("COST %-16s %6.1fk tris %4d draws   (cost %6.1fk %4d)" % [n, t / 1000., d, (last[0] - t) / 1000., last[1] - d]); last[0] = t; last[1] = d
	await pr.call("all"); g.sun.shadow_enabled = false; await pr.call("sun shadow"); for f in g.life.folk: f.a.visible = false
	await pr.call("villagers"); for f in g.folk.values(): f.a.visible = false
	await pr.call("story people"); g.P.visible = false; await pr.call("hero"); g.horse.visible = false; g.wilds.visible = false; g.life.visible = false; await pr.call("wilds, horse"); for p in g.props: p.g.visible = false
	await pr.call("props"); var L = g.land if Lands.now() == 0 else Lands.realm(Lands.now()).land
	for k in L.grass: L.grass[k].visible = false; L.remove_child(L.grass[k])
	L.grass = {}; L.cell = Vector2i(999, 999); L.near_g = 0.; await pr.call("grass"); for k in L.woods: L.woods[k].visible = false
	await pr.call("near trees"); for m in L.ground: m.material_override = null; L.remove_child(m)
	await pr.call("ground"); L.visible = false; g.set_process(false); await pr.call("far trees, water"); var W = g.world if Lands.now() == 0 else Lands.realm(Lands.now()); W.visible = false; await pr.call("buildings"); quit()
