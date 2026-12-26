extends Node3D
# godot res://tools/sheet.tscn -- out.png char anim,anim,...
func _ready():
	var a := OS.get_cmdline_user_args(); var list := a[2].split(","); var N := 6
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(.35, .38, .42); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(.8, .85, 1); e.environment.ambient_light_energy = .7; e.environment.tonemap_mode = Environment.TONE_MAPPER_ACES; add_child(e)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-45, 35, 0); l.light_energy = 1.6; l.shadow_enabled = true; add_child(l)
	var c := Camera3D.new(); add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = list.size() * 2.5; c.position = Vector3(N * 1.35 - 1.35, 3.0 - (list.size() - 1) * 1.25 , 20); c.far = 60; c.position.y = -(list.size() - 1) * 1.25 + 1.1
	for i in list.size():
		var fl := MeshInstance3D.new(); fl.mesh = BoxMesh.new(); fl.mesh.size = Vector3(N * 2.7, .02, 1.6); fl.position = Vector3(N * 1.35 - 1.35, -i * 2.5 - .01, 0); add_child(fl)
		for j in N:
			var k: Node3D = load("res://char/%s.scn" % a[1]).instantiate(); add_child(k); k.position = Vector3(j * 2.7, -i * 2.5, 0); k.rotation.y = .6; var p := AnimationPlayer.new(); k.add_child(p); p.root_node = NodePath(".."); p.add_animation_library("", load("res://anim/real.res") if list[i].substr(1, 1) == "_" and list[i][0] in "rphsc" else load("res://anim/people.res")); p.play(list[i]); p.seek(p.current_animation_length * j / N, true); p.pause(); if a.size() > 3: var w := BoneAttachment3D.new(); w.bone_name = "haR"; k.get_node("Skeleton3D").add_child(w); var wn: Node3D = load("res://char/%s.scn" % a[3]).instantiate(); wn.position = Vector3(.007, -.085, .034); w.add_child(wn)
			if j == 0: var t := Label3D.new(); t.text = list[i]; t.position = Vector3(-.9, .15 - i * 2.5, 1.2); t.font_size = 44; add_child(t)
	for i in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(a[0]); get_tree().quit()
