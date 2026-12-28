extends Node3D
## Photographs every kind of tree once, for the picture that stands in for it far away. Writes tex/fartrees.png and prints the size of each.
func _ready():
	var out := Image.create_empty(2048, 1024, false, Image.FORMAT_RGBA8); var i := 0; RenderingServer.global_shader_parameter_set("eye", Vector3.ZERO); RenderingServer.global_shader_parameter_set("wind", 0.); var sizes := []
	for k in ["desert/tree_s0", "desert/tree_s1", "desert/tree_s2"] if "desert" in OS.get_cmdline_user_args() else ["under/tree_u0", "under/tree_u1", "under/tree_u2"] if "under" in OS.get_cmdline_user_args() else ["caldera/tree_c0", "caldera/tree_c1", "caldera/tree_c2"] if "caldera" in OS.get_cmdline_user_args() else ["valley/tree_b0", "valley/tree_b1", "valley/tree_b2", "tree_g0", "tree_g1", "tree_d0", "tree_d2", "tree_d4"] if "valley" in OS.get_cmdline_user_args() else ["tree_g0", "tree_g1", "tree_g2", "tree_d0", "tree_d1", "tree_d2", "tree_d3", "tree_d4"]:
		var v := SubViewport.new(); v.size = Vector2i(1024, 1024); v.transparent_bg = true; v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v); var box := AABB()
		for p in ["trunk", "leaves"]:
			var mi := MeshInstance3D.new(); mi.mesh = load("res://world/%s_%s.res" % [k, p]); v.add_child(mi); box = box.merge(mi.mesh.get_aabb())
		var s := maxf(box.end.y, 2. * maxf(maxf(box.end.x, -box.position.x), maxf(box.end.z, -box.position.z)) * .92); sizes.append(snappedf(s, .01)); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = s; c.near = .1; c.far = 100; c.position = Vector3(0, s / 2, 40); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 1.05; c.environment = e; v.add_child(c); c.make_current()
		var l := DirectionalLight3D.new(); l.rotation = Vector3(-.9, .5, 0); l.light_energy = .35; v.add_child(l)
		for q in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); im.resize(512, 512, Image.INTERPOLATE_LANCZOS); im.fix_alpha_edges(); out.blit_rect(im, Rect2i(0, 0, 512, 512), Vector2i(i % 4, i / 4) * 512); i += 1; v.queue_free()
	out.save_png("res://tex/fartrees_s.png" if "desert" in OS.get_cmdline_user_args() else "res://tex/fartrees_u.png" if "under" in OS.get_cmdline_user_args() else "res://tex/fartrees_c.png" if "caldera" in OS.get_cmdline_user_args() else "res://tex/fartrees_v.png" if "valley" in OS.get_cmdline_user_args() else "res://tex/fartrees.png"); print("sizes ", sizes); get_tree().quit()
