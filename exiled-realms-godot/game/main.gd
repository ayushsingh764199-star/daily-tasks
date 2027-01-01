class_name Game extends Node3D
## The Exiled Realms. World, light, camera, story steps and saving.
static var I: Game
static var P: Player
static var fx: Fx
static var ui: Ui
static var S := {}
static var D := {}
static var land: Land
static var data := {}
const ME := "kael" # who this phone plays; other phones will have their own name here
static var AR := Vector2(0, -205) # where the guardian of this realm waits
static var west := false # is the camera in Cherry Blossom Valley?
static var realm := 0 # the number of the land the camera is in
const EDGE := {"x": 332., "s": 206., "n": 462.}
static func wet(x: float, z: float) -> float: # how deep the water is here
	return 0. if Exile.here(x) else maxf(0., -.55 - Wildland.fallen(x) - H(x, z))
## Where the hero is on the map. In a house, that is its front door.
static func here() -> Vector3:
	return I.home.door if I.home else P.position
static func in_town(p: Vector3) -> bool:
	return absf(p.x) < 52 and p.z > -39 and p.z < 47 or Lands.town(p)
const FRESH := {"v": 4, "level": 1, "xp": 0, "gold": 0, "dia": 0, "sp": 0, "off": 0, "role": 0, "sur": 0, "weapon": -2, "armour": 0, "horse": false, "time": 6.5, "job": null, "jobs": [], "known": {}, "picks": {}, "hold": false, "hero": "kael", "seen": {}, "ore": 0, "dye": 0, "pots": {"health_small": 2, "health_large": 0, "mana_small": 0, "antidote": 0, "ward_tonic": 0, "revive_salve": 0, "style_dye": 0}, "stock": {"health_small": 12, "health_large": 6, "mana_small": 10, "antidote": 8, "ward_tonic": 5, "revive_salve": 3, "style_dye": 5, "rare_ore": 4}, "step": 0, "prog": [], "side": {}, "met": [], "ledger": [], "gems": [], "pos": [0, 15], "diff": "Normal",
	"sq": {}, "sqd": [], "track": "main", "charms": [], "worn": [], "trails": ["ember"], "trail": "ember", "coats": ["bay"], "coat": "bay", "relics": [], "found": [], "lit": [], "chests": [], "candles": [], "deeds": [], "fish": {}, "count": {}, "day": 1, "bdone": [], "veil": 0, "temper": 0, "exile": 0,
	"realm": 1, "guests": {}, "altar": -1, "chest_day": {}, "stock_day": 1, "hides": {"wolf": 0, "boar": 0, "deer": 0, "bone": 0, "moon": 0}, "craft": {}, "trophies": [], "legend": {}, "spoil": [], "ground": [], "tips": [], "mates": 0, "seals": 0, "wear": ["", "", "", "", ""], "bag": [], "stash": [], "marks": 0, "guards": 0, "tree": {}}
var cfg := {"gfx": "Auto", "sens": 1., "shake": true, "sfx": .9, "mus": .8, "voc": 1., "left": false, "fp": false, "fps": 60, "cool": false, "open": false, "uid": "", "buzz": true, "calm": false, "big": false, "blood": true, "lay": {}}
var state := "load"
var power: Power
var world: Node3D
var env: Environment
var sun: DirectionalLight3D
var sky: ShaderMaterial
var cam: Camera3D
var pc: PhantomCamera3D
var cine: PhantomCamera3D
var focus: Node3D
var cam_yaw := PI
var cam_pitch := .16
var turn := Vector2.ZERO
var shk := 0.
var stop := 0.
var boss: Boss
var folk := {}
static var life: Life
var film: Film
var mate: Folk # who the hero is talking to
var shot := []
var mini: Mini
var horse: Mount
var party: Party
var quests: Quests
var wilds: Wilds
var spoils: Spoils
var soon: Array[Callable] = [] # films waiting for a quiet moment
var legend: Hunts # the legendary animal nearby, if any
var deep: Veil
var fauna: Fauna # the animals of the land he is in
var weather: Weather
var pad: Pad # a game controller
var home: Home # the house the hero is in
var intro: Intro
var raid_t := 0.
var pin := {} # a place the player asked to be led to
var way_t := 0. # sparks that show the way
var way_k := 0.
var idx := {}
var crowd := []
var props := []
var fight := {}
var escort: Folk
var dark := 0.
var dark_to := 0.
var ros := 0.
var hushed := 0.
var zone := -1
var lamps := []
var shots := []
var sockets := []
var veil: MeshInstance3D
var auto_t := 60.
var testing := false
var plain := 1.
static func H(x: float, z: float) -> float:
	return 0. if x > 900. else Land.h(x, z) # everything out there is indoors
## Dark woods: the forest of Lantern Hollow, not the valley.
static func woods(p: Vector3) -> bool:
	return p.z < -60 and p.x > -900.
static func forest(z: float) -> float:
	return 0. if west else smoothstep(52., 92., -z)
static func road(z: float) -> float:
	return 9 * sin(z * .042) * smoothstep(16., 40., -z) * (1 - smoothstep(150., 182., -z))
# --- numbers ---
static func boon(k: String) -> float:
	return 1. + Loot.sum(k) / 100.
static func xp_next(l: int) -> int:
	return int(100 + 38 * l + 5.2 * pow(l, 1.55))
## The three things that make a hero strong. Every level, every tempering and every suit of armour is worth something you can feel:
## a level about 7% (attack and health together), one tempering 4%, the next armour about 17% less damage.
const GUARD := 1.6 # how much one point of defence is worth
static func health(l: int) -> float:
	return 650 * 1.35 * (1 + .042 * (l - 1))
static func tempered(t: int) -> float:
	return 1. + .04 * mini(t, 10) + .01 * maxi(0, t - 10)
static func temper_cost() -> Array: # gold, ore
	var t := int(S.temper)
	return [110 + 55 * t, 1 + t / 4]
static func attack(l: int, w: int, t: int) -> float:
	return (roundf(27 * (1 + .045 * (l - 1))) + (roundf(D.WEAPONS[w][4] * (D.WEAPONS[w][5] / 1.2 if w >= 2 else 1.)) if w >= 0 else Tale.HANDS[w][1])) * tempered(t)
static func stat() -> Dictionary:
	var l: int = S.level
	var atk: float = attack(l, int(S.weapon), int(S.get("temper", 0))) * (1 + .03 * Tree_.r("off")) * boon("atk")
	if Loot.sum("night") and life and life.n > .5:
		atk *= boon("night")
	var H: Dictionary = Heroes.ALL[Heroes.mine()]
	return {"hp": roundi(health(l) * (1 + .03 * Tree_.r("sur")) * boon("hp") * H.hp), "mana": 80. + 2 * (l - 1) + Loot.sum("mana") + H.mana, "atk": atk * H.atk, "def": roundf((Tale.ARMOUR[S.armour][2] + l * .6) * H.def) + Loot.sum("def")}
## How much harder a villain fights: 0 at level 4, 1 from level 20 on. More health, bigger hits, shorter warnings, less rest between blows.
static func grit(lv: int) -> float:
	return clampf((lv - 4) / 16., 0., 1.)
## The level that opens each special attack.
const OPENS := [4, 6, 9, 12]
static func opened(i: int) -> bool:
	return S.get("weapon", -2) >= 0 and S.level >= OPENS[i]
static func damage(atk: float, co: float, df: float, mul := 1.) -> int:
	return maxi(1, int(atk * co * 100 / (100 + df) * mul))
func q() -> Dictionary:
	return D.QUEST[S.step]
## Which step of the story a quest is. at("ch01_5") is the fight with Morthael.
func at(id: String) -> int:
	if idx.is_empty():
		for i in D.QUEST.size():
			idx[D.QUEST[i].id] = i
	return idx[id]
## A named villain grows with you, but not as fast: levels you earn always help.
## In a second exile nobody is far below the hero any more: whoever is met first is eight levels under him, and the last ones stand level with him.
static func risen(lv: int) -> int:
	var N := I.party if I else null
	var e: int = int(N.host_ex) if N and N.guest() else int(S.get("exile", 0))
	if e < 1:
		return lv
	var mine: int = int(N.host_lv) if N and N.guest() else int(S.level)
	return clampi(maxi(lv, mine - 8 + int(lv * .13)), 1, 104 + 2 * e)
## What a victory is worth there: never less than a fair part of the next level.
static func pay(xp: int, part: float) -> int:
	return xp if int(S.get("exile", 0)) < 1 or xp <= 0 else maxi(xp, int(xp_next(S.level) * part))
static func rival(lv_: int) -> int:
	var lv := risen(lv_)
	return lv + maxi(0, int(ceilf((S.level - lv) * .35)))
## The level of a guardian or a small villain of the story. At least the one that the story gives him; he rises with a stronger hero, two levels behind, up to what the design kit says. Every level above that is the hero's own.
const KIT := [0, 0, 0, 2, 4, 5, 8, 11, 15] # how far the kit's level is above the story's, land by land
static func met(lv: int, land: int) -> int:
	var r := risen(lv)
	if r != lv or int(S.get("exile", 0)) > 0 or land >= KIT.size():
		return r
	return clampi(int(S.level) - 2, r, r + KIT[land])
func foe_level(b: int) -> int:
	return maxi(1, mini(risen(b), S.level + 1))
# --- saving ---
func save():
	if P == null or state in ["load", "title"]:
		return
	if boss == null and P.hp > 0:
		var here: Vector3 = deep.from if deep is Stair else home.door if home else P.position
		S.pos = [snappedf(here.x, .1), snappedf(here.z, .1)]
	write_save(party.own() if party.guest() else S)
# Written to a new file first, then swapped in, so a flat battery can never leave half a save.
static func write_save(d: Dictionary, dir := "user://") -> bool:
	var t := JSON.stringify(d)
	var f := FileAccess.open(dir + "save.new", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"sum": t.sha256_text(), "data": t}))
	f.close()
	if read_save(dir + "save.new").is_empty():
		return false
	if not read_save(dir + "save.json").is_empty():
		DirAccess.rename_absolute(dir + "save.json", dir + "save-backup.json")
	return DirAccess.rename_absolute(dir + "save.new", dir + "save.json") == OK
static func read_save(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(p)) != OK or not j.data is Dictionary:
		return {}
	var o: Dictionary = j.data
	if o.has("sum"):
		if str(o.get("data")).sha256_text() != o.sum or j.parse(o.data) != OK or not j.data is Dictionary:
			return {}
		o = j.data
	return o if o.get("v") in [2., 3., 4.] else {}
func load_save(dir := "user://") -> Dictionary:
	for p in [dir + "save.json", dir + "save-backup.json"]:
		var s := read_save(p)
		if not s.is_empty() and s.get("step", 99) < D.QUEST.size():
			var o := FRESH.duplicate(true)
			o.merge(s, true)
			if s.v == 2: # saves from before 0.4: same place in the story, with what a hero of that chapter has earned
				o.v = 3
				o.step = [0, 1, 2, 4, 8, 9, 10, 12, 13, 15, 16][clampi(int(s.step), 0, 10)]
				o.weapon = int(s.weapon) if s.step > 2 else -1
				o.armour = 1 if s.step > 3 else 0
			if s.v <= 3: # saves from before 0.7: three new parts were added to the story
				o.v = 4
				o.step = [0, 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 17, 19][clampi(int(o.step), 0, 16)]
			if not s.has("tree"): # saves from before 0.22: a skill tree for each hero, and what the villains he has beaten would have left him
				Tree_.move_in(o)
				o.guards = o.gems.size()
				o.marks = o.ledger.filter(func(x): return str(x).begins_with("mini:")).size()
			for h in o.tree:
				for k in o.tree[h]:
					o.tree[h][k] = int(o.tree[h][k])
			for k in ["bag", "stash"]:
				o[k] = o[k].filter(func(x): return Gear.good(x))
			if o.wear.size() != 5:
				o.wear = ["", "", "", "", ""]
			for i in 5:
				if not Gear.good(o.wear[i]) or Gear.slot(o.wear[i]) != i:
					o.wear[i] = ""
			for k in ["level", "xp", "gold", "dia", "sp", "off", "role", "sur", "weapon", "armour", "ore", "step", "marks", "guards", "seals"]:
				o[k] = int(o[k])
			o.pots.merge(FRESH.pots) # goods that came later
			o.stock.merge(FRESH.stock)
			o.dye = int(o.dye)
			for k in o.pots:
				o.pots[k] = int(o.pots[k])
			for k in o.stock:
				o.stock[k] = int(o.stock[k])
			for k in ["lit", "chests", "candles"]:
				o[k] = o[k].map(func(x): return int(x))
			for k in o.count:
				o.count[k] = int(o.count[k])
			for k in o.sq.keys():
				o.sq[k] = {"i": int(o.sq[k].i), "got": o.sq[k].got.map(func(x): return int(x)), "pick": o.sq[k].get("pick", 0), "lv": int(o.sq[k].get("lv", 1)), "paid": o.sq[k].get("paid", false), "land": int(o.sq[k].get("land", Lands.of(float(o.pos[0]))))}
			for k in ["hides", "craft", "legend"]:
				for x in o[k]:
					o[k][x] = int(o[k][x])
			o.spoil = o.spoil.map(func(x): return [x[0], int(x[1])])
			for k in ["day", "veil", "temper", "exile", "altar", "stock_day"]:
				o[k] = int(o[k])
			for k in FRESH.hides:
				o.hides[k] = int(o.hides.get(k, 0))
			o.horse = o.horse and int(o.get("realm", 1)) >= 3 # Bramble waits in the third realm
			o.prog = o.prog.map(func(x): return int(x) if x is float else x)
			return o
	return {}
func save_cfg():
	var f := FileAccess.open("user://settings.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(cfg))
func grant(id: String, r: Dictionary) -> bool:
	if id in S.ledger:
		return false
	S.ledger.append(id)
	S.gold += int(r.get("gold", 0) * (1. + .5 * int(S.get("exile", 0))))
	S.dia += int(r.get("diamonds", 0))
	S.ore += int(r.get("ore", 0))
	add_xp(pay(int(r.get("xp", 0)), .10 if id.begins_with("step:") else .30))
	return true
func add_xp(n: int):
	S.xp += roundi(n * boon("xp"))
	var up := 0
	while S.level < 100 and S.xp >= xp_next(S.level):
		S.xp -= xp_next(S.level)
		S.level += 1
		up += 1
		if S.level % 2 == 0:
			S.sp += 1
	if up:
		P.hp = stat().hp
		P.mana = stat().mana
		ui.toast("Level %d" % S.level, "You have %d skill points to spend on the Hero page" % Tree_.left() if Tree_.left() > 1 else "You have a skill point to spend on the Hero page" if Tree_.left() else "Health and mana restored")
		for i in 4:
			if S.weapon >= 0 and S.level >= OPENS[i] and S.level - up < OPENS[i]:
				ui.unlocked(i)
		fx.play("level")
		fx.burst(P.position + Vector3.UP, 40, "#ffb36a", 4, 1, .1, 1)
# --- if the phone's fast graphics driver fails twice while the world loads, use the simpler one ---
const SAFE := "user://graphics.cfg"
func safe_gfx() -> bool:
	return FileAccess.file_exists(SAFE)
func set_safe_gfx(on: bool):
	if on:
		var f := FileAccess.open(SAFE, FileAccess.WRITE)
		f.store_string("[rendering]\n\nrenderer/rendering_method=\"gl_compatibility\"\nrenderer/rendering_method.mobile=\"gl_compatibility\"\n")
	elif safe_gfx():
		DirAccess.remove_absolute(SAFE)
func crash_check() -> bool:
	if testing:
		return false
	var n := int(FileAccess.get_file_as_string("user://loading")) if FileAccess.file_exists("user://loading") else 0
	var retry := n >= 2 and not safe_gfx()
	var f := FileAccess.open("user://loading", FileAccess.WRITE)
	f.store_string("0" if retry else str(n + 1))
	if retry:
		set_safe_gfx(true)
	return retry
# --- start ---
func _ready():
	I = self
	S = {}
	Foe.tokens = 0
	testing = "--test" in OS.get_cmdline_user_args()
	data = JSON.parse_string(FileAccess.get_file_as_string("res://game/data.json"))
	D = data.D
	Vale.join()
	Ember.join()
	Deep.join()
	Sand.join()
	Marsh.join()
	Winter.join()
	Ash.join()
	Last.join()
	data.shrines.append_array(Vale.SHRINES)
	data.sites.append_array(Vale.SITES)
	data.shrines.append_array(Ember.SHRINES)
	data.sites.append_array(Ember.SITES)
	data.shrines.append_array(Deep.SHRINES)
	data.sites.append_array(Deep.SITES)
	data.shrines.append_array(Sand.SHRINES)
	data.sites.append_array(Sand.SITES)
	data.shrines.append_array(Marsh.SHRINES)
	data.sites.append_array(Marsh.SITES)
	data.shrines.append_array(Winter.SHRINES)
	data.sites.append_array(Winter.SITES)
	data.shrines.append_array(Ash.SHRINES)
	data.sites.append_array(Ash.SITES)
	data.shrines.append_array(Last.SHRINES)
	data.sites.append_array(Last.SITES)
	Wildland.join()
	Stair.join()
	if FileAccess.file_exists("user://settings.json"):
		var c = JSON.parse_string(FileAccess.get_file_as_string("user://settings.json"))
		if c is Dictionary:
			cfg.merge(c, true)
			cfg.fps = int(cfg.fps)
	Lands.awake = Lands.asleep()
	var fresh_ := Power.first(cfg)
	Power.lite = Power.SET.get(cfg.gfx, Power.SET.Auto).lite
	party = Party.new()
	add_child(party)
	party.me = Party.clean(cfg.get("name", "Kael"))
	if str(cfg.uid) == "":
		cfg.uid = "%08x%08x" % [randi(), randi()]
		save_cfg()
	party.uid = cfg.uid
	ui = Ui.new()
	add_child(ui)
	pad = Pad.new()
	pad.ui = ui
	add_child(pad)
	if fresh_:
		save_cfg()
		if "powervr" in RenderingServer.get_video_adapter_name().to_lower(): # these chips are not at ease with Vulkan
			set_safe_gfx(true)
	if crash_check():
		ui.loading(0, "Safe graphics is now on. Close the game and open it again.")
		return
	ui.loading(.05, "Opening the gate")
	await step_frame()
	fx = Fx.new()
	add_child(fx)
	light()
	camera()
	ui.loading(.2, "Growing the forest")
	await step_frame()
	land = Land.new()
	add_child(land)
	land.open(data)
	ui.loading(.45, "Building Hearthcross")
	await step_frame()
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	world.add_child((load("res://world/ring.scn") as PackedScene).instantiate())
	Lands.build(0)
	extras()
	ui.loading(.65, "Waking the villagers")
	await step_frame()
	P = Player.new()
	add_child(P)
	life = Life.new()
	add_child(life)
	doors_ = Doors.new()
	add_child(doors_)
	life.setup(data.places)
	people()
	await get_tree().physics_frame
	life.people()
	quests = Quests.new()
	add_child(quests)
	spoils = Spoils.new()
	add_child(spoils)
	wilds = Wilds.new()
	add_child(wilds)
	horse = Mount.new()
	add_child(horse)
	power = Power.new()
	add_child(power)
	apply_gfx()
	set_vol()
	ui.loading(.9, "Lighting the lanterns")
	look(0, 0, 0)
	var early := warm_up()
	for i in 5:
		await step_frame()
	early.queue_free()
	if FileAccess.file_exists("user://loading"):
		DirAccess.remove_absolute("user://loading")
	state = "title"
	print("ready ", Time.get_ticks_msec(), " ", RenderingServer.get_current_rendering_method())
	fx.sing("title")
	ui.title()
	get_tree().set_auto_accept_quit(false)
	if "--shots" in OS.get_cmdline_user_args():
		self_test()
## Draw every enemy and effect once behind the loading picture, so that the first zombie or the first blow never makes the game stop for a moment.
func warm_up() -> Node3D:
	var n := Node3D.new()
	add_child(n)
	var c := get_viewport().get_camera_3d()
	var o := c.global_position - c.global_basis.z * 9. if c else Vector3(3, 2, 20)
	var i := 0
	for k in ["z1", "z2", "z3", "z4", "wolf", "boar", "garrick", "orsa", "aldric", "morthael"]:
		if ResourceLoader.exists("res://char/%s.scn" % k):
			var a := Actor.new(k)
			n.add_child(a)
			a.position = o + Vector3(i * 1.1 - 5., -1., 0)
			i += 1
	for q in 3:
		fx.drop(fx.warn(q, o.x, o.z, 2., 0., 1., 1.))
	fx.burst(o, 4, "#ff8a4a")
	fx.erupt(o.x, o.z)
	return n
# Only runs in the test builds: plays a little and keeps its own pictures.
func self_test():
	testing = true
	var shot := func(n: String):
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		im.save_png("user://shot_%s.png" % n)
		print("shot ", n, " ", im.get_size(), " fps ", Engine.get_frames_per_second(), " at ", Time.get_ticks_msec())
	await shot.call("1_title")
	for t in [["2_village", 1, 6, 0., 15.], ["3_forest", 9, 8, 1., -100.], ["5_fields", 9, 9, -112., 74.], ["4_boss", 15, 12, 0., -176.], ["6_valley", 21, 18, -2000., 62.], ["7_caldera", 32, 28, -4000., 62.], ["8_underworld", 44, 34, -6000., 62.], ["9_labyrinth", 44, 34, -6000., -285.], ["91_desert", 55, 42, -8000., 62.], ["92_throne", 55, 42, -8000., -288.], ["93_swamp", 66, 48, -10000., 62.], ["94_theatre", 66, 48, -10000., -286.], ["95_frost", 78, 55, -12000., 62.], ["96_maw", 78, 55, -12000., -288.], ["97_waste", 90, 61, -14000., 62.], ["98_hollow", 90, 61, -14000., -288.], ["99_exile", 100, 66, -16000., 84.], ["99b_gate", 102, 66, -16000., -286.]]:
		var s := FRESH.duplicate(true)
		s.step = t[1]
		s.level = t[2]
		s.pos = [t[3], t[4]]
		s.weapon = 0 if t[1] > 4 else -1
		s.armour = 2 if t[1] > 9 else 1 if t[1] > 4 else 0
		begin(s)
		if boss:
			end_boss()
			state = "play"
		if t[1] == 15:
			start_boss()
		for i in (400 if t[1] == 15 else 90):
			await get_tree().physics_frame
			P.inp = Vector2(0, 1) if t[1] == 9 else Vector2.ZERO
		if t[1] == 15:
			P.attack()
		await shot.call(t[0])
	print("shots done")
func step_frame():
	await get_tree().process_frame
	await get_tree().process_frame
func _notification(w):
	if w in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		save()
		if w == NOTIFICATION_WM_CLOSE_REQUEST:
			get_tree().quit()
	if w == NOTIFICATION_WM_GO_BACK_REQUEST and ui:
		ui.back()
func set_vol():
	AudioServer.set_bus_volume_db(1, linear_to_db(maxf(.0001, cfg.mus)))
	AudioServer.set_bus_volume_db(2, linear_to_db(maxf(.0001, cfg.sfx)))
	AudioServer.set_bus_volume_db(3, linear_to_db(maxf(.0001, cfg.voc)))
func apply_gfx():
	power.apply()
func light():
	var we := WorldEnvironment.new()
	env = Environment.new()
	we.environment = env
	sky = ShaderMaterial.new()
	sky.shader = load("res://mat/sky.gdshader")
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky
	env.sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = .45
	if RenderingServer.get_current_rendering_method() == "gl_compatibility": # the simple mode does not see the night sky as light
		env.ambient_light_sky_contribution = .3
		plain = 7.
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.
	env.glow_enabled = true
	env.glow_hdr_threshold = 1.1
	env.glow_intensity = .55
	env.glow_bloom = .02
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_sky_affect = 0.
	env.fog_sun_scatter = .25
	env.fog_aerial_perspective = .25
	env.fog_height = 1.5
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.08
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.shadow_blur = 1.2
	sun.shadow_normal_bias = 1.4
	sun.directional_shadow_split_1 = .22
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_fade_start = .85
	add_child(sun)
	sun.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
const LOOKS := [ # meadow at dawn, forest at night, the ossuary under the moon
	{"top": "#3a76c0", "mid": "#a5c6e6", "low": "#ffdfb4", "sun_c": "#ffd59a", "sun": "#ffcf94", "e": 1.9, "dir": Vector3(-.70, .44, -.40), "amb": 1.45, "fog": "#dccfb8", "dens": .0032, "hd": .010, "exp": .80, "cl": .62, "cc": "#fff6e8", "st": 0., "rim": "#ffe9c8", "disc": 1., "moon": 0.},
	{"top": "#0b1530", "mid": "#2a3a55", "low": "#50667f", "sun_c": "#cfe0ff", "sun": "#a9c6ff", "e": 1.35, "dir": Vector3(.40, .62, -.55), "amb": 3.4, "fog": "#3c5676", "dens": .0125, "hd": .055, "exp": 1.05, "cl": .75, "cc": "#2b3a58", "st": .8, "rim": "#a9ccff", "disc": 0., "moon": 0.},
	{"top": "#06080e", "mid": "#141c2b", "low": "#2f3d4c", "sun_c": "#e2ecff", "sun": "#cfdcf5", "e": 1.7, "dir": Vector3(.05, .42, -.75), "amb": 2.7, "fog": "#243040", "dens": .0085, "hd": .030, "exp": 1.1, "cl": .8, "cc": "#1d2943", "st": .7, "rim": "#b9d4ff", "disc": 0., "moon": 1.},
	{"top": "#0a1430", "mid": "#24365c", "low": "#4a5f86", "sun_c": "#d6e4ff", "sun": "#9dbcf5", "e": .85, "dir": Vector3(-.45, .55, -.55), "amb": 2.7, "fog": "#2c3f60", "dens": .0046, "hd": .016, "exp": 1.0, "cl": .45, "cc": "#24324f", "st": 1., "rim": "#a9ccff", "disc": 0., "moon": 1.},
	# the valley, a soft spring afternoon
	{"top": "#4f83bd", "mid": "#b9cbe2", "low": "#ffdfe0", "sun_c": "#ffe2bd", "sun": "#ffdcb4", "e": 1.95, "dir": Vector3(-.58, .52, .42), "amb": 1.5, "fog": "#e6d2d4", "dens": .0036, "hd": .012, "exp": .82, "cl": .55, "cc": "#fff4f2", "st": 0., "rim": "#ffe6dc", "disc": 1., "moon": 0.},
	# the caldera: a low red sun behind smoke
	{"top": "#3e3a48", "mid": "#8f7468", "low": "#e8925a", "sun_c": "#ffbe8c", "sun": "#ffc8a0", "e": 1.75, "dir": Vector3(-.62, .46, -.45), "amb": 1.55, "fog": "#8c7468", "dens": .0050, "hd": .016, "exp": .88, "cl": .80, "cc": "#5e5250", "st": 0., "rim": "#ffd0b0", "disc": 1., "moon": 0.},
	# the citadel: night, lit from below
	{"top": "#07080d", "mid": "#262430", "low": "#7a3d26", "sun_c": "#ffd8c0", "sun": "#ffd2b4", "e": 2.0, "dir": Vector3(.62, .66, .16), "amb": 2.3, "fog": "#3a2a28", "dens": .0040, "hd": .012, "exp": 1.05, "cl": .85, "cc": "#2a2028", "st": .3, "rim": "#ffc8a0", "disc": 0., "moon": 0.},
	# the underworld: no sky, only what the crystals give
	{"top": "#07070f", "mid": "#5a6088", "low": "#7a74a4", "sun_c": "#d8e0ff", "sun": "#c4d0ff", "e": 1.15, "dir": Vector3(-.34, .88, -.30), "amb": 1.95, "fog": "#2c2c48", "dens": .0062, "hd": .0, "exp": .98, "cl": .0, "cc": "#14142a", "st": .0, "rim": "#ffc8a0", "disc": .0, "moon": .0},
	# the labyrinth
	{"top": "#05050b", "mid": "#3c3862", "low": "#5a3f78", "sun_c": "#d8c8ff", "sun": "#cbb8ff", "e": 1.35, "dir": Vector3(.30, .84, .42), "amb": 2.2, "fog": "#1e1a34", "dens": .0085, "hd": .0, "exp": 1.05, "cl": .0, "cc": "#14142a", "st": .0, "rim": "#ffc8a0", "disc": .0, "moon": .0},
	# the desert at noon
	{"top": "#2f6cb4", "mid": "#a9c4d8", "low": "#f6dcae", "sun_c": "#ffe9c0", "sun": "#ffe2b0", "e": 2.15, "dir": Vector3(-.46, .72, .38), "amb": 1.35, "fog": "#e8d2a8", "dens": .0030, "hd": .008, "exp": .72, "cl": .22, "cc": "#fff6e6", "st": .0, "rim": "#ffc8a0", "disc": 1.0, "moon": .0},
	# the hall without a name, under the moon
	{"top": "#070c1e", "mid": "#26365e", "low": "#4a5a86", "sun_c": "#e0e8ff", "sun": "#b4c8ff", "e": 1.55, "dir": Vector3(.34, .70, -.40), "amb": 2.5, "fog": "#2a3656", "dens": .0070, "hd": .018, "exp": 1.02, "cl": .25, "cc": "#24304e", "st": 1.0, "rim": "#ffc8a0", "disc": .0, "moon": 1.0},
	# the swamp, on a good day
	{"top": "#53646a", "mid": "#8a9a90", "low": "#b8b89a", "sun_c": "#fff0cc", "sun": "#ffe8c4", "e": 1.05, "dir": Vector3(-.52, .50, .30), "amb": 1.75, "fog": "#8d9a8c", "dens": .0095, "hd": .030, "exp": .86, "cl": .95, "cc": "#a8b0a4", "st": .0, "rim": "#ffc8a0", "disc": .6, "moon": .0},
	# the theatre, with its lights on
	{"top": "#080a14", "mid": "#2c2c44", "low": "#4a3a44", "sun_c": "#dfe6ff", "sun": "#b0bee8", "e": 1.55, "dir": Vector3(.30, .72, .36), "amb": 3.1, "fog": "#2a2630", "dens": .0085, "hd": .014, "exp": 1.05, "cl": .45, "cc": "#22222e", "st": .8, "rim": "#ffc8a0", "disc": .0, "moon": 1.0},
	# the mountains, on a clear day
	{"top": "#5a86b8", "mid": "#a8c4dc", "low": "#e4ecf0", "sun_c": "#fff4dc", "sun": "#fff0d8", "e": 1.10, "dir": Vector3(-.50, .42, .36), "amb": 1.35, "fog": "#b8cadb", "dens": .0052, "hd": .020, "exp": .80, "cl": .55, "cc": "#d4dee8", "st": .0, "rim": "#c8e0ff", "disc": .9, "moon": .0},
	# the Silent Maw
	{"top": "#060c18", "mid": "#1c3048", "low": "#3a5470", "sun_c": "#dcebff", "sun": "#a8c8ee", "e": 1.25, "dir": Vector3(.30, .72, .36), "amb": 2.5, "fog": "#223448", "dens": .0085, "hd": .012, "exp": 1.0, "cl": .35, "cc": "#22303e", "st": .8, "rim": "#a8d8ff", "disc": .0, "moon": 1.0},
	# the ash plains, under a sun that is not trying
	{"top": "#5a5660", "mid": "#82808a", "low": "#c09884", "sun_c": "#f8e8d8", "sun": "#f0e2d4", "e": 1.05, "dir": Vector3(-.55, .34, .40), "amb": 1.35, "fog": "#8b888c", "dens": .0062, "hd": .022, "exp": .86, "cl": .75, "cc": "#86838a", "st": .0, "rim": "#ffd8b8", "disc": .7, "moon": .0},
	# the Hollow Sky
	{"top": "#0a0812", "mid": "#241c2c", "low": "#5a3a34", "sun_c": "#ffc8a0", "sun": "#e0c8d8", "e": 1.7, "dir": Vector3(.30, .72, .36), "amb": 3.4, "fog": "#3a3242", "dens": .0080, "hd": .012, "exp": 1.0, "cl": .45, "cc": "#3a2c34", "st": 1.0, "rim": "#ffb890", "disc": .0, "moon": .0},
	# over the clouds, where a sun has stopped halfway
	{"top": "#23262e", "mid": "#3c3f4a", "low": "#6a6068", "sun_c": "#ffe2b8", "sun": "#ffe8cc", "e": 1.35, "dir": Vector3(-.30, .52, -.62), "amb": 2.7, "fog": "#383a44", "dens": .0036, "hd": .0, "exp": 1.0, "cl": .82, "cc": "#4a4a54", "st": .25, "rim": "#ffd8a0", "disc": .0, "moon": .0},
	# the shattered gate
	{"top": "#121319", "mid": "#262832", "low": "#5a4a40", "sun_c": "#ffe0b0", "sun": "#ffe4c4", "e": 1.65, "dir": Vector3(.34, .66, .44), "amb": 3.3, "fog": "#26262e", "dens": .0050, "hd": .0, "exp": 1.02, "cl": .80, "cc": "#33323a", "st": .5, "rim": "#ffd090", "disc": .0, "moon": .0},
	# the grove: the last five minutes before bed
	{"top": "#141238", "mid": "#3f3f7c", "low": "#7a5ea0", "sun_c": "#d8d0ff", "sun": "#b8b4f4", "e": 1.25, "dir": Vector3(-.42, .74, .34), "amb": 2.6, "fog": "#3c4470", "dens": .0088, "hd": .030, "exp": 1.0, "cl": .40, "cc": "#3a3468", "st": .7, "rim": "#c8b0ff", "disc": .0, "moon": .35},
	# the Sporepool
	{"top": "#0b0c24", "mid": "#2c3a66", "low": "#3a6a8a", "sun_c": "#d0f0ff", "sun": "#a8d8f4", "e": 1.1, "dir": Vector3(.30, .80, .40), "amb": 2.6, "fog": "#2a4866", "dens": .0100, "hd": .034, "exp": 1.05, "cl": .30, "cc": "#22305a", "st": .8, "rim": "#a8e8ff", "disc": .0, "moon": .5},
	# the jungle: a green roof, and rain
	{"top": "#5c6f70", "mid": "#879a92", "low": "#aeb9a4", "sun_c": "#fbffe8", "sun": "#eee8c4", "e": 1.15, "dir": Vector3(.36, .80, .30), "amb": 1.35, "fog": "#84968c", "dens": .0085, "hd": .026, "exp": 1.0, "cl": .92, "cc": "#6f8a80", "st": .0, "rim": "#d8ffc0", "disc": .0, "moon": .0},
	# the Sunken Sanctuary
	{"top": "#34474a", "mid": "#647f7a", "low": "#8fa89a", "sun_c": "#f0fff0", "sun": "#d4e4c8", "e": 1.1, "dir": Vector3(-.30, .82, .36), "amb": 1.4, "fog": "#5c7670", "dens": .0100, "hd": .032, "exp": 1.03, "cl": .85, "cc": "#48685e", "st": .0, "rim": "#b8ffd8", "disc": .0, "moon": .0},
	# the badlands: a hard sun on red stone
	{"top": "#4a78a8", "mid": "#a8b8c0", "low": "#e8c8a4", "sun_c": "#fff0d0", "sun": "#ffeacc", "e": 1.5, "dir": Vector3(.52, .62, .34), "amb": 1.0, "fog": "#d0a488", "dens": .0040, "hd": .016, "exp": 1.0, "cl": .42, "cc": "#e8d0bc", "st": .0, "rim": "#ffd8a8", "disc": 1.0, "moon": .0},
	# the Broken Quarry
	{"top": "#4a5a78", "mid": "#a88a7c", "low": "#e0a070", "sun_c": "#ffdca8", "sun": "#ffd4a4", "e": 1.35, "dir": Vector3(-.46, .52, .44), "amb": 1.1, "fog": "#b07c60", "dens": .0065, "hd": .022, "exp": 1.02, "cl": .55, "cc": "#a88070", "st": .0, "rim": "#ffc080", "disc": .8, "moon": .0},
	# the islands: a clean wind and a great deal of light
	{"top": "#2f7ec0", "mid": "#8ccbe4", "low": "#e4f2ec", "sun_c": "#fff6e0", "sun": "#fff0d8", "e": 1.15, "dir": Vector3(.46, .66, .38), "amb": .82, "fog": "#b8dce4", "dens": .0032, "hd": .014, "exp": 1.0, "cl": .5, "cc": "#ffffff", "st": .0, "rim": "#fff0d0", "disc": 1.0, "moon": .0},
	# the Vault of the Tide
	{"top": "#1e4a70", "mid": "#5a9ab4", "low": "#b8dcd8", "sun_c": "#fff0d8", "sun": "#e8f0e8", "e": 1.05, "dir": Vector3(-.40, .60, .42), "amb": .88, "fog": "#7ab4c0", "dens": .0058, "hd": .020, "exp": 1.02, "cl": .6, "cc": "#c8e0e4", "st": .0, "rim": "#c8f4ff", "disc": .8, "moon": .0},
	# the savanna: late light on dry grass
	{"top": "#4a86b8", "mid": "#c8c8b0", "low": "#f4d8a0", "sun_c": "#fff0c8", "sun": "#fff0d4", "e": 1.12, "dir": Vector3(.58, .50, .34), "amb": .84, "fog": "#e0c898", "dens": .0034, "hd": .015, "exp": 1.0, "cl": .38, "cc": "#fff0d8", "st": .0, "rim": "#ffe0a0", "disc": 1.0, "moon": .0},
	# under the Standing Tree
	{"top": "#5a6a98", "mid": "#d0a890", "low": "#f8c078", "sun_c": "#ffe0a8", "sun": "#ffdcb0", "e": 1.05, "dir": Vector3(-.52, .40, .44), "amb": .88, "fog": "#d8a878", "dens": .0055, "hd": .020, "exp": 1.02, "cl": .5, "cc": "#e8c0a0", "st": .0, "rim": "#ffd090", "disc": .9, "moon": .0},
	# the frozen sea: the sun rolls along the edge and never gets up
	{"top": "#2a4a78", "mid": "#8aa8c4", "low": "#f0c8b0", "sun_c": "#ffe0c0", "sun": "#ffe4d0", "e": .92, "dir": Vector3(.62, .34, .40), "amb": .86, "fog": "#a8bccc", "dens": .0046, "hd": .018, "exp": .96, "cl": .34, "cc": "#e8d8dc", "st": .12, "rim": "#c8e8ff", "disc": .9, "moon": .0},
	# round the Singing Rock: everything holds its breath
	{"top": "#142a4c", "mid": "#4a7494", "low": "#a8c4cc", "sun_c": "#d8ecff", "sun": "#c8e0f0", "e": .66, "dir": Vector3(-.46, .44, .40), "amb": .74, "fog": "#7aa0b4", "dens": .0075, "hd": .024, "exp": 1.0, "cl": .22, "cc": "#a8c8d8", "st": .35, "rim": "#a8f0ff", "disc": .6, "moon": .0}]
func look(f: float, a: float, dk: float, n := 0.):
	var D2: Dictionary = LOOKS[[2, 2, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30][realm]]
	var D0: Dictionary = LOOKS[[0, 4, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29][realm]]
	var c := func(k):
		return Color(D0[k]).lerp(Color(LOOKS[3][k]), n).lerp(Color(LOOKS[1][k]), f).lerp(Color(D2[k]), a)
	var m := func(k):
		return lerpf(lerpf(lerpf(D0[k], LOOKS[3][k], n), LOOKS[1][k], f), D2[k], a)
	for k in [["top", "top"], ["mid", "mid"], ["low", "low"], ["sun_c", "sun_c"], ["cloud", "cc"]]:
		sky.set_shader_parameter(k[0], c.call(k[1]))
	for k in [["clouds", "cl"], ["stars", "st"], ["disc", "disc"], ["moon", "moon"]]:
		sky.set_shader_parameter(k[0], m.call(k[1]))
	var d: Vector3 = D0.dir.lerp(LOOKS[3].dir, n).lerp(LOOKS[1].dir, f).lerp(D2.dir, a).normalized()
	sun.look_at_from_position(d * 10, Vector3.ZERO)
	sun.light_color = c.call("sun")
	sun.light_energy = m.call("e") * (1 - .45 * dk)
	env.ambient_light_color = c.call("mid").lerp(c.call("low"), .45)
	env.ambient_light_energy = m.call("amb") * (1 - .4 * dk) * lerpf(1., plain, maxf(maxf(f, a), n * .7))
	env.fog_light_color = c.call("fog").darkened(.5 * dk)
	env.fog_density = m.call("dens") * (1 + .8 * dk)
	env.fog_height_density = m.call("hd")
	env.tonemap_exposure = m.call("exp")
	RenderingServer.global_shader_parameter_set("fill", lerpf(lerpf(.20, .52, n) + (.18 - .32 * n) * f, .55, a))
	RenderingServer.global_shader_parameter_set("dusk", maxf(n, maxf(f * .9, a)) * (.95 if plain > 1 else 1.)) # leaves and grass lose their green in the dark
	RenderingServer.global_shader_parameter_set("wind", .45 + .15 * f)
	for l in lamps:
		l.light_energy = ((1.1 + 2.0 * f + 1.4 * a) if not l.get_meta("night") else 0.) * l.get_meta("k") + 2.6 * maxf(n, Lands.lamps()) * l.get_meta("k")
		l.visible = l.light_energy > .02
## Below the surface everything turns green and close.
var wetness := 0.
func drown(dt: float):
	var low := cam.global_position.y < -.60 and wet(cam.global_position.x, cam.global_position.z) > .1
	wetness = move_toward(wetness, 1. if low else 0., dt * 7.)
	env.fog_sky_affect = wetness
	if wetness <= 0:
		return
	var n: float = maxf(life.n, forest(P.position.z))
	var c := Color("#2f7f86").lerp(Color("#0d2b3c"), n)
	env.fog_light_color = env.fog_light_color.lerp(c, wetness)
	env.fog_density = lerpf(env.fog_density, .085, wetness)
	env.fog_height_density = lerpf(env.fog_height_density, 0., wetness)
	env.ambient_light_color = env.ambient_light_color.lerp(Color("#7fc0c4"), wetness * .7)
	sun.light_energy *= 1. - .45 * wetness
func camera():
	cam = Camera3D.new()
	cam.fov = 58
	cam.far = 420
	cam.near = .08
	add_child(cam)
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var host := PhantomCameraHost.new()
	cam.add_child(host)
	focus = Node3D.new()
	add_child(focus)
	var sh := SphereShape3D.new()
	sh.radius = .22
	pc = PhantomCamera3D.new()
	pc.follow_mode = PhantomCamera3D.FollowMode.THIRD_PERSON
	pc.priority = 10
	add_child(pc)
	pc.follow_target = focus
	pc.spring_length = 4.6
	pc.collision_mask = 7
	pc.shape = sh
	pc.margin = .1
	pc.follow_damping = true
	pc.follow_damping_value = Vector3(.06, .10, .06)
	var tw := PhantomCameraTween.new()
	tw.duration = .9
	pc.tween_resource = tw
	cine = PhantomCamera3D.new()
	add_child(cine)
	var t2 := PhantomCameraTween.new()
	t2.duration = .01
	cine.tween_resource = t2
func extras():
	var shade := StaticBody3D.new() # cloth roofs: only the camera stops at these
	shade.collision_layer = 4
	shade.collision_mask = 0
	add_child(shade)
	for q in [[5.8, 10.6, atan2(-5.8, -6.6), 3.2, 2.3, 2.45], [-5.6, 11.2, atan2(5.6, -7.2), 3.2, 2.3, 2.45], [9.6, 6.4, atan2(-9.6, -2.4), 3.2, 2.3, 2.45], [-9.8, 8., atan2(9.8, -4.), 3.2, 2.3, 2.45], [-5, 2.4, 0, 2.3, 1.6, 2.6]]:
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(q[3], .6, q[4])
		cs.shape = bx
		cs.position = Vector3(q[0], H(q[0], q[1]) + q[5], q[1])
		cs.rotation.y = q[2]
		shade.add_child(cs)
	for p in [[-64, 3], [-84, -3], [-100, 3], [-126, -3], [-144, 3], [-164, -3], [-178, 3]]:
		lamp(road(p[0]) + p[1], p[0], 1.35, "#ffb765", 1.)
	for p in [[-5, -105], [6, -119]]:
		lamp(p[0], p[1], 1.35, "#ffb765", 1.)
	lamp(9.4, -7.4, 1.7, "#ff8a3a", 1.1)
	for p in [[-14, -199], [14, -199], [-4, -188], [4, -188]]:
		lamp(p[0], p[1], .8, "#ffb765", .5)
	var way: Node3D = world.get_node("Waystone")
	way.material_override = load("res://mat/rock.tres")
	for i in 8:
		var a := i / 8. * TAU + .39
		var g := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = .17
		s.height = .34
		s.radial_segments = 4
		s.rings = 1
		g.mesh = s
		g.material_override = Boss.glow("#1a1a1e", 1)
		g.position = Vector3(sin(a) * 2.15, 2.75 + cos(a) * 2.15, .34)
		way.add_child(g)
		sockets.append(g)
	veil = MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(3.7, 3.7)
	veil.mesh = qm
	var vm := ShaderMaterial.new()
	vm.shader = Shader.new()
	vm.shader.code = "shader_type spatial;render_mode unshaded,blend_add,fog_disabled,cull_disabled,depth_draw_never;uniform float a=0.;float h(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y);}void fragment(){vec2 p=UV*2.-1.;float r=length(p);float t=n(p*4.+vec2(sin(TIME*.3),TIME*.4))*.6+n(p*9.-TIME*.3)*.4;ALBEDO=vec3(1.,.55,.25)*(pow(t,3.)*2.5+.25*smoothstep(.6,1.,r))*smoothstep(1.,.92,r)*a;}"
	veil.material_override = vm
	veil.position = Vector3(0, 2.75, 0)
	way.add_child(veil)
func lamp(x: float, z: float, y: float, c: String, k: float, night := false):
	var l := OmniLight3D.new()
	l.light_color = Color(c)
	l.omni_range = 11
	l.omni_attenuation = 1.3
	l.position = Vector3(x, H(x, z) + y, z)
	l.set_meta("k", k)
	l.set_meta("night", night)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 34
	l.distance_fade_length = 10
	add_child(l)
	lamps.append(l)
func people():
	for f in [["rowan", -9.4, 2.4, 1.2, "w_talk"], ["iona", 19.5, -10.5, -.9, "w_talk"], ["bram", 10.35, -6.5, .5, "w_hammer"], ["silas", -2.2, -107.5, .5, "w_talk"], ["mara", 7.2, -108.8, -.6, "w_talk"], ["traveler", -18., -168., 1., "HurtIdle"]]:
		var o := Folk.new().setup(f[0], f[1], f[2], f[3], {"job": f[4], "story": true})
		if f[0] != "traveler":
			o.soul = ["f" if f[0] in ["iona", "mara"] else "m", D.TALK[f[0]].name, D.TALK[f[0]].job]
		add_child(o)
		folk[f[0]] = o
func begin(s: Dictionary):
	leave_home()
	if intro:
		intro.stop()
	S = s
	for f in foes():
		f.gone()
	Lands.open(S.pos[0])
	P.position = Vector3(S.pos[0], H(S.pos[0], S.pos[1]), S.pos[1])
	P.hp = stat().hp
	P.mana = stat().mana
	P.dead = 0
	focus.position = P.position + Vector3.UP * 1.6
	cam_yaw = PI
	cam_pitch = .16
	reset_physics_interpolation()
	pc.teleport_position()
	for i in sockets.size():
		if i < S.gems.size():
			sockets[i].material_override = Boss.glow(Lands.GLOW[i % Lands.N], 3)
	P.unride()
	Heroes.clear()
	P.wearing = ""
	P.outfit()
	ui.portrait()
	if not party.guest():
		party.fill(int(S.get("mates", 0)))
		party.rally(true)
	horse.position = Vector3(life.stable.x + 1.5, 0, life.stable.z + 4.6)
	horse.yaw = -.6
	horse.reset_physics_interpolation()
	state = "play"
	places()
	wilds.begin()
	spoils.seed_()
	spoils.sweep()
	quests.all_start()
	setup()
	sides()
	roam()
	horse.dress()
	zone = -1
	ui.play()
	if cfg.open and not testing and not party.guest() and party.peer == null: # a world that is always open
		party.open_game()
	if S.step == 0 and not testing:
		film_opening()
	if S.step == 0:
		ui.toast("Into the Exiled Realms", "Hearthcross, at dawn", 4.5)
		pass
## The land around the camera: the first one, or the valley.
func grounds(p: Vector3, all := false):
	if film == null and state != "title" and Lands.of(p.x) != Lands.of(here().x): # the camera is still on its way
		p = P.position if home == null else home.door
	realm = Lands.of(p.x)
	west = realm > 0
	if boss == null and deep == null:
		AR = Lands.HALL[realm]
	for i in range(1, Lands.N):
		if i != realm and Lands.realm(i):
			Lands.realm(i).show_(false)
	if not west:
		Lands.wake(0)
	else:
		Lands.open(p.x)
		Lands.wake(realm)
	if film == null and state != "title" and boss == null and realm == Lands.of(here().x):
		Lands.others(realm)
	land.visible = not west and not deep is Stair
	world.visible = land.visible
	if west:
		Lands.open(p.x).show_(true)
		Lands.realm(realm).follow(p, all)
	else:
		land.follow(p, all)
## Put the hero somewhere else at once.
func go_to(p: Vector3, yw := 0.):
	leave_home()
	Lands.open(p.x)
	P.unride()
	for f in foes():
		if f.summoned and not party.guest() and not party.guarded(f.position.x, f.position.z):
			f.gone()
	P.lock = null
	P.vel = Vector3.ZERO
	P.position = Vector3(p.x, H(p.x, p.z), p.z)
	P.set_meta("ok", P.position)
	P.yaw = yw
	cam_yaw = yw
	P.reset_physics_interpolation()
	focus.position = P.position + Vector3.UP * 1.6
	pc.teleport_position()
	grounds(P.position, true)
	save()
func foes() -> Array:
	return get_tree().get_nodes_in_group("foe").filter(func(f): return not f.is_queued_for_deletion())
func targets() -> Array:
	var a := foes().filter(func(f): return f.hp > 0)
	a.append_array(get_tree().get_nodes_in_group("seal"))
	if boss and not boss.over and boss.s != "intro":
		a.append(boss)
	return a
func spawn(k: String, x: float, z: float, lv: int, on := false) -> Foe:
	var f := Foe.new().setup(k, x, z, lv, on)
	add_child(f)
	f.reset_physics_interpolation()
	return f
func roam():
	if party.guest(): # the host’s phone keeps the enemies
		return
	if S.step >= at("prologue_3b"):
		for p in [[-26, -46], [30, -34]]:
			for i in 2:
				spawn("raider", p[0] + i * 2, p[1] + i, foe_level(4))
	hunt()
	if S.step >= at("ch01_1") and S.gems.is_empty():
		for p in [[-30, -80, "revenant"], [46, -104, "wisp"], [44, -98, "revenant"], [-48, -126, "revenant"], [-34, -146, "wisp"], [22, -148, "revenant"], [-12, -152, "revenant"], [30, -158, "wisp"], [26, -166, "revenant"], [-20, -160, "revenant"]]:
			spawn(p[2], p[0], p[1], foe_level(10))
func shoot(p: Vector3, yw: float, dmg: float, arrow := false):
	if party.host and party.allies.size():
		party.shoot_.rpc(p, yw, dmg, arrow)
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = .17
	s.height = .34
	m.mesh = Quests.bx(.03, .03, .8) if arrow else s
	m.material_override = load("res://mat/wood.tres") if arrow else Boss.glow("#7df0ff", 4)
	m.rotation.y = yw
	add_child(m)
	m.position = p + Vector3(sin(yw) * .6, 1.4, cos(yw) * .6)
	m.reset_physics_interpolation()
	shots.append({"m": m, "yaw": yw, "d": dmg, "t": 3.2, "from": p, "a": arrow})
	fx.play("dodge" if arrow else "bad")
func tick_shots(dt: float):
	for s in shots.duplicate():
		s.t -= dt
		var m: MeshInstance3D = s.m
		var v := P.position - m.position
		s.yaw += clampf(angle_difference(s.yaw, atan2(v.x, v.z)), (-.8 if not s.a else -.12) * dt, (.8 if not s.a else .12) * dt)
		var sp := 17. if s.a else 8.
		m.position += Vector3(sin(s.yaw) * sp, (v.y + 1.1) * 2, cos(s.yaw) * sp) * dt
		if not s.a and randf() < .4:
			fx.burst(m.position, 2, "#6ae8ff", .5, .3, .1, .4, 0)
		var hit := Vector2(v.x, v.z).length() < .55 and P.jy < 1.
		if hit and P.inv <= 0:
			P.hurt(s.d, s.from)
		for p in party.mates():
			if s.t > 0 and Vector2(p.position.x - m.position.x, p.position.z - m.position.z).length() < .55:
				p.hurt(s.d, s.from)
				s.t = -1.
		var pq := PhysicsPointQueryParameters3D.new()
		pq.position = m.position
		pq.collision_mask = 2
		if (hit and P.inv <= .45) or s.t < 0 or not get_world_3d().direct_space_state.intersect_point(pq, 1).is_empty():
			fx.burst(m.position, 4 if s.a else 12, "#8a7a5a" if s.a else "#8af0ff", 2.5, 1, .1, .5)
			m.queue_free()
			shots.erase(s)
## Every blow from an enemy ends here. Each phone checks its own hero, so what you see is what hits you.
func blow(ty: int, x: float, z: float, size: float, yw: float, w: float, dmg: float, from: Vector3, big := false):
	if party.on and party.host:
		party.send_blow(ty, x, z, size, yw, w, dmg, from, big)
		party.struck(ty, x, z, size, yw, w, dmg, from, big)
	if Fx.inside(ty, x, z, size, yw, w, P.position):
		P.hurt(dmg * party.sharp(), from, big)
## Everybody who plays: this phone's hero first, then friends.
func heroes() -> Array:
	return [P] + party.allies.values()
## The hero an enemy should go for. It does not change its mind for a few steps' difference.
func closest(p: Vector3, now: Node3D = null) -> Node3D:
	if party.allies.is_empty():
		return P
	var b: Node3D = P
	var bd := 1e9
	for h in heroes():
		var d: float = h.position.distance_to(p) + (1000. if h.dead > 0 or h is Mate and h.away else 0.) - (2.5 if h == now else 0.) + randf() * 2.
		if d < bd:
			bd = d
			b = h
	return b
func can_go(o: Vector3, x: float, z: float) -> bool:
	var h := H(x, z)
	var h0 := H(o.x, o.z)
	var l := Vector2(x - o.x, z - o.z).length()
	if Exile.here(o.x) and h < 1.5 and h < h0: # over the edge
		return false
	return l < .0001 or ((h - h0) / l < 1.15 or h < .8) and (h > -1.65 or h >= h0)
func bound(b: Node3D):
	if deep is Stair:
		deep.bound(b)
		return
	if home:
		home.bound(b)
		b.set_meta("ok", b.position)
		return
	var ex: float = Lands.X[Lands.of(b.position.x)]
	b.position.x = clampf(b.position.x, ex - EDGE.x, ex + EDGE.x)
	b.position.z = clampf(b.position.z, -EDGE.n, EDGE.s)
	# too steep to climb, or water too deep to stand in
	var o: Vector3 = b.get_meta("ok", b.position)
	var go := Vector2(b.position.x - o.x, b.position.z - o.z)
	if go.length() < 3 and go.length() > .0001 and not (b == P and Lands.now() == 8 and H(b.position.x, b.position.z) < H(o.x, o.z)) and not (b == P and not P.mounted and (P.swim or P.jy > .3 or b.position.y < .5)) and not can_go(o, b.position.x, b.position.z):
		if can_go(o, b.position.x, o.z):
			b.position.z = o.z
		elif can_go(o, o.x, b.position.z):
			b.position.x = o.x
		else:
			b.position.x = o.x
			b.position.z = o.z
	b.set_meta("ok", b.position)
	for f in folk.values() + crowd + life.folk + foes():
		if f is Folk and f.mob and (f.inside or P.mounted):
			continue
		if not f.get("hide") and (not f is Foe or f.hp > 0):
			var v := Vector2(b.position.x - f.position.x, b.position.z - f.position.z)
			var l := v.length()
			var r: float = f.r + .42
			if l < r and l > .001:
				b.position.x = f.position.x + v.x / l * r
				b.position.z = f.position.z + v.y / l * r
	if (boss and not boss.over) or deep:
		var v := Vector2(b.position.x - AR.x, b.position.z - AR.y)
		if v.length() > 16.6:
			v = v.normalized() * 16.6
			b.position.x = AR.x + v.x
			b.position.z = AR.y + v.y
func push_out(n: Node3D, r: float): # keep walkers out of walls
	var p := Walls.push(n.position, r)
	n.position.x = p.x
	n.position.z = p.z
func shake(v: float):
	if cfg.shake and not cfg.calm:
		shk = maxf(shk, v)
var falls := [-1, 0] # the villain's step of the story, and how often he won there
## Where he wakes up after a defeat: at the last waystone he touched, wherever that was. Before the first one, in the village.
func wake_at() -> Vector2:
	var i := altar()
	if i < 0:
		return Lands.HOME[Lands.now()]
	var q: Array = data.shrines[i]
	return Vector2(q[0] + sin(q[2]) * 2.2, q[1] + cos(q[2]) * 2.2)
## He rides into a land. Its first waystone wakes, and he wakes up there if he falls, unless he already rested at another stone of this land.
static func arrive(i: int):
	if not (i in S.lit or float(i) in S.lit):
		S.lit.append(i)
	var l := altar()
	if l < 0 or Lands.of(data.shrines[l][0]) != Lands.of(data.shrines[i][0]):
		S.altar = i
## The number of that waystone, or -1. Saves from before 0.14 did not keep it: there it is the one woken last.
static func altar() -> int:
	var i := int(S.get("altar", -1))
	if i < 0 and not S.lit.is_empty():
		i = int(S.lit[-1])
	return i if i >= 0 and i < data.shrines.size() else -1
func respawn():
	if deep is Stair:
		deep.fell()
		return
	leave_home()
	var by: String = god if boss else mini.type if mini else ""
	if mini or boss:
		Trials.last = by
		if by == "garrick" and not Trials.beaten(by):
			S.hold = true
		voice(null, Words.full(by), Words.BARK[by].win[0], false)
		falls = [S.step, falls[1] + 1 if falls[0] == S.step else 1]
	P.dead = 0
	P.hp = stat().hp
	P.mana = stat().mana
	P.stam = 100
	P.regen = []
	P.ward_t = 0
	P.buff = 0
	P.air = false
	P.jy = 0
	P.settle()
	P.unride()
	P.a.play(P.anim("HeavyIdle"), .1)
	if deep:
		deep.leave()
	if boss:
		end_boss()
		Foe.tokens = 0
		setup()
	elif not fight.is_empty() or mini:
		fight = {}
		if mini:
			mini.gone()
			mini = null
		life.alarm = false
		raid_t = -3
		setup()
	var to := wake_at()
	Lands.open(to.x)
	P.position = Vector3(to.x, H(to.x, to.y), to.y)
	P.reset_physics_interpolation()
	focus.position = P.position + Vector3.UP * 1.6
	pc.teleport_position()
	party.clear_foes()
	if party.alone() :
		Foe.tokens = 0
	if party.guest():
		Trials.again = {}
	P.set_meta("ok", P.position)
	grounds(P.position, true)
	party.rally(true)
	wilds.clear()
	quests.reset_fights()
	roam()
	if escort and not is_instance_valid(escort.after):
		escort.position = Vector3(-18, H(-18, -168), -168)
	if S.armour < 2 and S.gold >= Tale.PRICE[S.armour][0] and S.dia >= Tale.PRICE[S.armour][2]:
		ui.say("Bram in Hearthcross can sell you better armour. You have the money.", 7)
	music()
	if by != "" and not testing and not party.guest():
		ui.screen("fallen")
func music():
	fx.sing("bride" if boss is Vespera else "bell" if boss is Bellkeeper else "nyx" if boss is Nyx else "king" if boss is King else "puppeteer" if boss is Puppeteer else "abaddon" if boss is Abaddon else "unborn" if boss is Unborn else "aurevon" if boss is Aurevon else "boss%d" % maxi(1, boss.phase) if boss else "boss1" if mini else "fight" if not fight.is_empty() or deep or quests.live.values().any(func(L): return L.w >= 0 and L.foes.size() > 2) else "forest" if forest(P.position.z) > .5 else ["meadow", "valley", "caldera", "under", "desert", "swamp", "frost", "waste", "exile", "grove", "jungle", "badland", "atoll", "savanna", "seaice"][Lands.now()])
# --- every step ---
func _physics_process(dt: float):
	if state == "load" or (state == "paused" and not party.live()): # with friends, the world never stops
		return
	if state == "title":
		return
	Trials.tick(dt) if state == "play" and home == null and not party.guest() else null
	auto_t -= dt
	if auto_t <= 0 and state == "play" and boss == null and fight.is_empty() and P.dead <= 0:
		auto_t = 60
		save()
	if stop > 0:
		stop -= dt
		P.a.ap.speed_scale = .05
		return
	if P.a.ap.speed_scale == .05 :
		P.a.ap.speed_scale = P.moves(P.move.n).sp if not P.move.is_empty() else 1.
	if state == "film":
		film.tick(dt)
		if state == "load":
			return
	if party.on:
		party.tick(dt)
		if state == "load":
			return
	if state == "play" and soon.size() and P.dead <= 0 and home == null and boss == null and mini == null and fight.is_empty() and not ui.busy_page():
		soon.pop_front().call()
	var on_ := state == "play" or (party.live() and state in ["paused", "talk", "film"]) # with friends the world goes on
	if state == "play" or (party.live() and state in ["paused", "talk"]):
		Heroes.tick(dt)
		Calls.tick(dt)
	if state == "play":
		P.tick(dt)
		doors(dt)
	if on_ or (party.on and state in ["paused", "talk"]):
		var apart := party.live()
		for f in foes():
			if f == mini and state == "film":
				continue
			Fx.far = apart and f.position.distance_to(here()) > 80
			f.tick(dt)
		Fx.far = false
	if mini and is_instance_valid(mini) and mini.cool < 50 and state != "film":
		Words.chatter(mini, mini.type, dt)
	if boss:
		boss.tick(dt)
	if state == "talk" and mate:
		talk_step(dt)
	if state != "menu" and not deep is Stair: # nobody from up there can be seen from down here
		for f in folk.values() + crowd:
			if Lands.of(f.position.x) == realm or f.follow:
				f.tick(dt)
		life.tick(dt)
		if home:
			home.tick(dt)
		if state != "film" or horse.ridden:
			horse.tick(dt)
	if on_ or (party.on and state in ["paused", "talk"]):
		tick_shots(dt)
		if deep and state != "film":
			deep.tick(dt)
		if party.guest():
			if deep == null:
				guest_steps(dt)
				quests.guest_tick(dt)
				wilds.tick(dt)
		elif (deep == null and home == null) or party.live():
			steps(dt)
			quests.tick(dt)
			wilds.tick(dt)
		if deep == null and home == null and state != "film":
			spoils.tick(dt)
			way(dt)
		if P.mounted:
			S.count.ride_ = S.count.get("ride_", 0.) + P.speed * dt
			if S.count.ride_ > 50.:
				S.count.ride_ = 0.
				Deeds.add("ride", 50)
				Deeds.check()
	fx.tick(dt)
	hushed = move_toward(hushed, 1. if Voice.talking() else 0., dt * 2.5) # the music makes room for a voice
	AudioServer.set_bus_volume_db(1, linear_to_db(maxf(.0001, cfg.mus * (1. - .55 * hushed))))
	dark = move_toward(dark, dark_to, dt * .8)
	var vm: ShaderMaterial = veil.material_override
	vm.set_shader_parameter("a", lerpf(vm.get_shader_parameter("a") if vm.get_shader_parameter("a") != null else 0., .55 if S.step > at("prologue_4") else 0., dt))
	RenderingServer.global_shader_parameter_set("hero", P.position)
	if film:
		look(film.look[0], film.look[1], film.look[2], film.look[3])
	elif home == null:
		look(forest(P.position.z), 1. - smoothstep(24., 46., Vector2(P.position.x, P.position.z).distance_to(AR)), .25 if deep else dark, life.n)
	if weather == null:
		weather = Weather.new()
		add_child(weather)
	weather.tick(self, dt)
	if film == null and home == null:
		drown(dt)
		if deep is Stair:
			deep.mood()
		if realm == 4 and is_instance_valid(Desert.I):
			Desert.I.veil(self)
		if realm >= Lands.STORY and Lands.realm(realm):
			Lands.realm(realm).veil(self)
	var big := boss != null and not boss.over
	var c := cos(cam_yaw)
	var s := sin(cam_yaw)
	focus.position = P.position + Vector3(-c * .42, (2.1 if big else 1.62) + (.75 if P.mounted else 0.) + P.floor_ + (P.jy - P.floor_) * .4 - (.45 if P.crouch else 0.), s * .42)
	if P.swim: # over the water while he is on top of it, beside him when he is below
		focus.position.y = lerpf(Player.SURF + 1.05, P.position.y + P.jy + 1.35, smoothstep(.25, 1.1, P.under))
	if home:
		focus.position = home.keep_in(focus.position)
	pc.spring_length = lerpf(pc.spring_length, .05 if cfg.fp else 2.5 if home else 6.4 if big or P.mounted else 5.4 if mini else 3.6 if P.crouch else 4.6, minf(1, dt * 4))
func _process(dt: float):
	if state == "title" and intro:
		intro.tick(minf(dt, .1))
		grounds(cam.global_position)
	if state in ["load", "title"] or P == null:
		return
	if (fauna == null or fauna.land != Lands.now()) and home == null and deep == null and state != "film":
		if fauna:
			fauna.queue_free()
		fauna = Fauna.add(Lands.now())
	if state != "paused":
		var k := 1 - exp(-26 * dt)
		cam_yaw += turn.x * k
		cam_pitch = clampf(cam_pitch + turn.y * k, -.45, 1.)
		turn *= 1 - k
		if P.swim and P.under < .3:
			cam_pitch = maxf(cam_pitch, .10)
		if P.lock and is_instance_valid(P.lock):
			var v: Vector3 = P.lock.global_position - P.position
			cam_yaw += angle_difference(cam_yaw, atan2(v.x, v.z)) * minf(1, dt * 4.5)
			cam_pitch = lerpf(cam_pitch, .02 if P.lock is Boss else .20, minf(1, dt * 2))
		pc.set_third_person_rotation(Vector3(-cam_pitch, cam_yaw + PI, 0))
		if home and not cfg.fp:
			var cp := cos(cam_pitch)
			pc.spring_length = home.room_for(focus.position, Vector3(-sin(cam_yaw) * cp, sin(cam_pitch), -cos(cam_yaw) * cp))
		shk *= exp(-9 * dt)
		cam.h_offset = randf_range(-shk, shk) * .2
		cam.v_offset = randf_range(-shk, shk) * .2
		P.a.mesh.visible = not cfg.fp or state in ["cine", "film", "talk"]
		if P.a.armed:
			P.a.armed.visible = not P.mounted and P.back_ == null
	if state == "cine" and boss:
		var t := 6.4 - boss.t
		var a := lerpf(.55, -.25, smoothstep(0., 6.4, t))
		var r := lerpf(8.5, 12., smoothstep(2., 6., t))
		cine.position = Vector3(AR.x + sin(a) * r, H(AR.x, AR.y) + lerpf(1.1, 1.9, smoothstep(0., 6., t)), boss.position.z + cos(a) * r)
		if boss is Aurevon: # he comes down without a sound, and there is a great deal of him
			var u := smoothstep(0., 6., 7.4 - boss.t)
			cine.position = Vector3(AR.x + lerpf(5., -3.5, u), H(AR.x, AR.y) + lerpf(1.0, 2.0, u), AR.y + lerpf(4., 9., u))
			cine.look_at(Vector3(AR.x, H(AR.x, AR.y) + lerpf(13., 7.4, smoothstep(0., 5., 7.4 - boss.t)), boss.position.z))
		elif boss is Unborn: # it comes down out of the sky
			cine.position = Vector3(AR.x + sin(a) * (r + 4.), H(AR.x, AR.y) + 1.5, boss.position.z + cos(a) * (r + 4.))
			cine.look_at(Vector3(boss.position.x, H(AR.x, AR.y) + lerpf(11., 5.4, smoothstep(.8, 4.4, t)), boss.position.z))
		else:
			cine.look_at(Vector3(boss.position.x, lerpf(1., 4.9, smoothstep(.8, 4., t)), boss.position.z))
	grounds(home.door if home else cam.global_position)
	ui.tick(dt)
# --- story ---
func prop(x: float, z: float, label, use: Callable, o := {}) -> Dictionary:
	var g: Node3D = o.get("node", Node3D.new())
	g.position = Vector3(x, H(x, z), z)
	add_child(g)
	var p := {"g": g, "pos": g.position, "label": label, "use": use, "o": o, "mk": null}
	if label != null and o.get("mark", true):
		var m := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = .13
		s.height = .42
		s.radial_segments = 4
		s.rings = 1
		m.mesh = s
		m.material_override = Boss.glow(o.get("c", "#ffc45a"), 3)
		m.position.y = o.get("y", 1.9)
		g.add_child(m)
		p.mk = m
	props.append(p)
	return p
func unprop(p: Dictionary):
	p.g.queue_free()
	props.erase(p)
func shape(mesh: Mesh, mat: Material, p := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position = p
	return m
func sign_(n: String, p: Vector3, s: float) -> Sprite3D:
	var e := Sprite3D.new()
	e.texture = load("res://ui/sign_%s.svg" % n)
	e.pixel_size = s / 256
	e.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	e.modulate = Color(2.2, 1.6, .9)
	e.position = p
	return e
## A part of the story has ended: a film, once, as soon as there is a quiet moment.
func epilogue(i: int):
	if testing or i < 0 or i >= D.QUEST.size():
		return
	var id: String = D.QUEST[i].id
	if not Epilogue.HAS.has(id) or "film:" + id in S.met:
		return
	S.met.append("film:" + id)
	soon.append(func(): Epilogue.play(id))
func advance():
	if party.guest():
		return
	var a := q()
	grant("step:" + a.id, {"xp": a.xp, "gold": 20 + 8 * S.step if a.xp else 0})
	S.step += 1
	S.prog = []
	Chapters.tell(a, S.step - 1)
	epilogue(S.step - 1)
	var n := q()
	if n.has("floor") and S.level < n.floor and not ("floor:" + n.id) in S.ledger:
		S.ledger.append("floor:" + n.id)
		var x := 0
		for l in range(S.level, int(n.floor)):
			x += xp_next(l)
	if n.has("floor"):
		while S.level < int(n.floor):
			add_xp(ceili((xp_next(S.level) - S.xp) / boon("xp")))
	save()
	fx.play("gem")
	if n.ch != a.ch:
		ui.toast(n.ch, n.text, 4.5)
	setup()
func setup():
	for p in props.duplicate():
		if p.o.has("q"):
			unprop(p)
	ring_open()
	var a := q()
	if a.kind == "arm" and S.weapon >= 0: # a second exile starts with the blade already whole
		advance.call_deferred()
		return
	var wood: Material = load("res://mat/dstone.tres")
	var stone: Material = load("res://mat/stone.tres")
	if a.kind == "collect" and Lands.ready_(a.at[0][0]):
		for i in a.at.size():
			if i in S.prog:
				continue
			var n := Node3D.new()
			var st: bool = a.set == "grave_inscriptions"
			if st:
				var bm := BoxMesh.new()
				bm.size = Vector3(1, 1.5, .28)
				var s := shape(bm, wood, Vector3(0, .7, 0))
				s.rotation.x = -.06
				n.add_child(s)
				n.add_child(sign_(D.STONES[i][0].to_lower(), Vector3(0, .95, .3), .7))
			else:
				var sm := SphereMesh.new()
				sm.radius = .36
				sm.height = .6
				sm.radial_segments = 7
				sm.rings = 3
				n.add_child(shape(sm, stone, Vector3(0, .3, 0)))
				var gm := SphereMesh.new()
				gm.radius = .13
				gm.height = .3
				gm.radial_segments = 4
				gm.rings = 1
				n.add_child(shape(gm, Boss.glow("#ff8a4a", 3), Vector3(0, .66, 0)))
			prop(a.at[i][0], a.at[i][1], "Read the stone" if st else "Look closer" if a.set == "ring" else "Pick up", collect.bind(i, st), {"q": 1, "y": 2.2 if st else 1.3, "node": n})
	if a.kind == "use":
		prop(a.at[0][0], a.at[0][1], a.act, func(p): unprop(p); fx.play("gem"); fx.play("ember"); fx.burst(Vector3(0, 3, 4), 60, "#ffb86a", 5, 2, .2, 1.4, -1); party.tell("A broken circle, with eight empty sockets. Eight stones are missing.", 6); advance(), {"q": 1, "y": 1.6})
	if a.kind == "fight":
		prop(a.at[0], a.at[1], null, func(_p): pass, {"q": 1, "near": 11})
	var lan := at("ch01_3")
	if a.kind == "lanterns" or S.step > lan:
		var L: Dictionary = D.QUEST[lan]
		for i in L.at.size():
			var n: String = L.at[i][2]
			var right: bool = n in L.right
			var done: bool = right if S.step > lan else i in S.prog
			var g := Node3D.new()
			g.add_child(sign_(n, Vector3(0, 2.45, 0), .75))
			if done:
				lit(g)
			prop(L.at[i][0], L.at[i][1], null if done or S.step > lan else "Light the " + D.SYMBOLS[n] + " lantern", lantern.bind(i, right), {"q": 1, "y": 3.1, "node": g})
	if a.kind == "raid" and S.hold: # Garrick waits until the hero feels ready
		prop(-6.2, -30.5, "Face Garrick", func(_p): Trials.fight("garrick", 5), {"q": 1, "y": 1.9, "c": "#ff6a4a"})
	if a.kind == "inn":
		prop(life.inns[0][0].x + sin(life.inns[0][1]) * 1.2, life.inns[0][0].z + cos(life.inns[0][1]) * 1.2, null, Callable(), {"q": 1})
		props[-1].goal = true
	if a.kind == "visit":
		var v: Array = Words.VISIT[a.home].at
		for h in life.homes:
			if Vector2(h[0].x - v[0], h[0].z - v[1]).length() < 1.2:
				prop(h[0].x + sin(h[1]) * .7, h[0].z + cos(h[1]) * .7, null, Callable(), {"q": 1})
				props[-1].goal = true
	if a.kind == "mini" and Lands.ready_(a.at[0]):
		prop(a.at[0], a.at[1], null, Callable(), {"q": 1})
		props[-1].goal = true
	var tv: Folk = folk.traveler
	tv.hide = a.kind != "escort"
	if a.kind == "escort":
		tv.position = Vector3(a.from[0], H(a.from[0], a.from[1]), a.from[1])
		tv.follow = false
		tv.reset_physics_interpolation()
	if a.kind == "boss" and boss == null:
		escort = null
		var A: Array = a.get("at", [0., -181.])
		if Lands.ready_(A[0]):
			prop(A[0], A[1], {"vespera": "Enter the cathedral", "bellkeeper": "Cross the drawbridge", "nyx": "Step through the arch", "king": "Walk up to the throne", "puppeteer": "Go on to the stage", "abaddon": "Go into the Maw", "unborn": "Go up to the terrace", "aurevon": "Go up to the gate, together"}.get(a.get("boss"), "Enter the ossuary"), func(_p): save(); ui.screen("ready"), {"q": 1, "y": 2.4, "c": "#ff6a4a"})
	if a.id.begins_with("ch02") or S.step > at("ch02_0"):
		Valley.roads()
	if a.id.begins_with("ch03") or S.step > at("ch03_0"):
		Caldera.roads()
	if a.id.begins_with("ch04") and a.id != "ch04_0" or S.step > at("ch04_0"):
		Underworld.roads()
	if a.id.begins_with("ch05") and a.id != "ch05_0" or S.step > at("ch05_0"):
		Desert.roads()
	if a.id.begins_with("ch06") and a.id != "ch06_0" or S.step > at("ch06_0"):
		Swamp.roads()
	if a.id.begins_with("ch07") and a.id != "ch07_0" or S.step > at("ch07_0"):
		Frost.roads()
	if a.id.begins_with("ch08") and a.id != "ch08_0" or S.step > at("ch08_0"):
		Waste.roads()
	if a.id.begins_with("ch09") and a.id != "ch09_0" or S.step > at("ch09_0"):
		Exile.roads()
	Wildland.roads()
	for i in range(1, Lands.N):
		if Lands.realm(i):
			Lands.realm(i).setup(a)
func lit(g: Node3D):
	var c := CylinderMesh.new()
	c.top_radius = .15
	c.bottom_radius = .15
	c.height = .34
	c.radial_segments = 6
	g.add_child(shape(c, Boss.glow("#7dffb0", 3), Vector3(0, 1.24, 0)))
	var l := OmniLight3D.new()
	l.light_color = Color("#7dffb0")
	l.light_energy = 2
	l.omni_range = 7
	l.position.y = 1.5
	g.add_child(l)
func collect(p: Dictionary, i: int, st: bool):
	unprop(p)
	S.prog.append(i)
	fx.play("pick")
	if st:
		party.tell("%s. %s" % D.STONES[i], 6)
		party.shout("The sign of the " + D.STONES[i][0], "Remember it", 3)
	elif q().set == "ward":
		party.tell(Ember.PARTS[mini(S.prog.size() - 1, Ember.PARTS.size() - 1)], 5)
	elif q().set == "ring": # the real one is always the last
		party.tell(Vale.RING[mini(S.prog.size() - 1, 2)], 6)
	else:
		party.tell("Beacon piece %d of %d." % [S.prog.size(), q().at.size()], 2.5)
	if S.prog.size() >= q().at.size():
		advance()
	else:
		save()
func lantern(p: Dictionary, i: int, right: bool):
	p.label = null
	if p.mk:
		p.mk.visible = false
	if right:
		S.prog.append(i)
		lit(p.g)
		fx.play("ward")
		fx.burst(p.pos + Vector3.UP * 1.3, 26, "#7dffb0", 2.5, 1.5, .13, .8, -1)
		party.tell("%d of 3 lanterns lit." % S.prog.size(), 2.5)
		if S.prog.size() >= 3:
			advance()
	if right:
		save()
		return
	fx.play("bad")
	party.tell("The flame turns blue. Something thanks you for it.", 3)
	spawn("wisp", p.pos.x + 3, p.pos.z + 2, foe_level(9), true)
	spawn("wisp", p.pos.x - 3, p.pos.z + 1, foe_level(9), true)
func sides():
	for p in props.duplicate():
		if p.o.has("side"):
			unprop(p)
	for s in D.SIDE:
		var st = S.side.get(s.id)
		if st == null or st.get("done"):
			continue
		for i in s.at.size():
			if st.got.has(i) or st.got.has(float(i)):
				continue
			var n := Node3D.new()
			var c := CylinderMesh.new()
			c.top_radius = .05 if s.giver == "mara" else .11
			c.bottom_radius = .14
			c.height = .4
			n.add_child(shape(c, load("res://mat/%s.tres" % ("root" if s.giver == "mara" else "iron")), Vector3(0, .2, 0)))
			if s.giver == "mara":
				var b := SphereMesh.new()
				b.radius = .11
				b.height = .22
				n.add_child(shape(b, Boss.glow("#dff2ff", 1.5), Vector3(0, .5, 0)))
			prop(s.at[i][0], s.at[i][1], "Take the " + s.item.to_lower(), func(p): unprop(p); st.got.append(i); fx.play("pick"); ui.say("%s %d of 3.%s" % [s.item, st.got.size(), " Take them back to " + D.TALK[s.giver].name + "." if st.got.size() > 2 else ""], 3); save(), {"side": 1, "y": 1.1, "c": "#8ad0ff", "node": n})
func wave():
	var l: Array = fight.waves[fight.w]
	for i in l.size():
		var x: float
		var z: float
		var via := []
		if fight.gate: # from the dark beyond the gate, through it, and up the lane
			x = -8.95 + (i - (l.size() - 1) / 2.) * 1.5
			z = -57. - (i % 2) * 2.5
			via = [Vector3(-8.95, 0, -43), Vector3(-8.95, 0, -36), Vector3(road(-27), 0, -27), Vector3(0, 0, -15)]
			if fight.get("west"): # over the bridge, dressed for a wedding
				x = Lands.X[int(fight.get("land", realm))] + (i - (l.size() - 1) / 2.) * 1.3
				z = -62. - (i % 2) * 2.5
				via = [Vector3(x, 0, -50), Vector3(x, 0, -24), Vector3(x, 0, 8)]
		else: # out of the trees on both sides of the road
			var s := 1. if (i + fight.w) % 2 else -1.
			x = fight.at.x + s * randf_range(19, 23)
			z = fight.at.y + randf_range(-9, 7)
		var f := spawn(l[i], x, z, foe_level(int(fight.lv)), true)
		f.via = via
		f.cool = randf_range(.2, 1.2)
	fight.t = 0.
## A raid on the village: the bell rings, people run for their doors, and the raiders come through the gate.
func start_raid(land_ := -1):
	if land_ < 0:
		land_ = Lands.now()
	fight = {"w": 0, "t": 0., "gate": true, "at": Vector2(0, -8), "lv": 4 if q().kind == "raid" else maxi(5, S.level), "waves": [["raider", "raider", "raider"], ["raider", "raider", "raider", "raider"]]}
	life.alarm = true
	life.ring(5)
	fight.land = land_
	if land_ >= Lands.STORY:
		var w_: Dictionary = Lands.book(land_).CFG.raid
		fight.merge({"west": true, "at": Vector2(Lands.X[land_], w_.z), "waves": w_.waves}, true)
		party.shout(w_.call[0], w_.call[1], 4)
		party.tell(w_.call[2], 5)
	elif land_ == 7:
		fight.merge({"west": true, "at": Vector2(Waste.X, 8), "waves": [["withered", "withered", "voidling"], ["graven", "withered", "voidling", "withered"]]}, true)
		party.shout("There is knocking at the wall", "The withered and the void. Protect Lastlight.", 4)
		party.tell("Three knocks! That’s not two and one, that’s three! It’s NOT one of ours! LAMPS!", 5)
	elif land_ == 6:
		fight.merge({"west": true, "at": Vector2(Frost.X, 8), "waves": [["hound", "hound", "wail"], ["rime", "hound", "wail", "hound"]]}, true)
		party.shout("Something is coming over the bridge", "The Lost Shouts and the hounds. Protect Snowwatch.", 4)
		party.tell("(whispering) Help. (whispering) Help, everybody. Help, please.", 5)
	elif land_ == 5:
		fight.merge({"west": true, "at": Vector2(Swamp.X, 8), "waves": [["marion", "marion", "drowner"], ["marion", "croc", "drowner", "marion"]]}, true)
		party.shout("They are walking nicely", "Marionettes are coming over the bridge. Protect Reedhaven.", 4)
		party.tell("Scissors! Everybody get your SCISSORS! And don’t CLAP!", 5)
	elif land_ == 4:
		fight.merge({"west": true, "at": Vector2(Desert.X, 10), "waves": [["husk", "stalker", "husk"], ["husk", "sandsentry", "stalker", "husk"]]}, true)
		party.shout("The king’s men at the gate", "They have come for the tax. Protect Saffron Court.", 4)
		party.tell("Doors! DOORS! Think of something boring! Don’t let them see that you’ve got any!", 5)
	elif land_ == 3:
		fight.merge({"west": true, "at": Vector2(Underworld.X, 10), "waves": [["threadling", "sentinel", "threadling"], ["threadling", "cwolf", "cwolf", "threadling"]]}, true)
		party.shout("Something on the ceiling", "Threadlings are over the bridge. Protect Prismhold.", 4)
		party.tell("LOOK UP! Everybody in! Count your ends! Shut the lids!", 5)
	elif land_ == 2:
		fight.merge({"west": true, "at": Vector2(Caldera.X, 10), "waves": [["sentry", "crawler", "crawler"], ["crawler", "sentry", "sentry", "crawler"]]}, true)
		party.shout("The dead shift", "Ember sentries are on the bridge. Protect Emberforge.", 4)
		party.tell("Bell! That’s the third bell! Doors! Shutters! Move!", 5)
	elif land_ == 1:
		fight.merge({"west": true, "at": Vector2(Valley.X, 10), "waves": [["hollow", "echo", "hollow"], ["hollow", "hollow", "echo", "hollow"]]}, true)
		party.shout("The guests are coming", "They are on the bridge. Protect Moonpetal.", 4)
		party.tell("The midnight bell! Inside, everyone! It isn’t time yet! It isn’t time!", 5)
	else:
		party.shout("Night raid", "Raiders at the gate. Protect Hearthcross.", 4)
		party.tell("The bell! Everyone inside! Raiders at the north gate!", 5)
	wave()
	music()
func raid_done(land_ := 0):
	life.alarm = false
	if q().kind == "raid":
		meet_mini("garrick", Vector2(-8.95, -33.5), 0., 5)
		return
	var g := 60 + 12 * int(S.level)
	S.gold += g
	S.dia += 1
	add_xp(90 + 12 * int(S.level))
	party.gift(g, 1, 90 + 12 * int(S.level))
	party.shout(Lands.TOWN[land_] + " is safe", "The village thanks you with %d gold and a blue diamond" % g, 4)
	fx.play("gem")
	roam()
	music()
	save()
## Words said out loud in the world: from the villain's own mouth, with the text below. Friends hear it too.
func voice(v: Node3D, who: String, t: String, share := true):
	ui.say("%s: “%s”" % [who, t], 4.5)
	Voice.speak(v.a if v else P.a if who == Heroes.name_() else null, who, t, {"far": 16. if v else 7.})
	if share and party.host and party.allies.size():
		party.line_.rpc(who, t)
## --- the three villains before Morthael ---
func meet_mini(k: String, p: Vector2, yw: float, lv: int):
	leave_home()
	P.unride()
	P.lock = null
	for f in foes():
		f.gone()
	Foe.tokens = 0
	Lands.open(p.x)
	if Trials.again.is_empty():
		lv = met(lv, Trials.land_of(k))
	mini = Mini.new().born(k, p.x, p.y, lv, yw) # his strength is his own: every upgrade you earn counts
	add_child(mini)
	mini.reset_physics_interpolation()
	mini.cool = 99.
	Words.quiet_()
	if party.guest():
		mini.remote = true
		mini.npos = mini.position
		mini.nyaw = yw
	elif party.on:
		party.meet.rpc(k, p, yw, int(Trials.again.get("lv", 0)))
		party.foe_list()
	var v := Vector2(P.position.x, P.position.z) - p # nobody starts a duel standing inside the other person
	if v.length() < 5.5 or v.length() > 9:
		v = Vector2(sin(yw), cos(yw)) * 6.5
	if party.guest():
		v = v.rotated(.5 * (1 + multiplayer.get_unique_id() % 3))
	P.position = Vector3(p.x + v.x, H(p.x + v.x, p.y + v.y), p.y + v.y)
	P.reset_physics_interpolation()
	P.yaw = atan2(-v.x, -v.y)
	party.rally(true)
	P.a.rotation.y = P.yaw
	P.speed = 0
	P.move = {}
	P.a.play(P.anim("HeavyIdle"), 0)
	mini.a.rotation.y = yw
	cam_yaw = P.yaw
	cam_pitch = .1
	focus.position = P.position + Vector3.UP * 1.6
	P.hp = maxf(P.hp, stat().hp * .8)
	var go := func():
		music()
		if is_instance_valid(mini) and mini:
			mini.cool = 1.2
			P.lock = mini
			mini.a.play(mini.c.idle, .2)
			ui.say("Red shapes on the ground show where a blow will land. Strike right after it.", 5)
	if k in S.met or testing or Trials.again.size():
		party.gather(go)
	else:
		S.met.append(k)
		Film.run(Lands.meet(k, Vector3(p.x, 0, p.y), yw), party.gather.bind(go), mini.a)
func helpers(k: String):
	if party.guest() or deep:
		return
	if k == "garrick":
		for i in 2:
			var f := spawn("raider", -8.95 + i * 2, -50, foe_level(3), true)
			f.via = [Vector3(-8.95, 0, -43), Vector3(-8.95, 0, -36)]
	if k in ["tobin", "odile"]:
		for i in 2:
			var w := cam_yaw + PI / 2 + PI * i
			spawn("hollow" if k == "tobin" else "echo", mini.position.x + sin(w) * 10, mini.position.z + cos(w) * 10, foe_level(15), true)
	if k == "orsa":
		for i in 2:
			var w := cam_yaw + PI / 2 + PI * i
			spawn("wisp", mini.position.x + sin(w) * 11, mini.position.z + cos(w) * 11, foe_level(7), true)
func mini_down(m: Mini):
	mini = null
	P.lock = null
	P.inv = 3
	for f in foes():
		f.die()
	var k := m.type
	if deep is Stair:
		voice(m, m.c.name, Tale.LINES[k].end, false)
		deep.mini_out(m)
		return
	if Trials.again.get("k") == k:
		fx.sing("")
		voice(m, m.c.name, Tale.LINES[k].end, false)
		if party.host and party.live():
			party.again_.rpc(k, int(Trials.again.lv))
		await get_tree().create_timer(3. if not testing else .2).timeout
		Trials.won()
		return
	Trials.again = {}
	S.hold = false
	if party.host and party.allies.size():
		party.mini_end.rpc(k, m.position)
	fx.sing("")
	voice(m, m.c.name, Tale.LINES[k].end, false)
	grant("mini:" + k, {"gold": m.c.gold, "diamonds": 1, "xp": m.c.xp})
	S.marks += 1
	spoils.put(Gear.make(mini(risen(Trials.READY[k].lv), 100), true), m.position)
	var gift: String = Vale.GIFT[k]
	if not gift.get_slice(":", 1) in S.charms:
		spoils.put(gift, m.position)
	for w in ["p:1", "o:1"] + (["f:moon:2"] if Vale.WHO.has(k) else ["f:moon:3"] if Ember.WHO.has(k) else ["f:moon:4"] if Deep.WHO.has(k) else ["f:moon:5"] if Sand.WHO.has(k) else ["f:moon:6"] if Marsh.WHO.has(k) else ["f:moon:7"] if Winter.WHO.has(k) else ["f:moon:8"] if Ash.WHO.has(k) else ["f:moon:1"] if k in Lands.every("WHO") else []):
		spoils.put(w, m.position)
	fx.play("gem")
	await get_tree().create_timer(3.6 if not testing else .3).timeout
	if state == "load" or P.dead > 0:
		return
	ui.toast(m.c.name + " rests", "%d gold, 1 blue diamond and %d experience" % [m.c.gold, m.c.xp], 4)
	if k == "garrick":
		S.time = 5.4
		S.pots.health_small += 2
	if q().kind in ["mini", "raid"] and q().get("mini", "garrick") == k: # not for somebody who has nothing to do with the story
		advance()
	roam()
	music()
## The same victory, on a guest's phone.
func mini_won(k: String, at_: Vector3):
	var c: Dictionary = Mini.WHO[k]
	mini = null
	P.lock = null
	P.inv = 3
	fx.sing("")
	voice(null, c.name, Tale.LINES[k].end, false)
	grant("mini:" + k, {"gold": c.gold, "diamonds": 1, "xp": c.xp})
	S.marks += 1
	spoils.put(Gear.make(mini(risen(Trials.READY[k].lv), 100), true), at_)
	var gift: String = Vale.GIFT[k]
	if not gift.get_slice(":", 1) in S.charms:
		spoils.put(gift, at_)
	for w in ["p:1", "o:1"] + (["f:moon:2"] if Vale.WHO.has(k) else ["f:moon:3"] if Ember.WHO.has(k) else ["f:moon:4"] if Deep.WHO.has(k) else ["f:moon:5"] if Sand.WHO.has(k) else ["f:moon:6"] if Marsh.WHO.has(k) else ["f:moon:7"] if Winter.WHO.has(k) else ["f:moon:8"] if Ash.WHO.has(k) else ["f:moon:1"] if k in Lands.every("WHO") else []):
		spoils.put(w, at_)
	ui.toast(c.name + " rests", "%d gold, 1 blue diamond and %d experience" % [c.gold, c.xp], 4)
	music()
## --- work from the inn board ---
func job(id: String) -> Array:
	return Tale.JOBS.filter(func(j): return j[0] == id)[0]
func hunt():
	if party.guest():
		return
	if S.get("job"):
		var j := job(S.job.id)
		for i in j[5] - int(S.job.got):
			var f := spawn(j[4], j[6] + sin(i * 2.1) * 3, j[7] + cos(i * 2.1) * 3, maxi(j[8], S.level - 1))
			f.job = j[0]
func killed(f: Foe):
	quests.fell(f)
	if f.c.get("prey"):
		Deeds.add("deer")
		Deeds.check()
		return
	Deeds.add("foes")
	if f.type == "wolf":
		Deeds.add("wolf")
	if not f.elite.is_empty():
		Deeds.add("elite")
		ui.toast(f.c.name, "Beaten", 3)
	var lh := Loot.sum("leech")
	if lh:
		P.hp = minf(stat().hp, P.hp + lh)
	Deeds.check()
	if f.job == "" or S.job == null or S.job.id != f.job:
		return
	var j := job(f.job)
	S.job.got += 1
	if S.job.got < j[5]:
		ui.say("%s: %d of %d." % [j[2], S.job.got, j[5]], 2.5)
		return
	S.job = null
	S.jobs.append(j[0])
	S.gold += j[9]
	S.dia += j[10]
	add_xp(j[11])
	fx.play("gem")
	ui.toast(j[2], "Done. %d gold%s and %d experience" % [j[9], ", a blue diamond" if j[10] else "", j[11]], 4)
	save()
func take_job(id: String):
	for f in foes():
		if f.job != "":
			f.gone()
	S.job = {"id": id, "got": 0}
	hunt()
	save()
func sleep(night: bool):
	leave_home()
	if party.guest():
		P.hp = stat().hp
		P.mana = stat().mana
		party.wish.rpc_id(1, "sleep", "", int(night))
		ui.toast("You rest", "Your friend knows that you would like to sleep. The night belongs to the one who opened the world.", 4)
		return
	P.hp = stat().hp
	P.mana = stat().mana
	new_day(true)
	party.clear_foes()
	roam()
	if q().kind == "inn":
		S.time = 22.5
		var d: Array = life.inns[0]
		P.position = Vector3(d[0].x + sin(d[1]) * 2.4, 0, d[0].z + cos(d[1]) * 2.4)
		P.position.y = H(P.position.x, P.position.z)
		P.reset_physics_interpolation()
		life.n = 1
		if testing:
			advance()
		else:
			Film.run(Tale.dream(), func(): advance(); raid_t = -.5; ui.toast("A bell", "Something is wrong outside", 3); fx.play("bell"))
		raid_t = 0
	else:
		if not night:
			S.day = int(S.day) + 1
		S.time = 21. if night else 7.
		life.n = 1. if night else 0.
		ui.toast("You rest at the inn", "Health and mana restored, new stock in the shops, new work on the board")
		save()
## Every morning, and after a night at an inn: full shops, new work on the boards, and chests that somebody has filled again.
func new_day(now := false):
	if not now and int(S.stock_day) == int(S.day):
		return
	S.stock_day = int(S.day)
	S.stock = FRESH.stock.duplicate()
	S.jobs = []
	wilds.refill()
func places():
	for p in props.duplicate():
		if p.o.has("fix"):
			unprop(p)
	for i in life.homes.size():
		var n: Array = life.homes[i]
		var u: float = -.85 if doors_ and doors_.list[i].size() == 4 else .7 # right at the door
		prop(n[0].x + sin(n[1]) * u, n[0].z + cos(n[1]) * u, "Go in", func(_p): enter(i), {"fix": 1, "mark": false, "door": 1, "to": n[1]})
## He walks into a doorway and is inside. Nobody asks.
var door_t := 0.
var doors_: Doors
func doors(dt: float):
	door_t -= dt
	if door_t > 0 or P.mounted or P.air or P.climb.size() or P.swim or P.dead > 0 or P.dodge > 0 or not P.move.is_empty() or P.inp.length() < .3 or not fight.is_empty():
		return
	var w := P.wish()
	for p in props:
		var out: bool = p.o.has("out")
		if (out if home else p.o.has("door")) and Vector2(p.pos.x - P.position.x, p.pos.z - P.position.z).length() < (.95 if out else 1.05):
			var to: float = 0. if out else p.o.to + PI
			if absf(angle_difference(w, to)) < 1.05:
				door_t = 1.4
				p.use.call(p)
				return
## Through a door. The room is built when somebody walks in, and taken down when he leaves.
func enter(i: int):
	if home or boss or mini or not fight.is_empty():
		return
	P.unride()
	fx.play("door")
	ui.fade_in(func():
		if home == null and state == "play":
			go_in(i))
func go_in(i: int):
	var n: Array = life.homes[i]
	var h := Home.new()
	h.door = Vector3(n[0].x + sin(n[1]) * 1.5, 0, n[0].z + cos(n[1]) * 1.5)
	h.out = n[1]
	var inn_ := -1
	for q in life.inns.size():
		if life.inns[q] and life.inns[q][0] == n[0]:
			inn_ = q
	var k := "inn" if inn_ >= 0 else Home.which(n[0])
	var trade := ""
	for f in life.folk:
		if trade == "" and f.soul.size() and not f.kid and Vector2(f.door.x - n[0].x, f.door.z - n[0].z).length() < 1.:
			trade = f.soul[2]
	add_child(h)
	home = h
	h.build(i, k, trade, woods(n[0]))
	h.reset_physics_interpolation()
	var c := h.position
	if party.on:
		c.x += randf_range(-.5, .5)
	P.position = Vector3(c.x, 0, c.z + h.D - 1.)
	P.vel = Vector3.ZERO
	P.speed = 0
	P.lock = null
	P.set_meta("ok", P.position)
	P.yaw = PI
	P.a.rotation.y = PI
	P.reset_physics_interpolation()
	cam_yaw = PI
	cam_pitch = .16
	focus.position = P.position + Vector3.UP * 1.6
	pc.teleport_position()
	prop(c.x, c.z + h.D - .45, null, func(_p): go_out(), {"in": 1, "mark": false, "out": 1})
	if k == "inn":
		prop(c.x + 2.6, c.z - 1.4, "Beds, work and challenges", func(_p): ui.inn = inn_; ui.screen("inn"), {"in": 1, "y": 1.7, "goal_in": 1} if q().kind == "inn" else {"in": 1, "mark": false})
	elif not Words.VISIT.has(k):
		prop(c.x - h.W * .28, c.z - h.D + .9, "Look around", func(_p): fx.play("talk"); ui.say(Words.thing(trade, i), 8), {"in": 1, "mark": false})
	if k != "vane":
		prop(c.x - h.W + 1.5, c.z - h.D * .15, "Warm your hands", func(p): unprop(p); warm(), {"in": 1, "mark": false})
	home_step()
## The part of the story that is waiting in this house.
func home_step():
	if home == null:
		return
	for p in props.duplicate():
		if p.o.has("scene"):
			unprop(p)
	var a := q()
	if a.kind == "visit" and a.home == home.kind and home.folk.size():
		var v: Dictionary = Words.VISIT[a.home]
		var f: Folk = home.folk[0]
		prop(f.position.x + .5, f.position.z + .8, v.act, func(p): unprop(p); ui.scene(f, v.who[1], v.lines, v.pick, func(k): if party.guest(): party.wish.rpc_id(1, "visit", a.home, k) else: S.picks[a.home] = k; advance()), {"in": 1, "scene": 1, "goal_in": 1, "y": 1.2})
func warm():
	P.hp = stat().hp
	P.mana = stat().mana
	fx.play("ember")
	ui.say("The cold goes out of your hands. For a moment the armour weighs nothing.", 5)
func go_out():
	fx.play("door")
	ui.fade_in(func(): leave_home())
func leave_home():
	if home == null:
		return
	for p in props.duplicate():
		if p.o.has("in"):
			unprop(p)
	door_t = 1.2
	var h := home
	home = null
	sun.visible = true
	env.background_mode = Environment.BG_SKY
	env.ambient_light_sky_contribution = .3 if plain > 1 else .45
	P.position = Vector3(h.door.x, H(h.door.x, h.door.z), h.door.z)
	P.vel = Vector3.ZERO
	P.lock = null
	P.set_meta("ok", P.position)
	P.yaw = h.out
	P.a.rotation.y = P.yaw
	P.reset_physics_interpolation()
	cam_yaw = h.out
	cam_pitch = .16
	focus.position = P.position + Vector3.UP * 1.6
	pc.teleport_position()
	h.queue_free()
func near_home() -> Dictionary:
	var b := {}
	var bd := 2.1
	for p in props:
		if p.label != null and p.o.has("in"):
			var d := Vector2(p.pos.x - P.position.x, p.pos.z - P.position.z).length() - (.6 if p.o.has("scene") else 0.)
			if d < minf(bd, 1.7):
				bd = d
				b = {"label": p.label, "go": p.use.bind(p)}
	for f in home.folk:
		var d: float = f.position.distance_to(P.position)
		if d < bd and not f.has_meta("scene"):
			bd = d
			if f.has_meta("host"):
				b = {"label": "Talk to " + D.TALK[f.id].name, "go": ui.talk.bind(f.id)}
			else:
				b = {"label": "Talk to " + f.soul[1].get_slice(" ", 0) if f.soul[1] in S.known else "Greet", "go": ui.meet.bind(f)}
	return b
## The ring in the square opens once it has been mended.
func ring_open():
	if S.step > at("prologue_4") and not props.any(func(p): return p.o.has("veil")):
		prop(0, 6.4, "Step into the Veil", func(_p): ui.screen("veil"), {"fix": 1, "veil": 1, "mark": false})
## After the end: the story again, with everything you own, and a world that hits harder.
## A line of sparks along the ground, toward the mark.
func way(dt: float):
	if pin.has("ally"): # a friend, who walks on
		var w = party.allies.get(pin.ally)
		if w == null:
			pin = {}
		elif w.out != Vector3.INF:
			pin.p = w.out
	if not pin.is_empty() and Vector2(pin.p.x - P.position.x, pin.p.z - P.position.z).length() < 7:
		pin = {}
		way_t = 0.
	if way_t <= 0:
		return
	way_t -= dt
	var g := goals()
	if g.is_empty():
		return
	way_k += dt * 14
	if way_k > 20:
		way_k = 1.5
	var v := Vector2(g[0].x - P.position.x, g[0].z - P.position.z)
	if way_k > v.length():
		return
	v = v.normalized()
	for s in 2:
		var x := P.position.x + v.x * (way_k + s * .15)
		var z := P.position.z + v.y * (way_k + s * .15)
		fx.burst(Vector3(x, H(x, z) + .25, z), 2, "#ffc45a", .25, .5, .11, 1.3, -.4)
func again():
	var s := FRESH.duplicate(true)
	for k in ["level", "xp", "gold", "dia", "sp", "tree", "wear", "bag", "stash", "marks", "guards", "seals", "off", "role", "sur", "ore", "pots", "dye", "weapon", "armour", "charms", "worn", "trails", "trail", "coats", "coat", "relics", "found", "lit", "deeds", "fish", "count", "known", "day", "veil", "temper", "exile", "diff", "hides", "craft", "trophies", "legend", "spoil", "ground", "tips"]: # not the last waystone
		s[k] = S[k]
	for k in ["stair", "stair_t"]:
		if S.has(k):
			s[k] = S[k]
	s.exile = int(S.exile) + 1
	s.seeded = true
	var near_ := 0 # he starts at home, and wakes up at the stone there
	for i in data.shrines.size():
		if Vector2(data.shrines[i][0], data.shrines[i][1]).length() < Vector2(data.shrines[near_][0], data.shrines[near_][1]).length():
			near_ = i
	s.altar = near_
	s.worn = s.worn.slice(0, 2)
	for x in sockets:
		x.material_override = Boss.glow("#1a1a1e", 1)
	begin(s)
	save()
func clear_way(a: Vector3, b: Vector3) -> bool:
	var r := PhysicsRayQueryParameters3D.create(a * Vector3(1, 0, 1) + Vector3(0, H(a.x, a.z) + 1, 0), b * Vector3(1, 0, 1) + Vector3(0, H(b.x, b.z) + 1, 0), 2)
	return get_world_3d().direct_space_state.intersect_ray(r).is_empty()
func film_opening():
	Film.run(Tale.opening(), func(): music(); ui.toast("Into the Exiled Realms", "Hearthcross, at dawn", 4.5))
func call_horse():
	if P.mounted:
		P.unride()
	elif not S.horse or boss or mini or deep or home or Vector2(P.position.x, P.position.z).distance_to(AR) < 34:
		ui.say("Bramble won’t come here.", 2)
	elif not horse.coming:
		horse.call_in()
## The traveller follows whoever spoke to him.
func lead_on(who: Node3D = null):
	escort = folk.traveler
	escort.follow = true
	escort.after = who
	escort.ambush = false
	party.tell("Lead the traveller to the gate.", 3)
func guest_steps(_dt: float):
	if home:
		return
	var z := 1 + Lands.now() if Lands.now() else 1 if forest(P.position.z) > .5 else 0
	if z != zone and boss == null and mini == null:
		zone = z
		music()
	if mini and (not is_instance_valid(mini) or mini.hp <= 0):
		mini = null
	if legend and (not is_instance_valid(legend) or legend.hp <= 0):
		legend = null
func steps(dt: float):
	var a := q()
	var free := state == "play" and deep == null and boss == null # the host can be called to a fight
	if a.kind == "roster" and free and home == null:
		ros += dt
		if ros > 2.6:
			ros = 0
			ui.screen("roster")
			return
	if not fight.is_empty() and not foes().any(func(f): return f.summoned and f.hp > 0):
		fight.t += dt
		if fight.t > 1.2:
			fight.t = 0
			fight.w += 1
			var gate: bool = fight.gate
			if fight.w < fight.waves.size():
				party.tell(("More of them, on the bridge!" if fight.get("west") else "More of them, at the gate!") if gate else "More of them, from the trees!", 2.5)
				wave()
			elif gate:
				var l_ := int(fight.get("land", 0))
				fight = {}
				raid_done(l_)
			else:
				fight = {}
				party.tell("The road is safe.", 3)
				advance()
				roam()
				music()
	if a.kind == "raid" and not S.hold and fight.is_empty() and mini == null and free and party.eyes().any(func(v): return Lands.of(v.x) == 0 and in_town(v) and v.z > -34) and P.dead <= 0:
		raid_t += dt
		if raid_t > 2.5:
			raid_t = -8
			start_raid(0)
	if a.kind == "mini" and mini == null and free and P.dead <= 0 and not (("mini:" + a.mini) in S.ledger) and party.reach(a.at[0], a.at[1]) < 15:
		if escort:
			escort = null
		meet_mini(a.mini, Vector2(a.at[0], a.at[1]), 0., int(a.level))
	for p in props.duplicate():
		if p.mk:
			p.mk.rotation.y += dt * 1.6
		if p.o.has("near") and fight.is_empty() and party.reach(p.pos.x, p.pos.z) < p.o.near:
			unprop(p)
			fight = {"w": 0, "t": 0., "gate": false, "at": Vector2(a.at[0], a.at[1]), "lv": a.level, "waves": a.waves}
			if home == null:
				P.unride()
			party.tell("Raiders! Protect the cart.", 3)
			wave()
			music()
	if escort:
		if not escort.ambush and escort.position.z < -170.5:
			escort.ambush = true
			party.tell("Traveller: “They’re here! Behind you!”", 3)
			for x in [[-5, "revenant"], [5, "revenant"], [0, "wisp"]]:
				spawn(x[1], escort.position.x + x[0] * 1.6, escort.position.z + 11, foe_level(10), true)
		if Vector2(escort.position.x - 0, escort.position.z + 178).length() < 5 and not foes().any(func(f): return f.awake and f.hp > 0 and f.position.distance_to(escort.position) < 60):
			escort.follow = false
			escort = null
			party.tell("Traveller: “The gate. Whatever is in there, it knew my mother’s name.”", 5)
			advance()
	if home or deep or state == "film":
		return
	var z := 1 + Lands.now() if Lands.now() else 1 if forest(P.position.z) > .5 else 0
	if z != zone and boss == null and mini == null and fight.is_empty():
		if zone >= 0:
			ui.toast(Lands.NAME[z - 1], "Recommended level %d and up" % Lands.LEVEL[z - 1], 4.) if z > Lands.STORY else ui.toast(["Open Grassland", "Haunted Forest", "Cherry Blossom Valley", "Lava Caldera", "Crystal Underworld", "Sunscorched Desert", "Blackwater Swamp", "Frost Peaks", "Cursed Wasteland", "Sovereign’s Exile"][z], ["", "Recommended level 8 and up", "Recommended level 16 and up", "Recommended level 25 and up", "Recommended level 32 and up", "Recommended level 38 and up", "Recommended level 45 and up", "Recommended level 52 and up", "Recommended level 59 and up", "Recommended level 66 and up"][z])
	if z != zone and boss == null and fight.is_empty():
		zone = z
		music()
		save()
func nearest() -> Dictionary:
	var b := {}
	if deep or P.swim or P.climb.size():
		return b
	if home:
		return near_home()
	var bd := 2.7
	for f in folk.values():
		if not f.hide and not f.follow:
			var d: float = f.position.distance_to(P.position)
			if d < bd:
				bd = d
				b = {"label": "Talk to " + D.TALK[f.id].name, "go": ui.talk.bind(f.id)}
	if P.mounted:
		return {"label": "Get off", "go": P.unride} if P.speed < 1.5 and b.is_empty() else {}
	for p in props:
		if p.label != null:
			var d := Vector2(p.pos.x - P.position.x, p.pos.z - P.position.z).length() + (.9 if p.o.has("door") else 0.) # a door also opens by itself: people and quests come first
			if d < bd:
				bd = d
				b = {"label": p.label, "go": p.use.bind(p) if not (party.guest() and (p.o.has("q") or p.o.has("sq")) and not p.o.has("mine")) else (func(): ui.say("Your friend opens the gate when everyone is ready.", 3); party.wish.rpc_id(1, "gate", "", 0) if q().kind == "boss" and p.o.has("q") else quests.touch.bind(p).call() if p.o.has("sq") else party.ask.rpc_id(1, p.pos))}
	if b.is_empty() and S.horse and not horse.coming and horse.visible and horse.position.distance_to(P.position) < 2.6 and boss == null and mini == null:
		b = {"label": "Ride Bramble", "go": func(): P.ride(horse)}
	if b.is_empty():
		for f in life.folk:
			var d: float = f.position.distance_to(P.position)
			if f.soul.size() and f.a.visible and not f.inside and d < bd - .3 and not life.alarm:
				bd = d + .3
				b = {"label": "Talk to " + f.soul[1].get_slice(" ", 0) if f.soul[1] in S.known else "Greet", "go": ui.meet.bind(f)}
	if b.is_empty() and boss == null and mini == null and not P.swim and wet(P.position.x, P.position.z) < .35:
		var q := P.position + Vector3(sin(P.yaw), 0, cos(P.yaw)) * 2.6
		if wet(q.x, q.z) > .35 and P.speed < 2.:
			b = {"label": "Fish", "go": ui.fish_start.bind(func(_f): pass)}
	if boss and boss.phase >= 2 and not boss.over:
		for g in boss.graves:
			if g.visible and Vector2(g.position.x - P.position.x, g.position.z - P.position.z).length() < 2.9:
				b = {"label": boss.grave_word(), "go": boss.cleanse.bind(g) if not party.guest() else func(): party.cleanse.rpc_id(1, boss.graves.find(g))}
	return b
func goals() -> Array:
	if deep:
		return []
	if home:
		for p in props:
			if p.o.has("goal_in"):
				return [p.pos]
		return []
	if not pin.is_empty() and fight.is_empty():
		return gate_way([pin.p])
	if S.track != "main" and quests.on(S.track) and fight.is_empty():
		return gate_way([quests.target(S.track)])
	return story_goals()
func story_goals() -> Array:
	var a := q()
	var c := []
	if a.kind == "talk":
		for w in a.who:
			if not w in S.prog:
				c.append(folk[w].position if folk.has(w) else (Caldera.GATE if Ember.TALK.has(w) else Underworld.GATE if Deep.TALK.has(w) else Desert.GATE if Sand.TALK.has(w) else Swamp.GATE if Marsh.TALK.has(w) else Frost.GATE if Winter.TALK.has(w) else Waste.GATE if Ash.TALK.has(w) else Exile.GATE if Last.TALK.has(w) else Lands.GATE[Lands.teller(w).N] if Lands.teller(w) else Valley.GATE))
	if a.kind == "arm":
		c.append(folk.bram.position)
	if a.kind == "raid" and (mini or not S.hold): # while he waits at the gate, the mark is on him alone
		c.append(mini.position if mini else Vector3(-1, 0, -9))
	if S.job:
		var j := job(S.job.id)
		c.append(Vector3(j[6], 0, j[7]))
	if a.kind == "escort":
		c.append(Vector3(0, 0, -178) if escort else folk.traveler.position)
	for p in props:
		if p.o.has("q") and (p.label != null or p.o.has("near") or p.has("goal")):
			c.append(p.pos)
	if a.kind in ["hush", "street"]: # the mouth of the pass first, then the far end
		var h_: Array = a.at[1 if P.position.z < a.at[0][1] + 4. and absf(P.position.x - a.at[0][0]) < 14. else 0]
		c.append(Vector3(h_[0], 0, h_[1]))
	if a.kind == "bells" and Lands.ready_(Lands.X[2]): # Korr first: he knows the order
		var B: Array = a.at[mini(S.prog.size(), 2)]
		c = [Vector3(B[0] + 1, 0, B[1] + 1)] if S.seen.has("three bells") else [folk.korr.position]
	if not fight.is_empty():
		c.clear()
	if c.is_empty() and a.id.begins_with("ch0"): # the place is in a land that is not open yet
		var l := clampi(int(a.id.substr(2, 2)) - 1, 0, Lands.N - 1)
		if l and not Lands.ready_(Lands.X[l]):
			c.append(Lands.GATE[l])
	c.sort_custom(func(x, y): return x.distance_squared_to(P.position) < y.distance_squared_to(P.position))
	return gate_way(c)
func gate_way(c: Array) -> Array:
	# in the other land: the way there first
	if not c.is_empty() and Lands.of(c[0].x) != Lands.now():
		return [Lands.way(Lands.now(), Lands.of(c[0].x))]
	if Lands.now() == 2:
		return Caldera.way(c, P.position)
	if Lands.now() == 8:
		return Exile.route(c, P.position)
	if Lands.now():
		return c
	# the palisade is in the way: point at the gate first
	if not c.is_empty() and c[0].z < -42 and in_town(P.position) and absf(P.position.x + 8.95) + absf(P.position.z + 39.5) > 3:
		c.push_front(Vector3(-8.95, 0, -37.5 if absf(P.position.x + 8.95) > 1.6 else -43.))
	elif not c.is_empty() and in_town(c[0]) and P.position.z < -38.5 and absf(P.position.x) < 60 and absf(P.position.x + 8.95) + absf(P.position.z + 39.5) > 3:
		c.push_front(Vector3(-8.95, 0, -41.5 if absf(P.position.x + 8.95) > 1.6 else -36.))
	return c
## --- a conversation: both stop, turn to each other, and the camera steps in close ---
func converse(f: Folk):
	mate = f
	f.talking = true
	f.speaks = true
	f.chat = -1
	P.lock = null
	P.crouch = false
	P.move = {}
	state = "talk"
	var v := P.position - f.position
	v.y = 0
	v = v.normalized() if v.length() > .05 else Vector3(sin(f.yaw), 0, cos(f.yaw))
	var gap := 1.55
	var spot := f.position + v * gap
	var side := v.cross(Vector3.UP)
	shot = []
	for k in [1., -1., .55, -.55, .1]: # over whichever shoulder has room
		var c: Vector3 = spot + v * .42 + side * .98 * k
		if clear_way(f.position + v * .5, c + v * .3):
			shot = [c, side * k]
			break
	if shot.is_empty():
		shot = [spot + v * .1 + side * .5, side]
	cam_yaw = atan2(-v.x, -v.z)
	cam_pitch = .1
	turn = Vector2.ZERO
	cine.tween_resource.duration = .6
	frame_talk()
	if cine.priority != 30:
		cine.priority = 30
func frame_talk():
	var c: Vector3 = shot[0]
	var tall: float = 1.62 * mate.a.scale.y
	cine.position = Vector3(c.x, H(c.x, c.z) + lerpf(1.35, 1.72, clampf(mate.a.scale.y * 1.6 - .8, 0, 1)), c.z)
	cine.look_at(mate.position + Vector3.UP * (tall - .52) + shot[1] * .16)
func talk_step(dt: float):
	var v := mate.position - P.position
	v.y = 0
	var d := v.length()
	var w := atan2(v.x, v.z)
	P.vel = P.vel.lerp(Vector3.ZERO, minf(1, dt * 9))
	var go := clampf(d - 1.55, -1.3, 1.3) if absf(d - 1.55) > .12 else 0.
	P.position += (P.vel if P.vel.length() > .4 else v / maxf(d, .01) * go) * dt
	push_out(P, .42)
	P.position.y = H(P.position.x, P.position.z)
	P.yaw += angle_difference(P.yaw, w) * minf(1, dt * 8)
	P.a.rotation = Vector3(0, P.yaw, 0)
	P.a.position.y = 0
	P.speed = 0
	P.a.play("LightWalking" if absf(go) > .3 or P.vel.length() > .8 else "w_stand" if mate.speaks else "w_talk", .3, -1. if go < -.3 else 1.)
	frame_talk()
func end_talk():
	if mate:
		mate.talking = false
		mate.wait = 1.2
		mate = null
	if cine.priority != 0:
		cine.priority = 0
	state = "play"
## Which guardian is meant: the one of a rematch, or the one of the story.
func guardian() -> String:
	return Trials.again.k if Trials.again.get("k") in Lands.BOSS else q().get("boss", "morthael")
var god := "morthael"
func start_boss(filmed := false):
	if boss != null: # one at a time
		return
	leave_home()
	god = guardian()
	AR = Lands.HALL[Lands.who(god)]
	Lands.open(AR.x)
	if not filmed and not testing and not god in S.met:
		S.met.append(god)
		if party.host:
			party.boss_.rpc()
		P.position = Vector3(AR.x, H(AR.x, AR.y + 13), AR.y + 13)
		Film.run(Lands.grave(god), party.gather.bind(start_boss.bind(true)))
		return
	if not filmed and party.on and not testing:
		if party.host:
			party.boss_.rpc()
		party.gather(start_boss.bind(true))
		return
	if party.on and not filmed and testing and party.host:
		party.boss_.rpc()
	P.unride()
	for f in foes():
		f.gone()
	Foe.tokens = 0
	for p in props.duplicate():
		if p.o.has("q"):
			unprop(p)
	for s in shots:
		s.m.queue_free()
	shots = []
	P.position = Vector3(AR.x, H(AR.x, AR.y + 13), AR.y + 13)
	P.reset_physics_interpolation()
	P.yaw = PI
	party.rally(true)
	cam_yaw = PI
	cam_pitch = .05
	P.hp = stat().hp
	P.mana = stat().mana
	P.stam = 100
	P.pot = 0
	P.cd = [0., 0., 0., 0.]
	P.lock = null
	P.crouch = false
	P.speed = 0
	P.a.rotation.y = PI
	P.a.play(P.anim("HeavyIdle"))
	S.pots.health_small = maxi(5, S.pots.health_small)
	fx.sing("")
	cine.tween_resource.duration = .01
	state = "cine"
	Words.quiet_()
	boss = Vespera.new() if god == "vespera" else Bellkeeper.new() if god == "bellkeeper" else Nyx.new() if god == "nyx" else King.new() if god == "king" else Puppeteer.new() if god == "puppeteer" else Abaddon.new() if god == "abaddon" else Unborn.new() if god == "unborn" else Aurevon.new() if god == "aurevon" else Boss.new()
	boss.remote = party.guest()
	if god == "aurevon": # nobody stays behind
		party.fill(7)
		party.rally(true)
	add_child(boss)
	cine.priority = 30
	dark_to = .3
	focus.position = P.position + Vector3.UP * 2
	ui.play()
func end_cine():
	cine.priority = 0
	state = "play"
	pc.teleport_position()
func end_boss():
	boss.leave()
	boss = null
	dark_to = 0
	if cine.priority != 0:
		cine.priority = 0
	P.lock = null
	party.clear_foes()
func finish_boss():
	end_boss()
	if Trials.again.get("k") == god:
		go_to(Lands.DOOR[Lands.who(god)])
		Trials.won()
		return
	var bride: bool = god == "vespera"
	var r: Dictionary = {"xp": 2510., "gold": 1105., "diamonds": 2.} if bride else {"xp": 3070., "gold": 1385., "diamonds": 2.} if god == "bellkeeper" else {"xp": 3630., "gold": 1665., "diamonds": 2.} if god == "nyx" else {"xp": 4190., "gold": 1945., "diamonds": 2.} if god == "king" else {"xp": 4750., "gold": 2225., "diamonds": 2.} if god == "puppeteer" else {"xp": 5310., "gold": 2505., "diamonds": 2.} if god == "abaddon" else {"xp": 6150., "gold": 2925., "diamonds": 2.} if god == "unborn" else {"xp": 9000., "gold": 8888., "diamonds": 8.} if god == "aurevon" else D.BOSS.reward.duplicate()
	r.ore = 5 if bride else 7 if god == "bellkeeper" else 9 if god == "nyx" else 11 if god == "king" else 13 if god == "puppeteer" else 15 if god == "abaddon" else 17 if god == "unborn" else 24 if god == "aurevon" else 3
	var gem := Lands.GEM[Lands.who(god)] as String
	if gem != "" and not gem in S.gems:
		S.gems.append(gem)
	grant("boss:" + god, r)
	S.guards += 1
	for i in 2:
		spoils.put(Gear.make(mini(risen(Trials.READY[god].lv), 100), true), Vector3(AR.x, 0, AR.y))
	var was := at(Lands.STEP[Lands.who(god)])
	S.step = was + 1
	S.prog = []
	Chapters.tell(D.QUEST[was], was)
	if bride and not "bride" in S.charms:
		spoils.put("c:bride", Vector3(AR.x, 0, AR.y))
		S.time = 18.4 # the first evening in eleven years
	if god == "bellkeeper" and not "toll" in S.charms:
		spoils.put("c:toll", Vector3(AR.x, 0, AR.y))
	if god == "nyx" and not "thread" in S.charms:
		spoils.put("c:thread", Vector3(AR.x, 0, AR.y))
	if god == "king" and not "crown" in S.charms:
		spoils.put("c:crown", Vector3(AR.x, 0, AR.y))
	if god == "puppeteer" and not "strings" in S.charms:
		spoils.put("c:strings", Vector3(AR.x, 0, AR.y))
	if god == "abaddon" and not "abba" in S.charms:
		spoils.put("c:abba", Vector3(AR.x, 0, AR.y))
	if god == "unborn" and not "eightx" in S.charms:
		spoils.put("c:eightx", Vector3(AR.x, 0, AR.y))
	if god == "aurevon":
		S.seals = int(S.get("seals", 0)) + 8
		if not "ninthx" in S.charms:
			spoils.put("c:ninthx", Vector3(AR.x, 0, AR.y))
	if party.guest() and int(party.mine.get("step", -1)) == was:
		party.mine.step = S.step
		party.mine.prog = []
	P.inv = 1
	P.hp = stat().hp
	fx.play("gem")
	for i in S.gems.size():
		sockets[i].material_override = Boss.glow(Lands.GLOW[i % Lands.N], 3)
	save()
	music()
	if q().kind in ["gate", "home"]: # the empty places are right behind him
		setup()
	await get_tree().create_timer(.9).timeout
	if god == "aurevon" and not testing and not party.live(): # nobody cheers
		Film.run(Homeward.chair(), func(): music(); ui.screen("victory"))
		return
	ui.screen("victory")

## Play as somebody else from the eight. Level, gear and gold are shared.
func become(id: String):
	id = Heroes.ok(id)
	var part: float = P.hp / maxf(1., stat().hp)
	S.hero = id
	P.wearing = ""
	P.move = {}
	P.outfit()
	P.hp = stat().hp * part
	P.mana = minf(P.mana, stat().mana)
	P.cd = [0., 0., 0., 0.]
	party.recast()
	if not party.guest():
		for k in quests.live.keys(): # their own stories stop and go on with them
			if quests.all[k].has("hero"):
				quests.start(k)
	ui.portrait()
	fx.play("gem")
	fx.burst(P.position + Vector3.UP, 40, Heroes.ALL[id].c, 4, 1.2, .12, 1.)
	voice(null, Heroes.name_(), Heroes.ALL[id].line, false)
	save()
func gear():
	P.outfit()
	P.hp = minf(P.hp, stat().hp)
	fx.play("gem")
	fx.burst(P.position + Vector3.UP, 30, "#ffb36a", 3, 1, .1, .9)
	save()
func keep():
	if P and not S.is_empty():
		write_save(party.own() if party.guest() else S)
