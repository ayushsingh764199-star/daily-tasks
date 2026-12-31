class_name Stillness
## The films of the Frozen Sea: a village that whispers, Eira's own story, the log of the Good Morning, and one minute of nothing.
const X := -28000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., .1, 0.]
const DUSK := [0., .40, .2, .1]
const HALL := [.05, .5, .2, .15]
const PAST := [0., .55, .35, .45]
const NIGHT := [0., .3, .6, .8]
const ROW := ["w00", "w01", "w02", "w03", "w04", "w05", "w06", "w07", "w01", "w00", "w05", "w04"]
const FIVE := [["eirik", -1.6, 0., 1.], ["w03", -.7, .5, 1.02], ["w04", .2, .1, 1.04], ["w01", 1.0, .6, .97], ["w00", 1.9, .2, 1.05]]
static func note(on: bool): # is her note still hanging there?
	var w = Wildland.at.get(14)
	if is_instance_valid(w):
		w.hold_(on)
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 5.8, "alone": true, "a": [p + v(3.4, 1.4, -7), p + v(-1, 1.5, 3)], "b": [p + v(2.4, 1.8, -9), p + v(-1, 1.6, 0)], "text": "I said something, I do not remember what.\nIt fell down in front of me, and broke.", "look": DUSK, "song": "", "sound": "bell", "do": func(f): note(true); f.walkers([me()], X - 1, 178, 168, true); f.glow(X + 1.2, 167., 1.3, "#a8e8ff", 2.2, 3.)},
		{"t": 6.2, "alone": true, "a": [v(X + 44, 15, 128), v(X, 3, 50)], "b": [v(X + 36, 12, 118), v(X, 2, 44)], "text": "In Iceharbor they stand very close together when they talk.\nWords freeze there, if they have to go further than an arm.", "look": DAY, "song": "seaice", "do": func(f): f.clear()},
		{"t": 6.2, "alone": true, "a": [v(X + 34, 3.4, -58), v(X + 10, 1.4, -78)], "b": [v(X + 22, 2.4, -56), v(X - 6, 1.6, -84)], "text": "The sea had stopped in the middle of a wave.\nAll the boats lay where somebody had tied them up in the autumn.", "look": DAY, "do": func(f): f.clear()},
		{"t": 6.4, "alone": true, "a": [v(X + 6, 2.0, -254), v(X, 6.4, -326)], "b": [v(X + 4, 1.8, -266), v(X, 5.6, -326)], "text": "She has sung one single note since then, without taking a breath.\nYou can see it. It goes all the way round.", "look": HALL, "song": "", "sound": "whisper", "do": func(f): f.clear(); f.put("eira", X, -308., 0., "w_stand", 1.)},
		{"t": 4.2, "a": [v(X + 26, 17, 98), v(X, 3, 20)], "b": [v(X + 20, 15, 90), v(X, 3, 16)], "text": "", "title": ["Frozen Sea", "Recommended level 45 and up"], "look": DAY, "song": "seaice", "do": func(f): f.clear()}]
static func meet(_k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var L: Array = Hark.STAGE.eira
	var R := v(X + 3, 0, -306) # where she stands and sings
	var T := v(X - 38, 0, -46)
	var by := "Eira Vintersang"
	return [
		{"t": 4.8, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.6)], "text": "Is somebody there? Are you… No. You’ve got the wrong feet.", "look": L, "song": "", "sound": "whisper", "by": by, "on": "him"},
		{"t": 6.4, "alone": true, "a": [R + v(4.6, 1.6, 4.4), R + v(0, 1.4, 0)], "b": [R + v(3.4, 1.6, 3.4), R + v(0, 1.5, 0)], "text": "I sing the first half. They sing the second half.\nYou do that until they’re in. It isn’t hard. You only mustn’t stop.", "look": PAST, "song": "seaice", "by": by, "on": "h", "do": func(f): f.tag.h = f.put("eira", R.x, R.z, .5, "w_stand", 1.); f.put("w05", R.x + 1.5, R.z + .5, -.2, "w_stand", .98); f.glow(R.x + 1.5, R.z + 1.0, 1.7, "#ffc070", 2.4, 5.)},
		{"t": 6.0, "alone": true, "a": [R + v(2.6, 1.2, 3.0), R + v(0, 1.3, 0)], "b": [R + v(1.9, 1.3, 2.4), R + v(0, 1.4, 0)], "text": "Nine hours. And then I coughed.\nIt was one minute. I couldn’t get it to stop.", "look": PAST, "song": "", "sound": "whisper", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("eira", R.x, R.z, .5, "w_mourn", 1.)},
		{"t": 6.2, "alone": true, "a": [T + v(5.0, 1.3, 4.0), T + v(-.4, 1.4, 0)], "b": [T + v(3.8, 1.4, 3.2), T + v(-.4, 1.5, 0)], "text": "He was so polite. He said, “What a pity that you had to breathe.”\nI haven’t, since.", "look": DUSK, "sound": "heavy", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("eira", T.x, T.z, 1.2, "w_mourn", 1.); f.put("aurevon", T.x + 2.4, T.z - .3, -1.4, "", .62)},
		{"t": 4.6, "empty": true, "a": [at.call(4.2, .75, 1.7), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.7), at.call(6.4, 0, 1.72)], "text": "They have been answering you, Eira. Every night.", "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())},
		{"t": 5., "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.6)], "b": [at.call(1.85, .32, 1.62), at.call(0, 0, 1.72)], "text": "“" + Hark.LINES.eira.in + "”", "title": ["Eira Vintersang", "The One Who Did Not Stop"], "look": L, "song": "boss1", "sound": "heavy", "by": by, "on": "him"}]
static func film(k: String) -> Array:
	return cough() if k == "cough" else answer()
static func five(f: Film, x: float, z: float, yaw: float, a := "w_stand"):
	for q in FIVE:
		f.put(q[0], x + q[1], z + q[2], yaw + .1 * q[1], a, q[3])
static func cough() -> Array:
	var P := v(X + 113, 0, -168)
	var S := v(X + 96, 0, -128)
	return [
		{"t": 6.0, "alone": true, "a": [P + v(-3.4, 1.8, 4.2), P + v(0, 1.2, 0)], "b": [P + v(-2.2, 1.6, 3.0), P + v(0, 1.4, 0)], "text": "Is this thing on? …Log of the Good Morning. Fog.\nWe can hear Eira. We can hear her on both sides.", "look": HALL, "song": "", "sound": "bell", "by": "Jorunn Falk", "do": func(f): f.clear(); f.put(me(), P.x, P.z, -.7, "h_stand", 1.075)},
		{"t": 6.6, "alone": true, "a": [S + v(5.0, 1.7, 5.0), S + v(0, 1.3, 0)], "b": [S + v(3.8, 1.7, 4.0), S + v(0, 1.4, 0)], "text": "One of them’s the Rock, and one of them’s the Teeth, throwing it back.\nThey’re both so clear. I’ve told Elias to pick one. …I’ve told him to pick one.", "look": PAST, "song": "seaice", "by": "Jorunn Falk", "do": func(f): f.clear(); five(f, S.x, S.z, .7); f.glow(S.x - 1.6, S.z + .6, 1.6, "#ffc070", 2.4, 5.)},
		{"t": 5.8, "alone": true, "a": [S + v(2.6, 1.6, 2.4), S + v(-1.0, 1.5, .1)], "b": [S + v(1.6, 1.6, 2.0), S + v(-1.2, 1.55, .1)], "text": "She’s stopped. Bless her, she’s STOPPED!\nListen! That one’s still going! THAT’S the rock! Hard over!", "look": PAST, "song": "", "sound": "heavy", "by": "Elias Vintersang"},
		{"t": 6.4, "alone": true, "a": [v(X + 100, 9, -150), v(X + 134, 3, -184)], "b": [v(X + 106, 7, -154), v(X + 134, 4, -184)], "text": "We missed it by the width of a hat. And then it got cold, all at once, and we’re fast.\nWe’re all right. We’ve sung it back to her. I don’t think that she can hear us.", "look": DUSK, "sound": "whisper", "by": "Jorunn Falk", "do": func(f): f.clear()},
		{"t": 5.6, "alone": true, "a": [v(X + 5, 2.4, -290), v(X, 5, -326)], "b": [v(X + 4, 2.0, -296), v(X, 4, -326)], "text": "It was the only minute that anybody could have saved them.\nShe has been sorry for it all winter.", "look": HALL, "song": "", "sound": "bell", "do": func(f): f.clear(); f.put("eira", X, -308., 0., "w_mourn", 1.)}]
static func answer() -> Array:
	var T := v(X - 1, 0, -306)
	var z := 58.
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 2.2, bow)
	return [
		{"t": 7.0, "alone": true, "a": [T + v(3.6, 1.7, 4.0), T + v(0, 1.5, 0)], "b": [T + v(2.4, 1.6, 2.8), T + v(0, 1.55, 0)], "text": "", "look": HALL, "song": "", "do": func(f): f.clear(); note(false); f.tag.h = f.put("eira", T.x, T.z, .5, "w_stand", 1.)},
		{"t": 5.4, "alone": true, "a": [v(X + 44, 3.0, -210), v(X + 118, 3, -178)], "b": [v(X + 50, 2.6, -206), v(X + 118, 3, -178)], "text": "Somebody coughed. It was a long way out.\nAnd then they came in, all five of them, and they were flat.", "look": NIGHT, "song": "title", "sound": "bell", "do": func(f): f.clear()},
		{"t": 6.2, "alone": true, "a": [T + v(2.0, 1.6, 2.4), T + v(0, 1.55, 0)], "b": [T + v(1.5, 1.6, 1.8), T + v(0, 1.6, 0)], "text": "He’s flat. He’s always been flat.\nOh, you great idiot. You’ve been flat for FIFTY YEARS.", "look": NIGHT, "by": "Eira Vintersang", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("eira", T.x, T.z, .5, "w_talk", 1.)},
		{"t": 6.6, "alone": true, "a": [v(X + 5.2, 1.8, -76), v(X, 1.3, -86)], "b": [v(X + 4.0, 1.8, -70), v(X, 1.4, -80)], "text": "They walked home over the ice. It was four months late, and the soup was hot.\nEverybody had always known when that would be.", "look": DUSK, "do": func(f): f.clear(); f.walkers(["eirik", "w03", "w04", "w01", "w00"], X - .6, -90., -76., false)},
		{"t": 6.8, "alone": true, "a": [v(X + 3.4, 2.6, z - 6.4), v(X, .9, z + 2)], "b": [v(X + 2.2, 4., z - 8), v(X, .8, z + 2)], "text": "Every word of that winter came down on the same evening.\nNobody could hear what they said to me. So they bowed.", "look": DAY, "do": func(f): f.clear(); rows.call(f, .6); f.put("sigrid", X - .9, z - .4, 0., "w_bow", 1.); f.put("lumi", X + .9, z - .4, 0., "w_bow", 1.); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm()); f.put("tor", X + 1.3, z + 2.6, -.6, "w_bow", 1.)},
		{"t": 6.4, "alone": true, "a": [v(X + 70, 3.4, -217), v(X + 77, .2, -224)], "b": [v(X + 72, 3.0, -219), v(X + 77, .1, -224.6)], "text": "Only by the hut in the north, the ice was as clear as a window.\nLumi lay on her stomach and counted, and did not get to the end.", "look": NIGHT, "song": "", "sound": "whisper", "do": func(f): f.clear(); f.put("lumi", X + 79.6, -222.4, -2.35, "CrouchIdle", 1.)},
		{"t": 5.6, "alone": true, "a": [v(X + 75.6, 5.4, -221.0), v(X + 77., .0, -225.)], "b": [v(X + 76.6, 3.0, -223.4), v(X + 77., .0, -225.)], "text": "", "title": ["One, Two, Three, and So On", "At the bottom of the stair somebody opened a door, and said: next"], "look": NIGHT, "sound": "bell", "do": func(f): f.clear()}]
