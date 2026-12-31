class_name Veil extends Node3D
## The ring in the village square leads to a place that never ends: a hundred floors, a new power after each one, and a guardian on every tenth.
const POWERS := [["atk", 12, "Whetted oath", "12% more attack"], ["hp", 14, "Stone heart", "14% more health"], ["def", 7, "Iron skin", "7 more defence"], ["leech", 16, "Red thirst", "16 health back for every enemy beaten"], ["stam", 25, "Long breath", "Stamina returns 25% faster"], ["mana", 25, "Deep well", "25 more mana"], ["run", 9, "Light feet", "You run 9% faster"], ["pot", 40, "Strong brew", "Potions heal 40% more"], ["cool", 9, "Quick oath", "Skills are ready 9% sooner"], ["heal", 0, "A quiet moment", "Heal half your health now"], ["flask", 0, "Two more flasks", "Two health potions, yours to keep"], ["greed", 30, "Heavy pockets", "30% more gold in the Veil"]]
const GIFT := {10: "c:thimble", 20: "o:4", 30: "t:violet", 40: "c:glass", 50: "h:night", 60: "o:8", 70: "t:venom", 80: "c:root", 90: "o:12", 100: "h:ghost"}
var floor_ := 1
var foes := []
var t := 1.4
var power := {}
var offer := []
var gold := 0
func mood(): # what the place does to the light
	pass
static func open_at() -> Array:
	var b := int(Game.S.veil)
	return [1] if b < 10 else [1, b / 10 * 10 + 1]
func enter(at: int):
	floor_ = at
	name = "Veil"
	var G := Game.I
	G.deep = self
	G.zone = maxi(0, G.zone)
	G.wilds.clear()
	G.party.clear_foes()
	Foe.tokens = 0
	for i in at / 4: # starting deeper: some of the powers you would have had
		take(POWERS[[0, 1, 2][i % 3]], false)
	Game.P.hp = Game.stat().hp
	Game.P.mana = Game.stat().mana
	G.go_to(Vector3(G.AR.x, 0, G.AR.y + 9), PI)
	Game.fx.play("bell")
	begin()
func begin():
	t = 1.5
	foes = []
	Game.ui.toast("Floor %d" % floor_, "A guardian stands here" if floor_ % 10 == 0 else "", 2.4)
	Game.I.music()
func fill():
	var r := RandomNumberGenerator.new()
	r.seed = hash("veil%d" % floor_)
	var kinds := ["wolf", "raider"]
	if floor_ > 3: kinds.append("boar")
	if floor_ > 5: kinds.append("archer")
	if floor_ > 8: kinds.append("revenant")
	if floor_ > 12: kinds.append("wisp")
	var n := mini(7, 2 + floor_ / 5 + (1 if r.randf() < .4 else 0))
	var big := floor_ % 5 == 0
	if big:
		n = 1 + floor_ / 25
	var C := Vector3(Game.AR.x, 0, Game.AR.y)
	for i in n + (1 if big else 0):
		var a := i * TAU / (n + 1) + r.randf() * .5
		var e: Array = []
		var k: String = kinds[r.randi() % kinds.size()]
		if i == n:
			var g: int = floor_ / 5 % 4
			e = [["garrick", "The echo at the gate", 1.12, 3.4], ["wolf2", "The one who waits outside", 1.7, 3.], ["aldric", "The echo who can not rest", 1.2, 3.8], ["orsa", "The echo of a bell", 1.05, 3.2]][g].duplicate()
			e[3] += floor_ * .02
			k = ["raider", "wolf", "revenant", "wisp"][g]
		var f := Foe.new().setup(k, C.x + sin(a) * 11., C.z + cos(a) * 11. - 2, maxi(1, floor_), true)
		if e.size():
			f.grow(e)
		Game.I.add_child(f)
		f.job = "veil"
		f.reset_physics_interpolation()
		foes.append(f)
func tick(dt: float):
	if Game.P.dead > 0:
		return
	if t > 0:
		t -= dt
		if t <= 0 and foes.is_empty():
			fill()
		return
	if foes.any(func(f): return is_instance_valid(f) and f.hp > 0):
		return
	won()
func won():
	var S := Game.S
	var g := roundi((14 + floor_ * 5) * (1. + power.get("greed", 0) / 100.) * Game.boon("gold"))
	S.gold += g
	gold += g
	Game.I.add_xp(30 + floor_ * 14)
	var first: bool = floor_ > int(S.veil)
	S.veil = maxi(int(S.veil), floor_)
	if first and GIFT.has(floor_):
		var it := Loot.give(GIFT[floor_])
		S.dia += 2
		Game.ui.say("The keeper of floor %d dropped %s and 2 blue diamonds." % [floor_, it], 6)
	if first and floor_ % 4 == 0:
		S.ore += 1
	Deeds.check()
	Game.I.save()
	t = 99.
	offer = POWERS.duplicate()
	offer.shuffle()
	offer = offer.slice(0, 3)
	Game.fx.play("gem")
	Game.ui.screen("power")
func take(p: Array, go := true):
	match p[0]:
		"heal":
			Game.P.hp = minf(Game.stat().hp, Game.P.hp + Game.stat().hp * .5)
		"flask":
			Game.S.pots.health_small += 2
		_:
			var was: int = Game.stat().hp
			power[p[0]] = power.get(p[0], 0) + p[1]
			Game.P.hp += maxi(0, Game.stat().hp - was)
	if go:
		Game.P.hp = minf(Game.stat().hp, Game.P.hp + Game.stat().hp * .08)
		if floor_ >= 100:
			leave("You reached the bottom. There is a door there, and it has your name on it.")
			return
		floor_ += 1
		begin()
func leave(w := ""):
	for f in foes:
		if is_instance_valid(f) and f.hp > 0:
			f.gone()
	var G := Game.I
	G.deep = null
	Game.P.hp = minf(Game.P.hp, Game.stat().hp)
	G.go_to(Vector3(0, 0, 12), PI)
	Game.ui.toast("The Veil lets go", "Floor %d, %d gold. Your best is floor %d." % [floor_, gold, int(Game.S.veil)], 5)
	if w:
		Game.ui.say(w, 7)
	G.music()
	G.save()
	queue_free()
