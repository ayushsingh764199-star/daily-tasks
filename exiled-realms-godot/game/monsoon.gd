class_name Monsoon
## The films of the Emerald Jungle: the rain, Teague's own story, somebody who walks in her sleep, and the day it stopped.
const X := -20000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., .1, 0.]
const DIM := [0., .25, .2, .3]
const HALL := [0., .75, .2, .3]
const NIGHT := [0., .5, .3, .75]
const ROW := ["j00", "j01", "j02", "j03", "j04", "j05", "j06", "j07", "j01", "j00", "j05", "j04"]
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 5.6, "alone": true, "a": [p + v(3.4, 1.3, -7), p + v(-1, 1.5, 3)], "b": [p + v(2.4, 1.7, -9), p + v(-1, 1.6, 0)], "text": "There was a footprint with a little rain in it.\nThere was another one, a step further on. And then it was all rain.", "look": DIM, "song": "forest", "sound": "splash", "do": func(f): f.walkers([me()], X - 1, 178, 168, true)},
		{"t": 6.2, "alone": true, "a": [v(X + 6, 13, 122), v(X, 4, 60)], "b": [v(X + 4, 10, 112), v(X, 3, 50)], "text": "It has rained here every day for seven years.\nSo they put the whole town up on legs, and let the river go underneath.", "look": DAY, "song": "jungle", "do": func(f): f.clear()},
		{"t": 5.8, "alone": true, "a": [v(X + 2.0, 1.6, 58), v(X - 1.0, 1.3, 54)], "b": [v(X + 1.2, 1.6, 57), v(X - .9, 1.4, 54)], "text": "Nobody talks about the weather. Everybody counts.\n‘One, two, three,’ under their breath, whenever somebody comes over a bridge.", "look": DAY, "do": func(f): f.put("j01", X - 1.5, 54., PI / 2, "w_talk"); f.put("j02", X - .3, 54., -PI / 2, "w_stand")},
		{"t": 5.8, "alone": true, "a": [v(X + 2.6, 2.6, -29), v(X, 1.2, -44)], "b": [v(X + 1.8, 2.2, -31), v(X, 1.2, -46)], "text": "The bridge in the north was new. It was the twenty-second.\nThe other twenty-one had all been cut with one stroke.", "look": DIM, "song": "", "sound": "heavy", "do": func(f): f.clear(); f.put("jori", X + .4, -37., PI, "w_mourn")},
		{"t": 4.2, "a": [v(X + 24, 15, 94), v(X, 3, 20)], "b": [v(X + 18, 13, 86), v(X, 3, 16)], "text": "", "title": ["Emerald Jungle", "Recommended level 20 and up"], "look": DAY, "song": "jungle", "do": func(f): f.clear()}]
static func meet(_k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var L: Array = Canopy.STAGE.teague
	var B_ := v(X, 0, -36) # the end of the north bridge
	var y := 0.
	var by := "Teague Marlow"
	return [
		{"t": 4.8, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.6)], "text": "One. Two. Three. …One. Two. Three.", "look": L, "song": "jungle", "sound": "splash", "by": by, "on": "him"},
		{"t": 6.2, "alone": true, "a": [B_ + v(3.0, y + 1.7, 4.2), B_ + v(0, y + 1.1, 0)], "b": [B_ + v(2.4, y + 1.6, 3.2), B_ + v(0, y + 1.1, 0)], "text": "I kept the north bridge. I measured the river every evening.\n‘Up a hand,’ I said. I TOLD them. Up a hand.", "look": DIM, "by": by, "on": "h", "do": func(f): f.tag.h = f.put("teague", B_.x, B_.z, PI + .4, "w_stand", 1.)},
		{"t": 6.6, "alone": true, "a": [B_ + v(-1.6, y + 1.4, -4.6), B_ + v(0, y + 1.0, 0)], "b": [B_ + v(-1.0, y + 1.5, -3.4), B_ + v(0, y + 1.2, 0)], "text": "It took the bridge, and the bridge took the town. A hand to the left. And another.\nI held it. You hear? I held it for four hours.", "look": NIGHT, "sound": "root", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("teague", B_.x, B_.z, PI, "HeavyCharge", 1., "", .9); f.put("j04", B_.x + 1.6, B_.z + 3., PI, "w_mourn"); f.put("j01", B_.x - 1.7, B_.z + 3.4, PI, "w_stand")},
		{"t": 6.4, "alone": true, "a": [B_ + v(1.5, y + 1.6, -5.2), B_ + v(0, y + 1., 0)], "b": [B_ + v(1.0, y + 1.6, -4.0), B_ + v(0, y + 1., 0)], "text": "Three came over. I put my hand on their heads. One. Two. Three.\nI waited for four. There were forty houses. I waited, and I waited, and I cut it.", "look": NIGHT, "song": "", "sound": "heavy", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("teague", B_.x, B_.z, PI, "w_mourn", 1.); [-1.2, 1.1, 1.9].map(func(q): f.put(["f17", "f16", "f18"][int(absf(q)) % 3], B_.x + q, B_.z + 1.6 + absf(q) * .4, PI, "w_stand", .72))},
		{"t": 5.6, "alone": true, "a": [B_ + v(3.8, y + 1.6, 7), B_ + v(0, y + 1.2, 1)], "b": [B_ + v(2.6, y + 1.6, 5.6), B_ + v(0, y + 1.2, 1)], "text": "In the morning they stood in a row, and they said, ‘Thank you, Teague.’\nAnd I said, ‘You’re welcome.’", "look": DAY, "sound": "bell", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("teague", B_.x, B_.z + .4, 0., "w_stand", 1.); [0, 1, 2, 3].map(func(q): f.put(ROW[q * 2 + 1 if q < 3 else 2], B_.x - 1.8 + q * 1.2, B_.z + 2.6, PI, "w_bow"))},
		{"t": 4.4, "empty": true, "a": [at.call(4.2, .75, 1.7), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.7), at.call(6.4, 0, 1.72)], "text": "There is nobody on the bridge, Teague. She is asleep, in a dry bed.", "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())},
		{"t": 5., "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.6)], "b": [at.call(1.85, .32, 1.62), at.call(0, 0, 1.72)], "text": "“" + Canopy.LINES.teague.in + "”", "title": ["Teague Marlow", "He Cut the Rope"], "look": L, "song": "boss1", "sound": "heavy", "by": by, "on": "him"}]
static func film(k: String) -> Array:
	return walk() if k == "walk" else dry()
## Somebody asleep, on her side in the leaves.
static func lie(f: Film, x: float, z: float, yaw: float, up := .16) -> Actor:
	var a := f.put("robin", x, z, yaw, "w_stand", .92)
	a.position.y += up
	a.rotation.x = -PI / 2
	a.reset_physics_interpolation()
	return a
static func cat(f: Film, x: float, z: float, yaw: float):
	var a := f.put("leopard", x, z, yaw)
	Beast.legs(a, {"ph": 0., "g": 0.}, 0., 1., 0., .9)
	a.position.y += Game.H(x, z)
	a.reset_physics_interpolation()
static func walk() -> Array:
	var n := v(X - 161.4, 0, 95.6) # at the foot of the nesting tree
	var y := 0.
	return [
		{"t": 6., "alone": true, "a": [n + v(9, y + 4.4, 5), n + v(-3, y + 2.4, 0)], "b": [n + v(6, y + 2.6, 3.4), n + v(-1, y + 1., 0)], "text": "The steps went to the old nesting tree.\nSomebody had made her a bed of leaves. It had not been a person.", "look": NIGHT, "song": "jungle", "sound": "growl", "do": func(f): lie(f, n.x, n.z, 1.2); cat(f, n.x - 1.7, n.z + 1.3, 1.5); f.glow(n.x + .8, n.z + .6, 1.4, "#8fffb0", 2.2, 6.)},
		{"t": 6.2, "alone": true, "a": [n + v(2.6, y + 1.7, 1.8), n + v(0, y + .3, 0)], "b": [n + v(1.7, y + 1.4, 1.2), n + v(.3, y + .3, 0)], "text": "She was fourteen. She had been fourteen for seven years.\nThe cat looked at me, and it moved over.", "look": NIGHT, "by": "Kael", "do": func(f): f.clear(); lie(f, n.x, n.z, 1.2); cat(f, n.x - 2.8, n.z + .4, 1.5); f.glow(n.x + .8, n.z + .8, 1.2, "#8fffb0", 2.4, 6.)},
		{"t": 5.6, "alone": true, "a": [n + v(3.0, y + 1.5, .6), n + v(0, y + 1.1, 0)], "b": [n + v(2.2, y + 1.5, .4), n + v(0, y + 1.25, 0)], "text": "Then she got up, with her eyes shut, and she held out her hand.\n“Mind the gap,” she said.", "look": NIGHT, "song": "", "sound": "whisper", "on": "r", "do": func(f): f.clear(); f.tag.r = f.put("robin", n.x, n.z, PI / 2 - .2, "w_stand", .92); f.put(me(), n.x + 1.7, n.z - 1.2, -1.0, "CrouchIdle", 1.075); f.glow(n.x + .9, n.z + .9, 1.6, "#8fffb0", 2.4, 6.)}]
static func dry() -> Array:
	var w := v(X, 0, -335.6)
	var z := 58.
	var y := 0.
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 2.2, bow)
	return [
		{"t": 6.2, "alone": true, "a": [w + v(1.8, 1.7, 7), w + v(0, 1.9, -1)], "b": [w + v(1.2, 1.7, 5.4), w + v(0, 2.1, -1)], "text": "The wheel went round. It was not even heavy.\nAnybody could have done it. Anybody who had known the word.", "look": HALL, "song": "", "sound": "root", "by": "Kael", "do": func(f): f.put(me(), w.x, w.z + .6, PI, "HeavyIdle", 1.075)},
		{"t": 6., "alone": true, "a": [v(X + 1.2, 2.6, -306), v(X, 4., -343)], "b": [v(X + .8, 2.2, -310), v(X, 4., -343)], "text": "First the falls stopped. Then the leaves stopped.\nAnd then I heard one drop. It was the last one.", "look": HALL, "sound": "gem", "do": func(f): f.clear(); still()},
		{"t": 5.6, "alone": true, "a": [v(X + 6.4, 1.7, 54), v(X + 8.4, 1.2, 51)], "b": [v(X + 7.0, 1.6, 53), v(X + 8.4, 1.35, 51)], "text": "Who turned that off?", "look": DAY, "song": "title", "by": "Robin Marlow", "on": "r", "do": func(f): f.clear(); f.tag.r = f.put("robin", X + 8.4, 51., -.6, "w_stand", .92)},
		{"t": 6.4, "alone": true, "a": [v(X + 2.8, 1.7, 44.6), v(X + .2, 1.2, 47.4)], "b": [v(X + 2.0, 1.6, 45.2), v(X + .2, 1.3, 47.4)], "text": "He had kept the door frame, with all her marks on it.\nShe stood against it. She fitted.", "look": DAY, "do": func(f): f.clear(); f.put("robin", X - .4, 47.4, PI / 2, "w_hug", .92); f.put("jori", X + .5, 47.4, -PI / 2, "w_hug", 1.)},
		{"t": 6.8, "alone": true, "a": [v(X + 3.4, y + 2.6, z - 6.4), v(X, y + .9, z + 2)], "b": [v(X + 2.2, y + 4., z - 8), v(X, y + .8, z + 2)], "text": "In Canopy Crossing they say ‘thank you’ very carefully.\nThis time nobody said it. They bowed.", "look": DAY, "do": func(f): f.clear(); rows.call(f, .6); f.put("tala", X - .9, z - .4, 0., "w_bow", 1.); f.put("mina", X + .9, z - .4, 0., "w_bow", 1.); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm()); f.put("robin", X + 1.3, z + 2.6, -.6, "w_bow", .92)},
		{"t": 6.4, "alone": true, "a": [v(X - 1.6, 1.8, -31), v(X + 1.6, 1., -34)], "b": [v(X - .8, 1.6, -31.6), v(X + 1.6, 1.1, -34)], "text": "They put his axe in the post at the end of the north bridge. It holds the rope up.\n‘He counted,’ it says.", "look": DIM, "song": "jungle", "by": "Jori", "do": func(f): f.clear(); f.put("jori", X + 1.2, -34.2, PI - .3, "w_mourn", 1.); f.put("robin", X + 2.2, -34.0, PI + .2, "w_stand", .92)},
		{"t": 6., "alone": true, "a": [v(X + 197, 2.6, 15), v(X + 204, .4, 2)], "b": [v(X + 199, 2., 11), v(X + 204, .2, 2)], "text": "A river has to go somewhere. This one went down a crack in the east.\nThe wind that came up out of it was red, and it was quite dry.", "look": NIGHT, "song": "", "sound": "slam", "do": func(f): f.clear(); f.glow(X + 204, 2., .4, "#ff6a30", 3.4, 9.)},
		{"t": 5.4, "alone": true, "a": [v(X + 201.6, 1.5, 6), v(X + 204, .2, 2)], "b": [v(X + 202.6, 1.1, 4.4), v(X + 204, .1, 2)], "text": "", "title": ["Three Slow, Three Quick", "Somebody is knocking, a long way down"], "look": NIGHT, "sound": "bell"}]
## The falls of the Sanctuary, and the rain.
static func still():
	if is_instance_valid(Wildland.at.get(Canopy.N)):
		Wildland.at[Canopy.N].calm(true)
