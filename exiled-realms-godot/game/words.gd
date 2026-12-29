class_name Words
## What people say about the story, and how it changes as the story goes on.
## 0 before the raid, 1 Garrick is dead, 2 Orsa rests, 3 Aldric rests, 4 Morthael is gone.
static func stage() -> int:
	var G := Game.I
	var s: int = Game.S.step
	if Game.S.gems.size() > 0 or s > G.at("ch01_5"): return 4
	if s > G.at("ch01_4b"): return 3
	if s > G.at("ch01_2b"): return 2
	if s > G.at("prologue_4c"): return 1
	return 0
const NAME := ["Garrick", "Orsa", "Aldric", "Morthael", "the quiet"]
## What a villager knows: their words, what Kael says, and what they say back.
static var TOPIC := [[
	["Garrick Vane taught my boy to whistle. I hear it some nights, from the wrong side of the wall.", "He is not that man now.", "Isn’t he? He whistles the same."],
	["You want to know who put their hand up, the night we voted? All of us. That’s the answer. All of us did.", "Would you do it again?", "Don’t ask me that. …Not today."],
	["He never raised his voice, Garrick. Not once in nineteen years. I think that’s what frightens me most about the shouting.", "What does he shout?", "Their names. Elin. Wynn. Over and over, till it’s light."],
	["The raiders never came near us, till they had a captain who knew which plank was loose.", "Then we fix the plank.", "It isn’t the plank he’s angry with, sir."],
	["He carried me home once, with a broken ankle. Sang the whole way. Badly.", "I am sorry.", "Don’t be sorry. Just don’t enjoy it, when it comes to it."],
	["There’s a house by the south lane with two small beds in it. We walk on the other side of the street.", "Why?", "It’s got a very quiet way of looking at you."]], [
	["There’s a bell in the forest, and there’s no tower. My sister says it’s Orsa.", "Who is Orsa?", "She rang us home, whenever the fog came down. Nobody ever rang for her."],
	["Two went out for firewood, and she rang three days. You could hear it all the way down here. We shut the windows.", "You heard her?", "We heard her. We shut the windows. Both of those are true."],
	["You stood in that gate and nobody told you to. We noticed. We’re not good at saying so.", "It was only a gate.", "It was never only a gate, not here."],
	["They buried Garrick inside the wall. Orla put a little coat in with him. Nobody argued.", "Good.", "I’d have argued, a year ago."],
	["If you go north and hear a child laughing, sir, please don’t follow it.", "I will be careful.", "That’s what her husband said."],
	["My gran said the fog is only people who forgot what they looked like.", "Do you believe that?", "I say good evening to it. It costs nothing."]], [
	["No bell for three nights. I couldn’t sleep. It was too quiet to sleep.", "She is at rest.", "Then she can hear them now. Good. Good."],
	["There’s a knight at the ossuary gate, they say. He’s been standing so long that a tree grew through him.", "What is he guarding?", "Nobody ever told him to stop, so I don’t think it matters."],
	["Twelve of them went up that hill, in my great-grandmother’s song. The song stops at eleven.", "Why eleven?", "Because there was nobody left to sing about the last one."],
	["Someone lit the oath lantern. The deer came right up to it. I haven’t seen deer come to anything in years.", "It is a start.", "Don’t say that. I’ll start hoping."],
	["Did she say anything? Orsa? At the end?", "She heard her boy laugh.", "…I’ll tell Bertram. He made that bell."]], [
	["So it’s the god himself, next. My mother used to pray to him. ‘Morthael, sit with me.’ That was the whole prayer.", "Did he?", "She wasn’t frightened, at the end. So yes. I think he did."],
	["You can’t hate him, that’s the trouble. He couldn’t say goodbye. Who can?", "He keeps the dead.", "So does everybody, sir. He’s just better at it."],
	["If you find my Anders in there, don’t tell him the roof leaks. He’ll want to come and fix it.", "I will tell him it is fixed.", "You’re kind, for someone so covered in spikes."],
	["Bram’s been at the forge all night. He says it’s your blade. I think he can’t bear to stand still.", "I will thank him.", "Don’t. Just come back. That’s how you thank Bram."],
	["Is it true he knows everybody’s name?", "They say so.", "Then ask him mine. Nobody’s used it properly since Mam."]], [
	["I heard my father’s name last night. Read out, very gently, like from a list. And then I slept.", "Then he is home.", "Aye. First time I’ve cried and not minded."],
	["There’s petals on the north wind. Pink ones. We’ve no tree like that for a hundred miles.", "Where do they come from?", "A wedding, the old folk say. One that never got to the end."],
	["You did it. You actually did it. I had a whole speech ready for if you didn’t.", "Tell me the speech.", "No! It was awful. It was all about soup."],
	["The children are playing a new game. One’s a god and one’s a knight. The knight says ‘let go’, and the god says ‘you first’.", "Who wins?", "They both sit down. It’s a very odd game."],
	["I’ve taken the bolt off my door. It’s only a small thing.", "It is not small.", "No. It isn’t, is it."]]]
## The people of the story: what they say when you come back, stage by stage.
static var KEEP := {
	"rowan": [["You’ve eaten? You haven’t eaten. Sit where I can see you. There’s work on the board, when you’re ready."], ["I heard you were out there on your own. In the gate.", "I voted too, you know. I was the first hand up. I’ve been cooking for this village ever since, and it doesn’t come out. It never comes out."], ["It’s quiet up north, they say. My wife used to say quiet is only a noise you haven’t met yet.", "She’d have liked you. She collected difficult people."], ["You’re going in there, aren’t you. After him.", "My Anna’s in there. I’m not asking you for anything. I just wanted somebody to know which one she is. She hums."], ["I laid a place for her last night. Habit. And I heard humming, going away up the road. Not sad. Just… going.", "I made the stew properly today. I remembered. Thyme."]],
	"bram": [["Ore and gold. That’s all a blade ever asks for."], ["You cut down Garrick Vane with a thing I made. I’d like to say I’m proud.", "He taught me to hold a hammer. So I’m not proud. But it was good steel, and it was quick. Thank you for it being quick."], ["Listen. A blade like yours doesn’t break from being hit. It breaks when the man holding it lets go inside.", "You don’t have to tell me about it. I’m only the smith. But it’s warmer tonight than it was."], ["Give it here. No, give it. If you’re going to argue with a god, you’ll do it with an edge.", "There. My father used to say, never sharpen a sword angry. I’ve sharpened this one frightened. It’s better."], ["It’s gone cold! The blade. First time since you walked in.", "Not dead cold. Resting cold. I didn’t know they could do that."]],
	"iona": [["The horses hear you coming a mile off. You walk like a man carrying a door."], ["Bramble ate this morning. First time he’s eaten facing north.", "He’s waiting. Not for me."], ["Horses don’t lie about people. They can’t see the point of it.", "Mine were asleep on their feet when you walked past just now. All of them. That’s what they think of you."], ["If it goes badly in there, whistle. He’ll break the door down. He’s done it before."], ["All of them turned round this morning. Every horse. Noses to the north, ears up, like something smelled of grass.", "The third realm, sir. When you get there, he’ll be saddled."]],
	"mara": [["I’ve herbs for sleeping and herbs for staying awake. People here always ask for the wrong one."], ["Keep to the lanterns. If somebody you’ve lost calls you by a name only they used, that’s when you run."], ["I slept until noon! I woke up and thought I’d died. Do you know what I did? I laughed. On my own, in bed.", "I went and sat in her house this morning. I folded the little coat. I think I can bear to shut the door now."], ["My mother’s one of his. So is everyone’s.", "When you see him, sir… he’ll be kind to you. That’s how he does it. Don’t let him be kind to you."], ["Somebody’s planted flowers on the ossuary steps. I asked everyone who did it.", "Nobody did it. They just came up."]],
	"silas": [["The forest keeps the names you forget."], ["Forty years I’ve dug here. I used to say goodnight to them. Then they started saying it back.", "Read the stones first. Then we’ll talk about lamps."], ["You laid her down gently. I’ll put her next to an empty plot. A big one, and a small one. They’ll find it."], ["Eleven graves on the hill, all in one hand, and lovely work, too. I’ll carve the twelfth. He’s waited long enough for somebody else to do it.", "There’s only one left in there now. Say good evening to him first. He was always very polite."], ["I dug a grave today and it stayed dug. Do you know how long it’s been since a hole stayed where I put it?", "I had a little sit in it. Just to see. Very peaceful."]],
	"traveler": [["Don’t leave me behind."], ["Don’t leave me behind."], ["Don’t leave me behind."], ["I can hear my mother in there. She’s telling me to wear a scarf."], ["I found the road! It was behind me. It was always just behind me."]]}
## Scenes inside the two empty houses. "" is Kael.
static var VISIT := {
	"vane": {"at": [7.75, 20.02], "name": "The Vane house", "who": ["f12", "Sergeant Holt Brannick"], "act": "Look at the two small beds",
		"lines": [["Sergeant Holt Brannick", "This was Captain Vane’s house. I air it on Sundays. I couldn’t tell you why."], ["Sergeant Holt Brannick", "Two beds. That one was Elin’s. The little one was Wynn’s. He carved the horses on them himself. You can see where he got better at it."], ["", "Where are they?"], ["Sergeant Holt Brannick", "Raiders took them off the north road. They wanted the gate key for them. We held a vote, and we kept it shut."], ["Sergeant Holt Brannick", "He stood on the inside with the key in his hand, and he listened. All night. In the spring he walked out, and nobody stopped him."], ["Sergeant Holt Brannick", "The raiders have a new captain now, sir. One who knows this wall better than any of us."], ["", "He is coming home."], ["Sergeant Holt Brannick", "Aye. He trained me. I don’t think I can stand in that gate when he comes. God forgive me, I think I’d open it."]],
		"pick": [["Then I will stand there.", "…I hoped you’d say it. I hated myself for hoping it. Get some rest, sir. It’ll be soon."], ["You would not be wrong to.", "Don’t. Don’t be kind to me. Just be there, sir. Please."]]},
	"orsa": {"at": [-6.85, -119.68], "name": "Orsa’s house", "who": ["mara", "Mara"], "act": "Look at the small coat on the peg",
		"lines": [["Mara", "Nobody locked it. Nobody could bear to."], ["Mara", "That’s her boy’s coat. Six, he was. He went out without it, and she ran after them down the path with it in her hand. She only stopped because her supper was burning."], ["", "And the bell?"], ["Mara", "She rang it three days. Then one morning it stopped, and we thought, thank heaven, they’re home."], ["Mara", "The door was open. The tower was empty. She’d taken the bell down off its beam, by herself, and walked into the fog with it in her arms."], ["Mara", "That’s what you can hear. She isn’t hunting anybody, sir. She’s still ringing them home."]],
		"pick": [["I will bring her back.", "Not back. There’s nothing here for her. Just… let her hear them. If you can."], ["I will be gentle.", "I know. I watched you read those stones. You took your time over every one."]]}}
## What is left in people's houses. The first word is part of their trade.
const THING := {"Baker": "Three loaves on the table, set apart from the rest. They have been there a while. Nobody has moved them.", "Weaver": "A cloth on the loom, half done. It is a forest. There is a figure in it that looks a little like you.", "Charcoal": "Every shirt on the line is grey except one. It is very small and very white.", "Midwife": "Thirty names are cut into the door frame, each with a date. There is a lot of empty wood under the last one.", "soldier": "A lamp burns in the window, in the middle of the day. Beside it is a helmet, far too small for an old man.", "Herb": "Bunches of leaves, tied and labelled. One label says only: ‘not this one’.", "Mason": "A jar of old coins. One for every doorstep in the village, and two left over.", "Washer": "Shirts, folded. On top of them, one brown leaf from a tree that does not grow here.", "Leather": "A child’s belt, with extra holes punched in it for growing.", "Candle": "Forty candle moulds in a row. Somebody has started on the forty-first.", "Beekeeper": "A veil on a peg, and a list of names. The last one has been written and crossed out many times.", "Gardener": "A single rose in a cup. The water is warm.", "Carpenter": "A cradle with no blanket in it. The wood has been polished until it shines.", "Shepherd": "A dog’s bowl, clean. A collar hangs over it, with ‘MOSS’ burned into the leather.", "Tax": "A heavy book, open at the last page. Every line says ‘paid’.", "Seam": "Two blue coats on the wall, with big pockets. The pins are still in them.", "Rat": "A bag by the door, packed. On top of it, a piece of cheese on a saucer.", "Cheese": "A shelf of letters that were never sent. Every one starts ‘Dear Lise’.", "Lamp": "Letters in a neat pile. The writing on the outside and the writing on the inside are the same hand.", "Coffin": "A box, half built. There is a pillow in it.", "Widow": "Two chairs at the table. One of them has been pulled out, as if somebody had just stood up.", "Bell": "A clay mould of a bell. Inside it, pressed with a thumb: ‘for O.’", "Fog": "A book of drawings of fog. On the last page there is a door in it.", "traveller": "A bowl of soup, steaming. The dust on the spoon is as thick as felt.", "Holds": "A small stone for every person they have sat with. The bowl is full.", "Grave": "Forty years of candle stubs, each with a name.", "": "A pair of boots by the door, much too big for anyone who lives here. They have been cleaned this morning."}
static func thing(trade: String, n: int) -> String:
	for k in THING:
		if k != "" and trade.containsn(k):
			return THING[k]
	return [THING[""], "Someone has marked the wall for every night the village got through. The marks go right round the room.", "A small wooden horse, with three legs. The fourth lies next to it, and a pot of glue, long dry.", "A chair faces the window. The floor in front of it is worn pale.", "A shelf of cups, all different. One has a chip in it, and it stands at the front."][n % 5]
## Shouted in the middle of a fight. Each comes out of the villain's own mouth.
static var BARK := {
	"garrick": {"taunt": ["Nineteen winters I stood there. You’ve stood one night.", "They voted. Ask them. Ask them who put their hand up.", "Come on, gatekeeper. Open it. You’re good at that.", "You let yours in. I kept mine out. Look at the pair of us."], "hit": ["That’s how a shut gate feels.", "Stay down. It’s easier."], "low": ["Elin. Wynn. Cover your ears."], "drink": ["Drink up. It won’t help. It never helped me."], "win": ["Shut it. Shut the gate. It’s over."]},
	"orsa": {"taunt": ["Come home. Your supper’s getting cold.", "Nine miles. You could hear it for nine miles.", "Don’t tread there. Those are his footprints.", "Is that you? Is that you, love?"], "hit": ["Hush. Hush. Nearly home."], "low": ["Ring. Please ring. Please."], "drink": ["Don’t be long, love. It’s getting dark."], "win": ["There. Sleep. I’ll keep ringing."]},
	"aldric": {"taunt": ["I have dug eleven graves. I can dig another.", "Say the oath. Say it, and pass.", "Were you sent? Are you the one they sent?", "I do not tire. I wish that I could tire."], "hit": ["Kneel, brother. It is easier, kneeling."], "low": ["My hands are so tired. Why will they not stop?"], "drink": ["We had no water, at the end. We stood anyway."], "win": ["I will carve your name well."]},
	"morthael": {"taunt": ["I know your name. I have known it since you opened the gate.", "Lie down. I will sit with you.", "Four hundred lived. I am holding the others.", "Every one of them was loved. Every one. Why should I let go?", "You are tired, Kael. I can hear how tired."], "hit": ["There. That was the hard part."], "low": ["So many names. I can not… I can not hold them all."], "drink": ["Do not drink. It only makes it longer."], "win": ["Hush now. I have you."]}}
## What the hero says back, once, in the middle of it.
static var REPLY := {"garrick": "They were wrong to shut it. So are you.", "orsa": "They are waiting for you. Not here.", "aldric": "You kept your oath. It is finished.", "morthael": "Then let me carry some of them."}
## --- a villain finds words in the middle of a fight ---
static var next_ := 6.
static var spoken := {} # what has been said in this fight
static var last := ""
static func quiet_():
	next_ = randf_range(5., 8.)
	spoken = {}
static func chatter(v: Node3D, k: String, dt: float):
	next_ -= dt
	var G := Game.I
	if G.party.guest() or v.hp <= 0 or G.state in ["cine", "film", "load"]:
		return
	var part: float = v.hp / v.top
	if part < .25 and not spoken.has("low"):
		spoken.low = 1
		bark(v, k, "low", true)
	elif part < .62 and not spoken.has("reply") and next_ < 3.:
		spoken.reply = 1
		next_ = 6.
		G.voice(null, "Kael", REPLY[k])
	elif G.P.pot > 24.4 and next_ < 4. and not spoken.has("drink"):
		spoken.drink = 1
		bark(v, k, "drink")
	elif next_ <= 0:
		bark(v, k, "taunt")
static func struck(): # he has just hit the hero
	var G := Game.I
	if G.party.guest() or next_ > 7. or randf() > .35:
		return
	if G.mini and is_instance_valid(G.mini) and G.mini.hp > 0:
		bark(G.mini, G.mini.type, "hit")
	elif G.boss and not G.boss.over:
		bark(G.boss, G.god, "hit")
static func bark(v: Node3D, k: String, what: String, now := false):
	var l: Array = BARK[k][what].filter(func(x): return x != last or BARK[k][what].size() < 2)
	if Voice.talking() and not now:
		return
	last = l.pick_random()
	next_ = randf_range(9., 15.)
	Game.I.voice(v, full(k), last)
static func full(k: String) -> String:
	return "Morthael" if k == "morthael" else "Vespera" if k == "vespera" else "The Bellkeeper" if k == "bellkeeper" else "Nyx" if k == "nyx" else "The Forgotten King" if k == "king" else "The Puppeteer" if k == "puppeteer" else "Abaddon" if k == "abaddon" else "The Unborn God" if k == "unborn" else "Aurevon" if k == "aurevon" else Mini.WHO[k].name
