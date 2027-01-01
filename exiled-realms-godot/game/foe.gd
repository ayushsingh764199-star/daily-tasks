class_name Foe extends CharacterBody3D
## An ordinary enemy. A small state machine decides what it does: wander, chase, wind up, strike, reel or die.
static var KIND := {
	"raider": {"hp": 150, "per": 22, "dmg": 42, "pd": 9, "sp": 3.5, "reach": 2.0, "wind": .78, "h": 2.15, "name": "Raider", "idle": "LightIdle", "walk": "LightWalking", "run": "LightRunning", "ready": ["SlashCharge", 0., 1.6], "hit": ["SlashRelease", .36, 1.25]},
	"revenant": {"hp": 210, "per": 26, "dmg": 52, "pd": 9, "sp": 3.0, "reach": 2.15, "wind": .92, "h": 2.35, "name": "Thorn Revenant", "idle": "HurtIdle", "walk": "LightWalking", "run": "LightRunning", "ready": ["Slash1", .0, .42], "hit": ["Slash1", .47, 1.2]},
	"wisp": {"hp": 110, "per": 16, "dmg": 40, "pd": 8, "sp": 2.6, "reach": 9.0, "wind": 1.0, "h": 2.4, "name": "Grave Wisp", "idle": "k_Idle", "walk": "k_Idle", "run": "k_Idle", "ready": ["k_Spellcast_Long", 0., 1.1], "hit": ["k_Spellcast_Shoot", .20, 1.0]},
	"archer": {"hp": 110, "per": 16, "dmg": 36, "pd": 8, "sp": 3.2, "reach": 12.0, "wind": 1.05, "h": 2.15, "name": "Raider archer", "idle": "LightIdle", "walk": "LightWalking", "run": "LightRunning", "ready": ["k_Spellcast_Long", 0., 1.2], "hit": ["k_Throw", .30, 1.3]},
	"wolf": {"hp": 90, "per": 14, "dmg": 34, "pd": 7, "sp": 5.4, "reach": 1.9, "wind": .60, "h": 1.35, "name": "Wolf", "beast": true, "idle": "idle", "walk": "walk", "run": "run", "ready": ["low", 0., 1.], "hit": ["bite", 0., 1.]},
	"z1": {"hp": 130, "per": 18, "dmg": 34, "pd": 7, "sp": 2.1, "reach": 1.8, "wind": .95, "h": 2.0, "name": "Shambler", "dead": true, "idle": "HurtIdle", "walk": "k_Walking_C", "run": "k_Walking_C", "ready": ["k_Unarmed_Idle", 0., 1.], "hit": ["k_1H_Melee_Attack_Chop", .28, 1.2]},
	"z2": {"hp": 105, "per": 15, "dmg": 30, "pd": 7, "sp": 6.0, "reach": 1.8, "wind": .55, "h": 2.0, "name": "Runner", "dead": true, "idle": "HurtIdle", "walk": "k_Walking_C", "run": "LightRunning", "ready": ["k_Unarmed_Idle", 0., 1.4], "hit": ["k_1H_Melee_Attack_Slice_Diagonal", .25, 1.5]},
	"z3": {"hp": 380, "per": 42, "dmg": 74, "pd": 11, "sp": 1.9, "reach": 2.5, "wind": 1.15, "h": 2.45, "s": 1.24, "name": "Bloated", "dead": true, "idle": "HurtIdle", "walk": "k_Walking_C", "run": "k_Walking_C", "ready": ["k_2H_Melee_Attack_Chop", 0., .4], "hit": ["k_2H_Melee_Attack_Chop", .62, 1.2]},
	"deer": {"hp": 70, "per": 9, "dmg": 0, "pd": 0, "sp": 7.4, "reach": 1., "wind": 1., "h": 1.5, "name": "Deer", "beast": true, "prey": true, "idle": "idle", "walk": "walk", "run": "run", "ready": ["low", 0., 1.], "hit": ["low", 0., 1.]},
	"boar": {"hp": 210, "per": 24, "dmg": 56, "pd": 9, "sp": 4.4, "reach": 2.1, "wind": .85, "h": 1.25, "name": "Boar", "beast": true, "idle": "idle", "walk": "walk", "run": "run", "ready": ["low", 0., 1.], "hit": ["bite", 0., 1.]}}
var type: String
var c: Dictionary
var a: Actor
var level := 1
var hp := 1.
var top := 1.
var def := 14.
var r := .42
var h := 2.2
var awake := false
var summoned := false
var exposed := 0.
var home: Vector3
var yaw := 0.
var t := 0.
var cool := 1.
var tok := false
var dec = null
var kv := Vector3.ZERO
var held_ := false
var poise := 0.
var wander = null
var det := 0.
var ds := 1.
var jam := 0.
var turns_ := 0 # how many times in a row something was in the way
var near_ := 1e9 # the closest it has come to the hero in this chase
var lost := 0. # seconds without getting closer
var sp := 0.
var hsm: Hsm
var fl := false
var st := {}
var hitdone := false
var via := [] # corners to walk through first, such as the gate
var job := ""
var grit := 0.
var elite := [] # model, name, size, health times
var mode := "idle"
var bst := {"ph": 0., "g": 0., "k": 0.}
var shootr := false
var fl_t := 0.
var dealt := {} # how much damage each hero did, for sharing the prizes
var pack := {} # the herd it walks with: {"p": place}
var who: Node3D = Game.P # the hero it is after
var who_t := 0.
var nid := 0 # its number on the other phones
var remote := false # another phone thinks for it
var npos := Vector3.ZERO
var nyaw := 0.
var nup := 0.
var scared := 0. # animals that run away
static var tokens := 0
var turn_at := 0 # the last moment in which he really used his turn
## People play their motions; animals only remember which one, and Beast works out the legs.
func act(n: String, blend := .18, speed := 1.0, from := 0.0, again := false):
	if c.get("beast"):
		if mode != n:
			mode = n
			bst.k = 0.
	else:
		a.play(n, blend, speed, from, again)
	if nid and Game.I.party.on:
		Game.I.party.acted(self, n, blend, speed, from, again)
## Weight: the arm goes up fast and then hangs, the blow falls faster than it rose, and he needs a moment to gather himself.
var tempo := 1. # the plain speed of the clip that is playing
func heft_up(u: float):
	if a and a.ap and not c.get("beast"):
		a.ap.speed_scale = tempo * lerpf(1.5, .5, clampf(u, 0, 1))
func heft_down(e: float):
	if a and a.ap and not c.get("beast"):
		a.ap.speed_scale = tempo * (1.22 if e < .2 else lerpf(1., .68, clampf((e - .2) / .35, 0, 1)))
func grow(e: Array) -> Foe:
	elite = e
	c = c.duplicate()
	c.name = e[1]
	c.h *= e[2]
	h = c.h
	c.reach *= lerpf(1, e[2], .7)
	grit = Game.grit(level)
	c.dmg *= 1.25 + .3 * grit
	hp = roundf(hp * e[3] * (1. + .6 * grit))
	top = hp
	r *= e[2]
	return self
## Blades grow more slowly than health did, so at high levels every raider took twenty blows. Now it is seven to ten all the way.
static func ease_(lv: int) -> float:
	return 1. / (1. + .02 * maxi(0, lv - 11))
func setup(k: String, x: float, z: float, lv: int, on := false) -> Foe:
	type = k
	c = KIND[k]
	level = lv
	position = Vector3(x, Game.H(x, z), z)
	home = position
	yaw = randf() * TAU
	hp = roundf((c.hp + c.per * lv) * ease_(lv) * (1. + .15 * int(Game.S.get("exile", 0))))
	top = hp
	def = 12 + 2 * lv
	h = c.h
	awake = on
	summoned = on
	fl = k in ["wisp", "echo"]
	shootr = k in ["wisp", "archer", "echo"]
	cool = randf_range(.4, 1.4)
	return self
func _ready():
	add_to_group("foe")
	collision_layer = 0
	collision_mask = 2
	motion_mode = MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new()
	cs.shape = CapsuleShape3D.new()
	cs.shape.radius = .38
	cs.shape.height = 1.7
	cs.position.y = 1
	add_child(cs)
	a = Actor.new(elite[0] if not elite.is_empty() else c.get("model", ["raider", "raider2", "raider3"].pick_random() if type in ["raider", "archer"] else type), c.get("tint", Color.WHITE))
	add_child(a)
	a.scale = Vector3.ONE * (elite[2] if not elite.is_empty() else c.get("s", randf_range(.97, 1.06)))
	if type == "archer" and elite.is_empty():
		a.arm("stick")
	act(c.idle)
	hsm = Hsm.new(self)
	hsm.way("idle", "chase", &"notice")
	hsm.way("chase", "idle", &"lose")
	hsm.way("chase", "wind", &"attack")
	hsm.way("wind", "strike", &"release")
	hsm.way("strike", "chase", &"done")
	hsm.way("stagger", "chase", &"done")
	hsm.way("", "stagger", &"hit")
	hsm.way("", "dead", &"die")
	hsm.start("chase" if awake else "idle")
	if awake and type in ["revenant", "wisp", "echo", "hollow"]: # these rise out of the ground
		Game.fx.burst(position + Vector3.UP * .6, 18, "#6affb0", 2.5, 1.5, .12)
		act("Spawn", 0, 1.2, 0, true)
		cool = 1.6
func to_hero() -> Vector3:
	return who.position - position
func dist() -> float:
	var v := to_hero()
	return Vector2(v.x, v.z).length()
func dir() -> float:
	var v := to_hero()
	return atan2(v.x, v.z)
## How many are striking right now. They are counted anew each time: whoever fell asleep far away, or was taken out of the world in the middle of a blow, holds no turn.
static func turns() -> int:
	var n := 0
	var now_ := Engine.get_physics_frames()
	for f in Game.I.foes():
		if f.tok and f.hp > 0 and now_ - f.turn_at < 20:
			n += 1
	return n
func free_token():
	if tok:
		tok = false
		tokens = maxi(0, tokens - 1)
func on_hit(s: int):
	if hp <= 0:
		return
	if remote:
		fl_t = .12
		return
	awake = true
	fl_t = .12
	poise += 1 + s
	var wind: bool = hsm.now == "wind"
	if (elite.size() or type == "z3") and poise <= 5 + int(7 * grit): # named enemies shrug off small hits
		if not wind:
			kv = Vector3.ZERO
	elif not wind or poise > 3 or s > 0:
		Game.fx.drop(dec)
		dec = null
		free_token()
		poise = 0
		t = .8 if s > 0 else .36
		var v := -to_hero().normalized()
		kv = v * (5. if s > 0 else 2.4)
		hsm.dispatch(&"hit")
	if c.get("prey"):
		scared = 4.
		return
	for f in Game.I.foes():
		if f != self and not f.c.get("prey") and f.position.distance_to(position) < 9:
			f.wake()
func wake():
	awake = true
	if hsm.now == "idle":
		hsm.dispatch(&"notice")
func die():
	if remote:
		hp = 1
		return
	if Game.I.party.host:
		Game.I.party.fell(self, worth())
	if hsm.now != "dead":
		hp = 0
		hsm.dispatch(&"die")
func worth() -> int:
	return (8 + 2 * level) * (5 if not elite.is_empty() else 1)
## A copy falls when its owner says so.
func fall():
	remote = false
	hp = 0
	collision_mask = 0
	remove_from_group("foe")
	act("Die1", .08, 1.15, 0, true)
	Game.fx.play("die" if self is Mini else "whisper" if type in ["revenant", "wisp", "echo", "hollow"] else "hit")
	var tw := create_tween()
	tw.tween_interval(1.7)
	tw.tween_property(a, "position:y", -1.6, 1.4)
	tw.tween_callback(queue_free)
func net_tick(dt: float):
	var d := position.distance_to(Game.P.position)
	a.visible = d < 62
	npos.y = Game.H(npos.x, npos.z)
	position = position.lerp(npos, 1 - exp(-12 * dt)) if position.distance_to(npos) < 8 else npos
	yaw = lerp_angle(yaw, nyaw, 1 - exp(-12 * dt))
	a.rotation.y = yaw
	a.position.y = lerpf(a.position.y, nup, minf(1, dt * 18))
	a.shadow(d < 24)
	fl_t = maxf(0, fl_t - dt)
	exposed = maxf(0, exposed - dt)
	a.flash(fl_t * 4)
	if c.get("beast"):
		bst.k += dt
		var k: float = bst.k
		Beast.legs(a, bst, sp, dt, 0., minf(1, k * 5) if mode == "low" else 0., maxf(0, 1. - k * 2.4) if mode == "bite" else 0.)
func gone():
	free_token()
	Game.fx.drop(dec)
	queue_free()
# --- states ---
func in_idle():
	t = randf() * 2
	wander = null
func do_idle(dt: float):
	t -= dt
	var P = who
	if c.get("prey"):
		graze(dt)
		return
	var see := (4.2 if P.crouch else 9. if Game.S.step < 3 and type == "raider" else 11.) * (1.35 if type == "wolf" else .7 if type == "boar" else 1.)
	if dist() < see and P.dead <= 0:
		awake = true
		Game.fx.play({"raider": "talk", "archer": "talk", "wolf": "howl", "boar": "growl"}.get(type, "whisper"))
	if awake:
		hsm.dispatch(&"notice")
		return
	if not pack.is_empty(): # a herd drifts along together
		var q := Vector2(pack.p.x + home.x - position.x, pack.p.y + home.z - position.z)
		if q.length() > 1.6:
			walk(atan2(q.x, q.y), minf(1.5, .5 + q.length() * .2), dt)
			yaw += angle_difference(yaw, atan2(q.x, q.y)) * minf(1, dt * 2)
		else:
			walk(yaw, 0, dt)
		legs()
		return
	var far := Vector2(position.x - home.x, position.z - home.z).length() > 12
	if t <= 0:
		t = randf_range(2, 5)
		wander = atan2(home.x - position.x + randf_range(-6, 6), home.z - position.z + randf_range(-6, 6)) if far or randf() < .6 else null
	if wander != null:
		walk(wander, 3. if far else 1.1, dt)
		yaw += angle_difference(yaw, wander) * minf(1, dt * 3)
	else:
		walk(yaw, 0, dt)
	legs()
## Deer: eat, look about, and run from anybody who is near and not crouching.
func graze(dt: float):
	awake = false
	var P = who
	var d := dist()
	scared = maxf(0., scared - dt)
	if P.dead <= 0 and d < (3.6 if P.crouch else 15. if P.mounted else 11. if P.speed > 3. else 7.):
		scared = 2.6
	if scared > 0:
		var w: float = dir() + PI + sin(Time.get_ticks_msec() * .001 + home.x) * .35
		yaw += angle_difference(yaw, w) * minf(1, dt * 6)
		walk(yaw, c.sp, dt)
		home = position
	else:
		if t <= 0:
			t = randf_range(3, 8)
			wander = atan2(home.x - position.x + randf_range(-9, 9), home.z - position.z + randf_range(-9, 9)) if randf() < .5 else null
		if wander != null:
			walk(wander, 1.1, dt)
			yaw += angle_difference(yaw, wander) * minf(1, dt * 2)
		else:
			walk(yaw, 0, dt)
	legs()
func in_chase():
	cool = maxf(cool, .35)
func do_chase(dt: float):
	cool -= dt
	var d := dist()
	var py := dir()
	if c.get("prey"):
		awake = false
		hsm.dispatch(&"lose")
		return
	if who.dead > 0 or (not summoned and pack.is_empty() and Vector2(position.x - home.x, position.z - home.z).length() > (90 if c.get("legend") else 34)):
		awake = false
		hp = top
		hsm.dispatch(&"lose")
		return
	yaw += angle_difference(yaw, py) * minf(1, dt * 6)
	var want: float = 6.5 if fl else 9. if shootr else c.reach * .8
	var s := 0.
	var mv := py
	if d > want + .3:
		s = c.sp * (.45 if cool > .6 and d < 5 and not shootr else 1.)
	elif d < want - (1.8 if fl else 3. if shootr else .7):
		s = -1.3
	if cool > 0 and d < 5.5:
		mv += (1. if home.x > 0 else -1.) * .9
		if s == 0:
			s = 1.
	if not via.is_empty():
		var q: Vector3 = via[0] - position
		q.y = 0
		if d < 9 or q.length() < 2.2:
			via.pop_front() if d >= 9 else via.clear()
		else:
			yaw += angle_difference(yaw, atan2(q.x, q.z)) * minf(1, dt * 6)
			walk(atan2(q.x, q.z), c.sp * 1.35, dt)
			legs()
			return
	if summoned and d > 13:
		s *= 1.35
	wall_t -= dt
	if wall_t <= 0.: # a wall between the two, and neither can strike
		wall_t = .4
		walled = d < 9. and who.position.y - Game.H(who.position.x, who.position.z) < 1. and not Game.I.clear_way(position, who.position)
	stuck_ = stuck_ + dt if walled else 0.
	if stuck_ > 7. and come(true):
		return
	if d < near_ - .6 or d < 7:
		near_ = d
		lost = 0.
		if d < 7:
			turns_ = 0
	else:
		lost += dt
	if summoned and lost > 9 and d > 9 and come():
		return
	if wants(d):
		tok = true
		turn_at = Engine.get_physics_frames()
		tokens += 1
		hsm.dispatch(&"attack")
		return
	walk(mv, s, dt)
	legs()
## Stuck behind a house or a fence: walk in from another side, where nobody is looking.
var walled := false
var wall_t := 0.
var stuck_ := 0.
func come(close := false) -> bool:
	lost = 7.
	stuck_ = 5.
	var P: Vector3 = who.position
	var cam := get_viewport().get_camera_3d()
	if cam and cam.is_position_in_frustum(position + Vector3.UP) and Game.I.clear_way(cam.global_position, position + Vector3.UP * 1.4):
		return false
	for k in 12:
		var q := Vector2.from_angle(randf() * TAU) * (randf_range(6, 12) if close else randf_range(11, 17))
		var p := Vector3(P.x + q.x, 0, P.z + q.y)
		p.y = Game.H(p.x, p.z)
		if absf(p.y - P.y) > 3 or (cam and cam.is_position_in_frustum(p + Vector3.UP)):
			continue
		if not Game.I.clear_way(P + Vector3.UP, p + Vector3.UP) or not Game.I.clear_way(p + Vector3.UP * 9, p + Vector3.UP * .5):
			continue
		if Walls.push(p, .5).distance_to(p) > .05 or Game.wet(p.x, p.z) > .4:
			continue
		position = p
		stuck_ = 0.
		walled = false
		via.clear()
		near_ = 1e9
		lost = 0.
		det = 0.
		turns_ = 0
		reset_physics_interpolation()
		return true
	return false
func wants(d: float) -> bool:
	return cool <= 0 and d < (11. if fl else 13. if shootr else c.reach + .5) and (Game.I.state == "play" or Game.I.party.on) and turns() < 2 + Game.I.party.allies.size()
func in_wind():
	t = c.wind * Game.D.DIFF[Game.S.diff][1] * (1. - .22 * grit)
	act(c.ready[0], .15, c.ready[2] / Game.D.DIFF[Game.S.diff][1], c.ready[1], true)
	tempo = a.ap.speed_scale if a.ap else 1.
	full = t
	if shootr:
		Game.fx.play("whisper" if fl else "swing")
	else:
		dec = Game.fx.warn(1, position.x, position.z, c.reach + .75, dir(), t, .85)
		yaw = dir()
var full := 1. # how long this wind-up is
func do_wind(dt: float):
	t -= dt
	heft_up(1. - t / full)
	if shootr:
		yaw += angle_difference(yaw, dir()) * minf(1, dt * 6)
	walk(yaw, 0, dt)
	if t <= 0:
		hsm.dispatch(&"release")
func in_strike():
	t = .55
	dec = null
	act(c.hit[0], .06, c.hit[2], c.hit[1], true)
	tempo = a.ap.speed_scale if a.ap else 1.
	if shootr:
		Game.I.shoot(position, yaw, c.dmg + c.pd * level, not fl)
	else:
		Game.fx.play("growl" if c.get("beast") else "swing")
		Game.I.blow(1, position.x, position.z, c.reach + .75, yaw, .85, c.dmg + c.pd * level, position)
func do_strike(dt: float):
	t -= dt
	heft_down(.55 - t)
	walk(yaw, 0. if t <= .35 or shootr else 6. if c.get("beast") else 1.6, dt)
	if t <= 0:
		free_token()
		cool = randf_range(1.1, 2.2) * (.75 - .35 * grit if not elite.is_empty() else 1.)
		hsm.dispatch(&"done")
func in_stagger():
	act("Hurt1" if randf() < .5 else "Hurt2", .05, 1.3 if t < .5 else .7, 0, true)
func do_stagger(dt: float):
	t -= dt
	velocity = kv * maxf(0, t) * 3
	var o := position
	move_and_slide()
	if not Game.I.can_go(o, position.x, position.z): # a blow does not throw it over an edge or up a cliff
		position = o
	position.y = lerpf(o.y, Game.H(position.x, position.z), minf(1, dt * 14)) # another body under it must not lift it into the air
	if t <= 0:
		cool = maxf(cool, .35)
		hsm.dispatch(&"done")
func in_dead():
	free_token()
	Game.fx.drop(dec)
	t = 0
	collision_mask = 0
	remove_from_group("foe")
	act("Die1", .08, 1.15, 0, true)
	if Game.I.deep:
		Game.S.gold += roundi((4 + randi() % 7) * (0. if c.get("beast") else 1.) * Game.boon("gold"))
	elif not (Game.I.party.live() and position.distance_to(Game.P.position) > 120 and not has_meta("camp")):
		Game.I.spoils.from(self)
	if Game.I.party.live() and position.distance_to(Game.P.position) > 120: # a friend did this, far away: it is his
		Game.I.quests.fell(self)
	else:
		Game.I.add_xp(worth())
		Game.I.killed(self)
	if type in ["revenant", "wisp", "echo", "hollow"]:
		Game.fx.play("whisper")
func do_dead(dt: float):
	t += dt
	if randf() < .3:
		Game.fx.burst(position + Vector3.UP * .4, 2, "#5a4a3a" if type not in ["revenant", "wisp", "echo", "hollow"] else "#f4c8d8" if type in ["echo", "hollow"] else "#7dffb0", .8, 1.5, .1, .8, -1.5)
	if t > 1.6:
		a.position.y -= dt * .8
	if t > 3.0:
		queue_free()
func walk(mv: float, s: float, dt: float):
	if det > 0:
		det -= dt
		mv += ds * 1.35
	sp = lerpf(sp, absf(s), minf(1, dt * 8))
	var v := Vector3(sin(mv), 0, cos(mv)) * s
	for f in Game.I.foes():
		if f != self and f.hp > 0:
			var q: Vector3 = position - f.position
			q.y = 0
			var l := q.length()
			var rr: float = r + f.r + .3
			if l < rr and l > .01:
				v += q / l * (rr - l) * 6
	var o := position
	position = Walls.push(position + v * dt, .38)
	position.y = lerpf(o.y, Game.H(position.x, position.z), minf(1, dt * 14))
	if s > 1.5 and Vector2(position.x - o.x, position.z - o.z).length() < s * dt * .35:
		jam += dt
		if jam > .3:
			jam = 0
			turns_ += 1 # follow the wall one way for longer and longer, then try the other way
			det = minf(5., .8 + turns_ * .5)
			if turns_ > 1 and turns_ % 4 != 0:
				return
			ds = 1. if randf() < .5 else -1.
func legs():
	if sp < .3:
		act(c.idle, .2)
	elif sp < 2.2:
		act(c.walk, .2, sp / 1.4)
	else:
		act(c.run, .18, sp / 4.2)
func tick(dt: float):
	if remote:
		net_tick(dt)
		return
	var pc := Heroes.pace(self)
	if pc < 1. and hp > 0:
		if randf() < .12:
			Game.fx.burst(position + Vector3.UP * .7, 2, "#bfe4ff", .5, .6, .07, .6, 0)
		if pc == 0. or hsm.now in ["idle", "chase"]:
			dt *= pc
			if a.ap and pc == 0.:
				a.ap.speed_scale = 0.
				held_ = true
	elif held_ and a.ap:
		held_ = false
		a.ap.speed_scale = 1.
	who_t -= dt
	if who_t <= 0 or not is_instance_valid(who):
		who_t = randf_range(.6, 1.4)
		who = Game.I.closest(position, who if is_instance_valid(who) else null)
	var d := position.distance_to(Game.P.position)
	var see := d < 62 or position.distance_to(who.position) < 62
	a.visible = see
	if not see and hp > 0 and not summoned: # raiders keep coming even while nobody can see them
		return
	a.shadow(d < 24)
	hsm.update(dt)
	if tok:
		turn_at = Engine.get_physics_frames()
	if c.get("beast"):
		bst.k += dt
		var k: float = bst.k
		Beast.legs(a, bst, sp if hp > 0 else 0., dt, 1. if mode == "idle" and not awake and sin(k * .4) > .3 else 0., minf(1, k * 5) if mode == "low" else 0., maxf(0, 1. - k * 2.4) if mode == "bite" else 0.)
		a.rotation.z = lerpf(a.rotation.z, 1.45 if hp <= 0 else .35 * sin(k * 20) if mode.begins_with("Hurt") and k < .3 else 0., minf(1, dt * 7))
	fl_t = maxf(0, fl_t - dt)
	a.flash(fl_t * 4)
	a.rotation.y = yaw
	if dec and not is_instance_valid(dec.m):
		dec = null
	if dec:
		dec.m.position = Vector3(position.x, 0, position.z)
	if fl and hp > 0:
		a.position.y = .28 + .10 * sin(Time.get_ticks_msec() * .002 + home.x)
		if randf() < .06:
			Game.fx.burst(position + Vector3.UP * .6, 2, "#7de8ff", .4, .6, .10, .9, -.5)
