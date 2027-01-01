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
var goal_c: Label
var face_: TextureRect
var goal_was := ""
var goal_t := 0.
var goal_l: Label
var dist_l: Label
var lv: Label
var say_l: Label
var toast_t: Label
var toast_s: Label
var toast_r: TextureRect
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
var xp_ring: Control
var hp_l: Label
var res_l: Label
var quest_card: Control
var purse: HBoxContainer
var hails := []
var bubble: StyleBoxFlat
var discs := {}
var hero_yaw := .35
var hero_a: Actor
var goals := []
var ht := 0.
var stone := 0
var clock_id := ""
var clock_l: Label
var fishing := {}
var photo := {}
var title_film: Control
var shine_t := {} # special attacks that were just opened glow for a while
var purse_t := 0.
var purse_was := []
var cards: VBoxContainer
var side_card: PanelContainer
var side_n: Label
var side_l: Label
var side_d: Label
var tip_card: PanelContainer
var tip_n: Label
var tip_l: Label
var tip_i: TextureRect
var tip_t := 0.
var tip_q := []
var feed := [] # what was just picked up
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
const TABS := [["menu", "Hero", "hero"], ["bag", "Bag", "bag"], ["map", "Map", "map"], ["journal", "Quests", "ask"], ["more", "More", "settings"]]
const UNDER := {"tree": "menu", "side": "journal", "guide": "more", "tales": "more", "films": "more", "settings": "more"} # pages that live inside another one
static var kit := {}
static func tx(n: String) -> Texture2D:
	if not kit.has(n): # kept, or a picture used only while drawing would vanish again
		kit[n] = load("res://ui/kit/%s.png" % n)
	return kit[n]
## A frame from the painted kit. cut = how much of each edge must not stretch.
static func frame(n: String, cut := 30, mx := 30, my := 16) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tx(n)
	s.set_texture_margin_all(cut)
	s.content_margin_left = mx
	s.content_margin_right = mx
	s.content_margin_top = my
	s.content_margin_bottom = my
	return s
static func pic(n: String, z := 44.) -> TextureRect:
	var i := TextureRect.new()
	i.texture = tx(n)
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.custom_minimum_size = Vector2(z, z)
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i
func rule() -> TextureRect:
	var r := pic("rule", 20)
	r.custom_minimum_size = Vector2(0, 22)
	return r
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
	bubble = box(Color("#121317d8"), Color("#8f744a"), 9, 4)
	big.base_font = load("res://fonts/cinzel-latin-700-normal.woff2")
	th.set_color("font_color", "Label", INK)
	th.set_color("font_color", "Button", INK)
	th.set_font("font", "Button", fb)
	for p in [["normal", "btn"], ["hover", "btn"], ["pressed", "btn_down"], ["disabled", "btn_off"]]:
		th.set_stylebox(p[0], "Button", frame(p[1]))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_disabled_color", "Button", Color("#7d7668"))
	th.set_stylebox("background", "ProgressBar", frame("bar", 8, 3, 3))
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
	b.custom_minimum_size.y = 86
	b.focus_mode = Control.FOCUS_NONE
	if main:
		b.add_theme_stylebox_override("normal", frame("btn_main"))
		b.add_theme_stylebox_override("hover", frame("btn_main"))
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
	var gr := GradientTexture2D.new() # soft shade so the words stay readable on a bright sky
	gr.gradient = Gradient.new()
	gr.gradient.set_color(0, Color(.03, .035, .05, .62))
	gr.gradient.set_color(1, Color(.03, .035, .05, 0))
	gr.fill = GradientTexture2D.FILL_RADIAL
	gr.fill_from = Vector2.ZERO
	gr.fill_to = Vector2(1, 0)
	var gs := TextureRect.new()
	gs.texture = gr
	gs.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gs.size = Vector2(700, 230)
	gs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(gs)
	var me := Control.new()
	me.name = "Me"
	me.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(me)
	face_ = pic("kael", 112)
	var face := face_
	face.position = Vector2(8, 8)
	me.add_child(face)
	xp_ring = Control.new()
	xp_ring.size = Vector2(128, 128)
	xp_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_ring.draw.connect(paint_xp)
	me.add_child(xp_ring)
	lv = soft(label("", 26, INK, true))
	lv.position = Vector2(34, 102)
	lv.size = Vector2(60, 34)
	lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	me.add_child(lv)
	var y := 20.
	for p in [["hp", 26, 330.], ["mana", 17, 270.], ["stam", 13, 210.]]:
		var b := ProgressBar.new()
		b.show_percentage = false
		b.position = Vector2(134, y)
		b.custom_minimum_size = Vector2(p[2], p[1])
		b.size = b.custom_minimum_size
		b.max_value = 1
		b.step = .001
		b.add_theme_font_size_override("font_size", 2)
		b.add_theme_stylebox_override("fill", frame("fill_" + p[0], 3, 0, 0))
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		me.add_child(b)
		bars[p[0]] = b
		y += p[1] + 6
	hp_l = soft(label("", 20))
	hp_l.position = Vector2(134, 19)
	hp_l.size = Vector2(330, 26)
	hp_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	me.add_child(hp_l)
	res_l = soft(label("", 24, GOLD))
	res_l.position = Vector2(352, 62)
	me.add_child(res_l)
	cards = VBoxContainer.new()
	cards.position = Vector2(2, 142)
	cards.custom_minimum_size.x = 470
	cards.add_theme_constant_override("separation", 8)
	cards.mouse_filter = Control.MOUSE_FILTER_IGNORE
	me.add_child(cards)
	var q1 := panel_(GOLD, "quest")
	quest_card = q1[0]
	goal_l = q1[2]
	dist_l = q1[3]
	goal_c = q1[1]
	var q2 := panel_(Color("#8ad0ff"), "journal")
	side_card = q2[0]
	side_n = q2[1]
	side_l = q2[2]
	side_d = q2[3]
	var q3 := panel_(Color("#e8dcc0"), "guide")
	tip_card = q3[0]
	tip_n = q3[1]
	tip_l = q3[2]
	tip_i = q3[4]
	q3[3].visible = false
	tip_card.visible = false
	purse = HBoxContainer.new()
	purse.add_theme_constant_override("separation", 6)
	purse.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(purse)
	for q in ["coin", "diamond", "sun"]:
		purse.add_child(pic(q, 32))
		var l := soft(label("0", 26))
		l.custom_minimum_size.x = 44
		purse.add_child(l)
	mini = Control.new()
	mini.size = Vector2(168, 168)
	mini.draw.connect(paint_mini)
	mini.gui_input.connect(tap_mini)
	hud.add_child(mini)
	var mb := TextureButton.new()
	mb.texture_normal = tx("menu_btn")
	mb.ignore_texture_size = true
	mb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	mb.size = Vector2(88, 88)
	mb.name = "Menu"
	mb.pressed.connect(open_menu)
	hud.add_child(mb)
	say_l = soft(label("", 32))
	say_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	say_l.add_theme_stylebox_override("normal", box(Color(.03, .035, .05, .62), Color.TRANSPARENT, 12, 16))
	say_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(say_l)
	toast_t = soft(label("", 58, INK, true))
	toast_s = soft(label("", 32))
	toast_r = pic("rule", 20)
	toast_r.size = Vector2(520, 24)
	toast_r.custom_minimum_size = Vector2(520, 24)
	hud.add_child(toast_r)
	for l in [toast_t, toast_s]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hud.add_child(l)
	act = button("", use_near)
	act.add_theme_stylebox_override("normal", frame("hint", 36, 40, 18))
	act.add_theme_font_size_override("font_size", 32)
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
	bb.custom_minimum_size.y = 24
	bb.add_theme_font_size_override("font_size", 2)
	bb.max_value = 1
	bb.step = .001
	bb.add_theme_stylebox_override("fill", frame("fill_hp", 3, 0, 0))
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
	hud.get_node("Menu").position = Vector2(v.x - 296 - safe.z, 14 + safe.y)
	purse.position = Vector2(v.x - 296 - safe.z - 330, 38 + safe.y)
	say_l.size = Vector2(540, 0)
	say_l.position = Vector2(v.x / 2 - 270, v.y - 270)
	toast_r.position = Vector2(v.x / 2 - 260, v.y * .17 + 68)
	toast_t.position = Vector2(0, v.y * .17 - 6)
	toast_t.size = Vector2(v.x, 70)
	toast_s.position = Vector2(0, v.y * .17 + 88)
	toast_s.size = Vector2(v.x, 50)
	bossbox.size = Vector2(520, 90)
	bossbox.position = Vector2(v.x / 2 - 245, 12 + safe.y)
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
	return (k == "horse" and not Game.S.horse) or (k[0] == "s" and k.length() == 2 and not Game.opened(int(k[1])))
func disc(n: String, p: Vector2, r: float, o: float):
	if not discs.has(n):
		discs[n] = tx(n)
	draw.draw_texture_rect(discs[n], Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, Color(1, 1, 1, o))
func paint_xp():
	xp_ring.draw_texture_rect(tx("ring"), Rect2(0, 0, 128, 128), false)
	if Game.S.is_empty():
		return
	xp_ring.draw_arc(Vector2(64, 64), 51, PI * .5, PI * .5 + TAU * clampf(float(Game.S.xp) / Game.xp_next(Game.S.level), 0, 1), 48, Color("#e0b867"), 4, true)
	xp_ring.draw_circle(Vector2(64, 118), 21, Color("#17130d"), true, -1, true)
	xp_ring.draw_arc(Vector2(64, 118), 21, 0, TAU, 32, Color("#c9a263"), 2.5, true)
## A few words over somebody's head.
func hail(f: Folk, w: String):
	hails.append({"f": f, "w": w, "t": 2.6})
	if hails.size() > 6:
		hails.pop_front()
## One small panel under the health bars: a coloured edge, a picture, a name, what to do, and how far.
func panel_(c: Color, ic: String) -> Array:
	var p := PanelContainer.new()
	var b := box(Color(.03, .035, .05, .58), Color.TRANSPARENT, 7, 10)
	b.border_width_left = 4
	b.border_color = c
	p.add_theme_stylebox_override("panel", b)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cards.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(h)
	var i := pic(ic, 36)
	h.add_child(i)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", -2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	var l := []
	for q in [[23, c], [26, INK], [22, c]]:
		var x := soft(label("", q[0], q[1]))
		x.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(x)
		l.append(x)
	return [p, l[0], l[1], l[2], i]
## A hint the first time something happens. Never twice.
func tip(k: String):
	if Game.S.is_empty() or not Game.S.has("tips") or k in Game.S.tips or Game.I.deep:
		return
	Game.S.tips.append(k)
	tip_q.append(k)
## A line on the right for whatever was picked up.
func got(t: String, ic: String, big_ := false):
	feed.append({"s": t, "i": ic, "t": 5. if big_ else 3.2, "b": big_})
	if feed.size() > 5:
		feed.pop_front()
func paint():
	var v := draw.size
	var fy := 122. + safe.y
	for q in feed:
		var al := clampf(q.t * 2.5, 0, 1)
		var w := th.default_font.get_string_size(q.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
		var x := v.x - 318 - safe.z - w
		draw.draw_style_box(box(Color(.03, .035, .05, .55 * al), Color.TRANSPARENT, 7, 0), Rect2(x - 52, fy - 29, w + 66, 40))
		draw.draw_texture_rect(tx(q.i), Rect2(x - 44, fy - 25, 32, 32), false, Color(1, 1, 1, al))
		draw.draw_string(th.default_font, Vector2(x, fy), q.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color(GOLD if q.b else INK, al))
		fy += 46
	if hurt > 0:
		for i in 8:
			draw.draw_rect(Rect2(Vector2.ONE * i * 9, v - Vector2.ONE * i * 18), Color(.5, .08, .06, hurt * .16 * (1 - i / 8.)), false, 10)
	for n in nums:
		if n.on:
			var w := th.default_font.get_string_size(n.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x
			draw.draw_string_outline(th.default_font, n.at - Vector2(w / 2, 0), n.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, 8, Color(0, 0, 0, minf(1, n.t * 3)))
			draw.draw_string(th.default_font, n.at - Vector2(w / 2, 0), n.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(n.c, minf(1, n.t * 3)))
	for h in hails:
		if is_instance_valid(h.f) and h.f.a.visible and Game.I.state == "play":
			var p: Vector3 = h.f.global_position + Vector3.UP * (2.02 * h.f.a.scale.y)
			if not Game.I.cam.is_position_behind(p) and p.distance_to(Game.I.cam.global_position) < 14:
				var at := Game.I.cam.unproject_position(p)
				var w := th.default_font.get_string_size(h.w, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x
				var al := clampf(minf(h.t * 3, (2.6 - h.t) * 5), 0, 1)
				draw.draw_style_box(bubble, Rect2(at - Vector2(w / 2 + 16, 32), Vector2(w + 32, 42))) if al > .5 else null
				draw.draw_string(th.default_font, at - Vector2(w / 2, 4), h.w, HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color(INK, al))
	if Game.I.state == "play" and Game.I.cam and Game.I.boss == null and Game.I.mini == null:
		for f in Game.I.folk.values(): # names over the people of the story
			if not f.hide and f.visible:
				over(f.position + Vector3.UP * 2.12, Game.D.TALK[f.id].name if Game.D.TALK.has(f.id) else "", Color("#ffd9a0"), 24, 26.)
		for f in Game.I.life.folk: # and over villagers standing close
			if f.soul.size() and f.a.visible and not f.inside:
				over(f.global_position + Vector3.UP * 2.0 * f.a.scale.y, f.soul[1] if f.soul[1] in Game.S.known else "Villager", Color("#e8e2d4"), 20, 9.)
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
		disc("stick", c, s.r, (.9 if stick_id >= 0 or not ed.is_empty() else .5) * s.o)
		disc("nub", c + nub * s.r * .78, s.r * .42, (.82 if stick_id >= 0 or not ed.is_empty() else .55) * s.o)
		if not ed.is_empty():
			tag("stick", s, "Move")
		for k in PAD:
			var b := spot(k)
			if b.hide and ed.is_empty():
				continue
			var o: float = b.o * (.25 if b.hide else 1.)
			if ed.is_empty():
				if k[0] == "s" and k.length() == 2:
					o *= 1. if shine_t.has(int(k[1])) else smoothstep(.42, 1., calm)
				elif k == "lock":
					o *= clampf((calm - .42) / .58, 0, 1)
			if o < .03:
				continue
			if ed.is_empty(): # only what is needed now
				if k == "potion" and calm < .5 and Game.P.hp > Game.stat().hp * .97 or Game.P.swim and not k in ["jump", "crouch"] or Game.P.mounted and not k in ["attack", "jump", "horse"]:
					continue
				if k == "crouch" and not Game.P.crouch and not Game.P.swim:
					o *= .6
			var on: bool = (k == "crouch" and Game.P.crouch) or (k == "lock" and Game.P.lock != null) or (k == "horse" and Game.P.mounted != null)
			var down := touch.values().has(k)
			var r: float = b.r * (.94 if down else 1.)
			var cd := 0.
			var tot := 1.
			if k[0] == "s" and k.length() == 2:
				cd = Game.P.cd[int(k[1])]
				tot = Heroes.skills()[int(k[1])].cd
			elif k == "potion":
				cd = Game.P.pot
				tot = 25.
			if k[0] == "s" and k.length() == 2 and shine_t.has(int(k[1])):
				draw.draw_arc(b.p, r + 9 + 4 * sin(shine_t[int(k[1])] * 7), 0, TAU, 48, Color("#ffc45a"), 4, true)
			disc("disc_down" if down else "disc_on" if on else "disc_main" if k == "attack" else "disc", b.p, r, o)
			var z: float = r * 1.06
			var ic := Color(GOLD if on else INK, o * (.35 if cd > 0 or (k[0] == "s" and k.length() == 2 and Game.P.mana < Heroes.skills()[int(k[1])].mana) else .95))
			draw.draw_texture_rect(icons[k], Rect2(b.p - Vector2(z, z) / 2, Vector2(z, z)), false, ic)
			if cd > 0:
				draw.draw_arc(b.p, r - 4, -PI / 2, -PI / 2 + TAU * cd / tot, 48, Color(GOLD, .8 * o), 5, true)
				mid(str(ceili(cd)), b.p, 34, Color(INK, o))
			if k == "potion":
				draw.draw_circle(b.p + Vector2(r, -r) * .72, 19, Color(.13, .14, .17, o), true, -1, true)
				mid(str(Game.S.pots.health_small + Game.S.pots.health_large), b.p + Vector2(r, -r) * .72, 25, Color(INK, o))
			if not ed.is_empty():
				tag(k, b, Heroes.skills()[int(k[1])].name if k[0] == "s" and k.length() == 2 else PAD[k][1])
			elif Game.P.swim or int(Game.S.count.get("b_" + k, 0)) < 4: # its name, until it has been used a few times
				var nm: String = {"jump": "Up", "crouch": "Dive"}.get(k, PAD[k][1]) if Game.P.swim else Heroes.skills()[int(k[1])].name if k[0] == "s" and k.length() == 2 else PAD[k][1]
				var nw := th.default_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
				var at: Vector2 = b.p + Vector2(-nw / 2, b.r + 17)
				draw.draw_string_outline(th.default_font, at, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, Color(0, 0, 0, .75))
				draw.draw_string(th.default_font, at, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INK)
func over(at: Vector3, t: String, c: Color, s: int, most: float):
	if t == "" or Game.I.cam.is_position_behind(at):
		return
	var d := at.distance_to(Game.I.cam.global_position)
	if d > most or hails.any(func(h): return is_instance_valid(h.f) and h.f.global_position.distance_to(at) < 2.5):
		return
	var al := clampf((most - d) / most * 4., 0, 1)
	var p := Game.I.cam.unproject_position(at)
	var w := th.default_font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	draw.draw_string_outline(th.default_font, p - Vector2(w / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 7, Color(0, 0, 0, .7 * al))
	draw.draw_string(th.default_font, p - Vector2(w / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color(c, al))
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
	var k := 2.2
	mini.draw_circle(c, 84, Color(.05, .065, .085, .72), true, -1, true)
	var an := Game.I.cam_yaw - PI
	var pt := func(x: float, z: float) -> Vector2:
		return Vector2((x - Game.here().x) * k, (z - Game.here().z) * k).rotated(an)
	# the painted map itself, cut to a circle
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in 40:
		var v := Vector2(sin(i * TAU / 40), cos(i * TAU / 40)) * 82
		pts.append(c + v)
		var w := v.rotated(-an) / k
		uvs.append(Vector2((Game.here().x + w.x - Pages.off() - Pages.X0) / Pages.W, (Game.here().z + w.y - Pages.Z0) / Pages.H))
	mini.draw_colored_polygon(pts, Color(.80, .80, .80), uvs, Pages.sheet(self))
	var dot := func(p3: Vector3, col: Color, r: float, edge: bool):
		var p: Vector2 = pt.call(p3.x, p3.z)
		if p.length() > 74:
			if not edge:
				return
			p = p.normalized() * 74
		mini.draw_circle(c + p, r, col, true, -1, true)
	for f in Game.I.folk.values():
		if not f.hide:
			dot.call(f.position, Color("#a9c6e8"), 4.5, false)
	for n in Game.I.quests.marks:
		var f := Game.I.quests.person(n)
		if f and Game.I.quests.marks[n].modulate == Color("#ffd27a"):
			if f.position.distance_to(Game.P.position) < 16:
				dot.call(f.position, Color("#ffd27a"), 4.5, false)
	for f in Game.I.foes():
		if f.hp > 0:
			dot.call(f.position, Color("#c9a27a") if f.c.get("prey") else Color("#c07aff") if f == Game.I.legend else Color("#e0503c"), 4. if f.c.get("prey") else 8. if f == Game.I.legend else 5., f.summoned)
	if Game.S.horse and not Game.P.mounted:
		dot.call(Game.I.horse.position, Color("#c98d5a"), 6, false)
	for p in Game.I.props:
		if p.o.has("side"):
			dot.call(p.pos, Color("#8ad0ff"), 6, false)
	for q in Game.S.spoil:
		var c2: Array = Wilds.camps_[int(q[1])]
		var p: Vector2 = pt.call(c2[0], c2[1])
		if p.length() < 72:
			mini.draw_texture_rect(tx("skull"), Rect2(c + p - Vector2(12, 12), Vector2(24, 24)), false)
	for w in Game.I.party.allies.values(): # friends, also at the edge of the ring
		if w.peer > 0 and w.out != Vector3.INF and Lands.of(w.out.x) == Lands.now():
			dot.call(w.out, Color("#17130d"), 9, true)
			dot.call(w.out, Color("#7dffb0") if w.dead <= 0 else Color("#ff9a8a"), 6.5, true)
	for i in mini_i(goals.size()):
		dot.call(goals[i], Color("#ffc45a"), 8 if i == 0 else 5, true)
	mini.draw_texture_rect(tx("ring"), Rect2(-12, -12, 192, 192), false)
	var nn := c + Vector2(0, -80).rotated(an)
	mini.draw_circle(nn, 13, Color("#17130d"), true, -1, true)
	mini.draw_string(big, nn + Vector2(-8, 8), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f0d9a4"))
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
					if (k == "lock" or (k[0] == "s" and k.length() == 2 and not shine_t.has(int(k[1])))) and calm < .5:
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
	for k in [[side_card, "side"], [quest_card, "journal"]]: # the panels open their page
		if cards.visible and k[0].visible and k[0].get_global_rect().has_point(p):
			screen.call_deferred(k[1])
			return true
	return mini.get_global_rect().has_point(p) or hud.get_node("Menu").get_global_rect().has_point(p) or (act.visible and act.get_global_rect().has_point(p))
func press(k: String):
	if Game.I.cfg.buzz:
		Input.vibrate_handheld(8)
	Game.S.count["b_" + k] = int(Game.S.count.get("b_" + k, 0)) + 1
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
## The banner with the tick, at the top of the screen. They wait for each other.
var ticks := []
var ticking := false
var tick_p: Control
func ticked(a: String, b: String):
	ticks.append([a, b])
func next_tick():
	if ticks.is_empty() or ticking or toast_n > 0 or Game.I.state != "play" or not hud.visible: # never over a title, a menu or a film
		return
	ticking = true
	var p := PanelContainer.new()
	p.theme = th
	p.name = "Ticked"
	tick_p = p
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", frame("card", 26, 26, 12))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	p.add_child(h)
	var i := pic("tick", 60)
	h.add_child(i)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -2)
	h.add_child(v)
	v.add_child(label(ticks[0][0], 25, Chapters.GREEN))
	v.add_child(label(ticks[0][1], 31))
	for c in p.find_children("*", "Control", true, false):
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	p.reset_size()
	p.position = Vector2(root.get_viewport_rect().size.x / 2 - p.size.x / 2, 86 + safe.y)
	p.modulate.a = 0
	i.pivot_offset = Vector2(30, 30)
	i.scale = Vector2.ZERO
	var t := p.create_tween()
	t.tween_property(p, "modulate:a", 1., .25)
	t.tween_property(i, "scale", Vector2.ONE, .45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(2.6)
	t.tween_property(p, "modulate:a", 0., .4)
	t.tween_callback(func(): p.queue_free(); ticks.pop_front(); ticking = false)
func num(p: Vector3, s: String, c: String):
	nums.append({"p": p + Vector3(randf_range(-.4, .4), 0, 0), "s": s, "c": Color(c), "t": .8, "on": false, "at": Vector2.ZERO})
func _process(_dt):
	if title_film and is_instance_valid(title_film):
		title_film.queue_redraw()
func tick(dt: float):
	next_tick()
	if ticking and is_instance_valid(tick_p):
		tick_p.visible = Game.I.state in ["play", "talk"]
	for i in shine_t.keys():
		shine_t[i] -= dt
		if shine_t[i] <= 0:
			shine_t.erase(i)
	purse_t -= dt
	purse.modulate.a = move_toward(purse.modulate.a, 1. if purse_t > 0 and not bossbox.visible else 0., dt * 3)
	if not fishing.is_empty():
		fish_tick(dt)
	if not photo.is_empty():
		photo_tick()
	var P := Game.P
	var st := Game.stat()
	bars.hp.value = P.hp / st.hp
	bars.mana.value = P.mana / st.mana
	var wet_: bool = P.breath < .995
	bars.stam.value = P.breath if wet_ else P.stam / 100
	bars.stam.self_modulate = Color(.45, .85, 2.2) if wet_ else Color.WHITE # under water it shows the breath that is left
	bars.stam.visible = wet_ or P.stam < 99.5 or calm > .5
	bars.mana.visible = Game.S.weapon >= 0
	hurt = maxf(.35 + (0. if Game.I.cfg.calm else .12) * sin(Time.get_ticks_msec() * .005) if P.hp / st.hp < .3 and P.dead <= 0 else 0., hurt - dt * 2)
	toast_n -= dt
	toast_t.modulate.a = clampf(toast_n * 2.5, 0, 1)
	toast_s.modulate.a = toast_t.modulate.a
	toast_r.modulate.a = toast_t.modulate.a
	say_t -= dt
	say_l.position.y = root.get_viewport_rect().size.y - 270 if toast_n > 0 else 100 + safe.y # words at the top leave the fight clear
	say_l.modulate.a = clampf(say_t * 3, 0, 1)
	for h in hails.duplicate():
		h.t -= dt
		if h.t <= 0 or not is_instance_valid(h.f):
			hails.erase(h)
	for n in nums.duplicate():
		n.t -= dt
		n.p.y += dt * 1.1
		n.on = not Game.I.cam.is_position_behind(n.p)
		n.at = Game.I.cam.unproject_position(n.p)
		if n.t <= 0:
			nums.erase(n)
	var hot := Game.I.boss != null or Game.I.mini != null or not Game.I.fight.is_empty() or Game.I.foes().any(func(f): return f.awake and f.hp > 0 and f.position.distance_to(P.position) < 24)
	calm = move_toward(calm, 1. if hot else .42, dt * 2)
	for q in feed.duplicate():
		q.t -= dt
		if q.t <= 0:
			feed.erase(q)
	tip_t -= dt
	if tip_t <= 0:
		tip_card.visible = false
		if tip_q.size() and Game.I.state == "play":
			var k: Array = Guide.TIPS[tip_q.pop_front()]
			tip_n.text = k[0]
			tip_l.text = k[1]
			tip_i.texture = tx(k[2])
			tip_card.visible = true
			tip_t = 7.
			Game.fx.play("ui")
	draw.queue_redraw()
	mini.queue_redraw()
	ht -= dt
	if ht > 0:
		return
	ht = .1
	lv.text = str(Game.S.level)
	hp_l.text = "%d / %d" % [maxi(0, int(P.hp)), st.hp] if P.hp < st.hp - 1 else ""
	res_l.text = "Resolve %d" % P.res if P.res else ""
	xp_ring.queue_redraw()
	if purse_was != [Game.S.gold, Game.S.dia]:
		purse_t = 4.5
		purse_was = [Game.S.gold, Game.S.dia]
	purse.get_child(1).text = str(Game.S.gold)
	purse.get_child(3).text = str(Game.S.dia)
	purse.get_child(5).text = "%02d:%02d" % [int(Game.S.time), int(fmod(Game.S.time, 1.) * 6) * 10]
	purse.get_child(4).texture = tx("moon" if Game.life.n > .5 else "sun")
	near = Game.I.nearest() if Game.I.state == "play" and P.dead <= 0 and P.move.is_empty() else {}
	act.visible = not near.is_empty() and ed.is_empty()
	if act.visible:
		act.text = near.label
		act.reset_size()
		act.position = Vector2(root.get_viewport_rect().size.x / 2 - act.size.x / 2, root.get_viewport_rect().size.y - 120 - safe.w)
	if hero_a and not is_instance_valid(hero_a):
		hero_a = null
	var q := Game.I.q()
	goals = Game.I.goals()
	var b := Game.I.boss
	var mb := Game.I.mini
	if mb == null and is_instance_valid(Game.I.legend) and Game.I.legend.awake and Game.I.legend.hp > 0:
		mb = Game.I.legend
	bossbox.visible = Game.I.state == "play" and ((b != null and not b.over) or mb != null)
	if b:
		boss_n.text = "Vespera, the Mourning Bride" if b is Vespera else "The Bellkeeper, Herald of the Final Toll" if b is Bellkeeper else "Nyx, the Ceiling Dweller" if b is Nyx else "The Forgotten King" if b is King else "The Puppeteer" if b is Puppeteer else "Abaddon, the Blind Beast" if b is Abaddon else "The Unborn God" if b is Unborn else "Aurevon, the Architect of Exile" if b is Aurevon else "Morthael, the Grave God"
		bars.boss.value = b.hp / b.top
		boss_s.text = b.status()
	elif mb:
		boss_n.text = mb.c.name
		bars.boss.value = mb.hp / mb.top
		boss_s.text = ""
	hints(P, hot, b != null or mb != null)
	cards.visible = b == null and mb == null and toast_n < .2
	quest_card.visible = true
	side_card.visible = false
	goal_l.text = q.text
	var c := ""
	var far := func(l: Array) -> String:
		return "%d m away" % int(l[0].distance_to(P.position if Game.I.home and l[0].x > 900 else Game.here())) if l.size() else ""
	if Game.I.deep:
		goal_c.visible = false
		goal_l.text = ("The Stair, step %d" if Game.I.deep is Stair else "The Veil, floor %d") % Game.I.deep.floor_
		c = "%d left" % Game.I.deep.foes.filter(func(f): return is_instance_valid(f) and f.hp > 0).size()
		if Game.I.deep is Stair and Game.I.deep.left_ > 0.:
			c += ", %d seconds" % ceili(Game.I.deep.left_)
	else:
		if q.kind == "talk":
			c = "%d of %d" % [Game.S.prog.size(), q.who.size()]
		elif q.kind in ["collect", "lanterns", "bells"]:
			c = "%d of 3" % Game.S.prog.size()
		elif q.kind == "arm":
			c = "%d of %d gold" % [minf(Game.S.gold, Tale.MEND), Tale.MEND]
		var m: String = far.call(Game.I.story_goals())
		c += (", " if c and m else "") + m
		var on: bool = Game.S.track != "main" and Quests.on(Game.S.track)
		var ch := Chapters.of(int(Game.S.step)) # which chapter: only for a few seconds after something changed
		if goal_was != q.text:
			goal_was = q.text
			goal_t = 7.
		goal_t -= .1
		goal_c.text = "%s: %d of %d done" % [ch.name, Chapters.done(ch), ch.to - ch.from] if not ch.is_empty() else ""
		goal_c.visible = goal_c.text != "" and goal_t > 0
		if not Game.I.pin.is_empty():
			side_card.visible = true
			side_n.text = "Going to"
			side_l.text = Game.I.pin.t
			side_d.text = far.call([Game.I.pin.p])
		elif on:
			var sw := Game.I.quests.words(Game.S.track)
			side_card.visible = true
			side_n.text = Game.I.quests.all[Game.S.track].t
			side_l.text = sw[0]
			m = far.call(goals)
			side_d.text = sw[1] + (", " if sw[1] and m else "") + m
			tip("side")
		quest_card.visible = not side_card.visible or goal_t > 0 # one thing to do at a time
	if hot and Game.I.deep == null: # in a fight only the fight matters
		quest_card.visible = false
		side_card.visible = false
	dist_l.text = c
	dist_l.visible = c != ""
	cards.reset_size()
	fps_l.text = "%d fps" % Engine.get_frames_per_second() if Game.I.cfg.get("showfps") else ""
## Watch for things the player meets for the first time.
func hints(P: Player, hot: bool, big_: bool):
	var S := Game.S
	if Game.I.state != "play" or S.tips.size() >= Guide.TIPS.size():
		return
	if S.step < Game.I.at("prologue_3"):
		tip("move")
	if hot:
		tip("fight")
	if P.climb.size():
		tip("climb")
	if big_:
		tip("villain")
	if P.hp < Game.stat().hp * .4 and S.pots.health_small + S.pots.health_large > 0:
		tip("hurt")
	if Tree_.left() > 0:
		tip("points")
	if Game.life.n > .6 and S.step >= Game.I.at("prologue_5"):
		tip("night")
	if not near.is_empty() and "waystone" in near.label:
		tip("stone")
	if not "ask" in S.tips and Game.I.quests.marks.values().any(func(m): return m.modulate == Color("#ffd27a")):
		tip("ask")
	if not "deer" in S.tips and Game.I.foes().any(func(f): return f.c.get("prey") and f.position.distance_to(P.position) < 38):
		tip("deer")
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
## Behind a page the world is not drawn: the phone stays cool and the page moves smoothly.
func still(on: bool):
	get_viewport().disable_3d = on
	Engine.max_fps = 120 if on else Game.I.power.rate() if Game.I.power else 60
func shut():
	if panel:
		still(false)
		panel.queue_free()
		panel = null
	open = ""
func title():
	shut()
	hud.visible = false
	if Game.I.intro == null:
		Game.I.intro = Intro.new()
		Game.I.add_child(Game.I.intro)
	panel = full(Control.new())
	root.add_child(panel)
	var film := full(Control.new()) # the painting, the fade between shots, drifting embers and the dark edges
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(film)
	var pic_t: Texture2D = load("res://art/title.jpg")
	var shade := GradientTexture2D.new()
	shade.gradient = Gradient.new()
	shade.gradient.colors = [Color(.02, .022, .03, .93), Color(.02, .022, .03, .55), Color(.02, .022, .03, 0)]
	shade.gradient.offsets = [0., .45, 1.]
	var rng := RandomNumberGenerator.new()
	var sparks := []
	for i in 46:
		sparks.append([rng.randf(), rng.randf(), rng.randf_range(.02, .07), rng.randf_range(1.2, 3.4), rng.randf() * TAU])
	film.draw.connect(func():
		var I := Game.I.intro
		if I == null:
			return
		var v := film.size
		if I.art > .01: # the painting breathes: it comes slowly closer
			var z := 1.06 + .012 * I.t
			var ts := pic_t.get_size()
			var k := maxf(v.x / ts.x, v.y / ts.y) * z
			film.draw_texture_rect(pic_t, Rect2(Vector2(v.x * (.5 + .004 * I.t) - ts.x * k / 2, (v.y - ts.y * k) * .12), ts * k), false, Color(1, 1, 1, I.art))
		film.draw_rect(Rect2(Vector2.ZERO, v), Color(.02, .022, .03, I.veil))
		film.draw_texture_rect(shade, Rect2(0, 0, v.x * .56, v.y), false)
		var tm := Time.get_ticks_msec() * .001
		for s in sparks:
			var y := fposmod(s[1] - tm * s[2], 1.)
			var x := fposmod(s[0] + .02 * sin(tm * .7 + s[4]) + tm * .006, 1.)
			var al: float = sin(y * PI) * (.45 + .4 * sin(tm * 3. + s[4]))
			film.draw_circle(Vector2(x, y) * v, s[3] * 2.6, Color(1., .45, .12, al * .13), true, -1, true)
			film.draw_circle(Vector2(x, y) * v, s[3], Color(1., .72, .36, al), true, -1, true)
		for q in [0., v.y - v.y * .055]:
			film.draw_rect(Rect2(0, q, v.x, v.y * .055), Color(.01, .01, .014, 1)))
	var beat := Timer.new() # draw it again every frame while it is on the screen
	film.add_child(beat)
	film.set_process(true)
	film.item_rect_changed.connect(film.queue_redraw)
	title_film = film
	var l := VBoxContainer.new()
	l.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	l.offset_left = 84 + safe.x
	l.offset_right = 760 + safe.x
	l.offset_top = 40
	l.offset_bottom = -40
	l.alignment = BoxContainer.ALIGNMENT_CENTER
	l.add_theme_constant_override("separation", 2)
	panel.add_child(l)
	var over_ := label("The", 34, GOLD, true)
	l.add_child(over_)
	var name_ := soft(label("Exiled Realms", 82, INK, true))
	l.add_child(name_)
	var ru := pic("rule", 24)
	ru.custom_minimum_size = Vector2(470, 24)
	ru.stretch_mode = TextureRect.STRETCH_SCALE
	ru.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	l.add_child(ru)
	var gap := Control.new()
	gap.custom_minimum_size.y = 20
	l.add_child(gap)
	var s := Game.I.load_save()
	if not s.is_empty():
		var c := title_button(l, "Continue", "Level %d.  %s" % [s.level, Game.D.QUEST[int(s.step)].ch], true)
		c.pressed.connect(func(): fade_in(func(): Game.I.begin(s)))
	var nb := title_button(l, "New game", "", s.is_empty())
	var sure := [s.is_empty()]
	nb.pressed.connect(new_game.bind(nb, sure))
	title_button(l, "Play with friends", "", false).pressed.connect(func(): from_title = true; screen("friends"))
	title_button(l, "Settings", "", false).pressed.connect(screen.bind("settings"))
	title_button(l, "Credits", "", false).pressed.connect(screen.bind("credits"))
	var ver := label("Version " + str(ProjectSettings.get_setting("application/config/version")), 20, Color(DIM, .7))
	ver.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	ver.grow_vertical = Control.GROW_DIRECTION_BEGIN
	ver.offset_right = -36 - safe.z
	ver.offset_bottom = -48
	panel.add_child(ver)
	l.modulate.a = 0
	l.create_tween().tween_property(l, "modulate:a", 1., 1.1)
## A line of the start menu: words, a gold mark, and a soft bar behind the first one. No boxes.
func title_button(into: Control, t: String, sub: String, first: bool) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(520, 84 if sub == "" else 104)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.add_theme_font_override("font", big)
	b.add_theme_font_size_override("font_size", 40 if first else 34)
	b.add_theme_color_override("font_color", INK if first else Color(INK, .82))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color("#ffd27a"))
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.colors = [Color(BLOOD, .85), Color(BLOOD, 0)]
	g.width = 256
	g.height = 8
	var bar := StyleBoxTexture.new()
	bar.texture = g
	var none := StyleBoxEmpty.new()
	for q in [bar, none]:
		q.content_margin_left = 48
		q.content_margin_bottom = 30 if sub else 0
	for k in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(k, bar if first or k == "pressed" else none)
	var gem := pic("quest", 30)
	gem.position = Vector2(8, 27)
	gem.modulate.a = 1. if first else .45
	b.add_child(gem)
	if sub != "":
		var l := label(sub, 25, Color(INK, .78))
		l.position = Vector2(50, 62)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
	b.pressed.connect(func(): Game.fx.play("ui"))
	into.add_child(b)
	return b
## Go dark, change the picture, come back.
func fade_in(what: Callable):
	if Game.I.testing:
		what.call()
		return
	var c := ColorRect.new()
	c.color = Color(.02, .022, .03, 0)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	full(c)
	add_child(c)
	var tw := c.create_tween()
	tw.tween_property(c, "color:a", 1., .35)
	tw.tween_callback(what)
	tw.tween_interval(.15)
	tw.tween_property(c, "color:a", 0., .6)
	tw.tween_callback(c.queue_free)
func unlocked(i: int):
	var s: Dictionary = Heroes.skills()[i]
	get_tree().create_timer(2.6).timeout.connect(func(): toast(s.name, "New special attack. " + s.text, 5.5); Game.fx.play("ward"); Game.fx.burst(Game.P.position + Vector3.UP, 40, "#ff8a3a", 5, 1.5, .12, 1.); shine_t[i] = 9.)
func play():
	shut()
	hud.visible = true
	if houses.is_empty():
		for s in Game.data.solids:
			if s[2] == 0:
				houses.append([s[0], s[1], s[3], s[4], -atan2(s[6], s[5])])
func back():
	if Game.I.state == "play":
		screen("menu")
	elif not ed.is_empty():
		Game.I.cfg.lay = JSON.parse_string(ed.old)
		edit_close()
	elif Game.I.state == "photo":
		photo_end()
	elif Game.I.state == "fish":
		fish_end()
	elif Game.I.state == "talk":
		talk_done()
	elif Game.I.state == "film":
		Game.I.film.skip()
	elif open in ["menu", "map", "settings", "journal", "shop", "forge", "credits", "inn", "tales", "bag", "tree", "stone", "veil", "side", "guide", "more"]:
		close()
	elif Game.I.state == "title":
		Game.I.get_tree().quit()
func close():
	swap_ = false
	if was_song != "":
		Game.fx.sing(was_song)
		was_song = ""
	if Game.I.party.looking:
		Game.I.party.search(false)
	shut()
	if Game.S.is_empty() or Game.I.zone < 0:
		title()
	else:
		Game.I.state = "play"
var arg_ := ""
var was_song := "" # what played before a hero's own music
func screen(n: String):
	shut()
	if was_song != "" and not n.begins_with("hero:"):
		Game.fx.sing(was_song)
		was_song = ""
	arg_ = n.get_slice(":", 1) if ":" in n else ""
	n = n.get_slice(":", 0)
	open = n
	drop_fingers()
	if Game.I.state != "title":
		Game.I.state = "paused"
	var S := Game.S
	var D := Game.D
	panel = full(ColorRect.new())
	panel.color = Color("#0c0c0f")
	still(true)
	var top_: String = UNDER.get(n, n)
	var tab: bool = TABS.any(func(t): return t[0] == top_) and not S.is_empty() and Game.I.state != "title"
	root.add_child(panel)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	if tab: # one strip across the top for the five pages
		var strip := PanelContainer.new()
		strip.add_theme_stylebox_override("panel", frame("card", 26, 18, 8))
		strip.position = Vector2(26 + safe.x, 12 + safe.y)
		strip.size = Vector2(root.get_viewport_rect().size.x - 52 - safe.x - safe.z, 92)
		panel.add_child(strip)
		strip.add_child(bar)
		for t in TABS:
			var b := button(t[1], screen.bind(t[0]), t[0] == top_)
			b.icon = tx(t[2])
			b.add_theme_constant_override("icon_max_width", 38)
			b.add_theme_constant_override("h_separation", 7)
			b.custom_minimum_size = Vector2(0, 74)
			b.add_theme_font_size_override("font_size", 31)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bar.add_child(b)
		var cl := button("Close", close)
		cl.custom_minimum_size = Vector2(120, 74)
		bar.add_child(cl)
	var sc := Glide.new()
	full(sc)
	if tab:
		sc.offset_top = 104 + safe.y
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(sc)
	var mg := MarginContainer.new()
	mg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for m in [["left", 60 + safe.x], ["right", 60 + safe.z], ["top", 18 if tab else 26 + safe.y], ["bottom", 40]]:
		mg.add_theme_constant_override("margin_" + m[0], int(m[1]))
	sc.add_child(mg)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	mg.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	var head := func(t: String, b := true):
		if tab:
			top.visible = false
			return
		var l := label(t, 48, INK, true)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(l)
		if b:
			top.add_child(button("Back", close))
		var ru := rule()
		v.add_child(ru)
	var text := func(t: String, s := 30, c := INK) -> Label:
		var l := label(t, s, c)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
		return l
	var row := func(a: String, b: String, c: Control, col := INK, ic := "", into: Control = null):
		(into if into else v).add_child(card(a, b, c, col, ic))
	var title := func(t: String, ic := ""):
		v.add_child(heading(t, ic))
	var money := func():
		v.add_child(purse_row())
	if tab and (n == "journal" or n == "side"):
		var two := HBoxContainer.new()
		two.add_theme_constant_override("separation", 14)
		v.add_child(two)
		for q in [["journal", "Main story", "quest"], ["side", "Side quests", "ask"]]:
			var b := button(q[1], screen.bind(q[0]), q[0] == n)
			b.icon = tx(q[2])
			b.add_theme_constant_override("icon_max_width", 32)
			b.custom_minimum_size = Vector2(300, 66)
			two.add_child(b)
	elif tab and top_ == "more" and n != "more":
		var bk := button("Back to More", screen.bind("more"))
		bk.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		v.add_child(bk)
	match n:
		"more":
			for q in [["guide", "How to play", "What to do now, and how everything works.", "guide"], ["tales", "Stories", "Films and stories you have found.", "stories"], ["settings", "Settings", "Pictures, sound, and where the buttons are.", "settings"]]:
				row.call(q[1], q[2], button("Open", screen.bind(q[0])), INK, q[3])
			row.call("Photo", "Stop the world and take a picture.", button("Open", photo_start), INK, "camera")
			row.call("Save and quit", "The game also saves by itself.", button("Quit", func(): Game.I.state = "play"; Game.I.save(); Game.I.state = "title"; Game.I.zone = -1; Game.fx.sing("title"); Game.I.get_tree().reload_current_scene()), INK, "home" if false else "deed")
		"menu":
			hero_page(v)
		"map":
			head.call("Map")
			Pages.map(self, v)
			title.call("All the realms", "map")
			var t := TextureRect.new()
			t.texture = load("res://art/map.jpg")
			t.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			t.custom_minimum_size = Vector2(1300, 860)
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			v.add_child(t)
			text.call("All sixteen realms: the Open Grassland, the Haunted Forest, Cherry Blossom Valley, the Lava Caldera, the Crystal Underworld, the Sunscorched Desert, Blackwater Swamp, Frost Peaks, the Cursed Wasteland, Sovereign’s Exile, the Luminous Mushroom Grove (from the Haunted Forest, follow the small lights), the Emerald Jungle (from the road into Lantern Hollow, follow the wet steps), the Shattered Badlands (east of Emberforge, follow the old rails), the Azure Archipelago (in the west of the Sunscorched Desert, step into the boat in the sand), the Golden Savanna (in the north-west of the desert, follow the hoof prints over the ridge) and the Frozen Sea (in the Frost Peaks, follow the frozen words). Some open only when the story gets there.")
		"journal":
			head.call("Journal")
			Pages.journal(self, v)
		"side":
			head.call("Side quests")
			Guide.side(self, v)
		"guide":
			head.call("Guide")
			Guide.page(self, v)
		"tree":
			head.call("Skill tree")
			Wardrobe.tree(self, v)
		"bag":
			head.call("Bag")
			Pages.bag(self, v)
		"stair":
			head.call("The Stair")
			Stair.page(self, v)
		"stair_end":
			head.call("Step %d is behind you" % Game.I.deep.floor_ if Game.I.deep.won_ else "Step %d" % Game.I.deep.floor_, false)
			Stair.end_page(self, v)
		"veil":
			head.call("The Veil", false)
			Pages.veil(self, v)
		"power":
			head.call("Floor %d is quiet" % Game.I.deep.floor_, false)
			Pages.power(self, v)
		"stone":
			head.call(Game.I.wilds.near_stone(stone))
			Pages.stone(self, v, stone)
		"shop":
			head.call("Shop")
			money.call()
			for s in D.SHOP:
				var b := button("Buy for %d gold" % s.price, buy.bind(s))
				b.disabled = S.gold < s.price or S.stock[s.id] < 1
				row.call(s.name, "%s. %d left." % [s.text, S.stock[s.id]], b, INK, {"rare_ore": "ore", "health_large": "health_small", "antidote": "health_small", "revive_salve": "health_small", "ward_tonic": "mana_small", "style_dye": "armour"}.get(s.id, s.id))
		"forge":
			head.call("Bram’s forge")
			money.call()
			if S.weapon < 0:
				var b := button("Mend for %d gold" % Tale.MEND, func(): S.gold -= Tale.MEND; S.weapon = 0; close(); Game.I.gear(); toast(Heroes.blade(0), "Your blade is whole. Special attacks open as you level up.", 4); if Game.I.q().kind == "arm": Game.I.advance(), true)
				b.name = "Mend"
				b.disabled = S.gold < Tale.MEND or S.step < Game.I.at("prologue_3b")
				row.call(Heroes.blade(0), "Your broken weapon, made whole. Base attack %d, and special attacks open at levels 4, 6, 9 and 12.%s" % [int(D.WEAPONS[0][4]), "" if S.step >= Game.I.at("prologue_3b") else " Bram wants to see you defend the cart first."], b, Color(D.WEAPONS[0][2]), "blade")
			else:
				Wardrobe.forge(self, v)
			if S.weapon >= 0:
				var tl := int(S.temper)
				var tg: int = Game.temper_cost()[0]
				var to: int = Game.temper_cost()[1]
				var tb := button("Temper", func(): S.gold -= tg; S.ore -= to; S.temper = tl + 1; Game.I.gear(); screen("forge"), true)
				tb.disabled = tl >= 50 or S.gold < tg or S.ore < to
				row.call("Temper your blade: %d of 50" % tl, "Each of the first ten adds 4%% attack, later ones 1%%, to any blade you carry.%s" % ("" if tl >= 50 else "\nNeeds %d gold and %d forge ore." % [tg, to]), tb, INK, "forge")
			title.call("Suit", "armour")
			var ar: Array = Tale.ARMOUR[S.armour]
			row.call(ar[0], "You’re wearing this. Defence %d stops %d%% of a blow." % [int(ar[2]), int(100 - 10000 / (100 + Game.GUARD * Game.stat().def))], null, Color(ar[3]), "armour")
			if S.armour < 2:
				var ax: Array = Tale.ARMOUR[S.armour + 1]
				var ac: Array = Tale.PRICE[S.armour]
				var ab := button("Buy", func(): S.gold -= ac[0]; S.ore -= ac[1]; S.dia -= ac[2]; S.armour += 1; Game.I.gear(); screen("forge"), true)
				ab.disabled = S.gold < ac[0] or S.ore < ac[1] or S.dia < ac[2] or S.level < ac[3]
				row.call(ax[0], "%s. Defence %d, about 15%% less damage.\nNeeds %s%d gold%s and %d blue diamond%s." % [ax[1], int(ax[2]), "level %d, " % ac[3] if ac[3] > 1 else "", ac[0], ", %d forge ore" % ac[1] if ac[1] else "", ac[2], "s" if ac[2] > 1 else ""], ab, Color(ax[3]), "armour")
			Wardrobe.pieces(self, v)
			title.call("Leather work", "hide")
			text.call("%d wolf pelts, %d boar hides, %d deer hides, %d cold bones and %d moonsteel." % [S.hides.wolf, S.hides.boar, S.hides.deer, S.hides.bone, S.hides.moon], 27, DIM)
			for k in S.trophies:
				var lg: Dictionary = Hunts.LIST[k]
				var gb := button("Make it", func(): S.gold -= 200; S.trophies.erase(k); Game.I.spoils.give("c:" + lg.charm); close(), true)
				gb.disabled = S.gold < 200
				row.call(Side.CHARMS[lg.charm][0], "From %s. %s.\nNeeds 200 gold." % [lg.hide, Loot.says(lg.charm)], gb, Color(lg.c), "paw")
			for k in Loot.CRAFT:
				var cr: Array = Loot.CRAFT[k]
				if cr[3] in ["ride", "barding"] and not S.horse:
					row.call(cr[0], cr[1] + ". Opens in the third realm, together with Bramble.", null, DIM, "horse")
					continue
				var cn := int(S.craft.get(k, 0))
				var cc := Loot.craft_cost(k)
				var cb := button("Make it", func(): Loot.craft(k); screen("forge"), true)
				cb.disabled = cn >= cr[5] or S.hides[cr[2]] < cc[0] or S.gold < cc[1]
				var each: String = Loot.WHAT[cr[3]].replace("%d", "%s") % str(cr[4])
				row.call("%s: %d of %d" % [cr[0], cn, cr[5]], "%s. %s each time.%s" % [cr[1], each, "" if cn >= cr[5] else "\nNeeds %d %s and %d gold." % [cc[0], Spoils.FUR[cr[2]][0].to_lower() + ("s" if cr[2] != "moon" else ""), cc[1]]], cb, INK, "hide")
			var spare: int = S.hides.wolf + S.hides.boar + S.hides.deer
			if spare:
				row.call("Sell all hides", "12 gold for each.", button("Sell for %d gold" % (spare * 12), func(): S.gold += spare * 12; S.hides.wolf = 0; S.hides.boar = 0; S.hides.deer = 0; screen("forge")), INK, "coin")
		"inn":
			head.call(Doors.INNS[inn])
			money.call()
			text.call(["A low fire, a long table, and Rowan pretending not to count the empty chairs.", "Mara keeps the fire lit all night. Nobody asks her who it is for.", "Clean sheets, eight cups on the table, and soup that Nell has been keeping warm for years.", "Clean beds, warm bread, and somebody who wants to know if you wiped your feet."][mini(inn, 3)], 30, DIM)
			var sl := HBoxContainer.new()
			sl.add_theme_constant_override("separation", 14)
			v.add_child(sl)
			if Game.I.q().kind == "inn":
				var rb := button("Rest", func(): close(); Game.I.sleep(true), true)
				rb.name = "Rest"
				sl.add_child(rb)
			else:
				sl.add_child(button("Sleep until morning", func(): close(); Game.I.sleep(false), true))
				if inn != 1:
					sl.add_child(button("Sleep until night", func(): close(); Game.I.sleep(true)))
			Trials.inn(self, v)
			Pages.bounties(self, v)
			title.call("Work on the board", "work")
			for j in Tale.JOBS:
				if j[1] != inn:
					continue
				var on: bool = S.job != null and S.job.id == j[0]
				var fin: bool = j[0] in S.jobs
				var jb := button("Doing it" if on else "Done today" if fin else "Take it", func(): Game.I.take_job(j[0]); close(); toast(j[2], "%d of them. A yellow mark shows the way." % j[5], 4), not on and not fin)
				jb.disabled = on or fin or S.step < Game.I.at("prologue_2")
				row.call(j[2], "%s\nPays %d gold%s and %d experience. Level %d." % [j[3], j[9], ", 1 blue diamond" if j[10] else "", j[11], j[8]], jb, INK, "work")
		"films":
			head.call("Films")
			Pages.films(self, v)
		"tales":
			head.call("Stories")
			row.call("Films", "Watch every film you have seen or skipped again.", button("Open", screen.bind("films"), true), GOLD, "stories")
			title.call("The eight", "hero")
			for r in D.HEROES:
				tale(v, r[1], r[2], Tale.HERO[r[0]], "res://art/h_%s.jpg" % r[0])
			title.call("Those who stand in the way", "blade")
			for f in Tale.FOE:
				var known: bool = f[0] in S.met or (f[0] == "morthael" and S.gems.size() > 0)
				tale(v, f[1] if known else "Not met yet", f[2] if known else "", f[3] if known else "Their story opens when you meet them.", "")
		"friends":
			friends(v, head, text, row)
		"settings":
			var cf: Dictionary = Game.I.cfg
			head.call("Settings")
			row.call("Play with friends", "Same Wi-Fi or hotspot. No internet needed." if not Game.I.party.on else "%d in your party now." % (Game.I.party.allies.size() + 1), button("Open", func(): from_title = Game.S.is_empty() or Game.I.zone < 0; screen("friends"), true), GOLD, "people")
			row.call("Buttons", "Move them anywhere and choose their size", button("Change buttons", edit_open, true))
			var cyc := func(k: String, opts: Array, names := {}) -> Button:
				return button(str(names.get(cf[k], cf[k])), cycle.bind(k, opts, sc))
			row.call("Graphics", "Auto draws less when your phone gets warm or slow. Very low is for phones with 3 or 4 GB of memory.", cyc.call("gfx", ["Auto", "Very low", "Low", "Medium", "High"]))
			row.call("Cool phone", "Fewer pictures a second and a softer picture. The phone stays cooler and the battery lasts longer.", cyc.call("cool", [true, false], {true: "On", false: "Off"}))
			row.call("Pictures per second", "60 stays cooler. 120 is smoother but makes the phone warm. Very low graphics always use 30.", cyc.call("fps", [60, 120], {}))
			row.call("Safe graphics", "Turn on if the picture looks broken. Works after you close and reopen the game.", button("On" if Game.I.safe_gfx() else "Off", func(): Game.I.set_safe_gfx(not Game.I.safe_gfx()); screen("settings")))
			row.call("Difficulty", "Changes damage and how early you’re warned", button(S.diff if not S.is_empty() else pick, next_diff.bind(sc)))
			for q in [["Camera speed", "sens", .4, 2.], ["Music", "mus", 0., 1.], ["Sounds", "sfx", 0., 1.], ["Voices", "voc", 0., 1.]]:
				var sl := HSlider.new()
				sl.min_value = q[2]
				sl.max_value = q[3]
				sl.step = .05
				sl.value = cf[q[1]]
				sl.custom_minimum_size = Vector2(420, 60)
				sl.value_changed.connect(func(x): cf[q[1]] = x; Game.I.set_vol(); Game.I.save_cfg())
				row.call(q[0], "", sl)
			for q in [["View from the hero’s eyes", "fp"], ["Camera shake", "shake"], ["Calm effects (less flashing)", "calm"], ["Bigger text (after reopening)", "big"], ["Vibration", "buzz"], ["Blood", "blood"], ["Left-handed buttons", "left"], ["Show pictures per second", "showfps"]]:
				if not cf.has(q[1]):
					cf[q[1]] = false
				row.call(q[0], "", cyc.call(q[1], [true, false], {true: "On", false: "Off"}))
		"credits":
			head.call("Credits")
			text.call("Story, characters and world: The Exiled Realms development kit.")
			for c in [["Godot Engine", "MIT licence"], ["Cat’s Godot 4 Souls-Like Template, by Cat Prisbrey", "Fighting and movement motions, sword trail and many sounds. Public domain."], ["Carnegie Mellon University Motion Capture Database", "Walking, running, punches and resting motions of real people. The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217."], ["Kokoro speech model, by hexgrad", "The spoken voices are made by a computer with this model. Apache 2.0 licence."], ["KayKit Adventurers, by Kay Lousberg", "Spell and everyday motions. CC0."], ["Phantom Camera, by Marcus Skov and contributors", "Camera. MIT licence."], ["Terrain3D, by Cory Petkovsek, Roope Palmroos and contributors", "Used to build the land. MIT licence."], ["MakeHuman community, packed by Ara 3D", "Human bodies, skins, eyes and hair. CC0."], ["Poly Haven, ambientCG and cgbookcase", "Wall, roof, wood, cloth, ground, plant and rock pictures. CC0."], ["Alegreya Sans and Cinzel", "Fonts. SIL Open Font License."]]:
				row.call(c[0], c[1], null)
		"hero":
			head.call(Heroes.row(arg_)[1], false)
			meet_hero(arg_, v)
		"roster":
			head.call("Choose your hero", Game.I.q().kind != "roster")
			if Game.I.q().kind != "roster":
				text.call("Level, gear and gold stay the same for all of them. Each has their own weapon, blows and special attacks.")
			var g := HBoxContainer.new()
			g.add_theme_constant_override("separation", 12)
			v.add_child(g)
			for i in D.HEROES.size():
				var r: Array = D.HEROES[i]
				var ok: bool = not (Game.I.party.on and Game.I.party.friends().any(func(k): return Game.I.party.allies[k].hero == r[0]))
				var c := VBoxContainer.new()
				c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var b := TextureButton.new()
				b.texture_normal = load("res://art/h_%s.jpg" % r[0])
				b.ignore_texture_size = true
				b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_COVERED
				b.custom_minimum_size.y = 330
				b.modulate = Color.WHITE if ok else Color(.35, .35, .38)
				b.name = "pick_" + r[0]
				b.pressed.connect(choose_hero.bind(r[0], ok))
				if r[0] == Heroes.mine() and Game.I.q().kind != "roster":
					b.modulate = Color(1.25, 1.15, .95)
				c.add_child(b)
				c.add_child(label(r[1], 26, INK if ok else DIM, true))
				var d := label(r[3] if ok else "Your friend", 22, DIM)
				c.add_child(d)
				g.add_child(c)
		"ready":
			var hers: bool = Game.I.guardian() == "vespera"
			var his: bool = Game.I.guardian() == "bellkeeper"
			var nyx: bool = Game.I.guardian() == "nyx"
			var king: bool = Game.I.guardian() == "king"
			var pup: bool = Game.I.guardian() == "puppeteer"
			var aba: bool = Game.I.guardian() == "abaddon"
			var unb: bool = Game.I.guardian() == "unborn"
			var aur: bool = Game.I.guardian() == "aurevon"
			head.call("Moonveil Cathedral" if hers else "The Basalt Citadel" if his else "The Hanging Labyrinth" if nyx else "The Throne Without a Name" if king else "The Drowned Theatre" if pup else "The Silent Maw" if aba else "The Hollow Sky Terrace" if unb else "The Shattered Gate" if aur else "The Gravewood Ossuary", false)
			text.call("The petals have stopped in the air. Somebody in there is singing, a little flat." if hers else "The chains on the bridge are shaking. In there, something enormous is counting." if his else "It is very quiet under the arch. Then somebody that you miss says your name, from above." if nyx else "Candles, and a long red carpet. At the end of it, somebody stands up. He seems to be hoping that you will introduce yourself first." if king else "The house lights are going down. Four hundred people stop talking at the same moment. There is a chalk cross on the stage, and it is exactly the size of your feet." if pup else "It is very quiet. Your own heart sounds like somebody running. At the back of the cave there is a sledge, and a blue drum, and a great many bells. Something shifts its weight in the dark, and listens to you reading this." if aba else "Past this there is no more ground. Some stones hang in the air, as if somebody had told them to wait. A long way up there is a thin ring of fire. It turns round. It has noticed your hands." if unb else "Somebody has lit all the lamps on the way up. It is very quiet. Behind you seven people are pretending that they are not frightened, and one of them is humming." if aur else "Something very old is standing in the fog. It has been waiting.", 36)
			text.call("Recommended level %d. You are level %d, with %d health potions." % [22 if hers else 28 if his else 34 if nyx else 40 if king else 47 if pup else 54 if aba else 61 if unb else 66 if aur else 15, S.level, S.pots.health_small])
			if hers:
				text.call("Watch the petals. They only fall on what is real: the true bride, and the true bells.", 30, GOLD)
			if aur:
				text.call("You go in as %s. The other seven fight beside you, and your friends can play them. They fall, and you can help them up. If you fall, they come for you. The fight is lost only when nobody stands." % Heroes.name_(), 30, GOLD)
				text.call("Gold lanes burn: step into the dark ones. When time breaks, hold a platform. In the eclipse, find a blue light. There is a safe point after the second and the third part." + (" You will begin at your safe point." if int(S.count.get("safe9", 0)) > 2 else ""), 30, GOLD)
				var ch := button("Choose another hero", func(): swap_ = true; screen("roster"))
				ch.name = "Swap"
				v.add_child(ch)
			if unb:
				text.call("Its waves leave one ring of ground in two alone: stand where nothing glows. Later it takes the ground away. Follow the bridge of light to an anchor, and strike it, four times over. At the end, wait until its rings stand still.", 30, GOLD)
			if aba:
				text.call("He cannot see. He goes for the last sound that he heard. Stand behind a pillar when he runs. Later, strike an echo crystal and step aside. At the end he runs twice, and has to breathe.", 30, GOLD)
			if pup:
				text.call("Break the marionette with the red ring first. When a string holds you, break the anchor that glows red. And when there are three of him, look for the one with a shadow.", 30, GOLD)
			if king:
				text.call("Break only the guard with the burning crown. Stand on the blue road when the army comes, and on a crown sign when he judges you.", 30, GOLD)
			if nyx:
				text.call("Watch the floor for the circle, not the ceiling for her. When she misses, she lies open. When she climbs, cut the four threads that hold her.", 30, GOLD)
			if his:
				text.call("His rings of fire run along the floor. Jump over them, or roll through. When he raises the final toll, get behind a stone pillar.", 30, GOLD)
			text.call("You’re healed, and you go in with at least 5 potions. %s" % ("Bright shapes on the floor show where a blow will land." if aur else "Red shapes on the ground show where a hit will land. Move out before they fill. After his slam, his chest opens."))
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 14)
			v.add_child(h)
			h.add_child(button("Not yet", close))
			var fb := button("Enter", func(): shut(); Game.I.start_boss(), true)
			fb.name = "Enter"
			h.add_child(fb)
		"vow":
			head.call("The vow stone", true)
			Valley.vow(self, v)
		"fallen":
			head.call("%s was too strong this time" % Trials.full(Trials.last), false)
			Trials.fallen(self, v)
		"chapter":
			var L := Chapters.all().filter(Chapters.finished)
			head.call("%s is done" % L[-1].name if L.size() else "The story", false)
			ticks = ticks.slice(0, 1) if ticking else [] # the page says it all
			Chapters.ended(self, v)
		"victory":
			if Game.I.god == "vespera":
				head.call("Vespera rests", false)
				text.call("You carry the Moonstone of Promise. When you hold it to the light, you see a doorway, and a tall man standing in it. He looks sorry.", 36)
				text.call("2510 experience, 1105 gold, 2 blue diamonds and 5 forge ore.", 30, GOLD)
				text.call("It is getting dark in the valley, for the first time in eleven years. Go back to Maeve.")
				v.add_child(button("Keep playing", func(): close(); Game.I.setup(); Game.I.roam(), true))
				return
			if Game.I.god == "bellkeeper":
				head.call("The Bellkeeper rests", false)
				text.call("You carry the Topaz of Resonance. Inside the bell somebody has scratched eight signs in a ring. One of them is broken, and one of them is yours.", 36)
				text.call("3070 experience, 1385 gold, 2 blue diamonds and 7 forge ore.", 30, GOLD)
				text.call("It is quiet in the caldera, for the first time in twenty years. Go back to Brann.")
				v.add_child(button("Keep playing", func(): close(); Game.I.setup(); Game.I.roam(), true))
				return
			if Game.I.god == "aurevon":
				head.call("He sat down", false)
				text.call("There is a mask on the ninth chair, and it is only a mask. The lamps are still on. Eight people are standing about on a terrace, and nobody knows what to do with their hands.", 36)
				text.call("9000 experience, 8888 gold, 8 blue diamonds, 24 forge ore, and 8 God seals.", 30, GOLD)
				text.call("The God seals are for the last kind of blade. No smith can work them yet: that comes in a later update.", 26, DIM)
				text.call("Behind you the gate has begun to shine. Take your time. When you are ready, go up to it, and say goodbye.")
				v.add_child(button("Keep playing", func(): close(); Game.I.setup(); Game.I.roam(), true))
				return
			if Game.I.god == "unborn":
				head.call("Something small", false)
				text.call("You carry the Void Opal of Passage. It is the last of the eight. It looks back at you.", 36)
				text.call("6150 experience, 2925 gold, 2 blue diamonds and 17 forge ore.", 30, GOLD)
				text.call("The dark has fallen off it, and there is not much underneath. It has hold of your finger. The gate at the back of the terrace has eight empty places. Set the stones, and then go and see Sister Elara. She will know what to do with your other passenger.")
				v.add_child(button("Keep playing", func(): close(); Game.I.setup(); Game.I.roam(), true))
				return
			if Game.I.god == "abaddon":
				head.call("Abaddon can hear them", false)
				text.call("You carry the Frost Diamond of Silence. It is cold, and it is very quiet. If you hold it to your ear, somebody a long way off is laughing.", 36)
				text.call("5310 experience, 2505 gold, 2 blue diamonds and 15 forge ore.", 30, GOLD)
				text.call("He is asleep in the middle of the cave, and there are eleven children on top of him. Go and tell Eirik. You may tell him as loudly as you like.")
				v.add_child(button("Keep playing", func(): close(); Game.I.setup(); Game.I.roam(), true))
				return
			if Game.I.god == "puppeteer":
				head.call("Auberon Vask rests", false)
				text.call("You carry the Garnet of Will. When you hold it, your hand closes. Then it opens. You did that. You are almost sure that you did that.", 36)
				text.call("4750 experience, 2225 gold, 2 blue diamonds and 13 forge ore.", 30, GOLD)
				text.call("Four hundred people are looking for their coats. Go back to Mirela. She will need help with the ferry.")
				v.add_child(button("Keep playing", func(): close(); Game.I.setup(); Game.I.roam(), true))
				return
			if Game.I.god == "king":
				head.call("Idris Amar rests", false)
				text.call("You carry the Sapphire of Dominion. When you hold it up, you can hear every person in Saffron Court remembering something at the same time. It sounds like a market.", 36)
				text.call("4190 experience, 1945 gold, 2 blue diamonds and 11 forge ore.", 30, GOLD)
				text.call("The throne is empty. Go back to Nadira. She will want to know how it is spelt.")
				v.add_child(button("Keep playing", func(): close(); Game.I.setup(); Game.I.roam(), true))
				return
			if Game.I.god == "nyx":
				head.call("Nyssa Vail rests", false)
				text.call("You carry the Amethyst of Threads. There is a thread inside it. It has no end, and it does not lead anywhere. It only holds on.", 36)
				text.call("3630 experience, 1665 gold, 2 blue diamonds and 9 forge ore.", 30, GOLD)
				text.call("Nobody in Prismhold is looking up. Go back to Orin.")
				v.add_child(button("Keep playing", func(): close(); Game.I.setup(); Game.I.roam(), true))
				return
			head.call("Morthael rests", false)
			text.call("You carry the Emerald of Remembrance. When you hold it to your helm, it says names. One of them is Aurevon.", 36)
			text.call("%d experience, %d gold, 2 blue diamonds and 3 forge ore." % [int(D.BOSS.reward.xp), int(D.BOSS.reward.gold)], 30, GOLD)
			text.call("One objective is left in Chapter 1: go home and tell Rowan.")
			v.add_child(button("Keep playing", func(): close(); Game.I.setup(); Game.I.roam(), true))
			text.call("The hero page now has one more button: Walk the exile again. You keep your level, blade, armour and charms. The story starts over. Everybody has grown with you: the first raider is nearly as strong as you are, they all have more health, and everything pays better. Your step on the Stair stays.", 28, DIM)
func tale(v: VBoxContainer, a: String, b: String, t: String, pic_: String):
	var pn := PanelContainer.new()
	pn.add_theme_stylebox_override("panel", frame("card", 26, 26, 20))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 26)
	pn.add_child(h)
	if pic_ != "":
		var i := TextureRect.new()
		i.texture = load(pic_)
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
	v.add_child(pn)
func heading(t: String, ic := "") -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	if ic != "":
		h.add_child(pic(ic, 38))
	h.add_child(label(t, 36, GOLD, true))
	return h
func card(a: String, b: String, c: Control, col := INK, ic := "") -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", frame("card", 26, 24, 14))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	p.add_child(h)
	if ic != "":
		h.add_child(pic(ic, 54))
	var x := VBoxContainer.new()
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	x.add_theme_constant_override("separation", 2)
	var la := label(a, 31, col)
	la.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	la.add_theme_font_override("font", th.get_font("font", "Button"))
	x.add_child(la)
	if b != "":
		var lb := label(b, 26, DIM)
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		x.add_child(lb)
	h.add_child(x)
	if c:
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(c)
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	return p
## The picture of a special attack, in front of its card.
func marked(p: PanelContainer, id: String, i: int, open := true) -> PanelContainer:
	var t := TextureRect.new()
	t.texture = load(sign_of(id, i))
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(54, 54)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.modulate = Color("#e2c27d") if open else Color("#8a8272")
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.get_child(0).add_child(t)
	p.get_child(0).move_child(t, 0)
	return p
func sign_of(id: String, i: int) -> String:
	return "res://ui/icons/%s.svg" % (PAD["s%d" % i][0] if id == "kael" else "h_%s%d" % [id, i])
func purse_row() -> HBoxContainer:
	var S := Game.S
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	for q in [["coin", "%d gold" % S.gold], ["diamond", "%d diamonds" % S.dia], ["ore", "%d ore" % S.ore]]:
		h.add_child(pic(q[0], 36))
		var l := label(q[1], 29)
		l.custom_minimum_size.x = 128
		h.add_child(l)
	return h
## The hero page: Kael himself on the left, what he wears in the middle, what he can do on the right.
func hero_page(v: VBoxContainer):
	var S := Game.S
	var D := Game.D
	var st := Game.stat()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	v.add_child(h)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 400
	h.add_child(left)
	var show_ := PanelContainer.new()
	show_.add_theme_stylebox_override("panel", frame("panel", 52, 14, 14))
	left.add_child(show_)
	show_.add_child(hero_view())
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(row)
	row.add_child(label(Heroes.name_(), 38, INK, true))
	var l2 := label("  Level %d%s" % [S.level, ", exile %d" % (S.exile + 1) if S.exile else ""], 30, GOLD)
	l2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l2)
	if S.step > Game.I.at("prologue_5"):
		var sw := button("Change hero", screen.bind("roster"))
		sw.name = "ChangeHero"
		sw.disabled = Game.I.party.fighting() or Game.P.dead > 0
		left.add_child(sw)
	var xp := ProgressBar.new()
	xp.show_percentage = false
	xp.custom_minimum_size.y = 18
	xp.add_theme_font_size_override("font_size", 2)
	xp.max_value = Game.xp_next(S.level)
	xp.value = S.xp
	xp.add_theme_stylebox_override("fill", frame("fill_xp", 3, 0, 0))
	left.add_child(xp)
	var xl := label("%d of %d experience" % [S.xp, Game.xp_next(S.level)], 24, DIM)
	xl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(xl)
	var mid_ := VBoxContainer.new()
	mid_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_.size_flags_stretch_ratio = 1.05
	mid_.add_theme_constant_override("separation", 10)
	h.add_child(mid_)
	mid_.add_child(purse_row())
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 10)
	mid_.add_child(stats)
	for q in [["heart", str(st.hp), "Health"], ["blade", str(int(st.atk)), "Attack"], ["armour", str(int(st.def)), "Defence"]]:
		var c := PanelContainer.new()
		c.add_theme_stylebox_override("panel", frame("card", 26, 12, 10))
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stats.add_child(c)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		c.add_child(hb)
		hb.add_child(pic(q[0], 40))
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", -4)
		hb.add_child(vb)
		vb.add_child(label(q[1], 30))
		vb.add_child(label(q[2], 22, DIM))
	mid_.add_child(heading("Wearing", "hero"))
	if S.weapon < 0:
		mid_.add_child(card(Tale.HANDS[int(S.weapon)][0], "Bram can mend your broken blade", null, INK, "blade"))
	else:
		var w: Array = D.WEAPONS[S.weapon]
		mid_.add_child(card(Heroes.blade(int(S.weapon)), "%s %s. %s" % [w[1], Heroes.ALL[Heroes.mine()].kind, Gear.PASS[Heroes.mine()][int(S.weapon)]], null, Color(w[2]), "blade"))
	var ar: Array = Tale.ARMOUR[S.armour]
	var gb := button("Change", func(): Pages.filter = 6; screen("bag"))
	mid_.add_child(card(ar[0], "%d of 5 pieces of %s armour over it" % [Gear.count(), Gear.SETS[Heroes.mine()][0]], gb, Color(ar[3]), "armour"))
	if S.horse:
		mid_.add_child(card("Bramble", "Tap the horse button to call him, and again to get off", null, INK, "horse"))
	var cb := button("Change", func(): Pages.filter = 0; screen("bag"))
	mid_.add_child(card("Charms: %d of %d worn" % [S.worn.size(), Loot.slots()], ", ".join(S.worn.map(func(c): return Side.CHARMS[c][0])) if S.worn.size() else "Quests and chests hold charms", cb, INK, "charm"))
	mid_.add_child(card("Health potions: %d" % S.pots.health_small, "Use the flask button in a fight", null, INK, "health_small"))
	var mb := button("Drink", func(): S.pots.mana_small -= 1; Game.P.regen.append({"t": 3., "mp": st.mana * .1}); screen("menu"))
	mb.disabled = S.pots.mana_small < 1
	mid_.add_child(card("Mana elixirs: %d" % S.pots.mana_small, "Restores 30% mana", mb, INK, "mana_small"))
	if S.pots.health_large:
		mid_.add_child(card("Greater potions: %d" % S.pots.health_large, "The flask button takes one when you are below half", null, INK, "health_small"))
	if S.pots.ward_tonic:
		var wb := button("Drink", func(): S.pots.ward_tonic -= 1; Game.P.tonic = 45.; Game.fx.play("ward"); screen("menu"))
		wb.disabled = Game.P.tonic > 0.
		mid_.add_child(card("Ward tonics: %d" % S.pots.ward_tonic, "Every blow hurts 5% less for 45 seconds", wb, INK, "mana_small"))
	for q in [["antidote", "Antidotes: %d", "Used by itself in green water"], ["revive_salve", "Revive salves: %d", "Used by itself when you help somebody up"]]:
		if S.pots[q[0]]:
			mid_.add_child(card(q[1] % S.pots[q[0]], q[2], null, INK, "health_small"))
	if S.pots.style_dye or S.dye:
		var db := button("Dye", func(): S.pots.style_dye -= 1; S.dye = 1 + int(S.dye) % (Gear.DYE.size() - 1); Gear.fresh(); Game.fx.play("pick"); Game.I.save(); screen("menu"))
		db.disabled = S.pots.style_dye < 1 or Gear.count() == 0
		mid_.add_child(card("Armour dye: %d" % S.pots.style_dye, "%s now. Next: %s." % [Gear.DYE[int(S.dye)][0], Gear.DYE[1 + int(S.dye) % (Gear.DYE.size() - 1)][0].to_lower()], db, INK, "armour"))
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	h.add_child(right)
	var np := Tree_.left()
	var tb := button("Open", screen.bind("tree"), np > 0)
	tb.name = "SkillTree"
	right.add_child(card("Skill tree: %d point%s to spend" % [np, "" if np == 1 else "s"], "%d of 42 learned by %s" % [Tree_.used(), Heroes.name_()], tb, GOLD if np else INK, "quest"))
	right.add_child(Oaths.card(self))
	if S.weapon >= 0:
		right.add_child(heading("Skills", "blade"))
		for s in Heroes.skills():
			var si: int = Heroes.skills().find(s)
			var op := Game.opened(si)
			right.add_child(marked(card(s.name if op else "%s: opens at level %d" % [s.name, Game.OPENS[si]], "%s Ready after %d seconds." % [s.text, int(s.cd)] if op else s.text, null, INK if op else DIM), S.hero, si, op))
	if S.gems.size():
		var ng := button("Walk the exile again", func(): pass)
		var sure := [false]
		ng.pressed.connect(func(): if sure[0]: shut(); Game.I.again() else: sure[0] = true; ng.text = "Sure? The story starts over")
		left.add_child(ng)
func hero_view() -> Control:
	var c := SubViewportContainer.new()
	c.stretch = true
	c.custom_minimum_size = Vector2(370, 400)
	var w := SubViewport.new()
	w.own_world_3d = true
	w.transparent_bg = true
	w.msaa_3d = Viewport.MSAA_4X
	c.add_child(w)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#9fb0c8")
	env.ambient_light_energy = .75
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.
	var we := WorldEnvironment.new()
	we.environment = env
	w.add_child(we)
	for q in [[Vector3(-34, 38, 0), "#ffdcae", 1.9], [Vector3(-12, -150, 0), "#8fb4ff", 1.5]]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = q[0]
		l.light_color = Color(q[1])
		l.light_energy = q[2]
		w.add_child(l)
	var cam := Camera3D.new()
	cam.fov = 26
	cam.position = Vector3(0, 1.12, 4.75)
	cam.rotation_degrees.x = -2
	w.add_child(cam)
	hero_a = Actor.new(Heroes.model(Heroes.mine(), int(Game.S.armour)), Color.WHITE, false)
	w.add_child(hero_a)
	hero_a.rotation.y = hero_yaw
	hero_a.play("w_stand", 0)
	Heroes.arm(hero_a, Heroes.mine(), int(Game.S.weapon))
	Gear.paint(hero_a, Gear.pack(), int(Game.S.get("dye", 0)))
	c.gui_input.connect(func(e): if e is InputEventMouseMotion and e.button_mask and hero_a: hero_yaw += e.relative.x * .01; hero_a.rotation.y = hero_yaw)
	c.add_to_group("own_drag")
	return c
func keep_scroll(y: int):
	var p := panel
	if p == null:
		return
	for sc in p.get_children().filter(func(n): return n is Glide):
		sc.modulate.a = 0.
		await get_tree().process_frame
		if is_instance_valid(sc):
			sc.put(y)
			sc.modulate.a = 1.
# --- talking ---
func talk(id: String):
	var S := Game.S
	var T: Dictionary = Game.D.TALK[id]
	var q := Game.I.q()
	var first: bool = not id in S.met
	var L: Array = (T.first if first else Words.KEEP[id][Ember.stage() if Ember.TALK.has(id) else Deep.stage() if Deep.TALK.has(id) else Sand.stage() if Sand.TALK.has(id) else Marsh.stage() if Marsh.TALK.has(id) else Winter.stage() if Winter.TALK.has(id) else Ash.stage() if Ash.TALK.has(id) else Last.stage() if Last.TALK.has(id) else Lands.teller(id).stage() if Lands.teller(id) else Vale.stage() if Vale.TALK.has(id) else Words.stage()] if Words.KEEP.has(id) else T.again).duplicate()
	var after := []
	if first:
		S.met.append(id)
	if q.kind == "talk" and id in q.who and not id in S.prog:
		after.append(met.bind(id, q.who.size()))
	if id == "bram" and S.weapon == -2:
		after.append(func(): S.weapon = -1; Game.I.gear(); toast("Bram’s staff", "Better than bare hands. Earn 80 gold to mend your blade.", 4))
	if id == "iona" and q.id == "prologue_4d":
		L = ["I watched you last night. You stood in that gate the way he used to.", "This is Bramble. He belonged to Garrick’s youngest. He’s the only horse in this village that still looks north.", "He won’t carry anybody yet. He has to see you come back from the forest first. When you reach the third realm, he’ll be waiting."]
		after.append(func(): toast("Bramble", "He will be yours in the third realm.", 5))
	if id == "iona" and q.id == "ch02_0":
		L = ["Petals. In my stable. There isn’t a tree like that for a hundred miles.", "They blow in from the west, over the old pass. My grandmother said there’s a valley behind it where it’s always spring. She said it like a warning.", "Bramble’s been standing at the west rail since dawn. He won’t eat. He’s got his saddle in his TEETH, sir. I think he’s decided.", "Take him. He’s yours now. He knows the way. I don’t know how, but he knows the way."]
		after.append(func(): S.horse = true; Game.I.horse.position = Game.P.position + Vector3(2, 0, 1); Game.fx.play("gem"); toast("Bramble is yours", "Whistle, and he comes. Tap the horse button to ride.", 5))
		after.append(func(): Valley.ride_over())
	if id == "korr" and q.kind == "bells":
		S.seen["three bells"] = 1
		L = ["Wake, down, run. That’s the order.", "The river bell in the north-west is Wake. The mine bell in the north-east is Down. The road bell in the south-east is Run.", "Get it wrong, and the old shift turns up to see who’s ringing."]
	if id == "maeve" and q.id == "ch03_0":
		L = ["You heard it too. I felt it in my teeth. And then I looked at Corwen, and for a moment I didn’t know what he was called.", "That’s the caldera, over the southern ridge. My mother said there was a bell there that rang for the miners. She said it stopped, when they did.", "It hasn’t stopped. It’s only got bigger.", "Find a smith called Brann, in Emberforge. And, sir? Say your friends’ names on the way. All eight. Out loud."]
		after.append(func(): Caldera.ride_over())
	if id == "brann" and q.id == "ch03_6":
		L = ["I’m listening. Say something. Say anything. …It’s so QUIET.", "Tam. Tam Orrel. That’s what he was called. He was my friend, and I hung a cracked bell on him, and I forgot his name before he’d finished saying thank you.", "He heard her? He heard that she came up? …Then he can put it down. He can put it down now.", "Come outside. They’re all coming out. Nobody told them to. They want to say it to you themselves. They’ve all got so many names to say."]
		after.append(func(): if Chapters.finished(Chapters.all()[3]): screen("chapter"))
	if id == "brann" and q.id == "ch04_0":
		L = ["Put your hand on the wall. …There. Two short, and then one more. It’s been going since the night that the bell stopped.", "It isn’t ours. Ours came up. We counted. So somebody else is down there, on the other side.", "There’s a door at the bottom of the old shaft. We never opened it. The other side of it has a town called Prismhold, or it used to.", "Ask for Orin. He’s a crystal smith. And if somebody down there calls you by your name, look UP before you answer. That’s all that the last letter said."]
		after.append(func(): Underworld.ride_over())
	if id == "orin" and q.id == "ch05_0":
		L = ["That’s sand. In a CAVE. …Give me that. Who makes a crown and doesn’t sign it?", "Somebody did sign it. Look, there, under my glass. Five letters. And somebody’s taken a file to them. That’s not wear. That’s work.", "There’s only one place with sand that colour. Behind the knocking door there’s a stair, and it goes up for a day and a half, and at the top it’s so bright that you’ll cry. They call it Saffron Court.", "Ask for Nadira. She digs up names. And if a kind man asks you for something small, say NO. My uncle said yes. He came home, and he didn’t know what a spoon was."]
		after.append(func(): Desert.ride_over())
	if id == "nadira" and q.id == "ch06_0":
		L = ["A ticket? For you? With your NAME on it? …I’ve only just got everybody’s names back. I don’t like it when things know them already.", "‘The Drowned Theatre. One Night Only.’ That’s Reedhaven. That’s Blackwater. It’s a week to the west, and it’s all on stilts, and it went under eleven years ago with everybody in it.", "There’s a woman there called Mirela. She writes to me. She used to write such funny letters. And then for three months they were all the same letter.", "Go and ask her something stupid. If she laughs, she’s still her. If she says ‘Lovely evening’, come straight home."]
		after.append(func(): Swamp.ride_over())
	if id == "elara" and q.id == "ch09_0":
		L = ["You’re going, then. Through that. …No, don’t tell me that it’s only a gate.", "Listen to me. I’ve sewn up a great many people who went somewhere by themselves. I’ve hardly ever sewn up two. Do you see what I’m telling you?", "Ann’s asleep. She’s got hold of the cat. If she asks, I’ll say that you’ve gone to fetch the others.", "Go on. I’ll leave the lamp. And don’t you dare let go first."]
		after.append(func(): Waste.open(); Exile.ride_over())
	if id == "eirik" and q.id == "ch08_0":
		L = ["You’ve seen it too, then! The DOOR! …I’m sorry. I’ll do the small voice. (whispering) The door. It’s standing in the snow behind the gate, all by itself. It’s OPEN.", "I looked in. It was my mother’s hut. She was doing the potatoes. And I’d got one foot up. And do you know what stopped me? She said, ‘Come in, love, it’s NICE AND QUIET.’ In THIS village.", "Abba won’t go near it. He sat down in front of it. He put his whole great backside in the way. So nobody’s been in. But there’s a road, behind it. An ash road. It goes to a place that they call Lastlight.", "Go round it. Not through. ROUND. Somebody made that thing, and I don’t think that they’ve ever met a mother."]
		after.append(func(): Waste.ride_over())
	if id == "varric" and q.id == "ch08_1":
		L = ["Seven stones. SEVEN! Put them down. No, not there, that’s my lunch.", "Green. That was the grave god. White, the bride. Honey, the bell. Violet, the spider. Blue, the king. Red, the doll man. And the cold one. You’ve been BUSY.", "They fit in the seals, up the north road. And when all seven are in, the street opens, and at the end of the street there’s the terrace. And something lives over it. I’ve never seen it. I’ve just had the feeling of being looked at by somebody who isn’t sure what I’m for.", "Get the chart first. And mind Corvin, on the road. He’s keeping a gate. It’s not the gate’s fault."]
	if id == "elara" and q.id == "ch08_6":
		L = ["You came back. You’ve got… What have you got? In your arms? What IS that?", "…Oh. Oh, look at you. Look at you. Who’s been out in the cold? Give her here. No, support the… well. Support whatever that is.", "They’re all coming over the field. In their socks. Every one of them. And they’re asking me who kept them warm. And I didn’t know what to say.", "It was YOU, wasn’t it? You great silly thing. You had them all, all that time, and you kept every one of them warm. Come and meet everybody."]
		after.append(func(): if Chapters.finished(Chapters.all()[8]): screen("chapter"))
	if id == "mirela" and q.id == "ch07_0":
		L = ["It’s SNOWING. On MY SWAMP. The frogs are furious. Gerald’s got a little hat on.", "That’s not weather, that. That’s come from somewhere. Put it on your tongue. …You see? It doesn’t taste of anything. It doesn’t even taste of COLD. It tastes of somebody holding their breath.", "There’s a village, up at the top of the world. Snowwatch. My ferry rope came from there. They were a noisy lot. They used to SING at you. I sent a letter, nine years ago. They sent it back. They’d wrapped it in wool.", "Go and see. And take your boots off if they squeak."]
		after.append(func(): Frost.ride_over())
	if id == "eirik" and q.id == "ch07_6":
		L = ["YOU DON’T HAVE TO WHISPER! …I’m sorry. I’m sorry, I’ve only got the two settings. I’ve lost the ones in the middle.", "He came down the pass at first light. We heard the bell. DING. DING. And nobody ran. We all just stood there with our mouths open. And there were eleven of them on his back, and they were ARGUING.", "I’ve been following that animal’s tracks for nine years. Do you know what I never once thought? I never thought, ‘He looks tired.’", "Come to the square. They want to thank him. They’ve been practising. It’s going to be so LOUD."]
		after.append(func(): if Chapters.finished(Chapters.all()[7]): screen("chapter"))
	if id == "mirela" and q.id == "ch06_6":
		L = ["Say something stupid. …‘Turnip hat.’ Ha! You’re you. And I’m me, I just checked, I’ve got my mother’s knees.", "They’re all on the north bank. Four hundred, asking for their coats. I can only take thirty-six at a time. There’s going to be a QUEUE. There’s going to be PUSHING. Oh, I can’t wait.", "Auberon was the last one on. He gave me his ticket. I said, ‘Single?’ He said, ‘Please.’ I tore it in half, and I gave him the other half, in case.", "Come to the square. They won’t bow. I’ve told them. They’ll do something, though. God knows what. Nobody’s written it."]
		after.append(func(): if Chapters.finished(Chapters.all()[6]): screen("chapter"))
	if id == "nadira" and q.id == "ch05_6":
		L = ["It’s stopped. Did you feel that? The sun went down, and nobody came.", "Idris. Idris AMAR. Five letters! Oh, you silly old man. It was on the nursery wall. It says ‘PAPA IS IDRIS’. It’s got ARROWS.", "He’d done something terrible. I know. I’ve got the list. But somebody ought to say it to him, properly, just once. I’d like it to be me.", "Then come to the square. I’ve something to shout at a friend of mine. It’s about a bucket."]
		after.append(func(): if Chapters.finished(Chapters.all()[5]): screen("chapter"))
	if id == "orin" and q.id == "ch04_6":
		L = ["She’s down? She’s… is she in one piece? Good. Good. I’ll bring my small tools.", "She taught me to climb. I was a fat little boy, and nobody else would. She tied me to her own belt.", "Eight hands. I’ll have to go slowly. I’m not going to cut a single one of them. I’m going to ASK them to let go.", "Come up to the square after. They want to say something to you. They’ve been practising. Try to look surprised."]
		after.append(func(): if Chapters.finished(Chapters.all()[4]): screen("chapter"))
	if id == "maeve" and q.id == "ch02_6":
		L = ["It’s getting dark. I thought something was wrong with my eyes.", "You found him? …He was outside the DOOR? All that time? …Oh, you stupid boy. You stupid, stupid boy.", "Did she smile? Tell me that she smiled.", "…Listen. That’s Corwen. That’s the midnight bell. And I’m still here. I’m still ME. Oh. Oh, everybody’s coming out. Look."]
		after.append(func(): if Chapters.finished(Chapters.all()[2]): screen("chapter"))
	if id == "rowan" and q.id == "ch01_6":
		L = ["You came back. I’d laid you a place. I didn’t dare look at it.", "Quiet? All of them? …She hummed, sir. All the way up the road, going away. She always hummed when she was packing.", "I put my hand up, the night we voted. I’ve never said it to anybody who’d been outside. I put mine up first.", "Sit. Eat. And then there’s this. It came on the wind this morning, with petals all round it. A piece of wedding ribbon, torn. It’s got a name on it.", "Vespera. And under that, in very small letters: ‘please don’t let them open the doors’."]
		after.append(func(): if Chapters.finished(Chapters.all()[1]): screen("chapter"))
	if id == "traveler" and q.kind == "escort":
		after.append(func(): if Game.I.party.guest(): Game.I.party.wish.rpc_id(1, "escort", "", 0) else: Game.I.lead_on())
	var sd = null
	var big: bool = q.id == "ch01_6" and id == "rowan" # the end of a chapter comes before errands
	for s in Game.D.SIDE:
		if s.giver == id and not big:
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
	var who_: Folk = Game.I.folk[id]
	if Game.I.home:
		for f in Game.I.home.folk:
			if f.id == id:
				who_ = f
	Game.I.converse(who_)
	hud.visible = false
	lines(id, T, L, 0, after, ask, sd, first)
## The panel both kinds of conversation use: a name, their trade, their words, and the answers you can give.
func talk_panel(who: String, trade: String, words: String, me := false) -> HBoxContainer:
	if talkbox:
		talkbox.queue_free()
	var vs := root.get_viewport_rect().size
	talkbox = PanelContainer.new()
	talkbox.add_theme_stylebox_override("panel", frame("panel", 52, 46, 20))
	root.add_child(talkbox)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	talkbox.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	v.add_child(h)
	h.add_child(label(who, 36, GOLD, true))
	var tl := label(trade, 27, DIM)
	tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(tl)
	var t := label(words, 34)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(minf(1180, vs.x - 200), 54)
	v.add_child(t)
	t.visible_ratio = 0 # the words arrive at reading speed; a tap shows them all
	var tw := t.create_tween()
	tw.tween_property(t, "visible_ratio", 1., clampf(words.length() * .018, .3, 2.6))
	talkbox.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: tw.kill(); t.visible_ratio = 1)
	var b := HBoxContainer.new()
	b.alignment = BoxContainer.ALIGNMENT_END
	b.add_theme_constant_override("separation", 12)
	v.add_child(b)
	if Game.I.mate:
		Game.I.mate.speaks = not me
		Voice.speak(Game.P.a if me else mate_of(who), who, words)
	place_talk()
	return b
## Whose mouth moves: the one you are talking to, or somebody else in the room.
func mate_of(who: String) -> Actor:
	if Game.I.home:
		for f in Game.I.home.folk:
			if f.soul.size() and f.soul[1] == who:
				return f.a
	return Game.I.mate.a
func place_talk():
	await get_tree().process_frame
	if is_instance_valid(talkbox) and talkbox:
		talkbox.reset_size()
		var vs := root.get_viewport_rect().size
		talkbox.position = Vector2(vs.x / 2 - talkbox.size.x / 2, vs.y - talkbox.size.y - 16 - safe.w)
## For the automatic checks: press the button with these words.
func press_first(t: String) -> bool:
	for b in find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text == t and not b.disabled and not b.is_queued_for_deletion():
			b.pressed.emit()
			return true
	return false
func talk_done():
	Voice.hush()
	if talkbox:
		talkbox.queue_free()
		talkbox = null
	hud.visible = true
	Game.I.end_talk()
## --- everyone else in town ---
func meet(f: Folk):
	drop_fingers()
	Game.I.converse(f)
	hud.visible = false
	var n: String = f.soul[1]
	var times := int(Game.S.known.get(n, 0))
	Game.fx.play("talk")
	var hello: String = f.soul[10] if times else (Lands.book(Lands.of(f.home.x)).AFTER if Lands.book(Lands.of(f.home.x)).after() else Lands.book(Lands.of(f.home.x)).GREET)[absi(hash(n)) % 8] if Lands.of(f.home.x) else (Tale.GREET2 if Game.woods(f.home) else Tale.GREET)[absi(hash(n)) % (Tale.GREET2.size() if Game.woods(f.home) else Tale.GREET.size())]
	var stage := Words.stage()
	if times and stage > int(Game.S.seen.get(n, 0)) and not f.kid and Lands.of(f.home.x) == 0: # something has happened since last time
		var L: Array = Souls.AGAIN[stage]
		hello = L[absi(hash(n)) % L.size()]
	Game.S.seen[n] = stage
	if f.kid and times == 0:
		hello = "Whoa. You’re big."
	Game.S.known[n] = times + 1
	if times == 0:
		Game.I.add_xp(6)
	if Game.life.n > .6 and not f.guard and times == 0:
		hello = "You’re out late. So am I, I suppose. " + hello
	topics(f, hello, [])
func topics(f: Folk, words: String, used: Array):
	var s: Array = f.soul
	var b := talk_panel(s[1], s[2], words)
	var a := Game.I.quests.about(s[1])
	if a.size() and not "help" in used:
		var qu: Dictionary = Game.I.quests.all[a[1]]
		if a[0] == "new" and not Game.I.quests.can(a[1]):
			pass
		elif a[0] == "wait":
			b.add_child(button("About “%s”" % qu.t, func(): Game.fx.play("talk"); topics(f, ["Any luck?", "Still at it? Thank you.", "No hurry. Well. Some hurry."][absi(hash(s[1])) % 3] + "  (%s)" % Game.I.quests.step(a[1]).t, used + ["help"])))
		else:
			var qb := button("Can I help?" if a[0] == "new" else "It’s done" if a[0] == "back" else "I’m here about something", helped.bind(f, a, used), true)
			qb.name = "Quest"
			b.add_child(qb)
	if not "who" in used:
		b.add_child(button("Who are you?", func(): Game.fx.play("talk"); topics(f, s[3], used + ["who"])))
	if not "mind" in used:
		b.add_child(button("What’s on your mind?", func(): Game.fx.play("talk"); worry(f, used + ["mind"])))
	var st := Words.stage()
	if Game.woods(f.home) and st == 0:
		st = 1
	if not f.kid and not "about" in used:
		b.add_child(button(("About the bride" if not Vale.after() else "About the day after") if Valley.here(f.home.x) else ("About the bell" if not Ember.after() else "About the quiet") if Lands.of(f.home.x) == 2 else ("About the ceiling" if not Deep.after() else "About the eight") if Lands.of(f.home.x) == 3 else ("About the king" if not Sand.after() else "About Idris") if Lands.of(f.home.x) == 4 else ("About the theatre" if not Marsh.after() else "About the last night") if Lands.of(f.home.x) == 5 else ("About the quiet" if not Winter.after() else "About the big one") if Lands.of(f.home.x) == 6 else ("About the door" if not Ash.after() else "About Ann") if Lands.of(f.home.x) == 7 else ("About him" if not Last.after() else "About the dishes") if Lands.of(f.home.x) == 8 else Lands.book(Lands.of(f.home.x)).CFG.about[int(Lands.book(Lands.of(f.home.x)).after())] if Lands.of(f.home.x) >= Lands.STORY else "About " + Words.NAME[st], about.bind(f, st, used + ["about"])))
	if not "news" in used and ("who" in used or "mind" in used or "about" in used): # never more answers than a hand has fingers
		b.add_child(button("Any news?", func(): Game.fx.play("talk"); topics(f, Souls.news().pick_random(), used + ["news"])))
	b.add_child(button("Goodbye", talk_done, a.is_empty()))
## What they know about the one who stands in the way: they say it, Kael asks, they answer.
func about(f: Folk, st: int, used: Array):
	var s: Array = f.soul
	var L: Array = Lands.book(Lands.of(f.home.x)).TOPIC[int(Lands.book(Lands.of(f.home.x)).after())] if Lands.of(f.home.x) else Words.TOPIC[st]
	var q: Array = L[absi(hash(s[1] + "about")) % L.size()]
	var b := talk_panel(s[1], s[2], q[0])
	Game.fx.play("talk")
	b.add_child(button("“" + q[1] + "”", func():
		var c := talk_panel(Heroes.name_(), "", "“" + q[1] + "”", true)
		c.add_child(button("Next", func(): topics(f, q[2], used), true)), true))
	b.add_child(button("Say nothing", func(): topics(f, "…", used)))
func helped(f: Folk, a: Array, used: Array):
	var Q := Game.I.quests
	var q: Dictionary = Q.all[a[1]]
	var s: Array = f.soul
	Game.fx.play("talk")
	match a[0]:
		"new":
			var b := talk_panel(s[1], q.t, q.ask)
			b.add_child(button("Not now", func(): if s.size() > 9: topics(f, "Of course. I’ll be here.", used + ["help"]) else: talk_done()))
			var yb := button("I’ll do it", func():
				Q.take(a[1])
				var c := talk_panel(s[1], q.t, q.yes)
				c.add_child(button("Goodbye", talk_done, true)), true)
			b.add_child(yb)
		"step":
			var st := Q.step(a[1])
			said(s[1], st.lines, 0, st.get("pick", []), func(k): Game.S.sq[a[1]].pick = k; talk_done(); Q.next(a[1]))
		"back":
			var b := talk_panel(s[1], q.t, q.thx)
			b.add_child(button("Goodbye", func(): talk_done(); Q.finish(a[1]), true))
## A scene with somebody who is not one of the villagers.
func scene(f: Folk, who: String, L: Array, pick: Array, done: Callable):
	drop_fingers()
	Game.I.converse(f)
	hud.visible = false
	Game.fx.play("talk")
	said(who, L, 0, pick, func(k): talk_done(); done.call(k))
func said(who: String, L: Array, i: int, pick: Array, done: Callable):
	var me: bool = L[i][0] == ""
	var b := talk_panel(Heroes.name_() if me else L[i][0], "", "“" + L[i][1] + "”" if me else L[i][1], me)
	Game.fx.play("talk")
	if i < L.size() - 1:
		b.add_child(button("Next", said.bind(who, L, i + 1, pick, done), true))
	elif pick.is_empty():
		b.add_child(button("Goodbye", done.bind(0), true))
	else:
		for k in pick.size():
			b.add_child(button(pick[k][0], func():
				var c := talk_panel(who, "", pick[k][1])
				Game.fx.play("talk")
				c.add_child(button("Goodbye", done.bind(k), true)), k == 0))
# --- a clock for races ---
func clock(t: float, w: String, id := ""):
	if clock_l == null:
		clock_l = soft(label("", 60, INK, true))
		clock_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		clock_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(clock_l)
	clock_id = id
	clock_l.visible = t >= 0
	clock_l.text = "%.1f   %s" % [maxf(0, t), w]
	clock_l.add_theme_color_override("font_color", EMBER if t < 10 else INK)
	clock_l.size = Vector2(root.get_viewport_rect().size.x, 70)
	clock_l.position = Vector2(0, 26 + safe.y)
# --- fishing: wait for the bite, then tap while the mark is in the gold ---
func fish_start(done: Callable):
	drop_fingers()
	Game.P.lock = null
	Game.P.unride()
	Game.I.state = "fish"
	hud.visible = false
	var c := full(Control.new())
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(c)
	fishing = {"c": c, "s": "wait", "t": randf_range(1.8, 4.5), "x": 0., "hit": 0, "miss": 0, "z": .5, "w": .22, "done": done, "f": []}
	c.draw.connect(paint_fish)
	c.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: fish_tap())
	var b := button("Stop fishing", fish_end)
	c.add_child(b)
	b.position = Vector2(26 + safe.x, 22 + safe.y)
	fishing.b = b
	Game.fx.play("splash")
	Game.P.a.play("k_Throw", .1, 1., 0, true)
func fish_tick(dt: float):
	var F := fishing
	F.t -= dt
	F.x += dt
	if F.s == "wait" and F.t <= 0:
		F.s = "bite"
		F.t = 1.1
		Game.fx.play("splash", 1.3)
		if Game.I.cfg.buzz:
			Input.vibrate_handheld(60)
	elif F.s == "bite" and F.t <= 0:
		F.s = "wait"
		F.t = randf_range(1.5, 4.)
		F.msg = "Too slow. It’s still nibbling."
	elif F.s in ["got", "lost"] and F.t <= 0:
		F.s = "wait"
		F.t = randf_range(1.8, 4.2)
		F.msg = ""
	F.c.queue_redraw()
func needle() -> float:
	return .5 + .5 * sin(fishing.x * (2.6 + .8 * fishing.get("hard", 1)))
func fish_tap():
	var F := fishing
	if F.is_empty():
		return
	if F.s == "wait":
		F.t += .6
		F.msg = "Not yet. Wait for the splash."
	elif F.s == "bite":
		var pool := []
		for f in Loot.FISH:
			for k in [0, 40, 22, 9, 3, 1][f[1]]:
				pool.append(f)
		F.f = pool.pick_random()
		F.hard = F.f[1]
		F.s = "pull"
		F.hit = 0
		F.miss = 0
		F.x = randf() * 3
		F.w = .30 - .035 * F.f[1]
		F.z = randf_range(.2, .8)
		F.msg = "Tap when the fish is in the gold"
	elif F.s == "pull":
		if absf(needle() - F.z) < F.w / 2 + .02:
			F.hit += 1
			F.z = randf_range(.15, .85)
			Game.fx.play("pick", 1. + .15 * F.hit)
			if F.hit >= 3:
				land_fish(F.f)
		else:
			F.miss += 1
			Game.fx.play("bad")
			if F.miss >= 2:
				F.s = "lost"
				F.t = 1.6
				F.msg = "It got away. It waved."
func land_fish(f: Array):
	var F := fishing
	F.s = "got"
	F.t = 2.2
	Game.S.fish[f[0]] = int(Game.S.fish.get(f[0], 0)) + 1
	Game.S.gold += f[2]
	Game.I.add_xp(8 * f[1])
	Deeds.add("fish")
	F.msg = "%s!  Sold for %d gold." % [f[0], f[2]]
	Game.fx.play("gem")
	var d: Callable = F.done
	Deeds.check()
	var had: bool = Game.I.quests.live.values().any(func(L): return Game.I.quests.step(L.id).k == "fish")
	d.call(f)
	if had and not Game.I.quests.live.values().any(func(L): return Game.I.quests.step(L.id).k == "fish"):
		fish_end()
func fish_end():
	if fishing.is_empty():
		return
	fishing.c.queue_free()
	fishing = {}
	hud.visible = true
	Game.I.state = "play"
	Game.I.save()
func paint_fish():
	var F := fishing
	if F.is_empty():
		return
	var c: Control = F.c
	var v := c.size
	var mid_x := v.x / 2
	var y := v.y * .70
	var put := func(t: String, yy: float, s: int, col: Color):
		var w := big.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
		c.draw_string_outline(big, Vector2(mid_x - w / 2, yy), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 10, Color(0, 0, 0, .7))
		c.draw_string(big, Vector2(mid_x - w / 2, yy), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, col)
	if F.s == "bite":
		put.call("TAP!", y - 40, 92, Color("#ffd24a"))
	elif F.s == "wait" and not F.get("msg"):
		put.call("Wait" + ".".repeat(1 + int(F.x * 1.5) % 3), y - 40, 44, INK)
	if F.get("msg"):
		put.call(F.msg, y - 60 if F.s == "pull" else y - 40, 38, INK)
	if F.s == "pull":
		var r := Rect2(mid_x - 380, y, 760, 44)
		c.draw_rect(r.grow(5), GOLD, false, 3)
		c.draw_rect(r, Color(.05, .10, .13, .88))
		c.draw_rect(Rect2(r.position.x + (F.z - F.w / 2) * r.size.x, y, F.w * r.size.x, 44), Color("#d8a83a"))
		c.draw_texture_rect(tx("fish"), Rect2(r.position.x + needle() * r.size.x - 36, y - 14, 72, 72), false, Color("#1a130a") if absf(needle() - F.z) < F.w / 2 else INK)
		for i in 3:
			c.draw_circle(Vector2(mid_x - 40 + i * 40, y + 84), 13, Color("#ffd24a") if i < F.hit else Color(0, 0, 0, .6), true, -1, true)
			c.draw_arc(Vector2(mid_x - 40 + i * 40, y + 84), 13, 0, TAU, 24, GOLD, 2, true)
# --- photos ---
func photo_start():
	shut()
	drop_fingers()
	Game.I.state = "photo"
	hud.visible = false
	var c := full(Control.new())
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(c)
	photo = {"c": c, "yaw": Game.P.yaw + .5, "up": .12, "r": 4.2, "look": 0, "hide": false}
	c.gui_input.connect(func(e):
		if e is InputEventMouseMotion and e.button_mask:
			photo.yaw -= e.relative.x * .005
			photo.up = clampf(photo.up + e.relative.y * .004, -.15, 1.3))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	c.add_child(h)
	h.add_child(button("Closer", func(): photo.r = maxf(1.6, photo.r * .8)))
	h.add_child(button("Further", func(): photo.r = minf(14., photo.r * 1.25)))
	h.add_child(button("Pose", func(): photo.p = (photo.get("p", 0) + 1) % 6; Game.P.a.play(["w_stand", "HeavyIdle", "w_fold", "k_Cheer", "HeavyCharge", "k_Sit_Floor_Idle"][photo.p] if Game.S.weapon >= 0 else ["w_stand", "LightIdle", "w_fold", "k_Cheer", "w_mourn", "k_Sit_Floor_Idle"][photo.p], .3)))
	h.add_child(button("Light", func(): photo.look = (photo.look + 1) % 4; photo_look()))
	var sb := button("Take photo", photo_take, true)
	sb.name = "Shutter"
	h.add_child(sb)
	h.add_child(button("Close", photo_end))
	photo.h = h
	Game.I.cine.tween_resource.duration = .3
	Game.I.cine.priority = 30
	await get_tree().process_frame
	if photo.has("h"):
		var v := root.get_viewport_rect().size
		h.position = Vector2(v.x / 2 - h.size.x / 2, v.y - h.size.y - 20 - safe.w)
func photo_look():
	var e: Environment = Game.I.env
	e.adjustment_saturation = [1.08, 1.35, .0, .75][photo.look]
	e.adjustment_contrast = [1.06, 1.14, 1.25, .96][photo.look]
	e.adjustment_brightness = [1., 1.04, 1.05, 1.1][photo.look]
func photo_tick():
	var P := Game.P
	var t: Vector3 = P.position + Vector3.UP * (1.25 if not P.mounted else 1.7)
	var o: Vector3 = Vector3(sin(photo.yaw) * cos(photo.up), sin(photo.up), cos(photo.yaw) * cos(photo.up)) * photo.r
	var p: Vector3 = t + o
	p.y = maxf(p.y, Game.H(p.x, p.z) + .3)
	Game.I.cine.position = p
	Game.I.cine.look_at(t)
func photo_take():
	photo.h.visible = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	if photo.is_empty():
		return
	photo.h.visible = true
	var n := "ExiledRealms_%s.png" % Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var dir := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	var ok := dir != "" and not Game.I.testing and im.save_png(dir.path_join(n)) == OK
	if not ok:
		im.save_png("user://" + n)
	Game.fx.play("pick", 1.5)
	Deeds.add("photo")
	var l := soft(label("Saved in your Pictures folder" if ok else "Photo taken. Your phone would not let the game save it in Pictures, so take a screenshot to share it.", 30))
	l.position = Vector2(40 + safe.x, 30 + safe.y)
	photo.c.add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(3.)
	tw.tween_property(l, "modulate:a", 0., .5)
	tw.tween_callback(l.queue_free)
	Deeds.check()
func photo_end():
	if photo.is_empty():
		return
	photo.look = 0
	photo_look()
	photo.c.queue_free()
	photo = {}
	hud.visible = true
	Game.I.cine.priority = 0
	Game.P.a.play(Game.P.anim("HeavyIdle"), .2)
	Game.I.state = "play"
func worry(f: Folk, used: Array):
	var s: Array = f.soul
	var b := talk_panel(s[1], s[2], s[4])
	b.add_child(button("Next", func():
		var q := talk_panel(s[1], s[2], s[5])
		q.add_child(button(s[6], answer.bind(f, s[6], s[7], used)))
		q.add_child(button(s[8], answer.bind(f, s[8], s[9], used))), true))
func answer(f: Folk, mine: String, theirs: String, used: Array):
	var b := talk_panel(Heroes.name_(), "", "“" + mine + "”", true)
	b.add_child(button("Next", func(): Game.fx.play("talk"); topics(f, theirs, used), true))
func lines(id: String, T: Dictionary, L: Array, i: int, after: Array, ask: Array, sd, first: bool):
	var b := talk_panel(T.name, T.job, L[i])
	Game.fx.play("talk")
	var done := func():
		talk_done()
		for f in after:
			f.call()
	if i < L.size() - 1:
		b.add_child(button("Next", lines.bind(id, T, L, i + 1, after, ask, sd, first), true))
	elif ask[0] and L[i] == sd.ask:
		b.add_child(button("Not now", done))
		b.add_child(button("I’ll do it", func(): Game.S.side[sd.id] = {"got": []}; Game.I.sides(); toast(sd.title, sd.text); done.call(); Game.I.save(), true))
	else:
		var a := Game.I.quests.about(T.name) if Ember.TALK.has(id) or Deep.TALK.has(id) or Sand.TALK.has(id) or Marsh.TALK.has(id) or Winter.TALK.has(id) or Ash.TALK.has(id) or Lands.teller(id) or id in ["rowan", "iona", "bram", "mara", "ren", "asha", "maeve"] else []
		if a.size() and a[0] != "wait" and (a[0] != "new" or Game.I.quests.can(a[1])):
			var qb := button("Can I help?" if a[0] == "new" else "It’s done" if a[0] == "back" else "I’m here about something", helped.bind(Game.I.folk[id], a, []), true)
			qb.name = "Quest"
			b.add_child(qb)
		if ask[0]:
			b.add_child(button("Any work?", func(): L.append(sd.ask); lines(id, T, L, L.size() - 1, after, ask, sd, first)))
		if id in ["rowan", "mara", "asha", "sena"]:
			b.add_child(button("Shop", visit.bind(done, "shop")))
		if id in ["bram", "ren", "brann"]:
			b.add_child(button("Forge", visit.bind(done, "forge")))
		if id in ["rowan", "mara"]:
			b.add_child(button("Inn", func(): inn = 0 if id == "rowan" else 1; visit(done, "inn")))
		b.add_child(button("Goodbye" if first else "Close", done, true))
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
var from_title := false
func close_all():
	from_title = false
	shut()
func friends_changed():
	if open == "friends":
		screen("friends")
## Host or join. Everything a player needs to know is on this page.
func friends(v: VBoxContainer, head: Callable, text: Callable, row: Callable):
	var N := Game.I.party
	head.call("Play with friends")
	var some := func():
		if from_title or N.guest():
			return
		var c := N.mates().size()
		var b := HBoxContainer.new()
		b.add_theme_constant_override("separation", 10)
		for q in [["−", c - 1], ["+", c + 1]]:
			var x := button(q[0], func(): N.fill(q[1]); Game.I.save(), q[1] > c)
			x.name = "mates_less" if q[1] < c else "mates_more"
			x.custom_minimum_size.x = 84
			x.disabled = N.fighting() or q[1] < 0 or q[1] > Party.MOST - 1 - N.friends().size()
			b.add_child(x)
		row.call("Companions: %d" % c, "You can’t change this during a fight." if N.fighting() else "Heroes your phone plays for you, in the empty places. No internet needed. They fight beside you and help you up. Enemies grow stronger with each one. A friend who joins takes a companion’s place.", b, GOLD, "people")
	var always := func():
		var on_: bool = Game.I.cfg.open
		row.call("Open my world every time", "Friends on the same Wi-Fi can come in whenever you play.", button("On" if on_ else "Off", func(): Game.I.cfg.open = not on_; Game.I.save_cfg(); screen("friends"), on_), INK, "ask")
	if N.on and N.peer == null: # only companions so far
		some.call()
		for p in N.mates():
			row.call(p.who, "Level %d. Played by your phone." % p.level, null, INK, "people")
	elif N.on:
		var t := "%s’s world" % ("Your" if N.host else N.allies[1].who if N.allies.has(1) else "Your friend")
		text.call("Your world is open." if N.host else t, 34, GOLD)
		if N.host:
			if N.code != "":
				row.call("Code: " + N.code, "Your friend taps “Play with friends”. Your game shows up in their list, or they type this code.", null, GOLD, "guide")
			else:
				text.call(N.note, 27, BLOOD)
		row.call(N.me, "You. Level %d." % int(Game.S.level), null, INK, "people")
		some.call()
		for p in N.allies.values():
			row.call(p.who, "Level %d.%s%s" % [p.level, " Played by the host’s phone." if p.peer < 0 else "", " Down. Stand next to them to help." if p.dead > 0 else ""] + ("  In %s." % Lands.NAME[Lands.of(p.out.x)] if p.peer > 0 and p.out != Vector3.INF else ""), button("Show the way", func(): N.follow(p); close()) if p.peer > 0 else null, INK, "people")
		text.call("Villains and bosses have twice the health and hit harder, and more for every extra friend. Prizes from legendary animals are shared by damage. If someone falls, stand next to them to help them up. You can go your own ways: quests, camps and the dead are there for everybody. A villain calls all of you to the fight.", 26, DIM)
		var hb := HFlowContainer.new()
		hb.add_theme_constant_override("h_separation", 10)
		hb.add_theme_constant_override("v_separation", 10)
		for i in Party.SHOUT.size():
			var wb := button(Party.SHOUT[i], func(): N.call_out(i); close())
			wb.disabled = not N.live()
			hb.add_child(wb)
		v.add_child(heading("Call out", "talk" if ResourceLoader.exists("res://ui/kit/talk.png") else "people"))
		v.add_child(hb)
		if N.host:
			always.call()
		row.call("Close my world" if N.host else "Go back to my own world", "Everything you won stays with you.", button("Leave", func(): if N.host: N.stop(); N.refill(); friends_changed(); say("Your world is closed. It is saved, with everybody’s place in it.", 4) else: N.goodbye("You went home.")), INK, "horse")
		return
	var e := LineEdit.new()
	e.text = N.me
	e.max_length = 16
	e.custom_minimum_size = Vector2(320, 66)
	e.text_changed.connect(func(x): N.me = Party.clean(x); Game.I.cfg.name = N.me; Game.I.save_cfg())
	if not N.on:
		some.call()
	row.call("Your name", "Your friends see this over your hero.", e, INK, "people")
	if from_title:
		row.call("Open a game", "Start or continue your story first. Then open the menu, Settings, Play with friends.", null, INK, "ask")
	else:
		row.call("Open my world", "Up to 7 friends come and go as they like. Everybody keeps their own hero, level and things, and finds their place in your world again. Turn on Wi-Fi or your phone’s hotspot. You don’t need internet.", button("Open", func(): N.open_game(); screen("friends"), true), GOLD, "ask")
		always.call()
	N.search(true)
	v.add_child(heading("Worlds near you", "map"))
	if N.games.is_empty():
		text.call("Looking… Both phones must be on the same Wi-Fi, or one phone uses the other’s hotspot.", 27, DIM)
	for ip in N.games:
		var g: Dictionary = N.games[ip]
		var ok: bool = g.v == Party.ver()
		row.call("%s’s world" % g.n, "%s. %d playing.%s" % [g.w, g.c, "" if ok else " They have version %s, you have %s." % [g.v, Party.ver()]], button("Join", func(): N.join(ip); friends_changed(), true) if ok else null, INK, "people")
	var c := LineEdit.new()
	c.placeholder_text = "43-1"
	c.max_length = 8
	c.custom_minimum_size = Vector2(200, 66)
	var h := HBoxContainer.new()
	h.add_child(c)
	h.add_child(button("Join", func(): N.by_code(c.text); friends_changed(), true))
	row.call("Or type a code", "Your friend sees it on the same page.", h, INK, "guide")
	if N.note != "":
		text.call(N.note, 28, GOLD)
func met(id: String, n: int):
	if Game.I.party.guest():
		Game.I.party.met.rpc_id(1, id)
		return
	Game.S.prog.append(id)
	if Game.S.prog.size() >= n:
		Game.I.advance()
	else:
		Game.I.save()
func visit(done: Callable, n: String):
	done.call()
	if Game.I.state == "play":
		screen(n)
## Is a page open, or about to open?
func busy_page() -> bool:
	return open != "" or Game.I.state != "play"
var swap_ := false # the roster was opened at the last gate
func choose_hero(id: String, ok: bool):
	if not ok:
		say("Your friend plays %s. Choose somebody else." % Heroes.name_(id), 3)
		return
	screen("hero:" + id)
## One hero, before you decide: who they are and what they can do.
func meet_hero(id: String, v: VBoxContainer):
	if was_song == "":
		was_song = Game.fx.song
	Game.fx.sing("h_" + id)
	var r := Heroes.row(id)
	var H: Dictionary = Heroes.ALL[id]
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 26)
	v.add_child(h)
	var i := TextureRect.new()
	i.texture = load("res://art/h_%s.jpg" % id)
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	i.custom_minimum_size = Vector2(300, 440)
	i.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(i)
	var x := VBoxContainer.new()
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x.add_theme_constant_override("separation", 9)
	h.add_child(x)
	x.add_child(label("%s, %s" % [r[2], r[3].to_lower()], 30, GOLD))
	var ln := label("“" + H.line + "”", 28, Color("#d6cdb9"))
	ln.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	x.add_child(ln)
	x.add_child(card(Heroes.blade(maxi(0, int(Game.S.weapon)), id), "Fights with a %s." % H.kind if not H.kind.ends_with("s") else "Fights with %s." % H.kind, null, INK, "blade"))
	x.add_child(card(H.pass[0], H.pass[1], null, GOLD, "deed"))
	for s in Heroes.skills(id):
		x.add_child(marked(card(s.name, s.text, null, INK), id, Heroes.skills(id).find(s)))
	var k := HBoxContainer.new()
	k.add_theme_constant_override("separation", 14)
	v.add_child(k)
	k.add_child(button("Back", screen.bind("roster")))
	var go_ := button("Play as " + r[1], take_hero.bind(id), true)
	go_.name = "take_" + id
	k.add_child(go_)
## The face in the corner and the pictures on the special buttons.
func portrait():
	var id := Heroes.mine()
	if face_:
		face_.texture = tx(id)
	for i in 4:
		icons["s%d" % i] = load(sign_of(id, i))
func take_hero(id: String):
	var first: bool = Game.I.q().kind == "roster"
	var gate := swap_
	swap_ = false
	close()
	if Game.I.boss != null: # nobody changes places in a boss fight
		say("Not in the middle of this fight.", 3)
		return
	Game.I.become(id)
	if first:
		Game.I.advance()
		Game.I.roam()
	elif gate: # back to the gate, as somebody else
		screen("ready")
