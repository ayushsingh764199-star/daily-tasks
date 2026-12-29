class_name Chapters
## The story as a list: chapters, their objectives, and a tick for everything that is done.
static var SAY := { # shorter names for the list, where the text on the screen is a scene of its own
	"prologue_3c": "Hear Sergeant Holt’s story in the Vane house", "prologue_4b": "Rest at Rowan’s inn", "prologue_4c": "Defend Hearthcross in the night raid", "prologue_4d": "Talk to Iona by the stables",
	"ch01_1": "Find Silas in Lantern Hollow", "ch01_2a": "Hear Mara’s story in Orsa’s house", "ch01_2b": "Follow the bell in the fog", "ch01_3": "Light the three right lanterns", "ch01_4": "Bring the lost traveller to the ossuary gate", "ch01_4b": "Get past the knight at the ossuary gate", "ch01_5": "Defeat Morthael, the Grave God", "ch01_6": "Go home and tell Rowan"}
static var open := {} # finished chapters the player has unfolded
static func name_(q: Dictionary) -> String:
	return SAY.get(q.id, q.text)
## [{name, title, from, to}]: which steps belong to which chapter. "to" is one past the last.
static func all() -> Array:
	var l := []
	var Q: Array = Game.D.QUEST
	for i in Q.size():
		if Q[i].kind == "free":
			continue
		if l.is_empty() or l[-1].title != Q[i].ch:
			l.append({"name": "Prologue" if l.is_empty() else "Chapter %d" % l.size(), "title": Q[i].ch, "from": i, "to": i + 1})
		else:
			l[-1].to = i + 1
	return l
static func of(step: int) -> Dictionary:
	for c in all():
		if step >= c.from and step < c.to:
			return c
	return {}
static func done(c: Dictionary) -> int:
	return clampi(int(Game.S.step) - c.from, 0, c.to - c.from)
static func finished(c: Dictionary) -> bool:
	return int(Game.S.step) >= c.to
## The parts of the objective he is on: [words, done].
static func parts(q: Dictionary) -> Array:
	var S := Game.S
	var l := []
	match q.kind:
		"talk":
			if q.who.size() > 1:
				for w in q.who:
					l.append([Game.D.TALK[w].name, w in S.prog])
		"collect":
			for i in q.at.size():
				l.append([(Game.D.STONES[i][0] if q.set == "grave_inscriptions" and i in S.prog else ["First", "Second", "Third", "Fourth", "Fifth"][i] + (" stone" if q.set == "grave_inscriptions" else " place" if q.set == "ring" else " find" if q.set == "ward" else " piece")), i in S.prog])
		"bells":
			for i in 3:
				l.append(["The " + ["river", "mine", "road"][i] + " bell", i < S.prog.size()])
		"lanterns":
			for i in 3:
				l.append([["First", "Second", "Third"][i] + " lantern", i < S.prog.size()])
	return l
static func line(u: Ui, icon: String, t: String, c: Color, right := "", z := 29, indent := 0) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	if indent:
		var gap := Control.new()
		gap.custom_minimum_size.x = indent
		h.add_child(gap)
	h.add_child(Ui.pic(icon, 40 if indent == 0 else 28))
	var l := u.label(t, z, c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	if right:
		var r := u.label(right, z - 3, c)
		r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(r)
	return h
const GREEN := Color("#a9d68a")
static func block(u: Ui, c: Dictionary, unfold: bool, key := true) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Ui.frame("card", 26, 26, 18))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 9)
	p.add_child(v)
	var n: int = c.to - c.from
	var k := done(c)
	var full := finished(c)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	v.add_child(h)
	h.add_child(Ui.pic("tick" if full else "quest", 52))
	var x := VBoxContainer.new()
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x.add_theme_constant_override("separation", -2)
	h.add_child(x)
	x.add_child(u.label("%s: %s" % [c.name, c.title], 32, Ui.GOLD, true))
	x.add_child(u.label("Done. All %d objectives finished." % n if full else "%d of %d objectives done" % [k, n], 26, GREEN if full else Ui.DIM))
	if full and key:
		var b := u.button("Hide" if unfold else "Show", func(): open[c.name] = not unfold; u.screen("journal"))
		b.name = "Fold"
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
	elif full:
		var b := u.button("Keep playing", u.close, true)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
	else:
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.max_value = n
		bar.value = k
		bar.custom_minimum_size.y = 8
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_theme_stylebox_override("background", u.box(Color(0, 0, 0, .5), Color.TRANSPARENT, 4, 0))
		bar.add_theme_stylebox_override("fill", u.box(Color("#d9a441"), Color.TRANSPARENT, 4, 0))
		v.add_child(bar)
	if not unfold:
		return p
	for i in range(c.from, c.to):
		var q: Dictionary = Game.D.QUEST[i]
		var s := int(Game.S.step)
		if i < s:
			v.add_child(line(u, "tick", name_(q), Color("#cfc7b4"), "Done"))
		elif i == s:
			v.add_child(line(u, "now", name_(q), Ui.GOLD, "Now", 31))
			for w in parts(q):
				v.add_child(line(u, "tick" if w[1] else "todo", w[0], GREEN if w[1] else Ui.DIM, "", 26, 54))
		else:
			v.add_child(line(u, "todo", name_(q), Ui.DIM))
	return p
static func list(u: Ui, v: VBoxContainer):
	var L := all()
	var any := false
	for i in L.size():
		if int(Game.S.step) < L[i].from: # later chapters stay a surprise
			break
		var full := finished(L[i])
		var last: bool = i == L.size() - 1
		v.add_child(block(u, L[i], open.get(L[i].name, last) if full else true))
		any = true
	if any and finished(L[-1]):
		v.add_child(u.card("The end", "The story of the eight is told. Walk the exile again from the hero page, or go and see who still needs you.", null, Ui.INK, "map"))
## The page that opens when a chapter ends.
static func ended(u: Ui, v: VBoxContainer):
	var L := all().filter(finished)
	if L.is_empty():
		return
	v.add_child(block(u, L[-1], true, false))
## A step was finished: show the tick. A finished chapter gets its own page.
static func tell(a: Dictionary, i: int):
	var c := of(i)
	if c.is_empty():
		return
	var last: bool = i == c.to - 1
	Game.ui.ticked("%s done" % c.name if last else "Objective done", c.title if last else name_(a))
