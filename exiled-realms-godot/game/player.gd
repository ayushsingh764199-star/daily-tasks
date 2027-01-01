class_name Player extends CharacterBody3D
## The hero this phone plays: Kael, or one of the other seven.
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
var tonic := 0. # every blow hurts a little less
var clean := 0. # green water does nothing
var buff := 0.
var res := 0
var hero := "kael"
var size_ := 1.075
var absorb := 0. # damage a shield can still take
var absorb_t := 0.
var veil := 0 # Draven's Veil, Ragnar's Impact, Ravenna's Essence
var last_skill := ""
var still := 0.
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
var push_ := 0.
var ward: MeshInstance3D
var streak: MeshStreak
var r := .42
var last_yaw := PI
var mounted: Mount
var grip: Marker3D
var wearing := ""
var floor_ := 0. # how high the thing is that he stands on
var climb := {} # {"m": "up" / "over", ...} while he is on a wall
var swim := false
var under := 0. # how far below the surface he is, in metres
var dive := 0. # how deep he wants to be
var breath := 1.
var flat := 0. # 0 upright in the water, 1 lying along it
var tilt := 0.
const SAFE := 2.2 # a fall this high does no harm
const CLIMB := 5. # as high as he can climb without standing on something
var catch := false # the jump button was pressed at a wall: only then does he climb
var told := 0
var peak := 0. # the highest his feet have been since they left the ground
var rest_t := 0. # a breath between two jumps
var back_: Node3D # the blade, when it is on his back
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
	m.shader.code = "shader_type spatial;render_mode unshaded,blend_add,fog_disabled,cull_disabled,depth_draw_never;instance uniform float a=0.;instance uniform vec3 co=vec3(1.5,.45,.15);varying vec3 p;void vertex(){p=VERTEX;}void fragment(){vec3 n=normalize(p);if(n.z<.15||abs(n.y)>.75)discard;vec2 u=vec2(atan(n.x,n.z)*3.2,n.y*4.);vec2 g=abs(fract(vec2(u.x+step(.5,fract(u.y*.5))*.5,u.y))-.5);float l=smoothstep(.40,.5,max(g.x,g.y));float e=smoothstep(.40,.15,n.z)+smoothstep(.6,.75,abs(n.y));ALBEDO=co*(l*.55+e*.9+.10+.10*sin(TIME*6.+u.y*9.))*a;}"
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
	hero = Heroes.mine()
	size_ = Heroes.size(hero)
	var k := "%s/%d/%d/%d" % [hero, Game.S.armour if hero == "kael" else 0, w, Gear.pack()]
	if k == wearing:
		return
	wearing = k
	trail()
	var old := a
	old.remove_child(ward)
	a = Actor.new(Heroes.model(hero, int(Game.S.armour)))
	add_child(a)
	a.scale = Vector3.ONE * size_
	a.rotation = old.rotation
	a.position = old.position
	a.add_child(ward)
	grip = Marker3D.new()
	a.hold("haR", grip)
	streak.origin_node = grip
	Heroes.arm(a, hero, w)
	Gear.paint(a, Gear.pack(), int(Game.S.get("dye", 0)))
	back_ = null
	veil = 0
	absorb = 0.
	var L: Array = {"draven": [.12, .62], "seraphina": [.70, 1.35], "celestia": [.05, .75]}.get(hero, [.55, 1.60]) # which part of the weapon leaves a trail
	streak.streak_bottom = Vector3(0, -.05, .55) if hero == "kael" else Vector3(0, -.28, .96) * L[0]
	streak.streak_top = Vector3(0, -.36, 1.60) if hero == "kael" else Vector3(0, -.28, .96) * L[1]
	var wc := Color(Heroes.ALL[hero].c)
	ward.set_instance_shader_parameter("co", Vector3(wc.r, wc.g, wc.b) * 1.5 if hero != "kael" else Vector3(1.5, .45, .15))
	old.queue_free()
	a.play(anim("HeavyIdle"), 0)
	if mounted:
		a.ap.stop()
func trail():
	var t: Array = Side.TRAILS[Game.S.trail]
	var g: Gradient = (streak.custom_material.albedo_texture as GradientTexture1D).gradient
	g.colors = [Color(Color(t[1]), .8), Color(Color(t[2]), 0)]
	if hero != "kael" and int(Game.S.trail) == 0:
		g.colors = [Color(Color(Heroes.ALL[hero].c), .8), Color(Color(Heroes.ALL[hero].c).darkened(.6), 0)]
func anim(n: String) -> String:
	if hero != "kael":
		return Heroes.anim(hero, n)
	if Game.S.get("weapon", -2) >= 0:
		return n
	return {"HeavyIdle": "p_guard" if Game.S.get("weapon", -2) == -2 else "LightIdle", "HeavyWalking": "LightWalking", "HeavyRunning": "LightRunning", "HeavyStrafeL": "LightRunning", "HeavyStrafeR": "LightRunning", "HeavyStrafeLWalk": "LightWalking", "HeavyStrafeRWalk": "LightWalking", "HeavyFalling": "LightFalling"}.get(n, n)
func moves(n: String) -> Dictionary:
	if hero != "kael":
		return Heroes.moves(hero, n)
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
	var far := 7. if m.has("line") else 5.
	if hero != "kael":
		far = m.shot[0] + 1. if m.has("shot") else maxf(5., m.reach) if m.has("reach") else 14.
	var q := aim(far)
	if not q.is_empty():
		yaw = q.yaw
	elif inp.length() > .3:
		yaw = wish()
	lunge = clampf((q.d - 1.5) / maxf(m.step * .3, .1), 0, 1) if not q.is_empty() else .6
	a.play(m.an, .10, m.sp, m.from, true)
	Game.fx.play("heavy" if n in ["heavy", "split", "a3"] else "swing")
	streak.emitting = false
	if hero != "kael":
		Heroes.start(self, hero, n)
func attack():
	if mounted:
		unride()
		return
	if dead > 0 or Game.I.state != "play" or swim or climb.size():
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
	if Game.I.state != "play" or swim or climb.size() or (busy() and not (move.get("n") == "a1" and move.t < .2)) or air:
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
	if climb.get("m") == "up": # let go
		drop_off()
		return
	if dead > 0 or Game.I.state != "play" or dodge > 0 or stun > 0 or air or swim or climb.size():
		return
	if not move.is_empty() and move.t < moves(move.n).hit[1] and move.n != "ward":
		buf = {"n": "roll", "t": .3}
		return
	if stam < Tree_.dodge(self):
		return
	stam -= Tree_.dodge(self)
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
	if dead > 0 or Game.I.state != "play" or stun > 0:
		return
	if swim: # up
		dive = 0. if dive < 2.2 else dive - 1.8
		if under < .3:
			reach(true) # out of the water, on to a jetty or a bank
		return
	if climb.get("m") == "up": # push off
		var w := yaw + PI
		drop_off()
		vy = 5.
		vel = Vector3(sin(w), 0, cos(w)) * 4.
		yaw = w
		return
	if climb.size():
		return
	if air: # pressed again in the air, at a wall
		catch = ahead()
		if catch and vy < 3.2:
			reach()
		return
	if rest_t > 0:
		return
	if dodge > 0 or (not move.is_empty() and move.t < moves(move.n).hit[1]):
		buf = {"n": "jump", "t": .3}
		return
	if stam < 16:
		return
	stam -= 16
	quiet = .8
	catch = ahead()
	move = {}
	crouch = false
	air = true
	vy = 6.9
	jy = floor_
	peak = position.y + jy
	a.play("Jump", .06, 1.0, 0, true)
	Game.fx.play("dodge")
	Game.fx.burst(position, 6, "#8a7a66", 1.6, .3, .14, .5, 1)
func toggle_crouch():
	if mounted:
		unride()
		return
	if swim: # down
		dive = minf(dive + 1.8, 9.)
		return
	if dead > 0 or Game.I.state != "play" or air or busy() or climb.size():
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
	if Game.I.deep is Stair and not Game.I.deep.allows("skill"):
		Game.ui.say("No special attacks on this step.", 2.2)
		return
	if dead > 0 or Game.I.state != "play" or air or swim or climb.size():
		return
	var s: Dictionary = Heroes.skills()[i]
	if not Game.opened(i):
		if Game.S.weapon >= 0:
			Game.ui.say("%s opens at level %d." % [s.name, Game.OPENS[i]], 2)
		return
	if busy():
		buf = {"n": "skill", "i": i, "t": .25}
		return
	if cd[i] > 0:
		return
	var cost: float = Gear.cost(self, s) * (.75 if hero == "azrael" and last_skill not in ["", s.id] else 1.)
	if mana < cost:
		Game.ui.say("Not enough mana.", 1.5)
		return
	mana -= cost
	last_skill = s.id
	cd[i] = s.cd * Tree_.cool(self, s.id) / Game.boon("cool")
	go(s.id)
	Gear.cast(self, s, cost)
	if i == 3 and hero != "kael":
		Game.I.voice(null, Heroes.name_(), Heroes.ALL[hero].line, false)
	match s.id:
		"ward":
			ward_t = 4.5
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
	if Game.I.deep is Stair and not Game.I.deep.allows("potion"):
		Game.ui.say("The flask is empty on this step.", 2.2)
		return
	var big: bool = Game.S.pots.health_large > 0 and (hp < Game.stat().hp * .5 or Game.S.pots.health_small < 1)
	if Game.S.pots.health_small < 1 and not big:
		Game.ui.say("No health potions left. Rowan and Mara sell them.", 2.2)
		return
	if hp >= Game.stat().hp:
		Game.ui.say("Your health is already full.", 1.4)
		return
	Game.S.pots["health_large" if big else "health_small"] -= 1
	pot = 30. if big else 25.
	regen.append({"t": 4., "hp": Game.stat().hp * .45 / 4 * Game.boon("pot")} if big else {"t": 3., "hp": Game.stat().hp * .25 / 3 * Game.boon("pot")})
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
	if hero != "kael":
		mul *= edge(f, co, crit)
	if Heroes.has(f, "mark"):
		mul *= 1.25
	if hero == "ragnar" and move.get("n") == "a3" and Gear.w(0):
		st += 1
	var n_: String = Heroes.src if Heroes.src != "" else str(move.get("n", ""))
	if not Gear.busy:
		mul *= Gear.blow(self, f, n_, co, crit)
	if res > 0 and co >= 1.3:
		mul *= 1 + .2 * res
		res = 0
	if empower:
		mul *= 1.08 if Game.S.weapon > 0 else 1.
		empower = false
	if f is Aurevon and crit: # the player matters most
		mul *= 1.25
	var n := (3 if Aurevon.KNOWS[f.kind] == hero else 2) if f is Aurevon.Ghost else 1 if seal else Game.damage(Game.stat().atk * randf_range(.94, 1.06), co, f.def, mul)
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
	Game.fx.wound(f, (f.global_position - position).normalized(), co)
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
	if hero == "lyra" or Heroes.has(f, "mark"):
		if Heroes.has(f, "mark") and hero == "lyra" and Gear.w(3):
			st += 1
	f.on_hit(st)
	if f.hp <= 0 and not far_:
		Gear.slain(self, f)
		f.die()
	else:
		Gear.struck(self, f, n_, co, crit)
func essence() -> int: # Ravenna holds one more with her own blade
	return 11 if Gear.w(0) else 10
func moves_(n: String) -> Dictionary:
	return (MOVES if hero == "kael" else Heroes.MOVES[hero]).get(n, {})
## What the other seven bring to a blow.
func edge(f, co: float, crit: bool) -> float:
	var k := 1.
	match hero:
		"draven":
			var v: Vector3 = position - f.global_position
			if move.get("n") in ["slip", "bind", "hunt", "heavy"] and veil > 0:
				k = 1. + .14 * veil
				if move.get("n") != "hunt":
					veil = 0
			elif crit or ("yaw" in f and absf(angle_difference(f.yaw, atan2(v.x, v.z))) > 1.9):
				veil = mini(3, veil + 1)
		"ragnar":
			if move.get("n") in ["heavy", "ring"] and veil >= 3:
				k = 1.3
				veil = 0
				Gear.spent(self, true)
			elif co > .1:
				veil = mini(3, veil + 1)
		"seraphina":
			Heroes.chill(self, f)
		"ravenna":
			veil = mini(essence(), veil + 1)
	return k
func hurt(n: float, from, big := false) -> bool:
	if dead > 0 or inv > 0 or Game.I.state != "play":
		return false
	n *= Game.D.DIFF[Game.S.diff][0] * (1. + .12 * int(Game.S.get("exile", 0)))
	if ward_t > 0 and from != null and absf(angle_difference(yaw, atan2(from.x - position.x, from.z - position.z))) < 1.35:
		res = mini(3, res + 1)
		empower = true
		Gear.blocked(self, from)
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
	if tonic > 0:
		m *= .95
	if hero == "kael" and Gear.set4():
		m *= .92
	var d := maxi(1, roundi(n * 100 / (100 + Game.GUARD * Game.stat().def) * m))
	if absorb > 0:
		var s := minf(absorb, d)
		absorb -= s
		d -= int(s)
		if d <= 0:
			inv = .3
			Game.fx.play("block")
			Game.ui.num(position + Vector3.UP * 2.2, "Shield", "#ffe6a0")
			return true
	if d >= hp and Tree_.stand(self):
		return true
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
		if climb.get("m") == "up":
			drop_off()
		if from != null and a.flow:
			a.flow.blow(a.global_basis.inverse() * Vector3(position.x - from.x, 0, position.z - from.z).normalized() * (12. if big else 7.))
		a.play("Hurt1" if randf() < .5 else "Hurt2", .06, .9 if big else 1.6, 0, true)
		if from != null:
			knock = Vector3(position.x - from.x, 0, position.z - from.z).normalized() * (7. if big else 3.)
	Game.fx.bleed(position + Vector3.UP * (jy + 1.2), Vector3.ZERO if from == null else (position - from).normalized(), 1. if hp <= 0 else .6 if big else .35, "red", jy)
	if hp <= 0:
		perish("You have fallen", "The oath holds. You wake at the last waystone you touched.")
	return true
func tick(dt: float):
	var st := Game.stat()
	for i in 4:
		cd[i] = maxf(0, cd[i] - dt)
	pot = maxf(0, pot - dt)
	tonic = maxf(0, tonic - dt)
	clean = maxf(0, clean - dt)
	buff = maxf(0, buff - dt)
	inv = maxf(0, inv - dt)
	quiet = maxf(0, quiet - dt)
	rest_t = maxf(0, rest_t - dt)
	combo_t = maxf(0, combo_t - dt)
	chain_t -= dt
	if chain_t <= 0:
		chain = 0
	guard = maxf(0, guard - dt)
	ward_t = maxf(0, ward_t - dt)
	absorb_t -= dt
	if absorb_t <= 0:
		absorb = 0.
	if hero == "lyra": # standing still, she reads the ground
		still = still + dt if speed < .1 and Game.ui.calm < .5 else 0.
		if still > 1.2:
			Game.I.way_t = maxf(Game.I.way_t, 1.)
	if quiet <= 0:
		stam = minf(100, stam + 20 * dt * (1 + .03 * Tree_.r("role")) * Game.boon("stam"))
	mana = minf(st.mana, mana + 2.4 * dt * (1. + Gear.sum("flow") / 100.))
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
	if climb.size():
		on_wall(dt)
		return
	if swim:
		in_water(dt)
		return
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
		if Game.I.stop <= 0: # the arm gathers, falls fast, and settles slowly; the blow still lands at the same moment
			var u0: float = t / maxf(.05, m.hit[0])
			a.ap.speed_scale = m.sp * (.72 if u0 < .5 else 1.28 if u0 < 1. else 1.08 if t < m.hit[1] else .84)
		if t > maxf(0, m.hit[0] - .12) and t < m.hit[1] and m.step != 0:
			var u: float = (t - maxf(0, m.hit[0] - .12)) / (m.hit[1] - maxf(0, m.hit[0] - .12))
			v = Vector3(sin(yaw), 0, cos(yaw)) * m.step * (1. if move.n in ["step", "slip", "icestep", "wildstep", "feint"] else lunge / .25 * sin(PI * u) * 1.5) # ease in and out of the step
			if move.n == "step":
				Game.fx.burst(position + Vector3.UP * .8, 3, "#ff7a3a", 1.5, .5, .1, .5, 0)
		if t < m.hit[0] and lock:
			face(atan2(lock.global_position.x - position.x, lock.global_position.z - position.z), 14., dt)
		streak.emitting = t > m.hit[0] - .10 and t < m.hit[1] + .04 and Game.S.weapon > -2 and m.has("reach") and hero in ["kael", "draven", "seraphina", "celestia"] # bare hands leave no trail
		if t >= m.hit[0] and t <= m.hit[1] + .02 and m.has("reach"):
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
			if hero != "kael":
				Heroes.beat(self, hero, move.n)
			match move.n if hero == "kael" else "":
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
		var run: float = (11.5 if mounted else 2.2 if crouch else 3.2 if ward_t > 0 else 5.6) * (Game.boon("ride") if mounted else Game.boon("run") * Heroes.ALL[hero].run * (1.03 if hero == "draven" and Gear.w(0) else 1.)) * (1. - .55 * clampf(Game.wet(position.x, position.z) / .7, 0, 1))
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
			var want: float = run * mag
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
				push_ = lerpf(push_, clampf((pace - vel.length()) / dt * .006, -.10, .10), minf(1, dt * 5))
				a.flow.pitch = lerpf(a.flow.pitch, push_ + .07 * smoothstep(3., 6., pace), minf(1, dt * 5))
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
		peak = maxf(peak, position.y + jy)
		if catch and vy < 3.2 and move.is_empty() and reach():
			return
		floor_ = Walls.floor_(position, jy)
		if jy <= floor_ and vy <= 0:
			var hard := vy < -11.
			jy = floor_
			air = false
			catch = false
			rest_t = .22
			land = .12 if speed > 2 and not hard else .34 if hard else .22
			Game.fx.play("heavy" if hard else "step")
			Game.fx.burst(position + Vector3.UP * jy, 16 if hard else 8, "#8a7a66", 2.4 if hard else 1.8, .3, .15, .5, 1)
			if hard:
				Game.I.shake(.25)
			if move.is_empty() and land > .15:
				a.play("LandHard", .05, 2.0 if hard else 2.4, .10, true)
			fell(peak - position.y - jy)
			if dead > 0:
				a.position = Vector3(0, jy, 0)
				return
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
	lean = lerpf(lean, clampf(-tr * .012, -.05, .05) * smoothstep(2.5, 5., speed), minf(1, dt * 7))
	var y0 := position.y
	travel(v, dt)
	if air: # the ground may drop away or rise under him; he does not
		jy -= position.y - y0
	if not air and not mounted:
		floor_ = Walls.floor_(position, jy)
		var off_ := speed > 1. and jy < .1 and Game.H(position.x, position.z) - Game.H(position.x + v.normalized().x * 1.2, position.z + v.normalized().z * 1.2) > 1.7 # the land falls away like a cliff
		if floor_ < jy - .4 or off_: # he walked, rolled or was thrown off the edge
			air = true
			vy = 0.
			peak = position.y + jy
			catch = false
		else:
			jy = lerpf(jy, floor_, minf(1, dt * 18))
	if not mounted and not air and Game.wet(position.x, position.z) > 1.2 and jy < .3:
		splash()
	a.position = Vector3(0, jy + (.66 + mounted.a.position.y if mounted else 0.), 0)
	a.rotation = Vector3(0, yaw, lean)
	if speed > .5 and not air and move.is_empty() and not mounted:
		stepd += speed * dt
		if stepd > (1.0 if crouch else .8 + speed * .17):
			stepd = 0
			if not crouch:
				Game.fx.play("step")
	var wa: float = ward.get_meta("a", 0.)
	wa = lerpf(wa, 1. if ward_t > 0 else .55 if absorb > 0 else 0., minf(1, dt * 10))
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
## Walk, in short steps, so that no speed can carry him through a wall.
func travel(v: Vector3, dt: float):
	var y0 := position.y
	var n := clampi(ceili(v.length() * dt / .15), 1, 12)
	var any := Vector3.ZERO
	var fe := jy + (.75 if swim and under < .3 else 0.) # a swimmer slides over low things
	for i in n:
		var o := position
		position += v * dt / n
		position = Walls.push(position, .40 if not mounted else .6, fe)
		if Walls.hit != Vector3.ZERO:
			any = Walls.hit
		if fe > .3 and Walls.top(position.x, position.z) > fe + Walls.STEP and Walls.top(o.x, o.z) <= fe + Walls.STEP: # up on a roof: chimneys, walls and higher roofs
			any = (o - position).normalized()
			position = Vector3(o.x, position.y, o.z)
	Game.I.bound(self)
	Walls.hit = any
	position.y = lerpf(y0, Game.H(position.x, position.z), minf(1, dt * 16))
## Back on his feet, wherever he was.
func settle():
	climb = {}
	swim = false
	under = 0
	dive = 0
	breath = 1
	flat = 0
	tilt = 0
	floor_ = 0
	sheathe(false)
	a.rotation = Vector3(0, yaw, 0)
## The blade goes on his back when he needs both hands.
func sheathe(on: bool):
	if a.gear.size():
		if on and back_ == null:
			back_ = Node3D.new()
			a.add_child(back_)
		elif not on and back_:
			if is_instance_valid(back_):
				back_.queue_free()
			back_ = null
		for g in a.gear:
			g.visible = back_ == null
		return
	if a.armed == null:
		return
	if on and back_ == null:
		var k: Node3D = a.armed.get_child(0).duplicate()
		k.position = Vector3(-.16, .30, -.17)
		k.rotation = Vector3(PI / 2 + .1, 0, .42)
		back_ = a.hold("chest", k)
	elif not on and back_:
		if is_instance_valid(back_):
			back_.queue_free()
		back_ = null
	a.armed.visible = back_ == null
func big_fight() -> bool:
	return Game.I.boss != null or Game.I.mini != null or Game.I.deep != null
## Is there something to catch right in front of him?
func ahead() -> bool:
	if Game.I.home:
		return false
	var w := wish() if inp.length() > .3 else yaw
	var L := Walls.ledge(position, Vector3(sin(w), 0, cos(w)), jy, 1.15)
	return not L.is_empty() and L.gain >= .5 and not Walls.thin(position, Vector3(sin(w), 0, cos(w)), L)
func too_high():
	catch = false
	if Time.get_ticks_msec() > told:
		told = Time.get_ticks_msec() + 2500
		Game.ui.say("Too high. %s can climb about %d metres." % [Heroes.name_(), int(CLIMB)], 2.2)
## He hits the ground. A jump is safe; from two metres on, every metre costs nearly a tenth of his health.
static func fall_part(h: float) -> float:
	return maxf(0., h - SAFE) * .09
func fell(h: float):
	var part := fall_part(h)
	if part <= 0 or Game.wet(position.x, position.z) > 1.2:
		return
	var d := maxi(1, roundi(Game.stat().hp * part))
	hp -= d
	Game.ui.num(position + Vector3.UP * (jy + 2.1), str(d), "#ff7a6a")
	Game.ui.hurt = clampf(.4 + part, 0., 1.)
	Game.fx.play("hurt")
	Game.I.shake(clampf(.2 + part, 0., .8))
	if Game.I.cfg.buzz:
		Input.vibrate_handheld(60)
	if part > .2:
		stun = .45
		Game.fx.bleed(position + Vector3.UP * (jy + .3), Vector3.ZERO, .5, "red", jy)
	if hp <= 0:
		perish("The fall was too high", "The oath holds. You wake at the last waystone you touched.")
func perish(a_: String, b_: String):
	hp = 0
	dead = .01
	move = {}
	lock = null
	crouch = false
	a.play("Die1", .1, 1, 0, true)
	Game.fx.play("die")
	Game.fx.sing("")
	Game.ui.toast(a_, b_, 4)
## In the air or in the water: is there an edge or a wall to catch?
func reach(water := false) -> bool:
	if Game.I.home:
		return false
	var w := wish() if inp.length() > .3 else yaw
	var dir := Vector3(sin(w), 0, cos(w))
	var L := Walls.ledge(position, dir, jy, .95)
	if L.is_empty() or Walls.thin(position, dir, L):
		return false
	if L.gain < 2.45:
		if L.gain < .5:
			return false
		yaw = w
		over(L)
		return true
	if big_fight() or water or stam < 12:
		return false
	if L.gain + jy - Walls.floor_(position, jy) > CLIMB + .6:
		too_high()
		return false
	yaw = w
	grab()
	return true
func grab():
	climb = {"m": "up", "t": 0., "slip": 0., "base": Walls.floor_(position, jy)}
	catch = false
	air = false
	vy = 0
	vel = Vector3.ZERO
	speed = 0
	crouch = false
	sheathe(true)
	a.play("c_climb", .10, 0.)
	Game.fx.play("dodge")
	Game.fx.burst(position + Vector3.UP * (jy + 1.9) + Vector3(sin(yaw), 0, cos(yaw)) * .4, 6, "#a89a80", 1., .2, .1, .4, 2)
func drop_off():
	climb = {}
	sheathe(false)
	air = true
	catch = false
	peak = position.y + jy
	vy = 0
	vel = Vector3.ZERO
	a.play(anim("HeavyFalling"), .15)
## Hands on the edge, pull, knee up, stand.
func over(L: Dictionary):
	var quick: bool = L.gain < 1.3
	var T := .56 if quick else .98
	climb = {"m": "over", "t": 0., "T": T, "j0": jy if quick else maxf(jy, L.top - 2.2), "j": jy, "j1": L.top, "p0": position, "p1": position + Vector3(sin(yaw), 0, cos(yaw)) * (L.d + .42), "q": quick}
	air = false
	catch = false
	vy = 0
	vel = Vector3.ZERO
	speed = 0
	move = {}
	dodge = 0
	swim = false
	under = 0
	crouch = false
	sheathe(true)
	a.play("c_vault" if quick else "c_mantle", .10, (.62 if quick else 1.2) / T, 0., true)
	Game.fx.play("dodge")
func on_wall(dt: float):
	climb.t += dt
	lean = lerpf(lean, 0, minf(1, dt * 9))
	a.flow.pitch = lerpf(a.flow.pitch, 0, minf(1, dt * 9))
	a.flow.twist = lerpf(a.flow.twist, 0, minf(1, dt * 9))
	a.flow.look = a.flow.look.lerp(Vector2.ZERO, minf(1, dt * 6))
	if climb.m == "over":
		var u: float = clampf(climb.t / climb.T, 0, 1)
		var from: float = lerpf(climb.j, climb.j0, smoothstep(0., .14, u))
		jy = lerpf(from, climb.j1, smoothstep(.10 if climb.q else .14, .60 if climb.q else .72, u))
		var p: Vector3 = climb.p0.lerp(climb.p1, smoothstep(.25 if climb.q else .50, .92, u))
		position = Vector3(p.x, lerpf(position.y, Game.H(p.x, p.z), minf(1, dt * 16)), p.z)
		if u >= 1:
			climb = {}
			floor_ = Walls.floor_(position, jy + .3)
			jy = maxf(jy - .02, floor_)
			set_meta("ok", position)
			sheathe(false)
			land = .06
	else:
		var L := Walls.ledge(position, Vector3(sin(yaw), 0, cos(yaw)), jy, 1.0)
		var base := Walls.floor_(position, jy)
		if L.is_empty() or stam <= 0 or big_fight() or Walls.thin(position, Vector3(sin(yaw), 0, cos(yaw)), L):
			drop_off()
			return
		if L.gain < 1.95 and inp.y > -.2 and inp.length() > .3 or L.gain < 1.5:
			over(L)
			return
		var up := clampf(inp.y, -1., 1.) if absf(inp.y) > .25 else 0.
		var side := clampf(inp.x, -1., 1.) if absf(inp.x) > .35 else 0.
		if up > 0 and jy - climb.base > CLIMB:
			up = 0.
			too_high()
		jy += up * (1.75 if up > 0 else 2.4) * dt
		stam -= (13. if up > 0 or side != 0 else 4.) * dt
		quiet = .6
		if up < 0 and jy <= base + .05:
			jy = base
			climb = {}
			sheathe(false)
			return
		if side != 0:
			var o := position
			position += Vector3(-cos(yaw), 0, sin(yaw)) * side * 1.2 * dt
			var M := Walls.ledge(position, Vector3(sin(yaw), 0, cos(yaw)), jy, 1.0)
			if M.is_empty() or Walls.thin(position, Vector3(sin(yaw), 0, cos(yaw)), M):
				position = o
		# keep close to the wall, and turn with it
		var q := Walls.push(position + Vector3(sin(yaw), 0, cos(yaw)) * .3, .34, 0.)
		if Walls.hit != Vector3.ZERO:
			var p := Vector3(q.x, position.y, q.z)
			if p.distance_to(position) < .4:
				position = position.lerp(p, minf(1, dt * 10))
			yaw += angle_difference(yaw, atan2(-Walls.hit.x, -Walls.hit.z)) * minf(1, dt * 8)
		position.y = Game.H(position.x, position.z)
		a.play("c_climb" if up != 0 or side != 0 else "c_hang", .2, (1.5 if up > 0 else -1.6 if up < 0 else 1.2) if up != 0 or side != 0 else 1.)
		stepd += (absf(up) + absf(side)) * dt * 1.8
		if stepd > 1.:
			stepd = 0
			Game.fx.play("step")
	last_yaw = yaw
	floor_ = Walls.floor_(position, jy)
	a.position = Vector3(0, jy, 0)
	a.rotation = Vector3(0, yaw, lean)
# --- water ---
const SURF := -.55
func splash():
	swim = true
	air = false
	vy = 0
	move = {}
	dodge = 0
	crouch = false
	lock = null
	dive = 0
	under = 0
	sheathe(true)
	Game.fx.play("splash")
	Game.fx.burst(Vector3(position.x, SURF, position.z), 26, "#dfeef2", 3.2, 1.6, .10, .7, 9)
	Game.ui.tip("swim")
func in_water(dt: float):
	var deep_ := SURF - Game.H(position.x, position.z) # how deep the water is here
	var mag := minf(1, inp.length()) if inp.length() > .12 else 0.
	if deep_ < 1.05: # he can stand again
		settle()
		jy = 0
		a.play(anim("HeavyIdle"), .3)
		Game.fx.play("splash")
		return
	var w := wish()
	var down := under > .35
	sprint = clampf(sprint + dt * (.7 if mag > .85 else -2.), 0., 1.6)
	var want := (2.5 if down else 2.7 + .9 * clampf(sprint - .5, 0, 1)) * mag * Game.boon("run")
	pace = move_toward(pace, want, dt * (3.4 if want > pace else 2.6)) # water is slow to let go
	if mag > 0:
		face(w, 6., dt)
	else:
		turn *= exp(-6 * dt)
	vel = Vector3(sin(yaw), 0, cos(yaw)) * pace
	speed = pace
	# looking down while swimming under water goes down
	if down and mag > 0:
		dive = clampf(dive + sin(Game.I.cam_pitch - .12) * pace * dt * 1.4, 0., 9.)
	dive = minf(dive, maxf(0., deep_ - 1.0))
	if dive < .35 and dive > 0 and down:
		dive = 0
	var was := under
	under = move_toward(under, dive, dt * 1.9)
	var climb_ := (was - under) / dt
	flat = lerpf(flat, 1. if pace > .5 or down else 0., minf(1, dt * 3.2))
	tilt = lerpf(tilt, clampf(-climb_ * .32, -.6, .6) if down else 0., minf(1, dt * 4))
	travel(vel, dt)
	jy = maxf(-.45, deep_ - lerpf(1.40, .90, flat) - under + .035 * sin(Time.get_ticks_msec() * .0017) * (1. if not down else .3))
	floor_ = 0
	if pace > .5:
		a.play("s_breast" if down else "s_crawl", .35, clampf(pace / (2.1 if down else 2.5), .6, 1.7))
	else:
		a.play("s_breast", .45, .62)
	# he turns about his middle: upright when he rests, along the water when he swims
	var R := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, lerpf(-1.38, 0., flat) + tilt)
	var mid := Vector3.UP * .96
	a.basis = R.scaled(Vector3.ONE * size_)
	a.position = Vector3(0, jy, 0) + mid - R * mid
	a.flow.pitch = lerpf(a.flow.pitch, 0, minf(1, dt * 6))
	a.flow.twist = lerpf(a.flow.twist, 0, minf(1, dt * 6))
	last_yaw = yaw
	# breath
	var gone := under > .8
	breath = clampf(breath + (-dt / 32. if gone else dt / 2.5), 0., 1.)
	if gone and breath <= 0:
		hp -= Game.stat().hp * .09 * dt
		Game.ui.hurt = maxf(Game.ui.hurt, .5)
		if hp <= 0:
			hp = 0
			dead = .01
			dive = 0
			Game.fx.play("die")
			Game.ui.toast("You have drowned", "The oath holds. You wake at the last waystone you touched.", 4)
	if (was > .3) != (under > .3):
		Game.fx.play("splash")
		Game.fx.burst(Vector3(position.x, SURF, position.z), 16, "#dfeef2", 2.4, 1.3, .09, .6, 9)
	stepd += dt * (pace + .3)
	if stepd > 2.2:
		stepd = 0
		if down:
			Game.fx.burst(a.global_position + Vector3.UP * 1.1, 5, "#bfe4ee", .5, 1.4, .06, 1.1, -3)
		elif pace > .5:
			Game.fx.play("splash", 1.5)
			Game.fx.burst(Vector3(position.x, SURF, position.z) + Vector3(sin(yaw), 0, cos(yaw)) * .8, 9, "#dfeef2", 1.4, .8, .07, .5, 8)
