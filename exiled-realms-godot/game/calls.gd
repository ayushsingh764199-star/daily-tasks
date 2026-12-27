class_name Calls
## What the eight heroes say in a fight: to each other when they are a group, and to themselves when they are alone.
const SAY := {
	"kael": {"start": ["Stay behind my shield.", "They come through me first."], "low": ["I can still stand.", "Not yet. Not yet."], "win": ["Count them. Is everybody here?", "It is quiet. Let us keep it that way."], "up": ["You carried me. I will not forget it."], "ult": ["Not one more. Behind me."]},
	"draven": {"start": ["Well. That is a lot of teeth.", "Keep them looking at you. I will be somewhere else."], "low": ["That was my favourite coat.", "I am running out of shadows here."], "win": ["Nobody saw us. That is how I like it.", "I counted the exits. We still have three."], "up": ["You came back for me. Strange habit."], "ult": ["The door wasn’t locked. It was waiting."]},
	"ragnar": {"start": ["Stand close! The mountain is with us!", "Come on, then. I have moved heavier things than you."], "low": ["Ha! My mother hit harder.", "Cracked. Not broken."], "win": ["Everybody breathing? Good. Who is hungry?", "We hold together, we go home together."], "up": ["Strong hands. You would make a good miner."], "ult": ["Stand together. Even mountains crack."]},
	"azrael": {"start": ["Interesting. They move like one mind.", "Give me three breaths of quiet."], "low": ["I have miscalculated.", "This is the part I do not write down."], "win": ["Remember how they fell. It matters.", "Nothing here dies by accident."], "up": ["Thank you. I would have been a poor ghost."], "ult": ["The laws of this place were written by someone."]},
	"seraphina": {"start": ["Hold your ground. I have the flank.", "Slowly now. Let the cold do the work."], "low": ["I have stood through longer winters.", "I will not kneel. Not here."], "win": ["It is over. See to the wounded first.", "The frost will cover them. It is kinder than we were."], "up": ["You did not have to. Thank you."], "ult": ["Winter cannot keep everyone. Not this time."]},
	"lyra": {"start": ["I see them. Left side is mine.", "Something is wrong with them. Look at how they walk."], "low": ["I could use some help over here!", "Too close. Far too close."], "win": ["Listen. The birds are trying again.", "Poor things. They did not start like this."], "up": ["I knew you would hear me."], "ult": ["Something has silenced the birds."]},
	"ravenna": {"start": ["Hush. I will learn your names in a moment.", "So many of you, and nobody to mourn."], "low": ["Careful. I know what comes after.", "Death and I have an arrangement. This is not it."], "win": ["I have them. Every name.", "Go home now. All of you."], "up": ["I was halfway there. It was rather quiet."], "ult": ["I carry names, not chains."]},
	"celestia": {"start": ["Stay where I can reach you.", "Nobody falls today. That is an order."], "low": ["I need a moment. Only one.", "I forgot to look after myself again."], "win": ["Sit. Let me see that arm.", "You all did well. Drink something."], "up": ["So this is how it feels. Thank you."], "ult": ["Let them see the morning again."]}}
static var next_ := 0.
static var was := false
static var lows := {}
static func tick(dt: float):
	next_ -= dt
	var G := Game.I
	if G.state != "play" or G.party.guest():
		return
	var hot := G.foes().filter(func(f): return f.awake and f.hp > 0 and not f.c.get("prey") and f.position.distance_to(Game.P.position) < 22).size()
	if hot >= 2 and not was:
		was = true
		some("start", .55)
	elif hot == 0 and was:
		was = false
		lows = {}
		some("win", .5)
	for h in G.heroes():
		if h.dead <= 0 and h.hp < Heroes.most(h) * .28 and not lows.has(h):
			lows[h] = 1
			say(h, "low")
## Anybody in the group says it, but more often a companion than the hero you play.
static func some(what: String, chance: float):
	if randf() > chance or Game.S.step <= Game.I.at("prologue_5"):
		return
	var l: Array = Game.I.party.mates().filter(func(m): return m.dead <= 0)
	say(l.pick_random() if l.size() and randf() < .75 else Game.P, what)
static func id(h) -> String:
	return h.hero if h is Player or h is Ally else "kael"
static func say(h, what: String):
	if next_ > 0 or Voice.talking() or not is_instance_valid(h) or Game.I.mini or Game.I.boss and what != "low":
		return
	if h is Ally and not h is Mate:
		return
	next_ = 11.
	var l: Array = SAY[id(h)][what]
	Game.I.voice(h if h is Mate else null, Heroes.name_(id(h)), l.pick_random(), false)
