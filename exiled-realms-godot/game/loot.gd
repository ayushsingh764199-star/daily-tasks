class_name Loot
## Things you find, earn and wear. Nothing here can be bought with real money.
const NAMES := {"c": "a charm", "p": "health potions", "t": "a blade trail", "h": "a coat for Bramble", "r": "a keepsake", "o": "forge ore"}
## "c:bell" and so on. Returns the words to show.
static func give(what: String) -> String:
	if what == "":
		return ""
	var k := what.get_slice(":", 0)
	var v := what.get_slice(":", 1)
	var S := Game.S
	match k:
		"c":
			if v in S.charms:
				S.gold += 60
				return "60 gold"
			S.charms.append(v)
			if S.worn.size() < slots():
				S.worn.append(v)
				if Game.P:
					Game.P.hp = minf(Game.P.hp, Game.stat().hp)
			return "%s (charm)" % Side.CHARMS[v][0]
		"p":
			S.pots.health_small += int(v)
			return "%s health potions" % v
		"o":
			S.ore += int(v)
			return "%s forge ore" % v
		"t":
			if not v in S.trails:
				S.trails.append(v)
			return "%s (blade trail)" % Side.TRAILS[v][0]
		"h":
			if not v in S.coats:
				S.coats.append(v)
			return "%s (coat for Bramble)" % Side.COATS[v][0]
		"a":
			Gear.add(what)
			return Gear.title(what)
		"r":
			if not v in S.relics:
				S.relics.append(v)
			return Side.RELICS[v][0]
	return ""
## Leather work at Bram's forge: name, words, which hide, what it adds, how much each time, how often.
const CRAFT := {
	"lining": ["Padded lining", "Wolf fur under the plates", "wolf", "def", 2, 15],
	"cloak": ["Warm cloak", "Soft, and heavier than it looks", "deer", "hp", 1.5, 15],
	"grip": ["Hide-bound grip", "The blade stops slipping", "boar", "atk", 1.2, 15],
	"boots": ["Bone-studded boots", "They click on the stones", "bone", "run", 1.5, 6],
	"edge": ["Moonsteel edge", "It cuts before it arrives", "moon", "atk", 3, 5],
	"plates": ["Moonsteel plates", "Light as a promise", "moon", "hp", 3, 5],
	"saddle": ["Good saddle", "Bramble picked the leather himself", "deer", "ride", 2, 5],
	"barding": ["Horse armour", "Plates for his chest, neck and head", "moon", "barding", 25, 3]}
static func craft_cost(k: String) -> Array: # hides, gold
	var n := int(Game.S.craft.get(k, 0))
	return [1 + n / 2 if CRAFT[k][2] == "moon" else 2 + n / 2, (120 + 130 * n) if CRAFT[k][2] == "moon" else 30 + 35 * n]
static func craft(k: String):
	var c := craft_cost(k)
	var h: String = CRAFT[k][2]
	if Game.S.hides[h] < c[0] or Game.S.gold < c[1] or int(Game.S.craft.get(k, 0)) >= CRAFT[k][5]:
		return
	Game.S.hides[h] -= c[0]
	Game.S.gold -= c[1]
	Game.S.craft[k] = int(Game.S.craft.get(k, 0)) + 1
	if k == "barding":
		Game.I.horse.dress()
	Game.fx.play("level")
	Game.I.save()
static func slots() -> int:
	return 2 + (1 if Game.S.level >= 10 else 0) + (1 if Game.S.gems.size() else 0)
const WHAT := {"hp": "%d%% more health", "atk": "%d%% more attack", "def": "%d more defence", "stam": "Stamina returns %d%% faster", "mana": "%d more mana", "gold": "%d%% more gold", "xp": "%d%% more experience", "pot": "Potions heal %d%% more", "ride": "Bramble runs %d%% faster", "run": "You run %d%% faster", "leech": "%d health back for every enemy beaten", "night": "%d%% more attack at night", "barding": "Bramble takes %d%% less harm", "first": "A first hit from hiding does %d%% more"}
static func says(c: String) -> String:
	return WHAT[Side.CHARMS[c][2]] % Side.CHARMS[c][3]
static func sum(key: String) -> float:
	var t := 0.
	for c in Game.S.get("worn", []):
		if Side.CHARMS[c][2] == key:
			t += Side.CHARMS[c][3]
	for k in CRAFT:
		if CRAFT[k][3] == key:
			t += CRAFT[k][4] * int(Game.S.get("craft", {}).get(k, 0))
	t += Gear.sum(key) + Tree_.sum(key)
	if Game.I and Game.I.deep:
		t += Game.I.deep.power.get(key, 0)
	if key in ["gold", "xp"]:
		t += 25 * int(Game.S.get("exile", 0))
	return t
static func wear(c: String):
	var S := Game.S
	if c in S.worn:
		S.worn.erase(c)
	elif S.worn.size() < slots():
		S.worn.append(c)
	else:
		S.worn.pop_front()
		S.worn.append(c)
	Game.P.hp = minf(Game.P.hp, Game.stat().hp)
	Game.I.save()
const FISH := [["Silver roach", 1, 4], ["Reed perch", 1, 6], ["Mud loach", 1, 3], ["Golden tench", 2, 14], ["Lantern eel", 2, 18], ["Moon trout", 3, 40], ["Old boot, still warm", 1, 1], ["Glass pike", 3, 55], ["Bride’s koi", 4, 120], ["The one that looks back", 5, 300]]
