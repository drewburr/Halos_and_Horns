# Real produce for the village market's bins (Dec 13, Ted: the "food" in the bins "looks like shit. It's all just
# playdough"). Each bin is a low mound in the produce's own shade with whole fruit and vegetables heaped on it, each a
# proper shape with a colour per corner (blush, russet, stripes, leaf ribs), smooth within itself. Few triangles each
# (40-180): a bin is ~1.5-2k. Everything into one bucket of refined_village_a.gd ("fruit": vertex colours, a little
# sheen). Seeded from the building's own rng, so every copy and every screen is the same.
#   fill(st, floor_mid, basis, inner_size, height, kind, rng)    kind: apple, green_apple, pear, cabbage, carrot,
#                                                                       onion, beet, potato
extends RefCounted

const CP = preload("res://scripts/classic_props.gd")
const P = preload("res://scripts/kitchen_parts.gd")
const Smithy = preload("res://scripts/village_smithy.gd")

# [radius, grid across the bin's longer side, extra on top, mound shade]
const KINDS := {
	"apple": [0.058, 5, 7, Color(0.36, 0.06, 0.05)],
	"green_apple": [0.056, 5, 7, Color(0.3, 0.4, 0.1)],
	"pear": [0.05, 5, 6, Color(0.42, 0.38, 0.12)],
	"cabbage": [0.1, 3, 2, Color(0.25, 0.38, 0.15)],
	"carrot": [0.024, 4, 6, Color(0.5, 0.22, 0.05)],
	"onion": [0.048, 5, 6, Color(0.42, 0.26, 0.11)],
	"beet": [0.052, 4, 5, Color(0.22, 0.04, 0.08)],
	"potato": [0.05, 6, 6, Color(0.36, 0.28, 0.17)],
}


# A turned shape: prof = [[radius, height], ...] from the bottom up, in units of r across and h up, nseg sides, through
# xf (local +y its axis). colf(t, a) gives each corner's colour (t up the profile 0..1, a round it).
static func _turn(st: SurfaceTool, xf: Transform3D, prof: Array, r: float, h: float, nseg: int, colf: Callable) -> void:
	P.grp(st)
	var last := prof.size() - 1
	for i in last:
		var r0: float = float(prof[i][0]) * r
		var y0: float = float(prof[i][1]) * h
		var r1: float = float(prof[i + 1][0]) * r
		var y1: float = float(prof[i + 1][1]) * h
		var t0 := float(i) / last
		var t1 := float(i + 1) / last
		for j in nseg:
			var a0 := TAU * j / nseg
			var a1 := TAU * (j + 1) / nseg
			var am := (a0 + a1) * 0.5
			var v00 := xf * Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var v01 := xf * Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var v10 := xf * Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			var v11 := xf * Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			var ol := Vector3(cos(am), 0.0, sin(am)) * (y1 - y0) + Vector3.UP * -(r1 - r0)
			if ol.length() < 0.000001:
				continue
			var o := xf.basis * ol
			var c00: Color = colf.call(t0, a0)
			var c01: Color = colf.call(t0, a1)
			var c10: Color = colf.call(t1, a0)
			var c11: Color = colf.call(t1, a1)
			if r0 < 0.00001:
				Smithy._tri3(st, v00, v10, v11, c00, c10, c11, o)
			elif r1 < 0.00001:
				Smithy._tri3(st, v00, v10, v01, c00, c10, c01, o)
			else:
				Smithy._tri3(st, v00, v10, v11, c00, c10, c11, o)
				Smithy._tri3(st, v00, v11, v01, c00, c11, c01, o)
	P.grp0(st)


static func _stalk(st: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color) -> void:
	P.grp(st)
	CP._tube(st, [a, b], [r, r * 0.8], col, 3)
	P.grp0(st)


# A random turn: yaw anywhere, tipped up to `tip` radians.
static func _pose(rng: RandomNumberGenerator, tip: float) -> Basis:
	return Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-tip, tip)) * Basis(Vector3.BACK, rng.randf_range(-tip, tip))


static func _apple(st: SurfaceTool, at: Vector3, r: float, rng: RandomNumberGenerator, green := false) -> void:
	var b := _pose(rng, 0.5)
	var h := r * 1.75
	var xf := Transform3D(b, at - b.y * h * 0.45)
	var base := Color(0.62, 0.07, 0.05) if not green else Color(0.5, 0.66, 0.16)
	base = base.darkened(rng.randf_range(0.0, 0.15))
	var blush := Color(0.9, 0.66, 0.2) if not green else Color(0.85, 0.75, 0.3)
	var a0 := rng.randf() * TAU
	var streak := rng.randi()
	var colf := func(t: float, a: float) -> Color:
		var s := maxf(cos(a - a0), 0.0)
		var c := base.lerp(blush, 0.6 * s * s * sin(t * PI))
		c = c.darkened(0.12 * float((int(a * 7.0 / TAU) * 7919 + streak) % 3) / 2.0)
		if t > 0.75 or t < 0.1:
			c = c.lerp(Color(0.38, 0.32, 0.12), 0.35)
		return c
	_turn(st, xf, [[0.0, 0.1], [0.62, 0.0], [1.0, 0.42], [0.84, 0.86], [0.36, 1.0], [0.0, 0.86]], r, h, 6, colf)
	if rng.randf() < 0.6:
		var top := xf * Vector3(0, h * 0.86, 0)
		_stalk(st, top, top + (b.y + b.x * rng.randf_range(-0.4, 0.4)).normalized() * r * 0.45, r * 0.07, Color(0.3, 0.21, 0.11))


static func _pear(st: SurfaceTool, at: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	var b := _pose(rng, 0.9)
	var h := r * 2.3
	var xf := Transform3D(b, at - b.y * h * 0.35)
	var base := Color(0.76, 0.72, 0.25).darkened(rng.randf_range(0.0, 0.12))
	var a0 := rng.randf() * TAU
	var spots := rng.randi()
	var colf := func(t: float, a: float) -> Color:
		var c := base.lerp(Color(0.82, 0.42, 0.14), 0.4 * maxf(cos(a - a0), 0.0) * (1.0 - t))
		if (int(a * 6.0 / TAU + t * 11.0) * 104729 + spots) % 4 == 0:
			c = c.lerp(Color(0.55, 0.38, 0.17), 0.55)   # (russet)
		if t > 0.85:
			c = c.lerp(Color(0.45, 0.36, 0.14), 0.4)
		return c
	_turn(st, xf, [[0.0, 0.0], [0.66, 0.04], [1.0, 0.28], [0.8, 0.55], [0.5, 0.78], [0.34, 0.94], [0.0, 1.0]], r, h, 6, colf)
	var top := xf * Vector3(0, h, 0)
	_stalk(st, top - b.y * 0.004, top + (b.y + b.z * rng.randf_range(-0.5, 0.5)).normalized() * r * 0.6, r * 0.07, Color(0.3, 0.2, 0.1))


static func _cabbage(st: SurfaceTool, at: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	var b := _pose(rng, 0.3)
	var xf := Transform3D(b, at - b.y * r * 0.75)
	var heart := Color(0.66, 0.78, 0.45).darkened(rng.randf_range(0.0, 0.1))
	_turn(st, xf, [[0.0, 0.0], [0.7, 0.08], [1.0, 0.45], [0.75, 0.88], [0.0, 1.0]], r * 0.92, r * 1.6, 8, func(t: float, a: float) -> Color:
		return heart.lerp(Color(0.78, 0.86, 0.6), t * 0.5))
	# the wrapper leaves: three cupped lobes round it, darker, a pale rib up the middle of each
	var dark := Color(0.3, 0.5, 0.2).darkened(rng.randf_range(0.0, 0.12))
	for i in 3:
		var a := TAU * i / 3.0 + rng.randf_range(-0.4, 0.4)
		var out := Vector3(cos(a), 0.0, sin(a))
		var lb := Basis(Vector3.UP, -a) * Basis(Vector3.BACK, -0.32)
		var lx := Transform3D(b * lb, xf * (out * r * 0.36 + Vector3(0, r * 0.02, 0)))
		_turn(st, lx, [[0.0, 0.0], [0.8, 0.12], [1.0, 0.5], [0.78, 0.86], [0.0, 1.0]], r * 0.72, r * 1.35, 7, func(t: float, aa: float) -> Color:
			var rib := pow(maxf(cos(aa), 0.0), 10.0)
			return dark.lerp(Color(0.72, 0.82, 0.55), rib * 0.8 + t * 0.15))


static func _carrot(st: SurfaceTool, at: Vector3, dir: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	var len := r * 7.5
	var y := dir.normalized()
	var x := y.cross(Vector3.UP).normalized()
	var z := x.cross(y)
	var b := Basis(x, y, z) * Basis(Vector3.UP, rng.randf() * TAU)
	var xf := Transform3D(b, at - y * len * 0.5)   # (the crown at local 0, the tip at +y)
	var orange := Color(0.9, 0.44, 0.08).darkened(rng.randf_range(0.0, 0.12))
	_turn(st, xf, [[0.0, 0.0], [0.82, 0.03], [1.0, 0.12], [0.82, 0.42], [0.46, 0.76], [0.0, 1.0]], r, len, 6, func(t: float, a: float) -> Color:
		var c := orange.darkened(0.14 if int(t * 5.0 + 0.5) % 2 == 1 else 0.0)
		return c.lerp(Color(0.5, 0.42, 0.12), 0.5) if t < 0.05 else c)
	# the green tops, cut short: three blades fanning back from the crown
	var gr := Color(0.24, 0.44, 0.12)
	var root := xf * Vector3.ZERO
	P.grp(st)
	for i in 3:
		var a := TAU * i / 3.0 + rng.randf_range(-0.3, 0.3)
		var side := (b.x * cos(a) + b.z * sin(a)) * r * 0.9
		var tip := root - y * r * rng.randf_range(2.6, 3.6) + side * 1.6 + Vector3.UP * r * 0.8
		var w := y.cross(side).normalized() * r * 0.35
		Smithy._tri3(st, root + w, root - w, tip, gr, gr, gr.lightened(0.15), Vector3.UP)
		Smithy._tri3(st, root + w, root - w, tip, gr, gr, gr.lightened(0.15), Vector3.DOWN)
	P.grp0(st)


static func _onion(st: SurfaceTool, at: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	var b := _pose(rng, 0.7)
	var h := r * 1.9
	var xf := Transform3D(b, at - b.y * h * 0.38)
	var skin := Color(0.76, 0.48, 0.2).darkened(rng.randf_range(0.0, 0.15))
	if rng.randf() < 0.25:
		skin = Color(0.5, 0.15, 0.22)   # (a red one)
	_turn(st, xf, [[0.0, 0.0], [0.45, 0.03], [0.95, 0.32], [0.9, 0.62], [0.4, 0.86], [0.13, 1.0], [0.0, 1.08]], r, h, 6, func(t: float, a: float) -> Color:
		var j := int(round(a * 6.0 / TAU))
		var c := skin.lightened(0.12) if j % 2 == 0 else skin.darkened(0.08)
		if t < 0.12:
			c = c.lerp(Color(0.35, 0.26, 0.16), 0.6)
		elif t > 0.8:
			c = c.lerp(Color(0.5, 0.36, 0.2), 0.5)
		return c)


static func _beet(st: SurfaceTool, at: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	var b := _pose(rng, 0.8)
	var h := r * 1.8
	var xf := Transform3D(b, at - b.y * h * 0.5)
	var deep := Color(0.4, 0.06, 0.14).darkened(rng.randf_range(0.0, 0.15))
	_turn(st, xf, [[0.0, 0.0], [0.2, 0.12], [0.8, 0.36], [1.0, 0.6], [0.75, 0.88], [0.25, 1.0], [0.0, 1.0]], r, h, 6, func(t: float, a: float) -> Color:
		return deep.lerp(Color(0.55, 0.16, 0.24), t * 0.6 * (0.6 + 0.4 * sin(a * 3.0))))
	_stalk(st, xf * Vector3(0, h * 0.02, 0), xf * Vector3(r * 0.15, -h * 0.35, 0), r * 0.1, deep.darkened(0.1))
	for i in 2:
		var a := rng.randf() * TAU
		var top := xf * Vector3(0, h * 0.98, 0)
		_stalk(st, top, top + (b.y + (b.x * cos(a) + b.z * sin(a)) * 0.5).normalized() * r * 0.75, r * 0.09, Color(0.66, 0.14, 0.22))


static func _potato(st: SurfaceTool, at: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	var b := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.BACK, PI * 0.5 + rng.randf_range(-0.3, 0.3))
	b = b.scaled(Vector3(rng.randf_range(0.8, 1.0), 1.0, rng.randf_range(0.65, 0.85)))
	var h := r * rng.randf_range(2.0, 2.5)
	var xf := Transform3D(b, at - b.y * h * 0.5)
	var skin := Color(0.7, 0.55, 0.34).darkened(rng.randf_range(0.0, 0.15))
	var eyes := rng.randi()
	_turn(st, xf, [[0.0, 0.0], [0.7, 0.08], [1.0, 0.4], [0.95, 0.66], [0.62, 0.92], [0.0, 1.0]], r, h, 6, func(t: float, a: float) -> Color:
		return skin.darkened(0.3) if (int(a * 6.0 / TAU + t * 13.0) * 7919 + eyes) % 5 == 0 else skin)


# Heap a bin: floor_mid = the middle of its floor, b its turn, inner = its inside (x, z), hgt its sides' height.
static func fill(st: SurfaceTool, floor_mid: Vector3, b: Basis, inner: Vector2, hgt: float, kind: String, rng: RandomNumberGenerator) -> void:
	var spec: Array = KINDS[kind]
	var r: float = spec[0]
	var shade: Color = spec[3]
	var mound := func(u: float, v: float) -> float:   # (u, v: -1..1 across the bin)
		return maxf(hgt - r * 1.6, hgt * 0.3) + r * 1.4 * (1.0 - u * u) * (1.0 - v * v)
	# the mound
	var N := 5
	P.grp(st)
	for i in N:
		for j in N:
			var q := []
			for e: Vector2 in [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]:
				var u := e.x / N * 2.0 - 1.0
				var v := e.y / N * 2.0 - 1.0
				q.append(floor_mid + b * Vector3(u * inner.x * 0.5, mound.call(u * 0.85, v * 0.85), v * inner.y * 0.5))
			var c := shade.darkened(0.15)
			Smithy._tri3(st, q[0], q[1], q[2], c, c, c, Vector3.UP)
			Smithy._tri3(st, q[0], q[2], q[3], c, c, c, Vector3.UP)
	# its sides down to the bin's floor and its underside (Dec 14: an open sheet, seen from below through the gaps
	# between the bin's boards)
	var c2 := shade.darkened(0.25)
	var rim := func(u: float, v: float, y: float) -> Vector3:
		return floor_mid + b * Vector3(u * inner.x * 0.5, mound.call(u * 0.85, v * 0.85) if y < 0.0 else y, v * inner.y * 0.5)
	for side: Array in [[Vector2(-1, -1), Vector2(1, -1), Vector3.FORWARD], [Vector2(1, -1), Vector2(1, 1), Vector3.RIGHT], [Vector2(1, 1), Vector2(-1, 1), Vector3.BACK], [Vector2(-1, 1), Vector2(-1, -1), Vector3.LEFT]]:
		var s0: Vector2 = side[0]
		var s1: Vector2 = side[1]
		var o: Vector3 = b * (side[2] as Vector3)
		P.grp(st)
		for i in N:
			var e0 := s0.lerp(s1, float(i) / N)
			var e1 := s0.lerp(s1, float(i + 1) / N)
			var t0: Vector3 = rim.call(e0.x, e0.y, -1.0)
			var t1: Vector3 = rim.call(e1.x, e1.y, -1.0)
			var f0: Vector3 = rim.call(e0.x, e0.y, 0.003)
			var f1: Vector3 = rim.call(e1.x, e1.y, 0.003)
			Smithy._tri3(st, t0, t1, f1, c2, c2, c2, o)
			Smithy._tri3(st, t0, f1, f0, c2, c2, c2, o)
	P.grp(st)
	var fc: Array = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)].map(func(e: Vector2) -> Vector3: return rim.call(e.x, e.y, 0.003))
	Smithy._tri3(st, fc[0], fc[1], fc[2], c2, c2, c2, b * Vector3.DOWN)
	Smithy._tri3(st, fc[0], fc[2], fc[3], c2, c2, c2, b * Vector3.DOWN)
	P.grp0(st)
	# the produce: a jittered grid over the mound, then a few more piled on the middle
	var n: int = spec[1]
	var nx := n if inner.x >= inner.y else maxi(2, int(round(n * inner.x / inner.y)))
	var nz := n if inner.y >= inner.x else maxi(2, int(round(n * inner.y / inner.x)))
	var spots := []
	for i in nx:
		for j in nz:
			var u := ((i + 0.5) / nx * 2.0 - 1.0) * 0.86 + rng.randf_range(-0.07, 0.07)
			var v := ((j + 0.5) / nz * 2.0 - 1.0) * 0.86 + rng.randf_range(-0.07, 0.07)
			spots.append(Vector3(u, v, 0.0))
	for i in int(spec[2]):
		spots.append(Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(-0.45, 0.45), 1.0))
	for s: Vector3 in spots:
		var lift := r * (0.45 if s.z < 0.5 else 1.15)
		var at := floor_mid + b * Vector3(s.x * inner.x * 0.5, mound.call(s.x, s.y) + lift, s.y * inner.y * 0.5)
		match kind:
			"apple": _apple(st, at, r, rng)
			"green_apple": _apple(st, at, r, rng, true)
			"pear": _pear(st, at, r, rng)
			"cabbage": _cabbage(st, at, r, rng)
			"onion": _onion(st, at, r, rng)
			"beet": _beet(st, at, r, rng)
			"potato": _potato(st, at, r, rng)
			"carrot":
				var dir := b * Vector3(cos(rng.randf_range(-0.35, 0.35)), rng.randf_range(-0.15, 0.15), sin(rng.randf_range(-0.35, 0.35)))
				if rng.randf() < 0.5:
					dir = -dir
				_carrot(st, at, dir, r, rng)
