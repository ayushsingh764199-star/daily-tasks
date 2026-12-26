extends SceneTree
# A simple player that follows the story and fights. godot --headless --fixed-fps 60 -s tools/bot.gd -- --test <step> <level> <seconds>
var g
var t := 0.
var log_t := 0.
var step := -1
var deaths := 0
var dd := false
var stuck := 0.
var lp := Vector2.ZERO
var side := 0.
func _initialize():
	change_scene_to_file("res://main.tscn")
	run()
func run():
	await process_frame
	await process_frame
	while current_scene == null or current_scene.state == "load":
		await process_frame
	g = current_scene
	var a := OS.get_cmdline_user_args()
	var s = g.FRESH.duplicate(true)
	s.step = int(a[1])
	s.level = int(a[2])
	if s.step >= g.at("ch01_1"): s.pos = [2, -100]
	if s.step >= g.at("ch01_5"): s.pos = [0, -172]
	if a.size() > 4: s.weapon = int(a[4]); s.armour = int(a[5])
	g.begin(s)
	if "veil" in a: var v = Veil.new(); g.add_child(v); v.enter(1)
	var end := float(a[3])
	while t < end and g.S.step < g.at("end"):
		await physics_frame
		t += 1 / 60.
		think()
		if int(t * 60) % 1200 == 0:
			print(g.ui.open, " ", g.deep, g.S.prog, " ", g.goals(), " st ", g.P.move);print('  ..%d %s pos %s hp %d boss %s foes %d near %s' % [t, g.state, g.P.position.snappedf(.1), g.P.hp, ([g.boss.phase, int(g.boss.hp), g.boss.s, g.boss.seals.size()] if g.boss else null), g.foes().size(), g.nearest().get('label')])
	print("END t=%d step=%d level=%d deaths=%d state=%s" % [t, g.S.step, g.S.level, deaths, g.state])
	quit()
func press(n: String) -> bool:
	for b in g.ui.find_children("*", "BaseButton", true, false):
		if b.is_visible_in_tree() and ((b is Button and b.text == n) or b.name == n):
			b.pressed.emit()
			return true
	return false
func think():
	if step != g.S.step:
		step = g.S.step
		print("%ds -> %s level %d gold %d" % [t, g.q().id, g.S.level, g.S.gold])
	if g.state == "talk":
		if g.q().kind == "arm" and g.S.gold >= 80 and press("Forge"): return
		if not press("Next") and not press("Goodbye"):
			press("Close")
		return
	if g.state == "film":
		g.film.skip(); return
	if g.state == "paused":
		if g.ui.open == "power": var x = g.deep; print("  floor %d done at %ds hp %d/%d" % [x.floor_, t, g.P.hp, g.stat().hp]); g.ui.close(); x.take(x.offer[0]); return
		if not press("Enter") and not press("pick_kael") and not (g.ui.open == "inn" and press("Rest")) and not (g.ui.open == "forge" and g.S.gold >= 80 and press("Mend")):
			g.ui.close()
		return
	if g.state == "fish": g.ui.fish_end()
	if g.state != "play":
		return
	var P = g.P
	if g.S.step >= g.at("ch01_1") and g.S.armour == 0 and g.S.gold >= 220 and g.S.dia >= 1: g.S.gold -= 220; g.S.dia -= 1; g.S.armour = 1; g.gear(); print("  bought mail")
	if P.dead > 0:
		if not dd and g.deep: print("  fell on floor ", g.deep.floor_)
		if not dd:
			dd = true
			deaths += 1
			print("  died t=%d at %s level %d" % [t, g.q().id, g.S.level])
		return
	dd = false
	P.inp = Vector2.ZERO
	if P.hp < g.stat().hp * .55:
		P.potion()
	var T = null
	var tp := Vector3.ZERO
	var bd := 1e9
	var B = g.boss
	for f in g.targets():
		var d: float = f.global_position.distance_to(P.position) - (6. if f.is_in_group("seal") else 0.)
		if f.awake and d < bd and (d < 12 or B):
			bd = d
			T = f
	if B and B.phase == 3 and B.exposed <= 0:
		for q in B.graves:
			if q.visible:
				T = null
				tp = q.position
				break
	var dodge := false
	for d in g.fx.decals:
		if d.fn.is_valid() and d.T - d.t < .32:
			dodge = true
	if T:
		tp = T.global_position
	elif tp == Vector3.ZERO:
		var go: Array = g.goals()
		if go.is_empty():
			return
		else:
			tp = go[0]
	var v := Vector2(tp.x - P.position.x, tp.z - P.position.z)
	var d: float = v.length() - (T.r if T else 0.)
	var y := atan2(v.x, v.y)
	g.cam_yaw = y + side
	if T and dodge and P.dodge <= 0 and randf() < .5:
		P.inp = Vector2(1, -.3)
		P.roll()
		return
	var n: Dictionary = g.nearest()
	if not T and not n.is_empty() and n.label not in ["Greet", "Fish"] and (d < 2.6 or n.label == "Cleanse the grave"):
		n.go.call()
		return
	if d > (1.6 if T else .8):
		P.inp = Vector2(0, 1)
	if not T and g.q().kind == "arm" and g.S.gold < 80 and g.S.job == null: g.take_job("h1")
	if T and d < 2.4 and g.S.weapon < 0: P.attack(); return
	if T and d < 2.4:
		if P.cd[1] <= 0 and P.mana > 30:
			P.skill(1)
		elif P.cd[3] <= 0 and P.mana > 40 and B:
			P.skill(3)
		else:
			P.attack()
	var p2 := Vector2(P.position.x, P.position.z)
	if P.inp.y > .5 and p2.distance_to(lp) < .02 and P.move.is_empty():
		stuck += 1 / 60.
	else:
		stuck = maxf(0, stuck - .005)
	lp = p2
	if stuck > .5 or fmod(t, 45.) < .02:
		side = randf_range(1.0, 2.8) * (1 if randf() < .5 else -1)
		stuck = 0
		log_t = t + 1.2
	if side != 0 and t > log_t:
		side = 0
