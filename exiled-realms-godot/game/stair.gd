class_name Stair extends Veil
## The stair under the ice: 300 steps, and behind each one a round floor with something on it. Every step asks for a little more than the one before; `asks(n)` says how much, and tools/stair_bot.gd shows that each can be done with the gear that `need(n)` names.
const LAST := 300
const HUB := Vector2(3000., 300.) # nothing else is out here
const R := 16.
## Which land each twenty steps remember.
const ORDER := [0, 9, 1, 10, 2, 11, 3, 12, 13, 4, 5, 14, 6, 7, 8]
const HOMELY := ["raider", "wolf", "archer", "revenant", "boar"]
const TYPES := { # how a step is made: title, number of enemies in each wave
	"few": ["A few of them", [3]], "pack": ["Many small feet", [6]], "waves": ["They keep coming", [3, 3, 2]], "big": ["Somebody large", [2]], "twins": ["Two of the same", [0]], "bow": ["Keep moving", [4]], "wall": ["Shoulder to shoulder", [4, 4]], "boss": ["An old acquaintance", [0]]}
const RULES := { # title, what it does, how much harder it makes a step
	"stones": ["the roof comes down", "Stones fall. A ring shows where.", 1.18], "dark": ["in the dark", "You can hardly see your own hand.", 1.10], "dry": ["on an empty flask", "No potions here.", 1.28], "clock": ["against the clock", "The door closes when the time is up.", 1.10], "swift": ["in a hurry", "They are faster than they ought to be.", 1.30], "glass": ["made of glass", "They break sooner, and they cut deeper.", 1.0], "ring": ["on a small floor", "The floor grows smaller while you fight.", 1.12], "hush": ["without your arts", "No special attacks here.", 1.22], "mourn": ["and they remember", "Each one that falls makes the others angrier.", 1.18]}
const FLOOR := ["dstone", "slab", "marble", "root", "basalt", "redst", "astone", "sandst", "adobe", "sandst", "log", "ice", "snow", "slate", "marble"]
const TREE := ["tree_g0", "grove/tree_g0", "valley/tree_b0", "jungle/tree_j0", "caldera/tree_c0", "badland/tree_k0", "under/tree_u0", "atoll/tree_i0", "savanna/tree_p0", "desert/tree_s0", "swamp/tree_w0", "frost/tree_f0", "frost/tree_f1", "waste/tree_a0", "waste/tree_a1"]
const GIFTS := {50: "c:step50", 100: "c:step100", 150: "t:violet", 200: "c:step200", 250: "o:20", 300: "h:doorman"}
const CHARMS := {"step50": ["A brass number 50", "He polishes them on Sundays.", "xp", 18], "step100": ["A brass number 100", "Nobody had ever needed it.", "atk", 11], "step200": ["A brass number 200", "He had to look for it.", "hp", 22]}
const COATS := {"doorman": ["Coat with brass buttons", "7a1f24", .5]}
## What the voice behind the door says.
const DOOR := ["Next.", "Next, please.", "Mind the edge.", "Wipe your feet.", "Name? …No, I know your name.", "You again. Good.", "It’s a quiet day. There’s only you.", "Next. …Sorry. It’s a habit.", "I’ve just swept that one.", "They were here before you. They’ve been very patient.", "Up is that way. You keep choosing down.", "I had a bet on you. With myself."]
var from := Vector3.ZERO
var look_ := 0 # the land that this floor remembers
var waves := [] # what is still to come: lists of kinds
var plan_ := {}
var time_ := 0.
var left_ := 0. # against the clock
var rad := R
var stone_t := 2.
var done_ := 0. # above 0: the step is over, and the page opens when it runs out
var won_ := false
var paid := {}
var m_ := 1. # how much stronger than usual they are here
var ring_: MeshInstance3D
var gate_: Label3D
# --- the numbers ---
static func best() -> int:
	return int(Game.S.get("stair", 0))
static func open_() -> bool:
	return Game.S.step >= Game.I.at("prologue_3b") and int(Game.S.weapon) >= 0
## The level this step is made for. It climbs from 3 to 100 without a jump.
static func level(n: int) -> float:
	return 3. + 97. * (n - 1) / (LAST - 1.)
## The gear of a hero of that level: the same that the villains of the story ask for.
static func gear(l: int) -> Dictionary:
	return {"level": l, "weapon": maxi(Gear.want(l), 1) if l >= 32 else 1 if l >= 16 else 0, "temper": mini(50, roundi(l * .44)) if l > 14 else maxi(0, roundi((l - 4) * .7)), "armour": 0 if l < 5 else 1 if l < 10 else 2}
static func need(n: int) -> Dictionary:
	return gear(int(level(n)))
static func might(l: int) -> float:
	var g := gear(l)
	return Trials.power(l, g.weapon, g.temper, g.armour) * Gear.raw_hp(l) * Gear.raw_hit(l)
## How much a step asks for. A smooth line through what heroes of those levels can do, and a little closer to the limit each time.
static func asks(n: int) -> float:
	var l := level(n)
	var a := int(l)
	return lerpf(log(might(a)), log(might(mini(100, a + 1))), l - a) + log(lerpf(EASY, HARD, (n - 1) / (LAST - 1.)))
static var EASY := .40
static var HARD := .86
static func odds(n: int) -> float: # 1: a fair fight for whoever wears what the last step asks for
	return sqrt(Trials.mine() / exp(asks(n))) * sqrt(HARD)
static func villains() -> Array:
	var l: Array = Mini.WHO.keys().filter(func(k): return Trials.READY.has(k))
	l.sort_custom(func(a, b): return Trials.READY[a].lv < Trials.READY[b].lv if Trials.READY[a].lv != Trials.READY[b].lv else a < b)
	return l
## What waits on a step. Always the same, so that it can be learned.
static func plan(n: int) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash("stair%d" % n)
	var d := n % 10
	var i: int = ORDER[(n - 1) / 20]
	var type: String = ["boss", "few", "pack", "waves", "big", "bow", "pack", "twins", "wall", "big"][d]
	var rules := []
	if n > 3 and d != 1:
		var o := RULES.keys()
		rules.append(o[(n * 4 + n / 10) % o.size()])
		if n > 100 and n % 3 == 0:
			rules.append(o[(n * 4 + n / 10 + 2 + n / 30) % o.size()])
		if n > 200 and n % 4 == 0:
			rules.append(o[(n * 4 + n / 10 + 5 + n / 50) % o.size()])
	var seen := []
	for x in rules:
		if not x in seen and not (type == "boss" and x in ["mourn", "glass", "clock"]) and not (type == "twins" and x == "mourn") and seen.size() < 3:
			seen.append(x)
	if type == "boss" and seen.is_empty() and n > 30:
		seen.append(["dark", "stones", "ring", "dry", "hush"][n / 10 % 5])
	var kinds: Array = HOMELY.duplicate() if i == 0 else Lands.BEASTS[i].duplicate()
	if n < 6:
		kinds = ["raider", "wolf"]
	elif n < 10:
		kinds = ["raider", "wolf", "archer"]
	var w := []
	var c: Array = TYPES[type][1].duplicate()
	if type in ["few", "pack", "waves", "wall"]: # a few more, further down
		for k in c.size():
			c[k] += (1 if n > 60 and type != "pack" else 0) + (1 if n > 180 else 0)
	for q in c:
		var l := []
		for k in q:
			l.append(kinds[(k + r.randi() % 2) % kinds.size()])
		if type == "bow":
			l[0] = "archer"
			l[1] = "wisp" if n > 9 else "archer"
		w.append(l)
	return {"n": n, "land": i, "type": type, "rules": seen, "waves": w, "lv": int(level(n)), "who": villains()[n / 10 - 1] if type == "boss" else Lands.CHIEF[i] if i else ["raider", "revenant"][n / 10 % 2], "sec": 95. + 25. * (w.size() - 1)}
static func title(n: int) -> String:
	var p := plan(n)
	var t: String = Trials.full(p.who) if p.type == "boss" else TYPES[p.type][0]
	return t + ("" if p.rules.is_empty() else ", " + " and ".join(p.rules.map(func(x): return RULES[x][0])))
static func prize(n: int) -> Dictionary:
	var l := int(level(n))
	var again: bool = n <= best()
	var p := {"gold": int((40 + 7 * l) * (1.6 if n % 10 == 0 else 1.)), "xp": int(Game.xp_next(l) * (.16 if n % 10 == 0 else .10)), "ore": 1 + l / 25 if n % 5 == 0 else 0, "diamonds": (1 + l / 40) if n % 10 == 0 else 0, "gift": GIFTS.get(n, ""), "piece": n % 10 == 0}
	return {"gold": p.gold / 5, "xp": p.xp / 5, "ore": 0, "diamonds": 0, "gift": "", "piece": false} if again else p
# --- going in and out ---
static func go(n: int):
	var G := Game.I
	if G.boss or G.mini or not G.fight.is_empty() or (G.party.on and G.party.live()) or G.party.guest():
		Game.ui.say("Not now. The stair takes one at a time.")
		return
	var back := Game.here()
	Game.ui.close_all()
	if G.state == "paused":
		G.state = "play"
	G.leave_home()
	Game.ui.fade_in(func():
		var s := Stair.new()
		G.add_child(s)
		s.from = back
		s.enter(n))
func enter(n: int):
	name = "Stair"
	var G := Game.I
	G.deep = self
	G.wilds.clear()
	G.party.clear_foes()
	G.P.unride()
	Foe.tokens = 0
	rest(true)
	step_(n)
## Up there everybody holds still until he is back: the phone has better things to do.
func rest(on: bool):
	var G := Game.I
	for f in G.folk.values() + G.crowd + G.life.folk:
		if is_instance_valid(f):
			f.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
func step_(n: int):
	var G := Game.I
	clear()
	floor_ = clampi(n, 1, LAST)
	plan_ = plan(floor_)
	if get_child_count() == 0 or look_ != plan_.land:
		look_ = plan_.land
		build()
	Game.AR = HUB
	G.go_to(Vector3(HUB.x, 0, HUB.y + 10.), PI)
	heal()
	gate_.text = str(floor_)
	waves = plan_.waves.duplicate(true)
	time_ = 0.
	left_ = plan_.sec if "clock" in plan_.rules else 0.
	rad = R
	stone_t = 3.
	done_ = 0.
	t = 1.8
	foes = []
	var w: String = " ".join(plan_.rules.map(func(x): return RULES[x][1]))
	Game.ui.toast("Step %d" % floor_, title(floor_) + ("" if w == "" else ".\n" + w), 4.)
	if randf() < .35 and not G.testing:
		G.voice(null, "The Doorman", DOOR.pick_random(), false)
	Game.fx.play("door")
	G.music()
func heal():
	var P := Game.P
	P.dead = 0
	P.hp = Game.stat().hp
	P.mana = Game.stat().mana
	P.stam = 100
	P.regen = []
	P.ward_t = 0
	P.buff = 0
	P.air = false
	P.jy = 0
	P.cd = P.cd.map(func(_x): return 0.) if P.cd is Array else P.cd
	P.settle()
	P.a.play(P.anim("HeavyIdle"), .1)
func clear():
	var G := Game.I
	for f in G.foes():
		if f != G.mini and f.position.x > 900.:
			f.gone()
	if G.mini:
		G.mini.gone()
		G.mini = null
	G.P.lock = null
	Foe.tokens = 0
func leave(w := ""):
	var G := Game.I
	clear()
	G.deep = null
	rest(false)
	heal()
	G.land.visible = true
	G.go_to(from, 0.)
	Game.ui.toast("Back up the stair", "Your best is step %d of %d." % [best(), LAST], 4)
	if w:
		Game.ui.say(w, 7)
	G.setup()
	G.music()
	G.save()
	queue_free()
# --- the fight ---
## What a group can do: health times blows. Only two of them strike at once.
static func threat(l: Array) -> float:
	var a := []
	var h := 0.
	for f in l:
		h += f.top * (100. + f.def) / 100.
		var far: bool = f.shootr
		var hit: float = f.c.dmg + f.c.pd * f.level
		a.append(hit / (f.c.wind + 1.5) * (.62 if far else 1.) if not f is Mini else hit / 1.25)
	a.sort()
	a.reverse()
	var d := 0.
	for k in a.size():
		d += a[k] * [1., .62, .25, .12, .06][mini(k, 4)]
	return h * d * (BOSS if l.any(func(f): return f is Mini) else CROWD)
static var CROWD := .16
static var BOSS := .16
func fill():
	var G := Game.I
	var P := Game.P
	var lv: int = plan_.lv
	var all := [] # the whole step is weighed at once, so that every wave gets its share
	for q in waves:
		var g := []
		for k in q.size():
			g.append(one(q[k], k, q.size(), lv))
		all.append(g)
	if plan_.type == "boss":
		var b := Mini.new().born(plan_.who, HUB.x, HUB.y - 6., lv, 0.)
		all[0].append(b)
	elif plan_.type in ["big", "twins"]:
		for k in 2 if plan_.type == "twins" else 1:
			var b := one(plan_.who, k, 2, lv)
			b.c = b.c.duplicate()
			b.grow([Foe.KIND[plan_.who].get("model", plan_.who), ["The large one", "The other one"][k], 1.4, 2.6])
			all[0].append(b)
	var sum := 0.
	all_ = 0.
	for g in all:
		for f in g:
			f.c = f.c.duplicate()
			if "glass" in plan_.rules and not f is Mini:
				f.top *= .5
				f.c.dmg *= 2.
				f.c.pd *= 2.
			if "swift" in plan_.rules:
				f.c.sp *= 1.35
				f.c.wind *= .8
		if g.size():
			sum += threat(g)
	for x in plan_.rules:
		sum *= RULES[x][2]
	m_ = sqrt(exp(asks(floor_)) / sum) * fix(floor_)
	for g in all:
		for f in g:
			f.top = roundf(f.top * m_)
			all_ += f.top
			f.hp = f.top
			f.c.dmg *= m_
			f.c.pd *= m_
	waves = all
	next_()
## Formulas do not know that a wisp is worse than a wolf. This list does: how the test player fared on each step, put right step by step (tools/stair_tune.py).
static var fixes := []
static func fix(n: int) -> float:
	if fixes.is_empty():
		var f := FileAccess.get_file_as_string("res://game/stair.json")
		fixes = JSON.parse_string(f) if f != "" else range(LAST).map(func(_x): return 1.)
	return float(fixes[n - 1])
func one(k: String, i: int, n: int, lv: int) -> Foe:
	var a := PI + (i - (n - 1) / 2.) * minf(.75, 4.4 / maxi(1, n))
	var f := Foe.new().setup(k, HUB.x + sin(a) * 11.5, HUB.y + cos(a) * 11.5, lv, true)
	f.job = "stair"
	return f
## How much of what was here is still standing.
func left() -> float:
	var a := 0.
	for f in foes:
		if is_instance_valid(f):
			a += maxf(0., f.hp)
	for g in waves:
		for f in g:
			if f is Foe:
				a += f.hp
	return a / maxf(1., all_)
var all_ := 0.
func next_():
	var G := Game.I
	var g: Array = waves.pop_front()
	for f in g:
		G.add_child(f)
		f.reset_physics_interpolation()
		f.yaw = 0.
		if f is Mini:
			G.mini = f
			f.a.rotation.y = 0.
			f.cool = 1.4
			G.P.lock = f
		else:
			f.via = []
		foes.append(f)
	if G.mini:
		G.music()
	Game.fx.play("bell")
func tick(dt: float):
	var G := Game.I
	if done_ > 0.:
		done_ -= dt
		if done_ <= 0.:
			done_ = .6 if G.state != "play" else 1.6 # whoever closes the page, sees it again
			if G.state == "play" and not Game.ui.open in ["stair_end"]:
				Game.ui.screen("stair_end")
		return
	if Game.P.dead > 0:
		return
	if t > 0:
		t -= dt
		if t <= 0:
			fill()
		return
	time_ += dt
	foes = foes.filter(func(f): return is_instance_valid(f) and f.hp > 0)
	hazards(dt)
	for f in foes: # nobody walks off the edge
		var o := Vector2(f.position.x - HUB.x, f.position.z - HUB.y)
		if o.length() > R - .2:
			o = o.normalized() * (R - .2)
			f.position.x = HUB.x + o.x
			f.position.z = HUB.y + o.y
	if foes.is_empty() and G.mini == null:
		if waves.size():
			next_()
		else:
			over(true)
	elif left_ > 0.:
		left_ -= dt
		if left_ <= 0.:
			over(false)
var anger := 0
func hazards(dt: float):
	var P := Game.P
	if "stones" in plan_.rules:
		stone_t -= dt
		if stone_t <= 0.:
			stone_t = 2.6
			var p := P.position + P.vel * .5
			Game.fx.warn(0, p.x, p.z, 2.4, 0, 1.4, 1, func():
				Game.fx.play("slam", .9)
				Game.fx.burst(Vector3(p.x, .4, p.z), 40, "#c8b8a0", 3.2, 1.1, .22, 1.6, 3)
				Game.I.blow(0, p.x, p.z, 2.4, 0, 1, Game.stat().hp * .10, p), "#ffb070")
	if "ring" in plan_.rules:
		rad = maxf(9., rad - dt * .22)
	if ring_:
		ring_.scale = Vector3(rad + .4, 1., rad + .4)
		ring_.visible = "ring" in plan_.rules
	if "mourn" in plan_.rules:
		var n := foes.size()
		if n < anger:
			for f in foes:
				f.c.dmg *= 1.10
				f.c.pd *= 1.10
				Game.fx.burst(f.position + Vector3.UP * 1.6, 14, "#ff5a4a", 1.4, .8, .12, 1.4, 0)
		anger = n
func allows(what: String) -> bool:
	return not (what == "potion" and "dry" in plan_.get("rules", []) or what == "skill" and "hush" in plan_.get("rules", []))
## A villain has fallen here: only a memory of him, so the story does not hear of it.
func mini_out(m: Mini):
	var G := Game.I
	G.mini = null
	G.P.lock = null
	G.P.inv = 3
	foes.erase(m)
	Game.fx.sing("")
func over(win: bool):
	won_ = win
	paid = {}
	var S := Game.S
	Game.P.lock = null
	if win:
		var p := prize(floor_)
		paid = p
		S.gold += p.gold
		S.ore += p.ore
		S.dia += p.diamonds
		if p.piece:
			Gear.add(Gear.make(int(level(floor_)), true))
		if p.gift != "":
			paid.gift = Loot.give(p.gift)
		if not S.has("stair_t"):
			S.stair_t = {}
		var b := float(S.stair_t.get(str(floor_), 0.))
		paid.record = b > 0. and time_ < b
		if b <= 0. or time_ < b:
			S.stair_t[str(floor_)] = snappedf(time_, .1)
		S.stair = maxi(best(), floor_)
		Game.I.add_xp(p.xp)
		Game.fx.play("gem")
		done_ = 1.3
	else:
		clear()
		waves = []
		Game.fx.play("door")
		done_ = .8
	Deeds.check()
	Game.I.save()
	if win and floor_ == LAST and not "film:stair" in S.met and not Game.I.testing:
		S.met.append("film:stair")
		done_ = 99.
		Film.run(end_film(), func(): done_ = .5; Game.I.music())
func fell(): # instead of waking at a waystone
	heal()
	Game.P.position = Vector3(HUB.x, 0, HUB.y + 10.)
	Game.P.reset_physics_interpolation()
	over(false)
	done_ = .4
func bound(b: Node3D):
	var v := Vector2(b.position.x - HUB.x, b.position.z - HUB.y)
	if v.length() > rad - .3:
		v = v.normalized() * (rad - .3)
		b.position.x = HUB.x + v.x
		b.position.z = HUB.y + v.y
	b.set_meta("ok", b.position)
	for f in Game.I.foes():
		if f.hp > 0 and f != b:
			var w := Vector2(b.position.x - f.position.x, b.position.z - f.position.z)
			var l := w.length()
			var r: float = f.r + .42
			if l < r and l > .001:
				b.position.x = f.position.x + w.x / l * r
				b.position.z = f.position.z + w.y / l * r
## The sky of the land that this floor remembers.
func mood():
	var G := Game.I
	var was := Game.realm
	Game.realm = look_
	G.look(1. if look_ == 0 else 0., 0., .35 if "dark" in plan_.get("rules", []) else 0., 0.)
	Game.realm = was
	G.env.fog_density = .11 if "dark" in plan_.get("rules", []) else minf(G.env.fog_density, .004)
	G.env.fog_height_density = 0.
	if "dark" in plan_.get("rules", []):
		G.env.fog_light_color = G.env.fog_light_color.darkened(.72)
		G.env.ambient_light_energy *= .34
		G.sun.light_energy *= .16
		G.env.fog_sky_affect = .94
	G.sun.visible = true
	G.land.visible = false
	G.world.visible = false
# --- the place ---
func mat(k: String) -> Material:
	var m: Material = load("res://mat/%s.tres" % k)
	if m is ShaderMaterial and m.get_shader_parameter("grime") != null: # rain and moss belong on walls, not on a floor in the sky
		m = m.duplicate()
		m.set_shader_parameter("grime", .10)
		m.set_shader_parameter("moss", 0.)
	return m
func many(m: Mesh, mt: Material, l: Array, far := 0.) -> MultiMeshInstance3D:
	var q := MultiMesh.new()
	q.transform_format = MultiMesh.TRANSFORM_3D
	q.mesh = m
	q.instance_count = l.size()
	for i in l.size():
		q.set_instance_transform(i, l[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = q
	if mt:
		n.material_override = mt
	n.position = Vector3(HUB.x, 0, HUB.y)
	if far > 0.:
		n.visibility_range_end = far
	add_child(n)
	return n
func build():
	for c in get_children():
		c.queue_free()
	var o := Vector3(HUB.x, 0, HUB.y)
	var put := func(m: Mesh, mt: Material, p: Vector3, r := Vector3.ZERO) -> MeshInstance3D:
		var n := MeshInstance3D.new()
		n.mesh = m
		n.material_override = mt
		n.position = o + p
		n.rotation = r
		add_child(n)
		return n
	var fm: Material = mat(FLOOR[ORDER.find(look_)])
	var st := SurfaceTool.new() # the floor: rings of slabs, with real corners for the stone to lie on
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rg := RandomNumberGenerator.new()
	rg.seed = 5 + look_
	for k in 9:
		var r0 := k * 1.95
		var r1 := r0 + 1.95
		var n := maxi(6, k * 7)
		for i in n:
			var a0 := i * TAU / n + k * .3
			var a1 := (i + 1) * TAU / n + k * .3
			var tone := rg.randf_range(.72, 1.)
			var P := func(a: float, r: float, e: float, y: float) -> Vector3: return Vector3(sin(a) * (r + e), y, cos(a) * (r + e))
			var g := .035 / maxf(1., r1)
			var c := [P.call(a0 + g, r0, .03, 0.), P.call(a1 - g, r0, .03, 0.), P.call(a1 - g, r1, -.03, 0.), P.call(a0 + g, r1, -.03, 0.)]
			for q in [0, 1, 2, 0, 2, 3]:
				st.set_color(Color(tone, tone, tone))
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(c[q].x, c[q].z) * .45)
				st.add_vertex(c[q])
	st.generate_tangents()
	put.call(st.commit(), fm, Vector3.ZERO)
	var under := CylinderMesh.new()
	under.top_radius = 17.6
	under.bottom_radius = 9.
	under.height = 7.
	under.radial_segments = 28
	put.call(under, mat("dstone"), Vector3(0, -3.55, 0))
	var step := BoxMesh.new() # the stair itself: it comes from above, and it goes on below
	step.size = Vector3(3.4, .34, 1.5)
	var l := []
	for i in 150:
		var a := i * .105
		var y := 18. - i * .52
		if absf(y) < 2.2 and i > 0:
			pass
		l.append(Transform3D(Basis(Vector3.UP, a + PI / 2.), Vector3(sin(a) * 23., y, cos(a) * 23.)))
	many(step, mat("marble"), l)
	var col := CylinderMesh.new()
	col.top_radius = .46
	col.bottom_radius = .58
	col.height = 6.4
	col.radial_segments = 12
	var cap := BoxMesh.new()
	cap.size = Vector3(1.5, .4, 1.5)
	var cl := []
	var ca := []
	for i in 12:
		if i == 6:
			continue
		var a := i * TAU / 12.
		var h := 1. if i % 3 else .42 # some of them are broken
		cl.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3(1, h, 1)), Vector3(sin(a) * 17.1, 3.2 * h, cos(a) * 17.1)))
		if h == 1.:
			ca.append(Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 17.1, 6.5, cos(a) * 17.1)))
	many(col, fm, cl)
	many(cap, mat("dstone"), ca)
	var post := BoxMesh.new() # the door with the number on it
	post.size = Vector3(.7, 5.2, .8)
	for s in [-1., 1.]:
		put.call(post, mat("dstone"), Vector3(s * 2.1, 2.6, -17.3))
	var top_ := BoxMesh.new()
	top_.size = Vector3(5.6, .8, 1.)
	put.call(top_, mat("dstone"), Vector3(0, 5.5, -17.3))
	var leaf := BoxMesh.new()
	leaf.size = Vector3(3.5, 5., .16)
	put.call(leaf, mat("door"), Vector3(0, 2.5, -17.4))
	gate_ = Label3D.new()
	gate_.font = load("res://fonts/cinzel-latin-700-normal.woff2")
	gate_.font_size = 190
	gate_.pixel_size = .008
	gate_.outline_size = 22
	gate_.modulate = Color("#ffd98a")
	gate_.position = o + Vector3(0, 6.7, -17.2)
	add_child(gate_)
	var tor := TorusMesh.new()
	tor.inner_radius = .985
	tor.outer_radius = 1.015
	tor.rings = 64
	tor.ring_segments = 4
	ring_ = put.call(tor, Boss.glow("#ff8a4a", 2.2), Vector3(0, .05, 0))
	ring_.visible = false
	var tr := [] # a few things from that land, on stones that hang in the air
	var isl := []
	for i in 9:
		var a := i * .698 + .35
		if absf(angle_difference(a, PI)) < .3:
			continue
		var r := 29. + 5. * (i % 3)
		var y := -3.5 + 2.4 * sin(i * 2.3)
		var s := .55 + .16 * (i % 3)
		tr.append(Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3.ONE * s), Vector3(sin(a) * r, y, cos(a) * r)))
		isl.append(Transform3D(Basis(Vector3.UP, i * 1.1).scaled(Vector3(3.2, 2.6, 3.0) * (.8 + .2 * (i % 2))), Vector3(sin(a) * r, y - 1.5, cos(a) * r)))
	for p in ["trunk", "leaves"]:
		var f := "res://world/%s_%s.res" % [TREE[ORDER.find(look_)], p]
		if ResourceLoader.exists(f):
			many(load(f), null, tr)
	many(load("res://world/rock.res"), fm, isl)
	for i in 4:
		var a := i * TAU / 4. + .78
		var li := OmniLight3D.new()
		li.light_color = Color(Lands.GLOW[look_]).lerp(Color("#ffd090"), .45)
		li.light_energy = 1.7
		li.omni_range = 13.
		li.position = o + Vector3(sin(a) * 14.5, 3.4, cos(a) * 14.5)
		add_child(li)
		var bowl := CylinderMesh.new()
		bowl.top_radius = .42
		bowl.bottom_radius = .16
		bowl.height = .34
		put.call(bowl, mat("iron"), Vector3(sin(a) * 16.4, 2.0, cos(a) * 16.4))
		var fl := SphereMesh.new()
		fl.radius = .26
		fl.height = .62
		put.call(fl, Boss.glow(Lands.GLOW[look_], 2.6), Vector3(sin(a) * 16.4, 2.34, cos(a) * 16.4))
		var pole := BoxMesh.new()
		pole.size = Vector3(.12, 1.9, .12)
		put.call(pole, mat("iron"), Vector3(sin(a) * 16.4, .95, cos(a) * 16.4))
# --- pages ---
static var pick := 0
static func page(u: Ui, v: VBoxContainer):
	var n := clampi(pick if pick else best() + 1, 1, mini(LAST, best() + 1))
	pick = n
	var t := u.label("There is a door in the cellar of every inn. It was not there yesterday. Behind it a stair goes down, with a number on each step. Each step is a little harder than the one before. You go alone, and you lose nothing if you fall.", 28, Ui.DIM)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	v.add_child(u.label("You have reached step %d of %d" % [best(), LAST] if best() else "Nobody has gone down yet", 31, Ui.GOLD, true))
	card(u, v, n)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	for q in [["− 10", -10], ["− 1", -1], ["+ 1", 1], ["+ 10", 10]]:
		var b := u.button(q[0], func(): pick = clampi(n + q[1], 1, mini(LAST, best() + 1)); u.screen("stair"))
		b.disabled = clampi(n + q[1], 1, mini(LAST, best() + 1)) == n
		h.add_child(b)
	var g := u.button("Go down to step %d" % n, func(): Stair.go(n), true)
	g.name = "stair_go"
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.disabled = not open_() or Game.I.party.guest() or (Game.I.party.on and Game.I.party.live())
	h.add_child(g)
	if g.disabled:
		v.add_child(u.label("Friends can not come with you here. Go down when you play alone." if open_() else "First Bram has to mend your blade.", 26, Ui.DIM))
static func card(u: Ui, v: VBoxContainer, n: int):
	var p := plan(n)
	var g := need(n)
	var o := odds(n)
	var c := prize(n)
	var w := "Well within reach" if o > 1.12 else "You are ready" if o > .96 else "Very hard" if o > .82 else "Too strong for you right now"
	var col: Color = Color(Chapters.GREEN) if o > .96 else Ui.GOLD if o > .82 else Color("#ff8a7a")
	var pay := ["%d gold" % c.gold, "%d experience" % c.xp]
	if c.ore: pay.append("%d forge ore" % c.ore)
	if c.diamonds: pay.append("%d blue diamond%s" % [c.diamonds, "" if c.diamonds == 1 else "s"])
	if c.piece: pay.append("a piece of armour")
	if c.gift != "": pay.append("a gift")
	var b := float(Game.S.get("stair_t", {}).get(str(n), 0.))
	var r := "\n".join(p.rules.map(func(x): return RULES[x][1]))
	v.add_child(u.card("Step %d: %s" % [n, title(n)], "%s%s.\nMade for level %d, %s%s, %s.\n%s: %s.%s" % [r + "\n" if r != "" else "", w, g.level, Heroes.blade(int(g.weapon)), " +%d" % g.temper if g.temper else "", Tale.ARMOUR[g.armour][0].to_lower(), "Pays again" if n <= best() else "Pays", ", ".join(pay), "\nYour best time: %.1f seconds." % b if b > 0. else ""], null, col, "skull" if p.type == "boss" else "blade"))
## After a step: on, once more, or back up.
static func end_page(u: Ui, v: VBoxContainer):
	var x: Stair = Game.I.deep
	if x.won_:
		var p := x.paid
		var l := ["%d gold" % p.gold, "%d experience" % p.xp]
		if p.ore: l.append("%d forge ore" % p.ore)
		if p.diamonds: l.append("%d blue diamond%s" % [p.diamonds, "" if p.diamonds == 1 else "s"])
		if p.piece: l.append("a piece of armour")
		if p.gift != "": l.append(p.gift)
		v.add_child(u.label("%.1f seconds%s" % [x.time_, ". Your best time" if p.get("record") else ""], 30, Ui.GOLD))
		v.add_child(u.label("You take home: " + ", ".join(l) + ".", 28))
		if x.floor_ < LAST:
			card(u, v, x.floor_ + 1)
		else:
			v.add_child(u.label("There is no step 301. He has looked.", 28, Ui.DIM))
	else:
		v.add_child(u.label("You lost nothing. The step is still there." if x.left_ >= 0. or not "clock" in x.plan_.rules else "The door has closed. The step is still there.", 28, Ui.DIM))
		card(u, v, x.floor_)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	var add := func(t: String, f: Callable, main := false):
		var b := u.button(t, func(): u.close(); f.call(), main)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(b)
	if x.won_ and x.floor_ < LAST:
		add.call("Next step", x.step_.bind(x.floor_ + 1), true)
	add.call("Once more" if x.won_ else "Try again", x.step_.bind(x.floor_), not x.won_)
	add.call("Go back up", x.leave)
	pick = 0
## The bottom.
func end_film() -> Array:
	var o := Vector3(HUB.x, 0, HUB.y)
	var v := func(a: float, b: float, c: float) -> Vector3: return o + Vector3(a, b, c)
	var L := [0., 0., .25, .2]
	return [
		{"t": 6., "alone": true, "a": [v.call(3.4, 1.7, -8.), v.call(0, 2.2, -17.)], "b": [v.call(1.6, 1.7, -11.), v.call(0, 1.6, -17.)], "text": "Next.\n…Oh. No. There isn’t a next. Wait a moment, I have to put my glasses on.", "look": L, "song": "", "sound": "door", "by": "The Doorman", "do": func(f): f.clear(); f.put(Reel.me(), HUB.x - .6, HUB.y - 11.5, PI, "h_stand", 1.075, Reel.arm()); f.put("f03", HUB.x + .3, HUB.y - 15.6, 0., "w_stand", 1.)},
		{"t": 6.8, "alone": true, "a": [v.call(1.8, 1.6, -13.2), v.call(.3, 1.5, -15.6)], "b": [v.call(1.2, 1.6, -13.8), v.call(.3, 1.55, -15.6)], "text": "Three hundred. I made them all. Somebody asked me to keep people busy, a long time ago.\nHe never said what to do, if one of them got to the end.", "look": L, "song": "title", "by": "The Doorman"},
		{"t": 6.4, "alone": true, "a": [v.call(-2.6, 1.5, -13.4), v.call(-.4, 1.5, -12.)], "b": [v.call(-2.0, 1.5, -13.6), v.call(-.4, 1.55, -12.)], "text": "“What do people do now?” he asked me.\nI said: “They go home.”", "look": L, "sound": "whisper"},
		{"t": 6.4, "alone": true, "a": [v.call(4.2, 2.4, -9.), v.call(.2, 1.4, -15.)], "b": [v.call(5.2, 3.4, -7.), v.call(.2, 1.4, -15.)], "text": "He took his coat off, the one with the brass buttons, and he gave it to my horse.\nThen he locked the door behind us, from the outside, and he hung the key on a nail.", "look": L, "title": ["The last step", "There were three hundred. Now there is a kitchen."]}]
static func join():
	if Side.CHARMS.has("step50"):
		return
	Side.CHARMS.merge(CHARMS)
	Side.COATS.merge(COATS)
