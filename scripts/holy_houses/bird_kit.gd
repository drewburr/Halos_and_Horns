# The one bird the Heavenly (white doves) and Hellish (black birds) buildings share (Ted, Dec 18: "love the little
# blackbirds, please make the eyes better and give the birds better detail overall"). One smooth body from tail to neck, a
# turned head, a hooked two-part beak, round glossy eyes set in lids (ring, iris, pupil, a glint), wings of layered
# feathers lying on the body, a fanned tail, feathered thighs and toes that bend down round what it stands on.
#   bird(k, feet, face, sc, raven, opts)   feet: where it stands, in the model's own space (already through F());
#       face: where it looks (level); sc 1 = 25 cm from beak to tail
#       opts: "col", "beak", "iris", "leg" colours; "pitch" radians (0 perched, -0.75 pecking); "over": a SurfaceTool that
#       takes every part (a gilt bird)
# Buckets "bk_dark" / "bk_light" / "bk_eye" (holy_houses.gd `_mat` asks material() here). About 620 triangles a dove, 860 a black bird.
extends RefCounted

const RAVEN := Color(0.05, 0.05, 0.062)
const DOVE := Color(0.95, 0.95, 0.94)
# the body's rings, tail to neck: z, middle's height, half width, half height
const BODY := [[-0.122, 0.054, 0.01, 0.008], [-0.1, 0.057, 0.03, 0.023], [-0.058, 0.069, 0.052, 0.046], [-0.005, 0.085, 0.063, 0.06],
	[0.042, 0.106, 0.06, 0.06], [0.075, 0.13, 0.047, 0.05], [0.094, 0.156, 0.036, 0.034]]
const HEAD := Vector3(0, 0.17, 0.104)

static var _mats := {}


static func material(bucket: String) -> Material:
	if not _mats.has(bucket):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.42 if bucket == "bk_dark" else 0.75
		if bucket == "bk_dark":   # (a black bird's blue-violet sheen)
			m.rim_enabled = true
			m.rim = 0.35
			m.rim_tint = 0.3
		elif bucket == "bk_eye":
			m.roughness = 0.06
			m.metallic_specular = 0.8
			m.clearcoat_enabled = true
			m.clearcoat_roughness = 0.02
		if bucket != "bk_eye":
			m.cull_mode = BaseMaterial3D.CULL_DISABLED   # (feathers are single sheets)
		_mats[bucket] = m
	return _mats[bucket]


static func bird(k, feet: Vector3, face: Vector3, sc: float, raven: bool, opts := {}) -> Transform3D:   # (the middle of its bill: x across it, z ahead)
	var over = opts.get("over")
	var st: SurfaceTool = over if over != null else k.st("bk_dark" if raven else "bk_light")
	var est: SurfaceTool = over if over != null else k.st("bk_eye")
	var col: Color = opts.get("col", RAVEN if raven else DOVE)
	var edge := col.lerp(Color(0.3, 0.31, 0.42), 0.62) if raven else col.lerp(Color(0.62, 0.66, 0.74), 0.55)   # (feather edges)
	var deep := col.darkened(0.35) if raven else col.darkened(0.06)
	var beak: Color = opts.get("beak", Color(0.13, 0.12, 0.13) if raven else Color(0.86, 0.58, 0.5))
	var leg: Color = opts.get("leg", Color(0.15, 0.13, 0.13) if raven else Color(0.84, 0.45, 0.42))
	var iris: Color = opts.get("iris", Color(1.0, 0.56, 0.08) if raven else Color(0.62, 0.24, 0.1))
	if over != null:
		edge = col.darkened(0.25)
		deep = col
		beak = col
		leg = col
	var f := Vector3(face.x, 0, face.z).normalized()
	var own := Transform3D(Basis(Vector3.UP.cross(f).normalized(), Vector3.UP, f).scaled(Vector3.ONE * sc), feet)
	var tip := Vector3(0, 0.06, -0.01)
	var xf := own * Transform3D(Basis(Vector3.RIGHT, -float(opts.get("pitch", 0.0))), tip) * Transform3D(Basis(), -tip)
	var seed := absf(sin(feet.x * 12.9 + feet.z * 78.2 + feet.y * 3.1))
	# the body
	k.grp(st)
	var N := 12 if raven else 8
	for i in BODY.size():
		var a: Array = BODY[i]
		var b: Array = BODY[mini(i + 1, BODY.size() - 1)]
		for j in N:
			var t0 := TAU * j / N
			var t1 := TAU * (j + 1) / N
			var p0 := _ring(a, t0)
			var p1 := _ring(a, t1)
			var mid := Vector3(0, a[1], a[0])
			if i == 0:
				k.tri(st, xf * p0, xf * p1, xf * mid, deep, xf.basis * Vector3.FORWARD)
			elif i == BODY.size() - 1 and over != null:   # (the neck's end closed: a metal's backs aren't drawn)
				k.tri(st, xf * p0, xf * p1, xf * mid, col, xf.basis * Vector3.BACK)
			if i < BODY.size() - 1:
				k.quad(st, xf * p0, xf * p1, xf * _ring(b, t1), xf * _ring(b, t0), col, xf.basis * ((p0 + p1) * 0.5 - mid))
	# the head, turned a little to one side
	var hx := xf * Transform3D(Basis(Vector3.UP, (seed - 0.5) * 1.1) * Basis(Vector3.RIGHT, 0.06), HEAD)
	_ball(k, st, hx, Vector3(0.039, 0.037, 0.046), col, 7 if raven else 5, 12 if raven else 9)
	if raven:   # (shaggy hackles under the chin)
		for i in 3:
			var x := (i - 1) * 0.02
			_feather(k, st, [hx * Vector3(x * 0.8, -0.022, 0.02), hx * Vector3(x * 1.1, -0.046, 0.004 - absf(x) * 0.3), hx * Vector3(x * 1.2, -0.07, -0.012 - absf(x) * 0.3)], hx.basis.x.normalized() * 0.0085 * sc, hx.basis.z, col, edge)
	_beak(k, st, hx, beak, raven)
	for sg: float in [-1.0, 1.0]:
		var d := Vector3(sg * 0.86, 0.2, 0.47).normalized()
		var at := Vector3(d.x * 0.039, d.y * 0.037, d.z * 0.046) * 0.93
		var y := (hx.basis * d).normalized()
		var z := y.cross(hx.basis.y.normalized()).normalized()
		var eb := Basis(y.cross(z), y, z)
		var e := (0.95 if raven else 0.85) * sc
		var lid := col.lerp(Color(0.3, 0.28, 0.3), 0.3) if raven else Color(0.8, 0.72, 0.7)
		k.lathe(st, [[0.0134 * e, -0.003 * e, lid], [0.0112 * e, 0.0018 * e], [0.0094 * e, 0.0008 * e]], 8, hx * at, Callable(), eb)
		k.lathe(est, [[0.0098 * e, 0.0, iris.darkened(0.45)], [0.0088 * e, 0.0024 * e, iris], [0.0068 * e, 0.0042 * e, Color(0.015, 0.012, 0.012)], [0.0, 0.0058 * e]], 8, hx * at, Callable(), eb)
		if over == null:   # (a glint, high and to the front)
			var g: Vector3 = hx * at + eb * Vector3(0, 0.0058 * e, 0) + Vector3.UP * 0.0032 * e + (hx.basis.z.normalized()) * 0.0022 * e
			var gx := hx.basis.z.normalized() * 0.0013 * e
			k.quad(est, g - gx - Vector3.UP * 0.0013 * e, g + gx - Vector3.UP * 0.0013 * e, g + gx + Vector3.UP * 0.0013 * e, g - gx + Vector3.UP * 0.0013 * e, Color(1, 1, 1), y)
	# the wings: scapulars, coverts, secondaries, primaries, each row over the next: [root z, angle, tip z, angle, half width, lift]
	for sg: float in [-1.0, 1.0]:
		var rows := []
		for i in 3 if raven else 2:   # (the long primaries, crossing over the tail's root)
			rows.append([-0.045, 0.1 + i * 0.16, -0.172 + i * 0.013, 0.42 + i * 0.2, 0.0095, 0.0022 + i * 0.0008])
		for i in 4 if raven else 3:
			rows.append([0.0, -0.5 + i * 0.3, -0.098 - i * 0.008, -0.22 + i * 0.28, 0.0125, 0.004 + i * 0.0008])
		for i in 4 if raven else 3:
			rows.append([0.036, -0.62 + i * 0.34, -0.034, -0.5 + i * 0.33, 0.0135, 0.0056 + i * 0.0007])
		for i in 3:
			rows.append([0.062, -0.4 + i * 0.42, 0.006, -0.42 + i * 0.44, 0.0165, 0.0068 + i * 0.0007])
		for i in rows.size():
			var r: Array = rows[i]
			var c := col.lerp(edge, 0.12 * float(i % 3)) if i > 2 else deep
			var pts := []
			for t: float in [0.0, 0.62, 1.0]:   # (the root let into the body, the tip lying on the row behind)
				pts.append(xf * _skin(lerpf(r[0], r[2], t), lerpf(r[1], r[3], t), -0.002 if t == 0.0 else float(r[5]), sg))
			var mid := _skin(lerpf(r[0], r[2], 0.5), lerpf(r[1], r[3], 0.5), 0.0, sg)
			var out := xf.basis * (mid - Vector3(0, _at(mid.z)[1], mid.z))
			var along: Vector3 = (pts[2] - pts[0]).normalized()
			_feather(k, st, pts, along.cross(out.normalized()).normalized() * float(r[4]) * sc, out, c, edge, over != null)
	# the tail: five feathers fanned, the middle one longest and on top
	for i: int in [0, 4, 1, 3, 2]:
		var a := (i - 2) * (0.13 if raven else 0.1)
		var ln := 0.135 - absf(i - 2) * (0.017 if raven else 0.006)
		var y := 0.058 + (2 - absf(i - 2)) * 0.0016
		var d := Vector3(sin(a), -0.2, -cos(a)).normalized()
		var r0 := Vector3(sin(a) * 0.02, y, -0.1)
		_feather(k, st, [xf * r0, xf * (r0 + d * ln * 0.7), xf * (r0 + d * ln)], xf.basis.x.normalized() * 0.0135 * sc, xf.basis.y, deep.lerp(edge, 0.1 * (i % 2)), edge, over != null)
	# the legs: feathered thighs out of the belly, scaled shanks, three toes before and one behind, claws
	for sg: float in [-1.0, 1.0]:
		var hip := Vector3(sg * 0.026, 0.056, 0.0)
		var ank := Vector3(sg * 0.026, 0.0085, 0.006)
		k.lathe(st, [[0.0055 * sc, -0.024 * sc, deep], [0.019 * sc, 0.012 * sc]], 6, own * hip, Callable(), own.basis.orthonormalized())
		k.bar(st, own * (hip - Vector3.UP * 0.014), own * ank, 0.0044 * sc, leg, 5, false)
		for t: float in [-0.5, 0.0, 0.5, PI]:
			var d := Vector3(sin(t), 0, cos(t))
			var ln := 0.03 if t < 1.0 else 0.02
			var kn := ank + d * ln * 0.55 + Vector3.UP * 0.001
			var en := ank + d * ln - Vector3.UP * 0.0065
			k.bar(st, own * ank, own * kn, 0.0036 * sc, leg, 3, false)
			k.bar(st, own * kn, own * en, 0.0031 * sc, leg, 3, false)
			k.lathe(st, [[0.0027 * sc, 0.0, leg.darkened(0.5)], [0.0, 0.0125 * sc]], 3, own * en, Callable(), _yb(own.basis * (d * 0.75 - Vector3.UP)))
	return hx * Transform3D(Basis(), Vector3(0, -0.006, 0.052))


static func _ring(r: Array, t: float) -> Vector3:
	return Vector3(cos(t) * float(r[2]), float(r[1]) + sin(t) * float(r[3]), float(r[0]))


# The body's ring at any z (past its ends: the end's).
static func _at(z: float) -> Array:
	for i in BODY.size() - 1:
		var a: Array = BODY[i]
		var b: Array = BODY[i + 1]
		if z <= b[0]:
			var t := clampf((z - float(a[0])) / (float(b[0]) - float(a[0])), 0.0, 1.0)
			return [z, lerpf(a[1], b[1], t), maxf(lerpf(a[2], b[2], t), 0.017), maxf(lerpf(a[3], b[3], t), 0.013)]
	return BODY[-1]


# A place on the body's side sg, `a` radians up from level, `lift` off it.
static func _skin(z: float, a: float, lift: float, sg: float) -> Vector3:
	var r := _at(z)
	return Vector3(sg * cos(a) * (float(r[2]) + lift), float(r[1]) + sin(a) * (float(r[3]) + lift), z)


# A feather: root, widest, tip along its shaft; w half its width; a raised shaft, pale at the edges. "both": its underside too (for
# a bird in the building's own metal, whose material hides backs; the bird materials draw both sides).
static func _feather(k, st: SurfaceTool, p: Array, w: Vector3, out: Vector3, col: Color, edge: Color, both := false) -> void:
	var n := out.normalized() * w.length() * 0.16
	var a0: Vector3 = p[0]
	var a1: Vector3 = p[1]
	var a2: Vector3 = p[2]
	for o: Vector3 in [out, -out] if both else [out]:
		k.grp(st)
		for sg: float in [-1.0, 1.0]:
			var e0 := a0 + w * 0.7 * sg
			var e1 := a1 + w * sg
			_vtri(st, [a0 + n, e0, e1], [col, edge, edge], o)
			_vtri(st, [a0 + n, e1, a1 + n], [col, edge, col], o)
			_vtri(st, [a1 + n, e1, a2], [col, edge, edge], o)


static func _vtri(st: SurfaceTool, v: Array, c: Array, out: Vector3) -> void:
	var o := [0, 1, 2] if ((v[1] - v[0]) as Vector3).cross(v[2] - v[0]).dot(out) < 0.0 else [0, 2, 1]
	for i: int in o:
		st.set_color(c[i])
		st.set_uv(Vector2.ZERO)
		st.add_vertex(v[i])


static func _ball(k, st: SurfaceTool, xf: Transform3D, r: Vector3, col: Color, lat: int, lon: int) -> void:
	k.grp(st)
	for i in lat:
		var a0 := -PI * 0.5 + PI * i / lat
		var a1 := -PI * 0.5 + PI * (i + 1) / lat
		for j in lon:
			var b0 := TAU * j / lon
			var b1 := TAU * (j + 1) / lon
			var q := []
			for e: Array in [[a0, b0], [a0, b1], [a1, b1], [a1, b0]]:
				q.append(xf * (Vector3(cos(e[0]) * cos(e[1]), sin(e[0]), cos(e[0]) * sin(e[1])) * r))
			var out: Vector3 = (q[0] + q[1] + q[2] + q[3]) * 0.25 - xf.origin
			if i > 0:
				k.tri(st, q[0], q[1], q[2], col, out)
			if i < lat - 1:
				k.tri(st, q[0], q[2], q[3], col, out)
			elif i == lat - 1:
				pass


# Two mandibles: the upper ridged and bent down over the lower at its tip.
static func _beak(k, st: SurfaceTool, hx: Transform3D, col: Color, raven: bool) -> void:
	var ln := 0.062 if raven else 0.036
	var wd := 0.0135 if raven else 0.0085
	var ht := 0.017 if raven else 0.0085
	var root := Vector3(0, -0.004, 0.037)
	# [along, drop, width, height] for the upper, then the lower
	for part: Array in [[[0.0, 0.0, 1.0, 1.0], [0.5, 0.03, 0.72, 0.85], [0.84, 0.12, 0.36, 0.5], [1.0, 0.3, 0.0, 0.0]], [[0.0, 0.0, 0.85, -0.5], [0.55, 0.0, 0.55, -0.38], [0.9, 0.06, 0.0, 0.0]]]:
		var lower: bool = part[0][3] < 0.0
		var c := col.darkened(0.25) if lower else col
		k.grp(st)
		for i in part.size() - 1:
			var ra := _bill(part[i], root, ln, wd, ht)
			var rb := _bill(part[i + 1], root, ln, wd, ht)
			for j in 4:
				var j1 := (j + 1) % 4
				var out: Vector3 = hx.basis * ((ra[j] + ra[j1]) * 0.5 - (ra[0] + ra[1] + ra[2] + ra[3]) * 0.25)
				if i == part.size() - 2:
					k.tri(st, hx * ra[j], hx * ra[j1], hx * rb[0], c, out)
				else:
					k.quad(st, hx * ra[j], hx * ra[j1], hx * rb[j1], hx * rb[j], c, out)


static func _bill(e: Array, root: Vector3, ln: float, wd: float, ht: float) -> Array:
	var o := root + Vector3(0, -float(e[1]) * ht * 1.5, float(e[0]) * ln)
	var w: float = e[2] * wd
	var h: float = e[3] * ht
	return [o + Vector3(w, 0, 0), o + Vector3(w * 0.45, h * 0.8, 0), o + Vector3(-w * 0.45, h * 0.8, 0), o + Vector3(-w, 0, 0)]


static func _yb(y: Vector3) -> Basis:
	y = y.normalized()
	var x := (Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.BACK).cross(y).normalized()
	return Basis(x, y, x.cross(y))
