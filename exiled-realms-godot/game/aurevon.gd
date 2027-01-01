class_name Aurevon extends Boss
## Aurevon, the Architect of Exile. All eight heroes stand against him, people or phone.
## 1: his broken windows sweep the floor, lane by lane. 2: the echoes of the eight guardians, two at a time; every hero has a moment. 3: he breaks time, and eight platforms
## must be held at once. 4: he sends the others away, one by one, and you are alone; then the people call them back. The last blow needs all eight.
const GOLD_ := "#ffc050"
const HIT := 1750.
const SIZE := 2.7
const SHARE := .40 # how much of a companion's blow counts here
const BACK := 17.5 # how far behind the middle of the terrace he stands
const PAIRS := [["morthael", "vespera"], ["bellkeeper", "nyx"], ["king", "puppeteer"], ["abaddon", "unborn"]]
const KNOWS := {"morthael": "kael", "vespera": "celestia", "bellkeeper": "ragnar", "nyx": "lyra", "king": "ravenna", "puppeteer": "draven", "abaddon": "seraphina", "unborn": "azrael"} # who knows that realm best
const HUE_ := {"morthael": "#7dff9a", "vespera": "#ff9ac0", "bellkeeper": "#ffb84a", "nyx": "#b080ff", "king": "#6aa0ff", "puppeteer": "#ff5060", "abaddon": "#a8e0ff", "unborn": "#a890ff"}
const BIG := {"morthael": 1.15, "vespera": 1.7, "bellkeeper": 2.1, "nyx": 1.05, "king": 2.1, "puppeteer": 1.9, "abaddon": 1.35, "unborn": 1.15}
const SAY_ := {"kael": "Morthael. You may rest. I will hold their names for you.", "celestia": "Vespera, the doors are open. Look! He’s waiting for you!", "ragnar": "That’s enough ringing, big man. Everybody’s out! I counted!",
	"lyra": "Nyssa! You can let go of the rope! I’ve got them all!", "ravenna": "Idris Amar. That is your name. I have it here. Idris Amar.", "draven": "House lights up, Auberon. Everybody’s going home. Me too.",
	"seraphina": "Shh. Shh, now. They are all right. All eleven of them.", "azrael": "Arms, Ann! Like this! You put them round, and you do not let go first!"}
const CALLS := [["Rowan", "KAEL! There’s soup on! There’s soup on for EIGHT!"], ["Maeve", "Celestia! Seraphina! We’ve put the chairs out!"], ["Brann", "RAGNAR! You owe me a DRINK!"], ["Orin", "Lyra! Azrael! This way! Follow the light!"], ["Nadira", "Ravenna! I have written it DOWN! I have written ALL of you down!"], ["Mirela", "DRAVEN! Get OUT of that doorway and come IN!"], ["Eirik", "You can SHOUT now! Everybody SHOUT!"], ["Sister Elara", "We do not let go first! Do you hear me? WE DO NOT LET GO FIRST!"]]
## What is left of a guardian in his memory. Strike it until it can go.
class Ghost extends Boss.Seal:
	var kind := ""
	var a: Actor
	var cool := 2.6
	var tm := 0.
	var most := 1.
	var st := {"ph": 0., "g": 0.}
	var yaw := 0.
	var fl := 0.
	var bow := 0.
	func _ready():
		add_to_group("seal")
		h = 3.2
		r = 1.1
		a = Actor.new(kind, Color.WHITE, false)
		a.scale = Vector3.ONE * Aurevon.BIG[kind]
		add_child(a)
		var c := Color(Aurevon.HUE_[kind])
		for q in a.mats:
			q.set_shader_parameter("tint", Color(.30 + c.r * .9, .30 + c.g * .9, .30 + c.b * .9))
			q.set_shader_parameter("edge", Vector4(c.r, c.g, c.b, 1.6))
		if a.ap:
			a.play("HeavyIdle" if kind == "bellkeeper" else "w_stand", 0)
		var l := OmniLight3D.new()
		l.light_color = c
		l.light_energy = 3.5
		l.omni_range = 8.
		l.position = Vector3(0, 2.6, 1.6)
		add_child(l)
		gem = MeshInstance3D.new()
		add_child(gem)
	func tick(dt: float):
		tm += dt
		fl = maxf(0., fl - dt * 5.)
		bow = lerpf(bow, 0., 1. - exp(-3. * dt))
		a.flash(.10 + .06 * sin(tm * 5.) + fl * .5)
		var v: Vector3 = Vector3(Game.AR.x, 0, Game.AR.y) - position
		yaw = lerp_angle(yaw, atan2(v.x, v.z), minf(1., dt * 2.))
		a.rotation.y = yaw
		match kind: # each of them stands the way it always stood
			"morthael": a.pose({"chest": [.10 + .04 * sin(tm * 1.1) + bow * .5, .06 * sin(tm * .6), 0], "head": [.24, .16 * sin(tm * .5), 0], "uaL": [-.45 - bow, 0, .3], "uaR": [-.35 - bow, 0, -.3], "faL": [-.4, 0, 0], "faR": [-.3, 0, 0]}, 1. - exp(-6. * dt))
			"nyx": Spider.legs(a, st, 0., dt, .1 + .3 * bow, bow)
			"abaddon": Abaddon.stand_(a, st, 0., dt, .3, .2 + .4 * bow, bow, .2, 0.)
			"puppeteer": Puppeteer.hold_(a, tm, .5 + .5 * bow, bow, .2 * bow)
			"unborn":
				Unborn.pose(a, bow, .2, dt, {})
				a.position.y = 3.0 + .2 * sin(tm)
	func on_hit(_s):
		fl = 1.
		if randf() < .4:
			Game.fx.play("gem", 1.4)
	func gone(loud := true):
		if is_queued_for_deletion():
			return
		remove_from_group("seal")
		b.seals.erase(self)
		if loud:
			Game.fx.burst(position + Vector3.UP * 2., 90, Aurevon.HUE_[kind], 5, 3., .2, 1.8, -1)
			Game.fx.play("ward", .9)
		queue_free()
	func die():
		gone()
		b.freed(self)
var wins := [] # his six broken windows
var fly := {} # window -> {"a": from, "b": to, "t": seconds, "T": seconds}
var halo: MeshInstance3D
var pair := -1
var calm := 0. # a breath between two pairs
var moment := {} # hero -> seconds until their moment
var held := [0., 0., 0., 0., 0., 0., 0., 0.] # the eight platforms, 0 to 1
var cols := [] # their columns of light
var mine_ := false # the player has held one platform
var fract := 0. # seconds left while time is broken
var breaks := 0 # how often they held it together
var rest_ := 5. # seconds until the next time
var alone := 0. # seconds that the hero is by himself
var sent := false # the others are gone
var called := 0
var spots := [] # where the eclipse does not reach
var last_ := false # he is open, and only all eight together can end it
var last_t := 0.
var open_t := 9.
var raise_ := 0.
var slam_ := 0.
var lean := 0.
var high := 12.
var side_ := 1.
var by_them := 0. # for the tests: how much the companions did
var log_ := {}
func _ready():
	add_to_group("boss")
	a = Actor.new("aurevon", Color(1.05, 1.03, 1.05))
	a.scale = Vector3.ONE * SIZE
	add_child(a)
	h = 6.
	r = 5.2
	def = 96.
	lv = int(Trials.again.get("lv", Game.met(70, 8)))
	hard = (1. + .03 * (lv - 70)) * Trials.HARD.aurevon * Gear.par_hit(lv)
	var n: int = Game.I.party.friends().size()
	top = float(2500 + 230 * lv) * 13.5 * Trials.HARD.aurevon * Trials.learned() * Gear.par_hp(lv) * (1. + .15 * int(Game.S.get("exile", 0))) * (1. + .7 * n)
	hp = top
	core = MeshInstance3D.new()
	core.visible = false
	add_child(core)
	halo = Waste.eclipse(6.4)
	add_child(halo)
	for i in 6:
		var m: MeshInstance3D = load("res://char/rosewin.scn").instantiate()
		m.scale = Vector3.ONE * [2.5, 2.6, 2.0, 2.5, 2.6, 2.0][i]
		m.lod_bias = 3.
		add_child(m)
		wins.append(m)
	for q in [["#ffd8a0", 7., 20., Vector3(0, 7.5, 7.)], ["#a8b4e0", 6., 17., Vector3(-7, 13., -4.)], ["#a8b4e0", 6., 17., Vector3(7, 13., -4.)]]:
		var l := OmniLight3D.new()
		l.light_color = Color(q[0])
		l.light_energy = q[1]
		l.omni_range = q[2]
		l.shadow_enabled = false
		l.position = q[3]
		add_child(l)
	var x: float = Game.AR.x
	var z: float = Game.AR.y - BACK
	position = Vector3(x, Game.H(x, Game.AR.y - 14.), z)
	t = 7.4
	if not remote and Trials.again.is_empty(): # a safe point after the second and the third part
		var safe := int(Game.S.count.get("safe9", 0))
		if safe >= 3:
			phase = safe - 1
			hp = top * [0., 0., 0., .50, .25][safe]
			breaks = 0
	Game.fx.play("whisper", .4)
	for p in Game.I.party.mates():
		p.away = false
		p.post = Vector3.INF
## Sealed: ordinary blows hardly reach him.
func sealed() -> bool:
	return phase == 2 and exposed <= 0. and not seals.is_empty() or fract > 0.
func on_hit(_s):
	fl_t = .1
## He may not fall below the end of the part that is not finished yet.
func least() -> float:
	return .75 if phase <= 1 else .50 if phase == 2 else (.25 if breaks < 2 else .2501) if phase == 3 else .02
func tell_(t_: String, sec := 4.):
	Game.I.party.tell(t_, sec)
func speak(t_: String):
	Game.I.voice(self, "Aurevon", t_)
## --- the end of him
func die():
	if over:
		return
	if not last_ and not remote: # he does not fall to one blow, whoever gives it
		hp = maxf(hp, top * least())
		return
	over = true
	s = "dead"
	t = 0
	last_ = false
	Game.P.lock = null
	Game.P.inv = 12
	for f in Game.I.foes():
		f.die()
	for o in seals.duplicate():
		o.gone()
	columns(false)
	clear_warn()
	later.clear()
	Game.fx.sing("")
	Game.fx.play("die")
	Game.I.stop = .6
	Game.I.shake(1.)
	Game.S.count.erase("safe9")
	for p in Game.I.party.mates():
		p.post = Vector3.INF
		p.away = false
	Game.I.voice(self, "Aurevon", "…It is so quiet. Is this what you all… Is it always this QUIET?", false)
## --- 2: the echoes
func ghost(i: int) -> Ghost:
	var o := Ghost.new()
	o.b = self
	o.i = i
	o.kind = PAIRS[pair][i]
	o.most = 85. + 16. * Game.I.party.friends().size()
	o.hp = o.most
	o.cool = 2.4 + 1.8 * i
	var x: float = Game.AR.x + (-8.5 if i == 0 else 8.5)
	var z: float = Game.AR.y - 5.5
	o.position = Vector3(x, Game.H(x, z), z)
	Game.I.add_child(o)
	seals.append(o)
	Game.fx.burst(o.position + Vector3.UP * 2., 70, HUE_[o.kind], 6, 2.2, .2, 1.4, 1)
	return o
func next_pair(n: int):
	for o in seals.duplicate():
		o.gone(false)
	pair = n
	ghost(0)
	ghost(1)
	Game.fx.play("bell", .5)
	Game.I.shake(.5)
	Game.ui.toast(["The forest and the valley", "The caldera and the caves", "The desert and the swamp", "The mountain and the ash"][n], "Echoes of the Forsaken", 3.)
	if remote:
		return
	moment = {}
	for i in 2:
		moment[KNOWS[PAIRS[pair][i]]] = 4.5 + 5. * i
	if Heroes.mine() in moment:
		tell_("This one knows you, %s. Your blows on it count three times, and your special attacks are ready." % Heroes.name_(), 6)
		Game.P.cd = [0., 0., 0., 0.]
		Game.P.mana = Game.stat().mana
## An echo has let go. It goes back to him as light, and that hurts.
func freed(_o):
	if over or remote:
		return
	hp = maxf(top * least(), hp - top * .022)
	Game.fx.burst(position + Vector3.UP * 10., 50, GOLD_, 7, 2., .22, 1.2, 1)
	if seals.is_empty():
		open_up(6.5, "They are free. He holds his chest. Strike him now!")
		calm = 1.
## The hero who knew that realm: a few words, and then everything.
func moments(dt: float):
	for k in moment.keys():
		moment[k] -= dt
		if moment[k] > 0.:
			continue
		moment.erase(k)
		var g: Ghost = null
		for o in seals:
			if KNOWS[o.kind] == k:
				g = o
		if g == null:
			continue
		var w = Game.P if Heroes.mine() == k else null
		for p in Game.I.party.allies.values():
			if p.hero == k:
				w = p
		Game.I.voice(w if w != Game.P else null, Heroes.name_(k), SAY_[k])
		if w is Mate and w.dead <= 0 and not w.away:
			w.foe = g
			w.position = Walls.push(g.position + Vector3(0, 0, 3.4), .42)
			w.yaw = PI
			w.inv = 2.
			w.swing(Heroes.skills(k)[3].id if k != "kael" else "heavy")
			var id_ := g.get_instance_id()
			later.append([.9, func():
				var g_ = instance_from_id(id_)
				if g_ and not g_.is_queued_for_deletion() and g_.hp > 0.:
					g_.hp -= g_.most * .30
					Game.fx.burst(g_.position + Vector3.UP * 2., 60, Heroes.ALL[k].c, 9, 2.2, .22, 1.1, 2)
					Game.fx.play("crit")
					Game.I.shake(.5)
					g_.on_hit(3)
					if g_.hp <= 0.:
						g_.die()])
## Each echo still knows one thing that it did.
func act(g: Ghost):
	var x0: float = g.position.x
	var z0: float = g.position.z
	var c: String = HUE_[g.kind]
	var W: float = Game.D.DIFF[Game.S.diff][1]
	var P: Vector3 = aim_().position
	var q := atan2(P.x - x0, P.z - z0)
	var D := HIT * hard * .62
	g.bow = 1.
	match g.kind:
		"morthael": # roots
			Game.fx.play("root")
			for i in 5:
				var y := q + (i - 2) * .40
				w(2, x0, z0, 21., y, 1.25 * W, .045, func(): Game.I.blow(2, x0, z0, 21., y, .045, D, Vector3(x0, 0, z0), true); if i == 0: Game.fx.play("slam"), c)
		"vespera": # the dance goes round, and there is only room close to her
			w(3, x0, z0, 10.5, 0, 1.5 * W, .36, func(): Game.fx.play("whisper"); Game.I.blow(3, x0, z0, 10.5, 0, .36, D, Vector3(x0, 0, z0), true), c)
		"bellkeeper": # two rings that run outwards
			Game.fx.play("bell", .6)
			for i in 3:
				var r0 := 3. + 4.2 * i
				later.append([i * .42, func(): w(3, x0, z0, r0 + 3., 0, 1.15 * W, r0 / (r0 + 3.), func(): Game.fx.play("slam", 1.2); Game.I.blow(3, x0, z0, r0 + 3., 0, r0 / (r0 + 3.), D, Vector3(x0, 0, z0), true), c)])
		"nyx": # she finds you, and then somebody else
			for i in 3:
				later.append([i * .5, func():
					var v: Vector3 = aim_().position
					w(0, v.x, v.z, 2.6, 0, 1.0 * W, 1., func(): Game.fx.play("crit", .6); Game.fx.burst(v + Vector3.UP * .4, 26, c, 7, 1.6, .2, .8, 4); Game.I.blow(0, v.x, v.z, 2.6, 0, 1., D * .9, v, true), c)])
		"king": # his army marches through, and leaves one road
			var free := randi() % 5
			for i in 5:
				if i == free:
					continue
				var z := Game.AR.y - 13. + 6.5 * i
				var x := Game.AR.x - 21.
				w(2, x, z, 42., PI / 2., 1.75 * W, .071, func(): Game.I.blow(2, x, z, 42., PI / 2., .071, D, Vector3(x, 0, z), true); if i == (free + 1) % 5: Game.fx.play("heavy", .6), c)
		"puppeteer": # a string for everybody
			Game.fx.play("whisper", 1.4)
			for p in there().slice(0, 5):
				var v: Vector3 = p.position
				var y := atan2(v.x - x0, v.z - z0)
				w(2, x0, z0, 20., y, 1.15 * W, .035, func(): Game.I.blow(2, x0, z0, 20., y, .035, D * .8, Vector3(x0, 0, z0), true), c)
		"abaddon": # he runs at what he hears
			Game.fx.play("roar", .7)
			w(2, x0, z0, 24., q, 1.2 * W, .085, func(): Game.fx.play("slam"); Game.I.shake(.5); Game.I.blow(2, x0, z0, 24., q, .085, D * 1.15, Vector3(x0, 0, z0), true), c)
		"unborn": # it pulls, because it does not know how else to hold you
			for i in 3:
				var v: Vector3 = aim_().position + (Vector3.ZERO if i == 0 else Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)))
				w(0, v.x, v.z, 3., 0, 1.5 * W, 1., func(): Game.fx.play("crit", .5); Game.I.blow(0, v.x, v.z, 3., 0, 1., D * .9, v, true), c)
## --- 3: the eight platforms
func anchor(i: int) -> Vector3:
	var q: Array = Exile.data.anchors[i]
	return Vector3(q[0], Game.H(q[0], q[1]), q[1])
## In the last picture they stand in a half circle in front of him.
func mark(i: int) -> Vector3:
	var w_ := (i - 3.5) * .30
	var x: float = Game.AR.x + sin(w_) * 10.5
	var z: float = Game.AR.y - BACK + 3.4 + cos(w_) * 9.6
	return Vector3(x, Game.H(x, z), z)
func columns(on: bool, marks := false):
	for n in cols:
		n.queue_free()
	cols = []
	if not on:
		return
	for i in 8:
		var m := Exile.column(Exile.HUES[i], 7., 1.1)
		var p := mark(i) if marks else anchor(i)
		Game.I.add_child(m)
		m.position = p + Vector3.UP * 3.6
		cols.append(m)
func crack():
	fract = 34.
	held = [0., 0., 0., 0., 0., 0., 0., 0.]
	mine_ = false
	columns(true)
	Game.fx.play("bell", .4)
	Game.fx.play("roar", .5)
	Game.I.shake(.9)
	Game.I.dark_to = .5
	speak("Then let there be no time at all.")
	Game.ui.toast("Time breaks", "Hold all eight platforms before the light goes out", 3.5)
	tell_("Stand on a platform until its light is full. Your friends take the others. One is left for you.", 6)
## Who stands where: the phone's heroes take their own places, and leave the nearest open one to the player.
func platforms(dt: float):
	var all := there()
	var mine := -1
	var bd := 1e9
	var mates := all.filter(func(p): return p is Mate and p.dead <= 0)
	for i in 8:
		if held[i] < 1. and not mine_: # he has held his own: the others take what is left
			var d: float = Vector2(Game.P.position.x - anchor(i).x, Game.P.position.z - anchor(i).z).length()
			if d < bd:
				bd = d
				mine = i
	var open_ := range(8).filter(func(i): return held[i] < 1. and i != mine)
	for p in mates: # nobody changes his mind on the way
		if p.post != Vector3.INF:
			var k := -1
			for i in open_:
				if anchor(i).distance_to(p.post) < 1.:
					k = i
			if k >= 0:
				open_.erase(k)
			else:
				p.post = Vector3.INF
	for p in mates:
		if p.post == Vector3.INF and open_.size():
			open_.sort_custom(func(x, y): return anchor(x).distance_to(p.position) < anchor(y).distance_to(p.position))
			p.post = anchor(open_[0])
			open_.remove_at(0)
	for i in 8:
		if held[i] >= 1.:
			continue
		var k := 0.
		for p in all:
			if p.dead <= 0 and Vector2(p.position.x - anchor(i).x, p.position.z - anchor(i).z).length() < 1.75:
				k = maxf(k, .17 if p is Mate else .42)
		held[i] = clampf(held[i] + (k if k > 0. else -.03) * dt, 0., 1.)
		if held[i] >= 1.:
			if i == mine:
				mine_ = true
			Game.fx.play("ward", .7 + .07 * i)
			Game.fx.burst(anchor(i) + Vector3.UP, 50, Exile.HUES[i], 5, 2.4, .18, 1.2, 0)
	fract -= dt
	if held.all(func(v): return v >= 1.):
		mend(true)
	elif fract <= 0.:
		mend(false)
func mend(good_: bool):
	fract = 0.
	columns(false)
	for p in Game.I.party.mates():
		p.post = Vector3.INF
	clear_warn()
	later.clear()
	Game.I.dark_to = .15
	if good_:
		breaks += 1
		rest_ = 11.
		hp = maxf(top * least(), hp - top * .05)
		open_up(8., "Eight lights at once. Time runs again, and he is open!")
	else:
		rest_ = 7.
		tell_("The light went out. Hold them all at the same time.", 5)
		Game.fx.play("slam", .4)
		Game.I.shake(1.)
		Game.I.blow(0, Game.AR.x, Game.AR.y, 30., 0, 1., HIT * hard * .8, Vector3(Game.AR.x, 0, Game.AR.y - 10), true)
		s = "move"
		cool = 1.6
## --- 4: alone, and then not
func send_away():
	sent = true
	alone = 0.
	called = 0
	var i := 0
	for p in Game.I.party.mates():
		if p.dead > 0:
			p.stand(.5)
		later.append([1.2 + 1.0 * i, lift.bind(p)])
		i += 1
	speak("You are only strong because of them. So. I shall keep them.")
func lift(p):
	if not is_instance_valid(p):
		return
	Game.fx.play("whisper", 1.2)
	Game.fx.burst(p.position + Vector3.UP, 60, Heroes.ALL[p.hero].c, 2.5, 4., .18, 1.8, -2)
	p.away = true
	p.move = {}
	p.post = Vector3.INF
func call_back():
	sent = false
	Game.fx.sing("title")
	Game.fx.play("ward", .5)
	Game.I.shake(.6)
	Game.I.dark_to = 0.
	var i := 0
	for p in Game.I.party.mates():
		p.away = false
		p.rally(true)
		var w_ := i * TAU / 7.
		p.position = Game.P.position + Vector3(sin(w_), 0, cos(w_)) * 2.4
		p.position.y = Game.H(p.position.x, p.position.z)
		p.inv = 3.
		Game.fx.burst(p.position + Vector3.UP, 50, Heroes.ALL[p.hero].c, 5, 2.4, .18, 1.4, 0)
		i += 1
	Game.P.hp = maxf(Game.P.hp, Game.stat().hp * .85)
	Game.P.mana = Game.stat().mana
	Game.P.cd = [0., 0., 0., 0.]
	Game.ui.toast("All of them came back", "He never asked if they wanted to stay", 4)
	open_t = 4.
## Everybody who is really on the terrace.
func there() -> Array:
	return Game.I.heroes().filter(func(p): return not (p is Mate and p.away))
func aim_() -> Node3D:
	var l := there().filter(func(p): return p.dead <= 0)
	return l.pick_random() if l.size() else Game.P
func open_up(sec: float, t_: String):
	if over:
		return
	exposed = sec
	s = "down"
	t = sec
	chain = 0
	later.clear()
	clear_warn()
	Game.fx.play("bell", .6)
	Game.I.shake(.4)
	tell_(t_, 3)
## --- every step
func tick(dt: float):
	if s != "intro" and not last_ and not (sent and alone > 24.):
		Words.chatter(self, "aurevon", dt)
	who_t -= dt
	if who_t <= 0 or not is_instance_valid(who) or (who is Mate and who.away):
		who_t = randf_range(2., 4.5)
		who = Game.P if randf() < .45 and Game.P.dead <= 0 else aim_()
	for q in later.duplicate():
		q[0] -= dt
		if q[0] <= 0:
			later.erase(q)
			if not over and s != "shift":
				q[1].call()
	var tm := Time.get_ticks_msec() * .001
	var W: float = Game.D.DIFF[Game.S.diff][1] * (1. if phase < 2 else .95) * (.9 if wrath else 1.) * (.88 if chain > 0 else 1.)
	var t0 := t
	t -= dt
	exposed = maxf(0, exposed - dt)
	fl_t = maxf(0, fl_t - dt)
	a.flash(fl_t * 3.)
	var up := .10
	var sl := 0.
	var le := .42 if exposed > 0. else 0.
	var hg := .15
	for g in seals:
		g.tick(dt)
	if not over and not last_ and not remote:
		hp = maxf(hp, top * least())
	if s == "intro":
		var q := 7.4 - t
		hg = lerpf(13., .15, ss(.4, 5., q))
		up = .10 + .9 * ss(4.6, 5.6, q) * (1. - ss(6.4, 7.4, q))
		if q > 4.8 and not said:
			said = true
			Game.ui.toast("Aurevon", "The Architect of Exile", 3.4)
			Game.I.voice(self, "Aurevon", "You defeated my guardians. Did you believe I would let you leave?", false)
			Game.fx.play("bell", .4)
			Game.I.shake(.7)
		if t <= 0:
			s = "move"
			cool = 1.6
			Game.I.end_cine()
			Game.fx.sing("aurevon")
			Game.P.lock = self
			if phase >= 2 and not remote: # from the safe point
				shift(phase + 1)
			else:
				phase = maxi(phase, 1)
				Game.ui.say("His windows sweep the floor, lane by lane. Stand in the dark lanes, and then change.", 5)
	elif s == "dead":
		fall_(-t, dt)
		up = .0
		le = .25 + .5 * ss(2., 6., -t)
		hg = .15
	elif last_:
		together(dt)
		le = .75
		up = .35
	else:
		if not remote:
			mind(dt, W)
		if s == "eclipse" and t0 > 0. and t <= 0.:
			eclipse_()
		match s:
			"panels", "rows", "clock":
				up = .55
			"palm":
				up = .1
				sl = clampf(1. - t / maxf(.01, T), 0., 1.)
			"rain", "seam":
				up = .8
			"eclipse":
				up = 1.
				hg = 1.4
			"shift":
				up = 1.
				hg = 1.
	raise_ = lerpf(raise_, up, 1. - exp(-3.5 * dt))
	slam_ = lerpf(slam_, sl, 1. - exp(-(16. if sl <= 0. else 5.) * dt))
	lean = lerpf(lean, le, 1. - exp(-3. * dt))
	high = lerpf(high, hg, 1. - exp(-2.4 * dt))
	body(dt, tm)
	for i in cols.size():
		var k: float = held[i] if fract > 0. else (1. if last_ else 0.)
		cols[i].scale = Vector3(1, .25 + .75 * k, 1)
		cols[i].position.y = (mark(i) if last_ else anchor(i)).y + 3.6 * (.25 + .75 * k)
		cols[i].material_override.set_shader_parameter("k", .35 + 1.3 * k)
## What he decides. Only the phone that opened the world thinks for him.
func mind(dt: float, W: float):
	var f := hp / top
	log_[phase] = log_.get(phase, 0.) + dt
	match phase:
		1:
			if f <= .7501 and s in ["move", "down"]:
				shift(2)
				return
		2:
			moments(dt)
			if seals.is_empty() and s == "move" and exposed <= 0.:
				calm -= dt
				if calm <= 0.:
					if pair >= 3:
						Game.S.count.safe9 = 3
						shift(3)
						return
					next_pair(pair + 1)
			for g in seals:
				g.cool -= dt
				if g.cool <= 0.:
					g.cool = randf_range(3.4, 4.6) * W
					act(g)
		3:
			if breaks >= 2 and f <= .2505 and fract <= 0. and s in ["move", "down"]:
				Game.S.count.safe9 = 4
				shift(4)
				return
			if fract > 0.:
				platforms(dt)
				if fract <= 0.:
					return
			elif s == "move" and exposed <= 0.:
				rest_ -= dt * (4. if f <= .2505 else 1.) # nothing left to do but this
				if rest_ <= 0.:
					crack()
		4:
			if sent:
				alone += dt
				if alone > 24. and called < CALLS.size() and alone > 24. + called * 1.5:
					var c: Array = CALLS[called]
					called += 1
					Game.I.voice(null, c[0], c[1])
					Game.fx.play("bell", .8 + .06 * called)
					if called == 1:
						clear_warn()
						later.clear()
						s = "move"
						cool = 99.
						speak("What is that? …Who is that? I did not put THAT there.")
				if called >= CALLS.size() and alone > 25.5 + CALLS.size() * 1.5:
					call_back()
					cool = 1.5
					open_up(7., "Eight again. Strike him, all of you!")
					return
			elif s == "move" and exposed <= 0.:
				open_t -= dt
			if f <= .0201 and not sent and s in ["move", "down"]:
				finale()
				return
	if f < .12 and not wrath and phase == 4 and not sent:
		wrath = true
		speak("Do not make me remember you, too.")
		Words.next_ = 12.
	if s == "move":
		cool -= dt
		if cool <= 0. and Game.P.dead <= 0 or cool <= -2.:
			if phase == 4 and not sent and open_t <= 0.:
				open_t = 13.
				open_up(6., "The seam in his mask stands open. Now!")
			elif phase == 2 and not seals.is_empty():
				cool = randf_range(4.5, 6.5) # he lets them speak for him, mostly
				choose(12., 0., W)
			else:
				choose(12., 0., W)
	elif s in ["panels", "rows", "clock", "palm", "rain", "seam", "eclipse"]:
		if t < -.6:
			s = "move"
			rest()
			spots = []
			if phase == 2 and not seals.is_empty():
				cool = randf_range(4., 6.)
				chain = 0
			if fract > 0.:
				cool = randf_range(2.4, 3.6)
				chain = 0
			if sent:
				cool = randf_range(1.2, 1.9)
				chain = 0
			for p in Game.I.party.mates():
				if fract <= 0.:
					p.post = Vector3.INF
	elif s in ["shift", "down"] and t <= 0.:
		s = "move"
		cool = 1.1
func shift(ph: int):
	for o in seals.duplicate():
		o.gone(false)
	columns(false)
	fract = 0.
	spots = []
	later.clear()
	clear_warn()
	phase = ph
	s = "shift"
	t = 2.8
	exposed = 0.
	chain = 0
	Game.fx.play("bell", .4)
	Game.I.shake(.7)
	if remote:
		return
	Game.I.save()
	match ph:
		2:
			pair = -1
			calm = .4
			speak("You think that you put them to rest. I remember them. As long as I remember them, they WORK.")
			tell_("Two echoes at a time. Strike them until they let go. He is hard to hurt while they stand.", 6)
		3:
			rest_ = 3.
			breaks = 0
			speak("Eight little lives. All at once. You cannot even stand STILL together.")
		4:
			open_t = 6.
			later.append([2.9, send_away])
			Game.I.dark_to = .6
## Between blows. Later one often runs straight into the next.
func rest():
	if chain > 0:
		chain -= 1
		cool = .15
	elif randf() < [.2, .2, .1, .35, .45][phase]:
		chain = 1
		cool = .2
	else:
		cool = randf_range(.8, 1.6) / (1.25 if phase == 4 else 1.)
func choose(_d: float, _py: float, W: float):
	var o := {"panels": 1.3, "palm": 1.1, "rain": 1., "seam": .9, "rows": .8, "clock": .8}
	if phase == 2:
		o = {"palm": 1., "seam": .8}
	if fract > 0.:
		o = {"rain": 1., "seam": 1.}
	if phase == 4:
		o = {"panels": 1., "palm": 1.2, "seam": 1., "rain": .8, "clock": 1.} if sent else {"panels": 1.1, "rows": 1., "clock": 1., "palm": 1., "seam": .8, "rain": .8, "eclipse": 1.2}
	var all := 0.
	for k in o:
		var ago := recent.rfind(k)
		if ago >= 0:
			o[k] *= .10 if ago == recent.size() - 1 else .5
		all += o[k]
	var r_ := randf() * all
	var n: String = o.keys()[0]
	for k in o:
		r_ -= o[k]
		if r_ <= 0:
			n = k
			break
	recent.append(n)
	if recent.size() > 2:
		recent.pop_front()
	last = n
	s = n
	var X_: float = Game.AR.x
	var Z_: float = Game.AR.y
	var free := func(sec: float): exposed = maxf(exposed, sec if not sealed() and chain <= 0 and not sent else 0.)
	match n:
		"panels", "rows": # seven lanes. Every second one, and then the others
			T = 1.6 * W
			t = T
			var odd := randi() % 2
			lanes(n == "rows", odd, T)
			if phase > 1 or randf() < .5:
				t = T + 1.05 * W
				later.append([T * .72, func(): lanes(n == "rows", 1 - odd, 1.35 * W)])
		"clock": # first away from the middle, then into it; or the other way round
			T = 1.5 * W
			t = T + 1.15 * W
			var inner := randf() < .5
			var both := func(in_: bool, lead: float):
				if in_:
					w(0, X_, Z_, 9., 0, lead, 1., func(): boom_(X_, Z_, 6.); Game.I.blow(0, X_, Z_, 9., 0, 1., HIT * hard * .85, Vector3(X_, 0, Z_), true), GOLD_)
				else:
					w(3, X_, Z_, 20., 0, lead, .47, func(): boom_(X_, Z_, 14.); Game.I.blow(3, X_, Z_, 20., 0, .47, HIT * hard * .85, Vector3(X_, 0, Z_), true), GOLD_)
			both.call(inner, T)
			later.append([T * .75, func(): both.call(not inner, 1.45 * W)])
		"palm": # one hand comes down, slowly, as if to pat you on the head
			T = 1.45 * W * (randf_range(1.1, 1.35) if randf() < .35 else 1.)
			t = T
			var g: Vector3 = who.position
			side_ = 1. if g.x > X_ else -1.
			var e := Vector2(g.x - X_, g.z - Z_).limit_length(15.)
			var c := Vector3(X_ + e.x, 0, Z_ + e.y)
			w(0, c.x, c.z, 4.8, 0, T, 1., func():
				boom_(c.x, c.z, 1.)
				Game.I.shake(.9)
				free.call(2.6)
				Game.I.blow(0, c.x, c.z, 4.8, 0, 1., HIT * hard * 1.1, c, true), "#ff7a3a")
		"rain": # pieces of the windows
			var N := 4 + phase * 2 if not sent else 5
			T = 1.15 * W + .17 * N
			t = T
			for i in N:
				later.append([i * .17, func():
					var p := aim_()
					var g: Vector3 = p.position + (p.vel * randf_range(.1, .8) if p.get("vel") is Vector3 else Vector3.ZERO)
					var e := Vector2.from_angle(randf() * TAU) * randf_range(0, 2.8)
					var x := g.x + e.x
					var z := g.z + e.y
					w(0, x, z, 2.3, 0, 1.15 * W, 1., func(): Game.fx.play("crit", .7); Game.fx.burst(Vector3(x, Game.H(x, z) + .4, z), 22, "#8a8894", 7, 1.8, .22, .9, 7); Game.I.blow(0, x, z, 2.3, 0, 1., HIT * hard * .7, Vector3(x, 0, z), true), GOLD_)])
		"seam": # the light in his mask looks at you
			var N := 2 + mini(phase, 3)
			T = 1.0 * W + .55 * N
			t = T
			for i in N:
				later.append([i * .55, func():
					var g: Vector3 = (who if is_instance_valid(who) else Game.P).position if i % 2 == 0 else aim_().position
					var x0 := X_
					var z0 := position.z + 3.
					var y := atan2(g.x - x0, g.z - z0)
					w(2, x0, z0, 42., y, 1.05 * W, .034, func(): Game.fx.play("crit", .5); beam_(x0, z0, y); Game.I.blow(2, x0, z0, 42., y, .034, HIT * hard * .8, Vector3(x0, 0, z0), true), "#fff0b0")])
		"eclipse": # everything goes dark except three small lights. Blue means safe
			T = 3.6 * W
			t = T
			spots = []
			var a0 := randf() * TAU
			for i in 3:
				var w_ := a0 + i * TAU / 3. + randf_range(-.4, .4)
				var d_ := randf_range(4.5, 12.)
				spots.append([X_ + sin(w_) * d_, Z_ + cos(w_) * d_])
				w(0, spots[-1][0], spots[-1][1], 3.1, 0, T, 1., func(): pass, "#7ab8ff")
			Game.fx.play("bell", .5)
			Game.I.dark_to = .9
			tell_("The eclipse. Stand in a blue light, or your powers go quiet.", 3.5)
			var k := 0
			for p in Game.I.party.mates():
				if p.dead <= 0 and randf() < .9:
					var q: Array = spots[k % 3]
					p.post = Vector3(q[0] + randf_range(-1.2, 1.2), 0, q[1] + randf_range(-1.2, 1.2))
				k += 1
func boom_(x: float, z: float, wide: float):
	Game.fx.play("slam", .6)
	Game.I.shake(.6)
	for i in 6:
		var q := i * TAU / 6.
		Game.fx.burst(Vector3(x + sin(q) * wide, Game.H(x, z) + .3, z + cos(q) * wide), 14, "#a8a0a8", 8, 1.5, .24, .9, 7)
func lanes(across: bool, odd: int, lead: float):
	Game.fx.play("heavy", .5)
	var k := 0
	for i in 7:
		if i % 2 != odd:
			continue
		var o := (i - 3) * 5.4
		var x: float = Game.AR.x + (-21. if across else o)
		var z: float = Game.AR.y + (o if across else -14.)
		var L_ := 42. if across else 35.
		var y := PI / 2. if across else 0.
		var n := k
		w(2, x, z, L_, y, lead, 2.65 / L_, func():
			Game.I.blow(2, x, z, L_, y, 2.65 / L_, HIT * hard * .85, Vector3(x, 0, z), true)
			sweep(n * 2 + odd % 2, x, z, y, L_)
			if n == 0:
				Game.fx.play("slam", .8)
				Game.I.shake(.5), GOLD_)
		k += 1
## A window goes down the lane that has just burnt.
func sweep(i: int, x: float, z: float, y: float, l: float):
	var h_ := Game.H(x, z) + 2.4
	fly[i % 6] = {"a": Vector3(x, h_, z), "b": Vector3(x + sin(y) * l, h_, z + cos(y) * l), "t": 0., "T": .55, "y": y}
	for j in 5:
		var u := l * (j + .5) / 5.
		Game.fx.burst(Vector3(x + sin(y) * u, h_ - 2., z + cos(y) * u), 8, GOLD_, 5, 1.6, .16, .6, 6)
func beam_(x: float, z: float, y: float):
	Heroes.beam(Vector3(x, Game.H(x, z) + 1.2, z), Vector3(sin(y), 0, cos(y)), 40., "#fff0b0", .35)
func eclipse_():
	Game.fx.play("die", 1.4)
	Game.I.shake(.7)
	Game.I.dark_to = .2 if phase < 4 else .35
	var safe := func(p: Vector3) -> bool: return spots.any(func(q): return Vector2(p.x - q[0], p.z - q[1]).length() < 3.5)
	var P := Game.P
	if P.dead <= 0 and not safe.call(P.position) and spots.size():
		P.hurt(HIT * hard * .95 * Game.I.party.sharp(), Vector3(Game.AR.x, 0, position.z), true)
		for i in 4:
			P.cd[i] = maxf(P.cd[i], 6.)
		Game.ui.say("Your powers are quiet for a moment.", 3)
	if remote:
		return
	for p in Game.I.party.mates():
		if p.dead <= 0 and not p.away and not safe.call(p.position):
			p.hurt(HIT * hard * .8, Vector3(Game.AR.x, 0, position.z), true)
			p.spell = maxf(p.spell, 6.)
		p.post = Vector3.INF
## --- the last blow
func finale():
	last_ = true
	last_t = 0.
	s = "last"
	exposed = 0.
	hp = top * .02
	clear_warn()
	later.clear()
	for f in Game.I.foes():
		f.die()
	columns(true, true)
	Game.fx.sing("")
	Game.I.dark_to = .3
	Game.P.lock = null
	for p in Game.I.party.mates():
		if p.dead > 0:
			p.stand(.6)
		p.post = mark(Heroes.ORDER.find(p.hero))
	if Game.P.dead > 0:
		Game.I.party.stand(.5)
	Game.ui.toast("Together", "Stand in your own light, and strike", 5)
	speak("I only wanted… somebody to stay.")
## Everybody in their own light. He does not fight any more. It waits for you.
func together(dt: float):
	last_t += dt
	if remote:
		return
	var P := Game.P
	P.inv = maxf(P.inv, .5)
	for p in Game.I.party.mates():
		p.inv = 1.
		if last_t > 7. and Vector2(p.position.x - p.post.x, p.position.z - p.post.z).length() > 1.2:
			p.position = Vector3(p.post.x, Game.H(p.post.x, p.post.z), p.post.z)
		if Vector2(p.position.x - p.post.x, p.position.z - p.post.z).length() < 1.2:
			p.yaw = lerp_angle(p.yaw, atan2(position.x - p.position.x, position.z - p.position.z), minf(1, dt * 6))
	var ready_ := true
	for p in there():
		if not p is Mate:
			var m := mark(Heroes.ORDER.find(Heroes.mine() if p == P else p.hero))
			ready_ = ready_ and Vector2(p.position.x - m.x, p.position.z - m.z).length() < 2.1
	if last_t < 4.:
		return
	if ready_ and (not P.move.is_empty() or Game.I.party.live() and last_t > 12.) or last_t > 90.:
		blow_()
	elif fmod(last_t, 9.) < dt:
		tell_("Stand in your own light. Then strike.", 4)
func blow_():
	for p in Game.I.party.mates():
		p.swing(Heroes.skills(p.hero)[3].id if p.hero != "kael" else "heavy")
	Game.fx.play("ward", .5)
	for i in 8:
		var m := mark(i)
		Heroes.rod(m + Vector3.UP * 1.4, position + Vector3(0, 10.4 - lean * 3., 2.2), .10, Exile.HUES[i], .9)
	Game.fx.burst(position + Vector3.UP * 9., 160, "#fff0c0", 14, 4., .3, 2., 1)
	hp = 0.
	die()
## How he goes: the windows come down, the robe empties, the mask looks at its own hands.
func fall_(q: float, _dt: float):
	if q < 6. and randf() < .7:
		Game.fx.burst(position + Vector3(randf_range(-5, 5), randf_range(1., 9.), randf_range(-1, 5)), 6, "#ffd890" if randf() < .5 else "#4a4650", 1.4, 1.4, .22, 2., -1)
	for i in 6:
		if q > .5 + i * .55 and not wins[i].has_meta("down"):
			wins[i].set_meta("down", true)
			fly[i] = {"a": wins[i].global_position, "b": Vector3(wins[i].global_position.x, Game.H(Game.AR.x, Game.AR.y) - 6., wins[i].global_position.z + 1.), "t": 0., "T": 1.3, "y": 1.2 * i}
			Game.fx.play("slam", .7 + .06 * i)
			Game.I.shake(.4)
	halo.scale = Vector3.ONE * maxf(.01, 1. - ss(1.5, 5.5, q))
	if q > 8.2:
		Game.I.finish_boss()
## --- his body
## For films: how he stands. up: hands raised; low: bent forward.
static func stand_(A: Actor, up: float, low: float, turn := 0.):
	var E := {"chest": Vector3(.55 * low, 0, 0), "head": Vector3(.10 + .5 * low, turn, 0)}
	for q in ["L", "R"]:
		var s_ := 1. if q == "L" else -1.
		E["ua" + q] = Vector3(0, s_ * (-.10 - .55 * low), s_ * (.75 * up - .2 - .3 * low))
		E["fa" + q] = Vector3(0, s_ * (-.12 - .9 * low), s_ * .35 * up)
	for b in E:
		A.sk.set_bone_pose_rotation(A.bones[b], Quaternion(Basis.from_euler(E[b], EULER_ORDER_YXZ)))
func body(dt: float, tm: float):
	a.position.y = high + .22 * sin(tm * .7)
	a.position.x = .35 * sin(tm * .37)
	var k := 1. - exp(-5. * dt)
	var up_ := raise_
	var sl := slam_
	var E := {"chest": Vector3(.05 * sin(tm * .6) + .55 * lean, .05 * sin(tm * .41) - .25 * sl * side_, .02 * sin(tm * .5)), "head": Vector3(.10 + .05 * sin(tm * .5) + .35 * lean, .10 * sin(tm * .33), .03 * sin(tm * .47)), "low": Vector3(-.10 * lean, 0, .02 * sin(tm * .8)), "tip": Vector3(.05 * sin(tm * .9), 0, .05 * sin(tm * .7 + 1.))}
	for q in ["L", "R"]:
		var s_ := 1. if q == "L" else -1.
		var hit_: float = sl if side_ == s_ else 0.
		var hug: float = lean * .7
		E["ua" + q] = Vector3(.04 * sin(tm * .8 + s_), s_ * (-.10 - .55 * hug - 1.1 * hit_), s_ * (.10 * sin(tm * .55 + s_) + .75 * up_ - .2 + .9 * hit_ * (1. - hit_) * 4. - .45 * hit_ - .3 * hug))
		E["fa" + q] = Vector3(.05 * sin(tm * .7) + .3 * hit_, s_ * (-.12 - .9 * hug), s_ * (.35 * up_ + .06 * sin(tm * .9 + s_)))
		E["ha" + q] = Vector3(.10 * sin(tm * .6 + s_) + .8 * hit_, 0, s_ * (.10 - .2 * up_))
		E["ck" + q] = Vector3(.08 * sin(tm * .6 + s_ * 1.3), s_ * .10 * sin(tm * .4), s_ * (.10 * sin(tm * .7) + .12 * up_))
	for b in E:
		var i: int = a.bones[b]
		a.sk.set_bone_pose_rotation(i, a.sk.get_bone_pose_rotation(i).slerp(Quaternion(Basis.from_euler(E[b], EULER_ORDER_YXZ)), k))
	halo.position = Vector3(a.position.x, a.position.y + 10.9 - lean * 1.5, -2.6)
	halo.material_override.set_shader_parameter("hot", 1. + 1.4 * float(exposed > 0.) + .6 * raise_)
	halo.material_override.set_shader_parameter("open", 1. if exposed > 0. else 0.)
	for i in 6:
		var m: MeshInstance3D = wins[i]
		if fly.has(i):
			var f: Dictionary = fly[i]
			f.t += dt
			var u := clampf(f.t / f.T, 0., 1.)
			m.global_position = f.a.lerp(f.b, u * u if over else u)
			m.rotation = Vector3(.2, f.y + PI / 2., 0) if not over else Vector3(u * 1.2, m.rotation.y, u * .8)
			if u >= 1.:
				if over:
					m.visible = false
				else:
					fly.erase(i)
			continue
		var s_ := 1. if i < 3 else -1.
		var j := i % 3
		var home := Vector3(s_ * [9.2, 11.4, 9.6][j], [14.2, 9.6, 5.4][j] + a.position.y + .4 * sin(tm * .6 + i * 1.3), [-2.6, -1.6, -.4][j])
		m.position = m.position.lerp(home, 1. - exp(-3. * dt)) if m.position != Vector3.ZERO else home
		m.rotation = Vector3(.10 * sin(tm * .4 + i), (0. if s_ > 0. else PI) - s_ * .35, s_ * [.32, .06, -.22][j] + .05 * sin(tm * .5 + i * 2.))
func status() -> String:
	if last_:
		return "All eight, together"
	if exposed > 0.:
		return "He can be hurt now"
	match phase:
		1: return "Stand between the golden lanes"
		2: return "Free the echoes (%d of 8)" % (maxi(0, pair) * 2 + (2 - seals.size() if pair >= 0 else 0))
		3: return "Hold all eight platforms: %d are lit, %d seconds" % [held.filter(func(v): return v >= 1.).size(), ceili(fract)] if fract > 0. else "He is about to break time again" if breaks > 0 else "Something is wrong with the light"
		4: return ("You are alone. Stay alive" if called == 0 else "Listen") if sent else "Together again. Watch for the blue lights"
	return ""
func leave():
	columns(false)
	for o in seals:
		o.queue_free()
	seals.clear()
	for p in Game.I.party.mates():
		p.away = false
		p.post = Vector3.INF
	super()
func _exit_tree():
	for n in cols:
		if is_instance_valid(n):
			n.queue_free()
func tell() -> Array:
	var l := super()
	l.append_array([pair, held, fract, sent, last_, spots])
	return l
func hear(d: Array):
	if d.size() >= 20 and not over and s != "intro":
		if int(d[9]) == 2 and int(d[14]) >= 0 and int(d[14]) != pair:
			next_pair(int(d[14]))
		held = d[15]
		var was := fract
		fract = d[16]
		sent = d[17]
		spots = d[19]
		if d[18] and not last_:
			last_ = true
			columns(true, true)
			Game.ui.toast("Together", "Stand in your own light, and strike", 5)
		elif fract > 0. and was <= 0.:
			columns(true)
		elif fract <= 0. and was > 0. and not last_:
			columns(false)
	super(d)
