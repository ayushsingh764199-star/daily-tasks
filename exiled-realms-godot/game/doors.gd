class_name Doors extends Node3D
## Every house you can go into has the same sign: a painted door with iron bands and two burning lanterns. No lanterns = nobody opens.
## The name of the house appears over the door when you come near.
const PAINT := Color("#1b3b38")
var list := [] # [x, y, z, yaw] in the order of Life.homes
var tag: Label3D
var wood_: Material
var fire_: Material
var halo_: Material
## The doors of a land that is opened later.
func more(l: Array):
	var n := list.size()
	list.append_array(l)
	many(leaf(), wood_, 70., n)
	many(flames(), fire_, 110., n)
	many(glows(), halo_, 60., n)
var near_ := -1
var t := 0.
func _ready():
	name = "Doors"
	list = JSON.parse_string(FileAccess.get_file_as_string("res://game/doors.json"))
	var wood := StandardMaterial3D.new()
	wood.vertex_color_use_as_albedo = true
	wood.vertex_color_is_srgb = true
	wood.roughness = .78
	wood_ = wood
	many(leaf(), wood, 70.)
	var fire := StandardMaterial3D.new()
	fire.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fire.albedo_color = Color(2.2, 1.35, .5)
	fire_ = fire
	many(flames(), fire, 110.)
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(.5, .5)
	g.fill_to = Vector2(1, .5)
	g.gradient = Gradient.new()
	g.gradient.colors = [Color(1, 1, 1, 1), Color(1, 1, 1, 0)]
	var halo := StandardMaterial3D.new()
	halo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	halo.albedo_texture = g
	halo.albedo_color = Color(.95, .5, .16, .55)
	halo.disable_fog = true
	halo_ = halo
	many(glows(), halo, 60.)
	tag = Label3D.new()
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 40
	tag.outline_size = 12
	tag.pixel_size = .0042
	tag.modulate = Color("#ffd48a")
	tag.visible = false
	add_child(tag)
func at(i: int) -> Transform3D:
	var d: Array = list[i]
	return Transform3D(Basis(Vector3.UP, d[3]), Vector3(d[0], d[1], d[2]))
func many(m: Mesh, mat: Material, far: float, from := 0):
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	var all := range(from, list.size()).filter(func(i): return list[i].size() == 4)
	# two groups, one for each village, so the far one is not drawn
	for part in [all.filter(func(i): return list[i][2] < -60), all.filter(func(i): return list[i][2] >= -60)]:
		if part.is_empty():
			continue
		var q: MultiMesh = mm.duplicate()
		q.instance_count = part.size()
		for j in part.size():
			q.set_instance_transform(j, at(part[j]))
		var n := MultiMeshInstance3D.new()
		n.multimesh = q
		n.material_override = mat
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visibility_range_end = far + 60.
		add_child(n)
static func box(st: SurfaceTool, c: Vector3, s: Vector3, col := Color.WHITE, rot := 0.):
	var b := Basis(Vector3.BACK, rot)
	for ax in 3:
		for sg in [-1., 1.]:
			var n := Vector3.ZERO
			n[ax] = sg
			var u := Vector3.ZERO
			u[(ax + 1) % 3] = 1
			var v := n.cross(u)
			var h := s / 2
			var q := [n - u - v, n + u - v, n + u + v, n - u + v]
			for k in [0, 2, 1, 0, 3, 2]:
				st.set_normal(b * n)
				st.set_color(col)
				st.add_vertex(c + b * (q[k] * h))
## Five planks, two rails and a brace, iron bands with nails, a ring to knock with, and a mat.
func leaf() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var iron := Color("#23211f")
	for i in 5:
		box(st, Vector3(-.44 + i * .22, 1.06, .035), Vector3(.205, 2.10, .05), PAINT * [1., .86, 1.1, .92, 1.04][i])
	for y in [.42, 1.68]:
		box(st, Vector3(0, y, .075), Vector3(1.06, .10, .03), iron)
		for x in [-.42, -.2, .2, .42]:
			box(st, Vector3(x, y, .096), Vector3(.035, .035, .025), Color("#5d5750"), PI / 4)
	box(st, Vector3(0, 1.05, .07), Vector3(.10, 1.36, .025), PAINT * .8, .62)
	for i in 8: # the ring
		var w := i * TAU / 8
		box(st, Vector3(.36 + cos(w) * .075, 1.05 + sin(w) * .075, .11), Vector3(.062, .022, .022), Color("#c79a45"), w + PI / 2)
	box(st, Vector3(.36, 1.13, .09), Vector3(.07, .07, .04), Color("#c79a45"))
	for s in [-1., 1.]: # lantern arms and cages
		box(st, Vector3(s * .86, 1.98, .16), Vector3(.05, .05, .34), iron)
		box(st, Vector3(s * .86, 1.90, .28), Vector3(.24, .04, .24), iron)
		box(st, Vector3(s * .86, 1.50, .28), Vector3(.22, .04, .22), iron)
		for q in [[-1., -1.], [1., -1.], [-1., 1.], [1., 1.]]:
			box(st, Vector3(s * .86 + q[0] * .095, 1.70, .28 + q[1] * .095), Vector3(.02, .38, .02), iron)
	return st.commit()
func flames() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1., 1.]:
		box(st, Vector3(s * .86, 1.68, .28), Vector3(.13, .26, .13))
	return st.commit()
func glows() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1., 1.]:
		for k in [[-1., -1.], [1., 1.], [1., -1.], [-1., -1.], [-1., 1.], [1., 1.]]:
			st.set_uv(Vector2(k[0], k[1]) * .5 + Vector2.ONE * .5)
			st.add_vertex(Vector3(s * .86 + k[0] * .62, 1.68 + k[1] * .62, .44))
	return st.commit()
const INNS := ["Rowan’s inn", "The inn of Lantern Hollow", "The Guest Lodge of Moonpetal", "The Warm Stone, Emberforge", "The Low Ceiling, Prismhold", "The Last Camel, Saffron Court", "The Interval, Reedhaven", "The Muffled Drum, Snowwatch", "The Second Cup, Lastlight", "The Warm Cap, Glowfen", "The Dry Room, Canopy Crossing", "The Soft Step, Copperledge", "The Dry Dock, Saltwind Harbor", "The Long Lunch, Sunward Camp", "The Kettle’s On, Iceharbor"]
static func title(i: int) -> String:
	var h: Array = Game.life.homes[i]
	for q in Game.life.inns.size():
		if Game.life.inns[q] and Game.life.inns[q][0] == h[0]:
			return INNS[q]
	if Valley.here(h[0].x) and h[0].z < -130:
		return "Moonblossom Shrine" if absf(h[0].x - Valley.X) < 2. else "A pilgrim’s hut"
	var k := Home.which(h[0])
	if k != "":
		return Words.VISIT[k].name
	for f in Game.life.folk:
		if f.soul.size() and not f.kid and Vector2(f.door.x - h[0].x, f.door.z - h[0].z).length() < 1.:
			return "%s, %s" % [f.soul[1], f.soul[2].to_lower()] if f.soul[1] in Game.S.known else "House of the %s" % f.soul[2].to_lower() if f.soul[2].split(" ").size() < 3 else "A neighbour’s house"
	return "A house"
func _process(dt: float):
	t -= dt
	if t > 0 or Game.S.is_empty() or Game.P == null:
		return
	t = .2
	near_ = -1
	var bd := 8.
	if Game.I.home == null and Game.I.state == "play" and Game.I.boss == null and Game.I.mini == null:
		for i in list.size():
			if list[i].size() == 4:
				var d := Vector2(list[i][0] - Game.P.position.x, list[i][2] - Game.P.position.z).length()
				if d < bd:
					bd = d
					near_ = i
	tag.visible = near_ >= 0
	if near_ >= 0:
		tag.position = at(near_) * Vector3(0, 2.95, 1.0)
		tag.text = title(near_)
