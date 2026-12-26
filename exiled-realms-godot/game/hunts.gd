class_name Hunts extends Mini
## Legendary animals. One of each lives in the open land. They have their own attacks, a second half, and leave a hide nobody else has.
const LIST := {
	"goldhorn": {"x": 2.1, "n": "Goldhorn", "t": "The Stag of Two Suns", "model": "deer", "s": 1.45, "at": [88, 58], "lv": 5, "hp": 1000, "per": 90, "dmg": 48, "pd": 6, "sp": 6.2, "tint": [1.9, 1.35, .55], "c": "#ffc84a", "hide": "Goldhorn’s hide", "charm": "goldhorn", "fur": "deer", "when": "day", "tell": "Hunters saw a stag that shone like harvest corn, near the lake road. It only comes in daylight. It doesn’t run. It charges.", "moves": ["charge", "stamp", "kick", "spring"]},
	"greyjaw": {"n": "Greyjaw", "t": "The Winter Wolf", "model": "wolf2", "s": 1.75, "at": [-214, 72], "lv": 7, "hp": 1100, "per": 95, "dmg": 50, "pd": 6, "sp": 6., "tint": [1.7, 1.85, 2.2], "c": "#cfe2ff", "hide": "Greyjaw’s pelt", "charm": "greyjaw", "fur": "wolf", "when": "night", "pack": "wolf", "tell": "Wat’s twelfth sheep was a wolf. White, and tall as a door. It walks the western hills at night, and the other wolves make room.", "moves": ["pounce", "bite", "frost", "spring"]},
	"cinderback": {"x": 1.1, "y": 0.95, "n": "Cinderback", "t": "The Boar That Burned", "model": "boar", "s": 1.8, "at": [292, -34], "lv": 8, "hp": 1500, "per": 120, "dmg": 60, "pd": 7, "sp": 5., "tint": [1.1, .45, .28], "c": "#ff7a3a", "hide": "Cinderback’s hide", "charm": "cinderback", "fur": "boar", "when": "", "tell": "When Ashfield burned, one boar walked out of the fire and never went out. You can smell it before you see it.", "moves": ["charge", "slam", "embers"]},
	"drowned": {"x": 1.45, "y": 1.1, "n": "Old Tolly", "t": "The Drowned Hound", "model": "wolf", "s": 1.6, "at": [214, -128], "lv": 11, "hp": 1300, "per": 105, "dmg": 54, "pd": 6, "sp": 6.2, "tint": [.45, .95, 1.5], "c": "#6ad0ff", "hide": "The Drowned Hound’s collar-hide", "charm": "drowned", "fur": "wolf", "when": "night", "tell": "He guarded the street that went under the water. Nobody told him he could stop. He barks at night, and bubbles come up.", "moves": ["pounce", "bite", "wave", "spring"]},
	"mossback": {"x": 0.62, "y": 0.9, "n": "Mossback", "t": "The Hill That Walks", "model": "boar", "s": 2.2, "at": [-300, -250], "lv": 13, "hp": 2000, "per": 135, "dmg": 66, "pd": 7, "sp": 4.2, "tint": [.55, 1., .45], "c": "#8fd06a", "hide": "Mossback’s hide", "charm": "mossback", "fur": "boar", "when": "", "tell": "The woodcutters set up camp on a green hill. In the morning the hill got up. They’re very annoyed about the tents.", "moves": ["slam", "charge", "roots"]},
	"palehart": {"x": 0.72, "y": 0.85, "n": "The Pale Hart", "t": "Moonlight on Four Legs", "model": "deer", "s": 1.6, "at": [36, -372], "lv": 14, "hp": 1500, "per": 115, "dmg": 60, "pd": 7, "sp": 7., "tint": [2.1, 2.3, 2.6], "c": "#e6f2ff", "hide": "The Pale Hart’s hide", "charm": "palehart", "fur": "deer", "when": "night", "tell": "It drinks from the Moon Pool when the moon is up. Old hunters say you should bow first. It won’t help, but it’s polite.", "moves": ["charge", "stars", "stamp", "spring"]},
	"nightmother": {"x": 0.62, "y": 0.78, "n": "The Night Mother", "t": "Queen of Every Wolf", "model": "wolf2", "s": 2.1, "at": [286, -404], "lv": 16, "hp": 1900, "per": 130, "dmg": 66, "pd": 7, "sp": 6.4, "tint": [.32, .24, .42], "c": "#b06aff", "hide": "The Night Mother’s pelt", "charm": "nightmother", "fur": "wolf", "when": "night", "pack": "wolf", "tell": "Every wolf in the Realms answers one voice. It comes from past the Fog Beacon. When it stops howling, start running.", "moves": ["pounce", "bite", "roots", "stars", "spring"]}}
## The rare one that walks alone at night. Not an animal, and not in the book.
const WRIGHT := {"man": 1, "x": 1.35, "y": 1.1, "n": "The Gravewright", "t": "He Dug Them All", "model": "z4", "s": 1.3, "at": [0, 0], "lv": 9, "hp": 1500, "per": 130, "dmg": 62, "pd": 7, "sp": 3.4, "tint": [1., 1., 1.], "c": "#c07aff", "fur": "z4", "idle": "HurtIdle", "walk": "HeavyWalking", "run": "HeavyRunning", "pack": "z1", "moves": ["bite", "slam", "roots", "stars"]}
const MAN := {"ready": ["HeavyCharge", 0., .8], "hit": ["HeavyRelease", .25, 1.2]}
const B := {"ready": ["low", 0., 1.], "hit": ["bite", 0., 1.]}
const MOVES := {
	"bite": {"k": "fan", "max": 4., "r": 3.8, "w": 1.0, "wind": .75, "rec": .6},
	"kick": {"k": "fan", "max": 3.8, "r": 3.6, "w": 3.1, "wind": .95, "rec": .75},
	"pounce": {"k": "dash", "min": 3.5, "max": 11., "r": 9.5, "w": .14, "wind": .85, "rec": .7, "m": 1.15},
	"charge": {"k": "dash", "min": 4., "max": 15., "r": 13., "w": .13, "wind": 1.05, "rec": .95, "m": 1.3},
	"stamp": {"k": "ring", "max": 5., "r": 4.2, "wind": 1.0, "rec": .85},
	"slam": {"k": "ring", "max": 6., "r": 5.2, "wind": 1.2, "rec": 1.1, "m": 1.25},
	"spring": {"k": "leap", "min": 4., "max": 13., "r": 3.2, "wind": .6, "rec": .8, "m": 1.15},
	"frost": {"k": "toll", "max": 15., "r": 2.2, "wind": 1.15, "rec": .8, "snd": "whisper", "c": "#bfe4ff", "m": .9},
	"wave": {"k": "toll", "max": 15., "r": 2.3, "wind": 1.15, "rec": .8, "snd": "whisper", "c": "#5ac8ff", "m": .9},
	"embers": {"k": "toll", "max": 15., "r": 2.3, "wind": 1.15, "rec": .8, "snd": "ember", "c": "#ff7a2a"},
	"stars": {"k": "toll", "max": 16., "r": 2., "wind": 1.0, "rec": .7, "snd": "gem", "c": "#e0d0ff"},
	"roots": {"k": "roots", "min": 3., "max": 15., "r": 15., "w": .06, "wind": 1.15, "rec": .9}}
var id := ""
static func due(k: String) -> bool: # is it out there now?
	var q: Dictionary = LIST[k]
	var night: bool = Game.life.n > .5
	return Game.S.level >= q.lv - 4 and int(Game.S.day) >= int(Game.S.legend.get(k, 0)) and (q.when == "" or (q.when == "night") == night)
func from_list(k: String) -> Hunts:
	var q: Dictionary = LIST[k] if LIST.has(k) else WRIGHT
	id = k
	type = q.fur
	level = Game.rival(q.lv)
	grit = Game.grit(level)
	c = {"hp": q.hp, "per": q.per, "dmg": q.dmg * q.get("y", 1.3) * (1. + .2 * grit), "pd": q.pd, "sp": q.sp, "reach": 2.2 * q.s, "wind": 1., "h": (1.85 if q.has("man") else 1.35) * q.s, "s": q.s, "beast": not q.has("man"), "legend": true, "name": q.n, "title": q.t, "model": q.model, "tint": Color(q.tint[0], q.tint[1], q.tint[2]), "idle": q.get("idle", "idle"), "walk": q.get("walk", "walk"), "run": q.get("run", "run"), "ready": B.ready, "hit": B.hit, "gold": 40 * q.lv, "xp": 90 * q.lv, "moves": q.moves.map(func(m): return MOVES[m].merged(MAN if q.has("man") else B))}
	position = Vector3(q.at[0], Game.H(q.at[0], q.at[1]), q.at[1])
	home = position
	yaw = randf() * TAU
	hp = roundf((c.hp + c.per * level) * q.get("x", 2.4) * (1.05 + .45 * grit) * (1. + .35 * int(Game.S.get("exile", 0))) * Game.I.party.tough())
	top = hp
	def = 14 + 2 * level
	h = c.h
	r = .42 * q.s
	cool = 1.
	return self
func _ready():
	super()
	var l := OmniLight3D.new()
	l.light_color = Color(info().c)
	l.light_energy = 1.8
	l.omni_range = 6.
	l.position.y = h * .8
	add_child(l)
func on_hit(s: int):
	if not remote:
		awake = true
	super(s)
func info() -> Dictionary:
	return LIST.get(id, WRIGHT)
func turn_half():
	Game.ui.say("%s will not lie down. Not yet." % c.name, 3.5)
	Game.fx.play("howl" if type == "wolf" else "growl")
	Game.fx.burst(position + Vector3.UP, 50, info().c, 6, 1.6, .16, 1.)
	if info().has("pack"):
		for i in 2:
			var a := yaw + 2. + i * 2.2
			Game.I.spawn(info().pack, position.x + sin(a) * 6, position.z + cos(a) * 6, Game.I.foe_level(level - 2), true)
func tick(dt: float):
	super(dt)
	if a.visible and hp > 0 and randf() < dt * 9:
		Game.fx.burst(position + Vector3(randf_range(-.6, .6), h * randf_range(.3, 1.), randf_range(-.6, .6)), 1, info().c, .5, 1.3, .09, 1.1, -.6)
func in_stagger():
	act("Hurt1", .1, 1., 0, true)
func worth() -> int:
	return c.xp
## What each hero earns, by the damage they did.
func prizes() -> Dictionary:
	if id == "wright":
		return Spoils.share(dealt, {"g": 260, "moon": 3, "o": 4, "p": 2})
	return Spoils.share(dealt, {"g": roundi(c.gold * 2 * Game.boon("gold")), info().fur: 6, "moon": 2, "o": 5, "p": 3})
func in_dead():
	free_token()
	Game.fx.drop(dec)
	t = 0
	collision_mask = 0
	remove_from_group("foe")
	act("Die1")
	Game.fx.play("die")
	Game.I.stop = .25
	var S := Game.S
	if id == "wright":
		Game.I.add_xp(c.xp)
		Deeds.add("wright")
		Game.I.killed(self)
		for w in prizes().get(Game.ME, []):
			Game.I.spoils.put(w, position)
		Game.ui.toast(c.name, "Beaten. Moonsteel lies where he fell.", 4.5)
		Game.I.legend = null
		Game.I.save()
		return
	var q: Dictionary = LIST[id]
	var first: bool = not id in S.trophies and not q.charm in S.charms
	S.legend[id] = int(S.day) + 3
	Deeds.add("legend_" + id)
	Game.I.add_xp(c.xp)
	Game.I.killed(self)
	var W := Game.I.spoils
	if first:
		W.put("l:" + id, position)
	for w in prizes().get(Game.ME, []):
		W.put(w, position)
	S.dia += 1
	for f in Game.I.foes():
		if f != self and f.summoned and f.position.distance_to(position) < 40:
			f.die()
	Game.ui.toast(c.name, "Beaten, and one blue diamond. It will be back in three days." if not first else "A legend is beaten. Pick up its hide.", 4.5)
	Game.I.legend = null
	Game.I.save()
func do_dead(dt: float):
	t += dt
	if t > 3.:
		a.position.y -= dt * .7
	if t > 5.:
		queue_free()
