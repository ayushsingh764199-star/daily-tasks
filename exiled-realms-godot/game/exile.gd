class_name Exile extends Node3D
## Sovereign's Exile, the last land: pieces of stolen worlds over a sea of cloud. The Last Sanctuary, the Eclipse Bridge, eight platforms, and the shattered gate.
static var I: Exile
static var data := {}
const X := -16000.
const GATE := Vector3(X, 0, 178)
const HALL := Vector2(X, -300)
const FLOOR := -3.5 # lower than this there is only cloud
const HUES := ["#ff7a3a", "#9a5aff", "#ffa03a", "#8f7cff", "#8fd2ff", "#b6d94a", "#e0385c", "#ffd67a"] # the eight, in the order of Heroes.ORDER
var land: Land
var dust: CPUParticles3D
var sea: MeshInstance3D
var sun_: MeshInstance3D # the eclipse over everything
var mantas := []
var lights := [] # the eight lights in the gate
var beams := [] # over the platforms that are awake
var ways := [] # the eight ways home
var way_ := false
var good := Vector3.ZERO # the last safe place he stood on
var good_t := 0.
var fell := 0
static func here(x: float) -> bool:
	return x < -15000. and x > -17000.
static func town(p: Vector3) -> bool:
	return Vector2(p.x - X, p.z - 56.).length() < 36.
static func open() -> Exile:
	if is_instance_valid(I):
		return I
	I = Exile.new()
	Game.I.add_child(I)
	return I
func _ready():
	name = "ExileRealm"
	if data.is_empty():
		data = JSON.parse_string(FileAccess.get_file_as_string("res://game/exile.json"))
		data.treesize = [12.47, 4.79, 5.85]
	land = Land.new()
	land.id = 8
	land.near_g = Game.land.near_g
	Lands.awake[8] = true
	add_child(land)
	land.open(data)
	I = self
	Lands.build(8)
	Power.thin(land)
	dust = Caldera.puff(70, Vector3(15, 7, 15), .045, Color(.86, .78, .62, .8), 8.)
	dust.direction = Vector3(.2, 1., .1)
	dust.initial_velocity_min = .1
	dust.initial_velocity_max = .5
	dust.gravity = Vector3(0, .03, 0)
	add_child(dust)
	clouds()
	sun_ = Waste.eclipse(66.)
	sun_.material_override.shader.code = sun_.material_override.shader.code.replace("render_mode unshaded,", "render_mode unshaded,fog_disabled,")
	add_child(sun_)
	for q in data.places:
		if q[0] == "glow":
			lamp_(q[1], q[2], q[3], "#ffc880", 2.6, 14.)
	for q in [[X, 9., 58., "#ffdca8", 1.6, 18.], [X - 13, 13., -318., "#ffc890", 1.6, 17.], [X + 13, 13., -318., "#ffc890", 1.6, 17.], [X, 16., -300., "#c0c4e0", 1.4, 26.], [X, 11., -276., "#c0c4e0", 1.1, 13.]]:
		lamp_(q[0], q[1], q[2], q[3], q[4], q[5])
	for i in 5:
		var m := manta()
		mantas.append(m)
		add_child(m)
	for q in data.sock:
		var o := Game.I.shape(gem_(.55), Boss.glow("#2a2a30", 1.), Vector3(q[0], q[1], q[2]))
		add_child(o)
		lights.append(o)
	show_(false)
	people()
	if Game.I.state != "load":
		Game.I.places()
		Game.I.wilds.begin()
		Game.I.quests.all_start()
		if Game.I.boss == null and Game.I.state != "title":
			Game.I.setup.call_deferred()
func lamp_(x: float, y: float, z: float, c: String, e: float, rr: float):
	var l := OmniLight3D.new()
	l.light_color = Color(c)
	l.light_energy = e
	l.omni_range = rr
	l.position = Vector3(x, y, z)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 60.
	add_child(l)
static func gem_(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.4
	m.radial_segments = 6
	m.rings = 2
	return m
## The sea of cloud: one flat sheet that covers itself, so it costs very little.
func clouds():
	sea = MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(1100, 1100)
	q.subdivide_width = 44
	q.subdivide_depth = 44
	sea.mesh = q
	var g := ShaderMaterial.new()
	g.shader = Shader.new()
	g.shader.code = "shader_type spatial;render_mode unshaded,shadows_disabled,fog_disabled;uniform vec3 lowc:source_color=vec3(.075,.078,.10);uniform vec3 hic:source_color=vec3(.34,.33,.37);uniform vec3 gold:source_color=vec3(.62,.44,.24);varying vec3 wp;float hs(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}float ns(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y);}float fb(vec2 p){return ns(p)*.55+ns(p*2.1+7.)*.28+ns(p*4.3+3.)*.17;}void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;VERTEX.y+=2.2*(ns(wp.xz*.03+TIME*.03)-.5);wp.y+=0.;}void fragment(){vec2 p=wp.xz*.016;vec2 w=vec2(fb(p*1.3+TIME*.010),fb(p*1.1-TIME*.012));float n=fb(p*1.9+w*1.6+TIME*.008);float m=smoothstep(.30,.78,n);float d=length(wp-CAMERA_POSITION_WORLD);vec3 c=mix(lowc,hic,m);float g=smoothstep(-200.,-560.,wp.z)*smoothstep(260.,0.,abs(wp.x+16000.));c=mix(c,gold,g*.55*m);ALBEDO=mix(c,vec3(.20,.195,.225),smoothstep(120.,480.,d)*.8);}"
	sea.material_override = g
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sea.position = Vector3(X, -5.2, -120)
	add_child(sea)
## A great quiet thing that flies: they were here before he was, and he never noticed them.
static func manta() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var W := func(u: float, v: float) -> Vector3: # u: across, -1 to 1; v: nose to tail, 0 to 1
		var a := absf(u)
		return Vector3(u * 4.2, .34 * (1. - a) * sin(v * PI), lerpf(-1.8 + 1.9 * a * a, 1.5 - 1.0 * a, v))
	for i in 12:
		for j in 4:
			var u0 := i / 6. - 1.
			var u1 := (i + 1) / 6. - 1.
			var v0 := j / 4.
			var v1 := (j + 1) / 4.
			for q in [[u0, v0], [u1, v0], [u0, v1], [u1, v0], [u1, v1], [u0, v1]]:
				st.set_uv(Vector2(q[0], q[1]))
				st.add_vertex(W.call(q[0], q[1]))
	for q in [[-.09, 1.4], [.09, 1.4], [0., 6.2]]:
		st.set_uv(Vector2(0, 1))
		st.add_vertex(Vector3(q[0], .02, q[1]))
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var g := ShaderMaterial.new()
	g.shader = Shader.new()
	g.shader.code = "shader_type spatial;render_mode unshaded,cull_disabled,shadows_disabled;instance uniform float ph=0.;varying float e;void vertex(){float a=abs(UV.x);VERTEX.y+=1.5*a*a*sin(TIME*1.1+ph-a*1.2);e=a;}void fragment(){float l=step(.93,fract(UV.y*4.+a_(UV.x)))*.0;vec3 c=mix(vec3(.20,.20,.25),vec3(.42,.36,.28),e*.7);c+=vec3(1.1,.78,.36)*(smoothstep(.88,1.,e)+.5*smoothstep(.04,.0,abs(UV.x))*smoothstep(.1,.5,UV.y));ALBEDO=c;}".replace("float l=step(.93,fract(UV.y*4.+a_(UV.x)))*.0;", "")
	m.material_override = g
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 3.
	return m
func show_(on: bool):
	if visible == on and dust.emitting == on:
		return
	visible = on
	dust.emitting = on
	land.visible = on
	RenderingServer.global_shader_parameter_set("eye", Game.I.cam.global_position)
func follow(p: Vector3, all := false):
	land.follow(p, all)
	dust.position = p + Vector3(0, 3., 0)
	dust.visible = Game.I.cfg.gfx != "Very low"
	sea.position.x = X + snappedf(p.x - X, 25.)
	sea.position.z = snappedf(p.z, 25.)
func _process(_dt: float):
	if not visible:
		return
	var t := Time.get_ticks_msec() * .001
	for i in mantas.size():
		var w := t * (.030 + .004 * i) * (1. if i % 2 else -1.) + i * 1.9
		var r := 70. + 24. * i
		var m: MeshInstance3D = mantas[i]
		m.position = Vector3(X + sin(w) * r, 16. + 7. * i + 3. * sin(t * .13 + i), -120. + cos(w) * r * 1.5)
		var v := Vector3(cos(w) * r, 0, -sin(w) * r * 1.5) * (1. if i % 2 else -1.)
		m.rotation = Vector3(0, atan2(-v.x, -v.z), .22 * (1. if i % 2 else -1.))
		m.scale = Vector3.ONE * (1. + .35 * (i % 3))
	var c_: Vector3 = Game.I.cam.global_position # so far away that it never comes nearer
	sun_.position = c_ + Vector3((X - c_.x) * .25, 108, -372)
	sun_.visible = Game.I.boss == null or Game.I.boss.over
	# in the gate one stone after another: as many as there are platforms awake
	var n: int = awake_()
	for i in lights.size():
		lights[i].material_override = Boss.glow((Lands.GLOW[i]) if i < n else "#2a2a30", 2.6 if i < n else 1.) if lights[i].get_meta("on", -1) != int(i < n) else lights[i].material_override
		lights[i].set_meta("on", int(i < n))
	if way_ != (Last.after() and Game.I.boss == null):
		way_ = not way_
		ways_(way_)
func awake_() -> int:
	var s: int = Game.S.step
	return 8 if s > Game.I.at("ch09_3") else Game.S.prog.size() if Game.I.q().kind == "pads" else 0
## --- falling: there is nothing down there. The Echo puts you back on the road
func _physics_process(dt: float):
	var G := Game.I
	var P := Game.P
	if not visible or P == null or G.home or G.state != "play":
		return
	good_t -= dt
	var h := Game.H(P.position.x, P.position.z)
	if good_t <= 0. and h > 1.5 and not P.air and P.jy <= .05 and firm(P.position):
		good_t = .25
		good = P.position
	if P.position.y + P.jy < FLOOR and P.dead <= 0:
		fall()
	for p in G.party.mates():
		if not p.away and Game.H(p.position.x, p.position.z) < 0.:
			p.rally()
	for f in G.foes():
		if f.hp > 0 and Game.H(f.position.x, f.position.z) < -4.:
			f.gone()
static func firm(p: Vector3) -> bool:
	for q in [[1.6, 0.], [-1.6, 0.], [0., 1.6], [0., -1.6]]:
		if Game.H(p.x + q[0], p.z + q[1]) < 1.5:
			return false
	return true
func fall():
	var G := Game.I
	var P := Game.P
	fell += 1
	if good == Vector3.ZERO or not here(good.x) or Vector2(good.x - P.position.x, good.z - P.position.z).length() > 60.:
		var a := G.wake_at()
		good = Vector3(a.x, 0, a.y)
	P.unride()
	P.settle()
	P.air = false
	P.jy = 0.
	P.vel = Vector3.ZERO
	P.speed = 0.
	P.position = Vector3(good.x, Game.H(good.x, good.z), good.z)
	P.set_meta("ok", P.position)
	P.reset_physics_interpolation()
	G.focus.position = P.position + Vector3.UP * 1.6
	G.pc.teleport_position()
	P.hp = maxf(1., P.hp - Game.stat().hp * .20)
	P.inv = 1.6
	P.a.play(P.anim("HeavyIdle"), .1)
	Game.fx.play("whisper", 1.2)
	Game.fx.burst(P.position + Vector3.UP, 40, "#ffe0a8", 3., 1.6, .13, 1.1, -1)
	Game.ui.fade_in(func(): pass)
	Game.ui.say(["The Echo: “Not that way, love.”", "The Echo: “I’ve got you. I’ve got you.”", "The Echo: “There’s nothing down there. I’ve looked.”"][fell % 3], 3.5)
# --- the parts of the story that only this land knows ---
func setup(a: Dictionary):
	var G := Game.I
	match a.kind:
		"eight":
			G.prop(a.at[0][0], a.at[0][1], "Call the eight", call_, {"q": 1, "y": 2.2, "c": "#ffd890"})
		"pads":
			for i in 8:
				if left(i):
					G.prop(a.at[i][0], a.at[i][1], "Wake the platform", wake_.bind(i), {"q": 1, "y": 2.0, "c": HUES[i]})
		"home":
			G.prop(a.at[0][0], a.at[0][1], "Go home", home_, {"q": 1, "y": 2.4, "c": "#ffe0a0"})
	roads()
	for n in beams:
		n.queue_free()
	beams = []
	for i in 8:
		if a.kind == "pads" and not left(i) or Game.S.step > G.at("ch09_3") and G.at("ch09_3") > 0:
			beam_(Vector3(data.pads[i][0], 0, data.pads[i][1]), HUES[i])
func left(i: int) -> bool:
	return not i in Game.S.prog and not float(i) in Game.S.prog
## A column of light that stands on the ground.
static func column(c: String, h := 9., r := .9) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := CylinderMesh.new()
	q.top_radius = r
	q.bottom_radius = r
	q.height = h
	q.radial_segments = 20
	q.rings = 1
	q.cap_top = false
	q.cap_bottom = false
	m.mesh = q
	var g := ShaderMaterial.new()
	g.shader = Shader.new()
	g.shader.code = "shader_type spatial;render_mode unshaded,blend_add,fog_disabled,cull_disabled,depth_draw_never,shadows_disabled;uniform vec3 hue:source_color;uniform float k=1.;void fragment(){float f=abs(dot(normalize(NORMAL),normalize(VIEW)));float y=UV.y*2.;ALBEDO=hue*(.35+.9*f*f)*smoothstep(0.,1.,y)*k*(.85+.15*sin(TIME*2.+y*9.));}"
	g.set_shader_parameter("hue", Color(c))
	m.material_override = g
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
func beam_(p: Vector3, c: String):
	var m := column(c)
	m.position = Vector3(p.x, Game.H(p.x, p.z) + 4.6, p.z)
	m.visibility_range_end = 220.
	add_child(m)
	beams.append(m)
func call_(p: Dictionary):
	var G := Game.I
	G.unprop(p)
	Game.fx.play("ward", .6)
	Game.fx.play("bell", .7)
	for i in 8:
		var q: Array = data.ring[i]
		Game.fx.burst(Vector3(q[0], Game.H(q[0], q[1]) + .6, q[1]), 26, HUES[i], 3.4, 2.2, .16, 1.4, -1)
	Game.S.count["mates_"] = int(Game.S.get("mates", 0))
	G.party.fill(7) # nobody stays behind
	G.party.shout("The eight are here", "Choose who you will be", 4)
	if G.party.friends().any(func(k): return G.party.allies[k].hero == Heroes.mine()):
		G.party.tell("Two of you are %s. One of you should choose somebody else, or one of the eight is missing." % Heroes.name_(), 7)
	G.advance()
	if not G.testing:
		G.soon.append(func(): Game.ui.screen("roster"))
func wake_(p: Dictionary, i: int):
	var S := Game.S
	var G := Game.I
	G.unprop(p)
	S.prog.append(i)
	var at_ := Vector3(data.pads[i][0], 0, data.pads[i][1])
	beam_(at_, HUES[i])
	Game.fx.play("ward", .7 + .07 * i)
	Game.fx.burst(at_ + Vector3.UP * (Game.H(at_.x, at_.z) + 1.), 60, HUES[i], 6, 2.4, .18, 1.4, 0)
	var w: Array = Last.PADS[i]
	G.voice(null, Heroes.name_(w[0]), w[1])
	G.party.shout(Last.DONE[S.prog.size() - 1], "", 3.5)
	G.save()
	if S.prog.size() >= 8:
		G.party.tell("The Echo: “That’s all of you. Every bit. Go on, then. He’s laid the table.”", 6)
		G.advance()
func home_(p: Dictionary):
	var G := Game.I
	G.unprop(p)
	Game.fx.play("ward", .5)
	if "mates_" in Game.S.count: # each to their own home: as many companions as before the last battle
		G.party.fill(int(Game.S.count.mates_))
		Game.S.count.erase("mates_")
	G.advance()
## Eight rings of light round the terrace, each to one place.
func ways_(on: bool):
	for n in ways:
		n.queue_free()
	ways = []
	if not on:
		return
	for i in 8:
		var w := i * TAU / 8. + PI / 8.
		var n := ring_(Lands.GLOW[i], 1.9)
		var x := HALL.x + sin(w) * 19.6
		var z := HALL.y + cos(w) * 19.6
		n.position = Vector3(x, Game.H(x, z) + 2.05, z)
		n.rotation.y = w + PI
		add_child(n)
		ways.append(n)
static func ring_(c: String, r: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2) * r * 1.25
	m.mesh = q
	var g := ShaderMaterial.new()
	g.shader = Shader.new()
	g.shader.code = "shader_type spatial;render_mode unshaded,blend_add,depth_draw_never,shadows_disabled,cull_disabled,fog_disabled;uniform vec3 hue:source_color;void fragment(){vec2 p=(UV*2.-1.)*1.25;float r=length(p);float a=atan(p.y,p.x);float w=.02*sin(a*9.+TIME*2.)+.02*sin(a*5.-TIME*1.4);float e=exp(-abs(r-.92-w)*26.);float i=smoothstep(.95,.2,r)*(.35+.12*sin(r*18.-TIME*3.));ALBEDO=hue*(e*1.7+i)+vec3(1.,.95,.85)*smoothstep(.6,0.,r)*.35;}"
	g.set_shader_parameter("hue", Color(c))
	m.material_override = g
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
var first_ := 0
## Nobody lives here. There is only the one who was first.
func people():
	first_ = Game.life.homes.size()
	for q in Last.PEOPLE:
		var o := Folk.new().setup(q[0], q[1], q[2], q[3], {"job": q[4], "story": true})
		Game.I.add_child(o)
		o.soul = ["f", Last.TALK[q[0]].name, Last.TALK[q[0]].job]
		o.door = o.position
		Game.I.folk[q[0]] = o
		pale(o.a)
	for z in [170., 86., 30.]:
		Game.life.nodes.append(Vector3(X, 0, z))
static func pale(a: Actor):
	for q in a.mats:
		q.set_shader_parameter("tint", Color(.80, .92, 1.25))
		q.set_shader_parameter("flash", .05)
## The way over the bridges: never straight across the cloud. One goal in, the next place to walk to out.
const ROUND := [-74., -118., -162., -206.]
static func branch(p: Vector3) -> int: # which platform's side bridge he is on, or -1: the main road, -2: the far watch, -3: the bell
	var x := p.x - X
	if absf(x) < 5. and p.z < 26. or p.z < -235.:
		return -1
	if p.z > 20.:
		return -2 if x > 30.6 else -3 if x < -30.6 else -1
	var b := -1
	var bd := 1e9
	for i in 8:
		var q: Array = data.pads[i]
		var a := Vector2(q[0] - X, q[1])
		var e := Geometry2D.get_closest_point_to_segment(Vector2(x, p.z), Vector2(0, ROUND[i / 2]), a)
		var d := e.distance_to(Vector2(x, p.z))
		if d < bd:
			bd = d
			b = i
	return b
static func root(b: int) -> Vector3: # where that side bridge leaves the road
	return Vector3(X + 30., 0, 53.6) if b == -2 else Vector3(X - 30., 0, 63.2) if b == -3 else Vector3(X, 0, ROUND[b / 2])
static func route(c: Array, p: Vector3) -> Array:
	if c.is_empty() or data.is_empty():
		return c
	var g: Vector3 = c[0]
	var from := branch(p)
	var to := branch(g)
	if from == to and from != -1:
		return c
	if from != -1:
		return [root(from)]
	if to != -1:
		var r_ := root(to)
		if to < -1 and Vector2(p.x - r_.x, p.z - r_.z).length() < 1.2:
			return c
		if Vector2(p.x - r_.x, p.z - r_.z).length() < 6. and to >= 0:
			return [r_ + (Vector3(g.x, 0, g.z) - r_).normalized() * 9.] # onto the side bridge first, then along it
		g = r_
	var x := p.x - X
	if p.z < 17. and p.z > -230. and absf(x) > 1.2 and absf(p.z - g.z) > 5.: # back to the middle of the road
		return [Vector3(X, 0, p.z + signf(g.z - p.z) * 2.)]
	if p.z > 24. and g.z < 24.: # round the altar, and out through the arches
		if p.z > 33. or absf(x) < 2.8 and p.z > 28.:
			return [Vector3(X + 4.6, 0, 31.)]
		return [Vector3(X, 0, 20.)]
	if p.z < 24. and g.z > 24.:
		return [Vector3(X, 0, 20.)] if p.z < 17. else [Vector3(X + 4.6, 0, 31.)] if p.z < 29. and absf(x) < 3.6 else c
	if p.z > 24. and p.z < 158. and g.z > 92. and absf(x) > 1.2: # and off again, to the first gate
		return [Vector3(X, 0, 86. if p.z < 84. else p.z + 2.)]
	if p.z > 90. and g.z < 86. and absf(x) > 2.: # onto the first bridge
		return [Vector3(X, 0, minf(p.z, 156.))] if p.z > 158. else [Vector3(X, 0, 88.)]
	return [g] if to != -1 else c
# --- the way there and back ---
static func roads():
	var G := Game.I
	if is_instance_valid(Waste.I) and Game.S.step > G.at("ch09_0") and not G.props.any(func(p): return p.o.has("doorX")):
		G.prop(Waste.X, -317.6, "Step through the gate", func(_p): ride_over(), {"doorX": 1, "mark": false, "c": "#ffc880", "y": 2.4})
	if is_instance_valid(I) and not G.props.any(func(p): return p.o.has("homeX")):
		G.prop(GATE.x + 2.6, GATE.z + 3., "Go back to Hearthcross", func(_p): Valley.ride_back(), {"homeX": 1, "mark": false})
		G.prop(GATE.x - 2.6, GATE.z + 3., "Go back to Lastlight", func(_p): Waste.ride_over(), {"homeY": 1, "mark": false})
static func first_stone() -> int:
	return Lands.stones() - Last.SHRINES.size()
static func ride_over():
	var G := Game.I
	Game.fx.play("ward", .6)
	Game.ui.fade_in(func():
		open()
		if not first_stone() in Game.S.lit:
			Game.S.lit.append(first_stone())
			Game.S.altar = first_stone()
		G.go_to(GATE + Vector3(0, 0, -6), PI)
		G.wilds.begin()
		G.setup()
		if not "film:exile" in Game.S.met and not G.testing:
			Game.S.met.append("film:exile")
			Film.run(Homeward.arrive(), func(): G.music(); Game.ui.tip("exile"))
		else:
			G.music())
