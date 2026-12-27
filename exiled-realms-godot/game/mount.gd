class_name Mount extends Node3D
## Bramble, the horse. Comes when called, carries the hero, and waits where it is left.
var a: Actor
var yaw := 0.
var sp := 0.
var ph := 0.
var coming := false
var ridden := false
var r := .8
var stepd := 0.
var g := 0.
func _ready():
	a = Actor.new("horse")
	add_child(a)
## His armour is what has been made for him: none, quilted, steel, or silver with a cloth of blossom.
func dress():
	var k := "horse%d" % mini(3, int(Game.S.craft.get("barding", 0))) if int(Game.S.craft.get("barding", 0)) else "horse"
	if a.kind != k:
		a.queue_free()
		a = Actor.new(k)
		add_child(a)
	var c: Array = Side.COATS[Game.S.coat]
	var t: Color = Color(c[1]) * (c[2] if c.size() > 2 else 1.)
	t.a = 1
	a.mat.set_shader_parameter("tint", t)
func call_in():
	var P := Game.P
	Game.fx.play("whistle" if ResourceLoader.exists("res://audio/sfx/x_whistle.ogg") else "ui", 1.6)
	if position.distance_to(P.position) > 26 or not visible:
		for q in [PI, 2.6, -2.6, 2.1, -2.1, 1.5]:
			var w: float = Game.I.cam_yaw + q
			var x := clampf(P.position.x + sin(w) * 20, Valley.X - 330 if Valley.in_() else -330., Valley.X + 330 if Valley.in_() else 330.)
			var z := clampf(P.position.z + cos(w) * 20, -460, 204)
			if Game.wet(x, z) > .5:
				continue
			position = Vector3(x, Game.H(x, z), z)
			if Game.I.clear_way(position, P.position):
				break
		reset_physics_interpolation()
	coming = true
	visible = true
func tick(dt: float):
	var P := Game.P
	if ridden:
		position = P.position
		yaw = P.yaw
		sp = P.speed
		position.y = P.position.y
	elif coming:
		var v := P.position - position
		var d := Vector2(v.x, v.z).length()
		yaw += angle_difference(yaw, atan2(v.x, v.z)) * minf(1, dt * 5)
		sp = lerpf(sp, 8.5 if d > 6 else 3.2, minf(1, dt * 3))
		position += Vector3(sin(yaw), 0, cos(yaw)) * sp * dt
		Game.I.push_out(self, .6)
		position.y = Game.H(position.x, position.z)
		if d < 2.1:
			coming = false
			P.ride(self)
	else:
		sp = lerpf(sp, 0, minf(1, dt * 5))
	visible = position.distance_to(Game.I.cam.global_position) < 70
	if visible:
		legs(dt)
	a.rotation.y = yaw
	if sp > 1:
		stepd += sp * dt
		if stepd > 1.5:
			stepd = 0
			Game.fx.play("step", .7)
			if sp > 6:
				Game.fx.burst(position - Vector3(sin(yaw), 0, cos(yaw)) * .8, 4, "#8a7a66", 1.4, .5, .16, .6, 1)
func legs(dt: float):
	ph += dt * (2.2 + sp * .95)
	var rr := clampf((sp - 3) / 4, 0, 1)
	var w := clampf(sp, 0, 1)
	var A := lerpf(.30, .60, rr) * w
	var off := [0, .55, PI, PI + .55] if rr > .5 else [0, PI, PI * 1.5, PI * .5]
	var L := {}
	g += ((1. if sp < .1 and fmod(Time.get_ticks_msec() * .001, 14.) > 7 and not ridden else 0.) - g) * minf(1, dt * 1.2)
	var tm := Time.get_ticks_msec() * .001
	var n := 0
	for b in [["fuR", "fmR", "fdR"], ["fuL", "fmL", "fdL"], ["buR", "bmR", "bdR"], ["buL", "bmL", "bdL"]]:
		var p: float = ph + off[n]
		var c := maxf(0, cos(p)) * w
		L[b[0]] = [-sin(p) * A, 0, 0]
		L[b[1]] = [(1.0 if n < 2 else -.45) * c * A, 0, 0]
		L[b[2]] = [(.9 if n < 2 else 1.3) * c * A, 0, 0]
		n += 1
	L["neck"] = [.05 * sin(ph * 2) * w + .25 * rr + .95 * g, .08 * sin(tm * .5) * (1 - g), 0]
	L["head"] = [-.12 * rr + .25 * g + .04 * sin(tm * 1.3), .08 * sin(tm * .7), 0]
	L["chest"] = [.045 * sin(ph) * rr, 0, 0]
	a.pose(L, 1 - exp(-14 * dt))
	a.position.y = .07 * absf(sin(ph)) * rr
