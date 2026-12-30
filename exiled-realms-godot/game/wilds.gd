class_name Wilds extends Node3D
## Life in the open land: waystones, places to discover, chests, grave candles, camps, animals and people met on the road.
const CAMPS := [ # x, z, level, who lives there
	[-160, -62, 3, ["raider", "raider"]], [-96, 12, 2, ["wolf", "wolf"]], [-180, 30, 3, ["wolf", "wolf", "wolf"]], [-230, 100, 4, ["raider", "archer", "raider"]], [-150, 170, 4, ["boar", "boar"]], [-30, 150, 3, ["boar"]], [48, 86, 3, ["wolf", "wolf"]], [110, 100, 3, ["raider", "raider"]], [220, 170, 5, ["raider", "archer", "raider"]], [190, 20, 3, ["boar", "boar"]], [270, 60, 5, ["wolf", "wolf", "wolf"]], [200, -44, 4, ["raider", "archer"]], [90, -44, 3, ["raider", "raider"]], [-290, -10, 5, ["boar", "wolf", "wolf"]], [-280, 160, 5, ["raider", "raider", "archer"]],
	[-70, -96, 7, ["wolf", "wolf"]], [-160, -130, 8, ["revenant", "revenant"]], [-250, -130, 9, ["wolf", "wolf", "wolf"]], [-280, -200, 10, ["revenant", "wisp", "revenant"]], [-150, -190, 9, ["revenant", "revenant"]], [-60, -180, 8, ["wisp", "wisp"]], [60, -176, 8, ["revenant", "wisp"]], [150, -200, 9, ["revenant", "revenant", "wisp"]], [280, -160, 10, ["wolf", "wolf", "wolf"]], [200, -260, 11, ["raider", "archer", "raider"]], [150, -300, 11, ["revenant", "wisp", "revenant"]], [70, -300, 10, ["wisp", "wisp"]], [-60, -290, 10, ["revenant", "revenant", "wisp"]], [-140, -310, 11, ["wolf", "wolf", "wolf"]], [-300, -300, 12, ["revenant", "revenant", "wisp"]], [-180, -400, 12, ["wisp", "wisp", "revenant"]], [-20, -400, 11, ["revenant", "revenant"]], [150, -420, 12, ["revenant", "wisp", "revenant"]], [300, -320, 12, ["wolf", "wolf", "wolf", "wolf"]], [300, -430, 13, ["revenant", "revenant", "wisp", "wisp"]]]
const CHESTS := [[-140.2, 56], [-214.9, 143.8], [-196.9, 161.6], [79, 137], [147, 72], [134, -14], [-255, 31], [-243, -57], [-222, -56], [273.4, -18.9], [14.7, 154.3], [-78, 128], [155.5, 190], [-106, 178], [300, 120], [-300, 90],
	[-138, -148], [122, -246], [-217.9, -260.9], [-202.5, -262.6], [202, -139], [-96.4, -230.9], [10, -344], [-262, -392], [247, -377], [-198, -108], [262, -242], [96, -408], [-108, -434], [112, -100]]
const CANDLES := [[-70, 60], [-170, 72], [-240, 60], [-215, 170], [40, 150], [100, 60], [180, -30], [236, 20], [120, 190], [-120, 130], [-40, 182], [-190, -30], [-60, -140], [-110, -100], [-240, -90], [-170, -300], [-260, -330], [-40, -440], [40, -300], [140, -350], [270, -290], [220, -200], [150, -119], [70, -90]]
const HERDS := [["sheep", -119, 64, 5, 5], ["sheep", 40, 108, 3, 4]]
const DEER := [[60, 60, 3], [-200, 60, 3], [240, 40, 4], [-60, 80, 2], [100, -70, 3], [-300, 130, 3], [170, 140, 3], [-130, -190, 2], [40, -250, 2], [-230, -160, 3], [120, -170, 2], [220, -300, 3], [-120, -370, 3]]
const TALES := [ # people met on the road
	["f04", "Pedlar", "Potions! Slightly used. Don’t ask how. Two for thirty gold.", "sell"],
	["f01", "Traveller", "They’re behind me! I dropped everything and ran!", "help"],
	["f08", "Old man with a cart", "Wheel’s come off. I’m not crying, it’s dusty. Would you lift that side?", "lift"],
	["f05", "Woman with a lantern", "I’m looking for my brother. He has a scar here. …No? Well. I’ve asked four thousand people. You’re the first who stopped.", "talk"],
	["f10", "Gambler", "Heads you win thirty, tails I do. It’s a fair coin. It’s a FAIRLY fair coin.", "coin"]]
## Both lands in one list, so that numbers in old saves stay true.
static var chests_: Array = CHESTS + Vale.CHESTS + Ember.CHESTS + Deep.CHESTS + Sand.CHESTS + Marsh.CHESTS + Winter.CHESTS + Ash.CHESTS + Last.CHESTS
static var candles_: Array = CANDLES + Vale.CANDLES + Ember.CANDLES + Deep.CANDLES + Sand.CANDLES + Marsh.CANDLES + Winter.CANDLES + Ash.CANDLES + Last.CANDLES
static var camps_: Array = CAMPS + Vale.CAMPS + Ember.CAMPS + Deep.CAMPS + Sand.CAMPS + Marsh.CAMPS + Winter.CAMPS + Ash.CAMPS + Last.CAMPS
static var deer_: Array = DEER + Vale.DEER + Ember.DEER + Deep.DEER + Sand.DEER + Marsh.DEER + Winter.DEER + Ash.DEER + Last.DEER
## The lands beside the story, once. Not in the lines above: when those run, their books may not be loaded yet.
static var filled := false
static func fill():
	if filled:
		return
	filled = true
	chests_ += Lands.every("CHESTS")
	candles_ += Lands.every("CANDLES")
	camps_ += Lands.every("CAMPS")
	deer_ += Lands.every("DEER")
## Is this place in a land that is not open yet?
static func shut(x: float) -> bool:
	return not Lands.ready_(x)
## Keep a place inside the edges of the land you are in.
static func inside(x: float, z: float) -> bool:
	return absf(x - Lands.X[Lands.of(x)]) <= 318 and z <= 196 and z >= -448
var camps := {}
var deer := {}
var herd_z := {} # the walking dead near the hero: {"p": Vector2, "f": []}
var next_z := 12. # seconds until the next herd
var wright := {"day": -1, "go": false, "t": 0.} # is tonight one of the nights he walks?
var herd := []
var fires := []
var sites := []
var stone_glow := {}
var t := 0.
var road := {} # the person met on the road, if any
var road_t := 60.
var flash_t := 0.
var region := ""
var lamp_b: OmniLight3D
func _ready():
	name = "Wilds"
	for s in Game.data.sites:
		sites.append({"id": s[0], "n": s[1], "p": Vector3(s[2], 0, s[3]), "r": s[4]})
	for f in Game.data.fires:
		fire(f)
	for h in HERDS:
		for i in h[3]:
			var a: float = i * 2.4
			var b := Beast.new().setup(h[0], Vector3(h[1] + sin(a) * h[4] * .6, 0, h[2] + cos(a) * h[4] * .6), randf_range(.86, 1.06))
			add_child(b)
			herd.append(b)
	for h in Side.HERMITS:
		var f := Game.life.add(h[0], h[1], h[2], h[3], {"job": h[4], "soul": h[5], "s": .72 if h[5][1] == "Ember" else 1.})
		f.guard = true
		f.set_meta("late", 0.)
		f.door = f.position
func fire(f: Array):
	var y: float = Game.H(f[0], f[1]) + (f[3] if f.size() > 3 else 0.)
	var n := Node3D.new()
	n.position = Vector3(f[0], y, f[1])
	add_child(n)
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.5, 2.2) * f[2]
	m.mesh = q
	m.material_override = Life.fire_mat()
	m.position.y = 1.0 * f[2]
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visibility_range_end = 380 if f.size() > 3 else 120
	n.add_child(m)
	var l := OmniLight3D.new()
	l.light_color = Color("#ff9a4a")
	l.light_energy = 2.
	l.omni_range = 11 * minf(1.6, f[2])
	l.position.y = 1.3
	l.distance_fade_enabled = true
	l.distance_fade_begin = 40
	l.distance_fade_length = 14
	n.add_child(l)
	n.set_meta("l", l)
	if f.size() > 3:
		n.visible = false
		n.set_meta("beacon", true)
	fires.append(n)
func beacon():
	for n in fires:
		if n.has_meta("beacon"):
			n.visible = true
			Game.fx.burst(n.position, 60, "#ffb060", 8, 3, .3, 1.6, -1)
# --- things to touch ---
func begin():
	clear()
	for n in fires:
		if n.has_meta("beacon"):
			n.visible = Quests.fin("w12") or (Quests.on("w12") and Game.I.quests.at("w12") > 1)
	for p in Game.I.props.duplicate():
		if p.o.has("wild"):
			Game.I.unprop(p)
	stone_glow = {}
	for i in Game.data.shrines.size():
		var s: Array = Game.data.shrines[i]
		if shut(s[0]):
			continue
		var g := Node3D.new()
		var b: MeshInstance3D = Game.I.shape(Quests.ball(.15), Boss.glow("#ff9a4a", 4) if i in Game.S.lit else Quests.flat("#2a2622"), Vector3(0, .82, 0))
		g.add_child(b)
		Game.I.prop(s[0], s[1], "Rest at the waystone" if i in Game.S.lit else "Wake the waystone", stone.bind(i), {"wild": 1, "node": g, "mark": false, "stone": i})
		stone_glow[i] = b
	for i in chests_.size():
		if not shut(chests_[i][0]):
			chest(i)
	for i in candles_.size():
		if not shut(candles_[i][0]):
			candle(i)
func near_stone(i: int) -> String:
	var s: Array = Game.data.shrines[i]
	var b := ""
	var d := 1e9
	for q in sites:
		var e := Vector2(q.p.x - s[0], q.p.z - s[1]).length()
		if e < d:
			d = e
			b = q.n
	return "Moonpetal" if i == 26 else "Hearthcross" if i == 0 else "Lantern Hollow" if i == 1 else b
func stone(p: Dictionary, i: int):
	Game.S.altar = i # here he wakes up if he falls
	if i in Game.S.lit:
		Game.I.save()
		Game.ui.stone = i
		Game.ui.screen("stone")
		return
	Game.S.lit.append(i)
	p.label = "Rest at the waystone"
	stone_glow[i].material_override = Boss.glow("#ff9a4a", 4)
	Game.fx.play("ember")
	Game.fx.burst(p.pos + Vector3.UP * .9, 40, "#ffae5a", 3, 2, .12, 1.2, -1)
	Game.ui.toast(near_stone(i), "The waystone is awake. If you fall, you wake here. You can travel between waystones you have touched.", 4)
	Game.I.add_xp(20)
	Deeds.check()
	Game.I.save()
## The woken waystone he is standing at, or -1.
func beside() -> int:
	for i in Game.S.lit:
		var s: Array = Game.data.shrines[int(i)]
		if Vector2(s[0] - Game.P.position.x, s[1] - Game.P.position.z).length() < 5. and Game.I.home == null:
			return int(i)
	return -1
## From one woken waystone to another, and no other way.
func travel(i: int):
	if beside() < 0 or not (i in Game.S.lit or float(i) in Game.S.lit):
		return
	var s: Array = Game.data.shrines[i]
	Game.S.altar = i
	var go := func():
		Game.I.go_to(Vector3(s[0] + sin(s[2]) * 2.2, 0, s[1] + cos(s[2]) * 2.2), s[2] + PI)
		Game.ui.toast(near_stone(i), "", 3)
		Game.fx.play("ward")
	if Lands.of(s[0]) == Lands.now():
		go.call()
	else: # another land has to be loaded: behind a dark curtain
		Game.ui.fade_in(go)
## Three days after it was opened, a chest has something in it again. Not the first treasure, but some gold and now and then a potion or ore.
const REFILL := 3
static func empty(i: int) -> bool:
	if not (i in Game.S.chests or float(i) in Game.S.chests):
		return false
	return int(Game.S.day) < int(Game.S.chest_day.get(str(i), 0)) + REFILL
func refill():
	for p in Game.I.props.duplicate():
		if p.o.has("chest") and p.label == null and not empty(p.o.chest):
			Game.I.unprop(p)
			chest(p.o.chest)
func chest(i: int):
	var open_ := empty(i)
	var g := Node3D.new()
	var w: Material = load("res://mat/wood.tres")
	var ir: Material = load("res://mat/iron.tres")
	g.add_child(Game.I.shape(Quests.bx(.95, .42, .58), w, Vector3(0, .25, 0)))
	for x in [-.36, .36]:
		g.add_child(Game.I.shape(Quests.bx(.07, .46, .61), ir, Vector3(x, .25, 0)))
	var lid := Node3D.new()
	lid.position = Vector3(0, .46, -.28)
	g.add_child(lid)
	var c := Quests.cyl(.29, .29, .95, 14)
	var m: MeshInstance3D = Game.I.shape(c, w, Vector3(0, .0, .28))
	m.rotation.z = PI / 2
	m.scale = Vector3(.62, 1, 1)
	lid.add_child(m)
	lid.add_child(Game.I.shape(Quests.bx(.12, .16, .05), ir, Vector3(0, -.02, .58)))
	if open_:
		lid.rotation.x = -1.5
	var p := Game.I.prop(chests_[i][0], chests_[i][1], null if open_ else "Open the chest", Callable(), {"wild": 1, "node": g, "mark": false, "chest": i})
	g.rotation.y = i * 1.7
	p.use = func(_p):
		p.label = null
		var again: bool = i in Game.S.chests or float(i) in Game.S.chests
		if not again:
			Game.S.chests.append(i)
		Game.S.chest_day[str(i)] = int(Game.S.day)
		var tw := create_tween()
		tw.tween_property(lid, "rotation:x", -1.5, .5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Game.fx.play("pick")
		Game.fx.burst(p.pos + Vector3.UP * .5, 26, "#ffd27a", 2.4, 2, .08, 1, 1)
		var far: bool = chests_[i][1] < -70 or Lands.of(chests_[i][0]) > 0
		var gold := roundi((randi_range(40, 90) if far else randi_range(18, 45)) * Game.boon("gold"))
		Game.S.gold += gold
		var more := ""
		if again:
			more = Loot.give("p:1") if randf() < .3 else Loot.give("o:1") if randf() < .15 else ""
		elif i % 5 == 0:
			more = Loot.give("o:2")
		elif i % 3 == 0:
			more = Loot.give("o:1")
		elif i % 2 == 0:
			more = Loot.give("p:1")
		Game.ui.say("%d gold%s" % [gold, ", " + more if more else ""], 3.5)
		Deeds.check()
		Game.I.save()
func candle(i: int):
	var on: bool = i in Game.S.candles or float(i) in Game.S.candles
	var p: Dictionary = Game.I.quests.thing("candle", candles_[i], {}, on)
	p.g.add_child(Game.I.shape(Quests.bx(.6, .9, .18), load("res://mat/dstone.tres"), Vector3(0, .35, -.35)))
	p.o.erase("made")
	p.o.erase("sq")
	p.o["wild"] = 1
	if p.mk:
		p.mk.visible = false
	p.label = null if on else "Light the grave candle"
	p.use = func(_p):
		Game.S.candles.append(i)
		Game.I.unprop(p)
		candle(i)
		Game.fx.play("ember")
		Game.I.add_xp(15 + 2 * int(Game.S.level))
		Game.ui.say(["Somebody carved ‘sorry’ here, very small.", "No name. Only a drawing of a horse.", "‘Here lies my best friend. He owes me a hat.’", "The stone is warm.", "‘She was seven. She was very loud.’", "Two names. One date.", "‘Do not be sad. I was ninety-four.’", "Fresh flowers. Nobody lives near here."][i % 8] + "  %d of %d." % [Game.S.candles.size(), candles_.size()], 5)
		Deeds.check()
		Game.I.save()
func clear():
	var N := Game.I.party # what is near a friend stays
	if not N.guest():
		for k in camps.keys():
			if N.guarded(camps_[k][0], camps_[k][1]):
				continue
			for f in camps[k].f:
				if is_instance_valid(f) and f.hp > 0:
					f.gone()
			camps.erase(k)
		for k in deer.keys():
			if N.guarded(deer_[k][0], deer_[k][1]):
				continue
			for f in deer[k]:
				if is_instance_valid(f) and f.hp > 0:
					f.gone()
			deer.erase(k)
		if not herd_z.is_empty() and not N.guarded(herd_z.p.x, herd_z.p.y):
			for f in herd_z.f:
				if is_instance_valid(f) and f.hp > 0:
					f.gone()
			herd_z = {}
		if is_instance_valid(Game.I.legend):
			if not N.guarded(Game.I.legend.position.x, Game.I.legend.position.z):
				Game.I.legend.gone()
				Game.I.legend = null
		else:
			Game.I.legend = null
	bye()
func bye():
	if road.has("f") and is_instance_valid(road.f):
		road.f.queue_free()
	if road.has("p") and road.p in Game.I.props:
		Game.I.unprop(road.p)
	road = {}
# --- every step ---
func tick(dt: float):
	var P := Game.P
	var G := Game.I
	for b in herd:
		b.tick(dt)
	if road.has("f"):
		road.f.tick(dt)
	t -= dt
	flash_t += dt
	for n in fires:
		var l: OmniLight3D = n.get_meta("l")
		l.light_energy = (1.5 + 1.6 * maxf(Game.life.n, Game.forest(n.position.z))) * (.88 + .12 * sin(flash_t * 9 + n.position.x))
	if t > 0:
		return
	t = .5
	var here := Vector2(P.position.x, P.position.z)
	# a new place
	for s in sites if G.home == null else []:
		if not s.id in Game.S.found and here.distance_to(Vector2(s.p.x, s.p.z)) < s.r + 7:
			Game.S.found.append(s.id)
			G.add_xp(25 + 4 * int(Game.S.level))
			Game.ui.toast(s.n, "You found a new place. %d of %d." % [Game.S.found.size(), sites.size()], 4.5)
			Game.fx.play("gem")
			Deeds.check()
			G.save()
			break
	var N := G.party
	if N.guest() or G.boss or G.mini or not G.fight.is_empty() or Game.S.step < G.at("prologue_2"):
		return
	# camps wake up when you come near and are left alone when you go
	for i in camps_.size():
		var c: Array = camps_[i]
		var d := N.reach(c[0], c[1])
		if camps.has(i):
			if d > 120:
				for f in camps[i].f:
					if is_instance_valid(f) and f.hp > 0:
						f.gone()
				if camps[i].beaten and flash_t < camps[i].get("back", 0.): # half a day of peace, then somebody moves in again
					continue
				camps.erase(i)
			elif not camps[i].beaten and not camps[i].f.any(func(f): return is_instance_valid(f) and f.hp > 0):
				camps[i].beaten = true
				camps[i].back = flash_t + 480.
				var g := roundi((12 + 5 * c[2]) * Game.boon("gold"))
				if not N.live() or here.distance_to(Vector2(c[0], c[1])) < 120:
					Game.S.gold += g
				N.gift(g, 0, 0, Vector3(c[0], 0, c[1]))
				N.tell("The camp is quiet. You find %d gold." % g if c[3].has("raider") else "The path is safe again.", 3)
				if randf() < .25:
					G.spoils.put("p:1", Vector3(c[0], Game.H(c[0], c[1]), c[1]))
		elif d < 66 and d > 24 and G.quests.live.values().filter(func(L): return L.foes.size() > 0 and (N.alone() or L.foes.any(func(f): return is_instance_valid(f) and Vector2(f.position.x - c[0], f.position.z - c[1]).length() < 90))).is_empty() and Game.S.step >= G.at("prologue_3"):
			camps[i] = {"f": [], "beaten": false}
			for q in c[3].size():
				var f := G.spawn(c[3][q], c[0] + sin(q * 2.2) * 3., c[1] + cos(q * 2.2) * 3., G.foe_level(c[2]))
				G.push_out(f, .6)
				f.home = f.position
				camps[i].f.append(f)
			if Game.S.spoil.any(func(q): return int(q[1]) == i): # a chief sits here, and he has something
				var k := Spoils.kind(i)
				var f := Foe.new().setup(k, c[0], c[1], G.foe_level(c[2] + 1)).grow([Spoils.CHIEF[k][0], Spoils.chief(i), 1.2, 2.3])
				G.add_child(f)
				f.reset_physics_interpolation()
				G.push_out(f, .7)
				f.home = f.position
				f.set_meta("camp", i)
				camps[i].f.append(f)
	night(eye_())
	# deer, and the legendary animals
	for i in deer_.size():
		var c: Array = deer_[i]
		var d := N.reach(c[0], c[1])
		if deer.has(i):
			if d > 130:
				var some := false
				for f in deer[i]:
					if is_instance_valid(f) and f.hp > 0:
						some = true
						f.gone()
				if some or randf() < .003: # an empty meadow fills again, slowly
					deer.erase(i)
		elif d < 74 and d > 30:
			deer[i] = []
			for q in c[2]:
				var f := G.spawn("scav" if Lands.of(c[0]) in [7, 8] else "ibex" if Lands.of(c[0]) == 6 else "deer", c[0] + sin(q * 2.4) * 5., c[1] + cos(q * 2.4) * 5., clampi(int(Game.S.level), 1, 12))
				G.push_out(f, .6)
				f.home = f.position
				deer[i].append(f)
	if is_instance_valid(G.legend) and G.legend.hp > 0:
		if G.legend.id == "wright":
			if N.reach(G.legend.position.x, G.legend.position.z) > 120:
				G.legend.gone()
				G.legend = null
		elif not G.legend.awake and N.reach(G.legend.position.x, G.legend.position.z) > 130 or (not G.legend.awake and not Hunts.due(G.legend.id)):
			G.legend.gone()
			G.legend = null
	else:
		G.legend = null
		for k in Hunts.LIST:
			var q: Dictionary = Hunts.LIST[k]
			var d := N.reach(q.at[0], q.at[1])
			if d < 90 and d > 20 and Hunts.due(k):
				var f := Hunts.new().from_list(k)
				G.add_child(f)
				f.reset_physics_interpolation()
				G.push_out(f, 1.)
				f.home = f.position
				G.legend = f
				N.shout(q.n, q.t + " is near.", 4)
				Game.fx.play("howl" if q.fur == "wolf" else "whisper")
				Game.ui.tip("legend")
				break
	# somebody on the road now and then
	if G.home or G.state != "play":
		return
	road_t -= .5
	if road.has("f"):
		if here.distance_to(Vector2(road.f.position.x, road.f.position.z)) > 90:
			bye()
			road_t = randf_range(70, 140)
	elif road_t <= 0 and not Game.in_town(P.position) and Vector2(P.position.x, P.position.z + 112).length() > 40:
		meet()
## One of the players: the dead do not only come for the host.
var turn_ := 0
func eye_() -> Vector2:
	var l: Array = Game.I.party.eyes()
	turn_ = (turn_ + 1) % 100000
	var v: Vector3 = l[turn_ % l.size()]
	return Vector2(v.x, v.z)
## Night: the dead. Herds of shamblers, runners and bloated ones, and now and then the one who walks alone.
func night(here: Vector2):
	var G := Game.I
	var S := Game.S
	var dark: bool = Game.life.n > .55 and S.step > G.at("prologue_3b") and S.weapon >= 0
	if not herd_z.is_empty():
		var l: Array = herd_z.f.filter(func(f): return is_instance_valid(f) and f.hp > 0)
		if not dark and not herd_z.get("hunt"): # the sun takes them
			for f in l:
				Game.fx.burst(f.position + Vector3.UP, 24, "#b8b0a0", 2.4, 1.2, .16, 1., -.6)
				f.gone()
			if l.size():
				Game.ui.say("Sunrise. The dead fall apart.", 3)
			herd_z = {}
			return
		if l.is_empty():
			herd_z = {}
			next_z = randf_range(20, 40)
			return
		if Game.I.party.reach(herd_z.p.x, herd_z.p.y) > 110:
			for f in l:
				f.gone()
			herd_z = {}
			next_z = 10.
			return
		for v in Game.I.party.eyes(): # toward whoever is nearest
			if herd_z.p.distance_to(Vector2(v.x, v.z)) < herd_z.p.distance_to(here):
				here = Vector2(v.x, v.z)
		var to: Vector2 = (here - herd_z.p).normalized().rotated(sin(flash_t * .13) * .9) # they drift your way, but not straight
		var q: Vector2 = herd_z.p + to * .55
		if Game.wet(q.x, q.y) < .2 and not Game.in_town(Vector3(q.x, 0, q.y)):
			herd_z.p = q
		for f in l:
			if f.awake:
				herd_z.p = herd_z.p.lerp(Vector2(f.position.x, f.position.z), .06)
	elif dark:
		next_z -= .5
		if next_z <= 0:
			var p := edge(here, 40, 52)
			if p == Vector2.INF:
				next_z = 4.
			else:
				raise_herd(p)
				var way: String = ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"][wrapi(roundi((p - here).angle() / (PI / 4)), 0, 8)]
				G.party.shout("A horde of the dead", "They are close, to the %s." % way, 3.5)
	if dark and int(S.day) != wright.day:
		wright = {"day": int(S.day), "go": randf() < .22 and S.level >= 6, "t": randf_range(15, 50)}
	if dark and wright.go and G.legend == null and herd_z.is_empty():
		wright.t -= .5
		if wright.t <= 0:
			var p := edge(here, 34, 44)
			if p != Vector2.INF:
				wright.go = false
				lone(p)
	if is_instance_valid(G.legend) and G.legend.id == "wright" and not dark:
		Game.fx.burst(G.legend.position + Vector3.UP, 40, "#c07aff", 4, 1.4, .16, 1.)
		G.legend.gone()
		G.legend = null
## A dry, open place in the dark, away from the villages.
func edge(here: Vector2, a: float, b: float) -> Vector2:
	for k in 14:
		var p := here + Vector2.from_angle(randf() * TAU) * randf_range(a, b)
		if not inside(p.x, p.y) or Game.wet(p.x, p.y) > .05 or absf(Game.H(p.x, p.y) - Game.H(here.x, here.y)) > 9:
			continue
		if Lands.town(Vector3(p.x, 0, p.y)) or Vector2(p.x, p.y - 4).length() < 62 or Game.I.party.reach(p.x, p.y) < a - 8. or Vector2(p.x, p.y + 112).length() < 44 or p.distance_to(Game.AR) < 44:
			continue
		return p
	return Vector2.INF
func raise_herd(p: Vector2, n := 0, hunt := false):
	var S := Game.S
	if n == 0:
		n = clampi(4 + int(S.level) / 4, 4, 8)
	herd_z = {"p": p, "f": [], "hunt": hunt}
	for i in n:
		var k := "z3" if i == 0 and S.level >= 7 else "z2" if i % 3 == 1 and S.level >= 5 else "z1"
		var o := Vector2.from_angle(i * 2.4) * (1.2 + i * .62)
		var f := Game.I.spawn(k, p.x + o.x, p.y + o.y, Game.I.foe_level((Lands.FOE[Lands.of(p.x)] if Lands.of(p.x) else 6 if p.y > -70 else 12) if not hunt else 60))
		if hunt:
			f.awake = true
			Game.fx.burst(f.position, 12, "#6a5a48", 2.4, 1.4, .18, .8, 5)
		Game.I.push_out(f, .5)
		f.home = Vector3(o.x, 0, o.y) # its own place inside the herd
		f.pack = herd_z
		herd_z.f.append(f)
	Game.fx.play("die", .6)
	Game.ui.tip("dead")
func lone(p: Vector2):
	var f := Hunts.new().from_list("wright")
	f.position = Vector3(p.x, Game.H(p.x, p.y), p.y)
	f.home = f.position
	Game.I.add_child(f)
	f.reset_physics_interpolation()
	Game.I.legend = f
	Game.I.party.shout("The Gravewright", "He Dug Them All. He is walking tonight.", 4.5)
	Game.fx.play("bell")
	Game.ui.tip("wright")
func meet():
	road_t = 20.
	var P := Game.P
	for k in 8:
		var a := P.yaw + randf_range(-.8, .8)
		var x := P.position.x + sin(a) * 34
		var z := P.position.z + cos(a) * 34
		if not inside(x, z) or Game.wet(x, z) > .05 or absf(Game.H(x, z) - P.position.y) > 7:
			continue
		var w: Array = TALES.pick_random()
		var f := Folk.new().setup(w[0], x, z, a + PI, {"job": "w_stand", "story": true})
		f.soul = []
		add_child(f)
		Game.I.push_out(f, .7)
		f.reset_physics_interpolation()
		var p := Game.I.prop(f.position.x, f.position.z, "Talk to the " + w[1].to_lower() if w[3] != "coin" else "Talk to the gambler", Callable(), {"wild": 1, "y": 2.5, "c": "#8ad0ff"})
		road = {"f": f, "p": p}
		p.use = func(_p): chat(w, f, p)
		return
func chat(w: Array, f: Folk, p: Dictionary):
	var S := Game.S
	var U := Game.ui
	var pay := func(g: int, x: int, t_: String):
		S.gold += g
		Game.I.add_xp(x)
		U.say(t_, 4.5)
		Game.fx.play("pick")
	p.label = null
	if p.mk:
		p.mk.visible = false
	match w[3]:
		"sell":
			U.scene(f, w[1], [[w[1], w[2]]], [["Buy two for 30 gold" if S.gold >= 30 else "I have no money", "Pleasure doing business. Don’t shake them." if S.gold >= 30 else "Ha! Nor have I."], ["No, thank you.", "Your loss. Probably."]], func(k): if k == 0 and S.gold >= 30: S.gold -= 30; Loot.give("p:2"); U.say("Two health potions.", 3))
		"help":
			U.scene(f, w[1], [[w[1], w[2]]], [], func(_k):
				for i in 3:
					var a := Game.P.yaw + PI + (i - 1) * .5
					Game.I.spawn(("wolf" if Game.P.position.z > -60 else "revenant") if Lands.now() == 0 else Lands.CHIEF[Lands.now()], Game.P.position.x + sin(a) * 15, Game.P.position.z + cos(a) * 15, Game.I.foe_level(Lands.FOE[Lands.now()] if Lands.now() else 5 if Game.P.position.z > -60 else 10), true)
				p.label = "Talk to the traveller"
				p.use = func(_q): if Game.I.foes().any(func(x): return x.awake and x.hp > 0): U.say("“They’re still here!”", 2) else: p.label = null; pay.call(35 + 6 * int(S.level), 60 + 8 * int(S.level), "“I’d nothing to steal, you know. I just didn’t want to be alone when it happened.” She gives you what she has."))
		"lift":
			U.scene(f, w[1], [[w[1], w[2]]], [["Lift the cart.", "Up she goes! You’re stronger than my son, and he’s a horse. Well. He behaves like one."]], func(_k): pay.call(15 + 2 * int(S.level), 30 + 5 * int(S.level), "He gives you a few coins and half a pie."))
		"talk":
			U.scene(f, w[1], [[w[1], w[2]]], [["I’ll look for him.", "That’s four thousand and one people looking. It’s getting to be quite a crowd."], ["What’s his name?", "Arlo. …Thank you. Nobody ever asks his name."]], func(_k): pay.call(0, 50 + 6 * int(S.level), "She walks on. The lantern gets smaller for a long time."))
		"coin":
			U.scene(f, w[1], [[w[1], w[2]]], [["Heads." if S.gold >= 30 else "I have no money.", "Up it goes…" if S.gold >= 30 else "Then you’re already ahead of me."], ["I don’t gamble.", "Wise. Terribly dull, but wise."]], func(k):
				if k == 0 and S.gold >= 30:
					if randf() < .5: pay.call(30, 5, "Heads! He looks at the coin as if it has betrayed him.")
					else: pay.call(-30, 5, "Tails. “Fairly fair,” he says."))
