class_name Power extends Node
## How much the phone has to do: five levels of graphics, the choice for a new phone, and a quiet hand that slows down before the phone gets hot.
const LEVELS := ["Very low", "Low", "Medium", "Auto", "High"]
## The most a picture may cost: thousands of triangles, draw calls, megabytes of graphics memory. tools/budget.gd checks every land against this.
const LIMIT := {"Very low": [250, 330, 330], "Low": [400, 480, 380], "Medium": [500, 580, 430], "Auto": [600, 640, 460], "High": [1300, 1000, 640]}
## scale: sharpness. shadow: how far, in metres (0 = a soft round shade instead). lod: how soon shapes get simpler. people: villagers at once.
## grass: metres of fine plants. crown: from here on, trees are painted. far: part of the usual distance for buildings. prop: metres for small things.
const SET := {
	"Very low": {"scale": .5, "msaa": false, "glow": false, "shadow": 0., "atlas": 512, "lod": 9., "people": 9, "grass": 4., "crown": 24., "far": .45, "prop": 34., "lite": "_tiny", "fps": 30},
	"Low": {"scale": .6, "msaa": false, "glow": false, "shadow": 14., "atlas": 1024, "lod": 7.5, "people": 12, "grass": 5.5, "crown": 36., "far": .65, "prop": 46., "lite": "_lite", "fps": 60},
	"Medium": {"scale": .72, "msaa": true, "glow": true, "shadow": 17., "atlas": 2048, "lod": 7., "people": 18, "grass": 6., "crown": 40., "far": .8, "prop": 56., "lite": "_lite", "fps": 120},
	"Auto": {"scale": .77, "msaa": true, "glow": true, "shadow": 26., "atlas": 2048, "lod": 5., "people": 28, "grass": 8.5, "crown": 54., "far": .9, "prop": 66., "lite": "_lite", "fps": 120},
	"High": {"scale": 1., "msaa": true, "glow": true, "shadow": 60., "atlas": 4096, "lod": 2., "people": 60, "grass": 18., "crown": 66., "far": 1., "prop": 110., "lite": "", "fps": 120}}
## What each step of saving changes on top of that: part of the sharpness, part of the shadow distance, slower pictures.
const SAVE := [[1., 1., false], [.90, .85, false], [.80, .72, false], [.76, .65, true], [.68, .55, true]]
static var crown := 60.
static var prop := 66.
static var lite := "" # which copy of the buildings: the full one, _lite or _tiny
static var thick := 1. # 1 = full shapes for people
static var flat := false # no sun shadows: people stand on a soft round shade
static var step := 1 # 0 = everything on, 4 = coolest
static var hot := -1 # the phone's own word for its heat: 0 fine, 1 warm, 2 hot, 3 and more too hot. -1 = it does not say
static var gpu := 0. # milliseconds
var t := 0.
var slow := 0.
var good := 0
var bad := 0
var heat_t := 0.
var trim_t := 0.
var touch_t := 0.
var played := 0.
var pm
func _ready():
	name = "Power"
	process_mode = Node.PROCESS_MODE_ALWAYS
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	if Engine.has_singleton("AndroidRuntime") and int(OS.get_version()) >= 10:
		var c = Engine.get_singleton("AndroidRuntime").getApplicationContext()
		pm = c.getSystemService("power") if c else null
# --- the first start ---
## How strong a graphics chip is, by its name: 0 weak, 1 simple, 2 good, 3 strong, -1 unknown.
static func chip(n: String) -> int:
	n = n.to_lower()
	var d := RegEx.create_from_string("(\\d{2,4})").search(n.replace("(tm)", ""))
	var k := int(d.get_string(1)) if d else 0
	if "powervr" in n:
		return 0
	if "immortalis" in n:
		return 3
	if "adreno" in n:
		return 0 if k < 613 else 1 if k < 640 or k in range(700, 710) else 2 if k < 725 else 3
	if "mali" in n:
		if "-t" in n or "mali-4" in n or k in [31, 51, 52]:
			return 0
		return 1 if k in [57, 68, 71, 72, 310] else 2 if k in [76, 77, 78, 610, 615, 710] else 3
	if "xclipse" in n:
		return 3 if k >= 900 else 2
	return -1
static func choose(ram: float, gpu_: String) -> String: # ram in gigabytes, as the phone counts it: a 4 GB phone says about 3.6
	var c := chip(gpu_)
	if ram > 0 and ram < 4.7:
		return "Very low"
	if c == 0:
		return "Very low" if ram < 6.7 else "Low"
	if c == 1 or (ram > 0 and ram < 6.):
		return "Low"
	if c == 2:
		return "Medium"
	return "Auto"
## The phone's memory in gigabytes. Godot does not know it on Android, but the system's own list does.
static func memory() -> float:
	var l := []
	var f := FileAccess.open("/proc/meminfo", FileAccess.READ)
	if f:
		l.append(f.get_line())
	else: # Android does not open it for the engine, but its own small tool may read it
		OS.execute("/system/bin/cat", ["/proc/meminfo"], l)
	for t in l:
		if str(t).begins_with("MemTotal"):
			return listed(str(t).get_slice("\n", 0))
	if Engine.has_singleton("AndroidRuntime"): # or ask how many pages there are, and how big a page is
		var o = JavaClassWrapper.wrap("android.system.Os")
		var g: float = float(o.sysconf(98)) * float(o.sysconf(40)) / 1073741824. if o else 0.
		if g > .5 and g < 64.:
			return g
	return OS.get_memory_info().get("physical", -1) / 1073741824.
static func listed(l: String) -> float: # "MemTotal:        3868444 kB"
	return l.get_slice(":", 1).strip_edges().to_float() / 1048576.
static func first(cfg: Dictionary) -> bool:
	if cfg.get("picked") or not OS.has_feature("mobile"):
		return false
	cfg.picked = true
	var ram := memory()
	var n := RenderingServer.get_video_adapter_name()
	var w := choose(ram, n)
	print("phone: %.1f GB, %s, %d cores -> %s" % [ram, n, OS.get_processor_count(), w])
	if cfg.gfx == "Auto": # what somebody chose himself is left alone
		cfg.gfx = w
	return true
# --- setting it up ---
static func now() -> Dictionary:
	return SET.get(Game.I.cfg.gfx, SET.Auto)
## Simple ground, for phones that cannot hold many pictures at once, and for weak ones.
static func simple() -> bool:
	return RenderingServer.get_current_rendering_method() == "gl_compatibility" or lite == "_tiny"
func apply():
	var s := now()
	crown = s.crown
	prop = s.prop
	flat = s.shadow <= 0
	thick = 1. if s.far > .8 else .7 if s.far > .7 else .5 if s.far > .6 else .35
	var G := Game.I
	var v := get_viewport()
	v.mesh_lod_threshold = s.lod
	G.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if G.cfg.gfx != "High" else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	RenderingServer.directional_shadow_atlas_set_size(s.atlas, true)
	for i in Lands.N:
		var L := Lands.ground(i)
		if L:
			L.near_g = s.grass
			L.cell = Vector2i(999, 999)
			L.at = Vector2i(999, 999)
			thin(L)
	step = clampi(1 if G.cfg.gfx == "Auto" else 0, least(), 4)
	good = 0
	bad = 0
	if s.lite != lite:
		lite = s.lite
		Lands.rebuild()
	for i in Lands.N:
		thin(Lands.town_(i))
	for p in G.props:
		p.o.erase("trim")
	for a in get_tree().get_nodes_in_group("blob"):
		a.visible = flat
		a.get_parent().slim()
	ease_()
## The least saving that is allowed now.
func least() -> int:
	var c: Dictionary = Game.I.cfg
	var n := 2 if c.get("cool") else 0
	if c.gfx == "Auto":
		n = maxi(n, [0, 2, 3, 4][clampi(hot, 0, 3)])
	elif hot >= 3:
		n = maxi(n, 3)
	return n
## Fewer pictures a second, but evenly: 40 on a fast screen, 30 on an ordinary one.
static func half() -> int:
	var r := roundi(DisplayServer.screen_get_refresh_rate())
	return 40 if r >= 110 and r % 40 < 2 else 30
func rate() -> int:
	var c: Dictionary = Game.I.cfg
	var f := mini(int(c.fps), int(now().fps))
	if c.get("cool") or SAVE[step][2]:
		f = mini(f, half())
	return f
func ease_():
	var G := Game.I
	var s := now()
	var q: Array = SAVE[step]
	var v := get_viewport()
	v.scaling_3d_scale = maxf(.5, s.scale * q[0])
	v.msaa_3d = Viewport.MSAA_2X if s.msaa and step < 2 else Viewport.MSAA_DISABLED
	G.env.glow_enabled = s.glow and step < 4
	G.sun.directional_shadow_max_distance = maxf(12., s.shadow * q[1])
	G.sun.shadow_enabled = s.shadow > 0
	if G.life:
		G.life.most = s.people if step < 3 else mini(s.people, 18)
	if not (G.ui and G.ui.panel and v.disable_3d):
		Engine.max_fps = rate()
## Things that are far away are not drawn: small ones first.
static func thin(n: Node):
	if n == null:
		return
	var far: float = now().far
	for m in n.find_children("*", "GeometryInstance3D", true, false):
		if not m.has_meta("end"):
			m.set_meta("end", m.visibility_range_end)
		var e: float = m.get_meta("end")
		var b: Vector3 = m.get_aabb().size
		if maxf(b.x, b.z) > 150 and not m.has_meta("wood"):
			continue
		m.visibility_range_end = e * far if e > 0 else 0. if far > .7 or (b.y > 14. and not m.has_meta("wood")) else 340. * far
# --- all the time ---
func _input(e: InputEvent):
	if e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventKey:
		touch_t = 2.5
func _process(dt: float):
	var G := Game.I
	if G == null or G.state == "load" or Game.P == null:
		return
	touch_t -= dt
	heat_t -= dt
	trim_t -= dt
	if G.ui.panel and get_viewport().disable_3d: # a page that nobody touches needs no speed
		Engine.max_fps = 120 if touch_t > 0 else 30
	if trim_t <= 0:
		trim_t = .7
		trim()
	if heat_t <= 0:
		heat_t = 8.
		feel()
	if G.testing or not G.state in ["play", "talk"]:
		return
	watch(dt)
## Ask the phone how warm it is.
func feel():
	if pm:
		var h = pm.getCurrentThermalStatus()
		if h is int and h != hot:
			print("heat ", h)
			hot = h
	if step < least():
		step = least()
		ease_()
func watch(dt: float):
	if Game.I.cfg.gfx != "Auto" and hot < 3 and step == least():
		return
	played += dt
	slow = lerpf(slow, dt, .05)
	gpu = lerpf(gpu, RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()), .05)
	t += dt
	if t < 1.5:
		return
	t = 0.
	var to := judge(slow, gpu * .001, 1. / maxi(24, Engine.max_fps))
	if to != step:
		step = to
		ease_()
## Too slow: save at once. Steady, but the chip works for more than six tenths of the time: save too, that is what makes a phone hot. Easy for half a minute: give a little back.
func judge(frame: float, chip_t: float, want: float) -> int:
	var low := least()
	if Game.I.cfg.gfx != "Auto":
		return low
	if frame > 1.18 * want:
		good = 0
		bad += 1
		if bad >= 2 or frame > 1.6 * want:
			bad = 0
			return clampi(step + 1, low, 4)
		return maxi(step, low)
	bad = 0
	if chip_t > .6 * want and step < 2:
		good = 0
		return maxi(low, step + 1)
	if chip_t <= 0. and played > 480. and step < 2: # it does not tell: after eight minutes, save anyway
		return maxi(low, 2)
	good = good + 1 if chip_t < .4 * want else 0
	if good > 20 and step > maxi(low, 1):
		good = 0
		return step - 1
	return maxi(step, low)
## Chests, candles and small finds are only drawn when they are near.
func trim():
	for p in Game.I.props:
		if p.o.has("trim") and p.o.trim == p.g.get_child_count():
			continue
		p.o.trim = p.g.get_child_count()
		for m in p.g.find_children("*", "GeometryInstance3D", true, false):
			m.visibility_range_end = prop * (1.7 if p.mk == m or m is Sprite3D else 1.)
