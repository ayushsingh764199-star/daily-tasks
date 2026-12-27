extends SceneTree
## Finds every house door in the built world and writes where it is: [x, y, z, yaw] in game/doors.json. Run after the world is rebuilt.
func _initialize():
	await process_frame; var d = JSON.parse_string(FileAccess.get_file_as_string("res://game/data.json")); var w = load("res://world/world.scn").instantiate(); root.add_child(w); var pts := PackedVector3Array()
	for m in w.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var mt = m.get_surface_override_material(i); if mt == null: mt = m.material_override; if mt == null: mt = m.mesh.surface_get_material(i)
			if (mt and "door" in mt.resource_path) or "door" in String(m.name):
				for v in m.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]: pts.append(m.global_transform * v)
	print("points ", pts.size()); var out := []; var bad := 0
	for p in d.places:
		if not p[0] in ["home", "chapel", "smith", "guard", "inn", "inn2"]: continue
		var yw: float = p[4] if p.size() > 4 else 0.; var f := Vector3(sin(yw), 0, cos(yw)); var c := Vector3(p[1], 0, p[3]) - f * 1.9; var lo := 1e9; var hi := -1e9; var out_ := -1e9; var s := 0.; var n := 0
		for v in pts:
			var q := Vector3(v.x - c.x, 0, v.z - c.z)
			if q.length() < .75: lo = minf(lo, v.y); hi = maxf(hi, v.y); out_ = maxf(out_, q.dot(f)); n += 1
		if n < 8 or absf(hi - lo - 2.12) > .1: bad += 1; print("no door at ", p, " ", n, " ", hi - lo); out.append([]); continue
		out.append([snappedf(c.x + f.x * out_, .001), snappedf(lo, .001), snappedf(c.z + f.z * out_, .001), snappedf(yw, .0001)])
	FileAccess.open("res://game/doors.json", FileAccess.WRITE).store_string(JSON.stringify(out)); print("doors ", out.size(), " missing ", bad); quit()
