class_name Epilogue
## What happens after: the hooks that make you want to see what comes next, and the film at the end of every realm where everybody bows.
## Each plays once and can be skipped. Nothing here changes the story of the kit; it only looks ahead to it.
static var HAS := {"prologue_4c": "garrick", "prologue_5": "grass", "ch01_2b": "orsa", "ch01_4b": "aldric", "ch01_6": "forest"}
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
static func play(id: String):
	if HAS[id] == "garrick" and Quests.fin("w18"): # he has already brought the girls home
		return
	Film.run(film(HAS[id]), func(): Game.I.music())
static func film(k: String) -> Array:
	match k:
		"garrick": return garrick()
		"orsa": return orsa()
		"aldric": return aldric()
		"grass": return grass()
	match k:
		"tobin": return Reel.tobin()
		"vow": return Reel.vow()
		"lucan": return Reel.lucan()
		"valley": return Reel.valley()
		"hask": return Cinder.hask()
		"bells": return Cinder.bells()
		"dorn": return Cinder.dorn()
		"caldera": return Cinder.caldera()
		"quill": return Loom.quill()
		"web": return Loom.web()
		"isolde": return Loom.isolde()
		"under": return Loom.under()
		"kasim": return Mirage.kasim()
		"door": return Mirage.door()
		"samira": return Mirage.samira()
		"court": return Mirage.court()
		"pike": return Masque.pike()
		"delphine": return Masque.delphine()
		"stage": return Masque.stage()
		"hobb": return Masque.hobb()
		"bow": return Masque.bow()
		"torvald": return Hush.torvald()
		"sunniva": return Hush.sunniva()
		"pass": return Hush.pass_()
		"halvard": return Hush.halvard()
		"loud": return Hush.loud()
		"corvin": return Threshold.corvin()
		"isaura": return Threshold.isaura()
		"seals8": return Threshold.seals8()
		"wray": return Threshold.wray()
		"gate8": return Threshold.gate8()
		"named": return Threshold.named()
		"gather": return Homeward.gather()
		"home9": return Homeward.home9()
	return forest()
static func all() -> Array:
	return HAS.values()
static func me() -> String:
	return "kael%d" % clampi(int(Game.S.armour), 0, 2)
static func blade() -> String:
	return "" if Game.S.weapon == -2 else "stick" if Game.S.weapon == -1 else "w%d" % int(Game.S.weapon)
## Two rows of people, looking at the road between them. "bow": seconds until the first one bows; the others follow like a wave.
static func rows(f: Film, l: Array, x: float, z0: float, gap: float, wide: float, bow := -1., ghost := false):
	for j in l.size():
		var s := -1. if j % 2 else 1.
		var z := z0 + (j / 2) * gap
		var big := .66 if l[j] in ["f17", "f18"] else .82 if l[j] == "f19" else 1.
		var a := f.put(l[j], x + s * (wide + .25 * ((j * 7) % 3)), z + .3 * ((j * 5) % 3), -s * PI / 2 + .15 * ((j % 5) - 2), "w_stand", big)
		if ghost:
			f.ghost(a)
		if bow >= 0:
			f.later.append([bow + .16 * (j / 2) + .09 * (j % 3), a.play.bind("CrouchIdle" if j % 7 == 3 and big == 1. else "w_bow", .55)])
# --- after the villains: something that will not let you put it down ---
static func garrick() -> Array:
	var c := v(251, 0, -366)
	var L := [1., 0., .15, 1.]
	return [
		{"t": 4.6, "empty": true, "a": [c + v(-3.6, 2.9, 6.2), c + v(0, .9, 0)], "b": [c + v(-2.4, 2.0, 4.8), c + v(0, .7, 0)], "text": "Far to the north, by a light in the fog,\nthe shouting could be heard every night for three years.", "look": L, "song": "forest", "do": func(f): f.tag.e = f.put("f19", c.x + .4, c.z, .3, "k_Sit_Floor_Idle", .86); f.put("f17", c.x - .5, c.z + .1, .1, "k_Sit_Floor_Idle", .68); f.fire(c.x - 1.9, c.z - 1.5)},
		{"t": 4.6, "empty": true, "a": [c + v(1.7, 1.0, 3.6), c + v(.1, .75, 0)], "b": [c + v(1.1, .9, 2.7), c + v(.2, .75, 0)], "text": "Wynn. Wynn, wake up.\nListen. He’s stopped.", "look": L, "by": "Elin Vane", "on": "e"},
		{"t": 4.4, "empty": true, "a": [c + v(-1.0, .9, 2.5), c + v(.3, .85, 0)], "b": [c + v(-.6, .95, 1.8), c + v(.35, .9, 0)], "text": "Papa never stops.\nNot unless somebody opened the gate.", "look": L, "by": "Elin Vane", "on": "e", "sound": "bell"}]
static func orsa() -> Array:
	var q := v(0, 0, -112.5)
	var L := [1., 0., .2, 1.]
	return [
		{"t": 5., "alone": true, "a": [q + v(3.6, 1.5, 6.4), q + v(0, 1.2, 0)], "b": [q + v(2.6, 1.4, 5.), q + v(0, 1.2, 0)], "text": "They buried Orsa beside two empty graves.\nNobody touched the rope of her bell.", "look": L, "song": "forest", "do": func(f): f.graves(3, q + v(4.5, 0, -1.4)); f.tag.m = f.put("mara", .7, q.z, -.4, "w_mourn"); f.put("silas", -.8, q.z + .3, .5, "w_mourn"); f.glow(1.4, q.z + 1.6, 2., "#ffb765", 2.4, 8.)},
		{"t": 3.2, "alone": true, "a": [q + v(1.3, 1.3, 2.4), q + v(.6, 1.45, 0)], "b": [q + v(1.1, 1.4, 1.9), q + v(.65, 1.5, 0)], "text": "Then the bell rang.", "look": L, "sound": "bell", "song": "", "do": func(f): f.later.append([1.2, f.tag.m.play.bind("w_stand", .25)])},
		{"t": 4.6, "alone": true, "a": [q + v(.9, 1.4, 1.5), q + v(.68, 1.52, 0)], "b": [q + v(.8, 1.48, 1.05), q + v(.7, 1.56, 0)], "text": "That wasn’t her.\nThat came from under the ground.", "look": L, "by": "Mara", "on": "m"},
		{"t": 3.4, "alone": true, "a": [q + v(.4, 5., 9), q + v(0, .4, 0)], "b": [q + v(.2, 9., 12), q + v(0, .2, 0)], "text": "And something down there was counting.", "look": [1., .4, .5, 1.], "sound": "bell"}]
static func aldric() -> Array:
	var c := v(0, 0, -181)
	var D := [1., .7, .2, 0.]
	return [
		{"t": 5., "alone": true, "a": [c + v(-6.4, 1.6, 5.2), c + v(-2, .6, 0)], "b": [c + v(1.0, 1.4, 4.6), c + v(2., .6, 0)], "text": "Twelve knights kept this gate.\nAldric dug eleven graves, and there was nobody left to dig his.", "look": D, "song": "forest", "do": func(f): f.graves(12, c); f.tag.k = f.put(me(), 5.0, c.z + 1.5, PI + .6, "h_stand", 1.075, blade()); f.candles(0, c.z)},
		{"t": 4., "alone": true, "a": [c + v(5.2, 1.5, 3.2), c + v(6.05, .55, -.2)], "b": [c + v(5.8, .95, 1.25), c + v(6.05, .5, -.2)], "text": "So why is the twelfth stone already cut?", "look": D, "sound": "whisper", "do": func(f): f.tag.k.visible = false; f.carve("KAEL", c + v(6.05, 0, -.2)); f.glow(5.4, c.z + 1.4, 1.2, "#ffb765", 1.6, 4.)},
		{"t": 4.6, "alone": true, "a": [c + v(5.9, 1.5, -.7), c + v(5.0, 1.5, 1.5)], "b": [c + v(5.5, 1.6, .2), c + v(5.0, 1.62, 1.5)], "text": "That is not Aldric’s name.\nThat is mine.", "look": D, "by": "Kael", "on": "k", "song": "boss1", "sound": "bell", "do": func(f): f.tag.k.visible = true}]
# --- the end of a realm: everybody bows ---
const TOWN := ["f02", "f05", "f10", "f07", "f04", "f13", "f08", "f19", "f11", "f06", "f01", "f17", "f03", "f09"]
static func grass() -> Array:
	var z := 14. # the road through the square
	var L := [0., 0., 0., 0.]
	var walk := func(f: Film, z0: float, z1: float): f.tag.k = f.put(me(), 0, z0, PI, "LightWalking", 1.075, blade()); f.movers.append([f.tag.k, z1, 1.2])
	return [
		{"t": 5.4, "empty": true, "a": [v(3.4, 3.4, z + 15), v(0, 1.0, z + 2)], "b": [v(2.4, 2.4, z + 13), v(0, 1.1, z + 1)], "text": "That morning nobody in Hearthcross went to work.\nThey were all standing in the road.", "look": L, "song": "meadow", "do": func(f): rows(f, TOWN, 0, z - 4.4, 1.0, 1.75); walk.call(f, z + 10., z + 4.)},
		{"t": 3.8, "empty": true, "a": [v(1.0, 1.5, z + .4), v(0, 1.66, z + 3.5)], "b": [v(.7, 1.6, z + 1.2), v(0, 1.72, z + 3.5)], "text": "Is something wrong?", "look": L, "by": "Kael", "on": "k", "do": func(f): f.clear(); rows(f, TOWN, 0, z - 4.4, 1.0, 1.75); f.tag.k = f.put(me(), 0, z + 3.5, PI, "h_stand", 1.075, blade()); f.tag.r = f.put("rowan", 0, z - .4, 0., "w_stand")},
		{"t": 5.4, "empty": true, "a": [v(-.9, 1.5, z + 2.3), v(0, 1.45, z - .4)], "b": [v(-.65, 1.5, z + 1.7), v(0, 1.5, z - .4)], "text": "No, sir. You stood in our gate, and nobody asked you to.\nWe’re not good at saying it. So.", "look": L, "by": "Rowan", "on": "r", "do": func(f): f.later.append([5.2, f.tag.r.play.bind("w_bow", .6)])},
		{"t": 6.4, "empty": true, "a": [v(.5, 2.0, z - 5.6), v(0, .8, z + 3)], "b": [v(.2, 3.1, z - 6.2), v(0, .5, z + 2.5)], "text": "And all of Hearthcross bowed\nto a man who had arrived with no name and no sword.", "look": L, "song": "title", "do": func(f): f.clear(); rows(f, TOWN, 0, z - 4.4, 1.0, 1.75, .7); f.tag.k = f.put(me(), 0, z + 3.5, PI, "h_stand", 1.075, blade()); f.tag.r = f.put("rowan", 0, z - .4, 0., "w_bow")},
		{"t": 5., "alone": true, "a": [v(1.6, 1.3, z + 2.2), v(0, 1.35, z)], "b": [v(1.1, 1.4, z + 1.6), v(0, 1.45, z)], "text": "That night Rowan opened his ledger.\nEight strangers had come at dawn. Eight names were written there.", "look": [0., 0., .2, 1.], "song": "forest", "do": func(f): f.clear(); f.tag.r = f.put("rowan", 0, z, .45, "w_mourn"); f.glow(.9, z + 1.1, 1.7, "#ffb765", 2.4, 5.)},
		{"t": 4.6, "alone": true, "a": [v(.75, 1.5, z + 1.25), v(0, 1.55, z)], "b": [v(.5, 1.55, z + .85), v(0, 1.6, z)], "text": "I never wrote these.\nI never learned how to write.", "look": [0., 0., .3, 1.], "sound": "whisper", "by": "Rowan", "on": "r"}]
static func forest() -> Array:
	var q := -112.5
	var L := [1., 0., 0., 1.]
	var living := ["f03", "f08", "f13", "f05", "f10", "f18", "f02", "f07", "f17", "f11"]
	var dead := ["f00", "f01", "f12", "f09", "f04", "f06", "f14", "f16", "f15", "f19"]
	var crowd := func(f: Film, b: float):
		rows(f, living, 0, q - 3, 1.3, 1.9, b)
		rows(f, dead, 0, q - 3.4, 1.5, 3.5, b + .5 if b >= 0 else -1., true)
		f.glow(-2.5, q + 1, 2.4, "#ffb765", 2., 8.)
		f.glow(2.5, q - 2, 2.4, "#9fc4ff", 1.8, 8.)
	return [
		{"t": 5.6, "alone": true, "a": [v(3.2, 3.2, q + 13), v(0, 1., q)], "b": [v(2.2, 2.3, q + 11), v(0, 1.1, q)], "text": "The fog lifted from Lantern Hollow that night.\nThe living came out of their houses. So did the dead, to say goodbye.", "look": L, "song": "forest", "do": func(f): crowd.call(f, -1.); f.tag.k = f.put(me(), 0, q + 8, PI, "LightWalking", 1.075, blade()); f.movers.append([f.tag.k, q + 3.4, 1.2])},
		{"t": 5., "alone": true, "a": [v(-.95, 1.5, q + 2.2), v(0, 1.45, q - .3)], "b": [v(-.7, 1.5, q + 1.6), v(0, 1.5, q - .3)], "text": "Forty years I said goodnight to them.\nTonight they wanted to say it to you.", "look": L, "by": "Silas", "on": "s", "do": func(f): f.clear(); crowd.call(f, -1.); f.tag.s = f.put("silas", 0, q - .3, 0., "w_stand"); f.tag.k = f.put(me(), 0, q + 3.4, PI, "h_stand", 1.075, blade()); f.later.append([4.6, f.tag.s.play.bind("w_bow", .6)])},
		{"t": 6., "alone": true, "a": [v(3.4, 3.0, q - 6.4), v(0, .9, q + 2)], "b": [v(2.2, 4.4, q - 8), v(0, .8, q + 2)], "text": "They bowed, the living and the dead together.", "look": L, "song": "title", "do": func(f): f.clear(); crowd.call(f, .6); f.tag.s = f.put("silas", 0, q - .3, 0., "w_bow"); f.tag.k = f.put(me(), 0, q + 3.4, PI, "h_stand", 1.075, blade())},
		{"t": 6., "alone": true, "a": [v(-3.0, 1.4, q + 4.4), v(.2, 1.4, q - 1)], "b": [v(-1.8, 1.5, q + 4.), v(.4, 1.45, q - 1)], "text": "The last were seven soldiers from a wall far away.\nThey had learned the truth, at the end. They bowed the lowest.", "look": [1., .2, 0., 1.], "do": func(f):
			f.clear()
			f.glow(0, q + .4, 2.6, "#9fc4ff", 2.4, 9.)
			for j in 7:
				var a: Actor = f.put("kael1", -3. + j, q - 1. - absf(j - 3.) * .35, .06 * (3 - j), "w_stand", 1.0, "w0")
				f.ghost(a)
				f.later.append([1.4 + .12 * absf(j - 3.), a.play.bind("w_bow", .6)])},
		{"t": 4., "alone": true, "a": [v(.95, 1.5, q + 1.7), v(0, 1.68, q + 3.4)], "b": [v(.6, 1.58, q + 2.3), v(0, 1.72, q + 3.4)], "text": "At ease.\nGo home, all of you.", "look": [1., .2, 0., 1.], "by": "Kael", "on": "k", "do": func(f): f.clear(); f.glow(.5, q + 1.4, 2.4, "#9fc4ff", 2.4, 7.); f.tag.k = f.put(me(), 0, q + 3.4, PI, "h_stand", 1.075, blade())},
		{"t": 5., "alone": true, "a": [v(1.6, 1.3, q + 7.4), v(0, 1.8, q + 3)], "b": [v(1.2, 1.6, q + 6.6), v(0, 2.2, q + 3)], "text": "Then it began to snow.\nBut it was not cold, and it was not snow.", "look": [.6, 0., 0., .7], "song": "", "sound": "whisper", "do": func(f): f.petals(0, q + 3)},
		{"t": 5.4, "alone": true, "a": [v(0, 1.4, q + 9), v(0, 1.6, q - 8)], "b": [v(0, 1.7, q + 4), v(0, 1.8, q - 8)], "text": "You are late, knight.\nI have kept eight chairs.", "look": [.7, 0., .25, .8], "song": "boss1", "sound": "bell", "by": "Vespera", "do": func(f): f.clear(); f.petals(0, q)},
		{"t": 4.6, "alone": true, "a": [v(0, 1.7, q + 4), v(0, 1.8, q - 8)], "b": [v(0, 1.8, q + 2.6), v(0, 1.8, q - 8)], "text": "", "title": ["The Mourning Bride", "Chapter 2"], "look": [.7, 0., .5, .9], "do": func(f): f.petals(0, q - 2)}]
