class_name Mirage
## The films of the Sunscorched Desert: the sand at the door, the three who each took a little, the king who was afraid of the dark, and the evening when the memories came home.
const X := -8000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., 0., 0.]
const DUSK := [0., .15, .1, .45]
const NIGHT := [0., .3, .3, .9]
const THRONE := [0., .9, .6, .8]
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 5.4, "alone": true, "a": [p + v(3.6, 1.2, -7), p + v(0, 1.6, 4)], "b": [p + v(2.4, 1.7, -9), p + v(0, 1.8, 0)], "text": "Behind the sand there was a door. Behind the door there was the sun.\nI had forgotten how loud it is.", "look": DAY, "song": "forest", "sound": "slam", "do": func(f): f.walkers([me()], X, 178, 168, true)},
		{"t": 6.2, "alone": true, "a": [v(X + 40, 26, 120), v(X, 6, 20)], "b": [v(X + 28, 20, 104), v(X, 5, 0)], "text": "A whole town, the colour of bread.\nThere was a face on every wall, and every face had been scratched out.", "look": DAY, "song": "desert", "do": func(f): f.clear()},
		{"t": 6.2, "alone": true, "a": [v(X + 3.0, 1.5, 50), v(X - 1.0, 1.4, 44)], "b": [v(X + 1.9, 1.6, 48.2), v(X - .9, 1.45, 44)], "text": "At sunset a man with a kind face went from door to door.\nEverybody gave him something. Nobody could say what.", "look": DUSK, "do": func(f): f.tag.h = f.put("kasim", X - 1.6, 44., PI / 2, "w_talk", 1.05); f.put("s01", X - .2, 44., -PI / 2, "w_mourn")},
		{"t": 6.0, "alone": true, "a": [v(X + 5, 1.9, -78), v(X, 3, -110)], "b": [v(X + 2, 2.2, -86), v(X, 4, -140)], "text": "And the road went on, under a stone arch, into the dunes.\nSomewhere out there, somebody was asking a question. Very politely.", "look": DUSK, "song": "", "sound": "whisper", "do": func(f): f.clear()},
		{"t": 4.2, "alone": true, "a": [v(X + 30, 22, 116), v(X, 5, 30)], "b": [v(X + 22, 18, 104), v(X, 5, 26)], "text": "", "look": DAY, "title": ["Sunscorched Desert", "Recommended level 38 and up"], "song": "desert"}]
## A theatre chair that hangs on four strings.
static func seat(f: Film, p: Vector3):
	var n := Node3D.new()
	var red := StandardMaterial3D.new()
	red.albedo_color = Color("#5c1218")
	red.roughness = .9
	var wood: Material = load("res://mat/timber.tres")
	for q in [[Vector3(.56, .10, .52), Vector3(0, .62, 0), red], [Vector3(.56, .72, .09), Vector3(0, 1.02, -.24), red], [Vector3(.64, .10, .11), Vector3(0, 1.42, -.24), wood], [Vector3(.06, .60, .06), Vector3(.25, .32, .22), wood], [Vector3(.06, .60, .06), Vector3(-.25, .32, .22), wood], [Vector3(.06, .60, .06), Vector3(.25, .32, -.22), wood], [Vector3(.06, .60, .06), Vector3(-.25, .32, -.22), wood], [Vector3(.17, .01, .09), Vector3(.04, .68, .05), Boss.glow("#fff0d0", .9)]]:
		var b := BoxMesh.new()
		b.size = q[0]
		n.add_child(Game.I.shape(b, q[2], q[1]))
	for q in [Vector3(.27, 5., .22), Vector3(-.27, 5., .22), Vector3(.27, 5.4, -.24), Vector3(-.27, 5.4, -.24)]:
		var c := CylinderMesh.new()
		c.top_radius = .006
		c.bottom_radius = .006
		c.height = 8.6
		c.radial_segments = 4
		n.add_child(Game.I.shape(c, Boss.glow("#e8dcc0", .8), q))
	n.position = Vector3(p.x, Game.H(p.x, p.z) + .25, p.z)
	n.rotation = Vector3(.03, PI + .35, -.05)
	Game.I.add_child(n)
	f.cast.append(n)
## Somebody under a coat of plaster.
static func pale(a: Actor):
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#e2d8c4")
	m.roughness = 1.
	a.mesh.material_override = m
static func middle(k: String) -> Array:
	var B := v(X, 0, 40)
	var T_ := v(X, 0, -74)
	var Y := v(X - 114, 0, -106)
	var g := v(X, 0, -240)
	match k:
		"kasim":
			return ["Small ones. Only small ones. Look how light they are.", "Then you will not mind if I open them.", [
				{"t": 6.0, "alone": true, "a": [B + v(2.4, 1.3, 3.2), B + v(0, .9, 0)], "b": [B + v(1.7, 1.3, 2.4), B + v(0, 1.0, 0)], "text": "The first one was a boy. ‘What have you got that you don’t need?’ I said.\nHe thought about it. He said, ‘I’ve got a dog.’", "look": DUSK, "song": "desert", "by": "Kasim Vell", "on": "h", "do": func(f): f.tag.h = f.put("kasim", X + .7, B.z, -PI / 2, "CrouchIdle", 1.05); f.put("f16", X - .6, B.z, PI / 2, "w_stand", .66)},
				{"t": 6.0, "alone": true, "a": [B + v(-1.6, 1.5, 2.0), B + v(.1, 1.3, 0)], "b": [B + v(-1.1, 1.5, 1.5), B + v(.1, 1.35, 0)], "text": "That night I held it up to my ear.\nIt was barking. It thought that I was him.", "look": NIGHT, "by": "Kasim Vell", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("kasim", X, B.z, -.2, "w_draw", 1.05); f.glow(X - .5, B.z + .7, 1.4, "#ffd27a", 2., 5.)},
				{"t": 5.8, "alone": true, "a": [T_ + v(2.4, 1.4, 3.6), T_ + v(0, 1.2, 0)], "b": [T_ + v(1.6, 1.4, 2.5), T_ + v(0, 1.3, 0)], "text": "So I went back the next evening. And I took a small one from somebody else.\nYou can’t give only one of them back. It wouldn’t be fair.", "look": DUSK, "sound": "whisper", "by": "Kasim Vell", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("kasim", X, T_.z, .2, "w_talk", 1.05)}]]
		"orhan":
			return ["Sorry. Sorry. Nearly done. Chin up, my darling.", "Orhan. That one is breathing.", [
				{"t": 6.0, "alone": true, "a": [B + v(2.6, 1.5, 4.2), B + v(0, 1.2, 0)], "b": [B + v(1.8, 1.5, 3.0), B + v(0, 1.3, 0)], "text": "They stood in the street, and the sun burned them, and nobody came.\nYou can’t just leave somebody out in the sun.", "look": DAY, "song": "desert", "by": "Orhan Sool", "on": "h", "do": func(f): f.tag.h = f.put("orhan", X + 1.3, B.z + .4, -1.8, "w_stand", 1.14); f.put("s03", X - .6, B.z - .2, .3, "h_stand"); f.put("s00", X - 1.9, B.z - .9, .6, "h_stand")},
				{"t": 6.2, "alone": true, "a": [Y + v(-2.0, 1.4, 2.8), Y + v(.2, 1.3, 0)], "b": [Y + v(-1.3, 1.45, 2.0), Y + v(.2, 1.4, 0)], "text": "So I gave them a coat of white. Cool, and clean.\nAnd I gave them a smile. They’d have wanted a smile.", "look": DUSK, "by": "Orhan Sool", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("orhan", Y.x + .9, Y.z, -PI / 2, "w_hammer", 1.14); var q = f.put("s05", Y.x - .5, Y.z, PI / 2, "h_stand"); pale(q)},
				{"t": 6.0, "alone": true, "a": [Y + v(1.3, 1.5, 1.7), Y + v(-.4, 1.5, 0)], "b": [Y + v(.9, 1.55, 1.2), Y + v(-.45, 1.55, 0)], "text": "I had my thumb just here, by the corner of the mouth.\nAnd it was warm. I took my thumb away. And then I put it back.", "look": NIGHT, "sound": "whisper", "by": "Orhan Sool", "do": func(f): f.clear(); pale(f.put("s05", Y.x - .5, Y.z, .7, "h_stand")); f.glow(Y.x + .6, Y.z + 1., 1.7, "#ffd090", 2., 5.)}]]
		"samira":
			return ["Struck out. Struck out. Struck out.", "You know his name, Samira.", [
				{"t": 6.0, "alone": true, "a": [B + v(-2.2, 1.4, 3.2), B + v(0, 1.2, 0)], "b": [B + v(-1.6, 1.45, 2.3), B + v(0, 1.3, 0)], "text": "I wrote it all down. Who paid, and what with.\n‘One wedding.’ ‘One brother.’ I have a very beautiful hand.", "look": DUSK, "song": "desert", "by": "Samira Dane", "on": "h", "do": func(f): f.tag.h = f.put("samira", X, B.z, -.2, "w_draw", 1.); f.glow(X + .8, B.z + 1., 1.4, "#ffc070", 2., 5.)},
				{"t": 6.4, "alone": true, "a": [B + v(2.4, 1.4, 3.0), B + v(0, 1.2, 0)], "b": [B + v(1.6, 1.4, 2.2), B + v(0, 1.3, 0)], "text": "And then it was my girl’s turn. ‘One mother,’ she said.\nShe looked up at me. She said, ‘Excuse me, madam. Do you work here?’", "look": DUSK, "by": "Samira Dane", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("samira", X + .8, B.z, -PI / 2, "w_stand", 1.); f.put("f17", X - .6, B.z, PI / 2, "w_stand", .7)},
				{"t": 6.2, "alone": true, "a": [g + v(1.8, 1.4, 2.4), g + v(0, 1.4, 0)], "b": [g + v(1.1, 1.5, 1.6), g + v(0, 1.5, 0)], "text": "The next day he came to me. ‘I’ve lost something,’ he said. ‘It’s only short.’\nMine was the last head in the world that it was in. So I fetched my needle.", "look": NIGHT, "sound": "whisper", "by": "Samira Dane", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("samira", X, g.z, .3, "w_mourn", 1.); f.glow(X + .7, g.z + 1., 1.7, "#ffd27a", 1.8, 5.)}]]
	return ["", "", []]
static func meet(k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var big: float = {"kasim": 1.08, "orhan": 1.18, "samira": 1.06}[k]
	var L: Array = Sand.STAGE[k]
	var w: Dictionary = Sand.WHO[k]
	var M := middle(k)
	var o := [{"t": 4.5, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.45 * big)], "text": M[0], "look": L, "song": "boss1", "sound": "whisper", "by": w.name, "on": "him"}]
	o.append_array(M[2])
	o.append({"t": 3.6, "empty": true, "a": [at.call(4.2, .75, 1.6), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.68), at.call(6.4, 0, 1.72)], "text": M[1], "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())})
	o.append({"t": 4.2, "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.5 * big)], "b": [at.call(1.75, .32, 1.52 * big), at.call(0, 0, 1.6 * big)], "text": "“" + Sand.LINES[k].in + "”", "title": [w.name, w.title], "look": L, "sound": "heavy", "by": w.name, "on": "him"})
	return o
## Idris Amar: the ears, the fever, the goose, the tall man, the empty table.
static func crown() -> Array:
	var c := v(X, 0, -300)
	var B := v(X, 0, 40)
	return [
		{"t": 5.8, "alone": true, "a": [v(X + 1.8, 1.4, -240), v(X, 2.6, -256)], "b": [v(X + .9, 1.7, -246), v(X, 3.6, -280)], "text": "The door was open. It had been open the whole time.\nNobody had remembered that it was there.", "look": NIGHT, "song": "", "sound": "whisper", "by": "Kael", "do": func(f): f.walkers([me()], X, -242, -256, true)},
		{"t": 6.4, "alone": true, "a": [B + v(3.0, 1.5, 4.0), B + v(0, 1.5, 0)], "b": [B + v(2.1, 1.5, 3.0), B + v(0, 1.6, 0)], "text": "He was called Idris Amar. He built the wells, and he had enormous ears.\nHe had a daughter, and she drew them on everything.", "look": DAY, "song": "desert", "by": "Kael", "do": func(f): f.clear(); f.put("s00", X + .3, B.z, -.3, "w_talk", 1.06); f.put("f17", X - .8, B.z + .3, .8, "w_draw", .62)},
		{"t": 6.4, "alone": true, "a": [B + v(-2.4, 1.4, 3.4), B + v(0, 1.0, 0)], "b": [B + v(-1.7, 1.4, 2.5), B + v(0, 1.1, 0)], "text": "She was seven, and there was a fever. They all cried for a year.\nAnd then, one after another, they went back to baking bread.", "look": DUSK, "by": "Kael", "do": func(f): f.clear(); f.put("s00", X, B.z, .2, "CrouchIdle", 1.06); f.put("s01", X + 2.6, B.z - 2.4, 2.2, "w_sweep"); f.put("s04", X - 2.8, B.z - 2., -2.4, "w_carry")},
		{"t": 6.8, "alone": true, "a": [c + v(-2.4, 1.3, 4.2), c + v(.4, 1.6, 0)], "b": [c + v(-1.7, 1.45, 3.2), c + v(.4, 1.8, 0)], "text": "A tall man came to see him. ‘They only forget because it costs them nothing,’ he said.\n‘Make it a tax. You will remember it all for them.’", "look": THRONE, "song": "forest", "by": "The Architect", "do": func(f): f.clear(); f.put("s00", c.x - .6, c.z + 1.5, 1.2, "w_mourn", 1.06); Reel.architect(f, c + v(1.1, 0, 1.5)); f.glow(c.x + .4, c.z + 2.8, 1.6, "#ffd090", 2., 5.)},
		{"t": 6.6, "alone": true, "a": [c + v(1.9, 1.4, 3.4), c + v(0, 1.5, 0)], "b": [c + v(1.2, 1.5, 2.5), c + v(0, 1.6, 0)], "text": "He paid first, to show them that it did not hurt. He paid with his name.\nAnd in the end his own wife smiled at him, and asked him who he was.", "look": THRONE, "sound": "bell", "by": "Kael", "do": func(f): f.clear(); f.put("king", c.x + .5, c.z, -.5, "w_mourn", 1.2); f.put("s03", c.x - 2.1, c.z + 1.1, 1.9, "w_talk", 1.)},
		{"t": 6.2, "alone": true, "a": [c + v(.6, 1.2, 8.6), c + v(0, 3.0, -10)], "b": [c + v(0, 1.5, 6.0), c + v(0, 3.2, -10)], "text": "I beg your pardon.\nDo you happen to know… who I am?", "look": THRONE, "sound": "whisper", "by": "The Forgotten King", "on": "d", "do": func(f): f.clear(); f.tag.d = f.put("king", c.x, c.z - 9., 0., "HeavyIdle", 1.62); f.glow(c.x + 1.4, c.z - 6.4, 4.2, "#c8d4ff", 3., 8.)}]
static func kasim() -> Array:
	var c := v(X, 0, -84)
	var B := v(X, 0, 40)
	return [
		{"t": 5.8, "alone": true, "a": [c + v(1.6, 1.0, 2.6), c + v(0, .4, 0)], "b": [c + v(1.0, 1.1, 1.8), c + v(0, .5, 0)], "text": "There were four hundred bottles in his coat, and one had been polished every night.\nI pulled out the cork.", "look": DUSK, "song": "forest", "do": func(f): f.tag.k = f.put(me(), c.x + .3, c.z, -.6, "CrouchIdle", 1.075); f.glow(c.x - .3, c.z + .5, .5, "#ffd27a", 2., 4.)},
		{"t": 5.8, "alone": true, "a": [B + v(2.0, 1.0, 3.0), B + v(0, .8, 0)], "b": [B + v(1.4, 1.0, 2.2), B + v(0, .8, 0)], "text": "In Saffron Court an old man put down his melon and said, ‘Biscuit.’\nHe said it again. And then he couldn’t stop laughing.", "look": DUSK, "sound": "gem", "do": func(f): f.clear(); f.put("s02", X, B.z, .3, "w_talk"); f.put("dog", X + 1.1, B.z + .4, -1.2, "", .56)}]
static func door() -> Array:
	return [
		{"t": 6.0, "alone": true, "a": [v(X + 6, 2.4, -196), v(X, 1.0, -210)], "b": [v(X + 4, 2.8, -198), v(X, 1.4, -214)], "text": "The shadow of the pointer moved. Not with the sun. By itself.\nIt went north, across the sand, like somebody who has remembered an errand.", "look": DUSK, "song": "forest", "sound": "slam"},
		{"t": 6.0, "alone": true, "a": [v(X + 3, 1.6, -236), v(X, 3.6, -262)], "b": [v(X + 1.6, 1.8, -240), v(X, 4.4, -276)], "text": "And the dune sighed, and lay down.\nThere was a palace under it. There was a light on.", "look": NIGHT, "do": func(f): f.clear(); f.glow(X, -272., 3.4, "#ffc070", 3.4, 12.)}]
static func samira() -> Array:
	var c := v(X, 0, -240)
	return [
		{"t": 6.2, "alone": true, "a": [c + v(1.8, 1.2, 2.8), c + v(0, 1.2, 0)], "b": [c + v(1.2, 1.4, 2.), c + v(0, 1.4, 0)], "text": "There’s a woman in the town who cuts reeds. She has my mother’s hands.\nTell her that somebody knew who she was. All the time.", "look": NIGHT, "song": "forest", "by": "Samira Dane", "on": "d", "do": func(f): f.tag.d = f.put("samira", X, c.z, .4, "w_stand", 1.); f.ghost(f.tag.d)},
		{"t": 6.0, "alone": true, "a": [v(X + 1.2, 1.4, -246), v(X, 2.6, -262)], "b": [v(X + .4, 1.5, -250), v(X, 3.2, -276)], "text": "I had it now. Five letters. I held it in my mouth like a hot coal.\nAnd I went in to find the man that it belonged to.", "look": NIGHT, "sound": "whisper", "do": func(f): f.clear(); f.walkers([me()], X, -248, -256, true)}]
const ROW := ["s00", "s01", "s02", "s03", "s04", "s05", "s06", "s07", "f16", "f17", "farid", "zara"]
## The end of the realm: the name, the paper crown, the bow, the roofs at sunset, what Seraphina wanted, and a ticket.
static func court() -> Array:
	var z := 52.
	var c := v(X, 0, -300)
	var W := [0., .05, .05, .2]
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 1.8, bow)
	return [
		{"t": 6.4, "alone": true, "a": [c + v(2.0, 1.1, 2.8), c + v(0, .5, 0)], "b": [c + v(1.4, 1.2, 2.1), c + v(0, .6, 0)], "text": "When Nadira said his name, the iron crown fell off and rolled away.\nThere was a paper one underneath. Somebody had mended it.", "look": NIGHT, "song": "desert", "do": func(f): f.put("nadira", c.x + .6, c.z, -1.2, "w_mourn"); f.put(me(), c.x - 1.2, c.z - .2, 1.3, "h_stand", 1.075, arm()); f.glow(c.x, c.z + .8, .9, "#ffd090", 2., 5.)},
		{"t": 6.4, "alone": true, "a": [v(X - 3.2, 1.5, z + 3.4), v(X + .6, 1.5, z - 3)], "b": [v(X - 2.2, 1.6, z + 2.6), v(X + .4, 1.7, z - 3)], "text": "And it rained. It wasn’t water.\nEverybody stood in the street with their mouths open, and laughed, and cried, and said, ‘Oh! Oh, that was MINE!’", "look": DUSK, "sound": "gem", "do": func(f): f.clear(); rows.call(f); f.petals(X, z - 2.)},
		{"t": 6.0, "alone": true, "a": [v(X - .95, 1.5, z + 2.2), v(X, 1.45, z - .4)], "b": [v(X - .7, 1.5, z + 1.6), v(X, 1.5, z - .4)], "text": "Suha! You had a green bucket on your head!\n…Sorry. Sorry, everybody. I’ve got it all back. I’ll do the speech in a minute.", "look": W, "by": "Nadira", "on": "b", "do": func(f): f.clear(); rows.call(f); f.tag.b = f.put("nadira", X, z - .4, .1, "w_talk", 1.)},
		{"t": 6.8, "alone": true, "a": [v(X + 3.2, 2.6, z - 6.4), v(X, .9, z + 2)], "b": [v(X + 2., 4., z - 8), v(X, .8, z + 2)], "text": "In Saffron Court they never bow. They have had enough of kings.\nThey made an exception. It took them a while to remember how.", "look": W, "song": "title", "do": func(f): f.clear(); rows.call(f, .6); f.tag.b = f.put("nadira", X, z - .4, 0., "w_bow", 1.); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm())},
		{"t": 6.4, "alone": true, "a": [v(X + .5, 1.6, -248.2), v(X, .8, -252.6)], "b": [v(X + .3, 1.5, -249.0), v(X, .7, -252.6)], "text": "They put him next to her. There is one small stone.\nIt says ‘PAPA’, and somebody has carved the ears.", "look": NIGHT, "sound": "bell", "do": func(f): f.clear(); f.graves(1, v(X + 5.5, 0, -252.4)); f.carve("PAPA", v(X, 0, -252.6)); f.put("nadira", X + 1.3, -251.6, -2.4, "w_mourn"); f.put("f17", X - 1.1, -251.6, PI, "w_stand", .64); f.glow(X, -251.6, .8, "#ffd090", 2.4, 6.)},
		{"t": 6.8, "alone": true, "a": [c + v(1.8, 1.5, -5.4), c + v(0, 1.5, -8)], "b": [c + v(1.2, 1.55, -6.2), c + v(0, 1.55, -8)], "text": "I only picked it up to look at it. It is very light.\nIf I wore it, nobody could ever forget my sister. Not her name. Not the way she laughed.", "look": THRONE, "song": "forest", "sound": "whisper", "by": "Seraphina", "on": "z", "do": func(f): f.clear(); f.tag.z = f.put("seraphina", c.x, c.z - 8., .5, "w_mourn", 1.); f.glow(c.x + .2, c.z - 7.2, 1.2, "#6aa8ff", 2.6, 4.)},
		{"t": 6.8, "alone": true, "a": [c + v(-1.9, 1.5, -5.6), c + v(.2, 1.5, -8)], "b": [c + v(-1.4, 1.55, -6.2), c + v(.2, 1.55, -8)], "text": "…No. That is how it starts. It starts with love.\nTake it out of my hands, Kael. Quickly. Please.", "look": THRONE, "by": "Seraphina", "on": "z", "do": func(f): f.clear(); f.tag.z = f.put("seraphina", c.x + .5, c.z - 8., -.6, "h_stand", 1.); f.put(me(), c.x - .8, c.z - 7.8, 1.3, "h_stand", 1.075, arm()); f.glow(c.x, c.z - 7.2, 1.2, "#6aa8ff", 2.6, 4.)},
		{"t": 6.8, "alone": true, "a": [v(X + 1.8, 1.5, 164.6), v(X, 1.0, 169.6)], "b": [v(X + 1.2, 1.3, 166.4), v(X, 1.3, 169.6)], "text": "On the road out there was a chair, with a ticket on it. ‘Front row. Tonight.’\nThe chair hung on strings. The strings went up, and up.", "look": NIGHT, "song": "boss1", "sound": "whisper", "do": func(f): f.clear(); seat(f, v(X, 0, 169.6)); f.glow(X + .9, 168.6, 1.9, "#ffd0a0", 2.6, 6.)},
		{"t": 5.0, "alone": true, "a": [v(X + 1.2, 1.3, 166.4), v(X, 1.3, 169.6)], "b": [v(X + .8, 1.1, 166.8), v(X, 3.4, 169.6)], "text": "", "look": [0., .9, .9, 1.], "title": ["The Borrowed Will", "Chapter 6 comes in a later update"], "sound": "bell"}]
