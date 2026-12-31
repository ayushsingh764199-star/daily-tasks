extends SceneTree
## Pictures of a land beside the story. -- out land films|world|pages   (software OpenGL is enough)
var g; var out := ""; var n := 0
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func hold(k: int):
	RenderingServer.render_loop_enabled = false # needs --fixed-fps 60
	for i in k: await physics_frame
	RenderingServer.render_loop_enabled = true
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
func shot(t: String): root.get_texture().get_image().save_jpg("%s/w_%02d_%s.jpg" % [out, n, t], .9); n += 1; print("pic ", t)
func play(l: Array, t: String):
	Film.run(l, func(): pass); await process_frame
	for i in l.size():
		if g.film == null: break
		await hold(int(g.film.shots[i].t * 60 * .55)); await shot("%s%d" % [t, i]); if g.film: g.film.next()
	if g.film: g.film.skip()
	await hold(5)
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	g = current_scene; g.testing = true; var a := OS.get_cmdline_user_args(); out = a[0]; var i := int(a[1]); var b = Lands.book(i); var s = g.FRESH.duplicate(true); s.step = g.at("ch01_1"); s.level = 10; s.weapon = 0; s.armour = 1; s.temper = 4; s.time = 12.; s.pos = [0, 14]; g.begin(s)
	Wildland.open(i); g.go_to(Lands.GATE[i] + Vector3(0, 0, -20), PI); await hold(30)
	match a[2]:
		"films":
			await play(Lands.reel(i).arrive(), "arrive")
			for k in b.FILMS: await play(Lands.reel(i).film(k), k)
			for k in b.WHO: await play(Lands.reel(i).meet(k, Vector3(b.READY[k].at[0], 0, b.READY[k].at[1]), 0.), "meet_" + k)
		"world":
			var y := Lands.X[i] as float; g.S.sqd = [["m01"], ["n01"], ["k01"], ["i01"], ["p01"], ["y01"]][i - 9]
			for w in ([["eira", 2.8], ["icewraith", 2.6], ["salvor", 2.7], ["seal", 1.9], ["sigrid", 2.4], ["tor", 2.4], ["lumi", 2.4]] if i == 14 else [["sefu", 2.8], ["antelope", 3.2], ["giraffe", 6.4], ["lioness", 2.8], ["jackal", 2.2], ["stork", 2.0], ["jabari", 2.4], ["amara", 2.4], ["kito", 2.4], ["p00", 2.3], ["p01", 2.3], ["p02", 2.3], ["p03", 2.3], ["p04", 2.3], ["p05", 2.3], ["p06", 2.3], ["p07", 2.3]] if i == 13 else [["marisol", 2.6], ["wreckser", 2.4], ["reefer", 2.8], ["turtle", 1.6], ["gull", 1.1], ["jem", 2.3], ["neris", 2.3], ["odo", 2.3], ["leena", 2.3], ["i00", 2.3], ["i01", 2.3], ["i02", 2.3], ["i03", 2.3], ["i04", 2.3], ["i05", 2.3], ["i06", 2.3], ["i07", 2.3]] if i == 12 else [["ephraim", 2.6], ["orer", 2.5], ["geoscorp", 2.6], ["lizard", 1.2], ["vulture", 1.6], ["briony", 2.2], ["garrickm", 2.2], ["vela", 2.2], ["daven", 2.2], ["k00", 2.3], ["k01", 2.3], ["k02", 2.3], ["k03", 2.3], ["k04", 2.3], ["k05", 2.3], ["k06", 2.3], ["k07", 2.3]] if i == 11 else [["teague", 2.6], ["robin", 2.1], ["viner", 2.5], ["leopard", 1.9], ["monkey", 1.2], ["hornwasp", 1.9], ["tala", 2.2], ["jori", 2.2], ["mina", 2.2], ["j00", 2.3], ["j01", 2.3], ["j02", 2.3], ["j03", 2.3], ["j05", 2.3], ["j06", 2.3]] if i == 10 else [["osmund", 2.6], ["sporeling", 2.4], ["clicker", 2.4], ["fox", 1.6], ["myra", 2.2], ["pell", 2.2], ["neve", 2.2]]): # each of them close by, in the square
				g.go_to(Vector3(y + 6., 0, 56.), PI); await hold(4); var c := Node3D.new(); g.add_child(c); var ac := Actor.new(w[0], Color.WHITE, false); c.add_child(ac); var at_ := Vector3(y + 1., g.H(y + 1., 52.), 52.); c.position = at_; c.rotation.y = .5; if w[0] in ["clicker", "fox", "leopard", "monkey", "hornwasp", "geoscorp", "lizard", "vulture", "reefer", "turtle", "gull", "antelope", "giraffe", "lioness", "jackal", "stork", "seal"]: Beast.legs(ac, {"ph": 0., "g": 0.}, 0., .1)
				else: ac.play("w_stand")
				g.ui.hud.visible = false; g.P.visible = false; g.state = "film"; g.film = null; g.cine.position = at_ + Vector3(.5, 1.25 if w[1] > 2. else .7, w[1]); g.cine.look_at(at_ + Vector3(0, 1.0 if not w[0] in ["clicker", "fox", "leopard", "monkey", "hornwasp", "geoscorp", "lizard", "vulture", "reefer", "turtle", "gull", "antelope", "giraffe", "lioness", "jackal", "stork", "seal"] else .4, 0)); g.cine.priority = 60; g.state = "paused"; await hold(50); await shot(w[0]); g.cine.priority = 0; g.state = "play"; g.ui.hud.visible = true; g.P.visible = true; c.queue_free()
		"pages":
			for p in ["map", "side", "films", "inn"]: g.ui.inn = b.CFG.inn; g.ui.screen(p); await hold(20); await shot(p); g.ui.close_all(); g.state = "play"
			g.go_to(Vector3(b.CFG.door[0][1] - 2., 0, b.CFG.door[0][2] + 6.), PI); await hold(60); await shot("door"); g.S.time = 23.; g.life.n = 1.; await hold(60); await shot("door_night")
	quit()
