class_name Wardrobe
## The pages for gear and skills: what he wears, what is in the bag, what the forge can do, and the skill tree.
static var pick := -1 # which place on the body is shown: -1 for all
static func col(t: int) -> Color:
	return Color(Gear.COL[t])
static func square(u: Ui, i: int) -> PanelContainer:
	var w: String = Gear.on()[i]
	var id := Heroes.mine()
	var b := u.button("All" if pick == i else "Show", func(): pick = -1 if pick == i else i; u.screen("bag"), pick == i)
	b.name = "slot%d" % i
	b.custom_minimum_size.x = 120
	if w == "":
		return u.card(Gear.SETS[id][1][i], "Nothing yet. Enemies, villains and the forge have it", b, Ui.DIM, "armour")
	return u.card(Gear.title(w), Gear.says(w), b, col(Gear.tier(w)), "armour")
static func bag(u: Ui, v: VBoxContainer):
	var S := Game.S
	var id := Heroes.mine()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	v.add_child(h)
	var a := VBoxContainer.new()
	var b := VBoxContainer.new()
	for c in [a, b]:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.add_theme_constant_override("separation", 8)
		h.add_child(c)
	var n := Gear.count()
	a.add_child(u.heading("%s armour: %d of 5" % [Gear.SETS[id][0], n], "armour"))
	for i in 5:
		a.add_child(square(u, i))
	var ok := "◆ "
	var no := "◇ "
	var t := u.label("%s2 pieces: stamina and mana return 5%% faster\n%s4 pieces: %s\n%s5 pieces: %s, every 30 seconds" % [ok if n >= 2 else no, ok if n >= 4 else no, Gear.SETS[id][2].left(1).to_lower() + Gear.SETS[id][2].substr(1), ok if n >= 5 else no, Gear.SETS[id][3].left(1).to_lower() + Gear.SETS[id][3].substr(1)], 25, Ui.INK)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	a.add_child(t)
	var nt := u.label("Armour takes the shape of whoever wears it, so it fits all eight heroes.", 25, Ui.DIM)
	nt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	a.add_child(nt)
	b.add_child(u.heading("Bag: %d of %d%s" % [S.bag.size(), Gear.ROOM, ", stash: %d" % S.stash.size() if S.stash.size() else ""], "bag"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	b.add_child(row)
	var best := u.button("Wear the best", func(): Gear.best(); Game.fx.play("pick"); Game.I.save(); u.screen("bag"), true)
	best.disabled = not S.bag.any(func(w): return Gear.can(w) and (S.wear[Gear.slot(w)] == "" or Gear.worth(w) > Gear.worth(S.wear[Gear.slot(w)])))
	row.add_child(best)
	var low := lower()
	var sum := 0
	for w in low:
		sum += Gear.price(w)
	var sure := [false]
	var sell := u.button("Sell what is weaker: %d" % low.size(), func(): pass)
	sell.disabled = low.is_empty()
	sell.pressed.connect(func():
		if not sure[0]:
			sure[0] = true
			sell.text = "Sure? %d gold" % sum
			return
		for w in low:
			Gear.sell(w)
		Game.fx.play("pick")
		Game.I.save()
		u.screen("bag"))
	row.add_child(sell)
	for c in [best, sell]:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l: Array = S.bag.filter(func(w): return pick < 0 or Gear.slot(w) == pick)
	l.sort_custom(func(x, y): return Gear.worth(x) > Gear.worth(y))
	if l.is_empty():
		b.add_child(u.card("Nothing here", "Strong enemies and villains drop armour. So do others, now and then.", null, Ui.DIM, "bag"))
	for w in l:
		var on: String = S.wear[Gear.slot(w)]
		var d: int = Gear.DEF[Gear.tier(w)][Gear.slot(w)] - (Gear.DEF[Gear.tier(on)][Gear.slot(w)] if on != "" else 0)
		var say := Gear.says(w) + (". %s%d defence" % ["+" if d >= 0 else "", d] if on != "" else ". You wear nothing there")
		var box := HBoxContainer.new()
		box.add_theme_constant_override("separation", 8)
		var wb := u.button("Wear" if Gear.can(w) else "Level %d" % Gear.LEVEL[Gear.tier(w)], func(): Gear.wear(w); Game.fx.play("pick"); Game.I.save(); u.screen("bag"), d > 0)
		wb.disabled = not Gear.can(w)
		box.add_child(wb)
		box.add_child(u.button("%d gold" % Gear.price(w), func(): Gear.sell(w); Game.fx.play("pick"); u.screen("bag")))
		b.add_child(u.card(Gear.title(w), say, box, col(Gear.tier(w)), "armour"))
## Pieces of a lower tier than what he already wears in that place.
static func lower() -> Array:
	var S := Game.S
	return S.bag.filter(func(w): return S.wear[Gear.slot(w)] != "" and Gear.tier(w) < Gear.tier(S.wear[Gear.slot(w)]))
static func forge(u: Ui, v: VBoxContainer):
	var S := Game.S
	var id := Heroes.mine()
	var t := int(S.weapon)
	v.add_child(u.card("%d villain’s mark%s, %d guardian relic%s, %d God seal%s" % [S.marks, "" if S.marks == 1 else "s", S.guards, "" if S.guards == 1 else "s", S.seals, "" if S.seals == 1 else "s"], "Every small villain leaves a mark, every guardian a relic, also when you beat them again at the inn. Aurevon keeps the seals.", null, Ui.INK, "skull"))
	v.add_child(u.card(Heroes.blade(t), "%s. Attack %d.\n%s." % [Gear.TIER[t], attack(t), Gear.PASS[id][t]], null, col(t), "blade"))
	if t < 5:
		var c: Array = Gear.FORGE[t]
		var up: int = Gear.LEVEL[t + 1]
		var box := HBoxContainer.new()
		box.add_theme_constant_override("separation", 8)
		var done := func(): Game.I.gear(); Game.ui.toast(Heroes.blade(int(S.weapon)), Gear.PASS[id][int(S.weapon)] + ".", 5); u.screen("forge")
		var b := u.button("Forge", func(): if Gear.forge(): done.call(), true)
		b.name = "ForgeUp"
		b.disabled = S.level < up or not Gear.has(c)
		box.add_child(b)
		if c[5]:
			var g := u.button("%d diamonds" % c[5], func(): if Gear.forge(true): done.call())
			g.disabled = S.level < up or S.dia < c[5]
			box.add_child(g)
		v.add_child(u.card(Heroes.blade(t + 1), "%s. Attack %d. You keep everything the old blade can do.\nNew: %s.\nNeeds level %d, %s." % [Gear.TIER[t + 1], attack(t + 1), Gear.PASS[id][t + 1].left(1).to_lower() + Gear.PASS[id][t + 1].substr(1), up, Gear.bill(c)], box, col(t + 1), "forge"))
static func attack(t: int) -> int:
	return int(Game.attack(1, t, 0) - 27)
## Under the suit: one tier up for each piece he wears.
static func pieces(u: Ui, v: VBoxContainer):
	var S := Game.S
	v.add_child(u.heading("Your pieces of armour", "armour"))
	for i in 5:
		var w: String = S.wear[i]
		if w == "":
			var c := [60 + 12 * int(S.level), 1, 0, 0, 0, 0]
			var t := mini(Gear.tier_of(S.level), 1)
			var nw := "a:%d:%d:%s" % [i, t, ["hp", "atk", "cool", "stam", "run"][i]]
			var b := u.button("Make it", func(): if Gear.pay(c): S.wear[i] = nw; Gear.fresh(); Game.fx.play("gem"); Game.I.save(); u.screen("forge"), true)
			b.disabled = not Gear.has(c)
			v.add_child(u.card(Gear.title(nw), "%s.\nNeeds %s." % [Gear.says(nw), Gear.bill(c)], b, col(t), "armour"))
			continue
		var t := Gear.tier(w)
		if t >= 5:
			v.add_child(u.card(Gear.title(w), Gear.says(w) + ". There is nothing better", null, col(t), "armour"))
			continue
		var c := Gear.lift_cost(t)
		var nx := "a:%d:%d:%s" % [i, t + 1, Gear.trait_(w)]
		var b := u.button("Improve", func(): if Gear.lift(i): Game.fx.play("gem"); Game.I.save(); u.screen("forge"), true)
		b.disabled = S.level < Gear.LEVEL[t + 1] or not Gear.has(c)
		v.add_child(u.card("%s → %s" % [Gear.title(w), Gear.TIER[t + 1]], "%s.\nNeeds level %d, %s." % [Gear.says(nx), Gear.LEVEL[t + 1], Gear.bill(c)], b, col(t), "armour"))
static func tree(u: Ui, v: VBoxContainer):
	var h := Heroes.mine()
	var n := Tree_.left()
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 20)
	v.add_child(top)
	var tl := u.label("%s: %d point%s to spend" % [Heroes.name_(), n, "" if n == 1 else "s"], 38, Ui.GOLD if n else Ui.INK, true)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(tl)
	var sure := [false]
	var f := u.button("Start over: %d gold" % Tree_.price(), func(): pass)
	f.disabled = Tree_.used() == 0 or Game.S.gold < Tree_.price() or Game.I.boss != null or Game.I.mini != null
	f.pressed.connect(func(): if sure[0]: Tree_.forget(); Gear.fresh(); Game.I.save(); u.screen("tree") else: sure[0] = true; f.text = "Sure?")
	top.add_child(f)
	top.add_child(u.button("Back", u.screen.bind("menu")))
	var g := HBoxContainer.new()
	g.add_theme_constant_override("separation", 16)
	v.add_child(g)
	var N := Tree_.nodes(h)
	for i in 3:
		var c := VBoxContainer.new()
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.add_theme_constant_override("separation", 6)
		g.add_child(c)
		c.add_child(u.heading(Tree_.BRANCH[i][0], Tree_.BRANCH[i][1]))
		for q in N[i]:
			var r := Tree_.r(q[0])
			var open: bool = q[4] == "" or Tree_.r(q[4]) >= q[5]
			var b := u.button("Add", func(): Tree_.learn(q); Gear.fresh(); Game.fx.play("pick"); Game.I.save(); u.screen("tree"), Tree_.can(q))
			b.name = "learn_" + q[0]
			b.disabled = not Tree_.can(q)
			var need := ""
			if not open:
				for p in N[i]:
					if p[0] == q[4]:
						need = "\nFirst: %s %d" % [p[1], q[5]]
			c.add_child(u.card(q[1], "%s  %s%s" % ["◆".repeat(r) + "◇".repeat(q[2] - r), q[3], need], b if r < q[2] else null, Ui.GOLD if r == q[2] else Ui.INK if open else Ui.DIM, ""))
	var l := u.label("Every hero has a tree of their own, and all the points you have ever earned. A point comes with every second level.", 26, Ui.DIM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
