class_name Party extends Node
## Playing the story with friends on the same Wi-Fi or on one phone's hotspot. No internet, no accounts.
## The host's phone thinks for the enemies and keeps the story. Every phone moves its own hero and decides for itself whether it was hit.
const PORT := 47621
const FIND := 47622
const MOST := 8
var on := false
var host := false
var allies := {} # peer number -> Ally
var me := "Kael"
var code := ""
var note := "" # what went wrong, in plain words
var games := {} # address -> {"n": name, "w": where in the story, "c": how many, "t": last heard}
var mine := {} # this player's own place in the story, kept safe while visiting
var peer: ENetMultiplayerPeer
var udp: PacketPeerUDP
var looking := false
var look_t := 0.
var pose_t := 0.
var foe_t := 0.
var slow_t := 0.
var count := 0 # motions started, so a repeated one is seen as new
var foes := {} # number -> Foe (on the host: ours, elsewhere: copies)
var next_id := 0
var waiting := Callable()
var ready_ := {}
var wait_t := 0.
var help_t := 0.
var down_t := 0.
var last_world := ""
const WORLD := ["step", "prog", "time", "day", "side", "job", "sq", "sqd", "track", "pos"]
func _ready():
	name = "Party"
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(func(_id): pass)
	multiplayer.peer_disconnected.connect(left)
	multiplayer.connected_to_server.connect(func(): hello.rpc_id(1, {"v": ver(), "n": me}))
	multiplayer.connection_failed.connect(func(): stop(); refill(); note = "Couldn’t reach that game. Are both phones on the same Wi-Fi or hotspot?"; Game.ui.friends_changed())
	multiplayer.server_disconnected.connect(func(): goodbye("Your friend closed the game."))
static func ver() -> String:
	return str(ProjectSettings.get_setting("application/config/version"))
## Villains and bosses: twice the health for two, and more for every friend after that.
func tough() -> float:
	if not on or allies.is_empty():
		return 1.
	return (2. if live() else 1.6) + .6 * (allies.size() - 1) # a companion is no player, so the first one costs less
func crowd() -> float: # ordinary enemies
	return 1. + .4 * allies.size() if on else 1.
func sharp() -> float:
	return (1.25 if live() else 1.1) if on and allies.size() and (Game.I.boss or Game.I.mini or (is_instance_valid(Game.I.legend) and Game.I.legend.awake)) else 1.
## Real people who joined, without the companions.
func friends() -> Array:
	return allies.keys().filter(func(k): return k > 0)
func mates() -> Array:
	return allies.values().filter(func(p): return p is Mate)
## True when another phone is in the game. With companions only, the pause button really pauses.
func live() -> bool:
	return on and (guest() or friends().size() > 0)
## Nobody comes or goes in the middle of a fight: a villain's health is counted when it begins.
func fighting() -> bool:
	var G := Game.I
	return G.boss != null or G.mini != null or not G.fight.is_empty() or (is_instance_valid(G.legend) and G.legend.awake)
## Companions for the empty places. Works with friends and alone, with or without Wi-Fi.
func fill(n: int):
	if guest():
		return
	n = clampi(n, 0, MOST - 1 - friends().size())
	Game.S.mates = n
	if n > 0 and not on:
		on = true
		host = true
		foes = {}
		last_world = ""
	for p in mates():
		if p.num > n:
			drop_mate(p.peer)
	for i in range(1, n + 1):
		if not allies.has(-i):
			var p := Mate.new()
			p.peer = -i
			p.num = i
			p.hero = spare(i)
			p.who = Heroes.name_(p.hero)
			Game.I.add_child(p)
			allies[-i] = p
			p.rally(true)
			if peer:
				newcomer.rpc(-i, p.who)
	if n == 0 and on and peer == null:
		stop()
	Game.ui.friends_changed()
## Which hero takes this empty place: one that nobody plays.
func spare(i: int) -> String:
	var used := [Heroes.mine()]
	for k in allies:
		if k != -i:
			used.append(allies[k].hero)
	for h in Heroes.JOIN:
		if not h in used:
			return h
	return Heroes.JOIN[(i - 1) % 8]
## The player has become somebody else: a companion who was that hero makes room.
func recast():
	for p in mates():
		if p.hero == Heroes.mine() or friends().any(func(k): return allies[k].hero == p.hero):
			p.hero = spare(p.num)
			p.who = Heroes.name_(p.hero)
			p.gear = ""
			p.fit()
## Another hero's skill, seen on this phone.
@rpc("any_peer", "reliable") func cast_(n: String, yw: float):
	var w = allies.get(multiplayer.get_remote_sender_id())
	if w and is_finite(yw) and Heroes.MOVES.has(w.hero) and Heroes.MOVES[w.hero].has(n) and w.position.distance_to(Game.P.position) < 60:
		w.yaw = yw
		for g in w.a.gear:
			if g is Heroes.Float:
				g.kick = 1.
		Heroes.after(float(Heroes.MOVES[w.hero][n].hit[0]), w, show_cast.bind(w, n))
func show_cast(w, n: String):
	if is_instance_valid(w) and Heroes.MOVES.has(w.hero) and Heroes.MOVES[w.hero].has(n):
		Heroes.beat(w, w.hero, n)
@rpc("any_peer", "reliable") func ail_(id: int, kind: String, sec: float):
	if host and foes.has(id) and is_instance_valid(foes[id]) and kind in ["slow", "hold", "mark"] and is_finite(sec):
		if kind == "mark" or Heroes.small(foes[id]):
			foes[id].set_meta(kind, Heroes.now + clampf(sec, 0., 8.))
@rpc("any_peer", "reliable") func aid_(heal: float, shield: float, sec: float):
	var w = allies.get(multiplayer.get_remote_sender_id())
	if w and is_finite(heal) and is_finite(shield) and is_finite(sec) and w.position.distance_to(Game.P.position) < 20:
		Heroes.take(clampf(heal, 0., .5), clampf(shield, 0., .4), clampf(sec, 0., 8.))
## Bring the companions back after a door that didn't open, or a game that closed.
func refill():
	if Game.S.size():
		fill(int(Game.S.get("mates", 0)))
func drop_mate(id: int):
	if allies.has(id):
		allies[id].queue_free()
		allies.erase(id)
		if peer:
			bye_.rpc(id)
func rally(full := false):
	for p in mates():
		p.rally(full)
## An enemy's blow, for the companions.
func struck(ty: int, x: float, z: float, size: float, yw: float, w: float, dmg: float, from: Vector3, big: bool):
	for p in mates():
		if Fx.inside(ty, x, z, size, yw, w, p.position):
			p.hurt(dmg * sharp(), from, big)
func guest() -> bool:
	return on and not host
static func clean(s) -> String:
	var o := ""
	for ch in str(s).left(16):
		if ch.unicode_at(0) >= 32 and not ch in "[]<>{}\\\"":
			o += ch
	return o.strip_edges() if o.strip_edges() != "" else "Friend"
# --- finding each other ---
static func addresses() -> Array:
	var l := []
	for a in IP.get_local_addresses():
		if a.count(".") == 3 and (a.begins_with("192.168.") or a.begins_with("10.") or (a.begins_with("172.") and int(a.get_slice(".", 1)) in range(16, 32))):
			l.append(a)
	l.sort_custom(func(x, y): return x.begins_with("192.168.") and not y.begins_with("192.168."))
	return l
func open_game() -> bool:
	var n := int(Game.S.get("mates", 0))
	stop()
	peer = ENetMultiplayerPeer.new()
	if peer.create_server(PORT, MOST - 1) != OK:
		peer = null
		note = "Couldn’t open a game on this phone. Close other copies and try again."
		fill(n)
		return false
	multiplayer.multiplayer_peer = peer
	on = true
	host = true
	foes = {}
	last_world = ""
	var a := addresses()
	code = "" if a.is_empty() else "%s-%s" % [a[0].get_slice(".", 2), a[0].get_slice(".", 3)]
	note = "" if a.size() else "This phone isn’t on Wi-Fi. Turn on Wi-Fi or your hotspot, then open the game again."
	udp = PacketPeerUDP.new()
	if udp.bind(FIND) != OK:
		udp = null
	fill(n)
	return true
func search(go: bool):
	if go == looking:
		return
	looking = go
	games = {}
	look_t = 0.
	if udp and not (host and peer):
		udp.close()
		udp = null
	if go and not (host and peer):
		udp = PacketPeerUDP.new()
		udp.set_broadcast_enabled(true)
		udp.bind(0)
## Knock on every door of the home network. Only this game answers.
func knock():
	var q := JSON.stringify({"g": "er", "v": ver()}).to_utf8_buffer()
	for a in addresses() + (["127.0.0.1"] if Game.I.testing else []):
		var b: String = a.left(a.rfind(".") + 1)
		for i in range(1, 255):
			if udp.set_dest_address(b + str(i), FIND) == OK:
				udp.put_packet(q)
func listen():
	while udp and udp.get_available_packet_count() > 0:
		var p := udp.get_packet()
		var ip := udp.get_packet_ip()
		var pt := udp.get_packet_port()
		if p.size() > 400 or ip == "":
			continue
		var d = JSON.parse_string(p.get_string_from_utf8())
		if not d is Dictionary or d.get("g") != "er":
			continue
		if host and peer:
			if not d.has("n"):
				udp.set_dest_address(ip, pt)
				udp.put_packet(JSON.stringify({"g": "er", "v": ver(), "n": me, "w": Game.I.q().ch if Game.S.size() else "", "c": friends().size() + 1}).to_utf8_buffer())
		elif d.has("n"):
			games[ip] = {"n": clean(d.n), "w": str(d.get("w", "")).left(40), "c": int(d.get("c", 1)), "v": str(d.get("v", "")).left(12), "t": 6.}
			Game.ui.friends_changed()
func by_code(c: String) -> bool:
	var q := c.strip_edges().replace(" ", "-").replace(".", "-").split("-", false)
	var a := addresses()
	if q.size() != 2 or not q[0].is_valid_int() or not q[1].is_valid_int() or int(q[0]) > 255 or int(q[1]) > 255 or a.is_empty():
		note = "The code is two numbers, like 43-1." if a.size() else "Turn on Wi-Fi first."
		return false
	return join("%s.%s.%d.%d" % [a[0].get_slice(".", 0), a[0].get_slice(".", 1), int(q[0]), int(q[1])])
func join(ip: String) -> bool:
	if Game.I.load_save().is_empty() and Game.S.is_empty():
		note = "Start your own story first, then join. Your hero comes with you."
		return false
	stop()
	peer = ENetMultiplayerPeer.new()
	if peer.create_client(ip, PORT) != OK:
		peer = null
		note = "That address doesn’t work."
		return false
	multiplayer.multiplayer_peer = peer
	note = "Knocking…"
	return true
func stop():
	for p in allies.values():
		p.queue_free()
	allies = {}
	if guest():
		for f in foes.values():
			if is_instance_valid(f):
				f.queue_free()
	foes = {}
	on = false
	host = false
	waiting = Callable()
	if udp:
		udp.close()
		udp = null
	looking = false
	if peer:
		peer.close()
		peer = null
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
func left(id: int):
	if allies.has(id):
		Game.ui.say("%s left." % allies[id].who, 3)
		allies[id].queue_free()
		allies.erase(id)
		ready_.erase(id)
	if host:
		bye_.rpc(id)
	Game.ui.friends_changed()
@rpc("authority", "reliable") func bye_(id: int):
	if allies.has(id):
		Game.ui.say("%s left." % allies[id].who, 3)
		allies[id].queue_free()
		allies.erase(id)
## Back to one's own story, at one's own place in it, with everything earned on the way.
func goodbye(why := ""):
	var was := guest()
	var s := own() if was and mine.size() else {}
	stop()
	if s.size():
		mine = {}
		var G := Game.I
		if G.boss:
			G.end_boss()
		G.mini = null
		G.legend = null
		if G.film:
			G.film.skip()
		G.begin(s)
		G.save()
	if why:
		Game.ui.toast("Playing alone again", why, 4)
	Game.ui.friends_changed()
## What this player's save should say: their own story, but with the experience, gold and things won together.
func own() -> Dictionary:
	var s := Game.S.duplicate(true)
	for k in WORLD:
		if mine.has(k):
			s[k] = mine[k].duplicate(true) if mine[k] is Array or mine[k] is Dictionary else mine[k]
	return s
# --- coming in ---
@rpc("any_peer", "reliable") func hello(d):
	if not host or not d is Dictionary:
		return
	var id := multiplayer.get_remote_sender_id()
	if str(d.get("v")) != ver():
		no.rpc_id(id, "You need the same version of the game (%s)." % ver())
		return
	if friends().size() >= MOST - 1 or Game.I.state in ["load", "title"]:
		no.rpc_id(id, "That game is full." if friends().size() >= MOST - 1 else "Your friend hasn’t started playing yet.")
		return
	var n := clean(d.get("n", "Friend"))
	if allies.size() >= MOST - 1: # a companion gives its place to a friend
		drop_mate(-mates().size())
		Game.S.mates = mates().size()
	var list := {1: me}
	for k in allies:
		list[k] = allies[k].who
	var P := Game.P
	welcome.rpc_id(id, {"w": world_(), "l": list, "p": [P.position.x, P.position.z], "boss": Game.I.boss != null or Game.I.mini != null})
	newcomer.rpc(id, n)
	add(id, n)
	for k in foes:
		if is_instance_valid(foes[k]):
			born_.rpc_id(id, paper(foes[k]))
	last_world = ""
	Game.ui.toast(n + " joined", "Bosses are twice as strong now, and prizes are shared by damage.", 4)
	Game.fx.play("gem")
	Game.ui.friends_changed()
@rpc("authority", "reliable") func no(why: String):
	stop()
	refill()
	note = why.left(120)
	Game.ui.friends_changed()
func add(id: int, n: String):
	if id == multiplayer.get_unique_id() or allies.has(id):
		return
	var p := Ally.new()
	p.peer = id
	p.who = n
	Game.I.add_child(p)
	allies[id] = p
	p.position = Game.P.position
	p.to = p.position
@rpc("authority", "reliable") func newcomer(id: int, n: String):
	if on:
		add(id, clean(n))
		if id != multiplayer.get_unique_id():
			Game.ui.say("%s joined." % clean(n), 3)
@rpc("authority", "reliable") func welcome(d: Dictionary):
	var G := Game.I
	mine = Game.S.duplicate(true) if Game.S.size() and not G.state in ["title", "load"] else G.load_save()
	var s := mine.duplicate(true)
	s.merge(d.w, true)
	s.sq = {}
	s.job = null
	s.track = "main"
	s.pos = [d.p[0] + 1.6, d.p[1] + 1.2]
	on = true
	host = false
	looking = false
	foes = {}
	Game.ui.close_all()
	G.begin(s)
	for k in d.l:
		add(k, clean(d.l[k]))
	note = ""
	Game.ui.toast("You joined %s" % clean(d.l[1]), "Your hero, level and things come with you. What you win is yours to keep.", 5)
	if d.boss:
		Game.ui.say("They are fighting a villain. Hurry.", 4)
# --- the story ---
func world_() -> Dictionary:
	var S := Game.S
	return {"step": S.step, "prog": S.prog, "time": S.time, "day": S.day, "side": S.side}
func share_world():
	var G := Game.I
	var w := {"step": Game.S.step, "prog": Game.S.prog, "alarm": Game.life.alarm, "quest": ""}
	if Game.S.track != "main" and Quests.on(Game.S.track):
		w.quest = G.quests.all[Game.S.track].t + ": " + G.quests.words(Game.S.track)[0]
	var t := JSON.stringify(w)
	if t != last_world:
		last_world = t
		world.rpc(w)
	clock.rpc(Game.S.time, int(Game.S.day))
var quest := "" # the side quest the host is following
@rpc("authority", "unreliable") func clock(t: float, d: int):
	if on:
		Game.S.time = t
		Game.S.day = d
@rpc("authority", "reliable") func world(w: Dictionary):
	if not guest():
		return
	var S := Game.S
	var G := Game.I
	Game.life.alarm = w.alarm
	quest = str(w.quest).left(160)
	var n := clampi(int(w.step), 0, Game.D.QUEST.size() - 1)
	var again: bool = n != S.step or w.prog != S.prog
	if n > S.step:
		var a: Dictionary = G.q()
		for i in range(S.step, n):
			var q: Dictionary = Game.D.QUEST[i]
			G.grant("step:" + q.id, {"xp": q.xp, "gold": 20 + 8 * i if q.xp else 0})
			if int(mine.get("step", -1)) == i: # it counts in your own story too
				mine.step = i + 1
				mine.prog = []
		Chapters.tell(a, S.step)
		for i in range(S.step, n):
			G.epilogue(i)
		S.step = n
		if G.q().ch != a.ch:
			Game.ui.toast(G.q().ch, G.q().text, 4.5)
		Game.fx.play("gem")
		G.save()
	S.step = n
	S.prog = w.prog.map(func(x): return int(x) if x is float else x)
	if again:
		G.setup()
## A guest touched something that belongs to the story.
@rpc("any_peer", "reliable") func ask(p: Vector3):
	if not host:
		return
	for q in Game.I.props.duplicate():
		if q.o.has("q") and q.label != null and q.use.is_valid() and q.pos.distance_to(p) < 1. and Game.I.q().kind != "boss":
			q.use.call(q)
			return
@rpc("any_peer", "reliable") func met(id: String):
	var q := Game.I.q()
	if host and q.kind == "talk" and id in q.who and not id in Game.S.prog:
		Game.S.prog.append(id)
		if Game.S.prog.size() >= q.who.size():
			Game.I.advance()
# --- waiting until everybody has seen the film ---
func gather(f: Callable):
	if not live():
		f.call()
		return
	waiting = f
	if host:
		ready_[1] = true
		wait_t = 60.
		Game.ui.say("Waiting for your friends…", 4)
	else:
		set_ready.rpc_id(1)
		Game.ui.say("Waiting for the others…", 4)
@rpc("any_peer", "reliable") func set_ready():
	ready_[multiplayer.get_remote_sender_id()] = true
@rpc("authority", "reliable", "call_local") func all_go():
	ready_ = {}
	var f := waiting
	waiting = Callable()
	if f.is_valid():
		f.call()
@rpc("authority", "reliable") func meet(k: String, p: Vector2, yw: float):
	if guest() and Mini.WHO.has(k):
		Game.I.meet_mini(k, p, yw, 1)
@rpc("authority", "reliable") func boss_():
	if guest() and Game.I.boss == null:
		Game.I.start_boss()
@rpc("authority", "reliable") func lose():
	if guest():
		if Game.I.mini:
			Game.I.mini = null
		Game.P.dead = 0
		Game.I.respawn()
@rpc("authority", "reliable") func line_(who: String, t: String):
	if guest() and t.length() < 160:
		Game.I.voice(Game.I.mini if Game.I.mini and is_instance_valid(Game.I.mini) and Game.I.mini.c.name == who else Game.I.boss if who in ["Morthael", "Vespera"] else null, who, t, false)
@rpc("authority", "reliable") func mini_end(k: String, p: Vector3):
	if guest() and Mini.WHO.has(k):
		Game.I.mini_won(k, p)
# --- enemies ---
func paper(f: Foe) -> Dictionary:
	return {"id": f.nid, "c": "hunt" if f is Hunts else "mini" if f is Mini else "foe", "k": f.id if f is Hunts else f.type, "lv": f.level, "x": f.position.x, "z": f.position.z, "y": f.yaw, "e": f.elite, "hp": f.hp, "top": f.top, "a": f.awake}
@rpc("authority", "reliable") func born_(d: Dictionary):
	if not guest() or foes.has(d.id):
		return
	var f: Foe
	match d.c:
		"mini":
			f = Game.I.mini if Game.I.mini and is_instance_valid(Game.I.mini) and Game.I.mini.nid == 0 else null
			if f == null:
				f = Mini.new().born(d.k, d.x, d.z, d.lv, d.y)
				Game.I.mini = f
				Game.I.add_child(f)
		"hunt":
			f = Hunts.new().from_list(d.k)
			Game.I.legend = f
			f.position = Vector3(d.x, Game.H(d.x, d.z), d.z)
			Game.I.add_child(f)
		_:
			if not Foe.KIND.has(d.k):
				return
			f = Foe.new().setup(d.k, d.x, d.z, d.lv, d.a)
			if d.e.size() == 4:
				f.grow(d.e)
			Game.I.add_child(f)
	f.remote = true
	f.nid = d.id
	f.hp = d.hp
	f.top = d.top
	f.npos = f.position
	f.nyaw = d.y
	f.reset_physics_interpolation()
	foes[d.id] = f
@rpc("authority", "reliable") func gone_(id: int):
	if guest() and foes.has(id):
		if is_instance_valid(foes[id]):
			foes[id].queue_free()
		foes.erase(id)
## It fell. "l" is what this player gets for it.
@rpc("authority", "reliable") func fell_(id: int, l: Array, xp: int, legend: String):
	if not guest() or not foes.has(id):
		return
	var f = foes[id]
	foes.erase(id)
	if not is_instance_valid(f):
		return
	f.fall()
	for w in l:
		Game.I.spoils.put(str(w), f.position)
	if legend != "" and Hunts.LIST.has(legend):
		Game.S.legend[legend] = int(Game.S.day) + 3
		Game.S.dia += 1
		if not legend in Game.S.trophies and not Hunts.LIST[legend].charm in Game.S.charms:
			Game.I.spoils.put("l:" + legend, f.position)
		Deeds.add("legend_" + legend)
	Game.I.add_xp(clampi(xp, 0, 20000))
	Deeds.add("deer" if f.c.get("prey") else "foes")
	Deeds.check()
func fell(f: Foe, xp: int): # on the host
	if not host or f.nid == 0:
		return
	foes.erase(f.nid)
	for id in friends():
		var l := []
		var lg := ""
		if f is Hunts:
			lg = f.id
			l = f.prizes().get(str(id), [])
		elif not f is Mini and allies[id].position.distance_to(f.position) < 90:
			l = Spoils.roll(f)
		fell_.rpc_id(id, f.nid, l, xp if allies[id].position.distance_to(f.position) < 120 else 0, lg)
func acted(f: Foe, n: String, blend: float, speed: float, from: float, again: bool):
	if host and (again or f.get_meta("said", "") != n):
		f.set_meta("said", n)
		act_.rpc(f.nid, n, blend, speed, from, again)
@rpc("authority", "reliable") func act_(id: int, n: String, blend: float, speed: float, from: float, again: bool):
	if guest() and foes.has(id) and is_instance_valid(foes[id]):
		foes[id].act(n, blend, speed, from, again)
@rpc("any_peer", "reliable") func hit_(id: int, n: int, st: int):
	if not host or not foes.has(id) or not is_instance_valid(foes[id]):
		return
	var f = foes[id]
	var who := multiplayer.get_remote_sender_id()
	if f.hp <= 0 or not allies.has(who) or allies[who].position.distance_to(f.position) > 16:
		return
	n = clampi(n, 0, int(60 + allies[who].level * 90))
	f.dealt[str(who)] = f.dealt.get(str(who), 0) + mini(n, int(f.hp))
	f.hp -= n
	f.who = allies[who] if randf() < .5 else f.who
	f.on_hit(clampi(st, 0, 6))
	if f.hp <= 0:
		f.die()
@rpc("any_peer", "reliable") func hit_boss(n: int, seal: int):
	var b := Game.I.boss
	var who := multiplayer.get_remote_sender_id()
	if not host or b == null or b.over or not allies.has(who):
		return
	if seal >= 0:
		for o in b.seals.duplicate():
			if o.i == seal:
				o.hp -= 1
				o.on_hit(0)
				if o.hp <= 0:
					o.die()
		return
	b.dealt[str(who)] = b.dealt.get(str(who), 0) + n
	b.hp -= clampi(n, 0, int(60 + allies[who].level * 90))
	b.on_hit(0)
	if b.hp <= 0:
		b.die()
@rpc("any_peer", "reliable") func cleanse(i: int):
	var b := Game.I.boss
	if host and b and i >= 0 and i < b.graves.size() and b.graves[i].visible:
		b.cleanse(b.graves[i])
func send_blow(ty: int, x: float, z: float, size: float, yw: float, w: float, dmg: float, from: Vector3, big: bool):
	blow_.rpc(ty, x, z, size, yw, w, dmg, from, big)
@rpc("authority", "reliable") func blow_(ty: int, x: float, z: float, size: float, yw: float, w: float, dmg: float, from: Vector3, big: bool):
	if guest():
		Game.fx.play("heavy" if size > 3 else "swing")
		if size > 3. and ty == 0:
			Game.fx.burst(Vector3(x, Game.H(x, z) + .2, z), 26, "#b9a88a", 7, 1.1, .2, .8, 6)
			Game.I.shake(.35)
		if ty == 2 and size >= 15:
			for j in range(1, 11):
				Game.fx.erupt(x + sin(yw) * j * 1.45, z + cos(yw) * j * 1.45, .8)
		Game.I.blow(ty, x, z, size, yw, w, dmg, from, big)
func warned(d: Dictionary, ty: int, x: float, z: float, size: float, yw: float, time: float, w: float, c: String):
	next_id += 1
	d.nid = next_id
	warn_.rpc(next_id, ty, x, z, size, yw, time, w, c)
var marks := {}
@rpc("authority", "reliable") func warn_(id: int, ty: int, x: float, z: float, size: float, yw: float, time: float, w: float, c: String):
	if guest():
		marks[id] = Game.fx.warn(clampi(ty, 0, 2), x, z, clampf(size, .1, 30), yw, clampf(time, .01, 8), w, Callable(), c)
		if marks.size() > 60:
			marks.erase(marks.keys()[0])
@rpc("authority", "reliable") func unwarn_(id: int):
	if guest() and marks.has(id):
		Game.fx.drop(marks[id])
		marks.erase(id)
@rpc("authority", "reliable") func shoot_(p: Vector3, yw: float, dmg: float, arrow: bool):
	if guest():
		Game.I.shoot(p, yw, dmg, arrow)
@rpc("authority", "unreliable") func foes_(l: PackedFloat32Array):
	if not guest():
		return
	for i in range(0, l.size() - 7, 8):
		var f = foes.get(int(l[i]))
		if f and is_instance_valid(f):
			f.npos = Vector3(l[i + 1], 0, l[i + 2])
			f.nyaw = l[i + 3]
			f.hp = maxf(1, l[i + 4])
			f.nup = l[i + 5]
			f.sp = l[i + 6]
			f.awake = l[i + 7] >= 1
			f.exposed = .3 if l[i + 7] >= 2 else 0.
@rpc("authority", "unreliable") func boss_is(d: Array):
	var b := Game.I.boss
	if guest() and b:
		b.hear(d)
# --- heroes ---
func pose() -> Array:
	var P := Game.P
	var f := P.a.flow
	return [P.position.x, P.position.y, P.position.z, P.yaw, P.a.real, P.a.ap.speed_scale, P.a.count, P.jy, f.pitch if f else 0., f.twist if f else 0., P.hp, float(Game.stat().hp), P.dead, P.dodge, P.pot, P.crouch, int(Game.S.armour), int(Game.S.weapon), int(Game.S.level), Heroes.mine()]
@rpc("any_peer", "unreliable") func pose_(d: Array):
	var id := multiplayer.get_remote_sender_id()
	if d.size() == 20 and allies.has(id) and d[4] is String and d[19] is String:
		for i in [0, 1, 2, 3, 5, 7, 8, 9, 10, 11, 12, 13, 14]:
			if not (d[i] is float or d[i] is int) or not is_finite(d[i]):
				return
		allies[id].hear(d)
@rpc("any_peer", "reliable") func up():
	var id := multiplayer.get_remote_sender_id()
	if allies.has(id) and Game.P.dead > 0:
		stand(.45)
		Game.ui.say("%s helped you up." % allies[id].who, 3)
## A companion on the host's phone helped this player up.
@rpc("authority", "reliable") func up_by(n: String):
	if guest() and Game.P.dead > 0:
		stand(.45)
		Game.ui.say("%s helped you up." % clean(n), 3)
## A guest stood next to a fallen companion.
@rpc("any_peer", "reliable") func lift(id: int):
	var who = allies.get(multiplayer.get_remote_sender_id())
	if host and who and allies.get(id) is Mate and allies[id].dead > 0 and who.position.distance_to(allies[id].position) < 5:
		allies[id].stand(.45)
@rpc("authority", "unreliable") func mate_pose(id: int, d: Array):
	if guest() and allies.has(id) and d.size() == 20:
		allies[id].hear(d)
func stand(part: float):
	var P := Game.P
	P.dead = 0
	P.hp = Game.stat().hp * part
	P.inv = 2.
	P.stam = 60
	P.a.play(P.anim("HeavyIdle"), .3)
	Game.fx.play("ward")
	Game.fx.burst(P.position + Vector3.UP, 30, "#ffd27a", 3, 1.5, .12, .9, -1)
## True while a fallen hero should stay down and wait for a friend.
func hold_down(t: float) -> bool:
	if not on or allies.is_empty():
		return false
	if allies.values().all(func(p): return p.dead > 0):
		if host and t > 3.:
			lose.rpc()
			return false
		return t < 9.
	if t > 20.:
		stand(.3)
	return true
func _process(dt: float):
	if udp:
		listen()
	if looking and udp:
		look_t -= dt
		if look_t <= 0:
			look_t = 2.
			knock()
		for k in games.keys():
			games[k].t -= dt
			if games[k].t <= 0:
				games.erase(k)
				Game.ui.friends_changed()
func tick(dt: float):
	if not on:
		return
	for p in allies.values():
		p.tick(dt)
	if allies.is_empty():
		foe_list()
		return
	pose_t -= dt
	if pose_t <= 0:
		pose_t = .06
		if peer:
			pose_.rpc(pose())
			for p in mates():
				mate_pose.rpc(p.peer, p.pose())
	# help a friend up
	var P := Game.P
	var near: Ally = null
	for p in allies.values():
		if p.dead > 0 and p.position.distance_to(P.position) < 2.4 and P.dead <= 0:
			near = p
	if near and P.move.is_empty() and P.dodge <= 0:
		help_t += dt
		if fmod(help_t, .3) < dt:
			Game.fx.burst(near.position + Vector3.UP * .5, 5, "#ffd27a", 1.2, 1., .09, .7, -1)
		if help_t > 2.4:
			help_t = 0.
			if near is Mate:
				near.stand(.45)
			elif near.peer < 0:
				lift.rpc_id(1, near.peer)
			else:
				up.rpc_id(near.peer)
			Game.ui.say("You helped %s up." % near.who, 2.5)
	else:
		help_t = 0.
	if not host:
		return
	slow_t -= dt
	if slow_t <= 0:
		slow_t = .4
		foe_list()
		share_world()
	foe_t -= dt
	if foe_t <= 0:
		foe_t = .075
		var l := PackedFloat32Array()
		for k in foes:
			var f = foes[k]
			if is_instance_valid(f) and f.hp > 0:
				l.append_array([k, f.position.x, f.position.z, f.yaw, f.hp, f.a.position.y, f.sp, 2. if f.exposed > 0 else 1. if f.awake else 0.])
				if l.size() >= 240:
					foes_.rpc(l)
					l = PackedFloat32Array()
		if l.size():
			foes_.rpc(l)
		if Game.I.boss:
			boss_is.rpc(Game.I.boss.tell())
	if waiting.is_valid():
		wait_t -= dt
		if wait_t <= 0 or (ready_.has(1) and friends().all(func(k): return ready_.has(k))):
			all_go.rpc()
## Number the new ones, tell the others who is here and who is gone.
func foe_list():
	if not host:
		return
	for f in Game.I.foes():
		if f.nid == 0 and f.hp > 0:
			next_id += 1
			f.nid = next_id
			foes[f.nid] = f
			if allies.size():
				if not f is Mini:
					f.top = roundf(f.top * crowd())
					f.hp = roundf(f.hp * crowd())
				born_.rpc(paper(f))
	for k in foes.keys():
		if not is_instance_valid(foes[k]) or foes[k].is_queued_for_deletion():
			foes.erase(k)
			if allies.size():
				gone_.rpc(k)
