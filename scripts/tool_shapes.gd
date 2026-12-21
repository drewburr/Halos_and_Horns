# The shapes of the tools (tool_props.gd: read its header for the buckets, the "@" places and the "!" hidden parts). build(id, k)
# fills k. Metres; a long tool standing on its handle's end, its head up, its face +z. Substances: fine_shaders.gd.
extends RefCounted

const FK = preload("res://scripts/fine_kit.gd")
const FW = preload("res://scripts/fine_ware.gd")
const LAY := Basis(Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0))

const ASH := Color(0.72, 0.54, 0.33)
const HICKORY := Color(0.8, 0.61, 0.38)
const OAK := Color(0.5, 0.34, 0.19)
const BEECH := Color(0.8, 0.6, 0.4)
const DARK := Color(0.36, 0.22, 0.13)
const IRON := Color(0.3, 0.31, 0.33, 0.9)
const IRON_W := Color(0.36, 0.37, 0.39, 0.4)   # (rubbed bright)
const STEEL := Color(0.72, 0.735, 0.76, 0.1)
const CHROME := Color(0.78, 0.79, 0.82, 0.9)
const BRASS := Color(0.84, 0.64, 0.28, 0.6)
const RED := Color(0.76, 0.1, 0.07, 0.8)
const BLUE := Color(0.1, 0.3, 0.6, 0.8)
const YELLOW := Color(0.96, 0.7, 0.06, 0.8)
const BLACK := Color(0.09, 0.09, 0.1, 0.3)
const LEATHER := Color(0.42, 0.26, 0.15)

# Where each printed thing is in tool_props.gd PRINT (1024 x 1024 pixels).
const SHEET := {
	"white": Rect2(0, 0, 640, 240), "red": Rect2(0, 248, 640, 240), "tape": Rect2(0, 496, 1024, 64), "box": Rect2(0, 568, 420, 130),
	"level": Rect2(428, 568, 420, 90), "drill": Rect2(0, 706, 300, 110), "reel": Rect2(648, 0, 240, 240), "saw": Rect2(308, 706, 400, 130),
	"axe": Rect2(648, 248, 200, 130), "nails": Rect2(716, 666, 300, 170), "brush": Rect2(0, 844, 420, 100), "vial": Rect2(856, 568, 160, 90),
}


# ---------------------------------------------------------------- the kit

static func _s(k: Dictionary, b: String, part := "") -> SurfaceTool:
	return FK.s(k, b if part == "" else "%s:%s" % [b, part])


# A solid through stations [[middle, half width along `side`, half depth, colour?], ...], smoothly from one to the next. pw: how round
# its section is (1 an ellipse, 0.3 nearly a box, whose four faces are shaded apart). warp(p, u, x) moves a corner (u 0..1
# along, x -1..1 across). UVs in metres.
static func _loft(st: SurfaceTool, sts: Array, side: Vector3, col: Color, pw := 1.0, steps := 3, n := 16, warp := Callable(), seed := 0.1) -> void:
	var m := sts.size()
	var pts := []
	var hw := []
	var cs := []
	var cur := col
	for i in m - 1:
		var a: Array = sts[i]
		var b: Array = sts[i + 1]
		var z: Array = sts[maxi(i - 1, 0)]
		var y: Array = sts[mini(i + 2, m - 1)]
		if a.size() > 3:
			cur = a[3]
		var nxt: Color = b[3] if b.size() > 3 else cur
		for j in steps:
			var t := float(j) / steps
			pts.append((a[0] as Vector3).cubic_interpolate(b[0], z[0], y[0], t))
			hw.append(Vector2(clampf(cubic_interpolate(a[1], b[1], z[1], y[1], t), minf(a[1], b[1]), maxf(a[1], b[1])), clampf(cubic_interpolate(a[2], b[2], z[2], y[2], t), minf(a[2], b[2]), maxf(a[2], b[2]))))
			cs.append(cur.lerp(nxt, t))
	pts.append(sts[m - 1][0])
	hw.append(Vector2(sts[m - 1][1], sts[m - 1][2]))
	cs.append(sts[m - 1][3] if sts[m - 1].size() > 3 else cur)
	var rows := []
	var run := 0.0
	var last := pts.size() - 1
	for i in pts.size():
		if i > 0:
			run += (pts[i] as Vector3).distance_to(pts[i - 1])
		var tg: Vector3 = ((pts[mini(i + 1, last)] as Vector3) - pts[maxi(i - 1, 0)]).normalized()
		var sd: Vector3 = (side - tg * side.dot(tg)).normalized()
		var up: Vector3 = sd.cross(tg)
		var row := []
		for j in n + 1:
			var a := TAU * ((j % n) + (0.5 if pw >= 0.5 else 0.0)) / n + (PI * 0.25 if pw < 0.5 else 0.0)
			var x := signf(cos(a)) * pow(absf(cos(a)), pw)
			var y := signf(sin(a)) * pow(absf(sin(a)), pw)
			if pw < 0.5:   # (its corners reach the corner)
				x = clampf(x * 1.1, -1.0, 1.0)
				y = clampf(y * 1.1, -1.0, 1.0)
			var p: Vector3 = (pts[i] as Vector3) + sd * x * maxf(hw[i].x, 0.0004) + up * y * maxf(hw[i].y, 0.0004)
			if warp.is_valid():
				p = warp.call(p, float(i) / last, x)
			row.append([p, cs[i], Vector2(run, x * hw[i].x)])
		rows.append(row)
	if pw < 0.5:
		var q := n / 4
		for f in 4:
			FK.sheet(st, last, q, func(i: int, j: int) -> Array: return rows[i][f * q + j], true, seed)
	else:
		FK.sheet(st, last, n, func(i: int, j: int) -> Array: return rows[i][j], true, seed)
	for e: int in [0, last]:
		FK.grp(st, seed)
		var c := Vector3.ZERO
		for j in n:
			c += rows[e][j][0]
		var tip := [c / n, cs[e], Vector2.ZERO]
		var o: Vector3 = ((pts[0] as Vector3) - pts[1]) if e == 0 else ((pts[last] as Vector3) - pts[last - 1])
		for j in n:
			FK.tri(st, tip, rows[e][j], rows[e][j + 1], o)


# Turned round an axis from `at` along `dir` (prof as FK.turn's).
static func _turn(st: SurfaceTool, at: Vector3, dir: Vector3, prof: Array, n := 24, seed := 0.1, rad := Callable()) -> void:
	var d := dir.normalized()
	var x := d.cross(Vector3.BACK if absf(d.z) < 0.9 else Vector3.UP).normalized()
	FK.into(st, Transform3D(Basis(x, d, x.cross(d)), at), func(t: SurfaceTool) -> void: FK.turn(t, prof, n, seed, rad))


static func _rivet(st: SurfaceTool, at: Vector3, dir: Vector3, r: float, col := IRON_W) -> void:
	_turn(st, at, dir, [[r * 1.1, -r * 0.2, col], [r, r * 0.2], [r * 0.7, r * 0.55], [0.0, r * 0.7]], 12)


# A wooden haft up y from y0 to y1, rx by rz thick, swelling to a knob at its foot; bow(u) -> its sideways lean.
static func _haft(k: Dictionary, y0: float, y1: float, rx: float, rz: float, col: Color, bow := Callable(), b := "x_wood", knob := 1.3) -> void:
	var sts := []
	for u: float in [0.0, 0.012, 0.04, 0.09, 0.2, 0.4, 0.62, 0.82, 1.0]:
		var s := lerpf(knob, 1.0, smoothstep(0.02, 0.14, u)) * (0.72 if u == 0.0 else 1.0) * (1.0 + 0.06 * sin(u * PI))
		sts.append([Vector3(float(bow.call(u)) if bow.is_valid() else 0.0, lerpf(y0, y1, u), 0), rx * s, rz * s])
	_loft(_s(k, b), sts, Vector3.RIGHT, col, 1.0, 3, 14)


# Something printed, flat, its middle at c, across bas.x, up bas.y, facing bas.z.
static func _label(k: Dictionary, what: String, c: Vector3, s: Vector2, bas := Basis(), gloss := 0.0) -> void:
	var st := _s(k, "x_label")
	FK.grp(st)
	var q := []
	for p: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		q.append([c + bas * Vector3((p.x - 0.5) * s.x, (p.y - 0.5) * s.y, 0.0), Color(1, 1, 1, gloss), _uv(what, p.x, p.y)])
	FK.quad(st, q[0], q[1], q[2], q[3], bas.z)


static func _uv(what: String, fx: float, fy: float) -> Vector2:
	var rc: Rect2 = SHEET[what]
	return (rc.position + Vector2(fx, 1.0 - fy) * rc.size) / 1024.0


# Printed round a drum (axis y), r0 wide at y0 and r1 at y1, `half` radians either side of +z.
static func _wrap(k: Dictionary, what: String, r0: float, r1: float, y0: float, y1: float, half: float) -> void:
	FK.sheet(_s(k, "x_label"), 1, 28, func(i: int, j: int) -> Array:
		var a := PI * 0.5 + half - 2.0 * half * j / 28.0
		var r := r0 if i == 0 else r1
		return [Vector3(cos(a) * r, y0 if i == 0 else y1, sin(a) * r), Color(1, 1, 1, 0.4), _uv(what, j / 28.0, float(i))])


# The end of a haft through a head's eye, an iron wedge driven into it.
static func _eye_top(k: Dictionary, y: float, rx: float, rz: float, col: Color) -> void:
	FK.chunk(_s(k, "x_wood"), Vector3(0, y, 0), Vector3(rx * 1.75, 0.024, rz * 1.75), 0.006, col.darkened(0.1), Basis(), 0.2, 2)
	FK.chunk(_s(k, "x_iron"), Vector3(0, y + 0.0115, 0), Vector3(rx * 0.9, 0.006, 0.008), 0.002, IRON_W, Basis(Vector3.UP, 0.3), 0.3, 2)


# An axe's head on a haft at height y, from its poll out to its edge along +x. sts: [[x, middle's height, half height, half
# thickness], ...]; the last two stations are ground steel.
static func _axe_head(k: Dictionary, y: float, sts: Array, body: String, col: Color, bulge: float) -> void:
	var all := sts.map(func(s): return [Vector3(s[0], y + s[1], 0), s[2], s[3]])
	var cut := all.size() - 2
	var x1: float = sts[sts.size() - 1][0]
	var warp := func(q: Vector3, _u: float, x: float) -> Vector3:
		return q - Vector3(bulge * x * x * smoothstep(0.02, x1, q.x), 0, 0)
	_loft(_s(k, body), all.slice(0, cut + 1), Vector3.UP, col, 0.3, 3, 24, warp)
	_loft(_s(k, "x_steel"), all.slice(cut), Vector3.UP, STEEL, 0.3, 4, 24, warp)


# A leather thong wound round a haft from y0 to y1 (rings close together: at this size a helix reads the same).
static func _wound(k: Dictionary, y0: float, y1: float, rx: float, rz: float, col: Color, turns: int) -> void:
	var prof := []
	var d := (y1 - y0) / turns
	for i in turns:
		var y := y0 + d * i
		prof.append_array([[Vector3(0, y + d * 0.06, 0), rx * 0.94, rz * 0.94], [Vector3(0, y + d * 0.3, 0), rx, rz], [Vector3(0, y + d * 0.7, 0), rx, rz]])
	prof.append([Vector3(0, y1, 0), rx * 0.92, rz * 0.92])
	_loft(_s(k, "x_leather"), prof, Vector3.RIGHT, col, 1.0, 1, 14)


# A rubber sleeve on a handle, ribbed.
static func _grip(k: Dictionary, y0: float, y1: float, rx: float, rz: float, x := 0.0) -> void:
	var sts := [[Vector3(x, y0, 0), rx * 0.86, rz * 0.86], [Vector3(x, y0 + 0.008, 0), rx, rz]]
	var n := int((y1 - y0) / 0.03)
	for i in range(1, n):
		var y := lerpf(y0, y1, float(i) / n)
		sts.append_array([[Vector3(x, y - 0.006, 0), rx, rz], [Vector3(x, y, 0), rx * 0.93, rz * 0.93], [Vector3(x, y + 0.006, 0), rx, rz]])
	sts.append_array([[Vector3(x, y1 - 0.008, 0), rx, rz], [Vector3(x, y1, 0), rx * 0.86, rz * 0.86]])
	_loft(_s(k, "x_plastic"), sts, Vector3.RIGHT, BLACK, 1.0, 1, 14)


# A dark opening drawn on a face (nothing behind it to see into).
static func _dark(k: Dictionary, c: Vector3, bas: Basis, s: Vector2) -> void:
	FK.card(_s(k, "x_iron"), c, s, "", bas, Color(0.06, 0.06, 0.07, 1.0))


# A board cut to a smooth outline (with one hole, or []), its edges rounded over: `half` thick either side, facing z.
static func _board(st: SurfaceTool, outline: Array, hole: Array, half: float, col: Color) -> void:
	var a := _smooth(outline)
	var b := _smooth(hole) if not hole.is_empty() else []
	var rim := minf(half * 0.5, 0.016)
	var ai := _inset(a, rim)
	var bi := _inset(b, -rim) if not b.is_empty() else []
	var face := ai.duplicate()
	if not bi.is_empty():   # (cut to the hole by a slit, at the nearest pair of corners)
		var best := [0, 0, 1e9]
		for i in ai.size():
			for j in bi.size():
				var d := (ai[i] as Vector2).distance_to(bi[j])
				if d < best[2]:
					best = [i, j, d]
		var turn := -1 if signf(_area(ai)) == signf(_area(bi)) else 1
		face = []
		for i in ai.size() + 1:
			face.append(ai[(best[0] + i) % ai.size()])
		for i in bi.size() + 1:
			face.append(bi[posmod(best[1] + i * turn, bi.size())])
	var tris := Geometry2D.triangulate_polygon(PackedVector2Array(face))
	if tris.is_empty():
		push_error("tool_shapes: a board whose outline crosses itself")
	for sz: float in [1.0, -1.0]:
		FK.grp(st, 0.3)
		for t in range(0, tris.size(), 3):
			var q := []
			for j in 3:
				var p: Vector2 = face[tris[t + j]]
				q.append([Vector3(p.x, p.y, half * sz), col, p])
			FK.tri(st, q[0], q[1], q[2], Vector3(0, 0, sz))
	for e: Array in ([[a, ai, 1.0]] + ([[b, bi, -1.0]] if not b.is_empty() else [])):
		var m: int = e[0].size()
		var way := signf(_area(e[0])) * float(e[2])
		FK.grp(st, 0.3)
		for i in m:
			var t2: Vector2 = ((e[0][(i + 1) % m] as Vector2) - e[0][i]).normalized()
			for s in 4:
				var q := []
				for v: Array in [[i, s], [i + 1, s], [i + 1, s + 1], [i, s + 1]]:
					var f := lerpf(-1.0, 1.0, v[1] / 4.0) * PI * 0.5
					var p := (e[1][int(v[0]) % m] as Vector2).lerp(e[0][int(v[0]) % m], cos(f))
					q.append([Vector3(p.x, p.y, sin(f) * half), col, p])
				FK.quad(st, q[0], q[1], q[2], q[3], Vector3(t2.y * way, -t2.x * way, sin(lerpf(-1.0, 1.0, (s + 0.5) / 4.0) * PI * 0.5)))


static func _smooth(q: Array) -> Array:
	var o := []
	var m := q.size()
	for i in m:
		for j in 3:
			o.append((q[i] as Vector2).cubic_interpolate(q[(i + 1) % m], q[(i - 1 + m) % m], q[(i + 2) % m], j / 3.0))
	return o


static func _area(q: Array) -> float:
	var s := 0.0
	for i in q.size():
		s += (q[i] as Vector2).cross(q[(i + 1) % q.size()])
	return s


static func _inset(q: Array, d: float) -> Array:
	var r := []
	var m := q.size()
	var way := signf(_area(q))
	for i in m:
		var t: Vector2 = ((q[(i + 1) % m] as Vector2) - q[(i - 1 + m) % m]).normalized()
		r.append((q[i] as Vector2) + Vector2(-t.y, t.x) * d * way)
	return r


static func _board_at(k: Dictionary, b: String, xf: Transform3D, outline: Array, half: float, col: Color) -> void:
	FK.into(_s(k, b), xf, func(t: SurfaceTool) -> void: _board(t, outline, [], half, col))


# Bits of light that jump and die (hidden till E).
static func _sparks(k: Dictionary, at: Vector3) -> void:
	for i in 10:
		var p := "Spark%d" % i
		k["!" + p] = true
		k["@" + p] = at
		FK.egg(_s(k, "x_hot", p), Vector3(0.0085, 0.0085, 0.028), Color(1.0, 0.6, 0.16, 1.0), 4, 6)


# A sawn trunk: bark up its side, its rings top and bottom.
static func _stump(k: Dictionary, r: float, h: float, seed: float) -> void:
	var rad := func(_v: float, a: float) -> float: return 1.0 + 0.022 * sin(a * 3.0) + 0.012 * sin(a * 7.0 + 1.0)
	FK.turn(_s(k, "x_bark"), [[r * 0.97, 0.0, Color(0.36, 0.26, 0.18)], [r * 1.02, 0.012], [r, h * 0.4], [r * 0.99, h - 0.012], [r * 0.965, h]], 44, seed, rad)
	FK.disc(_s(k, "x_rings"), r * 0.965, h, Color(0.78, 0.6, 0.38), 44, true, seed, rad)
	FK.disc(_s(k, "x_rings"), r * 0.97, 0.0, Color(0.6, 0.45, 0.28), 44, false, seed, rad)


# ---------------------------------------------------------------- each tool

static func build(id: String, k: Dictionary) -> void:
	match id:
		"tool_axe_felling":
			_haft(k, 0.0, 1.12, 0.027, 0.018, HICKORY, func(u: float) -> float: return 0.05 * pow(1.0 - u, 4.0) - 0.022 * sin(u * PI * 1.6) * (1.0 - u))
			_axe_head(k, 1.07, [[-0.085, 0.0, 0.046, 0.032], [-0.03, 0.0, 0.048, 0.034], [0.03, 0.0, 0.05, 0.029], [0.1, -0.004, 0.06, 0.015], [0.165, -0.012, 0.088, 0.0075], [0.212, -0.018, 0.112, 0.0008]], "x_paint", RED, 0.03)
			_eye_top(k, 1.125, 0.024, 0.016, HICKORY)
		"tool_axe_medieval":
			_haft(k, 0.0, 1.05, 0.024, 0.02, ASH, func(u: float) -> float: return 0.008 * sin(u * 7.0) * smoothstep(0.25, 0.5, u))
			_axe_head(k, 1.0, [[-0.05, 0.0, 0.05, 0.034], [0.0, 0.0, 0.052, 0.036], [0.045, -0.002, 0.045, 0.022], [0.11, -0.02, 0.062, 0.011], [0.19, -0.052, 0.115, 0.006], [0.235, -0.062, 0.15, 0.0008]], "x_iron", IRON, 0.025)
			_eye_top(k, 1.055, 0.022, 0.018, ASH)
			_wound(k, 0.07, 0.27, 0.0325, 0.0275, LEATHER, 11)
		"tool_axe_maul":
			_haft(k, 0.0, 1.1, 0.027, 0.021, YELLOW, Callable(), "x_plastic", 1.2)
			_grip(k, -0.004, 0.34, 0.039, 0.0315)
			_grip(k, 0.9, 1.02, 0.033, 0.027)
			_axe_head(k, 1.08, [[-0.125, 0.0, 0.05, 0.05], [-0.06, 0.0, 0.054, 0.052], [0.02, 0.0, 0.056, 0.052], [0.07, 0.0, 0.056, 0.036], [0.14, 0.0, 0.064, 0.013], [0.175, 0.0, 0.07, 0.001]], "x_paint", Color(0.13, 0.14, 0.15, 0.6), 0.012)
			_eye_top(k, 1.138, 0.022, 0.018, HICKORY)
			_label(k, "axe", Vector3(-0.045, 1.08, 0.0535), Vector2(0.11, 0.0715))
		"tool_axe_block": _block(k)
		"tool_hammer_claw": _claw(k)
		"tool_hammer_sledge":
			_haft(k, 0.0, 1.09, 0.027, 0.022, HICKORY)
			_loft(_s(k, "x_paint"), [[Vector3(-0.1, 1.04, 0), 0.062, 0.062], [Vector3(-0.035, 1.04, 0), 0.055, 0.055], [Vector3(0.035, 1.04, 0), 0.055, 0.055], [Vector3(0.1, 1.04, 0), 0.062, 0.062]], Vector3.UP, BLUE, 0.62, 3, 24)
			for sx: float in [-1.0, 1.0]:
				_turn(_s(k, "x_steel"), Vector3(sx * 0.1, 1.04, 0), Vector3(sx, 0, 0), [[0.058, 0.0, STEEL], [0.066, 0.006], [0.067, 0.034], [0.06, 0.045], [0.0, 0.05]], 28)
			_eye_top(k, 1.1, 0.024, 0.02, HICKORY)
			_grip(k, 0.02, 0.26, 0.038, 0.032)
		"tool_hammer_smith": _smith_hammer(k)
		"tool_hammer_mallet":
			_haft(k, 0.0, 0.89, 0.028, 0.023, BEECH, Callable(), "x_wood", 1.25)
			FK.chunk(_s(k, "x_plank"), Vector3(0, 0.79, 0), Vector3(0.36, 0.2, 0.17), 0.018, BEECH.darkened(0.08), Basis(), 0.3)
			_eye_top(k, 0.897, 0.03, 0.026, BEECH)
			for sx: float in [-1.0, 1.0]:   # iron bands that keep it from splitting
				for f: Array in [[Vector3(0, 0.1015, 0), Vector3(0.026, 0.006, 0.18)], [Vector3(0, -0.1015, 0), Vector3(0.026, 0.006, 0.18)], [Vector3(0, 0, 0.0865), Vector3(0.026, 0.206, 0.006)], [Vector3(0, 0, -0.0865), Vector3(0.026, 0.206, 0.006)]]:
					FK.chunk(_s(k, "x_iron"), Vector3(sx * 0.125, 0.79, 0) + f[0], f[1], 0.0025, IRON_W, Basis(), 0.4, 2)
				_rivet(_s(k, "x_iron"), Vector3(sx * 0.125, 0.79, 0.0893), Vector3.BACK, 0.007)
		"tool_pickaxe":
			_haft(k, 0.0, 1.08, 0.03, 0.022, HICKORY)
			_pick(k, 1.03, 0.43, "x_paint", Color(0.14, 0.15, 0.17, 0.5), false)
			_eye_top(k, 1.092, 0.027, 0.02, HICKORY)
			_grip(k, 0.02, 0.2, 0.042, 0.032)
		"tool_pickaxe_medieval":
			_haft(k, 0.0, 0.94, 0.026, 0.023, ASH, func(u: float) -> float: return 0.007 * sin(u * 8.0 + 1.0) * (1.0 - u))
			_pick(k, 0.89, 0.36, "x_iron", IRON, true)
			_eye_top(k, 0.955, 0.024, 0.02, ASH)
			_wound(k, 0.72, 0.8, 0.031, 0.028, LEATHER, 5)
		"tool_tongs": _tongs(k, false)
		"tool_tongs_hot": _tongs(k, true)
		"tool_tongs_rack": _rack(k)
		"tool_chisel": _chisel(k, 1.0, 0.075, Color(0.93, 0.58, 0.1, 0.9), true)
		"tool_chisel_roll": _chisel_roll(k)
		"tool_brush": _brush(k)
		"tool_brush_medieval": _brush_round(k)
		"tool_paint_white": _paint_pot(k, "white", Color(0.93, 0.94, 0.96, 0.9))
		"tool_paint_red": _paint_pot(k, "red", Color(0.7, 0.05, 0.05, 0.9))
		"tool_saw": _saw(k)
		"tool_saw_bow": _bow_saw(k)
		"tool_spade": _spade(k)
		"tool_spade_medieval": _spade_old(k)
		"tool_wrench": _wrench(k)
		"tool_screwdriver": _screwdriver(k)
		"tool_pliers": _pliers(k)
		"tool_level": _level(k)
		"tool_drill": _drill(k)
		"tool_drill_brace": _brace(k)
		"tool_plane": _plane(k)
		"tool_crowbar":
			_loft(_s(k, "x_paint"), [[Vector3(-0.17, 1.17, 0), 0.003, 0.034], [Vector3(-0.155, 1.205, 0), 0.01, 0.031], [Vector3(-0.11, 1.255, 0), 0.018, 0.024], [Vector3(-0.045, 1.27, 0), 0.022, 0.022], [Vector3(0.005, 1.235, 0), 0.022, 0.022], [Vector3(0.018, 1.16, 0), 0.0215, 0.0215], [Vector3(0.018, 0.85, 0), 0.0215, 0.0215],
					[Vector3(0.018, 0.3, 0), 0.0215, 0.0215], [Vector3(0.02, 0.15, 0), 0.0215, 0.023], [Vector3(0.05, 0.05, 0), 0.013, 0.031], [Vector3(0.085, -0.02, 0), 0.0025, 0.038]], Vector3.RIGHT, Color(0.08, 0.26, 0.5, 0.6), 0.6, 5, 16)
			_grip(k, 0.36, 0.72, 0.027, 0.027, 0.018)
		"tool_trowel": _trowel(k)
		"tool_bellows": _bellows(k)
		"tool_anvil": _anvil(k)
		"tool_grindstone": _grindstone(k)
		"tool_box": _toolbox(k)
		"tool_box_medieval": _tote(k)
		"tool_sawhorse": _sawhorse(k)
		"tool_nails": _nails(k)
		"tool_tape": _tape(k)


static func _claw(k: Dictionary) -> void:
	_haft(k, 0.0, 0.5, 0.036, 0.03, Color(0.12, 0.13, 0.15, 0.35), Callable(), "x_plastic", 1.18)
	_loft(_s(k, "x_steel"), [[Vector3(0, 0.46, 0), 0.026, 0.02], [Vector3(0, 0.55, 0), 0.02, 0.016], [Vector3(0, 0.76, 0), 0.0185, 0.0165], [Vector3(0, 0.83, 0), 0.03, 0.026]], Vector3.RIGHT, CHROME, 0.7, 3, 16)
	for i in 5:   # raised rings round the grip
		var y := 0.1 + 0.075 * i
		_loft(_s(k, "x_plastic"), [[Vector3(0, y, 0), 0.038, 0.032], [Vector3(0, y + 0.01, 0), 0.0425, 0.036], [Vector3(0, y + 0.02, 0), 0.038, 0.032]], Vector3.RIGHT, RED, 1.0, 1, 16)
	_loft(_s(k, "x_steel"), [[Vector3(-0.045, 0.85, 0), 0.036, 0.03], [Vector3(0.0, 0.85, 0), 0.047, 0.04], [Vector3(0.05, 0.85, 0), 0.036, 0.034]], Vector3.UP, CHROME, 0.6, 3, 20)
	_turn(_s(k, "x_steel"), Vector3(0.04, 0.85, 0), Vector3.RIGHT, [[0.028, 0.0, CHROME], [0.028, 0.03], [0.047, 0.05], [0.049, 0.054], [0.049, 0.095], [0.044, 0.102], [0.0, 0.105]], 28)
	for sz: float in [-1.0, 1.0]:   # the claw, split, curling down
		_loft(_s(k, "x_steel"), [[Vector3(-0.035, 0.855, sz * 0.015), 0.034, 0.0145], [Vector3(-0.095, 0.862, sz * 0.021), 0.026, 0.0155], [Vector3(-0.15, 0.838, sz * 0.027), 0.016, 0.0165], [Vector3(-0.192, 0.79, sz * 0.03), 0.008, 0.0155], [Vector3(-0.212, 0.742, sz * 0.031), 0.0015, 0.013]], Vector3.UP, CHROME, 0.6, 4, 16)


static func _smith_hammer(k: Dictionary, y := 0.9) -> void:
	_haft(k, 0.0, y + 0.05, 0.027, 0.021, ASH, func(u: float) -> float: return 0.004 * sin(u * 6.0))
	_loft(_s(k, "x_iron"), [[Vector3(0.14, y, 0), 0.05, 0.05, IRON_W], [Vector3(0.128, y, 0), 0.057, 0.057, IRON_W], [Vector3(0.075, y, 0), 0.057, 0.057, IRON], [Vector3(0.045, y, 0), 0.048, 0.05], [Vector3(-0.03, y, 0), 0.05, 0.052], [Vector3(-0.1, y, 0), 0.03, 0.056], [Vector3(-0.152, y, 0), 0.011, 0.058, IRON_W], [Vector3(-0.16, y, 0), 0.006, 0.054, IRON_W]],
			Vector3.UP, IRON, 0.35, 2, 20)
	_eye_top(k, y + 0.055, 0.024, 0.018, ASH)
	_wound(k, 0.075, 0.2, 0.036, 0.0295, LEATHER, 8)


static func _pick(k: Dictionary, y: float, r: float, b: String, col: Color, old: bool) -> void:
	var at := func(x: float) -> Vector3: return Vector3(x, y + 0.03 - 0.42 * x * x, 0)
	var left := -r * (0.35 if old else 1.0)   # (a miner's has a hammer's poll at its back)
	_loft(_s(k, b), [[at.call(left), 0.034 if old else 0.0035, 0.036 if old else 0.042], [at.call(left * 0.8), 0.036 if old else 0.014, 0.036 if old else 0.034], [at.call(left * 0.35), 0.03, 0.027], [at.call(-0.03), 0.04, 0.034], [at.call(0.03), 0.04, 0.034],
			[at.call(r * 0.3), 0.03, 0.026], [at.call(r * 0.65), 0.021, 0.019], [at.call(r * 0.88), 0.011, 0.01], [at.call(r), 0.0012, 0.0012]], Vector3.UP, col, 0.4, 3, 16)
	# the working ends ground bright: a skin over the paint
	_loft(_s(k, "x_steel"), [[at.call(r * 0.84), 0.0146, 0.0136], [at.call(r * 0.93), 0.0084, 0.0078], [at.call(r * 1.006), 0.0012, 0.0012]], Vector3.UP, STEEL, 0.4, 2, 16)
	if not old:
		_loft(_s(k, "x_steel"), [[at.call(left * 0.86), 0.0125, 0.0385], [at.call(left * 0.94), 0.0088, 0.0418], [at.call(left * 1.006), 0.0018, 0.0438]], Vector3.UP, STEEL, 0.4, 2, 16)
	_loft(_s(k, b), [[Vector3(0, y - 0.05, 0), 0.034, 0.028], [Vector3(0, y - 0.03, 0), 0.043, 0.037], [Vector3(0, y + 0.05, 0), 0.043, 0.037], [Vector3(0, y + 0.065, 0), 0.036, 0.03]], Vector3.RIGHT, col, 0.7, 2, 16)


# One half of a pair of tongs (sx which), written round its rivet: the rein down one side, over the rivet, the jaw up the other.
static func _tong_half(st: SurfaceTool, sx: float, scale := 1.0, gap := 0.02) -> void:
	var sts := [[-0.125, -0.8, 0.0, 0.009, 0.009, IRON_W], [-0.122, -0.77, 0.0, 0.0125, 0.0125, IRON_W], [-0.112, -0.55, 0.0, 0.0115, 0.0115, IRON], [-0.085, -0.28, 0.003, 0.0135, 0.0125, IRON], [-0.04, -0.09, 0.0135, 0.022, 0.0125, IRON], [0.0, 0.0, 0.0135, 0.038, 0.0125, IRON],
			[0.045, 0.075, 0.012, 0.022, 0.0125, IRON], [0.068, 0.14, 0.004, 0.016, 0.016, IRON], [0.05, 0.2, 0.0, 0.0155, 0.026, IRON], [gap + 0.014, 0.24, 0.0, 0.013, 0.031, IRON], [gap + 0.011, 0.33, 0.0, 0.0095, 0.031, IRON_W]]
	_loft(st, sts.map(func(s): return [Vector3(float(s[0]) * sx, s[1], float(s[2]) * sx) * scale, float(s[3]) * scale, float(s[4]) * scale, s[5]]), Vector3.RIGHT, IRON, 0.6, 3, 14, Callable(), 0.1 + 0.2 * float(sx > 0.0))


static func _tongs(k: Dictionary, hot: bool) -> void:
	var y := 0.8
	k["@JawA"] = Vector3(0, y, 0)
	k["@JawB"] = Vector3(0, y, 0)
	_tong_half(_s(k, "x_iron", "JawA"), 1.0)
	_tong_half(_s(k, "x_iron", "JawB"), -1.0)
	for sz: float in [-1.0, 1.0]:
		_rivet(_s(k, "x_iron"), Vector3(0, y, sz * 0.025), Vector3(0, 0, sz), 0.019)
	if not hot:
		return
	# a horseshoe out of the fire, one heel in the jaws, hottest at its toe
	var c := Vector3(-0.105, 1.235, 0)
	var pts := []
	for i in 25:
		var a := lerpf(-0.95, PI + 0.95, i / 24.0)
		pts.append([c + Vector3(cos(a) * 0.118, sin(a) * 0.14, 0), 0.011, 0.026, Color(1.0, 0.34, 0.07, 0.3 + 0.7 * sin(PI * minf(i / 24.0 + 0.1, 1.0)))])
	_loft(_s(k, "x_hot"), pts, Vector3.BACK, Color(1, 0.4, 0.1), 0.6, 1, 12)
	for i: int in [4, 7, 10, 14, 17, 20]:   # its nail holes
		var p: Vector3 = pts[i][0]
		for sz: float in [-1.0, 1.0]:
			FK.chunk(_s(k, "x_iron"), p + Vector3(0, 0, sz * 0.0105), Vector3(0.016, 0.011, 0.003), 0.001, Color(0.12, 0.06, 0.05), Basis(Vector3.BACK, atan2(p.y - c.y, p.x - c.x) + PI * 0.5), 0.1, 2)


# A free-standing iron rack: two feet, a bar, and on its hooks two pairs of tongs, a smith's hammer and a poker, each hanging by itself.
static func _rack(k: Dictionary) -> void:
	var st := _s(k, "x_iron")
	var H := 1.12
	for sx: float in [-1.0, 1.0]:
		var x := sx * 0.46
		_loft(st, [[Vector3(x, 0.09, 0), 0.0135, 0.0135], [Vector3(x, H * 0.5, 0), 0.0135, 0.0135], [Vector3(x, H, 0), 0.0135, 0.0135]], Vector3.RIGHT, IRON, 0.4, 2, 16)
		for sz: float in [-1.0, 1.0]:   # feet, scrolled at their ends
			_loft(st, [[Vector3(x, 0.15, 0), 0.0105, 0.0105], [Vector3(x, 0.1, sz * 0.075), 0.0105, 0.0105], [Vector3(x, 0.022, sz * 0.15), 0.0105, 0.0105], [Vector3(x, 0.012, sz * 0.2), 0.0105, 0.0105], [Vector3(x, 0.03, sz * 0.222), 0.009, 0.008], [Vector3(x, 0.045, sz * 0.208), 0.006, 0.005]], Vector3.RIGHT, IRON, 0.7, 3, 10)
		FK.into(st, Transform3D(Basis(), Vector3(x, H - 0.002, 0)), func(t: SurfaceTool) -> void: FK.turn(t, [[0.0, 0.0, IRON], [0.012, 0.0], [0.021, 0.008], [0.027, 0.03], [0.02, 0.052], [0.008, 0.066], [0.0, 0.07]], 14))
	for q: Array in [[1.03, 0.013], [0.26, 0.009]]:
		_loft(st, [[Vector3(-0.47, q[0], 0), q[1], q[1]], [Vector3(0.0, q[0], 0), q[1], q[1]], [Vector3(0.47, q[0], 0), q[1], q[1]]], Vector3.UP, IRON, 0.4, 2, 16)
	var xs := [-0.33, -0.1, 0.13, 0.33]
	for x: float in xs:   # S hooks over the bar
		var way := FW.smooth([Vector3(x, 1.02, -0.02), Vector3(x, 1.043, -0.018), Vector3(x, 1.052, 0.004), Vector3(x, 1.03, 0.022), Vector3(x, 0.985, 0.024), Vector3(x, 0.955, 0.034), Vector3(x, 0.95, 0.054), Vector3(x, 0.972, 0.068)], 2)
		FK.sweep(st, way, way.map(func(_p): return 0.006), IRON_W, 7, 0.2)
	# the tongs hang by the crook of their crossing, jaws up over the hook; the hammer and the poker by a ring
	for q: Array in [["Hang0", xs[0], 1.0], ["Hang2", xs[2], 0.9]]:
		k["@" + str(q[0])] = Vector3(q[1], 0.955, 0.05)
		var s: float = float(q[2]) * 0.8
		FK.into(_s(k, "x_iron", q[0]), Transform3D(Basis(), Vector3(0, -0.105 * s, 0)), func(t: SurfaceTool) -> void:
			_tong_half(t, 1.0, s, 0.008)
			_tong_half(t, -1.0, s, 0.008)
			for sz: float in [-1.0, 1.0]:
				_rivet(t, Vector3(0, 0, sz * 0.025 * s), Vector3(0, 0, sz), 0.018 * s))
	k["@Hang1"] = Vector3(xs[1], 0.955, 0.05)
	FK.place(k, Transform3D(Basis(Vector3.BACK, PI).scaled(Vector3.ONE * 0.72), Vector3(0, -0.045, 0)), func(kk: Dictionary) -> void: _smith_hammer(kk), "Hang1")
	k["@Hang3"] = Vector3(xs[3], 0.955, 0.05)
	for q: Array in [["Hang1", 0.024, 0.0042], ["Hang3", 0.03, 0.0065]]:
		FK.sheet(_s(k, "x_iron", q[0]), 18, 7, func(i: int, j: int) -> Array:
			var a := TAU * (i % 18) / 18.0
			var c := TAU * (j % 7) / 7.0
			var r: float = float(q[1]) + cos(c) * float(q[2])
			return [Vector3(cos(a) * r, sin(a) * r - float(q[1]) + 0.004, sin(c) * float(q[2])), IRON_W, Vector2(i / 18.0, j / 7.0)], true, 0.1)
	_loft(_s(k, "x_iron", "Hang3"), [[Vector3(0, -0.056, 0), 0.0075, 0.0075], [Vector3(0, -0.3, 0), 0.0075, 0.0075], [Vector3(0, -0.58, 0), 0.0075, 0.0075], [Vector3(0.0, -0.64, 0), 0.005, 0.005], [Vector3(0.018, -0.665, 0), 0.004, 0.004], [Vector3(0.045, -0.66, 0), 0.0012, 0.0012]], Vector3.RIGHT, IRON, 0.6, 3, 12)


# A chisel standing on its handle's end, L long, its blade w either side. modern: a clear plastic handle with a steel cap.
static func _chisel(k: Dictionary, L: float, w: float, col: Color, modern: bool, part := "") -> void:
	var h := L * 0.4
	var r := 0.062 if modern else maxf(w * 0.86, 0.022)
	if modern:
		FK.turn(_s(k, "x_plastic", part), FK.curve([[0.0, 0.02, col], [r * 0.8, 0.021], [r, 0.035], [r, h * 0.25], [r * 0.84, h * 0.55], [r * 0.95, h * 0.82], [r * 0.62, h * 0.97], [r * 0.55, h], [0.0, h]], 3), 24, 0.1,
				func(v: float, a: float) -> float: return 1.0 - 0.045 * pow(absf(cos(a * 3.0)), 6.0) * smoothstep(0.08, 0.2, v) * (1.0 - smoothstep(0.7, 0.85, v)))
		FK.turn(_s(k, "x_steel", part), [[0.0, 0.0, CHROME], [r * 0.78, 0.0], [r * 0.86, 0.006], [r * 0.86, 0.024], [r * 0.7, 0.026], [0.0, 0.026]], 24)
	else:
		FK.turn(_s(k, "x_wood", part), FK.curve([[0.0, 0.0, col], [r * 0.6, 0.002], [r * 0.92, h * 0.05], [r, h * 0.2], [r * 0.8, h * 0.5], [r * 0.92, h * 0.78], [r * 0.6, h * 0.97], [r * 0.55, h], [0.0, h]], 2), 14)
	_turn(_s(k, "x_steel" if modern else "x_iron", part), Vector3(0, h - 0.012, 0), Vector3.UP, [[0.0, 0.0, BRASS if modern else IRON_W], [r * 0.6, 0.0], [r * 0.64, 0.004], [r * 0.6, L * 0.045], [r * 0.4, L * 0.05], [0.0, L * 0.05]], 16)
	var t := 0.014 * L
	var y0 := h + L * 0.03
	var st := _s(k, "x_steel", part)
	_loft(st, [[Vector3(0, y0, 0), r * 0.36, r * 0.34], [Vector3(0, y0 + L * 0.05, 0), maxf(w * 0.36, r * 0.3), t * 0.9], [Vector3(0, y0 + L * 0.1, 0), w * 0.8, t * 0.82], [Vector3(0, y0 + L * 0.13, 0), w, t * 0.72]], Vector3.RIGHT, STEEL, 0.6, 3, 16)
	_loft(st, [[Vector3(0, y0 + L * 0.12, 0), w, t * 0.75], [Vector3(0, L * 0.93, 0), w, t * 0.7]], Vector3.RIGHT, STEEL, 0.3, 2, 16)
	_loft(st, [[Vector3(0, L * 0.93, 0), w, t * 0.7], [Vector3(0, L, -t * 0.66), w, 0.0006]], Vector3.RIGHT, STEEL.lightened(0.12), 0.3, 1, 16)


# Open on the floor: a leather roll, one end still rolled, six chisels from broad to fine in its pockets.
static func _chisel_roll(k: Dictionary) -> void:
	var W := 0.98
	var D := 0.6
	var st := _s(k, "x_leather")
	var pt := func(i: float, j: float, up: bool) -> Array:   # (i 0..1 across, j 0..1 along)
		var x := (j - 0.5) * W + 0.03
		var z := (i - 0.5) * D * (1.0 + 0.012 * sin(j * 37.0))
		return [Vector3(x, 0.012 + 0.008 * sin(x * 9.0 + z * 4.0) * cos(z * 7.0) if up else 0.0, z), LEATHER, Vector2(x, z)]
	for up: bool in [true, false]:
		FK.sheet(st, 10, 22, func(i: int, j: int) -> Array: return pt.call(i / 10.0, j / 22.0, up), up, 0.2)
	FK.grp(st)
	for j in 22:   # its cut edges
		for s: float in [0.0, 1.0]:
			FK.quad(st, pt.call(s, j / 22.0, true), pt.call(s, (j + 1) / 22.0, true), pt.call(s, (j + 1) / 22.0, false), pt.call(s, j / 22.0, false), Vector3(0, 0, s * 2.0 - 1.0))
	FK.grp(st)
	for i in 10:
		FK.quad(st, pt.call(i / 10.0, 1.0, true), pt.call((i + 1) / 10.0, 1.0, true), pt.call((i + 1) / 10.0, 1.0, false), pt.call(i / 10.0, 1.0, false), Vector3.RIGHT)
	var pts := []   # the end still rolled up
	for i in 34:
		var a := i / 33.0 * TAU * 1.6
		var r := 0.066 - 0.024 * i / 33.0
		pts.append([Vector3(-0.5 * W + 0.03 - sin(a) * r, 0.07 - cos(a) * r, 0), Vector3(-sin(a), -cos(a), 0), 0.004, D * 0.5])
	for side: float in [1.0, -1.0]:
		FK.sheet(st, 33, 6, func(i: int, j: int) -> Array:
			var q: Array = pts[i]
			return [(q[0] as Vector3) + (q[1] as Vector3) * 0.004 * side + Vector3(0, 0, (j / 6.0 - 0.5) * D), LEATHER.darkened(0.08), Vector2(i * 0.02, j / 6.0)], side < 0.0, 0.2)
		FK.grp(st)
		for i in 33:
			var a: Array = pts[i]
			var b: Array = pts[i + 1]
			var z := Vector3(0, 0, side * D * 0.5)
			var c := LEATHER.lightened(0.12)
			FK.quad(st, [(a[0] as Vector3) + (a[1] as Vector3) * 0.004 + z, c, Vector2.ZERO], [(b[0] as Vector3) + (b[1] as Vector3) * 0.004 + z, c, Vector2.ZERO], [(b[0] as Vector3) - (b[1] as Vector3) * 0.004 + z, c, Vector2.ZERO], [(a[0] as Vector3) - (a[1] as Vector3) * 0.004 + z, c, Vector2.ZERO], z)
	for e: Array in [pts[33]]:   # (the hide's inner end)
		FK.grp(st)
		var n: Vector3 = (e[1] as Vector3) * 0.004
		var z := Vector3(0, 0, D * 0.5)
		FK.quad(st, [(e[0] as Vector3) + n + z, LEATHER, Vector2.ZERO], [(e[0] as Vector3) - n + z, LEATHER, Vector2.ZERO], [(e[0] as Vector3) - n - z, LEATHER, Vector2.ZERO], [(e[0] as Vector3) + n - z, LEATHER, Vector2.ZERO], ((e[0] as Vector3) - pts[32][0]))
	var ws := [0.052, 0.044, 0.036, 0.029, 0.022, 0.016]
	for i in 6:   # handles toward +z, each lying in its pocket
		var x := -0.33 + 0.148 * i
		var L := 0.62 - 0.02 * i
		var r := maxf(float(ws[i]) * 0.86, 0.022)
		var tilt := asin((r + 0.02 - 0.03) / (L * 0.9))
		k["@Chis%d" % i] = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + tilt), Vector3(x, r + 0.021, 0.34))
		_chisel(k, L, ws[i], [OAK, BEECH, DARK][i % 3], false, "Chis%d" % i)
		# the pocket: a strip of hide bridged over the blade
		_loft(st, [[Vector3(x - 0.07, 0.016, -0.14), 0.09, 0.004], [Vector3(x - 0.06, 0.05, -0.14), 0.09, 0.004], [Vector3(x, 0.07, -0.14), 0.09, 0.004], [Vector3(x + 0.06, 0.05, -0.14), 0.09, 0.004], [Vector3(x + 0.07, 0.016, -0.14), 0.09, 0.004]], Vector3.BACK, LEATHER.lightened(0.05), 0.6, 3, 8)


# A decorator's wide brush, dipped: an enamelled handle with a hole, a steel ferrule, bristles thick with paint.
static func _brush(k: Dictionary) -> void:
	_loft(_s(k, "x_plastic"), [[Vector3(0, 0.0, 0), 0.018, 0.012], [Vector3(0, 0.02, 0), 0.033, 0.0185], [Vector3(0, 0.1, 0), 0.042, 0.022], [Vector3(0, 0.27, 0), 0.03, 0.024], [Vector3(0, 0.4, 0), 0.038, 0.029], [Vector3(0, 0.5, 0), 0.115, 0.036], [Vector3(0, 0.545, 0), 0.15, 0.038], [Vector3(0, 0.56, 0), 0.152, 0.038]], Vector3.RIGHT, Color(0.72, 0.09, 0.07, 0.9), 0.75, 4, 24)
	for sz: float in [-1.0, 1.0]:   # (the hole it hangs by)
		_turn(_s(k, "x_plastic"), Vector3(0, 0.055, sz * 0.0195), Vector3(0, 0, sz), [[0.017, 0.0, Color(0.9, 0.88, 0.8, 0.6)], [0.016, 0.003], [0.011, 0.003], [0.0105, 0.0004, Color(0.06, 0.05, 0.05, 0.1)], [0.0, 0.0004]], 16)
	_label(k, "brush", Vector3(0, 0.262, 0.0262), Vector2(0.126, 0.03), Basis(Vector3.BACK, PI * 0.5))
	var ferrule := []
	for y: Array in [[0.555, 0.0], [0.575, 0.002], [0.6, 0.0], [0.655, 0.0], [0.675, 0.002], [0.69, 0.0]]:
		ferrule.append([Vector3(0, y[0], 0), 0.156 + float(y[1]), 0.0405 + float(y[1])])
	_loft(_s(k, "x_steel"), ferrule, Vector3.RIGHT, CHROME, 0.3, 2, 24)
	for x: float in [-0.12, -0.04, 0.04, 0.12]:
		for sz: float in [-1.0, 1.0]:
			_rivet(_s(k, "x_steel"), Vector3(x, 0.627, sz * 0.0405), Vector3(0, 0, sz), 0.0075, CHROME)
	var hair := Color(0.2, 0.15, 0.1, 0.0)
	var paint := Color(0.16, 0.5, 0.72, 1.0)
	_loft(_s(k, "x_bristle"), [[Vector3(0, 0.68, 0), 0.151, 0.036, hair], [Vector3(0, 0.76, 0), 0.158, 0.042, hair], [Vector3(0, 0.82, 0), 0.161, 0.041, hair], [Vector3(0, 0.85, 0), 0.161, 0.038, paint], [Vector3(0, 0.95, 0.0), 0.153, 0.02, paint], [Vector3(0, 0.985, 0.0), 0.14, 0.006, paint]], Vector3.RIGHT, hair, 0.55, 3, 40,
			func(p: Vector3, u: float, x: float) -> Vector3: return p + Vector3(0, 0.016 * u * u * sin(x * 31.0) * absf(sin(x * 13.0)) - 0.02 * x * x * u, 0))
	_stroke(k, paint, 0.29)


static func _brush_round(k: Dictionary) -> void:
	FK.turn(_s(k, "x_wood"), FK.curve([[0.0, 0.0, OAK], [0.02, 0.003], [0.03, 0.03], [0.022, 0.07], [0.026, 0.14], [0.034, 0.3], [0.036, 0.42], [0.045, 0.55], [0.066, 0.62], [0.07, 0.66], [0.07, 0.7], [0.0, 0.7]], 3), 20, 0.2)
	var cord := [[0.064, 0.614, Color(0.76, 0.64, 0.42)]]
	for i in 7:   # bound on with cord
		var y := 0.622 + 0.013 * i
		cord.append_array([[0.069, y - 0.0062], [0.0755, y - 0.003], [0.0755, y + 0.003]])
	cord.append_array([[0.06, 0.712], [0.0, 0.712]])
	FK.turn(_s(k, "x_leather"), cord, 24, 0.3)
	var hair := Color(0.66, 0.53, 0.36, 0.0)
	var paint := Color(0.7, 0.45, 0.08, 1.0)   # (ochre)
	var prof := FK.curve([[0.0, 0.699, hair], [0.058, 0.7], [0.078, 0.77], [0.087, 0.84], [0.086, 0.865, paint], [0.082, 0.9], [0.06, 0.965], [0.026, 1.0], [0.0, 1.008]], 3)
	var cs := []
	var cur := hair
	for e: Array in prof:
		if e.size() > 2:
			cur = e[2]
		cs.append(cur)
	FK.sheet(_s(k, "x_bristle"), prof.size() - 1, 36, func(i: int, j: int) -> Array:   # (UVs along the hairs, not round them)
		var a := TAU * (j % 36) / 36.0
		var r: float = float(prof[i][0]) * (1.0 + 0.03 * i / prof.size() * sin(a * 9.0) * sin(a * 4.0 + 1.0))
		return [Vector3(cos(a) * r, prof[i][1], sin(a) * r), cs[i], Vector2(prof[i][1], TAU * 0.08 * j / 36.0)], true, 0.3)
	_stroke(k, paint, 0.15)


# The stroke a brush leaves (hidden till E): a skin of paint one metre long (tool_props.gd pose() fits it), streaked, ragged at its end.
static func _stroke(k: Dictionary, col: Color, w: float) -> void:
	k["!Stroke"] = true
	FK.sheet(_s(k, "x_bristle", "Stroke"), 16, 14, func(i: int, j: int) -> Array:
		var x := j / 14.0 * 2.0 - 1.0
		var end := 1.0 - 0.16 * absf(sin(x * 7.0 + 1.0)) * absf(cos(x * 17.0))
		return [Vector3(x * w * 0.5, i / 16.0 * end, 0.004 + 0.0016 * absf(sin(x * 19.0))), col, Vector2(i / 16.0, x * w * 0.5)], false, 0.4)


static func _paint_pot(k: Dictionary, what: String, paint: Color) -> void:
	var r := 0.205
	var h := 0.4
	var tin := Color(0.72, 0.735, 0.76, 0.55)
	FK.turn(_s(k, "x_steel"), [[0.0, 0.008, tin], [r * 0.93, 0.008], [r * 0.95, 0.0], [r, 0.0], [r * 1.012, 0.006], [r, 0.014], [r, 0.02], [r, h - 0.02], [r, h - 0.014], [r * 1.02, h - 0.006], [r * 1.012, h], [r * 0.9, h], [r * 0.89, h - 0.008], [r * 0.9, h - 0.012], [r * 0.9, h - 0.03], [r * 0.985, h - 0.034], [r * 0.985, h - 0.09]], 48, 0.1)
	FK.turn(_s(k, "x_moist"), [[0.0, h - 0.098, paint], [r * 0.95, h - 0.098], [r * 0.984, h - 0.09], [r * 0.984, h - 0.075], [r * 0.97, h - 0.078], [r * 0.6, h - 0.079], [r * 0.25, h - 0.079], [0.0, h - 0.079]], 40, 0.1)
	_wrap(k, what, r + 0.0012, r + 0.0012, 0.05, 0.32, 1.86)
	for sx: float in [-1.0, 1.0]:   # ears, and the wire handle laid down behind
		_turn(_s(k, "x_steel"), Vector3(sx * r * 0.985, h - 0.055, 0), Vector3(sx, 0, 0), [[0.024, 0.0, tin], [0.022, 0.007], [0.011, 0.0085], [0.01, 0.017], [0.0, 0.019]], 16)
	var bail := []
	for i in 25:
		var a := PI * i / 24.0
		bail.append(Vector3(cos(a) * (r + 0.013), h - 0.055 - sin(a) * 0.05, -sin(a) * (r + 0.02)))
	FK.sweep(_s(k, "x_steel"), bail, bail.map(func(_p): return 0.0045), tin, 7, 0.1, Vector3.UP)
	# a stick to stir it with, coated where it has been in
	k["@Stick"] = Transform3D(Basis(Vector3.BACK, -0.42) * Basis(Vector3.RIGHT, 0.1), Vector3(-0.03, h - 0.085, 0.0))
	_loft(_s(k, "x_wood", "Stick"), [[Vector3(0, -0.02, 0), 0.02, 0.0045], [Vector3(0, 0.2, 0), 0.02, 0.0045], [Vector3(0, 0.4, 0), 0.02, 0.0045]], Vector3.RIGHT, ASH.lightened(0.1), 0.35, 2, 12)
	_loft(_s(k, "x_moist", "Stick"), [[Vector3(0, -0.024, 0), 0.0215, 0.0064], [Vector3(0, 0.06, 0), 0.0215, 0.0062], [Vector3(0, 0.095, 0), 0.021, 0.0055]], Vector3.RIGHT, paint, 0.4, 2, 12)


# A panel saw: a tapering blade with real teeth, a beech handle bolted on with brass.
static func _saw(k: Dictionary) -> void:
	var pts := [Vector2(-0.17, 0.2), Vector2(-0.06, 1.12), Vector2(-0.045, 1.14), Vector2(0.03, 1.14)]
	for i in 44:   # teeth down the cutting side
		var y := lerpf(1.135, 0.2, i / 44.0)
		var x := lerpf(0.036, 0.13, i / 44.0)
		pts.append(Vector2(x + 0.0165, y - 0.004))
		pts.append(Vector2(x, y - 0.0185))
	pts.append(Vector2(0.13, 0.19))
	FW.plate_cut_in(_s(k, "x_steel"), pts, 0.0032, Transform3D(), STEEL)
	_label(k, "saw", Vector3(-0.035, 0.5, 0.0037), Vector2(0.22, 0.0715), Basis(Vector3.BACK, PI * 0.5), 0.0)
	_board(_s(k, "x_wood"), [Vector2(-0.16, 0.3), Vector2(-0.19, 0.24), Vector2(-0.185, 0.16), Vector2(-0.21, 0.1), Vector2(-0.215, 0.03), Vector2(-0.165, -0.005), Vector2(-0.09, 0.012), Vector2(-0.03, 0.0), Vector2(0.05, -0.012), Vector2(0.115, 0.012), Vector2(0.15, 0.07), Vector2(0.135, 0.13), Vector2(0.15, 0.19), Vector2(0.135, 0.27), Vector2(0.09, 0.31), Vector2(0.0, 0.27), Vector2(-0.09, 0.27)],
			[Vector2(-0.13, 0.085), Vector2(-0.125, 0.15), Vector2(-0.07, 0.175), Vector2(0.03, 0.175), Vector2(0.075, 0.14), Vector2(0.075, 0.085), Vector2(0.03, 0.06), Vector2(-0.07, 0.06)], 0.021, BEECH.darkened(0.1))
	for p: Vector2 in [Vector2(-0.1, 0.225), Vector2(0.0, 0.22), Vector2(0.095, 0.235)]:
		for sz: float in [-1.0, 1.0]:
			_turn(_s(k, "x_steel"), Vector3(p.x, p.y, sz * 0.0205), Vector3(0, 0, sz), [[0.017, 0.0, BRASS], [0.016, 0.004], [0.0, 0.005]], 16)


# A frame saw of the old sort: two curved cheeks, a stretcher, a twisted cord on one side, the blade on the other.
static func _bow_saw(k: Dictionary) -> void:
	for sy: float in [-1.0, 1.0]:
		var y := 0.55 + sy * 0.5
		_loft(_s(k, "x_plank"), [[Vector3(-0.3, y - sy * 0.03, 0), 0.016, 0.014], [Vector3(-0.27, y - sy * 0.012, 0), 0.024, 0.018], [Vector3(-0.12, y + sy * 0.012, 0), 0.024, 0.019], [Vector3(0.02, y + sy * 0.004, 0), 0.036, 0.022], [Vector3(0.16, y + sy * 0.02, 0), 0.026, 0.02], [Vector3(0.27, y + sy * 0.008, 0), 0.03, 0.021], [Vector3(0.3, y, 0), 0.02, 0.016]], Vector3.UP, OAK, 0.6, 3, 16)
		_turn(_s(k, "x_wood"), Vector3(0.245, y + sy * 0.02, 0), Vector3(0, sy, 0), FK.curve([[0.014, 0.0, DARK], [0.02, 0.02], [0.028, 0.06], [0.024, 0.11], [0.014, 0.135], [0.0, 0.14]], 2), 16)   # (the knobs that turn the blade)
	_loft(_s(k, "x_wood"), [[Vector3(0.02, 0.06, 0), 0.017, 0.013], [Vector3(0.02, 0.55, 0), 0.02, 0.015], [Vector3(0.02, 1.04, 0), 0.017, 0.013]], Vector3.RIGHT, OAK.lightened(0.08), 0.6, 2, 16)
	var pts := [Vector2(0.232, 0.04)]
	for i in 40:
		var y := lerpf(0.045, 1.05, i / 40.0)
		pts.append(Vector2(0.266, y))
		pts.append(Vector2(0.279, y + 0.016))
	pts.append_array([Vector2(0.266, 1.055), Vector2(0.232, 1.06)])
	FW.plate_cut_in(_s(k, "x_steel"), pts, 0.0028, Transform3D(), STEEL)
	for s: float in [0.0, PI]:   # the cord: two strands twisted tight by a toggle
		var c := []
		for i in 61:
			var u := i / 60.0
			var a := u * TAU * 7.0 + s
			var r := 0.0085 + 0.006 * absf(u - 0.5) * 2.0
			c.append(Vector3(-0.275 + cos(a) * r, lerpf(0.045, 1.055, u), sin(a) * r))
		FK.sweep(_s(k, "x_leather"), c, c.map(func(_p): return 0.0058), Color(0.74, 0.62, 0.42), 6, 0.3)
	_loft(_s(k, "x_plank"), [[Vector3(-0.3, 0.55, 0), 0.008, 0.007], [Vector3(-0.15, 0.55, 0), 0.0095, 0.007], [Vector3(0.012, 0.55, 0.0), 0.008, 0.006]], Vector3.UP, DARK, 0.8, 2, 10)


# A dished blade from y0 to y1, w either side, th thick, its end curved by `tip`.
static func _dish(st: SurfaceTool, y0: float, y1: float, w: Callable, tip: float, th: float, col: Color) -> void:
	for sz: float in [1.0, -1.0]:
		FK.sheet(st, 14, 12, func(i: int, j: int) -> Array:
			var u := i / 14.0
			var x := j / 12.0 * 2.0 - 1.0
			var hw: float = w.call(u)
			var dish := 0.05 * (1.0 - x * x) * (1.0 - 0.5 * u) - 0.02 * u
			var y := lerpf(y0, y1, u) - tip * x * x * smoothstep(0.6, 1.0, u)
			return [Vector3(x * hw, y, -dish + sz * th * (1.0 - smoothstep(0.86, 1.0, maxf(absf(x), absf(u * 2.0 - 1.0))))), col, Vector2(y, x * hw)], sz < 0.0, 0.2)


static func _spade(k: Dictionary) -> void:
	_dish(_s(k, "x_steel"), 1.0, 1.36, func(u: float) -> float: return 0.135 * (1.0 - 0.1 * u), 0.055, 0.006, STEEL)
	for sx: float in [-1.0, 1.0]:   # the tread, rolled over
		_loft(_s(k, "x_steel"), [[Vector3(sx * 0.02, 1.0, -0.045), 0.008, 0.011], [Vector3(sx * 0.08, 1.0, -0.03), 0.008, 0.011], [Vector3(sx * 0.136, 0.998, 0.0), 0.007, 0.01]], Vector3.UP, STEEL, 0.6, 2, 10)
	_loft(_s(k, "x_steel"), [[Vector3(0, 0.72, 0.0), 0.024, 0.022], [Vector3(0, 0.74, 0.0), 0.026, 0.024], [Vector3(0, 0.9, 0.0), 0.027, 0.024], [Vector3(0, 1.0, -0.018), 0.031, 0.022], [Vector3(0, 1.08, -0.034), 0.024, 0.014], [Vector3(0, 1.17, -0.036), 0.005, 0.003]], Vector3.RIGHT, STEEL, 0.9, 3, 16)
	_loft(_s(k, "x_wood"), [[Vector3(0, 0.1, 0), 0.02, 0.019], [Vector3(0, 0.4, 0), 0.0215, 0.0205], [Vector3(0, 0.76, 0), 0.0215, 0.0205]], Vector3.RIGHT, ASH, 1.0, 3, 14)
	var g := _s(k, "x_plastic")
	var green := Color(0.1, 0.42, 0.24, 0.5)
	for sx: float in [-1.0, 1.0]:   # a D grip
		_loft(g, [[Vector3(sx * 0.004, 0.16, 0), 0.022, 0.021], [Vector3(sx * 0.02, 0.11, 0), 0.018, 0.019], [Vector3(sx * 0.066, 0.06, 0), 0.013, 0.018], [Vector3(sx * 0.076, 0.016, 0), 0.0125, 0.0185]], Vector3.RIGHT, green, 0.8, 3, 14)
	_loft(g, [[Vector3(-0.082, 0.018, 0), 0.019, 0.019], [Vector3(0, 0.018, 0), 0.021, 0.021], [Vector3(0.082, 0.018, 0), 0.019, 0.019]], Vector3.UP, green, 1.0, 3, 16)


static func _spade_old(k: Dictionary) -> void:
	_dish(_s(k, "x_wood"), 0.94, 1.33, func(u: float) -> float: return 0.125 * (1.0 - 0.16 * smoothstep(0.6, 1.0, u)), 0.09, 0.012, OAK)
	_loft(_s(k, "x_wood"), [[Vector3(0, 0.05, 0), 0.022, 0.021], [Vector3(0, 0.5, 0), 0.0235, 0.022], [Vector3(0, 0.88, 0), 0.026, 0.024], [Vector3(0, 0.96, -0.02), 0.05, 0.026], [Vector3(0, 1.02, -0.032), 0.034, 0.02], [Vector3(0, 1.1, -0.036), 0.01, 0.01]], Vector3.RIGHT, OAK, 1.0, 3, 16)
	_loft(_s(k, "x_plank"), [[Vector3(-0.1, 0.035, 0), 0.015, 0.016], [Vector3(-0.07, 0.035, 0), 0.022, 0.021], [Vector3(0, 0.035, 0), 0.025, 0.024], [Vector3(0.07, 0.035, 0), 0.022, 0.021], [Vector3(0.1, 0.035, 0), 0.015, 0.016]], Vector3.UP, OAK, 1.0, 3, 16)   # (a T for the hands)
	var st := _s(k, "x_iron")   # an iron shoe round its edge, nailed
	var rim := []
	for i in 27:
		var a := i / 26.0
		var s := absf(a - 0.5) * 2.0
		if s > 0.4:
			var u := lerpf(0.82, 0.25, (s - 0.4) / 0.6)
			rim.append([Vector3(signf(a - 0.5) * 0.125 * (1.0 - 0.16 * smoothstep(0.6, 1.0, u)), lerpf(0.94, 1.33, u) - 0.09 * smoothstep(0.6, 1.0, u), 0.02 * u), 0.02, 0.0145])
		else:
			var x := (a - 0.5) * 2.0 / 0.4
			rim.append([Vector3(x * 0.106, 1.322 - 0.09 * x * x, 0.02 - 0.025 * (1.0 - x * x)), 0.02, 0.0145])
	_loft(st, rim, Vector3.RIGHT, IRON, 0.7, 1, 10)
	for x: float in [-1.0, 1.0]:
		for y: float in [1.07, 1.16]:
			_rivet(st, Vector3(x * 0.123, y, 0.024), Vector3.BACK, 0.007)


static func _wrench(k: Dictionary) -> void:
	var st := _s(k, "x_steel")
	_loft(st, [[Vector3(0, 0.0, 0), 0.022, 0.012], [Vector3(0, 0.012, 0), 0.031, 0.0155], [Vector3(0, 0.09, 0), 0.035, 0.0165], [Vector3(0, 0.35, 0), 0.033, 0.0175], [Vector3(0, 0.58, 0), 0.038, 0.021], [Vector3(0.0, 0.69, 0), 0.056, 0.027]], Vector3.RIGHT, CHROME, 0.55, 3, 20)
	for sz: float in [-1.0, 1.0]:
		_loft(_s(k, "x_paint"), [[Vector3(0, 0.13, sz * 0.0168), 0.017, 0.0014], [Vector3(0, 0.35, sz * 0.0182), 0.017, 0.0014], [Vector3(0, 0.56, sz * 0.021), 0.019, 0.0014]], Vector3.RIGHT, RED, 0.4, 2, 12)
		_turn(st, Vector3(0, 0.06, sz * 0.0158), Vector3(0, 0, sz), [[0.021, 0.0, CHROME], [0.019, 0.003], [0.0145, 0.003], [0.014, 0.0009, Color(0.07, 0.07, 0.08, 0.2)], [0.0, 0.0009]], 20)
	# the head: a fixed jaw, set at an angle; the other slides on a worm
	var t := Basis(Vector3.BACK, 0.2)
	var o := Vector3(0, 0.78, 0)
	FW.plate_cut_in(st, [Vector2(-0.075, -0.1), Vector2(-0.1, -0.02), Vector2(-0.105, 0.09), Vector2(-0.085, 0.175), Vector2(-0.045, 0.195), Vector2(-0.03, 0.17), Vector2(-0.034, 0.045), Vector2(-0.02, 0.022), Vector2(0.105, 0.022), Vector2(0.12, 0.004), Vector2(0.115, -0.045), Vector2(0.07, -0.085), Vector2(0.04, -0.125), Vector2(-0.04, -0.125)], 0.03, Transform3D(t, o), CHROME)
	k["@Slide"] = Transform3D(t, o)
	FW.plate_cut_in(_s(k, "x_steel", "Slide"), [Vector2(0.042, 0.0215), Vector2(0.04, 0.12), Vector2(0.03, 0.16), Vector2(0.045, 0.185), Vector2(0.085, 0.15), Vector2(0.105, 0.09), Vector2(0.112, 0.0215)], 0.0265, Transform3D(), STEEL)
	k["@Worm"] = Transform3D(t * Basis(Vector3.BACK, PI * 0.5), o + t * Vector3(0.052, -0.02, 0))
	FK.turn(_s(k, "x_steel", "Worm"), [[0.0, -0.035, STEEL], [0.032, -0.035], [0.0345, -0.031], [0.0345, 0.031], [0.032, 0.035], [0.0, 0.035]], 32, 0.2, func(_v: float, a: float) -> float: return 1.0 + (0.06 if int(roundf(a / TAU * 32.0)) % 4 < 2 else 0.0))
	for sz: float in [-1.0, 1.0]:   # (the worm stands out of a window in the head)
		_dark(k, o + t * Vector3(0.052, -0.02, sz * 0.0303), t if sz > 0.0 else t * Basis(Vector3.UP, PI), Vector2(0.084, 0.052))


static func _screwdriver(k: Dictionary) -> void:
	var st := _s(k, "x_plastic")
	var red := Color(0.88, 0.1, 0.07, 0.9)
	FK.turn(st, FK.curve([[0.0, 0.0, red], [0.04, 0.003], [0.066, 0.022], [0.078, 0.07], [0.08, 0.22], [0.07, 0.29], [0.05, 0.325], [0.056, 0.35], [0.05, 0.375], [0.03, 0.39], [0.0, 0.39]], 3), 48, 0.2, func(v: float, a: float) -> float:
		return 1.0 - 0.13 * pow(absf(cos(a * 3.0)), 5.0) * smoothstep(0.1, 0.24, v) * (1.0 - smoothstep(0.58, 0.7, v)))
	for i in 6:   # soft black inlays between the flutes
		var a := TAU * i / 6.0 + PI / 6.0
		var d := Vector3(cos(a), 0, sin(a))
		_loft(st, [[d * 0.0755 + Vector3(0, 0.075, 0), 0.002, 0.002], [d * 0.0785 + Vector3(0, 0.1, 0), 0.011, 0.004], [d * 0.0785 + Vector3(0, 0.21, 0), 0.011, 0.004], [d * 0.0745 + Vector3(0, 0.24, 0), 0.002, 0.002]], Vector3(-sin(a), 0, cos(a)), BLACK, 0.9, 2, 10)
	_loft(_s(k, "x_steel"), [[Vector3(0, 0.38, 0), 0.02, 0.02, CHROME], [Vector3(0, 0.9, 0), 0.02, 0.02, CHROME], [Vector3(0, 0.94, 0), 0.026, 0.017, STEEL], [Vector3(0, 0.985, 0), 0.032, 0.008, STEEL], [Vector3(0, 1.04, 0), 0.03, 0.0035, STEEL]], Vector3.RIGHT, CHROME, 0.95, 3, 18)


static func _pliers(k: Dictionary) -> void:
	var y := 0.62
	for q: Array in [["JawA", 1.0], ["JawB", -1.0]]:
		var sx: float = q[1]
		k["@" + str(q[0])] = Vector3(0, y, 0)
		var st := _s(k, "x_steel", q[0])
		var w := func(x: float, yy: float, z := 0.0) -> Vector3: return Vector3(x * sx, yy, z * sx)
		_loft(st, [[w.call(-0.1, -0.2, 0.0), 0.017, 0.018], [w.call(-0.055, -0.08, 0.006), 0.026, 0.02], [w.call(0.0, 0.0, 0.0165), 0.066, 0.0155], [w.call(0.03, 0.07, 0.006), 0.036, 0.022], [w.call(0.034, 0.1, 0.0), 0.0305, 0.03], [w.call(0.027, 0.26, 0.0), 0.0195, 0.024], [w.call(0.02, 0.29, 0.0), 0.0135, 0.018]], Vector3.RIGHT, STEEL, 0.55, 3, 16)
		for i in 8:   # teeth in the grip
			FK.chunk(st, w.call(0.0045, 0.12 + 0.019 * i, 0.0), Vector3(0.0075, 0.009, 0.036), 0.0015, STEEL.darkened(0.12), Basis(), 0.1, 2)
		_loft(_s(k, "x_plastic", q[0]), [[w.call(-0.112, -0.62), 0.014, 0.015], [w.call(-0.113, -0.6), 0.025, 0.024], [w.call(-0.128, -0.45), 0.026, 0.026], [w.call(-0.133, -0.33), 0.0245, 0.0255], [w.call(-0.112, -0.21), 0.0245, 0.026], [w.call(-0.09, -0.155, 0.003), 0.03, 0.027], [w.call(-0.083, -0.14, 0.003), 0.024, 0.022]], Vector3.RIGHT, Color(0.12, 0.35, 0.68, 0.5), 0.85, 4, 16)
	for sz: float in [-1.0, 1.0]:
		_turn(_s(k, "x_steel"), Vector3(0, y, sz * 0.031), Vector3(0, 0, sz), [[0.026, 0.0, CHROME], [0.024, 0.005], [0.0, 0.007]], 20)


# On edge, as it is used: an I-beam with a vial in the middle of its top and a round one at each end.
static func _level(k: Dictionary) -> void:
	var L := 1.34
	var H := 0.19
	var D := 0.075
	var st := _s(k, "x_paint")
	var c := Color(0.97, 0.73, 0.06, 0.75)
	for y: float in [0.018, H - 0.018]:
		FK.chunk(st, Vector3(0, y, 0), Vector3(L - 0.04, 0.036, D), 0.005, c, Basis(), 0.1, 2)
	FK.chunk(st, Vector3(0, H * 0.5, 0), Vector3(L - 0.05, H - 0.06, D * 0.42), 0.004, c.darkened(0.06), Basis(), 0.2, 2)
	for sx: float in [-1.0, 1.0]:
		FK.chunk(_s(k, "x_plastic"), Vector3(sx * (L * 0.5 - 0.02), H * 0.5, 0), Vector3(0.045, H, D + 0.008), 0.012, BLACK)
		for sz: float in [-1.0, 1.0]:
			_turn(_s(k, "x_plastic"), Vector3(sx * 0.47, H * 0.5, sz * D * 0.2), Vector3(0, 0, sz), [[0.0, 0.0, BLACK], [0.058, 0.0], [0.058, 0.02], [0.05, 0.024], [0.046, 0.012], [0.0, 0.012, Color(0.9, 0.95, 0.5, 0.95)]], 28)
			_label(k, "level", Vector3(sx * 0.255, H * 0.5, sz * (D * 0.21 + 0.0012)), Vector2(0.24, 0.0515), Basis() if sz > 0.0 else Basis(Vector3.UP, PI))
			_turn(_s(k, "x_brew"), Vector3(sx * 0.47, H * 0.5 - 0.036, sz * (D * 0.2 + 0.014)), Vector3.UP, [[0.0, 0.0, Color(0.62, 0.9, 0.1, 1.0)], [0.009, 0.002], [0.0115, 0.02], [0.0115, 0.052], [0.009, 0.07], [0.0, 0.072]], 12)
	# the middle vial: green spirit, two rings, the bubble (a part: E sets it wandering)
	FK.chunk(_s(k, "x_plastic"), Vector3(0, H - 0.05, 0), Vector3(0.17, 0.062, D * 0.62), 0.01, BLACK)
	_turn(_s(k, "x_brew"), Vector3(-0.062, H - 0.01, 0), Vector3.RIGHT, [[0.0, 0.0, Color(0.62, 0.9, 0.1, 1.0)], [0.017, 0.002], [0.019, 0.03], [0.019, 0.094], [0.017, 0.122], [0.0, 0.124]], 20)
	k["@Bubble"] = Vector3(0, H + 0.0075, 0)
	FK.egg(_s(k, "x_plastic", "Bubble"), Vector3(0.017, 0.0052, 0.0095), Color(0.93, 1.0, 0.72, 0.95), 6, 12)
	for sx: float in [-1.0, 1.0]:
		_turn(_s(k, "x_plastic"), Vector3(sx * 0.026 - 0.0015, H - 0.01, 0), Vector3.RIGHT, [[0.018, 0.0, BLACK], [0.0205, 0.0], [0.0205, 0.003], [0.018, 0.003], [0.018, 0.0]], 20)
	_label(k, "vial", Vector3(0, H - 0.055, D * 0.315), Vector2(0.09, 0.05))


# Standing on its battery, its bit along +x.
static func _drill(k: Dictionary) -> void:
	var st := _s(k, "x_plastic")
	var c := Color(0.86, 0.36, 0.05, 0.5)
	var y := 0.5
	FK.chunk(st, Vector3(-0.045, 0.05, 0), Vector3(0.32, 0.1, 0.19), 0.02, BLACK, Basis(), 0.1)
	FK.chunk(st, Vector3(-0.045, 0.112, 0), Vector3(0.27, 0.04, 0.16), 0.014, c.darkened(0.08))
	_loft(st, [[Vector3(-0.05, 0.12, 0), 0.075, 0.056], [Vector3(-0.058, 0.19, 0), 0.053, 0.045], [Vector3(-0.062, 0.29, 0), 0.05, 0.044], [Vector3(-0.045, 0.4, 0), 0.06, 0.05], [Vector3(-0.04, 0.46, 0), 0.078, 0.058]], Vector3.RIGHT, c, 0.8, 4, 24)
	_loft(st, [[Vector3(-0.099, 0.2, 0), 0.016, 0.0375], [Vector3(-0.107, 0.29, 0), 0.0165, 0.0385], [Vector3(-0.094, 0.39, 0), 0.018, 0.041]], Vector3.RIGHT, BLACK, 0.8, 4, 16)   # (rubber down its back)
	_turn(st, Vector3(-0.21, y, 0), Vector3.RIGHT, [[0.0, 0.0, BLACK], [0.05, 0.002], [0.07, 0.014], [0.08, 0.034], [0.084, 0.06], [0.0855, 0.09], [0.0855, 0.091, c, true], [0.09, 0.1], [0.0915, 0.15], [0.09, 0.2], [0.086, 0.27], [0.078, 0.3], [0.067, 0.314], [0.066, 0.315, BLACK, true], [0.066, 0.355], [0.055, 0.366], [0.0, 0.366]], 32)
	for i in 3:   # vents
		for sz: float in [-1.0, 1.0]:
			FK.chunk(st, Vector3(-0.18 + 0.022 * i, y, sz * 0.076), Vector3(0.009, 0.07, 0.018), 0.004, Color(0.03, 0.03, 0.035, 0.1), Basis(), 0.0, 2)
	for sz: float in [-1.0, 1.0]:   # (its maker's plate, on a flat let into each side)
		FK.chunk(st, Vector3(-0.045, y + 0.006, sz * 0.083), Vector3(0.165, 0.066, 0.022), 0.006, BLACK, Basis(), 0.0, 2)
		_label(k, "drill", Vector3(-0.045, y + 0.006, sz * 0.0945), Vector2(0.15, 0.055), Basis() if sz > 0.0 else Basis(Vector3.UP, PI))
	_loft(st, [[Vector3(0.018, 0.41, 0), 0.03, 0.014], [Vector3(0.022, 0.37, 0), 0.026, 0.015], [Vector3(0.006, 0.33, 0), 0.016, 0.013]], Vector3.RIGHT, Color(0.75, 0.08, 0.05, 0.5), 0.8, 3, 14)   # the trigger
	k["@Chuck"] = Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(0.156, y, 0))
	FK.turn(_s(k, "x_plastic", "Chuck"), [[0.0, 0.0, BLACK], [0.05, 0.0], [0.056, 0.006], [0.056, 0.055], [0.05, 0.062], [0.04, 0.062]], 36, 0.1, func(_v: float, a: float) -> float: return 1.0 - (0.045 if int(roundf(a / TAU * 36.0)) % 3 == 0 else 0.0))
	FK.turn(_s(k, "x_steel", "Chuck"), [[0.049, 0.058, STEEL], [0.047, 0.075], [0.026, 0.105], [0.022, 0.108], [0.0, 0.108]], 24)
	FK.sheet(_s(k, "x_steel", "Chuck"), 48, 16, func(i: int, j: int) -> Array:   # the bit: two flutes twisted round it
		var u := i / 48.0
		var a := TAU * (j % 16) / 16.0
		var h := 0.105 + 0.27 * u
		var r := 0.0165 * (1.0 - 0.45 * pow(absf(cos(a)), 3.0) * smoothstep(0.1, 0.25, u)) * (1.0 - smoothstep(0.93, 1.0, u) * 0.96)
		var tw := a - u * TAU * 2.6
		return [Vector3(cos(tw) * r, h, sin(tw) * r), CHROME, Vector2(h, a * 0.01)], true, 0.2)


static func _brace(k: Dictionary) -> void:
	# the head you lean on, and everything that turns: the crank (a part, spinning about y)
	FK.turn(_s(k, "x_wood"), FK.curve([[0.0, 0.0, DARK], [0.05, 0.004], [0.085, 0.022], [0.08, 0.046], [0.04, 0.062], [0.024, 0.08], [0.024, 0.11], [0.0, 0.112]], 3), 28)
	var st := _s(k, "x_iron", "Crank")
	var w := 0.2
	_loft(st, [[Vector3(0, 0.1, 0), 0.0135, 0.0135], [Vector3(0, 0.2, 0), 0.0135, 0.0135], [Vector3(0.02, 0.25, 0), 0.015, 0.0145], [Vector3(w * 0.75, 0.32, 0), 0.014, 0.014], [Vector3(w, 0.36, 0), 0.0135, 0.0135], [Vector3(w, 0.46, 0), 0.0135, 0.0135], [Vector3(w, 0.56, 0), 0.0135, 0.0135], [Vector3(w * 0.75, 0.6, 0), 0.014, 0.014], [Vector3(0.02, 0.67, 0), 0.015, 0.0145], [Vector3(0, 0.72, 0), 0.0135, 0.0135], [Vector3(0, 0.76, 0), 0.0135, 0.0135]], Vector3.BACK, IRON, 0.8, 4, 14)
	FK.into(_s(k, "x_wood", "Crank"), Transform3D(Basis(), Vector3(w, 0.37, 0)), func(t: SurfaceTool) -> void: FK.turn(t, FK.curve([[0.012, 0.0, OAK], [0.032, 0.012], [0.04, 0.09], [0.032, 0.168], [0.012, 0.18]], 3), 20))
	FK.turn(st, [[0.0, 0.74, IRON_W], [0.012, 0.74], [0.03, 0.748], [0.033, 0.755], [0.033, 0.8], [0.026, 0.83], [0.02, 0.845], [0.0, 0.845]], 20, 0.1, func(v: float, a: float) -> float: return 1.0 - 0.1 * absf(sin(a * 4.0)) * (1.0 if v > 0.2 and v < 0.7 else 0.0))
	FK.sheet(_s(k, "x_steel", "Crank"), 56, 12, func(i: int, j: int) -> Array:   # an auger: a flat twisted, a screw point
		var u := i / 56.0
		var a := TAU * (j % 12) / 12.0
		var h := 0.835 + 0.33 * u
		var wide := 0.0255 * smoothstep(0.06, 0.2, u) * (1.0 - smoothstep(0.9, 1.0, u) * 0.97) + 0.007 * (1.0 - smoothstep(0.1, 0.25, u))
		var q := Vector2(cos(a) * wide, sin(a) * minf(0.0062, wide))
		var tw := u * TAU * 3.2
		return [Vector3(q.x * cos(tw) - q.y * sin(tw), h, q.x * sin(tw) + q.y * cos(tw)), STEEL, Vector2(h, q.x)], true, 0.2)


# A jack plane on its sole, nose toward +x.
static func _plane(k: Dictionary) -> void:
	var L := 0.92
	var W := 0.19
	FK.chunk(_s(k, "x_plank"), Vector3(0, 0.085, 0), Vector3(L, 0.146, W), 0.014, BEECH.darkened(0.06), Basis(), 0.2)
	FK.chunk(_s(k, "x_steel"), Vector3(0, 0.008, 0), Vector3(L - 0.01, 0.016, W - 0.004), 0.003, STEEL, Basis(), 0.2, 2)
	# the throat: a dark mouth, the iron leaning in it, a wedge holding that, two cheeks
	_dark(k, Vector3(0.105, 0.1587, 0), Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector2(0.17, W * 0.66))
	var lean := Basis(Vector3.BACK, 0.72)
	FK.chunk(_s(k, "x_steel"), Vector3(-0.005, 0.24, 0), Vector3(0.012, 0.26, W * 0.6), 0.003, STEEL, lean, 0.3, 2)
	FK.chunk(_s(k, "x_wood"), Vector3(0.032, 0.212, 0), Vector3(0.034, 0.17, W * 0.56), 0.008, DARK, lean, 0.4, 2)
	for sz: float in [-1.0, 1.0]:
		FK.chunk(_s(k, "x_plank"), Vector3(0.05, 0.182, sz * W * 0.385), Vector3(0.24, 0.06, W * 0.13), 0.01, BEECH.darkened(0.1), Basis(), 0.5, 2)
	_board_at(k, "x_wood", Transform3D(Basis(), Vector3(-0.3, 0.155, 0)), [Vector2(-0.075, 0.0), Vector2(-0.085, 0.05), Vector2(-0.05, 0.11), Vector2(-0.075, 0.18), Vector2(-0.07, 0.215), Vector2(-0.02, 0.235), Vector2(0.035, 0.215), Vector2(0.03, 0.185), Vector2(-0.005, 0.165), Vector2(0.012, 0.1), Vector2(0.03, 0.05), Vector2(0.085, 0.03), Vector2(0.09, 0.0)], 0.021, DARK)
	FK.into(_s(k, "x_wood"), Transform3D(Basis(), Vector3(0.335, 0.15, 0)), func(t: SurfaceTool) -> void: FK.turn(t, FK.curve([[0.04, 0.0, DARK], [0.036, 0.012], [0.02, 0.035], [0.024, 0.06], [0.043, 0.085], [0.045, 0.11], [0.03, 0.13], [0.0, 0.136]], 3), 24))
	for i in 4:   # what it takes off (hidden till E)
		var p := "Curl%d" % i
		k["!" + p] = true
		k["@" + p] = Vector3(0.1, 0.17, 0)
		for side: float in [1.0, -1.0]:
			FK.sheet(_s(k, "x_wood", p), 26, 3, func(a: int, b: int) -> Array:
				var th := a / 26.0 * TAU * (1.5 + 0.2 * i)
				var r := 0.018 + 0.0248 * th / TAU + side * 0.0006
				return [Vector3(cos(th) * r, sin(th) * r, (b / 3.0 - 0.5) * 0.09 + 0.012 * a / 26.0), BEECH.lightened(0.18), Vector2(a * 0.01, b * 0.03)], side < 0.0, 0.1 * i)


static func _trowel(k: Dictionary) -> void:
	FW.plate_cut_in(_s(k, "x_steel"), [Vector2(0.0, 0.95), Vector2(-0.028, 0.925), Vector2(-0.15, 0.56), Vector2(-0.148, 0.51), Vector2(-0.11, 0.455), Vector2(-0.03, 0.42), Vector2(0.03, 0.42), Vector2(0.11, 0.455), Vector2(0.148, 0.51), Vector2(0.15, 0.56), Vector2(0.028, 0.925)], 0.0045, Transform3D(), STEEL)
	_loft(_s(k, "x_steel"), [[Vector3(0, 0.56, 0.006), 0.034, 0.004], [Vector3(0, 0.49, 0.012), 0.024, 0.009], [Vector3(0, 0.425, 0.038), 0.0135, 0.0125], [Vector3(0, 0.39, 0.085), 0.0125, 0.0125], [Vector3(0, 0.345, 0.105), 0.0125, 0.0125], [Vector3(0, 0.28, 0.105), 0.0125, 0.0125]], Vector3.RIGHT, CHROME, 0.8, 3, 14)
	FK.into(_s(k, "x_wood"), Transform3D(Basis(), Vector3(0, 0, 0.105)), func(t: SurfaceTool) -> void: FK.turn(t, FK.curve([[0.0, 0.0, OAK], [0.024, 0.003], [0.038, 0.02], [0.039, 0.05], [0.031, 0.1], [0.037, 0.18], [0.035, 0.25], [0.024, 0.29], [0.0, 0.295]], 3), 22))
	_turn(_s(k, "x_steel"), Vector3(0, 0.285, 0.105), Vector3.UP, [[0.022, -0.004, BRASS], [0.027, 0.003], [0.025, 0.028], [0.0125, 0.03]], 20)
	# a dab of mortar on it
	FK.into(_s(k, "x_stone"), Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.012, 0.66, 0.003)), func(t: SurfaceTool) -> void:
		FK.turn(t, FK.curve([[0.088, 0.0, Color(0.72, 0.7, 0.66)], [0.08, 0.02], [0.055, 0.042], [0.03, 0.052], [0.0, 0.05]], 3), 26, 0.3, func(v: float, a: float) -> float: return (1.0 + 0.16 * sin(a * 2.0 + 1.0) + 0.07 * sin(a * 5.0 + v * 6.0)) * 0.86))


# Two pear-shaped boards, pleated hide between, an iron nozzle. The top board is a part, hinged at the nozzle.
static func _bellows(k: Dictionary) -> void:
	var hinge := 0.72
	var out := [Vector2(-0.03, 0.0), Vector2(-0.04, 0.1), Vector2(-0.05, 0.19), Vector2(-0.13, 0.25), Vector2(-0.185, 0.36), Vector2(-0.18, 0.49), Vector2(-0.12, 0.61), Vector2(-0.055, 0.7), Vector2(-0.04, 0.74), Vector2(0.04, 0.74), Vector2(0.055, 0.7), Vector2(0.12, 0.61), Vector2(0.18, 0.49), Vector2(0.185, 0.36), Vector2(0.13, 0.25), Vector2(0.05, 0.19), Vector2(0.04, 0.1), Vector2(0.03, 0.0)]
	_board_at(k, "x_wood", Transform3D(Basis(), Vector3(0, 0, -0.085)), out, 0.013, OAK)
	k["@Lid"] = Vector3(0, hinge, 0.0)
	FK.place(k, Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3.ZERO) * Transform3D(Basis(), Vector3(0, -hinge, 0.0)), func(kk: Dictionary) -> void:
		_board(_s(kk, "x_wood"), out, [], 0.013, OAK.lightened(0.05))
		for i in 26:   # brass tacks round it
			var a := TAU * (i + 0.5) / 26.0
			var p := Vector2(cos(a) * 0.158, 0.43 + sin(a) * 0.168)
			if p.y > 0.56:
				p.x *= lerpf(1.0, 0.72, smoothstep(0.54, 0.6, p.y))
			_rivet(_s(kk, "x_steel"), Vector3(p.x, p.y, 0.0125), Vector3.BACK, 0.0075, BRASS)
		_turn(_s(kk, "x_steel"), Vector3(0, 0.43, 0.0125), Vector3.BACK, [[0.05, 0.0, BRASS], [0.048, 0.004], [0.03, 0.007], [0.0, 0.008]], 24), "Lid")
	# the hide: three pleats, deepest at the handles, thin at the hinge
	k["@Hide"] = Vector3(0, 0, -0.074)
	var rim := []
	for i in 57:
		var a := -PI * 0.5 + (i % 56) / 56.0 * TAU
		var p := Vector2(cos(a) * 0.168, 0.43 + sin(a) * 0.2)
		if p.y > 0.53:   # (drawn in toward the nozzle, as the boards are)
			var most := lerpf(0.145, 0.042, smoothstep(0.53, 0.63, p.y))
			p = Vector2(clampf(p.x, -most, most), lerpf(p.y, p.y + (p.y - 0.53) * 0.75, 1.0))
		rim.append(p)
	var skin := func(i: int, j: int) -> Array:
		var p: Vector2 = rim[j]
		var v := i / 12.0
		var full := 0.066 + (hinge - p.y) * 0.12
		var fold := 0.02 * cos(v * TAU * 3.0) * smoothstep(0.7, 0.5, p.y)
		var o := (p - Vector2(0, 0.45)).normalized()
		return [Vector3(p.x + o.x * (fold - 0.004), p.y + o.y * (fold - 0.004), v * full), LEATHER.darkened(0.15 * (0.5 - 0.5 * cos(v * TAU * 3.0))), Vector2(j * 0.018, v * 0.2)]
	FK.sheet(_s(k, "x_leather", "Hide"), 12, 56, skin, false, 0.2)
	for e: int in [0, 12]:   # (closed against the boards)
		FK.grp(_s(k, "x_leather", "Hide"), 0.2)
		var c := [Vector3(0, 0.45, 0.0 if e == 0 else 0.066 + (hinge - 0.45) * 0.12), LEATHER, Vector2.ZERO]
		for j in 56:
			FK.tri(_s(k, "x_leather", "Hide"), c, skin.call(e, j), skin.call(e, j + 1), Vector3.FORWARD if e == 0 else Vector3.BACK)
	_turn(_s(k, "x_iron"), Vector3(0, 0.69, -0.035), Vector3.UP, [[0.0, 0.0, IRON], [0.044, 0.0], [0.05, 0.01], [0.05, 0.05], [0.034, 0.07], [0.024, 0.13], [0.019, 0.3], [0.024, 0.312], [0.024, 0.325], [0.014, 0.325], [0.0135, 0.324, Color(0.05, 0.05, 0.05), true], [0.0, 0.315]], 22)
	for i in 3:   # the puff (hidden till E)
		var p := "Puff%d" % i
		k["!" + p] = true
		k["@" + p] = Vector3(0, 1.03, -0.035)
		for j in 6:   # (a little cloud, not a snowball)
			var a := j * 2.4 + i * 1.1
			var r := 0.036 - 0.0035 * j
			FK.place(k, Transform3D(Basis(), Vector3(cos(a) * 0.036, (j - 2.5) * 0.017, sin(a) * 0.024) if j > 0 else Vector3.ZERO), func(kk: Dictionary) -> void: FK.egg(_s(kk, "x_snow"), Vector3(r, r, r), Color(0.93, 0.93, 0.95), 6, 9, 0.2 * i), p)


static func _anvil(k: Dictionary) -> void:
	var st := _s(k, "x_iron")
	var y := 0.44
	_stump(k, 0.27, y, 0.3)
	for yy: float in [0.12, 0.34]:   # hoops round the stump
		FK.turn(st, [[0.268, yy, IRON], [0.284, yy + 0.002], [0.284, yy + 0.034], [0.268, yy + 0.036]], 36, 0.2, func(_v: float, a: float) -> float: return 1.0 + 0.022 * sin(a * 3.0) + 0.012 * sin(a * 7.0 + 1.0))
	_loft(st, [[Vector3(0, y, 0), 0.19, 0.135, IRON], [Vector3(0, y + 0.03, 0), 0.19, 0.135], [Vector3(0, y + 0.075, 0), 0.125, 0.085], [Vector3(0, y + 0.13, 0), 0.105, 0.066], [Vector3(0, y + 0.19, 0), 0.15, 0.074], [Vector3(0, y + 0.235, 0), 0.2, 0.082], [Vector3(0, y + 0.31, 0), 0.2, 0.082, IRON_W]], Vector3.RIGHT, IRON, 0.32, 3, 24)
	# the face, worn bright; the heel behind, the horn in front
	FK.chunk(_s(k, "x_steel"), Vector3(-0.045, y + 0.313, 0), Vector3(0.49, 0.03, 0.166), 0.008, Color(0.6, 0.61, 0.63, 0.25), Basis(), 0.3)
	_loft(st, [[Vector3(-0.285, y + 0.268, 0), 0.032, 0.078, IRON_W], [Vector3(-0.21, y + 0.26, 0), 0.038, 0.08], [Vector3(-0.15, y + 0.245, 0), 0.055, 0.08]], Vector3.UP, IRON, 0.32, 2, 20)
	_loft(st, [[Vector3(0.18, y + 0.235, 0), 0.07, 0.079, IRON], [Vector3(0.24, y + 0.243, 0), 0.062, 0.075], [Vector3(0.33, y + 0.262, 0), 0.047, 0.056], [Vector3(0.42, y + 0.283, 0), 0.028, 0.034, IRON_W], [Vector3(0.485, y + 0.3, 0), 0.009, 0.011, IRON_W]], Vector3.UP, IRON, 0.95, 4, 24)
	_dark(k, Vector3(-0.235, y + 0.3287, 0.035), Basis(Vector3.RIGHT, -PI * 0.5), Vector2(0.034, 0.034))   # (the hardy hole)
	for q: Array in [[-1.0, 1.0], [1.0, -1.0]]:   # spiked down
		_loft(st, [[Vector3(float(q[0]) * 0.2, y - 0.02, float(q[1]) * 0.1), 0.009, 0.009], [Vector3(float(q[0]) * 0.2, y + 0.05, float(q[1]) * 0.1), 0.009, 0.009], [Vector3(float(q[0]) * 0.185, y + 0.062, float(q[1]) * 0.1), 0.01, 0.01], [Vector3(float(q[0]) * 0.15, y + 0.048, float(q[1]) * 0.1), 0.007, 0.009]], Vector3.BACK, IRON_W, 0.6, 2, 10)
	# a hammer lying on it (E: it rings the face)
	k["@Hammer"] = Transform3D((Basis(Vector3.UP, -0.12) * LAY).scaled(Vector3.ONE * 0.62), Vector3(-0.4, y + 0.3645, -0.03))
	FK.place(k, Transform3D(), func(kk: Dictionary) -> void: _smith_hammer(kk, 0.78), "Hammer")
	_sparks(k, Vector3(0.04, y + 0.335, 0.0))


static func _block(k: Dictionary) -> void:
	var h := 0.42
	_stump(k, 0.3, h, 0.6)
	# the axe, its edge bitten into the top (round its own edge's middle); a billet waiting, in its two halves
	var a := 0.62
	k["@Axe"] = Transform3D(Basis(Vector3(sin(a), -cos(a), 0), Vector3(-cos(a), -sin(a), 0), Vector3(0, 0, -1)), Vector3(-0.1, h - 0.022, 0.0))
	FK.place(k, Transform3D(Basis(), Vector3(-0.212, -0.732, 0)), func(kk: Dictionary) -> void:
		_haft(kk, 0.0, 0.79, 0.025, 0.018, ASH, func(u: float) -> float: return 0.03 * pow(1.0 - u, 3.0))
		_axe_head(kk, 0.75, [[-0.06, 0.0, 0.044, 0.031], [-0.02, 0.0, 0.046, 0.033], [0.03, 0.0, 0.046, 0.026], [0.09, -0.006, 0.056, 0.014], [0.165, -0.016, 0.084, 0.007], [0.212, -0.02, 0.1, 0.0008]], "x_iron", IRON, 0.026)
		_eye_top(kk, 0.8, 0.022, 0.016, ASH), "Axe")
	for q: Array in [["LogL", -1.0], ["LogR", 1.0]]:
		var sx: float = q[1]
		k["@" + str(q[0])] = Vector3(0.13, h, 0.0)
		var r := 0.082
		var H := 0.27
		var half := []
		for i in 13:
			var t := PI * i / 12.0
			half.append(Vector2(sin(t) * r * sx * (1.0 + 0.03 * sin(t * 5.0)), -cos(t) * r))
		FK.sheet(_s(k, "x_bark", q[0]), 3, 12, func(i: int, j: int) -> Array:
			return [Vector3(half[j].x, H * i / 3.0, half[j].y), Color(0.4, 0.3, 0.21), Vector2(j / 24.0, i / 3.0)], sx > 0.0, 0.3)
		var st := _s(k, "x_rings", q[0])
		var c := Color(0.82, 0.65, 0.43)
		for y: float in [0.0, H]:
			FK.grp(st, 0.4)
			for j in 12:
				FK.tri(st, [Vector3(0, y, 0), c, Vector2.ZERO], [Vector3(half[j].x, y, half[j].y), c, half[j] / r], [Vector3(half[j + 1].x, y, half[j + 1].y), c, half[j + 1] / r], Vector3.UP if y > 0.0 else Vector3.DOWN)
		var fw := _s(k, "x_wood", q[0])   # the split face
		FK.grp(fw)
		FK.quad(fw, [Vector3(0, 0, -r), c, Vector2.ZERO], [Vector3(0, 0, r), c, Vector2.ZERO], [Vector3(0, H, r), c, Vector2.ZERO], [Vector3(0, H, -r), c, Vector2.ZERO], Vector3(-sx, 0, 0))


# A grindstone in its trestle, a crank on its axle.
static func _grindstone(k: Dictionary) -> void:
	var y := 0.66
	for sz: float in [-1.0, 1.0]:
		for sx: float in [-1.0, 1.0]:
			_loft(_s(k, "x_wood"), [[Vector3(sx * 0.33, 0.0, sz * 0.2), 0.034, 0.028], [Vector3(sx * 0.2, 0.38, sz * 0.165), 0.034, 0.027], [Vector3(sx * 0.055, 0.8, sz * 0.13), 0.034, 0.026]], Vector3.RIGHT, OAK, 0.3, 2, 16)
		_loft(_s(k, "x_plank"), [[Vector3(-0.33, 0.2, sz * 0.186), 0.03, 0.016], [Vector3(0, 0.2, sz * 0.186), 0.03, 0.016], [Vector3(0.33, 0.2, sz * 0.186), 0.03, 0.016]], Vector3.UP, OAK.darkened(0.08), 0.3, 1, 16)
		FK.chunk(_s(k, "x_plank"), Vector3(0, y - 0.02, sz * 0.146), Vector3(0.24, 0.09, 0.05), 0.012, OAK.darkened(0.05), Basis(), 0.3, 2)
	FK.chunk(_s(k, "x_plank"), Vector3(0, 0.28, 0), Vector3(0.6, 0.06, 0.32), 0.01, OAK.darkened(0.12), Basis(), 0.4, 2)
	k["@Wheel"] = Vector3(0, y, 0)
	var stone := Color(0.62, 0.58, 0.51)
	_turn(_s(k, "x_stone", "Wheel"), Vector3(0, 0, -0.062), Vector3.BACK, [[0.0, 0.008, stone], [0.05, 0.004], [0.27, 0.0], [0.29, 0.008], [0.296, 0.018], [0.294, 0.062], [0.296, 0.106], [0.29, 0.116], [0.27, 0.124], [0.05, 0.12], [0.0, 0.116]], 56, 0.3, func(_v: float, a: float) -> float: return 1.0 + 0.004 * sin(a * 5.0))
	var ir := _s(k, "x_iron", "Wheel")
	_turn(ir, Vector3(0, 0, -0.2), Vector3.BACK, [[0.0, 0.0, IRON_W], [0.017, 0.0], [0.017, 0.128], [0.055, 0.13], [0.055, 0.141], [0.017, 0.146], [0.017, 0.254], [0.055, 0.259], [0.055, 0.27], [0.017, 0.272], [0.017, 0.43], [0.0, 0.43]], 16)
	_loft(ir, [[Vector3(-0.03, 0, 0.214), 0.022, 0.011], [Vector3(0.09, 0.0, 0.215), 0.016, 0.011], [Vector3(0.22, 0.0, 0.215), 0.016, 0.011]], Vector3.UP, IRON, 0.6, 2, 12)
	_turn(_s(k, "x_wood", "Wheel"), Vector3(0.195, 0, 0.222), Vector3.BACK, FK.curve([[0.0, 0.0, DARK], [0.018, 0.002], [0.024, 0.03], [0.022, 0.09], [0.026, 0.118], [0.015, 0.13], [0.0, 0.132]], 2), 16)
	_sparks(k, Vector3(0.24, y + 0.19, 0.0))


# Pressed steel: a tray inside with a screwdriver and a spanner on it, the lid a part, hinged along the back.
static func _toolbox(k: Dictionary) -> void:
	var W := 0.82
	var H := 0.3
	var D := 0.4
	var st := _s(k, "x_paint")
	var c := Color(0.74, 0.09, 0.06, 0.85)
	for q: Array in [[Vector3(0, H * 0.5, D * 0.5 - 0.006), Vector3(W, H, 0.012)], [Vector3(0, H * 0.5, -D * 0.5 + 0.006), Vector3(W, H, 0.012)], [Vector3(W * 0.5 - 0.0065, H * 0.5, 0), Vector3(0.012, H - 0.002, D - 0.02)], [Vector3(-W * 0.5 + 0.0065, H * 0.5, 0), Vector3(0.012, H - 0.002, D - 0.02)], [Vector3(0, 0.012, 0), Vector3(W - 0.02, 0.012, D - 0.02)]]:
		FK.chunk(st, q[0], q[1], 0.005, c, Basis(), 0.1, 2)
	for y: float in [0.06, 0.235]:   # beads pressed round it
		for sz: float in [-1.0, 1.0]:
			FK.chunk(st, Vector3(0, y, sz * D * 0.5), Vector3(W - 0.05, 0.016, 0.01), 0.004, c, Basis(), 0.1, 2)
	_label(k, "box", Vector3(0, 0.147, D * 0.5 + 0.0009), Vector2(0.4, 0.124))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			FK.chunk(_s(k, "x_plastic"), Vector3(sx * (W * 0.5 - 0.05), 0.004, sz * (D * 0.5 - 0.05)), Vector3(0.05, 0.02, 0.05), 0.006, BLACK, Basis(), 0.0, 2)
	k["@Lid"] = Vector3(0, H, -D * 0.5)
	var lid := _s(k, "x_paint", "Lid")
	var prof := [Vector2(-0.004, 0.001), Vector2(-0.004, 0.05), Vector2(0.03, 0.098), Vector2(D - 0.03, 0.098), Vector2(D + 0.004, 0.05), Vector2(D + 0.004, 0.001)]
	var X := W * 0.5 + 0.004
	for i in 5:
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[i + 1]
		var m := (a + b) * 0.5
		var along := b - a
		var o := Vector3(0, along.x, -along.y).normalized()
		if o.dot(Vector3(0, m.y - 0.03, m.x - D * 0.5)) < 0.0:
			o = -o
		FK.chunk(lid, Vector3(0, m.y, m.x) - o * 0.005, Vector3(X * 2.0, 0.01, along.length() + 0.004), 0.004, c, Basis(Vector3.RIGHT, o, Vector3.RIGHT.cross(o)), 0.1, 2)
	for sx: float in [-1.0, 1.0]:
		FK.into(lid, Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), Vector3(sx * (X - 0.0065), 0, 0)), func(t: SurfaceTool) -> void: FW.plate_cut_in(t, prof, 0.005, Transform3D(), c))
		FK.chunk(_s(k, "x_steel", "Lid"), Vector3(sx * 0.25, 0.012, D + 0.01), Vector3(0.06, 0.07, 0.014), 0.004, CHROME, Basis(), 0.1, 2)   # catches
		FK.chunk(_s(k, "x_steel"), Vector3(sx * 0.25, H - 0.045, D * 0.5 + 0.006), Vector3(0.045, 0.03, 0.016), 0.004, CHROME, Basis(), 0.1, 2)
		FK.chunk(_s(k, "x_steel", "Lid"), Vector3(sx * 0.13, 0.11, D * 0.5), Vector3(0.035, 0.03, 0.05), 0.006, CHROME, Basis(), 0.1, 2)
	_loft(_s(k, "x_steel", "Lid"), [[Vector3(-0.13, 0.115, D * 0.5), 0.01, 0.01], [Vector3(-0.125, 0.155, D * 0.5), 0.0105, 0.0105], [Vector3(-0.1, 0.176, D * 0.5), 0.0105, 0.0105], [Vector3(0.1, 0.176, D * 0.5), 0.0105, 0.0105], [Vector3(0.125, 0.155, D * 0.5), 0.0105, 0.0105], [Vector3(0.13, 0.115, D * 0.5), 0.01, 0.01]], Vector3.BACK, CHROME, 1.0, 3, 12)
	_turn(_s(k, "x_plastic", "Lid"), Vector3(-0.085, 0.177, D * 0.5), Vector3.RIGHT, FK.curve([[0.008, 0.0, BLACK], [0.02, 0.008], [0.022, 0.085], [0.02, 0.162], [0.008, 0.17]], 2), 16)
	FK.chunk(_s(k, "x_steel"), Vector3(0, 0.2, 0.0), Vector3(W - 0.03, 0.008, D - 0.03), 0.003, Color(0.5, 0.51, 0.54, 0.2), Basis(), 0.2, 2)
	FK.place(k, Transform3D((Basis(Vector3.UP, 0.12) * LAY).scaled(Vector3.ONE * 0.6), Vector3(-0.33, 0.254, 0.11)), func(kk: Dictionary) -> void: _screwdriver(kk))
	FW.plate_cut_in(_s(k, "x_steel"), [Vector2(-0.022, 0.1), Vector2(-0.018, 0.5), Vector2(-0.025, 0.84), Vector2(-0.07, 0.89), Vector2(-0.082, 0.96), Vector2(-0.055, 1.03), Vector2(-0.032, 1.015), Vector2(-0.034, 0.95), Vector2(0.034, 0.95), Vector2(0.032, 1.015), Vector2(0.055, 1.03), Vector2(0.082, 0.96), Vector2(0.07, 0.89), Vector2(0.025, 0.84), Vector2(0.018, 0.5), Vector2(0.022, 0.1), Vector2(0.06, 0.07), Vector2(0.06, 0.0), Vector2(0.0, -0.04), Vector2(-0.06, 0.0), Vector2(-0.06, 0.07)],
			0.012, Transform3D((Basis(Vector3.UP, -0.1) * LAY).scaled(Vector3.ONE * 0.62), Vector3(-0.33, 0.212, -0.07)), CHROME)


# A carpenter's open box: shaped ends with a pole between, and in it a saw, a hammer, two chisels.
static func _tote(k: Dictionary) -> void:
	var W := 0.94
	var D := 0.36
	for sx: float in [-1.0, 1.0]:
		_board_at(k, "x_wood", Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)), Vector3(sx * (W * 0.5 - 0.014), 0, 0)), [Vector2(-0.18, 0.004), Vector2(-0.18, 0.1), Vector2(-0.178, 0.2), Vector2(-0.13, 0.27), Vector2(-0.065, 0.38), Vector2(-0.045, 0.45), Vector2(0.0, 0.475), Vector2(0.045, 0.45), Vector2(0.065, 0.38), Vector2(0.13, 0.27), Vector2(0.178, 0.2), Vector2(0.18, 0.1), Vector2(0.18, 0.004), Vector2(0.09, 0.0), Vector2(-0.09, 0.0)], 0.014, OAK.lightened(0.04))
	for sz: float in [-1.0, 1.0]:
		FK.chunk(_s(k, "x_plank"), Vector3(0, 0.105, sz * (D * 0.5 - 0.013)), Vector3(W - 0.052, 0.19, 0.022), 0.005, OAK.lightened(0.08), Basis(), 0.3 + sz * 0.1, 2)
	FK.chunk(_s(k, "x_plank"), Vector3(0, 0.018, 0), Vector3(W - 0.054, 0.024, D - 0.05), 0.005, OAK, Basis(), 0.7, 2)
	_turn(_s(k, "x_plank"), Vector3(-W * 0.5 - 0.012, 0.4, 0), Vector3.RIGHT, [[0.0, 0.0, DARK], [0.016, 0.001], [0.018, 0.006], [0.018, W + 0.018], [0.016, W + 0.023], [0.0, W + 0.024]], 18)
	# the saw on edge along the front, its handle to the left; the hammer behind; two chisels leaning
	k["@Item0"] = Transform3D((Basis(Vector3.RIGHT, 0.2) * Basis(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1))).scaled(Vector3.ONE * 0.72), Vector3(-0.42, 0.155, 0.1))
	FK.place(k, Transform3D(), func(kk: Dictionary) -> void:
		var all := {}
		_saw(all)
		for b: String in ["x_steel", "x_wood"]:
			kk[b] = all[b], "Item0")
	k["@Item1"] = Transform3D((Basis(Vector3.BACK, 0.3) * LAY).scaled(Vector3.ONE * 0.75), Vector3(-0.36, 0.075, -0.09))
	FK.place(k, Transform3D(), func(kk: Dictionary) -> void: _smith_hammer(kk), "Item1")
	for i in 2:
		k["@Item%d" % (i + 2)] = Transform3D(Basis(Vector3.UP, 0.1 * i) * Basis(Vector3.BACK, PI * 0.5 - 0.52 + 0.08 * i), Vector3(0.4 - 0.06 * i, 0.075, -0.02 + 0.05 * i))
		_chisel(k, 0.5, 0.028 - 0.006 * i, [BEECH, DARK][i], false, "Item%d" % (i + 2))


static func _sawhorse(k: Dictionary) -> void:
	var H := 0.8
	FK.chunk(_s(k, "x_plank"), Vector3(0, H - 0.055, 0), Vector3(1.12, 0.11, 0.1), 0.008, ASH, Basis(), 0.2, 2)
	for i in 4:   # what saws have done to it
		_dark(k, Vector3(-0.42 + 0.19 * i + 0.05 * (i % 2), H + 0.0006, 0), Basis(Vector3.UP, 0.1 * (i - 1.5)) * Basis(Vector3.RIGHT, -PI * 0.5), Vector2(0.006, 0.084))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_loft(_s(k, "x_wood"), [[Vector3(sx * 0.47, 0.0, sz * 0.27), 0.045, 0.02], [Vector3(sx * 0.42, 0.4, sz * 0.165), 0.045, 0.02], [Vector3(sx * 0.37, H - 0.015, sz * 0.058), 0.045, 0.018]], Vector3.RIGHT, ASH.darkened(0.08), 0.3, 1, 16, Callable(), 0.2 + 0.1 * sx + 0.05 * sz)
			for y: float in [H - 0.04, H - 0.085]:
				_rivet(_s(k, "x_iron"), Vector3(sx * 0.375, y, sz * (0.082 + (H - y) * 0.27)), Vector3(0, 0.25, sz), 0.0075)
		FK.chunk(_s(k, "x_wood"), Vector3(sx * 0.42, 0.4, 0), Vector3(0.022, 0.12, 0.31), 0.004, ASH.darkened(0.15), Basis(), 0.6, 2)
	FK.chunk(_s(k, "x_plank"), Vector3(0, 0.36, 0), Vector3(0.83, 0.075, 0.022), 0.004, ASH.darkened(0.04), Basis(), 0.7, 2)


static func _nails(k: Dictionary) -> void:
	var h := 0.36
	var tin := Color(0.62, 0.64, 0.67, 0.15)
	FK.turn(_s(k, "x_steel"), [[0.0, 0.014, tin], [0.14, 0.014], [0.146, 0.0], [0.156, 0.0], [0.158, 0.012], [0.17, 0.12], [0.1745, 0.124], [0.1745, 0.134], [0.171, 0.138], [0.205, h - 0.012], [0.214, h - 0.008], [0.216, h], [0.21, h + 0.006], [0.202, h], [0.196, h - 0.02], [0.186, h - 0.09]], 44, 0.1)
	_wrap(k, "nails", 0.1758, 0.1992, 0.155, 0.305, 0.74)
	for sx: float in [-1.0, 1.0]:
		FK.chunk(_s(k, "x_steel"), Vector3(sx * 0.209, h - 0.03, 0), Vector3(0.016, 0.05, 0.05), 0.005, tin, Basis(), 0.1, 2)
	var bail := []
	for i in 25:
		var a := PI * i / 24.0
		bail.append(Vector3(cos(a) * 0.218, h - 0.028 - sin(a) * 0.05, -sin(a) * 0.226))
	FK.sweep(_s(k, "x_steel"), bail, bail.map(func(_p): return 0.0048), tin, 7, 0.1, Vector3.UP)
	# a dark heap, a layer of real nails on it lying every way (a part: E makes them jump)
	k["@Heap"] = Vector3(0, h - 0.05, 0)
	FK.turn(_s(k, "x_iron", "Heap"), [[0.0, -0.034, Color(0.2, 0.2, 0.21, 1.0)], [0.18, -0.034], [0.184, -0.03], [0.186, 0.0], [0.12, 0.03], [0.05, 0.044], [0.0, 0.046]], 24, 0.2)
	var L := 0.11
	for i in 46:
		var a := i * 2.39996
		var d := 0.15 * sqrt((i + 0.4) / 46.0)
		var c := Vector3(cos(a) * d, 0.052 - 0.045 * pow(d / 0.17, 2.0) + 0.006 * (i % 3), sin(a) * d)
		var dir := Vector3(cos(i * 1.7), 0.18 * sin(i * 2.9), sin(i * 1.7)).normalized()
		if Vector2(c.x + dir.x * L * 0.5, c.z + dir.z * L * 0.5).length() > 0.178 or Vector2(c.x - dir.x * L * 0.5, c.z - dir.z * L * 0.5).length() > 0.178:
			dir = Vector3(-sin(a), 0.0, cos(a))   # (round the wall, not through it)
		_turn(_s(k, "x_steel", "Heap"), c - dir * L * 0.5, dir, [[0.0, 0.0, Color(0.6, 0.62, 0.65, 0.4)], [0.0105, 0.0005], [0.0105, 0.003], [0.0042, 0.0035], [0.0042, L * 0.88], [0.0, L]], 7, 0.02 * i)


# Standing on its edge, its mouth low at the front (+x).
static func _tape(k: Dictionary) -> void:
	var st := _s(k, "x_plastic")
	_board(st, [Vector2(-0.215, 0.02), Vector2(-0.235, 0.1), Vector2(-0.23, 0.26), Vector2(-0.18, 0.385), Vector2(-0.07, 0.44), Vector2(0.06, 0.435), Vector2(0.16, 0.37), Vector2(0.215, 0.26), Vector2(0.23, 0.12), Vector2(0.23, 0.045), Vector2(0.216, 0.012), Vector2(0.185, 0.0), Vector2(0.13, 0.0), Vector2(-0.12, 0.0), Vector2(-0.175, 0.0)], [], 0.098, Color(0.96, 0.7, 0.05, 0.5))
	_loft(st, [[Vector3(-0.232, 0.06, 0), 0.07, 0.018], [Vector3(-0.24, 0.17, 0), 0.07, 0.018], [Vector3(-0.232, 0.27, 0), 0.07, 0.018], [Vector3(-0.178, 0.392, 0), 0.07, 0.018], [Vector3(-0.07, 0.445, 0), 0.07, 0.018], [Vector3(0.06, 0.44, 0), 0.066, 0.016]], Vector3.BACK, BLACK, 0.6, 4, 16)   # (rubber over its back)
	for sz: float in [-1.0, 1.0]:
		_turn(_s(k, "x_steel"), Vector3(-0.015, 0.23, sz * 0.0975), Vector3(0, 0, sz), [[0.155, 0.0, CHROME], [0.153, 0.006], [0.138, 0.0075], [0.136, 0.004], [0.0, 0.004]], 44)
		var st2 := _s(k, "x_label")   # (its maker, on a round plate)
		FK.grp(st2)
		var on := func(a: float, r: float) -> Array: return [Vector3(-0.015 + cos(a) * r * 0.105 * sz, 0.23 + sin(a) * r * 0.105, sz * 0.1025), Color(1, 1, 1, 0.3), _uv("reel", 0.5 + cos(a) * r * 0.465, 0.5 + sin(a) * r * 0.465)]
		for i in 36:
			FK.tri(st2, on.call(0.0, 0.0), on.call(TAU * i / 36.0, 1.0), on.call(TAU * (i + 1) / 36.0, 1.0), Vector3(0, 0, sz))
	FK.chunk(st, Vector3(0.185, 0.37, 0), Vector3(0.075, 0.04, 0.06), 0.01, Color(0.75, 0.08, 0.05, 0.5), Basis(Vector3.BACK, -0.75), 0.1, 2)   # its lock
	FK.chunk(st, Vector3(0.232, 0.036, 0), Vector3(0.02, 0.036, 0.13), 0.004, BLACK, Basis(), 0.0, 2)
	# the blade: its hook showing; E runs it out (one metre, scaled along x by pose())
	k["@Hook"] = Vector3(0.243, 0.002, 0)
	FK.chunk(_s(k, "x_steel", "Hook"), Vector3(0.004, 0.022, 0), Vector3(0.007, 0.044, 0.075), 0.002, CHROME, Basis(), 0.1, 2)
	k["@Blade"] = Vector3(0.232, 0.0, 0)
	k["!Blade"] = true
	for up: bool in [true, false]:
		FK.sheet(_s(k, "x_label", "Blade"), 4, 1, func(i: int, j: int) -> Array:
			var z := i / 4.0 * 2.0 - 1.0
			return [Vector3(float(j), 0.033 + 0.006 * z * z + (0.0009 if up else 0.0), z * 0.046), Color(1, 1, 1, 0.2), _uv("tape", float(j), 1.0 - i / 4.0)], up)
