class_name Guide
## Everything that tells the player what to do: first-time hints, the guide page and the side quest page.
const TIPS := {
	"seaice": ["The ice is thin, and the storm is honest", "When you hear a crack, look down: a ring shows where the ice will break. Get out of it. When a storm comes, stand near a lamp, a house or a fire until it is over. The bright lumps in the air are words that froze: walk up to one and it says what it had to say. This land is beside the story: come when you are about level 45.", "trail"],
	"savanna": ["They are asleep on their feet", "Ten thousand animals stand round the great tree. If you run past them, the nearest ones start, and then they come through: walk or crouch near them, or get out of the ring on the ground. A small whirlwind only wants to play, but keep out of its way. This land is beside the story: come when you are about level 35.", "trail"],
	"atoll": ["The sea remembers", "The sea has gone out, so you can walk on its floor. When the harbour bell rings three times, a wave is coming in from the north: get up on an island or a causeway stone, or jump over it. This land is beside the story: come when you are about level 32.", "trail"],
	"badland": ["Walk softly", "Stone figures with big ears stand beside the roads. Whoever runs past one wakes it. Crouch, or walk slowly, and it stays asleep. When dust falls and a ring appears on the ground, step out of it: rocks are coming. This land is beside the story: come when you are about level 28.", "trail"],
	"jungle": ["Listen before you draw your weapon", "When a leopard crouches, you are standing in its house. Walk out of the ring and it lets you go. Stay, and it comes. The river pulls you along to the east. This land is beside the story: come when you are about level 20.", "trail"],
	"grove": ["Not everything that glows", "Look at the foot of a mushroom: a ring is good, a cup is bad. A ring on the ground means that a cap is about to burst. Blue clouds only hide things for a moment. Pink ones sting: walk out of the ring. This land is beside the story. Come back whenever you like.", "trail"],
	"exile": ["The end of the road", "There is only cloud under the bridges. If you fall, the Echo puts you back on the road, and it hurts a little. All eight heroes go together now: you choose one, and the phone or your friends play the others.", "trail"],
	"waste": ["The doors are not real", "Doors stand open here, with a lamp behind them. When one calls, the ground leans towards it. Walk away, roll, or hold on to a stone post. Pale rings and circles on the ground go off when they fill up. Stand where nothing glows.", "trail"],
	"frost": ["He hunts by sound", "The people here whisper for a reason. Creep or walk slowly, and nothing hears you. Blue ice is glass-hard and safe to stand on. And if the snow above you starts to move, move faster.", "trail"],
	"swamp": ["Mind the plank", "Green pools burn: they are old greasepaint. Brown water is only wet. Two of the logs have eyes. And if somebody’s smile never changes, look for a string.", "trail"],
	"desert": ["A loud sun", "When the wind gets up, the sand takes away the view. Follow the lamps and the standing stones. It passes.", "sun"],
	"under": ["No sky", "Look up. When dust trickles down, step aside: the ceiling is about to fall. A thread that glows is bait.", "stone"],
	"caldera": ["Fire", "Lava burns. Stay on the stone. The vents hiss before they blow: wait, then walk.", "horse"],
	"valley": ["Bramble", "Whistle with the horse button, tap it again to ride. Waystones here work like the ones at home.", "horse"],
	"swim": ["In the water", "Walk to swim. Down goes under, Up comes back. Watch your breath: the green bar turns blue.", "fish"],
	"climb": ["Climbing", "Jump at a wall to catch it. Hold forward to climb, and he pulls himself up at the top.", "stone"],
	"move": ["Moving", "Left thumb: walk. Push far to run. Right thumb: look around.", "guide"],
	"fight": ["Fighting", "Tap the red button to strike. A red shape on the ground shows where a blow will land. Roll out before it fills.", "blade"],
	"hurt": ["You are badly hurt", "Tap the potion button. You have a few seconds, so roll away first.", "health_small"],
	"drop": ["Things on the ground", "Beaten villains drop gold, potions and ore. Walk close and they come to you.", "coin"],
	"rare": ["Something rare", "A tall light means a rare item. Wear charms on the Bag page.", "charm"],
	"hide": ["Hides", "Wolves, boars and deer leave hides. Bram turns them into better gear at his forge.", "hide"],
	"deer": ["Deer nearby", "Crouch and come slowly. If they hear you, they run.", "hide"],
	"ask": ["Somebody needs help", "A gold “!” means a side quest. Stop next to them and tap Talk.", "ask"],
	"side": ["Your side quest", "The blue panel shows what to do next. Tap it for every step.", "journal"],
	"chief": ["Who has your reward?", "Rewards are carried by villains. The red skull on the map shows which one. Beat him and it drops.", "skull"],
	"legend": ["A legendary animal", "It hits hard and has its own attacks. Drink potions early. Its hide makes something nobody else has.", "paw"],
	"dead": ["The dead walk at night", "They move in herds. Fight at the edge, never in the middle. At sunrise they fall apart.", "skull"],
	"wright": ["Something walks alone", "This one is rare, and very strong. It carries moonsteel, which nothing else has.", "skull"],
	"stone": ["Waystone", "Touch it once to wake it. Then you can travel between the waystones you have touched, and only those.", "stone"],
	"night": ["Night", "More danger, but some people and animals only come out now. Rest at a waystone or inn to wait for morning.", "moon"],
	"points": ["Skill point", "Open the menu and spend it on attack, health or your role.", "deed"],
	"villain": ["A real villain", "He won’t fall quickly. Dodge first, then strike while he rests. When he is off balance, use a special attack.", "skull"]}
const HOW := {
	"go": "Walk to the yellow mark.",
	"find": "Search near the yellow mark. Things you can use have a blue light over them. Stand next to one and tap the button.",
	"use": "Go to the yellow mark and tap the button that appears.",
	"talk": "Stand next to them and tap Talk.",
	"kill": "Go to the yellow mark and beat everyone there. Red dots on the small map are enemies.",
	"hold": "Go to the yellow mark. Enemies come in waves. Stay close and beat them all.",
	"lead": "Tap the button next to them, then walk ahead. They follow you. Wait if they fall behind.",
	"chase": "Follow it. It waits if you are slow.",
	"race": "Touch the first ring to start, then run through every ring before time runs out.",
	"turn": "Turn them until every one points along the line on the ground. Some turn another one with them.",
	"sneak": "The bright fan is what a guard can see. Go behind them, or crouch: then they see half as far.",
	"duel": "Somebody is waiting there, and it will be a real fight. Rest first, and take potions.",
	"film": "Come closer, and remember.",
	"order": "Touch the things in the right order. Read the quest words again if you’re stuck.",
	"fish": "Tap Fish at the yellow mark. Tap again when the needle is in the bright part.",
	"back": "Go back to the person who asked. They have something to say."}
static var tab := 0
static var sel := ""
static func area(p: Vector3) -> String:
	if Game.in_town(p):
		return "Hearthcross"
	if Vector2(p.x, p.z + 112).length() < 30:
		return "Lantern Hollow"
	var b := ""
	var bd := 1e9
	for s in Game.I.wilds.sites:
		var d := Vector2(s.p.x - p.x, s.p.z - p.z).length()
		if d < bd:
			bd = d
			b = s.n
	return "near " + b
static func far(p: Vector3) -> int:
	return int(Vector2(p.x - Game.P.position.x, p.z - Game.P.position.z).length())
static func pin(t: String, p: Vector3):
	Game.I.pin = {"t": t, "p": p}
	Game.I.way_t = 16.
	Game.ui.close()
	Game.ui.say("Follow the line of sparks.", 3)
static func see(p: Vector3):
	Pages.focus = Vector2(p.x, p.z)
	Game.ui.screen("map")
# --- the side quest page: names on the left, everything about one of them on the right ---
static func side(u: Ui, v: VBoxContainer):
	var S := Game.S
	var Q := Game.I.quests
	var give := []
	for n in Q.givers:
		var a := Q.about(n)
		if a.size() and a[0] == "new":
			give.append(a[1])
	give.sort_custom(func(x, y): return far(Q.spot(Q.all[x].by)) < far(Q.spot(Q.all[y].by)))
	var L := [S.sq.keys(), give, S.spoil.map(func(q): return q[0] + "@" + str(q[1])), Hunts.LIST.keys(), S.sqd.duplicate()]
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	v.add_child(top)
	var names := ["Doing now", "New", "Villains with loot", "Legendary animals", "Finished"]
	for i in 5:
		var b := u.button("%s  %d" % [names[i], L[i].size()], func(): tab = i; sel = ""; u.screen("side"), tab == i)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(b)
	var l: Array = L[tab]
	if not sel in l:
		sel = S.track if S.track in l else l[0] if l.size() else ""
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	v.add_child(h)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 560
	left.add_theme_constant_override("separation", 8)
	h.add_child(left)
	var name := func(id: String) -> String:
		match tab:
			2: return Spoils.chief(int(id.get_slice("@", 1)))
			3: return Hunts.LIST[id].n
		return Q.all[id].t if Q.all.has(id) else id
	for id in l:
		var b := u.button(name.call(id), func(): sel = id; u.screen("side"), id == sel)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.icon = Ui.tx(["quest" if S.track == id else "journal", "ask", "skull", "paw", "deed"][tab])
		b.add_theme_constant_override("icon_max_width", 32)
		b.clip_text = true
		left.add_child(b)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", Ui.frame("panel", 52, 34, 26))
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(box)
	var r := VBoxContainer.new()
	r.add_theme_constant_override("separation", 12)
	box.add_child(r)
	var word := func(t: String, z := 28, c := Ui.INK, title := false) -> Label:
		var w := u.label(t, z, c, title)
		w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(w)
		return w
	if sel == "":
		word.call(["You have no side quest right now.", "Nobody needs help at the moment.", "No villain is carrying anything of yours.", "", "Nothing finished yet."][tab], 36, Ui.GOLD, true)
		word.call(["Open “New” to see who needs help. The nearest person is at the top.", "Go on with the story or gain a level, and more people will ask.", "When you finish a quest without a fight, a villain has the reward. You’ll see him here.", "", "Every quest you finish is kept here."][tab])
		return
	var line := func(ic: String, t: String, c := Ui.INK, z := 27):
		var x := HBoxContainer.new()
		x.add_theme_constant_override("separation", 12)
		r.add_child(x)
		x.add_child(Ui.pic(ic, 32))
		var w := u.label(t, z, c)
		w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		x.add_child(w)
	var keys := HBoxContainer.new()
	keys.add_theme_constant_override("separation", 12)
	match tab:
		2:
			var w := sel.get_slice("@", 0)
			var i := int(sel.get_slice("@", 1))
			var c: Array = Wilds.camps_[i]
			var p := Vector3(c[0], 0, c[1])
			word.call(Spoils.chief(i), 40, Ui.INK, true)
			line.call("map", "His camp is near %s, %d m away." % [Spoils.where(i), far(p)])
			line.call("skull", "Level %d. He is not alone: %d others sit with him." % [Game.I.foe_level(c[2] + 1), c[3].size()])
			r.add_child(u.heading("What to do", "guide"))
			word.call("Beat him. He drops what he carries, and a tall light shows where it fell.")
			line.call(Spoils.icon(w), "He carries: %s.%s" % [Spoils.title(w), " " + Loot.says(w.get_slice(":", 1)) + "." if w[0] == "c" else ""], Ui.GOLD)
			keys.add_child(u.button("Lead me there", pin.bind("Beat " + Spoils.chief(i), p), true))
			keys.add_child(u.button("Show on map", see.bind(p)))
		3:
			var q: Dictionary = Hunts.LIST[sel]
			var p := Vector3(q.at[0], 0, q.at[1])
			var back := int(S.legend.get(sel, 0)) - int(S.day)
			word.call(q.n, 40, Ui.INK, true)
			word.call(q.t, 28, Ui.GOLD)
			word.call("“%s”" % q.tell, 28, Color("#d6cdb9"))
			line.call("map", "Lives %s, %d m away." % [area(p), far(p)])
			line.call("moon" if q.when == "night" else "sun", {"night": "Only comes out at night.", "day": "Only comes out by day.", "": "Day and night."}[q.when])
			line.call("skull", "Level %d.%s" % [q.lv, " It won’t show itself until you’re level %d." % (q.lv - 4) if S.level < q.lv - 4 else " Come back stronger. This one is above you." if S.level < q.lv - 1 else ""], Ui.BLOOD if S.level < q.lv - 1 else Ui.INK)
			line.call("charm", "Its hide becomes %s: %s." % [Side.CHARMS[q.charm][0], Loot.says(q.charm).to_lower()], Ui.GOLD)
			if back > 0:
				line.call("deed", "Beaten. It comes back in %d day%s." % [back, "" if back == 1 else "s"])
			keys.add_child(u.button("Lead me there", pin.bind("Hunt " + q.n, p), true))
			keys.add_child(u.button("Show on map", see.bind(p)))
		_:
			var q: Dictionary = Q.all.get(sel, {})
			if q.is_empty():
				return
			var on: bool = S.sq.has(sel)
			var done: bool = tab == 4
			word.call(q.t, 40, Ui.INK, true)
			if q.by != "":
				line.call("people", "From %s, %s. Level %d." % [q.by, ("in " if area(Q.spot(q.by))[0] != "n" else "") + area(Q.spot(q.by)), q.lv])
			else:
				line.call("work", "From the bounty board. Level %d." % q.lv if not q.has("hero") else "%s’s own story. Level %d." % [Heroes.name_(q.hero), q.lv])
			word.call("“%s”" % (q.thx if done and q.thx != "" else q.ask) if q.by != "" else q.ask, 27, Color("#d6cdb9"))
			if not done:
				r.add_child(u.heading("What to do", "guide"))
			var now: int = Q.at(sel) if on else 0
			if on:
				for i in q.steps.size() + (0 if q.get("self") else 1):
					var t: String = q.steps[i].t if i < q.steps.size() else "Go back to %s" % q.by
					if i < now:
						line.call("deed", t, Ui.DIM)
					elif i == now:
						var w := Q.words(sel)
						line.call("quest", "%s%s" % [w[0], "  (" + w[1] + ")" if w[1] else ""], Ui.GOLD, 31)
						word.call(HOW.get(Q.step(sel).k, ""), 27)
					elif i == now + 1:
						line.call("trail", "Then: " + t, Ui.DIM)
			elif not done:
				line.call("quest", "Talk to %s. Look for the gold “!”." % q.by, Ui.GOLD, 31)
				line.call("trail", "Then: " + q.steps[0].t, Ui.DIM)
			r.add_child(u.heading("Reward", "coin"))
			line.call("coin", "%d gold, %d experience%s" % [q.gold, q.xp, ", 1 blue diamond" if q.get("wood") or q.lv > 3 else ""])
			var w: String = q.get("item", "")
			if w != "":
				var fight: bool = q.steps.any(func(s): return s.k in ["kill", "hold"])
				line.call(Spoils.icon(w), Spoils.title(w) + (". A keepsake." if w[0] == "r" else ". The last enemy drops it." if fight else ". A villain in the open land carries it. You’ll hear who."))
			if on:
				var p := Q.target(sel)
				if S.track != sel:
					keys.add_child(u.button("Follow this", func(): S.track = sel; Game.I.pin = {}; Game.I.save(); u.screen("side"), true))
				keys.add_child(u.button("Lead me there", func(): S.track = sel; Game.I.pin = {}; Game.I.way_t = 16.; u.close(); u.say("Follow the line of sparks.", 3), S.track == sel))
				keys.add_child(u.button("Show on map", see.bind(p)))
			elif not done:
				keys.add_child(u.button("Lead me there", pin.bind("Talk to " + q.by, Q.spot(q.by)), true))
				keys.add_child(u.button("Show on map", see.bind(Q.spot(q.by))))
	if keys.get_child_count():
		r.add_child(keys)
	else:
		keys.free()
# --- the guide page ---
## What would help most right now. [icon, title, words, button text, what it does]
static func next() -> Array:
	var S := Game.S
	var G := Game.I
	var u := Game.ui
	var a := []
	var q := G.q()
	var g := G.story_goals()
	var lv := int(q.get("level", 1))
	a.append(["quest", q.text, "The story. %s" % ("Recommended level %d, and you are %d. A few side quests first will help." % [lv, S.level] if S.level < lv else "You are strong enough for this."), "Lead me there" if g.size() else "", func(): S.track = "main"; G.pin = {}; G.way_t = 16.; u.close()])
	if Tree_.left() > 0:
		a.append(["deed", "Spend %d skill point%s" % [Tree_.left(), "" if Tree_.left() == 1 else "s"], "On the Hero page: every hero has a skill tree.", "Open Hero", func(): u.screen("tree")])
	if S.pots.health_small < 2:
		a.append(["health_small", "Get more health potions", "You have %d. Rowan and Mara sell them, and villains drop them." % S.pots.health_small, "", Callable()])
	if S.worn.size() < mini(Loot.slots(), S.charms.size()):
		a.append(["charm", "Wear another charm", "You have an empty place for one.", "Open Bag", func(): Pages.filter = 0; u.screen("bag")])
	if S.weapon >= 0:
		var ready := Loot.CRAFT.keys().filter(func(k): return int(S.craft.get(k, 0)) < Loot.CRAFT[k][5] and S.hides[Loot.CRAFT[k][2]] >= Loot.craft_cost(k)[0] and S.gold >= Loot.craft_cost(k)[1])
		if ready.size() or S.trophies.size():
			a.append(["hide", "Bram can improve your gear", "You have enough hides for: %s." % (Side.CHARMS[Hunts.LIST[S.trophies[0]].charm][0] if S.trophies.size() else Loot.CRAFT[ready[0]][0].to_lower()), "Lead me there", pin.bind("Go to Bram’s forge", G.folk.bram.position)])
	if S.sq.size():
		var id: String = S.track if S.sq.has(S.track) else S.sq.keys()[0]
		a.append(["journal", G.quests.all[id].t, G.quests.words(id)[0], "Open", func(): tab = 0; sel = id; u.screen("side")])
	else:
		a.append(["ask", "Take a side quest", "They give gold, experience and better items.", "See who needs help", func(): tab = 1; sel = ""; u.screen("side")])
	if S.spoil.size():
		var c: Array = S.spoil.duplicate()
		c.sort_custom(func(x, y): return Wilds.camps_[int(x[1])][2] < Wilds.camps_[int(y[1])][2])
		a.append(["skull", "Beat " + Spoils.chief(int(c[0][1])), "He carries %s, near %s." % [Spoils.title(c[0][0]), Spoils.where(int(c[0][1]))], "Open", func(): tab = 2; sel = c[0][0] + "@" + str(c[0][1]); u.screen("side")])
	return a
const BOOK := [
	["blade", "Fighting", ["Tap the red button for quick strikes. Hold it for a heavy one.", "Red shapes on the ground show where a blow will land. Roll out before they fill.", "Right after a villain’s last blow he rests. That is your moment.", "Block with your shield skill, and your next strike is stronger.", "Special attacks open at levels 4, 6, 9 and 12."]],
	["coin", "Items", ["Nobody hands you gear. Villains carry it, and it drops when they fall.", "Named villains and camp chiefs carry the best things. Look for a red skull on the map.", "A tall light means something rare. Wear charms on the Bag page.", "Gold buys potions, armour and your next blade."]],
	["hide", "Hunting", ["Wolves, boars and deer leave hides.", "Deer run if they hear you. Crouch, come close, and strike first.", "Take hides to Bram’s forge. He makes linings, cloaks, grips and more.", "Seven legendary animals live out there. Each hide makes one special item."]],
	["moon", "The night", ["Zombies come out at nightfall and fall apart at sunrise.", "Three kinds walk in herds: shamblers are slow, runners are quick, and bloated ones hit like a falling wall.", "The Gravewright walks alone, and not every night. He is far stronger, and drops moonsteel.", "Bram uses cold bones and moonsteel for his best work."]],
	["journal", "Side quests", ["A gold “!” means somebody needs help.", "The Side quests page shows every step, what to do and what you get.", "“Lead me there” draws a line of sparks to the right place.", "Blue panel on your screen: the side quest. Gold panel: the story."]],
	["map", "The map", ["Tap the small map to open the big one. Drag to move, and use Closer and Further.", "Tap anywhere on the big map to put your own mark there. Then press “Go there”.", "Yellow mark: where you’re going. Flame: a waystone you can travel to.", "Red skull: a villain with loot. Paw: a legendary animal. “?”: a place you haven’t found."]],
	["stone", "Getting around", ["Keep running for a moment and you go faster.", "Touch waystones to wake them, then travel between them.", "Rest at a waystone or inn to choose day or night."]],
	["guide", "With a controller", ["Connect it with Bluetooth or a cable. Left stick walks, right stick looks.", "X strikes, and a long press is a heavy strike. A jumps, B dodges, Y talks and picks up.", "The cross does the four special attacks. LT drinks a potion, LB crouches, RB keeps an enemy in view, RT calls the horse.", "Start opens the menu, Select the map. In the pages, A presses the button in the gold frame and B goes back."]],
	["deed", "Getting stronger", ["Side quests, bounties and new places give experience.", "Every second level gives a skill point. Each hero has a skill tree of their own.", "Enemies drop pieces of armour. Strong ones and villains drop better ones. Look in your bag.", "Bram forges better blades and improves armour. He needs gold, ore, and marks or relics from villains.", "Villains hit much harder at high levels. Come prepared."]]]
static func page(u: Ui, v: VBoxContainer):
	v.add_child(u.heading("What to do now", "guide"))
	for a in next():
		var b: Button = null
		if a[3] != "":
			b = u.button(a[3], a[4], a[0] == "quest")
			b.custom_minimum_size.x = 270
		v.add_child(u.card(a[1], a[2], b, Ui.GOLD if a[0] == "quest" else Ui.INK, a[0]))
	v.add_child(u.heading("How it works", "stories"))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 12)
	v.add_child(g)
	for c in BOOK:
		var p := u.card(c[1], "\n".join(c[2]), null, Ui.GOLD, c[0])
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_vertical = Control.SIZE_FILL
		g.add_child(p)
