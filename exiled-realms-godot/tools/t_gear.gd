extends RefCounted
## Tests for gear, blades and skill trees. tests.gd calls run().
var T; var g
class Big extends Foe: # stands in for a guardian
	func sealed() -> bool: return false
func ok(b: bool, s: String): T.ok(b, s)
func foe(d := 2., boss := false):
	var P = g.P; var f = (Big.new() if boss else Foe.new()).setup("graven", P.position.x + sin(P.yaw) * d, P.position.z + cos(P.yaw) * d, 60, true); g.add_child(f); f.reset_physics_interpolation(); f.hp = 1e7; f.top = 1e7; f.cool = 99.
	if boss: f.add_to_group("boss")
	return f
func wait(n: int): for i in n: g.P.inv = 9.; await T.physics_frame
func clean(l := []):
	for f in g.foes(): if is_instance_valid(f): f.gone() if f.has_method("gone") else f.queue_free()
	Heroes.clear(); Gear.cds = {}; Gear.used = []; Gear.rain = {}; Gear.busy = false; g.P.move = {}; g.P.veil = 0; g.P.absorb = 0.; g.P.mana = 200.; g.P.cd = [0., 0., 0., 0.]; g.P.stam = 100.; g.P.hp = g.stat().hp; g.P.dodge = 0.; g.P.ward_t = 0.; await wait(3)
func run(t):
	T = t; g = t.current_scene; var P = g.P
	# --- the numbers ---
	var names := {}; for h in Heroes.ORDER: for i in 6: names[Heroes.blade(i, h)] = 1
	ok(names.size() == 48, "48 blades with 48 names: %d" % names.size())
	names = {}; for h in Heroes.ORDER: for i in 5: for q in 6: names[Gear.title("a:%d:%d:hp" % [i, q], h)] = 1
	ok(names.size() == 240, "240 pieces of armour with 240 names: %d" % names.size())
	names = {}; for h in Heroes.ORDER: for p in Gear.PASS[h]: names[p] = 1
	ok(names.size() >= 45, "blades of different heroes do different things: %d" % names.size())
	for i in 5: ok(Gear.DEF[5][i] > Gear.DEF[4][i] and Gear.DEF[1][i] > Gear.DEF[0][i], "better armour has more defence %d" % i)
	for i in 5: ok(Game.attack(40, i + 1, 0) > Game.attack(40, i, 0), "a better blade hits harder %d" % i)
	for h in Heroes.ORDER:
		var N := Tree_.nodes(h); var all := 0; var ids := {}
		for b in N: for q in b: all += q[2]; ids[q[0]] = 1; ok(q[1] != "" and q[3] != "" and (q[4] == "" or ids.has(q[4])), "%s: skill %s is complete" % [h, q[0]])
		ok(ids.size() == 15 and all == 42, "%s: 15 skills, 42 points" % h)
		for q in [Tree_.A[h], Tree_.B[h], Tree_.U[h]]: ok(Heroes.skills(h).any(func(s): return s.id == q), "%s has %s" % [h, q])
	for l in [1, 20, 31, 32, 48, 66, 84, 100]: ok(Gear.par_hp(l) >= 1. and Gear.par_hit(l) >= 1. and Gear.par_hit(l) < 2.4, "villains keep up at level %d" % l)
	for l in range(1, 100): if Gear.par_hp(l + 1) < Gear.par_hp(l) - .002 * 6: ok(false, "no step back at level %d" % l)
	# --- an old save ---
	var o := {"v": 4, "level": 40, "sp": 3, "off": 5, "role": 4, "sur": 2, "gems": ["emerald", "moonstone"], "ledger": ["mini:garrick", "mini:orsa", "boss:morthael"], "weapon": 1, "armour": 2, "step": 5}
	var was = g.S; var tmp := "user://t_gear/"; DirAccess.make_dir_recursive_absolute(tmp); g.write_save(o, tmp); var r: Dictionary = g.load_save(tmp)
	if r.size(): ok(r.sp == 14 and r.tree.size() == 8 and int(r.tree.lyra.off) == 5 and r.guards == 2 and r.marks == 2 and r.off == 0, "an old save keeps its skills, for every hero"); ok(r.wear.size() == 5 and r.bag == [], "and starts with an empty bag")
	else: ok(false, "old save could not be read")
	# --- bag ---
	var S = g.S; var keep := {}; for k in ["level", "weapon", "temper", "armour", "gold", "ore", "dia", "marks", "guards", "seals", "wear", "bag", "stash", "tree", "sp", "hero", "worn", "craft", "step", "pos", "diff"]: keep[k] = S[k].duplicate(true) if S[k] is Array or S[k] is Dictionary else S[k]
	g.wilds.clear(); g.state = "play"; g.ui.close_all(); g.state = "play"; S.diff = "Normal"; S.level = 40; S.weapon = 1; S.armour = 2; S.temper = 0; S.wear = ["", "", "", "", ""]; S.bag = []; S.stash = []; S.tree = {}; S.worn = []; S.craft = {}; P.outfit()
	var d0: float = g.stat().def; Gear.add("a:1:2:atk"); ok(S.wear[1] == "a:1:2:atk" and S.bag.is_empty(), "the first piece goes on by itself"); ok(g.stat().def > d0 + 6., "and protects: %.0f to %.0f" % [d0, g.stat().def])
	Gear.add("a:1:4:hp"); ok(S.bag == ["a:1:4:hp"], "a Mythic piece waits in the bag"); Gear.wear("a:1:4:hp"); ok(S.wear[1] == "a:1:2:atk", "level 40 cannot wear it"); S.level = 66; Gear.wear("a:1:4:hp"); ok(S.wear[1] == "a:1:4:hp" and S.bag == ["a:1:2:atk"], "level 66 can, and the old one goes into the bag")
	S.gold = 0; Gear.sell("a:1:2:atk"); ok(S.gold == 150 and S.bag.is_empty(), "sold"); Gear.sell("a:1:2:atk"); ok(S.gold == 150, "but only once")
	for i in 61: Gear.add("a:0:0:hp")
	ok(S.bag.size() == 60 and S.stash.size() == 0 and S.wear[0] != "", "60 places"); Gear.add("a:0:0:gold"); ok(S.stash.size() == 1, "the rest goes into the stash"); Gear.sell("a:0:0:hp"); ok(S.bag.size() == 60 and S.stash.is_empty(), "and comes back when there is room")
	Gear.add("junk"); Gear.add("a:9:9:hp"); Gear.add("a:1:1:nothing"); ok(S.stash.is_empty(), "nonsense from another phone is refused")
	S.bag = ["a:2:3:hp", "a:2:1:hp", "a:3:5:hp"]; Gear.best(); ok(S.wear[2] == "a:2:3:hp" and S.wear[3] == "", "wear the best, but nothing above his level")
	var n := {}; for i in 400: var w := Gear.make(66); n[Gear.tier(w)] = 1; if not Gear.good(w) or Gear.tier(w) == 5: ok(false, "a strange piece fell: " + w)
	ok(n.size() == 2 and n.has(4) and n.has(3), "at level 66 Legendary and Mythic pieces fall: %s" % [n.keys()]); n = {}; for i in 100: n[Gear.tier(Gear.make(8))] = 1
	ok(n.keys() == [0], "at level 8 only Common ones"); for l in [80, 100]: for i in 100: if Gear.tier(Gear.make(l, true)) == 5: ok(false, "God pieces never lie about")
	# --- forge ---
	S.weapon = 1; S.level = 29; S.gold = 99999; S.ore = 99; S.marks = 9; S.guards = 9; S.seals = 9; S.dia = 0; ok(not Gear.forge(), "Epic needs level 30"); S.level = 30; S.marks = 0; ok(not Gear.forge() and S.gold == 99999, "and a mark; a failed try costs nothing"); S.marks = 1; ok(Gear.forge() and S.weapon == 2 and S.gold == 99099 and S.marks == 0, "then it is forged")
	S.level = 45; S.dia = 6; S.guards = 0; S.gold = 0; ok(Gear.forge(true) and S.weapon == 3 and S.dia == 0, "Legendary for diamonds you earned"); S.level = 90; S.gold = 99999; S.guards = 2; ok(Gear.forge() and S.guards == 0 and S.weapon == 4, "Mythic for two relics"); S.dia = 99; ok(not Gear.forge(true), "God level cannot be had for diamonds"); S.seals = 1; ok(Gear.forge() and S.weapon == 5 and S.seals == 0 and not Gear.forge(), "only for a God seal, and there it ends")
	S.wear[4] = "a:4:0:run"; S.marks = 9; S.seals = 1; for i in 5: Gear.lift(4)
	ok(S.wear[4] == "a:4:5:run" and S.seals == 0 and S.marks == 5, "a piece can be made better, up to God: %s %d" % [S.wear[4], S.marks])
	for q in ["bag", "tree", "forge", "menu"]: Pages.filter = 6; g.ui.screen(q); await T.process_frame; ok(g.ui.open == q, "page " + q); 
	g.ui.close_all(); g.state = "play"
	# --- skill tree ---
	S.hero = "kael"; S.sp = 50; S.tree = {}; var a0: float = g.stat().atk; var tn := Tree_.nodes("kael"); Tree_.learn(tn[0][1]); ok(Tree_.used() == 0, "the second skill needs the first"); for i in 9: Tree_.learn(tn[0][0])
	ok(Tree_.r("off") == 5 and Tree_.left() == 45 and g.stat().atk > a0 * 1.14, "five points in Edge, 15% more attack"); ok(Tree_.used("lyra") == 0 and Tree_.left("lyra") == 50, "Lyra still has all her points"); S.gold = 200; ok(Tree_.forget() and S.gold == 0 and Tree_.left() == 50, "start over"); var fo := {"hero": "kael"}; Tree_.fill(fo, "kael", 60); var sm := 0; for k in fo.tree.kael: sm += fo.tree.kael[k]
	ok(sm == 42, "every skill can be learned")
	# --- every blade does what it says ---
	S.weapon = 5; S.level = 90; S.wear = ["", "", "", "", ""]; S.tree = {}
	for h in Heroes.ORDER:
		g.become(h); await clean(); var f; var x; var hp: float; ok(P.a.gear.size() > 0 or h == "kael" and P.a.armed != null, "%s holds the God blade" % h)
		match h:
			"kael":
				f = foe(); P.go("a3"); await wait(60); ok(Heroes.zones.size() > 0 or f.hp < 1e7 - 1, "embers"); await clean(); f = foe(); x = foe(3.2); P.go("heavy"); await wait(70); ok(P.absorb > 0., "a shield after a heavy strike"); ok(x.hp < 1e7, "splinters hit the one behind")
				await clean(); f = foe(2., true); f.exposed = 9.; P.go("heavy"); await wait(20); hp = f.hp; await wait(80); ok(Gear.cds.has("god"), "the splinters strike a boss who is open")
			"draven":
				f = foe(); f.set_meta("mark", Heroes.now + 9.); P.go("a1"); await wait(50); ok(P.veil >= 1, "hits on a marked enemy give Veil"); await clean(); f = foe(); P.go("heavy"); await wait(40); hp = f.hp; await wait(40); ok(f.hp < hp, "the hooks come back"); await clean(); f = foe(); P.veil = 3; P.go("a1"); await wait(60); ok(Gear.cds.has("god"), "a ghost repeats the strike")
				await clean(); f = foe(); f.elite = ["graven", "Somebody", 1., 1.]; f.hp = 1.; P.cd[0] = 8.; P.go("a1"); await wait(50); ok(P.cd[0] <= 0., "Shadow Slip is ready again")
			"ragnar":
				f = foe(); P.go("heavy"); await wait(70); ok(P.absorb > 0., "a shield"); await clean(); f = foe(); P.go("ring"); await wait(50); ok(Heroes.has(f, "hold"), "the ring holds"); await clean(); f = foe(); P.veil = 3; P.go("heavy"); await wait(45); hp = f.hp; await wait(80); ok(f.hp < hp and Gear.cds.has("god"), "spent Impact, and the ground answers")
			"azrael":
				f = foe(5.); ok(absf(Gear.cost(P, {"id": "arc", "mana": 100.}) - 100.) < .1, "the first costs all"); for i in 3: P.mana = 200.; P.cd = [0., 0., 0., 0.]; P.move = {}; P.skill(i); await wait(75)
				ok(Gear.used.size() == 3 and Gear.cost(P, {"id": "seal", "mana": 100.}) < 50.1, "after three the next costs half"); ok(Gear.cds.has("god"), "six lights"); await clean(); P.go("prism"); await wait(50); ok(P.absorb_t > 6.5, "the prism lasts longer: %.1f" % P.absorb_t)
			"seraphina":
				f = foe(); P.go("heavy"); await wait(75); ok(Heroes.zones.size() > 0 or Heroes.has(f, "slow"), "frost on the ground"); await clean(); f = foe(); x = foe(3.4); x.position += Vector3(1.2, 0, 0); for i in 5: hp = f.hp; P.strike(f, .5, 0)
				await wait(2); ok(Gear.rain.n == 0, "the fifth hit breaks a shard"); await clean(); f = foe(2., true); f.exposed = 9.; P.go("a1"); await wait(60); ok(Gear.cds.has("god"), "the ice shatters"); await clean(); f = foe(1.4); Gear.blocked(P, f.position); ok(Heroes.has(f, "slow"), "who hits the ice is slowed")
			"lyra":
				f = foe(9.); f.position += Vector3(4, 0, 0); f.set_meta("mark", Heroes.now + 9.); x = foe(6.); P.go("heavy"); await wait(110); ok(f.hp < 1e7, "the heavy arrow finds the marked one"); ok(Gear.cds.has("god"), "the seed"); await clean(); f = foe(7.); Heroes.ail(P, f, "mark", 8.); ok(float(f.get_meta("mark")) > Heroes.now + 8.9, "a longer mark"); P.go("a3"); await wait(30); ok(Heroes.bolts.size() >= 3 or f.hp < 1e7, "arrows fly"); await clean(); f = foe(6.); P.go("snare"); await wait(40); ok(Heroes.has(f, "mark"), "the snare marks")
			"ravenna":
				ok(P.essence() == 11, "eleven Essence"); f = foe(); P.veil = 11; P.go("heavy"); await wait(90); ok(P.absorb > 0. and Gear.cds.has("god"), "the bell"); await clean(); f = foe(); P.veil = 8; P.go("bloodless"); await wait(60); ok(f.hp < 1e7, "the ward bursts"); ok(Gear.cost(P, {"id": "bloodless", "mana": 100.}) < 85.1, "and costs less")
			"celestia":
				P.hp = 100.; P.mana = 20.; P.go("mend"); await wait(60); ok(P.hp > 500. and P.absorb > 0., "healing also shields"); await clean(); f = foe(6.); P.go("bindlight"); await wait(60); ok(Heroes.has(f, "mark"), "Bind Light marks"); P.hp = 100.; Gear.raised(P); ok(P.hp > 100., "helping somebody up heals")
	# --- sets ---
	for h in Heroes.ORDER:
		g.become(h); for i in 5: S.wear[i] = "a:%d:4:hp" % i
		Gear.fresh(); await clean(); var f = foe(3.); if h in ["ravenna", "celestia"]: P.hp = 200.
		P.mana = 150.; P.skill(0); var v0: int = P.veil; await wait(60); ok(Gear.cds.has("set"), "%s: five pieces answer a special attack" % h)
		if h == "draven": ok(v0 == 3, "Veil")
		if h == "seraphina": ok(Heroes.has(f, "hold"), "frozen")
		if h in ["ravenna", "celestia"]: ok(P.hp > 220., "healed")
		var cs = Gear.cds.set; P.move = {}; P.cd = [0., 0., 0., 0.]; P.mana = 150.; P.skill(0); await wait(5); ok(Gear.cds.set == cs, "%s: but not again within 30 seconds" % h)
	# --- one blow may set off a few more, but never an endless row of them ---
	for h in Heroes.ORDER:
		g.become(h); var most := 0
		for w_ in 6: for big in [false, true]: for n_ in ["a1", "a2", "a3", "heavy", "ring", "split", "bind", "slip", "hunt"]:
			await clean(); S.weapon = w_; Tree_.fill(S, h, 42); var f = foe(1.6, big); f.hp = 9e9; if not big: f.elite = ["", "Big", 1.2, 2.]
			P.chain = 0; P.move = {"n": n_}; P.veil = 3; P.strike(f, 1., 1); P.move = {}; most = maxi(most, P.chain)
		ok(most < 9, "%s: one blow sets off at most %d" % [h, most]); print("one blow of ", h, " sets off at most ", most)
	# --- keystones ---
	g.become("kael"); await clean(); Tree_.fill(S, "kael", 42); Tree_.stood = -999.; P.hp = 5.; P.inv = 0.; P.move = {}; P.buff = 0.; P.guard = 0.; P.absorb = 0.; P.hurt(9e4, null); ok(P.hp == 1. and P.dead <= 0, "the last skill of Iron keeps him standing"); P.inv = 0.; P.hurt(9e4, null); ok(P.dead > 0 or P.hp <= 0, "but not twice"); g.party.stand(1.) if g.party.has_method("stand") else null; P.dead = 0.; P.hp = g.stat().hp; g.state = "play"
	P.stam = 20.; P.ward_t = 3.; P.inv = 0.; P.hurt(50., P.position + Vector3(sin(P.yaw), 0, cos(P.yaw))); ok(P.stam > 27., "a block teaches")
	await clean(); S.weapon = 0; S.tree = {}; S.wear = ["", "", "", "", ""]
	for k in keep: S[k] = keep[k]
	Tree_.stood = -999.; Gear.cds = {}; g.become(S.hero); P.dead = 0.; P.hp = g.stat().hp; g.wilds.clear(); g.state = "play"; await wait(5)
