extends SceneTree
## How much every land draws, against the limits in Power.LIMIT. Needs a real or software graphics driver:
## godot --path . -s tools/budget.gd --fixed-fps 60 --resolution 480x222 -- --test [level,level] [land,land]
const SPOT := {
	0: [["town", 3.5, 20., PI, 12.], ["town_night", 3.5, 20., PI, 22.5], ["forest", 0., -112., PI, 12.], ["fields", -100., 40., 1., 12.], ["ossuary", 0., -190., PI, 12.]],
	1: [["village", -2000., 60., PI, 12.], ["village_in", -2000., 10., 0., 12.], ["blossom", -1920., -60., .8, 12.], ["cathedral", -2000., -285., PI, 12.]],
	2: [["village", -4000., 60., PI, 12.], ["village_in", -4000., 10., 0., 12.], ["river", -4000., -40., PI, 12.], ["citadel", -4000., -285., PI, 12.]],
	3: [["village", -6000., 62., PI, 12.], ["village_in", -6000., 6., 0., 12.], ["gorge", -6000., -80., PI, 12.], ["labyrinth", -6000., -285., PI, 12.]],
	4: [["village", -8000., 62., PI, 12.], ["village_in", -8000., 6., 0., 12.], ["oasis", -7910., 6., 2.6, 12.], ["throne", -8000., -285., PI, 12.]],
	5: [["village", -10000., 62., PI, 12.], ["village_in", -10000., 6., 0., 12.], ["bridge", -10000., -80., PI, 12.], ["theatre", -10000., -284., PI, 12.]],
	6: [["village", -12000., 62., PI, 12.], ["village_in", -12000., 6., 0., 12.], ["mirror", -11884., 2., 2., 12.], ["pass", -12000., -196., PI, 12.], ["maw", -12000., -284., PI, 12.]],
	7: [["village", -14000., 62., PI, 12.], ["village_in", -14000., 6., 0., 12.], ["archive", -14124., -12., -1.5, 12.], ["street", -14000., -192., PI, 12.], ["hollow", -14000., -284., PI, 12.]],
	8: [["rest", -16000., 84., PI, 12.], ["bridge", -16000., -40., PI, 12.], ["pads", -16000., -118., 1.5, 12.], ["gate", -16000., -282., PI, 12.]],
	9: [["village", -18000., 62., PI, 12.], ["village_in", -18000., 6., 0., 12.], ["road", -18006., -150., PI, 12.], ["hollow", -17886., -120., PI, 12.], ["pool", -18000., -284., PI, 12.]],
	10: [["village", -20000., 62., PI, 12.], ["village_in", -20000., 6., 0., 12.], ["road", -20006., -150., PI, 12.], ["falls", -19858., -164., .9, 12.], ["temple", -20000., -270., PI, 12.]],
	11: [["village", -22000., 62., PI, 12.], ["village_in", -22000., 6., 0., 12.], ["road", -22006., -150., PI, 12.], ["lift", -21858., -168., .9, 12.], ["quarry", -22000., -266., PI, 12.]],
	12: [["village", -24000., 62., PI, 12.], ["village_in", -24000., 6., 0., 12.], ["bay", -23950., -52., .8, 12.], ["wreck", -24134., -138., -2.1, 12.], ["vault", -24000., -266., PI, 12.]],
	13: [["village", -26000., 62., PI, 12.], ["village_in", -26000., 6., 0., 12.], ["hole", -25918., -116., -.6, 12.], ["herd", -25990., -226., PI, 12.], ["tree", -26000., -270., PI, 12.]],
	14: [["village", -28000., 62., PI, 12.], ["village_in", -28000., 6., 0., 12.], ["quay", -28000., -52., .6, 12.], ["wreck", -27888., -168., -2.3, 12.], ["rock", -28000., -262., PI, 12.]]}
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; g.testing = true; var a := OS.get_cmdline_user_args(); var bad := 0
	var levels: Array = Array(a[1].split(",")) if a.size() > 1 else Power.LEVELS; var lands: Array = Array(a[2].split(",")).map(func(x): return int(x)) if a.size() > 2 else SPOT.keys()
	var s = g.FRESH.duplicate(true); s.step = 15; s.level = 20; s.weapon = 1; s.armour = 2; s.pos = [3.5, 20]; g.begin(s)
	var only := a[3] if a.size() > 3 else ""
	for l in lands:
		for lv in levels:
			g.cfg.gfx = lv; g.apply_gfx(); root.mesh_lod_threshold *= root.size.y / 1080. # a small window, but the same detail as on a phone
			for q in SPOT[l].filter(func(x): return only == "" or x[0] in only.split(",")):
				g.go_to(Vector3(q[1], 0, q[2]), q[3]); g.S.time = q[4]; g.life.n = 1. if q[4] > 20 else 0.; g.cam_pitch = .1
				var tris := 0; var draws := 0
				for turn_ in 4: # look all the way round and keep the worst
					g.cam_yaw = q[3] + turn_ * PI / 2; RenderingServer.render_loop_enabled = false # nothing to see yet; keep --fixed-fps 60
					for i in (70 if turn_ == 0 else 12): await physics_frame
					RenderingServer.render_loop_enabled = true; for i in 2: await process_frame
					await RenderingServer.frame_post_draw
					tris = maxi(tris, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); draws = maxi(draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
				var vm := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576; var L: Array = Power.LIMIT[lv]; var over := []
				if tris > L[0] * 1000: over.append("triangles")
				if draws > L[1]: over.append("draws")
				if vm > L[2]: over.append("memory")
				if over.size(): bad += 1
				print("BUDGET %d %-9s %-12s %5dk of %dk  %4d of %d draws  %4d of %d MB (tex %d buf %d)  ram %d MB %s" % [l, lv, q[0], tris / 1000, L[0], draws, L[1], vm, L[2], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576, OS.get_static_memory_usage() / 1048576, "OVER " + ", ".join(over) if over.size() else "ok"])
	print("BUDGET %d over the limit" % bad); quit(1 if bad else 0)
