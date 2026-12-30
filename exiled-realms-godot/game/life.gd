class_name Life extends Node3D
## The town as a living place: fifty people with jobs and homes, day and night, the bell, and doors to hide behind.
var folk := []
var nodes := []
var homes := []
var n := 0. # night, 0 to 1
var alarm := false
var lit: StandardMaterial3D
var lamp_c: Color
var bell_t := 0.
var bells := 0
var inns := [null, null, null] # Hearthcross, Lantern Hollow, Moonpetal
var most := 99
var stable := Vector3.ZERO
const DAY := 24. / 960. # one day lasts sixteen minutes
static var fm: ShaderMaterial
static func fire_mat() -> ShaderMaterial:
	if fm == null:
		fm = ShaderMaterial.new()
		fm.shader = Shader.new()
		fm.shader.code = "shader_type spatial;render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;float h(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y);}void vertex(){vec3 c=(MODEL_MATRIX*vec4(0,0,0,1)).xyz;vec3 d=normalize(vec3(INV_VIEW_MATRIX[3].x-c.x,0,INV_VIEW_MATRIX[3].z-c.z));vec3 r=cross(vec3(0,1,0),d);MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(r,0),vec4(0,1,0,0),vec4(d,0),vec4(c,1));}void fragment(){vec2 u=UV;float y=1.-u.y;float w=n(vec2(u.x*3.,y*2.5-TIME*2.2))*.6+n(vec2(u.x*7.,y*5.-TIME*4.))*.4;float s=1.-abs(u.x-.5)*2.*(1.+y*1.2);float f=clamp(s*1.5-y*1.15+w*.75-.25,0.,1.);ALBEDO=mix(vec3(1.4,.25,.03),vec3(2.4,1.5,.5),f)*f*f*1.6*smoothstep(0.,.08,y);}"
	return fm
func setup(places: Array):
	name = "Life"
	lit = load("res://mat/lit.tres")
	lamp_c = lit.albedo_color
	var sm := []
	for p in places:
		var v := Vector3(p[1], 0, p[3])
		match p[0]:
			"home", "chapel", "smith", "guard":
				homes.append([v, p[4] if p.size() > 4 else 0.])
			"inn", "inn2":
				inns[0 if p[0] == "inn" else 1] = [v, p[4]]
				homes.append([v, p[4]])
			"stable":
				stable = v
			"lamp":
				nodes.append(v)
				Game.I.lamp(p[1], p[3], p[2], "#ffb060", .8, true)
			"smoke":
				sm.append(Vector3(p[1], p[2], p[3]))
	for z in range(-36, 34, 9):
		nodes.append(Vector3(Game.road(z) if z < -16 else 0., 0, z))
	smoke(sm)
func smoke(at: Array):
	var q := QuadMesh.new()
	q.size = Vector2(2.2, 7)
	q.center_offset = Vector3(0, 3.4, 0)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial;render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;global uniform float fill;varying float id;float h(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y);}void vertex(){vec3 c=(MODEL_MATRIX*vec4(0,0,0,1)).xyz;id=fract(c.x*.37+c.z*.71);vec3 d=normalize(vec3(INV_VIEW_MATRIX[3].x-c.x,0,INV_VIEW_MATRIX[3].z-c.z));vec3 r=cross(vec3(0,1,0),d);MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(r,0),vec4(0,1,0,0),vec4(d,0),vec4(c,1));}void fragment(){float y=1.-UV.y;float x=(UV.x-.5)*2.-y*y*.7*sin(TIME*.23+id*6.);float w=.10+y*.55;float d=1.-abs(x)/w;float t=n(vec2(x*3.+id*9.,y*4.-TIME*.55))*.6+n(vec2(x*7.,y*9.-TIME*.9))*.4;ALPHA=clamp(d,0.,1.)*smoothstep(.25,.75,t)*(1.-y)*smoothstep(0.,.06,y)*.55;ALBEDO=mix(vec3(.52,.51,.50),vec3(.10,.12,.17),smoothstep(.2,.5,fill));}"
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, Transform3D(Basis(), at[i]))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
func add(k: String, x: float, z: float, yaw: float, o := {}) -> Folk:
	var f := Folk.new().setup(k, x, z, yaw, o.merged({"crowd": true}))
	add_child(f)
	f.home = Vector3(x, 0, z)
	folk.append(f)
	return f
func people():
	var kinds := []
	for i in 20:
		if i not in [12, 16, 17, 18, 19]:
			kinds.append("f%02d" % i)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var c := [0, 0, 0] # models used, near persons used, far persons used
	var tint := func() -> Color:
		return Color.from_hsv(rng.randf(), rng.randf_range(0, .16), rng.randf_range(.78, 1.08))
	var men: Array = kinds.filter(func(k): return int(k.substr(1)) % 2 == 0)
	var women: Array = kinds.filter(func(k): return int(k.substr(1)) % 2 == 1)
	var turn := {"m": 0, "f": 0}
	# the next person who lives here, with a body that fits
	var next := func(far: bool) -> Array:
		var l: Array = Souls.FAR if far else Souls.NEAR
		var who: Array = l[c[2 if far else 1] % l.size()]
		c[2 if far else 1] += 1
		var m: Array = men if who[0] == "m" else women
		turn[who[0]] += 1
		return [m[(turn[who[0]] * 3) % m.size()], who]
	# someone at every door
	for i in homes.size():
		var h: Array = homes[i]
		var far: bool = Game.woods(h[0])
		var q: float = h[1] + rng.randf_range(-.5, .5)
		var p: Vector3 = h[0] + Vector3(sin(q), 0, cos(q)) * rng.randf_range(1.6, 2.6)
		var job: String = ["w_sweep", "w_fold", "w_draw", "w_stand", "w_dig", "k_Sit_Floor_Idle"][i % 6]
		var w: Array = next.call(far)
		var f := add(w[0], p.x, p.z, h[1] + rng.randf_range(-.9, .9), {"job": job, "tint": tint.call(), "soul": w[1], "s": rng.randf_range(.93, 1.02)})
		f.door = h[0]
	# market sellers behind their stalls
	for s in [[5.8, 10.6], [-5.6, 11.2], [9.6, 6.4], [-9.8, 8.0]]:
		var d := Vector2(0 - s[0], 4 - s[1]).normalized()
		var w: Array = next.call(false)
		add(w[0], s[0] - d.x * 1.15, s[1] - d.y * 1.15, atan2(d.x, d.y), {"job": "w_sell", "tint": tint.call(), "soul": w[1], "s": .97})
	# neighbours talking
	for s in [[3.2, 13.8], [-3.6, -8.5], [22.5, 2.6], [-24.5, 4.4]]:
		var q := rng.randf() * TAU
		for k in [0, 1]:
			var w: Array = next.call(false)
			add(w[0], s[0] + sin(q + k * PI) * .62, s[1] + cos(q + k * PI) * .62, q + k * PI + PI, {"job": "w_talk", "tint": tint.call(), "soul": w[1], "s": rng.randf_range(.95, 1.02)})
	# people going somewhere
	for i in 13:
		var p: Vector3 = nodes[(i * 5) % nodes.size()]
		var w: Array = next.call(false)
		add(w[0], p.x + .9, p.z + .7, rng.randf() * TAU, {"job": "w_carry" if i % 4 == 1 else "walk", "walk": true, "tint": tint.call(), "soul": w[1], "s": rng.randf_range(.93, 1.02)})
	# children
	for i in 5:
		add(["f16", "f17", "f18", "f19", "f16"][i], 1.5 + i * .8, 6 + i, i * 1., {"job": "kid", "walk": true, "kid": true, "tint": tint.call(), "soul": Souls.KIDS[i], "s": [.66, .70, .62, .74, .58][i]})
	# the gate watch
	var gw := -1
	for q in [[-6.4, -37.2, PI], [-11.6, -37.2, PI], [-9, -31.5, PI], [2.6, 2.2, 0.]]:
		gw += 1
		var g := add("f12", q[0], q[1], q[2], {"job": "w_stand", "guard": true, "soul": Souls.WATCH[gw], "s": 1.03})
		g.guard = true
	for i in 3:
		var w: Array = next.call(true)
		add(w[0], [-1.8, 4.5, -4.4][i], [-111.5, -110.2, -116.5][i], rng.randf() * TAU, {"job": ["w_talk", "w_stand", "w_talk"][i], "tint": Color(.8, .84, .92), "soul": w[1]})
	for f in folk:
		f.set_meta("late", rng.randf())
		Game.I.push_out(f, .5)
		if f.door == Vector3.ZERO:
			var b := 1e9
			for h in homes:
				var d: float = h[0].distance_squared_to(f.home)
				if d < b:
					b = d
					f.door = h[0]
func next_node(p: Vector3, old: Vector3) -> Vector3:
	var o := []
	for v in nodes:
		var d := Vector2(v.x - p.x, v.z - p.z).length()
		if d > 3 and d < 21 and v.distance_to(old) > 2:
			o.append([d + randf() * 14, v])
	o.sort_custom(func(x, y): return x[0] < y[0])
	for q in o.slice(0, 5):
		if Game.I.clear_way(p, q[1]):
			return q[1] + Vector3(randf_range(-.7, .7), 0, randf_range(-.7, .7))
	return old if old != Vector3.ZERO else p
## Two people who meet on the lane stop, turn to each other and pass the time of day.
const HAIL := [["Morning!", "And to you."], ["Did you sleep?", "A little. You?"], ["Is it still there?", "Still there."], ["You’re limping.", "I’m old."], ["Any word?", "Not today."], ["Have you eaten?", "I will if you will."], ["Cold hands!", "Warm heart, they say."], ["Bolt your door tonight.", "I always do."]]
var gate_t := 0
func neighbours():
	gate_t += 1
	if gate_t % 12 or alarm or n > .6:
		return
	var w: Array = folk.filter(func(f): return f.roam and not f.inside and not f.talking and f.chat <= -30. and not f.kid and f.a.visible)
	for i in w.size():
		for j in range(i + 1, w.size()):
			if w[i].position.distance_to(w[j].position) < 2.1 and w[i].chat <= -30. and w[j].chat <= -30.:
				var h: Array = HAIL.pick_random()
				var t := randf_range(4.5, 7.5)
				w[i].hail(w[j], t, h[0], .3)
				w[j].hail(w[i], t, h[1], 2.1)
## How brightly the windows are lit.
func shine(glow: float):
	lit.emission_energy_multiplier = lerpf(0., 2.6, glow)
	lit.albedo_color = Color("#3a4046").lerp(lamp_c, glow)
func ring(k := 4):
	bells = k
	bell_t = 0
func tick(dt: float):
	var S := Game.S
	var G := Game.I
	var q: Dictionary = G.q()
	if S.step < G.at("prologue_4b"):
		S.time = clampf(S.time + dt * DAY, 6.5, 16.5)
	elif q.kind == "raid" and not S.hold:
		S.time = 23.
	elif G.state == "play" and G.fight.is_empty():
		var o: float = S.time
		S.time = fmod(S.time + dt * DAY, 24.)
		if S.time < o:
			S.day = int(S.day) + 1
		G.new_day()
		if o < 22.2 and S.time >= 22.2 and S.step > G.at("prologue_4c") and G.state == "play" and G.deep == null and G.boss == null and G.party.eyes().any(func(v): return G.in_town(v)) and G.mini == null and G.quests.live.values().all(func(L): return L.foes.is_empty()) and randf() < .6:
			G.start_raid(Lands.of(G.party.eyes().filter(func(v): return G.in_town(v))[0].x))
	var h: float = S.time
	var w := smoothstep(18.8, 20.6, h) if h > 12 else 1 - smoothstep(4.9, 6.4, h)
	n = move_toward(n, w, dt * .5)
	if G.state == "film" or absf(n - w) > .5:
		n = w
	shine(maxf(maxf(n, Lands.lamps()), Game.forest(G.cam.global_position.z)))
	if bells > 0:
		bell_t -= dt
		if bell_t <= 0:
			bell_t = 1.5
			bells -= 1
			Game.fx.play("bell")
	neighbours()
	var k := 0
	for f: Folk in folk:
		if Lands.of(f.home.x) != Game.realm:
			f.visible = false
			continue
		f.visible = true
		var i := k
		k += 1
		f.off = i >= most and not f.guard and not f.talking
		f.tick(dt)
