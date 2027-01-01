class_name Mini extends Foe
## The three villains you meet before Morthael. Each has their own blows, a second half, and last words.
static var WHO := {
	"garrick": {"hp": 1650, "per": 200, "dmg": 92, "pd": 11, "sp": 3.6, "reach": 2.6, "wind": 1., "h": 2.3, "s": 1.12, "name": "Garrick Vane", "title": "The Man Who Held the Gate", "idle": "HeavyIdle", "walk": "HeavyWalking", "run": "HeavyRunning", "gold": 160, "xp": 260,
		"moves": [{"k": "fan", "max": 3.6, "r": 3.5, "w": 1.1, "wind": .95, "ready": ["Heavy1", 0., .75], "hit": ["Heavy1", .55, 1.3], "rec": .7}, {"k": "fan", "max": 3.8, "r": 3.3, "w": 3.1, "wind": 1.15, "ready": ["HeavyCharge", 0., .8], "hit": ["HeavySpin", .40, 1.3], "rec": .9, "m": 1.1}, {"k": "dash", "min": 4., "max": 11., "r": 9., "w": .16, "wind": 1.05, "ready": ["HeavyCharge", 0., .9], "hit": ["HeavyRelease", .2, 1.3], "rec": .75, "m": 1.25},
			{"k": "fan", "max": 4.4, "r": 4.4, "w": .40, "wind": .62, "ready": ["SlashCharge", 0., 1.4], "hit": ["Stab1", .2, 1.5], "rec": .5, "m": .85},
			{"k": "leap", "min": 4.5, "max": 12., "r": 3.0, "wind": .55, "ready": ["CrouchIdle", 0., 1.], "hit": ["HeavyJumpAttack", 0., .8], "rec": 1.0, "m": 1.2}]},
	"orsa": {"hp": 1750, "per": 140, "dmg": 84, "pd": 7, "sp": 2.7, "reach": 2.4, "wind": 1., "h": 2.3, "s": 1.05, "name": "Orsa", "title": "The Bell-Widow", "idle": "w_mourn", "walk": "LightWalking", "run": "LightWalking", "gold": 220, "xp": 420,
		"moves": [{"k": "toll", "max": 14., "r": 2.1, "wind": 1.25, "ready": ["k_Spellcast_Raise", 0., .8], "hit": ["k_Spellcast_Long", .3, 1.], "rec": .9}, {"k": "bolt", "min": 3., "max": 14., "wind": .9, "ready": ["k_Spellcast_Long", 0., 1.1], "hit": ["k_Spellcast_Shoot", .2, 1.], "rec": .7}, {"k": "ring", "max": 5., "r": 4.6, "wind": 1.3, "ready": ["k_2H_Melee_Attack_Chop", 0., .42], "hit": ["k_2H_Melee_Attack_Chop", .7, 1.2], "rec": 1.1, "m": 1.15},
			{"k": "blink", "max": 14., "r": 3.4, "wind": .85, "ready": ["k_Spellcasting", 0., 1.2], "hit": ["k_Spellcast_Raise", .6, 1.4], "rec": .8, "m": 1.},
			{"k": "cross", "max": 13., "r": 12., "w": .10, "wind": 1.1, "ready": ["k_Spellcast_Raise", 0., 1.], "hit": ["k_Spellcast_Long", .4, 1.2], "rec": .9, "m": .95}]},
	"aldric": {"hp": 1600, "per": 120, "dmg": 62, "pd": 6, "sp": 3.0, "reach": 3.0, "wind": 1., "h": 2.9, "s": 1.25, "name": "Ser Aldric", "title": "The Rootbound Knight", "idle": "HeavyIdle", "walk": "HeavyWalking", "run": "HeavyRunning", "gold": 300, "xp": 520,
		"moves": [{"k": "fan", "max": 4.2, "r": 4.3, "w": 1.0, "wind": 1.05, "ready": ["Heavy2", 0., .5], "hit": ["Heavy2", .3, 1.2], "rec": .8}, {"k": "ring", "max": 6., "r": 3.8, "wind": 1.25, "ready": ["HeavyCharge", 0., .7], "hit": ["HeavyRelease", .3, 1.2], "rec": 1.2, "m": 1.25}, {"k": "roots", "min": 4., "max": 15., "r": 15., "w": .06, "wind": 1.15, "ready": ["HeavyCharge", 0., .8], "hit": ["HeavyRelease", .3, 1.1], "rec": .9},
			{"k": "leap", "min": 4., "max": 12., "r": 3.6, "wind": .7, "ready": ["CrouchIdle", 0., 1.], "hit": ["HeavyJumpAttack", 0., .7], "rec": 1.1, "m": 1.25},
			{"k": "fan", "max": 4.4, "r": 4.0, "w": 3.1, "wind": .95, "ready": ["HeavyCharge", 0., 1.], "hit": ["HeavySpin", .4, 1.3], "rec": .8, "m": 1.05},
			{"k": "dash", "min": 4., "max": 12., "r": 10., "w": .16, "wind": .95, "ready": ["HeavyCharge", 0., 1.], "hit": ["HeavyUppercut", .5, 1.2], "rec": .8, "m": 1.15}]}}
var mv := {}
var chain := 0 # blows still to come without a rest
var half := false
var last_mv := {}
func born(k: String, x: float, z: float, lv: int, yw := 0.) -> Mini:
	type = k
	c = WHO[k]
	level = lv
	position = Vector3(x, Game.H(x, z), z)
	home = position
	yaw = yw
	c = c.duplicate()
	grit = Game.grit(lv)
	c.dmg *= (1. + .2 * grit) * Trials.HARD.get(k, 1.) * Gear.par_hit(lv)
	c.pd *= Trials.HARD.get(k, 1.) * Gear.par_hit(lv)
	var soft := tamed(k, lv, (c.hp + c.per * lv) * (1.1 + .45 * grit) * Trials.HARD.get(k, 1.) * Gear.par_hp(lv), c.dmg + c.pd * lv)
	soft *= Trials.reborn(k)
	c.dmg *= soft.y
	c.pd *= soft.y
	hp = roundf(soft.x * (c.hp + c.per * lv) * (1.1 + .45 * grit) * Trials.HARD.get(k, 1.) * Trials.learned() * Gear.par_hp(lv) * (1. + .15 * int(Game.S.get("exile", 0))) * Game.I.party.tough())
	top = hp
	def = 18 + 2 * lv
	h = c.h
	r = .5
	awake = true
	summoned = true
	cool = 1.2
	return self
## Somebody from the first villages was made for level 5. Met again far above that, in the second exile or a rematch, he is as strong as the villains who live at that level, and not three times as strong.
const USUAL := [[5, 3380., 165.], [20, 5000., 190.], [30, 8600., 255.], [40, 12000., 300.], [50, 16000., 345.], [60, 21500., 445.], [74, 29000., 525.], [104, 47000., 740.]] # level, health, one blow
static func tamed(k: String, lv: int, health_: float, blow_: float) -> Vector2:
	var g := Game.I
	if g == null or g.deep or not Trials.READY.has(k) or lv <= int(Trials.READY[k].lv) + 4 or int(Game.S.get("exile", 0)) < 1 and Trials.again.is_empty():
		return Vector2.ONE
	var i := 0
	while i < USUAL.size() - 2 and lv > USUAL[i + 1][0]:
		i += 1
	var u := clampf((lv - USUAL[i][0]) / float(USUAL[i + 1][0] - USUAL[i][0]), 0., 1.)
	return Vector2(minf(1., lerpf(USUAL[i][1], USUAL[i + 1][1], u) / health_), minf(1., lerpf(USUAL[i][2], USUAL[i + 1][2], u) / blow_))
func worth() -> int:
	return 0 # paid out with the victory
func wants(d: float) -> bool:
	return cool <= 0 and (Game.I.state == "play" or Game.I.party.on) and c.moves.any(func(m): return d >= m.get("min", 0.) and d <= m.max)
func on_hit(s: int):
	if hp <= 0:
		return
	if remote:
		fl_t = .10
		return
	fl_t = .10
	poise += 1 + s
	if not half and hp < top * .5:
		half = true
		turn_half()
	if poise > 16 + 14 * grit:
		poise = 0
		exposed = 2.2 - .5 * grit
		t = exposed
		chain = 0
		kv = Vector3.ZERO
		Game.fx.drop(dec)
		dec = null
		fly = {}
		a.position.y = 0
		Game.ui.say("%s is off balance. Strike now." % c.name, 2)
		hsm.dispatch(&"hit")
func turn_half():
	Game.I.voice(self, c.name, Tale.LINES[type].half)
	Words.next_ = 10.
	Game.fx.play("bell" if type == "orsa" else "heavy")
	Game.I.helpers(type)
func in_stagger():
	act("HurtIdle", .12, 1., 0, true)
## Nobody can learn this by heart. The same blow may come early or late, may be a trick, and never twice in a row.
var seen := [] # the last blows used
var trick := 0. # when this many seconds are left, he changes his mind
var orb := 1. # which way he circles
var orb_t := 0.
var fly := {} # a leap on its way
var mood := 0. # above 0: keep away, below 0: press
func wd() -> float:
	return mv.wind * Game.D.DIFF[Game.S.diff][1] * (.82 if half else 1.) * (1. - .24 * grit) * (.72 if chain > 0 else 1.)
func pick(d: float) -> Dictionary:
	var o: Array = c.moves.filter(func(m): return d >= m.get("min", 0.) and d <= m.max)
	if o.is_empty():
		return c.moves[0]
	var w := []
	var all := 0.
	for m in o:
		var v := 1.
		var ago := seen.rfind(m)
		if ago >= 0:
			v = [.35, .05][ago] if seen.size() > 1 else .05
		if who.get("pot") != null and who.pot > 24. and m.k in ["dash", "leap", "blink", "bolt"]: # drinking in front of him is a bad idea
			v *= 5.
		w.append(v)
		all += v
	var r := randf() * all
	for i in o.size():
		r -= w[i]
		if r <= 0:
			return o[i]
	return o[-1]
func do_chase(dt: float):
	orb_t -= dt
	if orb_t <= 0:
		orb_t = randf_range(.5, 1.8)
		orb = 1. if randf() < .5 else -1.
		mood = randf_range(-1., 1.)
	if c.has("legend") and not awake or who.dead > 0 or cool <= 0 or dist() > 8.:
		super(dt)
		return
	if who.get("pot") != null and who.pot > 24.3 and dist() < 11. and cool > .15:
		cool = .1
	# between blows he circles, steps in, steps out, changes his mind
	cool -= dt
	var d := dist()
	var py := dir()
	yaw += angle_difference(yaw, py) * minf(1, dt * 7)
	var a_ := orb * (1.35 if mood > -.3 else .7)
	var s: float = c.sp * (.42 + .25 * absf(mood))
	if mood > .55 and d < 5.:
		a_ = PI - orb * .7
	elif d > 5.5:
		a_ = orb * .5
	walk(py + a_, s, dt)
	legs()
func in_wind():
	var d := dist()
	mv = pick(d)
	last_mv = mv
	seen.append(mv)
	if seen.size() > 2:
		seen.pop_front()
	t = wd()
	trick = 0.
	var r := randf()
	if r < .12 + .16 * grit and mv.k in ["fan", "dash", "ring"] and chain <= 0:
		trick = t * randf_range(.35, .6)
	elif r < .42: # holds it, to catch an early roll
		t *= randf_range(1.2, 1.5)
	elif r > .82 and half: # or lets go at once
		t *= .82
	yaw = dir()
	act(mv.ready[0], .15, mv.ready[2] / maxf(.6, t), mv.ready[1], true)
	tempo = a.ap.speed_scale if a.ap else 1.
	full = t
	var p := position
	var hurt := func(m := 1.):
		return (c.dmg + c.pd * level) * mv.get("m", 1.) * m
	match mv.k:
		"leap", "blink":
			var to: Vector3 = who.position + who.get("vel") * .35 if who.get("vel") is Vector3 else who.position
			if mv.k == "leap":
				var v := to - p
				v.y = 0
				to = p + v.limit_length(mv.max)
				fly = {"a": p, "b": to, "t": 0.}
				dec = Game.fx.warn(0, to.x, to.z, mv.r, 0, t + .42)
			else:
				var q := Vector2.from_angle(randf() * TAU) * 1.6
				fly = {"a": p, "b": to + Vector3(q.x, 0, q.y), "t": 0.}
				Game.fx.play("whisper")
				Game.fx.burst(p + Vector3.UP, 30, "#bcd4ff", 3, 1.5, .14, .9, -1)
				dec = Game.fx.warn(0, fly.b.x, fly.b.z, mv.r, 0, t)
		"cross":
			Game.fx.play("bell")
			var P: Vector3 = who.position
			var a0 := randf() * PI
			var n := 3 if half else 2
			for i in n:
				var q := a0 + i * PI / n
				var x: float = P.x - sin(q) * mv.r * .5
				var z: float = P.z - cos(q) * mv.r * .5
				var dm: float = hurt.call()
				Game.fx.warn(2, x, z, mv.r, q, t + i * .22, mv.w, func():
					Game.fx.play("crit", .7)
					for k in 7: Game.fx.burst(Vector3(x + sin(q) * k * mv.r / 6., Game.H(x + sin(q) * k * mv.r / 6., z + cos(q) * k * mv.r / 6.) + .4, z + cos(q) * k * mv.r / 6.), 6, "#bcd4ff", 3, 1.8, .12, .6, 1)
					Game.I.blow(2, x, z, mv.r, q, mv.w, dm, Vector3(x, 0, z)), "#9ab8ff")
		"fan":
			dec = Game.fx.warn(1, p.x, p.z, mv.r, yaw, t, mv.w)
		"dash":
			dec = Game.fx.warn(2, p.x, p.z, mv.r, yaw, t, mv.w)
		"ring":
			dec = Game.fx.warn(0, p.x, p.z, mv.r, 0, t)
		"bolt":
			Game.fx.play("whisper")
		"toll":
			Game.fx.play(mv.get("snd", "bell"))
			var hue: String = mv.get("c", "#bcd4ff")
			var P: Vector3 = who.position
			var n := 7 if half else 5
			for i in n:
				var q := Vector2.ZERO if i == 0 else Vector2.from_angle(randf() * TAU) * randf_range(2.6, 6.)
				var x := P.x + q.x
				var z := P.z + q.y
				var dm: float = hurt.call()
				Game.fx.warn(0, x, z, mv.r, 0, t + i * .16, 1, func(): Game.fx.play("crit", .7); Game.fx.burst(Vector3(x, Game.H(x, z) + .3, z), 16, hue, 5, 2.2, .13, .7, 2); Game.I.blow(0, x, z, 2.1, 0, 1, dm, Vector3(x, 0, z)), mv.get("c", "#9ab8ff"))
		"roots":
			Game.fx.play("root")
			var n := 5 if half else 3
			for i in n:
				var q := yaw + (i - (n - 1) / 2.) * .36
				var dm: float = hurt.call(.9)
				Game.fx.warn(2, p.x, p.z, mv.r, q, t, mv.w, func():
					for j in range(1, 11): Game.fx.erupt(p.x + sin(q) * j * 1.4, p.z + cos(q) * j * 1.4, .8)
					Game.I.blow(2, p.x, p.z, 15., q, .06, dm, p, true), "#7dff9a")
func do_wind(dt: float):
	t -= dt
	heft_up(1. - t / full)
	if mv.k in ["bolt", "toll"]:
		yaw += angle_difference(yaw, dir()) * minf(1, dt * 5)
	walk(yaw, 0, dt)
	if trick > 0 and t < trick: # it was a trick
		trick = 0.
		Game.fx.drop(dec)
		dec = null
		free_token()
		cool = randf_range(.05, .35)
		hsm.dispatch(&"release")
		return
	if mv.k == "blink" and not fly.is_empty() and t < .32:
		position = Vector3(fly.b.x, Game.H(fly.b.x, fly.b.z), fly.b.z)
		Game.I.push_out(self, .5)
		reset_physics_interpolation()
		Game.fx.burst(position + Vector3.UP, 30, "#bcd4ff", 3, 1.5, .14, .9, -1)
		fly = {}
		yaw = dir()
	if t <= 0:
		trick = -1.
		hsm.dispatch(&"release")
func in_strike():
	dec = null
	if trick == 0.: # tricked: straight into something else
		t = .16
		exposed = 0.
		mv = mv.duplicate()
		mv.k = "none"
		return
	t = mv.rec * (1. if chain <= 0 else .62)
	exposed = mv.rec if chain <= 0 else 0. # only the last blow leaves an opening
	act(mv.hit[0], .06, mv.hit[2], mv.hit[1], true)
	tempo = a.ap.speed_scale if a.ap else 1.
	var dm: float = (c.dmg + c.pd * level) * mv.get("m", 1.)
	var p := position
	match mv.k:
		"fan":
			Game.fx.play("heavy")
			Game.I.blow(1, p.x, p.z, mv.r, yaw, mv.w, dm, p, mv.w > 2)
		"dash":
			Game.fx.play("heavy")
			Game.I.blow(2, p.x, p.z, mv.r, yaw, mv.w, dm, p, true)
		"leap":
			Game.fx.play("dodge")
		"ring", "blink":
			Game.fx.play("slam")
			Game.I.shake(.45)
			Game.fx.burst(p + Vector3.UP * .2, 34, "#b9a88a" if type != "orsa" else "#bcd4ff", 7, 1.1, .2, .8, 6)
			Game.I.blow(0, p.x, p.z, mv.r, 0, 1, dm, p, true)
		"bolt":
			for i in ([-.3, 0., .3] if half else [0.]):
				Game.I.shoot(p, yaw + i, dm * .8)
func land_():
	a.position.y = 0
	position = Vector3(fly.b.x, Game.H(fly.b.x, fly.b.z), fly.b.z)
	Game.I.push_out(self, .5)
	fly = {}
	Game.fx.play("slam")
	Game.I.shake(.5)
	Game.fx.burst(position + Vector3.UP * .2, 34, "#b9a88a", 7, 1.1, .2, .8, 6)
	Game.I.blow(0, position.x, position.z, mv.r, 0, 1, (c.dmg + c.pd * level) * mv.get("m", 1.), position, true)
func do_strike(dt: float):
	t -= dt
	if mv.k != "none":
		heft_down(mv.rec * (1. if exposed > 0 else .62) - t)
	if mv.k == "leap" and not fly.is_empty():
		fly.t += dt
		var u := minf(1., fly.t / .42)
		var q: Vector3 = fly.a.lerp(fly.b, u * u * (3. - 2. * u))
		position = Vector3(q.x, Game.H(q.x, q.z), q.z)
		a.position.y = sin(u * PI) * 2.2
		if u >= 1.:
			land_()
		return
	var k: float = t / mv.rec
	walk(yaw, (mv.r / (mv.rec * .55) if k > .45 else 0.) if mv.k == "dash" else (1.4 if k > .6 and mv.k == "fan" else 0.), dt)
	if t <= 0:
		if mv.k == "none":
			cool = 0.02
			chain = maxi(chain, 1)
			hsm.dispatch(&"done")
			return
		if chain <= 0 and who.get("dodge") != null and who.dodge > .15 and randf() < .35 + .4 * grit: # he saw you roll, and follows it
			chain = 1
		cool = (randf_range(.5, 1.1) if half else randf_range(.9, 1.7)) * (1. - .45 * grit)
		if chain > 0: # one blow runs into the next
			chain -= 1
			cool = randf_range(.03, .22)
		elif randf() < (.15 + .5 * grit) * (1.25 if half else 1.):
			chain = 1 if grit < .45 else randi_range(1, 2)
			cool = .1
		hsm.dispatch(&"done")
func in_dead():
	free_token()
	Game.fx.drop(dec)
	fly = {}
	a.position.y = 0
	t = -2.6
	collision_mask = 0
	remove_from_group("foe")
	act("Die1", .1, .8, 0, true)
	Game.fx.play("die")
	Game.I.stop = .3
	Game.I.mini_down(self)
