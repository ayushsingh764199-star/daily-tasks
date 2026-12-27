class_name Glide extends ScrollContainer
## A list that follows the finger exactly, wherever it is touched, also on a button or a card, and glides on when the finger lets go.
## A short tap still presses the button under it; a drag never does. Things that have their own drag (the map, the hero) are in the group "own_drag".
const START := 12. # how far the finger moves before it is a drag
var pos := 0. # where the list is, with fractions, so slow glides don't stutter
var vel := 0.
var hold := false # a finger is down on the list
var drag := false
var eat := false # this touch only stopped a glide
var mine := false # the list decides about this finger
var from := Vector2.ZERO
var last := []
var quiet := false # our own event is on its way
func _ready():
	scroll_deadzone = 1000000 # the built-in finger scrolling stays out of the way
func top_() -> float:
	return maxf(0., get_v_scroll_bar().max_value - get_v_scroll_bar().page)
func put(y: float):
	pos = clampf(y, 0., top_())
	scroll_vertical = roundi(pos)
func own(p: Vector2) -> bool:
	for n in get_tree().get_nodes_in_group("own_drag"):
		if is_ancestor_of(n) and n.is_visible_in_tree() and n.get_global_rect().has_point(p):
			return true
	return false
func _input(e: InputEvent):
	if quiet or not is_visible_in_tree():
		return
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		if mine: # the same finger also arrives as a mouse, and that one is used
			get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			mine = get_global_rect().has_point(e.position) and not own(e.position)
			if not mine:
				vel = 0.
				return
			hold = true
			drag = false
			eat = absf(vel) > 90.
			vel = 0.
			pos = scroll_vertical
			from = e.position
			last = [[Time.get_ticks_usec(), e.position.y]]
			if eat:
				get_viewport().set_input_as_handled()
		elif hold:
			hold = false
			if drag:
				var now := Time.get_ticks_usec()
				last = last.filter(func(q): return now - q[0] < 110000)
				if last.size() > 1 and last[-1][0] - last[0][0] > 4000:
					vel = clampf(-(last[-1][1] - last[0][1]) / ((last[-1][0] - last[0][0]) * .000001), -5200., 5200.)
			if drag or eat:
				get_viewport().set_input_as_handled()
			drag = false
			eat = false
	elif e is InputEventMouseMotion and hold:
		var d: Vector2 = e.position - from
		if not drag and absf(d.y) > START and absf(d.y) > absf(d.x) * 1.1 and top_() > 0:
			drag = true
			from.y = e.position.y
			var up := InputEventMouseButton.new() # let go of the button under the finger, far away from it, so that it isn't pressed
			up.button_index = MOUSE_BUTTON_LEFT
			up.pressed = false
			up.position = Vector2(-9999, -9999)
			up.global_position = up.position
			quiet = true
			if not eat:
				var away := InputEventMouseMotion.new() # the button must first see the finger leave, or it counts as a press
				away.position = up.position
				away.global_position = up.position
				away.button_mask = MOUSE_BUTTON_MASK_LEFT
				get_viewport().push_input(away, true)
				get_viewport().push_input(up, true)
			quiet = false
		elif drag:
			put(pos - (e.position.y - from.y))
			from.y = e.position.y
		last.append([Time.get_ticks_usec(), e.position.y])
		if last.size() > 12:
			last.pop_front()
		if drag or eat:
			get_viewport().set_input_as_handled()
func _process(dt: float):
	if hold or absf(vel) < 12.:
		vel = 0. if not hold else vel
		return
	var y := pos
	put(pos + vel * dt)
	vel *= exp(-2.7 * dt)
	if pos == y or pos <= 0. or pos >= top_():
		vel = 0.
