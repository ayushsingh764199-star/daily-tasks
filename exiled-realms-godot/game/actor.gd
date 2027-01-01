class_name Actor extends Node3D
## A person or creature: model, motions (Cat's template + KayKit, fitted to our skeleton) and a cloak that swings by itself.
var ap: AnimationPlayer
var sk: Skeleton3D
var mesh: MeshInstance3D
var mat: ShaderMaterial
var cur := ""
var bones := {}
var kind := ""
var springs: SpringBoneSimulator3D
static var lib: AnimationLibrary
var mats := []
var acc := 0.
var skip := 0
var armed: Node3D
var gear := [] # the weapons of the other heroes
var flow: Flow
var mouth: Mouth
var real := "" # the motion that is really playing
var seed_ := randi()
var count := 0 # how many motions were started
const PEOPLE := ["morthael", "crane", "hare", "frog", "redfox", "deer", "horse", "horse1", "horse2", "horse3", "wolf", "wolf2", "dog", "sheep", "boar", "crawler", "threadling", "cwolf", "nyx", "stalker", "camel", "croc", "abaddon", "hound", "ibex", "puppeteer", "unborn", "scav", "aurevon", "fox", "clicker", "leopard", "monkey", "hornwasp", "geoscorp", "lizard", "vulture", "reefer", "turtle", "gull", "antelope", "giraffe", "lioness", "jackal", "stork", "seal"] # these are not people
## Old names on the left, recorded human motion on the right, with the speed (m/s) it was walked at.
const WALKS := {"r_walk": 1.28, "r_walk2": 1.50, "r_jog": 3.21, "r_run2": 4.35, "r_back": .65, "r_sneak": .93, "r_dead": .43, "r_dead2": .53, "r_limp": .49, "h_walk": 1.28, "h_jog": 3.21, "h_run": 4.35}
const REST := {"w_stand": ["r_wait4", "r_idle", "r_wait4", "r_wait2", "w_stand"], "w_talk": ["r_talk", "r_talk2", "r_talk", "w_talk"], "k_Unarmed_Idle": ["p_guard"]}
func _init(k: String, tint := Color.WHITE, cloak := true):
	kind = k
	var m: Node3D = load("res://char/%s.scn" % k).instantiate()
	add_child(m)
	m.name = "Model"
	sk = m.get_node("Skeleton3D")
	mesh = sk.get_node("Mesh")
	slim()
	for i in mesh.mesh.get_surface_count():
		var q: ShaderMaterial = mesh.get_surface_override_material(i).duplicate()
		if i == 0:
			q.set_shader_parameter("tint", tint)
			mat = q
		mesh.set_surface_override_material(i, q)
		mats.append(q)
	if kind == "puppeteer":
		face_ = porcelain()
		hold("head", face_)
	outline()
	blob()
	if kind in ["garrick", "orsa", "aldric", "morthael", "tobin", "odile", "lucan", "vespera", "hask", "wenna", "dorn", "bellkeeper", "quill", "radek", "isolde", "nyx", "kasim", "orhan", "samira", "king", "pike", "delphine", "hobb", "puppeteer"]:
		aura()
	for i in sk.get_bone_count():
		bones[sk.get_bone_name(i)] = i
	if k not in PEOPLE:
		if lib == null:
			lib = load("res://anim/people.res")
			var more: AnimationLibrary = load("res://anim/real.res")
			for n in more.get_animation_list():
				lib.add_animation(n, more.get_animation(n))
			Heroes.clips(lib)
			stand("w_stand", {"uaL": Vector3(.04, 0, .05), "uaR": Vector3(.04, 0, -.05), "faL": Vector3(-.10, 0, 0), "faR": Vector3(-.10, 0, 0)}, {"chest": Vector3(.022, .05, .012), "head": Vector3(.03, .30, .02), "hips": Vector3(0, .02, .014), "uaL": Vector3(.03, 0, .015), "uaR": Vector3(.03, 0, -.015), "thL": Vector3(0, 0, -.014), "thR": Vector3(0, 0, -.014)})
			stand("w_fold", {"uaL": Vector3(-.42, 0, -.10), "uaR": Vector3(-.42, 0, .10), "faL": Vector3(-1.35, 0, -.75), "faR": Vector3(-1.45, 0, .75), "chest": Vector3(-.03, 0, 0)}, {"chest": Vector3(.02, .04, .01), "head": Vector3(.03, .34, .02), "hips": Vector3(0, .02, .012)})
			stand("w_hang", {"uaL": Vector3(-.25, 0, 1.45), "uaR": Vector3(-.25, 0, -1.25), "faL": Vector3(-.65, 0, .55), "faR": Vector3(-.95, 0, -.35), "haL": Vector3(.7, 0, 0), "haR": Vector3(.8, 0, 0), "chest": Vector3(.22, 0, .05), "head": Vector3(.52, 0, .28), "thL": Vector3(-.20, 0, .05), "shL": Vector3(.40, 0, 0), "thR": Vector3(.05, 0, -.04), "shR": Vector3(.22, 0, 0), "ftL": Vector3(.5, 0, 0), "ftR": Vector3(.5, 0, 0)}, {"chest": Vector3(.04, .06, .03), "head": Vector3(.08, .16, .10), "uaL": Vector3(.06, 0, .10), "uaR": Vector3(.06, 0, -.10), "faL": Vector3(.12, 0, .05), "faR": Vector3(.10, 0, .05), "thL": Vector3(.10, 0, 0), "thR": Vector3(.08, 0, 0), "shL": Vector3(.12, 0, 0)})
			stand("w_bow", {"hips": Vector3(.38, 0, 0), "thL": Vector3(-.38, 0, 0), "thR": Vector3(-.38, 0, 0), "chest": Vector3(.52, 0, 0), "head": Vector3(.34, 0, 0), "uaR": Vector3(-.55, 0, .30), "faR": Vector3(-1.55, 0, .85), "uaL": Vector3(.45, 0, .10), "faL": Vector3(-.25, 0, 0)}, {"chest": Vector3(.012, .01, .004)})
			stand("w_hug", {"uaL": Vector3(-1.05, 0, -.30), "faL": Vector3(-.75, 0, -1.05), "uaR": Vector3(-.80, 0, .22), "faR": Vector3(-1.05, 0, 1.15), "chest": Vector3(.10, 0, 0), "head": Vector3(.12, .10, .24)}, {"chest": Vector3(.018, .012, .012), "hips": Vector3(0, .015, .010), "head": Vector3(.02, .03, .01)})
			stand("w_held", {"uaL": Vector3(-.62, 0, -.10), "faL": Vector3(-1.15, 0, -1.10), "uaR": Vector3(-1.15, 0, .30), "faR": Vector3(-.60, 0, 1.00), "chest": Vector3(.14, 0, 0), "head": Vector3(.20, -.12, -.28)}, {"chest": Vector3(.018, .012, -.012), "hips": Vector3(0, .015, -.010), "head": Vector3(.02, .03, .01)})
			stand("w_mourn", {"uaL": Vector3(-.30, 0, -.06), "faL": Vector3(-1.1, 0, -.55), "uaR": Vector3(-.10, 0, -.10), "faR": Vector3(-.25, 0, 0), "chest": Vector3(.10, 0, 0), "head": Vector3(.22, 0, .10)}, {"chest": Vector3(.03, .05, .02), "head": Vector3(.05, .14, .05), "hips": Vector3(0, .02, .014)})
		ap = AnimationPlayer.new()
		m.add_child(ap)
		ap.root_node = NodePath("..")
		ap.add_animation_library("", lib)
		flow = Flow.new()
		sk.add_child(flow)
		if not cloak:
			return
		springs = SpringBoneSimulator3D.new()
		sk.add_child(springs)
		springs.setting_count = 2
		for i in 2:
			springs.set_root_bone_name(i, ["cp1", "sk"][i])
			springs.set_end_bone_name(i, ["cp2", "sk"][i])
			springs.set_extend_end_bone(i, true)
			springs.set_end_bone_length(i, [.75, .5][i])
			springs.set_end_bone_direction(i, SkeletonModifier3D.BONE_DIRECTION_FROM_PARENT if i == 0 else SkeletonModifier3D.BONE_DIRECTION_MINUS_Y)
			springs.set_stiffness(i, [1.6, 2.6][i])
			springs.set_drag(i, [.42, .5][i])
			springs.set_gravity(i, [3.4, 2.6][i])
			springs.set_gravity_direction(i, Vector3.DOWN)
## A quiet standing motion: a resting pose, plus slow breathing and looking about.
static func stand(n: String, base: Dictionary, sway: Dictionary):
	if lib.has_animation(n):
		return
	var m := Animation.new()
	m.length = 9.
	m.loop_mode = Animation.LOOP_LINEAR
	for b in ["hips", "chest", "head", "uaL", "faL", "haL", "uaR", "faR", "haR", "thL", "shL", "thR", "shR", "ftL", "ftR"]:
		var t := m.add_track(Animation.TYPE_ROTATION_3D)
		m.track_set_path(t, "Skeleton3D:" + b)
		var o: Vector3 = base.get(b, Vector3.ZERO)
		var w: Vector3 = sway.get(b, Vector3.ZERO)
		for i in 19:
			var q := i / 18. * TAU
			m.rotation_track_insert_key(t, i * .5, Quaternion.from_euler(o + Vector3(w.x * sin(q * 2.), w.y * (sin(q) * .7 + .5 * sin(q * 3. + 1.) - .5 * sin(1.)), w.z * sin(q + .6))))
	lib.add_animation(n, m)
func play(n: String, blend := .18, speed := 1.0, from := 0.0, again := false):
	var m := n
	if REST.has(n):
		var l: Array = REST[n]
		m = l[seed_ % l.size()]
	elif n == "LightWalking" or n == "HeavyWalking" or n == "k_Walking_C":
		var v := absf(speed) * 1.45
		m = "h_walk" if n[0] == "H" else {"z1": "r_dead", "z3": "r_limp", "z4": "r_dead2"}.get(kind, "r_walk" if seed_ % 3 else "r_walk2")
		speed = signf(speed) * clampf(v / (WALKS[m] * scale.y), .5, 2.2)
	elif n == "LightRunning" or n == "HeavyRunning":
		var v := absf(speed) * (4.2 if n[0] == "L" else 5.6)
		var fast := v > (3.7 if real in ["r_run2", "h_run"] else 4.1)
		m = ("h_run" if fast else "h_jog") if n[0] == "H" else ("r_run2" if fast else "r_jog")
		speed = signf(speed) * clampf(v / (WALKS[m] * scale.y), .6, 1.5)
	cur = n
	if flow:
		flow.level = .72 if REST.has(n) else 0.
	if real == m and not again:
		ap.speed_scale = speed
		return
	var step_ := -1.
	if WALKS.has(real) and WALKS.has(m) and ap.is_playing(): # keep the feet in step
		step_ = ap.current_animation_position / maxf(.01, ap.current_animation_length)
	real = m
	count += 1
	ap.speed_scale = speed
	if again and ap.current_animation == m:
		ap.stop(true)
	if flow and blend > 0:
		flow.start(blend * 1.7)
		ap.play(m, 0)
	else:
		ap.play(m, blend)
	if step_ >= 0:
		ap.seek(step_ * ap.current_animation_length)
	elif from > 0:
		ap.seek(from)
## Far away, in a land that is asleep, nobody needs a body.
static var bodies := {}
var bare := false
func rest():
	if bare:
		return
	bare = true
	mesh.mesh = null
	for q in mats:
		for u in q.shader.get_shader_uniform_list():
			if q.get_shader_parameter(u.name) is Texture2D:
				q.set_shader_parameter(u.name, null)
func wake():
	if not bare:
		return
	bare = false
	if not bodies.has(kind):
		var n: Node = load("res://char/%s.scn" % kind).instantiate()
		var m: MeshInstance3D = n.get_node("Skeleton3D/Mesh")
		var l := []
		for i in m.mesh.get_surface_count():
			var o := {}
			var q: ShaderMaterial = m.get_surface_override_material(i)
			for u in q.shader.get_shader_uniform_list():
				if q.get_shader_parameter(u.name) is Texture2D:
					o[u.name] = q.get_shader_parameter(u.name)
			l.append(o)
		bodies[kind] = [m.mesh, l]
		n.free()
	mesh.mesh = bodies[kind][0]
	for i in mats.size():
		for k in bodies[kind][1][i]:
			mats[i].set_shader_parameter(k, bodies[kind][1][i][k])
		mesh.set_surface_override_material(i, mats[i])
var face_: MeshInstance3D # only the Puppeteer: an egg of cracked porcelain, with nothing on it
static func porcelain() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := SphereMesh.new()
	q.radius = .5
	q.height = 1.
	q.radial_segments = 28
	q.rings = 18
	m.mesh = q
	var t := StandardMaterial3D.new()
	t.albedo_texture = load("res://tex/porcelain.png")
	t.roughness = .38
	t.metallic_specular = .5
	m.material_override = t
	m.scale = Vector3(.190, .325, .215)
	m.position = Vector3(0, .085, .055)
	m.rotation = Vector3(.10, PI, 0)
	return m
## Without sun shadows everybody stands on a soft round shade.
static var shade: QuadMesh
func slim(): # the many villagers get simpler sooner
	mesh.lod_bias = 9. if kind == "aurevon" else (.45 if kind[0] in ["f", "v", "e", "u", "s", "b", "w", "g", "j", "k", "i", "p"] and kind.length() == 3 else .6 if kind in ["bram", "mara", "silas", "iona", "rowan", "traveler", "maeve", "ren", "asha", "brann", "sena", "korr", "orin", "nell", "irik", "nadira", "farid", "zara", "mirela", "halen", "edda", "eirik", "inga", "bjorne"] else 1.) * Power.thick
func blob():
	if shade == null:
		shade = QuadMesh.new()
		shade.size = Vector2(1.5, 1.5)
		shade.orientation = PlaneMesh.FACE_Y
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = "shader_type spatial;render_mode unshaded,blend_mix,depth_draw_never,shadows_disabled,fog_disabled,cull_disabled;void vertex(){vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.);v.xyz*=.985;POSITION=PROJECTION_MATRIX*v;}void fragment(){float r=length(UV*2.-1.);ALBEDO=vec3(0.);ALPHA=.55*smoothstep(1.,.15,r);}"
		shade.material = m
	var b := MeshInstance3D.new()
	b.mesh = shade
	b.position.y = .05
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.visibility_range_end = 34.
	b.visible = Power.flat
	b.add_to_group("blob")
	add_child(b)
func shadow(on: bool):
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
## A thin light round the outline: warm for friends, cold or red for enemies, strongest for a villain.
const EDGE := {"eira": "#c0f0ff:.9", "icewraith": "#9ae8ff:.7", "salvor": "#7ad8ff:.55", "sigrid": "#ffe8c0:.45", "tor": "#ffe8c0:.45", "lumi": "#ffe8c0:.45", "sefu": "#ffd890:.8", "lioness": "#ffe0a0:.4", "jackal": "#ff7a5a:.5", "jabari": "#ffe8c0:.45", "amara": "#ffe8c0:.45", "kito": "#ffe8c0:.45", "marisol": "#a8f0ff:.9", "wreckser": "#7af0e0:.8", "reefer": "#8af0ff:.45", "jem": "#ffe8c0:.45", "neris": "#ffe8c0:.45", "odo": "#ffe8c0:.45", "leena": "#ffe8c0:.45", "ephraim": "#ffc890:.9", "orer": "#ffb070:.55", "geoscorp": "#7ad8ff:.45", "briony": "#ffd0a0:.6", "garrickm": "#ffe0b0:.45", "vela": "#ffe0b0:.45", "daven": "#ffe0b0:.45", "teague": "#a8f0c0:.9", "viner": "#a8e070:.5", "hornwasp": "#e8d070:.4", "leopard": "#a8c8b8:.55", "robin": "#b8ffd0:.6", "tala": "#ffe0b0:.45", "jori": "#ffe0b0:.45", "mina": "#ffe0b0:.45", "osmund": "#b8a0ff:.9", "sporeling": "#b088ff:.6", "clicker": "#8fe8ff:.5", "fox": "#8ff4ff:.5", "myra": "#ffc98a:.50", "pell": "#ffc98a:.50", "neve": "#ffc98a:.50", "aurevon": "#ffd8a0:.8", "witness": "#ffe0a8:.9", "elara": "#ffc98a:.50", "varric": "#ffc98a:.50", "tessa": "#ffc98a:.50", "corvin": "#ffb070:.8", "isaura": "#ffc88a:.8", "wray": "#ffb880:.8", "unborn": "#a8a0c8:.60", "voidling": "#ff9a50:.8", "graven": "#ff9a60:.6", "withered": "#ffb070:.6", "scav": "#c8c0d0:.5", "eirik": "#ffc98a:.50", "inga": "#ffc98a:.50", "bjorne": "#ffc98a:.50", "torvald": "#a0d8ff:.8", "sunniva": "#c8e8ff:.8", "halvard": "#8ad0ff:.8", "abaddon": "#a8c8e8:.70", "wail": "#a8e8ff:.8", "rime": "#8ad8ff:.6", "hound": "#a8d8ff:.5", "mirela": "#ffc98a:.50", "halen": "#ffc98a:.50", "edda": "#ffc98a:.50", "pike": "#b8ffc8:.8", "delphine": "#ffa0b8:.8", "hobb": "#8ae8d0:.8", "puppeteer": "#ff9aa0:.55", "marion": "#ffb070:.6", "drowner": "#7affe0:.7", "croc": "#d8e07a:.5", "nadira": "#ffc98a:.50", "farid": "#ffc98a:.50", "zara": "#ffc98a:.50", "kasim": "#ffc870:.9", "orhan": "#fff0d8:.8", "samira": "#8aa0ff:.9", "king": "#a8c4ff:.8", "husk": "#ffc060:.6", "sandsentry": "#ffc060:.6", "stalker": "#ff8a4a:.6", "bram": "#ffc98a:.50", "mara": "#ffc98a:.50", "silas": "#ffc98a:.50", "iona": "#ffc98a:.50", "rowan": "#ffc98a:.50", "traveler": "#ffc98a:.50",
	"garrick": "#ff6a3a:1.0", "orsa": "#8ab8ff:1.0", "aldric": "#8aff9a:.7", "tobin": "#ffb070:.9", "odile": "#ff8a9a:.9", "lucan": "#dfe8ff:.9", "vespera": "#ffd0e0:1.1", "maeve": "#ffc98a:.50", "ren": "#ffc98a:.50", "asha": "#ffc98a:.50", "orin": "#ffc98a:.50", "nell": "#ffc98a:.50", "irik": "#ffc98a:.50", "quill": "#cbb8ff:.9", "radek": "#ffc870:.9", "isolde": "#e0d0ff:.9", "nyx": "#b090ff:.9", "threadling": "#b090ff:.7", "cwolf": "#a0a8ff:.6", "sentinel": "#a07aff:.7", "brann": "#ffc98a:.50", "sena": "#ffc98a:.50", "korr": "#ffc98a:.50", "hask": "#ffa050:.9", "wenna": "#ffe08a:.9", "dorn": "#ffb48a:.9", "bellkeeper": "#ff9a4a:.45", "sentry": "#ff7a2a:.6", "crawler": "#ff7a2a:.6", "morthael": "#9affc0:.90",
	"raider": "#ff5a3a:.42", "raider2": "#ff5a3a:.42", "raider3": "#ff5a3a:.42", "z1": "#b8e07a:.45", "z2": "#b8e07a:.45", "z3": "#b8e07a:.45", "z4": "#c08aff:.8", "wisp": "#8ad8ff:.5", "revenant": "#8ad8ff:.6", "wolf": "#ff8a6a:.30", "wolf2": "#ff8a6a:.30"}
func outline(v := ""):
	if v == "":
		v = EDGE.get(kind, "#ffdcb0:.42" if kind[0] in ["f", "v", "e", "u", "s", "b", "w", "g", "j", "k", "i", "p"] and kind.length() == 3 else "")
	if v != "":
		var c := Color(v.get_slice(":", 0)).srgb_to_linear()
		for q in mats:
			q.set_shader_parameter("edge", Vector4(c.r, c.g, c.b, float(v.get_slice(":", 1))))
## A villain brings his own light, so that he can be seen across a dark field.
func aura():
	var l := OmniLight3D.new()
	l.light_color = Color(EDGE[kind].get_slice(":", 0))
	l.light_energy = 1.3
	l.omni_range = 6.
	l.omni_attenuation = 1.4
	l.light_specular = .3
	l.position = Vector3(0, 1.1, .9)
	l.shadow_enabled = false
	add_child(l)
func flash(v: float):
	for q in mats:
		q.set_shader_parameter("flash", v * (.3 if Game.I.cfg.calm else 1.))
## Far away people move their joints less often. Nobody can see it, and the phone stays cool.
func crowd():
	if flow:
		flow.queue_free()
		flow = null
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
func step(dt: float, every: int):
	acc += dt
	skip += 1
	if skip >= every:
		ap.advance(acc)
		acc = 0
		skip = 0
## Put a weapon in the right hand, or take it away with "".
func arm(k: String):
	if armed:
		armed.queue_free()
		armed = null
	if k != "":
		var n: Node3D = load("res://char/%s.scn" % k).instantiate()
		n.position = Vector3(.007, -.085, .034)
		armed = hold("haR", n)
func at(bone: String, off := Vector3.ZERO) -> Vector3:
	return sk.global_transform * (sk.get_bone_global_pose(bones[bone]) * off)
func hold(bone: String, n: Node3D) -> BoneAttachment3D:
	var b := BoneAttachment3D.new()
	b.bone_name = bone
	sk.add_child(b)
	b.add_child(n)
	return b
## For Morthael and the deer: turn bones toward a pose worked out in code.
func pose(p: Dictionary, k: float):
	for n in bones:
		var e = p.get(n)
		sk.set_bone_pose_rotation(bones[n], sk.get_bone_pose_rotation(bones[n]).slerp(Quaternion(Basis.from_euler(Vector3(e[0], e[1], e[2]), EULER_ORDER_YXZ)) if e else Quaternion.IDENTITY, k))
