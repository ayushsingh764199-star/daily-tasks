class_name Ally extends Node3D
## A friend's hero, as their own phone tells us it moves.
const TINTS := [Color(1, 1, 1), Color(.72, .86, 1.12), Color(1.12, .82, .70), Color(.78, 1.08, .80), Color(1.08, .80, 1.08), Color(1.12, 1.06, .72), Color(.70, 1.02, 1.05), Color(.92, .84, .78)]
var who := ""
var peer := 0
var a: Actor
var yaw := 0.
var hp := 1.
var top := 1.
var dead := 0.
var pot := 0.
var dodge := 0.
var vel := Vector3.ZERO
var speed := 0.
var crouch := false
var mounted = null
var jy := 0.
var r := .42
var level := 1
var to := Vector3.ZERO
var to_yaw := 0.
var gear := ""
var hero := "kael"
var n := -1
var tag: Label3D
var pit := 0.
var tw := 0.
var out := Vector3.INF # where he was last under the open sky
var word := ""
var word_t := 0.
var quiet := 0. # seconds since we last heard from them
func _ready():
	tag = Label3D.new()
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 44
	tag.outline_size = 12
	tag.pixel_size = .0042
	tag.no_depth_test = true
	tag.position.y = 2.35
	add_child(tag)
	dress(0, -2)
func dress(ar: int, w: int):
	var suit := ar / 10
	ar = ar % 10
	var k := "%s/%d/%d/%d" % [hero, ar if hero == "kael" else 0, w, suit]
	if k == gear:
		return
	gear = k
	if a:
		a.queue_free()
	a = Actor.new(Heroes.model(hero, ar), TINTS[(peer if peer > 0 else 1 - peer) % TINTS.size()] if hero == "kael" else Color.WHITE)
	add_child(a)
	a.scale = Vector3.ONE * Heroes.size(hero)
	Heroes.arm(a, hero, w)
	Gear.paint(a, suit)
	a.play("w_stand", 0)
	n = -1
## [x, y, z, yaw, motion, speed, count, height above ground, lean, waist, hp, top, dead, dodge, pot, crouch, armour, weapon, level]
func hear(d: Array):
	quiet = 0
	to = Vector3(d[0], d[1], d[2])
	if to.x < 900.:
		out = to
	to_yaw = d[3]
	jy = d[7]
	pit = d[8]
	tw = d[9]
	hp = d[10]
	top = maxf(1, d[11])
	if d[12] > 0 and dead <= 0:
		Game.ui.say("%s is down. Stand next to them to help them up." % who, 4)
	dead = d[12]
	dodge = d[13]
	pot = d[14]
	crouch = d[15]
	level = d[18]
	hero = Heroes.ok(d[19])
	dress(d[16], d[17])
	if d[6] != n or a.real != d[4]:
		var again: bool = d[6] != n and n >= 0
		n = d[6]
		if a.ap.has_animation(d[4]):
			a.real = d[4]
			a.flow.start(.2)
			if again and a.ap.current_animation == d[4]:
				a.ap.stop(true)
			a.ap.play(d[4], 0)
	a.ap.speed_scale = clampf(d[5], -3, 3)
	if position.distance_to(to) > 9:
		position = to
	tag.text = ("“%s”\n" % word if word_t > 0 else "") + who + ("  (down)" if dead > 0 else "")
	tag.modulate = Color("#ff9a8a") if dead > 0 else Color("#e8dcc0")
func tick(dt: float):
	quiet += dt
	word_t -= dt
	var o := position
	position = position.lerp(to, 1 - exp(-14 * dt))
	vel = vel.lerp((position - o) / maxf(dt, .001), minf(1, dt * 8))
	speed = Vector2(vel.x, vel.z).length()
	yaw = lerp_angle(yaw, to_yaw, 1 - exp(-14 * dt))
	a.rotation.y = yaw
	a.position.y = jy
	a.flow.pitch = lerpf(a.flow.pitch, pit, minf(1, dt * 10))
	a.flow.twist = lerp_angle(a.flow.twist, tw, minf(1, dt * 10))
