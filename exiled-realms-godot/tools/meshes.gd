extends SceneTree
## Lists the heaviest meshes of a land: triangles, levels of detail, surfaces, range. -- path
func _initialize():
	var w: Node = load(OS.get_cmdline_user_args()[0]).instantiate(); var l := []; var tot := 0; var sf := 0
	for m in w.find_children("*", "GeometryInstance3D", true, false):
		var me: Mesh = m.multimesh.mesh if m is MultiMeshInstance3D else m.mesh; var k: int = m.multimesh.instance_count if m is MultiMeshInstance3D else 1
		var t := 0; var lods := ""
		for i in me.get_surface_count():
			t += (me.surface_get_array_index_len(i) if me.surface_get_array_index_len(i) else me.surface_get_array_len(i)) / 3
			sf += 1
			if me is ArrayMesh: var d := RenderingServer.mesh_get_surface(me.get_rid(), i); lods += "/".join(d.get("lods", []).map(func(q): return "%d@%.2f" % [q.index_data.size() / (2 if d.vertex_count <= 65536 else 4) / 3, q.edge_length])) + " "
		l.append([t * k, m.name, k, me.get_surface_count(), m.visibility_range_end, m.get_aabb().size.round(), m.cast_shadow, lods]); tot += t * k
	l.sort_custom(func(a, b): return a[0] > b[0]); print(l.size(), " nodes ", tot / 1000, "k ", sf, " surfaces")
	for q in l.slice(0, 32): print(q)
	quit()
