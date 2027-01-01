class_name Fx extends Node3D
## Sounds, sparks, dust and the warning shapes on the ground.
var pool: Array[GPUParticles3D] = []
var pi := 0
var voices: Array[AudioStreamPlayer] = []
var vi := 0
var cache := {}
var music: AudioStreamPlayer
var song := ""
var decals := []
var light: OmniLight3D
const SETS := {"step": ["step_1", "step_2", "step_3", "step_4"], "swing": ["swish_1", "swish_2", "swish_3", "swish_4", "swish_5", "swish_6"], "heavy": ["swoosh_1", "swoosh_2", "swoosh_3", "swoosh_4", "swoosh_5"], "hit": ["hit_wet_01", "hit_wet_02", "hit_wet_03", "hit_1", "hit_2"], "crit": ["x_crit"], "hurt": ["voice_hurt_01", "voice_hurt_02", "voice_hurt_03", "voice_hurt_04", "voice_hurt_05"], "block": ["hit_metal_01", "hit_metal_02", "hit_metal_03", "hit_metal_04"], "dodge": ["cloth_01", "cloth_02", "cloth_03", "cloth_04"], "anvil": ["clang_1", "clang_2", "clang_3", "clang_4"]}
## Recordings of the same thing are not equally loud. This brings them together (measured, in decibels).
const TRIM := {"clang_3": 2.2, "cloth_01": 4.9, "hit_1": 9, "hit_2": 9, "hit_wet_02": -2.7, "hit_wet_03": -1.9, "step_1": -1.4, "step_2": -3.5, "step_3": 3.8, "step_4": 1.4, "swish_1": 2.9, "swish_6": 9, "swoosh_1": -7.4, "swoosh_2": -6.8, "swoosh_3": 5.6, "swoosh_5": 4.9, "voice_hurt_01": -1.6, "voice_hurt_02": 2.4, "voice_hurt_03": 1.9}
## And the same for the music: every piece at -16.4 LUFS.
const TUNE := {"h_azrael": -2.5, "h_celestia": -2.5, "h_draven": 0.4, "h_kael": -2.1, "h_lyra": -0.5, "h_ragnar": -0.1, "h_ravenna": -1.3, "h_seraphina": -3.0, "homeward": -3.8, "abaddon": -3.0, "atoll": -0.1, "aurevon": -2.5, "badland": 0.5, "bell": 2.9, "boss1": 2.5, "boss2": 1.0, "boss3": 1.3, "bride": -4.0, "caldera": -0.5, "desert": 1.0, "exile": 2.1, "fight": 0.1, "forest": -2.0, "frost": 0.3, "grove": -1.4, "jungle": -0.4, "king": -1.8, "meadow": -1.8, "nyx": 2.9, "puppeteer": 2.7, "savanna": 1.3, "seaice": 1.0, "swamp": 0.0, "title": 0.6, "unborn": -2.3, "under": 0.2, "valley": -2.1, "waste": 0.1}
const VOL := {"step": -14, "swing": -8, "heavy": -5, "hit": -4, "hurt": -8, "block": -7, "dodge": -6, "anvil": -16, "x_ui": -14, "x_talk": -16, "x_whisper": -8}
func _ready():
	var tex := GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(.5, .5)
	tex.fill_to = Vector2(1, .5)
	tex.gradient = Gradient.new()
	tex.gradient.colors = [Color.WHITE, Color(1, 1, 1, 0)]
	tex.width = 64
	tex.height = 64
	var dm := StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	dm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	dm.vertex_color_use_as_albedo = true
	dm.billboard_keep_scale = true
	dm.disable_fog = true
	dm.albedo_texture = tex
	var q := QuadMesh.new()
	q.material = dm
	for i in 22:
		var p := GPUParticles3D.new()
		p.emitting = false
		p.one_shot = true
		p.explosiveness = 1
		p.draw_pass_1 = q
		var m := ParticleProcessMaterial.new()
		m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		m.emission_sphere_radius = .25
		m.direction = Vector3.UP
		m.spread = 75
		m.damping_min = 1
		m.damping_max = 2
		var c := CurveTexture.new()
		c.curve = Curve.new()
		c.curve.add_point(Vector2(0, 1))
		c.curve.add_point(Vector2(1, 0))
		m.scale_curve = c
		m.color_ramp = GradientTexture1D.new()
		m.color_ramp.gradient = Gradient.new()
		m.color_ramp.gradient.colors = [Color.WHITE, Color(1, 1, 1, 0)]
		p.process_material = m
		p.visibility_aabb = AABB(Vector3(-8, -8, -8), Vector3(16, 16, 16))
		p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(p)
		pool.append(p)
	for i in 14:
		var a := AudioStreamPlayer.new()
		a.bus = "Sfx"
		add_child(a)
		voices.append(a)
	music = AudioStreamPlayer.new()
	music.bus = "Music"
	add_child(music)
	light = OmniLight3D.new()
	light.light_energy = 0
	light.omni_range = 10
	light.light_color = Color("#ff8a4a")
	add_child(light)
func burst(p: Vector3, n: int, c, speed := 3.0, up := 1.0, size := .1, life := .7, grav := 4.0):
	if far:
		return
	var e := pool[pi]
	pi = (pi + 1) % pool.size()
	e.global_position = p
	e.amount = maxi(1, n)
	e.lifetime = life
	var m: ParticleProcessMaterial = e.process_material
	m.color = Color(c) * 2.2
	m.initial_velocity_min = speed * .3
	m.initial_velocity_max = speed
	m.spread = clampf(80 - up * 18, 15, 90)
	m.gravity = Vector3(0, -grav, 0)
	m.scale_min = size * .8
	m.scale_max = size * 2.2
	e.restart()
# --- blood: a few dark drops, and stains on the ground that fade ---
const BLOOD := {"red": "#6e0b0b", "green": "#3f8a1c"}
const STAIN := "shader_type spatial;render_mode cull_disabled,depth_draw_never,shadows_disabled;instance uniform vec4 c:source_color=vec4(.4,.03,.03,1.);instance uniform float a=1.;instance uniform float s=0.;float h(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y);}void fragment(){vec2 p=UV*2.-1.;float r=length(p);float w=atan(p.y,p.x);float e=.42+.34*n(vec2(cos(w),sin(w))*2.2+s*7.)+.10*n(p*9.+s);float b=smoothstep(e,e-.10,r);vec2 g=p*4.5+s*3.;vec2 q=fract(g)-.5;float o=h(floor(g)+s);float d=step(.62,o)*smoothstep(.34*o,.34*o-.12,length(q))*smoothstep(1.,.75,r);float m=max(b,d);ALBEDO=c.rgb*(.55+.6*n(p*6.+s));ROUGHNESS=.35;SPECULAR=.5;ALPHA=m*a*.86;}"
var drops: Array[GPUParticles3D] = []
var di := 0
var stains := [] # {"m": mesh, "t": age, "life": seconds}
var si := 0
func ready_blood():
	var dm := StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	dm.vertex_color_use_as_albedo = true
	dm.roughness = .4
	var q := SphereMesh.new()
	q.radius = .5
	q.height = 1.5
	q.radial_segments = 6
	q.rings = 3
	q.material = dm
	for i in 6:
		var p := GPUParticles3D.new()
		p.emitting = false
		p.one_shot = true
		p.explosiveness = 1
		p.draw_pass_1 = q
		p.lifetime = .6
		p.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY
		var m := ParticleProcessMaterial.new()
		m.gravity = Vector3(0, -11, 0)
		m.spread = 38
		m.initial_velocity_min = 1.2
		m.initial_velocity_max = 4.2
		m.scale_min = .025
		m.scale_max = .075
		p.process_material = m
		p.visibility_aabb = AABB(Vector3(-5, -5, -5), Vector3(10, 10, 10))
		p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(p)
		drops.append(p)
	var sh := ShaderMaterial.new()
	sh.shader = Shader.new()
	sh.shader.code = STAIN
	sh.render_priority = 1
	var pl := PlaneMesh.new()
	for i in 26:
		var n := MeshInstance3D.new()
		n.mesh = pl
		n.material_override = sh
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		n.visible = false
		add_child(n)
		stains.append({"m": n, "t": 99., "life": 1.})
## What runs in its veins: zombies and the thorn dead bleed green. Spirits, stone and the Grave God do not bleed.
static func veins(f) -> String:
	if f.is_in_group("boss") or f.is_in_group("seal") or not f is Foe or f.type in ["wisp", "echo", "hollow"]:
		return ""
	return "green" if f.c.get("dead") or f.type == "revenant" or f is Hunts and f.id == "wright" else "red"
func wound(f, dir: Vector3, co: float):
	var k := veins(f)
	if k != "":
		bleed(f.global_position + Vector3.UP * minf(1.3, f.h * .55), dir, 1. if f.hp <= 0 else clampf(.3 + co * .25, .3, .7), k)
func bleed(p: Vector3, dir: Vector3, k: float, kind := "red", floor_ := 0.):
	if not Game.I.cfg.get("blood", true):
		return
	if drops.is_empty():
		ready_blood()
	var c := Color(BLOOD[kind])
	var e := drops[di]
	di = (di + 1) % drops.size()
	e.global_position = p
	e.amount = int(6 + 12 * k)
	var m: ParticleProcessMaterial = e.process_material
	m.color = c
	m.direction = (dir * 1.2 + Vector3.UP * .8).normalized()
	e.restart()
	for i in 2 if k >= 1. else 1:
		var z := p + dir * randf_range(.2, .9) + Vector3(randf_range(-.4, .4), 0, randf_range(-.4, .4))
		if Game.wet(z.x, z.z) > .05:
			continue
		var s: Dictionary = stains[si]
		si = (si + 1) % stains.size()
		var y := Game.H(z.x, z.z)
		var w := randf() * TAU
		var r := randf_range(.35, .55) * (.7 + k)
		var nx := Vector3(1, Game.H(z.x + .5, z.z) - Game.H(z.x - .5, z.z), 0).normalized()
		var nz := Vector3(0, Game.H(z.x, z.z + .5) - Game.H(z.x, z.z - .5), 1).normalized()
		var up := nz.cross(nx).normalized()
		s.m.global_transform = Transform3D(Basis(nx, up, nx.cross(up)) * Basis(Vector3.UP, w).scaled(Vector3.ONE * r), Vector3(z.x, y + floor_ + .045 + si * .0006, z.z))
		s.m.set_instance_shader_parameter("c", c)
		s.m.set_instance_shader_parameter("s", randf() * 9.)
		s.m.set_instance_shader_parameter("a", 1.)
		s.m.visible = true
		s.t = 0.
		s.life = randf_range(10., 15.)
func dry(dt: float):
	for s in stains:
		if s.t < s.life:
			s.t += dt
			s.m.set_instance_shader_parameter("a", clampf((s.life - s.t) / 4., 0., 1.) * clampf(s.t / .12, 0., 1.))
			if s.t >= s.life:
				s.m.visible = false
func flash(p: Vector3, e: float, c := "#ff8a4a"):
	if Game.I.cfg.calm:
		e *= .3
	light.global_position = p
	light.light_energy = e
	light.light_color = Color(c)
static var far := false # a fight on the other side of the land, where only a friend is: no sound, no sparks
func play(n: String, pitch := 1.0):
	if far:
		return
	var f: String = SETS[n].pick_random() if SETS.has(n) else "x_" + n
	if not cache.has(f):
		cache[f] = load("res://audio/sfx/%s.%s" % [f, "ogg" if f.begins_with("x_") else "wav"])
	var a := voices[vi]
	vi = (vi + 1) % voices.size()
	a.stream = cache[f]
	a.volume_db = VOL.get(n if SETS.has(n) else f, -7) + TRIM.get(f, 0.)
	a.pitch_scale = pitch * randf_range(.94, 1.06)
	a.play()
func sing(n: String):
	if song == n:
		return
	song = n
	var tw := create_tween()
	tw.tween_property(music, "volume_db", -50, .7 if music.playing else .01)
	tw.tween_callback(func():
		if song == "": music.stop(); return
		var s: AudioStreamOggVorbis = load("res://audio/music/%s.ogg" % song); s.loop = true; music.stream = s; music.play())
	tw.tween_property(music, "volume_db", -9. + TUNE.get(n, 0.), 1.2)
const DEC := "shader_type spatial;render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;instance uniform float k=0.;instance uniform int ty=0;instance uniform float w=1.;instance uniform float a=1.;instance uniform vec4 c:source_color=vec4(1.,.29,.15,1.);void fragment(){vec2 p=UV;float d;float f;if(ty==0){d=1.-length(p);f=length(p);}else if(ty==3){float r=length(p);if(r<w||r>1.)discard;d=min(1.-r,r-w);f=(r-w)/max(.01,1.-w);}else if(ty==1){float r=length(p);float q=abs(atan(p.x,p.y));if(q>w||r>1.)discard;d=min(1.-r,(w-q)*r);f=r;}else{if(abs(p.x)>w||p.y<0.||p.y>1.)discard;d=min(w-abs(p.x),min(1.-p.y,p.y));f=p.y;}if(d<0.)discard;float e=smoothstep(.035,.0,d);float i=step(f,k);ALBEDO=c.rgb*(.7+e*1.8+i*.5);ALPHA=clamp((.16+e*.75+i*.30+.25*smoothstep(.05,0.,abs(f-k)))*a,0.,1.);}"
var dsh: ShaderMaterial
## Warning shape. ty: 0 circle, 1 fan, 2 strip, 3 ring (w: where its hole ends, 0 to 1). It fills up and lands when full. The mesh follows the ground.
func warn(ty: int, x: float, z: float, size: float, yaw: float, time: float, w := 1.0, fn := Callable(), c := "#ff4a26") -> Dictionary:
	if dsh == null:
		dsh = ShaderMaterial.new()
		dsh.shader = Shader.new()
		dsh.shader.code = DEC
		dsh.render_priority = 2
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var N := 14
	var x0 := -w if ty == 2 else -1.
	var z0 := 0. if ty == 2 else -1.
	var W2 := w * 2 if ty == 2 else 2.
	var H2 := 1. if ty == 2 else 2.
	var nx := 2 if ty == 2 else N
	var nz := N * 2 if ty == 2 else N
	var b := Basis(Vector3.UP, yaw)
	for j in nz + 1:
		for i in nx + 1:
			var u := Vector2(x0 + W2 * i / nx, z0 + H2 * j / nz)
			var o := b * Vector3(u.x * size, 0, u.y * size)
			st.set_uv(u)
			st.add_vertex(Vector3(o.x, Game.H(x + o.x, z + o.z) + .10, o.z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for t in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
				st.add_index(t)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = dsh
	m.position = Vector3(x, 0, z)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(m)
	m.set_instance_shader_parameter("ty", ty)
	m.set_instance_shader_parameter("w", w)
	m.set_instance_shader_parameter("c", Color(c))
	var d := {"m": m, "t": 0., "T": maxf(time, .01), "fn": fn, "ty": ty, "x": x, "z": z, "r": size, "yaw": yaw, "w": w}
	decals.append(d)
	if time > .05 and Game.I.party.host and Game.I.party.allies.size():
		Game.I.party.warned(d, ty, x, z, size, yaw, time, w, c)
	return d
func drop(d):
	if d and decals.has(d):
		if d.has("nid") and Game.I.party.host:
			Game.I.party.unwarn_.rpc(d.nid)
		d.fn = Callable()
		d.t = maxf(d.t, d.T)
func tick(dt: float):
	light.light_energy *= exp(-7 * dt)
	dry(dt)
	for d in decals.duplicate():
		d.t += dt
		d.m.set_instance_shader_parameter("k", minf(1, d.t / d.T))
		if d.t >= d.T:
			if d.fn.is_valid():
				var f: Callable = d.fn
				d.fn = Callable()
				f.call()
			var a: float = 1 - (d.t - d.T) / .22
			d.m.set_instance_shader_parameter("a", a)
			if a <= 0:
				d.m.queue_free()
				decals.erase(d)
var spikes := []
var sg: CylinderMesh
var sm: Material
func erupt(x: float, z: float, s := 1.0):
	if spikes.size() > 60:
		return
	if sg == null:
		sg = CylinderMesh.new()
		sg.top_radius = 0
		sg.bottom_radius = .24
		sg.height = 2.3
		sg.radial_segments = 6
		sm = load("res://mat/root.tres")
	var m := MeshInstance3D.new()
	m.mesh = sg
	m.material_override = sm
	add_child(m)
	x += randf_range(-.5, .5)
	z += randf_range(-.5, .5)
	var k := s * randf_range(.7, 1.2)
	m.scale = Vector3.ONE * k
	m.rotation = Vector3(randf_range(-.5, .5), randf() * 6, randf_range(-.5, .5))
	var y := Game.H(x, z)
	m.position = Vector3(x, y - 1.3, z)
	spikes.append(m)
	var t := create_tween()
	t.tween_property(m, "position:y", y + .7 * k, .11)
	t.tween_interval(.55)
	t.tween_property(m, "position:y", y - 1.6, .5)
	t.tween_callback(func(): spikes.erase(m); m.queue_free())
static func inside(ty: int, x: float, z: float, size: float, yaw: float, w: float, p: Vector3, r := .35) -> bool:
	var dx := p.x - x
	var dz := p.z - z
	var d := Vector2(dx, dz).length()
	if ty == 0:
		return d < size + r * .4
	if ty == 3:
		return d < size + r * .3 and d > size * w - r * .3
	var f := dx * sin(yaw) + dz * cos(yaw)
	var s := absf(dx * cos(yaw) - dz * sin(yaw))
	return (d < size and absf(angle_difference(yaw, atan2(dx, dz))) < w + .12) if ty == 1 else (f > -r and f < size and s < w * size + r * .5)
