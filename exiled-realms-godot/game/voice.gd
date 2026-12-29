class_name Voice
## Spoken words. Each voice sits in the speaker's mouth: it comes from that place in the world, and the lips move with it.
const LIPS := {"witness": [1.619, 0.149], "corvin": [1.567, 0.157], "wray": [1.567, 0.157], "varric": [1.567, 0.157], "x00": [1.567, 0.157], "x02": [1.567, 0.157], "x04": [1.567, 0.157], "x06": [1.567, 0.157], "isaura": [1.619, 0.149], "elara": [1.619, 0.149], "tessa": [1.619, 0.149], "x01": [1.619, 0.149], "x03": [1.619, 0.149], "x05": [1.619, 0.149], "x07": [1.619, 0.149], "eirik": [1.567, 0.157], "bjorne": [1.567, 0.157], "torvald": [1.567, 0.157], "halvard": [1.567, 0.157], "w00": [1.567, 0.157], "w02": [1.567, 0.157], "w04": [1.567, 0.157], "w06": [1.567, 0.157], "inga": [1.619, 0.149], "sunniva": [1.619, 0.149], "w01": [1.619, 0.149], "w03": [1.619, 0.149], "w05": [1.619, 0.149], "w07": [1.619, 0.149], "halen": [1.567, 0.157], "pike": [1.567, 0.157], "hobb": [1.567, 0.157], "b00": [1.567, 0.157], "b02": [1.567, 0.157], "b04": [1.567, 0.157], "b06": [1.567, 0.157], "mirela": [1.619, 0.149], "edda": [1.619, 0.149], "b01": [1.619, 0.149], "b03": [1.619, 0.149], "b05": [1.619, 0.149], "b07": [1.619, 0.149], "farid": [1.567, 0.157], "kasim": [1.567, 0.157], "orhan": [1.567, 0.157], "s00": [1.567, 0.157], "s02": [1.567, 0.157], "s04": [1.567, 0.157], "s06": [1.567, 0.157], "nadira": [1.619, 0.149], "zara": [1.619, 0.149], "samira": [1.619, 0.149], "s01": [1.619, 0.149], "s03": [1.619, 0.149], "s05": [1.619, 0.149], "s07": [1.619, 0.149], "orin": [1.567, 0.157], "irik": [1.567, 0.157], "quill": [1.567, 0.157], "radek": [1.567, 0.157], "u00": [1.567, 0.157], "u02": [1.567, 0.157], "u04": [1.567, 0.157], "u06": [1.567, 0.157], "nell": [1.619, 0.149], "isolde": [1.619, 0.149], "u01": [1.619, 0.149], "u03": [1.619, 0.149], "u05": [1.619, 0.149], "u07": [1.619, 0.149], "brann": [1.567, 0.157], "hask": [1.567, 0.157], "dorn": [1.567, 0.157], "korr": [1.567, 0.157], "e00": [1.567, 0.157], "e02": [1.567, 0.157], "e04": [1.567, 0.157], "e06": [1.567, 0.157], "sena": [1.619, 0.149], "wenna": [1.619, 0.149], "e01": [1.619, 0.149], "e03": [1.619, 0.149], "e05": [1.619, 0.149], "e07": [1.619, 0.149], "tobin": [1.568, .158], "odile": [1.6155, .155], "lucan": [1.566, .157], "maeve": [1.6165, .152], "ren": [1.568, .157], "asha": [1.6195, .148], "vespera": [1.6205, .148], "v00": [1.568, .157], "v01": [1.6205, .148], "v02": [1.567, .158], "v03": [1.6165, .152], "v04": [1.568, .157], "v05": [1.6205, .148], "v06": [1.577, .158], "v07": [1.6155, .155], "draven": [1.565, .157], "ragnar": [1.567, .158], "azrael": [1.570, .158], "seraphina": [1.6205, .148], "lyra": [1.6205, .147], "ravenna": [1.6205, .148], "celestia": [1.6205, .148], "bram": [1.5669, .161], "f00": [1.568, .161], "f01": [1.6194, .143], "f02": [1.5678, .157], "f03": [1.6226, .147], "f04": [1.5879, .164], "f05": [1.6165, .17], "f06": [1.5711, .165], "f07": [1.6274, .149], "f08": [1.5703, .156], "f09": [1.6189, .141], "f10": [1.5673, .158], "f11": [1.606, .158], "f12": [1.57, .159], "f13": [1.6241, .14], "f14": [1.5842, .161], "f15": [1.6214, .152], "f16": [1.5923, .185], "f17": [1.6215, .126], "f18": [1.5853, .187], "f19": [1.6141, .132], "garrick": [1.569, .155], "iona": [1.6241, .14], "mara": [1.6205, .155], "orsa": [1.6197, .158], "raider": [1.5678, .157], "raider2": [1.5678, .157], "raider3": [1.5678, .157], "rowan": [1.5699, .152], "silas": [1.5706, .15], "traveler": [1.5657, .161], "z1": [1.5709, .154], "z2": [1.5692, .157], "z3": [1.5697, .156], "z4": [1.5733, .151]}
const RATE := 25. # loudness steps in a second
static var book := {} # line -> how loud it is, moment by moment
static var read_ := false
static var now: Mouth # the one who has the word
static var teller: AudioStreamPlayer
static func clean(t: String) -> String:
	return t.replace("“", "").replace("”", "").replace("\n", " ").strip_edges()
static func key(who: String, t: String) -> String:
	return (who + "|" + clean(t)).md5_text().substr(0, 12)
static func has(k: String) -> bool:
	if not read_:
		read_ = true
		if FileAccess.file_exists("res://audio/voice/index.json"):
			book = JSON.parse_string(FileAccess.get_file_as_string("res://audio/voice/index.json"))
	return book.has(k)
static func length(who: String, t: String) -> float:
	var k := key(who, t)
	return book[k].length() / RATE if has(k) else 0.
static func bus() -> StringName:
	return &"Voice" if AudioServer.get_bus_index("Voice") >= 0 else &"Sfx"
## Let somebody speak. Without a recording the lips still move while the words appear.
static func speak(a: Actor, who: String, t: String, o := {}) -> float:
	var k := key(who, t)
	var there := has(k)
	if o.get("soft", false) and (not there or (is_instance_valid(now) and now and now.busy())):
		return 0. # a passing remark never talks over somebody
	hush()
	if a == null or not is_instance_valid(a):
		return tell(who, t)
	if a.mouth == null or not is_instance_valid(a.mouth):
		a.mouth = Mouth.new()
		a.mouth.fit(a)
	now = a.mouth
	now.unit_size = o.get("far", 9.)
	if there:
		now.start(load("res://audio/voice/%s.ogg" % k), book[k])
		return book[k].length() / RATE
	now.start(null, "", clampf(t.length() * .055, .6, 6.) if o.get("mime", true) else 0.)
	return 0.
## The story teller, who is nowhere to be seen.
static func tell(who: String, t: String) -> float:
	var k := key(who, t)
	if not has(k):
		return 0.
	if teller == null or not is_instance_valid(teller):
		teller = AudioStreamPlayer.new()
		teller.bus = bus()
		Game.I.add_child(teller)
	teller.stream = load("res://audio/voice/%s.ogg" % k)
	teller.play()
	return book[k].length() / RATE
static func hush():
	if now and is_instance_valid(now):
		now.quiet()
	now = null
	if teller and is_instance_valid(teller):
		teller.stop()
static func talking() -> bool:
	return (now != null and is_instance_valid(now) and now.playing) or (teller != null and is_instance_valid(teller) and teller.playing)
