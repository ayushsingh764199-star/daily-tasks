class_name Weather extends Node3D
## Clear skies, clouds, rain and fog in the green lands. Which one it is comes only from the day and the hour, so friends see the same sky.
## The desert has its sandstorms, the mountains their snow, the wasteland its ash and the jungle its own rain.
enum {CLEAR, CLOUD, RAIN, FOG}
const ODDS := {0: [0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 3], 1: [0, 0, 0, 0, 0, 1, 1, 2, 2, 3], 5: [0, 0, 0, 1, 2, 2, 2, 3, 3, 3]}
const BLEND := 16. # seconds from one sky to the next
var rain := 0.
var fog := 0.
var cloud := 0.
var drops: CPUParticles3D
var sound: AudioStreamPlayer
var forced := -1 # for tests and pictures
static func at(land: int, day: int, hour: float) -> int:
	if not ODDS.has(land) or (land == 0 and day <= 1 and hour < 12.): # the first morning is always fine
		return CLEAR
	var o: Array = ODDS[land]
	return o[absi(hash("%d:%d:%d" % [land, day, int(hour / 3.)])) % o.size()]
func _ready():
	name = "Weather"
	drops = CPUParticles3D.new()
	drops.amount = 90 if Game.I.cfg.gfx == "Very low" else 170 if Game.I.cfg.gfx == "Low" else 320
	drops.lifetime = .62
	drops.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	drops.emission_box_extents = Vector3(9, .6, 9)
	drops.direction = Vector3(.07, -1, .04)
	drops.spread = 1.
	drops.gravity = Vector3.ZERO
	drops.initial_velocity_min = 13.
	drops.initial_velocity_max = 16.
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var q := QuadMesh.new()
	q.size = Vector2(.012, .62)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(.82, .88, .95, .30)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	m.distance_fade_min_distance = 1.5
	m.distance_fade_max_distance = 5.
	q.material = m
	drops.mesh = q
	drops.emitting = false
	add_child(drops)
	sound = AudioStreamPlayer.new()
	var s: AudioStreamOggVorbis = load("res://audio/sfx/x_rain.ogg")
	s.loop = true
	sound.stream = s
	sound.bus = "Sfx"
	sound.volume_db = -60.
	add_child(sound)
## Over the light of the hour. Called every frame after Game.look().
func tick(g: Game, dt: float):
	var w := CLEAR
	if g.boss == null and g.deep == null and g.film == null:
		w = forced if forced >= 0 else at(g.realm, int(g.S.day), float(g.S.time))
	rain = move_toward(rain, 1. if w == RAIN else 0., dt / BLEND)
	fog = move_toward(fog, 1. if w == FOG else .25 if w == RAIN else 0., dt / BLEND)
	cloud = move_toward(cloud, 1. if w in [CLOUD, RAIN] else .6 if w == FOG else 0., dt / BLEND)
	var out := g.home == null and g.film == null and not g.P.under > .3
	drops.emitting = rain > .25 and out
	drops.visible = out
	drops.position = g.cam.global_position + Vector3(0, 6.5, 0) - g.cam.global_basis.z * 3.
	if rain > .01 and not sound.playing:
		sound.play()
	elif rain <= .01 and sound.playing:
		sound.stop()
	sound.volume_db = linear_to_db(maxf(.001, rain * (.5 if g.home == null else .12)))
	if cloud + fog <= .002 or not out:
		return
	var k := smoothstep(0., 1., cloud)
	var f := smoothstep(0., 1., fog)
	var grey: Color = g.env.fog_light_color.lerp(Color("#9aa4ac") * (1. - .78 * g.life.n), .55 * maxf(k, f))
	g.env.fog_light_color = grey
	g.env.fog_density += .0135 * f + .0022 * k # danger signs lie within a few metres and stay clear
	g.sun.light_energy *= 1. - .50 * k - .15 * f
	g.env.ambient_light_energy *= 1. + .10 * k
	for q in ["top", "mid", "low"]:
		g.sky.set_shader_parameter(q, (g.sky.get_shader_parameter(q) as Color).lerp(grey * (.72 if q == "top" else .95), .72 * k))
	g.sky.set_shader_parameter("clouds", lerpf(float(g.sky.get_shader_parameter("clouds")), 1., .85 * k))
	g.sky.set_shader_parameter("disc", float(g.sky.get_shader_parameter("disc")) * (1. - .95 * k))
	g.sky.set_shader_parameter("stars", float(g.sky.get_shader_parameter("stars")) * (1. - k))
