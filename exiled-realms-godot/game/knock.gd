class_name Knock
## The films of the Shattered Badlands: a town that whispers, Ephraim's own story, twenty-six marks on a wall, and the day it got loud.
const X := -22000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., .1, 0.]
const DUSK := [0., .30, .2, .1]
const HALL := [0., .6, .2, .15]
const PAST := [0., .45, .3, .35]
const ROW := ["k00", "k01", "k02", "k03", "k04", "k05", "k06", "k07", "k01", "k00", "k05", "k04"]
## A spot before the wall with the marks: so far to the side, so far from it, so high.
static func w_(side: float, out_: float, h := 0.) -> Vector3: return Vector3(X - 170.95 - .323 * side + .946 * out_, h, 101.56 - .946 * side - .323 * out_)
static func by_(f: Film, who_: String, side: float, out_: float, a: String, s := 1., tag := ""):
	var p := w_(side, out_)
	var n = f.put(who_, p.x, p.z, 1.9 + PI, a, s)
	if tag != "":
		f.tag[tag] = n
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 5.8, "alone": true, "a": [p + v(3.4, 1.3, -7), p + v(-1, 1.5, 3)], "b": [p + v(2.4, 1.7, -9), p + v(-1, 1.6, 0)], "text": "The way down was hot, and red, and quite silent.\nOnly very far below, somebody was knocking.", "look": DUSK, "song": "", "sound": "heavy", "do": func(f): f.walkers([me()], X - 1, 178, 168, true)},
		{"t": 6.2, "alone": true, "a": [v(X + 6, 13, 122), v(X, 4, 60)], "b": [v(X + 4, 10, 112), v(X, 3, 50)], "text": "Copperledge has two hundred doors, one forge, and a bell.\nYou will not hear any of them.", "look": DAY, "song": "badland", "do": func(f): f.clear()},
		{"t": 5.8, "alone": true, "a": [v(X + 2.0, 1.6, 58), v(X - 1.0, 1.3, 54)], "b": [v(X + 1.2, 1.6, 57), v(X - .9, 1.4, 54)], "text": "There is felt on the boots, and wool in the bell.\nNobody has told a child to be quiet for years. The children do it by themselves.", "look": DAY, "do": func(f): f.put("k03", X - 1.5, 54., PI / 2, "w_talk"); f.put("k02", X - .3, 54., -PI / 2, "w_stand")},
		{"t": 6., "alone": true, "a": [v(X + 5, 2.4, -258), v(X, 2., -290)], "b": [v(X + 3.4, 2.2, -264), v(X, 2., -296)], "text": "Because of him.\nHe is not angry. He is only trying to hear something.", "look": HALL, "song": "", "sound": "whisper", "do": func(f): f.clear(); f.put("ephraim", X, -290., 0., "w_mourn", 1.)},
		{"t": 4.2, "a": [v(X + 24, 17, 94), v(X, 3, 20)], "b": [v(X + 18, 15, 86), v(X, 3, 16)], "text": "", "title": ["Shattered Badlands", "Recommended level 28 and up"], "look": DAY, "song": "badland", "do": func(f): f.clear()}]
static func meet(_k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var L: Array = Copper.STAGE.ephraim
	var G := v(X - 158, 0, 91) # before the west gallery
	var by := "Ephraim Coll"
	return [
		{"t": 4.8, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.6)], "text": "Shh.", "look": L, "song": "", "sound": "whisper", "by": by, "on": "him"},
		{"t": 6.4, "alone": true, "a": [G + v(6.4, 1.7, 2.6), G + v(0, 1.2, 0)], "b": [G + v(4.8, 1.6, 1.8), G + v(0, 1.1, 0)], "text": "It came down at ten to four. My two boys were in there.\nOn the ninth day I heard a knock. I SAID so. I said, turn it off, and listen.", "look": PAST, "song": "badland", "by": by, "on": "h", "do": func(f): f.tag.h = f.put("ephraim", G.x, G.z, PI + 1.3, "w_mourn", 1.); f.put("k00", G.x + 2.0, G.z + 1.4, -1.8, "w_stand"); f.put("k06", G.x + 2.6, G.z - .6, -1.5, "w_fold")},
		{"t": 6.2, "alone": true, "a": [G + v(5.2, 1.5, -1.4), G + v(1.4, 1.2, .6)], "b": [G + v(4.2, 1.5, -.9), G + v(1.2, 1.3, .5)], "text": "A quarter of an hour. That’s all they gave me.\nThen a man looked at his watch. And they turned it on again.", "look": PAST, "sound": "heavy", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("ephraim", G.x, G.z, PI / 2, "w_mourn", 1.); f.put("k04", G.x + 2.2, G.z + 1.0, 1.4, "w_fold"); f.put("k06", G.x + 2.9, G.z + .2, 1.2, "w_stand")},
		{"t": 6.6, "alone": true, "a": [G + v(3.4, 1.4, 1.8), G + v(0, .8, 0)], "b": [G + v(2.3, 1.2, 1.2), G + v(0, .8, 0)], "text": "I lay here for a month, with my ear on the rock. And it went thump. Thump. Thump.\nI couldn’t hear them. I could only hear that it was earning money.", "look": PAST, "song": "", "sound": "heavy", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("ephraim", G.x, G.z, PI + 1.3, "CrouchIdle", 1.)},
		{"t": 5.8, "alone": true, "a": [w_(-2.6, 3.6, 1.5), w_(0.4, 0.4, 1.5)], "b": [w_(-1.9, 2.9, 1.5), w_(0.5, 0.4, 1.5)], "text": "And the wall said twenty-six.\nSo now it is quiet. It’s all that I ever wanted. A quarter of an hour, and then one more.", "look": PAST, "sound": "bell", "by": by, "on": "h", "do": func(f): f.clear(); by_(f, "ephraim", .6, 1.3, "w_stand", 1., "h")},
		{"t": 4.6, "empty": true, "a": [at.call(4.2, .75, 1.7), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.7), at.call(6.4, 0, 1.72)], "text": "Somebody is knocking, Ephraim. Not then. Now.", "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())},
		{"t": 5., "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.6)], "b": [at.call(1.85, .32, 1.62), at.call(0, 0, 1.72)], "text": "“" + Copper.LINES.ephraim.in + "”", "title": ["Ephraim Coll", "He Is Listening"], "look": L, "song": "boss1", "sound": "heavy", "by": by, "on": "him"}]
static func film(k: String) -> Array:
	return marks() if k == "marks" else loud()
static func marks() -> Array:
	var G := v(X - 158, 0, 91)
	return [
		{"t": 6.4, "alone": true, "a": [w_(3.4, 6.2, 2.0), w_(0.2, 0, 1.3)], "b": [w_(2.4, 4.4, 1.8), w_(0, 0, 1.4)], "text": "They had kept it neat. Twenty-six men, and each one had cut a corner of it.\nIt was the tidiest wall that I had ever seen.", "look": HALL, "song": "badland", "sound": "heavy", "by": "Kael", "do": func(f): f.clear(); by_(f, me(), .8, 1.5, "w_mourn", 1.075)},
		{"t": 6.2, "alone": true, "a": [w_(2.2, 2.6, 1.7), w_(-0.3, 0.4, 1.5)], "b": [w_(1.7, 2.1, 1.65), w_(-0.4, 0.2, 1.5)], "text": "I put my hand on it. The stone was warm, from the sun.\nAnd then it knocked.", "look": HALL, "song": "", "sound": "heavy", "by": "Kael", "do": func(f): f.clear(); by_(f, me(), -.4, 1.0, "w_stand", 1.075)},
		{"t": 5.6, "alone": true, "a": [v(X + 3, 1.6, -246), v(X, 1.6, -300)], "b": [v(X + 2, 1.7, -250), v(X, 3.4, -326)], "text": "Three slow. Three quick. Three slow.\nIt was not from thirty years ago.", "look": DUSK, "sound": "heavy", "do": func(f): f.clear()}]
static func loud() -> Array:
	var w := v(X, 0, -322.)
	var z := 58.
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 2.2, bow)
	var five := func(f: Film, x: float, z_: float, a: String, yaw_ := 0.): [["briony", 0., .96], ["k00", -1.0, 1.], ["k01", 1.0, .97], ["k04", -1.9, 1.02], ["k06", 1.9, 1.08]].map(func(q): f.put(q[0], x + q[1], z_ - absf(q[1]) * .22, yaw_ - q[1] * .12, a, q[2]))
	return [
		{"t": 6., "alone": true, "a": [w + v(4.4, 1.4, 6.4), w + v(0, 2.4, -4)], "b": [w + v(3.2, 1.6, 5.0), w + v(0, 2., -4)], "text": "The lift came up. It creaked all the way.\nNobody told it to be quiet.", "look": HALL, "song": "", "sound": "heavy", "do": func(f): f.put("daven", w.x - 2.6, w.z + 1.4, PI - .5, "w_stand", 1.); f.put("garrickm", w.x + 2.4, w.z + 1.8, PI + .5, "w_stand", 1.)},
		{"t": 5.8, "alone": true, "a": [w + v(2.4, 1.5, 4.6), w + v(0, 1.3, 0)], "b": [w + v(1.4, 1.5, 3.4), w + v(0, 1.4, 0)], "text": "Why is everybody WHISPERING?", "look": DAY, "sound": "gem", "by": "Briony Coll", "on": "r", "do": func(f): f.clear(); five.call(f, w.x, w.z, "w_stand"); f.tag.r = f.put("briony", w.x, w.z + .5, 0., "w_talk", .96)},
		{"t": 6.4, "alone": true, "a": [v(X + 2.4, 1.8, 41), v(X, 4., 36)], "b": [v(X + 3.6, 2., 43), v(X, 4.6, 36)], "text": "It took ten minutes to get the wool out of the bell.\nIt rang for two days.", "look": DAY, "song": "title", "sound": "bell", "do": func(f): f.clear(); f.put("k02", X - 1.6, 39.4, PI - .3, "w_stand"); f.put("k05", X + 1.4, 39.8, PI + .4, "w_stand"); f.put("f17", X - .3, 40.4, PI, "w_stand", .64)},
		{"t": 6.8, "alone": true, "a": [v(X + 3.4, 2.6, z - 6.4), v(X, .9, z + 2)], "b": [v(X + 2.2, 4., z - 8), v(X, .8, z + 2)], "text": "And then they saw me, and all of it stopped, at once.\nIt was the good sort of quiet. They bowed.", "look": DAY, "do": func(f): f.clear(); rows.call(f, .6); f.put("vela", X - .9, z - .4, 0., "w_bow", 1.); f.put("daven", X + .9, z - .4, 0., "w_bow", 1.); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm()); f.put("briony", X + 1.3, z + 2.6, -.6, "w_bow", .96)},
		{"t": 6.6, "alone": true, "a": [w_(3.2, 5.6, 1.9), w_(0, 0.2, 1.2)], "b": [w_(2.4, 4.4, 1.7), w_(0, 0.2, 1.2)], "text": "We put him with his boys. There are twenty-seven lines now.\nShe knocks on it, every morning. She rushes the middle.", "look": DUSK, "song": "badland", "by": "Old Garrick", "do": func(f): f.clear(); by_(f, "briony", -.4, 1.1, "w_mourn", .96); by_(f, "garrickm", 1.0, 1.9, "w_mourn")},
		{"t": 6., "alone": true, "a": [v(X - 100, 5.5, -200), v(X - 118, 9., -240)], "b": [v(X - 104, 4.5, -206), v(X - 118, 6., -240)], "text": "Only the water would not stay. It went down past the last level, and further.\nThere was a wind in the shaft. It smelled of salt.", "look": DUSK, "song": "", "sound": "splash", "do": func(f): f.clear()},
		{"t": 5.6, "alone": true, "a": [w + v(1.4, 1.5, 2.4), w + v(0, .5, -8)], "b": [w + v(.6, 1.2, .6), w + v(0, .3, -8)], "text": "", "title": ["Past the Last Level", "Somewhere below, a gull is shouting at a sandwich"], "look": PAST, "sound": "bell", "do": func(f): f.clear(); f.glow(w.x, w.z - 8., .6, "#4fd0e8", 4.0, 10.)}]
