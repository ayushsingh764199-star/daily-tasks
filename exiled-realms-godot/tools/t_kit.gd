extends RefCounted
## What the design kit asks for and 1.0.0 added: its people, side quests, shop, animals, weather, music, a controller, and the way home of each hero. tests.gd -- kit
var T; var g
func ok(c: bool, t: String): T.ok(c, t)
func wait(n: int): for i in n: g.P.inv = 9.; await T.physics_frame
func joy(b: int, down := true): var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = down; g.pad._input(e)
func stick(a: int, v: float): var e := InputEventJoypadMotion.new(); e.axis = a; e.axis_value = v; g.pad._input(e)
func run(t):
	T = t; g = Game.I; g.testing = true
	var s = g.FRESH.duplicate(true); s.step = g.at("ch02_5"); s.level = 24; s.gold = 5000; s.weapon = 1; s.pos = [0, 20]; s.time = 11.; g.begin(s); g.state = "play"; var S = g.S; var P = g.P; var Q = g.quests; await wait(20)
	# --- the 45 side quests of the kit, by name
	var names := {}; for id in Q.all: names[str(Q.all[id].t).to_lower().replace("’", "'")] = id
	for w in g.D.SIDE: names[str(w.title).to_lower().replace("’", "'")] = w.id
	for w in ["Lost Stable Bell", "The Mill's Last Turn", "Hearthcross Lanterns", "Watchman's Rounds", "Wraith Stag's Trail", "The Hollow Herb", "Bridge of Petals", "The Herbal Basket", "Stolen Wind Chime", "Safe Heat", "Ashen Supply Route", "The Cooled Ingot", "Prism Lamps", "Cartographer's Descent", "Lost Freight", "Caravan of the Dunes", "Oasis Keeper", "The Hidden Archive", "Missing Nets", "Poison's Antidote", "The Stage Lantern", "Cold Supply", "The Old Pass", "Avalanche Watch", "Names in the Ash", "The Last Clinic", "Ward Inspection", "Spore Lanterns", "Glimmerfox's Refuge", "Poisonous Lookalike", "Canopy Crossing", "The Lost Temple Tablet", "Herbal Remedy", "Caravan Guard", "The Dry Well", "Herd Passage", "Broken Track", "Gem of the Quarry", "Cliffside Rescue", "Sailmaker's Request", "Compass Beneath the Waves", "Turtle Shore", "Icehaven Supplies", "Mast in the Mist", "Ice Nets"]:
		ok(names.has(w.to_lower()), "the kit's side quest is here: " + w)
	g.go_to(Vector3(-2000, 0, 30.), 0.); await wait(5); g.go_to(Vector3(0, 0, 20.), 0.); await wait(5)
	for id in ["g21", "g22", "w21", "w22", "v21", "v22", "v23"]: ok(Q.can(id), id + " can be taken"); ok(Q.person(Q.all[id].by) != null, "%s is given by %s" % [id, Q.all[id].by])
	# --- the shop
	g.state = "paused"; g.ui.screen("shop"); var ids: Array = g.D.SHOP.map(func(q): return q.id)
	for k in ["health_small", "health_large", "mana_small", "antidote", "ward_tonic", "revive_salve", "style_dye", "rare_ore"]:
		ok(k in ids and S.stock.has(k), "the shop sells " + k); var was: int = S.ore if k == "rare_ore" else S.pots[k]; var gold: int = S.gold; var q = g.D.SHOP[ids.find(k)]; g.ui.buy(q); ok((S.ore if k == "rare_ore" else S.pots[k]) == was + 1 and S.gold == gold - int(q.price), k + " can be bought")
	g.ui.close(); g.state = "play"
	P.hp = Game.stat().hp * .3; var small: int = S.pots.health_small; P.potion(); ok(S.pots.health_large == 0 and S.pots.health_small == small, "badly hurt, the flask takes the greater potion"); var h0: float = P.hp; await wait(260); ok(P.hp > h0 + Game.stat().hp * .40, "it gives back 45%%"); P.pot = 0.; P.regen.clear()
	P.inv = 0.; P.hp = Game.stat().hp; P.hurt(300., null); var d1: float = Game.stat().hp - P.hp; P.inv = 0.; P.hp = Game.stat().hp; P.tonic = 45.; P.hurt(300., null); ok(Game.stat().hp - P.hp < d1, "a ward tonic softens a blow (%d, %d)" % [d1, Game.stat().hp - P.hp]); P.tonic = 0.; P.hp = Game.stat().hp
	S.wear[1] = "a:1:1:hp"; S.dye = 2; Gear.fresh(); var v4 = P.a.mats[0].get_shader_parameter("suit"); ok(v4[1].y > v4[1].x, "dye colours the pieces"); S.dye = 0; Gear.fresh()
	# --- an old save has room for the new goods
	var old = g.FRESH.duplicate(true); old.pots = {"health_small": 3, "mana_small": 1}; old.stock = {"health_small": 2, "mana_small": 1, "rare_ore": 1}; old.erase("dye"); Game.write_save(old, "user://kit_"); var back = g.load_save("user://kit_"); ok(back.pots.health_small == 3 and back.pots.health_large == 0 and back.stock.antidote == 8 and back.dye == 0, "an old save gets the new goods")
	# --- animals
	for i in 8:
		g.go_to(Vector3(-2000. * i, 0, 30.), 0.); await wait(6); ok(g.fauna != null and g.fauna.land == i and g.fauna.all.size() >= 3, "%s has its animals (%d)" % [Lands.NAME[i], g.fauna.all.size() if g.fauna else 0])
		for b in g.fauna.all: ok(Game.wet(b.position.x, b.position.z) < .3, "%s in %s stands on dry ground" % [b.kind, Lands.NAME[i]])
	# --- the sky
	var kinds := {}; for d in range(1, 30): for h in 8: kinds[Weather.at(0, d, h * 3.)] = 1
	ok(kinds.size() == 4, "the grassland has four kinds of sky"); ok(Weather.at(0, 1, 8.) == Weather.CLEAR, "the first morning is fine"); ok(Weather.at(4, 3, 9.) == Weather.CLEAR, "no rain in the desert")
	g.go_to(Vector3(0, 0, 20.), 0.); await wait(5); var dens0: float = g.env.fog_density; g.weather.forced = Weather.FOG; await wait(int(Weather.BLEND * 60) + 30); ok(g.weather.fog > .95 and g.env.fog_density > dens0 + .008, "fog comes"); g.weather.forced = Weather.RAIN; await wait(int(Weather.BLEND * 60) + 30); ok(g.weather.drops.emitting and g.weather.sound.playing, "rain falls and can be heard")
	g.weather.forced = Weather.CLEAR; await wait(int(Weather.BLEND * 60) + 60); ok(not g.weather.drops.emitting and not g.weather.sound.playing, "and it stops"); g.weather.forced = -1
	# --- a turn to strike can never be lost: two enemies are left behind in the middle of a blow, and the next one still strikes
	g.S.time = 11.; g.go_to(Vector3(60., 0, 60.), 0.); await wait(10); var l := []
	for i in 2: var q = Foe.new().setup("raider", 61.5 + i, 61., 5, true); g.add_child(q); q.summoned = false; q.home = q.position; l.append(q)
	for i in 900: await wait(1); P.hp = 9e3; if l.all(func(q): return q.tok): break
	ok(Foe.turns() >= 1, "enemies take turns"); g.go_to(Vector3(-150., 0, 90.), 0.); await wait(40); ok(Foe.turns() == 0, "whoever is left behind holds no turn")
	var q3 = Foe.new().setup("raider", -148.5, 91., 5, true); g.add_child(q3); var struck := false
	for i in 900: await wait(1); struck = struck or q3.hsm.now == "strike"
	ok(struck, "and the next one strikes"); q3.gone(); for q in l: if is_instance_valid(q): q.gone()
	P.hp = Game.stat().hp; await wait(5)
	# --- a controller
	var p0: Vector3 = P.position; stick(JOY_AXIS_LEFT_Y, -1.); await wait(50); ok(P.position.distance_to(p0) > 1.5, "the left stick walks"); stick(JOY_AXIS_LEFT_Y, 0.); await wait(20); ok(P.inp == Vector2.ZERO, "and lets go")
	var y0: float = g.cam_yaw; stick(JOY_AXIS_RIGHT_X, 1.); await wait(20); ok(absf(angle_difference(y0, g.cam_yaw)) > .1, "the right stick looks"); stick(JOY_AXIS_RIGHT_X, 0.)
	joy(JOY_BUTTON_X); await wait(3); joy(JOY_BUTTON_X, false); await wait(3); ok(not P.move.is_empty(), "X strikes"); await wait(70); joy(JOY_BUTTON_A); await wait(4); ok(P.air, "A jumps"); await wait(90); joy(JOY_BUTTON_LEFT_SHOULDER); await wait(3); ok(P.crouch, "LB crouches"); joy(JOY_BUTTON_LEFT_SHOULDER); await wait(3)
	joy(JOY_BUTTON_START); await wait(5); ok(g.ui.open == "menu" and g.pad.pick != null, "Start opens the menu, with a frame on a button"); var f0 = g.pad.pick; joy(JOY_BUTTON_DPAD_RIGHT); await wait(3); ok(g.pad.pick != f0, "the cross moves the frame"); joy(JOY_BUTTON_B); await wait(3); ok(g.state == "play" and g.ui.open == "", "B goes back"); joy(JOY_BUTTON_BACK); await wait(3); ok(g.ui.open == "map", "Select opens the map"); joy(JOY_BUTTON_B); await wait(3); g.pad.on = false
	# --- music for everybody
	for h in Heroes.ORDER: ok(ResourceLoader.exists("res://audio/music/h_%s.ogg" % h), h + " has music"); g.fx.sing("meadow"); g.state = "paused"; g.ui.screen("hero:" + h); ok(g.fx.song == "h_" + h, "it plays on the page of " + h); g.ui.close(); ok(g.fx.song == "meadow", "and stops afterwards"); g.state = "play"
	# --- the end, once for each hero: that one goes last, and every picture can be shown
	g.S.step = g.at("end"); g.S.gems = Lands.GEM.slice(0, 8); g.go_to(Vector3(-16000, 0, 80.), 0.); await wait(10)
	for h in Heroes.ORDER:
		g.become(h); await wait(4); ok(Homeward.order_()[-1] == h, h + " goes home last"); var L: Array = Homeward.home9(); var done := [false]; Film.run(L, func(): done[0] = true); var seen := 0
		for i in L.size():
			if g.film == null: break
			await wait(3); seen += 1; ok(g.film.cast.size() > 0 or i >= L.size() - 1, "%s, picture %d has somebody in it" % [h, i]); g.film.next()
		await wait(6)
		if g.film: g.film.skip()
		await wait(6); ok(seen == L.size() and done[0], "the way home of %s has %d of %d pictures" % [h, seen, L.size()])
	g.become("kael"); g.state = "play"; await wait(5)
	# --- a second exile starts at home, and a fall leads back there, not to the last realm
	g.S.altar = 95; g.S.lit = [0, 95]; g.state = "play"; g.again(); await wait(5); ok(Lands.of(g.wake_at().x) == 0 and g.wake_at().length() < 60., "in the second exile he wakes up in Hearthcross"); g.S.exile = 0
	# --- guardians rise with a stronger hero, up to the level in the kit, and never past it
	g.S.level = 54; ok(Game.met(57, 6) == 57, "Abaddon is 57 for a hero of his level"); g.S.level = 63; ok(Game.met(57, 6) == 61, "61 for one of 63"); g.S.level = 90; ok(Game.met(57, 6) == 65, "and 65, as in the kit, for everybody above"); ok(Game.met(15, 0) == 15, "Morthael stays 15")
	var Mi = load("res://game/mini.gd"); var ex: int = g.S.exile; g.S.exile = 0; ok(Mi.tamed("garrick", 74, 58000., 1900.) == Vector2.ONE, "nobody is softened the first time")
	g.S.exile = 1; var so: Vector2 = Mi.tamed("garrick", 74, 58000., 1900.); ok(absf(so.x * 58000. - 29000.) < 5. and absf(so.y * 1900. - 525.) < 2., "Garrick at 74 is as strong as his neighbours there"); ok(Mi.tamed("garrick", 74, 20000., 300.) == Vector2.ONE, "and nobody is made stronger"); g.S.exile = ex
	var lit0: Array = g.S.lit; var alt0 = g.S.altar; g.S.lit = range(g.data.shrines.size()); g.S.altar = 0
	for k in [25, load("res://game/caldera.gd").first_stone(), load("res://game/desert.gd").first_stone(), load("res://game/frost.gd").first_stone(), load("res://game/waste.gd").first_stone(), load("res://game/exile.gd").first_stone(), Lands.first(9)]:
		g.S.altar = 0; Game.arrive(k); ok(g.S.altar == k, "whoever rides into a land wakes up there, also when all stones are awake: %d" % k); Game.S.altar = k + 1; Game.arrive(k); ok(g.S.altar == k + 1, "but at the last stone he touched, if it is in this land")
	g.S.lit = lit0; g.S.altar = alt0
