extends SceneTree
## Turns the fitted recordings (/tmp/motions.json) into the animation library anim/real.res.
func _init():
	var J = JSON.parse_string(FileAccess.get_file_as_string("/tmp/motions.json")); var lib := AnimationLibrary.new()
	for n in J:
		var q = J[n]; var a := Animation.new(); a.length = q.len; a.loop_mode = Animation.LOOP_LINEAR if q.loop else Animation.LOOP_NONE; a.step = 1 / 30.
		for b in q.rot:
			var t := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(t, "Skeleton3D:" + b); var r = q.rot[b]
			for i in r.size() / 4: a.rotation_track_insert_key(t, i / 30., Quaternion(r[i * 4], r[i * 4 + 1], r[i * 4 + 2], r[i * 4 + 3]).normalized())
		var t := a.add_track(Animation.TYPE_POSITION_3D); a.track_set_path(t, "Skeleton3D:hips"); var h = q.hips
		for i in h.size() / 3: a.position_track_insert_key(t, i / 30., Vector3(h[i * 3], h[i * 3 + 1], h[i * 3 + 2]))
		a.set_meta("v", q.v); a.optimize(.004, .004, 3); lib.add_animation(n, a)
	# running with a blade: the left arm swings, the right one carries the weight low at his side and moves less
	for q in [["r_walk", "h_walk", .55], ["r_jog", "h_jog", .42], ["r_run2", "h_run", .42]]:
		var src: Animation = lib.get_animation(q[0]); var a: Animation = src.duplicate(true)
		for b in ["uaR", "faR", "haR"]:
			var u := src.find_track("Skeleton3D:" + b, Animation.TYPE_ROTATION_3D); var m := Quaternion(0, 0, 0, 0); var q0 := src.rotation_track_interpolate(u, 0.)
			for i in 24:
				var r := src.rotation_track_interpolate(u, i / 24. * src.length); if r.dot(q0) < 0: r = -r
				m = Quaternion(m.x + r.x, m.y + r.y, m.z + r.z, m.w + r.w)
			m = m.normalized(); a.remove_track(a.find_track("Skeleton3D:" + b, Animation.TYPE_ROTATION_3D)); var t := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(t, "Skeleton3D:" + b)
			if b == "uaR": m = m.slerp(Quaternion.from_euler(Vector3(.18, 0, -.16)), .6)
			if b == "faR": m = m.slerp(Quaternion.from_euler(Vector3(-.42, .10, 0)), .75)
			for i in 25:
				var r := src.rotation_track_interpolate(u, i / 24. * src.length); a.rotation_track_insert_key(t, i / 24. * a.length, m.slerp(m * (src.rotation_track_interpolate(u, 0.).inverse() * r) if false else r, q[2] * .5) if b != "haR" else Quaternion.from_euler(Vector3((.30 if q[0] == "r_walk" else .52) + .05 * sin(i / 12. * TAU), -.28, 0)))
		a.set_meta("v", src.get_meta("v")); lib.add_animation(q[1], a)
	var h: Animation = lib.get_animation("r_wait4").duplicate(true) # standing with a long blade: the point low, in front
	for q in [["uaR", Vector3(-.12, 0, -.10)], ["faR", Vector3(-.30, .10, 0)], ["haR", Vector3(.62, -.25, 0)]]:
		h.remove_track(h.find_track("Skeleton3D:" + q[0], Animation.TYPE_ROTATION_3D)); var t := h.add_track(Animation.TYPE_ROTATION_3D); h.track_set_path(t, "Skeleton3D:" + q[0])
		for i in 9: h.rotation_track_insert_key(t, i / 8. * h.length, Quaternion.from_euler(q[1] + Vector3(.02, 0, .01) * sin(i / 8. * TAU)))
	lib.add_animation("h_stand", h)
	print(ResourceSaver.save(lib, "res://anim/real.res", ResourceSaver.FLAG_COMPRESS), " ", lib.get_animation_list().size()); quit()
## When in the cycle is the left leg farthest forward?
func swing(a: Animation) -> float:
	var t := a.find_track("Skeleton3D:thL", Animation.TYPE_ROTATION_3D); var h := a.find_track("Skeleton3D:hips", Animation.TYPE_ROTATION_3D); var b := 0.; var m := -9.
	for i in 60:
		var f := i / 60.; var z := (a.rotation_track_interpolate(h, f * a.length) * a.rotation_track_interpolate(t, f * a.length) * Vector3.DOWN).z
		if z > m: m = z; b = f
	return b
