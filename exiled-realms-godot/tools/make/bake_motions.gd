extends SceneTree
## Fits the motions of Cat's Souls-like Template and KayKit Adventurers onto Kael's skeleton.
const OUT := "/home/claude/er/anim/people.res"
const FPS := 30.0
var tsk: Skeleton3D; var names := []
const DIR := {"hips": Vector3(0, 1, 0), "chest": Vector3(0, 1, 0), "head": Vector3(0, 1, 0)}
const CHILD := {"uaL": "faL", "faL": "haL", "uaR": "faR", "faR": "haR", "thL": "shL", "shL": "ftL", "thR": "shR", "shR": "ftR"}
const CAT := {"hips": "Hips", "chest": "UpperChest", "head": "Head", "uaL": "LeftUpperArm", "faL": "LeftLowerArm", "haL": "LeftHand", "uaR": "RightUpperArm", "faR": "RightLowerArm", "haR": "RightHand", "thL": "LeftUpperLeg", "shL": "LeftLowerLeg", "ftL": "LeftFoot", "thR": "RightUpperLeg", "shR": "RightLowerLeg", "ftR": "RightFoot"}
const CATC := {"uaL": "LeftLowerArm", "faL": "LeftHand", "uaR": "RightLowerArm", "faR": "RightHand", "thL": "LeftLowerLeg", "shL": "LeftFoot", "thR": "RightLowerLeg", "shR": "RightFoot"}
const KK := {"hips": "hips", "chest": "chest", "head": "head", "uaL": "upperarm.l", "faL": "lowerarm.l", "haL": "hand.l", "uaR": "upperarm.r", "faR": "lowerarm.r", "haR": "hand.r", "thL": "upperleg.l", "shL": "lowerleg.l", "ftL": "foot.l", "thR": "upperleg.r", "shR": "lowerleg.r", "ftR": "foot.r"}
const KKC := {"uaL": "lowerarm.l", "faL": "wrist.l", "uaR": "lowerarm.r", "faR": "wrist.r", "thL": "lowerleg.l", "shL": "foot.l", "thR": "lowerleg.r", "shR": "foot.r"}
func arc(a: Vector3, b: Vector3) -> Basis: a = a.normalized(); b = b.normalized(); return Basis() if a.dot(b) > .9999 else Basis(Quaternion(a, b))
func frame(x: Vector3, y: Vector3) -> Basis: x = x.normalized(); y = (y - x * x.dot(y)).normalized(); return Basis(x, y, x.cross(y))
func _init():
	var lib := AnimationLibrary.new()
	tsk = load_t()
	var c = load("res://assets/characters/mannyquin.glb").instantiate(); var csk: Skeleton3D = c.find_children("*", "Skeleton3D", true, false)[0]
	var L: AnimationLibrary = load("res://player/animation_libraries/MeleeLib.res")
	var want := {"HeavyIdle": 1, "HeavyWalking": 1, "HeavyRunning": 1, "HeavyStrafeL": 1, "HeavyStrafeR": 1, "HeavyStrafeLWalk": 1, "HeavyStrafeRWalk": 1, "HeavyFalling": 1, "HeavyJumpAttack": 0, "Heavy1": 0, "Heavy2": 0, "HeavySpin": 0, "HeavyUppercut": 0, "HeavyCharge": 0, "HeavyRelease": 0, "Hurt1": 0, "Hurt2": 0, "Die1": 0, "Jump": 0, "LandHard": 0, "LightIdle": 1, "LightWalking": 1, "LightRunning": 1, "LightFalling": 1, "Sprint": 1, "Slash1": 0, "Slash2": 0, "Slash3": 0, "Stab1": 0, "SlashUppercut": 0, "SlashCharge": 0, "SlashRelease": 0, "Roll": 0, "Retreat": 0, "Parried": 0, "Spawn": 0, "UsePotion": 0, "OpenGeneric": 0, "Guarding": 1, "ThrowR": 0, "ShieldBash": 0, "HurtIdle": 1, "OpenLeverFloor30Deg": 0}
	for n in want: bake(lib, n, L.get_animation(n), csk, "%GeneralSkeleton:", CAT, CATC, want[n], Vector3(1, 0, 0), Vector3(0, 0, -1))
	var gd := GLTFDocument.new(); var st := GLTFState.new(); gd.append_from_file("/tmp/gd/KayKit-Character-Pack-Adventures-1.0/addons/kaykit_character_pack_adventures/Characters/gltf/Knight.glb", st); var k = gd.generate_scene(st); var ksk: Skeleton3D = k.find_children("*", "Skeleton3D", true, false)[0]; var ap: AnimationPlayer = k.find_children("*", "AnimationPlayer", true, false)[0]
	for i in ksk.get_bone_count(): print(ksk.get_bone_name(i), " ", ksk.get_bone_global_rest(i).origin.snappedf(.01), " x", ksk.get_bone_global_rest(i).basis.x.snappedf(.1), " y", ksk.get_bone_global_rest(i).basis.y.snappedf(.1))
	print(ap.get_animation_list()); print(ap.get_animation("Idle").track_get_path(0))
	var kw := {"Idle": 1, "Unarmed_Idle": 1, "Walking_A": 1, "Walking_B": 1, "Walking_C": 1, "Walking_Backwards": 1, "Running_A": 1, "Interact": 0, "PickUp": 0, "Use_Item": 0, "Cheer": 0, "Spellcast_Shoot": 0, "Spellcast_Raise": 0, "Spellcast_Long": 0, "Spellcasting": 1, "2H_Melee_Attack_Spinning": 1, "2H_Melee_Attack_Chop": 0, "2H_Melee_Attack_Stab": 0, "Sit_Floor_Idle": 1, "Sit_Chair_Idle": 1, "Block": 0, "Throw": 0, "Hit_A": 0, "Hit_B": 0, "Death_A": 0, "Death_B": 0, "Dodge_Backward": 0, "Dodge_Left": 0, "Dodge_Right": 0, "Jump_Start": 0, "Jump_Idle": 1, "Jump_Land": 0, "1H_Melee_Attack_Chop": 0, "1H_Melee_Attack_Slice_Diagonal": 0, "1H_Melee_Attack_Slice_Horizontal": 0}
	var pre := str(ap.get_animation("Idle").track_get_path(0)).get_slice(":", 0) + ":"
	for n in kw:
		if ap.has_animation(n): bake(lib, "k_" + n, ap.get_animation(n), ksk, pre, KK, KKC, kw[n], Vector3(-1, 0, 0), Vector3(0, 0, 1))
		else: print("no ", n)
	crouch(lib, "LightIdle", "CrouchIdle"); crouch(lib, "LightWalking", "CrouchWalk")
	job(lib, "w_sweep", 3.0, func(q): var w = sin(q); return {"chest": [.26, .28 * w, 0], "uaR": [-.75, 0, .2 + .12 * w], "faR": [-.7, 0, 0], "uaL": [-.95, 0, -.25], "faL": [-.55, 0, 0], "head": [.2, -.1 * w, 0], "thL": [-.08, 0, .04], "shL": [.10, 0, 0], "thR": [.04, 0, -.05], "shR": [.06, 0, 0]})
	job(lib, "w_dig", 2.6, func(q): var w = maxf(0, sin(q)); return {"chest": [.42 - .3 * w, 0, 0], "uaR": [-.55 - 1.3 * w, 0, .1], "faR": [-.5 - .5 * w, 0, 0], "uaL": [-.7 - 1.2 * w, 0, -.2], "faL": [-.5, 0, 0], "thL": [-.35, 0, .05], "shL": [.4, 0, 0], "thR": [.15, 0, -.05], "shR": [.25, 0, 0]})
	job(lib, "w_hammer", 1.5, func(q): var w = pow(maxf(0, sin(q)), .8); return {"chest": [.25 - .1 * w, 0, 0], "head": [.15, 0, 0], "uaR": [-1.9 * w - .4, 0, 0], "faR": [-.7, 0, 0], "uaL": [-.7, 0, -.1], "faL": [-.6, 0, 0], "thL": [-.25, 0, .05], "shL": [.3, 0, 0], "thR": [.1, 0, -.05], "shR": [.12, 0, 0]})
	job(lib, "w_draw", 3.0, func(q): var w = sin(q); return {"chest": [.2 + .06 * w, 0, 0], "uaR": [-1.1 + .38 * w, 0, 0], "faR": [-.6 - .2 * w, 0, 0], "uaL": [-1.1 - .38 * w, 0, 0], "faL": [-.6 + .2 * w, 0, 0]})
	job(lib, "w_sell", 5.0, func(q): var w = sin(q); return {"uaR": [-.85 - .15 * w, .2 * w, -.1], "faR": [-.7, 0, 0], "uaL": [-.7 + .12 * w, 0, .1], "faL": [-.8, 0, 0], "head": [.22, .25 * w, 0], "chest": [.04, .06 * w, 0]})
	job(lib, "w_talk", 6.0, func(q): var w = sin(q); return {"uaR": [-.10, 0, -.06], "faR": [-.25, 0, 0], "uaL": [-.35 - .05 * w, 0, -.25], "faL": [-1.1, 0, -.4], "head": [.02, .15 * w, 0], "chest": [.02 * w, .03 * w, 0]})
	carry(lib)
	for n in ["Heavy1", "Heavy2", "HeavySpin", "HeavyUppercut", "HeavyRelease", "HeavyJumpAttack", "HeavyCharge", "Slash1", "Slash2", "Slash3", "SlashRelease", "Stab1", "SlashUppercut", "k_1H_Melee_Attack_Chop", "k_2H_Melee_Attack_Chop", "k_Spellcast_Shoot"]: tip(lib, n)
	print("saved ", ResourceSaver.save(lib, OUT, ResourceSaver.FLAG_COMPRESS), " ", lib.get_animation_list().size()); quit()
func load_t() -> Skeleton3D:
	var rigs = JSON.parse_string(FileAccess.get_file_as_string("/home/claude/game/play/m/rigs.json"))["kael"]; var pos := {}; var sk := Skeleton3D.new()
	for r in rigs: names.append(r[0]); pos[r[0]] = Vector3(r[2][0], r[2][1], r[2][2]); sk.add_bone(r[0])
	for r in rigs:
		if r[1] != null: sk.set_bone_parent(names.find(r[0]), names.find(r[1]))
		sk.set_bone_rest(names.find(r[0]), Transform3D(Basis(), pos[r[0]] - (pos[r[1]] if r[1] != null else Vector3.ZERO)))
	for s in ["L", "R"]: names.append("ft" + s); sk.add_bone("ft" + s); sk.set_bone_parent(names.size() - 1, names.find("sh" + s)); sk.set_bone_rest(names.size() - 1, Transform3D(Basis(), Vector3(pos["sh" + s].x * 1.06, .085, -.005) - pos["sh" + s]))
	return sk
func bake(lib, name: String, a: Animation, s: Skeleton3D, pre: String, map: Dictionary, ch: Dictionary, loop: int, wx: Vector3, wy: Vector3):
	var R := {}; var A := {} # source rest and the turn that lines my bone up with it
	for b in map: R[b] = s.get_bone_global_rest(s.find_bone(map[b])).basis.orthonormalized()
	var g := func(sk, n): return sk.get_bone_global_rest(sk.find_bone(n)).origin
	for b in map:
		if CHILD.has(b): A[b] = arc(g.call(tsk, CHILD[b]) - g.call(tsk, b), g.call(s, ch[b]) - g.call(s, map[b]))
		else: A[b] = Basis()
	A["haL"] = A["faL"]; var rh: Basis = R["haR"]
	A["haR"] = frame(rh * wx, rh * wy) * frame(Vector3(0, -.22, 1), Vector3(0, 1, 0)).inverse() # my blade follows their blade
	var out := Animation.new(); out.length = maxf(a.length, .05); out.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE; var tr := {}
	for b in map: tr[b] = out.add_track(Animation.TYPE_ROTATION_3D); out.track_set_path(tr[b], "Skeleton3D:" + b)
	var hp := out.add_track(Animation.TYPE_POSITION_3D); out.track_set_path(hp, "Skeleton3D:hips")
	var h0: Vector3 = g.call(s, map["hips"]); var k: float = .94 / g.call(s, map["thL"]).y; var F := int(ceil(out.length * FPS)); var foot := 1e9
	for f in F + 1:
		var t := minf(f / FPS, out.length); s.reset_bone_poses()
		for i in a.get_track_count():
			var p := str(a.track_get_path(i)); if not p.begins_with(pre): continue
			var bi := s.find_bone(p.substr(pre.length())); if bi < 0: continue
			match a.track_get_type(i):
				Animation.TYPE_ROTATION_3D: s.set_bone_pose_rotation(bi, a.rotation_track_interpolate(i, t))
				Animation.TYPE_POSITION_3D: s.set_bone_pose_position(bi, a.position_track_interpolate(i, t))
				Animation.TYPE_SCALE_3D: pass
		var G := {}
		for b in map: G[b] = gp(s, s.find_bone(map[b])).basis.orthonormalized() * R[b].inverse() * A[b]
		for b in map:
			var pi := tsk.get_bone_parent(names.find(b)); var L: Basis = (G[names[pi]].inverse() if pi >= 0 else Basis()) * G[b]; out.rotation_track_insert_key(tr[b], t, L.orthonormalized().get_rotation_quaternion())
		var hpos := gp(s, s.find_bone(map["hips"])).origin - h0; out.position_track_insert_key(hp, t, Vector3(0, .96, 0) + hpos * k)
	if not (name.contains("Fall") or name == "Jump" or name.contains("Jump_") or name == "HeavyJumpAttack"):
		var mn := 1e9
		for f in F + 1:
			var t := minf(f / FPS, out.length); tsk.reset_bone_poses(); tsk.set_bone_pose_position(0, out.position_track_interpolate(hp, t))
			for b in map: tsk.set_bone_pose_rotation(names.find(b), out.rotation_track_interpolate(tr[b], t))
			for b in ["ftL", "ftR"]: var T := gp(tsk, names.find(b)); mn = minf(mn, minf((T * Vector3(0, -.085, -.04)).y, (T * Vector3(0, -.085, .13)).y))
		if mn > .2 or mn < -.3: print("odd ", name, " ", mn)
		else:
			for i in out.track_get_key_count(hp): out.track_set_key_value(hp, i, out.track_get_key_value(hp, i) - Vector3(0, mn - .012, 0))
	out.optimize(.002, .004, 2); lib.add_animation(name, out)

func gp(s: Skeleton3D, i: int) -> Transform3D:
	var t := s.get_bone_pose(i); var p := s.get_bone_parent(i)
	while p >= 0: t = s.get_bone_pose(p) * t; p = s.get_bone_parent(p)
	return t

const EU := EULER_ORDER_YXZ
func job(lib, n: String, len: float, f: Callable):
	var a := Animation.new(); a.length = len; a.loop_mode = Animation.LOOP_LINEAR; var tr := {}
	for b in names:
		if b in ["cp1", "cp2", "sk"]: continue
		tr[b] = a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(tr[b], "Skeleton3D:" + b)
	var hp := a.add_track(Animation.TYPE_POSITION_3D); a.track_set_path(hp, "Skeleton3D:hips"); a.position_track_insert_key(hp, 0, Vector3(0, .95, 0))
	for i in 17:
		var P = f.call(TAU * i / 16.); var t := len * i / 16.
		for b in tr: var e = P.get(b, [0, 0, 0]); a.rotation_track_insert_key(tr[b], t, Quaternion(Basis.from_euler(Vector3(e[0], e[1], e[2]), EU)))
	lib.add_animation(n, a)
func carry(lib):
	var a: Animation = lib.get_animation("LightWalking").duplicate(true)
	for b in [["uaR", [-1.0, 0, .12]], ["faR", [-.75, 0, 0]], ["uaL", [-1.0, 0, -.12]], ["faL", [-.75, 0, 0]], ["haR", [0, 0, 0]], ["haL", [0, 0, 0]]]:
		var i := a.find_track("Skeleton3D:" + b[0], Animation.TYPE_ROTATION_3D); while a.track_get_key_count(i) > 1: a.track_remove_key(i, 1)
		a.track_set_key_value(i, 0, Quaternion(Basis.from_euler(Vector3(b[1][0], b[1][1], b[1][2]), EU)))
	lib.add_animation("w_carry", a)
func pose(a: Animation, t: float):
	tsk.reset_bone_poses()
	for i in a.get_track_count():
		var b := tsk.find_bone(str(a.track_get_path(i)).get_slice(":", 1)); if b < 0: continue
		if a.track_get_type(i) == Animation.TYPE_ROTATION_3D: tsk.set_bone_pose_rotation(b, a.rotation_track_interpolate(i, t))
		elif a.track_get_type(i) == Animation.TYPE_POSITION_3D: tsk.set_bone_pose_position(b, a.position_track_interpolate(i, t))
func crouch(lib, src: String, dst: String):
	var a: Animation = lib.get_animation(src); var o := Animation.new(); o.length = a.length; o.loop_mode = Animation.LOOP_LINEAR; var tr := {}
	for b in names:
		if b in ["cp1", "cp2", "sk"]: continue
		tr[b] = o.add_track(Animation.TYPE_ROTATION_3D); o.track_set_path(tr[b], "Skeleton3D:" + b)
	var hp := o.add_track(Animation.TYPE_POSITION_3D); o.track_set_path(hp, "Skeleton3D:hips"); var F := int(a.length * FPS)
	for f in F + 1:
		var t := a.length * f / F; pose(a, t); var G := {}; for b in names: G[b] = gp(tsk, names.find(b))
		var H: Vector3 = G["hips"].origin + Vector3(0, -.36, -.10); var R := {}
		R["hips"] = Basis(Vector3.RIGHT, .30) * G["hips"].basis; R["chest"] = Basis(Vector3.RIGHT, .72) * G["chest"].basis; R["head"] = Basis(Vector3.RIGHT, .12) * G["head"].basis
		for b in ["uaL", "faL", "haL", "uaR", "faR", "haR"]: R[b] = Basis(Vector3.RIGHT, 1.45 if b == "haR" else .35) * G[b].basis
		for s in ["L", "R"]:
			var hipj: Vector3 = H + R["hips"] * tsk.get_bone_rest(names.find("th" + s)).origin; var an: Vector3 = G["ft" + s].origin + Vector3(0, 0, .10 if s == "L" else -.12); var l1 := tsk.get_bone_rest(names.find("sh" + s)).origin; var l2 := tsk.get_bone_rest(names.find("ft" + s)).origin; var d := an - hipj; var D := clampf(d.length(), .2, l1.length() + l2.length() - .005); var u := d.normalized()
			var ca := (l1.length_squared() + D * D - l2.length_squared()) / (2 * l1.length() * D); var fw := (Vector3(.12 if s == "L" else -.12, 0, 1) - u * u.dot(Vector3(.12 if s == "L" else -.12, 0, 1))).normalized(); var kn := hipj + (u * ca + fw * sqrt(maxf(0, 1 - ca * ca))) * l1.length()
			var ax := u.cross(fw).normalized(); R["th" + s] = basis_to(l1, kn - hipj, ax); R["sh" + s] = basis_to(l2, hipj + u * D - kn, ax); R["ft" + s] = Basis(Vector3.RIGHT, .1 if s == "L" else .45) * G["ft" + s].basis
		o.position_track_insert_key(hp, t, H)
		for b in tr: var p := tsk.get_bone_parent(names.find(b)); var L: Basis = (R[names[p]].inverse() if p >= 0 else Basis()) * R[b]; o.rotation_track_insert_key(tr[b], t, L.orthonormalized().get_rotation_quaternion())
	o.optimize(.002, .004, 2); lib.add_animation(dst, o)
func basis_to(rest: Vector3, to: Vector3, ax: Vector3) -> Basis: # turn rest onto to, keeping the knee's hinge sideways
	var a := rest.normalized(); var x := Vector3.RIGHT; var f := Basis(a, (x - a * a.dot(x)).normalized(), a.cross((x - a * a.dot(x)).normalized())); var b := to.normalized(); var y := -ax if ax.dot(Vector3.RIGHT) < 0 else ax; y = (y - b * b.dot(y)).normalized(); return Basis(b, y, b.cross(y)) * f.inverse()
func tip(lib, n: String):
	var a: Animation = lib.get_animation(n); var last = null; var best := []
	for f in int(a.length * 30) + 1:
		pose(a, f / 30.); var p: Vector3 = gp(tsk, names.find("haR")) * (Vector3(-.31, .5, 1.63) - Vector3(-.31, .88, .08)); if last != null: best.append(int((p - last).length() * 30)); 
		last = p
	print(n, " ", snappedf(a.length, .01), " ", best)
