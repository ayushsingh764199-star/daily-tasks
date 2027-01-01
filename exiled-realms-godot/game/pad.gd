class_name Pad extends Node
## A game controller (Bluetooth or cable). Left stick: walk. Right stick: look. In the pages the stick or the cross moves a gold frame from button to button.
## X strike (hold: heavy), A jump, B dodge, Y use, LB crouch, RB keep an enemy in view, LT potion, RT horse, cross: the four special attacks, Start: menu, Select: map.
const KEYS := {JOY_BUTTON_X: "attack", JOY_BUTTON_A: "jump", JOY_BUTTON_B: "roll", JOY_BUTTON_LEFT_SHOULDER: "crouch", JOY_BUTTON_RIGHT_SHOULDER: "lock", JOY_BUTTON_DPAD_DOWN: "s0", JOY_BUTTON_DPAD_LEFT: "s1", JOY_BUTTON_DPAD_RIGHT: "s2", JOY_BUTTON_DPAD_UP: "s3"}
const WAYS := {JOY_BUTTON_DPAD_UP: Vector2.UP, JOY_BUTTON_DPAD_DOWN: Vector2.DOWN, JOY_BUTTON_DPAD_LEFT: Vector2.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2.RIGHT}
const DEAD := .18
var on := false # a controller was used last
var left := Vector2.ZERO
var right := Vector2.ZERO
var trig := [false, false]
var pick: BaseButton
var frame: Panel
var rest := 0. # until the stick may move the frame again
var ui: Ui
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	frame = Panel.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(1, .84, .5, .10)
	s.border_color = Color("#ffd27a")
	s.set_border_width_all(4)
	s.set_corner_radius_all(10)
	s.set_expand_margin_all(5)
	frame.add_theme_stylebox_override("panel", s)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.z_index = 50
	frame.visible = false
	ui.root.add_child(frame)
func playing() -> bool:
	return Game.I.state == "play" and ui.ed.is_empty()
func _input(e: InputEvent):
	if e is InputEventScreenTouch and e.pressed:
		on = false
		return
	if e is InputEventJoypadMotion:
		match e.axis:
			JOY_AXIS_LEFT_X: left.x = e.axis_value
			JOY_AXIS_LEFT_Y: left.y = e.axis_value
			JOY_AXIS_RIGHT_X: right.x = e.axis_value
			JOY_AXIS_RIGHT_Y: right.y = e.axis_value
			JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT:
				var i := 0 if e.axis == JOY_AXIS_TRIGGER_LEFT else 1
				var d: bool = e.axis_value > .5
				if d and not trig[i] and playing():
					ui.press(["potion", "horse"][i])
				trig[i] = d
		if absf(e.axis_value) > .4:
			on = true
	elif e is InputEventJoypadButton:
		on = true
		if playing():
			if e.pressed:
				match e.button_index:
					JOY_BUTTON_START: ui.open_menu()
					JOY_BUTTON_BACK: ui.screen("map")
					JOY_BUTTON_Y: ui.use_near()
					_:
						if KEYS.has(e.button_index):
							ui.press(KEYS[e.button_index])
			elif e.button_index == JOY_BUTTON_X:
				if Game.P.held > 0:
					Game.P.attack()
				Game.P.held = 0
		elif e.pressed:
			match e.button_index:
				JOY_BUTTON_A:
					if is_instance_valid(pick) and pick in choices():
						pick.pressed.emit()
				JOY_BUTTON_B, JOY_BUTTON_START: ui.back()
				_:
					if WAYS.has(e.button_index):
						move(WAYS[e.button_index])
		get_viewport().set_input_as_handled()
## What can be pressed right now: the talk, the page on top, or the button that skips a film.
func choices() -> Array:
	var from: Node = ui.talkbox if is_instance_valid(ui.talkbox) and ui.talkbox else ui.panel if ui.panel and is_instance_valid(ui.panel) else ui.root
	return from.find_children("*", "BaseButton", true, false).filter(func(b): return b.is_visible_in_tree() and not b.disabled and not b.is_queued_for_deletion() and b.size.x > 1.)
func move(d: Vector2):
	var l := choices()
	if l.is_empty():
		return
	if not is_instance_valid(pick) or not pick in l:
		pick = l[0]
	else:
		var a := pick.get_global_rect().get_center()
		var best: BaseButton = null
		var far := 1e9
		for b in l:
			var v: Vector2 = b.get_global_rect().get_center() - a
			var along := v.dot(d)
			if b == pick or along < 6.:
				continue
			var w := along + absf(v.cross(d)) * 2.2
			if w < far:
				far = w
				best = b
		if best:
			pick = best
			Game.fx.play("ui")
	var p: Node = pick.get_parent()
	while p:
		if p is ScrollContainer:
			p.ensure_control_visible(pick)
		p = p.get_parent()
func _process(dt: float):
	rest -= dt
	if not on:
		frame.visible = false
		return
	if playing():
		frame.visible = false
		pick = null
		if left.length() > DEAD:
			Game.P.inp = Vector2(left.x, -left.y).limit_length(1)
		elif ui.stick_id < 0 and not Input.is_anything_pressed():
			Game.P.inp = Vector2.ZERO
		if right.length() > DEAD:
			Game.I.turn += Vector2(-right.x, right.y * .7) * right.length() * 2.6 * dt * Game.I.cfg.sens
		return
	var l := choices()
	if left.length() > .6 and rest <= 0.:
		rest = .22
		move(Vector2(signf(left.x), 0) if absf(left.x) > absf(left.y) else Vector2(0, signf(left.y)))
	elif left.length() < .4:
		rest = 0.
	if not is_instance_valid(pick) or not pick in l:
		pick = l.filter(func(b): return b.name in ["Quest", "Next"] or b is Button and b.text in ["Continue", "Next", "Go", "Enter"])[0] if l.any(func(b): return b.name in ["Quest", "Next"] or b is Button and b.text in ["Continue", "Next", "Go", "Enter"]) else l[0] if l.size() else null
	frame.visible = pick != null and Game.I.state != "load"
	if pick:
		frame.global_position = pick.get_global_rect().position
		frame.size = pick.size
		frame.move_to_front()
