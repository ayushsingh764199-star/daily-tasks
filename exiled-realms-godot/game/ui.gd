class_name Ui extends CanvasLayer
## Everything on the screen: bars, thumb stick, buttons you can move, small map, talking, and the menus.
const INK := Color("#ece4d2")
const DIM := Color("#b3ab99")
const LINE := Color("#5d564a")
const EMBER := Color("#e8643a")
const BLOOD := Color("#a8322c")
const GOLD := Color("#d8b06a")
const SLATE := Color("#14171c")
const PAD := {"attack": ["sword", "Attack"], "roll": ["dodge", "Dodge"], "jump": ["jump", "Jump"], "crouch": ["crouch", "Crouch"], "s0": ["ward", "Oath Ward"], "s1": ["split", "Grave Split"], "s2": ["step", "Ember Step"], "s3": ["oath", "Last Oath"], "potion": ["pot", "Potion"], "lock": ["lock", "Lock on"], "horse": ["horse", "Horse"]}
const LAY := {"stick": ["l", 185, 180, 240], "attack": ["r", 128, 124, 166], "roll": ["r", 304, 98, 108], "jump": ["r", 262, 240, 108], "crouch": ["r", 124, 302, 108], "s0": ["r", 432, 90, 92], "s1": ["r", 402, 244, 92], "s2": ["r", 304, 372, 92], "s3": ["r", 150, 430, 92], "potion": ["r", 554, 90, 88], "lock": ["r", 536, 206, 88], "horse": ["l", 372, 84, 96]}
var th: Theme
var big: FontVariation
var root: Control
var hud: Control
var back_: Control
var panel: Control
var draw: Control
var bars := {}
var goal_l: Label
var dist_l: Label
var lv: Label
var say_l: Label
var toast_t: Label
var toast_s: Label
var act: Button
var bossbox: Control
var boss_s: Label
var talkbox: Control
var stick: Control
var btn := {}
var say_t := 0.
var toast_n := 0.
var hurt := 0.
var nums := []
var near := {}
var goals := []
var ht := 0.
var icons := {}
var touch := {}
var nub := Vector2.ZERO
var org := Vector2.ZERO
var stick_id := -1
var look_id := -1
var ed := {}
var edbar: Control
var safe := Vector4.ZERO
var load_b: ProgressBar
var load_l: Label
var pick := "Normal"
var open := ""
var inn := 0
var boss_n: Label
var land_tex: Texture2D
var mini: Control
var fps_l: Label
var calm := 1.
func box(c: Color, line := Color.TRANSPARENT, r := 0, m := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = line
	s.set_border_width_all(1 if line.a > 0 else 0)
	s.set_corner_radius_all(r)
	s.set_content_margin_all(m)
	s.content_margin_left = m * 1.6
	s.content_margin_right = m * 1.6
	return s
func _init():
	layer = 5
	th = Theme.new()
	var f: Font = load("res://fonts/alegreya-sans-latin-400-normal.woff2")
	var fb: Font = load("res://fonts/alegreya-sans-latin-700-normal.woff2")
	th.default_font = f
	th.default_font_size = 30
	big = FontVariation.new()
	big.base_font = load("res://fonts/cinzel-latin-700-normal.woff2")
	th.set_color("font_color", "Label", INK)
	th.set_color("font_color", "Button", INK)
	th.set_font("font", "Button", fb)
	for p in [["normal", "#1b1f26"], ["hover", "#1b1f26"], ["pressed", "#3a2a26"], ["disabled", "#15181d"], ["focus", "#00000000"]]:
		th.set_stylebox(p[0], "Button", box(Color(p[1]), LINE if p[0] != "focus" else GOLD, 4))
	th.set_color("font_disabled_color", "Button", Color("#7d7668"))
	th.set_stylebox("background", "ProgressBar", box(Color("#0a0b0dcc"), Color.TRANSPARENT, 3, 0))
	th.set_stylebox("slider", "HSlider", box(Color("#3a3d44"), Color.TRANSPARENT, 4, 4))
	th.set_stylebox("grabber_area", "HSlider", box(EMBER, Color.TRANSPARENT, 4, 4))
	th.set_stylebox("grabber_area_highlight", "HSlider", box(EMBER, Color.TRANSPARENT, 4, 4))
	var gi := GradientTexture2D.new()
	gi.width = 40
	gi.height = 40
	gi.fill = GradientTexture2D.FILL_RADIAL
	gi.fill_from = Vector2(.5, .5)
	gi.fill_to = Vector2(1, .5)
	gi.gradient = Gradient.new()
	gi.gradient.offsets = [0, .92, 1]
	gi.gradient.colors = [INK, INK, Color(INK, 0)]
	for n in ["grabber", "grabber_highlight"]:
		th.set_icon(n, "HSlider", gi)
func label(t: String, size := 30, c := INK, title := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", int(size * (1.18 if Game.I.cfg.big and size < 40 else 1.)))
	l.add_theme_color_override("font_color", c)
	if title:
		l.add_theme_font_override("font", big)
	return l
func soft(l: Label) -> Label:
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .85))
	l.add_theme_constant_override("shadow_outline_size", 5)
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l
func button(t: String, fn: Callable, main := false) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size.y = 84
	b.focus_mode = Control.FOCUS_NONE
	if main:
		b.add_theme_stylebox_override("normal", box(BLOOD, Color("#d0604e"), 4))
		b.add_theme_stylebox_override("hover", box(BLOOD, Color("#d0604e"), 4))
	b.pressed.connect(func(): Game.fx.play("ui"); fn.call())
	return b
func full(c: Control) -> Control:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	return c
func _ready():
	root = full(Control.new())
	root.theme = th
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	land_tex = load("res://ui/land.png")
	for k in PAD:
		icons[k] = load("res://ui/icons/%s.svg" % PAD[k][0])
	hud = full(Control.new())
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.visible = false
	root.add_child(hud)
	draw = full(Control.new())
	draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw.draw.connect(paint)
	hud.add_child(draw)
	var me := VBoxContainer.new()
	me.position = Vector2(26, 18)
	me.custom_minimum_size.x = 430
	me.add_theme_constant_override("separation", 5)
	me.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gr := GradientTexture2D.new() # soft shade so the words stay readable on a bright sky
	gr.gradient = Gradient.new()
	gr.gradient.set_color(0, Color(.03, .035, .05, .72))
	gr.gradient.set_color(1, Color(.03, .035, .05, 0))
	gr.fill = GradientTexture2D.FILL_RADIAL
	gr.fill_from = Vector2.ZERO
	gr.fill_to = Vector2(1, 0)
	var gs := TextureRect.new()
	gs.texture = gr
	gs.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gs.size = Vector2(760, 330)
	gs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(gs)
	hud.add_child(me)
	me.name = "Me"
	var row := HBoxContainer.new()
	me.add_child(row)
	row.add_child(soft(label("Kael", 26, INK, true)))
	lv = soft(label("", 24, INK))
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(lv)
	for p in [["hp", 18, BLOOD], ["mana", 11, Color("#4a78b8")], ["stam", 7, Color("#9aa653")]]:
		var b := ProgressBar.new()
		b.show_percentage = false
		b.custom_minimum_size.y = p[1]
		b.max_value = 1
		b.step = .001
		b.add_theme_stylebox_override("fill", box(p[2], Color.TRANSPARENT, 3, 0))
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		me.add_child(b)
		bars[p[0]] = b
	goal_l = soft(label("", 27))
	goal_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	me.add_child(goal_l)
	dist_l = soft(label("", 24, DIM))
	me.add_child(dist_l)
	mini = Control.new()
	mini.size = Vector2(168, 168)
	mini.draw.connect(paint_mini)
	mini.gui_input.connect(tap_mini)
	hud.add_child(mini)
	var mb := TextureButton.new()
	mb.texture_normal = load("res://ui/icons/menu.svg")
	mb.ignore_texture_size = true
	mb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	mb.size = Vector2(76, 76)
	mb.name = "Menu"
	mb.pressed.connect(open_menu)
	hud.add_child(mb)
	say_l = soft(label("", 32))
	say_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	say_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(say_l)
	toast_t = soft(label("", 58, INK, true))
	toast_s = soft(label("", 32))
	for l in [toast_t, toast_s]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hud.add_child(l)
	act = button("", use_near)
	act.add_theme_stylebox_override("normal", box(Color("#14171ce0"), GOLD, 42))
	act.visible = false
	hud.add_child(act)
	bossbox = VBoxContainer.new()
	bossbox.visible = false
	bossbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(bossbox)
	var bl := soft(label("Morthael, the Grave God", 30, INK, true))
	boss_n = bl
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bossbox.add_child(bl)
	var bb := ProgressBar.new()
	bb.show_percentage = false
	bb.custom_minimum_size.y = 20
	bb.max_value = 1
	bb.step = .001
	bb.add_theme_stylebox_override("fill", box(BLOOD, Color.TRANSPARENT, 3, 0))
	bossbox.add_child(bb)
	bars.boss = bb
	boss_s = soft(label("", 26, GOLD))
	boss_s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bossbox.add_child(boss_s)
	fps_l = label("", 20, DIM)
	hud.add_child(fps_l)
	get_viewport().size_changed.connect(fit)
	fit()
func fit():
	var v := root.get_viewport_rect().size
	var win := Vector2(DisplayServer.window_get_size())
	safe = Vector4.ZERO
	if OS.has_feature("mobile"):
		var s := DisplayServer.get_display_safe_area()
		var k := v.x / maxf(1, win.x)
		safe = Vector4(s.position.x * k, s.position.y * k, maxf(0, win.x - s.end.x) * k, maxf(0, win.y - s.end.y) * k)
	hud.get_node("Me").position = Vector2(26 + safe.x, 16 + safe.y)
	mini.position = Vector2(v.x - 190 - safe.z, 16 + safe.y)
	hud.get_node("Menu").position = Vector2(v.x - 280 - safe.z, 18 + safe.y)
	say_l.size = Vector2(460, 0)
	say_l.position = Vector2(v.x / 2 - 230, v.y - 270)
	toast_t.position = Vector2(0, v.y * .17)
	toast_t.size = Vector2(v.x, 70)
	toast_s.position = Vector2(0, v.y * .17 + 74)
	toast_s.size = Vector2(v.x, 50)
	bossbox.size = Vector2(620, 90)
	bossbox.position = Vector2(v.x / 2 - 310, 12 + safe.y)
	fps_l.position = Vector2(v.x / 2 - 60, 4)
# --- where the buttons are ---
func spot(k: String) -> Dictionary:
	var d: Array = LAY[k]
	var c: Dictionary = Game.I.cfg.lay.get(k, {})
	var side: String = c.get("side", ("r" if d[0] == "l" else "l") if Game.I.cfg.left else d[0])
	var x: float = c.get("x", d[1])
	var y: float = c.get("y", d[2])
	var v := root.get_viewport_rect().size
	return {"p": Vector2(x + safe.x if side == "l" else v.x - x - safe.z, v.y - y - safe.w), "r": c.get("s", d[3]) * .5, "o": c.get("o", 1.), "hide": c.get("hide", false) or (ed.is_empty() and locked(k))}
## Buttons for things that have not been earned yet stay away.
func locked(k: String) -> bool:
	if Game.S.is_empty() or not Game.S.has("horse"):
		return false
	return (k == "horse" and not Game.S.horse) or (k[0] == "s" and k.length() == 2 and Game.S.weapon < 0)
func paint():
	var v := draw.size
	if hurt > 0:
		for i in 8:
			draw.draw_rect(Rect2(Vector2.ONE * i * 9, v - Vector2.ONE * i * 18), Color(.5, .08, .06, hurt * .16 * (1 - i / 8.)), false, 10)
	for n in nums:
		if n.on:
			var w := th.default_font.get_string_size(n.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x
			draw.draw_string_outline(th.default_font, n.at - Vector2(w / 2, 0), n.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, 8, Color(0, 0, 0, minf(1, n.t * 3)))
			draw.draw_string(th.default_font, n.at - Vector2(w / 2, 0), n.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(n.c, minf(1, n.t * 3)))
	if Game.I.state == "play" and Game.I.cam:
		for f in Game.I.foes():
			if f.hp > 0 and f.hp < f.top:
				var p: Vector3 = f.global_position + Vector3.UP * (f.h + .15)
				if not Game.I.cam.is_position_behind(p):
					var s := Game.I.cam.unproject_position(p)
					draw.draw_rect(Rect2(s - Vector2(50, 5), Vector2(100, 9)), Color(0, 0, 0, .65))
					draw.draw_rect(Rect2(s - Vector2(48, 3), Vector2(96 * f.hp / f.top, 5)), BLOOD)
		if Game.P.lock and is_instance_valid(Game.P.lock):
			var p: Vector3 = Game.P.lock.global_position + Vector3.UP * minf(3.2, Game.P.lock.h * .6)
			if not Game.I.cam.is_position_behind(p):
				draw.draw_arc(Game.I.cam.unproject_position(p), 13, 0, TAU, 24, GOLD, 3, true)
	if not ed.is_empty():
		draw.draw_rect(Rect2(Vector2.ZERO, v), Color(.03, .035, .05, .72))
		for i in int(v.x / 80):
			draw.draw_line(Vector2(i * 80, 0), Vector2(i * 80, v.y), Color(1, 1, 1, .05))
	if Game.I.state in ["play", "menu"]:
		var s := spot("stick")
		var c: Vector2 = org if stick_id >= 0 else s.p
		draw.draw_circle(c, s.r, Color(.04, .05, .07, .25 * s.o), true, -1, true)
		draw.draw_arc(c, s.r, 0, TAU, 64, Color(INK, .28 * s.o), 2, true)
		draw.draw_circle(c + nub * s.r * .78, s.r * .42, Color(INK, .58 * s.o), true, -1, true)
		if not ed.is_empty():
			tag("stick", s, "Move")
		for k in PAD:
			var b := spot(k)
			if b.hide and ed.is_empty():
				continue
			var o: float = b.o * (.25 if b.hide else 1.)
			if ed.is_empty():
				if k[0] == "s" and k.length() == 2:
					o *= calm
				elif k == "lock":
					o *= clampf((calm - .42) / .58, 0, 1)
			if o < .03:
				continue
			var on: bool = (k == "crouch" and Game.P.crouch) or (k == "lock" and Game.P.lock != null) or (k == "horse" and Game.P.mounted != null)
			var down := touch.values().has(k)
			var r: float = b.r * (.94 if down else 1.)
			var cd := 0.
			var tot := 1.
			if k[0] == "s" and k.length() == 2:
				cd = Game.P.cd[int(k[1])]
				tot = Game.D.SKILLS[int(k[1])].cd
			elif k == "potion":
				cd = Game.P.pot
				tot = 25.
			var bg := Color(.23, .10, .07, .70) if k == "attack" else Color(.23, .18, .10, .70) if on else Color(.06, .07, .09, .62)
			if down:
				bg = Color(.40, .20, .14, .8)
			bg.a *= o
			draw.draw_circle(b.p, r, bg, true, -1, true)
			draw.draw_arc(b.p, r, 0, TAU, 56, Color(GOLD if on else Color("#e8794f") if k == "attack" else INK, (.9 if on else .6 if k == "attack" else .26) * o), 2.5, true)
			var z: float = r * 1.06
			var ic := Color(GOLD if on else INK, o * (.35 if cd > 0 or (k[0] == "s" and k.length() == 2 and Game.P.mana < Game.D.SKILLS[int(k[1])].mana) else .95))
			draw.draw_texture_rect(icons[k], Rect2(b.p - Vector2(z, z) / 2, Vector2(z, z)), false, ic)
			if cd > 0:
				draw.draw_arc(b.p, r - 4, -PI / 2, -PI / 2 + TAU * cd / tot, 48, Color(GOLD, .8 * o), 5, true)
				mid(str(ceili(cd)), b.p, 34, Color(INK, o))
			if k == "potion":
				draw.draw_circle(b.p + Vector2(r, -r) * .72, 19, Color(.13, .14, .17, o), true, -1, true)
				mid(str(Game.S.pots.health_small), b.p + Vector2(r, -r) * .72, 25, Color(INK, o))
			if not ed.is_empty():
				tag(k, b, PAD[k][1])
func mid(t: String, p: Vector2, s: int, c: Color):
	var f := th.get_font("font", "Button")
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s)
	draw.draw_string(f, p + Vector2(-w.x / 2, s * .34), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)
func tag(k: String, b: Dictionary, n: String):
	mid(n, b.p + Vector2(0, b.r + 22), 24, INK)
	if ed.k == k:
		draw.draw_arc(b.p, b.r + 10, 0, TAU, 40, GOLD, 4, true)
func paint_mini():
	if Game.P == null or Game.S.is_empty():
		return
	var c := Vector2(84, 84)
	var k := 3.4
	mini.draw_circle(c, 84, Color(.05, .065, .085, .72), true, -1, true)
	var an := Game.I.cam_yaw - PI
	var pt := func(x: float, z: float) -> Vector2:
		return Vector2((x - Game.P.position.x) * k, (z - Game.P.position.z) * k).rotated(an)
	var prev := Vector2.INF
	for i in 52:
		var z := 14. - i * 4
		var p: Vector2 = pt.call(Game.road(z), z)
		if prev != Vector2.INF and p.length() < 80 and prev.length() < 80:
			mini.draw_line(c + prev, c + p, Color("#8a7656"), 9, true)
		prev = p
	for s in houses:
		var p: Vector2 = pt.call(s[0], s[1])
		if p.length() < 74:
			mini.draw_set_transform(c + p, s[4] * -1 + an, Vector2.ONE)
			mini.draw_rect(Rect2(-s[2] * k, -s[3] * k, s[2] * 2 * k, s[3] * 2 * k), Color("#6a665c"))
			mini.draw_set_transform(Vector2.ZERO)
	var dot := func(p3: Vector3, col: Color, r: float, edge: bool):
		var p: Vector2 = pt.call(p3.x, p3.z)
		if p.length() > 74:
			if not edge:
				return
			p = p.normalized() * 74
		mini.draw_circle(c + p, r, col, true, -1, true)
	for f in Game.I.folk.values():
		if not f.hide:
			dot.call(f.position, Color("#a9c6e8"), 6, false)
	for f in Game.I.foes():
		if f.hp > 0:
			dot.call(f.position, Color("#e0503c"), 6, f.summoned)
	if Game.S.horse and not Game.P.mounted:
		dot.call(Game.I.horse.position, Color("#c98d5a"), 6, false)
	for p in Game.I.props:
		if p.o.has("side"):
			dot.call(p.pos, Color("#8ad0ff"), 6, false)
	for i in mini_i(goals.size()):
		dot.call(goals[i], Color("#ffc45a"), 9 if i == 0 else 7, true)
	mini.draw_arc(c, 83, 0, TAU, 64, LINE, 2, true)
	var a := an - (Game.P.yaw - PI)
	mini.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -13).rotated(a), c + Vector2(9, 10).rotated(a), c + Vector2(0, 5).rotated(a), c + Vector2(-9, 10).rotated(a)]), Color.WHITE)
func mini_i(n: int) -> int:
	return mini(n, 5) if false else (5 if n > 5 else n)
var houses := []
# --- fingers ---
func _input(e: InputEvent):
	if Game.I == null:
		return
	if not ed.is_empty():
		edit_input(e)
		return
	if Game.I.state != "play":
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			for k in PAD:
				var b := spot(k)
				if not b.hide and e.position.distance_to(b.p) < b.r * 1.12:
					if k == "lock" and calm < .5:
						continue
					touch[e.index] = k
					press(k)
					get_viewport().set_input_as_handled()
					return
			if over_ui(e.position):
				return
			var v := root.get_viewport_rect().size
			var left: bool = (spot("stick").p.x < v.x / 2)
			if stick_id < 0 and (e.position.x < v.x * .42 if left else e.position.x > v.x * .58):
				stick_id = e.index
				var r: float = spot("stick").r
				org = e.position.clamp(Vector2(r, r), v - Vector2(r, r))
				nub = Vector2.ZERO
			elif look_id < 0:
				look_id = e.index
		else:
			if touch.has(e.index):
				if touch[e.index] == "attack":
					if Game.P.held > 0:
						Game.P.attack()
					Game.P.held = 0
				touch.erase(e.index)
			if e.index == stick_id:
				stick_id = -1
				nub = Vector2.ZERO
				Game.P.inp = Vector2.ZERO
			if e.index == look_id:
				look_id = -1
	elif e is InputEventScreenDrag:
		if e.index == stick_id:
			var r: float = spot("stick").r * .78
			nub = ((e.position - org) / r).limit_length(1)
			Game.P.inp = Vector2(nub.x, -nub.y) if nub.length() > .12 else Vector2.ZERO
		elif e.index == look_id:
			Game.I.turn += Vector2(-e.relative.x, e.relative.y * .8) * .0030 * Game.I.cfg.sens
	elif e is InputEventKey and not e.echo: # handy on a computer
		var x := Input.get_axis("ui_left", "ui_right")
		var y := Input.get_axis("ui_down", "ui_up")
		Game.P.inp = Vector2(x, y).limit_length(1)
		if e.pressed:
			match e.keycode:
				KEY_J:
					Game.P.attack()
				KEY_K:
					Game.P.heavy()
				KEY_L:
					Game.P.roll()
				KEY_SPACE:
					Game.P.jump()
				KEY_C:
					Game.P.toggle_crouch()
				KEY_E:
					if not near.is_empty():
						near.go.call()
				KEY_M:
					screen("map")
func over_ui(p: Vector2) -> bool:
	return mini.get_global_rect().has_point(p) or hud.get_node("Menu").get_global_rect().has_point(p) or (act.visible and act.get_global_rect().has_point(p))
func press(k: String):
	if Game.I.cfg.buzz:
		Input.vibrate_handheld(8)
	match k:
		"attack":
			Game.P.held = .001
		"roll":
			Game.P.roll()
		"jump":
			Game.P.jump()
		"crouch":
			Game.P.toggle_crouch()
		"potion":
			Game.P.potion()
		"lock":
			Game.P.toggle_lock()
		"horse":
			Game.I.call_horse()
		_:
			Game.P.skill(int(k[1]))
func drop_fingers():
	touch.clear()
	stick_id = -1
	look_id = -1
	nub = Vector2.ZERO
	if Game.P:
		Game.P.inp = Vector2.ZERO
		Game.P.held = 0
# --- moving the buttons ---
func edit_open():
	shut()
	Game.I.state = "menu"
	hud.visible = true
	drop_fingers()
	ed = {"k": "attack", "old": JSON.stringify(Game.I.cfg.lay), "f": {}, "d": 0., "s": 0.}
	for n in hud.get_children():
		if n != draw:
			n.set_meta("v", n.visible)
			n.visible = false
	edbar = full(Control.new())
	edbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(edbar)
	var t := VBoxContainer.new()
	t.position = Vector2(34 + safe.x, 14 + safe.y)
	t.add_child(label("Move your buttons", 40, INK, true))
	t.add_child(label("Drag a button. Use two fingers to make it bigger or smaller.", 26, DIM))
	edbar.add_child(t)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	edbar.add_child(h)
	h.add_child(button("Reset", func(): Game.I.cfg.lay = {}; edit_pick(ed.k)))
	h.add_child(button("Cancel", func(): Game.I.cfg.lay = JSON.parse_string(ed.old); edit_close()))
	h.add_child(button("Save", func(): edit_close(); say("Buttons saved.", 1.6), true))
	h.reset_size()
	h.position = Vector2(root.get_viewport_rect().size.x - h.get_combined_minimum_size().x - 30 - safe.z, 16 + safe.y)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(Color("#14171cf2"), LINE, 6))
	p.position = Vector2(root.get_viewport_rect().size.x / 2 - 420, 130)
	p.custom_minimum_size.x = 560
	edbar.add_child(p)
	var v := VBoxContainer.new()
	p.add_child(v)
	var r := HBoxContainer.new()
	v.add_child(r)
	var n := label("", 32, INK, true)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(n)
	var hb := button("Hide", func(): edit_set(ed.k, {"hide": not spot(ed.k).hide}); edit_pick(ed.k))
	hb.custom_minimum_size.y = 64
	r.add_child(hb)
	ed.name = n
	ed.hb = hb
	for q in [["Size", "s", 70., 340.], ["Visibility", "o", .25, 1.]]:
		var l := HBoxContainer.new()
		v.add_child(l)
		var a := label(q[0], 27)
		a.custom_minimum_size.x = 170
		l.add_child(a)
		var sl := HSlider.new()
		sl.min_value = q[2]
		sl.max_value = q[3]
		sl.step = .01
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sl.custom_minimum_size.y = 48
		l.add_child(sl)
		ed["sl" + q[1]] = sl
		sl.value_changed.connect(slid.bind(q[1]))
	edit_pick("attack")
func edit_set(k: String, d: Dictionary):
	var c: Dictionary = Game.I.cfg.lay.get(k, {})
	c.merge(d, true)
	Game.I.cfg.lay[k] = c
func edit_pick(k: String):
	ed.k = k
	var b := spot(k)
	ed.busy = 1
	ed.name.text = "Move" if k == "stick" else PAD[k][1]
	ed.sls.value = b.r * 2
	ed.slo.value = b.o
	ed.hb.text = "Show" if b.hide else "Hide"
	ed.hb.visible = k not in ["stick", "attack"]
	ed.erase("busy")
func edit_input(e: InputEvent):
	if e is InputEventScreenTouch:
		if not e.pressed:
			ed.f.erase(e.index)
			ed.d = 0.
			return
		if ed.f.size() == 1:
			ed.f[e.index] = e.position
			return
		for c in edbar.get_children():
			if c.get_global_rect().has_point(e.position):
				return
		var best := ""
		var bd := 1e9
		for k in LAY:
			var b := spot(k)
			var d: float = e.position.distance_to(b.p) - b.r
			if d < 14 and d < bd:
				bd = d
				best = k
		if best != "":
			edit_pick(best)
			ed.f[e.index] = e.position
	elif e is InputEventScreenDrag and ed.f.has(e.index):
		ed.f[e.index] = e.position
		var b := spot(ed.k)
		var v := root.get_viewport_rect().size
		if ed.f.size() > 1:
			var p: Array = ed.f.values()
			var d: float = p[0].distance_to(p[1])
			if ed.d == 0:
				ed.d = maxf(60, d)
				ed.s = b.r * 2
			else:
				edit_set(ed.k, {"s": clampf(ed.s * d / ed.d, 70, 340)})
				edit_pick(ed.k)
		else:
			var q: Vector2 = (b.p + e.relative).clamp(Vector2(b.r, b.r), v - Vector2(b.r, b.r))
			var left := q.x < v.x / 2
			edit_set(ed.k, {"side": "l" if left else "r", "x": q.x - safe.x if left else v.x - q.x - safe.z, "y": v.y - q.y - safe.w})
func edit_close():
	Game.I.save_cfg()
	ed = {}
	edbar.queue_free()
	for n in hud.get_children():
		if n.has_meta("v"):
			n.visible = n.get_meta("v")
	if Game.S.is_empty() or Game.I.zone < 0:
		hud.visible = false
		Game.I.state = "title"
		title()
	else:
		Game.I.state = "play"
# --- messages ---
func say(s: String, n := 4.):
	say_l.text = s
	say_t = n
func toast(a: String, b := "", n := 3.2):
	toast_t.text = a
	toast_s.text = b
	toast_n = n
func num(p: Vector3, s: String, c: String):
	nums.append({"p": p + Vector3(randf_range(-.4, .4), 0, 0), "s": s, "c": Color(c), "t": .8, "on": false, "at": Vector2.ZERO})
func tick(dt: float):
	var P := Game.P
	var st := Game.stat()
	bars.hp.value = P.hp / st.hp
	bars.mana.value = P.mana / st.mana
	bars.stam.value = P.stam / 100
	hurt = maxf(.35 + (0. if Game.I.cfg.calm else .12) * sin(Time.get_ticks_msec() * .005) if P.hp / st.hp < .3 and P.dead <= 0 else 0., hurt - dt * 2)
	toast_n -= dt
	toast_t.modulate.a = clampf(toast_n * 2.5, 0, 1)
	toast_s.modulate.a = toast_t.modulate.a
	say_t -= dt
	say_l.modulate.a = clampf(say_t * 3, 0, 1)
	for n in nums.duplicate():
		n.t -= dt
		n.p.y += dt * 1.1
		n.on = not Game.I.cam.is_position_behind(n.p)
		n.at = Game.I.cam.unproject_position(n.p)
		if n.t <= 0:
			nums.erase(n)
	var hot := Game.I.boss != null or Game.I.mini != null or not Game.I.fight.is_empty() or Game.I.foes().any(func(f): return f.awake and f.hp > 0 and f.position.distance_to(P.position) < 24)
	calm = move_toward(calm, 1. if hot else .42, dt * 2)
	draw.queue_redraw()
	mini.queue_redraw()
	ht -= dt
	if ht > 0:
		return
	ht = .1
	lv.text = "Level %d%s" % [Game.S.level, ", Resolve %d" % P.res if P.res else ""]
	near = Game.I.nearest() if Game.I.state == "play" and P.dead <= 0 and P.move.is_empty() else {}
	act.visible = not near.is_empty() and ed.is_empty()
	if act.visible:
		act.text = near.label
		act.reset_size()
		act.position = Vector2(root.get_viewport_rect().size.x / 2 - act.size.x / 2, root.get_viewport_rect().size.y - 120 - safe.w)
	var q := Game.I.q()
	goals = Game.I.goals()
	var b := Game.I.boss
	var mb := Game.I.mini
	bossbox.visible = Game.I.state == "play" and ((b != null and not b.over) or mb != null)
	if b:
		boss_n.text = "Morthael, the Grave God"
		bars.boss.value = b.hp / b.top
		boss_s.text = b.status()
	elif mb:
		boss_n.text = "%s, %s" % [mb.c.name, mb.c.title.to_lower() if mb.c.title.begins_with("The M") else mb.c.title]
		bars.boss.value = mb.hp / mb.top
		boss_s.text = ""
	goal_l.visible = b == null
	dist_l.visible = b == null
	goal_l.text = q.text
	var c := ""
	if q.kind == "talk":
		c = "%d of %d" % [Game.S.prog.size(), q.who.size()]
	elif q.kind in ["collect", "lanterns"]:
		c = "%d of 3" % Game.S.prog.size()
	elif q.kind == "arm":
		c = "%d of %d gold" % [minf(Game.S.gold, Tale.MEND), Tale.MEND]
	if not goals.is_empty():
		c += (", " if c else "") + "%d m away" % int(goals[0].distance_to(P.position))
	dist_l.text = c
	fps_l.text = "%d fps" % Engine.get_frames_per_second() if Game.I.cfg.get("showfps") else ""
# --- screens ---
func loading(k: float, t: String):
	print("load ", t, " ", Time.get_ticks_msec())
	if panel == null:
		panel = full(ColorRect.new())
		panel.color = Color("#0b0d11")
		root.add_child(panel)
		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_CENTER)
		v.grow_horizontal = Control.GROW_DIRECTION_BOTH
		v.grow_vertical = Control.GROW_DIRECTION_BOTH
		v.add_theme_constant_override("separation", 22)
		panel.add_child(v)
		var a := label("The Exiled Realms", 60, INK, true)
		v.add_child(a)
		load_b = ProgressBar.new()
		load_b.show_percentage = false
		load_b.custom_minimum_size.y = 10
		load_b.max_value = 1
		load_b.step = .01
		load_b.add_theme_stylebox_override("fill", box(EMBER, Color.TRANSPARENT, 3, 0))
		v.add_child(load_b)
		load_l = label("", 28, DIM)
		load_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(load_l)
	load_b.value = k
	load_l.text = t
func shut():
	if panel:
		panel.queue_free()
		panel = null
	open = ""
func title():
	shut()
	hud.visible = false
	panel = full(Control.new())
	root.add_child(panel)
	var t := TextureRect.new()
	full(t)
	t.texture = load("res://art/title.jpg")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	panel.add_child(t)
	var g := TextureRect.new()
	full(g)
	var gt := GradientTexture2D.new()
	gt.fill_from = Vector2(0, .25)
	gt.fill_to = Vector2(0, 1)
	gt.gradient = Gradient.new()
	gt.gradient.colors = [Color("#0b0d1100"), Color("#0b0d11")]
	g.texture = gt
	panel.add_child(g)
	var l := VBoxContainer.new()
	l.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	l.grow_vertical = Control.GROW_DIRECTION_BEGIN
	l.offset_left = 60 + safe.x
	l.offset_bottom = -44
	l.custom_minimum_size.x = 780
	panel.add_child(l)
	l.add_child(label("The Exiled Realms", 84, INK, true))
	var p := label("Eight strangers woke inside a cursed world. Eight guardians hold the way out.", 32, Color("#d6cdb9"))
	p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_child(p)
	var n := VBoxContainer.new()
	n.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	n.grow_vertical = Control.GROW_DIRECTION_BEGIN
	n.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	n.offset_right = -60 - safe.z
	n.offset_bottom = -44
	n.custom_minimum_size.x = 440
	n.add_theme_constant_override("separation", 14)
	panel.add_child(n)
	var s := Game.I.load_save()
	if not s.is_empty():
		n.add_child(button("Continue, level %d" % s.level, func(): Game.I.begin(s), true))
	var nb := button("New game", func(): pass, s.is_empty())
	var sure := [s.is_empty()]
	nb.pressed.connect(new_game.bind(nb, sure))
	n.add_child(nb)
	n.add_child(button("Settings", screen.bind("settings")))
	n.add_child(button("Credits", screen.bind("credits")))
func play():
	shut()
	hud.visible = true
	if houses.is_empty():
		for s in JSON.parse_string(FileAccess.get_file_as_string("res://game/data.json")).solids:
			if not s.get("r"):
				houses.append([s.x, s.z, s.hx, s.hz, -atan2(s.s, s.c)])
func back():
	if Game.I.state == "play":
		screen("menu")
	elif not ed.is_empty():
		Game.I.cfg.lay = JSON.parse_string(ed.old)
		edit_close()
	elif Game.I.state == "film":
		Game.I.film.skip()
	elif open in ["menu", "map", "settings", "journal", "shop", "forge", "credits", "inn", "tales"]:
		close()
	elif Game.I.state == "title":
		Game.I.get_tree().quit()
func close():
	shut()
	if Game.S.is_empty() or Game.I.zone < 0:
		title()
	else:
		Game.I.state = "play"
func screen(n: String):
	shut()
	open = n
	drop_fingers()
	if Game.I.state != "title":
		Game.I.state = "paused"
	var S := Game.S
	var D := Game.D
	panel = full(ColorRect.new())
	panel.color = Color("#0e1116f4")
	root.add_child(panel)
	var sc := ScrollContainer.new()
	full(sc)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(sc)
	var mg := MarginContainer.new()
	mg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for m in [["left", 60 + safe.x], ["right", 60 + safe.z], ["top", 26 + safe.y], ["bottom", 40]]:
		mg.add_theme_constant_override("margin_" + m[0], int(m[1]))
	sc.add_child(mg)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	mg.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	var head := func(t: String, b := true):
		var l := label(t, 48, INK, true)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(l)
		if b:
			top.add_child(button("Back", close))
	var text := func(t: String, s := 30, c := INK) -> Label:
		var l := label(t, s, c)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
		return l
	var row := func(a: String, b: String, c: Control, col := INK):
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 24)
		var x := VBoxContainer.new()
		x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var la := label(a, 32, col)
		la.add_theme_font_override("font", th.get_font("font", "Button"))
		x.add_child(la)
		if b != "":
			var lb := label(b, 28, DIM)
			lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			x.add_child(lb)
		h.add_child(x)
		if c:
			c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(c)
		v.add_child(h)
		var ln := ColorRect.new()
		ln.color = Color("#333027")
		ln.custom_minimum_size.y = 1
		v.add_child(ln)
	var money := func():
		text.call("%d gold,  %d blue diamonds,  %d forge ore" % [S.gold, S.dia, S.ore], 30, GOLD)
	match n:
		"menu":
			var st := Game.stat()
			head.call("Kael", true)
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 14)
			v.add_child(h)
			for b in [["Map", "map"], ["Journal", "journal"], ["Stories", "tales"], ["Settings", "settings"]]:
				h.add_child(button(b[0], screen.bind(b[1])))
			h.add_child(button("Save and quit", func(): Game.I.state = "play"; Game.I.save(); Game.I.state = "title"; Game.I.zone = -1; Game.fx.sing("title"); Game.I.get_tree().reload_current_scene()))
			text.call("Level %d,  %d of %d experience.  Health %d of %d.  Attack %d.  Defence %d." % [S.level, S.xp, Game.xp_next(S.level), int(Game.P.hp), st.hp, int(st.atk), int(st.def)])
			money.call()
			if S.weapon < 0:
				row.call(Tale.HANDS[S.weapon][0], "Attack %d. Bram can mend your broken blade." % int(Tale.HANDS[S.weapon][1]), null)
			else:
				var w: Array = D.WEAPONS[S.weapon]
				row.call(w[0], "%s greatblade. %s." % [w[1], w[6]], null, Color(w[2]))
			row.call(Tale.ARMOUR[S.armour][0], "%s. Defence %d." % [Tale.ARMOUR[S.armour][1], int(Tale.ARMOUR[S.armour][2])], null, Color(Tale.ARMOUR[S.armour][3]))
			if S.horse:
				row.call("Bramble", "Your horse. Tap the horse button to call him, and again to get off.", null)
			var mb := button("Drink", func(): S.pots.mana_small -= 1; Game.P.regen.append({"t": 3., "mp": st.mana * .1}); screen("menu"))
			mb.disabled = S.pots.mana_small < 1
			row.call("Mana Elixir", "You have %d. Restores 30%% mana." % S.pots.mana_small, mb)
			text.call("Skill points: %d" % S.sp, 34)
			for p in [["off", "Edge", "Attack up 3%"], ["role", "Oath", "Stamina comes back faster, skills ready sooner"], ["sur", "Iron", "Health up 3%"]]:
				var ab := button("Add", func(): S[p[0]] += 1; S.sp -= 1; screen("menu"))
				ab.disabled = S.sp < 1 or S[p[0]] >= 5
				row.call("%s %d of 5" % [p[1], S[p[0]]], p[2], ab)
			for s in (D.SKILLS if S.weapon >= 0 else []):
				row.call(s.name, "%s Ready again after %d seconds." % [s.text, int(s.cd)], null)
		"map":
			head.call("Map")
			var m := Control.new()
			m.custom_minimum_size = Vector2(0, 560)
			m.draw.connect(paint_map.bind(m))
			v.add_child(m)
			text.call("White arrow: you.  Yellow: your goal.  Blue: people.  Light blue: side quests.", 26, DIM)
			text.call("All the realms", 38)
			var t := TextureRect.new()
			t.texture = load("res://art/map.jpg")
			t.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			t.custom_minimum_size = Vector2(1300, 860)
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			v.add_child(t)
			text.call("Open Grassland and the Haunted Forest are open. The other realms come in later updates.")
		"journal":
			var q := Game.I.q()
			head.call("Journal")
			text.call(q.ch, 36, GOLD)
			text.call(q.text)
			var g0 := Game.I.at("ch01_2")
			if S.step > g0 and S.step <= Game.I.at("ch01_3") or (S.step == g0 and not S.prog.is_empty()):
				for i in 3:
					if S.step > g0 or i in S.prog:
						row.call(D.STONES[i][0], D.STONES[i][1], null)
			if S.job:
				var j := Game.I.job(S.job.id)
				text.call("Work from the inn", 36, GOLD)
				row.call(j[2], "%s\n%d of %d done." % [j[3], int(S.job.got), j[5]], null)
			text.call("Side quests", 36, GOLD)
			for s in D.SIDE:
				var x = S.side.get(s.id)
				row.call(s.title, ("Finished" if x.get("done") else "%s. %d of 3." % [s.text, x.got.size()]) if x != null else "Ask " + D.TALK[s.giver].name + " for work", null)
			text.call("Story gems", 36, GOLD)
			text.call("Emerald of Remembrance. Seven are still missing." if S.gems.size() else "None yet. Eight are missing.")
		"shop":
			head.call("Shop")
			money.call()
			for s in D.SHOP:
				var b := button("Buy for %d gold" % s.price, buy.bind(s))
				b.disabled = S.gold < s.price or S.stock[s.id] < 1
				row.call(s.name, "%s. %d left." % [s.text, S.stock[s.id]], b)
		"forge":
			head.call("Bram’s forge")
			money.call()
			if S.weapon < 0:
				var b := button("Mend for %d gold" % Tale.MEND, func(): S.gold -= Tale.MEND; S.weapon = 0; close(); Game.I.gear(); toast(D.WEAPONS[0][0], "Your blade is whole. Four skills wake up with it.", 4); if Game.I.q().kind == "arm": Game.I.advance(), true)
				b.name = "Mend"
				b.disabled = S.gold < Tale.MEND or S.step < Game.I.at("prologue_3b")
				row.call(D.WEAPONS[0][0], "Your broken greatblade, made whole. Base attack %d, and it opens all four skills.%s" % [int(D.WEAPONS[0][4]), "" if S.step >= Game.I.at("prologue_3b") else " Bram wants to see you defend the cart first."], b, Color(D.WEAPONS[0][2]))
			else:
				var w: Array = D.WEAPONS[S.weapon]
				row.call(w[0], "%s. Base attack %d." % [w[1], int(w[4])], null, Color(w[2]))
				if S.weapon < 5:
					var x: Array = D.WEAPONS[S.weapon + 1]
					var c: Array = [[350, 3], [900, 6], [1800, 8], [3600, 12], [6000, 10]][S.weapon]
					var b := button("Forge", func(): S.gold -= c[0]; S.ore -= c[1]; S.weapon += 1; Game.I.gear(); screen("forge"), true)
					b.disabled = S.weapon > 0 or S.level < x[3] or S.gold < c[0] or S.ore < c[1]
					row.call(x[0], "%s. Base attack %d. %s.\nNeeds level %d, %d gold and %d forge ore.%s" % [x[1], int(x[4]), x[6], int(x[3]), c[0], c[1], " This tier comes with a later chapter." if S.weapon else ""], b, Color(x[2]))
			text.call("Armour", 36, GOLD)
			var ar: Array = Tale.ARMOUR[S.armour]
			row.call(ar[0], "You’re wearing this. Defence %d." % int(ar[2]), null, Color(ar[3]))
			if S.armour < 2:
				var ax: Array = Tale.ARMOUR[S.armour + 1]
				var ac: Array = Tale.PRICE[S.armour]
				var ab := button("Buy", func(): S.gold -= ac[0]; S.ore -= ac[1]; S.dia -= ac[2]; S.armour += 1; Game.I.gear(); screen("forge"), true)
				ab.disabled = S.gold < ac[0] or S.ore < ac[1] or S.dia < ac[2] or S.level < ac[3]
				row.call(ax[0], "%s. Defence %d.\nNeeds %s%d gold%s and %d blue diamond%s." % [ax[1], int(ax[2]), "level %d, " % ac[3] if ac[3] > 1 else "", ac[0], ", %d forge ore" % ac[1] if ac[1] else "", ac[2], "s" if ac[2] > 1 else ""], ab, Color(ax[3]))
		"inn":
			head.call("Rowan’s inn" if inn == 0 else "The Last Lantern inn")
			money.call()
			text.call(["A low fire, a long table, and Rowan pretending not to count the empty chairs." if inn == 0 else "Mara keeps the fire lit all night. Nobody asks her who it is for."][0], 30, DIM)
			var sl := HBoxContainer.new()
			sl.add_theme_constant_override("separation", 14)
			v.add_child(sl)
			if Game.I.q().kind == "inn":
				var rb := button("Rest", func(): close(); Game.I.sleep(true), true)
				rb.name = "Rest"
				sl.add_child(rb)
			else:
				sl.add_child(button("Sleep until morning", func(): close(); Game.I.sleep(false), true))
				if inn == 0:
					sl.add_child(button("Sleep until night", func(): close(); Game.I.sleep(true)))
			text.call("Work on the board", 36, GOLD)
			for j in Tale.JOBS:
				if j[1] != inn:
					continue
				var on: bool = S.job != null and S.job.id == j[0]
				var fin: bool = j[0] in S.jobs
				var jb := button("Doing it" if on else "Done today" if fin else "Take it", func(): Game.I.take_job(j[0]); close(); toast(j[2], "%d of them. A yellow mark shows the way." % j[5], 4), not on and not fin)
				jb.disabled = on or fin or S.step < Game.I.at("prologue_2")
				row.call(j[2], "%s\nPays %d gold%s and %d experience. Level %d." % [j[3], j[9], ", 1 blue diamond" if j[10] else "", j[11], j[8]], jb)
		"tales":
			head.call("Stories")
			text.call("The eight", 38, GOLD)
			for r in D.HEROES:
				tale(v, r[1], r[2], Tale.HERO[r[0]], "res://art/h_%s.jpg" % r[0])
			text.call("Those who stand in the way", 38, GOLD)
			for f in Tale.FOE:
				var known: bool = f[0] in S.met or (f[0] == "morthael" and S.gems.size() > 0)
				tale(v, f[1] if known else "Not met yet", f[2] if known else "", f[3] if known else "Their story opens when you meet them.", "")
		"settings":
			var cf: Dictionary = Game.I.cfg
			head.call("Settings")
			row.call("Buttons", "Move them anywhere and choose their size", button("Change buttons", edit_open, true))
			var cyc := func(k: String, opts: Array, names := {}) -> Button:
				return button(str(names.get(cf[k], cf[k])), cycle.bind(k, opts, sc))
			row.call("Graphics", "Auto draws a little less if your phone gets slow", cyc.call("gfx", ["Auto", "Low", "Medium", "High"]))
			row.call("Pictures per second", "60 stays cool. 120 is smoother but uses more battery.", cyc.call("fps", [60, 120], {}))
			row.call("Safe graphics", "Turn on if the picture looks broken. Works after you close and reopen the game.", button("On" if Game.I.safe_gfx() else "Off", func(): Game.I.set_safe_gfx(not Game.I.safe_gfx()); screen("settings")))
			row.call("Difficulty", "Changes damage and how early you’re warned", button(S.diff if not S.is_empty() else pick, next_diff.bind(sc)))
			for q in [["Camera speed", "sens", .4, 2.], ["Music", "mus", 0., 1.], ["Sounds", "sfx", 0., 1.]]:
				var sl := HSlider.new()
				sl.min_value = q[2]
				sl.max_value = q[3]
				sl.step = .05
				sl.value = cf[q[1]]
				sl.custom_minimum_size = Vector2(420, 60)
				sl.value_changed.connect(func(x): cf[q[1]] = x; Game.I.set_vol(); Game.I.save_cfg())
				row.call(q[0], "", sl)
			for q in [["View from Kael’s eyes", "fp"], ["Camera shake", "shake"], ["Calm effects (less flashing)", "calm"], ["Bigger text (after reopening)", "big"], ["Vibration", "buzz"], ["Left-handed buttons", "left"], ["Show pictures per second", "showfps"]]:
				if not cf.has(q[1]):
					cf[q[1]] = false
				row.call(q[0], "", cyc.call(q[1], [true, false], {true: "On", false: "Off"}))
		"credits":
			head.call("Credits")
			text.call("Story, characters and world: The Exiled Realms development kit.")
			for c in [["Godot Engine", "MIT licence"], ["Cat’s Godot 4 Souls-Like Template, by Cat Prisbrey", "Fighting and movement motions, sword trail and many sounds. Public domain."], ["KayKit Adventurers, by Kay Lousberg", "Spell and everyday motions. CC0."], ["Phantom Camera, by Marcus Skov and contributors", "Camera. MIT licence."], ["LimboAI, by Serhii Snitsaruk and contributors", "Enemy behaviour. MIT licence."], ["Terrain3D, by Cory Petkovsek, Roope Palmroos and contributors", "Used to build the land. MIT licence."], ["MakeHuman community, packed by Ara 3D", "Human bodies, skins, eyes and hair. CC0."], ["Poly Haven and ambientCG", "Wall, roof, wood, cloth, ground and rock pictures. CC0."], ["Alegreya Sans and Cinzel", "Fonts. SIL Open Font License."]]:
				row.call(c[0], c[1], null)
		"roster":
			head.call("Choose your hero", false)
			var g := HBoxContainer.new()
			g.add_theme_constant_override("separation", 12)
			v.add_child(g)
			for i in D.HEROES.size():
				var r: Array = D.HEROES[i]
				var ok: bool = r[0] == "kael"
				var c := VBoxContainer.new()
				c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var b := TextureButton.new()
				b.texture_normal = load("res://art/h_%s.jpg" % r[0])
				b.ignore_texture_size = true
				b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_COVERED
				b.custom_minimum_size.y = 330
				b.modulate = Color.WHITE if ok else Color(.35, .35, .38)
				b.name = "pick_" + r[0]
				b.pressed.connect(choose_hero.bind(ok))
				c.add_child(b)
				c.add_child(label(r[1], 26, INK if ok else DIM, true))
				var d := label(r[3] if ok else "Comes later", 22, DIM)
				c.add_child(d)
				g.add_child(c)
		"ready":
			head.call("The Gravewood Ossuary", false)
			text.call("Something very old is standing in the fog. It has been waiting.", 36)
			text.call("Recommended level 15. You are level %d, with %d health potions." % [S.level, S.pots.health_small])
			text.call("You’re healed, and you go in with at least 5 potions. Red shapes on the ground show where a hit will land. Move out before they fill. After his slam, his chest opens.")
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 14)
			v.add_child(h)
			h.add_child(button("Not yet", close))
			var fb := button("Enter", func(): shut(); Game.I.start_boss(), true)
			fb.name = "Enter"
			h.add_child(fb)
		"victory":
			head.call("Morthael rests", false)
			text.call("You carry the Emerald of Remembrance. When you hold it to your helm, it says names. One of them is Aurevon.", 36)
			text.call("%d experience, %d gold, 2 blue diamonds and 3 forge ore." % [int(D.BOSS.reward.xp), int(D.BOSS.reward.gold)], 30, GOLD)
			text.call("That’s the end of this part. Next in the story is Cherry Blossom Valley and Vespera, the Mourning Bride. You can keep exploring, finish side quests or forge a better blade.")
			v.add_child(button("Keep playing", func(): close(); Game.I.setup(); Game.I.roam(), true))
func tale(v: VBoxContainer, a: String, b: String, t: String, pic: String):
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 26)
	if pic != "":
		var i := TextureRect.new()
		i.texture = load(pic)
		i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		i.custom_minimum_size = Vector2(190, 250)
		i.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		h.add_child(i)
	var x := VBoxContainer.new()
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x.add_child(label(a, 34, INK if b != "" else DIM, true))
	if b != "":
		x.add_child(label(b, 26, GOLD))
	var l := label(t, 30, Color("#d6cdb9") if b != "" else DIM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	x.add_child(l)
	h.add_child(x)
	v.add_child(h)
	var ln := ColorRect.new()
	ln.color = Color("#333027")
	ln.custom_minimum_size.y = 1
	v.add_child(ln)
func keep_scroll(y: int):
	await get_tree().process_frame
	if panel:
		panel.get_child(0).scroll_vertical = y
func paint_map(m: Control):
	var w := minf(m.size.x, 560 * 277. / 120)
	var k := w / 277
	var o := Vector2((m.size.x - w) / 2, 0)
	m.draw_texture_rect(land_tex, Rect2(o, Vector2(w, 120 * k)), false)
	var at := func(x: float, z: float) -> Vector2:
		return o + Vector2((50 - z) * k, (x + 60) * k)
	for s in houses:
		m.draw_set_transform(at.call(s[0], s[1]), PI / 2 - s[4], Vector2.ONE)
		m.draw_rect(Rect2(-s[2] * k, -s[3] * k, s[2] * 2 * k, s[3] * 2 * k), Color("#4a3226"))
	m.draw_set_transform(Vector2.ZERO)
	var dot := func(p: Vector3, c: Color, r: float):
		m.draw_circle(at.call(p.x, p.z), r + 2.5, SLATE, true, -1, true)
		m.draw_circle(at.call(p.x, p.z), r, c, true, -1, true)
	for f in Game.I.folk.values():
		if not f.hide:
			dot.call(f.position, Color("#a9c6e8"), 8)
	for p in Game.I.props:
		if p.o.has("side"):
			dot.call(p.pos, Color("#8ad0ff"), 8)
	for p in Game.I.goals():
		dot.call(p, Color("#ffc45a"), 11)
	for t in [["Hearthcross", 6, -33, 28], ["Old Road", -36, 24, 24], ["Lantern Hollow", -112, 30, 24], ["Haunted Forest", -100, -40, 28], ["Ossuary", -200, 30, 25]]:
		var p: Vector2 = at.call(t[2], t[1])
		var ws := big.get_string_size(t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, t[3]).x
		m.draw_string_outline(big, p - Vector2(ws / 2, 0), t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, t[3], 8, Color(SLATE, .85))
		m.draw_string(big, p - Vector2(ws / 2, 0), t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, t[3], INK)
	var c: Vector2 = at.call(Game.P.position.x, Game.P.position.z)
	var a := PI / 2 - (Game.P.yaw - PI)
	m.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -22).rotated(a), c + Vector2(15, 16).rotated(a), c + Vector2(0, 8).rotated(a), c + Vector2(-15, 16).rotated(a)]), Color.WHITE)
# --- talking ---
func talk(id: String):
	var S := Game.S
	var T: Dictionary = Game.D.TALK[id]
	var q := Game.I.q()
	var first: bool = not id in S.met
	var L: Array = (T.first if first else T.again).duplicate()
	var after := []
	if first:
		S.met.append(id)
	if q.kind == "talk" and id in q.who and not id in S.prog:
		after.append(met.bind(id, q.who.size()))
	if id == "bram" and S.weapon == -2:
		after.append(func(): S.weapon = -1; Game.I.gear(); toast("Bram’s staff", "Better than bare hands. Earn 80 gold to mend your blade.", 4))
	if id == "iona" and q.id == "prologue_4d":
		L = ["I watched you last night. You stood in that gate the way he used to.", "This is Bramble. He belonged to Garrick’s youngest. He’s the only horse in this village that still looks north.", "I think he’s waiting for her. Take him. Somebody should go and look."]
		after.append(func(): S.horse = true; Game.I.save(); toast("Bramble", "Tap the horse button to call him. He runs twice as fast as you.", 5))
	if id == "traveler" and q.kind == "escort":
		after.append(func(): Game.I.escort = Game.I.folk.traveler; Game.I.escort.follow = true; Game.I.escort.ambush = false; say("Lead the traveller to the gate.", 3))
	var sd = null
	for s in Game.D.SIDE:
		if s.giver == id:
			sd = s
	var ask := [false]
	if sd != null:
		var x = S.side.get(sd.id)
		if x == null:
			ask[0] = not (q.kind == "talk" and id in q.who and first)
		elif not x.get("done"):
			if x.got.size() > 2:
				L = ["All three, and none of them whispering. You have careful hands." if id == "mara" else "All three! The road lamps will burn tonight."]
				after.append(func(): x.done = true; Game.I.grant("side:" + sd.id, sd); toast(sd.title, "%d experience and %d gold" % [int(sd.xp), int(sd.gold)]); Game.fx.play("gem"); Game.I.save())
			else:
				L = ["You have %d of 3 so far." % x.got.size()]
	drop_fingers()
	Game.I.state = "talk"
	hud.visible = false
	lines(id, T, L, 0, after, ask, sd, first)
func lines(id: String, T: Dictionary, L: Array, i: int, after: Array, ask: Array, sd, first: bool):
	if talkbox:
		talkbox.queue_free()
	talkbox = PanelContainer.new()
	talkbox.add_theme_stylebox_override("panel", box(Color("#14171cf0"), LINE, 6, 22))
	root.add_child(talkbox)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	talkbox.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	v.add_child(h)
	h.add_child(label(T.name, 34, GOLD, true))
	h.add_child(label(T.job, 28, DIM))
	var t := label(L[i], 35)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(1060, 96)
	v.add_child(t)
	var b := HBoxContainer.new()
	b.alignment = BoxContainer.ALIGNMENT_END
	b.add_theme_constant_override("separation", 14)
	v.add_child(b)
	Game.fx.play("talk")
	var done := func():
		talkbox.queue_free()
		talkbox = null
		hud.visible = true
		Game.I.state = "play"
		for f in after:
			f.call()
	if i < L.size() - 1:
		b.add_child(button("Next", lines.bind(id, T, L, i + 1, after, ask, sd, first), true))
	elif ask[0] and L[i] == sd.ask:
		b.add_child(button("Not now", done))
		b.add_child(button("I’ll do it", func(): Game.S.side[sd.id] = {"got": []}; Game.I.sides(); toast(sd.title, sd.text); done.call(); Game.I.save(), true))
	else:
		if ask[0]:
			b.add_child(button("Any work?", func(): L.append(sd.ask); lines(id, T, L, L.size() - 1, after, ask, sd, first)))
		if id in ["rowan", "mara"]:
			b.add_child(button("Shop", visit.bind(done, "shop")))
		if id == "bram":
			b.add_child(button("Forge", visit.bind(done, "forge")))
		if id in ["rowan", "mara"]:
			b.add_child(button("Inn", func(): inn = 0 if id == "rowan" else 1; visit(done, "inn")))
		b.add_child(button("Goodbye" if first else "Close", done, true))
	await get_tree().process_frame
	if is_instance_valid(talkbox) and talkbox:
		talkbox.reset_size()
		var vs := root.get_viewport_rect().size
		talkbox.position = Vector2(vs.x / 2 - talkbox.size.x / 2, vs.y - talkbox.size.y - 28 - safe.w)

func slid(x: float, k: String):
	if not ed.has("busy"):
		edit_set(ed.k, {k: x})
func tap_mini(e: InputEvent):
	if e is InputEventMouseButton and e.pressed and Game.I.state == "play":
		Game.fx.play("ui")
		screen("map")
func open_menu():
	if Game.I.state == "play":
		Game.fx.play("ui")
		screen("menu")
func use_near():
	if Game.I.state == "play" and not near.is_empty():
		near.go.call()
func new_game(b: Button, sure: Array):
	if not sure[0]:
		sure[0] = true
		b.text = "Tap again to erase your save"
		return
	var f := Game.FRESH.duplicate(true)
	f.diff = pick
	Game.I.begin(f)
func buy(s: Dictionary):
	Game.S.gold -= int(s.price)
	Game.S.stock[s.id] -= 1
	if s.id == "rare_ore":
		Game.S.ore += 1
	else:
		Game.S.pots[s.id] = Game.S.pots.get(s.id, 0) + 1
	Game.fx.play("pick")
	Game.I.keep()
	screen("shop")
func next_diff(sc: ScrollContainer):
	var o := ["Story", "Normal", "Hard"]
	pick = o[(o.find(Game.S.diff if not Game.S.is_empty() else pick) + 1) % 3]
	if not Game.S.is_empty():
		Game.S.diff = pick
	again(sc)
func cycle(k: String, opts: Array, sc: ScrollContainer):
	Game.I.cfg[k] = opts[(opts.find(Game.I.cfg[k]) + 1) % opts.size()]
	Game.I.save_cfg()
	Game.I.apply_gfx()
	again(sc)
func again(sc: ScrollContainer):
	var y := sc.scroll_vertical
	screen("settings")
	keep_scroll(y)
func met(id: String, n: int):
	Game.S.prog.append(id)
	if Game.S.prog.size() >= n:
		Game.I.advance()
	else:
		Game.I.save()
func visit(done: Callable, n: String):
	done.call()
	if Game.I.state == "play":
		screen(n)
func choose_hero(ok: bool):
	if ok:
		close()
		say("“" + Game.D.KAEL.line + "”", 4)
		Game.I.advance()
		Game.I.roam()
