class_name Spoils extends Node3D
## Things that fall from beaten villains and animals. Walk near and they come to you. Nothing rare is ever lost: what lies on the ground is saved.
## what: "g:12" gold, "f:wolf:2" hides, "l:greyjaw" the hide of a legendary animal, or anything Loot knows (c: charm, p: potions, o: ore, t: trail, h: coat).
const FUR := {"wolf": ["Wolf pelt", "#8d8f98"], "boar": ["Boar hide", "#7a5236"], "deer": ["Deer hide", "#b98a58"], "bone": ["Cold bone", "#cfc9b4"], "moon": ["Moonsteel", "#a08cff"]}
var list := []
var pile := {} # gold and hides picked up together are shown as one line
var pile_t := 0.
func _ready():
	name = "Spoils"
static func rare(w: String) -> bool:
	return w[0] in ["c", "t", "h", "l"] or w.begins_with("f:moon") or w[0] == "a" and Gear.tier(w) >= 3
static func title(w: String) -> String:
	var k := w.get_slice(":", 0)
	var v := w.get_slice(":", 1)
	match k:
		"g": return "%s gold" % v
		"f":
			var n := int(w.get_slice(":", 2))
			return FUR[v][0] + (" ×%d" % n if n > 1 else "")
		"l": return Hunts.LIST[v].hide
		"c": return Side.CHARMS[v][0]
		"p": return "Health potion" + (" ×" + v if int(v) > 1 else "")
		"a": return Gear.title(w)
		"o": return "Forge ore" + (" ×" + v if int(v) > 1 else "")
		"t": return Side.TRAILS[v][0] + " blade trail"
		"h": return Side.COATS[v][0] + " coat for Bramble"
	return Side.RELICS[v][0] if k == "r" else ""
static func icon(w: String) -> String:
	return {"g": "coin", "f": "hide", "l": "paw", "c": "charm", "p": "health_small", "o": "ore", "t": "trail", "h": "horse", "a": "armour"}.get(w[0], "bag")
func put(w: String, p: Vector3):
	if w == "":
		return
	if Game.I.deep: # the Veil keeps nothing on its floor
		give(w)
		return
	var n := Node3D.new()
	add_child(n)
	look(w, n)
	var a := randf() * TAU
	var r := randf_range(.7, 1.5)
	var to := p + Vector3(sin(a) * r, 0, cos(a) * r)
	if not Game.I.clear_way(p + Vector3.UP, to + Vector3.UP):
		to = p
	to.y = maxf(Game.H(to.x, to.z), -.5) + .32
	n.position = p + Vector3.UP
	list.append({"w": w, "n": n, "t": 0., "a": p + Vector3.UP * .9, "b": to, "fly": 0.})
	if w[0] != "g":
		Game.S.ground.append(w)
	if rare(w):
		Game.fx.play("gem")
		Game.ui.tip("rare")
	Game.ui.tip("drop")
func look(w: String, n: Node3D):
	var G := Game.I
	var c := Color("#ffd27a")
	match w[0]:
		"g":
			n.add_child(G.shape(Quests.ball(.15), Quests.flat("#6b4526"), Vector3.ZERO))
			n.add_child(G.shape(Quests.cyl(.05, .09, .10, 8), Quests.flat("#54351c"), Vector3(0, .16, 0)))
			n.add_child(G.shape(Quests.cyl(.07, .07, .025, 10), Boss.glow("#ffc84a", 1.2), Vector3(.17, -.13, .08)))
		"p":
			n.add_child(G.shape(Quests.ball(.13), Boss.glow("#e0382c", 1.1), Vector3.ZERO))
			n.add_child(G.shape(Quests.cyl(.035, .045, .14, 8), Quests.flat("#d8c49a"), Vector3(0, .17, 0)))
			c = Color("#ff7a6a")
		"a": # a bundle with a plate on it, in the colour of its tier
			var ac: String = Gear.COL[Gear.tier(w)]
			n.add_child(G.shape(Quests.bx(.30, .10, .24), Quests.flat("#4a3524"), Vector3(0, -.04, 0)))
			n.add_child(G.shape(Quests.bx(.20, .07, .16), Boss.glow(ac, .8), Vector3(0, .05, 0)))
			c = Color(ac)
		"o":
			n.add_child(G.shape(Quests.bx(.24, .18, .2), load("res://mat/dstone.tres"), Vector3.ZERO))
			n.add_child(G.shape(Quests.bx(.10, .10, .10), Boss.glow("#ff8a3a", 2), Vector3(.05, .08, .04)))
			c = Color("#ff9a5a")
		"f", "l":
			var col: String = FUR[w.get_slice(":", 1)][1] if w[0] == "f" else Hunts.LIST[w.get_slice(":", 1)].c
			for i in 3:
				var m: MeshInstance3D = G.shape(Quests.bx(.42 - i * .05, .07, .30 - i * .03), Quests.flat(col), Vector3(0, -.08 + i * .07, 0))
				m.rotation.y = i * .14
				n.add_child(m)
			n.add_child(G.shape(Quests.bx(.05, .24, .33), Quests.flat("#3a2616"), Vector3(0, -.01, 0)))
			c = Color(col).lightened(.35)
		_:
			var t := TorusMesh.new()
			t.inner_radius = .10
			t.outer_radius = .14
			var m: MeshInstance3D = G.shape(t, Quests.flat("#c89a4a"), Vector3.ZERO)
			m.rotation.x = PI / 2
			n.add_child(m)
			n.add_child(G.shape(Quests.ball(.08), Boss.glow("#c07aff" if w[0] == "t" else "#6ac8ff" if w[0] == "h" else "#ffc45a", 3), Vector3.ZERO))
			c = Color("#c07aff") if w[0] == "t" else Color("#8ad0ff") if w[0] == "h" else Color("#ffc45a")
	var big := rare(w)
	var beam := MeshInstance3D.new()
	beam.mesh = Quests.cyl(.012, .05 if big else .025, 4.2 if big else 1.1, 8)
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	s.albedo_color = Color(c, .5 if big else .3)
	s.disable_receive_shadows = true
	beam.material_override = s
	beam.position.y = 2.1 if big else .6
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(beam)
	if big:
		var l := OmniLight3D.new()
		l.light_color = c
		l.light_energy = 1.6
		l.omni_range = 4.
		n.add_child(l)
func tick(dt: float):
	var P := Game.P
	for d in list.duplicate():
		d.t += dt
		var n: Node3D = d.n
		var hero := P.position + Vector3.UP * .9
		var far := n.position.distance_to(hero)
		if P.dead <= 0 and d.fly <= 0 and d.t > .7 and (far < 3.4 or (d.t > 18 and far < 45)):
			d.fly = .01
		if d.fly > 0:
			d.fly += dt
			n.position = n.position.lerp(hero, clampf(d.fly * dt * 22, 0, 1))
			if n.position.distance_to(hero) < .7 or d.fly > 1.6:
				take(d)
				continue
		else:
			var k := minf(1, d.t / .55)
			n.position = d.a.lerp(d.b, k) + Vector3.UP * (sin(k * PI) * .9 + (.06 * sin(d.t * 2.6) if k >= 1 else 0.))
			if d.t > 90:
				take(d)
				continue
		n.rotation.y += dt * 1.6
	if pile_t > 0:
		pile_t -= dt
		if pile_t <= 0:
			for k in pile:
				Game.ui.got("%d gold" % pile[k] if k == "g" else FUR[k][0] + " ×%d" % pile[k], "coin" if k == "g" else "hide", false)
			pile = {}
func take(d: Dictionary):
	list.erase(d)
	d.n.queue_free()
	Game.S.ground.erase(d.w)
	Game.fx.play("pick")
	give(d.w)
func give(w: String):
	var S := Game.S
	var v := w.get_slice(":", 1)
	match w[0]:
		"g":
			S.gold += int(v)
			pile.g = pile.get("g", 0) + int(v)
			pile_t = .9
			return
		"f":
			var n := maxi(1, int(w.get_slice(":", 2)))
			S.hides[v] = int(S.hides.get(v, 0)) + n
			pile[v] = pile.get(v, 0) + n
			pile_t = .9
			Game.ui.tip("hide")
			return
		"l":
			if not v in S.trophies:
				S.trophies.append(v)
			Game.ui.got(title(w), "paw", true)
			Game.ui.toast(title(w), "Take it to Bram’s forge. He can make something of it.", 5)
			Game.I.save()
			return
	var had: bool = w[0] == "c" and v in S.charms
	Loot.give(w)
	Game.ui.got("60 gold" if had else title(w), icon(w), rare(w))
	if rare(w):
		Game.ui.toast(title(w), Side.CHARMS[v][1] + " " + Loot.says(v) + "." if w[0] == "c" else Gear.says(w) + "." if w[0] == "a" else "Find it in your bag.", 5)
		Game.fx.play("gem")
		Game.I.save()
## A fight won together: everybody gets a part as big as the damage they did. Small helpers (under 3 in 100) still get one thing.
static func share(dealt: Dictionary, loot: Dictionary) -> Dictionary:
	var all := 0.
	for k in dealt:
		all += dealt[k]
	if all <= 0:
		dealt = {Game.ME: 1.}
		all = 1.
	var out := {}
	for who in dealt:
		var part: float = dealt[who] / all
		var l := []
		for k in loot:
			var n := roundi(loot[k] * part)
			if part >= .10:
				n = maxi(1, n)
			if n > 0:
				l.append(("%s:%d" % [k, n]) if k in ["g", "o", "p"] else "f:%s:%d" % [k, n])
		if l.is_empty():
			l.append("g:%d" % maxi(1, int(loot.get("g", 10) * .03)))
		out[who] = l
	return out
## Whatever still lies about when the hero leaves, falls or opens a save.
func sweep():
	for d in list.duplicate():
		d.n.queue_free()
		if d.w[0] == "g":
			Game.S.gold += int(d.w.get_slice(":", 1))
	list.clear()
	var l: Array = Game.S.ground.duplicate()
	Game.S.ground = []
	for w in l:
		give(w)
# --- who carries what ---
const CHIEF := {"raider": ["raider3", ["Red Osgar", "Split-Ear Dunn", "Mad Hesk", "Captain Rusk", "Old Knuckle", "Bly the Tall", "Iron Marrow", "Scar Wendel"]], "revenant": ["revenant", ["The Root Warden", "Elder Thorn", "Hollow Bastian", "The Quiet Sexton", "Grave-Reeve Holm", "The Nailed Man"]], "wisp": ["wisp", ["The Pale Lantern", "Cold Marguerite", "The Weeping Light", "Last Candle"]]}
static func kind(i: int) -> String:
	for k in Wilds.camps_[i][3]:
		if CHIEF.has(k):
			return k
	return ""
static func chief(i: int) -> String:
	var n: Array = CHIEF[kind(i)][1]
	return n[i % n.size()]
static func camp_of(w: String) -> int:
	for q in Game.S.spoil:
		if q[0] == w:
			return int(q[1])
	return -1
static func where(i: int) -> String:
	var c: Array = Wilds.camps_[i]
	var b := ""
	var bd := 1e9
	for s in Game.I.wilds.sites:
		var d := Vector2(s.p.x - c[0], s.p.z - c[1]).length()
		if d < bd:
			bd = d
			b = s.n
	return b
## A villain in the open land gets this item. Beating him is the only way to it. Returns who and where, in words.
func owe(w: String) -> String:
	if w == "" or (w[0] == "c" and w.get_slice(":", 1) in Game.S.charms) or (w[0] == "t" and w.get_slice(":", 1) in Game.S.trails) or (w[0] == "h" and w.get_slice(":", 1) in Game.S.coats):
		return ""
	var S := Game.S
	var i := camp_of(w) if rare(w) else -1
	if i < 0:
		var best := 1e9
		for k in Wilds.camps_.size():
			if kind(k) == "" or Lands.of(Wilds.camps_[k][0]) != Lands.now():
				continue
			var c: Array = Wilds.camps_[k]
			var s: float = absf(float(c[2]) - S.level) * 40 + Vector2(c[0] - Game.P.position.x, c[1] - Game.P.position.z).length() * .5 + S.spoil.filter(func(q): return int(q[1]) == k).size() * 400
			if s < best:
				best = s
				i = k
		if i < 0: # nobody in this land has a name: somebody somewhere else, then
			for k in Wilds.camps_.size():
				if kind(k) != "" and (i < 0 or absf(float(Wilds.camps_[k][2]) - S.level) < absf(float(Wilds.camps_[i][2]) - S.level)):
					i = k
		S.spoil.append([w, i])
		if Game.I.wilds.camps.has(i) and Game.I.wilds.camps[i].beaten:
			Game.I.wilds.camps.erase(i)
	Game.ui.tip("chief")
	return "%s, near %s" % [chief(i), where(i)]
## Six charms have always been out there with somebody.
func seed_():
	if Game.S.get("seeded"):
		return
	Game.S.seeded = true
	for q in [["coin", 7], ["tooth", 0], ["thimble", 12], ["root", 16], ["glass", 21], ["eye", 25]]:
		if not q[0] in Game.S.charms:
			Game.S.spoil.append(["c:" + q[0], q[1]])
## What an ordinary enemy leaves behind.
static func roll(f: Foe) -> Array:
	var S := Game.S
	var l := []
	var big: bool = not f.elite.is_empty()
	if f.c.get("beast"):
		if FUR.has(f.type):
			l.append("f:%s:%d" % [f.type, 3 if big else 2 if f.type == "boar" and randf() < .4 else 1])
	elif f.c.get("dead"):
		if randf() < {"z1": .3, "z2": .35, "z3": .8}.get(f.type, 0.):
			l.append("f:bone:1")
		l.append("g:%d" % maxi(1, roundi((3 + randi() % 6) * Game.boon("gold"))))
	else:
		l.append("g:%d" % maxi(1, roundi((4 + randi() % 7) * (6. if big else 1.) * Game.boon("gold"))))
		if randf() < (.9 if big else .09):
			l.append("p:1")
		if randf() < (.7 if big else .05) and S.ore < 99:
			l.append("o:1")
		if randf() < (.40 if big else .035):
			l.append(Gear.make(mini(f.level, S.level + 1)))
	return l
func from(f: Foe):
	var S := Game.S
	var p := f.position
	for w in roll(f):
		put(w, p)
	if f.has_meta("camp"):
		var i: int = f.get_meta("camp")
		for q in S.spoil.duplicate():
			if int(q[1]) == i:
				S.spoil.erase(q)
				put(q[0], p)
