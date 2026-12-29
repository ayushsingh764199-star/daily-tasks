class_name Hush
## The films of Frost Peaks: a village without a sound, the three who made something go quiet, the beast who thought that everybody was dead, and the loudest morning in the world.
const X := -12000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., 0., 0.]
const DUSK := [0., .15, .1, .45]
const NIGHT := [0., .3, .3, .8]
const CAVE := [0., .8, .4, .7]
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 6.0, "alone": true, "a": [v(X - 1.6, 1.5, 179), v(X, 1.3, 186)], "b": [v(X - 1.2, 1.6, 176), v(X, 1.3, 183)], "text": "The snow had no business in a swamp. I followed it backwards. It got colder, and quieter,\nuntil I could hear my own eyelashes.", "look": DUSK, "song": "forest", "sound": "whisper", "do": func(f): f.walkers([me()], X, 191, 182, true)},
		{"t": 6.2, "alone": true, "a": [v(X + 44, 27, 128), v(X, 5, 30)], "b": [v(X + 32, 21, 110), v(X, 4, 14)], "text": "Snowwatch. Smoke from every chimney, and a light in every window.\nAnd not one sound.", "look": DAY, "song": "frost", "do": func(f): f.clear()},
		{"t": 6.4, "alone": true, "a": [v(X + 2.8, 1.5, 49.6), v(X - .6, 1.4, 44)], "b": [v(X + 1.9, 1.6, 48.), v(X - .4, 1.4, 44)], "text": "A woman dropped a spoon. The whole street stopped. She picked it up,\nthe way you would pick up a baby. And they all breathed out.", "look": DAY, "do": func(f): f.put("w01", X - 1.7, 44., .3, "CrouchIdle"); f.put("w00", X - .2, 43.6, -.2, "w_stand"); f.put("w05", X + 1.0, 44., -.5, "w_stand"); f.put("w02", X - .9, 42.2, .1, "w_stand")},
		{"t": 6.4, "alone": true, "a": [v(X + 1.5, 1.6, -92), v(X - 6, 3., -104)], "b": [v(X + .8, 1.7, -94), v(X - 6, 3., -106)], "text": "And above them, on the ridge, something very big was walking round the village.\nRound, and round. It never came in.", "look": NIGHT, "song": "", "sound": "heavy", "do": func(f): f.clear(); f.tag.b = beast(f, X - 6.5, -107., 1.35, .1, 0., .1); f.glow(X - 3., -103., 3., "#a8d0ff", 2.4, 12.)},
		{"t": 4.2, "alone": true, "a": [v(X + 30, 24, 122), v(X, 5, 30)], "b": [v(X + 22, 19, 110), v(X, 5, 26)], "text": "", "look": DAY, "title": ["Frost Peaks", "Recommended level 52 and up"], "song": "frost"}]
static func middle(k: String) -> Array:
	var B := v(X, 0, 62)
	var A_ := v(X - 3, 0, -98)
	var D_ := v(X, 0, -262)
	match k:
		"torvald":
			return ["Sit down, sit down. He’ll be along in a minute.", "Who will be along, Torvald?", [
				{"t": 6.0, "alone": true, "a": [A_ + v(2.0, 1.5, 3.0), A_ + v(0, 1.3, 0)], "b": [A_ + v(1.4, 1.5, 2.2), A_ + v(0, 1.4, 0)], "text": "Twenty years of nights. You start talking to the lamp.\nAnd one night I only thought: I wonder if he would.", "look": NIGHT, "song": "frost", "by": "Torvald Grimm", "on": "h", "do": func(f): f.tag.h = f.put("torvald", A_.x, A_.z, .4, "w_stand", 1.06); f.glow(A_.x + .8, A_.z + .9, 1.5, "#ffc070", 2., 5.)},
				{"t": 6.4, "alone": true, "a": [A_ + v(3.6, 1.8, 5.2), A_ + v(-.6, 1.2, 0)], "b": [A_ + v(2.8, 1.7, 4.4), A_ + v(-.6, 1.2, 0)], "text": "He came up that hill like an avalanche. And he looked for the enemy, and there was only me.\nAnd he lay down on my feet. He was so warm.", "look": NIGHT, "by": "Torvald Grimm", "on": "h", "do": func(f): f.clear(); beast(f, A_.x - 1.8, A_.z - .8, .8, .7, 1., 0., 1.5); f.tag.h = f.put("torvald", A_.x + 1.2, A_.z + 1.2, -.9, "CrouchIdle", 1.06); f.glow(A_.x + .6, A_.z + 2.2, 1.6, "#ffc070", 2.4, 7.)},
				{"t": 6.4, "alone": true, "a": [A_ + v(1.3, 1.5, 1.8), A_ + v(0, 1.5, 0)], "b": [A_ + v(.9, 1.55, 1.3), A_ + v(0, 1.55, 0)], "text": "And then it was the mountain. And I blew, and I blew. I could taste the brass.\nHe’d have come, if he’d known. He only thought that it was me.", "look": NIGHT, "sound": "whisper", "by": "Torvald Grimm", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("torvald", A_.x, A_.z, .3, "w_mourn", 1.06); f.glow(A_.x + .7, A_.z + .8, 1.7, "#a8d0ff", 2., 4.)}]]
		"sunniva":
			return ["Quietly, please. We are in the middle of a lesson.", "There is nobody here, Sunniva.", [
				{"t": 6.0, "alone": true, "a": [B + v(2.6, 1.4, 4.4), B + v(-.3, 1.0, 0)], "b": [B + v(1.8, 1.4, 3.6), B + v(-.3, 1.0, 0)], "text": "They were so good. I never raised my voice. I only had to do this.\nAnd you could hear the chalk.", "look": DAY, "song": "frost", "by": "Sunniva Holt", "on": "h", "do": func(f): f.tag.h = f.put("sunniva", B.x + .9, B.z, -.9, "w_talk", 1.05); class_(f, B + v(-1.2, 0, 0), .9)},
				{"t": 6.2, "alone": true, "a": [A_ + v(-2.2, 1.5, 3.6), A_ + v(.3, 1.2, 0)], "b": [A_ + v(-1.6, 1.5, 2.8), A_ + v(.3, 1.3, 0)], "text": "There was fog. And I thought that I heard somebody. So I put up my finger.\nAnd they all stopped at once, like eleven little clocks.", "look": DUSK, "by": "Sunniva Holt", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("sunniva", A_.x + .4, A_.z, -.4, "w_stand", 1.05); class_(f, A_ + v(-.6, 0, -1.2), .2)},
				{"t": 6.4, "alone": true, "a": [A_ + v(1.3, 1.5, 1.8), A_ + v(0, 1.5, 0)], "b": [A_ + v(.8, 1.55, 1.2), A_ + v(0, 1.6, 0)], "text": "They were calling us. They were as near as that tree. ‘Nils! Tuva!’\nAnd Nils looked up at me, to see if he was allowed.", "look": DUSK, "sound": "whisper", "by": "Sunniva Holt", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("sunniva", A_.x, A_.z, .3, "w_mourn", 1.05); f.glow(A_.x + .8, A_.z + 1., 1.7, "#d8e8ff", 1.8, 4.)}]]
		"halvard":
			return ["Don’t stand there. The edge goes.", "Where is Leif, Halvard?", [
				{"t": 6.0, "alone": true, "a": [D_ + v(2.4, 1.6, 3.2), D_ + v(-.2, 1.4, 0)], "b": [D_ + v(1.7, 1.6, 2.5), D_ + v(-.2, 1.4, 0)], "text": "He was always singing. On the rope, in the tent, in the snow. He’d no idea that he did it.\nI used to say, ‘Leif, one of these days.’", "look": DAY, "song": "frost", "by": "Halvard Kold", "on": "h", "do": func(f): f.tag.h = f.put("halvard", D_.x + .4, D_.z, .3, "w_stand", 1.12); f.put("w04", D_.x - .9, D_.z - .2, .5, "w_talk", 1.)},
				{"t": 6.2, "alone": true, "a": [D_ + v(-1.8, 1.0, 2.6), D_ + v(.1, .9, 0)], "b": [D_ + v(-1.3, 1.1, 2.0), D_ + v(.1, .9, 0)], "text": "There was a breath, under us, in the dark. It was climbing. And Leif was shouting.\nI said, ‘Be quiet.’ I said it three times.", "look": NIGHT, "by": "Halvard Kold", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("halvard", D_.x, D_.z, -.3, "CrouchIdle", 1.12); f.glow(D_.x - .6, D_.z + .9, 1., "#ffb060", 2., 5.)},
				{"t": 6.2, "alone": true, "a": [D_ + v(1.3, 1.6, 1.8), D_ + v(0, 1.6, 0)], "b": [D_ + v(.9, 1.65, 1.3), D_ + v(0, 1.7, 0)], "text": "And then it was quiet. It was so quiet. And I pulled up the rope,\nand it weighed nothing at all.", "look": NIGHT, "sound": "whisper", "by": "Halvard Kold", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("halvard", D_.x, D_.z, .2, "w_mourn", 1.12); f.glow(D_.x + .8, D_.z + .8, 1.8, "#a8d0ff", 2., 4.)}]]
	return ["", "", []]
static func meet(k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var big: float = {"torvald": 1.06, "sunniva": 1.05, "halvard": 1.14}[k]
	var L: Array = Winter.STAGE[k]
	var w: Dictionary = Winter.WHO[k]
	var M := middle(k)
	var o := [{"t": 4.5, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.45 * big)], "text": M[0], "look": L, "song": "boss1", "sound": "whisper", "by": w.name, "on": "him"}]
	o.append_array(M[2])
	o.append({"t": 3.6, "empty": true, "a": [at.call(4.2, .75, 1.6), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.68), at.call(6.4, 0, 1.72)], "text": M[1], "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())})
	o.append({"t": 4.2, "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.5 * big)], "b": [at.call(1.75, .32, 1.52 * big), at.call(0, 0, 1.6 * big)], "text": "“" + Winter.LINES[k].in + "”", "title": [w.name, w.title], "look": L, "sound": "heavy", "by": w.name, "on": "him"})
	return o
## Abaddon for a film. sniff: head up (-1) or down (1). low: lying down. jaw: 0 shut, 1 wide open.
static func beast(f: Film, x: float, z: float, yaw := 0., sniff := 0., low := 0., jaw := 0., s := 1.88) -> Actor:
	var a: Actor = f.put("abaddon", x, z, yaw, "", s)
	var st := {"ph": 0., "g": 0.}
	for i in 12:
		Abaddon.stand_(a, st, 0., .1, sniff, low, 0., jaw, 0.)
	a.position.y += Game.H(x, z)
	return a
## Children in a row, holding hands.
static func class_(f: Film, c: Vector3, yaw := 0., n := 5, an := "w_stand"):
	for i in n:
		f.put(["f16", "f17", "f18"][i % 3], c.x + (i - (n - 1) / 2.) * .62, c.z - .35 * (i % 2), yaw + .1 * sin(i * 3.), an, [.62, .66, .60, .68, .64][i % 5])
## Abaddon: the walk to school, the three days, the tall man, the silence.
static func maw() -> Array:
	var c := v(X, 0, -300)
	var B := v(X, 0, 60)
	var G_ := v(X, 0, -196)
	return [
		{"t": 6.0, "alone": true, "a": [v(X + 1.8, 1.4, -264), v(X, 3, -292)], "b": [v(X + .9, 1.8, -270), v(X, 4, -316)], "text": "It was not dark in there. It was only blue. In the corner there were bells, and drums, and a sledge.\nHe had put them away, like toys.", "look": CAVE, "song": "", "sound": "whisper", "by": "Kael", "do": func(f): f.walkers([me()], X, -266, -278, true)},
		{"t": 6.4, "alone": true, "a": [B + v(4.6, 1.7, 7.0), B + v(-.4, 1.4, 0)], "b": [B + v(3.6, 1.7, 6.0), B + v(-.4, 1.4, 0)], "text": "He used to walk them to school. The little ones stood on his feet.\nThey couldn’t say his name. They only said ‘Abba’.", "look": DAY, "song": "frost", "by": "Kael", "do": func(f): f.clear(); beast(f, B.x - 1., B.z - 1., .5, .5, .3, 0., 1.7); class_(f, B + v(.9, 0, 1.8), -.4, 4)},
		{"t": 6.4, "alone": true, "a": [G_ + v(3.2, 1.1, 8.0), G_ + v(0, 2.4, 0)], "b": [G_ + v(2.4, 1.2, 6.8), G_ + v(0, 2.6, 0)], "text": "He held the pass for three days. When they took his eyes, he did not move.\nHe had already learned where it was.", "look": DUSK, "sound": "roar", "by": "Kael", "do": func(f): f.clear(); beast(f, G_.x, G_.z - 1.5, .1, -.5, 0., 1.); f.glow(G_.x + 2.5, G_.z + 3., 3., "#ffb080", 3., 10.)},
		{"t": 6.8, "alone": true, "a": [c + v(4.4, 1.5, 6.2), c + v(0, 1.6, 0)], "b": [c + v(3.4, 1.6, 5.2), c + v(0, 1.7, 0)], "text": "‘You hear that?’ said the tall man. ‘That is somebody coming for them.’\nIt was a little girl. She was bringing him a biscuit.", "look": CAVE, "song": "forest", "by": "Kael", "do": func(f): f.clear(); beast(f, c.x - 1.6, c.z - .6, .5, .6, 1., .1, 1.7); Reel.architect(f, c + v(1.5, 0, 1.0)); f.glow(c.x + .4, c.z + 3., 2., "#c8e0ff", 2.6, 8.)},
		{"t": 6.6, "alone": true, "a": [c + v(-3.6, 1.4, 6.4), c + v(0, 1.8, 0)], "b": [c + v(-2.6, 1.5, 5.2), c + v(0, 2.0, 0)], "text": "So he listened for the village. And the village was being quiet, first out of love, and then out of fear.\nHe heard nothing at all. And he thought: I was too late.", "look": CAVE, "sound": "bell", "by": "Kael", "do": func(f): f.clear(); beast(f, c.x, c.z - 1., -.3, -.6, .4, .1); f.glow(c.x - 1.5, c.z + 3., 3.4, "#a8d0ff", 2.4, 9.)},
		{"t": 5.6, "alone": true, "a": [c + v(.8, 1.3, 7.6), c + v(0, 2.4, -2)], "b": [c + v(.2, 1.6, 4.6), c + v(0, 2.9, -2)], "text": "(A distant breath. Then silence.)", "look": CAVE, "song": "", "sound": "roar", "do": func(f): f.clear(); f.tag.d = beast(f, c.x, c.z - 3., 0., .1, 0., 1.1); f.glow(c.x + 1.4, c.z + 1., 3.6, "#d8ecff", 3., 9.)}]
static func torvald() -> Array:
	var c := v(X - 12, 0, -118)
	return [
		{"t": 6.0, "alone": true, "a": [c + v(1.6, 1.2, 2.6), c + v(0, .8, 0)], "b": [c + v(1.0, 1.3, 1.8), c + v(0, .9, 0)], "text": "The horn was full of ice. I held it under my coat until it ran out.\nThen I blew it, once, very softly.", "look": NIGHT, "song": "forest", "do": func(f): f.put(me(), c.x, c.z, .4, "CrouchIdle", 1.075); f.glow(c.x + .7, c.z + .8, 1., "#ffd0a0", 1.8, 4.)},
		{"t": 6.0, "alone": true, "a": [v(X - 1, 1.4, -96), v(X - 7, 2.4, -107)], "b": [v(X - 1.8, 1.5, -97.5), v(X - 7, 2.2, -107)], "text": "High on the ridge something lifted its head. It did not come.\nBut it turned round three times, and lay down facing us.", "look": NIGHT, "sound": "heavy", "do": func(f): f.clear(); beast(f, X - 7.5, -108., .9, -.2, 1., 0.); f.glow(X - 4., -104., 3., "#a8d0ff", 2.6, 10.)}]
static func sunniva() -> Array:
	var c := v(X + 82, 0, -156)
	return [
		{"t": 6.4, "alone": true, "a": [c + v(1.6, 1.4, 2.4), c + v(0, 1.4, 0)], "b": [c + v(1.0, 1.5, 1.7), c + v(0, 1.5, 0)], "text": "If you find them. Would you tell them something from me?\nTell them that they were right to be good. And tell them that they can stop.", "look": DUSK, "song": "forest", "by": "Sunniva Holt", "on": "d", "do": func(f): f.tag.d = f.put("sunniva", c.x, c.z, .4, "w_stand", 1.05); f.ghost(f.tag.d)},
		{"t": 6.0, "alone": true, "a": [c + v(2.2, 1.5, 3.4), c + v(0, 1.3, 0)], "b": [c + v(1.6, 1.5, 2.6), c + v(0, 1.3, 0)], "text": "So I said it to the fog. ‘You can shout now.’\nAnd a long way off, and very small, somebody shouted.", "look": DUSK, "sound": "gem", "do": func(f): f.clear(); f.put(me(), c.x, c.z, .4, "h_stand", 1.075, arm())}]
static func pass_() -> Array:
	var c := v(X, 0, -253)
	return [
		{"t": 6.0, "alone": true, "a": [c + v(1.8, 1.1, 3.4), c + v(0, .9, 0)], "b": [c + v(1.2, 1.2, 2.6), c + v(0, .9, 0)], "text": "I came out of the Silent Pass on my hands and knees. I had been holding my breath for so long\nthat I had forgotten which way it goes.", "look": NIGHT, "song": "forest", "do": func(f): f.put(me(), c.x, c.z, .3, "CrouchIdle", 1.075, arm()); f.glow(c.x + 1., c.z + 1., 1.4, "#a8d0ff", 2.2, 6.)},
		{"t": 6.0, "alone": true, "a": [v(X + 2.4, 1.6, -253), v(X, 1.6, -260)], "b": [v(X + 1.6, 1.6, -255), v(X, 1.6, -261)], "text": "There was a man in front of the Maw, with a piece of rope in his hand.\nHe was leaning over the edge. He was waiting for an answer.", "look": NIGHT, "do": func(f): f.clear(); f.put("halvard", X, -261., 2.6, "w_mourn", 1.18); f.glow(X + 1.4, -259., 2., "#a8d0ff", 2.6, 7.)}]
static func halvard() -> Array:
	var c := v(X, 0, -262)
	return [
		{"t": 6.4, "alone": true, "a": [c + v(1.8, 1.5, 2.8), c + v(0, 1.5, 0)], "b": [c + v(1.2, 1.6, 2.), c + v(0, 1.6, 0)], "text": "There’s a ledge. He says there’s a ledge, and a lamp. He’s been lighting it every night.\n…He says, what took me so long?", "look": NIGHT, "song": "forest", "by": "Halvard Kold", "on": "d", "do": func(f): f.tag.d = f.put("halvard", c.x, c.z, .4, "w_stand", 1.12); f.ghost(f.tag.d)},
		{"t": 5.8, "alone": true, "a": [v(X + 1.4, 1.5, -262), v(X, 5, -282)], "b": [v(X + .6, 1.6, -265), v(X, 5, -296)], "text": "I tied a knot in the rope, and I left it where they would find it.\nAnd behind me the mountain breathed in.", "look": CAVE, "sound": "whisper", "do": func(f): f.clear(); f.walkers([me()], X, -266, -274, true)}]
const ROW := ["w00", "w01", "w02", "w03", "w04", "w05", "w06", "w07", "f16", "f17", "bjorne", "inga"]
## The end of the realm: what he was waiting to hear, the bell, the children, the village, and a door.
static func loud() -> Array:
	var z := 52.
	var c := v(X, 0, -300)
	var W := [0., .02, .02, .1]
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 2.3, bow)
	return [
		{"t": 7.0, "alone": true, "a": [c + v(4.2, 1.5, 5.4), c + v(.4, 1.4, 0)], "b": [c + v(3.2, 1.5, 4.4), c + v(.5, 1.4, 0)], "text": "Celestia put her hand on the bandage. She did not use any magic. She only told him\nwhat he had been waiting to hear. ‘They’re all right. You did it.’", "look": CAVE, "song": "title", "by": "Kael", "do": func(f): beast(f, c.x - 1.4, c.z - 1.4, .7, .7, 1., .1, 1.7); f.put("celestia", c.x + 1.7, c.z + 1., -2.2, "w_talk", 1.); f.glow(c.x + 1.2, c.z + 2.6, 2., "#fff0c8", 3., 9.)},
		{"t": 6.2, "alone": true, "a": [c + v(3.0, 2.0, 4.8), c + v(0, 2.0, 0)], "b": [c + v(2.2, 2.0, 4.0), c + v(0, 2.1, 0)], "text": "And I put the little silver tear back into his bell. He shook his head.\nDing. He looked so surprised.", "look": CAVE, "sound": "bell", "by": "Kael", "do": func(f): f.clear(); beast(f, c.x - .6, c.z - 1.2, .5, -.2, .1, .5); f.put(me(), c.x + 2.0, c.z + .8, -2.2, "h_stand", 1.075); f.glow(c.x + 1., c.z + 3., 2.6, "#fff0c8", 3., 9.)},
		{"t": 6.8, "alone": true, "a": [c + v(2.6, 1.3, 6.4), c + v(0, .9, 0)], "b": [c + v(1.8, 1.2, 5.0), c + v(0, .9, 0)], "text": "Out of the ice came eleven children, holding hands, with their lips pressed shut.\nAnd the smallest one looked at him, and took a very deep breath: ‘ABBA!’", "look": CAVE, "sound": "gem", "by": "Kael", "do": func(f): f.clear(); class_(f, c + v(0, 0, .6), .1, 7); class_(f, c + v(.3, 0, -.9), 0., 4); f.glow(c.x, c.z + 2.6, 1.8, "#c8f0ff", 3.4, 9.)},
		{"t": 6.8, "alone": true, "a": [v(X + 4.2, 3.0, z - 8.5), v(X, 1.2, z + 2)], "b": [v(X + 3., 4., z - 9.5), v(X, 1.2, z + 2)], "text": "In Snowwatch they all bowed to him, right down to the snow. And he did not see it.\nSo they had to tell him. Out loud. All of them.", "look": W, "song": "title", "by": "Kael", "do": func(f): f.clear(); rows.call(f, .5); beast(f, X, z + 4., PI, .4, .3, .2, 1.8); f.put("f16", X + 1.3, z + 1.7, -.3, "w_stand", .62)},
		{"t": 6.4, "alone": true, "a": [v(X + 1.9, 1.5, z + 1.6), v(X - .2, 1.4, z - .6)], "b": [v(X + 1.4, 1.5, z + 1.1), v(X - .2, 1.45, z - .6)], "text": "Thank you. There. We should have said it nine years ago.\nYou great, stupid, lovely thing. THANK YOU!", "look": W, "by": "Eirik", "on": "b", "do": func(f): f.clear(); f.tag.b = f.put("eirik", X - .2, z - .6, .6, "w_talk", 1.); f.put("w07", X - 1.3, z - 1., .5, "w_stand", 1.); f.put("w02", X + .8, z - 1.4, .2, "w_stand", 1.)},
		{"t": 6.6, "alone": true, "a": [v(X - 2.0, 1.5, 162), v(X + .2, 1.4, 158)], "b": [v(X - 1.4, 1.5, 161), v(X + .2, 1.5, 158)], "text": "There was one of these at home. There’s one at every door between the worlds, to keep it.\nKael… somebody has been going from door to door.", "look": DUSK, "song": "forest", "by": "Lyra", "on": "l", "do": func(f): f.clear(); f.tag.l = f.put("lyra", X + .6, 158., -1.0, "h_stand", 1.); f.put(me(), X - .8, 158.4, 1.2, "h_stand", 1.075, arm())},
		{"t": 6.8, "alone": true, "a": [v(X + 2.4, 1.6, 180), v(X, 1.6, 189)], "b": [v(X + 1.7, 1.6, 181), v(X, 1.6, 189)], "text": "The seventh stone showed me the last village on the map. It is called Lastlight.\nAnd past it, in the dust, there was a door. It was open.", "look": NIGHT, "sound": "door", "do": func(f): f.clear(); door_(f, v(X, 0, 189.)); f.put(me(), X + .5, 184.6, 0., "h_stand", 1.075, arm())},
		{"t": 6.8, "alone": true, "a": [v(X + .5, 1.6, 184.8), v(X, 1.4, 190)], "b": [v(X + .2, 1.55, 186.), v(X, 1.4, 190)], "text": "And on the other side of it I could see my own kitchen, and somebody laying the table.\nShe looked up. ‘There you are,’ she said. ‘You’re late. Come in.’", "look": NIGHT, "song": "", "sound": "whisper", "do": func(f): f.clear(); door_(f, v(X, 0, 189.)); f.put("w03", X - .1, 190.4, PI, "w_talk", .96)},
		{"t": 5.0, "alone": true, "a": [v(X + .2, 1.55, 186.), v(X, 1.4, 190)], "b": [v(X + .1, 1.5, 187.2), v(X, 1.4, 190)], "text": "", "look": [0., .9, .9, 1.], "title": ["The False Exit", "Chapter 8 comes in a later update"], "sound": "heavy"}]
## A door that stands by itself, with a warm room behind it.
static func door_(f: Film, c: Vector3):
	var n := Node3D.new()
	var wood: Material = load("res://mat/timber.tres")
	for q in [[-1.0, 1.35, .24, 2.9], [1.0, 1.35, .24, 2.9], [0., 2.9, 2.5, .26]]:
		var b := BoxMesh.new()
		b.size = Vector3(q[2], q[3], .34)
		n.add_child(Game.I.shape(b, wood, Vector3(q[0], q[1], 0)))
	for q in [[0., 1.4, 2.6, 2.4, 2.9, .06, "#7a5030"], [-1.1, 1.4, 1.3, .06, 2.9, 2.6, "#6a4426"], [1.1, 1.4, 1.3, .06, 2.9, 2.6, "#6a4426"], [0., 2.85, 1.3, 2.4, .06, 2.6, "#4a3020"], [0., .03, 1.3, 2.3, .08, 2.6, "#4a3020"], [.55, .80, 1.9, .9, .06, .8, "#e8dcc8"], [.55, .4, 1.9, .10, .8, .10, "#3a2616"]]:
		var b := BoxMesh.new()
		b.size = Vector3(q[3], q[4], q[5])
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(q[6])
		n.add_child(Game.I.shape(b, m, Vector3(q[0], q[1], q[2])))
	n.position = Vector3(c.x, Game.H(c.x, c.z), c.z)
	Game.I.add_child(n)
	f.cast.append(n)
	f.glow(c.x, c.z + 1.2, 2.2, "#ffc070", 5., 7.)
	f.glow(c.x, c.z - .8, 1.4, "#ffb060", 2.4, 5.)
