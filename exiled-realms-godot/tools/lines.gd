extends SceneTree
## Every line that is said out loud, for the voice maker: who, voice, words.
func _initialize(): change_scene_to_file("res://main.tscn"); go()
var out := []; var seen := {}
func add(who: String, t: String, sex: String, first: int, sort := ""):
	t = Voice.clean(t); var k := Voice.key(who, t)
	if t == "" or seen.has(k): return
	seen[k] = 1; out.append({"k": k, "who": who, "t": t, "sex": sex, "first": first, "sort": sort})
func film(sh: Array): for s in sh: if s.text != "": add(s.get("by", "Story"), s.get("say", s.text), "", 0)
func person(s: Array, f: int, kid := false):
	for i in [3, 4, 5, 7, 9, 10]: add(s[1], s[i], s[0], f, "kid" if kid else "")
	add("Kael", s[6], "", f); add("Kael", s[8], "", f)
func go():
	await process_frame; await process_frame
	while current_scene == null or current_scene.state == "load": await process_frame
	var g = current_scene; var s = g.FRESH.duplicate(true); s.armour = 1; g.testing = true; g.begin(s); Valley.open(); Caldera.open(); Underworld.open(); Desert.open(); Swamp.open(); Frost.open(); Waste.open(); Exile.open(); for b in Lands.EXTRA: Wildland.open(b.N); Wildland.at[b.N].back()
	for k in Epilogue.all(): film(Epilogue.film(k))
	film(Tale.opening()); film(Tale.dream()); film(Tale.grave())
	film(Reel.arrive()); film(Reel.bride()); film(Cinder.arrive()); film(Cinder.keeper()); film(Loom.arrive()); film(Loom.guide()); film(Mirage.arrive()); film(Mirage.crown()); film(Masque.arrive()); film(Masque.house()); film(Hush.arrive()); film(Hush.maw()); film(Threshold.arrive()); film(Threshold.hollow()); film(Homeward.arrive()); film(Homeward.throne()); film(Homeward.chair())
	for b in Lands.EXTRA:
		film(Lands.reel(b.N).arrive())
		for k in b.FILMS: film(Lands.reel(b.N).film(k))
		pass
	for k in Mini.WHO: film(Lands.meet(k, Vector3.ZERO, 0.)); for q in ["in", "half", "end"]: add(Mini.WHO[k].name, Tale.LINES[k][q], "", 0)
	for k in Words.BARK: for w in Words.BARK[k]: for t in Words.BARK[k][w]: add(Words.full(k), t, "", 0)
	for t in ["…I remember. Aurevon. He told me they would stay.", g.D.BOSS.line, "Stay. STAY. You will all stay with me."]: add("Morthael", t, "", 0)
	for t in ["The doors… they’re opening. Lucan, you’re late. You’re always late.", "I waited. The world forgot to return.", "Don’t open them. Please. Not yet. Not without him."]: add("Vespera", t, "", 0)
	for t in ["Hear… the end… of your journey.", "She… came up? The little one… came up. Then I can… stop.", "Forty-one… forty-one… why does nobody… answer?"]: add("The Bellkeeper", t, "", 0)
	for t in ["You never look above.", "All eight? …You have got them? Then my hands are tired. My hands are so tired.", "Who let go? WHO LET GO? Hold on! Everybody hold ON!", "Hold on to me. Whatever happens. Hold on to me.", "Kael. Kael. It is Seraphina. I am down here. Come and find me."]: add("Nyx", t, "", 0)
	for t in ["A king is remembered. Why am I not?", "Idris. …Yes. That was it. She used to shout it down the stairs.", "Who am I? WHO AM I? Will somebody PLEASE tell me who I AM?", "My banners. My people. March.", "I judge you. Forgotten."]: add("The Forgotten King", t, "", 0)
	for t in ["How many of your choices were yours?", "Is that… the end? Oh. …They are clapping. Listen. They are all out of time.", "Sit down. SIT DOWN! Nobody leaves! It is NOT OVER!", "Do not wander off. I will hold you. I have you."]: add("The Puppeteer", t, "", 0)
	for t in ["…It is so quiet. Is this what you all… Is it always this QUIET?", "Then let there be no time at all.", "You are only strong because of them. So. I shall keep them.", "What is that? …Who is that? I did not put THAT there.", "Do not make me remember you, too.", "You think that you put them to rest. I remember them. As long as I remember them, they WORK.", "Eight little lives. All at once. You cannot even stand STILL together.", "I only wanted… somebody to stay."]: add("Aurevon", t, "", 0)
	for k in Homeward.ALL: add(Heroes.name_(k), "I looked back. You are not supposed to. There was an empty terrace, and a table with nine chairs,\nand all of the lamps were still on. I left them on.", "", 0)
	for t in ["Not that way, love.", "I’ve got you. I’ve got you.", "There’s nothing down there. I’ve looked."]: add("The Echo", t, "", 0)
	for k in Aurevon.SAY_: add(Heroes.name_(k), Aurevon.SAY_[k], "", 0)
	for q in Aurevon.CALLS: add(q[0], q[1], "", 0)
	for q in Last.PADS: add(Heroes.name_(q[0]), q[1], "", 0)
	for t in ["Do not put me down. Do not put me DOWN.", "…Oh. Is that what it is for? You hold ON?"]: add("The Unborn God", t, "", 0)
	for t in ["(a child’s voice) Where did everybody go?", "(a child’s voice) …Abba? You can stop now. We’re here. We were here the whole time."]: add("Abaddon", t, "", 0)
	for w in Marsh.WITNESS: for l in w[4]: add("Kael" if l[0] == "" else l[0], l[1], w[2], 1)
	for w in Marsh.WITNESS: add(w[1], Marsh.VERDICT.yes[1] if w[3] else Marsh.VERDICT.freed[1], w[2], 1); add(w[1], Marsh.VERDICT.no[1], w[2], 1)
	add("Brann", "Right. I hit, you hit. Don’t let them near the fire.", "", 1)
	for k in Words.REPLY: add("Kael", Words.REPLY[k], "", 0)
	for k in Words.VISIT: var v = Words.VISIT[k]; for l in v.lines: add("Kael" if l[0] == "" else l[0], l[1], "", 1); for p in v.pick: add(v.who[1], p[1], "", 1)
	for k in g.D.TALK:
		var T = g.D.TALK[k]
		for t in T.first + T.again: add(T.name, t, "", 1)
		for st in Words.KEEP.get(k, []):
			for t in st: add(T.name, t, "", 1)
	for t in FileAccess.get_file_as_string("res://game/ui.gd").split("\n"):
		if t.strip_edges().begins_with("L = [\""):
			var L = JSON.parse_string(t.strip_edges().substr(4).get_slice(" if id", 0) + ("" if t.strip_edges().ends_with("]") else "]"))
			if L is Array: for x in L: add("Iona" if "Garrick’s youngest" in t or "Petals. In my stable" in t else "Maeve" if "getting dark. I thought" in t or "felt it in my teeth" in t else "Brann" if "I’m listening. Say something" in t or "Put your hand on the wall" in t else "Orin" if "is she in one piece" in t else "Eirik" if "You’ve seen it too, then! The DOOR" in t else "Varric" if "Seven stones. SEVEN!" in t else "Sister Elara" if "What have you got? In your arms?" in t or "Through that. …No, don’t tell me" in t else "Mirela" if "SNOWING. On MY SWAMP" in t else "Eirik" if "YOU DON’T HAVE TO WHISPER" in t else "Nadira" if "A ticket? For you" in t else "Mirela" if "Say something stupid. …‘Turnip" in t else "Orin" if "That’s sand. In a CAVE" in t else "Nadira" if "It’s stopped. Did you feel" in t else "Korr" if "Wake, down, run. That" in t else "Rowan", x, "", 1)
	for q in g.D.SIDE: add(g.D.TALK[q.giver].name, q.ask, "", 1)
	var folk := []; for f in g.life.folk: if f.soul.size() > 10: folk.append(f)
	for f in folk: person(f.soul, 2, f.kid)
	for f in folk:
		var n: String = f.soul[1]; var x: String = f.soul[0]
		if Lands.of(f.home.x):
			var V_ = Lands.book(Lands.of(f.home.x))
			if not f.kid:
				for st in 2: var q2: Array = V_.TOPIC[st][absi(hash(n + "about")) % V_.TOPIC[st].size()]; add(n, q2[0], x, 3); add(n, q2[2], x, 3); add("Kael", q2[1], "", 3)
				add(n, V_.GREET[absi(hash(n)) % 8], x, 3); add(n, V_.AFTER[absi(hash(n)) % 8], x, 3)
			continue
		if not f.kid:
			for st in range(1 if f.home.z < -60 else 0, 5): var L: Array = Words.TOPIC[st]; var q: Array = L[absi(hash(n + "about")) % L.size()]; add(n, q[0], x, 3); add(n, q[2], x, 3); add("Kael", q[1], "", 3)
			for st in range(1, 5): add(n, Souls.AGAIN[st][absi(hash(n)) % Souls.AGAIN[st].size()], x, 3)
	for h in Side.HERMITS: person(h[5], 4)
	var sex := {}; for f in folk: sex[f.soul[1]] = f.soul[0]
	for h in Side.HERMITS: sex[h[5][1]] = h[5][0]
	var kids := []; for k in Souls.KIDS + Vale.KIDS + Ember.KIDS + Deep.KIDS + Sand.KIDS + Marsh.KIDS + Winter.KIDS + Ash.KIDS + Lands.every("KIDS") + Lands.every("HOME"): kids.append(k[1])
	for q in Side.GRASS + Side.WOOD + Vale.SIDE + Ember.SIDE + Deep.SIDE + Sand.SIDE + Marsh.SIDE + Winter.SIDE + Ash.SIDE:
		for t in [q.ask, q.yes, q.thx]: add(q.by, t, sex.get(q.by, "m"), 4, "kid" if q.by in kids else "")
		for st in q.steps:
			for l in st.get("lines", []): add("Kael" if l[0] == "" else l[0], l[1], sex.get(l[0], "f" if st.get("who", [""])[0] in ["f01", "f03", "f05", "f07", "f09", "f11", "f13", "f15", "f17", "f19", "v01", "v03", "v05", "v07", "mara", "iona", "asha", "sena", "s01", "s03", "s05", "s07", "b01", "b03", "b05", "b07", "w01", "w03", "w05", "w07", "x01", "x03", "x05", "x07"] else "m"), 4, "kid" if l[0] in kids or st.get("who", [""])[0] in ["f16", "f17", "f18"] else "")
			for p in st.get("pick", []):
				var w: String = "" ; for l in st.get("lines", []): if l[0] != "": w = l[0]
				add(w, p[1], sex.get(w, "m"), 4)
	for b in Lands.EXTRA:
		for k in b.TALK: sex[b.TALK[k].name] = b.CFG.sex.get(k, "m")
		for q in b.SIDE:
			var lv := 1 if b.SIDE.find(q) < 5 else 4 # its own story is spoken, like the main one
			for t in [q.ask, q.yes, q.thx]: add(q.by, t, sex.get(q.by, "m"), lv, "kid" if q.by in kids else "")
			for st in q.steps: for l in st.get("lines", []): add("Kael" if l[0] == "" else l[0], l[1], sex.get(l[0], "m"), lv)
	for q in Oaths.LIST:
		film(Oaths.film(q.id)); add(Heroes.name_(q.hero), q.ask, "", 1); add(Heroes.name_(q.hero), q.thx, "", 1)
		for st in q.steps:
			for l in st.get("lines", []): add(Heroes.name_(q.hero) if l[0] == "" else l[0], l[1], Oaths.SEX.get(l[0], "m"), 1, "kid" if l[0] in Oaths.SMALL else "")
			for p in st.get("pick", []): add(st.who[1], p[1], Oaths.SEX.get(st.who[1], "m"), 1, "kid" if st.who[1] in Oaths.SMALL else "")
	FileAccess.open("/tmp/lines.json", FileAccess.WRITE).store_string(JSON.stringify(out)); var n := [0, 0, 0, 0, 0]; for o in out: n[o.first] += o.t.length()
	print("LINES ", out.size(), " letters ", n); quit()
