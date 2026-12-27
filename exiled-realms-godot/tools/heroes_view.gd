extends SceneTree
## All heroes side by side with their weapons. -- out.png tier yaw motion time [names] [zoom]
const L := {"draven": [["haR", "nighthooks%dr"], ["haL", "nighthooks%dl"]], "ragnar": [["haR", "worldheart%dr"], ["haL", "worldheart%dl"]], "azrael": [["chest", "aether%d"]], "seraphina": [["haR", "verdict%d"]], "lyra": [["haL", "thornheart%d"]], "ravenna": [["chest", "souleater%d"]], "celestia": [["haR", "dawnbinders%dr"], ["haL", "dawnbinders%dl"]]}
const S := {"draven": 1.02, "ragnar": 1.16, "azrael": 1.02, "seraphina": .99, "lyra": .955, "ravenna": .975, "celestia": .965, "kael2": 1.075}
func _initialize(): go()
func go():
	var a := OS.get_cmdline_user_args(); var w := Node3D.new(); root.add_child(w); RenderingServer.global_shader_parameter_set("fill", .25)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(.20, .21, .24); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(.8, .85, 1); e.environment.ambient_light_energy = .65; e.environment.glow_enabled = true; w.add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-38, 35, 0); s.light_energy = 1.25; e.environment.tonemap_mode = Environment.TONE_MAPPER_ACES; e.environment.tonemap_white = 6.; w.add_child(s)
	var names: Array = a[5].split(",") if a.size() > 5 and a[5] != "" else ["draven", "ragnar", "azrael", "kael2", "seraphina", "lyra", "ravenna", "celestia"]
	var z := float(a[6]) if a.size() > 6 else 3.1
	var c := Camera3D.new(); w.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = z; c.position = Vector3((names.size() - 1) * .575, z * .43 if z > 1.5 else 1.55, 9); c.near = .1
	for i in names.size():
		var k := Actor.new(names[i]); w.add_child(k); k.scale = Vector3.ONE * S.get(names[i], 1.); k.position.x = i * 1.15; k.rotation.y = float(a[2])
		for q in L.get(names[i], []):
			var n: Node3D = load("res://char/%s.scn" % (q[1] % int(a[1]))).instantiate(); n.position = Vector3(.36, .10, .22) if q[1] == "aether%d" else Vector3(-.42, .22, .05) if q[1] == "souleater%d" else Vector3((-1. if q[0] == "haL" else 1.) * .008, -.085, .034) if q[1][0] != "w" and q[1][0] != "d" else Vector3.ZERO; k.hold(q[0], n)
		k.play(a[3], 0); k.ap.seek(float(a[4]), true); k.ap.speed_scale = 0; k.flow.queue_free()
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[0]); quit()
