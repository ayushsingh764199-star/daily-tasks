class_name Threshold
## The films of the Cursed Wasteland: a door that shows you your own kitchen, the three who stood at a door and got it wrong, a thing in a box that would not stop crying, and a girl with two names.
const X := -14000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., .10, .1, .15]
const DUSK := [0., .2, .15, .5]
const NIGHT := [0., .35, .3, .8]
const HOLLOW := [0., .7, .4, .7]
static func arrive() -> Array:
	return [
		{"t": 6.2, "alone": true, "a": [v(X - 1.8, 1.5, 180), v(X, 1.3, 187)], "b": [v(X - 1.3, 1.6, 177), v(X, 1.3, 184)], "text": "I did not go through that door. I should like to say that it was because I am wise.\nBut my mother never in her life laid a table before I had washed my hands.", "look": DUSK, "song": "forest", "sound": "whisper", "do": func(f): f.walkers([me()], X, 191, 182, true)},
		{"t": 6.4, "alone": true, "a": [v(X + 40, 25, 134), v(X, 6, 36)], "b": [v(X + 28, 18, 116), v(X, 6, 30)], "text": "This was the last village on the map. Somebody had built it out of what was left of all the others.\nIt had one lamp, and the lamp was lit.", "look": DAY, "song": "waste", "do": func(f): f.clear()},
		{"t": 6.4, "alone": true, "a": [v(X + 2.8, 1.5, 48.6), v(X - .6, 1.3, 43)], "b": [v(X + 1.9, 1.6, 47.), v(X - .4, 1.3, 43)], "text": "They looked at my feet, to see if I had a shadow. Then somebody gave me soup.\nIn eleven years nobody had come here on purpose.", "look": DAY, "do": func(f): f.put("x01", X - 1.7, 43., .3, "w_talk"); f.put("x00", X - .2, 42.6, -.2, "w_stand"); f.put("x05", X + 1.0, 43., -.5, "w_stand"); f.put("x02", X - .9, 41.2, .1, "w_stand"); f.put("f17", X + .5, 43.6, -.2, "w_stand", .66)},
		{"t": 6.6, "alone": true, "a": [v(X - 101, 2.2, 101), v(X - 122, 1.6, 95)], "b": [v(X - 105, 2.0, 100), v(X - 122, 1.6, 95)], "text": "And over the hill, in a field, there were two hundred pairs of shoes, all pointing the same way.\nAnd a door. And somebody in it, waving.", "look": NIGHT, "song": "", "sound": "door", "do": func(f): f.clear(); f.tag.w = f.put("f16", X - 122., 94.0, 1.2, "w_talk", .66)},
		{"t": 4.4, "alone": true, "a": [v(X + 26, 22, 126), v(X, 6, 36)], "b": [v(X + 18, 17, 112), v(X, 6, 32)], "text": "", "look": DAY, "title": ["The Cursed Wasteland", "Recommended level 59 and up"], "song": "waste", "do": func(f): f.clear()}]
static func middle(k: String) -> Array:
	var G_ := v(X + 4, 0, -100)
	var F_ := v(X - 122, 0, 95)
	var W_ := v(X + 124, 0, -114)
	match k:
		"corvin":
			return ["Stand back from the gate, please. It’s after the bell.", "There is no gate here, Corvin. And it is morning.", [
				{"t": 6.0, "alone": true, "a": [G_ + v(2.0, 1.5, 3.6), G_ + v(0, 1.4, 0)], "b": [G_ + v(1.4, 1.5, 2.8), G_ + v(0, 1.5, 0)], "text": "Three, two, one. That’s how she knocked. So that I’d know that it was her.\nShe was six. She thought that it was the cleverest thing in the world.", "look": DAY, "song": "waste", "by": "Corvin Ashe", "on": "h", "do": func(f): f.tag.h = f.put("corvin", G_.x, G_.z, .3, "w_stand", 1.12); f.put("f17", G_.x - .9, G_.z + .7, 1.1, "w_talk", .66)},
				{"t": 6.4, "alone": true, "a": [G_ + v(-1.9, 1.2, 3.0), G_ + v(.2, 1.2, 0)], "b": [G_ + v(-1.4, 1.3, 2.3), G_ + v(.2, 1.3, 0)], "text": "It learns voices. Everybody knew that. So when it knocked, I said: clever. It’s got the knock now, too.\nAnd it went on. Three. Two. One. It was so patient.", "look": NIGHT, "by": "Corvin Ashe", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("corvin", G_.x + .2, G_.z, -.4, "CrouchIdle", 1.12); f.glow(G_.x - .7, G_.z + 1., 1.2, "#ffb060", 2.2, 5.)},
				{"t": 6.4, "alone": true, "a": [G_ + v(1.3, 1.6, 2.0), G_ + v(0, 1.6, 0)], "b": [G_ + v(.9, 1.65, 1.4), G_ + v(0, 1.7, 0)], "text": "It got lower down. That’s what I can’t… It was knocking at the bottom of the gate.\nWhy would it get TIRED?", "look": NIGHT, "sound": "heavy", "by": "Corvin Ashe", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("corvin", G_.x, G_.z, .2, "w_mourn", 1.12); f.glow(G_.x + .8, G_.z + .9, 1.8, "#ffb060", 1.8, 4.)}]]
		"isaura":
			return ["Mind the step, love. Shoes on the left.", "Nobody has come out, Isaura.", [
				{"t": 6.0, "alone": true, "a": [F_ + v(2.6, 1.5, 4.2), F_ + v(0, 1.4, 0)], "b": [F_ + v(1.9, 1.5, 3.3), F_ + v(0, 1.4, 0)], "text": "I only looked behind it to see who’d left a door out. And it was my kitchen. My lamp.\nThere was even the crack in the blue plate.", "look": NIGHT, "song": "waste", "by": "Isaura Penn", "on": "h", "do": func(f): f.tag.h = f.put("isaura", F_.x + .9, F_.z + .3, -2.6, "w_stand", 1.05); f.glow(F_.x, F_.z + .8, 1.6, "#ffc070", 3., 7.)},
				{"t": 6.4, "alone": true, "a": [F_ + v(1.0, 1.4, 3.4), F_ + v(0, 1.1, -1.)], "b": [F_ + v(.6, 1.4, 2.6), F_ + v(0, 1.1, -1.)], "text": "He was so cold, my Teo. I said, run in, see if it’s nice, I’ll hold the door.\nAnd he ran in. And he turned round. And he WAVED at me.", "look": NIGHT, "by": "Isaura Penn", "on": "h", "do": func(f): f.clear(); f.put("f16", F_.x, F_.z - .7, 0., "w_talk", .66); f.tag.h = f.put("isaura", F_.x + 1.5, F_.z + .9, -2.3, "w_stand", 1.05); f.glow(F_.x, F_.z + .8, 1.6, "#ffc070", 4., 7.)},
				{"t": 6.6, "alone": true, "a": [F_ + v(1.9, 1.5, 2.6), F_ + v(.9, 1.5, .5)], "b": [F_ + v(1.6, 1.55, 2.0), F_ + v(.9, 1.6, .5)], "text": "So I told the others. Two hundred and six. I knew every name.\nThey all said thank you. Not one of them ever forgot to say thank you.", "look": NIGHT, "sound": "whisper", "by": "Isaura Penn", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("isaura", F_.x + .9, F_.z + .5, .4, "w_mourn", 1.05); f.glow(F_.x, F_.z + 1.2, 1.7, "#ffc070", 2.6, 6.)}]]
		"wray":
			return ["All clear, sir! I was the last one out.", "Then who lit the lamp, Ser Caldor?", [
				{"t": 6.0, "alone": true, "a": [W_ + v(-3.4, 1.5, 3.4), W_ + v(0, 1.5, 0)], "b": [W_ + v(-2.6, 1.5, 2.6), W_ + v(0, 1.5, 0)], "text": "Forty-one of them, down the stairs, in nine minutes. I carried the Abbess.\nI had never been so happy in my life. Is that a terrible thing?", "look": DAY, "song": "waste", "by": "Ser Caldor", "on": "h", "do": func(f): f.tag.h = f.put("wray", W_.x, W_.z, -.6, "w_talk", 1.08); f.put("x07", W_.x - 1.2, W_.z - .5, .4, "w_stand"); f.put("f16", W_.x - .9, W_.z + .7, .5, "w_stand", .66)},
				{"t": 6.4, "alone": true, "a": [W_ + v(1.6, 1.3, 3.0), W_ + v(0, 1.3, 0)], "b": [W_ + v(1.1, 1.4, 2.3), W_ + v(0, 1.4, 0)], "text": "I went back in to look. There was a light under the last door. And something on the stairs, breathing.\nIt was me. It was me, breathing. I didn’t know that, then.", "look": NIGHT, "by": "Ser Caldor", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("wray", W_.x, W_.z, .3, "CrouchIdle", 1.08); f.glow(W_.x + .9, W_.z + 1., .7, "#ffd8a0", 2.4, 5.)},
				{"t": 6.4, "alone": true, "a": [W_ + v(1.2, 1.6, 1.9), W_ + v(0, 1.6, 0)], "b": [W_ + v(.8, 1.65, 1.3), W_ + v(0, 1.65, 0)], "text": "‘Is anybody there?’ I said it like that. Like THAT. You wouldn’t have woken a mouse.\nAnd then I went outside, and I shouted, ‘ALL CLEAR.’ They heard THAT in the valley.", "look": NIGHT, "sound": "bell", "by": "Ser Caldor", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("wray", W_.x, W_.z, .2, "w_mourn", 1.08); f.glow(W_.x + .7, W_.z + .8, 1.8, "#ffd8a0", 1.8, 4.)}]]
	return ["", "", []]
static func meet(k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var big: float = {"corvin": 1.18, "isaura": 1.06, "wray": 1.14}[k]
	var L: Array = Ash.STAGE[k]
	var w: Dictionary = Ash.WHO[k]
	var M := middle(k)
	var o := [{"t": 4.5, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.45 * big)], "text": M[0], "look": L, "song": "boss1", "sound": "whisper", "by": w.name, "on": "him"}]
	o.append_array(M[2])
	o.append({"t": 3.6, "empty": true, "a": [at.call(4.2, .75, 1.6), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.68), at.call(6.4, 0, 1.72)], "text": M[1], "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())})
	o.append({"t": 4.2, "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.5 * big)], "b": [at.call(1.75, .32, 1.52 * big), at.call(0, 0, 1.6 * big)], "text": "“" + Ash.LINES[k].in + "”", "title": [w.name, w.title], "look": L, "sound": "heavy", "by": w.name, "on": "him"})
	return o
## A door that stands by itself, and a warm room behind it. It looks towards +z.
static func room() -> Node3D:
	var n := Node3D.new()
	var wood: Material = load("res://mat/timber.tres")
	for q in [[-1.0, 1.35, 2.9, .24], [1.0, 1.35, 2.9, .24]]:
		n.add_child(Game.I.shape(Quests.bx(q[3], q[2], .30), wood, Vector3(q[0], q[1], 0)))
	n.add_child(Game.I.shape(Quests.bx(2.5, .26, .30), wood, Vector3(0, 2.9, 0)))
	# only the inside is there: from behind it is just a frame with the evening in it
	for q in [[0., 1.45, -2.6, 2.2, 2.9, 0., 0., "plaster", "#e8b070"], [-1.09, 1.45, -1.3, 2.6, 2.9, 0., PI / 2., "plaster", "#d09858"], [1.09, 1.45, -1.3, 2.6, 2.9, 0., -PI / 2., "plaster", "#d09858"], [0., .05, -1.3, 2.2, 2.6, -PI / 2., 0., "wood", "#c08850"], [0., 2.84, -1.3, 2.2, 2.6, PI / 2., 0., "wood", "#7a4c2c"]]:
		var g := QuadMesh.new()
		g.size = Vector2(q[3], q[4])
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(q[8])
		m.albedo_texture = load("res://tex/%s_a.png" % q[7])
		m.uv1_scale = Vector3(1.2, 1.4, 1)
		var o := Game.I.shape(g, m, Vector3(q[0], q[1], q[2]))
		o.rotation = Vector3(q[5], q[6], 0)
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(o)
	for q in [[.45, .80, -1.75, 1.05, .06, .85, "#f8e4c0"], [.45, .72, -1.75, .98, .10, .78, "#8a5a34"], [.02, .36, -1.42, .08, .72, .08, "#6a4428"], [.88, .36, -1.42, .08, .72, .08, "#6a4428"], [.02, .36, -2.08, .08, .72, .08, "#5a3820"], [.88, .36, -2.08, .08, .72, .08, "#5a3820"], [.30, .85, -1.62, .24, .04, .24, "#7aa6e0"], [.30, .89, -1.62, .16, .05, .16, "#e8c080"], [.70, .85, -1.86, .24, .04, .24, "#7aa6e0"], [.70, .89, -1.86, .16, .05, .16, "#e8c080"], [.45, 2.05, -1.75, .30, .16, .30, "#4a3a30"], [.45, 1.92, -1.75, .16, .14, .16, "#fffbe0"], [.45, 2.46, -1.75, .02, .70, .02, "#4a3a30"], [-.60, 1.60, -2.57, .74, .86, .03, "#5a3a22"], [-.60, 1.60, -2.55, .62, .74, .03, "#ffeeb8"], [-.60, 1.60, -2.53, .04, .74, .03, "#5a3a22"], [-.60, 1.60, -2.53, .62, .04, .03, "#5a3a22"], [-.70, .42, -1.70, .42, .05, .42, "#8a5a34"], [-.70, .80, -1.90, .42, .70, .05, "#8a5a34"], [-.86, .20, -1.55, .05, .42, .05, "#6a4428"], [-.54, .20, -1.55, .05, .42, .05, "#6a4428"], [-.40, .06, -.95, 1.0, .02, .7, "#a04a3a"]]:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(q[6])
		var o := Game.I.shape(Quests.bx(q[3], q[4], q[5]), m, Vector3(q[0], q[1], q[2]))
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(o)
	return n
## The Unborn God for a film: how big it is, how high, and how far its arms reach.
static func god(f: Film, x: float, y: float, z: float, yaw := 0., s := 1.5, out := .1, shut := 0.) -> Actor:
	var a: Actor = f.put("unborn", x, z, yaw, "", s)
	for i in 14:
		Unborn.pose(a, out, shut, .1, {})
	a.position.y = Game.H(x, z) + y
	var e := Waste.eclipse(.62)
	e.position = a.position + Vector3(sin(yaw), 0, cos(yaw)) * .98 * s + Vector3.UP * .03
	e.rotation.y = yaw
	e.scale = Vector3.ONE * s
	Game.I.add_child(e)
	f.cast.append(e)
	if s > 1.:
		for i in 3:
			var r := Unborn.ring_(3.7 + 1.1 * i, i)
			r.position = a.position
			r.rotation = Vector3([1.25, .5, -.7][i], i * 1.3, [.2, -.5, .45][i])
			Game.I.add_child(r)
			f.cast.append(r)
	return a
## The gate, lit, for a film.
static func ring_gate(f: Film):
	var e := Waste.eclipse(5.7)
	e.position = Vector3(Waste.data.gate[0], Waste.data.gate[1], Waste.data.gate[2] + .2)
	Game.I.add_child(e)
	f.cast.append(e)
## The guardian: a box, nine days, a job, a question.
static func hollow() -> Array:
	var c := v(X, 0, -300)
	var B := v(X, 0, 62)
	return [
		{"t": 6.4, "alone": true, "a": [v(X + 2.0, 1.4, -266), v(X, 5, -296)], "b": [v(X + 1.0, 1.9, -272), v(X, 7, -318)], "text": "There was nothing after the terrace. No hill, no weather. Some stones had started to fall,\nand had thought better of it.", "look": HOLLOW, "song": "", "sound": "whisper", "by": "Kael", "do": func(f): f.walkers([me()], X, -266, -278, true)},
		{"t": 6.8, "alone": true, "a": [c + v(3.0, 1.5, 4.6), c + v(-.2, 1.5, 0)], "b": [c + v(2.2, 1.5, 3.7), c + v(-.2, 1.5, 0)], "text": "Before he ever stole a world, he tried to make one. He got as far as somebody to live in it.\nIt could think. It had no hands, and it had no name, and it cried.", "look": HOLLOW, "song": "waste", "by": "Kael", "do": func(f): f.clear(); Reel.architect(f, c + v(-1.1, 0, 0)); god(f, c.x + .7, 1.35, c.z + .5, -.2, .20, .5); f.glow(c.x + .8, c.z + 1.6, 1.8, "#ffb070", 2.6, 6.)},
		{"t": 6.4, "alone": true, "a": [c + v(-2.6, 1.0, 4.0), c + v(.4, .8, 0)], "b": [c + v(-1.9, 1.0, 3.2), c + v(.4, .8, 0)], "text": "It cried for nine days. ‘Have you tried picking it up?’ said an old woman. He laughed.\nHe put it down, and he shut the lid.", "look": HOLLOW, "sound": "heavy", "by": "Kael", "do": func(f): f.clear(); god(f, c.x + .5, .45, c.z, -.3, .18, .9); f.glow(c.x + .2, c.z + 1.2, 1., "#ffb070", 2.0, 4.)},
		{"t": 6.8, "alone": true, "a": [B + v(-4.8, 1.8, 6.6), B + v(.6, 1.6, 0)], "b": [B + v(-3.8, 1.8, 5.4), B + v(.6, 1.6, 0)], "text": "He gave it a door to mind. And it looked in at the people, to see what they wanted, and it made it.\nA lamp. A table. Every spoon. It thought that this was what you do.", "look": NIGHT, "song": "forest", "sound": "door", "by": "Kael", "do": func(f): f.clear(); var n := room(); n.position = v(B.x, Game.H(B.x, B.z), B.z); n.rotation.y = -.5; Game.I.add_child(n); f.cast.append(n); f.put("f17", B.x - 1.2, B.z + 1.6, 2.6, "w_stand", .66); f.put("x01", B.x - 2.0, B.z + 1.9, 2.6, "w_stand"); f.glow(B.x - .6, B.z + 1.4, 1.6, "#ffc070", 4., 7.)},
		{"t": 6.6, "alone": true, "a": [c + v(-4.4, 1.6, 9.5), c + v(0, 4.6, -2)], "b": [c + v(-3.2, 1.6, 8.0), c + v(0, 5., -2)], "text": "And every evening it watched them, through the wall, having their supper.\nAnd it tried to work out what they did with their arms.", "look": HOLLOW, "sound": "bell", "by": "Kael", "do": func(f): f.clear(); god(f, c.x, 5.2, c.z - 3., 0., 1.5, .7); f.glow(c.x, c.z + 2., 4., "#ffb070", 3.4, 12.)},
		{"t": 5.4, "alone": true, "a": [c + v(.8, 1.4, 9.4), c + v(0, 5.0, -3)], "b": [c + v(.2, 1.9, 5.8), c + v(0, 5.2, -3)], "text": "I was made before your sky.", "look": HOLLOW, "song": "", "sound": "roar", "by": "The Unborn God", "do": func(f): f.clear(); f.tag.g = god(f, c.x, 5.2, c.z - 4., 0., 1.5, .1); f.glow(c.x, c.z + 1., 4., "#ffb070", 4., 12.)}]
static func corvin() -> Array:
	var c := v(X + 4, 0, -100)
	return [
		{"t": 6.0, "alone": true, "a": [c + v(1.6, 1.2, 2.6), c + v(0, .9, 0)], "b": [c + v(1.0, 1.3, 1.8), c + v(0, 1., 0)], "text": "There was no gate. But I knelt down, where the bottom of it would have been,\nand I knocked. Three, and then two, and then one.", "look": DUSK, "song": "forest", "sound": "heavy", "do": func(f): f.put(me(), c.x, c.z, .4, "CrouchIdle", 1.075); f.glow(c.x + .7, c.z + .8, 1., "#ffd0a0", 1.8, 4.)},
		{"t": 6.2, "alone": true, "a": [c + v(2.0, 1.4, 3.0), c + v(0, 1.4, 0)], "b": [c + v(1.4, 1.5, 2.2), c + v(0, 1.5, 0)], "text": "…That’s HER. No, no, don’t tell me, that’s her. Listen to that. Three, two, one.\nIsn’t that the cleverest thing that you ever heard?", "look": DUSK, "sound": "gem", "by": "Corvin Ashe", "on": "d", "do": func(f): f.clear(); f.tag.d = f.put("corvin", c.x, c.z, .4, "w_stand", 1.12); f.ghost(f.tag.d)}]
static func isaura() -> Array:
	var c := v(X - 122, 0, 97)
	return [
		{"t": 6.4, "alone": true, "a": [c + v(1.6, 1.4, 2.4), c + v(0, 1.4, 0)], "b": [c + v(1.0, 1.5, 1.7), c + v(0, 1.5, 0)], "text": "I’ve let go of it. Look. That’s my hand. I’d forgotten that it was mine.\nWill you leave the shoes? They’ll want them. They’ll be cross if they can’t find their shoes.", "look": NIGHT, "song": "forest", "by": "Isaura Penn", "on": "d", "do": func(f): f.tag.d = f.put("isaura", c.x, c.z, .4, "w_stand", 1.05); f.ghost(f.tag.d)},
		{"t": 6.0, "alone": true, "a": [c + v(2.4, 1.6, 4.0), c + v(0, 1.2, -2)], "b": [c + v(1.8, 1.6, 3.2), c + v(0, 1.2, -2)], "text": "I shut the door. It was very light. And on the other side of it, just before the latch,\nsomebody stopped waving.", "look": NIGHT, "sound": "door", "do": func(f): f.clear(); f.put(me(), c.x + .3, c.z - .4, PI, "h_stand", 1.075, arm()); f.glow(c.x, c.z - 1., 1.4, "#ffc070", 2., 5.)}]
static func seals8() -> Array:
	var c := v(X, 0, -146)
	return [
		{"t": 6.6, "alone": true, "a": [c + v(3.0, 1.5, 4.6), c + v(0, 1.4, 0)], "b": [c + v(2.2, 1.5, 3.6), c + v(0, 1.5, 0)], "text": "I have looked under the table. You should always look under the table. There is no shadow there.\nHe can build a kitchen, Kael. He cannot build what the light does NOT do.", "look": DUSK, "song": "waste", "by": "Azrael", "on": "z", "do": func(f): f.tag.z = f.put("azrael", c.x + .6, c.z, .2, "w_talk", 1.); f.put(me(), c.x - .9, c.z + .3, 1.0, "h_stand", 1.075, arm()); f.glow(c.x, c.z + 1.6, 1.8, "#c8b0ff", 2.4, 7.)},
		{"t": 6.2, "alone": true, "a": [v(X + 98, 3.6, -100), v(X + 146, 5, -118)], "b": [v(X + 106, 3.2, -103), v(X + 146, 5, -118)], "text": "And in the east, in a house with nobody in it, there was a very small light.\nIt was the only one in that country that had a shadow.", "look": NIGHT, "sound": "gem", "do": func(f): f.clear(); f.glow(X + 156., -114., 1.6, "#ffd8a0", 5., 12.)}]
static func wray() -> Array:
	var c := v(X + 124, 0, -114)
	return [
		{"t": 6.8, "alone": true, "a": [c + v(-1.8, 1.4, 2.8), c + v(0, 1.5, 0)], "b": [c + v(-1.2, 1.5, 2.0), c + v(0, 1.6, 0)], "text": "Small feet. Coming down. …She walked straight past me. She walked out of the FRONT DOOR.\nShe must have thought that I was a suit of armour.", "look": NIGHT, "song": "forest", "by": "Ser Caldor", "on": "d", "do": func(f): f.tag.d = f.put("wray", c.x, c.z, -.5, "w_stand", 1.08); f.ghost(f.tag.d)},
		{"t": 6.4, "alone": true, "a": [v(X + 159.6, 1.5, -116.6), v(X + 158., .8, -121.)], "b": [v(X + 159.2, 1.4, -118.), v(X + 158., .8, -121.)], "text": "The last bed on the left was empty, and it had been made. She had left the night light on.\nIt was in the shape of a duck. I put it in my belt, next to the sword.", "look": NIGHT, "sound": "gem", "do": func(f): f.clear(); f.put(me(), X + 157.2, -118.9, 2.6, "CrouchIdle", 1.075); f.glow(X + 158.4, -120., 1.2, "#ffd8a0", 3., 5.)}]
static func gate8() -> Array:
	var c := v(X, 0, -312)
	return [
		{"t": 6.6, "alone": true, "a": [c + v(3.6, 1.4, 10), v(X, 5.2, -323)], "b": [c + v(2.6, 1.6, 7.6), v(X, 5.8, -323)], "text": "Green. White. Gold. Violet. Blue. Red. Ice. And the last, which is the colour of being looked at.\nOne after another they went into the stone, as if they had come home.", "look": HOLLOW, "song": "forest", "sound": "bell", "do": func(f): ring_gate(f); f.put(me(), c.x, c.z + 2., PI, "h_stand", 1.075, arm()); f.glow(c.x, c.z - 6., 6., "#ffa860", 5., 16.)},
		{"t": 7.0, "alone": true, "a": [v(X - 113, 1.9, 104), v(X - 121.4, 1.2, 97)], "b": [v(X - 114.6, 1.8, 103), v(X - 121.4, 1.2, 97)], "text": "And a long way behind me, in a field, a door opened the other way.\nTwo hundred and six people came out in their socks, and asked what time it was.", "look": DUSK, "sound": "door", "do": func(f): f.clear(); crowd_(f)}]
const ROW := ["x00", "x01", "x02", "x03", "x04", "x05", "x06", "x07", "f16", "f17", "varric", "tessa"]
## The end of the realm: what was left of it, the socks, three-two-one, the bow, the name, and what the eight stones were.
static func named() -> Array:
	var z := 52.
	var c := v(X, 0, -306)
	var W := [0., .05, .05, .15]
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 2.6, bow)
	return [
		{"t": 7.0, "alone": true, "a": [c + v(1.8, 1.4, 2.6), c + v(0, 1.2, 0)], "b": [c + v(1.2, 1.4, 1.9), c + v(0, 1.2, 0)], "text": "When all the dark had fallen off it, there was not much left. It was about so big.\nIt had got hold of my finger. It took eight tries.", "look": HOLLOW, "song": "title", "by": "Kael", "do": func(f): f.put(me(), c.x - .3, c.z, .5, "w_mourn", 1.075); god(f, c.x + .25, 1.30, c.z + .55, .5, .17, .9); f.glow(c.x + .5, c.z + 1.2, 1.4, "#ffb070", 2.4, 4.)},
		{"t": 6.4, "alone": true, "a": [v(X + 1.8, 1.8, 104.6), v(X - .2, 1.7, 101)], "b": [v(X + 1.3, 1.8, 103.7), v(X - .2, 1.75, 101)], "text": "Come in, come IN! It’s open! …No, she can’t get down. She’s asked. She can get down when she’s forty.\nThree, two, one! That’s my girl!", "look": W, "sound": "heavy", "by": "Corvin Ashe", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put("corvin", X - .3, 101., .5, "w_talk", 1.12); var p_: Actor = f.put("f17", X - .3, 100.86, .5, "CrouchIdle", .66); p_.position.y += 1.52},
		{"t": 6.8, "alone": true, "a": [v(X + 4.2, 3.0, z - 8.5), v(X, 1.2, z + 2)], "b": [v(X + 3., 4., z - 9.5), v(X, 1.2, z + 2)], "text": "In Lastlight they bowed, all four hundred, right down to the ash. And the small thing in my arms looked at them,\nand thought about it, and bowed as well. It did it upside down.", "look": W, "song": "title", "by": "Kael", "do": func(f): f.clear(); rows.call(f, .5); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075); god(f, X + .1, 1.35, z + 2.9, PI, .17, .7)},
		{"t": 6.8, "alone": true, "a": [v(X + 1.3, 1.1, z + 1.9), v(X - .1, .95, z)], "b": [v(X + 1.0, 1.1, z + 1.4), v(X - .1, 1.0, z)], "text": "What’s it called? …Doesn’t it HAVE one? Well, it can have one of mine. I’ve got two.\nI’m Posy Ann. It can have Ann.", "look": W, "by": "Posy Ann Marlowe", "on": "p", "do": func(f): f.clear(); f.tag.p = f.put("f16", X - .2, z, .5, "w_talk", .66); f.put("x07", X - 1.5, z - .9, .4, "w_stand"); f.put("varric", X + 1.0, z - 1.1, .1, "w_stand")},
		{"t": 6.8, "alone": true, "a": [v(X + 1.5, 1.5, z + 1.9), v(X, 1.35, z)], "b": [v(X + 1.1, 1.5, z + 1.4), v(X, 1.4, z)], "text": "There, now. THERE, now. …It doesn’t weigh anything at all. That’s it. You’ve got it. You hold on.\nThat’s all it is, my love. And we don’t let go first.", "look": W, "sound": "gem", "by": "Sister Elara", "on": "e", "do": func(f): f.clear(); f.tag.e = f.put("elara", X - .1, z, .45, "w_fold", 1.); god(f, X + .10, 1.24, z + .34, -2.4, .15, .9)},
		{"t": 7.2, "alone": true, "a": [v(X - 1.6, 1.4, -309.4), v(X + .1, 1.7, -314)], "b": [v(X - 1.2, 1.45, -310.4), v(X + .1, 1.75, -314)], "text": "Eight guardians. Eight stones. Eight places in the ring. I have been counting it all night.\nThey were never guarding a treasure, Kael. They were the lock. And we have carried him every key.", "look": HOLLOW, "song": "forest", "by": "Azrael", "on": "z", "do": func(f): f.clear(); ring_gate(f); f.tag.z = f.put("azrael", X + .7, -314., -.7, "w_talk", 1.); f.put(me(), X - .8, -313.6, .9, "h_stand", 1.075, arm()); f.glow(X, -311., 2., "#c8b0ff", 2.2, 7.)},
		{"t": 7.0, "alone": true, "a": [v(X + 1.2, 1.3, -309), v(X, 4.6, -322)], "b": [v(X + .5, 1.6, -312), v(X, 5.2, -323)], "text": "You took your time. I was beginning to think that you had found somewhere you liked.\nBring the others. Bring all eight. I have kept them a place at the table.", "look": [0., .8, .5, .9], "song": "", "sound": "whisper", "by": "Aurevon", "do": func(f): f.clear(); ring_gate(f); f.tag.a = shade_(f)},
		{"t": 5.0, "alone": true, "a": [v(X + .5, 1.6, -312), v(X, 5.2, -323)], "b": [v(X + .2, 1.8, -314), v(X, 6., -323)], "text": "", "look": [0., .9, .7, 1.], "title": ["The Architect of Exile", "Chapter 9 comes in a later update"], "sound": "heavy", "do": func(f): f.clear(); ring_gate(f)}]
static func crowd_(f: Film):
	var L := ["x01", "x04", "f16", "x05", "x00", "x03", "f17", "x06", "x07"]
	for i in L.size():
		f.put(L[i], X - 122. + [0., 1.4, 2.0, 3.1, -1.6, 4.0, -2.6, 2.4, -3.4][i], 96. + [0., 1.2, 2.6, 1.0, 1.7, 2.9, 2.8, 4.1, 3.6][i], 1.1 + .4 * sin(i * 2.), "w_stand" if i % 2 else "w_talk", .66 if L[i][0] == "f" else 1.)
static func shade_(f: Film) -> Actor:
	var a: Actor = f.put("lucan", X, -320.2, 0., "w_stand", 1.7)
	for q in a.mats:
		q.set_shader_parameter("tint", Color(.02, .02, .03))
	return a
