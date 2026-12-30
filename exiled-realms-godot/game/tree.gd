class_name Tree_
## The skill trees: for each of the eight heroes three branches of five skills. Every hero has all the points that were ever earned, so changing hero costs nothing.
## A skill: id, name, how often, what it does, where it hangs on (id, how many points there).
const BRANCH := [["Edge", "blade"], ["Oath", "armour"], ["Iron", "heart"]]
const A := {"kael": "split", "draven": "slip", "ragnar": "ring", "azrael": "arc", "seraphina": "lattice", "lyra": "wildstep", "ravenna": "crescent", "celestia": "bindlight"} # the special attack that the Edge branch makes stronger
const B := {"kael": "ward", "draven": "feint", "ragnar": "stone", "azrael": "prism", "seraphina": "glacial", "lyra": "mark", "ravenna": "bloodless", "celestia": "mend"} # the one the Oath branch makes ready sooner
const U := {"kael": "oath", "draven": "hunt", "ragnar": "worldbreak", "azrael": "collapse", "seraphina": "verdict", "lyra": "storm", "ravenna": "requiem", "celestia": "daybreak"}
const NAMES := {
	"kael": ["Whetted oath", "The weight of a gate", "", "", "The last word", "Steady breath", "Few words", "", "Captain of a wall", "Every blow teaches", "Bread and iron", "Riveted twice", "Good stitches", "Thicker embers", "Not one more"],
	"draven": ["Both hooks", "Follow through", "", "", "Where it hurts", "Light sleeper", "Borrowed dark", "", "Quiet partner", "Not there any more", "Old scars", "Lined coat", "Stolen medicine", "A longer shadow", "They wrote me down wrong"],
	"ragnar": ["Quarry arms", "Drop hammer", "", "", "Avalanche", "Uphill lungs", "Stone patience", "", "Brothers", "Behind me, lad", "Mountain blood", "Slate skin", "Strong soup", "Granite", "Mountains crack, I don’t"],
	"azrael": ["Sharper theory", "A heavy footnote", "", "", "Rewritten law", "Short nights", "Economy of proof", "", "Shared notes", "What they leave behind", "Lunch, for once", "Ink and leather", "A correct dose", "Thicker glass", "Appendix"],
	"seraphina": ["Colder edge", "The long swing", "", "", "Shatter", "Mountain air", "Slow river", "", "The watch", "Thin ice", "Winter blood", "Frozen mail", "Hot tea", "Deep ice", "Not this time"],
	"lyra": ["Truer string", "Full draw", "", "", "The far tree", "Deer paths", "Quiet hands", "", "The pack", "Remembered scent", "Root and nut", "Bark", "Green medicine", "Thick leaves", "The birds came back"],
	"ravenna": ["Sharper moon", "The slow bell", "", "", "A full book", "Walking the rows", "Small prayers", "", "Chosen family", "One more name", "Warm hands", "Lead lining", "Bitter tea", "A wider veil", "Not on my list"],
	"celestia": ["Morning edge", "Both ribbons", "", "", "Broad daylight", "Night shift", "Clean hands", "", "Ward round", "Good medicine", "Eat something", "Starched apron", "Double dose", "Heavier gold", "Doctor’s orders"]}
const KEY := {
	"kael": ["Enemies under a third of their health take 15% more damage", "Every block gives 8 stamina and 8 mana"],
	"draven": ["Strong hits do 15% more damage", "Dodging costs a third less stamina"],
	"ragnar": ["Your third blow does 25% more damage", "Stoneguard also shields every friend near you"],
	"azrael": ["Special attacks do 8% more damage", "Every enemy you finish gives 6 mana back"],
	"seraphina": ["Slowed and held enemies take 15% more damage", "Ice Step is ready 30% sooner"],
	"lyra": ["Enemies more than 8 metres away take 15% more damage", "Your mark lasts 4 seconds longer"],
	"ravenna": ["Every Essence you hold makes you hit 1.5% harder", "Every enemy you finish heals you by 3%"],
	"celestia": ["For 5 seconds after you help somebody, you hit 15% harder", "Your healing is 20% stronger"]}
static func nodes(h: String) -> Array:
	var N: Array = NAMES[h]
	var nm := func(id: String) -> String:
		for s in Heroes.skills(h):
			if s.id == id:
				return s.name
		return id
	return [
		[["off", N[0], 5, "3% more attack", "", 0], ["heavy", N[1], 3, "Heavy strikes do 6% more damage", "off", 2], ["a", nm.call(A[h]), 3, "%s does 10%% more damage" % nm.call(A[h]), "heavy", 1], ["u", nm.call(U[h]), 2, "%s does 12%% more damage" % nm.call(U[h]), "a", 1], ["k1", N[4], 1, KEY[h][0], "u", 1]],
		[["role", N[5], 5, "Stamina returns 3% faster, special attacks ready 3% sooner", "", 0], ["save", N[6], 3, "Special attacks cost 5% less mana", "role", 2], ["b", nm.call(B[h]), 3, "%s is ready 8%% sooner" % nm.call(B[h]), "save", 1], ["lead", N[8], 2, "Companions hit 4% harder", "b", 1], ["k2", N[9], 1, KEY[h][1], "lead", 1]],
		[["sur", N[10], 5, "3% more health", "", 0], ["skin", N[11], 3, "4 more defence", "sur", 2], ["sip", N[12], 3, "Potions heal 10% more", "skin", 1], ["wall", N[13], 2, "Shields on you are 10% stronger", "sip", 1], ["k3", N[14], 1, "A blow that would end you leaves you standing. Every 90 seconds", "wall", 1]]]
static func mine(h := "") -> Dictionary:
	h = Heroes.ok(h if h != "" else Heroes.mine())
	var T: Dictionary = Game.S.get("tree", {})
	return T.get(h, {})
static func r(k: String, h := "") -> int:
	return int(mine(h).get(k, 0))
static func used(h := "") -> int:
	var n := 0
	for k in mine(h):
		n += int(mine(h)[k])
	return n
static func left(h := "") -> int:
	return maxi(0, int(Game.S.sp) - used(h))
static func can(q: Array, h := "") -> bool:
	return left(h) > 0 and r(q[0], h) < q[2] and (q[4] == "" or r(q[4], h) >= q[5])
static func learn(q: Array):
	if not can(q):
		return
	var h := Heroes.mine()
	if not Game.S.tree.has(h):
		Game.S.tree[h] = {}
	Game.S.tree[h][q[0]] = r(q[0]) + 1
static func price() -> int:
	return 40 * used()
static func forget() -> bool:
	if used() == 0 or Game.S.gold < price():
		return false
	Game.S.gold -= price()
	Game.S.tree[Heroes.mine()] = {}
	return true
## Saves from before 0.22 had one small tree for everybody: each hero starts with those skills.
static func move_in(o: Dictionary):
	o.tree = {}
	var n := int(o.off) + int(o.role) + int(o.sur)
	if n:
		for h in Heroes.ORDER:
			o.tree[h] = {"off": int(o.off), "role": int(o.role), "sur": int(o.sur)}
	o.sp = int(o.sp) + n
	for k in ["off", "role", "sur"]:
		o[k] = 0
static func sum(k: String) -> float:
	return {"def": 4. * r("skin"), "pot": 10. * r("sip")}.get(k, 0.) if k in ["def", "pot"] else 0.
static func special(h: String, n: String) -> bool:
	return n != "" and Heroes.skills(h).any(func(s): return s.id == n)
## How much more a special attack does.
static func part(w, n: String) -> float:
	if not w is Player:
		return 1.
	return 1. + (.10 * r("a") if n == A[w.hero] else .12 * r("u") if n == U[w.hero] else 0.)
static var helped := -99.
static var stood := -999.
static func blow(P: Player, f, n: String, co: float, crit: bool) -> float:
	var k := 1.
	if n == "heavy":
		k += .06 * r("heavy")
	if P.moves_(n).has("reach"):
		k *= part(P, n)
	if r("k1"):
		match P.hero:
			"kael":
				var top: float = f.top if "top" in f else 1e9
				if f.hp < top / 3.:
					k *= 1.15
			"draven":
				if crit: k *= 1.15
			"ragnar":
				if n == "a3": k *= 1.25
			"azrael":
				if special(P.hero, n): k *= 1.08
			"seraphina":
				if Heroes.has(f, "slow") or Heroes.has(f, "hold"): k *= 1.15
			"lyra":
				if f.global_position.distance_to(P.position) > 8.: k *= 1.15
			"ravenna":
				k *= 1. + .015 * P.veil
			"celestia":
				if Heroes.now - helped < 5.: k *= 1.15
	return k
static func cost(_P: Player) -> float:
	return 1. - .05 * r("save")
static func cool(P: Player, id: String) -> float:
	return (1. - .03 * r("role")) * (1. - .08 * r("b") if id == B[P.hero] else 1.) * (.7 if P.hero == "seraphina" and id == "icestep" and r("k2") else 1.)
static func dodge(P: Player) -> float:
	return 14.5 if P.hero == "draven" and r("k2") else 22.
static func aid(P: Player) -> float:
	return 1.2 if P.hero == "celestia" and r("k2") else 1.
static func slain(P: Player):
	if r("k2"):
		if P.hero == "azrael":
			P.mana = minf(Game.stat().mana, P.mana + 6.)
		elif P.hero == "ravenna":
			Heroes.aid(P, P, .03, 0.)
static func blocked(P: Player):
	if P.hero == "kael" and r("k2"):
		P.stam = minf(100., P.stam + 8.)
		P.mana = minf(Game.stat().mana, P.mana + 8.)
## A blow that would end him.
static func stand(P: Player) -> bool:
	if r("k3") and Heroes.now - stood > 90.:
		stood = Heroes.now
		P.hp = 1.
		P.inv = 1.6
		Game.fx.play("ward")
		Game.fx.burst(P.position + Vector3.UP, 40, Heroes.ALL[P.hero].c, 4., 1., .12, 1.)
		Game.ui.toast(NAMES[P.hero][14], "You are still standing.", 2.5)
		return true
	return false
## Points a hero of this level would have, spent one branch after the other. For the test players.
static func fill(o: Dictionary, h: String, n: int):
	var t := {}
	o.sp = maxi(int(o.get("sp", 0)), n)
	var go := true
	while n > 0 and go:
		go = false
		for b in nodes(h):
			for q in b:
				if n > 0 and int(t.get(q[0], 0)) < q[2] and (q[4] == "" or int(t.get(q[4], 0)) >= q[5]):
					t[q[0]] = int(t.get(q[0], 0)) + 1
					n -= 1
					go = true
					break
	if not o.has("tree"):
		o.tree = {}
	o.tree[h] = t
