extends SceneTree
## Pictures of the start screen. -- --test prefix seconds...
func _initialize(): change_scene_to_file("res://main.tscn"); go()
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var a := OS.get_cmdline_user_args(); var t := 0.
	for w in a.slice(2):
		while t < float(w): await process_frame; t += .1
		current_scene.ui.title_film.queue_redraw(); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s_%s.png" % [a[1], w]); print("pic ", w)
	quit()
