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
