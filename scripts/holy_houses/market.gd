# Heavenly / Hellish Market: this pair's own dressing (holy_houses.gd calls build() and adjust(); see its header).
# Base: medieval/building_market_blue (refined_village_a.gd `_market`): a framed, plastered shop with a striped canvas
# awning on two poles over its shop front, a boarded roof terrace with a hipped slate pavilion, and a shingled stall
# on the right. All coordinates are the builder's (raw) and go through F() onto the fitted model (_fit: under 1 %).
# Heaven: the awning re-striped white and gold, a gilt hem along its scalloped valance with gilt tassels at the stripe
# joins, the front rail gilded; gilt halo finials on the awning poles and on both roofs' ridges, gilt feathered wing
# brackets between the poles and the rail; gilt fascias round both roofs' eaves, their hips and ridges gilded; a gilt
# sunburst sign on the terrace parapet over the shop.
# Hell: the awning re-striped oxblood and black, torn through in places, its valance gone to rags with smouldering
# ember edges and bone fangs hanging along the front; horned skulls with ember eyes on the awning poles and a big one
# perched on the parapet rail as the sign; bone knee braces under the rail, the stall's beam and the pavilion's eave;
# iron chains swagged between the stall's and the pavilion's front posts; bone hips and ridges, a spine of bone spurs
# along both ridges and a pair of horns at the pavilion's front ridge end. (Posts and poles come charred from the core.)
# Kit-built bone (lathes, blobs, boxes: they carry UVs) goes in "own_bone"; the core's _tube (no UVs) in "horn".
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

# _fit's scale and shift for this model (measured on the built model)
const SX := 0.997022
const SY := 0.992742
const SZ := 0.997768
const OX := -0.009094
const OY := 0.019632
const OZ := 0.024118

# the builder's numbers (refined_village_a.gd _market)
const AX0 := -3.05     # the awning's ends
const AX1 := 3.05
const AY0 := 3.18      # its top, at the wall (z 0.49)
const AY1 := 2.62      # its front edge
const AZ1 := 2.22
const NS := 12         # stripes
const VZ := 2.23       # the valance's plane
const RY := 2.64       # the front rail (a rod, r 0.04, z 2.2)
const RZ := 2.2
const PX := 2.85       # the poles (r 0.055, to y 2.7, z 2.18)
const PZ := 2.18
const PTOP := 2.7
const PAR_Z := 0.53    # the terrace parapet's rail: front face, top
const PAR_Y := 3.88
const PAV := [-0.6, 2.6, -3.95, 0.5, 4.92, 5.86, 0.08]   # the pavilion's hip: x0, x1, z0, z1, eave, ridge, thickness
const STALL := [3.0, 5.4, -3.15, 0.45, 2.25, 3.1, 0.06]

const GOLD := Color(0.96, 0.8, 0.42)
const BONE := Color(0.86, 0.8, 0.68)
const TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)

static var _cache := {}


static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * SX + OX, p.y * SY + OY, p.z * SZ + OZ)


static func build(k, hv: bool, look: int) -> void:
	if hv:
		_heaven(k, look)
	else:
		_hell(k, look)


# ---------------------------------------------------------------- shared shapes

# A flat slab: a 2D outline (counter-clockwise in u, v; may be concave) at o in the plane u, v, th thick along n.
static func _slab(k, s: SurfaceTool, outline: Array, o: Vector3, u: Vector3, v: Vector3, th: float, col: Color) -> void:
	var n := u.cross(v).normalized()
	var idx := Geometry2D.triangulate_polygon(PackedVector2Array(outline))
	var m := outline.size()
	var f := []
	var b := []
	for p: Vector2 in outline:
		var q := o + u * p.x + v * p.y
		f.append(q + n * th * 0.5)
		b.append(q - n * th * 0.5)
	k.grp(s)
	for t in range(0, idx.size(), 3):
		k.tri(s, f[idx[t]], f[idx[t + 1]], f[idx[t + 2]], col, n)
	k.grp(s)
	for t in range(0, idx.size(), 3):
		k.tri(s, b[idx[t]], b[idx[t + 1]], b[idx[t + 2]], col.darkened(0.1), -n)
	for i in m:
		var i1 := (i + 1) % m
		var e: Vector2 = (outline[i1] as Vector2) - (outline[i] as Vector2)
		var out := u * e.y - v * e.x
		k.grp(s)
		k.quad(s, f[i], f[i1], b[i1], b[i], col.darkened(0.05), out)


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


# A bone (or horn) along fitted control points: radii [[t, r], ...] along it, `dark` where it starts going to the tip.
static func _bone(k, ctl: Array, rad: Array, sides: int, per := 2, dark := 2.0) -> void:
	var pts := _curve(ctl, per)
	# (closed ends: a point just beyond each end, radius 0)
	pts.push_front((pts[0] as Vector3) - ((pts[1] as Vector3) - (pts[0] as Vector3)).normalized() * float(rad[0][1]) * 0.6)
	var m := pts.size()
	pts.append((pts[m - 1] as Vector3) + ((pts[m - 1] as Vector3) - (pts[m - 2] as Vector3)).normalized() * float(rad[rad.size() - 1][1]) * 0.6)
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
		radii.append(r if i > 0 and i < pts.size() - 1 else 0.0)
		cols.append(BONE.lerp(TIP, smoothstep(dark, 1.0, t)) if dark < 1.0 else BONE.darkened(0.08 * sin(t * PI * 3.0) ** 2))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# ---------------------------------------------------------------- heaven

static func _heaven(k, look: int) -> void:
	var g: SurfaceTool = k.st("gilt")
	# the front rail gilded (a gilt rod round the wooden one)
	k.bar(g, F(Vector3(AX0 - 0.02, RY, RZ)), F(Vector3(AX1 + 0.02, RY, RZ)), 0.047, GOLD, 8)
	# the scalloped valance made anew (the base's folds over itself: adjust() drops it), a gilt hem along it (just in
	# front), a tassel at every stripe join
	var cols := _stripes(true, look)
	var cl: SurfaceTool = k.st("own_rag")
	for i in NS:
		var xa := lerpf(AX0, AX1, float(i) / NS)
		var xb := lerpf(AX0, AX1, float(i + 1) / NS)
		var prev := Vector3.ZERO
		var outline := [Vector2(xb, AY1 + 0.01), Vector2(xa, AY1 + 0.01)]
		for q in 7:
			var a := PI * q / 6.0
			var x := xa + (xb - xa) * (0.5 - 0.5 * cos(a))
			var y := AY1 - 0.22 - sin(a) * 0.08
			outline.append(Vector2(x, y))
			var p := Vector3(x, y, VZ + 0.012)
			if q > 0:
				k.quad(g, F(prev + Vector3.DOWN * 0.012), F(p + Vector3.DOWN * 0.012), F(p + Vector3.UP * 0.035), F(prev + Vector3.UP * 0.035), GOLD, Vector3.BACK)
			prev = p
		_cloth(k, cl, outline, (cols[i % 2] as Color).darkened(0.04))
	for i in NS + 1:
		var x := lerpf(AX0, AX1, float(i) / NS)
		var top := F(Vector3(x, AY1 - 0.23, VZ + 0.03))
		k.lathe(g, [[0.0, 0.0, GOLD], [0.032, 0.03], [0.026, 0.08], [0.012, 0.12], [0.0, 0.13]], 6, top, Callable(), Basis(Vector3.RIGHT, Vector3.DOWN, Vector3.FORWARD))
	# the poles: a halo finial on each, a feathered wing bracket from the pole in under the rail
	for sx: float in [-1.0, 1.0]:
		_halo_finial(k, F(Vector3(sx * PX, PTOP, PZ)), Vector3.BACK, 1.0, 0.0)
		_wing_bracket(k, sx)
	# the sign: a gilt sunburst on the terrace parapet over the shop window
	_sunburst(k, F(Vector3(0.15, 3.98, PAR_Z + 0.004)), Vector3.BACK, 0.64)
	# both roofs: a gilt fascia round the eaves, halo finials at the ridge ends (hips and ridges gilt: adjust())
	for r: Array in [PAV, STALL]:
		_fascia(k, r)
	var pr := _ridge(PAV)
	for p: Vector3 in pr:
		_halo_finial(k, F(p), Vector3.BACK, 1.15, 0.035)
	var sr := _ridge(STALL)
	_halo_finial(k, F(sr[1]), Vector3.BACK, 0.9, 0.035)


# The two ends of a hip roof's ridge (_hip's R0, R1), raw.
static func _ridge(r: Array) -> Array:
	var x0: float = r[0]
	var x1: float = r[1]
	var z0: float = r[2]
	var z1: float = r[3]
	var yr: float = r[5]
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	if x1 - x0 >= z1 - z0:
		var h := (z1 - z0) * 0.5
		return [Vector3(minf(x0 + h, cx), yr, cz), Vector3(maxf(x1 - h, cx), yr, cz)]
	var h2 := (x1 - x0) * 0.5
	return [Vector3(cx, yr, minf(z0 + h2, cz)), Vector3(cx, yr, maxf(z1 - h2, cz))]


# A gilt rod just outside each eave edge of a hip roof, along the sheet's edge face.
static func _fascia(k, r: Array) -> void:
	var g: SurfaceTool = k.st("gilt")
	var x0: float = r[0]
	var x1: float = r[1]
	var z0: float = r[2]
	var z1: float = r[3]
	var ye: float = r[4]
	for e: Array in [[Vector3(x0, ye, z1), Vector3(x1, ye, z1), Vector3.BACK], [Vector3(x0, ye, z0), Vector3(x1, ye, z0), Vector3.FORWARD],
			[Vector3(x0, ye, z0), Vector3(x0, ye, z1), Vector3.LEFT], [Vector3(x1, ye, z0), Vector3(x1, ye, z1), Vector3.RIGHT]]:
		var o: Vector3 = e[2]
		var along := ((e[1] as Vector3) - (e[0] as Vector3)).normalized()
		var a: Vector3 = (e[0] as Vector3) + o * 0.045 + Vector3.DOWN * 0.035 - along * 0.075
		var b: Vector3 = (e[1] as Vector3) + o * 0.045 + Vector3.DOWN * 0.035 + along * 0.075
		k.bar(g, F(a), F(b), 0.032, GOLD, 6)


# A gilt finial on `at` (fitted) with a halo standing on its ball, facing `out`. `sink`: how far its foot reaches
# down (into a ridge: a tapering foot instead of a flat one).
static func _halo_finial(k, at: Vector3, out: Vector3, sc: float, sink: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var prof := []
	if sink > 0.0:
		prof = [[0.0, -sink, GOLD], [0.05 * sc, -sink * 0.5], [0.085 * sc, 0.02 * sc]]
	else:
		prof = [[0.0, 0.0, GOLD], [0.085 * sc, 0.0], [0.09 * sc, 0.03 * sc]]
	prof.append_array([[0.055 * sc, 0.09 * sc, null, true], [0.028 * sc, 0.15 * sc], [0.024 * sc, 0.26 * sc], [0.0, 0.27 * sc]])
	k.lathe(g, prof, 8, at)
	var ball := at + Vector3.UP * 0.32 * sc
	k.blob(g, ball, Vector3.ONE * 0.07 * sc, GOLD, 5, 8)
	var R := 0.17 * sc
	k.torus(g, ball + Vector3.UP * (0.07 * sc + R - 0.014 * sc), out, R, 0.022 * sc, GOLD, 16, 4)


# A gilt wing from the pole at side sx in under the awning's edge: its root on the pole, its leading edge tucked up
# behind the valance's foot (so it reads below the valance from the street), its feathers fanning down to the pole.
# Flat (in the pole's and the rail's plane, behind the valance), with a raised covert over its root.
static func _wing_bracket(k, sx: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var o := F(Vector3(sx * PX, 1.76, PZ))
	var u := Vector3(-sx, 0, 0)   # (in, toward the middle)
	var v := Vector3.UP
	var top := 0.61
	var R := 0.6
	var pts := [Vector2(-0.02, 0.0), Vector2(-0.02, top), Vector2(R, top)]
	var nf := 5
	for j in nf:   # the trailing edge: a tip, then a notch, round from (R, top) down to the pole
		var a0 := -PI * 0.5 * float(j) / nf
		var a1 := -PI * 0.5 * float(j + 1) / nf
		var at := lerpf(a0, a1, 0.35)
		pts.append(Vector2(cos(at), sin(at)) * (R + 0.07) + Vector2(0, top))
		if j < nf - 1:
			pts.append(Vector2(cos(a1), sin(a1)) * (R - 0.08) + Vector2(0, top))
	pts.append(Vector2(0.06, 0.0))
	# (counter-clockwise in u, v: the outline above runs clockwise, so reverse it)
	pts.reverse()
	_slab(k, g, pts, o, u, v, 0.03, GOLD)
	# the covert: a smaller raised slab over the root
	var cov := [Vector2(0.0, 0.3), Vector2(0.0, top - 0.04), Vector2(0.36, top - 0.04), Vector2(0.3, 0.46), Vector2(0.18, 0.36)]
	cov.reverse()
	var n := u.cross(v).normalized()
	for s: float in [-1.0, 1.0]:
		_slab(k, g, cov, o + n * s * 0.022, u, v, 0.016, GOLD.lightened(0.05))


# A gilt sunburst on a face (fitted centre c on it, facing out): a domed boss on a disc, sixteen rays, long and short.
static func _sunburst(k, c: Vector3, out: Vector3, r: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var o := out.normalized()
	var x := Vector3.UP.cross(o).normalized()
	var y := o.cross(x)
	var bas := Basis(x, o, -y)
	k.lathe(g, [[0.0, 0.0, GOLD], [r * 0.36, 0.0], [r * 0.37, 0.02], [r * 0.3, 0.035, null, true], [r * 0.22, 0.06], [r * 0.12, 0.085], [0.0, 0.09]], 14, c, Callable(), bas)
	for i in 16:
		var a := TAU * i / 16.0 + PI * 0.5
		var d := x * cos(a) + y * sin(a)
		var L := r * (1.0 if i % 2 == 0 else 0.7)
		var pts := [Vector2(r * 0.3, -r * 0.075), Vector2(L * 0.78, -r * 0.018), Vector2(L, 0.0), Vector2(L * 0.78, r * 0.018), Vector2(r * 0.3, r * 0.075)]
		_slab(k, g, pts, c + o * (0.016 + 0.004 * (i % 2)), d, o.cross(d).normalized(), 0.02, GOLD.darkened(0.05 * (i % 2)))


# ---------------------------------------------------------------- hell

static func _hell(k, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 6611 + look
	_rags(k, look, rng)
	# bone fangs hanging along the front rail, between the rags
	for i in NS:
		var x := lerpf(AX0, AX1, (i + 0.5) / NS)
		if absf(absf(x) - PX) < 0.12:
			continue
		var L := 0.4 if i % 2 == 0 else 0.29
		var root := Vector3(x, RY + 0.01, RZ + 0.085)
		_bone(k, [F(root), F(root + Vector3(0, -L * 0.45, 0.03)), F(root + Vector3(0, -L, 0.012))], [[0.0, 0.044], [0.35, 0.036], [1.0, 0.0]], 5, 2, 0.45)
	# horned skulls on the awning poles, and a big one perched on the parapet rail as the sign
	for sx: float in [-1.0, 1.0]:
		_skull(k, F(Vector3(sx * PX, PTOP - 0.01, PZ)), 1.25, 0.7)
	_skull(k, F(Vector3(0.3, PAR_Y - 0.01, 0.5)), 1.9, 1.0)
	# bone knee braces: poles to the rail, the stall's front posts to its beam, the pavilion's front posts to its eave
	for sx: float in [-1.0, 1.0]:
		var a := Vector3(sx * (PX - 0.02), 1.92, PZ)
		var b := Vector3(sx * (PX - 0.62), RY - 0.03, RZ)
		_brace(k, a, b, Vector3(-sx, 0, 0))
	for e: Array in [[3.25, 1.0], [5.15, -1.0]]:
		_brace(k, Vector3(e[0], 1.62, 0.2), Vector3(e[0] + e[1] * 0.5, 2.13, 0.2), Vector3(e[1], 0, 0))
	for e: Array in [[-0.4, 1.0], [1.0, -1.0], [1.0, 1.0], [2.4, -1.0]]:
		_brace(k, Vector3(e[0], 4.32, 0.23), Vector3(e[0] + e[1] * 0.48, 4.74, 0.23), Vector3(e[1], 0, 0))
	# chains swagged between front posts
	_chain(k, Vector3(3.25, 1.98, 0.279), Vector3(5.15, 1.98, 0.279), 0.24)
	for e: Array in [[-0.4, 1.0], [1.0, 2.4]]:
		_chain(k, Vector3(e[0], 4.62, 0.314), Vector3(e[1], 4.62, 0.314), 0.16)
	# bone spurs along both ridges, a pair of horns at the pavilion's front ridge end
	for r: Array in [PAV, STALL]:
		var rr := _ridge(r)
		var n := maxi(2, roundi((rr[0] as Vector3).distance_to(rr[1]) / 0.26))
		for i in n + 1:
			var p: Vector3 = (rr[0] as Vector3).lerp(rr[1], float(i) / n)
			var h := 0.26 if i % 2 == 0 else 0.17
			k.lathe(k.st("own_bone"), [[0.0, -0.03, BONE], [0.045, -0.03], [0.03, h * 0.4], [0.0, h, TIP.lerp(BONE, 0.4)]], 5, F(p + Vector3.UP * 0.02))
	var front: Vector3 = _ridge(PAV)[1]
	for s: float in [-1.0, 1.0]:
		var root := front + Vector3(s * 0.05, 0.02, 0.06)
		_bone(k, [F(root), F(root + Vector3(s * 0.22, 0.05, 0.1)), F(root + Vector3(s * 0.38, 0.22, 0.14)), F(root + Vector3(s * 0.36, 0.46, 0.1))],
				[[0.0, 0.07], [0.5, 0.045], [1.0, 0.0]], 6, 3, 0.5)


# The valance torn to rags: each stripe a ragged strip in its colour, hanging from the rail line at its own lengths,
# its torn edge smouldering (a thin ember strip just under it, in its plane).
static func _rags(k, look: int, rng: RandomNumberGenerator) -> void:
	var cols := _stripes(false, look)
	var s: SurfaceTool = k.st("own_rag")
	var em: SurfaceTool = k.st("ember")
	var edge := 0.12   # (each strip's left edge length: the right edge of the one before)
	for i in NS:
		var xa := lerpf(AX0, AX1, float(i) / NS)
		var xb := lerpf(AX0, AX1, float(i + 1) / NS)
		var col: Color = (cols[i % 2] as Color).darkened(0.08)
		var bottom := []
		var n := 4
		for j in n + 1:
			var t := float(j) / n
			var L := rng.randf_range(0.06, 0.14) if j % 2 == 0 else rng.randf_range(0.2, 0.5)
			if j == 0:
				L = edge
			if j == n:
				L = rng.randf_range(0.08, 0.2)
				edge = L
			bottom.append(Vector2(lerpf(xa, xb, t + (rng.randf_range(-0.06, 0.06) if j % 2 == 1 else 0.0)), AY1 - L))
		var outline := [Vector2(xb, AY1 + 0.01), Vector2(xa, AY1 + 0.01)]
		outline.append_array(bottom)
		_cloth(k, s, outline, col)
		# singed: here and there a short glowing stretch just under the torn edge (in its plane, not over it)
		for j in n:
			if rng.randf() > 0.4:
				continue
			var p: Vector2 = bottom[j]
			var q: Vector2 = bottom[j + 1]
			var a := p.lerp(q, rng.randf_range(0.0, 0.3))
			var b := p.lerp(q, rng.randf_range(0.6, 1.0))
			k.quad(em, F(Vector3(a.x, a.y, VZ)), F(Vector3(b.x, b.y, VZ)), F(Vector3(b.x, b.y - 0.014, VZ)), F(Vector3(a.x, a.y - 0.014, VZ)), Color(1, 0.4, 0.1), Vector3.BACK)


# A flat cloth in the valance's plane (outline: raw x, y; counter-clockwise), seen from both sides (own_rag).
static func _cloth(k, s: SurfaceTool, outline: Array, col: Color) -> void:
	var idx := Geometry2D.triangulate_polygon(PackedVector2Array(outline))
	k.grp(s)
	for t in range(0, idx.size(), 3):
		var a: Vector2 = outline[idx[t]]
		var b: Vector2 = outline[idx[t + 1]]
		var c: Vector2 = outline[idx[t + 2]]
		k.tri(s, F(Vector3(a.x, a.y, VZ)), F(Vector3(b.x, b.y, VZ)), F(Vector3(c.x, c.y, VZ)), col, Vector3.BACK)


# The awning's two stripe colours: heaven gold and white (or white and deep gold); hell oxblood and black (or red and ash).
static func _stripes(hv: bool, look: int) -> Array:
	if hv:
		return [Color(0.94, 0.76, 0.36), Color(0.98, 0.97, 0.93)] if look == 0 else [Color(0.98, 0.96, 0.9), Color(0.9, 0.7, 0.32)]
	return [Color(0.4, 0.06, 0.05), Color(0.08, 0.065, 0.06)] if look == 0 else [Color(0.55, 0.09, 0.05), Color(0.24, 0.21, 0.2)]


# A horned skull standing on `base` (fitted; the bottom of its jaw), facing +z: a bone cranium, cheek and jaw blocks,
# ember eyes set into the brow, two horns from the temples curling out and up.
static func _skull(k, base: Vector3, s: float, horn: float) -> void:
	var b: SurfaceTool = k.st("own_bone")
	var o := Vector3.BACK
	var x := Vector3.RIGHT
	var cr := base + Vector3.UP * 0.16 * s - o * 0.012 * s
	k.blob(b, cr, Vector3(0.105, 0.1, 0.12) * s, BONE, 5, 8)
	k.cbox(b, base + Vector3.UP * 0.078 * s + o * 0.045 * s, Vector3(0.15, 0.075, 0.1) * s, 0.025 * s, BONE.darkened(0.06))
	k.cbox(b, base + Vector3.UP * 0.024 * s + o * 0.04 * s, Vector3(0.11, 0.048, 0.088) * s, 0.018 * s, BONE.darkened(0.14))
	# the nose: a dark notch in the cheek block's front
	k.cbox(b, base + Vector3.UP * 0.085 * s + o * 0.094 * s, Vector3(0.026, 0.036, 0.02) * s, 0.006 * s, TIP)
	var e: SurfaceTool = k.st("ember")
	for sx: float in [-1.0, 1.0]:
		k.blob(e, cr + x * sx * 0.045 * s + Vector3.DOWN * 0.022 * s + o * 0.096 * s, Vector3(0.03, 0.026, 0.022) * s, Color(1, 0.4, 0.1), 3, 6)
	for sx: float in [-1.0, 1.0]:
		var root := cr + x * sx * 0.08 * s + Vector3.UP * 0.035 * s
		var hs := s * horn
		_bone(k, [root - x * sx * 0.02 * s, root + x * sx * 0.12 * hs + Vector3.UP * 0.03 * hs, root + x * sx * 0.2 * hs + Vector3.UP * 0.14 * hs + o * 0.03 * hs,
				root + x * sx * 0.16 * hs + Vector3.UP * 0.28 * hs + o * 0.06 * hs], [[0.0, 0.036 * s], [0.5, 0.026 * hs], [1.0, 0.0]], 5, 2, 0.45)


# A bone knee brace from a (raw, on the post) to b (raw, under the beam), bowed toward `inward` and down.
static func _brace(k, a: Vector3, b: Vector3, inward: Vector3) -> void:
	var m := (a + b) * 0.5 + inward * 0.05 + Vector3.DOWN * 0.07
	_bone(k, [F(a), F(a.lerp(m, 0.6)), F(m), F(b.lerp(m, 0.6)), F(b)], [[0.0, 0.042], [0.15, 0.03], [0.5, 0.026], [0.85, 0.03], [1.0, 0.042]], 5, 1)


# An iron chain from a to b (raw), sagging `sag` in the middle: oval links, every other one turned a quarter.
static func _chain(k, a: Vector3, b: Vector3, sag: float) -> void:
	var s: SurfaceTool = k.st("iron")
	var hl := 0.08
	var hw := 0.044
	var wr := 0.014
	var pitch := 2.0 * (hl - wr) + 0.004
	var pts := []
	var N := 24
	for i in N + 1:
		var t := float(i) / N
		pts.append(a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t))
	var lens := [0.0]
	for i in range(1, pts.size()):
		lens.append(float(lens[i - 1]) + (pts[i] as Vector3).distance_to(pts[i - 1]))
	var total: float = lens[N]
	var n := int(total / pitch)
	var span := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	var flat := Vector3.UP.cross(span).normalized()   # (out of the chain's plane)
	for li in n:
		var d := (li + 0.5) * total / n
		var j := 0
		while j < N - 1 and float(lens[j + 1]) < d:
			j += 1
		var f := (d - float(lens[j])) / maxf(float(lens[j + 1]) - float(lens[j]), 0.0001)
		var c: Vector3 = (pts[j] as Vector3).lerp(pts[j + 1], f)
		var dir: Vector3 = ((pts[j + 1] as Vector3) - (pts[j] as Vector3)).normalized()
		var side := dir.cross(flat).normalized() if li % 2 == 0 else flat
		_link(k, s, F(c), dir, side, hl, hw, wr)


static func _link(k, s: SurfaceTool, c: Vector3, dir: Vector3, side: Vector3, hl: float, hw: float, wr: float) -> void:
	var axis := dir.cross(side).normalized()
	var nb := 6
	var nr := 3
	k.grp(s)
	for i in nb:
		for j in nr:
			var q := []
			for e: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var a := TAU * (i + e.x) / nb
				var bb := TAU * (j + e.y) / nr
				var rad := dir * cos(a) * hl + side * sin(a) * hw
				var rn := (dir * cos(a) + side * sin(a)).normalized()
				q.append(c + rad + rn * wr * cos(bb) - rn * wr + axis * wr * sin(bb) + rn * 0.0)
			var am := TAU * (i + 0.5) / nb
			var mid := c + dir * cos(am) * hl + side * sin(am) * hw
			k.quad(s, q[0], q[1], q[2], q[3], IRON, ((q[0] as Vector3) + (q[2] as Vector3)) * 0.5 - (mid - (dir * cos(am) + side * sin(am)).normalized() * wr))


# ---------------------------------------------------------------- the built building

static func adjust(root: Node3D, hv: bool, look: int) -> void:
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		match String(mi.name):
			"Canvas":
				mi.mesh = _canvas(mi.mesh, hv, look)
				if hv:
					mi.material_override = material("own_rag")   # (clean: no weather stains on heaven's awning)
			"Lead":
				mi.mesh = _flat(mi.mesh, GOLD if hv else BONE)
				mi.material_override = HH._mat("gilt") if hv else HH._mat("horn")


# The awning re-striped (by each triangle's stripe, from its middle's x): heaven white and gold; hell oxblood and
# black (or red and ash), torn through in places and its valance dropped (the rags replace it).
static func _canvas(src: ArrayMesh, hv: bool, look: int) -> Mesh:
	var key := "c%d:%s:%d" % [src.get_instance_id(), hv, look]
	if _cache.has(key):
		return _cache[key]
	var cols := _stripes(hv, look)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242 + look
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var vs: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var pc: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var ix := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] != null and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0:
			ix = arrays[Mesh.ARRAY_INDEX]
		else:
			for i in vs.size():
				ix.append(i)
		var keep := PackedInt32Array()
		var w := (AX1 - AX0) / NS
		for t in range(0, ix.size(), 3):
			var c := (vs[ix[t]] + vs[ix[t + 1]] + vs[ix[t + 2]]) / 3.0
			var stripe := clampi(int(floor((c.x - AX0) / w)), 0, NS - 1)
			var val := c.z > VZ - 0.006
			if val or (not hv and c.z > 0.9 and c.z < 1.95 and rng.randf() < 0.09):
				continue   # (the valance is made anew: scalloped, or rags; hell: a few rents in the canvas)
			var col: Color = cols[stripe % 2]
			for j in 3:
				pc[ix[t + j]] = Color(col.r, col.g, col.b, pc[ix[t + j]].a)
			keep.append_array([ix[t], ix[t + 1], ix[t + 2]])
		arrays[Mesh.ARRAY_COLOR] = pc
		arrays[Mesh.ARRAY_INDEX] = keep
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(si, src.surface_get_material(si))
	_cache[key] = out
	return out


# Every vertex one colour (the lead hips and ridges: gilt, or bone).
static func _flat(src: ArrayMesh, col: Color) -> Mesh:
	var key := "f%d:%s" % [src.get_instance_id(), col]
	if _cache.has(key):
		return _cache[key]
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var n: int = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var pc := PackedColorArray()
		pc.resize(n)
		pc.fill(col)
		arrays[Mesh.ARRAY_COLOR] = pc
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(si, src.surface_get_material(si))
	_cache[key] = out
	return out


# "own_bone": kit-built bone (UVs; the "horn" bucket's tubes have none), in the core's horn material; "own_rag": the
# torn valance, vertex-coloured canvas seen from both sides.
static func material(bucket: String) -> Material:
	if bucket == "own_rag":
		if not _cache.has("m_rag"):
			var m := StandardMaterial3D.new()
			m.vertex_color_use_as_albedo = true
			m.vertex_color_is_srgb = true
			m.roughness = 0.95
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			_cache["m_rag"] = m
		return _cache["m_rag"]
	return HH._mat("horn")
