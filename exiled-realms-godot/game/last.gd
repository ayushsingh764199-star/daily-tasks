class_name Last
## Everything people say and do in Sovereign's Exile. The kit gives the frame: the Echo, eight platforms, Aurevon in four parts, eight ways home, and what each of the eight does afterwards.
## The builder added: who the Echo is, who wrote the eight names under the chairs, the ninth chair, and the end of Ragnar's joke.
const CH := "The Architect of Exile"
const X := -16000.
const QUEST := [
	{"ch": CH, "id": "ch09_0", "kind": "talk", "who": ["elara"], "text": "The gate is open. Say goodbye to Sister Elara in Lastlight first", "xp": 2600},
	{"ch": CH, "id": "ch09_1", "kind": "talk", "who": ["witness"], "text": "Somebody is waiting at the altar of the Last Sanctuary", "xp": 3000},
	{"ch": CH, "id": "ch09_2", "kind": "eight", "at": [[-16000, 58.0]], "text": "Stand in the circle, and call the eight", "xp": 3400},
	{"ch": CH, "id": "ch09_3", "kind": "pads", "at": [[-16034, -68], [-15966, -82], [-16036, -112], [-15964, -126], [-16036, -156], [-15964, -170], [-16034, -200], [-15966, -214]], "level": 64, "text": "Cross the Eclipse Bridge, and wake the eight platforms", "xp": 4200},
	{"ch": CH, "id": "ch09_4", "kind": "boss", "boss": "aurevon", "at": [-16000, -276.0], "floor": 66, "text": "Defeat Aurevon, together", "xp": 0},
	{"ch": CH, "id": "ch09_5", "kind": "home", "at": [[-16000, -318.0]], "text": "The way home is open. Say goodbye", "xp": 5000}]
const SAY := {"ch09_0": "Say goodbye in Lastlight", "ch09_1": "Talk to the Echo", "ch09_2": "Call the eight", "ch09_3": "Wake the eight platforms", "ch09_4": "Defeat Aurevon", "ch09_5": "Go home"}
const PEOPLE := [["witness", -15996.8, 36.6, .5, "w_stand"]]
const TALK := {"witness": {"name": "The Echo", "job": "The first one he saved", "first": ["There you are. Wipe your feet. …No, don’t. I don’t know why I still say that. There’s nothing left to get dirty.", "I’m what’s over when a voice has stopped. You can call me the Echo. I was a person. I was the first one that he saved. I asked him not to.", "He thinks that he’s kind. He watched a thousand worlds go out, one after the other, like lamps. And he said, ‘Never again.’ And he meant it. That’s the whole trouble. He MEANT it.", "The gate demands eight wills, not eight bodies. Stand in the circle, and call them. All of them. You need not fight alone. I did that. Look at me."], "again": ["Eight wills, eight choices. You need not fight alone.", "The anchors respond to cooperation, not any single champion."]}}
const KEEP := {"witness": [["Stand in the circle, and call them. They’ll come. They’ve only been waiting to be asked."], ["Eight platforms, over the bridge. One for each of you. He kept something of yours on every one. Go and take it back.", "Mind the edges. If you fall, I’ll put you back on the road. I can’t do very much any more. I can do that."], ["Now he knows that you’re coming. He’ll be laying the table.", "He’ll be very polite. Don’t sit down."], ["Listen to me. When he sends the others away, and he will, don’t you go quiet. That’s when he wins. Not when you fall. When you go QUIET."], ["He sat down. In the chair. Did you see? He sat down, and he put his hands in his lap, like when he was small.", "Off you go, now. You’ve got people waiting. I’ll do the dishes."]]}
## What he kept of each of them: [whose, what they hear]
const PADS := [["kael", "The gate of a burning city. They ordered me to shut it with the people outside. …I remember now. I did not shut it."],
	["draven", "‘He always stands near the door.’ That’s what he wrote about me. He never wrote who I was keeping it open for."],
	["ragnar", "It’s dark, and there’s dust, and a little voice behind a wall says, ‘Rag? Rag, why did the stone go to school?’ …I never heard the end of it."],
	["azrael", "A child’s shoe, on the step to the garden. The lace is undone. I told her, a thousand times. I would give every book that I own to tell her again."],
	["seraphina", "A house by the river, and one candle in the window. I saved a whole town that night. I have never been able to say it without saying the rest."],
	["lyra", "Small tracks in the mud. They stop. And then, just there, they turn round, to see if I’m coming."],
	["ravenna", "One name. I said it once, and I never said it again. It has been here all the time. He had filed it under ‘other’."],
	["celestia", "Two hundred and eleven bad dreams. And under them, right at the bottom, somebody is tucking me in."]]
const DONE := ["One light goes on, a long way ahead.", "Two. Somebody over there has stopped walking up and down.", "Three. The stones on the bridge are warm.", "Four. That is half of you.", "Five. A plate breaks, somewhere.", "Six. He is saying something. He is saying it to himself.", "Seven. There is one left, and it is waiting for you.", "Eight. All the lights are on."]
const BARK := {"aurevon": {"taunt": ["You are tired. I have made up eight beds.", "I remember every world. Every one. Somebody has to. Do you know how HEAVY that is?", "Nobody has ever died here. Not one. You may ask them.", "Sit down. You have been standing up since the day that you were born.", "I gave them back their kitchens. What did YOU ever give them? A road.", "Everything that you love is going to stop. I am the only one who ever did anything about it."], "hit": ["That is only stone. I have more."], "low": ["If I let go, then it is over. Do you not SEE that? It is OVER, and I am the only one who remembers how it went."], "drink": ["There is wine on the table."], "win": ["There. There, now. Nobody is going anywhere."]}}
const REPLY := {"aurevon": "You kept them, Aurevon. You never once asked them. That is not the same as saving."}
const TOLL := "He was an architect. He built houses, and then bridges, and then, because he was good at it, whole worlds. He loved them. And one after another he watched them stop. A sun went out. A sea dried up. He could draw everything except a way to make it stay.\n\nThe last one was his own. He had time to save one thing. He took the old woman who had taught him to lay a table, and he put her somewhere safe, where nothing would ever happen to her again. She asked him to let her go. She asked very nicely. He had already gone to fetch the others.\n\nHe has never hurt anybody. He says so himself. He only shuts the door."
const GREET := []
const AFTER := []
const TOPIC := []
const SOULS := []
const KIDS := []
const WATCH := []
const SIDE := []
const CHARMS := {"ninthx": ["A napkin ring", "There were nine. This one says ‘You’.", "hp", 30]}
const CHESTS := [[-15915, 38], [-16094, 82], [-15984, 192], [-16031, 40], [-15969, -86], [-16040, -204]]
const CANDLES := [[-15924, 52], [-16078, 66], [-16018, 176], [-15974, 74]]
const CAMPS := [[-16000, -74, 63, ["voidling", "voidling"]], [-16000, -118, 64, ["graven", "voidling"]], [-16000, -162, 64, ["graven", "graven"]], [-16000, -206, 65, ["voidling", "graven", "voidling"]]]
const DEER := []
const HUNT := [[-15996., 74.], [-16004., 176.], [-15914., 46.]]
const SHRINES := [[-15993.6, 172.0, -1.2], [-16010.5, 47.0, 1.0], [-15994.2, -213.0, -.9]]
const SITES := [["x_gate", "Where the Road Was", -16000.0, 180.0, 18.0], ["x_rest", "The Last Sanctuary", -16000.0, 54.0, 24.0], ["x_table", "The Table for Nine", -15982.5, 56.0, 7.0], ["x_bridge", "The Eclipse Bridge", -16000.0, -74.0, 12.0], ["x_watch", "The Far Watch", -15916.0, 44.0, 12.0], ["x_bell", "The Drowned Bell", -16084.0, 74.0, 12.0], ["x_hall", "The Shattered Gate", -16000.0, -300.0, 26.0]]
const WHO := {}
const READY := {"aurevon": {"lv": 70, "level": 66, "weapon": 1, "temper": 29, "armour": 2, "at": [-16000, -300.0]}}
## Aurevon has been defeated.
static func after() -> bool:
	return "boss:aurevon" in Game.S.get("ledger", [])
static func stage() -> int:
	var G := Game.I
	var s: int = Game.S.step
	return 4 if after() else 3 if s > G.at("ch09_3") else 2 if G.q().id == "ch09_3" and Game.S.prog.size() > 3 else 1 if s > G.at("ch09_2") else 0
static var joined := false
static func join():
	var Q: Array = Game.D.QUEST
	var end: int = -1
	for i in Q.size():
		if Q[i].id == "end":
			end = i
	for i in QUEST.size():
		Q.insert(end + i, QUEST[i])
	Q[-1].text = "They are all home. The rings stay open, both ways. Explore, or finish what you missed."
	Q[-1].ch = CH
	Game.D.TALK.merge(TALK)
	if joined:
		return
	joined = true
	Words.BARK.merge(BARK)
	Words.REPLY.merge(REPLY)
	Words.KEEP.merge(KEEP)
	Trials.READY.merge(READY)
	Trials.LIST.append("aurevon")
	Trials.HARD.merge({"aurevon": .5})
	Side.CHARMS.merge(CHARMS)
	Oaths.setup()
	Chapters.SAY.merge(SAY)
	Epilogue.HAS.merge({"ch09_2": "gather", "ch09_5": "home9"})
	for f in Tale.FOE:
		if f[0] == "aurevon":
			f[3] = TOLL
