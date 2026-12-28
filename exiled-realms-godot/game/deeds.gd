class_name Deeds
## Small goals that reward looking around. id, title, words, how many, gift
const LIST := [
	["talk", "Good neighbour", "Talk to 20 people", 20, "c:thimble"], ["talk2", "Everybody’s friend", "Talk to 50 people", 50, "h:snow"],
	["places", "Wanderer", "Find 10 places", 10, "p:3"], ["places2", "No road left", "Find 25 places", 25, "h:night"],
	["stones", "The long way home", "Wake 8 waystones", 8, "o:2"], ["chests", "Lid lifter", "Open 12 chests", 12, "c:coin"], ["chests2", "Nothing left to open", "Open 30 chests", 30, "t:venom"],
	["candles", "A light for each", "Light 12 grave candles", 12, "c:glass"], ["candles2", "Nobody in the dark", "Light 24 grave candles", 24, "c:root"],
	["quests", "Somebody who helps", "Finish 5 side quests", 5, "p:3"], ["quests2", "The one people ask for", "Finish 20 side quests", 20, "o:4"], ["quests3", "They tell the children about you", "Finish 40 side quests", 40, "t:gold"],
	["wolves", "Not today, wolf", "Beat 12 wolves", 12, "c:tooth"], ["foes", "Four hundred", "Beat 400 enemies", 400, "t:blood"], ["elite", "Names on a list", "Beat 6 named enemies", 6, "c:eye"],
	["deer", "Quiet feet", "Hunt 10 deer", 10, "o:2"], ["legend1", "Bigger than the stories", "Beat a legendary animal", 1, "o:3"], ["legend7", "The last of the legends", "Beat all 7 legendary animals", 7, "h:ghost"],
	["fish", "Patience", "Catch 10 fish", 10, "p:2"], ["fish2", "It looked back", "Catch every kind of fish", 10, "o:3"], ["combo", "Unbroken", "Land 25 hits without being hit", 25, "t:frost"], ["ride", "Hooves", "Ride 5 kilometres", 5000, "h:copper"], ["bounty", "Paid by the piece", "Finish 10 bounties", 10, "o:3"], ["bounty2", "They know your name", "Finish 100 bounties", 100, "h:snow"], ["veil", "Deeper", "Reach floor 25 of the Veil", 25, "t:ghost"], ["veil2", "The bottom", "Reach floor 100 of the Veil", 100, "c:eye"], ["photo", "Hold still", "Take a photo", 1, "p:1"]]
static func count(id: String) -> int:
	var S := Game.S
	var c: Dictionary = S.count
	match id:
		"talk", "talk2": return S.known.size()
		"places", "places2": return S.found.size()
		"stones": return S.lit.size()
		"chests", "chests2": return S.chests.size()
		"candles", "candles2": return S.candles.size()
		"quests", "quests2", "quests3": return (Game.I.party.mine.get("sqd", []) if Game.I.party.guest() else S.sqd).size()
		"wolves": return int(c.get("wolf", 0))
		"foes": return int(c.get("foes", 0))
		"elite": return int(c.get("elite", 0))
		"fish": return int(c.get("fish", 0))
		"fish2": return S.fish.size()
		"combo": return int(c.get("combo", 0))
		"ride": return int(c.get("ride", 0))
		"bounty", "bounty2": return int(c.get("bounty", 0))
		"veil", "veil2": return int(S.veil)
		"photo": return int(c.get("photo", 0))
		"legend1", "legend7": return Hunts.LIST.keys().filter(func(k): return int(c.get("legend_" + k, 0)) > 0).size()
		"deer": return int(c.get("deer", 0))
	return 0
static func add(k: String, n := 1):
	Game.S.count[k] = Game.S.count.get(k, 0) + n
static func check():
	for d in LIST:
		if not d[0] in Game.S.deeds and count(d[0]) >= d[3]:
			Game.S.deeds.append(d[0])
			var who := Game.I.spoils.owe(d[4])
			Game.ui.say("Deed done: %s.%s" % [d[1], "  %s carries your reward: %s." % [who, Spoils.title(d[4])] if who else ""], 6)
			Game.fx.play("level")
