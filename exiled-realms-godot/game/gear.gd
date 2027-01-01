class_name Gear
## Everything a hero carries: 48 blades (8 families, 6 tiers) and 240 pieces of armour (8 sets, 6 tiers, 5 places). Names, tiers, levels and defence are the kit's.
## A blade tier and a piece of armour belong to all eight heroes, as everything else does. Whoever puts it on, it takes the shape of that hero's own set.
## A piece is written "a:slot:tier:trait". Six tiers: Common, Rare, Epic, Legendary, Mythic, God.
const TIER := ["Common", "Rare", "Epic", "Legendary", "Mythic", "God"]
const COL := ["#a7a7a7", "#4f9be8", "#a86be0", "#e8a03a", "#e8546a", "#fff3cf"]
const LEVEL := [1, 15, 30, 45, 65, 80]
const SLOT := ["helm", "chest", "gloves", "legs", "boots"]
const DEF := [[12, 24, 8, 16, 9], [14, 29, 10, 19, 11], [17, 34, 11, 23, 13], [20, 40, 13, 27, 15], [24, 47, 16, 31, 18], [27, 54, 18, 36, 20]]
const PART := .22 # how much of a piece's number counts (kit)
const SETS := {
	"kael": ["Oathbound", ["Helm", "Cuirass", "Gauntlets", "Greaves", "Sabatons"], "You take 8% less damage", "A special attack shields you and every friend near you"],
	"draven": ["Nightwalker", ["Hood", "Coat", "Grips", "Leggings", "Soft boots"], "Strong hits do 8% more damage", "A special attack fills your Veil"],
	"ragnar": ["Stoneheart", ["Crown", "Breastplate", "Wraps", "Leg guards", "Iron boots"], "Heavy strikes do 8% more damage", "A special attack shakes the ground around you"],
	"azrael": ["Rift Scholar", ["Circlet", "Robe", "Gloves", "Breeches", "Walking boots"], "Special attacks do 8% more damage", "A special attack gives half its mana back"],
	"seraphina": ["Winter Vow", ["Coronet", "Mantle", "Gloves", "Greaves", "Frost boots"], "Slowed and held enemies take 8% more damage", "A special attack freezes small enemies near you"],
	"lyra": ["Thornpath", ["Leaf crown", "Jerkin", "Bracers", "Leggings", "Trail boots"], "You do 8% more damage from far away", "A special attack lets five arrows fly"],
	"ravenna": ["Soulbearer", ["Rose band", "Corset", "Gloves", "Skirts", "Grave boots"], "You heal 8% more", "A special attack gives you 5 Essence and a little health"],
	"celestia": ["Dawnwarden", ["Halo", "Vestment", "Sleeves", "Hems", "Sandals"], "Your healing and shields are 8% stronger", "A special attack heals every friend near you a little"]}
const TRAIT := {"hp": ["Sturdy", 1., "%s%% more health"], "atk": ["Keen", .8, "%s%% more attack"], "stam": ["Tireless", 3., "Stamina returns %s%% faster"], "mana": ["Deep", 4., "%s more mana"], "cool": ["Quick", 1., "Special attacks ready %s%% sooner"], "run": ["Light", .8, "You run %s%% faster"], "pot": ["Healer’s", 4., "Potions heal %s%% more"], "gold": ["Lucky", 3., "%s%% more gold"]}
## What each blade can do. A better blade keeps everything the ones before it could.
const PASS := {
	"kael": ["Oath Ward holds half a second longer", "After a block, your next hit does 8% more", "The third strike and the heavy strike leave embers on the ground", "Heavy strikes put a small shield on you and your friends", "Splinters of the blade fly out and hit everyone near your target", "While a boss is open, the splinters strike once more. Every 30 seconds"],
	"draven": ["You run a little faster", "Hits on a marked enemy give Veil", "The hooks cut again on their way back", "Your shadow stays a second longer", "A strong enemy’s fall makes Shadow Slip ready", "With a full Veil a ghost repeats your strike. Every 30 seconds"],
	"ragnar": ["Your third blow staggers more", "Heavy strikes give you a small shield", "Gravity Well reaches half a metre further", "Seismic Ring holds small enemies for a moment", "Spent Impact bursts around you", "After full Impact the ground answers. Every 35 seconds"],
	"azrael": ["8 more mana", "A different special attack costs 4% less", "Aether Arc gives you a small shield", "Mirror Prism lasts 2 seconds longer", "After three different special attacks the next costs half", "After three special attacks six lights burst from the prison. Every 30 seconds"],
	"seraphina": ["Every hit chills", "The chill lasts half a second longer", "Heavy strikes leave frost on the ground", "Whoever hits your ice wall is slowed", "Five hits on one enemy break a shard out of it", "While a boss is open, the ice shatters. Every 35 seconds"],
	"lyra": ["Your mark lasts a second longer", "Heavy shots find a marked enemy and hit 10% harder", "Thorn Snare marks for 2 seconds", "Marked enemies lose their footing sooner", "One more arrow in the third shot", "A heavy shot plants a seed that bursts. Every 30 seconds"],
	"ravenna": ["You can hold one more Essence", "Soul Tether heals more", "Heavy strikes give you a small shield", "Bloodless Ward costs 15% less mana", "Bloodless Ward bursts with the Essence it uses", "With full Essence a heavy strike rings out. Every 35 seconds"],
	"celestia": ["Your healing and shields are 5% stronger", "Healing also gives a small shield", "Gilded Guard lasts half a second longer", "Bind Light also marks the enemy", "Helping a friend gives 8 mana back", "Helping somebody up heals everyone. Every 45 seconds"]}
const FORGE := [[350, 3, 0, 0, 0, 0], [900, 6, 1, 0, 0, 3], [1800, 8, 0, 1, 0, 6], [3600, 12, 0, 2, 0, 10], [6000, 10, 0, 0, 1, 0]] # gold, ore, seals of small villains, relics of guardians, God seals, or: diamonds
const ROOM := 60
# --- which tier belongs to which level ---
static func tier_of(l: int) -> int:
	var t := 0
	for i in 6:
		if l >= LEVEL[i]:
			t = i
	return t
## What a hero of this level is expected to carry. The villains are measured against it.
static func want(l: int) -> int:
	return 5 if l >= 84 else 4 if l >= 70 else 3 if l >= 48 else 2 if l >= 32 else 1
## The defence of the pieces a hero of this level is expected to wear: none in the first realm, a full set of the tier before by the time the next one opens.
static func want_def(l: int) -> float:
	var A := [[10, 0.], [20, 15.2], [34, 18.3], [48, 21.6], [66, 25.3], [82, 29.9], [96, 34.1]]
	if l <= A[0][0]:
		return 0.
	for i in A.size() - 1:
		if l < A[i + 1][0]:
			return lerpf(A[i][1], A[i + 1][1], (l - A[i][0]) / float(A[i + 1][0] - A[i][0]))
	return A[-1][1]
## Villains have more health, and hit harder, by exactly what the better blade, the armour and the skill tree give at that level.
static func par_hp(l: int) -> float:
	return raw_hp(l) * edge(l)
static func par_hit(l: int) -> float:
	return raw_hit(l) * (edge(l) + .12 * clampf((l - 30) / 12., 0., 1.) + .28 * clampf((l - 46) / 12., 0., 1.)) # from the Epic blade on it also shields him
static func raw_hp(l: int) -> float:
	return (maxf(1., Game.attack(l, want(l), 0) / Game.attack(l, 1, 0)) if l >= 32 else 1.) * (1. + .0035 * clampf(l - 24, 0., 70.))
static func raw_hit(l: int) -> float:
	var d := 100. + Game.GUARD * (33.53 + l * .6)
	return (d + Game.GUARD * want_def(l)) / d
## What blades, sets and skills can do, beyond the plain numbers. Measured with the test player.
static func edge(l: int) -> float:
	return 1. + EDGE * clampf((l - 14) / 16., 0., 1.)
static var EDGE := .20
# --- pieces ---
static func slot(w: String) -> int:
	return clampi(int(w.get_slice(":", 1)), 0, 4)
static func tier(w: String) -> int:
	return clampi(int(w.get_slice(":", 2)), 0, 5)
static func trait_(w: String) -> String:
	var k := w.get_slice(":", 3)
	return k if TRAIT.has(k) else "hp"
static func good(w) -> bool:
	return w is String and w.begins_with("a:") and w.count(":") == 3 and int(w.get_slice(":", 1)) in range(5) and int(w.get_slice(":", 2)) in range(6) and TRAIT.has(w.get_slice(":", 3))
static func title(w: String, id := "") -> String:
	id = Heroes.ok(id if id != "" else Heroes.mine())
	return "%s %s %s" % [TIER[tier(w)], SETS[id][0], SETS[id][1][slot(w)]]
static func amount(w: String) -> float:
	return snappedf(TRAIT[trait_(w)][1] * (1. + .5 * tier(w)), .1)
static func says(w: String) -> String:
	var n := amount(w)
	return "Defence %d. %s" % [DEF[tier(w)][slot(w)], TRAIT[trait_(w)][2] % (str(int(n)) if n == int(n) else str(n))]
static func price(w: String) -> int:
	return [20, 60, 150, 320, 700, 1500][tier(w)]
static func worth(w: String) -> float: # to find the better one of two
	return tier(w) * 100. + {"atk": 3, "hp": 3, "cool": 2, "stam": 1}.get(trait_(w), 0)
static func make(l: int, best := false) -> String:
	var t := tier_of(l)
	var r := randf()
	if not best and t > 0 and r < .55:
		t -= 1
	if t == 5 and not best: # nothing of the God tier lies about: it is forged
		t = 4
	return "a:%d:%d:%s" % [randi() % 5, mini(t, 4), TRAIT.keys().pick_random()]
## Wearing now: five names, empty where there is nothing.
static func on() -> Array:
	return Game.S.get("wear", ["", "", "", "", ""])
static func count() -> int:
	return on().filter(func(w): return w != "").size()
static var memo := []
static var sums := {}
static func sum(k: String) -> float:
	var w := on()
	if w != memo:
		memo = w.duplicate()
		sums = {}
		for x in w:
			if x != "":
				sums[trait_(x)] = sums.get(trait_(x), 0.) + amount(x)
				sums["def"] = sums.get("def", 0.) + DEF[tier(x)][slot(x)] * PART
		if count() >= 2:
			sums["stam"] = sums.get("stam", 0.) + 5.
			sums["flow"] = 5.
	return sums.get(k, 0.)
static func set4() -> bool:
	return count() >= 4
static func can(w: String) -> bool:
	return int(Game.S.level) >= LEVEL[tier(w)]
static func add(w: String):
	var S := Game.S
	if not good(w):
		return
	if on()[slot(w)] == "" and can(w): # the first one goes on by itself
		S.wear[slot(w)] = w
		fresh()
		return
	if S.bag.size() < ROOM:
		S.bag.append(w)
	else:
		S.stash.append(w)
		if S.stash.size() > 200: # nobody needs more than two hundred old boots
			S.stash.sort_custom(func(a, b): return worth(a) > worth(b))
			S.gold += price(S.stash.pop_back())
static func wear(w: String):
	var S := Game.S
	if not w in S.bag or not can(w):
		return
	S.bag.erase(w)
	var old: String = S.wear[slot(w)]
	S.wear[slot(w)] = w
	if old != "":
		S.bag.append(old)
	fresh()
static func strip(i: int):
	var S := Game.S
	if S.wear[i] == "" or S.bag.size() >= ROOM:
		return
	S.bag.append(S.wear[i])
	S.wear[i] = ""
	fresh()
static func sell(w: String):
	if w in Game.S.bag:
		Game.S.bag.erase(w)
		Game.S.gold += price(w)
		if Game.S.stash.size():
			Game.S.bag.append(Game.S.stash.pop_front())
## The best piece of each kind that he may wear.
static func best():
	var S := Game.S
	for i in 5:
		for w in S.bag.duplicate():
			if slot(w) == i and can(w) and (S.wear[i] == "" or worth(w) > worth(S.wear[i])):
				S.bag.erase(w)
				if S.wear[i] != "":
					S.bag.append(S.wear[i])
				S.wear[i] = w
	fresh()
static func fresh():
	if Game.P and Game.I and Game.I.state != "load":
		Game.P.outfit()
		Game.P.hp = minf(Game.P.hp, Game.stat().hp)
		Game.I.party.recast()
## One piece, made better at the forge: gold, ore, and what the tier asks for.
static func lift_cost(t: int) -> Array: # to the tier after t
	var c: Array = FORGE[t]
	return [c[0] / 2, c[1] / 2 + 1, 1 if t in [1, 2] else 2 if t == 3 else 0, 0, 1 if t == 4 else 0, 0]
static func pay(c: Array, gems := false) -> bool:
	var S := Game.S
	if not has(c, gems):
		return false
	if gems:
		S.dia -= c[5]
		return true
	S.gold -= c[0]
	S.ore -= c[1]
	S.marks -= c[2]
	S.guards -= c[3]
	S.seals -= c[4]
	return true
static func has(c: Array, gems := false) -> bool:
	var S := Game.S
	return c[5] > 0 and S.dia >= c[5] if gems else S.gold >= c[0] and S.ore >= c[1] and S.marks >= c[2] and S.guards >= c[3] and S.seals >= c[4]
static func bill(c: Array) -> String:
	var l := ["%d gold" % c[0], "%d forge ore" % c[1]]
	for q in [[2, "villain’s mark", "villain’s marks"], [3, "guardian relic", "guardian relics"], [4, "God seal", "God seals"]]:
		if c[q[0]] > 0:
			l.append("%d %s" % [c[q[0]], q[1] if c[q[0]] == 1 else q[2]])
	return ", ".join(l)
static func lift(i: int) -> bool:
	var S := Game.S
	var w: String = S.wear[i]
	if w == "" or tier(w) >= 5 or S.level < LEVEL[tier(w) + 1] or not pay(lift_cost(tier(w))):
		return false
	S.wear[i] = "a:%d:%d:%s" % [i, tier(w) + 1, trait_(w)]
	fresh()
	return true
static func forge(gems := false) -> bool:
	var S := Game.S
	var t := int(S.weapon)
	if t < 0 or t >= 5 or S.level < LEVEL[t + 1] or not pay(FORGE[t], gems):
		return false
	S.weapon = t + 1
	return true
## A look for the hero's body: what tier each of the five pieces has, as one number.
static func pack() -> int:
	var n := 0
	for i in 5:
		n = n * 7 + (tier(on()[i]) + 1 if on()[i] != "" else 0)
	return n
## Dyes from the shop: only for looks, and only on the pieces of armour.
const DYE := [["No dye", ""], ["Midnight blue", "#1c3a8c"], ["Forest green", "#1f6a3a"], ["Oxblood", "#7a1620"], ["Bone white", "#d8cfb8"], ["Plum", "#5a2a6a"], ["Black iron", "#22242a"], ["Old gold", "#b8862c"]]
static func paint(a: Actor, n: int, dye := 0):
	var l := []
	for i in 5:
		l.push_front(n % 7)
		n /= 7
	var c := []
	for i in 5:
		var q := Color(["#a7a7a7", "#4f9be8", "#a86be0", "#e8a03a", "#c2283c", "#e6cf8a"][maxi(0, l[i] - 1)]).srgb_to_linear()
		if dye > 0 and dye < DYE.size():
			q = Color(DYE[dye][1]).srgb_to_linear()
		c.append(Vector4(q.r, q.g, q.b, float(l[i])))
	var y := func(b: String) -> Vector3: return a.sk.get_bone_global_rest(a.bones[b]).origin if a.bones.has(b) else Vector3.ZERO
	for m in a.mats:
		m.set_shader_parameter("suit", c)
		m.set_shader_parameter("suited", 1. if l.any(func(x): return x > 0) else 0.)
		m.set_shader_parameter("cut", Vector4(y.call("head").y + .02, y.call("hips").y + .02, y.call("shL").y * .72, 0.))
		m.set_shader_parameter("arm0", y.call("faL").abs())
		m.set_shader_parameter("arm1", y.call("haL").abs() + (y.call("haL") - y.call("faL")).abs() * Vector3(1, -1, 1) * .8)
# --- in a fight ---
static var cds := {}
static var used := [] # Azrael's special attacks, in order
static var rain := {} # Seraphina's hits on one enemy
static var busy := false # a blade's own burst does not set off another
static func ready(k: String, sec: float) -> bool:
	if float(cds.get(k, -999.)) > Heroes.now:
		return false
	cds[k] = Heroes.now + sec
	return true
static func w(t: int) -> bool:
	return int(Game.S.weapon) >= t
static func burst(P, p: Vector3, r: float, co: float, st: int, c := ""):
	if busy:
		return
	busy = true
	Heroes.shock(P, p, r, co, st, c if c != "" else Heroes.ALL[P.hero].c)
	busy = false
## How much a blow is changed by the blade, the armour and the skill tree.
static func blow(P: Player, f, n: String, co: float, crit: bool) -> float:
	var k := Tree_.blow(P, f, n, co, crit)
	var h := P.hero
	if set4():
		if h == "draven" and crit or h == "ragnar" and n == "heavy" or h == "azrael" and Tree_.special(h, n) or h == "seraphina" and (Heroes.has(f, "slow") or Heroes.has(f, "hold")) or h == "lyra" and f.global_position.distance_to(P.position) > 7.:
			k *= 1.08
	if h == "lyra" and n == "heavy" and w(1):
		k *= 1.1
	return k
static func struck(P: Player, f, n: String, co: float, crit: bool):
	if busy or not is_instance_valid(f):
		return
	var p: Vector3 = f.global_position
	var boss: bool = f.is_in_group("boss")
	match P.hero:
		"kael":
			if n in ["a3", "heavy", "split"] and once(P):
				if w(2):
					Heroes.zone(P, p, 1.6, 2.4, .6, "#ff7a3a", func(z): busy = true; for g in Heroes.near(z.p, 1.6): Heroes.hit(P, g, .12, 0); busy = false)
				if w(3) and n == "heavy":
					for q in Heroes.friends(P):
						Heroes.aid(P, q, 0., .05, 4.)
				if w(4):
					burst(P, p, 3., .30, 0)
				if w(5) and boss and f.exposed > 0 and ready("god", 30.):
					Heroes.after(.25, P, func(): Heroes.column(p, COL[5]); burst(P, p, 3.4, 1.5, 3, COL[5]))
		"draven":
			if w(1) and Heroes.has(f, "mark") and P.veil < 3:
				P.veil += 1
			if w(2) and n in ["heavy", "bind"] and once(P):
				Heroes.after(.35, P, func(): busy = true; Heroes.hit(P, f, .30, 0); busy = false, f)
			if w(5) and P.veil >= 3 and co > .4 and ready("god", 30.):
				Heroes.after(.3, P, func(): busy = true; Heroes.hit(P, f, 1.5, 2); busy = false; Heroes.column(p, COL[5]), f)
		"ragnar":
			if w(1) and n == "heavy" and once(P):
				Heroes.aid(P, P, 0., .05, 4.)
			if w(3) and n == "ring":
				Heroes.ail(P, f, "hold", .8)
		"seraphina":
			if w(2) and n == "heavy" and once(P):
				Heroes.zone(P, p, 2.2, 3., .4, Heroes.ALL.seraphina.c, func(z): for g in Heroes.near(z.p, 2.2): if not Heroes.has(g, "slow"): Heroes.ail(P, g, "slow", 1.2))
			if w(4) and co > .05:
				rain = {"f": f.get_instance_id(), "n": int(rain.get("n", 0)) + 1 if rain.get("f", 0) == f.get_instance_id() else 1}
				if rain.n >= 5:
					rain.n = 0
					burst(P, p, 2.4, .40, 1)
			if w(5) and boss and f.exposed > 0 and ready("god", 35.):
				Heroes.after(.25, P, func(): Heroes.column(p, COL[5]); burst(P, p, 3.6, 1.6, 3, COL[5]))
		"lyra":
			if w(5) and n == "heavy" and ready("god", 30.):
				Heroes.after(.3, P, func(): Heroes.column(p, COL[5]); burst(P, p, 3.6, 1.5, 2, COL[5]))
		"ravenna":
			if n == "heavy" and once(P):
				if w(2):
					Heroes.aid(P, P, 0., .05, 4.)
				if w(5) and P.veil >= P.essence() and ready("god", 35.):
					var q := P.position
					Heroes.after(.2, P, func(): Heroes.column(q, COL[5]); burst(P, q, 5.5, 1.5, 3, COL[5]))
## Only the first enemy of one swing sets a blade off.
static func once(P: Player) -> bool:
	if P.move.is_empty():
		return true
	if P.move.get("proc"):
		return false
	P.move.proc = true
	return true
static func spent(P: Player, full: bool): # Ragnar's Impact
	if w(4):
		Heroes.after(.12, P, func(): burst(P, P.position, 3.6, .40, 1))
	if full and w(5) and ready("god", 35.):
		Heroes.after(.6, P, func(): Heroes.column(P.position, COL[5]); burst(P, P.position, 6., 1.5, 4, COL[5]))
## When a special attack starts: what it costs, and what happens with it.
static func cost(P: Player, s: Dictionary) -> float:
	var c: float = s.mana * Tree_.cost(P)
	if P.hero == "azrael":
		if w(1) and P.last_skill not in ["", s.id]:
			c *= .96
		if w(4) and used.size() >= 3:
			c *= .5
	if P.hero == "ravenna" and s.id == "bloodless" and w(3):
		c *= .85
	return c
static func cast(P: Player, s: Dictionary, paid: float):
	var h := P.hero
	if h == "azrael":
		if used.size() >= 3: # the cheap one has just been used
			used = []
		if not s.id in used:
			used.append(s.id)
		if w(5):
			cds.azn = int(cds.get("azn", 0)) + 1
			if cds.azn >= 3 and ready("god", 30.):
				cds.azn = 0
				for i in 6:
					Heroes.shoot(P, P.yaw + i * TAU / 6., 10., 16., .45, 1, {"col": COL[5]})
	if count() >= 5 and ready("set", 30.):
		var c: String = Heroes.ALL[h].c
		Game.fx.burst(P.position + Vector3.UP, 26, c, 3., 1., .1, .8)
		match h:
			"kael":
				for q in Heroes.friends(P):
					Heroes.aid(P, q, 0., .08, 5.)
			"draven":
				P.veil = 3
			"ragnar":
				Heroes.after(.3, P, func(): burst(P, P.position, 4.2, .6, 3))
			"azrael":
				P.mana += paid * .5
			"seraphina":
				for f in Heroes.near(P.position, 5.):
					Heroes.ail(P, f, "hold", 1.5)
			"lyra":
				for i in 5:
					Heroes.shoot(P, P.yaw + (i - 2) * .2, 16., 32., .30, 0, {"col": c, "thin": true})
			"ravenna":
				P.veil = mini(P.essence(), P.veil + 5)
				Heroes.aid(P, P, .05, 0.)
			"celestia":
				for q in Heroes.friends(P):
					Heroes.aid(P, q, .06, 0.)
## The hero helps somebody: how strong, and what comes back.
static func aid(P: Player) -> float:
	var k := 1.
	if P.hero in ["celestia", "ravenna"] and set4():
		k *= 1.08
	if P.hero == "celestia":
		k *= 1.05
	return k * Tree_.aid(P)
static func helped(P: Player, h, heal: float):
	if busy or P.hero != "celestia":
		return
	busy = true
	if w(1) and heal > .05:
		Heroes.aid(P, h, 0., .05, 5.)
	if w(4) and h != P and heal > .05:
		P.mana = minf(Game.stat().mana, P.mana + 8.)
	busy = false
static func raised(P: Player):
	if P.hero == "celestia" and w(5) and ready("god", 45.):
		for q in Heroes.friends(P):
			Heroes.aid(P, q, .15, 0.)
		Heroes.column(P.position, COL[5])
static func slain(P: Player, f):
	Tree_.slain(P)
	if P.hero == "draven" and w(4) and f is Foe and not f.elite.is_empty():
		P.cd[0] = 0.
static func blocked(P: Player, from):
	Tree_.blocked(P)
	if P.hero == "seraphina" and w(3) and from != null:
		for f in Heroes.near(from, 1.6):
			Heroes.ail(P, f, "slow", 2.)
## The gear and skills a hero of this level is expected to have. For the test players.
static func expect(o: Dictionary):
	var l := int(o.level)
	if l >= 32:
		o.weapon = maxi(int(o.weapon), want(l))
	var need := want_def(l) / PART
	o.wear = ["", "", "", "", ""]
	for i in [1, 3, 0, 4, 2]: # the big pieces first
		for t in 5:
			if need >= DEF[t][i] * .8 and (t == 0 or l >= LEVEL[t]):
				o.wear[i] = "a:%d:%d:%s" % [i, t, ["hp", "atk", "cool", "stam", "run"][i]]
		var got := 0.
		for j in 5:
			if o.wear[j] != "":
				got += DEF[tier(o.wear[j])][j]
		need = maxf(0., want_def(l) / PART - got)
	Tree_.fill(o, Heroes.ok(o.get("hero", "kael")), l / 2)
## The numbers on the pieces he wears, added up, and what a villain of this level asks for.
static func worn() -> int:
	var n := 0
	for x in on():
		if x != "":
			n += DEF[tier(x)][slot(x)]
	return n
static func asks(l: int) -> int:
	return int(want_def(l) / PART * .9)
