class_name Loom
## The films of the Crystal Underworld: the knocking door, the three villains' own stories, nine people on one rope, and the evening of the lanterns.
const X := -6000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., .1, 0.]
const DIM := [0., .3, .15, .25]
const DARK := [0., .8, .7, .7]
const ROPE := ["u01", "u04", "u05", "u00", "u02", "u03", "u06", "f07"] # the eight who held on to her
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 5.2, "alone": true, "a": [p + v(3.6, 1.2, -7), p + v(0, 1.6, 4)], "b": [p + v(2.4, 1.7, -9), p + v(0, 1.8, 0)], "text": "There was a door at the bottom of the mine.\nIt said ‘PLEASE KNOCK’. So I knocked.", "look": DARK, "song": "forest", "sound": "slam", "do": func(f): f.walkers([me()], X, 178, 168, true)},
		{"t": 6.2, "alone": true, "a": [v(X + 16, 15, 92), v(X, 9, 30)], "b": [v(X + 11, 13, 78), v(X, 6, 10)], "text": "On the other side there was no sky.\nSomebody had decided to be cheerful about it.", "look": DAY, "song": "under", "do": func(f): f.clear()},
		{"t": 5.8, "alone": true, "a": [v(X + 3.0, 1.5, 50), v(X - 1.2, 1.3, 44)], "b": [v(X + 1.8, 1.6, 48), v(X - 1.0, 1.4, 44)], "text": "Everybody had a thread round one wrist.\nEverybody looked up before they said hello.", "look": DAY, "do": func(f): f.put("u00", X - 1.5, 44., PI / 2, "w_talk"); f.put("u05", X - .4, 44., -PI / 2, "w_stand")},
		{"t": 6., "alone": true, "a": [v(X + 7, 2.2, -240), v(X, 6, -262)], "b": [v(X + 3, 2.4, -246), v(X, 8, -270)], "text": "And behind the last lamp, somebody was calling my name.\nIt was a good voice. It was a voice that I missed.", "look": DARK, "song": "", "sound": "whisper"},
		{"t": 4.2, "a": [v(X + 24, 20, 104), v(X, 5, 30)], "b": [v(X + 17, 16, 94), v(X, 5, 26)], "text": "", "title": ["Crystal Underworld", "Recommended level 32 and up"], "look": DAY, "song": "under", "do": func(f): f.clear()}]
## Nine people on one rope, going north.
static func rope(f: Film, z: float, motion := "LightWalking", lamp := true):
	f.tag.n = f.put("nell", X, z, PI, motion, 1.02)
	for j in 8:
		var a: Actor = f.put(ROPE[j], X + (.35 if j % 2 else -.35), z + 1.5 + j * 1.25, PI, motion, 1. if j != 1 else .96)
		if motion == "LightWalking":
			f.movers.append([a, a.position.z - 7., 1.0])
	if motion == "LightWalking":
		f.movers.append([f.tag.n, z - 7., 1.0])
	if lamp:
		f.glow(X + .6, z + 1.5, 1.7, "#ffd090", 2.4, 8.)
static func middle(k: String) -> Array:
	var T_ := v(X, 0, -150)
	var B := v(X, 0, 40)
	var g := v(X, 0, -243)
	match k:
		"quill":
			return ["Two hundred steps, and then left. Two hundred steps, and then left.", "Left is a wall.", [
				{"t": 5.8, "alone": true, "a": [B + v(2.4, 1.4, 3.4), B + v(0, 1.2, 0)], "b": [B + v(1.7, 1.5, 2.5), B + v(0, 1.3, 0)], "text": "I walked every tunnel before I drew it. Every one!\nThat was the whole point of me.", "look": DAY, "song": "under", "by": "Bastian Quill", "on": "h", "do": func(f): f.tag.h = f.put("quill", X, B.z, .3, "w_draw", 1.05)},
				{"t": 6., "alone": true, "a": [B + v(-1.6, 1.5, 2.0), B + v(.1, 1.3, 0)], "b": [B + v(-1.1, 1.5, 1.5), B + v(.1, 1.35, 0)], "text": "It was late. It was a long way down.\nIt looked as though it ought to go through. So I drew it going through.", "look": DIM, "by": "Bastian Quill", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("quill", X, B.z, -.2, "w_draw", 1.05); f.glow(X - .6, B.z + .8, 1.5, "#ffc070", 1.8, 4.)},
				{"t": 6., "alone": true, "a": [T_ + v(2.6, 1.3, 3.8), T_ + v(0, 1.2, 0)], "b": [T_ + v(1.7, 1.4, 2.6), T_ + v(0, 1.3, 0)], "text": "She thanked me for it. She said, ‘That’ll save us an hour, Bastian.’\nShe folded it up so carefully.", "look": DARK, "by": "Bastian Quill", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("quill", X + .7, T_.z, -1.4, "w_mourn", 1.05); f.put("nell", X - .7, T_.z, 1.4, "w_talk", 1.02); f.glow(X, T_.z + 1.2, 1.7, "#ffd090", 2., 5.)}]]
		"radek":
			return ["Put that out! …No. No, leave it on. I didn’t mean it. Leave it on.", "There were nine people behind you, Radek.", [
				{"t": 5.8, "alone": true, "a": [T_ + v(2.8, 1.5, 4.4), T_ + v(0, 1.2, 0)], "b": [T_ + v(1.9, 1.5, 3.2), T_ + v(0, 1.2, 0)], "text": "One lantern left. Ten of us.\n‘I’m the fastest,’ I said. ‘I’ll be back in a day.’", "look": DARK, "song": "forest", "by": "Radek Thorne", "on": "h", "do": func(f): f.tag.h = f.put("radek", X, T_.z, .1, "w_stand", 1.14); f.put("u04", X - 1.7, T_.z - .6, 1., "CrouchIdle"); f.put("u05", X + 1.6, T_.z - .9, -1., "CrouchIdle"); f.glow(X, T_.z + .8, 1.5, "#ffc870", 2.6, 6.)},
				{"t": 6.2, "alone": true, "a": [v(X + 2.2, 1.2, 164), v(X, 1.0, 168)], "b": [v(X + 1.5, 1.2, 165.4), v(X, 1.1, 168)], "text": "And I was. I got out. I sat down in the daylight.\nAnd I told my legs to get up. I told them, and I told them.", "look": DAY, "by": "Radek Thorne", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("radek", X, 168, -.4, "CrouchIdle", 1.14); f.glow(X + 2., 170., 4., "#fff0d0", 5., 14.)},
				{"t": 6., "alone": true, "a": [T_ + v(-1.6, .7, 2.2), T_ + v(0, .8, 0)], "b": [T_ + v(-1.1, .8, 1.6), T_ + v(0, .9, 0)], "text": "They asked me, ‘Is there anybody left?’\nIt’s such a short word. ‘No.’ It was out before I’d looked at it.", "look": DARK, "by": "Radek Thorne", "on": "h", "sound": "whisper", "do": func(f): f.clear(); f.tag.h = f.put("radek", X, T_.z, -.4, "CrouchIdle", 1.14); f.glow(X - .4, T_.z + .7, .9, "#ffc870", 1.4, 3.4)}]]
		"isolde":
			return ["In, and round, and through. In, and round, and through.", "Isolde. Put the spindle down.", [
				{"t": 5.8, "alone": true, "a": [B + v(-2.4, 1.4, 3.4), B + v(0, 1.2, 0)], "b": [B + v(-1.7, 1.45, 2.4), B + v(0, 1.3, 0)], "text": "It was a hard winter. Three strands is the rule.\nThe third one’s only for luck. That’s what I told myself.", "look": DIM, "song": "under", "by": "Isolde Marl", "on": "h", "do": func(f): f.tag.h = f.put("isolde", X, B.z, -.2, "w_draw", 1.); f.glow(X + .8, B.z + 1., 1.4, "#ffc070", 1.8, 4.)},
				{"t": 6.2, "alone": true, "a": [v(X + 3.6, 2.0, -222), v(X, 1.2, -206)], "b": [v(X + 2.6, 1.8, -222), v(X, 1.2, -208)], "text": "Nine people. I waved them off.\nShe patted the rope, and she said, ‘Isolde’s best!’", "look": DARK, "by": "Isolde Marl", "do": func(f): f.clear(); rope(f, -211)},
				{"t": 6.2, "alone": true, "a": [g + v(1.8, 1.1, 2.6), g + v(0, 1.1, 0)], "b": [g + v(1.2, 1.2, 1.9), g + v(0, 1.2, 0)], "text": "I felt it go. I was at home, I was peeling an apple.\nI felt it go in my own two hands. Snap. I’ve been mending it ever since.", "look": DARK, "by": "Isolde Marl", "on": "h", "sound": "whisper", "do": func(f): f.clear(); f.tag.h = f.put("isolde", X, g.z, .3, "w_mourn", 1.); f.glow(X + 1., g.z + 1., 1.5, "#c0a0ff", 2., 5.)}]]
	return ["", "", []]
static func meet(k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var big: float = {"quill": 1.08, "radek": 1.18, "isolde": 1.06}[k]
	var L: Array = Deep.STAGE[k]
	var w: Dictionary = Deep.WHO[k]
	var M := middle(k)
	var o := [{"t": 4.5, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.45 * big)], "text": M[0], "look": L, "song": "boss1", "sound": "whisper", "by": w.name, "on": "him"}]
	o.append_array(M[2])
	o.append({"t": 3.6, "empty": true, "a": [at.call(4.2, .75, 1.6), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.68), at.call(6.4, 0, 1.72)], "text": M[1], "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())})
	o.append({"t": 4.2, "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.5 * big)], "b": [at.call(1.75, .32, 1.52 * big), at.call(0, 0, 1.6 * big)], "text": "“" + Deep.LINES[k].in + "”", "title": [w.name, w.title], "look": L, "sound": "heavy", "by": w.name, "on": "him"})
	return o
## Nyx for a film: she hangs from the roof, or stands on the floor.
static func hang(f: Film, x: float, z: float, y: float, yaw := 0., roof := 13.) -> Actor:
	var a: Actor = f.put("nyx", x, z, yaw, "", 1.28)
	a.position.y = Game.H(x, z) + y
	for i in 3:
		Spider.climb(a, a.get_meta("st") if a.has_meta("st") else {}, 1., 1. if y > .5 else 0., Game.H(x, z) + roof, Game.H)
	a.sk.set_bone_pose_rotation(a.bones.neck, Quaternion.from_euler(Vector3(.25, 0, 0)))
	a.sk.set_bone_pose_rotation(a.bones.head, Quaternion.from_euler(Vector3(.25, .1, .42)))
	return a
## Nyssa Vail: the rope, the knocking, the dark, the tall man, the eight hands.
static func guide() -> Array:
	var c := v(X, 0, -300)
	return [
		{"t": 5.8, "alone": true, "a": [v(X + 1.7, 1.3, -262), v(X, 1.8, -272)], "b": [v(X + 1.0, 1.8, -266), v(X, 5., -290)], "text": "I looked up before I stepped through the arch.\nThere was only a ceiling.", "look": DARK, "song": "", "sound": "whisper", "by": "Kael", "do": func(f): f.walkers([me()], X, -262, -276, true)},
		{"t": 6.2, "alone": true, "a": [v(X - 3.6, 1.8, -222), v(X, 1.2, -206)], "b": [v(X - 2.4, 1.7, -222), v(X, 1.2, -208)], "text": "She was called Nyssa Vail. She heard forty-one people knocking,\nand she put eight more on a rope, and went to get them.", "look": DIM, "song": "under", "by": "Kael", "do": func(f): f.clear(); rope(f, -211)},
		{"t": 6.2, "alone": true, "a": [c + v(2.4, 1.0, 3.4), c + v(0, .9, 0)], "b": [c + v(1.6, 1.1, 2.4), c + v(0, 1.0, 0)], "text": "The map was wrong. The light went out. The rope was thin.\nShe held on to the broken end, and she told them that she had them.", "look": [0., .9, .85, 1.], "by": "Kael", "do": func(f): f.clear(); f.put("nell", c.x, c.z, .3, "CrouchIdle", 1.02); f.glow(c.x + .7, c.z + 1., .8, "#ffc870", .9, 3.)},
		{"t": 6.6, "alone": true, "a": [c + v(-2.4, 1.2, 4.2), c + v(.4, 1.6, 0)], "b": [c + v(-1.7, 1.4, 3.2), c + v(.4, 1.8, 0)], "text": "A tall man came, with a light that didn’t flicker. ‘They are still on the other end,’ he said.\n‘You only need more hands.’", "look": [0., .9, .8, 1.], "song": "forest", "by": "The Architect", "do": func(f): f.clear(); f.put("nell", c.x - .5, c.z + 1.6, 1.2, "CrouchIdle", 1.02); Reel.architect(f, c + v(1.0, 0, 1.6)); f.glow(c.x + .4, c.z + 2.8, 1.6, "#d0c0ff", 2., 5.)},
		{"t": 5.6, "alone": true, "a": [c + v(1.0, 1.4, 9.8), c + v(0, 1.6, 12)], "b": [c + v(.62, 1.6, 10.7), c + v(0, 1.74, 12)], "text": "Nyssa Vail! We got them out!\nAll three! On your knots!", "look": DARK, "song": "boss1", "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), c.x, c.z + 12, PI, "h_stand", 1.075, arm())},
		{"t": 6., "alone": true, "a": [c + v(.3, 1.5, 9.4), c + v(0, 5.5, -4)], "b": [c + v(0, 1.7, 7.6), c + v(0, 6.6, -4)], "text": "That is a kind voice. I know that voice.\nHold still. Hold still, and I will come down and find you.", "look": DARK, "by": "Nyx", "sound": "whisper", "do": func(f): f.clear(); hang(f, c.x, c.z - 4., 5.2); f.glow(c.x + 1.6, c.z - 1.2, 5.4, "#c8b0ff", 3.4, 8.)}]
static func quill() -> Array:
	var c := v(X + 2, 0, -104)
	return [
		{"t": 5.8, "alone": true, "a": [c + v(1.6, 1.0, 2.6), c + v(0, .5, 0)], "b": [c + v(1.0, 1.2, 1.8), c + v(0, .6, 0)], "text": "I unrolled the map. It was the same tunnel, four thousand times.\nIn the last one he had drawn a very small door.", "look": DIM, "song": "forest", "do": func(f): f.tag.k = f.put(me(), c.x + .3, c.z, -.6, "CrouchIdle", 1.075)},
		{"t": 5.8, "alone": true, "a": [c + v(1.3, 1.3, 1.9), c + v(.3, 1.2, 0)], "b": [c + v(1.0, 1.3, 1.5), c + v(.3, 1.2, 0)], "text": "In the corner, somebody else had written, very neatly:\n‘An excellent line. May I borrow it? — The Architect.’", "look": DIM, "by": "Bastian Quill", "sound": "whisper"}]
static func web() -> Array:
	return [
		{"t": 5.8, "alone": true, "a": [v(X + 8, 1.6, -204), v(X, 7, -222)], "b": [v(X + 6, 1.8, -206), v(X, 9, -224)], "text": "The threads went slack, all of them, all at once.\nHigh up in the dark, somebody stopped humming.", "look": DARK, "song": "forest", "sound": "whisper"},
		{"t": 5.8, "alone": true, "a": [v(X + 2.2, 1.5, -288), v(X, 5.2, -300)], "b": [v(X + 1.4, 1.6, -290), v(X, 6.0, -300)], "text": "A hand came down out of the roof of the vault. It was a kind hand.\nIt felt along the floor, the way you feel for a light in the night.", "look": DARK, "do": func(f): hang(f, X, -302., 5.6); f.glow(X + 2., -298., 5., "#c8b0ff", 3.4, 9.)}]
static func isolde() -> Array:
	var c := v(X, 0, -243)
	return [
		{"t": 6., "alone": true, "a": [c + v(1.8, 1.2, 2.8), c + v(0, 1.2, 0)], "b": [c + v(1.2, 1.4, 2.), c + v(0, 1.4, 0)], "text": "I made a good one. In the end. It’s in there, holding.\nGo and tell them that it’s a good one.", "look": DARK, "song": "forest", "by": "Isolde Marl", "on": "d", "do": func(f): f.tag.d = f.put("isolde", X, c.z, .4, "w_stand", 1.); f.ghost(f.tag.d)},
		{"t": 6., "alone": true, "a": [v(X + 1.2, 1.4, -250), v(X, 2.6, -266)], "b": [v(X + .4, 1.5, -254), v(X, 5.8, -276)], "text": "The threads over the arch began to move, one after another,\nas if somebody was counting along them with a finger.", "look": DARK, "sound": "whisper"}]
const ROW := ["u00", "u01", "u02", "u03", "u04", "u05", "u06", "u07", "f16", "f17", "nell", "irik"]
## The end of the realm: the hands, the bow, the lanterns, and what Azrael sees in the crystal.
static func under() -> Array:
	var z := 52.
	var W := [0., .1, .15, .2]
	var c := v(X, 0, -300)
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 1.8, bow)
	return [
		{"t": 6.2, "alone": true, "a": [c + v(2.0, 1.1, 2.8), c + v(0, .5, 0)], "b": [c + v(1.4, 1.2, 2.1), c + v(0, .6, 0)], "text": "Orin opened her hands. One finger at a time.\nHe said each name, and Nell answered for it.", "look": DIM, "song": "under", "do": func(f): f.put("orin", c.x + .6, c.z, -1.2, "CrouchIdle"); f.put("nell", c.x - .9, c.z + .2, 1.2, "w_mourn"); f.glow(c.x, c.z + .8, .9, "#ffd090", 2., 5.)},
		{"t": 6., "alone": true, "a": [v(X - .95, 1.5, z + 2.2), v(X, 1.45, z - .4)], "b": [v(X - .7, 1.5, z + 1.6), v(X, 1.5, z - .4)], "text": "Eight went in with her. And eight came home on her rope.\nSo you can write it on the sign. ‘Never lost one.’", "look": W, "by": "Nell", "on": "b", "do": func(f): f.clear(); rows.call(f); f.tag.b = f.put("nell", X, z - .4, .1, "w_stand", 1.02)},
		{"t": 6.6, "alone": true, "a": [v(X + 3.2, 2.6, z - 6.4), v(X, .9, z + 2)], "b": [v(X + 2., 4., z - 8), v(X, .8, z + 2)], "text": "In Prismhold you look up before you bow.\nThey didn’t look up. They only bowed.", "look": W, "song": "title", "do": func(f): f.clear(); rows.call(f, .6); f.tag.b = f.put("orin", X, z - .4, 0., "w_bow", 1.); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm())},
		{"t": 6., "alone": true, "a": [v(X - 88, 2.6, -198), v(X - 92, 1.6, -210)], "b": [v(X - 89, 2.4, -200), v(X - 92, 1.6, -210)], "text": "There are ninety yards of rock between Prismhold and Emberforge.\nThat night there was a lantern on both sides of it.", "look": DARK, "sound": "slam", "do": func(f): f.clear(); f.glow(X - 92, -207, 2., "#ffd090", 3.4, 9.)},
		{"t": 6.4, "alone": true, "a": [v(X + 2.0, 1.5, 38.8), v(X, 1.6, 36)], "b": [v(X + 1.4, 1.5, 39.6), v(X, 1.9, 36)], "text": "This crystal has kept every word that anybody ever said beside it.\nI asked it for the oldest one. It is not a voice. It is a hand, writing.", "look": DARK, "song": "forest", "by": "Azrael", "on": "z", "do": func(f): f.clear(); f.tag.z = f.put("azrael", X + .5, 39.4, PI, "h_stand", 1.04); f.put(me(), X - 1.1, 39.8, PI * .9, "h_stand", 1.075, arm()); f.glow(X, 38., 2.4, "#8ac4ff", 3., 7.)},
		{"t": 6.4, "alone": true, "a": [v(X + 1.5, 1.55, 41.2), v(X + .2, 1.62, 39.4)], "b": [v(X + 1.1, 1.6, 40.8), v(X + .2, 1.66, 39.4)], "text": "‘Let there be a cave. Let there be somebody lost in it.’\nKael, this isn’t a memory of the world. It is the draft of it.", "look": DARK, "by": "Azrael", "on": "z", "sound": "bell", "do": func(f): f.clear(); f.tag.z = f.put("azrael", X + .5, 39.4, .5, "h_stand", 1.04); f.put(me(), X - 1.1, 39.8, .4, "h_stand", 1.075, arm()); f.glow(X, 38., 2.4, "#8ac4ff", 3., 7.)},
		{"t": 6., "alone": true, "a": [v(X + 1.4, 1.2, 165), v(X, 1., 172)], "b": [v(X + .8, 1.4, 166.6), v(X, 1.1, 173)], "text": "By the door there was a pile of sand that hadn’t been there before.\nThere was a crown in it. The place for the name had been scratched out.", "look": DARK, "song": "boss1", "sound": "whisper", "do": func(f): f.clear(); f.glow(X, 171.6, .5, "#ffd070", 2.6, 5.)},
		{"t": 5., "alone": true, "a": [v(X + .8, 1.4, 166.6), v(X, .6, 172)], "b": [v(X + .5, 1.0, 168.4), v(X, .4, 172)], "text": "", "title": ["A Crown Without a Name", "Chapter 5 comes in a later update"], "look": [0., .9, .9, 1.], "sound": "bell"}]
