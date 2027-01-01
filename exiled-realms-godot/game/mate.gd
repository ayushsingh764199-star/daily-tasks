class_name Mate extends Ally
## A hero without a player, for an empty place in the party. The phone that opened the game thinks for it; other phones see it like any friend.
## It follows, fights what the player has woken, steps out of red shapes, and helps anybody who falls. It never opens a grave, a gate or a chest: those are yours.
const PUNCH := .62 # its blows are lighter than a player's, so the player still decides the fight
const LEASH := 17. # how far from the player it will chase something
const FAR := 34. # further away than this it catches up at once
var num := 0
var move := {}
var combo := 0
var rest := 0. # seconds until it attacks again
var stun := 0.
var inv := 0.
var dy := 0.
var foe: Node3D
var foe_t := 0.
var help_t := 0.
var swirl := 0. # which side it circles to
var det := 0.
var jam := 0.
var sip := 0. # seconds until the next potion
var fit_t := 0.
var atk := 1.
var def := 0.
var buff := 0.
var absorb := 0.
var absorb_t := 0.
var spell := 6. # seconds until the next special attack
var turn_ := 0
var away := false # he took them: they are not here at all
var post := Vector3.INF # a place to stand, whatever else is going on
var seen := [] # warnings it has already made up its mind about
func _ready():
	super()
	fit()
	hp = top
	swirl = 1. if num % 2 else -1.
	tag.text = who
	tag.modulate = Color("#b9c6d6")
## As strong and as well dressed as the player, whatever they earn.
func fit():
	level = int(Game.S.level)
	var part := hp / maxf(1., top)
	var H: Dictionary = Heroes.ALL[hero]
	top = roundf(Game.health(level) * H.hp)
	hp = top * part if hp > 0 else 0.
	atk = Game.attack(level, int(Game.S.weapon), int(Game.S.get("temper", 0))) * PUNCH * H.atk * (1. + .04 * Tree_.r("lead"))
	def = roundf((Tale.ARMOUR[Game.S.armour][2] + level * .6) * H.def) + Gear.sum("def")
	dress(int(Game.S.armour) + 10 * Gear.pack(), int(Game.S.weapon))
## Its place in the group: at the player's sides, never straight behind, where the camera is.
func slot() -> float:
	return Game.P.yaw + (1.7 + .3 * ((num - 1) / 2)) * (1. if num % 2 else -1.)
## Next to the player, on its feet.
func rally(full := false):
	var P := Game.P
	var w := slot()
	position = Walls.push(P.position + Vector3(sin(w), 0, cos(w)) * (1.9 + .25 * num), .42)
	position.y = Game.H(position.x, position.z)
	set_meta("ok", position)
	yaw = P.yaw
	vel = Vector3.ZERO
	move = {}
	dodge = 0.
	stun = 0.
	foe = null
	if full:
		dead = 0.
		hp = top
		sip = 0.
	reset_physics_interpolation()
func hurt(n: float, from, big := false):
	if dead > 0 or inv > 0 or away:
		return
	n *= Game.D.DIFF[Game.S.diff][0] * (1. + .12 * int(Game.S.get("exile", 0)))
	var d := maxf(1., roundf(n * 100 / (100 + Game.GUARD * def) * (.5 if buff > 0 else 1.)))
	var s := minf(absorb, d)
	absorb -= s
	hp -= d - s
	inv = .45
	Game.fx.bleed(position + Vector3.UP * 1.2, Vector3.ZERO if from == null else (position - from).normalized(), .35, "red")
	if hp <= 0:
		hp = 0
		dead = .01
		move = {}
		dodge = 0
		a.play("Die1", .1, 1, 0, true)
		Game.ui.say("%s is down. Stand next to them to help them up." % who, 4)
	elif big or move.is_empty():
		stun = .5 if big else .26
		move = {}
		a.play("Hurt1" if randf() < .5 else "Hurt2", .06, .9 if big else 1.6, 0, true)
		if from != null:
			vel = Vector3(position.x - from.x, 0, position.z - from.z).normalized() * (6. if big else 2.5)
func stand(part: float):
	dead = 0.
	hp = top * part
	inv = 2.
	Calls.next_ = 0.
	Calls.say(self, "up")
	a.play(gaits("HeavyIdle"), .3)
	Game.fx.burst(position + Vector3.UP, 20, "#ffd27a", 2.5, 1.5, .1, .8, -1)
static func flat(v: Vector3) -> float:
	return Vector2(v.x, v.z).length()
func pick():
	foe = null
	var bs := 1e9
	var P := Game.P
	var B = Game.I.boss
	for f in Game.I.targets():
		var seal: bool = f.is_in_group("seal")
		if f is Foe and (not f.awake or f.c.get("prey")):
			continue
		if B and B.sealed() and not seal and f == B:
			continue
		var p: Vector3 = f.global_position
		if flat(p - P.position) > LEASH and not B:
			continue
		var s := flat(p - position) - (3. if P.lock == f else 0.) - (2. if f == foe else 0.) - (4. if seal else 0.) + num * .3
		if s < bs:
			bs = s
			foe = f
func gaits(n: String) -> String:
	return Heroes.anim(hero, n) if hero != "kael" else Game.P.anim(n) if Game.P.hero == "kael" else n
func swing(n: String):
	var m: Dictionary = Heroes.moves(hero, n) if hero != "kael" else Game.P.moves(n) if Game.P.hero == "kael" else Player.MOVES[n]
	move = {"m": m, "n": n, "t": 0., "hit": [], "done": hero == "kael"}
	if hero != "kael":
		Heroes.start(self, hero, n)
		if n == Heroes.skills(hero)[3].id:
			Calls.say(self, "ult")
	a.play(m.an, .10, m.sp, m.from, true)
	if position.distance_to(Game.P.position) < 14:
		Game.fx.play("swing")
func land_blow(f, co: float, st: int):
	if hero == "seraphina":
		Heroes.chill(self, f)
	co *= 1.25 if Heroes.has(f, "mark") else 1.
	var B: bool = f.is_in_group("boss")
	var seal: bool = f.is_in_group("seal")
	var n := 1 if seal else Game.damage(atk * randf_range(.94, 1.06), co, f.def, (1.6 if f.exposed > 0 else 1.) * (.2 if B and f.sealed() else 1.))
	if f is Aurevon:
		n = maxi(1, int(n * Aurevon.SHARE))
		f.by_them += n
	f.hp -= n
	if not seal:
		Game.ui.num(f.global_position + Vector3.UP * minf(f.h, 3) * .85, str(n), "#9fb4c8")
	Game.fx.burst(f.global_position + Vector3.UP * minf(1.4, f.h * .5), 6, "#ff7a3a", 4, 1, .08, .4)
	Game.fx.wound(f, (f.global_position - position).normalized(), co)
	f.on_hit(mini(st, 1))
	if f.hp <= 0:
		if f is Foe and f.dealt.is_empty():
			f.dealt[Game.ME] = 1 # prizes go to the players, never to a companion
		f.die()
## A red shape under its feet: it sees most of them in time, not all.
func danger() -> bool:
	seen = seen.filter(func(d): return Game.fx.decals.has(d))
	for d in Game.fx.decals:
		if d.fn == null or d.T - d.t > .34 or d.T - d.t <= 0 or seen.any(func(e): return is_same(e, d)):
			continue
		if Fx.inside(d.ty, d.x, d.z, d.r, d.yaw, d.w, position, .5):
			seen.append(d)
			if randf() < .72:
				dy = atan2(position.x - d.x, position.z - d.z) if d.ty == 0 else d.yaw + PI / 2 * swirl
				return true
	return false
func fallen() -> Node3D:
	var b: Node3D = null
	for h in Game.I.heroes():
		if h != self and h.dead > .8 and flat(h.position - position) < 24 and (b == null or h == Game.P):
			b = h
	return b
func tick(dt: float):
	var G := Game.I
	var P := Game.P
	if away:
		visible = false
		tag.visible = false
		vel = Vector3.ZERO
		return
	fit_t -= dt
	if fit_t <= 0:
		fit_t = 1.
		fit()
	inv = maxf(0, inv - dt)
	rest = maxf(0, rest - dt)
	pot = maxf(0, pot - dt)
	sip = maxf(0, sip - dt)
	buff = maxf(0, buff - dt)
	spell = maxf(0, spell - dt)
	absorb_t -= dt
	if absorb_t <= 0:
		absorb = 0.
	crouch = P.crouch and foe == null
	tag.text = who + ("  (down)" if dead > 0 else "")
	tag.modulate = Color("#ff9a8a") if dead > 0 else Color("#b9c6d6")
	var lens := G.cam.global_position.distance_to(position + Vector3.UP * 1.5) if G.cam else 9.
	visible = G.home == null and not G.deep is Stair and G.state != "film" and (lens > 2.7 or G.state != "play") # nobody stands in front of the camera
	tag.visible = lens > 4.5
	if G.home or G.deep is Stair or G.state in ["film", "cine"]:
		vel = Vector3.ZERO
		return
	if dead > 0:
		dead += dt
		if dead > 20. and P.dead <= 0: # nobody came: it gets up by itself
			stand(.3)
		return
	if flat(position - P.position) > FAR:
		rally()
	foe_t -= dt
	if foe_t <= 0 or not is_instance_valid(foe) or foe.hp <= 0:
		foe_t = .5
		pick()
	if foe == null:
		hp = minf(top, hp + top * .05 * dt)
	elif hp < top * .35 and sip <= 0:
		sip = 25.
		pot = 1.
		hp = minf(top, hp + top * .25)
		Game.fx.burst(position + Vector3.UP * .8, 12, "#ff7a6a", 1.2, 1.5, .09, .9, -1)
	var want := Vector3.ZERO
	if stun > 0:
		stun -= dt
		want = vel * exp(-6 * dt)
	elif dodge > 0:
		dodge -= dt
		want = Vector3(sin(dy), 0, cos(dy)) * 8.4 * clampf(dodge / .3, .25, 1.)
	elif danger():
		move = {}
		dodge = .58
		inv = .34
		yaw = dy
		a.play("Roll", .08, 1.32, 0, true)
	elif not move.is_empty():
		want = strike(dt)
	else:
		want = go(dt)
	step(want, dt)
func strike(dt: float) -> Vector3:
	var m: Dictionary = move.m
	move.t += dt
	var t: float = move.t
	if is_instance_valid(foe) and t < m.hit[0]:
		yaw = lerp_angle(yaw, atan2(foe.global_position.x - position.x, foe.global_position.z - position.z), minf(1, dt * 9))
	if t >= m.hit[0] and not move.done:
		move.done = true
		Heroes.beat(self, hero, move.n)
	if t >= m.hit[0] and t <= m.hit[1] + .02 and m.has("reach"):
		for f in Game.I.targets():
			var v: Vector3 = f.global_position - position
			var d: float = flat(v) - f.r
			if f in move.hit or d > m.reach or (f is Foe and (f.c.get("prey") or not f.awake)):
				continue
			if d < .5 or absf(angle_difference(yaw, atan2(v.x, v.z))) < m.get("arc", .5) / 2 + .35:
				move.hit.append(f)
				land_blow(f, m.co, m.get("st", 0))
	if t >= m.len:
		combo += 1
		move = {}
		if combo % 3 and is_instance_valid(foe) and foe.hp > 0 and flat(foe.global_position - position) - foe.r < near_() + .6:
			swing(["a1", "a2", "a3"][combo % 3])
		else:
			combo = 0
			rest = randf_range(.5, 1.3) * (.4 if is_instance_valid(foe) and foe.exposed > 0 else 1.)
			swirl = 1. if randf() < .5 else -1.
	if m.step < 0 or m.step > 9.: # a dash or a leap back
		return Vector3(sin(yaw), 0, cos(yaw)) * (m.step * .8 if t < m.hit[1] else 0.)
	return Vector3(sin(yaw), 0, cos(yaw)) * (1.6 if t < m.hit[1] and is_instance_valid(foe) and flat(foe.global_position - position) - foe.r > 1.3 else 0.)
## How close it wants to be for an ordinary blow.
func near_() -> float:
	return Heroes.ALL[hero].reach
## Special attacks: what this hero is for in the group.
func special() -> bool:
	if hero == "kael" or spell > 0 or level < Game.OPENS[0] or not move.is_empty():
		return false
	var hurt_ := Game.I.heroes().filter(func(h): return h.dead <= 0 and h.hp < Heroes.most(h) * .55 and flat(h.position - position) < 13)
	var busy_: bool = is_instance_valid(foe) and foe.hp > 0 and flat(foe.global_position - position) - foe.r < near_() + 3.
	var full: bool = level >= Game.OPENS[3]
	var n := ""
	match hero:
		"celestia":
			n = "daybreak" if full and hurt_.size() > 1 else "mend" if hurt_.size() else ["bindlight", "gild"][turn_ % 2] if busy_ else ""
		"ravenna":
			n = "" if not busy_ else "requiem" if full and hurt_.size() > 1 else ["tether", "crescent"][turn_ % 2]
		"azrael":
			n = "" if not busy_ else "prism" if hurt_.size() else ["seal", "arc", "collapse" if full else "seal"][turn_ % 3]
		"seraphina":
			n = "" if not busy_ else ["lattice", "glacial", "verdict" if full else "lattice"][turn_ % 3]
		"lyra":
			n = "" if not busy_ else ["mark", "snare", "storm" if full else "mark"][turn_ % 3]
		"draven":
			n = "" if not busy_ else ["bind", "slip", "hunt" if full else "bind"][turn_ % 3]
		"ragnar":
			n = "" if not busy_ else "stone" if hp < top * .5 else ["ring", "well", "worldbreak" if full else "ring"][turn_ % 3]
	if n == "":
		return false
	turn_ += 1
	spell = 24. if n in ["hunt", "storm", "verdict", "requiem", "daybreak", "collapse", "worldbreak"] else 13.
	swing(n)
	return true
## Where it walks when nothing else is going on.
func go(dt: float) -> Vector3:
	var P := Game.P
	var h := fallen()
	if h:
		var v := h.position - position
		if flat(v) > 1.7:
			help_t = 0.
			return turn_to(v, 6.2, dt)
		help_t += dt
		if fmod(help_t, .3) < dt:
			Game.fx.burst(h.position + Vector3.UP * .5, 5, "#ffd27a", 1.2, 1., .09, .7, -1)
		if help_t > 3.:
			help_t = 0.
			if h == P:
				Game.I.party.stand(.45)
				Game.ui.say("%s helped you up." % who, 3)
			elif h is Mate:
				h.stand(.45)
			else:
				Game.I.party.up_by.rpc_id(h.peer, who)
		return Vector3.ZERO
	help_t = 0.
	if post != Vector3.INF:
		var v := post - position
		if flat(v) > .7:
			return turn_to(v, 6.4, dt)
		return Vector3.ZERO
	if special():
		return Vector3.ZERO
	if is_instance_valid(foe) and foe.hp > 0:
		var v: Vector3 = foe.global_position - position
		var d: float = flat(v) - foe.r
		var n_ := near_()
		if hero == "draven" and foe is Foe and d < 5. and rest > 0: # he goes round to the back
			var b: Vector3 = foe.global_position - Vector3(sin(foe.yaw), 0, cos(foe.yaw)) * (foe.r + 1.6) - position
			if flat(b) > .8:
				return turn_to(b, 5., dt)
		if n_ > 4. and d < n_ * .45: # archers and mages step back
			yaw = lerp_angle(yaw, atan2(v.x, v.z), minf(1, dt * 8))
			if rest <= 0:
				swing("a1")
			return -Vector3(v.x, 0, v.z).normalized() * 3.
		if rest <= 0:
			if d < n_:
				swing("a1")
				return Vector3.ZERO
			return turn_to(v, 6. if d > 3.5 else 3.6, dt)
		# between blows: keep a little distance and walk round it, so nobody stands in one heap
		yaw = lerp_angle(yaw, atan2(v.x, v.z), minf(1, dt * 7))
		var f := Vector3(v.x, 0, v.z).normalized()
		return f * clampf(d - maxf(3., n_ * .8), -1.8, 5.) + Vector3(f.z, 0, -f.x) * swirl * 1.3
	var w := slot()
	var to_ := P.position + Vector3(sin(w), 0, cos(w)) * (2.3 + .35 * num) - position
	var l := flat(to_)
	if l < (.6 if speed > .5 else 1.8):
		return Vector3.ZERO
	return turn_to(to_, clampf(maxf(P.speed + (l - 1.5) * .8, 1.3), 1.3, 1.6 if P.crouch else 11.), dt)
func turn_to(v: Vector3, s: float, dt: float) -> Vector3:
	var w := atan2(v.x, v.z)
	if det > 0: # something is in the way: walk along it
		det -= dt
		w += swirl * 1.35
	yaw = lerp_angle(yaw, w, minf(1, dt * 8))
	return Vector3(sin(w), 0, cos(w)) * s
func step(want: Vector3, dt: float):
	vel = vel.lerp(want, minf(1, dt * 10))
	var o := position
	for h in Game.I.heroes(): # not inside each other
		if h != self:
			var q: Vector3 = position - h.position
			var l := flat(q)
			if l < .85 and l > .01 and h.dead <= 0:
				vel += Vector3(q.x, 0, q.z) / l * (.85 - l) * 60. * dt
	var n := clampi(ceili(vel.length() * dt / .15), 1, 6)
	for i in n:
		position = Walls.push(position + Vector3(vel.x, 0, vel.z) * dt / n, .40)
	Game.I.bound(self)
	position.y = lerpf(o.y, Game.H(position.x, position.z), minf(1, dt * 16))
	speed = flat(position - o) / maxf(dt, .001)
	if flat(want) > 1.5 and speed < flat(want) * .35 and move.is_empty() and dodge <= 0 and stun <= 0:
		jam += dt
		if jam > .3:
			jam = 0.
			det = randf_range(.6, 1.6)
			swirl = -swirl if randf() < .35 else swirl
	else:
		jam = maxf(0, jam - dt)
	a.rotation.y = yaw
	if move.is_empty() and dodge <= 0 and stun <= 0:
		gait()
func gait():
	var back := vel.dot(Vector3(sin(yaw), 0, cos(yaw))) < -.3
	if crouch:
		a.play("CrouchIdle" if speed < .25 else "r_sneak", .22, 1. if speed < .25 else speed)
	elif speed < .3:
		a.play(gaits("HeavyIdle") if foe else "h_stand" if Game.S.weapon >= 0 else "w_stand", .28)
	elif speed < 2.5:
		a.play(gaits("HeavyWalking"), .22, (-1. if back else 1.) * speed / 1.45)
	else:
		var n := gaits("HeavyRunning")
		a.play(n, .20, speed / (4.2 if n[0] == "L" else 5.6))
## The same list a real player's phone sends, so the others can draw it.
func pose() -> Array:
	return [position.x, position.y - (40. if away else 0.), position.z, yaw, a.real, a.ap.speed_scale, a.count, 0., 0., 0., hp, top, dead, dodge, pot, crouch, int(Game.S.armour), int(Game.S.weapon), level, hero]
