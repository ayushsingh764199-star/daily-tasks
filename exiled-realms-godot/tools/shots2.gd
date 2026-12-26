extends SceneTree
## Pictures out in the open land. -- --test prefix name:x,z,yaw,step,time[,mount] ...
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; var a := OS.get_cmdline_user_args(); g.testing = true; var s = g.FRESH.duplicate(true); s.step = 15; s.level = 12; s.weapon = 1; s.armour = 2; s.realm = 3; s.horse = false; s.gold = 840; s.dia = 6; s.lit = [0, 1, 2]; s.found = ["fold", "keep"]; s.hides = {"wolf": 9, "boar": 5, "deer": 4, "bone": 6, "moon": 3}; s.trophies = ["greyjaw"]; s.charms = ["bell", "honey", "medal"]; s.worn = ["bell"]; s.sq = {"g01": {"i": 1, "got": []}, "g05": {"i": 0, "got": []}}; s.track = "g01"; g.begin(s)
	for w in a.slice(2):
		if w.begins_with("!"):
			var k := w.substr(1); if g.deep == null: g.go_to(Vector3(0, 0, 15)); for i in 10: await physics_frame
			match k:
				"fish": g.go_to(Vector3(172, 0, 88), 1.57); g.S.time = 17.; for i in 20: await physics_frame
				"wolves": g.S.time = 10.; g.life.n = 0.; g.go_to(Vector3(-108, 0, 80), .0)
			if k in ["herd", "wright", "loot"] or Hunts.LIST.has(k):
				match k:
					"herd": g.go_to(Vector3(-160, 0, 100), .4); g.S.time = 23.; g.life.n = 1.; g.wilds.raise_herd(Vector2(-157.5, 106)); for i in 50: await physics_frame
					"wright": g.wilds.clear(); g.go_to(Vector3(-160, 0, 100), .4); g.S.time = 23.; g.life.n = 1.; g.wilds.lone(Vector2(-158, 105)); g.legend.awake = true; for i in 40: await physics_frame
					"greyjaw", "goldhorn", "cinderback", "mossback", "palehart", "nightmother", "drowned": var q = Hunts.LIST[k]; g.S.time = 12. if k == "goldhorn" else 23.; g.life.n = 0. if k == "goldhorn" else 1.; g.go_to(Vector3(q.at[0], 0, q.at[1] - 6), .1); var f = Hunts.new().from_list(k); f.position.z += 0; f.yaw = 2.4; g.add_child(f); g.legend = f; f.awake = true; f.cool = 9; for i in 30: await physics_frame
					"loot": g.wilds.clear(); g.go_to(Vector3(-160, 0, 100), .4); g.S.time = 15.; g.life.n = 0.; for i in 20: await physics_frame
			elif k.begins_with("side"): Guide.tab = int(k.get_slice("=", 1)) if "=" in k else 0; g.ui.screen("side")
			else: match k:
				"fish": g.ui.fish_start(func(_f): pass); g.ui.fishing.t = 0; for i in 3: await process_frame
				"wolves": for i in 60: await physics_frame
				"girl":
					for i in 6: var ac = Actor.new("f%02d" % (1 + i * 2), Color.WHITE, false); g.add_child(ac); ac.position = Vector3(-1.6 + i * .65, g.H(-1.6 + i * .65, 12.), 12.); ac.play("w_stand")
				"offer": var f = g.quests.person("Orla Vance"); f.inside = false; g.P.position = f.position + Vector3(1.6, 0, .6); g.ui.meet(f); await process_frame; g.ui.press_first("Can I help?"); for i in 160: await physics_frame
				"photo": g.go_to(Vector3(-190, 0, 172), PI); g.S.time = 18.4; for i in 20: await physics_frame
				"deep": var v = Veil.new(); g.add_child(v); v.enter(5); for i in 170: await physics_frame
				"power": g.deep.offer = [Veil.POWERS[0], Veil.POWERS[3], Veil.POWERS[8]]; g.ui.screen("power")
				"stone": g.ui.stone = 0; g.ui.screen("stone")
				_: Pages.filter = int(k.get_slice("=", 1)) if "=" in k else 0; g.ui.screen(k.get_slice("=", 0))
			if k == "girl": g.ui.hud.visible = false; g.P.visible = false; g.cine.position = Vector3(0, g.H(0, 14) + 1.6, 14.3); g.cine.look_at(Vector3(0, g.H(0, 12) + 1.45, 12)); g.cine.priority = 40; for i in 90: await physics_frame
			if k == "fish": g.ui.fish_tap(); for i in 12: await process_frame
			if k == "wolves": g.P.attack(); for i in 12: await physics_frame
			if k == "loot": for w2 in ["c:tooth", "g:30", "f:wolf:2", "p:1", "o:1", "l:greyjaw"]: g.spoils.put(w2, g.P.position + Vector3(2, 0, 5)) 
			if k == "loot": g.ui.got("12 gold", "coin"); g.ui.got("Wolf pelt ×2", "hide"); for i in 36: await physics_frame
			if k == "photo": g.ui.photo_start(); g.ui.photo.r = 3.2; for i in 40: await process_frame
			for i in 5: await process_frame
			await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s_%s.png" % [a[1], k]); print("pic ", k); if g.state in ["paused"]: g.ui.shut()
			if g.state == "fish": g.ui.fish_end()
			if g.state == "photo": g.ui.photo_end()
			if g.state == "talk": g.ui.talk_done()
			g.state = "play"; continue
		var n := w.get_slice(":", 0); var p := w.get_slice(":", 1).split_floats(","); g.S.time = p[4]; g.life.n = 1. if p[4] > 20 or p[4] < 5 else 0.; g.go_to(Vector3(p[0], 0, p[1]), p[2]); g.S.time = p[4]; g.P.a.rotation.y = p[2]; g.cam_yaw = p[2] + (p[6] if p.size() > 6 else 0.); g.cam_pitch = .10
		if p.size() > 5 and p[5] > 0: g.horse.position = g.P.position; g.horse.yaw = p[2]; g.P.ride(g.horse); g.P.inp = Vector2(0, 1)
		for i in 50: await physics_frame
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s_%s.png" % [a[1], n]); print("pic ", n, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); g.P.inp = Vector2.ZERO
	quit()
