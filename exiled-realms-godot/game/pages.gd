class_name Pages
## The newer menu pages: the map, the journal, the bag and the waystone.
const X0 := -345.
const Z0 := -476.
const W := 690.
const H := 696.
static var zoom := 1.9
static var pan := Vector2.ZERO
static var filter := 6
static var focus := Vector2.INF # a place somebody asked to see
# --- map ---
static func map(u: Ui, v: VBoxContainer):
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	v.add_child(h)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", Ui.frame("panel", 52, 10, 10))
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(box)
	var m := Control.new()
	m.clip_contents = true
	m.custom_minimum_size = Vector2(0, u.root.get_viewport_rect().size.y - 196 - u.safe.y)
	box.add_child(m)
	whole(Vector2(1, u.root.get_viewport_rect().size.y - 196 - u.safe.y))
	var mark := focus
	if focus != Vector2.INF:
		pan = focus
		zoom = 2.6
		focus = Vector2.INF
	m.draw.connect(paint.bind(u, m, mark))
	var st := [Vector2.ZERO, false]
	var bar := HBoxContainer.new()
	m.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				st[0] = e.position
			elif e.position.distance_to(st[0]) < 14: # a tap, not a drag: put a mark here
				var w: Vector2 = (e.position - m.size / 2) / zoom + pan
				w = w.clamp(Vector2(off() - 330, -460), Vector2(off() + 330, 204))
				var t := "Your mark"
				for s in Game.I.wilds.sites:
					if s.id in Game.S.found and Vector2(s.p.x, s.p.z).distance_to(w) < maxf(12, 22 / zoom):
						t = s.n
						w = Vector2(s.p.x, s.p.z)
				Game.I.pin = {"t": t, "p": Vector3(w.x, 0, w.y)}
				bar.visible = true
				Game.fx.play("pick")
				m.queue_redraw()
		if e is InputEventMouseMotion and e.button_mask:
			pan -= e.relative / zoom
			pan = pan.clamp(Vector2(off() - 340, -470), Vector2(off() + 340, 214))
			m.queue_redraw()
			m.accept_event())
	m.add_to_group("own_drag")
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = 400
	side.add_theme_constant_override("separation", 10)
	h.add_child(side)
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 8)
	side.add_child(z)
	for q in [["Closer", 1.5], ["Further", 1 / 1.5]]:
		var b := u.button(q[0], func(): zoom = clampf(zoom * q[1], fit_, 6.); m.queue_redraw())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		z.add_child(b)
	var z2 := HBoxContainer.new()
	z2.add_theme_constant_override("separation", 8)
	side.add_child(z2)
	for q in [["Whole map", func(): whole(m.size); m.queue_redraw()], ["Me", func(): pan = Vector2(Game.here().x, Game.here().z); zoom = 2.4; m.queue_redraw()]]:
		var b := u.button(q[0], q[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		z2.add_child(b)
	bar.add_theme_constant_override("separation", 8)
	bar.visible = not Game.I.pin.is_empty()
	side.add_child(bar)
	bar.add_child(u.button("Go there", func(): Game.I.way_t = 16.; u.close(); u.say("Follow the line of sparks.", 3), true))
	bar.add_child(u.button("Remove mark", func(): Game.I.pin = {}; bar.visible = false; m.queue_redraw()))
	var tapn := u.label("Tap the map to put a mark anywhere.", 23, Ui.DIM)
	side.add_child(tapn)
	side.add_child(u.label("Places found: %d of %d" % [Game.S.found.size(), Game.I.wilds.sites.size()], 27, Ui.GOLD))
	var key := GridContainer.new()
	key.columns = 2
	key.add_theme_constant_override("h_separation", 10)
	key.add_theme_constant_override("v_separation", 4)
	side.add_child(key)
	for q in [["quest", "Your goal", "#ffd24a"], ["journal", "Your other quests", "#8ad0ff"], ["ask", "Needs help", "#ffd27a"], ["skull", "Villain with loot", "#ffffff"], ["paw", "Legendary animal", "#ffffff"], ["stone", "Waystone", "#ffffff"]]:
		var x := HBoxContainer.new()
		x.custom_minimum_size.x = 196
		x.add_theme_constant_override("separation", 6)
		var i := Ui.pic(q[0], 28)
		i.modulate = Color(q[2])
		x.add_child(i)
		x.add_child(u.label(q[1], 21, Ui.DIM))
		key.add_child(x)
	side.add_child(u.heading("Travel", "stone"))
	travel(u, side, -1)
static var fit_ := 1.
## As far out as needed to see all of it.
## The map of the land you are in, and how far that land lies from the middle of the first one.
static var sheets := {}
static func off() -> float:
	return Lands.X[Lands.now()]
static func sheet(u: Ui) -> Texture2D:
	var i := Lands.now()
	if i == 0:
		return u.land_tex
	if not sheets.has(i):
		sheets[i] = load("res://ui/land_%s.png" % ["", "v", "c", "u", "s", "w", "f", "a", "x", "g", "j", "k", "i", "p", "y"][i])
	return sheets[i]
static func whole(size: Vector2):
	fit_ = size.y / (H - 14.) if size.x < 10 else minf(size.x / W, size.y / (H - 14.))
	zoom = fit_
	pan = Vector2(off(), Z0 + H / 2)
static func travel(u: Ui, into: Container, here: int):
	var hot: bool = Game.I.deep != null or Game.I.boss != null or Game.I.mini != null or not Game.I.fight.is_empty() or Game.I.foes().any(func(f): return f.awake and f.hp > 0 and f.position.distance_to(Game.P.position) < 40)
	var stand := here if here >= 0 else Game.I.wilds.beside()
	var n := 0
	for i in Game.S.lit:
		if int(i) == stand:
			continue
		n += 1
		var b := u.button(Game.I.wilds.near_stone(int(i)), func(): u.close(); Game.I.wilds.travel(int(i)))
		b.icon = Ui.tx("stone")
		b.add_theme_constant_override("icon_max_width", 30)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = hot or stand < 0
		into.add_child(b)
	if n == 0 or hot or stand < 0:
		var t := u.label("Not while something is hunting you." if hot else "Stand next to a waystone you have woken. From there you can travel to these." if n > 0 else "Touch a waystone to wake it. There is one by the well south of the inn, and one at almost every place you find.", 24, Ui.DIM)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size.x = 390
		into.add_child(t)
static func paint(u: Ui, m: Control, mark := Vector2.INF):
	var at := func(x: float, z: float) -> Vector2:
		return m.size / 2 + (Vector2(x, z) - pan) * zoom
	m.draw_rect(Rect2(Vector2.ZERO, m.size), Color("#17140f"))
	m.draw_texture_rect(sheet(u), Rect2(at.call(X0 + off(), Z0), Vector2(W, H) * zoom), false)
	var S := Game.S
	var word := func(t: String, p: Vector2, s: int, c: Color):
		var ws := u.big.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
		m.draw_string_outline(u.big, p - Vector2(ws / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 8, Color(Ui.SLATE, .88))
		m.draw_string(u.big, p - Vector2(ws / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)
	word.call("Open Grassland", at.call(-190, 100), 30, Color(1, .95, .8, .8))
	word.call("Haunted Forest", at.call(170, -330), 30, Color(.8, .92, .9, .8))
	var small := clampf(zoom / 1.9, .62, 1.)
	var ico := func(n: String, p: Vector2, s: float, c := Color.WHITE, back := true):
		s *= small
		if back:
			m.draw_circle(p, s * .62, Color(Ui.SLATE, .9), true, -1, true)
		m.draw_texture_rect(Ui.tx(n), Rect2(p - Vector2(s, s) / 2, Vector2(s, s)), false, c)
	word.call("Cherry Blossom Valley", at.call(Valley.X, -432), 30, Color(1, .9, .93, .85))
	word.call("Lava Caldera", at.call(Caldera.X, -432), 30, Color(1, .86, .7, .85))
	word.call("Crystal Underworld", at.call(Underworld.X, -432), 30, Color(.86, .82, 1., .85))
	word.call("Sunscorched Desert", at.call(Desert.X, -432), 30, Color(1., .92, .72, .85))
	word.call("Blackwater Swamp", at.call(Swamp.X, -432), 30, Color(.80, .92, .80, .85))
	word.call("Sovereign’s Exile", at.call(Exile.X, -400), 30, Color(1., .92, .78, .9))
	word.call("Cursed Wasteland", at.call(Waste.X, -432), 30, Color(1., .90, .82, .9))
	word.call("Frost Peaks", at.call(Frost.X, -432), 30, Color(.86, .94, 1., .9))
	for q in [["The Last Sanctuary", Exile.X, 108], ["The Shattered Gate", Exile.X, -262], ["Lastlight", Waste.X, 92], ["The Hollow Sky Terrace", Waste.X, -338], ["Snowwatch", Frost.X, 92], ["The Silent Maw", Frost.X, -338], ["Reedhaven", Swamp.X, 92], ["The Drowned Theatre", Swamp.X, -338], ["Saffron Court", Desert.X, 92], ["The Throne Without a Name", Desert.X, -338], ["Prismhold", Underworld.X, 92], ["The Hanging Labyrinth", Underworld.X, -338], ["Moonpetal", Valley.X, 92], ["Moonveil Cathedral", Valley.X, -338], ["Emberforge", Caldera.X, 92], ["Basalt Citadel", Caldera.X, -338], ["Hearthcross", 0, -14], ["Lantern Hollow", 0, -122], ["The Ossuary", 0, -228]]:
		word.call(q[0], at.call(q[1], q[2]), 25, Ui.INK)
	for b in Lands.EXTRA:
		word.call(b.CFG.word[0], at.call(Lands.X[b.N], -432), 30, Color(Color(b.CFG.word[1]), .9))
		for q in b.CFG.marks:
			word.call(q[0], at.call(Lands.X[b.N], q[1]), 25, Ui.INK)
	for s in Game.I.wilds.sites:
		var p: Vector2 = at.call(s.p.x, s.p.z)
		if s.id in S.found and zoom > 1.4:
			word.call(s.n, p + Vector2(0, 30 + 8 * zoom), 21, Ui.INK)
		elif zoom < 1.5:
			m.draw_circle(p + Vector2(0, 14), 4, Color(1, .95, .85, .8), true, -1, true)
		else:
			p += Vector2(0, 26)
			m.draw_circle(p, 13, Color(Ui.SLATE, .75), true, -1, true)
			m.draw_string(u.big, p + Vector2(-6, 8), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color(1, .95, .85, .75))
	for k in Hunts.LIST:
		var q: Dictionary = Hunts.LIST[k]
		var p: Vector2 = at.call(q.at[0], q.at[1])
		m.draw_arc(p, 34 * zoom, 0, TAU, 60, Color(Color(q.c), .55), 2, true)
		m.draw_circle(p, 34 * zoom, Color(Color(q.c), .10))
		ico.call("paw", p, 30., Color(q.c) if int(S.legend.get(k, 0)) <= int(S.day) else Color(.5, .5, .5))
		if zoom > 1.4:
			word.call(q.n, p + Vector2(0, 38), 20, Color(q.c))
	for q in S.spoil:
		var c: Array = Wilds.camps_[int(q[1])]
		var p: Vector2 = at.call(c[0], c[1])
		ico.call("skull", p, 30.)
		if zoom > 1.4:
			word.call(Spoils.chief(int(q[1])), p + Vector2(0, 38), 20, Color("#ffb0a0"))
	for i in Game.data.shrines.size():
		if i in S.lit:
			var a: Array = Game.data.shrines[i]
			ico.call("stone", at.call(a[0], a[1]), 30.)
	var Q := Game.I.quests
	var home := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	home.resize(Lands.N + 1)
	for i in range(10, Lands.N + 1):
		home[i] = 0
	for n in Q.givers:
		var a := Q.about(n)
		if a.size() and a[0] == "new":
			var p := Q.spot(n)
			if zoom < 3.4 and Wildland.town(p):
				home[Lands.of(p.x) + 1] += 1
			elif zoom < 3.4 and Exile.town(p):
				home[9] += 1
			elif zoom < 3.4 and Waste.town(p):
				home[8] += 1
			elif zoom < 3.4 and Frost.town(p):
				home[7] += 1
			elif zoom < 3.4 and Swamp.town(p):
				home[6] += 1
			elif zoom < 3.4 and Desert.town(p):
				home[5] += 1
			elif zoom < 3.4 and Underworld.town(p):
				home[4] += 1
			elif zoom < 3.4 and Caldera.town(p):
				home[3] += 1
			elif zoom < 3.4 and Valley.town(p):
				home[2] += 1
			elif zoom < 3.4 and Game.in_town(p):
				home[0] += 1
			elif zoom < 3.4 and Vector2(p.x, p.z + 112).length() < 26:
				home[1] += 1
			else:
				ico.call("ask", at.call(p.x, p.z), 30., Color("#ffd27a"))
	for i in Lands.N + 1: # from far away, one sign for the whole village
		if home[i]:
			var p: Vector2 = at.call([16, 13, Valley.X + 24, Caldera.X + 24, Underworld.X + 24, Desert.X + 24, Swamp.X + 24, Frost.X + 24, Waste.X + 24, Exile.X + 24][i] if i < 10 else Lands.X[i - 1] + 24, [-16, -110][i] if i < 2 else 30)
			ico.call("ask", p, 30., Color("#ffd27a"))
			word.call(str(home[i]), p + Vector2(30, 8), 24, Color("#ffd27a"))
	for p in Game.I.props:
		if p.o.has("side"):
			m.draw_circle(at.call(p.pos.x, p.pos.z), 7, Color("#8ad0ff"), true, -1, true)
	for id in S.sq:
		if S.track != id:
			var p := Q.target(id)
			ico.call("quest", at.call(p.x, p.z), 28., Color("#8ad0ff"))
	for w in Game.I.party.allies.values():
		if w.peer > 0 and w.out != Vector3.INF and Lands.of(w.out.x) == Lands.now():
			var p: Vector2 = at.call(w.out.x, w.out.z)
			m.draw_circle(p, 11, Color("#17130d"), true, -1, true)
			m.draw_circle(p, 8, Color("#7dffb0"), true, -1, true)
			word.call(w.who, p + Vector2(0, -18), 21, Color("#c8ffdc"))
	for p in Game.I.goals().slice(0, 3):
		ico.call("quest", at.call(p.x, p.z), 36., Color("#ffd24a"))
	if S.horse:
		ico.call("horse", at.call(Game.I.horse.position.x, Game.I.horse.position.z), 26.)
	if not Game.I.pin.is_empty():
		var p: Vector2 = at.call(Game.I.pin.p.x, Game.I.pin.p.z)
		m.draw_circle(p, 5, Color("#ff5a3c"), true, -1, true)
		m.draw_line(p, p + Vector2(0, -30), Color("#2a1a12"), 5)
		m.draw_circle(p + Vector2(0, -36), 13, Color("#2a1a12"), true, -1, true)
		m.draw_circle(p + Vector2(0, -36), 10, Color("#ff5a3c"), true, -1, true)
		m.draw_circle(p + Vector2(0, -36), 4, Color("#ffe0c8"), true, -1, true)
		word.call(Game.I.pin.t, p + Vector2(0, -56), 21, Color("#ffc8b0"))
	if mark != Vector2.INF:
		var p: Vector2 = at.call(mark.x, mark.y)
		m.draw_arc(p, 26, 0, TAU, 40, Color("#ffd24a"), 5, true)
	# north, and how far 100 metres is
	var n := Vector2(52, 60)
	m.draw_circle(n, 34, Color(Ui.SLATE, .8), true, -1, true)
	m.draw_arc(n, 34, 0, TAU, 48, Color("#b98d4a"), 2, true)
	m.draw_colored_polygon(PackedVector2Array([n + Vector2(0, -28), n + Vector2(8, 0), n + Vector2(-8, 0)]), Color("#d8503c"))
	m.draw_colored_polygon(PackedVector2Array([n + Vector2(0, 28), n + Vector2(8, 0), n + Vector2(-8, 0)]), Color("#d8cdb0"))
	m.draw_string(u.big, n + Vector2(38, 9), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Ui.INK)
	var e := Vector2(30, m.size.y - 26)
	m.draw_rect(Rect2(e - Vector2(10, 26), Vector2(100 * zoom + 20, 42)), Color(Ui.SLATE, .7))
	m.draw_line(e + Vector2(0, 6), e + Vector2(100 * zoom, 6), Ui.INK, 4)
	m.draw_string(u.big, e + Vector2(0, -2), "100 m", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Ui.INK)
	var c: Vector2 = at.call(Game.here().x, Game.here().z)
	var a := PI - Game.P.yaw
	for k in [[1.35, Ui.SLATE], [1., Color.WHITE]]:
		m.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -20).rotated(a) * k[0], c + Vector2(14, 15).rotated(a) * k[0], c + Vector2(0, 7).rotated(a), c + Vector2(-14, 15).rotated(a) * k[0]]), k[1])
# --- journal ---
static func journal(u: Ui, v: VBoxContainer):
	var S := Game.S
	var D := Game.D
	var Q := Game.I.quests
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 22)
	v.add_child(h)
	var col := []
	for i in 2:
		var c := VBoxContainer.new()
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_stretch_ratio = 1.15 if i == 0 else 1.
		c.add_theme_constant_override("separation", 10)
		h.add_child(c)
		col.append(c)
	var l: VBoxContainer = col[0]
	var r: VBoxContainer = col[1]
	var follow := func(id: String) -> Button:
		var b := u.button("Following" if S.track == id else "Follow", func(): S.track = id; Game.I.save(); u.screen("journal"), S.track == id)
		b.custom_minimum_size.x = 170
		return b
	var q := Game.I.q()
	l.add_child(u.card(q.text, "What to do now", follow.call("main"), Ui.GOLD, "quest"))
	Chapters.list(u, l)
	var g0 := Game.I.at("ch01_2")
	if S.step > g0 and S.step <= Game.I.at("ch01_3") or (S.step == g0 and not S.prog.is_empty()):
		for i in 3:
			if S.step > g0 or i in S.prog:
				l.add_child(u.card(D.STONES[i][0], D.STONES[i][1], null))
	l.add_child(u.card("Side quests: %d" % S.sq.size(), "They have their own page now, with every step.", u.button("Open", func(): u.screen("side"), true), Ui.INK, "ask"))
	for s in D.SIDE:
		var x = S.side.get(s.id)
		if x != null and not x.get("done"):
			l.add_child(u.card(s.title, "%s. %d of 3." % [s.text, x.got.size()], null))
	if S.job:
		var j := Game.I.job(S.job.id)
		l.add_child(u.heading("Work from the inn", "work"))
		l.add_child(u.card(j[2], "%s\n%d of %d done." % [j[3], int(S.job.got), j[5]], null))
	var gr := Side.GRASS.filter(func(x): return x.id in S.sqd).size()
	var wo := Side.WOOD.filter(func(x): return x.id in S.sqd).size()
	r.add_child(u.heading("Finished", "deed"))
	r.add_child(u.card("Open Grassland: %d of %d" % [gr, Side.GRASS.size()], "Haunted Forest: %d of %d. Cherry Blossom Valley: %d of %d" % [wo, Side.WOOD.size(), Vale.SIDE.filter(func(x): return x.id in S.sqd).size(), Vale.SIDE.size()], null))
	r.add_child(u.card("Lava Caldera: %d of %d" % [Ember.SIDE.filter(func(x): return x.id in S.sqd).size(), Ember.SIDE.size()], "Crystal Underworld: %d of %d" % [Deep.SIDE.filter(func(x): return x.id in S.sqd).size(), Deep.SIDE.size()], null))
	r.add_child(u.card("Cursed Wasteland: %d of %d" % [Ash.SIDE.filter(func(x): return x.id in S.sqd).size(), Ash.SIDE.size()], "What is left of everybody else’s home.", null))
	r.add_child(u.card("Frost Peaks: %d of %d" % [Winter.SIDE.filter(func(x): return x.id in S.sqd).size(), Winter.SIDE.size()], "The mountain that listens.", null))
	r.add_child(u.card("Sunscorched Desert: %d of %d" % [Sand.SIDE.filter(func(x): return x.id in S.sqd).size(), Sand.SIDE.size()], "Blackwater Swamp: %d of %d" % [Marsh.SIDE.filter(func(x): return x.id in S.sqd).size(), Marsh.SIDE.size()], null))
	for b in Lands.EXTRA:
		r.add_child(u.card("%s: %d of %d" % [Lands.NAME[b.N], b.SIDE.filter(func(x): return x.id in S.sqd).size(), b.SIDE.size()], "Beside the story. Level %d and up." % Lands.LEVEL[b.N], null))
	if S.count.get("bounty", 0) or S.veil:
		r.add_child(u.card("Bounties: %d" % int(S.count.get("bounty", 0)), "The Veil: floor %d of 100" % int(S.veil), null))
	r.add_child(u.card("The eight heroes’ own stories: %d of 8" % Oaths.LIST.filter(func(x): return x.id in S.sqd).size(), "Each hero has one. It begins on the Hero page.", null, Ui.GOLD, "quest"))
	if S.sqd.size():
		var names: Array = S.sqd.map(func(x): return Q.all[x].t if Q.all.has(x) else "")
		var t := u.label(", ".join(names) + ".", 24, Ui.DIM)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.add_child(t)
	var kn: int = Souls.NEAR.size() + Souls.FAR.size() + Souls.KIDS.size() + Souls.WATCH.size() + Side.HERMITS.size()
	r.add_child(u.card("People you know: %d of %d" % [S.known.size(), kn], "Stop and talk. Everyone here has a story.", null, Ui.INK, "people"))
	r.add_child(u.card("Story gems", "Emerald of Remembrance and Moonstone of Promise. Six are still missing." if S.gems.size() > 1 else "Emerald of Remembrance. Seven are still missing." if S.gems.size() else "None yet. Eight are missing.", null, Ui.INK, "diamond"))
# --- bag ---
static func bag(u: Ui, v: VBoxContainer):
	var S := Game.S
	var pick := HBoxContainer.new()
	pick.add_theme_constant_override("separation", 10)
	v.add_child(pick)
	var tabs := [["Charms", "charm"], ["Blade trails", "trail"], ["Coats", "horse"], ["Deeds", "deed"], ["Fish and keepsakes", "fish"], ["Hides", "hide"]]
	tabs.append(["Armour", "armour"])
	for i in [6, 0, 1, 2, 3, 4, 5]:
		var b := u.button(tabs[i][0], func(): filter = i; u.screen("bag"), filter == i)
		b.icon = Ui.tx(tabs[i][1])
		b.add_theme_constant_override("icon_max_width", 30)
		pick.add_child(b)
	if filter == 6:
		Wardrobe.bag(u, v)
		return
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 10)
	var put := func(a: String, b: String, c: Control, col := Ui.INK, ic := ""):
		var p := u.card(a, b, c, col, ic)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(p)
	var note := func(t: String):
		var l := u.label(t, 27, Ui.DIM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	match filter:
		0:
			note.call("You can wear %d charms. A third place opens at level 10, and one more when Morthael rests. Charms: %d of %d." % [Loot.slots(), S.charms.size(), Side.CHARMS.size()])
			for c in S.charms:
				var on: bool = c in S.worn
				put.call(Side.CHARMS[c][0], "%s\n%s." % [Side.CHARMS[c][1], Loot.says(c)], u.button("Take off" if on else "Wear", func(): Loot.wear(c); u.screen("bag"), not on), Ui.GOLD if on else Ui.INK, "charm")
		1:
			note.call("The colour that follows your blade. Only for looks. %d of %d." % [S.trails.size(), Side.TRAILS.size()])
			for t in Side.TRAILS:
				var has: bool = t in S.trails
				var b := u.button("In use" if S.trail == t else "Use", func(): S.trail = t; Game.P.trail(); Game.I.save(); u.screen("bag"), S.trail != t)
				b.disabled = not has or S.trail == t
				put.call(Side.TRAILS[t][0] if has else "Not found yet", "" if has else "Somebody out there has it", b, Color(Side.TRAILS[t][1]) if has else Ui.DIM, "trail")
		2:
			note.call("Coats for Bramble, for when he is yours in the third realm. %d of %d." % [S.coats.size(), Side.COATS.size()])
			for t in Side.COATS:
				var has: bool = t in S.coats
				var b := u.button("In use" if S.coat == t else "Use", func(): S.coat = t; Game.I.horse.dress(); Game.I.save(); u.screen("bag"), S.coat != t)
				b.disabled = not has or S.coat == t
				put.call(Side.COATS[t][0] if has else "Not found yet", "" if has else "Somebody out there has it", b, Ui.INK if has else Ui.DIM, "horse")
		3:
			note.call("%d of %d done." % [S.deeds.size(), Deeds.LIST.size()])
			for d in Deeds.LIST:
				var done: bool = d[0] in S.deeds
				put.call(d[1], "%s. %s" % [d[2], "Done" if done else "%d of %d" % [mini(Deeds.count(d[0]), d[3]), d[3]]], null, Ui.GOLD if done else Ui.INK, "deed")
		4:
			note.call("Fish at any shore with the Fish button. %d of %d kinds caught." % [S.fish.size(), Loot.FISH.size()])
			for f in Loot.FISH:
				var n := int(S.fish.get(f[0], 0))
				put.call(f[0] if n else "?", "Caught %d" % n if n else "%s" % ["", "Common", "Sometimes", "Rare", "Very rare", "Nobody believes in it"][f[1]], null, Ui.INK if n else Ui.DIM, "fish")
			for k in S.relics:
				put.call(Side.RELICS[k][0], Side.RELICS[k][1], null, Ui.GOLD, "bag")
		5:
			note.call("Hunt animals for hides. Bram turns them into better gear at his forge.")
			for k in Spoils.FUR:
				put.call("%s: %d" % [Spoils.FUR[k][0], int(S.hides[k])], "For: " + ", ".join(Loot.CRAFT.values().filter(func(x): return x[2] == k).map(func(x): return x[0].to_lower())), null, Ui.INK, "hide")
			for k in S.trophies:
				put.call(Hunts.LIST[k].hide, "Take it to Bram. It becomes %s." % Side.CHARMS[Hunts.LIST[k].charm][0], null, Color(Hunts.LIST[k].c), "paw")
			for k in Loot.CRAFT:
				if int(S.craft.get(k, 0)):
					put.call("%s, made %d times" % [Loot.CRAFT[k][0], int(S.craft[k])], Loot.CRAFT[k][1], null, Ui.GOLD, "armour")
	v.add_child(g)
# --- films ---
## Every film the hero has already lived through, to watch again: [title, where, what to play, who stands in it].
static func seen() -> Array:
	var S := Game.S
	var G := Game.I
	var l := [["The day the sun went black", "How it began", func(): return Tale.opening(), ""]]
	var past := func(id: String) -> bool: return S.step > G.at(id)
	if past.call("prologue_4c"):
		l.append(["The dream", "Kael’s wall", func(): return Tale.dream(), ""])
	for k in Mini.WHO:
		if k in S.met or Trials.beaten(k):
			var p := Vector3(Trials.READY[k].at[0], 0, Trials.READY[k].at[1])
			l.append([Mini.WHO[k].name, "How you met", func(): return Lands.meet(k, p, 0.), k])
	for q in [["morthael", "Morthael", func(): return Tale.grave()], ["vespera", "Vespera", func(): return Reel.bride()], ["bellkeeper", "The Bellkeeper", func(): return Cinder.keeper()], ["nyx", "Nyx", func(): return Loom.guide()], ["king", "The Forgotten King", func(): return Mirage.crown()], ["puppeteer", "The Puppeteer", func(): return Masque.house()], ["abaddon", "Abaddon", func(): return Hush.maw()], ["unborn", "The Unborn God", func(): return Threshold.hollow()], ["aurevon", "Aurevon", func(): return Homeward.throne()], ["boss:aurevon", "The ninth chair", func(): return Homeward.chair()]]:
		if q[0] in S.met or Trials.beaten(q[0]):
			l.append([q[1], "Before the battle", q[2], ""])
	for q in [["film:valley", "ch02_1", "Cherry Blossom Valley", func(): return Reel.arrive()], ["film:caldera", "ch03_1", "The Lava Caldera", func(): return Cinder.arrive()], ["film:under", "ch04_1", "The Crystal Underworld", func(): return Loom.arrive()], ["film:desert", "ch05_1", "The Sunscorched Desert", func(): return Mirage.arrive()], ["film:swamp", "ch06_1", "Blackwater Swamp", func(): return Masque.arrive()], ["film:frost", "ch07_1", "Frost Peaks", func(): return Hush.arrive()], ["film:waste", "ch08_1", "The Cursed Wasteland", func(): return Threshold.arrive()], ["film:exile", "ch09_1", "Sovereign’s Exile", func(): return Homeward.arrive()]]:
		if q[0] in S.met or past.call(q[1]):
			l.append([q[2], "The first day there", q[3], ""])
	for b in Lands.EXTRA:
		if b.CFG.film in S.met:
			l.append([Lands.NAME[b.N], "The first day there", func(): Wildland.open(b.N); return Lands.reel(b.N).arrive(), ""])
		if b.after():
			for k in b.FILMS:
				l.append([b.FILMS[k][0], b.FILMS[k][1], func(): Wildland.open(b.N); return Lands.reel(b.N).film(k), ""])
	const NAME := {"garrick": ["What the girls heard", "After Garrick"], "orsa": ["The bell that rang alone", "After Orsa"], "aldric": ["The empty armour", "After Aldric"], "grass": ["Hearthcross bows", "The end of the grassland"], "forest": ["The forest bows", "The end of Chapter 1"],
		"tobin": ["The empty chair", "After Tobin"], "vow": ["The vow stone", "Chapter 2"], "lucan": ["The groom", "After Lucan"], "valley": ["The valley bows", "The end of Chapter 2"], "hask": ["Forty-one", "After Hask"], "bells": ["Three bells", "Chapter 3"], "dorn": ["The open gate", "After Dorn"], "caldera": ["The caldera bows", "The end of Chapter 3"], "quill": ["Four thousand maps", "After Quill"], "web": ["The dark thread", "Chapter 4"], "isolde": ["A good one", "After Isolde"], "under": ["Prismhold bows", "The end of Chapter 4"], "kasim": ["Biscuit", "After Kasim"], "door": ["The shadow at noon", "Chapter 5"], "samira": ["Five letters", "After Samira"], "court": ["The memories come home", "The end of Chapter 5"], "pike": ["The next line", "After Pike"], "delphine": ["One pair of hands", "After Delphine"], "stage": ["The stage door", "Chapter 6"], "hobb": ["The last biscuit", "After Hobb"], "bow": ["Everybody goes home", "The end of Chapter 6"], "torvald": ["One short", "After Torvald"], "sunniva": ["You can shout now", "After Sunniva"], "pass": ["The Silent Pass", "Chapter 7"], "halvard": ["The other end", "After Halvard"], "loud": ["The loudest morning", "The end of Chapter 7"], "corvin": ["Three, two, one", "After Corvin"], "isaura": ["The door in the field", "After Isaura"], "seals8": ["Under the table", "The seven seals"], "wray": ["The last bed on the left", "After Ser Caldor"], "gate8": ["The gate of eight stones", "Chapter 8"], "named": ["Ann", "The end of Chapter 8"], "gather": ["The eight", "Chapter 9"], "home9": ["Eight ways home", "The end"]}
	for id in Epilogue.HAS:
		var k: String = Epilogue.HAS[id]
		if past.call(id) and not (k == "garrick" and Quests.fin("w18")):
			var n: Array = NAME.get(k, [k.capitalize(), ""])
			l.append([n[0], n[1], func(): return Epilogue.film(k), ""])
	return l
static func quiet() -> bool:
	var G := Game.I
	return G.boss == null and G.mini == null and G.deep == null and G.fight.is_empty() and G.film == null and not G.party.live()
static func films(u: Ui, v: VBoxContainer):
	if not quiet():
		v.add_child(u.label("Not now. Come back when the fight is over and you play alone.", 28, Ui.DIM))
	for q in seen():
		var b := u.button("Watch", watch.bind(q))
		b.disabled = not quiet()
		v.add_child(u.card(q[0], q[1], b, Ui.INK, "stories"))
static func watch(q: Array):
	var G := Game.I
	G.leave_home()
	Game.ui.close_all()
	var who: Actor = null
	if q[3] != "":
		who = Actor.new(q[3])
		G.add_child(who)
		var p: Array = Trials.READY[q[3]].at
		who.position = Vector3(p[0], Game.H(p[0], p[1]), p[1])
		who.scale = Vector3.ONE * (1.2 if q[3] == "aldric" else 1.)
		who.reset_physics_interpolation()
		if who.ap.has_animation(Mini.WHO[q[3]].idle) or Actor.REST.has(Mini.WHO[q[3]].idle):
			who.play(Mini.WHO[q[3]].idle, 0)
	Film.run(q[2].call(), func():
		if who:
			who.queue_free()
		G.music()
		Game.ui.screen("films"), who)
# --- bounties, the Veil ---
static func bounties(u: Ui, v: VBoxContainer):
	var S := Game.S
	v.add_child(u.heading("Bounties today", "work"))
	for id in Bounty.today():
		var on: bool = S.sq.has(id)
		var done: bool = id in S.bdone
		var q := Bounty.make(id, S.sq[id].lv if on else maxi(2, S.level), int(S.sq[id].get("land", Lands.now())) if on else Lands.now())
		var b := u.button("Doing it" if on else "Done" if done else "Take it", func(): u.close(); Game.I.quests.take_bounty(id), not on and not done)
		b.disabled = on or done or S.step < Game.I.at("prologue_3b")
		v.add_child(u.card(q.t, "%s\nPays %d gold and %d experience. Level %d." % [q.ask, q.gold, q.xp, q.lv], b, Ui.INK, "ask"))
	v.add_child(u.label("Three new ones every morning. Finished so far: %d." % int(S.count.get("bounty", 0)), 25, Ui.DIM))
static func veil(u: Ui, v: VBoxContainer):
	var S := Game.S
	var t := u.label("The ring hums. Behind it is a place that Aurevon never finished. A hundred floors. After each one you choose a new power. The powers stay in there. The gold comes home with you.", 32)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	v.add_child(u.label("Your best: floor %d" % int(S.veil) if S.veil else "You have not been inside yet.", 30, Ui.GOLD))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	v.add_child(h)
	h.add_child(u.button("Not now", u.close))
	for f in Veil.open_at():
		var b := u.button("Start at floor %d" % f, func(): u.close(); var x := Veil.new(); Game.I.add_child(x); x.enter(f), true)
		b.disabled = Game.I.mini != null or not Game.I.fight.is_empty() or Game.I.q().kind == "raid"
		h.add_child(b)
	var g := []
	for k in Veil.GIFT:
		if k > int(S.veil):
			g.append("floor %d" % k)
	if g.size():
		v.add_child(u.label("A gift is waiting on " + ", ".join(g.slice(0, 3)) + ".", 26, Ui.DIM))
static func power(u: Ui, v: VBoxContainer):
	var x := Game.I.deep
	v.add_child(u.label("Choose one power for the way down.", 30, Ui.DIM))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	v.add_child(h)
	for p in x.offer:
		var c := PanelContainer.new()
		c.add_theme_stylebox_override("panel", Ui.frame("panel", 52, 30, 26))
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(c)
		var b := VBoxContainer.new()
		b.add_theme_constant_override("separation", 14)
		c.add_child(b)
		var ic := Ui.pic({"atk": "blade", "hp": "heart", "def": "armour", "leech": "heart", "mana": "mana_small", "pot": "health_small", "flask": "health_small", "heal": "bed", "greed": "coin", "cool": "sun"}.get(p[0], "trail"), 84)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.add_child(ic)
		for q in [[p[2], 36, Ui.GOLD, true], [p[3], 28, Ui.INK, false]]:
			var l := u.label(q[0], q[1], q[2], q[3])
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.add_child(l)
		b.add_child(u.button("Take it", func(): u.close(); x.take(p), true))
	v.add_child(u.button("Leave with %d gold" % x.gold, func(): u.close(); x.leave()))
# --- waystone ---
static func stone(u: Ui, v: VBoxContainer, i: int):
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	var rest := func(t: float, w: String):
		if t < 12:
			Game.S.day = int(Game.S.day) + 1
		Game.S.time = t
		Game.life.n = 1. if t > 19 or t < 5 else 0.
		Game.P.hp = Game.stat().hp
		Game.P.mana = Game.stat().mana
		Game.I.new_day()
		Game.I.wilds.clear()
		u.close()
		u.toast(w, "You are rested. The camps out there may have filled again.", 3.5)
		Game.I.save()
	var story: bool = Game.S.step < Game.I.at("prologue_4b") or Game.I.q().kind in ["raid", "inn"]
	for q in [["Rest until morning", 7., "Morning"], ["Rest until night", 21.5, "Night"]]:
		var b := u.button(q[0], rest.bind(q[1], q[2]), true)
		b.disabled = story
		h.add_child(b)
	if story:
		var t := u.label("The story needs this day to go on. You can still travel.", 26, Ui.DIM)
		v.add_child(t)
	v.add_child(u.heading("Travel", "stone"))
	travel(u, v, i)
