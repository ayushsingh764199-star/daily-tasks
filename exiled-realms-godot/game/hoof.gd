class_name Hoof
## The films of the Golden Savanna: a plain that holds still, Sefu's own story, one red stone, and the hour under the tree.
const X := -26000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., .1, 0.]
const DUSK := [0., .40, .2, .1]
const HALL := [.05, .5, .2, .15]
const PAST := [0., .45, .3, .35]
const ROW := ["p00", "p01", "p02", "p03", "p04", "p05", "p06", "p07", "p01", "p00", "p05", "p04"]
static func beast(f: Film, k: String, x: float, z: float, yaw: float, s := 1.): # an animal that stands and looks
	var n: Node3D = f.put(k, x, z, yaw, "", s)
	if n:
		Beast.legs(n, {"ph": 0., "g": 0.}, 0., .1)
		n.position.y += Game.H(x, z)
static func walk(on: bool):
	var w = Wildland.at.get(13)
	if is_instance_valid(w):
		w.herd_go(on)
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 5.8, "alone": true, "a": [p + v(3.4, 1.4, -7), p + v(-1, 1.5, 3)], "b": [p + v(2.4, 1.8, -9), p + v(-1, 1.6, 0)], "text": "I had followed ten thousand footprints.\nThen all of them stopped, on the same line.", "look": DUSK, "song": "", "sound": "heavy", "do": func(f): walk(false); f.walkers([me()], X - 1, 178, 168, true)},
		{"t": 6.2, "alone": true, "a": [v(X + 44, 13, 128), v(X, 3, 50)], "b": [v(X + 36, 11, 118), v(X, 2, 44)], "text": "Sunward Camp has been built and taken down ten thousand times.\nIt has now stood still for two months. It does not know what to do with its hands.", "look": DAY, "song": "savanna", "do": func(f): f.clear()},
		{"t": 6.2, "alone": true, "a": [v(X + 60, 4.4, -236), v(X + 20, 2.2, -300)], "b": [v(X + 52, 3.6, -240), v(X + 14, 3.4, -310)], "text": "They are not asleep, and they are not ill.\nThey are waiting for somebody, and they are being very polite about it.", "look": DAY, "do": func(f): f.clear()},
		{"t": 6., "alone": true, "a": [v(X + 5, 2.0, -302), v(X, 3.4, -322)], "b": [v(X + 3.4, 1.8, -308), v(X, 2.4, -322)], "text": "Only an hour, he had said.\nTime is hard to judge, when you have never sat down.", "look": HALL, "song": "", "sound": "whisper", "do": func(f): f.clear(); f.put("sefu", X, -320., 0., "w_mourn", 1.)},
		{"t": 4.2, "a": [v(X + 26, 17, 98), v(X, 3, 20)], "b": [v(X + 20, 15, 90), v(X, 3, 16)], "text": "", "title": ["Golden Savanna", "Recommended level 35 and up"], "look": DAY, "song": "savanna", "do": func(f): f.clear()}]
static func meet(_k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var L: Array = Drummer.STAGE.sefu
	var R := v(X + 72, 0, -262) # on the oldest path
	var T := v(X - 2, 0, -319)
	var by := "Sefu Amani"
	return [
		{"t": 4.8, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.6)], "text": "You beat on the ground. You had it nearly right. You’re dragging.", "look": L, "song": "", "sound": "whisper", "by": by, "on": "him"},
		{"t": 6.4, "alone": true, "a": [R + v(4.6, 1.6, 3.4), R + v(0, 1.4, 0)], "b": [R + v(3.6, 1.6, 2.6), R + v(0, 1.4, 0)], "text": "She walked on the left. Nine years. She told me what was behind.\nI can’t look, you see. I’m the only one who has never seen them.", "look": PAST, "song": "savanna", "by": by, "on": "h", "do": func(f): f.tag.h = f.put("sefu", R.x, R.z, .4, "w_stand", 1.); f.put("p05", R.x + 1.0, R.z - .3, .3, "w_talk", .97)},
		{"t": 6.4, "alone": true, "a": [R + v(5.0, 1.2, 4.2), R + v(.6, .9, 0)], "b": [R + v(3.4, 1.1, 5.4), R + v(.2, 1.1, 1.4)], "text": "She put her hand on my arm. And then the hand wasn’t there.\nThere were ten thousand of them behind me. I heard her beating time, on her knee.", "look": PAST, "sound": "heavy", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("sefu", R.x - .4, R.z + 3.2, .3, "w_stand", 1.); f.put("p05", R.x + 1.2, R.z - 1.2, .3, "CrouchIdle", .97)},
		{"t": 6.2, "alone": true, "a": [T + v(5.4, 1.0, 6.4), T + v(0, 2.0, 0)], "b": [T + v(4.0, 1.1, 5.0), T + v(0, 1.6, 0)], "text": "Nineteen times I’ve walked past this tree.\nIt’s got so big. I never once stood under it.", "look": PAST, "song": "", "sound": "whisper", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("sefu", T.x, T.z, .6, "w_mourn", 1.)},
		{"t": 4.6, "empty": true, "a": [at.call(4.2, .75, 1.7), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.7), at.call(6.4, 0, 1.72)], "text": "That year there was one short, Sefu. Do you know which one?", "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())},
		{"t": 5., "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.6)], "b": [at.call(1.85, .32, 1.62), at.call(0, 0, 1.72)], "text": "“" + Drummer.LINES.sefu.in + "”", "title": ["Sefu Amani", "The Drummer Who Stopped"], "look": L, "song": "boss1", "sound": "heavy", "by": by, "on": "him"}]
static func film(k: String) -> Array:
	return short() if k == "short" else hour()
static func short() -> Array:
	var P := v(X - 65.6, 0, 147.4)
	var R := v(X + 72, 0, -262)
	return [
		{"t": 6.4, "alone": true, "a": [P + v(3.4, 2.0, -4.2), P + v(-.6, .7, .6)], "b": [P + v(2.4, 1.8, -3.2), P + v(-.5, .8, .5)], "text": "Ten thousand and three grey ones, and one red.\nIt had been turned over so often that it shone.", "look": HALL, "song": "savanna", "sound": "heavy", "by": "Kael", "do": func(f): f.clear(); f.put(me(), P.x, P.z, PI - .4, "CrouchIdle", 1.075)},
		{"t": 6.8, "alone": true, "a": [R + v(6.4, 2.2, 4.4), R + v(0, 1.4, 0)], "b": [R + v(5.0, 1.8, 3.4), R + v(0, 1.2, 0)], "text": "They walked on, all of them. That was the law.\nAnd one very old, very tall animal stopped, and looked back, and lay down.", "look": PAST, "sound": "whisper", "do": func(f): f.clear(); f.put("p05", R.x, R.z, .6, "CrouchIdle", .97); beast(f, "giraffe", R.x - 1.9, R.z - .7, 1.0, 1.1)},
		{"t": 5.8, "alone": true, "a": [v(X + 5, 2.4, -300), v(X, 6, -326)], "b": [v(X + 4, 2.0, -306), v(X, 5, -326)], "text": "He thinks that he left her with nobody.", "look": DUSK, "song": "", "sound": "bell", "do": func(f): f.clear(); f.put("sefu", X, -320., 0., "w_mourn", 1.)}]
static func hour() -> Array:
	var T := v(X - 5, 0, -317.)
	var z := 58.
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 2.2, bow)
	return [
		{"t": 6.4, "alone": true, "a": [T + v(6.4, 3.2, 6.0), T + v(-1, .5, -2)], "b": [T + v(5.0, 2.6, 4.8), T + v(-1, .5, -2)], "text": "He slept for one hour. I timed it.\nTen thousand animals stood round him, and not one of them coughed.", "look": HALL, "song": "", "sound": "whisper", "do": func(f): walk(false); f.clear(); f.put("sefu", T.x - 1.4, T.z - 2.4, .5, "CrouchIdle", 1.); beast(f, "giraffe", T.x - 4.6, T.z - 1.2, 1.2, 1.1)},
		{"t": 5.4, "alone": true, "a": [v(X + 2.6, 1.2, -290), v(X, 1.5, -297)], "b": [v(X + 1.8, 1.4, -292), v(X, 1.6, -297)], "text": "Bom.", "look": DAY, "sound": "heavy", "by": "Sefu Amani", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("sefu", X, -297., .2, "w_stand", 1.)},
		{"t": 6.6, "alone": true, "a": [v(X + 66, 5.0, -224), v(X + 40, 1.6, -262)], "b": [v(X + 74, 4.0, -230), v(X + 44, 1.6, -262)], "text": "And forty thousand feet came down together.\nYou do not hear it. It comes up through your knees.", "look": DAY, "song": "title", "sound": "heavy", "do": func(f): f.clear(); walk(true)},
		{"t": 6.4, "alone": true, "a": [v(X + 4.6, 1.7, -232), v(X, 1.5, -238)], "b": [v(X + 3.2, 1.7, -233), v(X, 1.6, -238)], "text": "And then he did what no drummer had done in a thousand years.\nHe looked round.", "look": DAY, "do": func(f): f.clear(); f.put("sefu", X, -238., PI - .5, "w_stand", 1.); [[-3.0, -246., "antelope", 1.], [2.4, -247., "antelope", 1.05], [-.4, -250., "giraffe", 1.05], [5.0, -251., "antelope", 1.], [-5.4, -251., "antelope", 1.]].map(func(q): beast(f, q[2], X + q[0], q[1], .05 * q[0], q[3]))},
		{"t": 6.8, "alone": true, "a": [v(X + 3.4, 2.6, z - 6.4), v(X, .9, z + 2)], "b": [v(X + 2.2, 4., z - 8), v(X, .8, z + 2)], "text": "They had packed the whole camp before he reached it. And then they put it down again.\nThey waited, for an hour. It is the law now. And they bowed.", "look": DAY, "do": func(f): f.clear(); rows.call(f, .6); f.put("amara", X - .9, z - .4, 0., "w_bow", 1.); f.put("kito", X + .9, z - .4, 0., "w_bow", 1.); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm()); f.put("jabari", X + 1.3, z + 2.6, -.6, "w_bow", 1.)},
		{"t": 6.2, "alone": true, "a": [v(X + 96, 2.0, -110), v(X + 112, 1.0, -124)], "b": [v(X + 93, 1.8, -113), v(X + 112, 1.0, -124)], "text": "Only the storks were early. They come from the top of the world.\nThey stood in the warm mud, and would not sing.", "look": DUSK, "song": "", "sound": "splash", "do": func(f): f.clear(); [[0, 0], [1.6, 1.2], [-1.4, 1.8], [2.8, -.6], [-2.6, -.4], [.6, 3.]].map(func(q): beast(f, "stork", X + 97.5 + q[0], -119.5 + q[1] * .8, 2.4 + q[0] * .3, 1.15))},
		{"t": 5.6, "alone": true, "a": [v(X + 95.6, 1.0, -116.4), v(X + 97.5, .75, -119.5)], "b": [v(X + 96.2, .85, -117.6), v(X + 97.5, .6, -119.5)], "text": "", "title": ["Birds with Cold Feet", "There was ice on them, and in the ice somebody was singing"], "look": PAST, "sound": "bell", "do": func(f): f.clear(); beast(f, "stork", X + 97.5, -119.5, .9, 1.3); f.glow(X + 97.4, -119.2, .15, "#a8e8ff", 2.2, 3.)}]
