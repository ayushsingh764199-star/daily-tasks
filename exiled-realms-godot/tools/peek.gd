extends Node3D
# godot res://tools/peek.tscn -- out.png x,y,z,lx,ly,lz ...
func _ready():
	var a := OS.get_cmdline_user_args(); var ww = load("res://world/world.scn").instantiate(); add_child(ww)
	for x in OS.get_environment("HIDE").split(",", false): ww.get_node(x).free()
	var e := WorldEnvironment.new(); e.environment = Environment.new(); var E_ := e.environment; E_.background_mode = Environment.BG_SKY; E_.sky = Sky.new(); var sm := ShaderMaterial.new(); sm.shader = load("res://mat/sky.gdshader"); E_.sky.sky_material = sm; E_.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; E_.ambient_light_energy = 1.0; E_.tonemap_mode = Environment.TONE_MAPPER_ACES; E_.tonemap_white = 6; E_.glow_enabled = true; E_.fog_enabled = true; E_.fog_density = .004; E_.fog_light_color = Color("#dcd3bf"); add_child(e)
	var l := DirectionalLight3D.new(); add_child(l); l.look_at_from_position(Vector3(-.70, .44, -.40) * 10, Vector3.ZERO); l.light_color = Color("#ffcf94"); l.light_energy = 2.2; l.shadow_enabled = true; l.directional_shadow_max_distance = 70; l.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	var c := Camera3D.new(); add_child(c); c.fov = 50; c.make_current()
	if OS.has_environment("NOT"): get_tree().create_timer(.1)
	var T := Terrain3D.new(); T.name = "Land"; T.set_camera(c); T.material = load("res://world/land_material.tres"); T.assets = load("res://world/land_assets.tres"); T.data_directory = "res://world/land"; T.instancer.set("mode", 0 if OS.has_environment("NOI") else 1)
	if OS.has_environment("SHD"): T.material.shader_override_enabled = true; T.material.shader_override = load("res://" + OS.get_environment("SHD"))
	if not OS.has_environment("NOT"): add_child(T)
	if not OS.has_environment("NOT"): print(T.data.get_region_count(), " h ", T.data.get_height(Vector3(0, 0, 10)))
	for i in range(1, a.size()):
		var v := a[i].split_floats(","); c.position = Vector3(v[0], v[1], v[2]); c.look_at(Vector3(v[3], v[4], v[5]))
		for k in 8: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s%d.png" % [a[0], i]); print(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), " tris ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " calls")
	get_tree().quit()
