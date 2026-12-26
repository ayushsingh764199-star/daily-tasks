extends SceneTree
## Pictures of the new things: a talk at home, the friends page, a villain with an open mouth, the hero at rest.
func _initialize(): change_scene_to_file("res://main.tscn"); go()
var P0 := ""
func snap(n: String): await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s%s.jpg" % [P0, n], .9)
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; P0 = OS.get_cmdline_user_args()[1]; g.testing = true; var s = g.FRESH.duplicate(true); s.step = g.at("ch01_1"); s.level = 9; s.weapon = 1; s.armour = 1; s.time = 13.; s.pos = [2, 20]; g.begin(s)
	for i in 70: await physics_frame
	await snap("rest")
	g.go_in(24); for i in 10: await physics_frame
	var f = g.home.folk[0]; g.P.position = f.position + Vector3(1.2, 0, .8); g.ui.meet(f); for i in 100: await physics_frame
	await snap("home"); g.ui.press_first("About Orsa"); for i in 70: await physics_frame
	await snap("about"); g.ui.talk_done(); g.leave_home(); g.ui.screen("friends"); for i in 20: await process_frame
	await snap("friends"); g.ui.close(); g.state = "play"
	for k in [["garrick", 0.], ["orsa", 0.], ["aldric", 0.]]:
		var a := Actor.new(k[0]); g.add_child(a); a.position = Vector3(2, g.H(2, 26), 26); a.play("w_stand", 0); a.scale = Vector3.ONE; g.P.visible = false; for i in 20: await physics_frame
		Voice.speak(a, Words.full(k[0]), Words.BARK[k[0]].taunt[0]); a.mouth.set_process(false); a.mouth.open = .95; a.mouth.show_(); g.state = "talk"; g.mate = null; g.cine.priority = 30; g.cine.tween_resource.duration = .01
		for i in 12: g.cine.position = a.position + Vector3(.42, 1.60, .92); g.cine.look_at(a.position + Vector3(0, 1.56, 0)); await process_frame
		await snap("m_" + k[0]); a.queue_free()
	quit()
