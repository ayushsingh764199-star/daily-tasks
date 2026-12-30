class_name Oaths
## The eight personal quests, one for each hero (kit: personal_quests.json). Only that hero can start and go on with it; friends may help.
## New kinds of steps: sneak (get to something without being seen), turn (stones or mirrors that have to point the right way), film (a memory).
const CHARMS := {
	"oathx": ["The first plaque", "‘Nobody is left outside.’ Somebody scratched it in with a spoon.", "def", 12],
	"ledgerx": ["The real map", "Nine villages, in pencil. He pressed hard.", "run", 6],
	"boulderx": ["A small round stone", "It’s a perfectly ordinary stone. He’d know it anywhere.", "hp", 14],
	"lacex": ["A shoelace", "It’s tied now. Twice.", "mana", 20],
	"thawx": ["A river pebble", "It’s still cold on one side.", "def", 18],
	"trackx": ["A feather, a little damp", "Somebody has chewed it.", "stam", 14],
	"namex": ["A blank tag", "She keeps it in the inside pocket.", "hp", 12],
	"ribbonx": ["A hair ribbon", "Three knots. All of them wrong. All of them hers.", "pot", 24]}
const V := -2000.
const E := -4000.
const U := -6000.
const D := -8000.
const F := -12000.
const SEX := {"Corporal Hesse": "m", "The Voice of the King": "m", "Ott Pennick": "m", "Somebody small": "f", "Dagna": "f", "Magnus Reed": "m", "Little Reed": "f", "A child, a long way off": "f", "Ilse": "f"}
const SMALL := ["Somebody small", "Little Per", "Little Reed", "A child, a long way off", "Odd"]
const LIST := [
	{"id": "h_kael", "hero": "kael", "t": "The Order", "land": 0, "at": "The Old Keep", "lv": 10, "gold": 250, "xp": 600, "item": "c:oathx",
	"ask": "There is a keep in the west, with its gate torn off. I have walked round it four times, and I have told everybody that I was looking for firewood. I know those walls. I think that I stood on them.",
	"thx": "He said ‘shut it’, and I did not. That is all that I know about who I was. It is a good deal. It is enough to be going on with.",
	"steps": [
		{"k": "find", "t": "Find the three broken oath plaques at the Old Keep", "look": "rune", "act": "Read", "item": "Plaque", "at": [[-190, 166], [-222, 160], [-207, 131]], "say": ["‘We stand between.’ That was the first line. We used to shout it.", "‘We do not ask who knocks.’ …Somebody has tried to chisel that one out.", "‘Nobody is left outside.’ It is scratched in, by hand. It is my hand."], "then": "Three lines, and there were four. Something is knocking, under the stones."},
		{"k": "talk", "t": "Speak to the soldier who is still on duty", "at": [-198, 143, .8], "ghost": true, "who": ["f10", "Corporal Hesse"], "lines": [["Corporal Hesse", "Halt. Who goes… Captain? You’re late for your watch, sir. About ninety years."], ["", "Stand easy, Corporal. Where is everyone?"], ["Corporal Hesse", "Three scouts came in through the ruin last night, sir. Live ones. Raiders have got them in cages, like hens."], ["Corporal Hesse", "I’d have gone myself. But I’ve only the one arm, and it goes through things."]]},
		{"k": "find", "t": "Let the three scouts out", "look": "cage", "act": "Break the lock", "item": "Scouts free:", "at": [[-228, 172], [-186, 128], [-232, 138]], "say": ["“Is it a raid? Is it lunch? Oh, it’s a rescue! I had that third.”", "“I counted the bars. There’s nine. I counted them quite a lot.”", "“You opened it. You just walked up and you opened it. Are you allowed?”"], "then": "“They’re coming back! Captain, they’re coming BACK!”"},
		{"k": "hold", "t": "Stand in the gateway until the scouts are away", "at": [-205, 150], "lv": 10, "waves": [["raider", "raider"], ["raider", "archer", "raider"], ["raider", "raider", "archer", "raider"]]},
		{"k": "talk", "t": "Somebody is giving orders in the empty hall", "at": [-212, 152, 1.4], "ghost": true, "right": 1, "who": ["aldric", "The Voice of the King"], "lines": [["The Voice of the King", "Captain. The gate."], ["", "There are people outside it."], ["The Voice of the King", "There are always people outside it. That is what a gate is for. Shut it."], ["The Voice of the King", "I made you out of nothing. I gave you a name, and a helmet to keep it in. You will SHUT the GATE."]], "pick": [["“Yes, sire.”", "Good. …Why have your hands not moved? Captain? Why have your HANDS not moved?"], ["“No.”", "…What did you say to me?"]], "no": "Your hands do not move. They did not move the last time either. Think again."},
		{"k": "kill", "t": "Refuse the king’s guard", "at": [-207, 148], "foes": ["revenant", "revenant"], "lv": 11, "boss": ["revenant", "The King’s Own Hand", 1.3, 3.]},
		{"k": "film", "t": "Remember"}]},
	{"id": "h_draven", "hero": "draven", "t": "The Wrong Map", "land": 0, "at": "The Raiders’ Den", "lv": 12, "gold": 270, "xp": 680, "item": "c:ledgerx",
	"ask": "I used to carry letters for some very quiet people. One day I looked inside the bag. It was a map with nothing on it. That was the message. There’s a raiders’ den in the east that still uses their knots.",
	"thx": "Nine villages. I’ve got them all in my own handwriting, now. It’s dreadful handwriting. Nobody will ever be able to rub it out.",
	"steps": [
		{"k": "find", "t": "Find the courier’s ledger by the Raiders’ Den", "look": "letter", "act": "Take", "item": "Page", "at": [[228, -214], [269, -212], [232, -256]], "say": ["A page of villages, crossed out. Neatly. With a ruler.", "Another. ‘Never was a place here.’ There’s a jam stain on it. Somebody lived there.", "And the last. It’s got my initials in the corner. I carried this one."], "then": "It’s a cipher. The four stones by the road are the key to it."},
		{"k": "turn", "t": "Turn the four waystones until each points at a village that isn’t there", "act": "Turn", "look": "stone", "at": [[214, -204, 1], [221, -198, 3], [229, -197, 2], [237, -197, 1]], "n": 4, "link": [[], [], [1], [2]], "hint": "A stone that is right begins to glow. The last two also turn the stone before them.", "then": "They all point north. Into the den. There’s somebody in there who can still read this."},
		{"k": "sneak", "t": "Get to the cage without being seen", "act": "Pick the lock", "look": "cage", "at": [263, -247], "from": [226, -210], "guards": [[[238, -222], [252, -222]], [[245, -239], [255, -233]], [[268, -234], [270, -248]], [[252, -252], [240, -245]]], "then": "“You’re very quiet. I’ve been watching that door for a year, and you came out of the wall.”"},
		{"k": "lead", "t": "Bring the map maker out to the road", "at": [262, -242], "to": [214, -204], "who": ["f14", "Ott Pennick"], "say": "“Slowly, please. I’ve only had the one square metre.”", "ambush": [["raider", "archer", "raider"], [236, -216], 12]},
		{"k": "talk", "t": "Ask him what he was drawing", "at": [214, -204, -2.2], "who": ["f14", "Ott Pennick"], "lines": [["Ott Pennick", "They wanted me to draw the country without them. The nine. I said I’d want a bigger rubber."], ["", "And did you do it?"], ["Ott Pennick", "I drew them very, very small. You’d need a good glass. But they’re on there, all nine. I signed it in Little Marrow."], ["", "…That’s where I was born."], ["Ott Pennick", "Then you’re from somewhere, lad. I’ve got it in writing."]], "pick": [["“Can I keep it?”", "It’s yours. You carried the wrong one long enough."], ["“Draw them bigger.”", "Ha! With a proper brush. Yes. Yes, I believe I will."]]},
		{"k": "film", "t": "Remember"}]},
	{"id": "h_ravenna", "hero": "ravenna", "t": "Filed Under Other", "land": 0, "at": "Saint Aurel’s", "lv": 14, "gold": 290, "xp": 760, "item": "c:namex",
	"ask": "The church in the north-west has sunk, and half of its graves have lost their names. I can hear them. It is like a waiting room where nobody has been called. I should like to go and call them.",
	"thx": "Four names, and three doors, and one that I put back in my pocket. I shall say it. Not today. But I took it out and looked at it, and that is new.",
	"steps": [
		{"k": "find", "t": "Read the lost names on the graves of Saint Aurel’s", "look": "carve", "act": "Clean the stone", "item": "Name", "at": [[-191, -236], [-226, -232], [-232, -262], [-190, -266]], "say": ["Under the moss: ‘Agnes Marl. She was right about the roof.’", "‘Tobias. Just Tobias. He said that would do.’", "‘Pim, a good dog, and also Mr Hartley.’ In that order.", "This one has been scratched out from the inside. ‘…ette.’ That is all there is."], "then": "The mirrors in the yard have turned to look at you."},
		{"k": "turn", "t": "Turn the memorial mirrors so that the light goes round", "act": "Turn", "look": "mirror", "at": [[-196, -228, 2], [-222, -226, 1], [-228, -246, 3], [-194, -250, 2]], "n": 4, "link": [[1], [2], [3], []], "hint": "A mirror that is right catches the light. Each one also turns the next. Begin with the first.", "then": "The light goes all the way round, and there are three people standing in it."},
		{"k": "find", "t": "Say goodbye to the three who were stuck", "look": "shade", "act": "Say the name", "item": "Gone home:", "at": [[-203, -230], [-217, -239], [-206, -260]], "say": ["“Agnes Marl.” “PRESENT. Did they ever fix that roof? …Ha! I KNEW it.”", "“Tobias.” “Oh, that’s nice. That’s just how my mum used to say it.”", "“Mr Hartley.” “Has the dog gone on ahead? Then I’d better run.”"], "then": "There is one left. She only comes up to your belt."},
		{"k": "talk", "t": "Speak to the small one", "at": [-211, -247, .4], "ghost": true, "who": ["f17", "Somebody small"], "lines": [["Somebody small", "You said everybody else’s."], ["", "Yes. I did, didn’t I."], ["Somebody small", "Is it because you don’t know mine?"], ["", "I know it. I know it better than my own. It is only that when I say it, you will go."], ["Somebody small", "…I can wait a bit. I’m good at waiting. You taught me with the jigsaw."]], "pick": [["“A bit longer, then.”", "Okay. You’ve got mud on your nice coat."], ["“I will say it one day. I promise.”", "I know. You wrote it on your hand. I can see it from here."]]},
		{"k": "film", "t": "Remember"}]},
	{"id": "h_lyra", "hero": "lyra", "t": "Eleven Tracks", "land": 1, "at": "The Hidden Lake", "lv": 18, "gold": 320, "xp": 1000, "item": "c:trackx",
	"ask": "Shh. Hear that? …No. Nor me. There’s a whole lake down there, and not one frog. That’s how it started at home. First the frogs. I followed the last tracks out of my forest, and I never found out what was at the front of them.",
	"thx": "It wasn’t running away. All that time, I thought they’d run away! They were showing me the way out. And the last one kept looking round, to see if I was coming.",
	"steps": [
		{"k": "find", "t": "Follow the tracks round the Hidden Lake", "look": "paw", "act": "Look closer", "item": "Track", "at": [[V + 124, 98], [V + 127, 27], [V + 152, 14], [V + 200, 24]], "say": ["Deer. Six of them. They were walking on tiptoe. Deer don’t do that.", "Hare, fox, deer. All together. Nobody’s chasing anybody.", "Here they stopped, all of them, and listened. And then they ran.", "And this isn’t a paw at all. This is a hand."], "then": "Something is sitting in the reeds and breathing in."},
		{"k": "kill", "t": "Beat what has silenced the lake", "at": [V + 196, 34], "foes": ["wisp", "wisp"], "lv": 18, "boss": ["withered", "The Hush", 1.35, 3.]},
		{"k": "lead", "t": "Bring the healer to the sick grove", "at": [V + 128, 96], "to": [V + 126, 28], "who": ["v05", "Hana, the healer"], "say": "“I’ve got moss, honey, and a small trumpet. You’d be surprised.”", "ambush": [["withered", "wisp"], [V + 122, 60], 18]},
		{"k": "find", "t": "Help her clean the grove", "look": "herb", "act": "Plant", "item": "Planted:", "keep": true, "at": [[V + 127, 22], [V + 131, 18], [V + 134, 26], [V + 128, 32]], "then": "“Now we wait. And now we be very, very… LISTEN!”"},
		{"k": "hold", "t": "The herd is coming through. Keep it safe", "at": [V + 130, 25], "lv": 18, "herd": ["deer", "deer", "deer", "deer", "deer"], "waves": [["wolf", "wolf", "wolf"], ["withered", "wisp", "withered"], ["wolf", "wolf", "withered", "wisp"]]},
		{"k": "chase", "t": "One of them has not gone with the others", "look": "light", "pts": [[V + 118, 60], [V + 112, 92], [V + 128, 122], [V + 147, 124]], "then": "It waits for you on the hill. It looks round. It has always looked round."},
		{"k": "film", "t": "Remember"}]},
	{"id": "h_ragnar", "hero": "ragnar", "t": "Hold the Roof", "land": 2, "at": "The Mine Bell", "lv": 25, "gold": 380, "xp": 1500, "item": "c:boulderx",
	"ask": "There’s a mine in the caldera. I can hear it from here. The props are singing. That’s a bad thing, lad, when a prop sings. I’ve held one roof already. I’ve still got the shape of it in my shoulders.",
	"thx": "All out. ALL out! I counted. I counted twice, and then I sat down. There was a stone in the last cart, a small round one. I’ve kept it. Don’t ask me why, or I’ll tell you.",
	"steps": [
		{"k": "find", "t": "Set the four mine props upright", "look": "beam", "act": "Lift", "item": "Props standing:", "keep": true, "at": [[E + 110, -160], [E + 88, -156], [E + 92, -178], [E + 112, -178]], "then": "Tock. Tock-tock. Somebody down there is knocking back."},
		{"k": "talk", "t": "Speak to the voice behind the wall", "at": [E + 100, -152, .3], "who": ["e03", "Dagna"], "lines": [["Dagna", "Is that the ROOF? Or is that a PERSON?"], ["", "It’s a bit of both, lass. How many of you?"], ["Dagna", "Two. And my brother’s telling jokes. He won’t stop. I think he’s frightened."], ["", "…Let him. You let him tell them. Every single one. And you laugh, you hear me?"]]},
		{"k": "lead", "t": "Walk the miners out to the road", "at": [E + 100, -152], "to": [E + 60, -112], "who": ["e03", "Dagna"], "two": ["e00", "Little Per"], "say": "“Stay under my arms. If it falls, it falls on ME.”", "ambush": [["crawler", "sentry", "crawler"], [E + 82, -134], 25]},
		{"k": "kill", "t": "Something has picked up the heart of the mine", "at": [E + 101, -185], "foes": ["crawler", "crawler"], "lv": 26, "boss": ["sentry", "The Roof", 1.7, 3.4]},
		{"k": "use", "t": "Take back the gravity core", "look": "core", "act": "Lift it", "at": [E + 101, -185], "sound": "heavy", "then": "It weighs as much as a mountain, and it is the size of an apple. It fits your hand exactly."},
		{"k": "film", "t": "Remember"}]},
	{"id": "h_celestia", "hero": "celestia", "t": "Three Wrong Knots", "land": 3, "at": "The Wash Stones", "lv": 32, "gold": 430, "xp": 1900, "item": "c:ribbonx",
	"ask": "There are people camped at the wash stones who can’t sleep. Not won’t. Can’t. I know what that is. I’ve had two hundred and eleven of them on my own ward, and I never lost my temper once, and I’d like that written down.",
	"thx": "I took their bad dreams away, back home. All of them. I put them in me. I thought that was what a doctor was. …Somebody sat with ME, tonight. She was nine. She did my hair.",
	"steps": [
		{"k": "find", "t": "Pick sleep moss for the camp", "look": "herb", "act": "Pick", "item": "Bunch", "at": [[U - 92, 48], [U - 122, 52], [U - 74, 30], [U - 128, 4]], "say": ["It smells of cupboards. That’s how you know it’s fresh.", "Two. You need the ones that turn away when you look.", "Three. This one’s snoring. I’m not joking. Listen.", "Four. That’s a night’s sleep for thirty people, and I’ve got forty. It’ll do. It has to do."], "then": "Somebody has been in your bag. The lamp is gone. MY lamp!"},
		{"k": "talk", "t": "Ask the man who is running away very slowly", "at": [U - 76, 6, -1.2], "who": ["u04", "Magnus Reed"], "lines": [["Magnus Reed", "I haven’t got it. …All right, I’ve got it. It’s under my shirt. It’s very warm."], ["", "That lamp eats bad dreams. Do you know what it does with them after?"], ["Magnus Reed", "I don’t care! She’s not slept in nine days! She’s started seeing them with her eyes OPEN!"]], "pick": [["“Keep it tonight. Bring it back at breakfast.”", "…You’d let me? You don’t even know my name. It’s Magnus. It’s Magnus Reed. I’ll be there at six."], ["“Give it here, and take me to her.”", "You’ll come? Now? Mind the step. There isn’t one. I’m just… mind it."]]},
		{"k": "lead", "t": "Help the hurt guide back to the camp", "at": [U - 61, -23], "to": [U - 88, 40], "who": ["u02", "Signe"], "say": "“It’s only broken in two places. I’ve been to both of them.”", "ambush": [["echo", "echo"], [U - 74, 10], 32]},
		{"k": "hold", "t": "The bad dreams are coming. Stand at the beds", "at": [U - 90, 40], "lv": 32, "waves": [["echo", "echo", "echo"], ["threadling", "echo", "threadling"], ["echo", "threadling", "echo", "threadling"]], "then": "It’s quiet. That isn’t the frightening sort of quiet. That’s forty people breathing."},
		{"k": "talk", "t": "Somebody is still awake", "at": [U - 86, 44, -.8], "who": ["u05", "Little Reed"], "lines": [["Little Reed", "You haven’t gone to bed."], ["", "Doctors don’t, sweetheart. I’ll sit up. That’s my job."], ["Little Reed", "Who sits up with you, then?"], ["", "…"], ["Little Reed", "Turn round. My mum does this when it’s bad. I only know the one knot."]], "pick": [["Turn round", "Hold still. You’re WORSE than the horse."], ["“You ought to be asleep.”", "So should you. Turn ROUND."]]},
		{"k": "film", "t": "Remember"}]},
	{"id": "h_azrael", "hero": "azrael", "t": "The Garden Step", "land": 4, "at": "The Stargazer’s Rock", "lv": 38, "gold": 480, "xp": 2300, "item": "c:lacex",
	"ask": "There is a rock in the desert where somebody used to measure the sky, and in the ruin below it is a door that I recognise. I ought to. I built one just like it, in my cellar, in eleven nights. It worked. That was the trouble with it.",
	"thx": "I have written it up properly, under ‘Errors’. One: I looked for her in every world there is. Two: I did not look on the step. Three: there is no three. I only wanted it to be a longer list.",
	"steps": [
		{"k": "find", "t": "Collect three pieces of the door", "look": "shards", "act": "Take", "item": "Piece", "at": [[D - 160, -118], [D - 132, -142], [D - 150, -148]], "say": ["Blue glass, hand cut, badly. The maker was in a hurry. I know the feeling.", "This one hums in B flat. Mine hummed in B flat. I thought that I’d invented it.", "And here is a thumb print, in the glaze. A very small one."], "then": "There is writing in the ruin. It is older than the kings."},
		{"k": "order", "t": "Read the inscription in the right order: what opens, what waits, what is lost, what comes back", "act": "Read aloud", "foes": ["sandsentry", "sandsentry"], "lv": 37, "right": [2, 0, 3, 1], "at": [[D - 140, -124, "‘The step waits.’"], [D - 155, -135, "‘The tide comes back.’"], [D - 144, -114, "‘The door opens.’"], [D - 134, -132, "‘The key is lost.’"]], "then": "‘The door opens, the step waits, the key is lost, the tide comes back.’ …It isn’t a spell. It’s a nursery rhyme."},
		{"k": "turn", "t": "Turn the star stones on the Stargazer’s Rock", "act": "Turn", "look": "star", "at": [[D - 168.8, -214, 2], [D - 166, -216.6, 3], [D - 163.2, -214.4, 1], [D - 163.5, -210.5, 4], [D - 169, -210.5, 2]], "n": 5, "link": [[1], [2], [], [], [3]], "hint": "Five stars. The first turns the second, the second turns the third, and the fifth turns the fourth. Think before you touch.", "then": "The five stars come round, and stop. She used to call that one ‘the wonky chair’."},
		{"k": "chase", "t": "Follow the light down from the rock", "look": "light", "pts": [[D - 162, -210], [D - 152, -190], [D - 150, -166], [D - 146, -146]], "then": "Small wet footprints, on dry sand. They go up to the door."},
		{"k": "talk", "t": "There is somebody sitting on the step", "at": [D - 146, -134, .5], "ghost": true, "who": ["f16", "A child, a long way off"], "lines": [["A child, a long way off", "Papa? Is that you? You sound like you’re in a bucket."], ["", "It’s me. It’s me! Where are you? What can you see? Describe it to me EXACTLY."], ["A child, a long way off", "The garden. It’s raining. My lace is undone."], ["", "…"], ["A child, a long way off", "You always say. You always say, ‘Lace, please.’ You haven’t said it."]], "pick": [["“Lace, please.”", "Okay. …There. I did it twice. Are you coming in for tea?"], ["“Leave it. Just this once.”", "REALLY? …No. I’ll do it. I’d only fall over, and then you’d write a book."]]},
		{"k": "film", "t": "Remember"}]},
	{"id": "h_seraphina", "hero": "seraphina", "t": "The First Thaw", "land": 6, "at": "The Listening Ice", "lv": 48, "gold": 560, "xp": 3000, "item": "c:thawx",
	"ask": "There is an old shrine by the lake, west of Snowwatch. My family made a promise at one like it, a very long time ago: that winter should have the river, and we should have the town. I am the one who broke it. I should like to look at one, and not look away.",
	"thx": "I had it carved in ice that I failed. Ice is not a good thing to carve in. I went back in the morning, and it said only her name. And then it was a puddle, and it was spring.",
	"steps": [
		{"k": "find", "t": "Dig out the families who are snowed in", "look": "drift", "act": "Dig", "item": "Families out:", "at": [[F - 122, 44], [F - 126, 4], [F - 173, 41]], "say": ["“We’ve burnt the chairs, and we were just discussing the cat. The cat won the vote.”", "“Is it morning? Is it still Thursday? It’s been Thursday for AGES.”", "“There’s four of us, and a pig. Take the pig first, she’s expecting.”"], "then": "“There’s a mother and a boy who went to the lake for help. They’ve not come back.”"},
		{"k": "lead", "t": "Bring the mother and her boy off the ice", "at": [F - 183, 33], "to": [F - 122, 40], "who": ["w03", "Solveig"], "two": ["w05", "Odd"], "say": "“He won’t let go of my coat. I won’t let him. So that’s all right.”", "ambush": [["rime", "rime", "rime"], [F - 150, 46], 48]},
		{"k": "find", "t": "Light the four lamps of the frost shrine", "look": "lamp", "act": "Light", "item": "Lamps:", "keep": true, "at": [[F - 130, 26], [F - 126, 20], [F - 132, 14], [F - 137, 20]], "then": "The ice hums. Something under it says your name, with your title. Nobody who loved you ever used the title."},
		{"k": "kill", "t": "Face the oath that you broke", "at": [F - 132, 20], "foes": ["wail"], "lv": 48, "boss": ["rime", "The Winter Vow", 1.5, 3.2]},
		{"k": "talk", "t": "There is somebody by the lamps, wringing out her sleeves", "at": [F - 130, 22, .9], "ghost": true, "who": ["w01", "Ilse"], "lines": [["Ilse", "You’ve got frost on your eyebrows, Sera. You look like Grandfather."], ["", "Ilse. I broke the pact. I let the river go, and it went round the town, and it came to our house. I knew that it would come to our house."], ["Ilse", "I know. I was there. I had the lamp in the window so you’d know which way to look."], ["", "I looked at the town."], ["Ilse", "Four hundred people, Sera. I’d have been SO cross with you if you hadn’t."]], "pick": [["“I am sorry.”", "I know you are. You’ve been sorry for years. You’re very good at it. Try something else."], ["“I miss you.”", "There. THAT one. That’s the one you never say."]]},
		{"k": "film", "t": "Remember"}]}]
static func setup():
	Side.CHARMS.merge(CHARMS)
static func of(h := "") -> Dictionary:
	h = h if h != "" else Heroes.mine()
	for q in LIST:
		if q.hero == h:
			return q
	return {}
## Is this land reached in the story?
static func reached(land: int) -> bool:
	return land == 0 or Game.S.step >= Game.I.at("ch0%d_1" % (land + 1))
static func open(q: Dictionary) -> bool:
	return Game.S.step >= Game.I.at("ch01_1") and int(Game.S.level) >= q.lv and reached(q.land)
## Is the hero whose quest this is with us? Nobody else can go on with it.
static func here(q: Dictionary) -> bool:
	if not q.has("hero"):
		return true
	return Game.I.quests.guest() or Heroes.mine() == q.hero or Game.I.party.friends().any(func(k): return Game.I.party.allies[k].hero == q.hero)
## The hero says something, out loud and in writing.
static func words(t: String):
	Game.I.voice(null, Heroes.name_(), t, false)
	Game.ui.say("%s: “%s”" % [Heroes.name_(), t], 13.)
## The card on the hero page.
static func land(q: Dictionary) -> String:
	return "the Haunted Forest" if q.hero in ["ravenna", "draven"] else "the " + Lands.NAME[q.land]
static func card(u: Ui) -> Control:
	var q := of()
	var S := Game.S
	var b: Button = null
	var t: String = "Their own story: " + q.t
	if q.id in S.sqd:
		b = u.button("Watch again", func(): u.close_all(); Film.run(film(q.id), func(): pass))
		b.disabled = Game.I.state == "film" or not Lands.ready_(Lands.X[q.land]) or Lands.now() != q.land or Game.I.boss != null or Game.I.mini != null
		return u.card(t, "Finished. " + ("" if not b.disabled else "To see the memory again, go back to where it happened."), b, Ui.GOLD, "quest")
	if S.sq.has(q.id):
		b = u.button("Follow", func(): S.track = q.id; Game.I.save(); u.close_all(), S.track != q.id)
		return u.card(t, Game.I.quests.step(q.id).t, b, Ui.INK, "quest")
	if not open(q):
		return u.card("Their own story", "It opens at level %d%s." % [q.lv, "" if reached(q.land) else ", in " + land(q)], null, Ui.DIM, "quest")
	b = u.button("Begin", func(): u.close_all(); Game.I.quests.take(q.id); words(q.ask), true)
	b.name = "Oath"
	return u.card(t, "In %s, by %s." % [land(q), q.at.replace("The ", "the ")], b, Ui.GOLD, "quest")
# --- the memories ---
const DIM := [0., .35, .25, .5]
const MORN := [0., 0., .02, .06]
const EVE := [0., .1, .1, .45]
const PALE := [0., .5, .15, .25]
static func v(x, y, z) -> Vector3: return Vector3(x, y, z)
## One picture of a memory: how it is seen, the words, who stands there, and what else.
static func shot(c: Vector3, how: String, text: String, look: Array, who: Callable, o := {}) -> Dictionary:
	var cam: Array = {"near": [v(1.0, 1.6, 2.6), v(0, 1.45, 0), v(.7, 1.6, 2.0), v(0, 1.5, 0)], "left": [v(-1.1, 1.6, 2.7), v(.1, 1.4, 0), v(-.8, 1.6, 2.1), v(.1, 1.45, 0)], "two": [v(2.4, 1.5, 4.0), v(0, 1.25, 0), v(1.8, 1.5, 3.3), v(0, 1.3, 0)],
		"wide": [v(3.9, 2.2, 5.9), v(0, 1.1, 0), v(3.0, 2.5, 5.2), v(0, 1.1, 0)], "low": [v(-2.6, .9, 3.4), v(0, 1.2, 0), v(-2.0, .8, 2.9), v(0, 1.25, 0)], "down": [v(1.4, 1.7, 2.2), v(0, .5, 0), v(1.1, 1.6, 1.8), v(0, .5, 0)], "high": [v(4, 8, 9), v(0, .6, 0), v(3, 9, 10), v(0, .6, 0)], "back": [v(.7, 1.8, -3.2), v(0, 1.3, 4), v(.5, 1.8, -2.5), v(0, 1.3, 4)]}[how]
	var s := {"t": 6., "alone": true, "a": [c + cam[0], c + cam[1]], "b": [c + cam[2], c + cam[3]], "text": text, "look": look, "do": func(f): f.clear(); who.call(f)}
	s.merge(o, true)
	return s
static func at_(c: Vector3, x: float, z: float) -> Vector3:
	return Vector3(c.x + x, 0, c.z + z)
## Where each memory is seen: open ground near the last step.
const STAGE := {"h_kael": [-205, 168], "h_draven": [198, -190], "h_ravenna": [-191, -243], "h_lyra": [V + 128, 113], "h_ragnar": [E + 62, -113], "h_celestia": [U - 63, 39], "h_azrael": [D - 130, -114], "h_seraphina": [F - 107, 27]}
## Nine doorsteps, and no doors.
static func steps(f: Film, c: Vector3):
	for i in 9:
		var p := c + v([1.0, -1.0, .1, 2.4, -2.6, 1.6, -.9, 3.6, -4.][i], 0, [-.2, -1.6, -2.6, -2.2, -2.9, -4.2, -4.8, -4.4, -4.6][i])
		var n: MeshInstance3D = Game.I.shape(Quests.bx(1.2, .8, .55), load("res://mat/dstone.tres"), v(p.x, Game.H(p.x, p.z) + .1, p.z))
		n.rotation.y = i * .7
		Game.I.add_child(n)
		f.cast.append(n)
static func film(id: String) -> Array:
	var h := id.substr(2)
	var N := Heroes.name_(h)
	var c := v(STAGE[id][0], 0, STAGE[id][1])
	var me := func(f: Film, x: float, z: float, yaw: float, an := "w_stand", armed := false) -> Actor:
		var a: Actor = Homeward.one(f, h, c.x + x, c.z + z, yaw, an, armed)
		f.tag.h = a
		return a
	var put := func(f: Film, k: String, x: float, z: float, yaw: float, an := "w_stand", s := 1., ghost := false) -> Actor:
		var a: Actor = f.put(k, c.x + x, c.z + z, yaw, an, s)
		if ghost:
			f.ghost(a)
		return a
	var row := func(f: Film, l: Array, z: float, yaw: float, an := "w_stand", gap := 1.):
		for i in l.size():
			put.call(f, l[i], (i - (l.size() - 1) / 2.) * gap, z + .5 * (i % 2), yaw + (i % 3 - 1) * .2, an)
	var glow := func(f: Film, x: float, z: float, y: float, col := "#ffc880", e := 2.6, r := 8.): f.glow(c.x + x, c.z + z, y, col, e, r)
	var by := {"by": N, "on": "h"}
	var fin := func(t: String, look: Array) -> Dictionary: return shot(c, "back", "", look, func(f): me.call(f, 0., 0., 0., "w_stand", true), {"t": 4.6, "title": [t, "You remember a little more."], "sound": "gem"})
	match id:
		"h_kael": return [
			shot(c, "wide", "It was the ninth week of the siege. We had eaten the horses,\nand we had stopped saying their names.", DIM, func(f): row.call(f, ["raider2", "f10", "raider"], -.6, .2, "w_stand", 1.5); me.call(f, 0., 1., .2, "h_stand", true); glow.call(f, 2., 2., 1.8, "#ff9a50"), {"by": N, "song": "", "sound": "bell"}),
			shot(c, "two", "And then there were people outside. Bakers. Grandmothers. A boy with a goose.\nThey had run all night, because they had seen our lamps.", DIM, func(f): row.call(f, ["f08", "f17", "f13", "f05", "f16"], -.4, .1, "w_stand", .95); glow.call(f, 1., 2.4, 1.6), {"by": N, "song": "exile"}),
			shot(c, "left", "The king stood on the wall in his good cloak, and he said, ‘Shut it.’\nI had said yes to that voice for eleven years.", DIM, func(f): put.call(f, "aldric", .9, -.6, -.5, "w_stand", 1., true); me.call(f, -.2, 0., 1.0, "h_stand", true); glow.call(f, -1., 2., 1.8, "#ff9a50"), by),
			shot(c, "near", "I put my hand on the gate. I remember that it was warm.\nAnd I said the shortest word that I know.", DIM, func(f): me.call(f, 0., 0., .35, "h_stand", true); glow.call(f, 1.2, 2., 1.7, "#ffb060", 3.2), by),
			shot(c, "wide", "We lost the keep. It was in all the songs that we lost the keep.\nNobody ever put it in a song that they got in.", MORN, func(f): row.call(f, ["f08", "f17", "f13", "f05", "f16", "f02"], 1.2, 2.9, "LightWalking", .9); me.call(f, 2.4, -.8, -1.2, "h_stand", true), {"by": N, "song": "title"}),
			fin.call("The Order", MORN)]
		"h_draven": return [
			shot(c, "near", "They were very polite. They gave me a bag, and good boots, and one rule:\n‘Don’t look in the bag.’ I was nineteen. I thought it was love letters.", EVE, func(f): me.call(f, 0., 0., .4, "w_talk"); glow.call(f, 1.4, 2., 1.8), {"by": N, "on": "h", "song": "exile"}),
			shot(c, "two", "I looked once. It was a list of places that weren’t there any more.\nAnd I thought, that’s funny. I had soup in that one on Sunday.", DIM, func(f): me.call(f, -.2, 0., .5); glow.call(f, .9, 1.4, 1.4, "#ffe0b0", 2.2, 5.), by),
			shot(c, "wide", "So I went back. There was grass. There were nine doorsteps in the grass,\nand a woman sitting on one of them, with her shopping.", MORN, func(f): steps(f, c); put.call(f, "f13", 1.0, -.2, .3, "k_Sit_Floor_Idle").position.y += .42; me.call(f, -1.4, .8, 1.2), {"by": N, "sound": "whisper"}),
			shot(c, "left", "She said, ‘You’re the post, aren’t you? Is there anything for us?’\n…I’ve been trying to answer that ever since.", MORN, func(f): me.call(f, 0., 0., -.4, "w_mourn"); glow.call(f, -1., 2., 1.7, "#fff0d8", 1.6), by),
			shot(c, "near", "So that’s what I do near the door. I’m not leaving.\nI’m making sure that it says somewhere who came in.", EVE, func(f): me.call(f, 0., 0., .3, "w_stand", true); glow.call(f, 1.2, 2., 1.8), {"by": N, "on": "h", "song": "title"}),
			fin.call("The Wrong Map", EVE)]
		"h_ravenna": return [
			shot(c, "wide", "I washed the dead for thirty years. It is quiet work, and it is very good company.\nNobody on that table ever told me that it would be all right.", DIM, func(f): f.graves(6, c + v(0, 0, -1.6)); me.call(f, .2, .8, .3, "w_mourn"); f.candles(c.x + 1.2, c.z + .6), {"by": N, "song": "exile"}),
			shot(c, "near", "And one winter they brought me a small one.\nI knew the coat. I had sewn the buttons on it.", DIM, func(f): me.call(f, 0., 0., .3); glow.call(f, 1., 1.8, 1.5, "#bcd8ff", 2.2), {"by": N, "on": "h", "song": "", "sound": "whisper"}),
			shot(c, "left", "I wrote the label. You have to write the label. And where it says ‘name’,\nI could not make the pen go. So I wrote ‘other’. God forgive me. ‘Other.’", DIM, func(f): me.call(f, 0., 0., -.35, "w_mourn"); glow.call(f, -1., 1.8, 1.4, "#bcd8ff", 2.2), by),
			shot(c, "two", "Then the mirror on my wall began to read out names, at night. Hundreds of them.\nI listened to the end, every night, in case.", PALE, func(f): me.call(f, -.7, 0., .8); put.call(f, "f03", .9, -1.4, -.4, "w_stand", 1., true); put.call(f, "f12", 1.8, -1., -.6, "w_stand", 1., true); put.call(f, "f16", .3, -1.8, -.1, "w_stand", 1., true), {"by": N, "song": "exile"}),
			shot(c, "two", "I didn’t fall into the Exile, you know. I put on my good coat,\nand I knocked. She had never been anywhere without me.", EVE, func(f): me.call(f, -.3, 0., .5, "w_stand", true); put.call(f, "f17", .5, .1, -.3, "w_stand", .64, true); glow.call(f, 1., 2., 1.6), {"by": N, "song": "title"}),
			fin.call("Filed Under Other", EVE)]
		"h_lyra": return [
			shot(c, "near", "You know when you’re in a room, and a clock stops? And THEN you hear the clock?\nIt was like that. Only it was a forest.", MORN, func(f): me.call(f, 0., 0., .3, "w_talk"); glow.call(f, 1., 2., 1.8, "#dff0d0", 1.4), {"by": N, "on": "h", "song": "", "sound": "whisper"}),
			shot(c, "wide", "I shouted. I whistled. I did my owl. I do a really good owl.\nAnd nothing. All the way to the river, nothing.", MORN, func(f): me.call(f, 0., 0., 2.6, "w_stand", true), {"by": N, "song": "exile"}),
			shot(c, "down", "And there in the mud were eleven sets of tracks, side by side. Big ones, small ones.\nAnd the smallest had a limp. I’d put that bandage on MYSELF.", MORN, func(f): me.call(f, 0., -.3, .4, "CrouchIdle"), by),
			shot(c, "left", "I was so angry. I thought, you all left! You left and you didn’t TELL me!\nI ran after them for four days, just to say so.", EVE, func(f): me.call(f, 0., 0., -.5, "w_talk"); glow.call(f, -1., 2., 1.7), by),
			shot(c, "wide", "They’d walked slowly. That’s what I never saw. You can read it, in the mud.\nThey waited, every single night, till I’d nearly caught up.", EVE, func(f): me.call(f, 1.2, .4, -1.0, "CrouchIdle"); var b := Beast.new().setup("deer", c + v(-1.4, 0, -.3)); b.hold = true; b.yaw = 1.4; Game.I.add_child(b); b.tick(.01); b.rotation.y = 0.; b.a.rotation.y = 1.4; f.cast.append(b), {"by": N, "song": "title"}),
			fin.call("Eleven Tracks", MORN)]
		"h_ragnar": return [
			shot(c, "near", "My brother Tam was eight. He wasn’t supposed to be down there.\nHe’d brought me my sandwich. I’d left it on the wall.", DIM, func(f): me.call(f, 0., 0., .3, "w_talk"); glow.call(f, 1., 2., 1.8, "#ff9a50", 3.), {"by": N, "on": "h", "song": "exile"}),
			shot(c, "low", "Then the mountain sat down. So I stood under it. What else would you do?\nThere were thirty men behind me. I said, ‘Off you go, lads. Walk. Don’t run.’", DIM, func(f): me.call(f, 0., 0., -.2, "w_hug", true); row.call(f, ["e01", "e04", "e06"], -2.2, 2.4, "LightWalking", 1.3); glow.call(f, -1.2, 1.8, 1.2, "#ff8a40", 3.4), {"by": N, "sound": "heavy"}),
			shot(c, "left", "And there was a wall, and he was on the wrong side of it.\nAnd he’s telling me JOKES. He could hear that I was frightened, see.", DIM, func(f): me.call(f, 0., 0., -.35, "w_mourn"); glow.call(f, -1., 1.6, 1.4, "#ff9a50", 2.8), by),
			shot(c, "near", "‘Rag,’ he says. ‘Why did the stone go to school?’ And I said, ‘I don’t know, Tam.\nWhy did the stone go to school?’ And then the prop went.", DIM, func(f): me.call(f, 0., 0., .3); glow.call(f, 1., 1.8, 1.4, "#ff8040", 2.4), {"by": N, "on": "h", "song": ""}),
			shot(c, "wide", "Thirty men got out. They’ve a statue of me. I went and had a look at it, once.\nIt’s got its arms up. It’s the only man I ever met who knows how tired I am.", MORN, func(f): me.call(f, 0., 0., .3, "w_stand", true); f.put("e02", c.x - 1.9, c.z - .8, .6, "w_stand"), {"by": N, "song": "title"}),
			fin.call("Hold the Roof", MORN)]
		"h_celestia": return [
			shot(c, "wide", "It started in one bed, and in a week it was the whole ward. Nobody was ill.\nThey just couldn’t wake up properly. They were all in the same bad dream.", DIM, func(f): row.call(f, ["u01", "u03", "u06", "u07"], -.6, .1, "k_Sit_Floor_Idle", 1.1); me.call(f, 1.4, .9, -1.6); glow.call(f, 0., 1.6, 1.4, "#bcd0ff", 2.4), {"by": N, "song": "exile"}),
			shot(c, "near", "I found a lamp that could lift it out of them. Isn’t that marvellous?\nI did tell them that it had to go SOMEWHERE. I said it quite quietly.", DIM, func(f): me.call(f, 0., 0., .3, "w_talk"); glow.call(f, .5, 1.0, 1.3, "#ffe08a", 3.6, 5.), by),
			shot(c, "two", "Two hundred and eleven. I can tell you each of them. The stairs one. The teeth one.\nThere’s a man on Tuesdays who’s late for his own wedding. I’m EXHAUSTED for him.", PALE, func(f): me.call(f, 0., 0., .4, "w_mourn"); for i in 4: put.call(f, ["f03", "f08", "f12", "f16"][i], -2.2 + i * 1.5, -1.9, .1, "w_stand", 1., true), {"by": N, "sound": "whisper"}),
			shot(c, "left", "They all got better. They went home. Everybody said thank you, and nobody asked,\nand I thought, good. That means I’m doing it right.", MORN, func(f): me.call(f, 0., 0., -.35); glow.call(f, -1., 2., 1.7, "#fff0d8", 1.8), by),
			shot(c, "two", "…Three knots, and all of them wrong. I’m never taking it out.\nI’m going to go and lie down now. You’ll wake me if there’s a fire? ONE fire. A big one.", EVE, func(f): me.call(f, -.3, 0., .4, "k_Sit_Floor_Idle"); put.call(f, "u05", .5, -.5, -.4, "w_stand", .7); glow.call(f, 1., 1.6, 1.3), {"by": N, "on": "h", "song": "title"}),
			fin.call("Three Wrong Knots", EVE)]
		"h_azrael": return [
			shot(c, "near", "I was at chapter nine. I should like that to be noted. It was a good chapter.\nAnd she put her head round the door and said, ‘Papa, come and SEE.’", EVE, func(f): me.call(f, 0., 0., .3, "w_talk"); glow.call(f, 1., 1.8, 1.5), {"by": N, "on": "h", "song": "exile"}),
			shot(c, "left", "I said, ‘In a minute.’ I say it to this day, when I’m working. I hear it come out.\nIt was one of the longer minutes.", EVE, func(f): me.call(f, 0., 0., -.35); glow.call(f, -1., 1.8, 1.5), by),
			shot(c, "wide", "There was a shoe on the garden step, and the gate was open, and it was raining.\nI looked for eleven days. And then I stopped looking, and I began to build.", DIM, func(f): me.call(f, 0., 0., 2.7), {"by": N, "song": "", "sound": "whisper"}),
			shot(c, "two", "Everybody told me that a door like that would not open onto her. They were very kind.\nThey were quite right. It opened onto everything else.", PALE, func(f): Homeward.ring(f, c.x + 1.2, c.z - 1.6, -.4, "#5ad0ff"); me.call(f, -.5, 0., 1.6), {"by": N, "sound": "ward"}),
			shot(c, "near", "‘Lace, please.’ …I got to say it. Do you understand? I have been carrying that\nabout with me through nine worlds, and I got to put it DOWN.", MORN, func(f): me.call(f, 0., 0., .3, "w_stand", true); glow.call(f, 1., 1.8, 1.6, "#cfe8ff", 1.8), {"by": N, "on": "h", "song": "title"}),
			fin.call("The Garden Step", MORN)]
	return [
		shot(c, "wide", "For three hundred years we gave winter the river, and winter left us the town.\nIt was written on a shield. We polished it on Sundays.", DIM, func(f): row.call(f, ["w00", "w02", "w06"], -1.2, .2, "w_stand", 1.5); me.call(f, 0., .8, .2, "w_stand", true), {"by": N, "song": "exile"}),
		shot(c, "near", "Then one year it asked for more. It wanted the lower streets. The queen said, ‘Let it have them.’\nShe did not know the name of a single street.", DIM, func(f): me.call(f, 0., 0., .3, "w_talk", true); glow.call(f, 1., 1.8, 1.7, "#bcd8ff", 2.2), by),
		shot(c, "low", "So I broke it. The oath, and the shield, and the ice, in that order.\nIt is a terrible sound, a river that has been waiting for three hundred years.", PALE, func(f): me.call(f, 0., 0., -.3, "w_stand", true); f.glow(c.x - .8, c.z + 1.2, 1., "#9ad8ff", 4., 8.), {"by": N, "song": "", "sound": "heavy"}),
		shot(c, "left", "It had to go somewhere. I had drawn it, on the back of a menu. I knew where it would go.\nThere was a candle in her window. She always waited up.", EVE, func(f): me.call(f, 0., 0., -.35, "w_mourn"); glow.call(f, -1.2, 1.8, 1.4, "#ffb060", 2.8), by),
		shot(c, "two", "I have never lit one since. I shall buy a candle in Snowwatch tomorrow.\nA large one. I believe that they come in packets.", MORN, func(f): me.call(f, -.4, 0., .4); put.call(f, "w01", .6, -.3, -.3, "w_stand", 1., true); f.candles(c.x + .9, c.z + .9), {"by": N, "on": "h", "song": "title"}),
		fin.call("The First Thaw", MORN)]
