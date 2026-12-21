# The graveyard's bones (Ted, Dec 20: "a pretty big discrepancy in quality between the prop Bone A and the prop
# Ribcage"): the three loose bones, which were still KayKit's flat white cartoon shapes, and the ribcage, whose ribs were
# bent in a few straight pieces with nothing joining them to the breastbone. Same catalog boxes, same read (a fat
# two-knuckled bone, an upright ribcage), drawn by graveyard_small.gd's bone material: growth lines, pits, hairline
# cracks, brown in the hollows, a little earth and lichen.
# (Real long bones were tried on Dec 9 and read thin and lumpy in KayKit's chunky boxes. These keep KayKit's proportions:
# a stout shaft, two round knuckles each end, one a little bigger, the groove between them.)
#   Long bones: a shape made of soft-joined lumps (_field), its skin found along rays from the bone's own middle line.
#   Ribcage: ten thoracic vertebrae on two lumbar ones, ten pairs of ribs, each one smooth flattened sweep running into
#     its cartilage, a breastbone with its notch and tip.
# Each mesh is made once, at about life size, and scaled to its box by the MeshInstance, as the skull's is.
extends RefCounted

const Small = preload("res://scripts/graveyard_small.gd")

static var live := true

const BUILDERS := {
	"halloween/bone_A": "_bone",
	"halloween/bone_B": "_bone",
	"halloween/bone_C": "_bone",
	"halloween/ribcage": "_bone",
}
const BOX := {
	"bone_A": Vector3(0.53, 0.207, 0.15),
	"bone_B": Vector3(0.455, 0.131, 0.215),
	"bone_C": Vector3(0.83, 0.207, 0.15),
	"ribcage": Vector3(0.634, 0.644, 0.56),
}
const IVORY := Color(0.9, 0.865, 0.77)
const JOINT := Color(0.87, 0.81, 0.69)
const GRISTLE := Color(0.8, 0.725, 0.59)

static var _made := {}


static func _bone(root: Node3D, id: String) -> void:
	var key := id.get_slice("/", 1)
	if not _made.has(key):
		var m := Small.Mk.new()
		match key:
			"bone_A": _long(m, Transform3D(), 0.1325, 0.021, 1)
			"bone_C": _long(m, Transform3D(), 0.2075, 0.0185, 2)
			"bone_B":   # two, side by side, one rolled over and a little askew
				_long(m, Transform3D(Basis(Vector3.UP, 0.05) * Basis(Vector3.RIGHT, 0.75), Vector3(0.0, 0.0, 0.043)), 0.108, 0.0165, 3)
				_long(m, Transform3D(Basis(Vector3.UP, -0.09) * Basis(Vector3.RIGHT, -0.6), Vector3(0.004, 0.0, -0.043)), 0.104, 0.0155, 4)
			"ribcage": _ribcage(m)
		var lo := Vector3.INF
		var hi := -Vector3.INF
		for p in m.v:
			lo = lo.min(p)
			hi = hi.max(p)
		var off := Vector3((lo.x + hi.x) * 0.5, lo.y, (lo.z + hi.z) * 0.5)
		for i in m.v.size():
			m.v[i] = m.v[i] - off
		_made[key] = [m.mesh(), (BOX[key] as Vector3) / (hi - lo)]
	var mi := Small._add(root, "Bone", _made[key][0], "bone")
	mi.scale = _made[key][1]


# ---------------------------------------------------------------- long bones

static func _smin(a: float, b: float, k: float) -> float:
	var h := maxf(k - absf(a - b), 0.0) / k
	return minf(a, b) - h * h * k * 0.25


static func _lump(p: Vector3, c: Vector3, r: Vector3) -> float:
	var q := (p - c) / r
	return (q.length() - 1.0) * minf(r.x, minf(r.y, r.z))


# How far p is outside the bone (about). hl: half its length, rs: the shaft's radius at its middle.
static func _field(p: Vector3, hl: float, rs: float, kind: int) -> float:
	var t := clampf(p.x / hl, -1.0, 1.0)
	# the shaft: slightly bowed, three-sided in the middle (a ridge along its top), flaring into the ends
	var y := p.y - 0.004 * (1.0 - t * t)
	var a := atan2(p.z, y)
	var r := rs * (1.0 + 0.05 * cos(a * 3.0) * (1.0 - t * t) + 0.5 * pow(absf(t), 4.0))
	var d := sqrt(y * y + p.z * p.z) - r
	d = maxf(d, absf(p.x) - (hl - 0.02))
	for e: float in [-1.0, 1.0]:
		if p.x * e < hl * 0.25:
			continue
		var big := 1.0 if (e > 0.0) == (kind % 2 == 1) else 0.93
		var u := _lump(p, Vector3(e * (hl - 0.0305), 0.0225, 0.001 * e), Vector3(0.031 * big, 0.029, 0.0365 * big))
		var l := _lump(p, Vector3(e * (hl - 0.0285), -0.0235, -0.001 * e), Vector3(0.0285 * big, 0.0275 * big, 0.0345))
		d = _smin(d, _smin(u, l, 0.007), 0.024)
	# worn and uneven: a few shallow hollows
	return d + 0.0007 * sin(p.x * 95.0 + kind) * sin(p.y * 120.0 + 1.0) * cos(p.z * 110.0) + 0.0003 * sin(p.x * 260.0) * sin(a * 5.0 + kind) * (1.0 - t * t)


static func _long(m: Small.Mk, T: Transform3D, hl: float, rs: float, kind: int) -> void:
	var ec := hl - 0.03   # (the rays of each end fan out from here, inside both knuckles)
	var rows := []        # [from, direction's lean along x]
	var cap := 13
	for i in cap:
		rows.append([-ec, -PI * 0.5 + PI * 0.5 * i / cap])
	var shaft := 26
	for i in shaft + 1:
		var s := 2.0 * i / shaft - 1.0
		rows.append([ec * signf(s) * pow(absf(s), 0.62), 0.0])   # (closer together toward the ends)
	for i in cap:
		rows.append([ec, PI * 0.5 * (i + 1) / cap])
	var sides := 36
	var ids := []
	for row: Array in rows:
		var ring := []
		var lean: float = row[1]
		var pole := absf(lean) > PI * 0.5 - 0.001
		for j in (1 if pole else sides):
			var a := TAU * j / sides
			var dir := Vector3(sin(lean), cos(a) * cos(lean), sin(a) * cos(lean))
			var o := Vector3(row[0], 0.0, 0.0)
			var hi := 0.075
			var lo := 0.0
			var step := 0.003
			while hi > 0.0 and _field(o + dir * hi, hl, rs, kind) > 0.0:   # (the outermost skin along the ray)
				hi -= maxf(step, _field(o + dir * hi, hl, rs, kind) * 0.55)
			lo = maxf(hi, 0.0)
			hi = lo + step * 2.0
			for q in 7:
				var mid := (lo + hi) * 0.5
				if _field(o + dir * mid, hl, rs, kind) > 0.0:
					hi = mid
				else:
					lo = mid
			var p := o + dir * lo
			var e := 0.0006
			var f0 := _field(p, hl, rs, kind)
			var n := Vector3(_field(p + Vector3(e, 0, 0), hl, rs, kind) - f0, _field(p + Vector3(0, e, 0), hl, rs, kind) - f0, _field(p + Vector3(0, 0, e), hl, rs, kind) - f0).normalized()
			# how deep in a hollow (the groove between the knuckles): darker there
			var open := clampf(_field(p + n * 0.009, hl, rs, kind) / 0.009, 0.0, 1.0)
			var end := smoothstep(0.5, 0.85, absf(p.x) / hl)
			var c := IVORY.lerp(JOINT, end * 0.8).darkened(0.5 * pow(1.0 - open, 1.2))
			ring.append(m.put(T * p, T.basis * n, c, Vector2(float(j) / sides, lerpf(0.75, 0.42, end) - 0.25 * (1.0 - open))))
		ids.append(ring)
	_skin(m, ids, T.basis)


# Triangles between rings of vertex ids (a ring of one is a pole).
static func _skin(m: Small.Mk, ids: Array, _b := Basis()) -> void:
	for i in ids.size() - 1:
		var a: Array = ids[i]
		var b: Array = ids[i + 1]
		var k := maxi(a.size(), b.size())
		if k < 2:
			continue
		for j in k:
			var a0: int = a[j % a.size()]
			var a1: int = a[(j + 1) % a.size()]
			var b0: int = b[j % b.size()]
			var b1: int = b[(j + 1) % b.size()]
			if a0 != a1:
				m.tri(a0, a1, b1, m.n[a0] + m.n[a1] + m.n[b1])
			if b0 != b1:
				m.tri(a0, b1, b0, m.n[a0] + m.n[b0] + m.n[b1])


# ---------------------------------------------------------------- the ribcage

const RIBS := 10
const HALF_W := [0.058, 0.09, 0.112, 0.127, 0.138, 0.145, 0.149, 0.15, 0.147, 0.139]


static func _spine_z(y: float) -> float:
	return -0.092 - 0.02 * sin(PI * clampf((y - 0.02) / 0.3, 0.0, 1.0))


static func _breast(t: float) -> Vector3:   # (the breastbone, top to tip)
	return Vector3(0.0, lerpf(0.272, 0.142, t), lerpf(0.066, 0.118, pow(maxf(t, 0.0), 0.8)))


static func _spline(pts: Array, n: int) -> Array:
	var out := []
	var m := pts.size() - 1
	for i in n + 1:
		var f := float(i) / n * m
		var k := mini(int(f), m - 1)
		var p0: Vector3 = pts[maxi(k - 1, 0)]
		var p1: Vector3 = pts[k]
		var p2: Vector3 = pts[k + 1]
		var p3: Vector3 = pts[mini(k + 2, m)]
		out.append(p1.cubic_interpolate(p2, p0, p3, f - k))
	return out


# A flattened sweep along pts: half[i] = Vector2(half height, half thickness), flat side toward `out` (from the chest's
# middle line), closed round at both ends.
static func _sweep(m: Small.Mk, pts: Array, half: Array, cols: Array, along: Array, sides: int) -> void:
	var ids := []
	var n := pts.size()
	for i in n:
		var p: Vector3 = pts[i]
		var t := ((pts[mini(i + 1, n - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
		var o := Vector3(p.x, 0.0, p.z - 0.005).normalized()
		var up := t.cross(o).normalized()
		if up.y < 0.0:
			up = -up
		o = up.cross(t).normalized()
		if o.dot(Vector3(p.x, 0.0, p.z - 0.005)) < 0.0:
			o = -o
		var h: Vector2 = half[i]
		if i == 0 or i == n - 1:   # (a domed end: a small ring, then its pole)
			var ax := -t if i == 0 else t
			var pole := [m.put(p + ax * h.y * 0.9, ax, cols[i], Vector2(0.5, along[i]))]
			var small := _ring(m, p + ax * h.y * 0.5, up, o, h * 0.72, ax * 0.9, cols[i], along[i], sides)
			var full := _ring(m, p, up, o, h, ax * 0.2, cols[i], along[i], sides)
			ids.append_array([pole, small, full] if i == 0 else [full, small, pole])
		else:
			ids.append(_ring(m, p, up, o, h, Vector3.ZERO, cols[i], along[i], sides))
	_skin(m, ids)


static func _ring(m: Small.Mk, p: Vector3, up: Vector3, o: Vector3, h: Vector2, lean: Vector3, col: Color, v: float, sides: int) -> Array:
	var ring := []
	for j in sides:
		var a := TAU * j / sides
		var c := cos(a)
		var s := sin(a)
		ring.append(m.put(p + up * c * h.x + o * s * h.y, (up * c / h.x + o * s / h.y).normalized().lerp(lean.normalized(), 0.5 if lean != Vector3.ZERO else 0.0).normalized(),
				col.darkened(0.18 * maxf(0.0, -s)), Vector2(float(j) / sides, v)))
	return ring


# An egg at T's origin, r its half sizes.
static func _egg(m: Small.Mk, T: Transform3D, r: Vector3, col: Color, v: float, lat := 6, lon := 10) -> void:
	var ids := []
	var nb := T.basis
	for i in lat + 1:
		var f := PI * i / lat
		var ring := []
		for j in (1 if i == 0 or i == lat else lon):
			var a := TAU * j / lon
			var d := Vector3(cos(a) * sin(f), -cos(f), sin(a) * sin(f))
			ring.append(m.put(T * (d * r), (nb * (d / r)).normalized(), col, Vector2(float(j) / lon, v)))
		ids.append(ring)
	_skin(m, ids)


# A vertebra: a waisted drum with a rim at each face, wings to the sides, a spine behind pointing down.
static func _vertebra(m: Small.Mk, y: float, pitch: float, r: float, lumbar: bool, i: int) -> void:
	var z := _spine_z(y)
	var up := Vector3(0, 1, (_spine_z(y + 0.01) - _spine_z(y - 0.01)) / 0.02).normalized()
	var fw := Vector3.RIGHT.cross(up).normalized()
	var c := Vector3(0, y, z)
	var h := pitch * 0.42
	var ids := []
	for q: Array in [[-1.0, 0.0, -1.0], [-1.0, 0.8, -1.0], [-0.9, 1.03, -0.35], [-0.6, 0.97, 0.1], [0.0, 0.81, 0.0], [0.6, 0.97, -0.1], [0.9, 1.03, 0.35], [1.0, 0.8, 1.0], [1.0, 0.0, 1.0]]:
		var ring := []
		var rr: float = r * float(q[1])
		for j in (1 if rr < 0.0001 else 14):
			var a := TAU * j / 14
			var d := Vector3.RIGHT * cos(a) * 1.12 + fw * sin(a) * 0.95
			ring.append(m.put(c + up * h * float(q[0]) + d * rr, (d * (1.0 - absf(q[2])) + up * float(q[2])).normalized(), IVORY.lerp(JOINT, absf(q[0])).darkened(0.22 if absf(q[0]) < 0.5 else 0.05), Vector2(j / 14.0, 0.55 - 0.3 * absf(q[0]))))
		ids.append(ring)
	_skin(m, ids)
	# what is left of the disc under it: a dark, narrower collar
	_egg(m, Transform3D(Basis(Vector3.RIGHT, up, -fw), c - up * pitch * 0.5), Vector3(r * 0.8, pitch * 0.2, r * 0.7), GRISTLE.darkened(0.35), 0.1, 3, 10)
	var back := -fw
	var ln := 0.03 if not lumbar else 0.026
	var dn := (back - up * (0.75 if not lumbar else 0.15)).normalized()
	_egg(m, Transform3D(Basis(Vector3.RIGHT, dn, Vector3.RIGHT.cross(dn)), c + back * r * 0.95 + dn * ln * 0.55), Vector3(0.0042, ln * 0.75, 0.008), IVORY.darkened(0.06), 0.4, 5, 8)
	for s: float in [-1.0, 1.0]:
		var w := (Vector3.RIGHT * s + back * 0.7 + up * 0.18).normalized()
		var side := w.cross(up).normalized()
		_egg(m, Transform3D(Basis(side, w, side.cross(w)), c + Vector3.RIGHT * s * r * 0.7 + back * r * 0.75 + w * 0.009), Vector3(0.0055, 0.016 if not lumbar else 0.021, 0.0062), IVORY.darkened(0.04), 0.4, 4, 6)


static func _ribcage(m: Small.Mk) -> void:
	var rng := Small._rng("ribcage smooth")
	# the spine: two lumbar vertebrae it stands on, ten thoracic
	for i in 12:
		var lum := i < 2
		_vertebra(m, 0.013 + 0.0262 * i, 0.0262, lerpf(0.0205, 0.0128, i / 11.0), lum, i)
	# the breastbone: a broad handle with a notch, a narrow body, a pointed tip
	var ids := []
	var prof := [[0.0, 0.013, 0.004], [0.02, 0.02, 0.0052], [0.09, 0.0245, 0.006], [0.19, 0.0215, 0.0058], [0.27, 0.0135, 0.0052], [0.32, 0.0125, 0.0058], [0.45, 0.0148, 0.0054], [0.6, 0.0165, 0.0054],
			[0.74, 0.0172, 0.0052], [0.84, 0.013, 0.0046], [0.9, 0.0072, 0.0036], [0.97, 0.005, 0.003], [1.04, 0.0022, 0.0018]]
	for k in prof.size():
		var q: Array = prof[k]
		var p := _breast(q[0])
		var t := (_breast(q[0] + 0.02) - _breast(q[0] - 0.02)).normalized()
		var fw := t.cross(Vector3.RIGHT).normalized()
		if fw.z < 0.0:
			fw = -fw
		if k == 0:   # (the notch: the top's middle a little lower than its corners)
			ids.append([m.put(p + t * 0.002, -t, JOINT, Vector2(0.5, 0.3))])
		var ring := []
		for j in 20:
			var a := TAU * j / 20
			var c := signf(cos(a)) * pow(absf(cos(a)), 0.8)
			var s := signf(sin(a)) * pow(absf(sin(a)), 0.8)
			var nn := (Vector3.RIGHT * cos(a) / float(q[1]) + fw * sin(a) / float(q[2])).normalized()
			if k == 0:
				nn = (nn - t).normalized()
			ring.append(m.put(p + Vector3.RIGHT * c * float(q[1]) + fw * s * float(q[2]) - t * (0.0035 * absf(c) if k < 2 else 0.0), nn, IVORY.lerp(JOINT, 0.35 + 0.3 * sin(k * 2.0)).darkened(0.16 if sin(a) < 0.0 else 0.0), Vector2(j / 20.0, 0.5 - 0.15 * (k % 2))))
		ids.append(ring)
		if k == prof.size() - 1:
			ids.append([m.put(p + t * 0.003, t, JOINT, Vector2(0.5, 0.3))])
	_skin(m, ids)
	# the ribs, each running on into its cartilage; the last three pairs' join the seventh's
	for s: float in [-1.0, 1.0]:
		var seventh := []
		for i in RIBS:
			var ys := 0.301 - 0.0252 * i
			var zs := _spine_z(ys)
			var w: float = HALF_W[i] * (1.0 + rng.randf_range(-0.012, 0.012))
			var f := i / float(RIBS - 1)
			var drop := lerpf(0.03, 0.054, f) + rng.randf_range(-0.002, 0.002)
			var front := lerpf(0.05, 0.088, minf(1.0, f * 1.5)) - 0.03 * maxf(0.0, f - 0.7)
			var bone := [Vector3(s * 0.011, ys + 0.002, zs - 0.004), Vector3(s * w * 0.42, ys + 0.003, zs - 0.022 * minf(1.0, w / 0.1)), Vector3(s * w * 0.83, ys - drop * 0.18, zs + 0.012),
					Vector3(s * w, ys - drop * 0.48, zs + 0.064 * minf(1.0, w / 0.09)), Vector3(s * w * 0.93, ys - drop * 0.8, lerpf(zs, front, 0.72)), Vector3(s * w * 0.68, ys - drop, front)]
			var to: Vector3
			var k7 := 0.0
			if i < 7:
				to = _breast(0.1 + 0.115 * i) + Vector3(s * (0.021 if i < 2 else 0.0135), 0, -0.001)
			else:   # (onto the seventh's cartilage)
				k7 = 0.62 - 0.2 * (i - 7)
				to = (seventh[int(k7 * (seventh.size() - 1))] as Vector3) + Vector3(0, -0.003, 0)
			var tip: Vector3 = bone[5]
			var mid := tip.lerp(to, 0.5) + Vector3(0, -0.004 if i < 4 else -0.012 * (1.0 - k7), 0.007)
			var path := _spline(bone + [mid, to], 26)
			if i == 6:
				seventh = path.slice(19)
			var half := []
			var cols := []
			var along := []
			for q in path.size():
				var t := float(q) / (path.size() - 1)
				var g := smoothstep(0.69, 0.75, t)   # (where bone turns to cartilage)
				var hh := lerpf(0.0062, 0.0082, smoothstep(0.1, 0.6, t)) * lerpf(0.86, 1.0, minf(1.0, w / 0.12))
				var th := lerpf(0.0052, 0.0044, smoothstep(0.0, 0.3, t))
				hh += 0.0012 * exp(-pow((t - 0.69) / 0.03, 2.0))   # (the bone's end flares a little)
				half.append(Vector2(lerpf(hh, 0.0062, g), lerpf(th, 0.0046, g)) * (1.0 + 0.03 * sin(t * 31.0 + i * 1.7)))
				cols.append(IVORY.lerp(JOINT, 0.5 * smoothstep(0.55, 0.69, t) + 0.6 * smoothstep(0.12, 0.0, t)).lerp(GRISTLE, g))
				along.append(lerpf(0.8, 0.3, maxf(smoothstep(0.1, 0.0, t), g)))
			_sweep(m, path, half, cols, along, 7)
