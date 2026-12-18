# Heavenly / Hellish Church: this pair's own dressing (holy_houses.gd calls build() and adjust(); see its header).
# Base: medieval/building_church_blue (refined_village_a.gd `_church`): a rubble nave along z with two gabled bays a
# side, a big pointed east window in the back gable, a square ashlar tower at the west front (+z) with the arched door
# under a gabled stone hood, a lancet and three louvred belfry openings, a broach spire with lead hips and a gilt
# winged orb on top.
# Heaven: every window re-glazed as leaded stained glass (diamond quarries with gilt cames, a sapphire border, a gold
# head), gilt beads along the barge boards (back and front gables, the four bays), the spire's hips and eave, the
# tower's string course and cornice and the door hood; gilt wing brackets under the nave's eaves over the buttresses;
# a halo standing on the winged orb, haloed finials on the back gable and the bays; gilt sunbursts on the door's
# tympanum and the east gable; the belfry lit warm behind its louvres.
# Hell: the barge boards grow horns: they cross at the back gable and on every bay and curl up, and hook out at the
# front gable's eave feet beside the tower; a spine of vertebrae with tall dorsal spines along the nave's ridge; bone spurs up the spire's hips;
# the winged orb swapped for an ember orb in an iron cup between two horns under an iron spike; fangs hanging from the
# tower's corbels; a horned skull keystone on the door hood between two tusks rising from its pilasters; a skull on the
# east gable; a ribcage of bone in every window, lit by lava glass; bone ribs under the eaves; the belfry glowing.
# Against the "black blob": the hellish stone is three tones (rubble, ashlar, dressed trims) and the roof is oxblood.
# All coordinates are the builder's (raw) and go through F() onto the fitted model (_fit scales it by under 1.2 %).
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

# _fit's scale and shift for this model (measured on the built model)
const SX := 0.994203
const SY := 0.996947
const SZ := 0.988588
const OZ := 0.014829

# the builder's numbers (refined_village_a.gd _church)
const NX := 2.45
const NZ0 := -3.1
const NZ1 := 2.4
const YE := 2.35
const YR := 5.3
const EX := 2.98
const TZ := 1.7
const TH := 1.6
const TOP := 5.7
const BX := 2.95
const HW := 0.62
const BH := 1.62
const BAYS := [-0.6, 1.4]
const ZB := -3.44          # the back barge boards' middle (z); their face is 2.5 cm out
const ZF := 2.56           # the front ones
const BUTTRESS_Z := [-2.9, 0.4, 2.22]

const GOLD := Color(0.96, 0.8, 0.42)
const BONE := Color(0.86, 0.8, 0.68)
const TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)

static var _stone := {}


static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * SX, p.y * SY, p.z * SZ + OZ)


static func build(k, hv: bool, look: int) -> void:
	if hv:
		_heaven(k)
	else:
		_hell(k)


# ---------------------------------------------------------------- the openings

# Every glazed window: [origin, along, out, hole [x0, x1, y0, y1], depth of the glass behind the face]
static func _windows() -> Array:
	var out := [
		[Vector3(NX, 0, NZ0), Vector3.LEFT, Vector3.FORWARD, [1.95, 2.95, 1.1, 3.75], 0.3],
		[Vector3(NX, 0, NZ1), Vector3.FORWARD, Vector3.RIGHT, [4.35, 4.85, 0.95, 2.25], 0.25],
		[Vector3(-NX, 0, NZ0), Vector3.BACK, Vector3.LEFT, [0.65, 1.15, 0.95, 2.25], 0.25],
		[Vector3(-TH, 0, TZ + TH), Vector3.RIGHT, Vector3.BACK, [TH - 0.2, TH + 0.2, 3.42, 3.94], 0.24],
	]
	for zc: float in BAYS:
		out.append([Vector3(BX, 0, zc + HW), Vector3.FORWARD, Vector3.RIGHT, [HW - 0.24, HW + 0.24, 0.42, 1.5], 0.2])
		out.append([Vector3(-BX, 0, zc - HW), Vector3.BACK, Vector3.LEFT, [HW - 0.24, HW + 0.24, 0.42, 1.5], 0.2])
	return out


# the three belfry openings (front, left, right)
static func _belfries() -> Array:
	var h := [TH - 0.42, TH + 0.42, 4.2, 5.35]
	return [[Vector3(-TH, 0, TZ + TH), Vector3.RIGHT, Vector3.BACK, h, 0.24],
		[Vector3(-TH, 0, TZ - TH), Vector3.BACK, Vector3.LEFT, h, 0.24],
		[Vector3(TH, 0, TZ + TH), Vector3.FORWARD, Vector3.RIGHT, h, 0.24]]


# A pointed (equilateral) arch's outline, as the builder draws it (_outline, arch 2), counter-clockwise.
static func _outline(h: Array) -> PackedVector2Array:
	var x0: float = h[0]
	var x1: float = h[1]
	var w := x1 - x0
	var spring: float = float(h[3]) - w * 0.866
	var pts := PackedVector2Array([Vector2(x0, h[2]), Vector2(x1, h[2])])
	for i in 7:
		var a := deg_to_rad(60.0) * i / 6.0
		pts.append(Vector2(x0 + cos(a) * w, spring + sin(a) * w))
	for i in range(1, 7):
		var a := deg_to_rad(120.0) + deg_to_rad(60.0) * i / 6.0
		pts.append(Vector2(x1 + cos(a) * w, spring + sin(a) * w))
	return pts


# the opening's half width at height y (from its middle)
static func _half_at(h: Array, y: float) -> float:
	var w: float = float(h[1]) - float(h[0])
	var spring: float = float(h[3]) - w * 0.866
	if y <= spring:
		return w * 0.5
	return sqrt(maxf(w * w - (y - spring) * (y - spring), 0.0)) - w * 0.5


static func _hash(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


# ---------------------------------------------------------------- shared little makers

# A flat plate of the outline pts (3D, star-shaped round its middle, in a plane facing nrm), th thick.
static func _plate(k, s: SurfaceTool, pts: Array, th: float, col: Color, nrm: Vector3) -> void:
	var n := nrm.normalized()
	var c := Vector3.ZERO
	for p: Vector3 in pts:
		c += p
	c /= pts.size()
	var f := pts.map(func(p: Vector3) -> Vector3: return p + n * th * 0.5)
	var b := pts.map(func(p: Vector3) -> Vector3: return p - n * th * 0.5)
	var cf := c + n * th * 0.5
	var cb := c - n * th * 0.5
	var m := pts.size()
	k.grp(s)
	for i in m:
		k.tri(s, cf, f[i], f[(i + 1) % m], col, n)
	k.grp(s)
	for i in m:
		k.tri(s, cb, b[(i + 1) % m], b[i], col.darkened(0.1), -n)
	for i in m:
		var i1 := (i + 1) % m
		var mid: Vector3 = ((pts[i] as Vector3) + (pts[i1] as Vector3)) * 0.5
		var o := mid - c
		o -= n * o.dot(n)
		k.grp(s)
		k.quad(s, f[i], f[i1], b[i1], b[i], col.darkened(0.05), o)


# A smooth curve through the control points (Catmull-Rom), `per` samples a span; radii and colours follow.
static func _curve(ctl: Array, per: int) -> Array:
	var out := []
	var n := ctl.size()
	for i in n - 1:
		var p0: Vector3 = ctl[maxi(i - 1, 0)]
		var p1: Vector3 = ctl[i]
		var p2: Vector3 = ctl[i + 1]
		var p3: Vector3 = ctl[mini(i + 2, n - 1)]
		for j in per:
			var t := float(j) / per
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * (p1 * 2.0 + (p2 - p0) * t + (p0 * 2.0 - p1 * 5.0 + p2 * 4.0 - p3) * t2 + (-p0 + p1 * 3.0 - p2 * 3.0 + p3) * t3))
	out.append(ctl[n - 1])
	return out


# A horn (or tusk, or spine) along control points ctl (fitted space), radius r(t) from `rad` = [t, r] stops, bone
# going dark toward the tip from `dark` on (1: never), ribbed if `rib`.
static func _horn(k, ctl: Array, rad: Array, sides: int, per := 3, dark := 0.55, rib := true, col := BONE) -> void:
	var pts := _curve(ctl, per)
	var r0: float = rad[0][1]
	pts.push_front((pts[0] as Vector3) - ((pts[1] as Vector3) - (pts[0] as Vector3)).normalized() * r0 * 0.6)
	var total := 0.0
	var lens := [0.0]
	for i in range(1, pts.size()):
		total += (pts[i] as Vector3).distance_to(pts[i - 1])
		lens.append(total)
	var radii := []
	var cols := []
	for i in pts.size():
		var t: float = float(lens[i]) / total
		var r := 0.0
		for j in rad.size() - 1:
			var a: Array = rad[j]
			var b: Array = rad[j + 1]
			if t >= float(a[0]) and t <= float(b[0]):
				r = lerpf(a[1], b[1], (t - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.0001))
		var rb := sin(t * 34.0) * (1.0 - t) if rib else 0.0
		radii.append(r * (1.0 + 0.07 * rb) if i > 0 and i < pts.size() - 1 else 0.0)
		cols.append(col.lerp(TIP, smoothstep(dark, 1.0, t)).darkened(0.1 * maxf(-rb, 0.0)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# A gilt finial on `at` (fitted) with a halo standing on its ball, facing `out`: boss, stem, ball, ring.
static func _halo_finial(k, at: Vector3, out: Vector3, sc: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	k.lathe(g, [[0.0, 0.0, GOLD], [0.09 * sc, 0.0], [0.1 * sc, 0.04 * sc], [0.06 * sc, 0.1 * sc, null, true], [0.03 * sc, 0.16 * sc], [0.025 * sc, 0.28 * sc], [0.0, 0.29 * sc]], 8, at)
	var ball := at + Vector3.UP * 0.34 * sc
	k.blob(g, ball, Vector3.ONE * 0.075 * sc, GOLD, 5, 9)
	# a level halo over the ball, tipped a little toward the street, held on a pin and two crossed spokes
	var top := ball + Vector3.UP * 0.07 * sc
	var c := top + Vector3.UP * 0.17 * sc
	var ax := (Vector3.UP + out.normalized() * 0.22).normalized()
	var R := 0.15 * sc
	k.bar(g, top, c, 0.012 * sc, GOLD, 6)
	k.blob(g, c, Vector3.ONE * 0.022 * sc, GOLD, 4, 8)
	k.torus(g, c, ax, R, 0.02 * sc, GOLD, 20 if sc > 0.8 else 16, 5)
	var s1 := out.cross(Vector3.UP).normalized()
	var s2 := ax.cross(s1).normalized()
	for s: Vector3 in [s1, s2]:
		k.bar(g, c - s * (R - 0.005 * sc), c + s * (R - 0.005 * sc), 0.007 * sc, GOLD, 5)


# A gilt sunburst on a wall (fitted centre c on the face, facing out): a domed boss and twelve rays, long and short.
static func _sunburst(k, c: Vector3, out: Vector3, r: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var o := out.normalized()
	var x := Vector3.UP.cross(o).normalized()
	var y := o.cross(x)
	k.lathe(g, [[r * 0.3, 0.0, GOLD], [r * 0.29, 0.02], [r * 0.22, 0.045], [r * 0.12, 0.06], [0.0, 0.065]], 12, c + o * 0.004, Callable(), Basis(x, o, -y))
	for i in 12:
		var a := TAU * i / 12.0 + PI * 0.5
		var d := x * cos(a) + y * sin(a)
		var p := d.cross(o)
		var L := r * (1.0 if i % 2 == 0 else 0.72)
		var base := c + d * r * 0.27
		var pts := [base - p * r * 0.07, base + d * L * 0.75 - p * r * 0.015, base + d * L, base + d * L * 0.75 + p * r * 0.015, base + p * r * 0.07]
		_plate(k, g, pts.map(func(q: Vector3) -> Vector3: return q + o * (0.016 + 0.002 * (i % 2))), 0.018, GOLD.darkened(0.06 * (i % 2)), o)


# ---------------------------------------------------------------- heaven

static func _heaven(k) -> void:
	for w: Array in _windows():
		_stained(k, w[0], w[1], w[2], w[3], w[4])
	for w: Array in _belfries():
		_belfry_light(k, w, "pane_holy")
	var g: SurfaceTool = k.st("gilt")
	# barge boards: a gilt bead along both edges and gilt bosses down the middle
	for e: Array in [[ZB, -1.0, 0.0], [ZF, 1.0, 1.64]]:
		_barges_gilt(k, Vector3(0, YR - 0.1, e[0]), Vector3.RIGHT, Vector3(0, 0, e[1]), EX + 0.02, YR - 0.1 - (YE - 0.12), e[2])
	for zc: float in BAYS:
		for sx: float in [-1.0, 1.0]:
			_barges_gilt(k, Vector3(sx * (BX + 0.13), BH + 0.55 + 0.08 - 0.1, zc), Vector3.BACK, Vector3(sx, 0, 0), HW + 0.14, (BH + 0.63 - 0.1) - (BH - 0.06 - 0.12), 0.0, false)
			_halo_finial(k, F(Vector3(sx * (BX + 0.1), BH + 0.55 + 0.08 + 0.06, zc)), Vector3(sx, 0, 0), 0.6)
	_halo_finial(k, F(Vector3(0, YR + 0.06, ZB + 0.04)), Vector3.FORWARD, 1.0)
	# the spire: gilt hips over the lead rolls, a gilt bead round its foot
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		var dv := Vector3(cos(a), 0, sin(a)) * sqrt(2.0)
		var e0 := Vector3(0, 5.92, TZ) + dv * 1.745
		var k0 := Vector3(0, 6.225, TZ) + dv * 1.5604
		var ap := Vector3(0, 8.97, TZ)
		var dk := (k0 - e0).normalized()
		k.tube(g, [F(e0 - dk * 0.04), F(e0), F(k0), F(k0.lerp(ap, 0.5)), F(k0.lerp(ap, 0.93))], 0.04, GOLD, 8)
	k.tube(g, _square(1.752, 5.905), 0.03, GOLD, 8, false, true)
	k.tube(g, _square(TH + 0.145, TOP + 0.005), 0.026, GOLD, 6, false, true)
	k.tube(g, _square(TH + 0.065, 4.08), 0.022, GOLD, 6, false, true)
	# the winged orb wears a halo standing on its bead
	k.torus(g, F(Vector3(0, 9.57 + 0.176 + 0.2 - 0.02, TZ)), Vector3.BACK, 0.2, 0.028, GOLD, 24, 5)
	k.blob(g, F(Vector3(0, 9.57 + 0.18, TZ)), Vector3.ONE * 0.035, GOLD, 5, 10)
	# the door hood: gilt beads along its copings' tops, a sunburst in its tympanum
	for sx: float in [-1.0, 1.0]:
		var a := Vector3(sx * 0.95, 2.7, 3.43)
		var b := Vector3(0.0, 3.27, 3.43)
		var dir := (b - a).normalized()
		var up := Vector3.BACK.cross(dir).normalized()
		if up.y < 0.0:
			up = -up
		k.tube(g, [F(a + up * 0.05 + Vector3.BACK * 0.06 - dir * 0.05), F(b + up * 0.05 + Vector3.BACK * 0.06 + dir * 0.02)], 0.02, GOLD, 6)
	_sunburst(k, F(Vector3(0, 2.83, 3.42)), Vector3.BACK, 0.3)
	_sunburst(k, F(Vector3(0, 4.38, NZ0)), Vector3.FORWARD, 0.36)
	# wing brackets under the eaves, over the buttresses
	for sx: float in [-1.0, 1.0]:
		for z: float in BUTTRESS_Z:
			_wing_bracket(k, sx, z)


# a closed square round the tower's middle, half h at height y (fitted)
static func _square(h: float, y: float) -> Array:
	return [F(Vector3(h, y, TZ + h)), F(Vector3(-h, y, TZ + h)), F(Vector3(-h, y, TZ - h)), F(Vector3(h, y, TZ - h))]


# Gilt on a gable's barge boards (raw): apex = the boards' middle line's top, across = along the gable, out = its face,
# half = the boards' feet out from the middle, drop = how far the feet are below the apex; skip = hide where |h| < it.
static func _barges_gilt(k, apex: Vector3, across: Vector3, out: Vector3, half: float, drop: float, skip: float, bosses := true) -> void:
	var g: SurfaceTool = k.st("gilt")
	var face := apex + out * 0.03
	for s: float in [-1.0, 1.0]:
		var foot := face + across * s * half - Vector3.UP * drop
		var d := (face - foot).normalized()          # up the verge
		var below := (across * -s * d.y - Vector3.UP * absf(d.dot(across))).normalized()   # toward the gable's inside
		var lo := foot
		var hi := face
		if skip > 0.0:
			hi = foot.lerp(face, (half - skip) / half)
		for e: float in [0.11, -0.11]:
			k.tube(g, [F(lo + below * e - d * 0.02), F(hi + below * e + (d * 0.02 if skip == 0.0 else Vector3.ZERO))], 0.02, GOLD, 6)
		if not bosses:
			continue
		# bosses down the middle
		var L := lo.distance_to(hi)
		var n := maxi(1, int(L / 0.55))
		for i in n:
			var p := lo.lerp(hi, (i + 0.5) / n)
			k.lathe(g, [[0.045, 0.0, GOLD], [0.036, 0.028], [0.0, 0.04]], 8, F(p - out * 0.01), Callable(), Basis(across, out, across.cross(out)))


# The stained glass in one window: the glass's own outline cut into diamond quarries (sapphire round the border, gold
# and white in the head, sky, rose, gold, white and a little green in the body), gilt cames along the quarries' lines,
# a hair in front. The plain glass (the Glass mesh) is taken away in adjust(), so nothing shares its plane.
static func _stained(k, o: Vector3, u: Vector3, out: Vector3, h: Array, depth: float) -> void:
	var ol := _outline(h)
	var x0: float = h[0]
	var x1: float = h[1]
	var y0: float = h[2]
	var y1: float = h[3]
	var w := x1 - x0
	var cx := (x0 + x1) * 0.5
	var spring := y1 - w * 0.866
	var at := func(p: Vector2, f: float) -> Vector3: return F(o + u * p.x + Vector3.UP * p.y + out * (f - depth))
	var s: SurfaceTool = k.st("stained")
	var c := clampf(w / 3.0, 0.1, 0.17)
	var aa := 0.0 + (x0 - cx)
	var ab := (x1 - cx) + (y1 - y0)
	var ba := (x0 - cx) - (y1 - y0)
	var bb := (x1 - cx)
	var body := [Color(0.55, 0.75, 0.98), Color(0.97, 0.84, 0.45), Color(0.98, 0.97, 0.92), Color(0.95, 0.62, 0.7), Color(0.6, 0.85, 0.6), Color(0.72, 0.62, 0.95)]
	for i in range(floori(aa / c) - 1, ceili(ab / c) + 1):
		for j in range(floori(ba / c) - 1, ceili(bb / c) + 1):
			var A0 := i * c
			var B0 := j * c
			var dia := PackedVector2Array()
			for e: Vector2 in [Vector2(A0, B0), Vector2(A0, B0 + c), Vector2(A0 + c, B0 + c), Vector2(A0 + c, B0)]:
				dia.append(Vector2(cx + (e.x + e.y) * 0.5, y0 + (e.x - e.y) * 0.5))
			var parts := Geometry2D.intersect_polygons(dia, ol)
			if parts.is_empty():
				continue
			var mid := Vector2(cx + (A0 + B0 + c) * 0.5, y0 + (A0 - B0) * 0.5)
			var edge := INF
			for q in ol.size():
				edge = minf(edge, mid.distance_to(Geometry2D.get_closest_point_to_segment(mid, ol[q], ol[(q + 1) % ol.size()])))
			var hv := _hash(i + w * 7.0, j + y0 * 3.0)
			var col: Color
			if edge < c * 0.55:
				col = Color(0.2, 0.34, 0.85) if (i + j) % 2 == 0 else Color(0.32, 0.5, 0.95)
			elif mid.y > spring - c * 0.3:
				col = Color(1.0, 0.86, 0.42) if hv < 0.55 else Color(1.0, 0.97, 0.85)
			else:
				col = body[int(hv * 5.99) if hv < 0.93 else 4]
			for poly: PackedVector2Array in parts:
				var tri := Geometry2D.triangulate_polygon(poly)
				for t in range(0, tri.size(), 3):
					k.tri(s, at.call(poly[tri[t]], 0.004), at.call(poly[tri[t + 1]], 0.004), at.call(poly[tri[t + 2]], 0.004), col, out)
	# the cames: along both sets of diagonals, cut to the outline
	var g: SurfaceTool = k.st("gilt")
	var lines := []
	for i in range(floori(aa / c), ceili(ab / c) + 1):
		var A := i * c
		lines.append([Vector2(cx + (A + ba) * 0.5, y0 + (A - ba) * 0.5), Vector2(cx + (A + bb) * 0.5, y0 + (A - bb) * 0.5)])
	for j in range(floori(ba / c), ceili(bb / c) + 1):
		var B := j * c
		lines.append([Vector2(cx + (aa + B) * 0.5, y0 + (aa - B) * 0.5), Vector2(cx + (ab + B) * 0.5, y0 + (ab - B) * 0.5)])
	var cw := 0.009
	for ln: Array in lines:
		for seg: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([ln[0], ln[1]]), ol):
			for q in seg.size() - 1:
				var a2: Vector2 = seg[q]
				var b2: Vector2 = seg[q + 1]
				var n2 := (b2 - a2).normalized().orthogonal() * cw
				k.quad(g, at.call(a2 - n2, 0.012), at.call(b2 - n2, 0.012), at.call(b2 + n2, 0.012), at.call(a2 + n2, 0.012), GOLD, out)


# A lit plate just in front of a belfry opening's black backing, behind its louvre boards.
static func _belfry_light(k, w: Array, bucket: String) -> void:
	var ol := _outline(w[3])
	var o: Vector3 = w[0]
	var u: Vector3 = w[1]
	var out: Vector3 = w[2]
	var depth: float = w[4]
	var s: SurfaceTool = k.st(bucket)
	var tri := Geometry2D.triangulate_polygon(ol)
	var at := func(p: Vector2) -> Vector3: return F(o + u * p.x + Vector3.UP * p.y + out * (0.008 - depth))
	for t in range(0, tri.size(), 3):
		k.tri(s, at.call(ol[tri[t]]), at.call(ol[tri[t + 1]]), at.call(ol[tri[t + 2]]), Color.WHITE, out)


# A gilt wing under the eave at the side sx, z: a shoulder on the wall face and five flat feathers fanned from
# straight up the wall to straight out, each just short of the roof's underside (the soffit falls 0.99 m a metre out,
# 2.735 high at the wall), each a few mm in front of the last.
static func _wing_bracket(k, sx: float, z: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var root := Vector3(sx * (NX + 0.02), 1.9, z)
	var o := Vector3(sx, 0, 0)
	var nrm := Vector3(0, 0, 1)
	_ell(k, g, F(root + o * 0.02 + Vector3.UP * 0.02), Basis(o, Vector3.UP, nrm), Vector3(0.08, 0.06, 0.04), GOLD)
	var fan := [78.0, 60.0, 42.0, 24.0, 6.0]
	for j in fan.size():
		var th := deg_to_rad(fan[j])
		var d := (o * cos(th) + Vector3.UP * sin(th)).normalized()
		var room := (2.735 - 0.06 - root.y) / (sin(th) + 0.99 * cos(th))
		var L := minf(room - 0.03, 0.52)
		var p := d.cross(nrm).normalized()
		if p.dot(Vector3.UP) < 0.0 and absf(d.y) < 0.99:
			p = -p
		var wd := 0.045 + 0.01 * (j % 2)
		var r0 := root + d * 0.02
		var pts := [r0 - p * 0.012, r0 - p * wd + d * L * 0.35, r0 - p * wd * 0.75 + d * L * 0.8, r0 + d * L, r0 + p * wd * 0.8 + d * L * 0.8, r0 + p * wd + d * L * 0.35, r0 + p * 0.012]
		var lay := nrm * (j - 2) * 0.009
		_plate(k, g, pts.map(func(q: Vector3) -> Vector3: return F(q + lay)), 0.012, GOLD.darkened(0.05 * (j % 2)), nrm)


static func _ell(k, s: SurfaceTool, c: Vector3, bas: Basis, r: Vector3, col: Color) -> void:
	load("res://scripts/cloud_houses.gd")._ell(k, s, c, bas, r, col, 5, 10)


# ---------------------------------------------------------------- hell

static func _hell(k) -> void:
	for w: Array in _windows():
		_ribcage(k, w[0], w[1], w[2], w[3], w[4])
	for w: Array in _belfries():
		_belfry_light(k, w, "ember")
	# the back gable's barge boards cross at the apex and grow on into horns
	_crossed_horns(k, Vector3(0, YR - 0.06, ZB), Vector3.RIGHT, Vector3.FORWARD, 1.0, atan2(YR - YE, EX))
	for zc: float in BAYS:
		for sx: float in [-1.0, 1.0]:
			_crossed_horns(k, Vector3(sx * (BX + 0.13), BH + 0.55 + 0.08 - 0.06, zc), Vector3.BACK, Vector3(sx, 0, 0), 0.45, atan2(0.71, HW + 0.14))
	# the nave's eave feet hook out beside the tower (the back gable has its crossed horns)
	for zz: Array in [[ZF, 1.0]]:
		for sx: float in [-1.0, 1.0]:
			_foot_hook(k, Vector3(sx * (EX + 0.02), YE - 0.12, zz[0]), sx, Vector3(0, 0, zz[1]))
	_ridge_spine(k)
	_spire_spurs(k)
	_horned_orb(k)
	_fangs(k)
	_door(k)
	load("res://scripts/crooked_crypt.gd")._skull(k.st("own_skull"), F(Vector3(0, 4.4, NZ0)), Vector3.FORWARD, 0.88, Color(0.84, 0.79, 0.68), 1)
	for sx: float in [-1.0, 1.0]:
		for z: float in BUTTRESS_Z:
			_eave_rib(k, sx, z)


# A pair of horns grown from a gable's verges: each runs up its barge board's face from a metre below the apex, crosses
# the other at the apex and curls on up and outward. apex = the boards' middle line's top (raw), across, out = the face.
static func _crossed_horns(k, apex: Vector3, across: Vector3, out: Vector3, sc: float, slope: float) -> void:
	var face := apex + out * (0.025 + 0.05 * sc)
	for s: float in [-1.0, 1.0]:
		var dl := (across * s * cos(slope) + Vector3.UP * sin(slope))   # up the verge on side -s, toward the apex
		var lay := out * 0.025 * sc * (1.0 if s > 0.0 else -0.2)
		var at := func(h: float, y: float) -> Vector3: return F(face + lay + across * s * h + Vector3.UP * y)
		var ctl := [F(face + lay - dl * 1.05 * sc), F(face + lay - dl * 0.45 * sc), at.call(0.0, 0.03 * sc), at.call(0.3 * sc, 0.14 * sc),
			at.call(0.55 * sc, 0.48 * sc), at.call(0.62 * sc, 0.88 * sc), at.call(0.46 * sc, 1.2 * sc), at.call(0.24 * sc, 1.3 * sc)]
		_horn(k, ctl, [[0.0, 0.05 * sc], [0.18, 0.1 * sc], [0.35, 0.125 * sc], [0.6, 0.09 * sc], [1.0, 0.012 * sc]], 7 if sc > 0.7 else 5, 3 if sc > 0.7 else 2)


# A horn hooking out from a barge board's foot: up the verge a little, then out past the eave and curling up.
static func _foot_hook(k, foot: Vector3, sx: float, out: Vector3) -> void:
	var f := foot + out * 0.05
	var up := Vector3(-sx * 0.709, 0.705, 0)
	var ctl := [F(f + up * 0.6), F(f + up * 0.25), F(f + Vector3(sx * 0.1, -0.1, 0)), F(f + Vector3(sx * 0.3, -0.12, 0)), F(f + Vector3(sx * 0.46, 0.04, 0)), F(f + Vector3(sx * 0.46, 0.28, 0))]
	_horn(k, ctl, [[0.0, 0.04], [0.3, 0.085], [0.5, 0.075], [1.0, 0.01]], 6, 2)


# Vertebrae along the nave's ridge tiles from the back gable to the tower, each with a dorsal spine raked back, tallest
# in the middle.
static func _ridge_spine(k) -> void:
	var s: SurfaceTool = k.st("own_bone")
	var y := YR - 0.01
	var z0 := NZ0 - 0.22
	var z1 := TZ - TH - 0.12
	var n := 9
	for i in n:
		var t := float(i) / (n - 1)
		var z := lerpf(z0, z1, t)
		var c := BONE.darkened(0.04 * (i % 2))
		k.lathe(s, [[0.072, -0.075, c], [0.1, -0.055], [0.108, 0.0], [0.1, 0.055], [0.072, 0.075]], 6, F(Vector3(0, y, z)), Callable(), Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN))
		var h := 0.22 + 0.32 * sin(PI * clampf(t * 1.1, 0.0, 1.0))
		var b := Vector3(0, y + 0.08, z)
		_horn(k, [F(b), F(b + Vector3(0, h * 0.45, -0.04 * h)), F(b + Vector3(0, h * 0.8, -0.16 * h)), F(b + Vector3(0, h, -0.34 * h))], [[0.0, 0.055], [0.3, 0.04], [1.0, 0.006]], 5, 2, 0.6, false)


# Bone spurs up each of the spire's four hips, standing on the lead rolls, hooking up.
static func _spire_spurs(k) -> void:
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		var dv := Vector3(cos(a), 0, sin(a))
		for t: float in [0.2, 0.5]:
			var rr := 2.2067 * (1.0 - t)
			var p := Vector3(0, 6.225 + 2.725 * t + 0.03, TZ) + dv * rr
			var sc := 1.0 - t * 0.7
			_horn(k, [F(p - dv * 0.03), F(p + dv * 0.1 * sc + Vector3.UP * 0.1 * sc), F(p + dv * 0.16 * sc + Vector3.UP * 0.28 * sc), F(p + dv * 0.1 * sc + Vector3.UP * 0.42 * sc)], [[0.0, 0.05 * sc], [0.4, 0.04 * sc], [1.0, 0.004]], 5, 2)


# The spire's top: an iron cup on the rod, an ember orb in it, a horn curling up from either side of the cup, an iron
# spike over all. (The winged orb, the Gold mesh, is taken away in adjust().)
static func _horned_orb(k) -> void:
	var ir: SurfaceTool = k.st("iron")
	var c := F(Vector3(0, 9.6, TZ))
	k.lathe(ir, [[0.026, -0.16, IRON], [0.05, -0.13], [0.1, -0.07], [0.118, -0.02], [0.1, -0.012], [0.06, -0.06], [0.0, -0.07]], 12, c)
	k.blob(k.st("lava"), c, Vector3.ONE * 0.105, Color(1, 0.5, 0.2), 6, 10)
	k.lathe(ir, [[0.0, 0.085, IRON], [0.05, 0.09], [0.035, 0.14], [0.0, 0.62]], 8, c)
	for s: float in [-1.0, 1.0]:
		var r0 := c + Vector3(s * 0.09, -0.05, 0)
		_horn(k, [r0, r0 + Vector3(s * 0.16, 0.02, 0.02), r0 + Vector3(s * 0.26, 0.17, 0.03), r0 + Vector3(s * 0.22, 0.36, 0.02), r0 + Vector3(s * 0.12, 0.46, 0.0)], [[0.0, 0.045], [0.3, 0.05], [1.0, 0.005]], 6, 3)


# Fangs hanging from every other corbel under the tower's cornice, the corner ones longest.
static func _fangs(k) -> void:
	var s: SurfaceTool = k.st("own_bone")
	for side in 4:
		var ang := PI * 0.5 * side
		var outw := Vector3(sin(ang), 0, cos(ang))
		var al := Vector3(cos(ang), 0, -sin(ang))
		for j: int in [0, 2, 4, 6]:
			var t := (j - 3) * 0.48
			var L := 0.34 if j == 0 or j == 6 else 0.22
			var top := Vector3(0, TOP - 0.18 + 0.005, TZ) + outw * (TH + 0.075) + al * t
			k.lathe(s, [[0.0, -L, BONE.lerp(TIP, 0.4)], [0.014, -L * 0.8, BONE], [0.036, -L * 0.3], [0.042, -0.02], [0.0, 0.0]], 5, F(top))


# The west door: a horned skull keystone on the hood's tympanum, two tusks rising from the pilasters' feet and
# curving in over the arch.
static func _door(k) -> void:
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	var sk := Vector3(0, 2.84, 3.42)
	CC._skull(k.st("own_skull"), F(sk), Vector3.BACK, 0.88, Color(0.86, 0.8, 0.68), 0)
	for s: float in [-1.0, 1.0]:   # ram's horns: out from the temples, curling down and forward round the cheeks
		var r := sk + Vector3(s * 0.1, 0.0, 0.05)
		_horn(k, [F(r), F(r + Vector3(s * 0.09, 0.03, 0.02)), F(r + Vector3(s * 0.17, -0.02, 0.04)), F(r + Vector3(s * 0.18, -0.12, 0.05)), F(r + Vector3(s * 0.12, -0.17, 0.07)), F(r + Vector3(s * 0.08, -0.12, 0.08))], [[0.0, 0.032], [0.3, 0.038], [1.0, 0.005]], 6, 2)
	for s: float in [-1.0, 1.0]:
		var ctl := [Vector3(s * 0.72, 0.1, 3.38), Vector3(s * 0.8, 0.7, 3.56), Vector3(s * 0.76, 1.4, 3.66), Vector3(s * 0.62, 1.95, 3.68), Vector3(s * 0.42, 2.32, 3.63)]
		_horn(k, ctl.map(func(p: Vector3) -> Vector3: return F(p)), [[0.0, 0.09], [0.35, 0.085], [0.75, 0.055], [1.0, 0.006]], 8, 3, 0.85, false, Color(0.9, 0.85, 0.72))


# A ribcage of bone in a window, a little in front of its frame: a knobbled spine up the middle to the arch's point,
# pairs of ribs arching out and down to the jambs.
static func _ribcage(k, o: Vector3, u: Vector3, out: Vector3, h: Array, depth: float) -> void:
	var x0: float = h[0]
	var x1: float = h[1]
	var y0: float = h[2]
	var y1: float = h[3]
	var w := x1 - x0
	var cx := (x0 + x1) * 0.5
	var spring := y1 - w * 0.866
	var f := 0.085 - depth
	var at := func(x: float, y: float) -> Vector3: return F(o + u * x + Vector3.UP * y + out * f)
	var r := clampf(w * 0.04, 0.016, 0.034)
	# the spine: knobbled (a radius that swells every vertebra)
	var pts := []
	var radii := []
	var cols := []
	var ytop := y1 - 0.05
	var n := maxi(5, int((ytop - y0) / 0.11))
	for i in n + 1:
		var y := lerpf(y0 + 0.02, ytop, float(i) / n)
		pts.append(at.call(cx, y))
		radii.append(r * (1.3 if i % 2 == 0 else 0.85) * lerpf(1.0, 0.7, float(i) / n))
		cols.append(BONE.darkened(0.06 if i % 2 == 1 else 0.0))
	radii[0] = r * 0.6
	radii[n] = r * 0.3
	pts.push_front(at.call(cx, y0 + 0.012))
	radii.push_front(0.0)
	cols.push_front(BONE)
	pts.append(at.call(cx, ytop + 0.01))
	radii.append(0.0)
	cols.append(BONE)
	HH._tube(k.st("horn"), pts, radii, cols, 5)
	# the ribs
	var pairs := 3 if w > 0.75 else (2 if out.x != 0.0 and absf(o.x) > NX + 0.1 else 1)
	for i in pairs:
		var t := (i + 0.5) / pairs
		var yk := lerpf(y0 + (spring - y0) * 0.3, spring + (y1 - spring) * 0.25, t)
		for s: float in [-1.0, 1.0]:
			var ye := yk - w * 0.2
			var xe := _half_at(h, ye) - 0.035
			var ctl := [at.call(cx, yk), at.call(cx + s * xe * 0.6, yk + w * 0.06), at.call(cx + s * xe, ye)]
			_horn(k, ctl, [[0.0, r * 0.95], [0.6, r * 0.75], [1.0, r * 0.55]], 5, 2, 1.0, false)


# A bone rib under the eave at side sx, z: from the wall over the buttress, out and up to just under the soffit's edge.
static func _eave_rib(k, sx: float, z: float) -> void:
	var ctl := [Vector3(sx * (NX - 0.02), 1.98, z), Vector3(sx * (NX + 0.1), 2.28, z), Vector3(sx * (NX + 0.28), 2.36, z), Vector3(sx * (NX + 0.45), 2.18, z)]
	_horn(k, ctl.map(func(p: Vector3) -> Vector3: return F(p)), [[0.0, 0.055], [0.5, 0.04], [0.85, 0.035], [1.0, 0.012]], 5, 2, 0.8, false)


# ---------------------------------------------------------------- the built building

static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var gone := []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		match String(mi.name):
			"Glass":
				if hv:
					gone.append(mi)   # (re-glazed as stained glass)
				else:
					mi.material_override = HH._mat("lava")
			"Gold":
				if not hv:
					gone.append(mi)   # (the winged orb: hell has its horned ember orb)
			"Stone":
				if not hv:
					mi.mesh = _hell_stone(mi.mesh, look)
			"Slate":
				if not hv and look == 0:
					mi.mesh = _tint(mi.mesh, Color(0.3, 0.1, 0.08), HH.HELL["roof"][0])
	for mi: MeshInstance3D in gone:
		mi.get_parent().remove_child(mi)
		mi.free()


# Hell's stone in three tones by the builder's stone kinds (vertex alpha): rubble walls, ashlar (the tower, quoins,
# buttresses), dressed trims (plinths, sills, string courses, cornice, the door hood, ridge tiles), so it isn't one
# dark mass. Each colour keeps its lightness against the core's hell stone.
const HELL_STONE := [
	{0.6: Color(0.3, 0.25, 0.24), 1.0: Color(0.31, 0.15, 0.13), 0.2: Color(0.62, 0.56, 0.49)},
	{0.6: Color(0.52, 0.19, 0.14), 1.0: Color(0.3, 0.25, 0.24), 0.2: Color(0.62, 0.57, 0.52)},
]


static func _hell_stone(src: ArrayMesh, look: int) -> Mesh:
	var key := "%d:%d" % [src.get_instance_id(), look]
	if _stone.has(key):
		return _stone[key]
	var base: Color = HH.HELL["stone"][look]
	var tones: Dictionary = HELL_STONE[look]
	var out := _remap(src, func(c: Color) -> Color:
		var best := 0.6
		for a: float in tones:
			if absf(c.a - a) < absf(c.a - best):
				best = a
		var t: Color = tones[best]
		var r := clampf(c.get_luminance() / maxf(base.get_luminance(), 0.01), 0.6, 1.4)
		return Color(minf(t.r * r, 1.0), minf(t.g * r, 1.0), minf(t.b * r, 1.0), c.a))
	_stone[key] = out
	return out


static func _tint(src: ArrayMesh, to: Color, from: Color) -> Mesh:
	var key := "t%d:%s" % [src.get_instance_id(), to]
	if _stone.has(key):
		return _stone[key]
	var out := _remap(src, func(c: Color) -> Color:
		var r := clampf(c.get_luminance() / maxf(from.get_luminance(), 0.01), 0.6, 1.4)
		return Color(minf(to.r * r, 1.0), minf(to.g * r, 1.0), minf(to.b * r, 1.0), c.a))
	_stone[key] = out
	return out


static func _remap(src: ArrayMesh, fn: Callable) -> ArrayMesh:
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var cols = arrays[Mesh.ARRAY_COLOR]
		if cols != null and (cols as PackedColorArray).size() > 0:
			var pc: PackedColorArray = cols
			for i in pc.size():
				pc[i] = fn.call(pc[i])
			arrays[Mesh.ARRAY_COLOR] = pc
		var fmt: int = src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(si, src.surface_get_material(si))
		out.surface_set_name(si, src.surface_get_name(si))
	return out


# "own_bone": bone made with the kit's shapes (lathes, blobs: they carry UVs, the "horn" bucket's tubes and skulls
# don't, and one SurfaceTool can't mix them), in the same material as the core's "horn".
static func material(_bucket: String) -> Material:
	return HH._mat("horn")
