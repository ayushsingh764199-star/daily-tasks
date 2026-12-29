class_name Mouth extends AudioStreamPlayer3D
## Sits in front of the lips, follows the head, and opens the mouth as wide as the voice is loud.
var a: Actor
var loud := ""
var t := 0.
var mime := 0. # seconds of silent talking still to come
var open := 0.
var head := 0
var big := 0. # how far this mouth opens, in metres
var visor := false # no mouth to see: the light behind the visor speaks
var glow := 3.
func fit(who: Actor):
	a = who
	bus = Voice.bus()
	attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	attenuation_filter_cutoff_hz = 20500
	max_db = 5
	panning_strength = .7
	head = a.bones.get("head", 0)
	var L: Array = Voice.LIPS.get(a.kind, [])
	var rest := a.sk.get_bone_global_rest(head).origin
	var at := Vector3(0, .08, .15)
	if L.size():
		at = Vector3(0, L[0], L[1]) - rest
		big = .013
		for i in a.mats.size():
			if i == a.mats.size() - 1:
				a.mats[i].set_shader_parameter("lips", Vector2(L[0], L[1]))
			elif a.kind in ["garrick", "bram", "rowan", "silas", "tobin", "ren", "corvin", "varric", "wray", "x00", "x02", "x06", "eirik", "bjorne", "torvald", "halvard", "w00", "w02", "w04", "w06", "halen", "hobb", "b00", "b02", "b06", "farid", "kasim", "s00", "s02", "s06", "orin", "quill", "radek", "u00", "u02", "u06", "brann", "hask", "dorn", "korr", "e00", "e02", "e06", "v02", "v06", "draven", "ragnar", "azrael"]: # the beard goes with the chin
				a.mats[i].set_shader_parameter("lips", Vector4(L[0] - .022, L[1], 1.45, .085))
	elif a.kind == "morthael":
		at = Vector3(0, 3.45, .45) - rest
		big = .055
		a.mats[0].set_shader_parameter("lips", Vector4(3.463, .45, 3.35, .16))
	else:
		visor = a.kind == "aldric"
	a.hold("head", self)
	position = at
	set_process(false)
func start(s: AudioStream, l: String, sec := 0.):
	loud = l
	mime = sec
	t = 0
	set_process(true)
	if s:
		stream = s
		volume_db = 3
		play()
	else:
		stop()
func busy() -> bool:
	return is_processing() and (playing or mime > 0)
func quiet():
	stop()
	mime = 0
	loud = ""
func _process(dt: float):
	var w := 0.
	t += dt
	if loud != "":
		var p := t if not playing else maxf(0, get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency())
		var i := int(p * Voice.RATE)
		if i >= loud.length():
			loud = ""
		else:
			w = (loud.unicode_at(i) - 48) / 9.
	elif mime > 0:
		mime -= dt
		w = clampf(absf(sin(t * 9.3)) * .8 * (.5 + .5 * sin(t * 2.7 + 1.)) + .1, 0, 1)
	open = lerpf(open, w, 1 - exp(-dt * (26. if w > open else 17.)))
	if loud == "" and mime <= 0 and not playing and open < .02:
		open = 0
		set_process(false)
	show_()
func show_():
	if not is_instance_valid(a):
		return
	if big > 0:
		var d := a.sk.get_bone_global_pose(head).basis * a.sk.get_bone_global_rest(head).basis.inverse() * Vector3(0, -1, .22)
		var v := Vector4(d.x, d.y, d.z, open * big)
		for q in a.mats:
			q.set_shader_parameter("talk", v)
	elif visor:
		a.mats[0].set_shader_parameter("glow", glow + open * 9.)
	if a.flow:
		a.flow.jaw = open
