class_name Trials
## Getting stronger, and facing a villain again: what a fight asks for, hunts for hordes of the dead, and rematches.
static var LIST := ["garrick", "orsa", "aldric", "morthael"]
## What each villain is made for: his level, and the level, blade, tempering and armour that make it a fair fight.
static var READY := {
	"garrick": {"lv": 5, "level": 5, "weapon": 0, "temper": 1, "armour": 1, "at": [-8.95, -33.5]},
	"orsa": {"lv": 8, "level": 8, "weapon": 0, "temper": 3, "armour": 1, "at": [-6., -134.]},
	"aldric": {"lv": 11, "level": 11, "weapon": 0, "temper": 5, "armour": 2, "at": [0., -175.]},
	"morthael": {"lv": 15, "level": 14, "weapon": 0, "temper": 7, "armour": 2, "at": [0., -205.]}}
## How hard each villain is made: health and damage, found by letting a script fight each of them many times.
static var HARD := {"garrick": 1.13, "orsa": 1.13, "aldric": 1.38, "morthael": .94}
## Every defeat teaches the hero something: 4% less health for the villain each time in a row, up to 20%. Not in rematches.
static func learned() -> float:
	var f: Array = Game.I.falls
	return 1. if again.size() or f[0] != Game.S.step else 1. - .04 * mini(5, f[1])
static var again := {} # {"k": who, "lv": level} while this is a rematch
static var last := "" # who beat the hero last
static func full(k: String) -> String:
	return "Morthael" if k == "morthael" else "Vespera" if k == "vespera" else "The Bellkeeper" if k == "bellkeeper" else "Nyx" if k == "nyx" else "The Forgotten King" if k == "king" else "The Puppeteer" if k == "puppeteer" else "Abaddon" if k == "abaddon" else "The Unborn God" if k == "unborn" else "Aurevon" if k == "aurevon" else Mini.WHO[k].name
# --- the maths ---
## Attack times staying power. Two heroes with the same number have the same chance.
static func power(l: int, w: int, t: int, a: int) -> float:
	var atk := Game.attack(l, w, t)
	var hp := Game.health(l)
	return atk * hp * (100. + Game.GUARD * (Tale.ARMOUR[a][2] + l * .6)) / 100.
static func mine() -> float:
	var s := Game.stat()
	return s.atk * s.hp * (100. + Game.GUARD * s.def) / 100.
## The blade a villain asks for: the tier of that level, from the fourth realm on.
static func blade(k: String, up := 0) -> int:
	return maxi(int(READY[k].weapon), Gear.want(READY[k].level + up)) if READY[k].level + up >= 32 else int(READY[k].weapon)
## Three who would be too much in the second exile.
const REBORN := {"orsa": .88, "odile": .84, "king": .85}
static func reborn(k: String) -> float:
	return float(REBORN.get(k, 1.)) if int(Game.S.get("exile", 0)) > 0 else 1.
## The land somebody stands in.
static func land_of(k: String) -> int:
	return Lands.BOSS.find(k) if k in Lands.BOSS else Lands.of(float(READY[k].at[0])) if READY.has(k) and READY[k].has("at") else 99
static func odds(k: String, lv := 0) -> float:
	if lv == 0:
		lv = Game.met(READY[k].lv, land_of(k))
	var r: Dictionary = READY[k]
	var need := power(r.level, r.weapon, r.temper, r.armour) * Gear.raw_hp(r.level) * Gear.raw_hit(r.level)
	if lv > r.lv:
		need *= pow(1.105, lv - r.lv)
	return sqrt(mine() / need) # 1 = a fair fight
static func words(o: float) -> Array:
	return ["You are stronger than he is", Chapters.GREEN] if o > 1.12 else ["You are ready. It will still be a fight", Chapters.GREEN] if o > .96 else ["Very hard. One or two upgrades would help", Ui.GOLD] if o > .82 else ["He is too strong for you right now", Color("#ff8a7a")]
# --- the dead ---
static var hunt := {} # {"p": Vector2, "w": wave, "t": seconds}
const FIELDS := [[-78., 22.], [66., 60.], [-60., 70.], [84., -14.]]
const GLADES := [[-54., -96.], [56., -130.], [-62., -160.]]
static func start_hunt():
	var G := Game.I
	G.leave_home()
	var h := Game.here()
	var l: Array = [[-2052., 96.], [-1944., 72.], [-2070., -70.]] if Valley.here(h.x) else Ember.HUNT if Lands.of(h.x) == 2 else Deep.HUNT if Lands.of(h.x) == 3 else Sand.HUNT if Lands.of(h.x) == 4 else Marsh.HUNT if Lands.of(h.x) == 5 else Winter.HUNT if Lands.of(h.x) == 6 else Ash.HUNT if Lands.of(h.x) == 7 else Last.HUNT if Lands.of(h.x) == 8 else Lands.book(Lands.of(h.x)).HUNT if Lands.of(h.x) >= Lands.STORY else GLADES if h.z < -70 else FIELDS
	l = l.duplicate()
	l.sort_custom(func(a, b): return Vector2(a[0] - h.x, a[1] - h.z).length() < Vector2(b[0] - h.x, b[1] - h.z).length())
	G.wilds.clear()
	hunt = {"p": Vector2(l[0][0], l[0][1]), "w": 0, "t": 0.}
	Game.ui.close_all()
	if G.state == "paused":
		G.state = "play"
	G.pin = {"t": "The horde", "p": Vector3(l[0][0], 0, l[0][1])}
	G.way_t = 20.
	Game.ui.toast("Horde hunt", "Three waves. Follow the sparks to the graves.", 4.5)
static func size(w: int) -> int:
	return clampi(4 + w + int(Game.S.level) / 5, 4, 9)
static func tick(dt: float):
	if hunt.is_empty():
		return
	var G := Game.I
	var W := G.wilds
	var d := hunt.p.distance_to(Vector2(Game.P.position.x, Game.P.position.z)) as float
	if hunt.w > 0 and d > 120:
		Game.ui.say("You left the hunt.", 3)
		hunt = {}
		return
	if not W.herd_z.is_empty():
		return
	hunt.t -= dt
	if hunt.t > 0 or d > 46 or G.boss or G.mini or not G.fight.is_empty():
		return
	if hunt.w >= 3:
		done()
		return
	hunt.w += 1
	hunt.t = 2.5
	W.raise_herd(hunt.p + Vector2.from_angle(randf() * TAU) * 6., size(hunt.w), true)
	Game.ui.toast("Wave %d of 3" % hunt.w, "", 2.2)
	Game.fx.play("bell")
static func done():
	var S := Game.S
	var g := 60 + 22 * int(S.level)
	S.gold += g
	S.ore += 1 + int(S.level) / 6
	Game.I.add_xp(int(Game.xp_next(S.level) * .30))
	Game.fx.play("gem")
	Game.ui.toast("The horde is gone", "%d gold and %d forge ore. The inn always has another hunt." % [g, 1 + int(S.level) / 6], 5)
	S.count.hordes = int(S.count.get("hordes", 0)) + 1
	hunt = {}
	Game.I.save()
# --- a fight, again ---
## Which villains can be challenged from an inn: everyone the hero has met.
static func open_() -> Array:
	return LIST.filter(func(k): return k in Game.S.met or beaten(k))
static func beaten(k: String) -> bool:
	return ("mini:" + k if not k in Lands.BOSS else "boss:" + k) in Game.S.ledger
static func prize(k: String, lv: int) -> Dictionary:
	var c: Dictionary = {"gold": 500., "xp": 900.} if k == "morthael" else {"gold": 800., "xp": 1500.} if k == "vespera" else {"gold": 1100., "xp": 2200.} if k == "bellkeeper" else {"gold": 1400., "xp": 2900.} if k == "nyx" else {"gold": 1700., "xp": 3500.} if k == "king" else {"gold": 2000., "xp": 4200.} if k == "puppeteer" else {"gold": 2300., "xp": 4900.} if k == "abaddon" else {"gold": 2650., "xp": 5700.} if k == "unborn" else {"gold": 3600., "xp": 7600.} if k == "aurevon" else Mini.WHO[k]
	var m := .55 + .05 * maxi(0, lv - READY[k].lv)
	return {"gold": int(c.gold * m + lv * 8), "xp": int(c.xp * m * .8 + Game.xp_next(lv) * .16), "ore": 1 + lv / 8, "diamonds": 1 if lv >= READY[k].lv + 5 else 0}
static func fight(k: String, lv: int):
	var G := Game.I
	last = k
	Game.ui.close_all()
	if G.state == "paused":
		G.state = "play"
	if not beaten(k): # the story's own fight
		again = {}
		Game.S.hold = false
		if k == "garrick":
			G.raid_t = 9e9
			G.life.alarm = false
			Game.S.time = 23.
			G.meet_mini(k, Vector2(READY[k].at[0], READY[k].at[1]), 0., READY[k].lv)
		elif k in Lands.BOSS:
			G.start_boss()
		else:
			G.meet_mini(k, Vector2(READY[k].at[0], READY[k].at[1]), 0., READY[k].lv)
		return
	again = {"k": k, "lv": lv, "from": Game.here()}
	G.wilds.clear()
	if k in Lands.BOSS:
		if G.party.host and G.party.live():
			G.party.boss_.rpc(k, lv)
		G.start_boss(true)
	else:
		G.meet_mini(k, Vector2(READY[k].at[0], READY[k].at[1]), 0., lv)
## Won again: the prize, and back to where he came from.
static func won():
	if again.is_empty():
		return
	var p := prize(again.k, again.lv)
	var k: String = again.k
	var S := Game.S
	Game.I.go_to(again.from) # back to the inn
	S.gold += p.gold
	S.ore += p.ore
	if again.k in Lands.BOSS:
		S.guards += 1
	else:
		S.marks += 1
	Gear.add(Gear.make(mini(again.lv, S.level), true))
	S.dia += p.diamonds
	Game.I.add_xp(p.xp)
	S.count["re_" + k] = int(S.count.get("re_" + k, 0)) + 1
	again = {}
	Game.fx.play("gem")
	Game.ui.toast(full(k) + " rests again", "%d gold, %d ore%s and %d experience" % [p.gold, p.ore, ", a blue diamond" if p.diamonds else "", p.xp], 5)
	Game.I.setup()
	Game.I.roam()
	Game.I.music()
	Game.I.save()
# --- pages ---
static func table(u: Ui, k: String, lv: int) -> PanelContainer:
	var S := Game.S
	var r: Dictionary = READY[k]
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Ui.frame("card", 26, 26, 18))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var o := words(odds(k, lv))
	v.add_child(u.label(o[0], 31, o[1], true))
	var up := maxi(0, lv - int(r.lv))
	var want_t: int = r.temper + up
	var tt := int(S.temper)
	var bl := blade(k, up)
	var better: bool = int(S.weapon) > bl
	for q in [["Level", "%d" % S.level, "%d" % (r.level + up), S.level >= r.level + up],
		["Blade", "Not mended" if S.weapon < 0 else Heroes.blade(int(S.weapon)) + (" +%d" % tt if tt else ""), Heroes.blade(bl) + (" +%d" % want_t if want_t else ""), S.weapon >= 0 and (better or int(S.weapon) == bl and tt >= want_t)],
		["Suit", Tale.ARMOUR[S.armour][0], Tale.ARMOUR[r.armour][0], int(S.armour) >= r.armour]] + ([["Armour", "%d of 5 pieces, defence %d" % [Gear.count(), Gear.worn()], "defence %d" % Gear.asks(r.level + up), Gear.worn() >= Gear.asks(r.level + up)]] if r.level + up >= 16 else []):
		v.add_child(Chapters.line(u, "tick" if q[3] else "todo", "%s: %s" % [q[0], q[1]], Ui.INK if q[3] else Ui.GOLD, "ready" if q[3] else "best with " + q[2], 28))
	return p
static func lead(p: Vector3, t: String):
	Game.I.leave_home()
	Game.ui.close_all()
	if Game.I.state == "paused":
		Game.I.state = "play"
	Game.I.pin = {"t": t, "p": p}
	Game.I.way_t = 18.
	Game.ui.say("Follow the line of sparks.", 3)
## After a defeat: try again, or get stronger first.
static func fallen(u: Ui, v: VBoxContainer):
	var k := last
	var S := Game.S
	var lv: int = again.get("lv", Game.met(READY[k].lv, land_of(k)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 22)
	v.add_child(h)
	var a := VBoxContainer.new()
	var b := VBoxContainer.new()
	for c in [a, b]:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.add_theme_constant_override("separation", 12)
		h.add_child(c)
	a.add_child(table(u, k, lv))
	var keys := HBoxContainer.new()
	keys.add_theme_constant_override("separation", 14)
	var t1 := u.button("Try again", fight.bind(k, lv), true)
	var t2 := u.button("Get stronger first", func(): Game.S.hold = not beaten(k); again = {}; u.close(); Game.I.setup(); Game.I.save())
	for q in [t1, t2]:
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		keys.add_child(q)
	a.add_child(keys)
	b.add_child(u.heading("Ways to get stronger", "deed"))
	var stay := func(f: Callable) -> Callable: return func(): Game.S.hold = not beaten(k); again = {}; f.call()
	b.add_child(u.card("Horde hunt", "Three waves of the dead. The quickest experience.", u.button("Go", stay.call(start_hunt), true), Ui.GOLD, "skull"))
	b.add_child(u.card("Bram’s forge", next_up(), u.button("Go", stay.call(lead.bind(Game.I.folk.bram.position, "Bram’s forge"))), Ui.INK, "forge"))
	if Tree_.left() > 0:
		b.add_child(u.card("%d skill point%s to spend" % [Tree_.left(), "" if Tree_.left() == 1 else "s"], "Every hero has a skill tree.", u.button("Open", stay.call(func(): Game.I.setup(); u.screen("menu"))), Ui.GOLD, "hero"))
	b.add_child(u.card("Side quests", "Gold, experience and charms.", u.button("Open", stay.call(func(): Game.I.setup(); Guide.tab = 1; Guide.sel = ""; u.screen("side"))), Ui.INK, "ask"))
## The next thing the smith could do for him, in a few words.
static func next_up() -> String:
	var S := Game.S
	if S.weapon < 0:
		return "Mend your blade: %d gold." % Tale.MEND
	var l := []
	if S.armour < 2:
		var c: Array = Tale.PRICE[S.armour]
		l.append("%s: %d gold%s%s, %d diamond%s" % [Tale.ARMOUR[S.armour + 1][0], c[0], ", %d ore" % c[1] if c[1] else "", ", level %d" % c[3] if S.level < c[3] else "", c[2], "" if c[2] == 1 else "s"])
	var c := Game.temper_cost()
	l.append("Blade +%d: %d gold, %d ore" % [int(S.temper) + 1, c[0], c[1]])
	return "\n".join(l)
## The part of the inn's page where old enemies are waiting.
static func inn(u: Ui, v: VBoxContainer):
	v.add_child(u.heading("Get stronger", "deed"))
	var hb := u.button("Start the hunt", start_hunt, true)
	hb.disabled = Game.S.weapon == -2 and Game.S.step < Game.I.at("prologue_3") or Game.I.party.guest()
	v.add_child(u.card("Horde hunt", "Three waves of the dead, close by. Experience, gold and forge ore, as often as you like.", hb, Ui.GOLD, "skull"))
	var sb := u.button("Look", func(): Stair.pick = 0; u.screen("stair"), true)
	sb.name = "stair_open"
	v.add_child(u.card("The Stair: 300 steps", "A door in the cellar that was not there yesterday. Three hundred challenges, each a little harder than the one before. You are at step %d." % Stair.best(), sb, Ui.GOLD, "stone"))
	var l := open_()
	v.add_child(u.heading("Challenge a villain", "blade"))
	if l.is_empty():
		v.add_child(u.card("Nobody yet", "Every villain you meet can be challenged again from here.", null, Ui.DIM, "blade"))
	for k in l:
		var r: Dictionary = READY[k]
		var up := maxi(int(r.lv) + 3, int(Game.S.level))
		var box := HBoxContainer.new()
		box.add_theme_constant_override("separation", 10)
		var no: bool = Game.I.party.guest() or Game.I.q().kind in ["raid"] and k != "garrick"
		var w: Array = words(odds(k))
		var p := prize(k, r.lv)
		if beaten(k):
			var q := prize(k, up)
			var b1 := u.button("Level %d" % r.lv, fight.bind(k, r.lv), true)
			var b2 := u.button("Level %d" % up, fight.bind(k, up))
			b1.disabled = no
			b2.disabled = no
			box.add_child(b1)
			box.add_child(b2)
			v.add_child(u.card(full(k), "%s.\nLevel %d: %d gold, %d experience. Level %d: %d gold, %d experience." % [w[0], r.lv, p.gold, p.xp, up, q.gold, q.xp], box, w[1], "skull"))
		else:
			var b := u.button("Face her" if k in ["orsa", "odile", "vespera", "wenna"] else "Face him", fight.bind(k, r.lv), true)
			b.disabled = no
			v.add_child(u.card(full(k), "%s. Not beaten yet." % w[0], b, w[1], "skull"))
