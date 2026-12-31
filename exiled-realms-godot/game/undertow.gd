class_name Undertow
## The films of the Azure Archipelago: a harbour without a sea, Marisol's own story, a letter that was never opened, and the evening tide.
const X := -24000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., .1, 0.]
const DUSK := [0., .30, .2, .1]
const HALL := [.05, .6, .2, .15]
const PAST := [0., .45, .3, .35]
const ROW := ["i00", "i01", "i02", "i03", "i04", "i05", "i06", "i07", "i01", "i00", "i05", "i04"]
static func wave(on: bool): # let the sea in, or show how it was without it
	var w = Wildland.at.get(12)
	if is_instance_valid(w):
		w.sea(1. if on else 0.)
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 5.8, "alone": true, "a": [p + v(3.4, 1.4, -7), p + v(-1, 1.5, 3)], "b": [p + v(2.4, 1.8, -9), p + v(-1, 1.6, 0)], "text": "It said ‘ferry’ on the ticket.\nI walked.", "look": DUSK, "song": "", "sound": "heavy", "do": func(f): f.walkers([me()], X - 1, 178, 168, true)},
		{"t": 6.4, "alone": true, "a": [v(X + 118, 17, 70), v(X + 66, 1, 10)], "b": [v(X + 104, 13, 62), v(X + 60, 0, 8)], "text": "Saltwind Harbor has nine piers, two hundred boats, and the best lamp on the coast.\nIt has not had a sea since the spring.", "look": DAY, "song": "atoll", "do": func(f): f.clear()},
		{"t": 5.8, "alone": true, "a": [v(X + 2.0, 1.5, 58), v(X - 1.0, 1.0, 54)], "b": [v(X + 1.2, 1.5, 57), v(X - .9, 1.1, 54)], "text": "The children play where their fathers used to drown.\nAt six o’clock everybody stops, and looks north, and then goes in to supper.", "look": DAY, "do": func(f): f.put("i03", X - 1.5, 54., PI / 2, "w_talk"); f.put("i02", X - .3, 54., -PI / 2, "w_stand")},
		{"t": 6., "alone": true, "a": [v(X + 5, 2.0, -302), v(X, 2.4, -326)], "b": [v(X + 3.4, 1.8, -308), v(X, 2.2, -326)], "text": "It did not leave by itself.\nSomebody asked it to.", "look": HALL, "song": "", "sound": "whisper", "do": func(f): f.clear(); f.put("marisol", X, -323., PI, "w_mourn", 1.)},
		{"t": 4.2, "a": [v(X + 26, 17, 98), v(X, 3, 20)], "b": [v(X + 20, 15, 90), v(X, 3, 16)], "text": "", "title": ["Azure Archipelago", "Recommended level 32 and up"], "look": DAY, "song": "atoll", "do": func(f): f.clear()}]
static func meet(_k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var L: Array = Ebb.STAGE.marisol
	var T := v(X - 149, 0, 66) # before the tower
	var S := v(X - 143, 0, -154) # beside the wreck
	var by := "Marisol Quay"
	return [
		{"t": 4.8, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.2)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.45)], "text": "You’ve got mud on your boots, dear. That’s from the west side. I’ve done the west side.", "look": L, "song": "", "sound": "whisper", "by": by, "on": "him"},
		{"t": 6.4, "alone": true, "a": [v(X + 3.4, 1.6, -30), v(X + .4, 1.3, -36)], "b": [v(X + 2.6, 1.55, -31), v(X + .3, 1.4, -36)], "text": "He was sixteen. He’d got a trunk that was bigger than he was.\nI had a hundred things to say, and I was frightened. So I said, ‘Go, then.’", "look": PAST, "song": "atoll", "by": by, "on": "h", "do": func(f): f.tag.h = f.put("marisol", X + 1.1, -34.6, PI - .3, "w_fold", 1.); f.put("jem", X - .6, -36.2, PI + .5, "w_stand", .93)},
		{"t": 6.2, "alone": true, "a": [T + v(7.6, .9, 2.0), T + v(0, 2.4, 0)], "b": [T + v(6.0, 1.2, 1.4), T + v(0, 2.2, 0)], "text": "I lit the lamp, and I watched her go down in it. Eleven came up.\nI’ve lit it every night since. A pint a night. I’ve never missed.", "look": PAST, "sound": "heavy", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("marisol", T.x, T.z, PI / 2, "w_mourn", 1.)},
		{"t": 6.2, "alone": true, "a": [S + v(5.0, 1.0, 3.4), S + v(0, 1.4, 0)], "b": [S + v(3.6, 1.2, 2.4), S + v(0, 1.4, 0)], "text": "I never asked for him back. You can’t. I only wanted to see where he was lying.\nSo I let it out. And I looked in all the beds. And he wasn’t THERE.", "look": PAST, "song": "", "sound": "splash", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("marisol", S.x, S.z, 1.0, "w_stand", 1.)},
		{"t": 4.6, "empty": true, "a": [at.call(4.2, .75, 1.7), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.7), at.call(6.4, 0, 1.72)], "text": "He wrote to you. Eleven times. You never opened one.", "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())},
		{"t": 5., "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.5)], "b": [at.call(1.85, .32, 1.52), at.call(0, 0, 1.60)], "text": "“" + Ebb.LINES.marisol.in + "”", "title": ["Marisol Quay", "She Who Kept the Tide"], "look": L, "song": "boss1", "sound": "heavy", "by": by, "on": "him"}]
static func film(k: String) -> Array:
	return letters() if k == "letters" else tide()
static func letters() -> Array:
	var P := v(X + 67.4, 0, 144.4) # before the shelves; the shelves are behind him, to the north-west of the lamp
	return [
		{"t": 6.4, "alone": true, "a": [P + v(-2.8, 1.9, -4.6), P + v(.6, 1.3, .6)], "b": [P + v(-1.9, 1.75, -3.2), P + v(.5, 1.4, .6)], "text": "There were eleven, and the paper had gone soft.\nI have opened doors that I was less afraid of.", "look": HALL, "song": "atoll", "sound": "heavy", "by": "Kael", "do": func(f): f.clear(); f.put(me(), P.x + .5, P.z + .6, PI + .55, "w_mourn", 1.075)},
		{"t": 6.6, "alone": true, "a": [P + v(-1.0, 1.7, -1.6), P + v(.5, 1.55, .6)], "b": [P + v(-.6, 1.7, -1.0), P + v(.5, 1.6, .6)], "text": "‘Dear Mum. I am quite all right. I was sick, so I got off.\nPlease do not laugh. I will come home when I have done something good.’", "look": HALL, "sound": "whisper", "by": "Jem Quay", "do": func(f): pass},
		{"t": 6., "alone": true, "a": [v(X - 182, 11, 36), v(X - 330, 9, 44)], "b": [v(X - 186, 9, 37), v(X - 330, 8, 45)], "text": "He has been writing it for eleven years. He is on the third boat from the left.\nShe has locked him out.", "look": DUSK, "song": "", "sound": "bell", "do": func(f): f.clear(); [[-300, 20], [-306, 29], [-298, 37], [-305, 46], [-301, 54], [-308, 63]].map(func(q): f.glow(X + q[0], q[1], 8.0, "#ff6a4a" if int(q[1]) % 2 else "#7affa0", 2.6, 7.))}]
static func tide() -> Array:
	var D := v(X, 0, -324.)
	var z := 58.
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 2.2, bow)
	return [
		{"t": 5.8, "alone": true, "a": [D + v(6.4, 1.6, 13.), D + v(0, 4., -4)], "b": [D + v(4.6, 1.8, 10.), D + v(0, 4., -4)], "text": "She turned the key herself.\nShe said, ‘Go, then.’ She said it quite differently.", "look": HALL, "song": "", "sound": "heavy", "do": func(f): wave(false); f.put("marisol", X, -325.4, PI, "w_stand", 1.); f.glow(X, -326., 3., "#5ad8f0", 4.5, 14.)},
		{"t": 6.6, "alone": true, "a": [v(X + 104, 14, 60), v(X + 62, 0, 8)], "b": [v(X + 96, 12, 54), v(X + 58, 0, 6)], "text": "It came in without a sound.\nIt went round the boats, one by one, and picked them up.", "look": DAY, "song": "title", "sound": "splash", "do": func(f): f.clear(); wave(true)},
		{"t": 6.0, "alone": true, "a": [v(X + 3.8, 1.6, -34.4), v(X, 1.35, -36.3)], "b": [v(X + 2.7, 1.6, -34.9), v(X, 1.45, -36.3)], "text": "Oh. There you are.", "look": DUSK, "by": "Marisol Quay", "on": "m", "do": func(f): f.clear(); f.tag.m = f.put("marisol", X + .1, -35.6, PI, "w_talk", 1.); f.put("jem", X - .05, -36.9, 0., "w_stand", 1.)},
		{"t": 6.8, "alone": true, "a": [v(X + 3.4, 2.6, z - 6.4), v(X, .9, z + 2)], "b": [v(X + 2.2, 4., z - 8), v(X, .8, z + 2)], "text": "Forty boats tied up, and nobody went to bed.\nAt six in the morning they were all on the quay. They bowed. So did the ferry, a little.", "look": DAY, "do": func(f): f.clear(); rows.call(f, .6); f.put("neris", X - .9, z - .4, 0., "w_bow", 1.); f.put("odo", X + .9, z - .4, 0., "w_bow", 1.); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm()); f.put("leena", X + 1.3, z + 2.6, -.6, "w_bow", 1.)},
		{"t": 6.4, "alone": true, "a": [v(X - 144, 1.9, 70), v(X - 152.5, 1.4, 66)], "b": [v(X - 146.5, 1.8, 69), v(X - 152.5, 1.5, 66)], "text": "She still lights the lamp. He carries the oil.\nThey have eleven years of supper to get through. She says that he may leave the table when it is done.", "look": DUSK, "song": "atoll", "by": "Captain Neris", "do": func(f): f.clear(); f.put("marisol", X - 152.6, 65.2, 1.3, "w_stand", 1.); f.put("jem", X - 152.4, 66.8, 1.9, "w_stand", 1.)},
		{"t": 6., "alone": true, "a": [v(X - 3, 1.8, 27), v(X - 9, 1.2, 31)], "b": [v(X - 4.4, 1.7, 28.4), v(X - 9, 1.3, 31)], "text": "But one man had come in with the boats who would not look at the water.\nHe asked for a room with no window to the south.", "look": DUSK, "song": "", "sound": "whisper", "do": func(f): f.clear(); f.put("i06", X - 8.6, 31.4, -PI / 2, "w_mourn", 1.)},
		{"t": 5.6, "alone": true, "a": [v(X - 6.6, 1.7, 33.4), v(X - 8.6, 1.55, 31.4)], "b": [v(X - 7.4, 1.65, 32.6), v(X - 8.6, 1.6, 31.4)], "text": "", "title": ["They Have Stopped Walking", "Ten thousand and four of them. They are all looking at one tree"], "look": PAST, "sound": "bell", "do": func(f): f.clear(); f.put("i06", X - 8.6, 31.4, .6, "w_mourn", 1.)}]
