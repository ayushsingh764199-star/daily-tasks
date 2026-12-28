class_name Cinder
## The films of the Lava Caldera: the smoke pass, the three villains' own stories, the night of the forty-one, and the evening of the names.
const X := -4000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., .1, 0.]
const DUSK := [0., .2, .15, .4]
const NIGHT := [0., .5, .2, .85]
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 5., "alone": true, "a": [p + v(3.6, 1.2, -7), p + v(0, 1.6, 4)], "b": [p + v(2.4, 1.7, -9), p + v(0, 1.8, 0)], "text": "On the other side of the ridge the snow was grey.\nThen I saw that it wasn’t snow.", "look": DAY, "song": "forest", "do": func(f): f.walkers([me()], X, 178, 168, true)},
		{"t": 6., "alone": true, "a": [v(X + 30, 16, 6), v(X, 1, -44)], "b": [v(X + 22, 12, -4), v(X - 6, 1, -60)], "text": "The mountain had been bleeding for twenty years.\nPeople had built a town next to the wound.", "look": DAY, "do": func(f): f.clear()},
		{"t": 5.6, "alone": true, "a": [v(X + 3.0, 1.5, 52), v(X - 1.2, 1.3, 46)], "b": [v(X + 1.8, 1.6, 50), v(X - 1.0, 1.4, 46)], "text": "‘Good morning,’ said a man to his wife.\n‘I’m so sorry. Have we met?’", "look": DAY, "sound": "bell", "do": func(f): f.put("e04", X - 1.5, 46., PI / 2, "w_talk"); f.put("e05", X - .4, 46., -PI / 2, "w_stand")},
		{"t": 5.6, "alone": true, "a": [v(X + 10, 5, -240), v(X, 9, -300)], "b": [v(X + 5, 6.5, -246), v(X, 11, -300)], "text": "And over all of it stood the thing that was ringing.\nIt didn’t sound angry. It sounded worried.", "look": DUSK, "song": "boss1", "sound": "bell", "do": func(f): f.clear(); f.put("bellkeeper", X, -300, 0., "HeavyIdle", 2.5)},
		{"t": 4., "a": [v(X + 26, 20, 108), v(X, 3, 30)], "b": [v(X + 18, 15, 98), v(X, 3, 26)], "text": "", "title": ["Lava Caldera", "Recommended level 25 and up"], "look": DAY, "do": func(f): f.clear()}]
## Two rows of miners, going the way they always went.
static func shift(f: Film, z: float, yaw: float, n := 8, motion := "LightWalking"):
	for j in n:
		var a: Actor = f.put(["e00", "e04", "e06", "e02"][j % 4], X + (.8 if j % 2 else -.8), z + (j / 2) * 1.3, yaw, motion)
		if motion == "LightWalking":
			f.movers.append([a, a.position.z + (-7. if absf(yaw) > 1. else 7.), 1.1])
static func middle(k: String) -> Array:
	var T_ := v(X, 0, -60)
	var g := v(X, 0, -246)
	var B := v(X, 0, 36)
	match k:
		"hask":
			return ["…thirty-eight, thirty-nine, forty. Stand still! Forty…", "There is nobody there, foreman.", [
				{"t": 5.6, "alone": true, "a": [B + v(3.2, 1.4, 4.4), B + v(0, 1.3, 0)], "b": [B + v(2.4, 1.5, 3.2), B + v(0, 1.4, 0)], "text": "Forty-one down, every evening. Forty-one up, every morning.\nNineteen years, and the numbers were never wrong.", "look": DUSK, "song": "meadow", "by": "Foreman Hask", "on": "h", "do": func(f): f.tag.h = f.put("hask", X + 1.9, B.z + .6, -1.2, "w_stand", 1.1); shift(f, B.z - 3, 0.)},
				{"t": 5.8, "alone": true, "a": [B + v(-2.2, 1.5, 3.0), B + v(.3, 1.4, 0)], "b": [B + v(-1.5, 1.5, 2.2), B + v(.3, 1.45, 0)], "text": "They told me that the lower gallery was cracking.\nThey said, ‘Send them anyway. Just sign here.’", "look": NIGHT, "by": "Foreman Hask", "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("hask", X + .3, B.z, -.5, "w_stand", 1.1); f.put("v06", X - .9, B.z + .3, 1.6, "w_talk"); f.glow(X - .3, B.z + 1.4, 1.8, "#ffb060", 2.4, 6.)},
				{"t": 5.8, "alone": true, "a": [T_ + v(2.2, 1.2, 3.4), T_ + v(0, 1.2, 0)], "b": [T_ + v(1.5, 1.4, 2.3), T_ + v(0, 1.4, 0)], "text": "It’s a good signature. Very clear. You can read every letter of it.\nI’ve looked at it every day for twenty years.", "look": NIGHT, "by": "Foreman Hask", "on": "h", "sound": "bell", "do": func(f): f.clear(); f.tag.h = f.put("hask", X, T_.z, .3, "CrouchIdle", 1.1); f.glow(X + 1., T_.z + 1., 1.4, "#ff8a3a", 2.2, 6.)}]]
		"wenna":
			return ["Hush now. Walk to the voice. That’s it. Walk to the voice.", "They cannot hear you any more, Wenna.", [
				{"t": 5.6, "alone": true, "a": [B + v(-2.6, 1.4, 4.0), B + v(0, 1.3, 0)], "b": [B + v(-1.8, 1.5, 2.8), B + v(0, 1.45, 0)], "text": "They couldn’t afford a bird. So they asked me.\n‘As long as you’re singing, love, we know that there’s air.’", "look": DUSK, "song": "meadow", "by": "Wenna Coll", "on": "w", "do": func(f): f.tag.w = f.put("wenna", X, B.z, .3, "w_stand", 1.); shift(f, B.z - 4.5, 0., 6, "w_stand")},
				{"t": 6., "alone": true, "a": [v(X + 1.6, 1.1, -171), v(X, 1.2, -174)], "b": [v(X + 1.0, 1.2, -172), v(X, 1.3, -174)], "text": "Then it was dark, and everybody was shouting.\nSo I sang. It was the only thing that I knew how to do.", "look": [0., .9, .8, 1.], "by": "Wenna Coll", "on": "w", "do": func(f): f.clear(); f.tag.w = f.put("wenna", X, -174, .1, "w_mourn", 1.); f.glow(X + .5, -172.8, 1.5, "#ffd070", 1.6, 4.)},
				{"t": 6., "alone": true, "a": [v(X - 2.4, 1.4, -170), v(X, 1.1, -174)], "b": [v(X - 1.6, 1.5, -171), v(X, 1.2, -174)], "text": "Some of them crawled past me, up to the light. I felt them go by.\nOne of them kissed my hand. I never found out who.", "look": [0., .9, .8, 1.], "by": "Wenna Coll", "sound": "whisper", "do": func(f): f.clear(); f.put("wenna", X, -174, .1, "w_mourn", 1.); f.ghost(f.put("e04", X - .7, -173.4, 1.2, "CrouchIdle", 1.)); f.ghost(f.put("e01", X + .9, -174.8, .4, "CrouchIdle", .9)); f.glow(X + .5, -172.8, 1.5, "#ffd070", 1.6, 4.)}]]
		"dorn":
			return ["Halt. State your business. No. Do not state your business. Go home.", "There were people behind that gate, Captain.", [
				{"t": 5.6, "alone": true, "a": [g + v(3., 1.5, 4.6), g + v(0, 1.5, 0)], "b": [g + v(2., 1.6, 3.4), g + v(0, 1.6, 0)], "text": "My orders were to keep the gate shut until I had word from above.\nI was a good officer. I kept it shut.", "look": NIGHT, "song": "forest", "by": "Captain Dorn", "on": "d", "do": func(f): f.tag.d = f.put("dorn", X, g.z, .2, "w_stand", 1.12); f.put("f12", X - 2.2, g.z - 1., .1, "w_stand"); f.put("f12", X + 2.2, g.z - 1., -.1, "w_stand")},
				{"t": 6., "alone": true, "a": [g + v(1.2, 1.5, 1.9), g + v(0, 1.5, 0)], "b": [g + v(.8, 1.55, 1.3), g + v(0, 1.6, 0)], "text": "And then they came, on the other side, and knocked.\nWith their hands. I could tell the big ones from the small ones.", "look": NIGHT, "by": "Captain Dorn", "on": "d", "sound": "slam", "do": func(f): f.clear(); f.tag.d = f.put("dorn", X, g.z, PI * .06, "w_mourn", 1.12)},
				{"t": 6., "alone": true, "a": [g + v(-2.6, 1.2, 3.6), g + v(0, 1.2, 0)], "b": [g + v(-1.8, 1.3, 2.6), g + v(0, 1.3, 0)], "text": "A night, and half a day. The small ones stopped first.\nThe word came a week later. ‘Use your own judgement.’", "look": DUSK, "by": "Captain Dorn", "on": "d", "sound": "bell", "do": func(f): f.clear(); f.tag.d = f.put("dorn", X, g.z, -.2, "CrouchIdle", 1.12)}]]
	return ["", "", []]
static func meet(k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var big: float = {"hask": 1.1, "wenna": 1.02, "dorn": 1.14}[k]
	var L: Array = Ember.STAGE[k]
	var w: Dictionary = Ember.WHO[k]
	var M := middle(k)
	var o := [{"t": 4.5, "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.45 * big)], "text": M[0], "look": L, "song": "boss1", "sound": "bell", "by": w.name, "on": "him"}]
	o.append_array(M[2])
	o.append({"t": 3.6, "empty": true, "a": [at.call(4.2, .75, 1.6), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.68), at.call(6.4, 0, 1.72)], "text": M[1], "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())})
	o.append({"t": 4.2, "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.5 * big)], "b": [at.call(1.75, .32, 1.52 * big), at.call(0, 0, 1.6 * big)], "text": "“" + Ember.LINES[k].in + "”", "title": [w.name, w.title], "look": L, "sound": "heavy", "by": w.name, "on": "him"})
	return o
## Tam Orrel: the peppermints, the night, the tall man, the bell.
static func keeper() -> Array:
	var c := v(X, 0, -300)
	var B := v(X, 0, 36)
	return [
		{"t": 5.6, "alone": true, "a": [v(X + 1.8, 1.2, -262), v(X, 1.8, -272)], "b": [v(X + 1.0, 1.8, -266), v(X, 4., -290)], "text": "Wake. Down. Run.\nWake. Down. Run.", "look": NIGHT, "song": "", "sound": "bell", "by": "The Bellkeeper", "do": func(f): f.walkers([me()], X, -262, -276, true)},
		{"t": 6., "alone": true, "a": [B + v(2.4, 1.0, 3.4), B + v(0, 1.0, 0)], "b": [B + v(1.6, 1.1, 2.4), B + v(0, 1.1, 0)], "text": "He had peppermints in his left pocket.\nHe always pretended that it was the right one.", "look": DAY, "song": "meadow", "by": "Kael", "do": func(f): f.clear(); f.put("e06", X - .3, B.z, .7, "CrouchIdle"); f.put("f17", X + .7, B.z + .3, -1.8, "w_stand", .66); f.put("f16", X + .5, B.z - .7, -.9, "w_talk", .62)},
		{"t": 6., "alone": true, "a": [v(X + 5, 3, 8), v(X, 2, 30)], "b": [v(X + 3, 2.6, 14), v(X, 2.4, 34)], "text": "When the mountain moved, he rang ‘run’, until his hands bled.\nForty-one didn’t come. So he didn’t stop.", "look": NIGHT, "sound": "bell", "by": "Kael", "do": func(f): f.clear(); f.put("e06", X, 37.4, 0., "w_draw"); f.rush(["e01", "e04", "e03", "e00", "e05"], X, 30., 10.); f.glow(X, 34., 2.4, "#ff8a3a", 4., 12.)},
		{"t": 6.4, "alone": true, "a": [B + v(-2.4, 1.2, 4.2), B + v(.4, 1.6, 0)], "b": [B + v(-1.7, 1.4, 3.2), B + v(.4, 1.8, 0)], "text": "On the eleventh night a tall man climbed up to him. He had a kind voice.\n‘They can hear you,’ he said. ‘You only need a bigger bell.’", "look": NIGHT, "song": "forest", "by": "The Architect", "do": func(f): f.clear(); f.put("e06", X - .5, B.z + 2.2, 1.2, "CrouchIdle"); Reel.architect(f, B + v(1.0, 0, 2.2)); f.glow(X + .2, B.z + 3.4, 1.4, "#ffc080", 1.8, 5.)},
		{"t": 5.6, "alone": true, "a": [c + v(1.0, 1.4, 9.8), c + v(0, 1.6, 12)], "b": [c + v(.62, 1.6, 10.7), c + v(0, 1.74, 12)], "text": "Tam Orrel! She came up!\nThe little one came up! You can stop!", "look": NIGHT, "song": "boss1", "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), X, c.z + 12, PI, "h_stand", 1.075, arm())},
		{"t": 5., "alone": true, "a": [c + v(2, 1.2, 6), c + v(0, 3.4, -5)], "b": [c + v(0, 1.4, 3.), c + v(0, 4., -5)], "text": "That name… I had it… here… somewhere.\nIt is too loud. I can not… hear you.", "look": NIGHT, "by": "The Bellkeeper", "sound": "bell", "do": func(f): f.clear(); f.put("bellkeeper", X, c.z - 5, 0., "HeavyIdle", 2.5); f.glow(X + 3, c.z - 1, 2., "#ff7a2c", 4., 12.)}]
static func hask() -> Array:
	var c := v(X - 3, 0, -76)
	return [
		{"t": 5.4, "alone": true, "a": [c + v(1.6, 1.0, 2.6), c + v(0, .5, 0)], "b": [c + v(1.0, 1.2, 1.8), c + v(0, .6, 0)], "text": "I looked in the tally book. He had counted them up every night for twenty years.\nEvery night he had written ‘41’, and crossed it out.", "look": DUSK, "song": "forest", "do": func(f): f.tag.k = f.put(me(), X - 2.6, c.z, -.6, "CrouchIdle", 1.075)},
		{"t": 5.4, "alone": true, "a": [c + v(1.3, 1.3, 1.9), c + v(.3, 1.2, 0)], "b": [c + v(1.0, 1.3, 1.5), c + v(.3, 1.2, 0)], "text": "On the last page, in a different ink:\n‘The Architect was here. He asked for the names. I gave him the list.’", "look": DUSK, "by": "Foreman Hask", "sound": "bell"}]
static func bells() -> Array:
	return [
		{"t": 5.6, "alone": true, "a": [v(X + 6, 3, -238), v(X, 5, -266)], "b": [v(X + 3, 3.4, -244), v(X, 6, -272)], "text": "The third bell rang, and the drawbridge remembered what it was for.", "look": DUSK, "song": "boss1", "sound": "slam", "do": func(f): f.glow(X, -262, 2., "#ff7a2c", 5., 14.)},
		{"t": 5.6, "alone": true, "a": [v(X, 3, -250), v(X, 5.6, -300)], "b": [v(X, 3.4, -258), v(X, 6.4, -300)], "text": "On the other side, he turned his whole body to look at me.\nHe had no face to do it with. But I think he was hoping for somebody else.", "look": NIGHT, "sound": "bell", "do": func(f): f.clear(); f.put("bellkeeper", X, -296, 0., "HeavyIdle", 2.5); f.glow(X + 4, -292, 2., "#ff7a2c", 5., 14.)}]
static func dorn() -> Array:
	var c := v(X, 0, -238)
	return [
		{"t": 5.6, "alone": true, "a": [c + v(1.8, 1.2, 2.8), c + v(0, 1.2, 0)], "b": [c + v(1.2, 1.4, 2.), c + v(0, 1.4, 0)], "text": "There was a small hand mark on the inside of that gate.\nI used to put my hand on the other side of it. Every night. The same place.", "look": NIGHT, "song": "forest", "by": "Captain Dorn", "on": "d", "do": func(f): f.tag.d = f.put("dorn", X, c.z, .4, "CrouchIdle", 1.12); f.ghost(f.tag.d)},
		{"t": 5., "alone": true, "a": [c + v(.9, 1.3, 1.5), c + v(0, 1.3, 0)], "b": [c + v(.7, 1.35, 1.1), c + v(0, 1.35, 0)], "text": "Nobody ever told me that I could open it.\nNobody ever told me that I couldn’t.", "look": NIGHT, "by": "Captain Dorn", "on": "d", "sound": "bell"}]
const ROW := ["e00", "e01", "e02", "e03", "e04", "e05", "e06", "e07", "f16", "f17", "sena", "korr"]
## The end of the realm: the names, the bow, and what was scratched inside the bell.
static func caldera() -> Array:
	var z := 52.
	var W := [0., 0., .15, .55]
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 1.8, bow)
	return [
		{"t": 5.6, "alone": true, "a": [v(X + 5, 4, z + 14), v(X, 1.4, z)], "b": [v(X + 3.4, 3, z + 11), v(X, 1.4, z - 1)], "text": "It was six o’clock, and nothing rang.\nPeople came out into the street to listen to it.", "look": W, "song": "meadow", "do": func(f): rows.call(f); f.tag.k = f.put(me(), X, z + 9., PI, "LightWalking", 1.075, arm()); f.movers.append([f.tag.k, z + 3.4, 1.2])},
		{"t": 6., "alone": true, "a": [v(X - .95, 1.5, z + 2.2), v(X, 1.45, z - .4)], "b": [v(X - .7, 1.5, z + 1.6), v(X, 1.5, z - .4)], "text": "Tam Orrel. That’s the first one. He was my friend.\nNow you. Somebody say the second one.", "look": W, "by": "Brann", "on": "b", "do": func(f): f.clear(); rows.call(f); f.tag.b = f.put("brann", X, z - .4, .1, "w_fold", 1.04)},
		{"t": 6.4, "alone": true, "a": [v(X + 3.2, 2.6, z - 6.4), v(X, .9, z + 2)], "b": [v(X + 2., 4., z - 8), v(X, .8, z + 2)], "text": "It took an hour. And at the end of it, everybody in Emberforge said ‘here’,\nand bowed.", "look": W, "song": "title", "do": func(f): f.clear(); rows.call(f, .6); f.tag.b = f.put("brann", X, z - .4, 0., "w_bow", 1.04); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm())},
		{"t": 5.8, "alone": true, "a": [v(X - 3.4, 1.6, -243), v(X, 1.1, -247)], "b": [v(X - 2.4, 1.6, -244), v(X, 1.2, -247)], "text": "Somebody had put a bowl of peppermints on the drawbridge.\nIn the morning there was one missing.", "look": NIGHT, "do": func(f): f.clear(); f.ghost(f.put("e06", X, -247, .3, "CrouchIdle", 1.)); f.glow(X + 1, -245, 1.6, "#ffc890", 2.2, 7.)},
		{"t": 6., "alone": true, "a": [v(X + 2.2, 1.5, -297), v(X, 1.2, -300)], "b": [v(X + 1.4, 1.4, -298), v(X, 1.3, -300)], "text": "I went back for the bell. Inside it there was a rune, and around the rune, eight names.\nMorthael. Vespera. Tam Orrel. And five that I didn’t know.", "look": NIGHT, "song": "forest", "sound": "whisper", "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), X, -300, .2, "CrouchIdle", 1.075); f.glow(X + .9, -298.6, 1.2, "#ffc060", 2.4, 6.)},
		{"t": 5.8, "alone": true, "a": [v(X + 1.0, 1.5, -297.6), v(X, 1.6, -300)], "b": [v(X + .7, 1.6, -298.2), v(X, 1.7, -300)], "text": "They aren’t monsters. They’re a list.\nSomebody chose eight people who couldn’t let go. And then he chose eight more, to come and find them.", "look": NIGHT, "by": "Kael", "on": "k", "sound": "bell", "do": func(f): f.clear(); f.tag.k = f.put(me(), X, -300, .2, "h_stand", 1.075, arm()); f.glow(X + .9, -298.6, 1.6, "#ffc060", 2.4, 6.)},
		{"t": 5.6, "alone": true, "a": [v(X + 1.6, 1.0, -170.6), v(X, .4, -174)], "b": [v(X + .9, 1.4, -172), v(X, .1, -174.4)], "text": "Under the mine, where the forty-one had gone, something was still knocking.\nTwo short. And then, politely, a third.", "look": [0., .9, .8, 1.], "song": "boss1", "sound": "slam", "do": func(f): f.clear(); f.glow(X, -174., .3, "#8a6aff", 3., 7.)},
		{"t": 4.6, "alone": true, "a": [v(X + .9, 1.4, -172), v(X, .1, -174.4)], "b": [v(X + .6, 1.0, -172.8), v(X, 0, -174.6)], "text": "", "title": ["Threads Below", "Chapter 4 comes in a later update"], "look": [0., .9, .9, 1.], "sound": "bell"}]
