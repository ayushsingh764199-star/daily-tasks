class_name Lands
## Every land of the game, side by side from east to west. 0 = the first land, 1 = Cherry Blossom Valley, 2 = the Lava Caldera, 3 = the Crystal Underworld, 4 = the Sunscorched Desert, 5 = Blackwater Swamp, 6 = Frost Peaks, 7 = Cursed Wasteland, 8 = Sovereign’s Exile.
const N := 15
const STORY := 9 # the lands before this number belong to the story; from here on each is a Wildland with its own book
static var EXTRA := [Glow, Canopy, Copper, Ebb, Drummer, Hark] # their books, in order
const X := [0., -2000., -4000., -6000., -8000., -10000., -12000., -14000., -16000., -18000., -20000., -22000., -24000., -26000., -28000.]
const DIR := ["res://world/", "res://world/valley/", "res://world/caldera/", "res://world/under/", "res://world/desert/", "res://world/swamp/", "res://world/frost/", "res://world/waste/", "res://world/exile/", "res://world/grove/", "res://world/jungle/", "res://world/badland/", "res://world/atoll/", "res://world/savanna/", "res://world/seaice/"]
const FILE := ["world", "valley", "caldera", "under", "desert", "swamp", "frost", "waste", "exile", "grove", "jungle", "badland", "atoll", "savanna", "seaice"]
const HALL := [Vector2(0, -205), Vector2(-2000, -300), Vector2(-4000, -300), Vector2(-6000, -300), Vector2(-8000, -300), Vector2(-10000, -300), Vector2(-12000, -300), Vector2(-14000, -300), Vector2(-16000, -300), Vector2(-18000, -262), Vector2(-20000, -278), Vector2(-22000, -276), Vector2(-24000, -276), Vector2(-26000, -276), Vector2(-28000, -276)] # where each guardian waits
const DOOR := [Vector3(1.5, 0, -176), Vector3(-1998.5, 0, -272), Vector3(-3998.5, 0, -268), Vector3(-5998.5, 0, -262), Vector3(-7998.5, 0, -250), Vector3(-9998.5, 0, -270), Vector3(-11998.5, 0, -266), Vector3(-13998.5, 0, -270), Vector3(-15998.5, 0, -266), Vector3(-17998.5, 0, -236), Vector3(-19998.5, 0, -246), Vector3(-21998.5, 0, -246), Vector3(-23998.5, 0, -246), Vector3(-25998.5, 0, -246), Vector3(-27998.5, 0, -246)] # outside his gate
const HOME := [Vector2(0, 14), Vector2(-2000, 58), Vector2(-4000, 58), Vector2(-6000, 58), Vector2(-8000, 58), Vector2(-10000, 58), Vector2(-12000, 58), Vector2(-14000, 58), Vector2(-16000, 70), Vector2(-18000, 58), Vector2(-20000, 58), Vector2(-22000, 58), Vector2(-24000, 58), Vector2(-26000, 58), Vector2(-28000, 58)] # where the fallen wake up
const GATE := [Vector3(16.4, 0, -10.2), Vector3(-2000, 0, 178), Vector3(-4000, 0, 178), Vector3(-6000, 0, 178), Vector3(-8000, 0, 178), Vector3(-10000, 0, 178), Vector3(-12000, 0, 178), Vector3(-14000, 0, 178), Vector3(-16000, 0, 178), Vector3(-18000, 0, 178), Vector3(-20000, 0, 178), Vector3(-22000, 0, 178), Vector3(-24000, 0, 178), Vector3(-26000, 0, 178), Vector3(-28000, 0, 178)] # the road in
const NAME := ["Open Grassland", "Cherry Blossom Valley", "Lava Caldera", "Crystal Underworld", "Sunscorched Desert", "Blackwater Swamp", "Frost Peaks", "Cursed Wasteland", "Sovereign’s Exile", "Luminous Mushroom Grove", "Emerald Jungle", "Shattered Badlands", "Azure Archipelago", "Golden Savanna", "Frozen Sea"]
const TOWN := ["Hearthcross", "Moonpetal", "Emberforge", "Prismhold", "Saffron Court", "Reedhaven", "Snowwatch", "Lastlight", "The Last Sanctuary", "Glowfen", "Canopy Crossing", "Copperledge", "Saltwind Harbor", "Sunward Camp", "Iceharbor"]
const BOSS := ["morthael", "vespera", "bellkeeper", "nyx", "king", "puppeteer", "abaddon", "unborn", "aurevon"]
const GEM := ["emerald", "moonstone", "topaz", "amethyst", "sapphire", "garnet", "frost diamond", "void opal", "", "", "", "", "", "", ""]
const STEP := ["ch01_5", "ch02_5", "ch03_5", "ch04_5", "ch05_5", "ch06_5", "ch07_5", "ch08_4", "ch09_4", "", "", "", "", "", ""] # the step of the story that each guardian ends
const GLOW := ["#5affa0", "#cfe4ff", "#ffb84a", "#a87aff", "#5a9aff", "#ff5a6a", "#9ad8ff", "#c8a0ff", "#ffd890", "#b088ff", "#7af0a0", "#ff9a5a", "#7ae8f0", "#ffd070", "#9ae8ff"]
const LEVEL := [0, 16, 26, 32, 38, 45, 52, 59, 66, 8, 20, 28, 32, 35, 45] # recommended for walking about
const FOE := [6, 17, 27, 33, 38, 44, 51, 58, 64, 8, 20, 28, 32, 35, 45]
const REALM := ["", "in the valley", "in the caldera", "in the underworld", "in the desert", "in the swamp", "in the snow", "in the ash", "in the exile", "in the grove", "in the jungle", "in the badlands", "in the islands", "in the savanna", "on the frozen sea"]
const BEASTS := [[], ["hollow", "hollow", "echo"], ["sentry", "crawler", "crawler"], ["threadling", "cwolf", "sentinel"], ["stalker", "husk", "sandsentry"], ["croc", "marion", "drowner"], ["hound", "wail", "rime"], ["withered", "voidling", "graven"], ["voidling", "graven", "voidling"], ["clicker", "sporeling", "clicker"], ["viner", "hornwasp", "viner"], ["orer", "geoscorp", "orer"], ["wreckser", "reefer", "wreckser"], ["jackal", "lioness", "jackal"], ["icewraith", "salvor", "icewraith"]] # who lives there
const CHIEF := ["", "hollow", "sentry", "sentinel", "sandsentry", "marion", "rime", "graven", "graven", "sporeling", "viner", "orer", "reefer", "lioness", "salvor"]
static func of(x: float) -> int:
	return 0 if x >= -900. else 1 if x > -3000. else 2 if x > -5000. else 3 if x > -7000. else 4 if x > -9000. else 5 if x > -11000. else 6 if x > -13000. else 7 if x > -15000. else 8 if x > -17000. else mini(N - 1, roundi(x / -2000.))
static func realm(i: int) -> Node3D:
	if i >= STORY:
		return Wildland.at[i] if is_instance_valid(Wildland.at.get(i)) else null
	return (Valley.I if is_instance_valid(Valley.I) else null) if i == 1 else (Caldera.I if is_instance_valid(Caldera.I) else null) if i == 2 else (Underworld.I if is_instance_valid(Underworld.I) else null) if i == 3 else (Desert.I if is_instance_valid(Desert.I) else null) if i == 4 else (Swamp.I if is_instance_valid(Swamp.I) else null) if i == 5 else (Frost.I if is_instance_valid(Frost.I) else null) if i == 6 else (Waste.I if is_instance_valid(Waste.I) else null) if i == 7 else (Exile.I if is_instance_valid(Exile.I) else null) if i == 8 else null
static func ready_(x: float) -> bool:
	var i := of(x)
	return i == 0 or realm(i) != null
static func open(x: float) -> Node3D:
	if of(x) >= STORY:
		return Wildland.open(of(x))
	return Valley.open() if of(x) == 1 else Caldera.open() if of(x) == 2 else Underworld.open() if of(x) == 3 else Desert.open() if of(x) == 4 else Swamp.open() if of(x) == 5 else Frost.open() if of(x) == 6 else Waste.open() if of(x) == 7 else Exile.open() if of(x) == 8 else null
## Where the hero is, also while he is inside a house.
static func now() -> int:
	return of(Game.here().x) if Game.P != null else 0
static func town(p: Vector3) -> bool:
	return Valley.town(p) or Caldera.town(p) or Underworld.town(p) or Desert.town(p) or Swamp.town(p) or Frost.town(p) or Waste.town(p) or Exile.town(p) or Wildland.town(p)
static func side(x: float) -> int:
	return of(x)
## --- only the land you are in is kept in memory: its ground, trees, buildings and people's bodies. What the game must know about the others stays ---
static var awake := asleep()
static func asleep() -> Array: # at the start only the first land
	return range(N).map(func(i): return i == 0)
static func ground(i: int) -> Land:
	return Game.land if i == 0 else realm(i).land if realm(i) else null
static func holder(i: int) -> Node3D: # what carries the buildings
	return Game.I.world if i == 0 else realm(i)
static func town_(i: int) -> Node:
	return holder(i).get_node_or_null("Built") if holder(i) else null
static func build(i: int):
	var p: String = DIR[i] + FILE[i] + Power.lite + ".scn"
	var n: Node = load(p).instantiate()
	if i == 0: # the great ring stands on its own and always stays
		var b := n.get_node("Built")
		n.remove_child(b)
		b.owner = null
		n.free()
		n = b
		for m in n.get_children(): # small things cast no shadow of their own
			if m.visibility_range_end > 0 or m.name.begins_with("ridge") or m.name.begins_with("log"):
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.name = "Built"
	holder(i).add_child(n)
	if Game.I.env:
		Power.thin(n)
	if i >= STORY and book(i).CFG.has("rain"):
		realm(i).calm(book(i).after())
static func book_(i: int) -> Dictionary:
	if i >= STORY:
		return Wildland.data_.get(i, {})
	return Game.data if i == 0 else Valley.data if i == 1 else Caldera.data if i == 2 else Underworld.data if i == 3 else Desert.data if i == 4 else Swamp.data if i == 5 else Frost.data if i == 6 else Waste.data if i == 7 else Exile.data
static func wake(i: int):
	if awake[i] or ground(i) == null:
		return
	awake[i] = true
	ground(i).open(book_(i), true)
	Power.thin(ground(i))
	build(i)
	for f in people(i):
		f.process_mode = Node.PROCESS_MODE_INHERIT
		f.a.wake()
	Actor.bodies = {}
static func rest(i: int):
	if not awake[i] or ground(i) == null:
		return
	awake[i] = false
	ground(i).shed()
	var b := town_(i)
	if b:
		b.free()
	for f in people(i):
		f.a.rest()
		f.process_mode = Node.PROCESS_MODE_DISABLED
static func people(i: int) -> Array:
	return (Game.life.folk + Game.I.folk.values() if Game.life else []).filter(func(f): return is_instance_valid(f) and of(f.home.x) == i and not f.follow)
static func others(i: int):
	for k in N:
		if k != i:
			rest(k)
static func rebuild(): # another kind of buildings, after a change of the settings
	for i in N:
		var b := town_(i)
		if b:
			b.free()
			build(i)
## The story data of a land.
static func book(i: int):
	if i >= STORY:
		return EXTRA[i - STORY]
	return Vale if i == 1 else Ember if i == 2 else Deep if i == 3 else Sand if i == 4 else Marsh if i == 5 else Winter if i == 6 else Ash if i == 7 else Last
## A film of the land a villain belongs to.
static func meet(k: String, p: Vector3, yw: float) -> Array:
	for b in EXTRA:
		if b.WHO.has(k):
			return reel(b.N).meet(k, p, yw)
	return Threshold.meet(k, p, yw) if Ash.WHO.has(k) else Hush.meet(k, p, yw) if Winter.WHO.has(k) else Masque.meet(k, p, yw) if Marsh.WHO.has(k) else Mirage.meet(k, p, yw) if Sand.WHO.has(k) else Loom.meet(k, p, yw) if Deep.WHO.has(k) else Cinder.meet(k, p, yw) if Ember.WHO.has(k) else Reel.meet(k, p, yw) if Vale.WHO.has(k) else Tale.meet(k, p, yw)
static func grave(k: String) -> Array: # the film before a guardian
	return {"morthael": Tale.grave, "vespera": Reel.bride, "bellkeeper": Cinder.keeper, "nyx": Loom.guide, "king": Mirage.crown, "puppeteer": Masque.house, "abaddon": Hush.maw, "unborn": Threshold.hollow, "aurevon": Homeward.throne}[k].call()
static func who(k: String) -> int: # which land a guardian belongs to
	return maxi(0, BOSS.find(k))
## The way from one land to the next: always through the road the lands share.
static func way(a: int, b: int) -> Vector3:
	if a >= STORY: # beside the story: back through the gate
		return GATE[a] + Vector3(-2.6 if b != 0 else 2.6, 0, 3)
	if b >= STORY:
		var d: Array = book(b).CFG.door[0]
		return Vector3(d[1], 0, d[2]) if of(d[1]) == a else way(a, of(d[1]))
	if a == 8:
		return GATE[8] + Vector3(-2.6 if b == 7 else 2.6, 0, 3)
	if b == 8 and a == 7:
		return Vector3(-14000, 0, -317.6)
	if b == 8:
		return way(a, 7)
	if a == 7:
		return GATE[7] + Vector3(-2.6 if b == 6 else 2.6, 0, 3)
	if a == 6 and b == 7:
		return GATE[6] + Vector3(0, 0, 6)
	if a == 0 and b == 7:
		return Vector3(30.6, 0, -10.4)
	if a == 6:
		return GATE[6] + Vector3(-2.6 if b == 5 else 2.6, 0, 3)
	if a == 5 and b == 6:
		return GATE[5] + Vector3(0, 0, 6)
	if a == 0 and b == 6:
		return Vector3(30.6, 0, -7.6)
	if a == 5:
		return GATE[5] + Vector3(-2.6 if b == 4 else 2.6, 0, 3)
	if a == 4 and b == 5:
		return GATE[4] + Vector3(0, 0, 6)
	if a == 0 and b == 5:
		return Vector3(28.4, 0, -10.2)
	if a == 4:
		return GATE[4] + Vector3(-2.6 if b == 3 else 2.6, 0, 3)
	if a == 3 and b == 4:
		return GATE[3] + Vector3(0, 0, 6)
	if a == 0 and b == 4:
		return Vector3(25.4, 0, -10.2)
	if a == 3:
		return GATE[3] + Vector3(-2.6 if b == 2 else 2.6, 0, 3)
	if a == 2 and b == 3:
		return GATE[2] + Vector3(0, 0, 6)
	if a == 0 and b == 3:
		return Vector3(22.4, 0, -10.2)
	if a == 1:
		return GATE[1] + Vector3(-2.6 if b == 2 else 2.6, 0, 3)
	if a == 2:
		return GATE[2] + Vector3(-2.6 if b == 1 else 2.6, 0, 3)
	return GATE[0] if b == 1 else Vector3(19.4, 0, -10.2)
## The films of a land beside the story.
static func reel(i: int):
	return {9: Glade, 10: Monsoon, 11: Knock, 12: Undertow, 13: Hoof, 14: Stillness}[i]
## How many waystones the story lands have. Those of the other lands come after them, so that an old save still knows which is which.
static func stones() -> int:
	var n: int = Game.data.shrines.size()
	for b in EXTRA:
		n -= b.SHRINES.size()
	return n
static func first(i: int) -> int: # the first waystone of a land beside the story
	var n := stones()
	for b in EXTRA:
		if b.N == i:
			return n
		n += b.SHRINES.size()
	return n
## Something from the books of all lands beside the story.
static func every(k: String) -> Array:
	var o := []
	for b in EXTRA:
		o.append_array(b.get_script_constant_map()[k] if not b.get_script_constant_map()[k] is Dictionary else b.get_script_constant_map()[k].keys())
	return o
static func teller(id: String): # whose book knows this person?
	for b in EXTRA:
		if b.TALK.has(id):
			return b
	return null
## How brightly the lamps burn by day, where it never gets quite light.
static func lamps() -> float:
	return book(Game.realm).CFG.get("lit", 0.) if Game.realm >= STORY else 0.
