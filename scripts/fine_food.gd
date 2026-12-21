# The kitchen's food, close-up quality (Ted, Dec 20: "Please rework 3 - 28"). Each function writes one thing into the "x_"
# buckets of k (fine_kit.gd: read its header), standing on the origin; FK.place(k, xf, func(kk): ...) puts it somewhere.
# `lod` 1 is the lighter one a crate holds a dozen of. refined_kitchen.gd and refined_dungeon.gd put these into models.
# The "bite" E action eats strongly coloured pieces: food keeps its colours, plates and bones stay pale.
extends RefCounted

const FK = preload("res://scripts/fine_kit.gd")

const TOMATO := Color(0.84, 0.11, 0.07)
const CARROT := Color(0.96, 0.49, 0.09)
const ONION := Color(0.84, 0.56, 0.27)
const POTATO := Color(0.83, 0.66, 0.38)
const LEAF := Color(0.36, 0.55, 0.16)
const TOPS := Color(0.24, 0.52, 0.13)
const CHEESE := Color(0.98, 0.79, 0.27)
const CRUST := Color(0.8, 0.5, 0.19)
const CRUMB := Color(0.97, 0.88, 0.68)
const BEEF := Color(0.45, 0.25, 0.14)
const RAWBEEF := Color(0.74, 0.17, 0.16)
const BONE := Color(0.94, 0.91, 0.82)


static func _wave(d: Vector3, s: float) -> float:   # (a smooth lumpiness over a round thing: -1..1 about)
	return 0.5 * sin(d.x * 3.1 + s * 9.0) * cos(d.z * 2.7 + s * 5.0) + 0.3 * sin(d.y * 4.3 + d.x * 2.0 + s * 17.0) + 0.2 * cos(d.z * 6.1 - d.y * 3.0 + s * 3.0)


# A leaf or blade from `at`: along dir, its face toward `face`, len long, wide across at its widest; curl bends its tip down
# toward -face, cup lifts its sides toward face, frill ruffles its rim. shape(v) -> its width along (0..1), or a pointed oval.
static func leaf(k: Dictionary, at: Vector3, dir: Vector3, face: Vector3, len: float, wide: float, col: Color, curl := 0.4, cup := 0.25, frill := 0.0,
		rows := 6, cols := 4, seed := 0.0, shape := Callable()) -> void:
	var f := (face - dir.normalized() * face.dot(dir.normalized())).normalized()
	var sd := dir.normalized().cross(f)
	var mid := []
	var d := dir.normalized()
	var p := at
	var norms := []
	for i in rows + 1:
		mid.append(p)
		var a := curl * float(i) / rows
		var dd := d.rotated(sd, a) if (d.rotated(sd, 0.1)).dot(f) < 0.0 else d.rotated(sd, -a)
		norms.append(sd.cross(dd) if sd.cross(dd).dot(f) > 0.0 or a > PI * 0.5 else dd.cross(sd))
		p += dd * len / rows
	FK.sheet(FK.s(k, "x_leaf"), rows, cols, func(i: int, j: int) -> Array:
		var v := float(i) / rows
		var x := float(j) / cols * 2.0 - 1.0
		var w: float = float(shape.call(v)) if shape.is_valid() else pow(sin(PI * clampf(v * 0.94 + 0.05, 0.0, 1.0)), 0.8) * (1.0 - 0.35 * v)
		var n: Vector3 = norms[i]
		var q: Vector3 = (mid[i] as Vector3) + sd * x * w * wide * 0.5 + n * (cup * wide * 0.5 * w * x * x)
		if frill > 0.0:
			q += n * frill * absf(x) * absf(x) * (0.25 + v) * sin(v * 23.0 + signf(x) * 1.7 + seed * 40.0) + (n * frill * 0.8 * sin(x * 9.0 + seed * 30.0) * smoothstep(0.7, 1.0, v))
		return [q, col, Vector2(x, v)], false, seed)


# ---------------------------------------------------------------- vegetables

# A tomato: ribbed shoulders round a dimple, a star of sepals curling off it, a snapped stalk.
static func tomato(k: Dictionary, r := 0.27, h := 0.47, seed := 0.1, lod := 0) -> void:
	var n := 40 if lod == 0 else 20
	var prof := FK.curve([[0.0, h * 0.035, TOMATO], [r * 0.22, h * 0.012], [r * 0.55, 0.0], [r * 0.86, h * 0.17], [r, h * 0.45], [r * 0.93, h * 0.72], [r * 0.68, h * 0.92], [r * 0.38, h * 0.965], [r * 0.14, h * 0.9], [0.0, h * 0.86]],
			3 if lod == 0 else 1)
	FK.turn(FK.s(k, "x_tomato"), prof, n, seed, func(v: float, a: float) -> float:
		return 1.0 + 0.045 * smoothstep(0.3, 0.9, v) * cos(a * 5.0 + seed * 9.0) + 0.02 * sin(a * 2.0 + seed * 20.0) + 0.018 * cos(a * 9.0 + seed * 3.0) * smoothstep(0.5, 0.95, v))
	var c := Vector3(0, h * 0.885, 0)
	for i in 5:
		var a := TAU * i / 5.0 + 0.4 + 0.25 * sin(i * 2.3 + seed * 11.0)
		var out := Vector3(cos(a), 0, sin(a))
		leaf(k, c, (out * 0.75 + Vector3.UP * 0.75).normalized(), (Vector3.UP - out * 0.6).normalized(), r * (0.62 + 0.1 * sin(i * 5.0 + seed)), r * 0.17, Color(0.27, 0.5, 0.14, 0.12), 1.7 + 0.4 * sin(i * 3.0), 0.5, 0.0,
				5 if lod == 0 else 2, 2, seed + i * 0.1, func(v: float) -> float: return (1.0 - v) * (0.55 + 1.4 * v) + 0.04)
	FK.sweep(FK.s(k, "x_moist"), [c - Vector3.UP * 0.01, c + Vector3(0.004, r * 0.13, 0), c + Vector3(0.018, r * 0.27, 0.008)], [r * 0.045, r * 0.036, r * 0.042], Color(0.34, 0.45, 0.16, 0.2), 7 if lod == 0 else 5, seed)


# A slice of one, h thick: pockets of jelly and seeds on both faces.
static func tomato_slice(k: Dictionary, r := 0.245, h := 0.05, seed := 0.3, n := 32) -> void:
	var rad := func(_v: float, a: float) -> float: return 1.0 + 0.02 * cos(a * 5.0 + seed * 7.0) + 0.012 * sin(a * 3.0 + seed)
	var st := FK.s(k, "x_cut_tomato")
	FK.disc(st, r * 0.985, h, TOMATO, n, true, seed, rad)
	FK.disc(st, r * 0.985, 0.0, TOMATO, n, false, seed, rad)
	FK.turn(FK.s(k, "x_tomato"), [[r * 0.985, 0.0, TOMATO], [r, h * 0.3], [r, h * 0.7], [r * 0.985, h]], n, seed, rad, Callable(), 0.4, 0.6)


# A carrot, point down on the origin, h tall to its shoulder, its leafy top above.
static func carrot(k: Dictionary, h := 0.7, r := 0.11, seed := 0.2, lod := 0, top := true) -> void:
	var prof := FK.curve([[0.0, 0.0, CARROT], [r * 0.1, h * 0.012], [r * 0.24, h * 0.09], [r * 0.5, h * 0.3], [r * 0.78, h * 0.6], [r * 0.97, h * 0.84], [r * 0.98, h * 0.93], [r * 0.72, h * 0.985], [r * 0.3, h * 0.99], [0.0, h * 0.965]],
			4 if lod == 0 else 1)
	FK.turn(FK.s(k, "x_carrot"), prof, 26 if lod == 0 else 12, seed, func(v: float, a: float) -> float:
		return 1.0 + 0.03 * sin(v * 31.0 + seed * 9.0) * sin(a + v * 9.0) + 0.035 * sin(a * 2.0 + v * 6.0 + seed * 5.0) + 0.02 * sin(v * 64.0 + a * 2.0))
	if not top:
		return
	var c := Vector3(0, h * 0.965, 0)
	var stems := 6 if lod == 0 else 4
	for i in stems:
		var a := TAU * i / stems + seed * 6.0
		var out := Vector3(cos(a), 0, sin(a))
		var L := r * (2.35 + 0.35 * sin(i * 2.7 + seed * 5.0))
		var lean := 0.24 + 0.3 * float(i % 3) / 2.0
		var pts := [c + out * r * 0.12]
		for j in 3:
			var t := (j + 1) / 3.0
			pts.append(c + out * (r * 0.12 + L * lean * t * t) + Vector3.UP * L * t * (1.0 - 0.18 * t * lean * 2.0))
		FK.sweep(FK.s(k, "x_moist"), pts, [r * 0.075, r * 0.055, r * 0.04, r * 0.015], Color(0.42, 0.6, 0.2, 0.25), 5 if lod == 0 else 3, seed)
		# feathery leaflets in pairs up the stem, smaller to the tip
		var pairs := 5 if lod == 0 else 2
		for j in pairs:
			var t := lerpf(0.42, 1.0, j / float(pairs - 1))
			var q0 := int(t * 2.999)
			var p: Vector3 = (pts[q0] as Vector3).lerp(pts[q0 + 1], t * 3.0 - q0)
			var up: Vector3 = ((pts[q0 + 1] as Vector3) - pts[q0]).normalized()
			var sd: Vector3 = up.cross(out).normalized()
			for s: float in [-1.0, 1.0]:
				var ln := r * (0.95 - 0.35 * t) * (1.35 if lod > 0 else 1.0)
				leaf(k, p, (sd * s * 0.8 + up * 0.75 + out * 0.12).normalized(), (out + up * 0.3).normalized(), ln, ln * 0.62, TOPS.lightened(0.06 * (j % 2)), 0.6, 0.2, r * 0.05, 4 if lod == 0 else 2, 2, seed + 0.07 * (i * 5 + j),
						func(v: float) -> float: return (0.35 + 0.65 * absf(sin(v * PI * 3.3 + 0.5))) * sin(PI * minf(v * 0.9 + 0.12, 1.0)))


# A coin of carrot lying flat.
static func carrot_coin(k: Dictionary, r := 0.1, h := 0.05, seed := 0.4, n := 22) -> void:
	var rad := func(_v: float, a: float) -> float: return 1.0 + 0.03 * sin(a * 3.0 + seed * 9.0) + 0.012 * sin(a * 7.0)
	FK.disc(FK.s(k, "x_cut_carrot"), r * 0.96, h, CARROT, n, true, seed, rad)
	FK.disc(FK.s(k, "x_cut_carrot"), r * 0.96, 0.0, CARROT, n, false, seed + 0.1, rad)
	FK.turn(FK.s(k, "x_carrot"), [[r * 0.96, 0.0, CARROT], [r, h * 0.2], [r, h * 0.8], [r * 0.96, h]], n, seed, rad, Callable(), 0.55, 0.62)


# An onion: a squat bulb in dry skin, a twisted papery neck splitting at its tip, a beard of roots.
static func onion(k: Dictionary, r := 0.27, h := 0.6, seed := 0.15, lod := 0) -> void:
	var prof := FK.curve([[0.0, h * 0.03, ONION], [r * 0.2, h * 0.012], [r * 0.66, h * 0.085], [r * 0.97, h * 0.29], [r * 0.97, h * 0.44], [r * 0.7, h * 0.62], [r * 0.34, h * 0.75], [r * 0.18, h * 0.85], [r * 0.15, h * 0.93], [r * 0.1, h * 0.96], [0.0, h * 0.95]],
			3 if lod == 0 else 1)
	FK.turn(FK.s(k, "x_onion"), prof, 36 if lod == 0 else 18, seed, func(v: float, a: float) -> float:
		return 1.0 + 0.02 * sin(a * 3.0 + seed * 9.0) + 0.05 * smoothstep(0.72, 0.9, v) * sin(a * 5.0 + v * 14.0) + 0.012 * sin(a * 13.0 + seed))
	# the neck's torn ends
	var ends := 5 if lod == 0 else 3
	for i in ends:
		var a := TAU * i / ends + seed * 5.0
		var out := Vector3(cos(a), 0, sin(a))
		leaf(k, Vector3(0, h * 0.89, 0) + out * r * 0.1, (Vector3.UP + out * (0.15 + 0.3 * (i % 2))).normalized(), out, h * (0.1 + 0.03 * (i % 3)), r * 0.2, Color(0.8, 0.62, 0.36, 0.05), 0.5, -0.3, r * 0.03, 3 if lod == 0 else 2, 2, seed,
				func(v: float) -> float: return 1.0 - 0.85 * v)
	if lod == 0:
		for i in 16:
			var a := i * 2.4 + seed
			var ln := r * (0.16 + 0.1 * sin(i * 3.7))
			var d := Vector3(cos(a), 0, sin(a))
			FK.sweep(FK.s(k, "x_moist"), [Vector3(0, h * 0.024, 0) + d * r * 0.08, d * (r * 0.1 + ln * 0.5) + Vector3(0, 0.006, 0), d * (r * 0.1 + ln) + Vector3(0, 0.003, 0).rotated(Vector3.UP, a)], [0.0035, 0.003, 0.0012],
					Color(0.6, 0.46, 0.3, 0.05), 3, seed)


# One ring of a cut onion, lying flat.
static func onion_ring(k: Dictionary, r := 0.14, h := 0.035, seed := 0.5, thick := 0.24) -> void:
	var ri := r * (1.0 - thick)
	var c := Color(0.96, 0.94, 0.88)
	var rad := func(_v: float, a: float) -> float: return 1.0 + 0.03 * sin(a * 2.0 + seed * 9.0) + 0.012 * sin(a * 5.0)
	var skin := Color(0.9, 0.83, 0.68)
	FK.turn(FK.s(k, "x_cut_onion"), [[ri, 0.0, c], [r * 0.985, 0.0], [r, h * 0.35, skin, true], [r, h * 0.65], [r * 0.985, h, c, true], [lerpf(ri, r, 0.5), h * 1.03], [ri, h], [ri, 0.0, c, true]], 36, seed, rad)


# A potato lying on the origin: lumpy, eyes sunk in it. r its half sizes.
static func potato(k: Dictionary, r := Vector3(0.22, 0.29, 0.25), seed := 1.0, lod := 0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(seed * 310.0) + 3
	var eyes := []
	for i in 9 if lod == 0 else 4:
		eyes.append([Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.85, 0.85), rng.randf_range(-1, 1)).normalized(), rng.randf_range(0.14, 0.2)])
	var dent := func(d: Vector3) -> float:   # (how far into an eye: 0..1)
		var e := 0.0
		for q: Array in eyes:
			var off: Vector3 = d - (q[0] as Vector3)
			off.y *= 1.9   # (a slit with a brow over it)
			e = maxf(e, 1.0 - smoothstep(0.0, float(q[1]), off.length()))
		return e
	FK.place(k, Transform3D(Basis(), Vector3(0, r.y, 0)), func(kk: Dictionary) -> void:
		FK.egg(FK.s(kk, "x_potato"), r, func(d: Vector3) -> Color: return POTATO.lerp(Color(0.4, 0.27, 0.15), float(dent.call(d))),
				26 if lod == 0 else 11, 34 if lod == 0 else 15, fposmod(seed * 0.137, 1.0), func(d: Vector3) -> float: return 0.055 * _wave(d, seed) - 0.07 * float(dent.call(d))))


# A piece cut off one: a pale chunk with a strip of skin left on.
static func potato_chunk(k: Dictionary, c: Vector3, size: Vector3, bas := Basis(), seed := 0.2) -> void:
	FK.chunk(FK.s(k, "x_moist"), c, size, size.y * 0.13, Color(0.95, 0.85, 0.55, 0.45), bas, seed, 3, 0.012)


# Mash: a spooned mound, its swirl still in it, a pat of butter going soft on top.
static func mash(k: Dictionary, r := 0.24, h := 0.15, seed := 0.3, lod := 0) -> void:
	var c := Color(0.97, 0.88, 0.6, 0.35)
	var prof := FK.curve([[0.0, 0.0, c], [r * 0.88, 0.0], [r * 0.98, h * 0.1], [r * 0.92, h * 0.33], [r * 0.74, h * 0.6], [r * 0.52, h * 0.82], [r * 0.34, h * 0.95], [r * 0.17, h * 0.93], [0.0, h * 0.89]], 4 if lod == 0 else 2)
	FK.turn(FK.s(k, "x_moist"), prof, 44 if lod == 0 else 28, seed, func(v: float, a: float) -> float:
		return 1.0 + 0.07 * sin(a * 3.0 + v * 16.0 + seed) * smoothstep(0.1, 0.5, v) + 0.03 * sin(a * 7.0 + v * 9.0) + 0.04 * sin(a * 2.0),
			func(v: float, a: float) -> float: return h * 0.1 * sin(a + v * 26.0) * smoothstep(0.35, 0.6, v) * (1.0 - smoothstep(0.93, 1.0, v)))
	FK.chunk(FK.s(k, "x_moist"), Vector3(0.01, h * 0.95, 0.0), Vector3(0.085, 0.034, 0.08), 0.012, Color(1.0, 0.84, 0.32, 0.8), Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, 0.12), 0.6)


# A head of lettuce: a pale heart, two rings of cupped, blistered, frilled leaves opening round it.
static func lettuce(k: Dictionary, r := 0.34, h := 0.6, seed := 0.1, lod := 0) -> void:
	FK.place(k, Transform3D(Basis(), Vector3(0, h * 0.44, 0)), func(kk: Dictionary) -> void:
		FK.egg(FK.s(kk, "x_leaf"), Vector3(r * 0.62, h * 0.42, r * 0.62), Color(0.72, 0.86, 0.36, 0.4), 12 if lod == 0 else 7, 20 if lod == 0 else 11, seed, func(d: Vector3) -> float: return 0.05 * sin(atan2(d.z, d.x) * 4.0 + d.y * 5.0)))
	var rings := [[4, 0.46, 1.04, 0.02], [5, 0.64, 1.03, 0.1], [6, 0.78, 0.92, 0.24]]
	for q in rings.size():
		var n: int = rings[q][0]
		if lod > 0:
			n = [0, 4, 5][q]
		for i in n:
			var a := TAU * (i + 0.5 * (q % 2)) / n + seed * 5.0 + 0.15 * sin(i * 3.1)
			var out := Vector3(cos(a), 0, sin(a))
			var sd := out.cross(Vector3.UP)
			var tall: float = h * float(rings[q][2]) * (1.0 + 0.05 * sin(i * 2.3 + q))
			var reach: float = r * float(rings[q][1])
			var flop: float = r * float(rings[q][3])
			var col := LEAF.lerp(Color(0.6, 0.78, 0.28), 0.6 - 0.28 * q)
			col.a = 0.85
			var rows := 12 if lod == 0 else 5
			var cols := 18 if lod == 0 else 6
			var fr := r * (0.075 if lod == 0 else 0.06)
			var sdv := seed + 0.13 * i + 0.31 * q
			FK.sheet(FK.s(k, "x_leaf"), rows, cols, func(ri: int, ci: int) -> Array:
				var v := float(ri) / rows
				var x := float(ci) / cols * 2.0 - 1.0
				var half := (0.35 + 0.95 * sin(PI * minf(v * 0.62 + 0.1, 1.0))) * (1.0 - 0.3 * pow(v, 6.0))   # (radians round the head)
				var rr := reach * (0.45 + 0.75 * sin(PI * minf(v * 0.72 + 0.04, 1.0))) + flop * v * v * v
				var th := x * half
				var y := tall * (v - 0.12 * v * v) * (1.0 - 0.13 * x * x * v) - flop * 0.35 * pow(v, 5.0)
				var edge := maxf(absf(x), v)
				var ruffle := fr * smoothstep(0.55, 1.0, edge) * sin((x * 7.0 if v > absf(x) else v * 8.5 * signf(x)) + sdv * 30.0) + fr * 0.25 * sin(x * 5.0 + v * 9.0 + sdv * 11.0)
				return [out * cos(th) * (rr + ruffle) + sd * sin(th) * (rr + ruffle) + Vector3.UP * maxf(y + ruffle * 0.5 * v, 0.004), col, Vector2(x, v)], false, sdv)


# A leaf lying loose, about 2 r across: ruffled all round its rim.
static func lettuce_leaf(k: Dictionary, r := 0.28, seed := 0.4, lift := 0.03, n := 11) -> void:
	var col := Color(LEAF.r, LEAF.g, LEAF.b, 0.8)
	FK.sheet(FK.s(k, "x_leaf"), n, n + 1, func(i: int, j: int) -> Array:
		var v := float(i) / n
		var x := float(j) / (n + 1) * 2.0 - 1.0
		var w := pow(sin(PI * clampf(v * 0.86 + 0.09, 0.0, 1.0)), 0.55)
		var edge := maxf(absf(x), absf(v * 2.0 - 1.0))
		var wavy := 1.0 + 0.05 * sin(v * 17.0 + signf(x) * 2.0 + seed * 30.0) * absf(x)
		var y := lift * (0.35 + 0.65 * smoothstep(0.45, 1.0, edge) * (0.5 + 0.5 * sin((v * 15.0 * signf(x) if absf(x) > 0.55 else x * 12.0) + seed * 20.0))) + lift * 0.5 * (1.0 - x * x) * sin(PI * v)
		return [Vector3(x * w * wavy * r * 0.98, maxf(y, 0.003), (0.5 - v) * -2.0 * r * (1.0 - 0.1 * x * x)), col, Vector2(x, v)], false, seed)


# ---------------------------------------------------------------- cheese

# A flat face with round holes: `poly` its outline, `holes` [[Vector2 middle, radius], ...] well inside it, map(p) -> where a
# point of it is. Triangles face `out`. bowls > 0: each hole is a bowl that deep (a share of its radius) along -out.
static func _holed(st: SurfaceTool, poly: Array, holes: Array, map: Callable, out: Vector3, col: Color, seed := 0.0, bowls := 0.75, step := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in poly.size():
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % poly.size()]
		var cuts := maxi(1, int(ceil(a.distance_to(b) / step))) if step > 0.0 else 1
		for j in cuts:
			pts.append(a.lerp(b, float(j) / cuts))
	var sides := 18
	for h: Array in holes:
		for j in sides:
			var a := TAU * j / sides
			pts.append((h[0] as Vector2) + Vector2(cos(a), sin(a)) * float(h[1]) * (1.0 + 0.07 * sin(a * 2.0 + float(h[1]) * 200.0)))
	var tris := Geometry2D.triangulate_delaunay(pts)
	FK.grp(st, seed)
	var at := func(p: Vector2, deep := 0.0) -> Array: return [(map.call(p) as Vector3) - out * deep, col.darkened(minf(deep * 5.0, 0.3)), p]
	for t in range(0, tris.size(), 3):
		var m := (pts[tris[t]] + pts[tris[t + 1]] + pts[tris[t + 2]]) / 3.0
		var skip := false
		for h: Array in holes:
			if m.distance_to(h[0]) < float(h[1]) * 0.9:
				skip = true
		if not skip:
			FK.tri(st, at.call(pts[tris[t]]), at.call(pts[tris[t + 1]]), at.call(pts[tris[t + 2]]), out)
	if bowls <= 0.0:
		return
	for h: Array in holes:
		FK.grp(st, seed)
		var c: Vector2 = h[0]
		var r: float = h[1]
		var rows := 4
		for i in rows:
			for j in sides:
				var q := []
				for e: Array in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]:
					var f := PI * 0.5 * float(e[0]) / rows
					var a := TAU * (int(e[1]) % sides) / sides
					q.append(at.call(c + Vector2(cos(a), sin(a)) * r * cos(f) * (1.0 + 0.07 * sin(a * 2.0 + r * 200.0)), r * bowls * sin(f)))
				FK.tri(st, q[0], q[1], q[2], out)
				if i < rows - 1:
					FK.tri(st, q[0], q[2], q[3], out)


# A wedge of cheese on the origin: its point toward -x, its waxed rind at +x, holes in its cut faces.
static func cheese_wedge(k: Dictionary, len := 0.72, w := 0.52, h := 0.36, seed := 0.21, lod := 0) -> void:
	var st := FK.s(k, "x_cheese")
	var a := Vector2(-len * 0.5, 0.0)
	var b := Vector2(len * 0.43, -w * 0.5)
	var c := Vector2(len * 0.43, w * 0.5)
	var arc := []
	var steps := 8 if lod == 0 else 4
	for i in steps + 1:
		var t := float(i) / steps * 2.0 - 1.0
		arc.append(Vector2(lerpf(len * 0.43, len * 0.5, 1.0 - t * t), t * w * 0.5))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(seed * 1000.0)
	var side := a.distance_to(c)
	var spread := func(n: int, wide: float, tall: float, lo: float, hi: float, margin: float) -> Array:
		var out := []
		for tries in 60:
			if out.size() >= n:
				break
			var r := h * rng.randf_range(lo, hi)
			var p := Vector2(rng.randf_range(r + margin, wide - r - margin), rng.randf_range(r + 0.02, tall - r - 0.02))
			if out.all(func(q): return p.distance_to(q[0]) > r + float(q[1]) + 0.015):
				out.append([p, r])
		return out
	# the two cut sides: x along from the point, y up
	for s: float in [-1.0, 1.0]:
		var e := c if s > 0.0 else b
		var dir := (e - a).normalized()
		var nrm := Vector3(-dir.y, 0, dir.x) * s
		var holes: Array = spread.call(7 if lod == 0 else 3, side, h, 0.05, 0.15, side * 0.1)
		_holed(st, [Vector2(0, 0), Vector2(side, 0), Vector2(side, h), Vector2(0, h)], holes, func(p: Vector2) -> Vector3: return Vector3(a.x + dir.x * p.x, p.y, a.y + dir.y * p.x), nrm, CHEESE, seed + s * 0.1, 0.8)
	# top and underside
	var top := [a] + arc
	var rin := []
	for i in 40:
		if rin.size() >= (4 if lod == 0 else 1):
			break
		var r := h * rng.randf_range(0.06, 0.13)
		var p := Vector2(rng.randf_range(-len * 0.1, len * 0.36), 0.0)
		p.y = rng.randf_range(-1.0, 1.0) * maxf(0.0, (p.x - a.x) / (len * 0.93) * w * 0.5 - r - 0.035)
		if p.x + r < len * 0.42 and rin.all(func(q): return p.distance_to(q[0]) > r + float(q[1]) + 0.02):
			rin.append([p, r])
	_holed(st, top, rin, func(p: Vector2) -> Vector3: return Vector3(p.x, h, p.y), Vector3.UP, CHEESE.lightened(0.04), seed, 0.8)
	_holed(st, top, [], func(p: Vector2) -> Vector3: return Vector3(p.x, 0.0, p.y), Vector3.DOWN, CHEESE.darkened(0.12), seed)
	# the rind: a band of wax, its edges a little proud
	var wax := Color(0.8, 0.42, 0.1, 0.0)
	FK.sheet(st, 4, steps, func(i: int, j: int) -> Array:
		var q: Vector2 = arc[j]
		var y: float = [0.0, 0.012, h * 0.5, h - 0.012, h][i]
		var o := 0.0 if i == 0 or i == 4 else 0.006
		return [Vector3(q.x + o, y, q.y), wax, Vector2(float(j) / steps, y)], true, seed)


# A slice, s across and th thick, holes right through it (none: a melting one: `drape` how far its corners hang, past `on`
# from the middle).
static func cheese_slice(k: Dictionary, s := 0.62, th := 0.022, seed := 0.4, drape := 0.0, on := 0.2, holes := 4) -> void:
	var st := FK.s(k, "x_cheese")
	var hs := s * 0.5
	var rr := s * 0.045
	var poly := []
	for q in 4:
		for i in 4:
			var a := PI * 0.5 * q + PI * 0.5 * i / 3.0
			poly.append(Vector2((hs - rr) * (1.0 if q == 0 or q == 3 else -1.0) + cos(a) * rr, (hs - rr) * (1.0 if q < 2 else -1.0) + sin(a) * rr))
	if drape <= 0.0:
		var rng := RandomNumberGenerator.new()
		rng.seed = int(seed * 900.0)
		var hl := []
		for tries in 50:
			if hl.size() >= holes:
				break
			var r := s * rng.randf_range(0.035, 0.085)
			var p := Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * (hs - r - s * 0.06)
			if hl.all(func(q): return p.distance_to(q[0]) > r + float(q[1]) + s * 0.05):
				hl.append([p, r])
		var flat := func(y: float) -> Callable: return func(p: Vector2) -> Vector3: return Vector3(p.x, y, p.y)
		_holed(st, poly, hl, flat.call(th), Vector3.UP, CHEESE, seed, 0.0)
		_holed(st, poly, hl, flat.call(0.0), Vector3.DOWN, CHEESE.darkened(0.08), seed, 0.0)
		FK.grp(st, seed)
		for i in poly.size():
			var a: Vector2 = poly[i]
			var b: Vector2 = poly[(i + 1) % poly.size()]
			FK.quad(st, [Vector3(a.x, 0, a.y), CHEESE, a], [Vector3(b.x, 0, b.y), CHEESE, b], [Vector3(b.x, th, b.y), CHEESE, b], [Vector3(a.x, th, a.y), CHEESE, a], Vector3(a.x + b.x, 0, a.y + b.y))
		for h: Array in hl:
			FK.grp(st, seed)
			for j in 18:
				var q := []
				for e: Array in [[j, 0.0], [j + 1, 0.0], [j + 1, th], [j, th]]:
					var a := TAU * (int(e[0]) % 18) / 18.0
					var p := (h[0] as Vector2) + Vector2(cos(a), sin(a)) * float(h[1]) * (1.0 + 0.07 * sin(a * 2.0 + float(h[1]) * 200.0))
					q.append([Vector3(p.x, e[1], p.y), CHEESE.darkened(0.1), p])
				var o := (h[0] as Vector2) - (Vector2((q[0][0] as Vector3).x, (q[0][0] as Vector3).z) + Vector2((q[1][0] as Vector3).x, (q[1][0] as Vector3).z)) * 0.5
				FK.quad(st, q[0], q[1], q[2], q[3], Vector3(o.x, 0, o.y))
		return
	var n := 10
	var at := func(i: int, j: int, y: float) -> Array:
		var p := Vector2(float(i) / n - 0.5, float(j) / n - 0.5) * s
		if (i == 0 or i == n) and (j == 0 or j == n):
			p *= 0.975
		var over := maxf(0.0, p.length() - on)
		var sag := drape * (1.0 - exp(-over / (s * 0.16)))
		var inn := 1.0 - 0.32 * sag / maxf(p.length(), 0.001) * smoothstep(0.0, 0.06, over)
		return [Vector3(p.x * inn, y - sag, p.y * inn), CHEESE, p]
	FK.sheet(st, n, n, func(i: int, j: int) -> Array: return at.call(i, j, th), false, seed)
	FK.sheet(st, n, n, func(i: int, j: int) -> Array: return at.call(i, j, 0.0), true, seed)
	FK.grp(st, seed)
	for i in n:
		for e: Array in [[i, 0, i + 1, 0, Vector3(0, 0, -1)], [i, n, i + 1, n, Vector3(0, 0, 1)], [0, i, 0, i + 1, Vector3(-1, 0, 0)], [n, i, n, i + 1, Vector3(1, 0, 0)]]:
			FK.quad(st, at.call(e[0], e[1], 0.0), at.call(e[2], e[3], 0.0), at.call(e[2], e[3], th), at.call(e[0], e[1], th), e[4])


# ---------------------------------------------------------------- burgers

# The top half of a bun: a glossy dome, seeds pressed into it, crumb underneath.
static func bun_top(k: Dictionary, r := 0.265, h := 0.23, seed := 0.12, lod := 0) -> void:
	var st := FK.s(k, "x_bun")
	var pale := CRUST.lerp(CRUMB, 0.45)
	var prof := FK.curve([[r * 0.93, 0.0, pale], [r, h * 0.1, CRUST.lightened(0.16)], [r * 0.985, h * 0.3, CRUST], [r * 0.86, h * 0.62], [r * 0.56, h * 0.89, CRUST.darkened(0.1)], [r * 0.26, h * 0.985], [0.0, h]], 3 if lod == 0 else 1)
	var rad := func(v: float, a: float) -> float: return 1.0 + (0.012 * sin(a * 2.0 + seed * 9.0) + 0.01 * sin(a * 5.0 + v * 4.0))
	FK.turn(st, prof, 40 if lod == 0 else 18, seed, rad)
	FK.disc(st, r * 0.93, 0.0, Color(CRUMB.r, CRUMB.g, CRUMB.b, 0.0), 40 if lod == 0 else 18, false, seed, rad)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12 + int(seed * 100.0)
	var n := 46 if lod == 0 else 9
	for i in n:   # (a sunflower's spacing, jostled: even, not in rows)
		var a := i * 2.39996 + rng.randf_range(-0.35, 0.35)
		var d := sqrt((i + 0.5) / n) * 0.76
		var y := h
		for q in prof.size() - 1:
			var r0: float = float(prof[q][0]) / r
			var r1: float = float(prof[q + 1][0]) / r
			if d <= r0 and d >= r1 and float(prof[q][1]) > h * 0.25:
				y = lerpf(prof[q][1], prof[q + 1][1], (r0 - d) / maxf(r0 - r1, 0.0001))
		var out := (Vector3(cos(a) * d * 0.8, 0.55 + 0.45 * (1.0 - d), sin(a) * d * 0.8)).normalized()
		var tang := out.cross(Vector3(sin(i * 5.1), 0.3, cos(i * 5.1))).normalized()
		var bas := Basis(tang, out, tang.cross(out))
		var ln := r * (0.066 if lod == 0 else 0.085)
		FK.place(k, Transform3D(bas, Vector3(cos(a) * d * r, y, sin(a) * d * r) + out * r * 0.022), func(kk: Dictionary) -> void:
			FK.sheet(FK.s(kk, "x_moist"), 4 if lod == 0 else 2, 7 if lod == 0 else 4, func(ii: int, jj: int) -> Array:
				var ro := 4 if lod == 0 else 2
				var co := 7 if lod == 0 else 4
				var t := float(ii) / ro
				var w := sin(PI * t) * (1.25 - 0.8 * t)   # (a teardrop)
				var b := TAU * (jj % co) / co
				return [Vector3((t - 0.5) * 2.0 * ln, sin(b) * w * ln * 0.36, cos(b) * w * ln * 0.52), Color(0.99, 0.94, 0.79, 0.25), Vector2(t, 0)], true, 0.1 * (i % 9)))


static func bun_bottom(k: Dictionary, r := 0.26, h := 0.15, seed := 0.2, lod := 0) -> void:
	var st := FK.s(k, "x_bun")
	var n := 40 if lod == 0 else 18
	var rad := func(_v: float, a: float) -> float: return 1.0 + 0.012 * sin(a * 2.0 + seed * 9.0) + 0.008 * sin(a * 5.0)
	FK.turn(st, FK.curve([[0.0, 0.0, CRUST.darkened(0.22)], [r * 0.82, 0.0], [r * 0.97, h * 0.2, CRUST], [r, h * 0.55, CRUST.lightened(0.1)], [r * 0.965, h * 0.97, CRUST.lerp(CRUMB, 0.45)]], 3 if lod == 0 else 1), n, seed, rad)
	FK.disc(st, r * 0.965, h * 0.97, Color(CRUMB.r, CRUMB.g, CRUMB.b, 0.0), n, true, seed, rad, h * 0.03)


# A patty of mince, craggy round its rim. kind "cooked" (grill-marked), "raw", "trash" (cinders) or "veg" (flecked).
static func patty(k: Dictionary, r := 0.265, h := 0.15, kind := "cooked", grilled := true, seed := 0.33, lod := 0) -> void:
	var col: Color = {"cooked": BEEF, "raw": Color(0.8, 0.31, 0.29), "trash": Color(0.13, 0.12, 0.12), "veg": Color(0.68, 0.43, 0.18) if grilled else Color(0.82, 0.62, 0.32)}[kind]
	col.a = 0.0 if kind == "trash" else 1.0 if grilled and kind != "raw" else 0.5
	var n := 48 if lod == 0 else 24
	var rows := FK.curve([[0.0, 0.0], [r * 0.6, 0.0], [r * 0.9, h * 0.04], [r, h * 0.32], [r * 0.99, h * 0.66], [r * 0.88, h * 0.95], [r * 0.58, h], [r * 0.28, h], [0.0, h]], 2 if lod == 0 else 1)
	FK.sheet(FK.s(k, "x_patty"), rows.size() - 1, n, func(i: int, j: int) -> Array:
		var a := TAU * (j % n) / n
		var rr: float = rows[i][0]
		var y: float = rows[i][1]
		var rim := smoothstep(0.6, 1.0, rr / r)
		var crag := 0.022 * sin(a * 7.0 + 1.0 + seed * 9.0) + 0.016 * sin(a * 13.0 + y * 70.0) + 0.03 * (FK.CP._h(float((j % n) * 17 + i * 5) + seed * 50.0) - 0.5)
		rr *= 1.0 + crag * rim
		y += h * 0.05 * sin(a * 5.0 + rr * 40.0) * smoothstep(h * 0.5, h, y) * (1.0 if rr > 0.001 else 0.0)
		var p := Vector3(cos(a) * rr, y, sin(a) * rr)
		return [p, col, Vector2(p.x, p.z) / r], true, seed)
	if kind == "veg":   # peas, sweetcorn, carrot and pepper showing in it
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for i in 26 if lod == 0 else 8:
			var a := rng.randf() * TAU
			var on_rim := i % 3 == 0
			var d := r * (0.985 if on_rim else sqrt(rng.randf()) * 0.84)
			var bit: Color = [Color(0.27, 0.6, 0.16, 0.5), Color(0.96, 0.58, 0.12, 0.5), Color(0.99, 0.83, 0.28, 0.5), Color(0.82, 0.16, 0.1, 0.5)][i % 4]
			var s := r * rng.randf_range(0.045, 0.07)
			FK.place(k, Transform3D(Basis(Vector3.UP, a), Vector3(cos(a) * d, h * (rng.randf_range(0.25, 0.75) if on_rim else 0.985), sin(a) * d)), func(kk: Dictionary) -> void:
				if i % 4 == 0:
					FK.egg(FK.s(kk, "x_moist"), Vector3(s, s, s), bit, 6, 8, 0.1)
				else:
					FK.chunk(FK.s(kk, "x_moist"), Vector3.ZERO, Vector3(s * 1.7, s * 1.1, s * 1.5), s * 0.3, bit, Basis(), 0.0, 2))


# A whole burger on the origin, about 0.5 across and 0.5 tall: two patties, or a vegetable one.
static func burger(k: Dictionary, veg := false, lod := 0) -> void:
	var y := 0.0
	var put := func(up: float, make: Callable, turn := 0.0) -> void: FK.place(k, Transform3D(Basis(Vector3.UP, turn), Vector3(0, up, 0)), make)
	bun_bottom(k, 0.25, 0.1, 0.2, lod)
	y += 0.094
	put.call(y, func(kk: Dictionary) -> void: lettuce_leaf(kk, 0.3, 0.7, 0.034, 11 if lod == 0 else 7))
	y += 0.016
	put.call(y, func(kk: Dictionary) -> void: patty(kk, 0.25, 0.088, "veg" if veg else "cooked", true, 0.33, 1))
	y += 0.09
	put.call(y, func(kk: Dictionary) -> void: cheese_slice(kk, 0.5, 0.014, 0.4, 0.055, 0.235), 0.5)
	y += 0.015
	put.call(y, func(kk: Dictionary) -> void: tomato_slice(kk, 0.215, 0.03, 0.3, 28))
	y += 0.031
	if veg:
		put.call(y, func(kk: Dictionary) -> void: onion_ring(kk, 0.16, 0.022, 0.5))
		put.call(y, func(kk: Dictionary) -> void: onion_ring(kk, 0.095, 0.022, 0.6))
		y += 0.02
		put.call(y, func(kk: Dictionary) -> void: lettuce_leaf(kk, 0.27, 0.2, 0.034, 11 if lod == 0 else 7), 2.0)
		y += 0.02
	else:
		put.call(y, func(kk: Dictionary) -> void: patty(kk, 0.245, 0.08, "cooked", true, 0.7, 1))
		y += 0.082
		put.call(y, func(kk: Dictionary) -> void: cheese_slice(kk, 0.48, 0.014, 0.6, 0.05, 0.23), 1.2)
		y += 0.015
	put.call(y, func(kk: Dictionary) -> void: bun_top(kk, 0.255, 0.2, 0.12, lod))


# ---------------------------------------------------------------- meat

# The outline of a T-bone at angle a (its share of the half sizes).
static func _chop(a: float) -> float:
	return (1.0 + 0.1 * sin(a * 2.0 + 0.6) + 0.05 * sin(a * 3.0) + 0.012 * sin(a * 9.0)) / 1.12


# A T-bone steak lying flat: fat down its back, the T of bone, marbled lean either side.
static func steak(k: Dictionary, w := 0.78, d := 0.66, h := 0.14, seed := 0.17, lod := 0) -> void:
	var n := 52 if lod == 0 else 26
	var rings := [0.0, 0.4, 0.68, 0.85, 0.95, 1.0] if lod == 0 else [0.0, 0.6, 0.9, 1.0]
	for top: bool in [true, false]:
		FK.sheet(FK.s(k, "x_steak"), rings.size() - 1, n, func(i: int, j: int) -> Array:
			var a := TAU * (j % n) / n
			var f: float = rings[i]
			var g := _chop(a) * f * 0.985
			var x := cos(a) * g
			var z := sin(a) * g
			var y := h * (1.0 - 0.09 * pow(f, 8.0)) + h * 0.03 * sin(x * 7.0 + seed * 9.0) * cos(z * 6.0) * (1.0 - f) if top else 0.0
			return [Vector3(x * w * 0.5, y, z * d * 0.5), Color(RAWBEEF.r, RAWBEEF.g, RAWBEEF.b, 1.0 - f), Vector2(x, z)], not top, seed)
	# its side: lean, the back's fat wrapping round
	FK.sheet(FK.s(k, "x_meat"), 4, n, func(i: int, j: int) -> Array:
		var a := TAU * (j % n) / n
		var g := _chop(a) * [0.985, 1.0, 1.012, 1.0, 0.985][i] as float
		var y: float = [0.0, h * 0.14, h * 0.48, h * 0.8, h * 0.91][i]
		var fat := smoothstep(-0.05, 0.35, sin(a))
		return [Vector3(cos(a) * g * w * 0.5, y, sin(a) * g * d * 0.5), Color(RAWBEEF.r, RAWBEEF.g, RAWBEEF.b, clampf(fat * (0.9 if i in [1, 2, 3] else 0.55), 0.0, 1.0)), Vector2(float(j) / n * 14.0 - 7.0, float(i) / 2.0 - 1.0)], true, seed)


# A little heap of diced steak over a patch r across, raw or seared.
static func steak_cubes(k: Dictionary, r := 0.2, n := 8, seared := false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 40 + n
	var k0 := r / 0.2
	var low := n - 2
	var lean := Color(0.4, 0.21, 0.13) if seared else RAWBEEF
	for i in n:
		# (a ring, one in the middle, two leaning on top: laid out, so none is sunk in another)
		var a := TAU * i / maxf(low - 1, 1.0) + 0.35
		var p := Vector3(cos(a) * r * 0.7, 0, sin(a) * r * 0.7)
		if i == low - 1:
			p = Vector3.ZERO
		elif i >= low:
			p = Vector3(cos(i * 2.3) * r * 0.32, 0.076 * k0, sin(i * 2.3) * r * 0.32)
		var size := Vector3(rng.randf_range(0.105, 0.135), rng.randf_range(0.08, 0.095), rng.randf_range(0.09, 0.115)) * k0
		var bas := Basis(Vector3.UP, rng.randf() * TAU)
		if i >= low:
			bas = bas * Basis(Vector3.RIGHT, rng.randf_range(-0.3, 0.3)) * Basis(Vector3.BACK, rng.randf_range(-0.2, 0.2))
		var fat_at := lerpf(0.55, 0.95, rng.randf())
		FK.chunk(FK.s(k, "x_meat"), p + Vector3.UP * size.y * 0.5, size, size.y * 0.24, func(q: Vector3) -> Color:
			var c := lean.darkened(0.25 * smoothstep(0.6, 1.0, absf(q.y) / (size.y * 0.5))) if seared else lean
			c.a = smoothstep(-1.0, -fat_at + 0.45, q.x / (size.x * 0.5)) if not seared else 0.75
			return c, bas, rng.randf(), 3 if not seared else 2, 0.02)


# A bone's knuckled end sticking out along +x from `from` to `to`, r thick.
static func shank(k: Dictionary, from: Vector3, to: Vector3, r: float, col: Color, seed := 0.0) -> void:
	var st := FK.s(k, "x_bone")
	var pts := []
	var rr := []
	for i in 7:
		var t := i / 6.0
		pts.append(from.lerp(to, t))
		rr.append(r * (1.0 + 0.55 * pow(t, 5.0) - 0.1 * sin(PI * t)))
	FK.sweep(st, pts, rr, col, 14, seed, Vector3(0, 0, 1))
	var ax := (to - from).normalized()
	for s: float in [-1.0, 1.0]:
		FK.into(st, Transform3D(Basis(Vector3(0, 0, 1), ax, Vector3(0, 0, 1).cross(ax)), to + ax * r * 0.2 + Vector3(0, 0, s * r * 0.92)), func(t: SurfaceTool) -> void:
			FK.egg(t, Vector3(r * 1.12, r * 1.22, r * 1.2), col, 9, 14, seed, func(d: Vector3) -> float: return 0.04 * _wave(d, s)))


# A leg of ham lying along x, the bone out of its narrow end (+x). kind "raw", "cooked" (glazed, clove-studded) or "trash".
static func ham(k: Dictionary, kind := "raw", len := 1.04, r := 0.3, seed := 0.4, lod := 0) -> void:
	var col: Color = {"raw": Color(0.94, 0.52, 0.52), "cooked": Color(0.62, 0.31, 0.13), "trash": Color(0.15, 0.135, 0.13)}[kind]
	var body := len * 0.68
	var n := 44 if lod == 0 else 30
	var flat := kind == "raw"
	var prof := [[r * 0.6, 0.0], [r * 0.86, body * 0.045], [r * 0.99, body * 0.2], [r, body * 0.42], [r * 0.84, body * 0.68], [r * 0.52, body * 0.88], [r * 0.3, body * 0.965], [r * 0.335, body * 1.0], [r * 0.26, body * 1.012], [r * 0.2, body * 0.985], [0.0, body * 0.98]]
	if not flat:
		prof = [[0.0, 0.0], [r * 0.34, body * 0.006], [r * 0.62, body * 0.03], [r * 0.85, body * 0.1]] + prof.slice(2)
	prof = FK.curve(prof, 3 if lod == 0 else 1)
	FK.into(FK.s(k, "x_ham"), Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(-len * 0.5, r, 0)), func(t: SurfaceTool) -> void:
		# (lathed along what becomes +x; its angle PI is the ham's top: the scored rind lies there)
		var m := prof.size()
		FK.sheet(t, m - 1, n, func(i: int, j: int) -> Array:
			var a := TAU * (j % n) / n
			var v: float = float(prof[i][1]) / body
			var rr: float = float(prof[i][0]) * (1.0 + 0.03 * sin(a * 3.0 + v * 4.0) + 0.02 * sin(a * 2.0 - v * 7.0 + seed * 9.0))
			var rind := smoothstep(-0.05, 0.3, -cos(a) + 0.12 * sin(v * 9.0 + a * 2.0)) * (1.0 - smoothstep(0.68, 0.78, v + 0.04 * sin(a * 4.0)))
			return [Vector3(cos(a) * rr, prof[i][1], sin(a) * rr), Color(col.r, col.g, col.b, rind), Vector2(float(j) / n, v)], true, seed))
	if flat:   # the cut face: a rind of fat, the red meat, the bone's end in it
		FK.into(FK.s(k, "x_meat"), Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-len * 0.5, r, 0)), func(t: SurfaceTool) -> void:
			var rr := [0.0, 0.55, 0.8, 0.93, 1.0]
			FK.sheet(t, 4, n, func(i: int, j: int) -> Array:
				var a := TAU * (j % n) / n
				var ca := PI - a   # (matched to the body's own ring)
				var g: float = r * 0.6 * (1.0 + 0.03 * sin(ca * 3.0) + 0.02 * sin(ca * 2.0 + seed * 9.0)) * float(rr[i])
				return [Vector3(cos(a) * g, 0.012 * (1.0 - float(rr[i]) * float(rr[i])), sin(a) * g), Color(0.8, 0.27, 0.27, [1.0, 0.95, 0.85, 0.2, 0.0][i]), Vector2(cos(a), sin(a)) * float(rr[i])], false, seed))
		FK.into(FK.s(k, "x_bone"), Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-len * 0.5 - 0.008, r * 1.08, 0.03)), func(t: SurfaceTool) -> void:
			FK.turn(t, [[r * 0.13, -0.01, BONE], [r * 0.125, 0.008], [r * 0.07, 0.009, null, true], [r * 0.06, 0.004, Color(0.6, 0.3, 0.25)], [0.0, 0.004]], 14, seed))
	var bc := BONE if kind != "trash" else Color(0.46, 0.43, 0.4)
	shank(k, Vector3(-len * 0.5 + body - 0.05, r * 0.96, 0), Vector3(len * 0.5 - r * 0.3, r * 0.82, 0), r * 0.135, bc, seed)


# ---------------------------------------------------------------- small things

static func peas(k: Dictionary, at: Vector3, r: float, n: int, spread: float, lod := 1) -> void:
	for i in n:
		var a := i * 2.4
		var d := spread * sqrt((i + 0.3) / n)
		var up := r * 1.45 if i % 5 == 4 and i > 4 else 0.0
		FK.place(k, Transform3D(Basis(Vector3.RIGHT, i * 1.3), at + Vector3(cos(a) * d * (0.5 if up > 0.0 else 1.0), r + up, sin(a) * d * (0.5 if up > 0.0 else 1.0))), func(kk: Dictionary) -> void:
			FK.egg(FK.s(kk, "x_moist"), Vector3(r, r, r), Color(0.27, 0.53, 0.11, 0.55).lightened(0.08 * (i % 3)), 7 if lod == 0 else 5, 10 if lod == 0 else 8, 0.1 * (i % 9), func(q: Vector3) -> float: return -0.05 * smoothstep(0.85, 1.0, q.y)))


# A cut cube of cheese standing at xf's origin, holes in its top and front.
static func cheese_cube(k: Dictionary, xf: Transform3D, s: Vector3, seed := 0.2) -> void:
	FK.place(k, xf, func(kk: Dictionary) -> void:
		var st := FK.s(kk, "x_cheese")
		var h := s * 0.5
		var rng := RandomNumberGenerator.new()
		rng.seed = int(seed * 700.0) + 5
		for f in 6:
			var ax := f / 2
			var out := Vector3.ZERO
			out[ax] = 1.0 if f % 2 == 0 else -1.0
			var u := (ax + 1) % 3
			var w := (ax + 2) % 3
			var holes := []
			if f != 3:
				for tries in 20:
					if holes.size() >= 3:
						break
					var r := minf(h[u], h[w]) * rng.randf_range(0.1, 0.27)
					var p := Vector2(rng.randf_range(-1, 1) * (h[u] - r - 0.02), rng.randf_range(-1, 1) * (h[w] - r - 0.02))
					if holes.all(func(q): return p.distance_to(q[0]) > r + float(q[1]) + 0.012):
						holes.append([p, r])
			_holed(st, [Vector2(-h[u], -h[w]), Vector2(h[u], -h[w]), Vector2(h[u], h[w]), Vector2(-h[u], h[w])], holes, func(p: Vector2) -> Vector3:
				var q := Vector3.ZERO
				q[ax] = out[ax] * h[ax]
				q[u] = p.x
				q[w] = p.y
				return q + Vector3.UP * h.y, out, CHEESE, seed, 0.7))


# Stew to the brim of a pot or bowl r wide: gravy, and in it potato, carrot, beef and peas (never floating clear of it).
static func stew(k: Dictionary, at: Vector3, r: float, seed := 3) -> void:
	var gravy := Color(0.44, 0.2, 0.08, 0.95)
	FK.place(k, Transform3D(Basis(), at), func(kk: Dictionary) -> void:
		# (under the surface a shallow skirt and a floor, tucking in faster than a bowl's wall: Dec 15 sweep)
		FK.turn(FK.s(kk, "x_moist"), [[0.0, -r * 0.06, gravy.darkened(0.3)], [r * 0.92, -r * 0.06], [r, 0.0, gravy.lightened(0.08)], [r * 0.93, 0.0035, gravy], [r * 0.6, 0.004], [0.0, 0.004]], 40, 0.1)
		var rng := RandomNumberGenerator.new()
		rng.seed = seed
		var n := 17
		for i in n:   # (a sunflower's spacing: they jostle but do not stand in one another)
			var a := i * 2.39996 + rng.randf_range(-0.2, 0.2)
			var d := sqrt((i + 0.4) / n) * r * 0.84
			var turn := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.3, 0.3)) * Basis(Vector3.BACK, rng.randf_range(-0.25, 0.25))
			var p := Vector3(cos(a) * d, 0.0, sin(a) * d)
			match (i * 2 + int(i / 5) * 3 + int(i / 3)) % 5:
				0, 3:
					var s := r * rng.randf_range(0.17, 0.23)
					FK.chunk(FK.s(kk, "x_moist"), p, Vector3(s * 1.2, s * 0.8, s), s * 0.2, Color(0.88, 0.73, 0.4, 0.6).darkened(rng.randf() * 0.12), turn, rng.randf(), 2, 0.03)
				1: FK.place(kk, Transform3D(turn, p - Vector3.UP * 0.004), func(q: Dictionary) -> void: carrot_coin(q, r * 0.125, 0.024, 0.13 * i, 16))
				2:
					var s := r * rng.randf_range(0.17, 0.23)
					FK.chunk(FK.s(kk, "x_meat"), p, Vector3(s * 1.25, s * 0.8, s), s * 0.2, Color(0.33, 0.16, 0.09, 1.0), turn, rng.randf(), 2, 0.05)
				4: peas(kk, p - Vector3.UP * r * 0.045, r * 0.052, 3, r * 0.09)
		for i in 16:   # herbs
			var a := rng.randf() * TAU
			var d := sqrt(rng.randf()) * r * 0.85
			leaf(kk, Vector3(cos(a) * d, 0.0062, sin(a) * d), Vector3(cos(i * 2.0), 0, sin(i * 2.0)), Vector3.UP, r * 0.075, r * 0.04, Color(0.24, 0.42, 0.1, 0.1), 0.0, 0.0, 0.0, 2, 2, 0.1 * i))
