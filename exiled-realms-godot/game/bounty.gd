class_name Bounty
## Work that never runs out: three new jobs at the inns every day, made from the day's number, so a save only has to remember the number.
const WHO := ["Black Marn", "Tooth Hannic", "The Tall Brother", "Widow Skerry", "Nine-Fingers", "Old Corrow", "Cutlow", "The Quiet One", "Ansel the Rake", "Mother Thistle", "Redmouth", "The Man With Two Hats", "Grey Isolde", "Lank Peter", "Crooked Wend", "The Collector"]
const LOST := ["a pedlar", "a runaway apprentice", "somebody’s uncle", "a very brave postman", "a lost bride", "a boy who followed a cat", "a retired soldier", "the baker’s nephew"]
const STUFF := [["Fever moss", "herb"], ["Spilled post", "letter"], ["Lost tool", "scarf"], ["Stolen sack", "sack"], ["Wool", "wool"], ["Lamp oil", "barrel"]]
static func today() -> Array:
	return range(3).map(func(i): return "b%d_%d" % [int(Game.S.day), i])
static func clear(x: float, z: float, r := 1.) -> bool:
	if absf(x - Lands.X[Lands.of(x)]) > 318 or z > 192 or z < -448 or Game.wet(x, z) > .05 or Game.H(x, z) > 34:
		return false
	for s in Lands.book_(Lands.of(x)).get("solids", []):
		if absf(x - s[0]) < 6 and absf(z - s[1]) < 6:
			if s[2] > 0:
				if Vector2(x - s[0], z - s[1]).length() < s[2] + r: return false
			elif absf((x - s[0]) * s[5] - (z - s[1]) * s[6]) < s[3] + r and absf((x - s[0]) * s[6] + (z - s[1]) * s[5]) < s[4] + r: return false
	return true
static func spot(R: RandomNumberGenerator, c: Vector2, a: float, b: float) -> Array:
	for i in 60:
		var w := R.randf() * TAU
		var d := R.randf_range(a, b)
		var x := snappedf(c.x + sin(w) * d, .1)
		var z := snappedf(c.y + cos(w) * d, .1)
		if clear(x, z):
			return [x, z]
	return [snappedf(c.x, .1), snappedf(c.y, .1)]
static func make(id: String, lv: int, land := 0) -> Dictionary:
	var R := RandomNumberGenerator.new()
	R.seed = hash(id)
	var wood: bool = lv >= 7 and R.randf() < .6
	var camps: Array = (Wilds.camps_.filter(func(c): return Lands.of(c[0]) == land) if land else Wilds.CAMPS.filter(func(c): return (c[1] < -70) == wood))
	var c: Array = camps[R.randi() % camps.size()]
	var C := Vector2(c[0], c[1])
	var kinds: Array = [[], ["hollow", "hollow", "echo"], ["sentry", "crawler", "crawler"]][land] if land else ["revenant", "wisp", "wolf"] if wood else ["raider", "archer", "wolf", "boar"]
	var some := func(n: int) -> Array: return range(n).map(func(_i): return kinds[R.randi() % kinds.size()])
	var where: String = ["", "in the valley", "in the caldera"][land] if land else "in the forest" if wood else "in the grassland"
	var q := {"id": id, "by": "", "lv": lv, "wood": wood, "self": true, "bounty": true, "land": land, "gold": 70 + lv * 16, "xp": 60 + lv * 26, "item": ["p:1", "o:1", "", "p:2"][R.randi() % 4], "ask": "", "yes": "", "thx": ""}
	R.randi()
	match (int(id.substr(1).get_slice("_", 0)) + int(id.get_slice("_", 1)) * 2) % 5: # three different jobs each day
		0, 1:
			var n: String = WHO[R.randi() % WHO.size()]
			var big: String = ["raider3", "raider2", "revenant"][R.randi() % 3] if not wood else ["revenant", "wolf2", "aldric"][R.randi() % 3]
			if land:
				big = ["", "hollow", "sentry"][land]
			q.t = "Wanted: " + n
			q.ask = "Seen %s, and not alone." % where
			q.steps = [{"k": "kill", "t": "Find %s and end it" % n, "at": spot(R, C, 0, 14), "foes": some.call(2 + R.randi() % 3), "lv": lv, "boss": [big, n, R.randf_range(1.1, 1.3) if big != "wolf2" else 1.6, R.randf_range(2.2, 3.6)]}]
		2:
			var s: Array = STUFF[R.randi() % STUFF.size()]
			var at := []
			for i in 5:
				at.append(spot(R, C, 8, 34))
			q.t = "%s wanted" % s[0]
			q.ask = "Five of them, scattered %s. Something may be guarding them." % where
			q.steps = [{"k": "find", "t": "Gather it all", "item": s[0], "look": s[1], "act": "Pick it up", "at": at}, {"k": "kill", "t": "Deal with whatever was watching you", "at": spot(R, C, 0, 10), "foes": some.call(3), "lv": lv}]
		3:
			q.t = "Hold the crossing"
			q.ask = "Everything %s is moving tonight. Somebody has to stand in the way." % where
			q.steps = [{"k": "hold", "t": "Stand your ground", "at": spot(R, C, 0, 10), "lv": lv, "waves": [some.call(3), some.call(4), some.call(4 + R.randi() % 2)]}]
		4:
			var n: String = LOST[R.randi() % LOST.size()]
			var a := spot(R, C, 0, 12)
			var to := [Lands.X[land] + 1.5, 62.] if land else [2.6, -100.] if wood else [-6., 40.]
			q.t = "Missing: " + n
			q.ask = "Last seen %s. Bring them back in one piece." % where
			var m: String = ["f00", "f02", "f03", "f04", "f07", "f08"][R.randi() % 6]
			q.steps = [{"k": "lead", "t": "Bring them to " + (Lands.TOWN[land] if land else "Lantern Hollow" if wood else "Hearthcross"), "who": [m, "the lost one"], "at": a, "to": to, "ambush": [some.call(3), [lerpf(a[0], to[0], .4), lerpf(a[1], to[1], .4)], lv], "say": "“Is it far?” It’s far. You say it isn’t."}]
	return q
