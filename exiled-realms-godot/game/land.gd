class_name Land extends Node3D
## The open land. One flat square of ground is reused everywhere and lifted by the height picture; grass, trees and rocks near the hero
## are laid out a square at a time while he travels, so a very large place costs no more than a small one.
const N := 768
const OX := 384
const OZ := 512
const T := 32 # one ground square
const G := 16 # one square of plants
const W := 32 # one square of trees

static var maps := {} # heights of the first land (0) and of Cherry Blossom Valley (1)
const FAR := -2000. # the valley lies this far to the west, so the two lands never meet
var hh: PackedFloat32Array
var layers: PackedByteArray
var id := 0 # which of the lands this is
var ox := 384. # where this land begins
var dir := "res://world/"
var ground := []
var flat := []
var lo := PackedFloat32Array()
var hi := PackedFloat32Array()
var at := Vector2i(999, 999)
var tuft := []
var start := PackedInt32Array() # where each square of plants begins
var plants: PackedByteArray
var grass := {}
var pool := []
var jobs := {}
var done := []
var lock := Mutex.new()
var near_g := 13.
var woods := {}
var trees := {}
var kinds := []
var cell := Vector2i(999, 999)
var body: RID
var shapes := []
static func h(x: float, z: float) -> float:
	var v := 0 if x >= -900. else 1 if x > -3000. else 2 if x > -5000. else 3 if x > -7000. else 4 if x > -9000. else 5 if x > -11000. else 6 if x > -13000. else 7 if x > -15000. else 8 if x > -17000. else roundi(x / -2000.)
	var m: PackedFloat32Array = maps.get(v, maps[0])
	var a := clampf(x + OX - FAR * v, 0, N - 1.01)
	var b := clampf(z + OZ, 0, N - 1.01)
	var i := int(a)
	var k := int(b) * N + i
	var u := a - i
	return lerpf(lerpf(m[k], m[k + 1], u), lerpf(m[k + N], m[k + N + 1], u), b - int(b))
func open(data: Dictionary, back := false):
	name = ["Land", "Valley", "Caldera", "Under", "Desert", "Swamp", "Frost", "Waste", "Exile"][id] if id < 9 else "Wild"
	if id:
		ox = OX - FAR * id
		dir = Lands.DIR[id]
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var hi_: Image = load(dir + "heights.res")
	if not back:
		hh = hi_.get_data().to_float32_array()
		maps[id] = hh
	var wi: Image = load(dir + "layers.res")
	layers = wi.get_data()
	var ti: Image = load(dir + "tint.res")
	var tint := ImageTexture.create_from_image(ti)
	wi = wi.duplicate()
	wi.generate_mipmaps()
	ti = ti.duplicate()
	ti.generate_mipmaps()
	var ht := ImageTexture.create_from_image(hi_)
	var wt := ImageTexture.create_from_image(wi)
	var tt := ImageTexture.create_from_image(ti)
	var m := []
	for k in ["land", "land_far"]:
		var q: ShaderMaterial = load("res://mat/%s.tres" % k)
		q = q.duplicate()
		if Power.simple():
			q.shader = load("res://mat/land_light.gdshader")
		q.set_shader_parameter("org", Vector2(ox, OZ))
		q.set_shader_parameter("hm", ht)
		q.set_shader_parameter("wm", wt)
		q.set_shader_parameter("tm", tt)
		if id in [4, 11, 12, 13]: # sand instead of earth
			q.set_shader_parameter("a4", load("res://tex/sand_ah.png"))
			q.set_shader_parameter("n4", load("res://tex/sand_nr.png"))
		if id in [6, 14]: # snow
			q.set_shader_parameter("a4", load("res://tex/snow_ah.png"))
			q.set_shader_parameter("n4", load("res://tex/snow_nr.png"))
			q.set_shader_parameter("frost", 1.)
		if id in [7, 8]: # ash
			q.set_shader_parameter("a4", load("res://tex/ash_ah.png"))
			q.set_shader_parameter("n4", load("res://tex/ash_nr.png"))
			q.set_shader_parameter("frost", 1.)
		m.append(q)
	# the lowest and highest point of every square, so the phone can skip what is out of sight
	var n := N / T
	lo.resize(n * n)
	hi.resize(n * n)
	for j in n:
		for i in n:
			var a := 1e9
			var b := -1e9
			for y in range(0, T + 1, 4):
				for x in range(0, T + 1, 4):
					var v := hh[mini(j * T + y, N - 1) * N + mini(i * T + x, N - 1)]
					a = minf(a, v)
					b = maxf(b, v)
			lo[j * n + i] = a - 1.5
			hi[j * n + i] = b + 1.5
	for s in [1, 2, 4]:
		flat.append(sheet(T, s, 1.4))
	for i in 169:
		var mi := MeshInstance3D.new()
		mi.material_override = m[0]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		ground.append(mi)
	var wide := sheet(128, 8, 5.)
	for j in N / 128:
		for i in N / 128:
			var mi := MeshInstance3D.new()
			mi.mesh = wide
			mi.material_override = m[1]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.position = Vector3(i * 128 - ox, 0, j * 128 - OZ)
			mi.custom_aabb = AABB(Vector3(0, -16, 0), Vector3(128, 140, 128))
			add_child(mi)
	water(tint)
	walls(data)
	if not back:
		Walls.open(data, id)
	for l in 3:
		tuft.append(load("res://world/tuft%d.res" % l))
	plants = (load(dir + "plants.res") as Image).get_data()
	start.resize(2305)
	var k := 0
	for i in 2304:
		start[i] = k
		k += plants.decode_s32(i * 4)
	start[2304] = k
	forest(data)
func sheet(size: int, s: int, skirt: float) -> ArrayMesh:
	var n := size / s + 1
	var V := PackedVector3Array()
	var I := PackedInt32Array()
	for y in n:
		for x in n:
			V.append(Vector3(x * s, 0, y * s))
	for y in n - 1:
		for x in n - 1:
			var a := y * n + x
			I.append_array([a, a + 1, a + n, a + 1, a + n + 1, a + n])
	for e in 4: # short walls under the edges hide the seams
		for q in n:
			var x: int = [q, n - 1, n - 1 - q, 0][e]
			var y: int = [0, q, n - 1, n - 1 - q][e]
			V.append(Vector3(x * s, 0, y * s))
			V.append(Vector3(x * s, -skirt, y * s))
			if q:
				var b := V.size() - 4
				I.append_array([b, b + 1, b + 2, b + 1, b + 3, b + 2])
	var A := []
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = V
	A[Mesh.ARRAY_INDEX] = I
	var N_ := PackedVector3Array()
	N_.resize(V.size())
	N_.fill(Vector3.UP)
	A[Mesh.ARRAY_NORMAL] = N_
	var me := ArrayMesh.new()
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	return me
func water(tint: Texture2D):
	if id == 8: # there is no water there, only cloud
		return
	var m := ShaderMaterial.new()
	m.shader = load("res://mat/lava.gdshader" if id == 2 else "res://mat/water.gdshader")
	if id == 2:
		m.set_shader_parameter("st", load("res://tex/stain.png"))
	m.set_shader_parameter("n1", load("res://tex/rock_n.png"))
	if id == 3: # black water, with the light of the crystals in it
		m.set_shader_parameter("deep", Color("#0a1a34"))
		m.set_shader_parameter("shallow", Color("#3a6a86"))
	if id == 4: # clear green water over pale sand
		m.set_shader_parameter("deep", Color("#0c4a52"))
		m.set_shader_parameter("shallow", Color("#4fb0a0"))
	if id == 7: # water that has seen too much
		m.set_shader_parameter("deep", Color("#0c0e14"))
		m.set_shader_parameter("shallow", Color("#3a3c42"))
	if id == 6: # the Aune, half frozen
		m.set_shader_parameter("deep", Color("#0c2230"))
		m.set_shader_parameter("shallow", Color("#4a7a90"))
	if id == 14: # black, and very cold
		m.set_shader_parameter("deep", Color("#04121c"))
		m.set_shader_parameter("shallow", Color("#1e4e66"))
	if id == 13: # brown, and full of sky
		m.set_shader_parameter("deep", Color("#2a3a34"))
		m.set_shader_parameter("shallow", Color("#8a7a4a"))
	if id == 12: # clear as glass over pale sand
		m.set_shader_parameter("deep", Color("#0f6a8c"))
		m.set_shader_parameter("shallow", Color("#4fd0c4"))
	if id == 11: # it has brought half the hill with it
		m.set_shader_parameter("deep", Color("#26382e"))
		m.set_shader_parameter("shallow", Color("#7e8062"))
	if id == 10: # green, and brown underneath
		m.set_shader_parameter("deep", Color("#14241a"))
		m.set_shader_parameter("shallow", Color("#4e5a40"))
	if id == 9: # dark water with a violet light in it
		m.set_shader_parameter("deep", Color("#160f34"))
		m.set_shader_parameter("shallow", Color("#3a4f8a"))
	if id == 5: # black water with a green edge
		m.set_shader_parameter("deep", Color("#060d0c"))
		m.set_shader_parameter("shallow", Color("#2c3a24"))
	m.set_shader_parameter("tm", tint)
	m.set_shader_parameter("org", Vector2(ox, OZ))
	const C := 8
	const B := 128
	for by in N / B:
		for bx in N / B:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var any := false
			for y in B / C:
				for x in B / C:
					var low := 9.
					for j in range(0, C + 1, 2):
						for i in range(0, C + 1, 2):
							low = minf(low, hh[mini(by * B + y * C + j, N - 1) * N + mini(bx * B + x * C + i, N - 1)])
					if low > -.5:
						continue
					any = true
					var p := Vector3(bx * B + x * C - ox, -.55, by * B + y * C - OZ)
					for q in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
						st.set_normal(Vector3.UP)
						st.set_tangent(Plane(1, 0, 0, 1))
						st.set_uv(Vector2(q[0], q[1]))
						st.add_vertex(p + Vector3(q[0] * C, 0, q[1] * C))
			if any:
				var mi := MeshInstance3D.new()
				mi.mesh = st.commit()
				mi.material_override = m
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.set_meta("water", 1)
				add_child(mi)
## Ground, walls and trunks to bump into, made straight in the physics server: four thousand of them would be slow as nodes.
func walls(data: Dictionary):
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var hs := HeightMapShape3D.new()
	hs.map_width = N
	hs.map_depth = N
	hs.map_data = hh
	cs.shape = hs
	sb.position = Vector3(N / 2 - .5 - ox, 0, N / 2 - .5 - OZ)
	sb.add_child(cs)
	add_child(sb)
	var round_ := {}
	var S := PhysicsServer3D
	var bodies := {} # one body for each large square keeps every search short
	for s in data.solids:
		if absf(s[0] + ox - OX) > 372:
			continue
		var key := Vector2i(floori(s[0] / 48.), floori(s[1] / 48.))
		if not bodies.has(key):
			var b := S.body_create()
			S.body_set_mode(b, S.BODY_MODE_STATIC)
			S.body_set_space(b, get_world_3d().space)
			S.body_set_collision_layer(b, 2)
			S.body_set_collision_mask(b, 0)
			bodies[key] = b
			shapes.append(b)
		var y := h(s[0], s[1])
		if s[2] > 0:
			var r := maxf(.1, snappedf(s[2], .1))
			if not round_.has(r):
				var c := S.cylinder_shape_create()
				S.shape_set_data(c, {"radius": r, "height": 6.})
				round_[r] = c
				shapes.append(c)
			S.body_add_shape(bodies[key], round_[r], Transform3D(Basis(), Vector3(s[0], y + 2.4, s[1])))
		else:
			var c := S.box_shape_create()
			S.shape_set_data(c, Vector3(s[3], 3.6, s[4]))
			shapes.append(c)
			S.body_add_shape(bodies[key], c, Transform3D(Basis(Vector3.UP, atan2(s[6], s[5])), Vector3(s[0], y + 3, s[1])))
## Give the memory back while the hero is in another land. Only the heights stay.
func shed():
	_exit_tree()
	for l in [ground, flat, tuft, pool, kinds, done]:
		l.clear()
	for d in [grass, woods, trees, jobs]:
		d.clear()
	plants = PackedByteArray()
	layers = PackedByteArray()
	at = Vector2i(999, 999)
	cell = at
	last = Vector3.INF
	for c in get_children():
		c.free()
func _exit_tree():
	for t in jobs.values():
		WorkerThreadPool.wait_for_task_completion(t)
	for s in shapes:
		PhysicsServer3D.free_rid(s)
	shapes = []
## Trees: the real ones within 66 metres, a painted picture of each one beyond that.
func forest(data: Dictionary):
	for k in ["frost/tree_f0", "frost/tree_f1", "frost/tree_f2"] if id == 14 else ["savanna/tree_p0", "savanna/tree_p1", "savanna/tree_p2"] if id == 13 else ["atoll/tree_i0", "atoll/tree_i1", "atoll/tree_i2"] if id == 12 else ["badland/tree_k0", "badland/tree_k1", "badland/tree_k2"] if id == 11 else ["jungle/tree_j0", "jungle/tree_j1", "jungle/tree_j2"] if id == 10 else ["grove/tree_g0", "grove/tree_g1", "grove/tree_g2"] if id == 9 else ["waste/tree_a0", "waste/tree_a1", "waste/tree_a2"] if id >= 7 else ["frost/tree_f0", "frost/tree_f1", "frost/tree_f2"] if id in [6, 14] else ["swamp/tree_w0", "swamp/tree_w1", "swamp/tree_w2"] if id == 5 else ["desert/tree_s0", "desert/tree_s1", "desert/tree_s2"] if id == 4 else ["under/tree_u0", "under/tree_u1", "under/tree_u2"] if id == 3 else ["caldera/tree_c0", "caldera/tree_c1", "caldera/tree_c2"] if id == 2 else ["valley/tree_b0", "valley/tree_b1", "valley/tree_b2", "tree_g0", "tree_g1", "tree_d0", "tree_d2", "tree_d4"] if id == 1 else ["tree_g0", "tree_g1", "tree_g2", "tree_d0", "tree_d1", "tree_d2", "tree_d3", "tree_d4"]:
		kinds.append([load("res://world/%s_trunk.res" % k), load("res://world/%s_leaves.res" % k)])
	var m := ShaderMaterial.new()
	m.shader = load("res://mat/fartree.gdshader")
	m.set_shader_parameter("tex", load("res://tex/fartrees%s.png" % (["", "_v", "_c", "_u", "_s", "_w", "_f", "_a", "_a", "_g", "_j", "_k", "_i", "_p", "_f"][id])))
	if id == 9: # they give light, far away too
		m.set_shader_parameter("glow", .45)
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	q.center_offset = Vector3(0, .5, 0)
	q.material = m
	var far := {}
	for t in data.trees:
		var a := Vector2i(floori(t[1] / W), floori(t[3] / W))
		if not trees.has(a):
			trees[a] = []
		trees[a].append(t)
		var b := Vector2i(floori(t[1] / 128.), floori(t[3] / 128.))
		if not far.has(b):
			far[b] = []
		far[b].append(t)
	for b in far:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = q
		mm.instance_count = far[b].size()
		for i in far[b].size():
			var t: Array = far[b][i]
			mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * t[5]), Vector3(t[1], t[2], t[3])))
			mm.set_instance_custom_data(i, Color(t[0], fmod(t[4], 1.), data.treesize[int(t[0])], fmod(t[4] * 7., 1.)))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("wood", 1)
		mi.custom_aabb = AABB(Vector3(b.x * 128 - 8, -5, b.y * 128 - 8), Vector3(144, 110, 144))
		add_child(mi)
	var rock: Mesh = load("res://world/rock.res")
	var rk := {}
	for t in data.rocks:
		var b := Vector2i(floori(t[0] / 64.), floori(t[2] / 64.))
		if not rk.has(b):
			rk[b] = []
		rk[b].append(Transform3D(Basis(Vector3.UP, t[3]).scaled(Vector3.ONE * t[4]), Vector3(t[0], t[1], t[2])))
	for b in rk:
		var mi := many(rock, rk[b])
		mi.visibility_range_end = 170
		add_child(mi)
func many(mesh: Mesh, xf: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	return mi
## Called every frame with the place the camera is. all = lay everything out at once, for the start and for films.
var last := Vector3.INF
func follow(p: Vector3, all := false):
	if ground.is_empty():
		return
	if last.distance_to(p) > 24:
		all = true
	last = p
	RenderingServer.global_shader_parameter_set("eye", p)
	RenderingServer.global_shader_parameter_set("crown", crown_())
	var c := Vector2i(floori((p.x + ox) / 8), floori((p.z + OZ) / 8))
	if c != at:
		at = c
		tiles(p)
		stand(p, all)
	mow(p, all)
func tiles(p: Vector3):
	var n := N / T
	var ci := floori((p.x + ox) / T)
	var cj := floori((p.z + OZ) / T)
	var k := 0
	var near_: float = 1. if Power.now().far > .7 else .4
	for dj in range(-6, 7):
		for di in range(-6, 7):
			var mi: MeshInstance3D = ground[k]
			k += 1
			var i := ci + di
			var j := cj + dj
			var x := i * T - ox
			var z := j * T - OZ
			var d := Vector2(clampf(p.x, x, x + T) - p.x, clampf(p.z, z, z + T) - p.z).length()
			if i < 0 or j < 0 or i >= n or j >= n or d > 172:
				mi.visible = false
				continue
			mi.visible = true
			mi.position = Vector3(x, 0, z)
			mi.mesh = flat[0 if d < 42 * near_ else 1 if d < 90 * near_ else 2]
			var a := lo[j * n + i]
			mi.custom_aabb = AABB(Vector3(0, a, 0), Vector3(T, hi[j * n + i] - a, T))
func crown_() -> float: # cherry crowns are heavier
	return Power.crown * .8 if id == 1 else Power.crown
func stand(p: Vector3, _all: bool):
	var want := {}
	var R := crown_() + 8.
	for j in range(floori((p.z - R) / W), floori((p.z + R) / W) + 1):
		for i in range(floori((p.x - R) / W), floori((p.x + R) / W) + 1):
			var c := Vector2i(i, j)
			if trees.has(c) and Vector2(clampf(p.x, i * W, i * W + W) - p.x, clampf(p.z, j * W, j * W + W) - p.z).length() < R:
				want[c] = 1
	for c in woods.keys():
		if not want.has(c):
			woods[c].queue_free()
			woods.erase(c)
	for c in want:
		if woods.has(c):
			continue
		var g := Node3D.new()
		var by := {}
		for t in trees[c]:
			var k := int(t[0])
			if not by.has(k):
				by[k] = []
			by[k].append(Transform3D(Basis(Vector3.UP, t[4]).scaled(Vector3.ONE * t[5]), Vector3(t[1], t[2], t[3])))
		for k in by:
			for m in kinds[k]:
				var mi := many(m, by[k])
				if Power.lite and Power.now().far < .7: # only the big shadows on simple phones
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				g.add_child(mi)
		add_child(g)
		woods[c] = g
func mow(p: Vector3, all: bool):
	var R := near_g * 3.8
	var c := Vector2i(floori((p.x + ox) / G), floori((p.z + OZ) / G))
	lock.lock()
	var fin := done
	done = []
	lock.unlock()
	for f in fin:
		plant(f[0], f[1])
	if c != cell or all:
		cell = c
		for k in grass.keys():
			if centre(k).distance_to(Vector2(p.x, p.z)) > R + 20:
				pool.append(grass[k])
				grass[k].visible = false
				grass.erase(k)
		var r := ceili(R / G) + 1
		for j in range(c.y - r, c.y + r + 1):
			for i in range(c.x - r, c.x + r + 1):
				var k := Vector2i(i, j)
				if i < 0 or j < 0 or i > 47 or j > 47 or grass.has(k) or jobs.has(k) or start[j * 48 + i] == start[j * 48 + i + 1] or centre(k).distance_to(Vector2(p.x, p.z)) > R + 10:
					continue
				if all:
					plant(k, grow(k))
				else:
					jobs[k] = WorkerThreadPool.add_task(func(): var b := grow(k); lock.lock(); done.append([k, b]); lock.unlock())
	for k in grass: # nearer squares get finer plants
		var d := centre(k).distance_to(Vector2(p.x, p.z))
		var g: MultiMeshInstance3D = grass[k]
		var l := 0 if d < near_g + 6 else 1 if d < near_g * 2 + 4 else 2
		if g.get_meta("l") != l:
			g.set_meta("l", l)
			g.multimesh.mesh = tuft[l]
			g.multimesh.visible_instance_count = -1 if l < 2 else g.multimesh.instance_count / 2
		g.visible = d < R + 6
func centre(k: Vector2i) -> Vector2:
	return Vector2(k.x * G + G / 2 - ox, k.y * G + G / 2 - OZ)
func plant(k: Vector2i, b: PackedFloat32Array):
	if jobs.has(k):
		WorkerThreadPool.wait_for_task_completion(jobs[k])
		jobs.erase(k)
	if grass.has(k):
		return
	var g: MultiMeshInstance3D
	if pool.is_empty():
		g = MultiMeshInstance3D.new()
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(g)
	else:
		g = pool.pop_back()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = tuft[2]
	mm.instance_count = b.size() / 16
	mm.buffer = b
	g.multimesh = mm
	var q := centre(k)
	g.position = Vector3(q.x, 0, q.y)
	g.set_meta("l", 9)
	g.visible = false
	grass[k] = g
## Unpack one square of plants. Runs away from the main thread.
func grow(k: Vector2i) -> PackedFloat32Array:
	var a := start[k.y * 48 + k.x]
	var n := start[k.y * 48 + k.x + 1] - a
	var o := PackedFloat32Array()
	o.resize(n * 16)
	var x0 := float(k.x * G - ox)
	var z0 := float(k.y * G - OZ)
	for i in n:
		var p := 9216 + (a + i) * 8
		var x := plants[p] / 15.9375
		var z := plants[p + 1] / 15.9375
		var r := plants[p + 2] * .02464
		var s := plants[p + 3] * .0066667
		var sy := s * (.82 + plants[p + 4] * .00149)
		var kd := plants[p + 5]
		var br := .7 + plants[p + 6] * .00196
		var w := plants[p + 7] / 255.
		var c := cos(r) * s
		var q := sin(r) * s
		var e := i * 16
		o[e] = c
		o[e + 2] = q
		o[e + 3] = x - 8.
		o[e + 5] = sy
		o[e + 7] = h(x0 + x, z0 + z) - .03
		o[e + 8] = -q
		o[e + 10] = c
		o[e + 11] = z - 8.
		var dark := kd > 7 and kd != 15
		o[e + 12] = br * (1. + .12 * w) * (.62 if dark else 1.)
		o[e + 13] = br * (1. + .02 * w) * (.70 if dark else 1.)
		o[e + 14] = br * (1. - .26 * w) * (.62 if dark else 1.)
		o[e + 15] = ((kd & 7) + .3) / 8.
	return o
