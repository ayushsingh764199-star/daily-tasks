extends SceneTree
## Makes a lighter copy of every land's buildings for phones that need it: the simplest shape that is close to the full one: _lite within 17 cm, _tiny within 60 cm.
## godot --headless --path . -s tools/build_lite.gd [-- land]
var NEAR := .17
func _initialize():
	for kind_ in [["_lite", .17], ["_tiny", .6]]:
		NEAR = kind_[1]; make(kind_[0])
	quit()
func make(tail: String):
	var only := OS.get_cmdline_user_args() # -- grove: only that land
	for p in ["res://world/world.scn", "res://world/valley/valley.scn", "res://world/caldera/caldera.scn", "res://world/under/under.scn", "res://world/desert/desert.scn", "res://world/swamp/swamp.scn", "res://world/frost/frost.scn", "res://world/waste/waste.scn", "res://world/exile/exile.scn", "res://world/grove/grove.scn", "res://world/jungle/jungle.scn", "res://world/badland/badland.scn", "res://world/atoll/atoll.scn", "res://world/savanna/savanna.scn", "res://world/seaice/seaice.scn"]:
		if only.size() and not Array(only).any(func(o): return p.ends_with("/%s.scn" % o)): continue
		var w: Node = load(p).instantiate(); var a := 0; var b := 0; var done := {}
		for m in w.find_children("*", "GeometryInstance3D", true, false):
			var me: Mesh = m.multimesh.mesh if m is MultiMeshInstance3D else m.mesh
			if not me is ArrayMesh: continue
			if not done.has(me): done[me] = slim(me)
			for i in me.get_surface_count(): a += tri(me, i); b += tri(done[me], i)
			if m is MultiMeshInstance3D: m.multimesh = m.multimesh.duplicate(); m.multimesh.mesh = done[me]
			else: m.mesh = done[me]
		var s := PackedScene.new(); s.pack(w); var to: String = p.replace(".scn", tail + ".scn"); print(to, " ", ResourceSaver.save(s, to, ResourceSaver.FLAG_COMPRESS), " ", a / 1000, "k -> ", b / 1000, "k")
func tri(m: Mesh, i: int) -> int: return (m.surface_get_array_index_len(i) if m.surface_get_array_index_len(i) else m.surface_get_array_len(i)) / 3
func slim(me: ArrayMesh) -> ArrayMesh:
	var im := ImporterMesh.new()
	for i in me.get_surface_count():
		var A := me.surface_get_arrays(i); var d := RenderingServer.mesh_get_surface(me.get_rid(), i); var ix: PackedInt32Array = A[Mesh.ARRAY_INDEX] if A[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(A[0].size()))
		for q in d.get("lods", []):
			if q.edge_length <= NEAR:
				var by: PackedByteArray = q.index_data; ix = PackedInt32Array(); var small: bool = d.vertex_count <= 65536; ix.resize(by.size() / (2 if small else 4))
				for k in ix.size(): ix[k] = by.decode_u16(k * 2) if small else by.decode_u32(k * 4)
		var to := {}; var old := PackedInt32Array() # keep only the corners that are still used
		for k in ix.size():
			var v := ix[k]
			if not to.has(v): to[v] = old.size(); old.append(v)
			ix[k] = to[v]
		var n: int = A[0].size()
		for t in Mesh.ARRAY_MAX:
			if A[t] == null or t == Mesh.ARRAY_INDEX: continue
			var w: int = A[t].size() / n; var o = A[t].duplicate(); o.resize(old.size() * w)
			for k in old.size():
				for j in w: o[k * w + j] = A[t][old[k] * w + j]
			A[t] = o
		A[Mesh.ARRAY_INDEX] = ix; im.add_surface(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, me.surface_get_material(i), me.surface_get_name(i), me.surface_get_format(i) & (Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES))
	im.generate_lods(60., 60., []); return im.get_mesh()
