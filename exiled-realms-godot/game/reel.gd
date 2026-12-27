class_name Reel
## The films of Cherry Blossom Valley: crossing the pass, the three villains' own stories, Vespera's doorway, and the evening everybody bows.
const X := -2000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return "kael%d" % clampi(int(Game.S.armour), 0, 2)
static func arm() -> String: return "" if Game.S.weapon == -2 else "stick" if Game.S.weapon == -1 else "w%d" % int(Game.S.weapon)
const DAY := [0., 0., 0., 0.]
const DUSK := [0., .25, .1, .45]
const NIGHT := [0., .55, .15, .9]
## Over the pass, with Bramble.
static func arrive() -> Array:
	var p := v(X, 0, 172)
	var m := v(X, 0, 60)
	return [
		{"t": 5., "alone": true, "a": [p + v(3.6, 1.2, -7), p + v(0, 1.6, 4)], "b": [p + v(2.4, 1.7, -9), p + v(0, 1.8, 0)], "text": "Bramble knew the road.\nNobody had shown it to him.", "look": DAY, "song": "meadow", "do": func(f): f.walkers([me()], X, 178, 168, true)},
		{"t": 6., "alone": true, "a": [v(X + 14, 11, 128), v(X, 4, 60)], "b": [v(X + 6, 7, 112), v(X, 3, 50)], "text": "On the other side of the mountains it was spring.\nIt looked as if it had been spring for a very long time.", "look": DAY, "do": func(f): f.clear()},
		{"t": 5., "alone": true, "a": [m + v(2.6, 1.6, -4), m + v(-.6, 1.2, -12)], "b": [m + v(1.6, 1.7, -6), m + v(-.4, 1.2, -14)], "text": "They were setting out chairs for a wedding.\nEight of them.", "look": DAY, "do": func(f): f.clear(); f.put("v01", X - 1.4, 47, .4, "w_fold"); f.put("v05", X + 1.3, 46, -.8, "w_talk"); f.put("v03", X + .2, 45, .1, "w_sweep"); chairs(f, X, 43.6)},
		{"t": 4., "a": [v(X + 20, 16, 100), v(X, 3, 30)], "b": [v(X + 14, 12, 92), v(X, 3, 26)], "text": "", "title": ["Cherry Blossom Valley", "Recommended level 16 and up"], "look": DAY, "do": func(f): f.clear()}]
static func chairs(f: Film, x: float, z: float, n := 8):
	for i in n:
		var g := Node3D.new()
		var w: Material = load("res://mat/dwall.tres")
		g.add_child(Game.I.shape(Quests.bx(.42, .05, .42), w, Vector3(0, .45, 0)))
		g.add_child(Game.I.shape(Quests.bx(.42, .55, .05), w, Vector3(0, .75, -.19)))
		for q in [[-.17, -.17], [.17, -.17], [-.17, .17], [.17, .17]]:
			g.add_child(Game.I.shape(Quests.bx(.05, .45, .05), w, Vector3(q[0], .22, q[1])))
		var px := x + (i - (n - 1) / 2.) * .72
		g.position = Vector3(px, Game.H(px, z), z)
		Game.I.add_child(g)
		f.cast.append(g)
## Each villain's own story. first, kael and last are the pictures at the place of the fight.
static func middle(k: String) -> Array:
	var c := v(X, 0, -300)
	var B := v(X, 0, 44)
	match k:
		"tobin":
			return ["Are you a friend of the bride, or of the groom?", "Neither. The wedding was a long time ago.", [
				{"t": 5.4, "alone": true, "a": [v(X + 2.4, 1.3, 132), v(X, 1.3, 142)], "b": [v(X + 1.4, 1.5, 128), v(X, 1.4, 138)], "text": "I was late. I’m always late.\nI ran the whole way, with six bottles and a speech.", "look": DAY, "song": "meadow", "by": "Tobin Wray", "do": func(f): f.rush(["tobin"], X, 130., 150.); f.movers.clear(); f.clear(); var a: Actor = f.put("tobin", X, 146, PI, "LightRunning", 1.06); f.movers.append([a, 124., 3.6])},
				{"t": 5.6, "alone": true, "a": [c + v(5, 1.4, 14), c + v(0, 1.4, 2)], "b": [c + v(3.4, 1.6, 11), c + v(0, 1.5, 1)], "text": "I came round the corner, and there they all were.\nI put my arm up. I shouted, ‘Wait for me!’", "look": DUSK, "by": "Tobin Wray", "do": func(f): f.clear(); guests(f, c, 1.); door(f, c + v(0, 0, -5))},
				{"t": 5., "alone": true, "a": [c + v(0, 1.4, 11), c + v(0, 1.6, -5)], "b": [c + v(0, 1.5, 8), c + v(0, 1.7, -5)], "text": "And they went through a door that wasn’t there.\nAll of them. Laughing.", "look": DUSK, "sound": "whisper", "white": true, "by": "Tobin Wray", "do": func(f): f.clear(); door(f, c + v(0, 0, -5)); f.drag(["v01", "v04", "v03", "v06"], [1., 1., 1., 1.], X, c.z + 1.5, c.z - 5.)},
				{"t": 5.4, "alone": true, "a": [v(X + 1.7, 1.2, -66.6), v(X, 1.4, -70)], "b": [v(X + 1.0, 1.5, -67.6), v(X, 1.6, -70)], "text": "So nobody leaves. That’s the rule.\nIf nobody leaves, then it isn’t over.", "look": DUSK, "by": "Tobin Wray", "on": "t", "do": func(f): f.clear(); f.tag.t = f.put("tobin", X, -70, .3, "HeavyIdle", 1.06)}]]
		"odile":
			return ["You’ve good shoulders. Turn round for me, dear.", "You took the ring from a child.", [
				{"t": 5.4, "alone": true, "a": [B + v(-9.8, 1.4, -5), B + v(-6.4, 1.1, -7.6)], "b": [B + v(-8.6, 1.4, -5.4), B + v(-6.4, 1.2, -7.6)], "text": "I sewed for every bride in this valley.\nForty-one of them. Nobody ever sewed for me.", "look": NIGHT, "song": "forest", "by": "Odile", "on": "o", "do": func(f): f.tag.o = f.put("odile", X - 6.4, B.z - 7.6, -.9, "w_fold", 1.02); f.glow(X - 7.2, B.z - 6.6, 1.6, "#ffb060", 2.6, 6.)},
				{"t": 5.8, "alone": true, "a": [c + v(2.6, 1.0, 5.4), c + v(0, 1.2, 0)], "b": [c + v(1.6, 1.4, 4.0), c + v(0, 1.4, 0)], "text": "Hers took four nights. And into the hem I sewed a wish.\n‘Let her never have to take it off.’", "look": DUSK, "by": "Odile", "do": func(f): f.clear(); f.put("vespera", X, c.z, .2, "w_stand", 1.); f.put("odile", X + .75, c.z + .5, -2.2, "CrouchIdle", 1.02); f.glow(X + 1.4, c.z + 1.6, 1.8, "#ffd0a0", 2.4, 6.)},
				{"t": 5.6, "alone": true, "a": [c + v(-3, 1.5, 7), c + v(.4, 1.5, -3)], "b": [c + v(-2, 1.7, 5.6), c + v(.2, 1.8, -3)], "text": "I meant it kindly.\nI’ve been letting out the seams for eleven years.", "look": NIGHT, "by": "Odile", "sound": "whisper", "do": func(f): f.clear(); f.put("vespera", X, c.z - 3, 0., "w_mourn", 1.45); f.put("odile", X - 1.5, c.z - 2.2, 1.9, "w_fold", 1.02); f.candles(X, c.z)}]]
		"lucan":
			return ["Please go back. She is not ready.", "It has been eleven years, Lucan.", [
				{"t": 5.6, "alone": true, "a": [c + v(2.2, 1.4, 5), c + v(0, 1.45, 0)], "b": [c + v(1.4, 1.5, 3.4), c + v(0, 1.5, 0)], "text": "She was holding my hand.\nShe had flour on her sleeve. She’d been up since four, baking for her own wedding.", "look": DUSK, "song": "meadow", "by": "Lucan", "do": func(f): f.put("lucan", X - .42, c.z, .2, "w_stand", 1.04); f.put("vespera", X + .42, c.z, -.2, "w_stand", 1.); f.petals(X, c.z)},
				{"t": 6., "alone": true, "a": [c + v(-1.6, 1.5, 2.4), c + v(0, 1.4, -5)], "b": [c + v(-1.0, 1.55, .6), c + v(0, 1.5, -5)], "text": "And in the other door stood my mother.\nEleven months dead. She was laying the table. She looked up, and smiled.", "look": NIGHT, "by": "Lucan", "sound": "whisper", "do": func(f): f.clear(); door(f, c + v(0, 0, -5)); f.ghost(f.put("v07", X, c.z - 4.4, 0., "w_fold", 1.))},
				{"t": 5.4, "alone": true, "a": [c + v(1.3, 1.1, 1.9), c + v(0, 1.0, 0)], "b": [c + v(1.1, 1.0, 1.4), c + v(-.1, .95, 0)], "text": "I let go.\nOnly for a moment. Only to look.", "look": NIGHT, "song": "", "sound": "bell", "by": "Lucan", "do": func(f): f.clear(); f.put("vespera", X + .5, c.z, -.5, "w_mourn", 1.); var a: Actor = f.put("lucan", X - .5, c.z - .2, PI, "LightWalking", 1.04); f.movers.append([a, c.z - 4., .9]); f.glow(X, c.z - 4., 2., "#ffe9c0", 4., 8.)},
				{"t": 5.6, "alone": true, "a": [v(X + 2.0, 1.4, -246), v(X, 1.5, -249)], "b": [v(X + 1.2, 1.6, -247), v(X, 1.7, -249)], "text": "I came back the same night. I’ve been right outside ever since.\nI know what I have to say. I can’t say it.", "look": NIGHT, "by": "Lucan", "on": "l", "do": func(f): f.clear(); f.tag.l = f.put("lucan", X, -249, .2, "w_mourn", 1.18)}]]
	return ["", "", []]
static func meet(k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var big := 1.12 if k == "lucan" else 1.04
	var L: Array = Vale.STAGE[k]
	var w: Dictionary = Vale.WHO[k]
	var M := middle(k)
	var o := [{"t": 4.5, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.45 * big)], "text": M[0], "look": L, "song": "boss1", "sound": "bell", "by": w.name, "on": "him"}]
	o.append_array(M[2])
	o.append({"t": 3.6, "empty": true, "a": [at.call(4.2, .75, 1.6), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.68), at.call(6.4, 0, 1.72)], "text": M[1], "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())})
	o.append({"t": 4.2, "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.5 * big)], "b": [at.call(1.75, .32, 1.52 * big), at.call(0, 0, 1.6 * big)], "text": "“" + Vale.LINES[k].in + "”", "title": [w.name, w.title], "look": L, "sound": "heavy", "by": w.name, "on": "him"})
	return o
static func guests(f: Film, c: Vector3, wide: float):
	for j in 8:
		f.put(["v00", "v01", "v02", "v03", "v04", "v05", "v06", "v07"][j], c.x + (1. if j % 2 else -1.) * (1.6 + wide * (j / 2) * .7), c.z + 1.5 - (j / 2) * 1.3, PI + .2 * ((j % 3) - 1), "k_Cheer" if j % 3 == 0 else "w_talk")
## A doorway of light, standing by itself.
static func door(f: Film, p: Vector3):
	var g := Node3D.new()
	var s: Material = load("res://mat/dstone.tres")
	for x in [-.95, .95]:
		g.add_child(Game.I.shape(Quests.bx(.34, 3.2, .5), s, Vector3(x, 1.6, 0)))
	g.add_child(Game.I.shape(Quests.bx(2.5, .4, .6), s, Vector3(0, 3.3, 0)))
	g.add_child(Game.I.shape(Quests.bx(1.6, 3.1, .04), Boss.glow("#ffe9c0", 3.2), Vector3(0, 1.55, -.05)))
	g.position = Vector3(p.x, Game.H(p.x, p.z), p.z)
	Game.I.add_child(g)
	f.cast.append(g)
	f.glow(p.x, p.z + 1.4, 1.8, "#ffe2b0", 4., 10.)
## Vespera: the doorway, the tall man, and the promise.
static func bride() -> Array:
	var c := v(X, 0, -300)
	return [
		{"t": 5., "alone": true, "a": [v(X + 1.8, 1.2, -274), v(X, 1.7, -282)], "b": [v(X + 1.0, 1.8, -278), v(X, 2.4, -292)], "text": "Is it time?", "look": NIGHT, "song": "", "sound": "whisper", "by": "Vespera", "do": func(f): f.candles(X, -290); f.walkers([me()], X, -278, -286, true)},
		{"t": 6., "alone": true, "a": [c + v(2.6, 1.2, 4), c + v(0, 1.4, 0)], "b": [c + v(1.6, 1.4, 2.8), c + v(0, 1.5, 0)], "text": "I turned round, and the road was empty.\nTheir cups were still warm.", "look": DUSK, "song": "forest", "by": "Vespera", "on": "v", "do": func(f): f.clear(); f.tag.v = f.put("vespera", X, c.z, .3, "w_mourn", 1.); chairs(f, X, c.z - 2.4); f.petals(X, c.z)},
		{"t": 6.4, "alone": true, "a": [c + v(-2.4, 1.0, 4.4), c + v(.2, 1.8, -4)], "b": [c + v(-1.6, 1.3, 3.2), c + v(.1, 2.0, -4)], "text": "A tall man came out of the light. He had a kind voice.\nHe said, ‘I can bring them back. You only have to promise me that you’ll wait.’", "look": NIGHT, "by": "Vespera", "do": func(f): f.clear(); door(f, c + v(0, 0, -5)); f.put("vespera", X - .4, c.z - .6, PI, "w_stand", 1.); architect(f, c + v(.3, 0, -4))},
		{"t": 6., "alone": true, "a": [c + v(-1.2, 1.5, 1.8), c + v(-.2, 1.45, 0)], "b": [c + v(-.8, 1.55, 1.2), c + v(-.2, 1.55, 0)], "text": "He said that eight would come, from very far away.\n‘When all the chairs are full,’ he said, ‘the doors will open.’", "look": NIGHT, "by": "Vespera", "on": "v", "sound": "bell", "do": func(f): f.clear(); f.tag.v = f.put("vespera", X - .2, c.z, -.35, "w_mourn", 1.); f.glow(X + .8, c.z + 1., 1.8, "#cfe0ff", 1.8, 6.)},
		{"t": 5.4, "alone": true, "a": [c + v(1.0, 1.4, 9.8), c + v(0, 1.6, 12)], "b": [c + v(.62, 1.6, 10.7), c + v(0, 1.74, 12)], "text": "Nobody is coming through that door.\nLucan is standing behind me. He has something to say to you.", "look": NIGHT, "song": "boss1", "by": "Kael", "on": "k", "do": func(f): f.clear(); f.candles(X, c.z + 8); f.tag.k = f.put(me(), X, c.z + 12, PI, "h_stand", 1.075, arm())},
		{"t": 4.6, "alone": true, "a": [c + v(0, 1.2, 4), c + v(0, 2.2, -5)], "b": [c + v(0, 1.6, 1.), c + v(0, 2.7, -5)], "text": "Then you may sit down, and wait with me.", "look": NIGHT, "by": "Vespera", "on": "w", "sound": "whisper", "do": func(f): f.clear(); f.candles(X, c.z - 2); f.tag.w = f.put("vespera", X, c.z - 5, 0., "w_mourn", 1.45)}]
## Aurevon is only a shape here: tall, faceless, against the light.
static func architect(f: Film, p: Vector3):
	var a: Actor = f.put("lucan", p.x, p.z, 0., "w_stand", 1.42)
	for q in a.mats:
		q.set_shader_parameter("tint", Color(.02, .02, .03))
static func tobin() -> Array:
	var c := v(X, 0, -70)
	return [
		{"t": 5., "alone": true, "a": [c + v(1.6, 1.0, 2.6), c + v(0, .5, 0)], "b": [c + v(1.0, 1.2, 1.8), c + v(0, .6, 0)], "text": "There was a speech in his pocket.\nIt had been folded and unfolded four thousand times.", "look": DUSK, "song": "forest", "do": func(f): f.tag.k = f.put(me(), X + .4, c.z, -.6, "CrouchIdle", 1.075)},
		{"t": 5.6, "alone": true, "a": [c + v(1.3, 1.3, 1.9), c + v(.3, 1.2, 0)], "b": [c + v(1.0, 1.3, 1.5), c + v(.3, 1.2, 0)], "text": "‘Vespera, you’re far too good for him. He knows it.\nThat’s why he’s holding on so tight.’", "look": DUSK, "by": "Tobin Wray", "sound": "whisper"}]
static func vow() -> Array:
	var s := v(X, 0, -131)
	return [
		{"t": 5.4, "alone": true, "a": [s + v(2.6, 1.6, 6), s + v(0, 1.4, 0)], "b": [s + v(1.6, 1.8, 4.4), s + v(0, 1.6, 0)], "text": "The stone drank the ring like water.\nAnd up the hill, where there had only been trees, a bell began to ring.", "look": DUSK, "song": "", "sound": "bell", "do": func(f): f.put(me(), X, s.z + 2.4, PI, "h_stand", 1.075, arm()); f.glow(X, s.z + 1., 1.6, "#ffc4d6", 4., 8.)},
		{"t": 6., "alone": true, "a": [v(X + 7, 3, -258), v(X, 7, -318)], "b": [v(X + 3, 4.4, -268), v(X, 9, -324)], "text": "Moonveil Cathedral.\nIt had been there the whole time. Nobody had wanted to see it.", "look": NIGHT, "song": "boss1", "do": func(f): f.clear(); f.candles(X, -290)}]
static func lucan() -> Array:
	var c := v(X, 0, -249)
	return [
		{"t": 5.4, "alone": true, "a": [c + v(1.8, 1.2, 2.8), c + v(0, 1.2, 0)], "b": [c + v(1.2, 1.4, 2.), c + v(0, 1.4, 0)], "text": "When I came back out, there was a man on the steps.\nHe said, ‘You may go in, whenever you are ready.’", "look": NIGHT, "song": "forest", "by": "Lucan", "on": "l", "do": func(f): f.tag.l = f.put("lucan", X, c.z, .4, "CrouchIdle", 1.18); f.ghost(f.tag.l)},
		{"t": 5., "alone": true, "a": [c + v(.9, 1.3, 1.5), c + v(0, 1.3, 0)], "b": [c + v(.7, 1.35, 1.1), c + v(0, 1.35, 0)], "text": "That was the cruellest thing.\nThe door was never locked.", "look": NIGHT, "by": "Lucan", "on": "l", "sound": "bell"}]
const ROW := ["v00", "v01", "v02", "v03", "v04", "v05", "v06", "v07", "f16", "f17", "ren", "asha"]
## The end of the realm: evening, for the first time in eleven years. Everybody bows. Then the chairs.
static func valley() -> Array:
	var z := 52.
	var W := [0., 0., .1, .5]
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 1.8, bow)
	return [
		{"t": 5.6, "alone": true, "a": [v(X + 5, 4, z + 14), v(X, 1.4, z)], "b": [v(X + 3.4, 3, z + 11), v(X, 1.4, z - 1)], "text": "That evening the sun went down.\nThe whole village stood in the street to watch it do it.", "look": W, "song": "meadow", "do": func(f): rows.call(f); f.tag.k = f.put(me(), X, z + 9., PI, "LightWalking", 1.075, arm()); f.movers.append([f.tag.k, z + 3.4, 1.2])},
		{"t": 5.6, "alone": true, "a": [v(X - .95, 1.5, z + 2.2), v(X, 1.45, z - .4)], "b": [v(X - .7, 1.5, z + 1.6), v(X, 1.5, z - .4)], "text": "My family promised to remember. All of it, every single day.\nI’d like to forget one thing now. I’d like to forget what time it is.", "look": W, "by": "Maeve", "on": "m", "do": func(f): f.clear(); rows.call(f); f.tag.m = f.put("maeve", X, z - .4, .1, "w_fold")},
		{"t": 6.4, "alone": true, "a": [v(X + 3.2, 2.6, z - 6.4), v(X, .9, z + 2)], "b": [v(X + 2., 4., z - 8), v(X, .8, z + 2)], "text": "And all of Moonpetal bowed\nto a man who had come eleven years late, and just in time.", "look": W, "song": "title", "do": func(f): f.clear(); rows.call(f, .6); f.tag.m = f.put("maeve", X, z - .4, 0., "w_bow"); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm()); f.petals(X, z)},
		{"t": 5.6, "alone": true, "a": [v(X - 3.4, 1.6, -294), v(X, 1.3, -300)], "b": [v(X - 2.2, 1.7, -296), v(X, 1.4, -300)], "text": "Up at the cathedral, two people were dancing.\nNeither of them had to lead.", "look": NIGHT, "do": func(f): f.clear(); f.ghost(f.put("lucan", X - .34, -300, PI / 2, "w_talk", 1.04)); f.ghost(f.put("vespera", X + .34, -300, -PI / 2, "w_talk", 1.)); f.glow(X, -299, 2.4, "#cfe0ff", 2.6, 9.); f.petals(X, -300)},
		{"t": 5.4, "alone": true, "a": [v(X + 2.8, 1.3, 47.4), v(X, .8, 43.6)], "b": [v(X + 1.4, 1.2, 46), v(X - .4, .8, 43.6)], "text": "They went to put the eight chairs away.\nThere was a name under each of them.", "look": NIGHT, "song": "forest", "sound": "whisper", "do": func(f): f.clear(); chairs(f, X, 43.6); f.glow(X + 1, 45, 2., "#ffb765", 2.4, 7.)},
		{"t": 5.6, "alone": true, "a": [v(X + .9, 1.5, 45.6), v(X, 1.66, 47)], "b": [v(X + .6, 1.6, 46.1), v(X, 1.72, 47)], "text": "Kael. Draven. Ragnar. Azrael. Seraphina. Lyra. Ravenna. Celestia.\nThis was carved before any of us was born.", "look": NIGHT, "by": "Kael", "on": "k", "sound": "bell", "do": func(f): f.clear(); f.tag.k = f.put(me(), X, 47, PI, "h_stand", 1.075, arm()); f.glow(X + .8, 45.4, 2., "#ffb765", 2.2, 6.)},
		{"t": 5., "alone": true, "a": [v(X, 22, 60), v(X + 160, 34, 150)], "b": [v(X, 26, 66), v(X + 180, 40, 170)], "text": "Then the ground shook. Far to the south, behind the mountains,\nsomething enormous had started to ring.", "look": NIGHT, "song": "boss1", "sound": "bell", "do": func(f): f.clear()},
		{"t": 4.6, "alone": true, "a": [v(X, 26, 66), v(X + 180, 40, 170)], "b": [v(X, 28, 68), v(X + 190, 46, 180)], "text": "", "title": ["The Final Toll", "Chapter 3 comes in a later update"], "look": [0., .8, .4, .9], "sound": "bell"}]
