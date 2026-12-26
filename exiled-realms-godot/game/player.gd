class_name Player extends CharacterBody3D
## Kael.
const MOVES := {
	"a1": {"an": "Heavy2", "from": .10, "sp": 1.45, "len": .80, "hit": [.28, .52], "co": .65, "reach": 2.8, "arc": 2.2, "step": 1.8},
	"a2": {"an": "Heavy1", "from": .42, "sp": 1.35, "len": .74, "hit": [.29, .42], "co": .8, "reach": 2.9, "arc": 1.5, "step": 1.6},
	"a3": {"an": "HeavySpin", "from": .48, "sp": 1.45, "len": 1.02, "hit": [.32, .60], "co": 1.0, "reach": 2.9, "arc": 3.4, "step": 2.2},
	"air": {"an": "HeavyJumpAttack", "from": 0., "sp": .9, "len": .55, "hit": [.18, .42], "co": 1.1, "reach": 2.8, "arc": 1.8, "step": 1.5, "st": 2},
	"heavy": {"an": "Heavy1", "from": 0., "sp": 1.25, "len": 1.32, "hit": [.64, .78], "co": 1.3, "reach": 3.3, "arc": 1.5, "step": 2.2, "st": 3},
	"split": {"an": "HeavyRelease", "from": 0., "sp": .82, "len": 1.25, "hit": [.48, .62], "co": 1.8, "reach": 6.4, "line": 1.5, "step": 1.0, "st": 4},
	"step": {"an": "HeavyUppercut", "from": .92, "sp": 1.25, "len": .60, "hit": [.12, .38], "co": 1.0, "reach": 2.5, "arc": 2.6, "step": 13.0},
	"ward": {"an": "Guarding", "from": 0., "sp": 1.0, "len": .55, "hit": [9., 9.], "step": 0.},
	"oath": {"an": "k_Spellcast_Raise", "from": 0., "sp": .62, "len": 1.75, "hit": [1.12, 1.26], "co": 2.5, "reach": 7.0, "arc": 9.0, "step": 0., "st": 6}}
const FIST := {
	"a1": {"an": "p_jab", "from": 0., "sp": 1.2, "len": .44, "hit": [.15, .30], "co": .75, "reach": 2.0, "arc": 1.6, "step": 1.5},
	"a2": {"an": "p_cross", "from": .08, "sp": 1.2, "len": .50, "hit": [.17, .32], "co": .95, "reach": 2.05, "arc": 1.5, "step": 1.6},
	"a3": {"an": "p_kick", "from": .10, "sp": 1.15, "len": .72, "hit": [.26, .44], "co": 1.35, "reach": 2.3, "arc": 1.3, "step": 1.6, "st": 1},
	"heavy": {"an": "p_over", "from": 0., "sp": 1.1, "len": .92, "hit": [.48, .66], "co": 1.8, "reach": 2.2, "arc": 1.4, "step": 2., "st": 2}}
## The same blows, thrown another way, so no two strings look alike.
const FIST2 := {
	"a1": {"an": "p_body", "from": 0., "sp": 1.2, "len": .48, "hit": [.18, .34], "co": .75, "reach": 2.0, "arc": 1.6, "step": 1.5},
	"a2": {"an": "p_hook", "from": .06, "sp": 1.2, "len": .50, "hit": [.18, .34], "co": .95, "reach": 2.0, "arc": 1.9, "step": 1.4}}
const STAFF := {
	"a1": {"an": "Slash1", "from": .30, "sp": 1.3, "len": .70, "hit": [.18, .40], "co": .75, "reach": 2.5, "arc": 2.0, "step": 1.6},
	"a2": {"an": "Slash2", "from": .25, "sp": 1.3, "len": .70, "hit": [.18, .40], "co": .85, "reach": 2.5, "arc": 2.0, "step": 1.5},
	"a3": {"an": "Slash3", "from": .25, "sp": 1.2, "len": .90, "hit": [.24, .50], "co": 1.15, "reach": 2.6, "arc": 2.2, "step": 1.9, "st": 1},
	"heavy": {"an": "k_2H_Melee_Attack_Chop", "from": 0., "sp": 1.1, "len": 1.2, "hit": [.55, .75], "co": 1.6, "reach": 2.7, "arc": 1.5, "step": 2., "st": 2}}
var a: Actor
var yaw := PI
var hp := 1.
var mana := 1.
var stam := 100.
var move := {}
var dodge := 0.
var dy := 0.
var inv := 0.
var cd := [0., 0., 0., 0.]
var pot := 0.
var buff := 0.
var res := 0
var ward_t := 0.
var lock = null
var quiet := 0.
var combo := 0
var combo_t := 0.
var buf := {}
var regen := []
var stun := 0.
var dead := 0.
var guard := 0.
var empower := false
var crouch := false
var air := false
var jy := 0.
var vy := 0.
var land := 0.
var vel := Vector3.ZERO
var speed := 0.
var sprint := 0.
var knock := Vector3.ZERO
var lunge := .6
var stepd := 0.
var held := 0.
var other := false
var turn := 0. # how fast he is turning
var pace := 0. # speed along the way he is going
var way := PI # the way he is going
var chain := 0 # hits in a row without being hit
var chain_t := 0.
var lean := 0.
var ward: MeshInstance3D
var streak: MeshStreak
var r := .42
var last_yaw := PI
var mounted: Mount
var grip: Marker3D
var wearing := ""
var inp := Vector2.ZERO # thumb stick: x right, y forward
func _ready():
	a = Actor.new("kael0")
	add_child(a)
	a.scale = Vector3.ONE * 1.075
	a.play("LightIdle")
	var cs := CollisionShape3D.new()
	cs.shape = CapsuleShape3D.new()
	cs.shape.radius = .42
	cs.shape.height = 1.8
	cs.position.y = 1.
	add_child(cs)
	collision_layer = 0
	collision_mask = 2
	motion_mode = MOTION_MODE_FLOATING
	ward = MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 1.5
	s.height = 3.
	ward.mesh = s
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial;render_mode unshaded,blend_add,fog_disabled,cull_disabled,depth_draw_never;instance uniform float a=0.;varying vec3 p;void vertex(){p=VERTEX;}void fragment(){vec3 n=normalize(p);if(n.z<.15||abs(n.y)>.75)discard;vec2 u=vec2(atan(n.x,n.z)*3.2,n.y*4.);vec2 g=abs(fract(vec2(u.x+step(.5,fract(u.y*.5))*.5,u.y))-.5);float l=smoothstep(.40,.5,max(g.x,g.y));float e=smoothstep(.40,.15,n.z)+smoothstep(.6,.75,abs(n.y));ALBEDO=vec3(1.5,.45,.15)*(l*.55+e*.9+.10+.10*sin(TIME*6.+u.y*9.))*a;}"
	ward.material_override = m
	ward.position.y = 1.
	ward.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ward.visible = false
	a.add_child(ward)
	streak = MeshStreak.new()
	streak.lifetime = 0
	grip = Marker3D.new()
	a.hold("haR", grip)
	streak.origin_node = grip
	streak.streak_bottom = Vector3(0, -.05, .55)
	streak.streak_top = Vector3(0, -.36, 1.60)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sm.disable_fog = true
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var g := GradientTexture1D.new()
	g.gradient = Gradient.new()
	g.gradient.colors = [Color(1.0, .50, .18, .75), Color(.5, .06, .02, 0)]
	sm.albedo_texture = g
	streak.custom_material = sm
	add_child(streak)
## Wear what has been earned: clothes, then mail, then plate; bare hands, a staff, then a blade.
func outfit():
	var w: int = Game.S.weapon
	var k := "%d/%d" % [Game.S.armour, w]
	if k == wearing:
		return
	wearing = k
	trail()
	var old := a
	old.remove_child(ward)
	a = Actor.new("kael%d" % Game.S.armour)
	add_child(a)
	a.scale = Vector3.ONE * 1.075
	a.rotation = old.rotation
	a.position = old.position
	a.add_child(ward)
	grip = Marker3D.new()
	a.hold("haR", grip)
	streak.origin_node = grip
	a.arm("" if w == -2 else "stick" if w == -1 else ["w0", "w1", "w2"][mini(w, 2)])
	old.queue_free()
	a.play(anim("HeavyIdle"), 0)
	if mounted:
		a.ap.stop()
func trail():
	var t: Array = Side.TRAILS[Game.S.trail]
	var g: Gradient = (streak.custom_material.albedo_texture as GradientTexture1D).gradient
	g.colors = [Color(Color(t[1]), .8), Color(Color(t[2]), 0)]
func anim(n: String) -> String:
	if Game.S.get("weapon", -2) >= 0:
		return n
	return {"HeavyIdle": "p_guard" if Game.S.get("weapon", -2) == -2 else "LightIdle", "HeavyWalking": "LightWalking", "HeavyRunning": "LightRunning", "HeavyStrafeL": "LightRunning", "HeavyStrafeR": "LightRunning", "HeavyStrafeLWalk": "LightWalking", "HeavyStrafeRWalk": "LightWalking", "HeavyFalling": "LightFalling"}.get(n, n)
func moves(n: String) -> Dictionary:
	var w: int = Game.S.get("weapon", -2)
	if w == -2 and FIST.has(n):
		return FIST2[n] if other and FIST2.has(n) else FIST[n]
	if w == -1 and STAFF.has(n):
		return STAFF[n]
	return MOVES[n]
func ride(m: Mount):
	if dead > 0 or air or Game.I.state != "play":
		return
	mounted = m
	m.ridden = true
	m.coming = false
	yaw = m.yaw
	crouch = false
	move = {}
	dodge = 0
	lock = null
	a.ap.stop()
	a.cur = "ride"
	Game.fx.play("dodge")
func unride():
	if mounted == null:
		return
	mounted.ridden = false
	mounted.position = position
	mounted.sp = 0
	mounted = null
	position += Vector3(cos(yaw), 0, -sin(yaw)) * 1.35
	a.play(anim("HeavyIdle"), .15)
	Game.fx.play("dodge")
func busy() -> bool:
	return not move.is_empty() or dodge > 0 or stun > 0 or dead > 0
func wish() -> float:
	return atan2(-inp.x, inp.y) + Game.I.cam_yaw
func aim(R: float) -> Dictionary:
	var b := {}
	var bs := 1e9
	var w := wish() if inp.length() > .3 else yaw
	for f in Game.I.targets():
		var v: Vector3 = f.global_position - position
		var d: float = Vector2(v.x, v.z).length() - f.r
		var y := atan2(v.x, v.z)
		var an := absf(angle_difference(w, y))
		if d > R or (an > 1.9 and lock != f):
			continue
		var s := d + an * 1.6 - (3. if lock == f else 0.) - (6. if f.is_in_group("seal") and d < 2.4 else 0.)
		if s < bs:
			bs = s
			b = {"f": f, "d": d, "yaw": y}
	return b
func go(n: String):
	if n == "a1":
		other = randf() < .45
	var m: Dictionary = moves(n)
	if n != "air":
		crouch = false
	move = {"n": n, "t": 0., "hit": [], "done": false}
	var q := aim(7. if m.has("line") else 5.)
	if not q.is_empty():
		yaw = q.yaw
	elif inp.length() > .3:
		yaw = wish()
	lunge = clampf((q.d - 1.5) / maxf(m.step * .3, .1), 0, 1) if not q.is_empty() else .6
	a.play(m.an, .10, m.sp, m.from, true)
	Game.fx.play("heavy" if n in ["heavy", "split", "a3"] else "swing")
	streak.emitting = false
func attack():
	if mounted:
		unride()
		return
	if dead > 0 or Game.I.state != "play":
		return
	if air and move.is_empty() and stun <= 0:
		go("air")
		return
	if busy():
		buf = {"n": "attack", "t": .32}
		return
	var n := combo if combo_t > 0 else 0
	go(["a1", "a2", "a3"][n])
	combo = (n + 1) % 3
func heavy():
	if mounted:
		unride()
		return
	if Game.I.state != "play" or (busy() and not (move.get("n") == "a1" and move.t < .2)) or air:
		return
	if stam < 25:
		return
	stam -= 25
	quiet = 1.2
	go("heavy")
func roll():
	if mounted:
		unride()
		return
	if dead > 0 or Game.I.state != "play" or dodge > 0 or stun > 0 or air:
		return
	if not move.is_empty() and move.t < moves(move.n).hit[1] and move.n != "ward":
		buf = {"n": "roll", "t": .3}
		return
	if stam < 22:
		return
	stam -= 22
	quiet = 1.2
	move = {}
	crouch = false
	dodge = .62
	inv = .34
	dy = wish() if inp.length() > .25 else yaw + PI
	if inp.length() > .25:
		yaw = dy
		a.play("Roll", .08, 1.32, .0, true)
	else:
		a.play("Retreat", .08, 1.5, 0, true)
	Game.fx.play("dodge")
	Game.fx.burst(position, 6, "#8a7a66", 2, .3, .16, .5, 1)
func jump():
	if mounted:
		unride()
		return
	if dead > 0 or Game.I.state != "play" or air or stun > 0:
		return
	if dodge > 0 or (not move.is_empty() and move.t < moves(move.n).hit[1]):
		buf = {"n": "jump", "t": .3}
		return
	if stam < 10:
		return
	stam -= 10
	quiet = .8
	move = {}
	crouch = false
	air = true
	vy = 6.9
	jy = 0.
	a.play("Jump", .06, 1.0, 0, true)
	Game.fx.play("dodge")
	Game.fx.burst(position, 6, "#8a7a66", 1.6, .3, .14, .5, 1)
func toggle_crouch():
	if mounted:
		unride()
		return
	if dead > 0 or Game.I.state != "play" or air or busy():
		return
	crouch = not crouch
	if crouch and not Game.I.cfg.get("tip"):
		Game.I.cfg.tip = true
		Game.I.save_cfg()
		Game.ui.say("Crouched. Enemies notice you much later, and a first hit from hiding is stronger.", 5)
func skill(i: int):
	if mounted:
		unride()
		return
	if dead > 0 or Game.I.state != "play" or air:
		return
	var s: Dictionary = Game.D.SKILLS[i]
	if not Game.opened(i):
		if Game.S.weapon >= 0:
			Game.ui.say("%s opens at level %d." % [s.name, Game.OPENS[i]], 2)
		return
	if busy():
		buf = {"n": "skill", "i": i, "t": .25}
		return
	if cd[i] > 0:
		return
	if mana < s.mana:
		Game.ui.say("Not enough mana.", 1.5)
		return
	mana -= s.mana
	cd[i] = s.cd * (1 - .03 * mini(5, Game.S.role)) / Game.boon("cool")
	go(s.id)
	match s.id:
		"ward":
			ward_t = 4.
			Game.fx.play("ward")
		"step":
			inv = .3
			guard = .6
			Game.fx.play("ember")
		"oath":
			inv = 1.1
			buff = 6.
			Game.ui.say("“" + Game.D.KAEL.line + "”", 2.4)
			Game.fx.play("ward")
func potion():
	if dead > 0 or Game.I.state != "play" or pot > 0:
		return
	if Game.S.pots.health_small < 1:
		Game.ui.say("No health potions left. Rowan and Mara sell them.", 2.2)
		return
	if hp >= Game.stat().hp:
		Game.ui.say("Your health is already full.", 1.4)
		return
	Game.S.pots.health_small -= 1
	pot = 25.
	regen.append({"t": 3., "hp": Game.stat().hp * .25 / 3 * Game.boon("pot")})
	Game.fx.play("pick")
	Game.fx.burst(position + Vector3.UP * .8, 16, "#ff7a6a", 1.2, 1.5, .09, .9, -1)
func toggle_lock():
	if lock:
		lock = null
		return
	var bs := 1e9
	for f in Game.I.targets():
		var v: Vector3 = f.global_position - position
		var d := v.length()
		var s := d + absf(angle_difference(Game.I.cam_yaw, atan2(v.x, v.z))) * 8
		if d < 28 and s < bs:
			bs = s
			lock = f
func strike(f, co: float, st: int):
	var mul := 1.
	var seal: bool = f.is_in_group("seal")
	var boss: bool = f.is_in_group("boss")
	var sneak: bool = not seal and not boss and not f.awake
	var crit: bool = f.exposed > 0 or sneak
	if crit:
		mul *= 1.6
	if sneak:
		mul *= 1.4 * Game.boon("first")
		Game.ui.say("Hit from hiding", 1.2)
	if boss and f.sealed():
		mul *= .2
	if res > 0 and co >= 1.3:
		mul *= 1 + .2 * res
		res = 0
	if empower:
		mul *= 1.08 if Game.S.weapon > 0 else 1.
		empower = false
	var n := 1 if seal else Game.damage(Game.stat().atk * randf_range(.94, 1.06), co, f.def, mul)
	if f is Foe:
		f.dealt[Game.ME] = f.dealt.get(Game.ME, 0) + mini(n, int(maxf(0, f.hp)))
	var far_: bool = Game.I.party.guest() # the host counts the health; here it is only a guess until he answers
	if far_:
		if f is Foe:
			Game.I.party.hit_.rpc_id(1, f.nid, n, st)
			f.hp = maxf(1, f.hp - n)
		else:
			Game.I.party.hit_boss.rpc_id(1, n, f.i if seal else -1)
	else:
		f.hp -= n
		if boss:
			f.dealt[Game.ME] = f.dealt.get(Game.ME, 0) + n
	if not seal:
		Game.ui.num(f.global_position + Vector3.UP * minf(f.h, 3), str(n), "#ffcf5a" if crit else "#8a94a5" if mul < .5 else "#ffffff")
	Game.I.stop = maxf(Game.I.stop, .085 if co >= 1 else .05)
	Game.I.shake(.10 + co * .08)
	Game.fx.play("crit" if crit else "hit")
	var v: Vector3 = (f.global_position - position) * .7
	Game.fx.burst(position + Vector3(v.x, minf(1.4, f.h * .5) + v.y, v.z), 14 if Game.S.weapon > -2 else 7, "#ffd27a" if crit else "#ff7a3a" if Game.S.weapon > -2 else "#cfc3ae", 5, 1, .09, .5)
	if Game.S.weapon > -2:
		Game.fx.flash(f.global_position + Vector3.UP * 1.3, 4)
	if f is Foe and f.a.flow:
		f.a.flow.blow(f.a.global_basis.inverse() * (f.global_position - position).normalized() * (5. + 4. * co))
	chain += 1
	if chain > int(Game.S.count.get("combo", 0)):
		Game.S.count.combo = chain
		if chain == 25:
			Deeds.check()
	chain_t = 5.
	f.on_hit(st)
	if f.hp <= 0 and not far_:
		f.die()
func hurt(n: float, from, big := false) -> bool:
	if dead > 0 or inv > 0 or Game.I.state != "play":
		return false
	n *= Game.D.DIFF[Game.S.diff][0] * (1. + .22 * int(Game.S.get("exile", 0)))
	if ward_t > 0 and from != null and absf(angle_difference(yaw, atan2(from.x - position.x, from.z - position.z))) < 1.35:
		res = mini(3, res + 1)
		empower = true
		Game.fx.play("block")
		Game.fx.burst(position + Vector3.UP * 1.2, 18, "#ffb05a", 4, .8, .09)
		Game.ui.num(position + Vector3.UP * 2.2, "Blocked", "#ffc47a")
		Game.I.shake(.12)
		return true
	var m := 1.
	if mounted: # his armour takes the blow, and he may stay on his feet
		var bar := Loot.sum("barding")
		m = 1. - bar / 100.
		if randf() * 100 >= bar:
			unride()
	if buff > 0:
		m *= .5
	if guard > 0:
		m *= .5
	var d := maxi(1, roundi(n * 100 / (100 + Game.stat().def) * m))
	hp -= d
	chain = 0
	inv = .45
	Game.ui.num(position + Vector3.UP * 2.1, str(d), "#ff7a6a")
	Game.ui.hurt = .9
	Game.fx.play("hurt")
	Words.struck()
	Game.I.shake(.5 if big else .28)
	if Game.I.cfg.buzz:
		Input.vibrate_handheld(40)
	if (big or move.is_empty()) and buff <= 0:
		stun = .55 if big else .28
		move = {}
		if from != null and a.flow:
			a.flow.blow(a.global_basis.inverse() * Vector3(position.x - from.x, 0, position.z - from.z).normalized() * (12. if big else 7.))
		a.play("Hurt1" if randf() < .5 else "Hurt2", .06, .9 if big else 1.6, 0, true)
		if from != null:
			knock = Vector3(position.x - from.x, 0, position.z - from.z).normalized() * (7. if big else 3.)
	if hp <= 0:
		hp = 0
		dead = .01
		move = {}
		lock = null
		crouch = false
		a.play("Die1", .1, 1, 0, true)
		Game.fx.play("die")
		Game.fx.sing("")
		Game.ui.toast("You have fallen", "The oath holds. You wake at the last safe place.", 4)
	return true
func tick(dt: float):
	var st := Game.stat()
	for i in 4:
		cd[i] = maxf(0, cd[i] - dt)
	pot = maxf(0, pot - dt)
	buff = maxf(0, buff - dt)
	inv = maxf(0, inv - dt)
	quiet = maxf(0, quiet - dt)
	combo_t = maxf(0, combo_t - dt)
	chain_t -= dt
	if chain_t <= 0:
		chain = 0
	guard = maxf(0, guard - dt)
	ward_t = maxf(0, ward_t - dt)
	if quiet <= 0:
		stam = minf(100, stam + 20 * dt * (1 + .03 * Game.S.role) * Game.boon("stam"))
	mana = minf(st.mana, mana + 2.4 * dt)
	for g in regen.duplicate():
		g.t -= dt
		hp = minf(st.hp, hp + g.get("hp", 0.) * dt)
		mana = minf(st.mana, mana + g.get("mp", 0.) * dt)
		if g.t <= 0:
			regen.erase(g)
	if dead > 0:
		dead += dt
		if Game.I.party.hold_down(dead):
			return
		if dead > 3.6:
			Game.I.respawn()
		return
	if held > 0:
		held += dt
		if held > .32:
			held = 0
			heavy()
	if lock and (not is_instance_valid(lock) or lock.hp <= 0 or lock.global_position.distance_to(position) > 32):
		lock = null
	if not buf.is_empty():
		buf.t -= dt
		if buf.t <= 0:
			buf = {}
		elif not busy():
			var b := buf
			buf = {}
			if b.n == "skill":
				skill(b.i)
			else:
				call(b.n)
	var v := Vector3.ZERO
	var mag := minf(1, inp.length())
	if mag < .1:
		mag = 0
	if stun > 0:
		stun -= dt
		v = knock * maxf(stun, 0) * 2
		speed = 0
	elif dodge > 0:
		dodge -= dt
		v = Vector3(sin(dy), 0, cos(dy)) * 9.6 * smoothstep(.05, .75, dodge / .62)
		speed = 0
	elif not move.is_empty():
		var m: Dictionary = moves(move.n)
		move.t += dt
		var t: float = move.t
		speed = 0
		if t > maxf(0, m.hit[0] - .12) and t < m.hit[1] and m.step > 0:
			var u: float = (t - maxf(0, m.hit[0] - .12)) / (m.hit[1] - maxf(0, m.hit[0] - .12))
			v = Vector3(sin(yaw), 0, cos(yaw)) * m.step * (1. if move.n == "step" else lunge / .25 * sin(PI * u) * 1.5) # ease in and out of the step
			if move.n == "step":
				Game.fx.burst(position + Vector3.UP * .8, 3, "#ff7a3a", 1.5, .5, .1, .5, 0)
		if t < m.hit[0] and lock:
			face(atan2(lock.global_position.x - position.x, lock.global_position.z - position.z), 14., dt)
		streak.emitting = t > m.hit[0] - .10 and t < m.hit[1] + .04 and Game.S.weapon > -2 # bare hands leave no trail
		if t >= m.hit[0] and t <= m.hit[1] + .02:
			for f in Game.I.targets():
				if f in move.hit:
					continue
				var q: Vector3 = f.global_position - position
				var d: float = Vector2(q.x, q.z).length() - f.r
				var an := absf(angle_difference(yaw, atan2(q.x, q.z)))
				if Fx.inside(2, position.x, position.z, m.reach, yaw, m.line / m.reach, f.global_position, f.r + .5) if m.has("line") else (d < m.reach and (an < m.arc / 2 + .35 or d < .5)):
					move.hit.append(f)
					strike(f, m.co, m.get("st", 0))
		if not move.done and t >= m.hit[0]:
			move.done = true
			var fw := Vector3(sin(yaw), 0, cos(yaw))
			match move.n:
				"heavy":
					Game.fx.play("slam")
					Game.I.shake(.25)
					Game.fx.burst(position + fw * 2, 20, "#ff9a4a", 4, .8, .1)
				"split":
					Game.fx.play("slam")
					Game.fx.play("ember")
					Game.I.shake(.5)
					for i in range(1, 8):
						Game.fx.burst(position + fw * i * .85, 9, "#ff6a2a", 2.4, 2.2, .16, .8, 5)
					Game.fx.warn(2, position.x, position.z, 6.4, yaw, .01, .12, Callable(), "#ff8a3a")
					Game.fx.flash(position + fw * 3 + Vector3.UP, 12)
				"oath":
					Game.fx.play("slam")
					Game.fx.play("ember")
					Game.I.shake(.6)
					Game.fx.burst(position + Vector3.UP * .4, 50, "#ff7a2a", 9, .2, .3, .9, 1)
					Game.fx.warn(0, position.x, position.z, 7, 0, .01, 1, Callable(), "#ff8a3a")
					Game.fx.flash(position + Vector3.UP * 1.5, 16)
		if t >= m.len or (t > m.hit[1] + .10 and buf.get("n") == "attack" and move.n in ["a1", "a2", "a3"]):
			move = {}
			combo_t = .6
			streak.emitting = false
	else:
		var run := (11.5 if mounted else 2.2 if crouch else 3.2 if ward_t > 0 else 5.6) * (Game.boon("ride") if mounted else Game.boon("run")) * (1. - .55 * clampf(Game.wet(position.x, position.z) / .7, 0, 1))
		var w := wish()
		sprint = clampf(sprint + dt * (.9 if mag > .85 and not lock and not mounted and not crouch and ward_t <= 0 and Game.ui.calm < .9 else -3.), 0., 1.8)
		run *= 1. + .32 * clampf(sprint - .8, 0., 1.) # a long run gets faster
		var dir := 0.
		if mounted:
			if mag > 0:
				yaw += angle_difference(yaw, w) * minf(1, dt * 4.5)
				v = Vector3(sin(w), 0, cos(w)) * run * mag
			vel = vel.lerp(v, 1 - exp(-2.6 * (.35 if air else 1.) * dt))
			v = Vector3(sin(yaw), 0, cos(yaw)) * vel.length() # a horse can only go where it is looking
			vel = v
			speed = v.length()
		else:
			# weight: he gathers speed, leans into it, bends round corners, and needs a step to stop
			pace = Vector2(vel.x, vel.z).length()
			if pace > .2:
				way = atan2(vel.x, vel.z)
			var want := run * mag
			if mag > 0:
				var off := angle_difference(way, w)
				if pace < .9:
					way = w
				elif absf(off) > 2.2 and pace > 2.: # turning right round: brake first
					want = 0.
				else:
					way += clampf(off, -1., 1.) * minf(1, dt * lerpf(22., 9., clampf(pace / 6., 0, 1)))
					want *= 1. - .35 * clampf(absf(off) - .5, 0, 1)
			var acc := (19. if want > pace else 26. if mag > 0 else 21.) * (.3 if air else 1.)
			pace = move_toward(pace, want, acc * dt * (1. if absf(want - pace) > .5 else .6))
			v = Vector3(sin(way), 0, cos(way)) * pace
			if a.flow:
				a.flow.pitch = lerpf(a.flow.pitch, clampf((pace - vel.length()) / dt * .010, -.16, .16) + .05 * smoothstep(3., 6., pace), minf(1, dt * 7))
			vel = v
			speed = pace
			if lock:
				face(atan2(lock.global_position.x - position.x, lock.global_position.z - position.z), 13., dt)
				dir = angle_difference(yaw, way) if pace > .3 else 0.
			elif mag > 0:
				face(w, 15., dt)
		if speed < .06:
			speed = 0
		if not air and land <= 0:
			gait(dir)
	if air:
		vy -= 19 * dt
		jy += vy * dt
		if move.is_empty() and vy < 1.5:
			a.play(anim("HeavyFalling"), .2)
		if jy <= 0:
			jy = 0
			air = false
			land = .12 if speed > 2 else .22
			Game.fx.play("step")
			Game.fx.burst(position, 8, "#8a7a66", 1.8, .3, .15, .5, 1)
			if move.is_empty() and land > .15:
				a.play("LandHard", .05, 2.4, .10, true)
	elif land > 0:
		land -= dt
	if dodge > 0 or not move.is_empty() or stun > 0:
		vel = v * (.8 if dodge > 0 else .5)
	if a.flow:
		var want_look := Vector2.ZERO
		if lock and is_instance_valid(lock):
			want_look.x = clampf(angle_difference(yaw, atan2(lock.global_position.x - position.x, lock.global_position.z - position.z)), -.9, .9)
		elif speed > .5:
			want_look.x = clampf(angle_difference(yaw, wish()), -.8, .8) if inp.length() > .3 else 0.
		a.flow.look = a.flow.look.lerp(want_look, minf(1, dt * 6))
		if not move.is_empty() or dodge > 0 or stun > 0 or mounted:
			a.flow.pitch = lerpf(a.flow.pitch, 0, minf(1, dt * 9))
			a.flow.twist = lerpf(a.flow.twist, 0, minf(1, dt * 9))
	var tr := angle_difference(last_yaw, yaw) / dt
	last_yaw = yaw
	lean = lerpf(lean, clampf(-tr * .03, -.14, .14) * smoothstep(2.5, 5., speed), minf(1, dt * 7))
	velocity = v
	var y0 := position.y
	position.y = Game.H(position.x, position.z)
	move_and_slide()
	Game.I.bound(self)
	var gy := Game.H(position.x, position.z)
	position.y = lerpf(y0 - (a.position.y if false else 0.), gy, minf(1, dt * 16))
	a.position.y = jy + (.66 + mounted.a.position.y if mounted else 0.)
	a.rotation = Vector3(0, yaw, lean)
	if speed > .5 and not air and move.is_empty() and not mounted:
		stepd += speed * dt
		if stepd > (1.0 if crouch else .8 + speed * .17):
			stepd = 0
			if not crouch:
				Game.fx.play("step")
	var wa: float = ward.get_meta("a", 0.)
	wa = lerpf(wa, 1. if ward_t > 0 else 0., minf(1, dt * 10))
	ward.set_meta("a", wa)
	ward.set_instance_shader_parameter("a", wa)
	ward.visible = wa > .02
	if buff > 0 and randf() < .3:
		Game.fx.burst(position + Vector3.UP * .4, 3, "#ff7a2a", .8, 2, .10, .8, -2)
func gait(dir: float):
	if mounted:
		var b := .06 * sin(mounted.ph * 2) * clampf(speed / 6, 0, 1)
		a.pose({"hips": [0, 0, 0], "chest": [.10 + .14 * clampf(speed / 11, 0, 1) + b, 0, 0], "head": [-.08 - b, 0, 0], "thL": [-1.05, 0, .62], "thR": [-1.05, 0, -.62], "shL": [1.05, 0, -.10], "shR": [1.05, 0, .10], "ftL": [.1, 0, 0], "ftR": [.1, 0, 0], "uaL": [-.55 - b, 0, -.10], "uaR": [-.55 - b, 0, .10], "faL": [-.45, 0, 0], "faR": [-.45, 0, 0]}, .35)
		return
	var back := absf(dir) > 1.75
	var side := angle_difference(PI, dir) if back else dir # which way the legs point under a chest that faces the enemy
	a.flow.twist = lerp_angle(a.flow.twist, clampf(side, -1.2, 1.2) if speed > .4 else 0., .22)
	var sg := -1. if back else 1.
	if crouch:
		a.play("CrouchIdle" if speed < .25 else "r_sneak", .22, 1. if speed < .25 else sg * speed / 1.0)
	elif speed < .3:
		var hot: bool = Game.ui.calm > .6
		a.play(anim("HeavyIdle") if hot else "h_stand" if Game.S.get("weapon", -2) >= 0 else "w_stand", .28)
	elif speed < 2.5:
		a.play(anim("HeavyWalking"), .22, sg * speed / 1.45)
	else:
		var n := anim("HeavyRunning")
		a.play(n, .20, sg * speed / (4.2 if n[0] == "L" else 5.6))
## Turn like a body does: quick to start, no overshoot, no snap.
func face(to: float, w: float, dt: float):
	var d := angle_difference(yaw, to)
	turn += (d * w * w - turn * 2. * w) * dt
	turn = clampf(turn, -15., 15.)
	yaw += turn * dt
