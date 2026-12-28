class_name Hsm extends RefCounted
## A small state machine for the enemies: each state is a pair of functions, in_<state> and do_<state>. Plain script, so it runs on every kind of phone.
var who: Object
var now := ""
var next := ""
var busy := false
var ways := {} # [from, event] -> to; from "" = from anywhere
func _init(o: Object):
	who = o
func way(from: String, to: String, event: StringName):
	ways[[from, event]] = to
func start(s: String):
	now = s
	who.call("in_" + s)
func dispatch(event: StringName) -> bool:
	var to: String = ways.get([now, event], ways.get(["", event], ""))
	if to == "":
		return false
	if busy: # finish this step first
		next = to
	else:
		start(to)
	return true
func update(dt: float):
	busy = true
	who.call("do_" + now, dt)
	busy = false
	if next != "":
		var s := next
		next = ""
		start(s)
