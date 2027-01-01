class_name Quests extends Node3D
## Runs the side quests. Each step has a kind:
## go: get to a place. find: pick up or use things in several places. use: one thing in one place. talk: a conversation.
## kill: enemies who live somewhere. hold: defend a place against waves. lead: walk somebody home. chase: follow something.
## race: ride through rings. order: touch things in the right order. fish: catch fish. Then "back" to whoever asked.
var all := {}
var givers := {}
var live := {} # quests in progress: things standing in the world for the current step
var marks := {}
var mt := 0.
var gold_m: StandardMaterial3D
func _ready():
	name = "Quests"
	for l in [Side.GRASS, Side.WOOD, Vale.SIDE, Ember.SIDE, Deep.SIDE, Sand.SIDE, Marsh.SIDE, Winter.SIDE, Ash.SIDE]:
		for q in l:
			q = q.duplicate()
			q.wood = l != Side.GRASS
			q.land = 1 if l == Vale.SIDE else 2 if l == Ember.SIDE else 3 if l == Deep.SIDE else 4 if l == Sand.SIDE else 5 if l == Marsh.SIDE else 6 if l == Winter.SIDE else 7 if l == Ash.SIDE else 0
			all[q.id] = q
			if not givers.has(q.by):
				givers[q.by] = []
			givers[q.by].append(q.id)
	for b in Lands.EXTRA:
		for q in b.SIDE:
			q = q.duplicate()
			q.wood = false
			q.land = b.N
			all[q.id] = q
			givers.get_or_add(q.by, []).append(q.id)
	for q in Oaths.LIST:
		q = q.duplicate()
		q.wood = true
		q.by = ""
		q.yes = ""
		q["self"] = true
		all[q.id] = q
func tell(t: String, sec := 4.):
	Game.I.party.tell(t, sec)
## The hero who does the step: a friend, or the one on this phone.
func hero_() -> Node3D:
	return Game.I.party.actor()
func guest() -> bool:
	return Game.I.party.guest()
func ask(what: String, id: String, k := 0):
	Game.I.party.wish.rpc_id(1, what, id, k)
func take_bounty(id: String):
	if guest():
		ask("bounty", id)
		return
	var q := Bounty.make(id, maxi(2, Game.S.level), Lands.of(hero_().position.x) if hero_().position.x < 900. else Lands.now())
	all[id] = q
	Game.S.sq[id] = {"i": 0, "got": [], "lv": q.lv, "land": q.land}
	Game.S.track = id
	Game.I.party.shout(q.t, step(id).t, 4)
	Game.fx.play("gem")
	start(id)
	Game.I.save()
# --- what is going on ---
static func on(id: String) -> bool:
	return Game.S.sq.has(id)
static func fin(id: String) -> bool:
	return id in Game.S.sqd
func at(id: String) -> int:
	return int(Game.S.sq[id].i)
func step(id: String) -> Dictionary:
	var q: Dictionary = all[id]
	var i := at(id)
	return q.steps[i] if i < q.steps.size() else {"k": "back", "t": "Go back to " + q.by}
func can(id: String) -> bool:
	var q: Dictionary = all[id]
	var S := Game.S
	if q.has("hero"):
		return not on(id) and not fin(id) and hero_().hero == q.hero and Oaths.open(q)
	if on(id) or fin(id) or S.step < Game.I.at("ch02_1" if q.get("vale") else "ch01_1" if q.wood else "prologue_2") or (Game.I.party.host_lv if Game.I.party.guest() else S.level) < q.lv - 3:
		return false
	if q.get("need") == "horse" and not S.horse:
		return false
	if q.has("need_step") and S.step <= Game.I.at(q.need_step):
		return false
	for a in q.get("after", []):
		if (a == "boss" and S.gems.is_empty()) or (a == "bride" and not Vale.after()) or (a == "toll" and not Ember.after()) or (a == "thread" and not Deep.after()) or (a == "crown" and not Sand.after()) or (a == "strings" and not Marsh.after()) or (a == "abba" and not Winter.after()) or (a == "eightx" and not Ash.after()) or (a == "ninthx" and not Last.after()) or (not a in ["boss", "bride", "toll", "thread", "crown", "strings", "abba", "eightx", "ninthx"] and not fin(a)):
			return false
	return true
## The quest this person would talk about now: ready to finish, part of a step, or a new one.
func about(who: String) -> Array:
	for id in Game.S.sq:
		var q: Dictionary = all[id]
		var s := step(id)
		if s.k == "back" and q.by == who:
			return ["back", id]
	for id in Game.S.sq:
		if step(id).get("npc") == who:
			return ["step", id]
	for id in givers.get(who, []):
		if can(id):
			return ["new", id]
	for id in Game.S.sq:
		if all[id].by == who:
			return ["wait", id]
	return []
func person(n: String) -> Folk:
	for f in Game.life.folk:
		if f.soul.size() and f.soul[1] == n:
			return f
	for k in ["rowan", "iona", "bram", "mara", "ren", "asha", "maeve"] + Ember.TALK.keys() + Deep.TALK.keys() + Sand.TALK.keys() + Marsh.TALK.keys() + Winter.TALK.keys() + Ash.TALK.keys() + Lands.every("TALK"): # Brann, Sena, Korr, Orin, Nell and Irik ask for help themselves
		if Game.D.TALK[k].name == n:
			return Game.I.folk.get(k)
	return null
func spot(n: String) -> Vector3:
	var f := person(n)
	return f.position if f and not f.inside else f.door if f else Vector3.ZERO
# --- taking and finishing ---
func take(id: String):
	if Game.I.party.guest():
		ask("take", id)
		return
	Game.S.sq[id] = {"i": 0, "got": []}
	Game.S.track = id
	var q: Dictionary = all[id]
	Game.I.party.shout(q.t, step(id).t, 4)
	Game.fx.play("gem")
	start(id)
	Game.I.save()
## A friend touches something of a quest. People stand elsewhere on every phone, so it goes by number, not by place.
func touch(p: Dictionary):
	for id in live:
		var i: int = live[id].props.find(p)
		if i >= 0:
			ask("touch", id, i)
			return
	Game.I.party.ask.rpc_id(1, p.pos)
func fished(id: String):
	if guest():
		ask("fish", id)
	elif on(id) and step(id).k == "fish":
		Game.S.sq[id].got.append(Game.S.sq[id].got.size())
		if Game.S.sq[id].got.size() >= step(id).n:
			next(id)
func next(id: String):
	if guest():
		ask("next", id, int(Game.S.sq[id].get("pick", 0)) if Game.S.sq[id].get("pick") != null else 0)
		return
	var s := step(id)
	stop(id)
	if s.has("then"):
		tell(s.then, 7)
	Game.S.sq[id].i = at(id) + 1
	Game.S.sq[id].got = []
	Game.fx.play("pick")
	if at(id) >= all[id].steps.size() and all[id].get("self"):
		finish(id)
		return
	Game.I.party.shout("", step(id).t, 3.4)
	start(id)
	Game.I.save()
func finish(id: String):
	if guest():
		ask("finish", id)
		return
	var q: Dictionary = all[id]
	if Game.I.party.host and Game.I.party.live():
		Game.I.party.paid.rpc(id, int(q.lv), int(q.get("land", 0)))
	stop(id)
	var S := Game.S
	var paid: bool = S.sq[id].get("paid", false)
	S.sq.erase(id)
	if q.get("bounty"):
		S.bdone = S.bdone.filter(func(x): return x.begins_with("b%d_" % int(S.day)))
		S.bdone.append(id)
		Deeds.add("bounty")
	else:
		S.sqd.append(id)
	S.gold += roundi(q.gold * Game.boon("gold"))
	S.dia += 1 if q.wood or q.lv > 3 else 0
	if q.has("hero"):
		S.sp += 1
	var line := "%d gold, %d experience" % [roundi(q.gold * Game.boon("gold")), Game.pay(q.xp, .12)]
	if q.wood or q.lv > 3:
		line += ", a blue diamond"
	if q.has("hero"):
		line += ", a skill point"
	var w: String = q.get("item", "")
	var it := ""
	if w.begins_with("r:"): # a keepsake, only for the memory of it
		it = "You keep: %s. " % Loot.give(w)
	elif w != "" and not paid:
		var who := Game.I.spoils.owe(w)
		if who:
			it = "%s has your reward: %s." % [who, Spoils.title(w)]
	if S.track == id:
		S.track = "main"
		for o in S.sq:
			S.track = o
	if id == "v06" and not int(S.craft.get("barding", 0)): # Pip's thank you
		S.craft.barding = 1
		Game.I.horse.dress()
		it += "Pip has made Bramble a coat of quilted armour. "
	Game.I.add_xp(Game.pay(q.xp, .12))
	if q.has("hero") and Heroes.mine() == q.hero:
		Oaths.words(q.thx)
	Game.ui.toast(q.t, "Finished. " + line + "." + ("\n" + it if it else ""), 5.5)
	Game.fx.play("level")
	Game.fx.burst(Game.P.position + Vector3.UP, 40, "#ffd27a", 4, 1.4, .1, 1.1)
	homecoming(q)
	Deeds.check()
	Game.I.save()
## The end of a story beside the story: whoever was away comes home.
func homecoming(q: Dictionary):
	var w: Node3D = Lands.realm(int(q.get("land", 0))) if int(q.get("land", 0)) >= Lands.STORY else null
	if w:
		w.setup({})
## A friend's share, on his own phone. It counts in his own story too, so the same quest never pays twice.
func earn(id: String):
	var q: Dictionary = all[id]
	var S := Game.S
	var own: Dictionary = Game.I.party.mine
	var done_: bool = id in own.get("sqd", [])
	S.gold += roundi(q.gold * Game.boon("gold"))
	var line := "%d gold, %d experience" % [roundi(q.gold * Game.boon("gold")), Game.pay(q.xp, .12)]
	if q.get("bounty"):
		Deeds.add("bounty")
	elif not done_:
		if own.has("sqd"):
			own.sqd.append(id)
			own.sq.erase(id)
		if q.wood or q.lv > 3:
			S.dia += 1
			line += ", a blue diamond"
		if q.has("hero"):
			S.sp += 1
			line += ", a skill point"
	var w: String = q.get("item", "")
	if w != "" and not done_:
		if w.begins_with("r:"):
			line += ". You keep: %s" % Loot.give(w)
		else:
			Game.I.spoils.give(w)
	if id == "v06" and not int(S.craft.get("barding", 0)):
		S.craft.barding = 1
		Game.I.horse.dress()
	Game.I.add_xp(Game.pay(q.xp, .12))
	Game.ui.toast(q.t, "Finished together. " + line + ".", 5.5)
	Game.fx.play("level")
	homecoming(q)
	Deeds.check()
	Game.I.save()
## What moves, for the friends' phones.
func send_live():
	var N := Game.I.party
	for id in live:
		var L: Dictionary = live[id]
		var k: String = step(id).k
		if k in ["lead", "chase", "race", "sneak"] and not L.get("idle"):
			var at := PackedVector3Array()
			for b in L.npc:
				if is_instance_valid(b):
					at.append(b.position)
			if L.has("o"):
				at.append(L.o.position)
			var who = L.get("who")
			N.moving.rpc(id, int(L.n), float(L.t), bool(L.get("go", false)), who.peer if who is Ally and is_instance_valid(who) else 1, at)
	if Game.I.escort:
		N.moving.rpc("escort", 0, 0., true, 1, PackedVector3Array([Game.I.escort.position]))
func heard(id: String, n: int, t: float, run: bool, me: bool, at: PackedVector3Array):
	if id == "escort":
		if at.size() and Game.I.folk.has("traveler"):
			Game.I.folk.traveler.set_meta("to", at[0])
			Game.I.folk.traveler.follow = true
			Game.I.folk.traveler.hide = false
		return
	if not live.has(id):
		return
	var L: Dictionary = live[id]
	var s := step(id)
	match s.k:
		"sneak":
			for i in mini(at.size(), L.npc.size()):
				if is_instance_valid(L.npc[i]):
					L.npc[i].set_meta("to", at[i])
		"lead":
			if run and not L.get("go"):
				L.go = true
				for p in L.props.duplicate():
					Game.I.unprop(p)
				L.props.clear()
			for i in mini(at.size(), L.npc.size()):
				if is_instance_valid(L.npc[i]):
					L.npc[i].set_meta("to", at[i])
		"chase":
			if at.size() and L.has("o"):
				L.o.set_meta("to", at[0])
				L.n = n
		"race":
			if t > 0 and (n != L.n or not L.has("ring")):
				for p in L.props.duplicate():
					if p in Game.I.props:
						Game.I.unprop(p)
				L.props.clear()
				if n < s.pts.size():
					ring(L, s, n)
			L.t = t
			if me:
				Game.ui.clock(t if t > 0 else -1., "%d of %d" % [n, s.pts.size()], id)
## On a friend's phone: only the signs and what moves. The rest is decided in the world he visits.
func guest_tick(dt: float):
	mt -= dt
	if mt <= 0:
		mt = .6
		signs()
	for id in live:
		var L: Dictionary = live[id]
		for b in L.npc:
			if not is_instance_valid(b):
				continue
			if b.has_meta("to") and L.get("go"):
				glide(b, b.get_meta("to"), dt)
			else:
				b.tick(dt)
		if step(id).k == "film" and L.w < 0 and Game.I.state == "play" and Game.I.film == null and Lands.now() == int(all[id].land):
			L.w = 0
			Film.run(reel(id), func(): pass)
		if L.has("o") and L.o.has_meta("to"):
			L.o.position = L.o.position.lerp(L.o.get_meta("to"), 1 - exp(-10 * dt))
	var tv: Folk = Game.I.folk.get("traveler")
	if tv and tv.follow and tv.has_meta("to"):
		glide(tv, tv.get_meta("to"), dt)
func glide(b: Node3D, to: Vector3, dt: float):
	var o := b.position
	b.position = b.position.lerp(to, 1 - exp(-9 * dt)) if o.distance_to(to) < 9 else to
	b.position.y = Game.H(b.position.x, b.position.z)
	var v := Vector2(b.position.x - o.x, b.position.z - o.z) / maxf(dt, .001)
	b.sp = lerpf(b.sp, v.length(), minf(1, dt * 6))
	if v.length() > .4:
		b.yaw = lerp_angle(b.yaw, atan2(v.x, v.y), minf(1, dt * 8))
	if b is Beast:
		b.a.visible = true
		b.rotation.y = 0.
		Beast.legs(b.a, b.st, b.sp, dt)
	else:
		b.a.visible = b.position.distance_to(Game.P.position) < 58
		b.a.play("w_stand" if b.sp < .3 else "LightWalking" if b.sp < 2.4 else "LightRunning", .2, 1. if b.sp < .3 else b.sp / (1.4 if b.sp < 2.4 else 4.2))
	b.a.rotation.y = b.yaw
# --- the world side of a step ---
## The last enemy of a quest's last fight carries its reward.
func fell(f: Foe):
	for id in live:
		var L: Dictionary = live[id]
		if not f in L.foes or not Game.S.sq.has(id) or Game.S.sq[id].get("paid"):
			continue
		var w: String = all[id].get("item", "")
		if w == "" or w.begins_with("r:"):
			return
		var last := -1
		for i in all[id].steps.size():
			if all[id].steps[i].k in ["kill", "hold"]:
				last = i
		var s := step(id)
		if at(id) != last or (s.k == "hold" and L.w < s.waves.size() - 1) or L.foes.any(func(x): return x != f and is_instance_valid(x) and x.hp > 0):
			return
		Game.S.sq[id].paid = true
		Game.I.spoils.put(w, f.position)
func start(id: String):
	stop(id)
	var s := step(id)
	var L := {"props": [], "foes": [], "npc": [], "t": 0., "w": -1, "n": 0, "id": id}
	live[id] = L
	if not Oaths.here(all[id]): # his own story waits until he is back
		L.idle = true
		return
	var got: Array = Game.S.sq[id].got
	match s.k:
		"find":
			for i in s.at.size():
				if i in got or float(i) in got:
					if s.get("keep"):
						thing(s.look, s.at[i], L, true)
					continue
				var p := thing(s.looks[i] if s.has("looks") else s.look, s.at[i], L)
				p.label = s.act
				p.use = func(_p): found(id, i)
		"use":
			var p := thing(s.get("look", "none"), s.at, L)
			p.label = s.act
			p.use = func(_p): used(id)
		"order":
			for i in s.at.size():
				var p := thing("none", s.at[i], L)
				p.label = s.act
				p.use = func(_p): tune(id, i)
		"turn":
			if got.size() != s.at.size():
				got.clear()
				for q in s.at:
					got.append(int(q[2]))
			for i in s.at.size():
				var p := thing(s.look, s.at[i], L)
				p.label = s.act
				p.use = func(_p): turn(id, i)
			point(id, true)
		"sneak":
			var p := thing(s.look, s.at, L)
			p.label = s.act
			p.use = func(_p): used(id)
			L.go = true
			L.see = 0.
			for g in s.guards:
				var f: Folk = body([["raider", "raider2", "raider3"][L.npc.size() % 3], "Guard"], g[0], 0., false, L)
				f.yaw = atan2(g[1][0] - g[0][0], g[1][1] - g[0][1])
				f.set_meta("leg", 1)
				f.a.add_child(cone())
		"hold":
			for k in s.get("herd", []):
				var i: int = L.npc.size()
				body([k, ""], [s.at[0] + sin(i * 1.26) * 2.6, s.at[1] + cos(i * 1.26) * 2.6], 0., false, L).yaw = i * 1.9
		"fish":
			var p := thing("rod", s.at, L)
			p.label = "Fish"
			p.o.mine = 1
			p.use = func(_p): Game.ui.fish_start(func(_f): fished(id))
		"talk":
			if s.has("who"):
				var f: Folk = body(s.who, s.at, s.at[2], s.get("ghost", false), L)
				var p := thing("none", [f.position.x, f.position.z], L)
				p.label = "Talk to " + s.who[1]
				p.o.mine = 1
				p.use = func(_p): speak(id, f)
		"lead":
			var a: Vector3 = spot(all[id].by) if s.at is String else Vector3(s.at[0], 0, s.at[1])
			var c := []
			for k in ["who", "two"]:
				if s.has(k):
					c.append(body(s[k], [a.x + c.size() * 1.1, a.z + c.size() * .6], 0., false, L))
			var p := thing("none", [a.x, a.z], L)
			p.label = "Lead " + s.who[1]
			p.use = func(q): Game.I.unprop(q); L.props.erase(q); L.go = true; L.who = hero_(); tell(s.get("say", "Lead the way."), 6); Game.fx.play("talk")
		"race":
			var p := thing("ring", s.at, L)
			p.label = "Start the race"
			p.use = func(q): Game.I.unprop(q); L.props.erase(q); L.who = hero_(); ring(L, s, 0); L.t = s.sec; Game.fx.play("bell"); tell("Go!", 2)
		"chase":
			var o := Node3D.new()
			add_child(o)
			var a: Array = s.get("at", s.pts[0])
			o.position = Vector3(a[0], Game.H(a[0], a[1]) + 1.5, a[1])
			o.reset_physics_interpolation()
			if s.get("look") == "dove":
				dove(o)
			else:
				o.add_child(Game.I.shape(ball(.16), Boss.glow("#ffd890" if s.get("look") == "light" else "#9ad8ff", 5), Vector3.ZERO))
				var l := OmniLight3D.new()
				l.light_color = Color("#ffd890" if s.get("look") == "light" else "#9ad8ff")
				l.light_energy = 2.4
				l.omni_range = 8
				o.add_child(l)
			L.o = o
			L.n = 0
func stop(id: String):
	if not live.has(id):
		return
	var L: Dictionary = live[id]
	for p in L.props:
		if p in Game.I.props:
			Game.I.unprop(p)
	for f in L.foes:
		if is_instance_valid(f) and f.hp > 0:
			f.gone()
	for f in L.npc:
		if is_instance_valid(f):
			f.queue_free()
	if L.has("o"):
		L.o.queue_free()
	live.erase(id)
	if Game.ui.clock_id == id:
		Game.ui.clock(-1., "")
func all_start():
	for id in live.keys():
		stop(id)
	for id in Game.S.sq.keys():
		if id.begins_with("b"):
			all[id] = Bounty.make(id, int(Game.S.sq[id].get("lv", 2)), int(Game.S.sq[id].get("land", Lands.of(float(Game.S.pos[0])))))
	for id in Game.S.sq.keys():
		if all.has(id) and Lands.ready_(Lands.X[all[id].get("land", 0)]):
			start(id)
	# what was made stays
	for p in Game.I.props.duplicate():
		if p.o.has("made"):
			Game.I.unprop(p)
	for id in all:
		if all[id].get("bounty") or not Lands.ready_(Lands.X[all[id].get("land", 0)]):
			continue
		var n: int = all[id].steps.size() if fin(id) else at(id) if on(id) else 0
		for i in n:
			var s: Dictionary = all[id].steps[i]
			if s.get("keep"):
				for a in (s.at if s.at[0] is Array else [s.at]):
					thing(s.get("look", "none"), a, {}, true)
	var noll := person("Noll Harrow")
	if noll:
		noll.hide = on("w07") or fin("w07")
func reset_fights(): # after a defeat
	for id in live.keys():
		if step(id).k in ["kill", "hold", "race", "lead"] and not live[id].foes.any(func(f): return is_instance_valid(f) and Game.I.party.guarded(f.position.x, f.position.z)) and not (live[id].get("who") is Ally):
			start(id)
func found(id: String, i: int):
	var s := step(id)
	var got: Array = Game.S.sq[id].got
	got.append(i)
	if s.has("good") and not i in s.good: # it only looks like the right one
		Game.fx.play("bad")
		Game.fx.burst(Vector3(s.at[i][0], Game.H(s.at[i][0], s.at[i][1]) + .5, s.at[i][1]), 40, "#ff9ad0", 2.2, 1.6, .14, 1.4, 0)
		Game.P.hurt(Game.stat().hp * .08, Vector3(s.at[i][0], 0, s.at[i][1])) if hero_() == Game.P else null
		tell(s.bad, 5)
		start(id)
		Game.I.save()
		return
	Game.fx.play("ember" if s.look in ["candle", "lamp"] else "pick")
	var line: String = s.say[i] if s.has("say") else "%s %d of %d." % [s.item, got.size(), s.at.size()]
	tell(line, 5. if s.has("say") else 2.5)
	Game.fx.burst(Vector3(s.at[i][0], Game.H(s.at[i][0], s.at[i][1]) + .8, s.at[i][1]), 12, "#ffd27a", 1.6, 1.4, .07, .8, -1)
	if got.size() >= s.at.size() or s.has("good") and s.good.all(func(x): return x in got or float(x) in got):
		if s.has("say"):
			var t: String = s.get("then", "")
			next(id)
			tell(line + ("\n" + t if t else ""), 6)
		else:
			next(id)
	else:
		start(id)
		Game.I.save()
func used(id: String):
	var s := step(id)
	if s.has("sound"):
		Game.fx.play(s.sound)
	if hero_() == Game.P:
		Game.P.a.play("k_Interact", .15)
	if s.get("keep"):
		thing(s.get("look", "none"), s.at, {}, true)
	if id == "w12":
		Game.I.wilds.beacon()
	next(id)
func tune(id: String, i: int):
	var s := step(id)
	var got: Array = Game.S.sq[id].got
	Game.fx.play("bell", [.6, 1.5, .85, 1.2][i])
	if s.right[got.size()] == i:
		got.append(i)
		tell(s.at[i][2], 3)
		if got.size() == s.right.size():
			next(id)
	else:
		got.clear()
		Game.fx.play("bad")
		tell("%s That was wrong. Something is offended." % s.at[i][2], 4)
		foes(live[id], s.foes, hero_().position, s.lv, 9)
## A stone or a mirror is turned once, and with it whatever hangs on it.
func turn(id: String, i: int):
	var s := step(id)
	var L: Dictionary = live[id]
	if L.w > 0:
		return
	var got: Array = Game.S.sq[id].got
	for k in [i] + s.link[i]:
		got[k] = (int(got[k]) + 1) % int(s.n)
	Game.fx.play("bell", .7 + .1 * i)
	point(id)
	if got.all(func(x): return int(x) == 0):
		L.w = 1
		Game.fx.play("ward")
		await get_tree().create_timer(1.1).timeout
		if live.get(id) == L:
			next(id)
	else:
		if not L.has("told"):
			L.told = true
			tell(s.hint, 7)
		Game.I.save()
func point(id: String, now := false):
	var s := step(id)
	var got: Array = Game.S.sq[id].got
	for i in mini(got.size(), live[id].props.size()):
		var g: Node3D = live[id].props[i].g.get_node_or_null("arm")
		if g == null:
			continue
		var a := TAU * int(got[i]) / float(s.n)
		if now:
			g.rotation.y = a
		else:
			if a < g.rotation.y - .01:
				a += TAU
			var tw := g.create_tween().set_trans(Tween.TRANS_CUBIC)
			tw.tween_property(g, "rotation:y", a, .5)
			tw.tween_callback(func(): g.rotation.y = fposmod(a, TAU))
		g.get_node("lit").visible = int(got[i]) == 0
## What a guard can see: a pale fan on the ground in front of him.
const SIGHT := 8.5
const WIDE := .62
func cone() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 10:
		var a := -WIDE + 2. * WIDE * i / 10.
		var b := -WIDE + 2. * WIDE * (i + 1) / 10.
		for q in [Vector3.ZERO, Vector3(sin(b), 0, cos(b)) * SIGHT, Vector3(sin(a), 0, cos(a)) * SIGHT]:
			st.set_color(Color(1, 1, 1, .5 if q == Vector3.ZERO else .10))
			st.add_vertex(q)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mt_ := StandardMaterial3D.new()
	mt_.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt_.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt_.vertex_color_use_as_albedo = true
	mt_.albedo_color = Color("#ffcf5a")
	mt_.cull_mode = BaseMaterial3D.CULL_DISABLED
	mt_.no_depth_test = true
	m.material_override = mt_
	m.position.y = .22
	m.name = "cone"
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
func sneak(L: Dictionary, s: Dictionary, dt: float, id: String):
	var seen := false
	for i in L.npc.size():
		var b: Folk = L.npc[i]
		var g: Array = s.guards[i]
		var k: int = b.get_meta("leg")
		var to := Vector3(g[k][0], 0, g[k][1])
		var rest: float = b.get_meta("rest", 0.)
		var d := Vector2(to.x - b.position.x, to.z - b.position.z).length()
		if rest > 0.:
			b.set_meta("rest", rest - dt)
			b.sp = 0.
		elif d < .7:
			b.set_meta("rest", 1.4)
			b.set_meta("leg", (k + 1) % g.size())
		else:
			b.face(to, dt, 2.6)
			b.sp = lerpf(b.sp, 1.3 if absf(angle_difference(b.yaw, atan2(to.x - b.position.x, to.z - b.position.z))) < .5 else 0., minf(1, dt * 5))
			b.position += Vector3(sin(b.yaw), 0, cos(b.yaw)) * b.sp * dt
		b.position.y = Game.H(b.position.x, b.position.z)
		b.a.rotation.y = b.yaw
		b.a.visible = b.position.distance_to(Game.P.position) < 70
		b.a.play("w_stand" if b.sp < .3 else "LightWalking", .25)
		for h in [Game.P] + Game.I.party.allies.values():
			if not is_instance_valid(h) or h is Mate or h.dead > 0:
				continue
			var v := Vector2(h.position.x - b.position.x, h.position.z - b.position.z)
			var low: bool = h == Game.P and h.crouch
			if v.length() < 1.3 or v.length() < SIGHT * (.55 if low else 1.) and absf(angle_difference(b.yaw, atan2(v.x, v.y))) < WIDE:
				seen = true
				if h == Game.P:
					L.me = true
	L.see = clampf(L.see + (dt * 1.7 if seen else -dt * .8), 0., 1.)
	var c := Color("#ffcf5a").lerp(Color("#ff3a20"), L.see)
	for b in L.npc:
		b.a.get_node("cone").material_override.albedo_color = c
	if seen and not L.get("hey"):
		L.hey = true
		Game.fx.play("whisper", 1.4)
	if L.see <= 0.:
		L.hey = false
		L.me = false
	if L.see >= 1.:
		Game.fx.play("bad")
		tell("Somebody saw you. They have locked it again. Wait until they look away, and crouch: then they see only half as far.", 6)
		if L.get("me"):
			Game.P.unride()
			Game.I.go_to(Vector3(s.from[0], 0, s.from[1]))
		start(id)
func speak(id: String, f: Folk):
	var s := step(id)
	Game.ui.scene(f, s.get("npc", s.who[1] if s.has("who") else ""), s.lines, s.get("pick", []), func(k):
		if s.has("right") and k != s.right: # he can say it, but he cannot do it
			tell(s.no, 5)
			return
		Game.S.sq[id].pick = k
		next(id))
## --- making things ---
func body(w: Array, p: Array, yw: float, ghost: bool, L: Dictionary):
	if w[0] in ["dog", "sheep", "wolf", "deer", "horse1"]:
		var b := Beast.new().setup(w[0], Vector3(p[0], 0, p[1]), .78)
		b.hold = true
		add_child(b)
		if w[0] == "horse1": # Clover is an old grey
			for m in b.a.mats:
				m.set_shader_parameter("tint", Color(1.9, 2.7, 3.7))
		L.npc.append(b)
		return b
	var f := Folk.new().setup(w[0], p[0], p[1], yw, {"job": "w_stand", "story": true, "tint": Color(.62, .92, 1.35) if ghost else Color.WHITE, "s": .84 if w[1].begins_with("Elin") else .72 if w[1].begins_with("Wynn") or w[1] in Oaths.SMALL else 1.})
	f.soul = []
	if ghost:
		var l := OmniLight3D.new()
		l.light_color = Color("#8ad0ff")
		l.light_energy = 1.6
		l.omni_range = 5
		l.position.y = 1.4
		f.add_child(l)
	add_child(f)
	L.npc.append(f)
	var twin := person(w[1]) # the real Tomas is not in the village while he sits in the wood
	if twin and twin != f and twin.soul.size():
		twin.hide = true
		f.tree_exited.connect(func(): if is_instance_valid(twin): twin.hide = false)
	return f
func foes(L: Dictionary, kinds: Array, c: Vector3, lv: int, r: float, on_ := true, boss := []):
	var n := kinds.size() + (1 if boss.size() else 0)
	for i in n:
		var a := i * TAU / n + .7
		var x := c.x + sin(a) * r
		var z := c.z + cos(a) * r
		if Game.wet(x, z) > .6:
			x = c.x + sin(a) * r * .5
			z = c.z + cos(a) * r * .5
		var big := i == kinds.size()
		var k: String = kinds[i] if not big else boss[0] if boss[0] in ["sentry", "crawler", "hollow", "echo", "threadling", "cwolf", "sentinel", "stalker", "husk", "sandsentry", "croc", "marion", "drowner", "hound", "wail", "rime", "withered", "voidling", "graven", "clicker", "sporeling", "viner", "hornwasp", "orer", "geoscorp", "wreckser", "reefer", "lioness", "jackal", "icewraith", "salvor"] else "wolf" if boss[0].begins_with("wolf") else "revenant" if boss[0] == "revenant" else "raider"
		var f := Foe.new().setup(k, x, z, Game.I.foe_level(lv + 2) if not big else Game.rival(lv), on_)
		if big:
			f.grow(boss)
		Game.I.add_child(f)
		Game.I.push_out(f, .6)
		f.home = f.position
		f.job = "sq"
		f.reset_physics_interpolation()
		L.foes.append(f)
static func ball(r_: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r_
	m.height = r_ * 2
	m.radial_segments = 12
	m.rings = 6
	return m
static func bx(a: float, b: float, c: float) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = Vector3(a, b, c)
	return m
static func cyl(a: float, b: float, h: float, n := 10) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = a
	m.bottom_radius = b
	m.height = h
	m.radial_segments = n
	return m
static func flat(c: String, rough := .9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c)
	m.roughness = rough
	return m
## Small objects you find. Built from simple shapes and the same wood, stone and cloth as everything else.
func thing(look: String, p: Array, L: Dictionary, made := false) -> Dictionary:
	var g := Node3D.new()
	var M := func(n: String) -> Material: return load("res://mat/%s.tres" % n)
	var add := func(m: Mesh, mt_: Material, q := Vector3.ZERO, e := Vector3.ZERO):
		var s: MeshInstance3D = Game.I.shape(m, mt_, q)
		s.rotation = e
		g.add_child(s)
	var y := 1.2
	match look:
		"paw":
			for q in [[0, 0, .13], [-.12, .16, .06], [0, .2, .06], [.12, .16, .06]]:
				add.call(cyl(q[2], q[2], .02), flat("#2a1c12"), Vector3(q[0], .03, q[1]))
		"wheelbit":
			var tw := TorusMesh.new()
			tw.inner_radius = .34
			tw.outer_radius = .46
			add.call(tw, M.call("timber"), Vector3(0, .10, 0), Vector3(.12, 0, 0))
			for q in 3:
				add.call(bx(.84, .06, .07), M.call("timber"), Vector3(0, .10, 0), Vector3(.12, q * PI / 3, 0))
			for q in 6:
				add.call(bx(.09, .05, .16), M.call("iron"), Vector3(.55 + .10 * q, .05, .14 * sin(q * 1.9)), Vector3(0, q * .8, 0))
		"hoof":
			for q in 7:
				for s2 in [-1., 1.]:
					add.call(ball(.075), flat("#5a4028"), Vector3(.34 * sin(q * 2.4) * (1. + .12 * q) + s2 * .05, .02, .34 * cos(q * 2.4) * (1. + .12 * q)))
			for q in 2:
				add.call(bx(.05, .7, .05), M.call("timber"), Vector3(.9 * (q * 2 - 1), .3, -.3))
			add.call(bx(1.8, .05, .03), flat("#b03a28"), Vector3(0, .56, -.3))
		"cairn":
			for q in 5:
				add.call(bx(.56 - .08 * q, .17, .48 - .07 * q), M.call("sandst"), Vector3(.02 * sin(q * 2.), .08 + .17 * q, .02 * cos(q * 3.)), Vector3(0, q * .7, 0))
			add.call(bx(.05, .8, .05), M.call("timber"), Vector3(.42, .4, 0))
			add.call(bx(.40, .05, .05), M.call("timber"), Vector3(.42, .66, 0))
			y = 1.1
		"hollow", "hollow_on":
			for q in 14:
				add.call(bx(.30, .14, .22), M.call("sandst"), Vector3(1.0 * sin(q * .449), .05, 1.0 * cos(q * .449)), Vector3(0, q * .449, 0))
			add.call(cyl(.92, .92, .03, 18), flat("#6a4a2c"), Vector3(0, .04, 0))
			if look == "hollow_on":
				for q in 16:
					add.call(bx(.015, .015, .34), flat("#f4f0e4"), Vector3(.6 * sin(q * 2.4) * (q % 5 + 1) / 5., .07, .6 * cos(q * 2.4) * (q % 5 + 1) / 5.), Vector3(.1, q * 1.3, 0))
			y = .8
		"sailbit":
			for q in 3:
				add.call(bx(1.5 - .3 * q, .10, 1.0 - .15 * q), flat("#d8d0bc"), Vector3(.12 * q, .06 + .09 * q, .05 * q), Vector3(.06 * q, .5 * q, .05))
			add.call(bx(.34, .03, .34), flat("#b03028"), Vector3(.2, .31, .1), Vector3(0, .8, .05))
			y = .8
		"starfish":
			for q in 5:
				var a := q * TAU / 5.
				add.call(cyl(.015, .075, .30, 6), flat("#e8743a"), Vector3(.15 * sin(a), .07, .15 * cos(a)), Vector3(PI / 2, a, 0))
			add.call(ball(.085), flat("#f08a4a"), Vector3(0, .07, 0))
		"bottle":
			add.call(cyl(.09, .09, .28, 10), flat("#4a9a7a"), Vector3(0, .10, 0), Vector3(PI / 2, .6, .1))
			add.call(cyl(.03, .045, .14, 8), flat("#4a9a7a"), Vector3(.115, .115, .165), Vector3(PI / 2, .6, .1))
			add.call(cyl(.034, .034, .05, 7), flat("#b08a5a"), Vector3(.165, .12, .24), Vector3(PI / 2, .6, .1))
		"brass", "brass_on":
			add.call(cyl(.19, .21, .09, 16), M.call("gold"), Vector3(0, .06, 0))
			add.call(cyl(.16, .16, .02, 16), flat("#f0ead8"), Vector3(0, .115, 0))
			add.call(bx(.03, .012, .26), flat("#b03028"), Vector3(0, .13, 0), Vector3(0, .9 if look == "brass_on" else 0., 0))
			if look == "brass_on":
				add.call(ball(.04), Boss.glow("#8ae8ff", 2.6), Vector3(.0, .15, 0))
		"prop":
			for q in 2:
				add.call(bx(.24, .24, 2.4), M.call("timber"), Vector3(.16 * (1 - 2 * q), .13, 0), Vector3(0, .08 * (q * 2 - 1), 0))
			add.call(bx(.24, .24, 2.2), M.call("timber"), Vector3(0, .37, .05), Vector3(0, -.05, 0))
		"spike":
			add.call(bx(1.6, .10, .24), M.call("timber"), Vector3(0, .05, 0))
			for q in [-1., 1.]:
				add.call(cyl(.045, .05, .22, 6), M.call("iron"), Vector3(q * .52, .20, 0))
				add.call(bx(.075, .10, 3.2), M.call("iron"), Vector3(q * .52, .14, 0))
			y = .9
		"post_hand", "post_bare":
			for q in [-1.1, 1.1]:
				add.call(bx(.26, 2.6, .26), M.call("timber"), Vector3(q, 1.2, 0))
			add.call(bx(2.9, .28, .3), M.call("timber"), Vector3(0, 2.55, 0))
			add.call(bx(1.9, 2.3, .12), flat("#0a0706"), Vector3(0, 1.15, -.12))
			if look == "post_hand": # five fingers of chalk
				add.call(bx(.13, .13, .02), flat("#f0ece0"), Vector3(1.1, 1.50, .14))
				for q in 4:
					add.call(bx(.024, .12, .02), flat("#f0ece0"), Vector3(1.055 + .031 * q, 1.62, .14))
				add.call(bx(.024, .09, .02), flat("#f0ece0"), Vector3(1.02, 1.52, .14), Vector3(0, 0, .8))
			y = 2.2
		"rubble", "rubble_on":
			if look == "rubble_on": # somebody is knocking under it
				for q in 7:
					add.call(bx(.07, .06, .07), M.call("palest" if Lands.now() == 12 else "redst"), Vector3(1.0 * sin(q * .9 + .3), .10 + .22 * float(q % 3), 1.0 * cos(q * .9 + .3)), Vector3(q, q * .7, 0))
				add.call(ball(.10), Boss.glow("#ffc070", 2.2), Vector3(.05, .52, .12))
			for q in 9:
				add.call(bx(.4 + .1 * (q % 3), .3 + .08 * (q % 2), .42), M.call("palest" if Lands.now() == 12 else "redst"), Vector3(.42 * sin(q * 2.4) * (1. if q < 6 else .4), .14 + (.0 if q < 6 else .28), .42 * cos(q * 2.4) * (1. if q < 6 else .4)), Vector3(q * .7, q * 1.3, .3))
			y = .9
		"slipper":
			add.call(bx(.14, .06, .30), flat("#a02c24"), Vector3(0, .05, 0))
			add.call(ball(.085), flat("#a02c24"), Vector3(0, .09, .09))
			add.call(ball(.04), flat("#f0e4d0"), Vector3(0, .17, .12))
		"coil":
			for q in 3:
				var tr := TorusMesh.new()
				tr.inner_radius = .16
				tr.outer_radius = .27
				add.call(tr, M.call("hay"), Vector3(.02 * q, .06 + .09 * q, 0), Vector3(.05 * q, q, 0))
			y = .8
		"anchor":
			add.call(cyl(.13, .17, 1.3, 9), M.call("timber"), Vector3(0, .6, 0))
			for q in 4:
				add.call(cyl(.17, .17, .05, 10), M.call("hay"), Vector3(0, .72 + .07 * q, 0), Vector3(.12, 0, .08))
			y = 1.5
		"nest": # from above it is as white as the flowers
			for q in 10:
				var an := q * .63
				add.call(cyl(.02, .02, .30, 5), M.call("hay"), Vector3(sin(an) * .19, .07 + .03 * (q % 3), cos(an) * .19), Vector3(1.5, an + 1.2, 0))
			for q in 4:
				add.call(ball(.055), flat("#e8f0f4"), Vector3(.075 * cos(q * 1.57), .12, .075 * sin(q * 1.57)))
			add.call(ball(.08), flat("#3f7a9a"), Vector3(.16, .20, .02))
			add.call(ball(.05), flat("#e8b04a"), Vector3(.21, .28, .02))
		"wetfoot":
			for q in [[0., 0., 1.], [.20, .46, -1.]]:
				add.call(cyl(.055, .055, .02), Boss.glow("#9affc8", 1.1), Vector3(q[0], .03, q[1] + .10))
				add.call(cyl(.075, .075, .02), Boss.glow("#9affc8", 1.1), Vector3(q[0], .03, q[1] - .10))
				for z in 4:
					add.call(cyl(.022, .022, .02, 6), Boss.glow("#9affc8", 1.1), Vector3(q[0] + (z - 1.5) * .042, .03, q[1] - .21 + .008 * z * q[2]))
		"goat":
			var gt := Beast.new().setup("ibex", Vector3.ZERO, .9)
			gt.hold = true
			gt.position = Vector3(-1.1, 0, -1.4)
			gt.a.rotation.y = .6
			g.add_child(gt)
			y = 1.2
		"hoofglow":
			for q in [-1., 1.]:
				add.call(cyl(.035, .05, .02), Boss.glow("#d8f0ff", 2.2), Vector3(q * .045, .03, .03))
				add.call(cyl(.03, .04, .02), Boss.glow("#d8f0ff", 2.2), Vector3(q * .04, .03, -.07))
			y = .5
		"lampgold", "lampblue":
			add.call(bx(.07, 1.1, .07), M.call("timber"), Vector3(0, .55, 0))
			add.call(bx(.20, .05, .20), M.call("iron"), Vector3(0, 1.10, 0))
			add.call(ball(.09), Boss.glow("#ffc060" if look == "lampgold" else "#58a8ff", 4.), Vector3(0, 1.24, 0))
			add.call(bx(.24, .05, .24), M.call("iron"), Vector3(0, 1.40, 0))
			y = 1.7
		"stag": # he stands a little way off, and lets himself be looked at
			var sg := Beast.new().setup("deer", Vector3.ZERO, 1.35)
			sg.hold = true
			sg.position = Vector3(-4.0, Game.H(p[0] - 4., p[1] - 11.) - Game.H(p[0], p[1]), -11.)
			sg.a.rotation.y = .9
			for m in sg.a.mats:
				m.set_shader_parameter("tint", Color(2.3, 2.8, 3.2))
				m.set_shader_parameter("edge", Vector4(.5, .78, 1., 1.6))
			var sl := OmniLight3D.new()
			sl.light_color = Color("#bfe4ff")
			sl.light_energy = 2.2
			sl.omni_range = 7.
			sl.position = sg.position + Vector3(0, 2.2, 1.)
			g.add_child(sl)
			g.add_child(sg)
			y = 1.0
		"pawglow":
			for q in [[0, 0, .10], [-.09, .13, .045], [0, .16, .045], [.09, .13, .045]]:
				add.call(cyl(q[2], q[2], .02), Boss.glow("#8ff4ff", 1.6), Vector3(q[0], .03, q[1]))
		"ring_ok", "cup_bad": # they look the same from above. Look at the foot
			add.call(cyl(.035, .045, .52), M.call("stem"), Vector3(0, .26, 0))
			add.call(cyl(.05, .20, .10, 18), Boss.glow("#8a5af0", .9), Vector3(0, .56, 0))
			add.call(cyl(.20, .17, .02, 18), Boss.glow("#c8b0ff", 1.8), Vector3(0, .505, 0))
			if look == "ring_ok":
				add.call(cyl(.05, .10, .035, 16), flat("#f0e8f8"), Vector3(0, .37, 0))
			else:
				add.call(cyl(.13, .07, .12, 16), flat("#d890b8"), Vector3(0, .06, 0))
				add.call(ball(.075), flat("#e8b0cc"), Vector3(0, .10, 0))
			y = .95
		"jar":
			add.call(cyl(.10, .10, .24, 14), Boss.glow("#7af0ff", 1.5), Vector3(0, .16, 0))
			add.call(cyl(.11, .11, .05, 14), M.call("wood"), Vector3(0, .30, 0))
			y = .8
		"fox":
			var fx_ := Beast.new().setup("fox", Vector3.ZERO, 1.)
			fx_.hold = true
			fx_.position = Vector3(-1.6, 0, -2.4)
			fx_.a.rotation.y = .6
			g.add_child(fx_)
			y = 1.0
		"wool":
			for i in 5:
				add.call(ball(.16), flat("#e6decb", 1.), Vector3(sin(i * 1.3) * .2, .14, cos(i * 1.3) * .2))
		"carve", "rune":
			add.call(bx(.5, .34, .04), M.call("wood" if look == "carve" else "dstone"), Vector3(0, .7 if look == "carve" else .4, 0), Vector3(-.5, 0, 0))
			for i in 4:
				add.call(bx(.05, .14, .02), Boss.glow("#ffb060" if look == "carve" else "#7dffd0", 2.2), Vector3(-.15 + i * .1, .72 if look == "carve" else .42, .035), Vector3(-.5, 0, (i % 3 - 1) * .5))
		"hive":
			for i in 5:
				var r_: float = [.30, .34, .32, .25, .14][i]
				add.call(cyl(r_ * .92, r_, .15, 16), M.call("thatch"), Vector3(0, .55 + i * .14, 0))
			add.call(cyl(.05, .05, .02), flat("#120c08"), Vector3(0, .62, .335), Vector3(PI / 2, 0, 0))
			add.call(bx(.8, .08, .8), M.call("wood"), Vector3(0, .44, 0))
			for q in [[-.3, -.3], [.3, -.3], [-.3, .3], [.3, .3]]:
				add.call(bx(.07, .42, .07), M.call("wood"), Vector3(q[0], .2, q[1]))
			y = 1.7
		"herb", "rose":
			for i in 6:
				var a := i * 1.05
				add.call(cyl(.004, .012, .38, 5), flat("#3f6a30"), Vector3(sin(a) * .08, .18, cos(a) * .08), Vector3(cos(a) * .35, 0, -sin(a) * .35))
				add.call(ball(.045 if look == "herb" else .06), Boss.glow("#d8ecff", 1.4) if look == "herb" else flat("#a81c2c"), Vector3(sin(a) * .15, .36, cos(a) * .15))
		"iceflag":
			add.call(cyl(.012, .016, 1.7, 6), M.call("timber"), Vector3(0, .85, 0), Vector3(.05, 0, .04))
			add.call(bx(.46, .30, .015), flat("#c8342a"), Vector3(.24, 1.48, 0), Vector3(0, .12, .06))
			y = 1.9
		"icecrate":
			add.call(bx(.86, .62, .62), M.call("wood"), Vector3(0, .26, 0), Vector3(.10, .3, .08))
			for q in [-.3, .3]:
				add.call(bx(.07, .66, .66), M.call("timber"), Vector3(q * .95, .27, -q * .28), Vector3(.10, .3, .08))
			for q in 7:
				add.call(cyl(.0, .17, .5 + .1 * (q % 3), 5), M.call("glac"), Vector3(.55 * sin(q * .9), .16, .46 * cos(q * .9)), Vector3(.5 * cos(q * .9), 0, -.5 * sin(q * .9)))
		"icenet":
			for q in 7:
				add.call(bx(.018, .018, 1.3), M.call("hay"), Vector3(-.45 + .15 * q, .10 + .05 * sin(q * 1.7), 0), Vector3(.05 * sin(q), .10, 0))
				add.call(bx(1.1, .018, .018), M.call("hay"), Vector3(0, .11 + .05 * cos(q * 1.7), -.5 + .165 * q), Vector3(0, .10, .05 * cos(q)))
			for q in 5:
				add.call(ball(.06), flat("#b8442e"), Vector3(-.5 + .25 * q, .14, .66))
				add.call(bx(.07, .05, .26), M.call("silver"), Vector3(.32 * sin(q * 2.3), .15, .36 * cos(q * 2.3)), Vector3(0, q * 1.3, 0))
		"bellbit":
			add.call(cyl(.05, .20, .30, 14), flat("#5a8a72"), Vector3(0, .22, 0), Vector3(.5, .4, 0))
			add.call(cyl(.20, .23, .05, 14), flat("#6a9a80"), Vector3(0, .09, .07), Vector3(.5, .4, 0))
		"oarx":
			add.call(bx(.05, 1.8, .05), M.call("timber"), Vector3(0, .8, 0), Vector3(.06, 0, .08))
			add.call(bx(.22, .75, .05), M.call("wood"), Vector3(-.10, 1.8, .08), Vector3(.06, 0, .08))
			add.call(bx(.24, .06, .10), M.call("snow"), Vector3(-.13, 2.19, .10))
			y = 1.5
		"songbit", "songbit_on":
			var sm: Material = Boss.glow("#ffd8a0", 1.7) if look == "songbit_on" else M.call("held")
			for q in 5:
				add.call(cyl(.0, .15 - .015 * q, .62 - .06 * q, 6), sm, Vector3(.13 * sin(q * 1.3), 1.05, .13 * cos(q * 1.3)), Vector3(.7 * cos(q * 1.3), 0, -.7 * sin(q * 1.3)))
				add.call(cyl(.13 - .015 * q, .0, .55 - .06 * q, 6), sm, Vector3(.11 * sin(q * 1.3 + .6), .74, .11 * cos(q * 1.3 + .6)), Vector3(-.5 * cos(q * 1.3), 0, .5 * sin(q * 1.3)))
			y = 1.7
		"sack":
			add.call(ball(.3), M.call("cloth"), Vector3(0, .24, 0))
			add.call(cyl(.13, .07, .16), M.call("cloth"), Vector3(0, .54, 0))
		"barrel":
			add.call(cyl(.24, .24, .62, 14), M.call("wood"), Vector3(0, .31, 0))
			for q in [.12, .5]:
				add.call(cyl(.25, .25, .04, 14), M.call("iron"), Vector3(0, q, 0))
		"plank":
			for i in 3:
				add.call(bx(.24, .05, 1.7), M.call("wood"), Vector3(i * .1 - .1, .06 + i * .06, 0), Vector3(0, i * .3, 0))
		"boat":
			for q in [-1, 1]:
				add.call(bx(.02, .12, .42), flat("#efe7d2"), Vector3(q * .08, .12, 0), Vector3(0, 0, -q * .5))
			var pm := PrismMesh.new()
			pm.size = Vector3(.2, .2, .02)
			add.call(pm, flat("#f6f0de"), Vector3(0, .24, 0), Vector3(0, PI / 2, 0))
			g.position.y = .0
		"shards":
			for k in 4:
				add.call(cyl(.0, [.16, .10, .09, .08][k], [.9, .5, .45, .4][k]), load("res://mat/crys_%s.tres" % ["v", "c", "v", "r"][k]), Vector3(sin(k * 2.1) * .16 * signf(k), [.45, .24, .22, .2][k], cos(k * 2.1) * .16 * signf(k)))
		"candle":
			add.call(cyl(.05, .06, .34), M.call("wax"), Vector3(0, .17, 0))
			if made:
				add.call(ball(.05), M.call("flame"), Vector3(0, .42, 0))
				glow_(g, "#ffb060", 1.6, 5, .5)
		"lamp":
			if made:
				add.call(cyl(.15, .15, .34, 6), M.call("flame2"), Vector3(0, 1.24, 0))
				glow_(g, "#ffb765", 1.6, 7, 1.5)
			y = 2.4
		"ribbon":
			add.call(cyl(.015, .02, .8, 5), M.call("wood"), Vector3(0, .4, 0), Vector3(.1, 0, .1))
			add.call(bx(.30, .07, .01), flat("#2f62b8"), Vector3(.12, .72, 0), Vector3(0, 0, -.4))
			add.call(bx(.26, .07, .01), flat("#2f62b8"), Vector3(-.12, .70, 0), Vector3(0, 0, .5))
		"pot":
			add.call(cyl(.34, .22, .4, 16), M.call("iron"), Vector3(0, .35, 0))
			add.call(cyl(.31, .31, .03, 16), flat("#6a4020"), Vector3(0, .54, 0))
			add.call(cyl(.3, .34, .14), M.call("ember"), Vector3(0, .07, 0))
		"beam":
			for q in [-.9, .9]:
				add.call(cyl(.13, .15, 2.7 if made else .5, 8), M.call("log"), Vector3(q, 1.35 if made else .25, 0))
			if made:
				add.call(cyl(.14, .14, 2.3, 8), M.call("log"), Vector3(0, 2.72, 0), Vector3(0, 0, PI / 2))
				add.call(bx(.3, .12, .3), M.call("iron"), Vector3(-.9, 2.72, 0))
				add.call(bx(.3, .12, .3), M.call("iron"), Vector3(.9, 2.72, 0))
			else:
				add.call(cyl(.14, .14, 2.6, 8), M.call("log"), Vector3(0, .2, .5), Vector3(0, .5, PI / 2))
		"core":
			add.call(cyl(.5, .62, .4, 9), M.call("dstone"), Vector3(0, .2, 0))
			add.call(ball(.17), Boss.glow("#ff9a40", 3.4), Vector3(0, .72, 0))
			for i in 5:
				add.call(bx(.09, .09, .09), M.call("dstone"), Vector3(sin(i * 1.26) * .42, .7 + .1 * sin(i * 2.), cos(i * 1.26) * .42), Vector3(i, i * 2., 0))
			glow_(g, "#ff9a40", 2.4, 7, .9)
			y = 1.6
		"drift":
			for i in 5:
				add.call(ball([.9, .7, .75, .5, .55][i]), flat("#e8eef6", .8), Vector3([0, -.8, .8, -.3, .5][i], .1, [0, .2, .1, .7, .6][i]))
			add.call(bx(.9, 1.5, .1), M.call("wood"), Vector3(0, .8, -.35), Vector3(-.12, 0, .06))
			y = 2.
		"stone", "mirror", "star", "valve":
			add.call(cyl(.42, .55, .8, 9), M.call("dstone"), Vector3(0, .4, 0))
			var arm := Node3D.new()
			arm.name = "arm"
			g.add_child(arm)
			var lit := Node3D.new()
			lit.name = "lit"
			arm.add_child(lit)
			var put := func(to: Node3D, m: Mesh, mt_: Material, q := Vector3.ZERO, e := Vector3.ZERO):
				var n: MeshInstance3D = Game.I.shape(m, mt_, q)
				n.rotation = e
				to.add_child(n)
			var col: String = {"stone": "#ffc45a", "mirror": "#bfe0ff", "star": "#8ad8ff", "valve": "#ffc45a"}[look]
			if look == "valve":
				put.call(arm, cyl(.09, .12, 1.0, 9), M.call("iron"), Vector3(0, .5, 0))
				var wt := TorusMesh.new()
				wt.inner_radius = .34
				wt.outer_radius = .44
				put.call(arm, wt, M.call("iron"), Vector3(0, 1.1, .06), Vector3(PI / 2, 0, 0))
				for q in 3:
					put.call(arm, cyl(.03, .03, .78, 6), M.call("iron"), Vector3(0, 1.1, .06), Vector3(0, 0, q * PI / 3))
				put.call(lit, ball(.09), Boss.glow(col, 2.6), Vector3(0, 1.49, .10))
			elif look == "mirror":
				put.call(arm, bx(.9, 1.3, .08), M.call("iron"), Vector3(0, 1.5, 0))
				put.call(arm, bx(.76, 1.14, .02), flat("#9db4c4", .12), Vector3(0, 1.5, .05))
				put.call(lit, bx(.74, 1.1, .02), Boss.glow(col, 1.6), Vector3(0, 1.5, .065))
			else:
				var pm := PrismMesh.new()
				pm.size = Vector3(.5, .95, .2)
				put.call(arm, pm, M.call("dstone"), Vector3(0, 1.0, .25), Vector3(PI / 2, 0, 0))
				put.call(arm, cyl(.30, .36, .22, 9), M.call("dstone"), Vector3(0, .9, 0))
				pm = PrismMesh.new()
				pm.size = Vector3(.26, .6, .22)
				put.call(lit, pm, Boss.glow(col, 2.8), Vector3(0, 1.01, .28), Vector3(PI / 2, 0, 0))
				if look == "star":
					put.call(arm, ball(.13), Boss.glow(col, 1.6), Vector3(0, 1.25, 0))
			# where it has to point: a line on the ground
			add.call(bx(.10, .03, 1.5), Boss.glow(col, 1.2), Vector3(0, .05, 1.35))
			glow_(lit, col, 2.2, 6, 1.4)
			y = 2.5 if look == "mirror" else 1.9
		"swing":
			for q in [-.45, .45]:
				add.call(cyl(.10, .13, 3.2, 8), M.call("log"), Vector3(q * 3.2, 1.6, 0), Vector3(0, 0, q * .2))
				if made:
					add.call(cyl(.015, .015, 2.3, 5), M.call("cloth"), Vector3(q, 1.95, 0))
			add.call(cyl(.08, .08, 3.2, 8), M.call("log"), Vector3(0, 3.1, 0), Vector3(0, 0, PI / 2))
			if made:
				add.call(bx(1.1, .06, .34), M.call("wood"), Vector3(0, .8, 0))
			y = 2.2
		"helm":
			add.call(ball(.17), M.call("iron"), Vector3(0, .95, 0))
			add.call(cyl(.23, .23, .02, 16), M.call("iron"), Vector3(0, .92, 0))
			add.call(bx(.5, .8, .5), M.call("dstone"), Vector3(0, .4, 0))
		"letter":
			add.call(bx(.28, .02, .2), flat("#e8dcc0"), Vector3(0, .95, 0), Vector3(.5, .3, 0))
			add.call(bx(.7, .85, .4), M.call("dstone"), Vector3(0, .42, -.1))
		"crow":
			add.call(cyl(.05, .06, 1.9), M.call("log"), Vector3(0, .95, 0))
			add.call(bx(1.5, .3, .16), M.call("cloth"), Vector3(0, 1.45, 0))
			add.call(bx(.55, .8, .3), M.call("red"), Vector3(0, 1.2, 0))
			add.call(ball(.19), M.call("cloth"), Vector3(0, 1.85, 0))
			add.call(cyl(.10, .32, .22, 12), M.call("thatch"), Vector3(0, 2.05, 0))
			y = 2.7
		"scarf":
			add.call(bx(.7, .03, .2), M.call("red"), Vector3(0, .08, 0), Vector3(0, .5, .04))
			add.call(cyl(.02, .02, .8, 6), M.call("wood"), Vector3(.2, .1, .2), Vector3(PI / 2, .8, 0))
			add.call(bx(.05, .16, .22), M.call("iron"), Vector3(.5, .1, .45))
		"toy":
			add.call(ball(.09), M.call("wood"), Vector3(0, .5, 0))
			add.call(bx(.16, .24, .10), flat("#8a3a2a"), Vector3(0, .32, 0))
			for q in [-1, 1]:
				add.call(bx(.05, .2, .05), M.call("wood"), Vector3(q * .05, .10, 0))
				add.call(bx(.04, .2, .04), M.call("wood"), Vector3(q * .12, .34, 0), Vector3(0, 0, q * .5))
		"cage":
			for i in 9:
				var a := i * TAU / 9
				add.call(cyl(.03, .03, 1.9, 5), M.call("iron"), Vector3(sin(a) * .8, .95, cos(a) * .8))
			add.call(cyl(.86, .86, .10, 14), M.call("wood"), Vector3(0, 1.95, 0))
			var f := Actor.new(["f06", "f02", "f03"][absi(int(p[0])) % 3], Color.WHITE, false)
			f.crowd()
			g.add_child(f)
			f.play("k_Sit_Floor_Idle", 0)
			f.step(.4, 1)
			y = 2.5
		"shade":
			var f := Actor.new(["f03", "f16", "f04", "f07"][absi(int(p[1])) / 6 % 4], Color(.55, .9, 1.4), false)
			f.crowd()
			f.scale = Vector3.ONE * (.62 if f.kind == "f16" else 1.)
			g.add_child(f)
			f.play("w_mourn", 0)
			f.step(.6, 1)
			glow_(g, "#8ad0ff", 1.4, 4, 1.2)
			y = 2.3
		"glow":
			add.call(ball(.12), Boss.glow("#cfe8ff", 4), Vector3(0, .25, 0))
			glow_(g, "#bfe0ff", 2.4, 8, .8)
		"rod":
			add.call(cyl(.012, .025, 2.6, 6), M.call("wood"), Vector3(0, 1.1, .5), Vector3(.7, 0, 0))
			y = 1.8
		"ring":
			var t := TorusMesh.new()
			t.inner_radius = 2.1
			t.outer_radius = 2.35
			t.rings = 30
			t.ring_segments = 6
			add.call(t, Boss.glow("#ffc45a", 2.6), Vector3(0, 2.2, 0), Vector3(PI / 2, 0, 0))
			y = 2.2
	var o := {"node": g, "y": y, "mark": not made and look != "ring", "c": "#8ad0ff"}
	o["made" if made else "sq"] = 1
	var d := Game.I.prop(p[0], p[1], null if made else "", Callable(), o)
	if look == "spike": # it lies along the track
		g.rotation.x = atan2(Game.H(p[0], p[1] - 1.) - Game.H(p[0], p[1] + 1.), 2.)
	if look == "boat":
		g.position.y = maxf(g.position.y, -.56)
	if L.has("props"):
		L.props.append(d)
	return d
func glow_(g: Node3D, c: String, e: float, r_: float, y: float):
	var l := OmniLight3D.new()
	l.light_color = Color(c)
	l.light_energy = e
	l.omni_range = r_
	l.position.y = y
	l.distance_fade_enabled = true
	l.distance_fade_begin = 34
	l.distance_fade_length = 10
	g.add_child(l)
func dove(o: Node3D):
	var w := flat("#f2efe6")
	o.add_child(Game.I.shape(ball(.09), w, Vector3.ZERO))
	o.add_child(Game.I.shape(ball(.055), w, Vector3(0, .07, .10)))
	for q in [-1, 1]:
		var s: MeshInstance3D = Game.I.shape(bx(.30, .015, .14), w, Vector3(q * .19, .03, 0))
		s.set_meta("wing", q)
		o.add_child(s)
	o.add_child(Game.I.shape(bx(.04, .03, .02), flat("#2f62b8"), Vector3(0, -.08, .0)))
func ring(L: Dictionary, s: Dictionary, i: int):
	L.n = i
	var a: Array = s.pts[i]
	var p := thing("ring", a, L)
	p.label = null
	var b: Array = s.pts[mini(i + 1, s.pts.size() - 1)] if i < s.pts.size() - 1 else s.pts[i - 1]
	p.g.rotation.y = atan2(b[0] - a[0], b[1] - a[1])
	L.ring = p
## The film of a step, and where it plays: a hero's own memory, or one from the book of a land.
func reel(id: String) -> Array:
	return Lands.reel(int(all[id].land)).film(step(id).film) if step(id).has("film") else Oaths.film(id)
func stage_(id: String) -> Array:
	return step(id).at if step(id).has("film") else Oaths.STAGE[id]
# --- every step ---
func tick(dt: float):
	var P := Game.P
	var N := Game.I.party
	var up: bool = P.dead <= 0 or N.friends().any(func(k): return N.allies[k].dead <= 0)
	mt -= dt
	if mt <= 0:
		mt = .6
		signs()
	for id in live.keys():
		if not live.has(id):
			continue
		var L: Dictionary = live[id]
		if L.get("idle"):
			continue
		var s := step(id)
		match s.k:
			"sneak":
				sneak(L, s, dt, id)
			"film":
				if L.w < 0 and Game.I.state == "play" and Game.I.film == null and P.dead <= 0 and Lands.now() == int(all[id].land) and N.reach(stage_(id)[0], stage_(id)[1]) < 90.:
					L.w = 0
					P.unride()
					Film.run(reel(id), func(): if live.get(id) == L: next(id))
			"duel": # a villain of his own: he stands there until he is beaten
				if "mini:" + s.who in Game.S.ledger:
					next(id)
				elif L.w < 0:
					if N.reach(s.at[0], s.at[1]) < 16. and up and Game.I.state == "play" and Game.I.mini == null and Game.I.film == null and Game.I.home == null and Game.I.boss == null and Game.I.fight.is_empty():
						L.w = 0
						Game.I.meet_mini(s.who, Vector2(s.at[0], s.at[1]), 0., int(s.lv))
				elif Game.I.mini == null and Game.I.state == "play" and N.reach(s.at[0], s.at[1]) > 24.: # he won. You may come back
					L.w = -1
			"go":
				if N.reach(s.at[0], s.at[1]) < s.r:
					if s.get("night") and Game.life.n < .5:
						L.t -= dt
						if L.t <= 0:
							L.t = 20.
							tell("Too much daylight. Rest at a waystone or an inn until night.", 5)
					else:
						next(id)
			"kill":
				var d := N.reach(s.at[0], s.at[1])
				if L.w < 0:
					if d < 62 and up:
						L.w = 0
						foes(L, s.foes, Vector3(s.at[0], 0, s.at[1]), s.lv, 3.5 + s.foes.size() * .7, false, s.get("boss", []))
				elif d > 130:
					start(id)
				elif not L.foes.any(func(f): return is_instance_valid(f) and f.hp > 0):
					next(id)
			"hold":
				for b in L.npc:
					b.tick(dt)
				if L.w < 0:
					if N.reach(s.at[0], s.at[1]) < 13 and up:
						L.w = 0
						L.t = 1.5
						P.unride()
						N.shout("", s.t, 3)
						Game.fx.play("bell")
				elif L.t > 0:
					L.t -= dt
					if L.t <= 0:
						foes(L, s.waves[L.w], Vector3(s.at[0], 0, s.at[1]), s.lv, 17)
						Game.I.music()
				elif N.reach(s.at[0], s.at[1]) > 70:
					tell("You left. They will come back.", 3)
					start(id)
				elif not L.foes.any(func(f): return is_instance_valid(f) and f.hp > 0):
					L.w += 1
					L.foes.clear()
					if L.w >= s.waves.size():
						next(id)
						Game.I.music()
					else:
						L.t = 1.6
						tell("More of them. %d of %d." % [L.w + 1, s.waves.size()], 2.5)
			"lead":
				if L.get("go"):
					lead(L, s, dt, id)
				else:
					for b in L.npc:
						if b is Beast:
							b.tick(dt)
						else:
							b.tick(dt)
			"talk":
				for b in L.npc:
					b.tick(dt)
			"race":
				if L.t > 0:
					L.t -= dt
					var R: Node3D = L.who if is_instance_valid(L.get("who")) else P
					if R == P:
						Game.ui.clock(L.t, "%d of %d" % [L.n, s.pts.size()], id)
					var a: Array = s.pts[L.n]
					if Vector2(R.position.x - a[0], R.position.z - a[1]).length() < (5.5 if R.mounted or R is Ally else 3.5):
						Game.fx.play("gem")
						Game.fx.burst(R.position + Vector3.UP * 1.5, 24, "#ffc45a", 4, 1, .12, .8)
						Game.I.unprop(L.ring)
						L.props.erase(L.ring)
						if L.n + 1 >= s.pts.size():
							Game.ui.clock(-1., "")
							next(id)
						else:
							ring(L, s, L.n + 1)
					elif L.t <= 0:
						Game.ui.clock(-1., "")
						tell("Out of time. The first ring is waiting if you want another go.", 4)
						Game.fx.play("bad")
						start(id)
			"chase":
				var o: Node3D = L.o
				var a: Array = s.pts[L.n]
				var q := Vector3(a[0], Game.H(a[0], a[1]) + 1.7, a[1])
				var tm := Time.get_ticks_msec() * .001
				var fd := Vector2(q.x - o.position.x, q.z - o.position.z).length()
				if fd > .6:
					var v := (q - o.position).normalized() * minf(9., fd * 3 + 1) * dt
					o.position += v
					o.position.y = lerpf(o.position.y, Game.H(o.position.x, o.position.z) + 1.7 + minf(3., fd * .12) + .15 * sin(tm * 3), minf(1, dt * 4))
					o.rotation.y = lerp_angle(o.rotation.y, atan2(v.x, v.z), minf(1, dt * 6))
				elif N.reach(o.position.x, o.position.z) < 7:
					L.n += 1
					Game.fx.play("whisper", 1.6)
					if L.n >= s.pts.size():
						next(id)
						continue
				for c in o.get_children():
					if c.has_meta("wing"):
						c.rotation.z = c.get_meta("wing") * sin(tm * (18. if fd > .6 else 0.)) * .8
func lead(L: Dictionary, s: Dictionary, dt: float, id: String):
	var P: Node3D = L.who if is_instance_valid(L.get("who")) else Game.P # whoever took them along
	var to: Vector3 = spot(all[id].by) if s.to is String else Vector3(s.to[0], 0, s.to[1])
	var n := 0
	for b in L.npc:
		var d: float = b.position.distance_to(P.position)
		var jam: float = b.get_meta("jam", 0.) # no closer than a moment ago
		var was: float = b.get_meta("was", 0.)
		jam = jam + dt if d > 5 and P.speed < 1. and d > was - dt * .8 else maxf(0., jam - dt * .5)
		b.set_meta("was", d)
		b.set_meta("jam", jam)
		if d > 42 or jam > 1.6: # lost or stuck behind something: catch up out of sight
			b.set_meta("jam", 0.)
			var w: float = P.yaw + PI
			b.position = P.position + Vector3(sin(w + n * .3), 0, cos(w + n * .3)) * (12 if d > 42 else 3.4)
			Game.I.push_out(b, .6)
			b.reset_physics_interpolation()
		if b is Beast:
			b.follow(dt, P)
		else:
			b.a.visible = true
			b.go(P.position, dt, d, 2.5 + n * .8, minf(9. if s.get("fast") or P.mounted or P is Ally else 6., 1.6 + d * .7))
			b.a.play("w_stand" if b.sp < .3 else "LightWalking" if b.sp < 2.4 else "LightRunning", .2, 1. if b.sp < .3 else b.sp / (1.4 if b.sp < 2.4 else 4.2))
			b.position.y = Game.H(b.position.x, b.position.z)
			b.a.rotation.y = b.yaw
			b.a.shadow(d < 24)
		n += 1
	if s.has("ambush") and L.w < 0 and Vector2(P.position.x - s.ambush[1][0], P.position.z - s.ambush[1][1]).length() < 26:
		L.w = 0
		foes(L, s.ambush[0], P.position, s.ambush[2], 11)
		tell("Behind you!", 2)
	var b0: Node3D = L.npc[0]
	if Vector2(b0.position.x - to.x, b0.position.z - to.z).length() < 6.5 and not L.foes.any(func(f): return is_instance_valid(f) and f.hp > 0):
		next(id)
## A small sign over anybody with something to ask, or something to hear.
func signs():
	for f in Game.life.folk + (Ember.TALK.keys() + Deep.TALK.keys() + Sand.TALK.keys() + Marsh.TALK.keys() + Winter.TALK.keys() + Ash.TALK.keys() + Lands.every("TALK")).map(func(k): return Game.I.folk.get(k)).filter(func(x): return x != null):
		if f.soul.is_empty():
			continue
		var n: String = f.soul[1]
		var near: bool = f.a.visible and f.position.distance_to(Game.P.position) < 46
		if not near and not marks.has(n):
			continue
		var a := about(n) if near else []
		if a.is_empty() or a[0] == "wait":
			if marks.has(n):
				marks[n].queue_free()
				marks.erase(n)
			continue
		if not marks.has(n):
			var e := Sprite3D.new()
			e.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			e.shaded = false
			e.pixel_size = .0052
			f.add_child(e)
			e.position.y = 2.32 * f.a.scale.y
			marks[n] = e
		marks[n].texture = Ui.tx("ask" if a[0] == "new" else "quest")
		marks[n].modulate = Color("#ffd27a") if a[0] == "new" else Color("#8ad8ff") if a[0] == "step" else Color("#9dff9a")
## Where the yellow mark points for one quest.
func target(id: String) -> Vector3:
	var s := step(id)
	var P := Game.P.position
	var L: Dictionary = live.get(id, {})
	match s.k:
		"back":
			return spot(all[id].by)
		"find", "order":
			var b := Vector3.INF
			for i in s.at.size():
				if s.k == "find" and (i in Game.S.sq[id].got or float(i) in Game.S.sq[id].got):
					continue
				if s.k == "order" and i != s.right[mini(Game.S.sq[id].got.size(), s.right.size() - 1)]:
					continue
				var v := Vector3(s.at[i][0], 0, s.at[i][1])
				if b == Vector3.INF or v.distance_squared_to(P) < b.distance_squared_to(P):
					b = v
			return b
		"talk":
			return spot(s.npc) if s.has("npc") else Vector3(s.at[0], 0, s.at[1])
		"lead":
			if L.get("go"):
				return spot(all[id].by) if s.to is String else Vector3(s.to[0], 0, s.to[1])
			return spot(all[id].by) if s.at is String else Vector3(s.at[0], 0, s.at[1])
		"chase":
			return L.o.position if L.has("o") else Vector3(s.pts[0][0], 0, s.pts[0][1])
		"race":
			var a: Array = s.pts[L.n] if L.get("t", 0.) > 0 else s.at
			return Vector3(a[0], 0, a[1])
		"turn":
			for i in s.at.size():
				if int(Game.S.sq[id].got[i] if i < Game.S.sq[id].got.size() else 1) != 0:
					return Vector3(s.at[i][0], 0, s.at[i][1])
			return Vector3(s.at[0][0], 0, s.at[0][1])
		"film":
			return Vector3(stage_(id)[0], 0, stage_(id)[1])
	return Vector3(s.at[0], 0, s.at[1])
func words(id: String) -> Array:
	var s := step(id)
	var c := ""
	if s.k == "find":
		c = "%d of %d" % [Game.S.sq[id].got.size(), s.at.size()]
	elif s.k == "fish":
		c = "%d of %d" % [Game.S.sq[id].got.size(), s.n]
	elif s.k == "go" and s.get("night") and Game.life.n < .5:
		c = "only at night"
	elif s.k == "turn":
		c = "%d of %d" % [Game.S.sq[id].got.filter(func(x): return int(x) == 0).size() if Game.S.sq[id].got.size() == s.at.size() else 0, s.at.size()]
	if not Oaths.here(all[id]):
		return ["Change to %s to go on with this" % Heroes.name_(all[id].hero), ""]
	return [s.t, c]
