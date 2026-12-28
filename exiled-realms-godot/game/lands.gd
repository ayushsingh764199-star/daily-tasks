class_name Lands
## Every land of the game, side by side from east to west. 0 = the first land, 1 = Cherry Blossom Valley, 2 = the Lava Caldera.
const X := [0., -2000., -4000.]
const DIR := ["res://world/", "res://world/valley/", "res://world/caldera/"]
const HALL := [Vector2(0, -205), Vector2(-2000, -300), Vector2(-4000, -300)] # where each guardian waits
const DOOR := [Vector3(1.5, 0, -176), Vector3(-1998.5, 0, -272), Vector3(-3998.5, 0, -268)] # outside his gate
const HOME := [Vector2(0, 14), Vector2(-2000, 58), Vector2(-4000, 58)] # where the fallen wake up
const GATE := [Vector3(16.4, 0, -10.2), Vector3(-2000, 0, 178), Vector3(-4000, 0, 178)] # the road in
const NAME := ["Open Grassland", "Cherry Blossom Valley", "Lava Caldera"]
const TOWN := ["Hearthcross", "Moonpetal", "Emberforge"]
const BOSS := ["morthael", "vespera", "bellkeeper"]
const GEM := ["emerald", "moonstone", "topaz"]
const STEP := ["ch01_5", "ch02_5", "ch03_5"] # the step of the story that each guardian ends
const GLOW := ["#5affa0", "#cfe4ff", "#ffb84a"]
const LEVEL := [0, 16, 26] # recommended for walking about
const FOE := [6, 17, 27]
static func of(x: float) -> int:
	return 0 if x >= -900. else 1 if x > -3000. else 2
static func realm(i: int) -> Node3D:
	return (Valley.I if is_instance_valid(Valley.I) else null) if i == 1 else (Caldera.I if is_instance_valid(Caldera.I) else null) if i == 2 else null
static func ready_(x: float) -> bool:
	var i := of(x)
	return i == 0 or realm(i) != null
static func open(x: float) -> Node3D:
	return Valley.open() if of(x) == 1 else Caldera.open() if of(x) == 2 else null
## Where the hero is, also while he is inside a house.
static func now() -> int:
	return of(Game.here().x) if Game.P != null else 0
static func town(p: Vector3) -> bool:
	return Valley.town(p) or Caldera.town(p)
static func side(x: float) -> int:
	return of(x)
## --- only the land you are in is kept in memory: its ground, trees, buildings and people's bodies. What the game must know about the others stays ---
static var awake := [true, false, false]
static func ground(i: int) -> Land:
	return Game.land if i == 0 else realm(i).land if realm(i) else null
static func holder(i: int) -> Node3D: # what carries the buildings
	return Game.I.world if i == 0 else realm(i)
static func town_(i: int) -> Node:
	return holder(i).get_node_or_null("Built") if holder(i) else null
static func build(i: int):
	var p: String = DIR[i] + ["world", "valley", "caldera"][i] + Power.lite + ".scn"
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
static func book_(i: int) -> Dictionary:
	return Game.data if i == 0 else Valley.data if i == 1 else Caldera.data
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
	for k in 3:
		if k != i:
			rest(k)
static func rebuild(): # another kind of buildings, after a change of the settings
	for i in 3:
		var b := town_(i)
		if b:
			b.free()
			build(i)
## The story data of a land.
static func book(i: int):
	return Vale if i == 1 else Ember
static func who(k: String) -> int: # which land a guardian belongs to
	return maxi(0, BOSS.find(k))
## The way from one land to the next: always through the road the lands share.
static func way(a: int, b: int) -> Vector3:
	if a == 1:
		return GATE[1] + Vector3(-2.6 if b == 2 else 2.6, 0, 3)
	if a == 2:
		return GATE[2] + Vector3(-2.6 if b == 1 else 2.6, 0, 3)
	return GATE[0] if b == 1 else Vector3(19.4, 0, -10.2)
