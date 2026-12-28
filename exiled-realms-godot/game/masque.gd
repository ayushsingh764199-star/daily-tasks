class_name Masque
## The films of Blackwater Swamp: the ticket, the three who did what they were told, the last night that never ended, and four hundred people going home.
const X := -10000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., 0., 0.]
const DUSK := [0., .15, .1, .45]
const NIGHT := [0., .3, .3, .8]
const STAGE_ := [0., .9, .5, .8]
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 5.8, "alone": true, "a": [p + v(1.2, 2.6, -6), p + v(0, 1.4, 6)], "b": [p + v(0.8, 2.8, -8), p + v(0, 1.4, 3)], "text": "The strings on the chair went up into a tree. So I climbed the tree.\nOn the other side of it, it was raining.", "look": DUSK, "song": "forest", "sound": "splash", "do": func(f): f.walkers([me()], X, 178, 168, true)},
		{"t": 6.2, "alone": true, "a": [v(X + 40, 20, 122), v(X, 4, 30)], "b": [v(X + 28, 15, 106), v(X, 3, 10)], "text": "A town on planks, and a lamp in every window.\nIt was the prettiest place that I had ever been afraid of.", "look": DAY, "song": "swamp", "do": func(f): f.clear()},
		{"t": 6.4, "alone": true, "a": [v(X + 2.8, 1.5, 49.6), v(X - .6, 1.4, 44)], "b": [v(X + 1.9, 1.6, 48.), v(X - .4, 1.5, 44)], "text": "‘Lovely evening,’ said the first one. ‘Lovely evening,’ said the second.\n‘Lovely evening,’ said the third. And they all smiled, at the same time.", "look": DUSK, "do": func(f): f.put("b01", X - 1.7, 44., .2, "w_stand"); f.put("b00", X - .4, 43.8, .1, "w_stand"); f.put("b05", X + .9, 44., -.1, "w_stand")},
		{"t": 6.2, "alone": true, "a": [v(X + 5, 2.2, -214), v(X, 3, -262)], "b": [v(X + 2, 2.8, -222), v(X, 5, -290)], "text": "And across the water there was a theatre with its lights on.\nIt had been under the river for eleven years. I could hear the applause.", "look": NIGHT, "song": "", "sound": "whisper", "do": func(f): f.clear()},
		{"t": 4.2, "alone": true, "a": [v(X + 30, 18, 118), v(X, 4, 30)], "b": [v(X + 22, 14, 106), v(X, 4, 26)], "text": "", "look": DAY, "title": ["Blackwater Swamp", "Recommended level 45 and up"], "song": "swamp"}]
static func middle(k: String) -> Array:
	var B := v(X, 0, 40)
	var Q_ := v(X, 0, -304)
	var D_ := v(X - 6.6, 0, -236.6)
	match k:
		"pike":
			return ["‘Somebody is coming.’ ‘Who can it be?’ ‘It is only a knight.’", "Come out of there, Lorcan.", [
				{"t": 6.0, "alone": true, "a": [Q_ + v(2.0, 1.2, 2.6), Q_ + v(0, 1.0, 0)], "b": [Q_ + v(1.3, 1.2, 1.9), Q_ + v(0, 1.1, 0)], "text": "I had a box, and a candle, and the book.\nIf you looked down, you’d see my mouth moving. Nobody looked down.", "look": STAGE_, "song": "swamp", "by": "Lorcan Pike", "on": "h", "do": func(f): f.tag.h = f.put("pike", Q_.x, Q_.z, .3, "CrouchIdle", 1.04); f.glow(Q_.x + .6, Q_.z + .7, .7, "#ffc070", 2., 4.)},
				{"t": 6.2, "alone": true, "a": [Q_ + v(-2.0, 1.3, 3.0), Q_ + v(.4, 1.3, 0)], "b": [Q_ + v(-1.4, 1.4, 2.2), Q_ + v(.5, 1.45, 0)], "text": "The water was up to here. And she stopped, and she looked at me.\nIn thirty years, it was the first time that anybody had looked at me.", "look": STAGE_, "by": "Lorcan Pike", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("pike", Q_.x - .9, Q_.z + .4, .9, "CrouchIdle", 1.04); f.put("delphine", Q_.x + .9, Q_.z, -1.2, "w_stand", 1.)},
				{"t": 6.2, "alone": true, "a": [Q_ + v(1.2, .9, 1.7), Q_ + v(0, .95, 0)], "b": [Q_ + v(.8, .95, 1.2), Q_ + v(0, 1.0, 0)], "text": "I had one thing to say. I had it on my tongue. ‘The water’s coming in.’\nAnd I looked at the book. And it wasn’t in the book.", "look": STAGE_, "sound": "whisper", "by": "Lorcan Pike", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("pike", Q_.x, Q_.z, .4, "CrouchIdle", 1.04); f.glow(Q_.x + .5, Q_.z + .8, .6, "#ffb060", 1.4, 3.)}]]
		"delphine":
			return ["Thank you. Thank you. You’re too kind. Thank you.", "There is nobody there, Delphine.", [
				{"t": 6.0, "alone": true, "a": [B + v(2.2, 1.4, 3.2), B + v(0, 1.2, 0)], "b": [B + v(1.5, 1.45, 2.3), B + v(0, 1.3, 0)], "text": "I learned it all. Every breath. I used to do it in the kitchen.\nMy mother said, ‘Who are you talking to?’ I said, ‘Nobody, Mama. I’m the understudy.’", "look": DUSK, "song": "swamp", "by": "Delphine Arrow", "on": "h", "do": func(f): f.tag.h = f.put("delphine", X, B.z, .2, "w_talk", 1.); f.glow(X - .8, B.z + 1., 1.5, "#ffc070", 2., 5.)},
				{"t": 6.4, "alone": true, "a": [Q_ + v(-.6, 1.5, 4.0), Q_ + v(0, 1.3, 0)], "b": [Q_ + v(-.3, 1.55, 2.8), Q_ + v(0, 1.4, 0)], "text": "And then one night the queen had a sore throat. And they put the crown on me.\nIt fitted. It had always fitted.", "look": STAGE_, "by": "Delphine Arrow", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("delphine", Q_.x, Q_.z, 0., "w_stand", 1.); f.candles(Q_.x, Q_.z)},
				{"t": 6.2, "alone": true, "a": [Q_ + v(1.4, 1.5, 1.9), Q_ + v(0, 1.55, 0)], "b": [Q_ + v(.9, 1.6, 1.3), Q_ + v(0, 1.62, 0)], "text": "I felt it round my ankles. It was so cold. And I thought: not now.\nPlease. I’ve only got six pages left.", "look": STAGE_, "sound": "whisper", "by": "Delphine Arrow", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("delphine", Q_.x, Q_.z, .3, "w_mourn", 1.); f.glow(Q_.x + .8, Q_.z + 1., 1.8, "#ffd0a0", 1.8, 4.)}]]
		"hobb":
			return ["Won’t be long now. Won’t be long now.", "How long have you been saying that, Hobb?", [
				{"t": 6.0, "alone": true, "a": [D_ + v(2.4, 1.5, 3.4), D_ + v(0, 1.3, 0)], "b": [D_ + v(1.7, 1.5, 2.6), D_ + v(0, 1.4, 0)], "text": "Thirty years on the stage door. I knew all their names. I had a tin of biscuits.\nThe little angel used to have two.", "look": DUSK, "song": "swamp", "by": "Hobb Carrow", "on": "h", "do": func(f): f.tag.h = f.put("hobb", D_.x, D_.z, .2, "w_stand", 1.12); f.put("f16", D_.x + 1.3, D_.z + .5, -1.3, "w_stand", .62)},
				{"t": 6.2, "alone": true, "a": [D_ + v(-2.0, 1.5, 2.8), D_ + v(.2, 1.5, 0)], "b": [D_ + v(-1.4, 1.6, 2.0), D_ + v(.2, 1.6, 0)], "text": "He was so polite. ‘Hobb, would you lock up? They’ll only panic.’\nAnd I thought, that’s kind of him. He’s thinking of them.", "look": NIGHT, "by": "Hobb Carrow", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("hobb", D_.x + .2, D_.z, -.4, "h_stand", 1.12); f.glow(D_.x - .8, D_.z + .8, 1.8, "#ffb060", 2., 5.)},
				{"t": 6.4, "alone": true, "a": [D_ + v(1.2, 1.4, 1.6), D_ + v(0, 1.5, 0)], "b": [D_ + v(.8, 1.5, 1.1), D_ + v(0, 1.6, 0)], "text": "They knocked for a bit. Then they knocked very hard. Then it was only one of them.\nLow down. He was asking if there were any biscuits.", "look": NIGHT, "sound": "whisper", "by": "Hobb Carrow", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("hobb", D_.x, D_.z, 2.6, "w_mourn", 1.12); f.glow(D_.x + .7, D_.z + .6, 1.6, "#ffb060", 1.4, 4.)}]]
	return ["", "", []]
static func meet(k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var big: float = {"pike": 1.06, "delphine": 1.06, "hobb": 1.18}[k]
	var L: Array = Marsh.STAGE[k]
	var w: Dictionary = Marsh.WHO[k]
	var M := middle(k)
	var o := [{"t": 4.5, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.45 * big)], "text": M[0], "look": L, "song": "boss1", "sound": "whisper", "by": w.name, "on": "him"}]
	o.append_array(M[2])
	o.append({"t": 3.6, "empty": true, "a": [at.call(4.2, .75, 1.6), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.68), at.call(6.4, 0, 1.72)], "text": M[1], "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())})
	o.append({"t": 4.2, "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.5 * big)], "b": [at.call(1.75, .32, 1.52 * big), at.call(0, 0, 1.6 * big)], "text": "“" + Marsh.LINES[k].in + "”", "title": [w.name, w.title], "look": L, "sound": "heavy", "by": w.name, "on": "him"})
	return o
## The Puppeteer for a film: hanging in the air with his arms out.
static func loom_(f: Film, x: float, z: float, y: float, yaw := 0., s := 2.05, bow := 0.) -> Actor:
	var a: Actor = f.put("puppeteer", x, z, yaw, "", s)
	a.position.y = Game.H(x, z) + y
	Puppeteer.hold_(a, 1.3, 1.05 * (1. - bow), 0., bow)
	return a
## Marionettes that hang in a row.
static func row_(f: Film, n: int, c: Vector3, wide := 1.5):
	for i in n:
		f.put("marion", c.x + (i - (n - 1) / 2.) * wide, c.z - .5 * (i % 2), .2 * sin(i * 2.), "w_hang", 1.)
## Auberon Vask: the family he found, the last night, the locked doors, the string.
static func house() -> Array:
	var c := v(X, 0, -300)
	var B := v(X, 0, 40)
	return [
		{"t": 5.8, "alone": true, "a": [v(X + 1.8, 1.4, -262), v(X, 3, -290)], "b": [v(X + .9, 1.8, -268), v(X, 5, -316)], "text": "There were four hundred seats, and I could feel all of them looking.\nThe curtain was up. Of course it was. It had never come down.", "look": STAGE_, "song": "", "sound": "whisper", "by": "Kael", "do": func(f): f.walkers([me()], X, -264, -276, true)},
		{"t": 6.4, "alone": true, "a": [B + v(2.6, 1.5, 3.6), B + v(0, 1.3, 0)], "b": [B + v(1.8, 1.5, 2.7), B + v(0, 1.4, 0)], "text": "He was called Auberon Vask. He found people in ditches, and he told them that they were dukes.\nAnd they stood up straight, and they were.", "look": DAY, "song": "swamp", "by": "Kael", "do": func(f): f.clear(); f.put("b02", X + .8, B.z, -1.2, "w_talk", 1.); f.put("b04", X - .7, B.z + .1, 1.2, "w_stand", .97)},
		{"t": 6.4, "alone": true, "a": [c + v(-2.6, 1.5, 5.0), c + v(0, 1.2, 0)], "b": [c + v(-1.8, 1.5, 4.0), c + v(0, 1.2, 0)], "text": "Every season there was a last night. They hugged each other, and they went home.\nAnd he swept the stage by himself.", "look": STAGE_, "by": "Kael", "do": func(f): f.clear(); f.put("b02", c.x, c.z, .3, "w_sweep", 1.); f.glow(c.x + 1.4, c.z + 1.4, 1.4, "#ffc070", 1.8, 6.)},
		{"t": 6.8, "alone": true, "a": [c + v(2.6, 1.3, 4.4), c + v(-.2, 1.6, 0)], "b": [c + v(1.8, 1.45, 3.4), c + v(-.2, 1.8, 0)], "text": "A tall man stood next to him, while the water came up. ‘They will only stop if you stop,’ he said.\nAnd he gave him a ball of string.", "look": STAGE_, "song": "forest", "by": "The Architect", "do": func(f): f.clear(); f.put("b02", c.x - .9, c.z + 1.4, .9, "w_mourn", 1.); Reel.architect(f, c + v(.8, 0, 1.4)); f.glow(c.x, c.z + 2.8, 1.6, "#ffd0a0", 2., 5.)},
		{"t": 6.4, "alone": true, "a": [c + v(.8, 1.4, 6.4), c + v(0, 2.6, -4)], "b": [c + v(.3, 1.6, 5.0), c + v(0, 3.4, -4)], "text": "He took off his own face, so that nobody would look at him instead of them.\nHe has not looked at them for a long time, either. He is afraid of what he would see.", "look": STAGE_, "sound": "bell", "by": "Kael", "do": func(f): f.clear(); row_(f, 5, c); loom_(f, c.x, c.z - 5., 1.6); f.glow(c.x + 1.5, c.z - 1.5, 4.4, "#ffd0a0", 2.6, 9.)},
		{"t": 6.2, "alone": true, "a": [c + v(.6, 1.3, 7.4), c + v(0, 3.4, -5)], "b": [c + v(0, 1.6, 4.6), c + v(0, 4.0, -5)], "text": "Good evening. You are late, but we have kept your place.\nLift your arm.", "look": STAGE_, "sound": "whisper", "by": "The Puppeteer", "on": "d", "do": func(f): f.clear(); f.tag.d = loom_(f, c.x, c.z - 6., 1.2); row_(f, 2, c + v(0, 0, -2.4), 5.); f.glow(c.x + 1.2, c.z - 2.6, 4.6, "#ffd8b0", 3., 9.)}]
static func pike() -> Array:
	var c := v(X + 8, 0, -116)
	var B := v(X, 0, 40)
	return [
		{"t": 6.0, "alone": true, "a": [c + v(1.6, 1.1, 2.6), c + v(0, .5, 0)], "b": [c + v(1.0, 1.2, 1.8), c + v(0, .6, 0)], "text": "I opened the book at the last page. Under the last line, very small, somebody had written:\n‘The water’s coming in.’ And crossed it out.", "look": DUSK, "song": "forest", "do": func(f): f.tag.k = f.put(me(), c.x + .3, c.z, -.6, "CrouchIdle", 1.075); f.glow(c.x - .3, c.z + .6, .6, "#ffe0b0", 1.8, 4.)},
		{"t": 5.8, "alone": true, "a": [B + v(2.0, 1.4, 3.0), B + v(0, 1.4, 0)], "b": [B + v(1.4, 1.5, 2.2), B + v(0, 1.5, 0)], "text": "In Reedhaven a woman stopped in the middle of ‘Lovely evening’.\nShe thought about it. ‘Actually,’ she said, ‘it’s horrible.’", "look": DUSK, "sound": "gem", "do": func(f): f.clear(); f.put("b01", X, B.z, .3, "w_talk")}]
static func delphine() -> Array:
	var c := v(X - 60, 0, -140)
	return [
		{"t": 6.2, "alone": true, "a": [c + v(1.6, 1.4, 2.4), c + v(0, 1.4, 0)], "b": [c + v(1.0, 1.5, 1.7), c + v(0, 1.5, 0)], "text": "Would you do something for me? Would you clap?\nOnly once. I’d like to know what it sounds like, when it’s for me.", "look": DUSK, "song": "forest", "by": "Delphine Arrow", "on": "d", "do": func(f): f.tag.d = f.put("delphine", c.x, c.z, .4, "w_bow", 1.); f.ghost(f.tag.d)},
		{"t": 6.0, "alone": true, "a": [c + v(2.2, 1.5, 3.4), c + v(0, 1.2, 0)], "b": [c + v(1.6, 1.5, 2.6), c + v(0, 1.2, 0)], "text": "I took off my gauntlets, and I clapped.\nIt was the only sound in the whole swamp. It went on for a long time.", "look": DUSK, "do": func(f): f.clear(); f.put(me(), c.x, c.z, .4, "h_stand", 1.075)}]
static func stage() -> Array:
	var c := v(X - 6.6, 0, -239)
	return [
		{"t": 6.0, "alone": true, "a": [c + v(2.0, 1.5, 4.0), c + v(0, 1.4, 0)], "b": [c + v(1.2, 1.5, 3.0), c + v(0, 1.4, 0)], "text": "It opened outwards. I had been pushing.\nBehind it there was a corridor, and forty hooks, and forty coats.", "look": NIGHT, "song": "forest", "sound": "door", "do": func(f): f.put(me(), c.x + .2, c.z + 1.6, PI, "h_stand", 1.075, arm()); f.glow(c.x, c.z + .5, 1.2, "#ffc070", 3., 6.)},
		{"t": 6.0, "alone": true, "a": [v(X + 3, 1.6, -252), v(X, 3, -272)], "b": [v(X + 1.6, 1.8, -256), v(X, 4, -284)], "text": "And at the end of the corridor there was a man, on a chair, with a tin on his knees.\nHe stood up. He went on standing up for quite a while.", "look": NIGHT, "do": func(f): f.clear(); f.put("hobb", X, -264., .1, "w_stand", 1.18); f.glow(X + 1.2, -262., 2., "#ffc070", 2.4, 7.)}]
static func hobb() -> Array:
	var c := v(X, 0, -262)
	return [
		{"t": 6.2, "alone": true, "a": [c + v(1.8, 1.4, 2.8), c + v(0, 1.4, 0)], "b": [c + v(1.2, 1.5, 2.), c + v(0, 1.5, 0)], "text": "Take the tin. There’s one left. I’ve been keeping it.\nHe’s only small. He’ll be up on the wire.", "look": NIGHT, "song": "forest", "by": "Hobb Carrow", "on": "d", "do": func(f): f.tag.d = f.put("hobb", c.x, c.z, .4, "w_stand", 1.12); f.ghost(f.tag.d)},
		{"t": 6.0, "alone": true, "a": [v(X + 1.2, 1.4, -266), v(X, 4, -290)], "b": [v(X + .4, 1.5, -270), v(X, 6, -312)], "text": "I looked up. There was a wire, and on the wire there was an angel, with one wing.\nHe put his finger to his lips. The music had started.", "look": STAGE_, "sound": "whisper", "do": func(f): f.clear(); f.walkers([me()], X, -268, -276, true); var a = f.put("f16", X + 1.5, -277., .2, "w_hang", .7); a.position.y = Game.H(X, -277.) + 3.4; wire(f, Vector3(X, a.position.y - .02, -277.)); f.glow(X + 1.5, -275.4, 4.6, "#ffd8b0", 2.4, 5.)}]
const ROW := ["b00", "b01", "b02", "b03", "b04", "b05", "b06", "b07", "f16", "f17", "halen", "edda"]
## The end of the realm: the last bow, the coats, the town, what Draven found, eight keyholes, and snow.
static func bow() -> Array:
	var z := 52.
	var c := v(X, 0, -300)
	var W := [0., .05, .05, .2]
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 1.8, bow)
	return [
		{"t": 6.6, "alone": true, "a": [c + v(2.6, 1.4, 5.4), c + v(0, 1.2, 0)], "b": [c + v(1.8, 1.5, 4.4), c + v(0, 1.2, 0)], "text": "Thaddeus brought the curtain down. It took eleven years.\nAnd they all bowed, the real ones and the wooden ones, and then they let go of each other’s hands.", "look": STAGE_, "song": "title", "do": func(f): for i in 6: var a = f.put(["b00", "marion", "b03", "delphine", "marion", "b05"][i], c.x + (i - 2.5) * 1.1, c.z, 0., "w_bow", 1.); f.candles(c.x, c.z + 1.)},
		{"t": 6.4, "alone": true, "a": [c + v(1.6, 1.4, 2.6), c + v(0, 1.3, 0)], "b": [c + v(1.1, 1.45, 1.9), c + v(0, 1.4, 0)], "text": "There you are, Auberon. You’ve got something on your nose.\n…It was a good play. It was always a good play. Come on. Get your coat.", "look": STAGE_, "by": "Edda", "on": "b", "do": func(f): f.clear(); f.tag.b = f.put("edda", c.x + .6, c.z, -1.2, "w_talk", 1.); var a = f.put("b02", c.x - .7, c.z, 1.2, "w_mourn", 1.); f.ghost(a); f.glow(c.x, c.z + 1., 1.4, "#ffd0a0", 1.8, 5.)},
		{"t": 6.2, "alone": true, "a": [v(X - 1.6, 3.0, -44), v(X, .8, -62)], "b": [v(X - 1.2, 2.6, -46), v(X, .8, -62)], "text": "Four hundred people came home over the bridge that night. All out of step.\nThey were cross, and wet, and late, and one of them fell down the hole.", "look": NIGHT, "song": "swamp", "sound": "splash", "do": func(f): f.clear(); f.walkers(["b03", "b00", "b05", "b06"], X, -72, -52); f.walkers(["b01", "b04", "b07"], X, -76, -56)},
		{"t": 6.6, "alone": true, "a": [v(X + 3.2, 2.6, z - 6.4), v(X, .9, z + 2)], "b": [v(X + 2., 4., z - 8), v(X, .8, z + 2)], "text": "In Reedhaven they bowed as well, and nobody pulled a string.\nThey were terrible at it. Everybody did it at a different moment.", "look": W, "song": "title", "do": func(f): f.clear(); rows.call(f, .5); f.tag.b = f.put("mirela", X, z - .4, 0., "w_bow", 1.); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm())},
		{"t": 6.8, "alone": true, "a": [c + v(-2.0, 1.4, 1.2), c + v(.2, 1.4, -2)], "b": [c + v(-1.4, 1.45, .4), c + v(.2, 1.45, -2)], "text": "This one has my coat. And there’s a script in its pocket. ‘He is an orphan. He trusts nobody.\nHe always stands near the door.’ …Kael. Somebody WROTE that.", "look": STAGE_, "song": "forest", "by": "Draven", "on": "z", "do": func(f): f.clear(); f.tag.z = f.put("draven", c.x + .6, c.z - 2., -1.1, "h_stand", 1.); f.put("marion", c.x - .8, c.z - 2.4, .5, "w_hang", 1.); f.glow(c.x, c.z - .8, 1.6, "#ffd0a0", 2., 5.)},
		{"t": 5.6, "alone": true, "a": [c + v(1.9, 1.5, .4), c + v(-.2, 1.5, -2)], "b": [c + v(1.4, 1.55, -.2), c + v(-.2, 1.55, -2)], "text": "The door is over there, Draven. Nobody is holding it.\nWho is it that keeps deciding to stay?", "look": STAGE_, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.put("draven", c.x + .6, c.z - 2., -1.2, "h_stand", 1.); f.tag.k = f.put(me(), c.x - .8, c.z - 1.8, 1.3, "h_stand", 1.075, arm()); f.glow(c.x, c.z - .8, 1.6, "#ffd0a0", 2., 5.)},
		{"t": 6.8, "alone": true, "a": [c + v(2.4, 1.6, -13), c + v(0, 4.0, -26)], "b": [c + v(1.2, 1.7, -15), c + v(0, 4.8, -26)], "text": "Behind the last piece of scenery there was no wall. There were eight keyholes in the dark, in a ring.\nAnd behind them, very far away, there was a chair, and somebody was sitting in it.", "look": STAGE_, "sound": "bell", "do": func(f): f.clear(); ring8(f, c + v(0, 0, -23.4)); f.put(me(), c.x + .2, c.z - 17., PI, "h_stand", 1.075, arm())},
		{"t": 6.8, "alone": true, "a": [v(X + 2.4, 1.6, 164), v(X, 1.6, 172)], "b": [v(X + 1.6, 1.5, 165.6), v(X, 1.6, 173)], "text": "On the road out it began to snow. In a swamp. In summer.\nAnd all the frogs stopped at once, as if something out there was trying to listen.", "look": NIGHT, "song": "", "sound": "whisper", "do": func(f): f.clear(); snow(f, v(X, 0, 169)); f.put(me(), X + .3, 170., 0., "h_stand", 1.075, arm())},
		{"t": 5.0, "alone": true, "a": [v(X + 1.6, 1.5, 165.6), v(X, 1.6, 173)], "b": [v(X + 1.2, 1.6, 166.6), v(X, 2.4, 174)], "text": "", "look": [0., .9, .9, 1.], "title": ["The Sound of Snow", "Chapter 7 comes in a later update"], "sound": "heavy"}]
## Eight keyholes in a ring, each with the light of one land. Six are lit.
static func ring8(f: Film, c: Vector3):
	var n := Node3D.new()
	for i in 8:
		var w := i * TAU / 8.
		var lit: bool = i < 6
		var col: String = ["#5affa0", "#cfe4ff", "#ffb84a", "#a87aff", "#5a9aff", "#ff5a6a", "#2a2e38", "#2a2e38"][i]
		var t := TorusMesh.new()
		t.inner_radius = .20
		t.outer_radius = .30
		t.rings = 16
		t.ring_segments = 5
		var m := Game.I.shape(t, Boss.glow(col, 2.2 if lit else 1.), Vector3(sin(w) * 2.3, 4.7 + cos(w) * 2.3, 0))
		m.rotation.x = PI / 2
		n.add_child(m)
		var b := BoxMesh.new()
		b.size = Vector3(.09, .26, .03)
		n.add_child(Game.I.shape(b, Boss.glow(col, 1.6 if lit else .8), Vector3(sin(w) * 2.3, 4.52 + cos(w) * 2.3, 0)))
	n.position = Vector3(c.x, Game.H(c.x, c.z), c.z)
	Game.I.add_child(n)
	f.cast.append(n)
	f.glow(c.x, c.z + 1.4, 3.6, "#c8d8ff", 1.6, 7.)
static func wire(f: Film, p: Vector3):
	var c := CylinderMesh.new()
	c.top_radius = .02
	c.bottom_radius = .02
	c.height = 40.
	var m := Game.I.shape(c, Boss.glow("#e8d8b8", 1.), p)
	m.rotation.z = PI / 2
	Game.I.add_child(m)
	f.cast.append(m)
static func snow(f: Film, p: Vector3):
	var s := Caldera.puff(170, Vector3(7, .5, 7), .05, Color(1, 1, 1, .9), 6.)
	s.direction = Vector3(.2, -1, .1)
	s.initial_velocity_min = .6
	s.initial_velocity_max = 1.1
	s.gravity = Vector3(.05, -.04, 0)
	s.position = Vector3(p.x, Game.H(p.x, p.z) + 5., p.z)
	Game.I.add_child(s)
	f.cast.append(s)
