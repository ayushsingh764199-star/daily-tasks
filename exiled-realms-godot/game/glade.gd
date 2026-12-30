class_name Glade
## The films of the Luminous Mushroom Grove: the small lights, Osmund's own story, eleven beds, and the end of the last day of school.
const X := -18000.
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func me() -> String: return Reel.me()
static func arm() -> String: return Reel.arm()
const DAY := [0., 0., .1, 0.]
const DIM := [0., .25, .2, .3]
const POOL := [0., .85, .3, .5]
const ROW := ["g00", "g01", "g02", "g03", "g04", "g05", "g06", "g07", "g01", "g00", "g05", "g04"]
const SMALL := ["f17", "f18", "f16"]
static func arrive() -> Array:
	var p := v(X, 0, 172)
	return [
		{"t": 5.6, "alone": true, "a": [p + v(3.6, 1.2, -7), p + v(0, 1.6, 4)], "b": [p + v(2.4, 1.7, -9), p + v(0, 1.8, 0)], "text": "There was a light on the ground, about as big as a button.\nThere was another one, a step further on. So I took a step.", "look": DIM, "song": "forest", "sound": "whisper", "do": func(f): f.walkers([me()], X, 178, 168, true)},
		{"t": 6.2, "alone": true, "a": [v(X + 16, 13, 96), v(X, 7, 30)], "b": [v(X + 11, 11, 82), v(X, 5, 10)], "text": "It never gets quite dark here, and it never gets quite light.\nIt is always the last five minutes before bed.", "look": DAY, "song": "grove", "do": func(f): f.clear()},
		{"t": 5.8, "alone": true, "a": [v(X + 3.0, 1.5, 58), v(X - 1.2, 1.3, 52)], "b": [v(X + 1.8, 1.6, 56), v(X - 1.0, 1.4, 52)], "text": "Everybody was very kind, and everybody asked me the same thing.\n‘You’re not sleepy, are you?’", "look": DAY, "do": func(f): f.put("g01", X - 1.5, 52., PI / 2, "w_talk"); f.put("g02", X - .4, 52., -PI / 2, "w_stand")},
		{"t": 5.8, "alone": true, "a": [v(X - 63, 1.4, 149), v(X - 66, .7, 157)], "b": [v(X - 65, 1.3, 150.5), v(X - 66, .7, 157)], "text": "Past the last lamp there were eleven stones, all the same size.\nIt was not a large size.", "look": DIM, "song": "", "sound": "bell", "do": func(f): f.clear()},
		{"t": 4.2, "a": [v(X + 24, 17, 104), v(X, 5, 30)], "b": [v(X + 17, 14, 94), v(X, 5, 26)], "text": "", "title": ["Luminous Mushroom Grove", "Recommended level 8 and up"], "look": DAY, "song": "grove", "do": func(f): f.clear()}]
## Children at a long table, or in their beds.
static func small(f: Film, n: int, at: Callable, an := "w_stand", s := .64):
	for i in n:
		var q: Array = at.call(i)
		f.put(SMALL[i % 3], q[0], q[1], q[2], an, s - .03 * (i % 3))
static func bed(f: Film, i: int, an: String, s := .62) -> Actor:
	var b: Array = Wildland.data_[Glow.N].beds[i]
	return f.put(SMALL[i % 3], b[0], b[1], b[2], an, s)
static func lying(f: Film, l: Array):
	for i in l: # on their backs in the moss, feet to the water
		var a := bed(f, i, "w_stand")
		a.position += Vector3(sin(a.rotation.y) * .42, .46, cos(a.rotation.y) * .42)
		a.rotation.x = -PI / 2
		a.reset_physics_interpolation()
static func meet(_k: String, p: Vector3, yaw: float) -> Array:
	var at := func(f: float, s: float, h: float) -> Vector3: return Vector3(p.x + sin(yaw) * f + cos(yaw) * s, h, p.z + cos(yaw) * f - sin(yaw) * s)
	var L: Array = Glow.STAGE.osmund
	var S_ := v(X, 0, 20)
	var P_ := v(X, 0, -278)
	var by := "Osmund Thale"
	return [
		{"t": 5., "empty": true, "a": [at.call(7.5, 3.4, .7), at.call(0, 0, 1.3)], "b": [at.call(4.6, 1.9, 1.1), at.call(0, 0, 1.5)], "text": "Hm-hm, hmm. Hm-hm, hmm. …Now, who’s that, at this hour?", "look": L, "song": "grove", "sound": "whisper", "by": by, "on": "him"},
		{"t": 6.2, "alone": true, "a": [S_ + v(2.6, 1.5, 3.6), S_ + v(0, 1.0, 0)], "b": [S_ + v(1.8, 1.5, 2.6), S_ + v(0, 1.0, 0)], "text": "The last day of school. I always made them soup.\n‘Is there any more?’ said Rufus. There’s always more.", "look": DAY, "song": "grove", "by": by, "on": "h", "do": func(f): f.tag.h = f.put("osmund", S_.x, S_.z, .3, "w_stand", 1.); small(f, 5, func(i): return [S_.x - 1.6 + i * .8, S_.z + 1.5 + .25 * (i % 2), PI + .2 * (i - 2)])},
		{"t": 6.4, "alone": true, "a": [S_ + v(-2.0, 1.3, 2.8), S_ + v(0, .9, 0)], "b": [S_ + v(-1.3, 1.3, 2.0), S_ + v(0, .9, 0)], "text": "They put their heads down. One after the other. I thought, ‘Bless them, they’re tired.’\nI took the bowls away on tiptoe.", "look": DIM, "song": "", "by": by, "on": "h", "sound": "bell", "do": func(f): f.clear(); f.tag.h = f.put("osmund", S_.x, S_.z, -.3, "w_mourn", 1.)},
		{"t": 6.4, "alone": true, "a": [P_ + v(3.2, 1.6, 4.6), P_ + v(0, 1.0, 0)], "b": [P_ + v(2.2, 1.6, 3.4), P_ + v(0, 1.0, 0)], "text": "They said I had to stop. Everybody, one by one. They were ever so nice about it.\nBut you can’t stop in the MIDDLE. You can’t just leave them there with nobody.", "look": POOL, "song": "forest", "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("osmund", P_.x, P_.z, .4, "CrouchIdle", 1.); f.glow(P_.x + .6, P_.z + 1., 1.2, "#b088ff", 2.4, 6.)},
		{"t": 6., "alone": true, "a": [P_ + v(-1.7, 1.4, 2.3), P_ + v(0, 1.5, 0)], "b": [P_ + v(-1.1, 1.5, 1.6), P_ + v(0, 1.6, 0)], "text": "A gentleman helped me with the handcart. Very tall. He looked at them for a long time.\n‘You see?’ he said. ‘Nothing will ever happen to them again.’", "look": POOL, "by": by, "on": "h", "do": func(f): f.clear(); f.tag.h = f.put("osmund", P_.x, P_.z, -.4, "w_stand", 1.); f.glow(P_.x - .5, P_.z + .9, 1.5, "#d0c0ff", 2.2, 5.)},
		{"t": 4.2, "empty": true, "a": [at.call(4.2, .75, 1.6), at.call(6.4, 0, 1.66)], "b": [at.call(4.9, .5, 1.68), at.call(6.4, 0, 1.72)], "text": "Myra sent me. She said to tell you that she looked at the foot.", "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); f.tag.k = f.put(me(), p.x + sin(yaw) * 6.4, p.z + cos(yaw) * 6.4, yaw + PI, "h_stand", 1.075, arm())},
		{"t": 4.6, "empty": true, "a": [at.call(3.6, .5, .75), at.call(0, 0, 1.55)], "b": [at.call(1.75, .32, 1.56), at.call(0, 0, 1.64)], "text": "“" + Glow.LINES.osmund.in + "”", "title": ["Osmund Thale", "He Only Looked at the Hat"], "look": L, "song": "boss1", "sound": "heavy", "by": by, "on": "him"}]
static func film(k: String) -> Array:
	return beds() if k == "beds" else wake()
static func beds() -> Array:
	var c := v(X, 0, -306)
	var b: Array = Wildland.data_[Glow.N].beds
	return [
		{"t": 6., "alone": true, "a": [c + v(5, 3.4, 12), c + v(-3, 1.4, -18)], "b": [c + v(3, 2.2, 3), c + v(-3, .9, -20)], "text": "At the end of the road there was a pool, and round the pool\nsomebody had made eleven small beds.", "look": POOL, "song": "grove", "sound": "whisper", "do": func(f): lying(f, range(11))},
		{"t": 6.2, "alone": true, "a": [v(b[2][0], 1.9, b[2][1]) + (c - v(b[2][0], 0, b[2][1])).normalized() * 3.0 + v(.6, 0, .5), v(b[2][0], .55, b[2][1])], "b": [v(b[2][0], 1.6, b[2][1]) + (c - v(b[2][0], 0, b[2][1])).normalized() * 2.2 + v(.4, 0, .3), v(b[2][0], .55, b[2][1])], "text": "The moss was fresh. The hair was combed. The hands were clean.\nI held my gauntlet over one of them, and I waited for a whole minute.", "look": POOL, "by": "Kael", "do": func(f): f.clear(); lying(f, [1, 2, 3]); f.glow(b[2][0], b[2][1] + .4, 2.2, "#ffe0c0", 1.6, 5.)},
		{"t": 5., "alone": true, "a": [c + v(1.6, 1.5, 19.6), c + v(0, 1.5, 17.4)], "b": [c + v(1.1, 1.6, 18.9), c + v(0, 1.6, 17.4)], "text": "And the steel went grey.\nOnly a little. Only once.", "look": POOL, "song": "", "by": "Kael", "on": "k", "sound": "bell", "do": func(f): f.clear(); f.tag.k = f.put(me(), c.x, c.z + 17.4, .5, "CrouchIdle", 1.075)}]
## The end of the last day of school.
static func wake() -> Array:
	var c := v(X, 0, -306)
	var b: Array = Wildland.data_[Glow.N].beds
	var z := 56.
	var near := v(b[2][0], 0, b[2][1])
	var to := (c - near).normalized()
	var rows := func(f: Film, bow := -1.): Epilogue.rows(f, ROW, X, z - 4.4, 1.15, 1.9, bow)
	return [
		{"t": 6.4, "alone": true, "a": [near + to * 3.2 + v(.7, 1.6, .4), near + v(0, .6, 0)], "b": [near + to * 2.4 + v(.5, 1.3, .3), near + v(0, .7, 0)], "text": "One spoonful each. You lift the head up first.\nAnd then nothing happened, for a very long time.", "look": POOL, "song": "", "by": "Kael", "do": func(f): lying(f, [1, 2, 3]); f.put(me(), near.x + to.x * 1.5, near.z + to.z * 1.5, atan2(-to.x, -to.z), "CrouchIdle", 1.075); f.glow(near.x, near.z, 2.2, "#ffe0c0", 1.8, 6.)},
		{"t": 5.6, "alone": true, "a": [near + to * 2.6 + v(-.5, 1.1, .2), near + v(0, .85, 0)], "b": [near + to * 1.8 + v(-.3, 1.05, .1), near + v(0, .9, 0)], "text": "Is it home time?", "look": POOL, "song": "title", "by": "Ada Hollis", "sound": "gem", "do": func(f): f.clear(); lying(f, [1, 3]); f.tag.a = f.put("f17", near.x + to.x * .5, near.z + to.z * .5, atan2(to.x, to.z), "w_stand", .66); f.glow(near.x + to.x, near.z + to.z, 1.8, "#ffe8c8", 2.6, 6.)},
		{"t": 6.6, "alone": true, "a": [v(X - 5, 2.2, -74), v(X, 1.0, -62)], "b": [v(X - 3.0, 2.0, -71.5), v(X, 1.0, -62)], "text": "They all wanted to ride in the cart. So they all rode in the cart.\nRufus asked me if there was any more.", "look": DAY, "song": "grove", "do": func(f): f.clear(); small(f, 9, func(i): return [X - 1.4 + (i % 4) * .9, -63.5 + (i / 4) * 1.2, .1 * (i % 3)], "LightWalking"); f.put(me(), X + 2.4, -62., 0., "LightWalking", 1.075)},
		{"t": 6.4, "alone": true, "a": [v(X + 1.8, 1.6, z + 3.4), v(X, 1.3, z)], "b": [v(X + 1.2, 1.6, z + 2.6), v(X, 1.35, z)], "text": "‘Yes, dear,’ said Mrs Lamb. ‘It’s home time.’\nAnd she rang the bell.", "look": DAY, "sound": "bell", "do": func(f): f.clear(); rows.call(f); f.tag.b = f.put("g03", X, z, .1, "w_stand", 1.); small(f, 3, func(i): return [X - .7 + i * .7, z + 1.1, PI])},
		{"t": 6.8, "alone": true, "a": [v(X + 3.2, 2.6, z - 6.4), v(X, .9, z + 2)], "b": [v(X + 2., 4., z - 8), v(X, .8, z + 2)], "text": "In Glowfen nobody closes their eyes in front of anybody else.\nThey closed their eyes, and they bowed.", "look": DAY, "song": "title", "do": func(f): f.clear(); rows.call(f, .6); f.tag.b = f.put("myra", X, z - .4, 0., "w_bow", 1.); f.put(me(), X, z + 3.4, PI, "h_stand", 1.075, arm()); small(f, 4, func(i): return [X - 1.2 + i * .8, z + 1.5, 0.], "w_bow")},
		{"t": 6.2, "alone": true, "a": [v(X - 67.5, 1.5, 150.), v(X - 66, .6, 156)], "b": [v(X - 66.8, 1.3, 151.2), v(X - 66, .6, 156)], "text": "They put Osmund by the school wall. There was a vote, and it took all night.\n‘He looked at the hat,’ it says. ‘And then he looked after them for nine years.’", "look": DIM, "song": "forest", "by": "Myra", "do": func(f): f.clear(); f.put("myra", X - 65.2, 154.6, .4, "w_mourn")},
		{"t": 6.2, "alone": true, "a": [v(X + 9.6, 1.7, -340), v(X + 7.6, .5, -344.6)], "b": [v(X + 9.0, 1.4, -341.2), v(X + 7.6, .5, -344.6)], "text": "There were eleven beds. Everybody knows that there were eleven.\nBehind the biggest mushroom there was one more, and it was wet.", "look": POOL, "song": "", "sound": "whisper", "do": func(f): f.clear(); f.glow(X + 7.6, -344., 1.6, "#8ff0c0", 1.8, 5.)},
		{"t": 6., "alone": true, "a": [v(X + 1.2, 1.2, 163), v(X, .2, 170)], "b": [v(X + .7, 1.4, 165), v(X, .3, 173)], "text": "A line of bare footprints went off to the south, quite straight, the way you walk when you’re asleep.\nIn every one of them there was a little rain.", "look": DIM, "song": "forest", "do": func(f): f.clear(); f.glow(X, 171., .6, "#7affa0", 2.2, 5.)},
		{"t": 5., "alone": true, "a": [v(X + .8, 1.4, 165), v(X, .6, 171)], "b": [v(X + .5, 1.0, 167), v(X, .4, 171)], "text": "", "title": ["The Twelfth Bed", "Somebody is still asleep"], "look": [0., .9, .7, .8], "sound": "bell"}]
