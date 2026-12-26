class_name Mini extends Foe
## The three villains you meet before Morthael. Each has their own blows, a second half, and last words.
const WHO := {
	"garrick": {"hp": 1100, "per": 170, "dmg": 62, "pd": 9, "sp": 3.6, "reach": 2.6, "wind": 1., "h": 2.3, "s": 1.12, "name": "Garrick Vane", "title": "The Man Who Held the Gate", "idle": "HeavyIdle", "walk": "HeavyWalking", "run": "HeavyRunning", "gold": 160, "xp": 260,
		"moves": [{"k": "fan", "max": 3.6, "r": 3.5, "w": 1.1, "wind": .95, "ready": ["Heavy1", 0., .75], "hit": ["Heavy1", .55, 1.3], "rec": .7}, {"k": "fan", "max": 3.8, "r": 3.3, "w": 3.1, "wind": 1.15, "ready": ["HeavyCharge", 0., .8], "hit": ["HeavySpin", .40, 1.3], "rec": .9, "m": 1.1}, {"k": "dash", "min": 4., "max": 11., "r": 9., "w": .16, "wind": 1.05, "ready": ["HeavyCharge", 0., .9], "hit": ["HeavyRelease", .2, 1.3], "rec": .75, "m": 1.25}]},
	"orsa": {"hp": 1300, "per": 120, "dmg": 60, "pd": 7, "sp": 2.7, "reach": 2.4, "wind": 1., "h": 2.3, "s": 1.05, "name": "Orsa", "title": "The Bell-Widow", "idle": "w_mourn", "walk": "LightWalking", "run": "LightWalking", "gold": 220, "xp": 420,
		"moves": [{"k": "toll", "max": 14., "r": 2.1, "wind": 1.25, "ready": ["k_Spellcast_Raise", 0., .8], "hit": ["k_Spellcast_Long", .3, 1.], "rec": .9}, {"k": "bolt", "min": 3., "max": 14., "wind": .9, "ready": ["k_Spellcast_Long", 0., 1.1], "hit": ["k_Spellcast_Shoot", .2, 1.], "rec": .7}, {"k": "ring", "max": 5., "r": 4.6, "wind": 1.3, "ready": ["k_2H_Melee_Attack_Chop", 0., .42], "hit": ["k_2H_Melee_Attack_Chop", .7, 1.2], "rec": 1.1, "m": 1.15}]},
	"aldric": {"hp": 1450, "per": 115, "dmg": 52, "pd": 6, "sp": 3.0, "reach": 3.0, "wind": 1., "h": 2.9, "s": 1.25, "name": "Ser Aldric", "title": "The Rootbound Knight", "idle": "HeavyIdle", "walk": "HeavyWalking", "run": "HeavyRunning", "gold": 300, "xp": 520,
		"moves": [{"k": "fan", "max": 4.2, "r": 4.3, "w": 1.0, "wind": 1.05, "ready": ["Heavy2", 0., .5], "hit": ["Heavy2", .3, 1.2], "rec": .8}, {"k": "ring", "max": 6., "r": 3.8, "wind": 1.25, "ready": ["HeavyCharge", 0., .7], "hit": ["HeavyRelease", .3, 1.2], "rec": 1.2, "m": 1.25}, {"k": "roots", "min": 4., "max": 15., "r": 15., "w": .06, "wind": 1.15, "ready": ["HeavyCharge", 0., .8], "hit": ["HeavyRelease", .3, 1.1], "rec": .9}]}}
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
	c.dmg *= 1. + .2 * grit
	hp = roundf((c.hp + c.per * lv) * (1.1 + .45 * grit) * (1. + .35 * int(Game.S.get("exile", 0))))
	top = hp
	def = 18 + 2 * lv
	h = c.h
	r = .5
	awake = true
	summoned = true
	cool = 1.2
	return self
func wants(d: float) -> bool:
	return cool <= 0 and Game.I.state == "play" and c.moves.any(func(m): return d >= m.get("min", 0.) and d <= m.max)
func on_hit(s: int):
	if hp <= 0:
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
		Game.ui.say("%s is off balance. Strike now." % c.name, 2)
		hsm.dispatch(&"hit")
func turn_half():
	Game.ui.say("%s: “%s”" % [c.name, Tale.LINES[type].half], 4)
	Game.fx.play("bell" if type == "orsa" else "heavy")
	Game.I.helpers(type)
func in_stagger():
	act("HurtIdle", .12, 1., 0, true)
func wd() -> float:
	return mv.wind * Game.D.DIFF[Game.S.diff][1] * (.82 if half else 1.) * (1. - .24 * grit) * (.72 if chain > 0 else 1.)
func in_wind():
	var d := dist()
	var o: Array = c.moves.filter(func(m): return d >= m.get("min", 0.) and d <= m.max)
	if o.size() > 1:
		o = o.filter(func(m): return m != last_mv)
	mv = o.pick_random() if not o.is_empty() else c.moves[0]
	last_mv = mv
	t = wd()
	yaw = dir()
	act(mv.ready[0], .15, mv.ready[2] / maxf(.6, t), mv.ready[1], true)
	var p := position
	var hurt := func(m := 1.):
		return (c.dmg + c.pd * level) * mv.get("m", 1.) * m
	match mv.k:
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
			var P := Game.P.position
			var n := 7 if half else 5
			for i in n:
				var q := Vector2.ZERO if i == 0 else Vector2.from_angle(randf() * TAU) * randf_range(2.6, 6.)
				var x := P.x + q.x
				var z := P.z + q.y
				var dm: float = hurt.call()
				Game.fx.warn(0, x, z, mv.r, 0, t + i * .16, 1, func(): Game.fx.play("crit", .7); Game.fx.burst(Vector3(x, Game.H(x, z) + .3, z), 16, hue, 5, 2.2, .13, .7, 2); if Fx.inside(0, x, z, 2.1, 0, 1, Game.P.position): Game.P.hurt(dm, Vector3(x, 0, z)), mv.get("c", "#9ab8ff"))
		"roots":
			Game.fx.play("root")
			var n := 5 if half else 3
			for i in n:
				var q := yaw + (i - (n - 1) / 2.) * .36
				var dm: float = hurt.call(.9)
				Game.fx.warn(2, p.x, p.z, mv.r, q, t, mv.w, func():
					for j in range(1, 11): Game.fx.erupt(p.x + sin(q) * j * 1.4, p.z + cos(q) * j * 1.4, .8)
					if Fx.inside(2, p.x, p.z, 15., q, .06, Game.P.position): Game.P.hurt(dm, p, true), "#7dff9a")
func do_wind(dt: float):
	t -= dt
	if mv.k in ["bolt", "toll"]:
		yaw += angle_difference(yaw, dir()) * minf(1, dt * 5)
	walk(yaw, 0, dt)
	if t <= 0:
		hsm.dispatch(&"release")
func in_strike():
	dec = null
	t = mv.rec * (1. if chain <= 0 else .62)
	exposed = mv.rec if chain <= 0 else 0. # only the last blow leaves an opening
	act(mv.hit[0], .06, mv.hit[2], mv.hit[1], true)
	var dm: float = (c.dmg + c.pd * level) * mv.get("m", 1.)
	var p := position
	var P := Game.P
	match mv.k:
		"fan":
			Game.fx.play("heavy")
			if Fx.inside(1, p.x, p.z, mv.r, yaw, mv.w, P.position):
				P.hurt(dm, p, mv.w > 2)
		"dash":
			Game.fx.play("heavy")
			if Fx.inside(2, p.x, p.z, mv.r, yaw, mv.w, P.position):
				P.hurt(dm, p, true)
		"ring":
			Game.fx.play("slam")
			Game.I.shake(.45)
			Game.fx.burst(p + Vector3.UP * .2, 34, "#b9a88a" if type != "orsa" else "#bcd4ff", 7, 1.1, .2, .8, 6)
			if Fx.inside(0, p.x, p.z, mv.r, 0, 1, P.position):
				P.hurt(dm, p, true)
		"bolt":
			for i in ([-.3, 0., .3] if half else [0.]):
				Game.I.shoot(p, yaw + i, dm * .8)
func do_strike(dt: float):
	t -= dt
	var k: float = t / mv.rec
	walk(yaw, (mv.r / (mv.rec * .55) if k > .45 else 0.) if mv.k == "dash" else (1.4 if k > .6 and mv.k == "fan" else 0.), dt)
	if t <= 0:
		cool = (randf_range(.5, 1.1) if half else randf_range(.9, 1.7)) * (1. - .45 * grit)
		if chain > 0: # one blow runs into the next
			chain -= 1
			cool = .08
		elif randf() < (.15 + .5 * grit) * (1.25 if half else 1.):
			chain = 1 if grit < .45 else randi_range(1, 2)
			cool = .1
		hsm.dispatch(&"done")
func in_dead():
	free_token()
	Game.fx.drop(dec)
	t = -2.6
	collision_mask = 0
	remove_from_group("foe")
	act("Die1", .1, .8, 0, true)
	Game.fx.play("die")
	Game.I.stop = .3
	Game.I.mini_down(self)
