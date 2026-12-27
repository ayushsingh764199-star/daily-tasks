class_name Walls
## What is solid, and how high it is. Every house, fence, trunk and rock is a circle or a box on the map, and a second map holds what is on top of
## each 25 cm of land. Nobody walks through a wall, and anything with a top can be climbed.
const C := 8. # one square of the search grid
const STEP := .45 # as high as a foot goes without climbing
static var near := {} # square -> which solids touch it
static var all := [] # [x, z, r] or [x, z, 0, hx, hz, cos, sin]
static var tops: PackedByteArray
static var tops_v: PackedByteArray # the valley
static var stacks: Array[Vector3] = [] # chimneys: where, and how high
static var hit := Vector3.ZERO # which way the last wall pushed
static func open(data: Dictionary, valley := false):
	if valley:
		tops_v = (load("res://world/valley/tops.res") as Image).get_data()
	else:
		near = {}
		all = []
		tops = (load("res://world/tops.res") as Image).get_data()
		stacks.clear()
	for q in data.places:
		if q[0] == "smoke":
			stacks.append(Vector3(q[1], top(q[1], q[3]), q[3]))
	for s in data.solids + data.get("posts", []):
		var i := all.size()
		all.append(s)
		var R: float = s[2] if s[2] > 0 else Vector2(s[3], s[4]).length()
		R += .7
		for z in range(floori((s[1] - R) / C), floori((s[1] + R) / C) + 1):
			for x in range(floori((s[0] - R) / C), floori((s[0] + R) / C) + 1):
				var k := Vector2i(x, z)
				if not near.has(k):
					near[k] = PackedInt32Array()
				near[k].append(i)
## Height of the highest thing here, in metres above the ground. 0 = bare ground.
static func top(x: float, z: float) -> float:
	var v := x < -900.
	var i := int((x + (2384. if v else 384.)) * 4.)
	var j := int((z + 512.) * 4.)
	if i < 0 or j < 0 or i >= 3072 or j >= 3072 or (tops_v if v else tops).is_empty():
		return 0.
	return (tops_v if v else tops)[j * 3072 + i] * .1
## Where the feet come to rest at this place, for somebody whose feet are this high.
static func floor_(p: Vector3, feet: float) -> float:
	var t := 0.
	for o in [[0., 0.], [.16, 0.], [-.16, 0.], [0., .16], [0., -.16]]:
		var h := top(p.x + o[0], p.z + o[1])
		if h <= feet + STEP:
			t = maxf(t, h)
	return t
## Push a round body out of everything solid. Things lower than the feet are no obstacle.
static func push(p: Vector3, r: float, feet := 0.) -> Vector3:
	hit = Vector3.ZERO
	if p.x > 900:
		return p
	for turn in 3:
		var l = near.get(Vector2i(floori(p.x / C), floori(p.z / C)))
		if l == null:
			return p
		var any := false
		for i in l:
			var s: Array = all[i]
			var dx: float = p.x - s[0]
			var dz: float = p.z - s[1]
			var nx := 0.
			var nz := 0.
			var deep := 0.
			var cx := 0. # the point of the wall that is nearest
			var cz := 0.
			if s[2] > 0:
				var d := sqrt(dx * dx + dz * dz)
				deep = s[2] + r - d
				if deep <= .0005:
					continue
				nx = dx / d if d > .001 else 1.
				nz = dz / d if d > .001 else 0.
				var q: float = maxf(0., s[2] - .2)
				cx = s[0] + nx * q
				cz = s[1] + nz * q
			else:
				var c: float = s[5]
				var q: float = s[6]
				var u := dx * c + dz * q
				var v := -dx * q + dz * c
				var hx: float = s[3]
				var hz: float = s[4]
				if absf(u) >= hx + r or absf(v) >= hz + r:
					continue
				var pu := clampf(u, -hx, hx)
				var pv := clampf(v, -hz, hz)
				var nu := u - pu
				var nv := v - pv
				var d := sqrt(nu * nu + nv * nv)
				if d > .0001:
					deep = r - d
					if deep <= .0005:
						continue
					nu /= d
					nv /= d
				elif hx - absf(u) < hz - absf(v): # already inside: out through the nearest wall
					nu = signf(u) if u != 0 else 1.
					nv = 0
					deep = hx - absf(u) + r
					pu = nu * hx
				else:
					nu = 0
					nv = signf(v) if v != 0 else 1.
					deep = hz - absf(v) + r
					pv = nv * hz
				var iu := pu - nu * .3
				var iv := pv - nv * .3
				cx = s[0] + iu * c - iv * q
				cz = s[1] + iu * q + iv * c
				nx = nu * c - nv * q
				nz = nu * q + nv * c
			if feet > .2: # standing or flying higher than this thing?
				var h := top(cx, cz)
				if h > .15 and h <= feet + STEP:
					continue
			p.x += nx * deep
			p.z += nz * deep
			hit = Vector3(nx, 0, nz)
			any = true
		if not any:
			break
	return p
## A chimney, a post or a pillar: nothing beside the hands on either side. Low things such as barrels do not count.
static func thin(p: Vector3, dir: Vector3, L: Dictionary) -> bool:
	if L.gain < 1.3 and L.top < 3.5:
		return false
	var h := p + dir * (float(L.d) + .3)
	for c in stacks:
		if absf(c.x - h.x) < 1.3 and absf(c.z - h.z) < 1.3 and float(L.top) > c.y - 1.2:
			return true
	var s := Vector3(-dir.z, 0, dir.x)
	for e in [.2, .45]:
		var q: Vector3 = p + dir * (float(L.d) + float(e))
		var a := false
		var b := false
		for w in [.85, 1.05]:
			a = a or top(q.x + s.x * w, q.z + s.z * w) > L.top - 1.
			b = b or top(q.x - s.x * w, q.z - s.z * w) > L.top - 1.
		if a or b:
			return false
	return true
## A thing in front that can be climbed: how high its edge is above the feet, and how far away. Empty = nothing.
static func ledge(p: Vector3, dir: Vector3, feet: float, reach := 1.1) -> Dictionary:
	var d := .25
	while d <= reach:
		var h := top(p.x + dir.x * d, p.z + dir.z * d)
		if h > feet + STEP:
			var e := d + .35
			var t := maxf(h, top(p.x + dir.x * e, p.z + dir.z * e)) # a little further in, past the gutter
			if t > h + 1.2: # a taller wall right behind a small edge
				t = h
			return {"gain": t - feet, "d": d, "top": t}
		d += .12
	return {}
