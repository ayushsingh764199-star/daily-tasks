class_name Homeward
## The last films: the step into nowhere, the calling of the eight, the man who could not let go, the ninth chair, and eight ways home.
const X := -16000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const SKY := [0., .12, .1, .2]
const DIM := [0., .35, .25, .5]
const HALL := [0., .9, .4, .6]
const MORN := [0., 0., .02, .06]
const DAY := [0., 0., 0., 0.]
const EVE := [0., .1, .1, .45]
const ALL := ["kael", "draven", "ragnar", "azrael", "seraphina", "lyra", "ravenna", "celestia"]
## One of the eight, with their own weapon.
static func one(f: Film, id: String, x: float, z: float, yaw: float, an := "w_stand", armed := true) -> Actor:
	var a: Actor = f.put(me() if id == "kael" else id, x, z, yaw, "h_stand" if id == "kael" and an == "w_stand" and armed else an, Heroes.size(id), arm() if id == "kael" and armed else "")
	if id != "kael" and armed:
		Heroes.arm(a, id, maxi(0, int(Game.S.weapon)))
	return a
static func him(f: Film, x: float, y: float, z: float, yaw := 0., s := 2.7, up := .2, low := 0.) -> Actor:
	var a: Actor = f.put("aurevon", x, z, yaw, "", s)
	a.position.y += y
	Aurevon.stand_(a, up, low)
	if s > 1.5:
		var e := Waste.eclipse(2.37 * s)
		e.position = a.position + v(-sin(yaw) * .96 * s, 4.04 * s, -cos(yaw) * .96 * s)
		e.rotation.y = yaw
		Game.I.add_child(e)
		f.cast.append(e)
		for i in 6:
			var m: MeshInstance3D = load("res://char/rosewin.scn").instantiate()
			var q := 1. if i < 3 else -1.
			var j := i % 3
			m.scale = Vector3.ONE * s * .9
			m.lod_bias = 3.
			m.position = a.position + v(q * [3.4, 4.2, 3.55][j], [5.25, 3.55, 2.0][j], [-.96, -.6, -.15][j]).rotated(Vector3.UP, yaw) * s
			m.rotation = v(0, yaw + (0. if q > 0. else PI) - q * .35, q * [.32, .06, -.22][j])
			Game.I.add_child(m)
			f.cast.append(m)
	return a
static func echo(f: Film, x: float, z: float, yaw: float, an := "w_stand") -> Actor:
	var a: Actor = f.put("witness", x, z, yaw, an)
	Exile.pale(a)
	return a
static func ring(f: Film, x: float, z: float, yaw: float, c: String):
	var n := Exile.ring_(c, 1.9)
	n.position = v(x, Game.H(x, z) + 2.05, z)
	n.rotation.y = yaw
	Game.I.add_child(n)
	f.cast.append(n)
	f.glow(x + sin(yaw) * 1.5, z + cos(yaw) * 1.5, 2., c, 3.4, 8.)
static func arrive() -> Array:
	return [
		{"t": 6.0, "alone": true, "a": [v(X + 1.8, 1.4, 173), v(X, 1.3, 182)], "b": [v(X + 1.3, 1.6, 170), v(X, 1.3, 179)], "text": "There was one step, and then there was no more country to take the next one in.\nI had thought that it would look like a fortress.", "look": SKY, "song": "", "sound": "whisper", "by": "Kael", "do": func(f): f.walkers([me()], X, 185, 175, true)},
		{"t": 6.8, "alone": true, "a": [v(X + 34, 24, 168), v(X - 8, 6, 60)], "b": [v(X + 22, 19, 148), v(X - 4, 5, 50)], "text": "It looked like a cupboard. Somebody had kept a bit of everything. Half a church.\nThe end of a street. A piece of a garden, with the gate still on it.", "look": SKY, "song": "exile", "by": "Kael", "do": func(f): f.clear()},
		{"t": 6.6, "alone": true, "a": [v(X + 12.2, 1.9, 61.), v(X + 17.5, 1.0, 56)], "b": [v(X + 13.4, 1.7, 59.4), v(X + 17.6, 1.0, 55.4)], "text": "And there was a table. It had been laid for supper, very carefully, by somebody\nwho had never been asked to. Eight chairs, and then one more.", "look": SKY, "by": "Kael", "do": func(f): f.clear(); f.glow(X + 17.5, 56., 2., "#ffc880", 2.6, 7.)},
		{"t": 4.6, "alone": true, "a": [v(X + 6, 13, 20), v(X, 10, -120)], "b": [v(X + 2, 15, 6), v(X, 14, -160)], "text": "", "look": SKY, "title": ["Sovereign’s Exile", "Recommended level 66 and up"], "sound": "bell", "do": func(f): f.clear()}]
## All eight in the circle. Each comes through the ring of the realm that they know best.
static func gather() -> Array:
	var c := v(X, 0, 58)
	var spot := func(i: int, r := 4.9) -> Vector3: return c + v(sin(i * TAU / 8. + PI / 8.) * r, 0, cos(i * TAU / 8. + PI / 8.) * r)
	var all := func(f: Film):
		for i in 8:
			var p: Vector3 = spot.call(i)
			f.tag[ALL[i]] = one(f, ALL[i], p.x, p.z, atan2(c.x - p.x, c.z - p.z))
	var two := func(f: Film, a: String, b: String): # two of them, close, looking at each other a little
		f.clear()
		f.tag[a] = one(f, a, c.x - .62, c.z, .55, "w_talk")
		f.tag[b] = one(f, b, c.x + .72, c.z - .35, -.35)
		f.glow(c.x, c.z + 1.8, 1.9, "#ffe0b0", 2.0, 6.)
	return [
		{"t": 6.2, "alone": true, "a": [c + v(3.0, 1.4, 6.2), c + v(0, 1.4, 0)], "b": [c + v(2.0, 1.5, 4.6), c + v(0, 1.5, 0)], "text": "I had meant to do this by myself. I always do.\nThen I thought of a man who kept a gate shut, and I stood in the circle, and I called them.", "look": SKY, "song": "", "by": "Kael", "do": func(f): f.put(me(), c.x, c.z, .3, "h_stand", 1.075, arm())},
		{"t": 6.0, "alone": true, "a": [c + v(8.5, 4.6, 11), c + v(0, 1.2, 0)], "b": [c + v(6.0, 5.4, 10), c + v(0, 1.2, 0)], "text": "And they came. All seven, all at once, as if they had been standing behind a door\nwith their coats on.", "look": SKY, "song": "homeward", "sound": "ward", "by": "Kael", "do": func(f): f.clear(); all.call(f); for i in 8: (func(): var p: Vector3 = spot.call(i, 8.2); ring(f, p.x, p.z, atan2(c.x - p.x, c.z - p.z), Lands.GLOW[i])).call()},
		{"t": 5.6, "alone": true, "a": [c + v(.8, 1.6, 2.6), c + v(0, 1.45, 0)], "b": [c + v(.45, 1.6, 2.1), c + v(0, 1.5, 0)], "text": "You stood in a circle, and you did a SPELL? Lad. You could just have shouted.\nI’d have heard you. I’d have heard you through a MOUNTAIN.", "look": SKY, "by": "Ragnar", "on": "ragnar", "do": func(f): two.call(f, "ragnar", "lyra")},
		{"t": 5.6, "alone": true, "a": [c + v(-.7, 1.6, 2.5), c + v(0, 1.5, 0)], "b": [c + v(-.45, 1.6, 2.0), c + v(0, 1.5, 0)], "text": "I was standing near the door. It’s a habit. Somebody wrote it down once.\nBut I came IN, you’ll notice.", "look": SKY, "by": "Draven", "on": "draven", "do": func(f): two.call(f, "draven", "seraphina")},
		{"t": 6.0, "alone": true, "a": [v(X + 14.6, 1.6, 59.4), v(X + 17., 1.1, 56.4)], "b": [v(X + 15.0, 1.5, 58.8), v(X + 17., 1.2, 56.4)], "text": "Our names are under these chairs. I know his handwriting by now, and that is not his hand.\nHe never in his life pressed so hard with a pencil.", "look": SKY, "song": "exile", "by": "Azrael", "on": "azrael", "do": func(f): f.clear(); f.tag.azrael = one(f, "azrael", X + 16.0, 56.6, .9, "CrouchIdle", false); one(f, "celestia", X + 15.7, 54.8, 1.1, "w_stand", false); f.glow(X + 15.2, 58., 1.4, "#ffc880", 2.4, 6.)},
		{"t": 7.2, "alone": true, "a": [v(X - 2.4, 1.5, 39.6), v(X - 3.2, 1.4, 36.6)], "b": [v(X - 2.7, 1.5, 38.8), v(X - 3.2, 1.45, 36.6)], "text": "He wrote eight locks. So when he wasn’t looking I took his pencil, and I wrote eight names.\nI didn’t know who you’d be. I only knew what you’d be LIKE.", "look": SKY, "by": "The Echo", "on": "e", "do": func(f): f.clear(); f.tag.e = echo(f, X - 3.2, 36.6, .3, "w_talk")},
		{"t": 6.0, "alone": true, "a": [c + v(-1.0, 1.55, 2.4), c + v(0, 1.45, 0)], "b": [c + v(-.7, 1.55, 1.9), c + v(0, 1.5, 0)], "text": "Then hear me. None of us leaves if the others cannot. Not one.\nI have saved a town and lost a sister. I do not do that sum again.", "look": SKY, "song": "homeward", "by": "Seraphina", "on": "seraphina", "do": func(f): two.call(f, "seraphina", "ravenna")},
		{"t": 6.2, "alone": true, "a": [c + v(-9, 3.0, 12), c + v(0, 1.4, -2)], "b": [c + v(-6.5, 3.6, 13), c + v(0, 1.4, -2)], "text": "And through the rings behind us stood everybody else. Maeve, and Brann, and Orin.\nEirik was waving. He had been told to do it quietly.", "look": SKY, "by": "Kael", "do": func(f): f.clear(); all.call(f); crowd(f, c, 9.6)},
		{"t": 6.0, "alone": true, "a": [c + v(1.0, 1.6, 2.5), c + v(0, 1.5, 0)], "b": [c + v(.7, 1.6, 2.0), c + v(0, 1.55, 0)], "text": "Somebody say something cheerful. …All right, I will. Why did the stone go to school?\n…I don’t KNOW why. I never heard the end.", "look": SKY, "by": "Ragnar", "on": "ragnar", "do": func(f): two.call(f, "ragnar", "celestia")}]
const FOLKS := ["rowan", "mara", "maeve", "ren", "brann", "sena", "orin", "nell", "nadira", "farid", "mirela", "halen", "eirik", "inga", "elara", "varric"]
static func crowd(f: Film, c: Vector3, r: float, an := ""):
	for i in FOLKS.size():
		var w := PI + (i - 7.5) * .19
		var q := r + .9 * (i % 2)
		f.put(FOLKS[i], c.x + sin(w) * q, c.z + cos(w) * q, w + PI, an if an != "" else "w_talk" if i % 3 == 0 else "w_stand")
## Who he was. In the film before the fight.
static func throne() -> Array:
	var c := v(X, 0, -300)
	var B := v(X, 0, 62)
	return [
		{"t": 6.6, "alone": true, "a": [c + v(-3.0, 1.5, 6.4), c + v(0, 1.6, 0)], "b": [c + v(-2.0, 1.6, 5.0), c + v(0, 1.7, 0)], "text": "He was an architect. He drew houses, and then bridges. He was so good at it\nthat in the end they let him draw worlds.", "look": HALL, "song": "", "sound": "whisper", "by": "Kael", "do": func(f): him(f, c.x, 0., c.z, .2, .47, .35, .0); f.glow(c.x + 1., c.z + 2.4, 2., "#ffe0b0", 3., 8.)},
		{"t": 6.8, "alone": true, "a": [v(X + 6, 12, 30), v(X - 60, 12, -20)], "b": [v(X + 2, 13, 26), v(X - 66, 13, -24)], "text": "And one after another he watched them stop. A sun went out. A sea dried up.\nHe could draw anything, except a way to make it stay.", "look": HALL, "song": "exile", "sound": "bell", "by": "Kael", "do": func(f): f.clear()},
		{"t": 6.4, "alone": true, "a": [B + v(2.6, 1.5, 4.4), B + v(0, 1.45, 0)], "b": [B + v(1.9, 1.5, 3.5), B + v(0, 1.5, 0)], "text": "The last one was his own. There was time to save one thing.\nHe took the old woman who had taught him how to lay a table.", "look": DIM, "by": "Kael", "do": func(f): f.clear(); him(f, B.x - .8, 0., B.z - .2, .7, .47, .1, .35); echo(f, B.x + .55, B.z + .2, -.7, "w_stand"); f.glow(B.x + .2, B.z + 1.6, 1.8, "#ffd8a0", 2.4, 6.)},
		{"t": 7.0, "alone": true, "a": [B + v(1.0, 1.5, 2.7), B + v(.2, 1.45, 0)], "b": [B + v(.7, 1.5, 2.0), B + v(.2, 1.5, 0)], "text": "I said, ‘Let me go, love. I’ve had a lovely time.’ And he said, ‘No.’\nHe said it so kindly. He has been saying it ever since.", "look": DIM, "by": "The Echo", "on": "e", "do": func(f): f.clear(); f.tag.e = echo(f, B.x + .2, B.z, .3, "w_talk"); f.glow(B.x + .8, B.z + 1.6, 1.8, "#ffd8a0", 2.0, 5.)},
		{"t": 6.4, "alone": true, "a": [v(X, 1.3, -266), v(X, 2.0, -290)], "b": [v(X, 1.8, -272), v(X, 5.0, -312)], "text": "We went up together. Eight of us, side by side, because the bridge was wide enough.\nHe had laid nine places. None of us had asked him why.", "look": HALL, "song": "homeward", "by": "Kael", "do": func(f): f.clear(); for i in 8: (func(): var a := one(f, ALL[i], X + (i - 3.5) * 1.25, -277. - .5 * absf(i - 3.5), PI, "HeavyWalking" if i == 0 else "LightWalking"); f.movers.append([a, a.position.z - 9.])).call()},
		{"t": 5.6, "alone": true, "a": [v(X + 1.5, 1.4, -297), v(X, 9., -317)], "b": [v(X + .5, 1.7, -301), v(X, 10.4, -317)], "text": "There you are. You are a little late.\nDo sit down.", "look": HALL, "song": "", "sound": "heavy", "by": "Aurevon", "on": "a", "do": func(f): f.clear(); f.tag.a = him(f, X, .3, -317.5, 0., 2.7, .3); f.glow(X, -310., 7., "#ffd8a0", 5., 18.)}]
## Straight after the last blow. Nobody cheers.
static func chair() -> Array:
	var c := v(X, 0, -306)
	var T := v(X + 17.5, 0, 56)
	var stand_ := func(f: Film): for i in 8: (func(): var w := (i - 3.5) * .28; one(f, ALL[i], c.x + sin(w) * 6.5, c.z + cos(w) * 6.2, w + PI)).call()
	return [
		{"t": 6.0, "alone": true, "a": [c + v(5.4, 3.0, 9.6), c + v(0, 1.0, 1)], "b": [c + v(4.2, 2.6, 8.2), c + v(0, 1.0, 1)], "text": "Nobody cheered. When the great robe had finished falling,\nthere was a man in it. He was about my height.", "look": HALL, "song": "", "by": "Kael", "do": func(f): stand_.call(f); him(f, c.x, -.45, c.z, .1, .47, -.2, .9); f.glow(c.x, c.z + 2., 1.8, "#ffe0b0", 2.6, 8.)},
		{"t": 6.6, "alone": true, "a": [c + v(-1.2, 1.1, 2.4), c + v(0, 1.0, 0)], "b": [c + v(-.8, 1.1, 1.8), c + v(0, 1.05, 0)], "text": "I had them. I had every single one. I knew all of their birthdays.\nAnd now I can’t hear them. Where do they GO?", "look": HALL, "song": "exile", "by": "Aurevon", "on": "a", "do": func(f): f.clear(); f.tag.a = him(f, c.x, -.45, c.z, -.3, .47, -.2, .8); f.glow(c.x - .6, c.z + 1.6, 1.4, "#ffe0b0", 2.4, 5.)},
		{"t": 6.8, "alone": true, "a": [c + v(2.6, 1.4, 3.0), c + v(.3, 1.2, 0)], "b": [c + v(2.0, 1.4, 2.5), c + v(.3, 1.25, 0)], "text": "Home, love. They go home. Come on, up you get, you’ll catch cold.\nCome and sit down. You’ve been standing up since the beginning.", "look": HALL, "sound": "gem", "by": "The Echo", "on": "e", "do": func(f): f.clear(); him(f, c.x - .3, -.45, c.z, .5, .47, -.2, .7); f.tag.e = echo(f, c.x + .8, c.z + .25, -1.2, "w_talk"); f.glow(c.x + .6, c.z + 1.6, 1.8, "#ffe8c0", 2.6, 6.)},
		{"t": 6.8, "alone": true, "a": [T + v(-3.6, 1.9, -7.2), T + v(1.0, 1.0, -3.0)], "b": [T + v(-2.8, 1.8, -6.6), T + v(1.0, 1.05, -3.0)], "text": "There was a ninth chair, and there was no name under it. He had laid that place himself,\nevery evening, and never once wondered who it was for.", "look": DIM, "song": "homeward", "by": "Kael", "do": func(f): f.clear(); him(f, T.x + 1.34, -.62, T.z - 3.66, -.35, .47, -.3, .35); echo(f, T.x + 2.3, T.z - 3.9, -.9); f.glow(T.x + .6, T.z - 3., 1.7, "#ffc880", 2.8, 6.)},
		{"t": 6.6, "alone": true, "a": [T + v(.2, 1.4, -1.3), T + v(1.4, 1.1, -3.6)], "b": [T + v(.4, 1.4, -1.8), T + v(1.4, 1.15, -3.6)], "text": "You have your supper. And then it’s over. That’s how you can tell that it was supper,\nand not just sitting in a room.", "look": DIM, "by": "The Echo", "on": "e", "do": func(f): f.clear(); him(f, T.x + 1.34, -.62, T.z - 3.66, -.35, .47, -.3, .45); f.tag.e = echo(f, T.x + 2.2, T.z - 3.4, -1.0, "w_talk"); f.glow(T.x + .8, T.z - 2.4, 1.7, "#ffc880", 2.8, 6.)},
		{"t": 7.0, "alone": true, "a": [v(X + 3.6, 1.7, 92), v(X, 1.2, 101)], "b": [v(X + 3.0, 1.9, 91), v(X, 1.3, 106)], "text": "When I looked again there was only a mask on a chair, and somebody had washed the plates.\nAnd on the road there were two people. He was carrying her basket.", "look": MORN, "sound": "ward", "by": "Kael", "do": func(f): f.clear(); f.ghost(f.put("f04", X - .5, 97., 0., "LightWalking")); echo(f, X + .5, 97., 0., "LightWalking"); f.movers.append([f.cast[0], 112., 1.0]); f.movers.append([f.cast[1], 112., 1.0]); f.glow(X, 108., 2., "#ffe8c0", 4., 12.)}]
# --- eight ways home ---
## What each of them says at the ring, and what is on the other side: [last words, [who speaks, the words, the light, what is seen]]
static func bye(id: String) -> String:
	return {"kael": "I do not know how to do this part. …Thank you. That is all of it. Thank you.",
		"draven": "I’m not good at staying. So I’ll be good at coming back. Leave the door, will you? Just a crack.",
		"ragnar": "If any of you is ever stuck under anything. ANYTHING. You knock on it. I’ll hear.",
		"azrael": "I had a speech. It had nine points, and a diagram. …I shall miss you. That was the diagram.",
		"seraphina": "I was told once that a guard does not have friends. I should like to go home, and argue.",
		"lyra": "Listen. …No, listen! Can you hear that? It’s coming through the ring. That’s a WREN!",
		"ravenna": "I have carried a great many names. Yours are the first that I ever carried alive. Do keep it that way.",
		"celestia": "Eat something green. Sleep. And if you have a bad dream, it’s YOURS, and you’re to have it properly."}[id]
## A place in front of the door of a house in Hearthcross: f metres out, s metres to the side.
static func step_(i: int, f: float, s := 0., y := 0.) -> Vector3:
	var h: Array = Game.life.homes[i]
	return Vector3(h[0].x + sin(h[1]) * f + cos(h[1]) * s, y, h[0].z + cos(h[1]) * f - sin(h[1]) * s)
const DOORS := {"ragnar": 4, "azrael": 2, "seraphina": 7, "celestia": 5}
static func home(id: String) -> Dictionary:
	var i: int = DOORS.get(id, 0)
	var w: float = Game.life.homes[i][1]
	var A := func(f: Film, a: Actor, x: float, z: float, yaw: float) -> Actor: # someone at the door: out, to the side, turned
		var p := step_(i, x, z)
		a.position = Vector3(p.x, Game.H(p.x, p.z), p.z)
		a.rotation.y = w + yaw
		return a
	match id:
		"kael": return {"t": 7.4, "a": [v(-12.6, 1.7, -52.4), v(-14.0, .9, -55)], "b": [v(-13.1, 1.7, -53.0), v(-14.0, .95, -55)], "text": "There is a stone outside the gate that I did not shut. I put half of an old sword beside it.\nThen somebody called me in for breakfast. I went. I kept my helmet on.", "look": MORN, "by": "Kael", "do": func(f): f.clear(); f.graves(5, v(-11.6, 0, -55.6)); f.put(me(), -14.2, -54.2, 2.9, "CrouchIdle", 1.075); f.glow(-13.2, -53., 1.6, "#ffd8a0", 1.8, 5.)}
		"draven": return {"t": 7.4, "a": [v(4.4, 1.5, 21.6), v(1.4, 1.4, 17.6)], "b": [v(3.6, 1.5, 20.6), v(1.4, 1.45, 17.6)], "text": "I gave them the real book. Every village, and every name in it. It was broad daylight. I used the front door.\nAnd a woman in the street stopped, and put down her bag, and said: ‘…Draven?’", "look": DAY, "by": "Draven", "on": "d", "do": func(f): f.clear(); f.tag.d = one(f, "draven", 1.0, 17.9, .9, "w_stand", false); f.put("f03", 2.5, 18.7, -2.1, "w_talk"); f.put("f06", -2.6, 15.6, .6, "w_stand")}
		"ragnar": return {"t": 7.6, "a": [step_(i, 3.9, 1.3, 1.5), step_(i, .9, 0., 1.05)], "b": [step_(i, 3.2, 1.0, 1.5), step_(i, .9, 0., 1.1)], "text": "Rag? RAG! You’re IN here! …It’s because it wanted to be a little BOULDER!\nA little BOULDER, Rag! …Why are you crying? It’s a GOOD one!", "look": DAY, "by": "Tam", "on": "k", "do": func(f): f.clear(); A.call(f, one(f, "ragnar", 0., 0., 0., "CrouchIdle", false), 1.0, -.45, 1.2); f.tag.k = A.call(f, f.put("f17", 0., 0., 0., "w_talk", .72), 1.25, .55, -1.5); A.call(f, f.put("brann", 0., 0., 0., "w_stand"), .7, 1.7, -.5)}
		"azrael": return {"t": 7.6, "a": [step_(i, 3.9, 1.3, 1.5), step_(i, .9, 0., 1.05)], "b": [step_(i, 3.2, 1.0, 1.5), step_(i, .9, 0., 1.1)], "text": "I shut the last door that I ever built, and I took out the pages, and I lit the stove with them. Then I went\nto look for her the ordinary way. With a coat, and sandwiches. There were small wet footprints on the step.", "look": EVE, "by": "Azrael", "on": "z", "do": func(f): f.clear(); f.tag.z = A.call(f, one(f, "azrael", 0., 0., 0., "CrouchIdle", false), 1.1, .1, .5); f.glow(step_(i, 1.4, .9).x, step_(i, 1.4, .9).z, 1.7, "#ffc070", 3.0, 7.)}
		"seraphina": return {"t": 7.4, "a": [step_(i, 3.9, 1.3, 1.5), step_(i, .9, 0., 1.05)], "b": [step_(i, 3.2, 1.0, 1.5), step_(i, .9, 0., 1.1)], "text": "I gave back the crown’s badge. They asked me what I would be, without it. I built a house by the river, on\nthe high side. There is a lamp in the window. It is for anybody. Her name is on the door.", "look": EVE, "by": "Seraphina", "on": "s", "do": func(f): f.clear(); f.tag.s = A.call(f, one(f, "seraphina", 0., 0., 0., "w_stand", false), .9, -.3, .3); A.call(f, f.put("f18", 0., 0., 0., "w_stand", .64), 1.3, .6, -.9); f.glow(step_(i, 1.5, .9).x, step_(i, 1.5, .9).z, 1.9, "#ffc880", 3.0, 7.)}
		"lyra": return {"t": 7.4, "a": [v(61.0, 1.7, 64.6), v(58.9, .9, 62)], "b": [v(60.5, 1.7, 64.0), v(58.9, .95, 62)], "text": "There were birds. So MANY. You couldn’t hear yourself think. I sat down in the wet grass and I howled.\nAnd something cold and damp pushed its nose into my ear, to see if I was coming.", "look": MORN, "by": "Lyra", "on": "l", "do": func(f): f.clear(); f.tag.l = one(f, "lyra", 58.5, 62.3, .9, "CrouchIdle", false); f.put("deer", 59.8, 62.0, -1.5, "", .8); f.put("deer", 55.6, 58.8, .8, "", 1.); f.put("deer", 62.9, 57.9, -.4, "", 1.)}
		"ravenna": return {"t": 7.6, "a": [v(-34.0, 1.6, -94.0), v(-35.8, 1.0, -97)], "b": [v(-34.4, 1.6, -94.6), v(-35.8, 1.05, -97)], "text": "I read them out, all night. Every one. And each of them said ‘here’, and went.\nThen I said the smallest one. And nobody went, for a while. We just sat there. And then I put on my coat.", "look": DIM, "by": "Ravenna", "on": "r", "do": func(f): f.clear(); f.graves(7, v(-34.2, 0, -98.4)); f.tag.r = one(f, "ravenna", -36.2, -97.0, .6, "CrouchIdle", false); f.ghost(f.put("f17", -35.3, -96.4, -2.2, "w_stand", .58)); f.host(6, v(-37, 0, -101)); f.candles(-36., -97.)}
	return {"t": 7.6, "a": [step_(i, 3.9, 1.3, 1.5), step_(i, .9, 0., 1.05)], "b": [step_(i, 3.2, 1.0, 1.5), step_(i, .9, 0., 1.1)], "text": "There were forty people at the door, and I had my sleeves up. And a girl took the bowl out of my hands, and said:\n‘We can manage till lunch, doctor. Go and lie down.’ And I did. I slept for NINE HOURS.", "look": DAY, "by": "Celestia", "on": "c", "do": func(f): f.clear(); f.tag.c = A.call(f, one(f, "celestia", 0., 0., 0., "w_mourn", false), .9, -.3, .4); A.call(f, f.put("f07", 0., 0., 0., "w_talk"), 1.15, .55, -1.2); A.call(f, f.put("f08", 0., 0., 0., "w_stand"), 1.5, -1.6, 1.2); A.call(f, f.put("f01", 0., 0., 0., "w_stand"), .9, 1.8, -1.2)}
## The one that the player was goes last, and looks back.
static func order_() -> Array:
	var l := ALL.duplicate()
	l.erase("kael")
	l.append("kael")
	l.erase(Heroes.mine())
	l.append(Heroes.mine())
	return l
static func home9() -> Array:
	var c := v(X, 0, -300)
	var o := [
		{"t": 6.0, "alone": true, "a": [c + v(9, 4.0, 15), c + v(0, 1.8, -4)], "b": [c + v(6.5, 5.2, 13), c + v(0, 1.8, -4)], "text": "The stones came down out of the gate, one after another, and each of them turned into a way home.\nThey were all open. Nobody wanted to go first.", "look": MORN, "song": "homeward", "sound": "ward", "by": "Kael", "do": func(f): for i in 8: (func(): var w := i * TAU / 8. + PI / 8.; ring(f, c.x + sin(w) * 12., c.z + cos(w) * 12., w + PI, Lands.GLOW[i]); one(f, ALL[i], c.x + sin(w) * 3.4, c.z + cos(w) * 3.4, w + PI, "w_stand", false)).call()},
		{"t": 5.6, "alone": true, "a": [c + v(1.7, 1.6, 2.5), c + v(0, 1.4, 0)], "b": [c + v(1.3, 1.6, 2.0), c + v(0, 1.45, 0)], "text": "Oh, for… Come HERE. No. All of you. ALL of you. Mind the elbows.\nKael, that means YOU.", "look": MORN, "by": "Ragnar", "on": "r", "do": func(f): f.clear(); f.tag.r = one(f, "ragnar", c.x - .30, c.z, 1.35, "w_hug", false); one(f, "lyra", c.x + .30, c.z + .08, -1.75, "w_held", false); one(f, "azrael", c.x + 1.7, c.z - .9, -1.0, "w_stand", false); f.glow(c.x + 1., c.z + 2.4, 2.2, "#ffe8d0", 3.4, 7.)},
		{"t": 6.0, "alone": true, "a": [c + v(-2.4, 1.6, 3.2), c + v(0, 1.4, 0)], "b": [c + v(-1.8, 1.6, 2.6), c + v(0, 1.45, 0)], "text": "I washed the dead for thirty years. They don’t hug BACK, you know.\n…Oh. Oh, that’s quite different. Don’t stop.", "look": MORN, "by": "Ravenna", "on": "v", "do": func(f): f.clear(); f.tag.v = one(f, "ravenna", c.x - .27, c.z, 1.40, "w_held", false); one(f, "celestia", c.x + .27, c.z + .06, -1.70, "w_hug", false); one(f, "seraphina", c.x - 2.1, c.z - 1.3, 1.0, "w_hug", false); one(f, "draven", c.x - 1.52, c.z - 1.16, -2.1, "w_held", false); f.glow(c.x - 1.2, c.z + 2.4, 2.2, "#ffe8d0", 3.4, 7.)},
		{"t": 7.4, "alone": true, "a": [c + v(3.8, 2.6, 4.6), c + v(0, 1.2, 0)], "b": [c + v(2.2, 3.6, 4.4), c + v(0, 1.2, 0)], "text": "It had been a long time. It takes you a moment to remember what you do with your arms.\nIt does not matter which one goes on top.", "look": MORN, "sound": "gem", "by": "Kael", "do": func(f): f.clear(); for i in 8: (func(): var w := i * TAU / 8.; one(f, ALL[i], c.x + sin(w) * .78, c.z + cos(w) * .78, w + PI, "w_hug" if i % 2 else "w_held", false)).call(); f.glow(c.x + 1.2, c.z + 1.8, 3.6, "#ffe8c0", 5., 8.)}]
	var L := order_()
	for k in L.size():
		var id: String = L[k]
		var i := ALL.find(id)
		var last: bool = k == L.size() - 1
		o.append({"t": 5.4, "alone": true, "a": [c + v(1.9, 1.6, 3.4), c + v(0, 1.45, 0)], "b": [c + v(1.3, 1.6, 2.6), c + v(0, 1.5, 0)], "text": bye(id), "look": MORN, "sound": "ward" if k % 2 else "gem", "by": Heroes.name_(id), "on": "h", "do": func(f): f.clear(); ring(f, c.x - .5, c.z - 2.2, .15, Lands.GLOW[i]); f.tag.h = one(f, id, c.x, c.z, .35, "w_talk" if not last else "w_stand", false); f.glow(c.x + 1.3, c.z + 2.2, 2.1, "#ffe8d0", 3.2, 6.)})
		var q := home(id)
		q.alone = true
		if last:
			o.append({"t": 5.6, "alone": true, "a": [c + v(1.2, 1.5, -1.0), c + v(-.2, 1.4, 9)], "b": [c + v(1.0, 1.6, -2.4), c + v(-.2, 1.4, 9)], "text": "I looked back. You are not supposed to. There was an empty terrace, and a table with nine chairs,\nand all of the lamps were still on. I left them on.", "look": MORN, "song": "", "by": Heroes.name_(id), "do": func(f): f.clear(); one(f, id, c.x - .2, c.z + 2., 0., "w_stand", false); ring(f, c.x - .2, c.z + 6., PI, Lands.GLOW[i])})
			q.song = "h_" + id # with the music of the one you were
		o.append(q)
	var W := MORN
	var z := 8.
	o.append_array([
		{"t": 6.6, "alone": true, "a": [v(5.6, 4.6, z + 13), v(0, 1.4, z)], "b": [v(3.6, 5.6, z + 14), v(0, 1.4, z - 2)], "text": "In Hearthcross the sun came up. It had been doing that for a while.\nBut that morning everybody got out of bed to look at it.", "look": W, "song": "homeward", "sound": "bell", "by": "Story", "do": func(f): f.clear(); Epilogue.rows(f, ["f00", "f01", "f02", "f03", "f04", "f05", "f06", "f07", "f17", "f18", "f08", "f09", "f10", "f11"], 0., z - 4., 1.1, 1.9)},
		{"t": 6.4, "alone": true, "a": [v(3.0, 1.7, z + 4.4), v(0, 1.4, z)], "b": [v(2.2, 1.7, z + 3.6), v(0, 1.45, z)], "text": "There’s soup on! There’s soup on for… Oh. Is it only you? …No. No, listen.\nThat’s SEVEN people wiping their FEET!", "look": W, "by": "Rowan", "on": "r", "do": func(f): f.clear(); f.tag.r = f.put("rowan", -.2, z, .4, "w_talk"); f.put("mara", 1.0, z - .9, -.2, "w_stand"); f.put("f17", -1.2, z + .3, 1.0, "w_stand", .66)},
		{"t": 6.0, "alone": true, "a": [v(8, 14, 34), v(0, 5, -10)], "b": [v(4, 20, 44), v(0, 7, -20)], "text": "", "look": W, "title": ["The Exiled Realms", "Eight came in. Everybody went home."], "sound": "ward", "do": func(f): f.clear()}])
	return o
