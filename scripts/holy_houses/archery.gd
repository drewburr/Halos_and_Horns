# Heavenly / Hellish Archery range: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# Base: medieval/building_archeryrange_blue (refined_village_a.gd _archery): an octagonal stone tower (door on its front
# face, a corbelled band, a jettied framed top stage with a target hung on its front, a bell-cast octagonal spire), a
# two-storey framed hall on its left with a gable roof along x, and a yard in front: two targets on easels, boulders,
# a bow rack and a basket of arrows. One of the castle set (castle.gd): the same family of finials, banners and bone.
#   heaven: the spire's hip rolls gilt, a tall gilt spire finial through a big halo with a streamer; gilt bands on the
#     tower's cap course and plinth; white (Morning) or sky (Gilded) banners with a gilt diamond on the two front
#     corner faces; the targets painted white / gold / sky, each with a gilt rim and a gilt sunburst of rays round it;
#     a gilt door frame and a winged bow emblem (a bow, an arrow through a halo, wings) over the tower door; gilt
#     cresting on the hall's ridge and a winged halo on its gable; haloed gilt finials on the bow rack's posts.
#   hell: bone hip rolls with bone spines, curling horns out of four spire faces, an iron spike finial with an ember
#     collar and two big horns; the dressed stone turns bone (plinth, corbels, cap course, the hall's ridge tiles) with
#     bone fangs hanging between the corbels; oxblood (Charred) or black (Hellstone) banners with a bone diamond; the
#     targets painted bone / black / oxblood round a relief skull, ringed in bone, with ember-tipped iron arrows in
#     them; tusks from the ground framing the tower door under a horned skull keystone and a swagged chain; bone spines
#     along the hall's ridge and horns out of its gable's bargeboards; the bow rack's posts wrapped in bone vertebrae,
#     capped with bone knobs and little horns.
# Everything is placed in the builder's own (raw) measures and put through _f(), the fit refined_village_a.gd gives the
# range (its _fit onto the catalog box; measured on the built model, Dec 17).
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const SC := Vector3(0.991291, 0.999071, 0.994371)   # the fit's scale and offset
const OF := Vector3(0.0188, 0.009991, -0.021646)
const C8 := 0.9238795   # cos 22.5

# the tower (refined_village_a.gd _archery): centre, face apothems, heights
const TC := Vector2(2.0, -1.62)
const APO := 2.4021        # the shaft (R 2.6)
const APO_PL := 2.5314     # the plinth (R 2.74, to 0.65)
const APO_BAND := 2.5684   # the corbelled band (R 2.78, 5.62 - 6.28)
const APO_CAP := 2.6238    # the cap course (R 2.84, 6.28 - 6.38)
const FW := 1.99           # a shaft face's width
# the spire: kick corners' radius and height, apex
const SP_R := 2.8012
const SP_YK := 8.739
const SP_TOP := 10.62
# the tower door: face 1 (+z)
const DOOR_Z := 0.7821
const DOOR_HW := 0.5
const DOOR_TOP := 2.15
# the hall
const HX0 := -4.95
const HX1 := -0.352
const HZC := -1.26
const RIDGE_Y := 6.145     # the top of the ridge tiles
# the bow rack's posts (x), z, top
const RACK := [-1.45, -0.45]
const RACK_Z := 1.6

const GOLD := Color(0.96, 0.8, 0.42)
const WHITE := Color(0.97, 0.96, 0.92)
const SKY := Color(0.55, 0.76, 0.96)
const BONE := Color(0.86, 0.8, 0.68)
const BONE_D := Color(0.62, 0.55, 0.44)
const TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)
const EMBER := Color(1.0, 0.5, 0.2)
const OXBLOOD := Color(0.46, 0.06, 0.04)
const BLACK := Color(0.09, 0.07, 0.07)

static var _cache := {}


# raw (builder) space -> the fitted building
static func _f(p: Vector3) -> Vector3:
	return p * SC + OF


static func _dir(deg: float) -> Vector3:
	return Vector3(cos(deg_to_rad(deg)), 0.0, sin(deg_to_rad(deg)))


# a basis whose y is d (for lathes turned along d)
static func _along(d: Vector3) -> Basis:
	var y := d.normalized()
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))


static func _c3(y: float) -> Vector3:
	return Vector3(TC.x, y, TC.y)


# the tower's face j looks this way (face 1 is the front)
static func _fd(j: int) -> Vector3:
	return _dir(45.0 * (j + 1))


# the three targets: [centre, face normal, radius, half thickness] (refined_village_a.gd _target and its callers)
static func _targets() -> Array:
	var out := [[Vector3(2.0, 7.43, 1.2023), Vector3.BACK, 0.72, 0.72 * 0.22]]
	for e: Array in [[-3.2, 1.8, 0.4], [-3.4, 4.15, 0.2]]:
		var b := Basis(Vector3.UP, float(e[2]))
		out.append([Vector3(e[0], 1.05, e[1]), (b * Vector3(0.96, 0.27, 0)).normalized(), 0.55, 0.55 * 0.22])
	return out


static func build(k, hv: bool, look: int) -> void:
	if hv:
		_holy_spire(k, look)
		_holy_tower(k, look)
		_holy_hall(k)
	else:
		_hell_spire(k)
		_hell_tower(k, look)
		_hell_hall(k)
	for t: Array in _targets():
		if hv:
			_holy_target(k, t)
		else:
			_hell_target(k, t)
	_rack(k, hv)


# ---------------------------------------------------------------- heaven

static func _holy_spire(k, look: int) -> void:
	var s := 0.9
	var g: SurfaceTool = k.st("gilt")
	var at := _f(_c3(SP_TOP))
	var dep := 0.32 * s
	var cr := maxf(_srad(SP_TOP - dep * 0.6), 0.1)
	k.lathe(g, [[0.0, -dep, GOLD], [cr * 0.9, -dep], [cr * 1.05, -dep * 0.45, null, true], [0.1 * s, 0.05 * s], [0.06 * s, 0.18 * s],
		[0.05 * s, 0.38 * s], [0.1 * s, 0.44 * s, null, true], [0.04 * s, 0.5 * s], [0.0, 0.5 * s]], 12, at)
	k.blob(g, at + Vector3.UP * 0.68 * s, Vector3.ONE * 0.19 * s, GOLD, 6, 12)
	k.lathe(g, [[0.0, 0.8 * s, GOLD], [0.05 * s, 0.84 * s], [0.032 * s, 1.2 * s], [0.0, 2.05 * s]], 8, at)
	k.torus(g, at + Vector3.UP * 1.62 * s, Vector3.UP, 0.5 * s, 0.06 * s, GOLD, 24, 5)
	for i in 4:
		var d := _dir(45.0 + 90.0 * i)
		k.lathe(g, [[0.0, 0.0, GOLD], [0.022 * s, 0.0], [0.0, 0.3 * s]], 5, at + Vector3.UP * 1.62 * s + d * 0.02 * s, Callable(), _along(d))
	_streamer(k, at + Vector3.UP * 0.86 * s, 0.3, 2.0, [WHITE, GOLD] if look == 0 else [SKY, WHITE])


# A two-coloured swallow-tailed streamer off the spike, flying to +x with a slow wave (castle.gd's).
static func _streamer(k, at: Vector3, h: float, ln: float, cols: Array) -> void:
	var p: SurfaceTool = k.st("paint")
	var n := 6
	var pt := func(u: float, v: float, sd: float) -> Vector3:
		var t := u / ln
		var w := sin(t * 5.0) * 0.12 * t
		var vv := v * (1.0 - 0.35 * t) - 0.18 * t * t
		return at + Vector3(u + 0.04, vv, w + sd * 0.002)
	for sd: float in [-1.0, 1.0]:
		for i in n:
			var u0 := ln * i / n
			var u1 := ln * (i + 1) / n
			for half in 2:
				var va := -h * 0.5 * half
				var vb := -h * 0.5 * (half + 1)
				var tail := i == n - 1
				var a: Vector3 = pt.call(u0, va, sd)
				var b: Vector3 = pt.call(u1 - (0.35 if tail and half == 1 else 0.0), va, sd)
				var c: Vector3 = pt.call(u1 - (0.35 if tail and half == 0 else 0.0), vb, sd)
				var d: Vector3 = pt.call(u0, vb, sd)
				if tail and half == 0:
					b = pt.call(u1, va, sd)
				if tail and half == 1:
					c = pt.call(u1, vb, sd)
				k.quad(p, a, b, c, d, cols[half], Vector3(0, 0, sd))


static func _holy_tower(k, look: int) -> void:
	var g: SurfaceTool = k.st("gilt")
	# gilt bands round the cap course and the plinth (not across the door)
	_band8(k, g, APO_CAP, 6.295, 6.37, 0.022, GOLD, [])
	_band8(k, g, APO_PL, 0.5, 0.6, 0.022, GOLD, [1])
	# the door framed in gilt: up both jambs, round the arch
	var zf := DOOR_Z + 0.04
	var fr := [Vector3(2.0 - DOOR_HW - 0.07, 0.67, zf)]
	var rr := DOOR_HW + 0.07
	var sp := DOOR_TOP - DOOR_HW
	for i in 13:
		var a := PI - PI * i / 12.0
		fr.append(Vector3(2.0 + cos(a) * rr, sp + sin(a) * rr, zf))
	fr.append(Vector3(2.0 + rr, 0.67, zf))
	k.tube(g, fr.map(func(p: Vector3) -> Vector3: return _f(p)), 0.04, GOLD, 8)
	_winged_bow(k, Vector3(2.0, 3.0, DOOR_Z + 0.075), 1.2)
	for j: int in [0, 2]:
		_banner(k, j, true, look)


# A winged bow over the door: a gilt bow bent upward, its string, an arrow nocked through it pointing up through a
# halo, a wing spread from either tip (all standing 7.5 cm off the wall, flat to it).
static func _winged_bow(k, e: Vector3, S: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var pts := []
	for i in 11:
		var t := i / 10.0
		var x := (-0.42 + 0.84 * t) * S
		pts.append(_f(e + Vector3(x, (0.2 * sin(PI * t) - 0.05 * pow(absf(2.0 * t - 1.0), 6.0)) * S, 0.0)))
	k.tube(g, pts, 0.026 * S, GOLD, 6)
	k.bar(g, pts[0], pts[10], 0.007, GOLD, 4)
	var a0 := _f(e + Vector3(0, -0.32 * S, 0.012))
	var a1 := _f(e + Vector3(0, 0.44 * S, 0.012))
	k.bar(g, a0, a1, 0.016 * S, GOLD, 6)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.055 * S, 0.0], [0.0, 0.16 * S]], 6, a1, Callable(), _along(Vector3.UP))
	for sd: float in [-1.0, 1.0]:
		var vb := Basis(Vector3.BACK, sd * 0.6)
		k.cbox(g, a0 + Vector3(sd * 0.03, 0.06, 0.0) * S, Vector3(0.016, 0.13, 0.012) * S, 0.004, GOLD, vb)
	k.torus(g, _f(e + Vector3(0, 0.62 * S, 0.0)), Vector3.BACK, 0.16 * S, 0.024 * S, GOLD, 20, 5)
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	for sd: float in [-1.0, 1.0]:
		CH._wing(k, pts[0 if sd < 0.0 else 10] + Vector3(sd * 0.02, 0.0, 0.0), Vector3(sd, 0, 0), 0.95)


static func _holy_hall(k) -> void:
	HH._ridge(k, _f(Vector3(HX0, RIDGE_Y - 0.035, HZC)), _f(Vector3(-0.62, RIDGE_Y - 0.035, HZC)), 0.5, true)
	HH._winged_halo(k, _f(Vector3(-5.03, 5.98, HZC)), Vector3.LEFT, 0.95)


static func _holy_target(k, t: Array) -> void:
	var c: Vector3 = t[0]
	var y: Vector3 = t[1]
	var r: float = t[2]
	var th: float = t[3]
	var x := Vector3.UP.cross(y).normalized()
	var z := x.cross(y)
	var g: SurfaceTool = k.st("gilt")
	var f := r / 0.72
	k.torus(g, _f(c + y * th * 0.8), y, r * 0.985, 0.022 * f, GOLD, 24, 4)
	for i in 16:
		var a := TAU * i / 16.0
		var d := x * cos(a) + z * sin(a)
		if d.y < -0.8:
			continue
		var ln := (0.34 if i % 2 == 0 else 0.2) * f
		k.lathe(g, [[0.0, 0.0, GOLD], [0.036 * f, 0.0], [0.0, ln + r * 0.08]], 4, _f(c + d * r * 0.92 + y * th * 0.05), Callable(), _along(d))


# ---------------------------------------------------------------- hell

static func _hell_spire(k) -> void:
	var bn: SurfaceTool = k.st("own_bone")
	# bone spines along every hip (the hip rolls turn bone: adjust())
	for i in 8:
		var kp := _hip(i, 0.0)
		var L := (_c3(SP_TOP) - kp).normalized()
		var d := _dir(22.5 + 45.0 * i)
		var no := (d - L * d.dot(L)).normalized()
		for ti in 2:
			var p := _hip(i, 0.2 + 0.32 * ti)
			var ln := 0.46 - 0.1 * ti
			var dr := (no + L * 0.55).normalized()
			k.lathe(bn, [[0.0, -0.05, BONE], [0.08, -0.05], [0.064, ln * 0.35, null, true], [0.0, ln, BONE_D]], 5, _f(p - no * 0.02), Callable(), _along(dr))
	# curling horns out of four faces, low on the spire
	var yh := SP_YK + (SP_TOP - SP_YK) * 0.28
	for j: int in [0, 2, 4, 6]:
		var p := _c3(yh) + _fd(j) * _srad(yh) * C8
		_horn(k, p, _sface_n(j), _fd(j).cross(Vector3.UP), 0.8)
	# the spike finial: an iron collar sunk over the apex, an ember ring, a tall spike, two big horns sweeping out
	var s := 0.9
	var at := _f(_c3(SP_TOP))
	var dep := 0.34 * s
	var cr := maxf(_srad(SP_TOP - dep * 0.6), 0.1)
	var ir: SurfaceTool = k.st("iron")
	k.lathe(ir, [[0.0, -dep, IRON], [cr * 0.9, -dep], [cr * 1.08, -dep * 0.4, null, true], [0.13 * s, 0.1 * s], [0.09 * s, 0.26 * s, null, true],
		[0.05 * s, 0.3 * s], [0.07 * s, 0.6 * s, null, true], [0.0, 2.0 * s]], 8, at)
	k.torus(k.st("ember"), at + Vector3.UP * 0.2 * s, Vector3.UP, 0.12 * s, 0.035 * s, EMBER, 12, 4)
	k.blob(k.st("ember"), at + Vector3.UP * 0.72 * s, Vector3(0.1, 0.12, 0.1) * s, EMBER, 4, 8)
	for sd: float in [-1.0, 1.0]:
		var side := Vector3(sd, 0, 0)
		_horn(k, _c3(SP_TOP) + Vector3.UP * 0.06 * s + side * 0.08 * s, (side + Vector3.UP * 0.15).normalized(), Vector3.BACK, 1.0 * s)


static func _hell_tower(k, look: int) -> void:
	var bn: SurfaceTool = k.st("own_bone")
	# bone fangs hanging between the corbels, from the band's underside
	for j in 8:
		var d := _fd(j)
		var al := d.cross(Vector3.UP)
		for t: float in [-0.32, 0.32]:
			var p := _c3(5.62) + d * 2.49 + al * t
			var ln := 0.27 if j % 2 == 0 else 0.22
			k.lathe(bn, [[0.0, -0.04, BONE], [0.055, -0.04], [0.045, ln * 0.35, null, true], [0.0, ln, BONE_D]], 5, _f(p), Callable(), _along(Vector3.DOWN))
	# two tusks out of the ground framing the door, their tips curling in over it
	var fz := DOOR_Z
	var hn: SurfaceTool = k.st("horn")
	for sd: float in [-1.0, 1.0]:
		var x0 := 2.0 + sd * 0.74
		var ctl := [Vector3(x0, -0.2, fz + 0.45), Vector3(x0 + sd * 0.1, 1.2, fz + 0.48), Vector3(x0 + sd * 0.02, 2.3, fz + 0.38),
			Vector3(2.0 + sd * 0.3, 2.55, fz + 0.2)]
		var pts := []
		var radii := []
		var cols := []
		var N := 12
		for i in N + 1:
			var t := float(i) / N
			var u := 1.0 - t
			var lp: Vector3 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
			pts.append(_f(lp))
			radii.append(0.14 * pow(1.0 - t, 0.7) if i < N else 0.0)
			cols.append(BONE.lerp(BONE_D, smoothstep(0.5, 1.0, t)).darkened(0.08 * float(i % 2)))
		HH._tube(hn, pts, radii, cols, 8)
	# a horned skull keystone over the door, a chain swagged over it
	var sk := _f(Vector3(2.0, 2.72, fz + 0.01))
	load("res://scripts/crooked_crypt.gd")._skull(k.st("own_skull"), sk, Vector3.BACK, 1.4 * 1.5, Color(0.84, 0.79, 0.68), 0)
	for sd: float in [-1.0, 1.0]:
		_horn(k, Vector3(2.0 + sd * 0.22, 2.9, fz + 0.1), (Vector3(sd, 0, 0) + Vector3.BACK * 0.35).normalized(), Vector3.BACK, 0.45)
	_chain(k, Vector3(1.2, 3.45, fz), Vector3(2.8, 3.45, fz), 0.2, Vector3.BACK)
	for j: int in [0, 2]:
		_banner(k, j, false, look)


static func _hell_hall(k) -> void:
	var bn: SurfaceTool = k.st("own_bone")
	var n := 11
	for i in n:
		var x := lerpf(HX0 + 0.08, -0.7, float(i) / (n - 1))
		var ln := 0.42 if i % 2 == 0 else 0.28
		k.lathe(bn, [[0.0, -0.04, BONE], [0.065, -0.04], [0.05, ln * 0.35, null, true], [0.0, ln, BONE_D]], 5, _f(Vector3(x, RIDGE_Y - 0.02, HZC)))
	HH._horn_pair(k, _f(Vector3(-5.06, 5.71, HZC)), Vector3.LEFT, 0.8)


static func _hell_target(k, t: Array) -> void:
	var c: Vector3 = t[0]
	var y: Vector3 = t[1]
	var r: float = t[2]
	var th: float = t[3]
	var x := Vector3.UP.cross(y).normalized()
	var z := x.cross(y)
	var f := r / 0.72
	var bn: SurfaceTool = k.st("own_bone")
	k.torus(bn, _f(c + y * th * 0.8), y, r * 0.985, 0.024 * f, BONE, 20, 4)
	k.torus(bn, _f(c + y * th), y, r * 0.58, 0.018 * f, BONE, 16, 4)
	load("res://scripts/crooked_crypt.gd")._skull(k.st("own_skull"), _f(c + y * th), y, 0.78 * f, Color(0.84, 0.79, 0.68), 1)
	# ember-tipped iron arrows, bone-fletched
	var ir: SurfaceTool = k.st("iron")
	var em: SurfaceTool = k.st("ember")
	for e: Array in [[0.7, 0.76, 0.12, -0.06], [2.6, 0.42, -0.1, 0.08], [4.6, 0.82, 0.05, 0.12]]:
		var a: float = e[0]
		var p := c + (x * cos(a) + z * sin(a)) * float(e[1]) * r + y * th
		var dir := (y + x * float(e[2]) + z * float(e[3])).normalized()
		k.bar(ir, _f(p - dir * 0.08), _f(p + dir * 0.52), 0.01, IRON, 6)
		k.blob(em, _f(p + dir * 0.004), Vector3.ONE * 0.032, EMBER, 4, 8)
		var side := dir.cross(Vector3.UP).normalized()
		for v: Vector3 in [side, dir.cross(side).normalized()]:
			var n := dir.cross(v).normalized()
			var q0 := p + dir * 0.36
			var q1 := p + dir * 0.5
			for sg: float in [-1.0, 1.0]:
				for w: float in [-1.0, 1.0]:
					k.tri(bn, _f(q0 + n * sg * 0.001), _f(q1 + n * sg * 0.001), _f(q1 + v * w * 0.045 - dir * 0.03 + n * sg * 0.001), BONE, n * sg)


# ---------------------------------------------------------------- both

# A banner hung from a rod on the shaft's face j, under its middle corbel (above the arrow slit): heaven white or sky
# with a gilt diamond on a gilt rod; hell oxblood or black with a bone diamond on an iron rod with bone knobs.
static func _banner(k, j: int, hv: bool, look: int) -> void:
	var d := _fd(j)
	var al := d.cross(Vector3.UP)
	var o := _c3(0.0) + d * APO
	var field: Color = (WHITE if look == 0 else SKY) if hv else (OXBLOOD if look == 0 else BLACK)
	var pt := func(u: float, v: float, off: float) -> Vector3: return _f(o + al * u + Vector3.UP * v + d * off)
	var hw := 0.28
	var top := 5.21
	var low := 4.42
	var tail := 4.18
	var p: SurfaceTool = k.st("paint")
	k.quad(p, pt.call(-hw, top, 0.07), pt.call(hw, top, 0.07), pt.call(hw, low, 0.07), pt.call(-hw, low, 0.07), field, d)
	for sd: float in [-1.0, 1.0]:
		k.quad(p, pt.call(sd * hw, low, 0.07), pt.call(sd * hw, tail, 0.07), pt.call(sd * 0.06, low - 0.02, 0.07), pt.call(0.0, low, 0.07), field, d)
	var dev: SurfaceTool = k.st("gilt" if hv else "own_bone")
	var dc: Color = GOLD if hv else BONE
	var cy := 4.8
	k.quad(dev, pt.call(0.0, cy + 0.19, 0.076), pt.call(0.14, cy, 0.076), pt.call(0.0, cy - 0.19, 0.076), pt.call(-0.14, cy, 0.076), dc, d)
	var rod: SurfaceTool = k.st("gilt" if hv else "iron")
	var rc: Color = GOLD if hv else IRON
	k.bar(rod, pt.call(-hw - 0.07, top + 0.02, 0.08), pt.call(hw + 0.07, top + 0.02, 0.08), 0.02, rc, 8)
	for sd: float in [-1.0, 1.0]:
		k.bar(rod, pt.call(sd * 0.22, top + 0.02, -0.03), pt.call(sd * 0.22, top + 0.02, 0.08), 0.014, rc, 6)
		k.blob(dev, pt.call(sd * (hw + 0.1), top + 0.02, 0.08), Vector3.ONE * 0.04, dc, 5, 10)


# The bow rack's two posts: haloed gilt finials (heaven); bone vertebrae up them, a bone knob and two little horns on
# each top (hell).
static func _rack(k, hv: bool) -> void:
	for x: float in RACK:
		var top := Vector3(x, 1.5, RACK_Z)
		if hv:
			HH._finial(k, _f(top - Vector3.UP * 0.01), 0.55)
			continue
		var bn: SurfaceTool = k.st("own_bone")
		for y: float in [0.3, 0.62, 0.94, 1.22]:
			k.lathe(bn, [[0.035, 0.0, BONE_D], [0.07, 0.012], [0.078, 0.045, BONE], [0.07, 0.078], [0.035, 0.09]], 8, _f(Vector3(x, y, RACK_Z)))
		k.lathe(bn, [[0.0, -0.05, BONE], [0.066, -0.05], [0.072, 0.02, null, true], [0.045, 0.07], [0.0, 0.085]], 8, _f(top))
		for sd: float in [-1.0, 1.0]:
			_horn(k, top + Vector3(sd * 0.03, 0.03, 0.0), (Vector3(sd, 0, 0) + Vector3.BACK * 0.3).normalized(), Vector3.BACK, 0.2)


# A flat band round the octagonal tower at apothem apo, standing `proud` off it, from y0 to y1 (front, top and bottom);
# faces in `skip` left out.
static func _band8(k, st: SurfaceTool, apo: float, y0: float, y1: float, proud: float, col: Color, skip: Array) -> void:
	var ro := (apo + proud) / C8
	var ri := (apo - 0.02) / C8
	for i in 8:
		if i in skip:
			continue
		var c0 := _dir(22.5 + 45.0 * i)
		var c1 := _dir(22.5 + 45.0 * (i + 1))
		var d := _fd(i)
		var o0 := [_f(_c3(y0) + c0 * ro), _f(_c3(y0) + c1 * ro)]
		var o1 := [_f(_c3(y1) + c0 * ro), _f(_c3(y1) + c1 * ro)]
		var i0 := [_f(_c3(y0) + c0 * ri), _f(_c3(y0) + c1 * ri)]
		var i1 := [_f(_c3(y1) + c0 * ri), _f(_c3(y1) + c1 * ri)]
		k.quad(st, o0[0], o0[1], o1[1], o1[0], col, d)
		k.quad(st, o1[0], o1[1], i1[1], i1[0], col, Vector3.UP)
		k.quad(st, o0[0], o0[1], i0[1], i0[0], col, Vector3.DOWN)
		if (i + 1) % 8 in skip:
			k.quad(st, o0[1], o1[1], i1[1], i0[1], col, c1.cross(Vector3.UP))
		if (i + 7) % 8 in skip:
			k.quad(st, o0[0], o1[0], i1[0], i0[0], col, -c0.cross(Vector3.UP))


# ---------------------------------------------------------------- the spire's geometry (raw)

# corner radius at height y
static func _srad(y: float) -> float:
	return SP_R * (SP_TOP - y) / (SP_TOP - SP_YK)


# a point on hip i, t from the kick (0) to the apex (1)
static func _hip(i: int, t: float) -> Vector3:
	return (_c3(SP_YK) + _dir(22.5 + 45.0 * i) * SP_R).lerp(_c3(SP_TOP), t)


static func _sface_n(j: int) -> Vector3:
	var a := _c3(SP_TOP)
	var n := (_hip(j, 0.0) - a).cross(_hip((j + 1) % 8, 0.0) - a).normalized()
	return -n if n.dot(_fd(j)) < 0.0 else n


# A horn out of a surface at root (raw), growing along o, then curling up, a little sweep toward `side` (castle.gd's).
static func _horn(k, root: Vector3, o: Vector3, side: Vector3, sc: float) -> void:
	var ctl := [root - o * 0.14 * sc, root + o * 0.42 * sc + side * 0.04 * sc, root + o * 0.86 * sc + Vector3.UP * 0.22 * sc + side * 0.1 * sc,
		root + o * 0.78 * sc + Vector3.UP * 0.98 * sc + side * 0.18 * sc]
	var pts := [_f(ctl[0] - o * 0.02)]
	var radii := [0.0]
	var cols := [BONE]
	var N := 8
	for i in N + 1:
		var t := float(i) / N
		var u := 1.0 - t
		var lp: Vector3 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
		pts.append(_f(lp))
		radii.append(0.17 * sc * pow(1.0 - t, 0.85) if i < N else 0.0)
		cols.append(BONE.lerp(TIP, smoothstep(0.4, 0.97, t)).darkened(0.1 * float(i % 2)))
	HH._tube(k.st("horn"), pts, radii, cols, 6)


# A chain swagged from a to b (raw, on a wall facing `out`), sagging `sag`, from two iron eye bolts (castle.gd's).
static func _chain(k, a: Vector3, b: Vector3, sag: float, out: Vector3) -> void:
	var ir: SurfaceTool = k.st("iron")
	var path := func(t: float) -> Vector3: return a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t) + out * 0.09
	var ln := 0.0
	var prev: Vector3 = path.call(0.0)
	for i in range(1, 41):
		var p: Vector3 = path.call(i / 40.0)
		ln += p.distance_to(prev)
		prev = p
	var n := maxi(4, int(ln / 0.12))
	for i in n:
		var t := (i + 0.5) / n
		var p: Vector3 = path.call(t)
		var tg: Vector3 = ((path.call(minf(t + 0.01, 1.0)) as Vector3) - (path.call(maxf(t - 0.01, 0.0)) as Vector3)).normalized()
		var ax := out if i % 2 == 0 else tg.cross(out).normalized()
		k.torus(ir, _f(p), ax, 0.072, 0.017, IRON, 6, 3)
	for e: Vector3 in [a, b]:
		k.lathe(ir, [[0.0, -0.06, IRON], [0.075, -0.06], [0.07, 0.03, null, true], [0.035, 0.07], [0.0, 0.075]], 8, _f(e), Callable(), _along(out))
		k.torus(ir, _f(e + out * 0.09), Vector3.UP, 0.05, 0.015, IRON, 8, 4)


static func material(bucket: String) -> Material:
	return HH._mat("horn")   # own_bone, own_skull: Kit-built bone (its own smoothing groups, the skulls' UV2)


# ---------------------------------------------------------------- the built range

# The plain spire's lead finial goes (the new finial stands on the apex); its hip rolls turn gilt (heaven) or bone
# (hell); the targets are repainted; in hell the dressed stone (plinth, corbels, cap course, ridge tiles) turns bone,
# the basalt is lifted a little and the charred slate turns a dark oxblood, so the bone reads.
static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var off_finial := func(c: Vector3) -> bool: return not (c.y > 10.4 and Vector2(c.x - TC.x, c.z - TC.y).length() < 0.2)
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not (mi.mesh is ArrayMesh) or String(mi.name).begins_with("Ornament"):
			continue
		match String(mi.name):
			"Lead":
				var col := GOLD if hv else BONE
				mi.mesh = _remesh(mi.mesh, "lead", hv, look, off_finial, func(c: Color) -> Color: return Color(col.r, col.g, col.b, c.a))
				mi.material_override = HH._mat("gilt" if hv else "horn")
			"Paint":
				mi.mesh = _targets_mesh(hv, look)
			"Slate":
				if not hv and look == 0:
					mi.mesh = _remesh(mi.mesh, "slate", hv, look, Callable(), func(c: Color) -> Color:
						return Color(minf(c.r * 1.55, 1.0), c.g * 0.85, c.b * 0.8, c.a))
			"Stone":
				if not hv:
					var lift := 1.22 if look == 0 else 1.06
					var bone := Color(0.8, 0.74, 0.62) if look == 0 else Color(0.78, 0.71, 0.58)
					mi.mesh = _remesh(mi.mesh, "stone", hv, look, Callable(), func(c: Color) -> Color:
						if c.a < 0.4:
							var l := clampf((c.r * 0.3 + c.g * 0.59 + c.b * 0.11) / 0.3, 0.8, 1.1)
							return Color(bone.r * l, bone.g * l, bone.b * l, c.a)
						return Color(minf(c.r * lift, 1.0), minf(c.g * lift, 1.0), minf(c.b * lift, 1.0), c.a))


# The targets' painted faces, repainted from the plain model's own colours (straw, white, black, blue, red, gold):
# heaven white / gold / sky rings round a gold centre on pale straw; hell bone / black / oxblood round an ember centre
# (under the skull) on charred straw.
const TARGET_SRC := [Color(0.68, 0.58, 0.38), Color(0.9, 0.88, 0.82), Color(0.12, 0.12, 0.13), Color(0.2, 0.38, 0.68), Color(0.75, 0.15, 0.12), Color(0.9, 0.72, 0.2)]
static func _targets_mesh(hv: bool, look: int) -> ArrayMesh:
	var key := "paint:%s:%d" % [hv, look]
	if _cache.has(key):
		return _cache[key]
	var to: Array
	if hv:
		to = [Color(0.95, 0.9, 0.76), WHITE, GOLD, SKY, WHITE, GOLD] if look == 0 else [Color(0.95, 0.9, 0.76), WHITE, SKY, GOLD, WHITE, GOLD]
	else:
		to = [Color(0.36, 0.15, 0.1), BONE, BLACK, OXBLOOD if look == 0 else Color(0.66, 0.17, 0.06), BONE_D, Color(1.0, 0.45, 0.12)]
	var h: Node3D = load("res://scripts/models.gd")._raw(HH.BASES["archery"]["m"])
	var src: ArrayMesh = null
	for n in h.find_children("*", "MeshInstance3D", true, false):
		if String(n.name) == "Paint":
			src = (n as MeshInstance3D).mesh
	h.free()
	var out := _remesh(src, "targets", hv, look, Callable(), func(c: Color) -> Color:
		var best := 0
		var bd := 9.0
		for i in TARGET_SRC.size():
			var s: Color = TARGET_SRC[i]
			var dd := Vector3(c.r - s.r, c.g - s.g, c.b - s.b).length_squared()
			if dd < bd:
				bd = dd
				best = i
		var t: Color = to[best]
		return Color(t.r, t.g, t.b, c.a))
	_cache[key] = out
	return out


# A copy of a built mesh with some triangles left out (keep(centre) false) and/or its colours changed; cached.
static func _remesh(src: ArrayMesh, tag: String, hv: bool, look: int, keep: Callable, recol: Callable) -> ArrayMesh:
	var key := "%d:%s:%s:%d" % [src.get_instance_id(), tag, hv, look]
	if _cache.has(key):
		return _cache[key]
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if keep.is_valid():
			var idx := PackedInt32Array()
			if arrays[Mesh.ARRAY_INDEX] != null and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0:
				idx = arrays[Mesh.ARRAY_INDEX]
			else:
				for i in verts.size():
					idx.append(i)
			var ni := PackedInt32Array()
			for t in range(0, idx.size(), 3):
				if keep.call((verts[idx[t]] + verts[idx[t + 1]] + verts[idx[t + 2]]) / 3.0):
					ni.append(idx[t])
					ni.append(idx[t + 1])
					ni.append(idx[t + 2])
			if ni.is_empty():
				continue
			arrays[Mesh.ARRAY_INDEX] = ni
		if recol.is_valid() and arrays[Mesh.ARRAY_COLOR] != null:
			var pc: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			for i in pc.size():
				pc[i] = recol.call(pc[i])
			arrays[Mesh.ARRAY_COLOR] = pc
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(out.get_surface_count() - 1, src.surface_get_material(si))
		out.surface_set_name(out.get_surface_count() - 1, src.surface_get_name(si))
	_cache[key] = out
	return out
