# Heavenly / Hellish Castle: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# Base: medieval/building_castle_blue (refined_village_a.gd _castle): a hexagonal keep with a corbelled top stage and a
# cone, a gatehouse with a stage on it in front, a stepped tower behind, four coned turrets round them.
#   heaven: the cones' hip rolls gilt, a gilt collar where each cone leaves its battlements, a tall gilt spire finial
#     through a big halo on every cone (a white / gold / sky streamer on the keep's), gilt caps on every merlon and a
#     gilt band round every parapet and string course, white or sky banners with a gilt halo on each, a winged halo
#     over the gate in a gilt door frame, small winged halos over the keep's upper windows.
#   hell: bone hip ridges with bone spines along them, curling horns out of every cone over its battlements, an iron
#     spike finial with an ember collar and two big horns on every cone, bone copings with a bone fang on every merlon
#     (the dressed stone turns bone: string courses, copings, plinths), two tusks out of the ground framing the gate
#     under a horned skull keystone with a chain swagged over it, skulls over the keep's upper windows, chains swagged
#     across the two front turrets, oxblood or black banners with a bone device. The black basalt is lifted a little so
#     the castle reads (bone and ember on dark red-brown, never a black blob).
# The plain castle's own finials (iron rod, gilt orb, blue pennant) are taken off in adjust(): the new ones stand there.
# Everything here is placed in the builder's own (raw) measures and put through _f(), the fit refined_village_a.gd
# gives the castle (its _fit onto the catalog box): measured on the built model, Dec 17.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const SC := Vector3(0.990847, 1.000629, 0.97559)   # the fit's scale and z offset (x and y offsets are 0)
const OZ := 0.042244
const C30 := 0.8660254

const KEEP_C := Vector2(-0.15, -0.1)
# the four turrets: centre, battlement height, cone top (refined_village_a.gd's TT)
const TT := [[Vector2(-4.05, -2.75), 6.4, 10.45], [Vector2(4.05, 1.65), 6.4, 10.45], [Vector2(-4.05, 1.65), 8.8, 12.85], [Vector2(4.05, -2.75), 8.8, 12.85]]
# every battlement: centre, radius, parapet foot, wall, merlon, overhang, merlons a side
const BATT := [
	[Vector2(-0.15, -0.1), 3.32, 18.55, 0.38, 0.38, 0.0, 3],   # the keep
	[Vector2(-0.15, 4.55), 2.5, 5.0, 0.26, 0.26, 0.14, 2],     # the gatehouse
	[Vector2(-0.15, 4.3), 2.0, 11.3, 0.4, 0.4, 0.14, 2],       # the stage on it
	[Vector2(-0.15, -4.55), 2.6, 8.3, 0.35, 0.35, 0.14, 2],    # the stepped tower behind
	[Vector2(-0.15, -4.7), 1.9, 13.6, 0.4, 0.4, 0.14, 2],
	[Vector2(-4.05, -2.75), 1.75, 6.4, 0.4, 0.4, 0.14, 2],
	[Vector2(4.05, 1.65), 1.75, 6.4, 0.4, 0.4, 0.14, 2],
	[Vector2(-4.05, 1.65), 1.75, 8.8, 0.4, 0.4, 0.14, 2],
	[Vector2(4.05, -2.75), 1.75, 8.8, 0.4, 0.4, 0.14, 2],
]
# the gate (the gatehouse's front face): door centre x, face z, door half width, door top
const GATE_X := -0.15
const GATE_Z := 6.715
const DOOR_HW := 0.72
const DOOR_TOP := 2.7

const GOLD := Color(0.96, 0.8, 0.42)
const WHITE := Color(0.97, 0.96, 0.92)
const SKY := Color(0.55, 0.76, 0.96)
const BONE := Color(0.86, 0.8, 0.68)
const BONE_D := Color(0.62, 0.55, 0.44)
const TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)
const EMBER := Color(1.0, 0.5, 0.2)

static var _cache := {}


# raw (builder) space -> the fitted building
static func _f(p: Vector3) -> Vector3:
	return Vector3(p.x * SC.x, p.y * SC.y, p.z * SC.z + OZ)


static func _dir(deg: float) -> Vector3:
	return Vector3(cos(deg_to_rad(deg)), 0.0, sin(deg_to_rad(deg)))


static func _hex(c: Vector2, r: float, y: float) -> Array:
	var out := []
	for i in 6:
		out.append(Vector3(c.x, y, c.y) + _dir(60.0 * i) * r)
	return out


# A basis whose y is d (for lathes turned along d).
static func _along(d: Vector3) -> Basis:
	var y := d.normalized()
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))


# ---------------------------------------------------------------- the cones

# [centre, radius, foot, top, size, visible from (the merlons' coping top)]
static func _cones() -> Array:
	var out := [[KEEP_C, 3.0, 19.0, 23.2, 1.0, 19.38]]
	for t: Array in TT:
		out.append([t[0], 1.67, float(t[1]) + 0.3, t[2], 0.75, float(t[1]) + 0.87])
	return out


static func _yk(cn: Array) -> float:
	return float(cn[2]) + (float(cn[3]) - float(cn[2])) * 0.1


static func _apex(cn: Array) -> Vector3:
	return Vector3((cn[0] as Vector2).x, cn[3], (cn[0] as Vector2).y)


# a point on hip i, t from the kick (0) to the apex (1)
static func _hip(cn: Array, i: int, t: float) -> Vector3:
	var c: Vector2 = cn[0]
	var kp := Vector3(c.x, _yk(cn), c.y) + _dir(60.0 * i) * float(cn[1]) * 0.94
	return kp.lerp(_apex(cn), t)


# the cone's corner radius at height y
static func _rad(cn: Array, y: float) -> float:
	return float(cn[1]) * 0.94 * (float(cn[3]) - y) / (float(cn[3]) - _yk(cn))


static func _face_n(cn: Array, j: int) -> Vector3:
	var a := _apex(cn)
	var n := (_hip(cn, j, 0.0) - a).cross(_hip(cn, (j + 1) % 6, 0.0) - a).normalized()
	return -n if n.dot(_dir(30.0 + 60.0 * j)) < 0.0 else n


# the middle of face j at height y, on the surface
static func _face_pt(cn: Array, j: int, y: float) -> Vector3:
	var c: Vector2 = cn[0]
	return Vector3(c.x, y, c.y) + _dir(30.0 + 60.0 * j) * _rad(cn, y) * C30


# ---------------------------------------------------------------- build

static func build(k, hv: bool, look: int) -> void:
	for cn: Array in _cones():
		if hv:
			_holy_cone(k, cn, look)
		else:
			_hell_cone(k, cn)
	for b: Array in BATT:
		_battlement(k, b, hv)
	if hv:
		_holy_walls(k, look)
	else:
		_hell_walls(k, look)


# ---------------------------------------------------------------- heaven

static func _holy_cone(k, cn: Array, look: int) -> void:
	var s: float = cn[4]
	var g: SurfaceTool = k.st("gilt")
	# a gilt collar round the cone where it leaves its battlements (riding on the hip rolls)
	var yc: float = float(cn[5]) + 0.14 * s
	var ring := []
	var rr := _rad(cn, yc) + 0.06 * s
	for i in 6:
		ring.append(_f(Vector3((cn[0] as Vector2).x, yc, (cn[0] as Vector2).y) + _dir(60.0 * i) * rr))
	k.tube(g, ring, 0.055 * s, GOLD, 8, false, true)
	# the spire finial: a collar sunk over the apex, a turned neck, an orb, a long spike through a big level halo
	var top := _apex(cn)
	var at := _f(top)
	var dep := 0.32 * s
	var cr := maxf(_rad(cn, float(cn[3]) - dep * 0.6), 0.1)
	k.lathe(g, [[0.0, -dep, GOLD], [cr * 0.9, -dep], [cr * 1.05, -dep * 0.45, null, true], [0.1 * s, 0.05 * s], [0.06 * s, 0.18 * s],
		[0.05 * s, 0.38 * s], [0.1 * s, 0.44 * s, null, true], [0.04 * s, 0.5 * s], [0.0, 0.5 * s]], 12, at)
	k.blob(g, at + Vector3.UP * 0.68 * s, Vector3.ONE * 0.19 * s, GOLD, 6, 12)
	k.lathe(g, [[0.0, 0.8 * s, GOLD], [0.05 * s, 0.84 * s], [0.032 * s, 1.2 * s], [0.0, 2.05 * s]], 8, at)
	k.torus(g, at + Vector3.UP * 1.62 * s, Vector3.UP, 0.5 * s, 0.06 * s, GOLD, 24, 5)
	# a little star of rays round the spike, inside the halo
	for i in 4:
		var d := _dir(45.0 + 90.0 * i)
		k.lathe(g, [[0.0, 0.0, GOLD], [0.022 * s, 0.0], [0.0, 0.3 * s]], 5, at + Vector3.UP * 1.62 * s + d * 0.02 * s, Callable(), _along(d))
	if s > 0.9:
		_streamer(k, at + Vector3.UP * 0.86 * s, 0.32, 2.2, [WHITE, GOLD] if look == 0 else [SKY, WHITE])


# A two-coloured swallow-tailed streamer off the spike, flying to +x with a slow wave (both faces drawn, 4 mm apart).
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


static func _holy_walls(k, look: int) -> void:
	var g: SurfaceTool = k.st("gilt")
	# gilt bands on the keep's three string courses (5.2, 9.0, 13.6: drum radius 3.07, 0.14 high)
	for y: float in [5.2, 9.0, 13.6]:
		_band(k, g, KEEP_C, 3.07 * C30, y + 0.025, y + 0.115, 0.022, GOLD)
	# a winged halo over the gate, the door framed in gilt
	var fz := GATE_Z
	HH._winged_halo(k, _f(Vector3(GATE_X, 3.02, fz + 0.03)), Vector3.BACK, 1.25)
	var fr := [Vector3(GATE_X - DOOR_HW - 0.07, 0.86, fz + 0.035), Vector3(GATE_X - DOOR_HW - 0.07, DOOR_TOP + 0.07, fz + 0.035),
		Vector3(GATE_X + DOOR_HW + 0.07, DOOR_TOP + 0.07, fz + 0.035), Vector3(GATE_X + DOOR_HW + 0.07, 0.86, fz + 0.035)]
	k.tube(g, fr.map(func(p: Vector3) -> Vector3: return _f(p)), 0.045, GOLD, 8)
	# a gilt sunburst over the keep's top windows on the four faces that have them in view (window 14.2 - 15.4): a halo
	# on the wall with seven rays fanned up from it
	for i: int in [0, 2, 3, 5]:
		var d := _dir(30.0 + 60.0 * i)
		var p := Vector3(KEEP_C.x, 15.82, KEEP_C.y) + d * (3.0 * C30 + 0.05)
		k.torus(g, _f(p), d, 0.2, 0.032, GOLD, 18, 4)
		var sd := d.cross(Vector3.UP)
		for r in 7:
			var a := deg_to_rad(-72.0 + 24.0 * r)
			var rd := (Vector3.UP * cos(a) + sd * sin(a))
			k.lathe(g, [[0.0, 0.0, GOLD], [0.035, 0.0], [0.0, 0.26 if r % 2 == 0 else 0.18]], 4, _f(p + rd * 0.24 - d * 0.015), Callable(), _along(rd))
	# a gilt halo on every banner (refined_village_a.gd's banners: face, top, length)
	for b: Array in _banners():
		var d: Vector3 = b[1]
		k.torus(g, _f((b[0] as Vector3) + d * 0.07 + Vector3.UP * 0.25), d, 0.17, 0.024, GOLD, 14, 4)


# ---------------------------------------------------------------- hell

static func _hell_cone(k, cn: Array) -> void:
	var s: float = cn[4]
	var hn: SurfaceTool = k.st("horn")
	# bone spines along every hip (the hip rolls are bone too: adjust())
	var ts := [0.16, 0.4, 0.64] if s > 0.9 else [0.2, 0.5]
	var lo: float = float(cn[5]) + 0.1
	var t_lo := clampf((lo - _yk(cn)) / (float(cn[3]) - _yk(cn)), 0.0, 1.0)
	for i in 6:
		var kp := _hip(cn, i, 0.0)
		var L := (_apex(cn) - kp).normalized()
		var d := _dir(60.0 * i)
		var no := (d - L * d.dot(L)).normalized()
		for ti in ts.size():
			var t: float = t_lo + (1.0 - t_lo) * float(ts[ti])
			var p := _hip(cn, i, t)
			var ln := (0.5 if s > 0.9 else 0.36) * (1.0 - 0.25 * ti / ts.size())
			var dr := (no + L * 0.55).normalized()
			var rb := 0.085 if s > 0.9 else 0.065
			k.lathe(hn, [[0.0, -0.05, BONE], [rb, -0.05], [rb * 0.8, ln * 0.35, null, true], [0.0, ln, BONE_D]], 5, _f(p - no * 0.02), Callable(), _along(dr))
	# curling horns out of three faces, just over the battlements
	var yh: float = float(cn[5]) + 0.3 * s
	for j: int in ([0, 2, 4] if s > 0.9 else [0, 2]):
		var p := _face_pt(cn, j, yh)
		var n := _face_n(cn, j)
		_horn(k, p, n, _dir(30.0 + 60.0 * j).cross(Vector3.UP), 0.95 * s)
	# the spike finial: an iron collar sunk over the apex, an ember ring, a tall spike, two big horns sweeping out
	var at := _f(_apex(cn))
	var dep := 0.34 * s
	var cr := maxf(_rad(cn, float(cn[3]) - dep * 0.6), 0.1)
	var ir: SurfaceTool = k.st("iron")
	k.lathe(ir, [[0.0, -dep, IRON], [cr * 0.9, -dep], [cr * 1.08, -dep * 0.4, null, true], [0.13 * s, 0.1 * s], [0.09 * s, 0.26 * s, null, true],
		[0.05 * s, 0.3 * s], [0.07 * s, 0.6 * s, null, true], [0.0, 2.0 * s]], 8, at)
	k.torus(k.st("ember"), at + Vector3.UP * 0.2 * s, Vector3.UP, 0.12 * s, 0.035 * s, EMBER, 12, 4)
	k.blob(k.st("ember"), at + Vector3.UP * 0.72 * s, Vector3(0.1, 0.12, 0.1) * s, EMBER, 4, 8)
	for sd: float in [-1.0, 1.0]:
		var side := Vector3(sd, 0, 0)
		_horn(k, _apex(cn) + Vector3.UP * 0.06 * s + side * 0.08 * s, (side + Vector3.UP * 0.15).normalized(), Vector3.BACK, 1.05 * s)


# A horn out of a surface at root (raw space), growing along o, then curling up; a little sweep toward `side`.
# A tapering tube along a cubic curve, bone to a black tip, its root sunk well into the surface.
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


static func _hell_walls(k, look: int) -> void:
	var fz := GATE_Z
	var hn: SurfaceTool = k.st("horn")
	# two tusks out of the ground framing the gate, their tips curling in over the door
	for sd: float in [-1.0, 1.0]:
		var x0 := GATE_X + sd * 1.0
		var ctl := [Vector3(x0, -0.2, fz + 0.38), Vector3(x0 + sd * 0.12, 1.4, fz + 0.42), Vector3(x0 + sd * 0.02, 2.75, fz + 0.36),
			Vector3(GATE_X + sd * 0.34, 3.0, fz + 0.24)]
		var pts := []
		var radii := []
		var cols := []
		var N := 12
		for i in N + 1:
			var t := float(i) / N
			var u := 1.0 - t
			var lp: Vector3 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
			pts.append(_f(lp))
			radii.append(0.17 * pow(1.0 - t, 0.7) if i < N else 0.0)
			cols.append(BONE.lerp(BONE_D, smoothstep(0.5, 1.0, t)).darkened(0.08 * float(i % 2)))
		HH._tube(hn, pts, radii, cols, 8)
	# a horned skull keystone over the gate, a chain swagged over it from two eye bolts under the corbels
	_skull_key(k, _f(Vector3(GATE_X, 3.72, fz + 0.01)), Vector3.BACK, 2.3)
	_chain(k, Vector3(GATE_X - 1.0, 4.42, fz), Vector3(GATE_X + 1.0, 4.42, fz), 0.24, Vector3.BACK)


# A big horned skull keystone (the crooked crypt's relief skull, k = 1.4 * sc; the core's door skull, in its own bucket:
# the skull's smoothing groups need a SurfaceTool of their own), its horns curling out from the temples.
static func _skull_key(k, at: Vector3, out: Vector3, sc: float) -> void:
	var o := Vector3(out.x, 0, out.z).normalized()
	var side := o.cross(Vector3.UP).normalized()
	load("res://scripts/crooked_crypt.gd")._skull(k.st("own_skull"), at, o, 1.4 * sc, Color(0.84, 0.79, 0.68), 0)
	for s: float in [-1.0, 1.0]:
		HH._horn(k, at + side * s * 0.16 * sc + Vector3.UP * 0.14 * sc + o * 0.08 * sc, Basis(side * s, Vector3.UP, o), 0.42 * sc)


static func material(bucket: String) -> Material:
	return HH._mat("horn")


# A chain swagged from a to b (raw, on a wall facing `out`), sagging `sag`, from two iron eye bolts set in the wall.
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


# ---------------------------------------------------------------- the battlements

# gilt caps on every merlon and a gilt band round the parapet (heaven); bone fangs on the merlons of the keep and the
# turrets (hell: the copings themselves turn bone in adjust()).
static func _battlement(k, b: Array, hv: bool) -> void:
	var c: Vector2 = b[0]
	var ro: float = float(b[1]) + float(b[5]) / C30
	var ri: float = ro - 0.3 / C30
	var y: float = b[2]
	var wall: float = b[3]
	var merl: float = b[4]
	var per: int = b[6]
	var top := y + wall + merl + 0.07
	var oc := _hex(c, ro, 0.0)
	var ic := _hex(c, ri, 0.0)
	var segs := per * 2 - 1
	var tall: bool = float(b[1]) > 3.0 or absf(c.x) > 3.0
	if hv:
		_band(k, k.st("gilt"), c, ro * C30, y + 0.05, y + 0.15, 0.024, GOLD)
	for i in 6:
		var i1 := (i + 1) % 6
		for j in range(0, segs, 2):
			var t0 := float(j) / segs
			var t1 := float(j + 1) / segs
			var q := [(oc[i] as Vector3).lerp(oc[i1], t0), (oc[i] as Vector3).lerp(oc[i1], t1), (ic[i] as Vector3).lerp(ic[i1], t1), (ic[i] as Vector3).lerp(ic[i1], t0)]
			var mid: Vector3 = (q[0] + q[1] + q[2] + q[3]) * 0.25
			if hv:
				# (two sides' corner merlons meet: their caps stand at two heights, never in one plane)
				var h0 := top - 0.03
				var h1 := top + (0.03 if i % 2 == 0 else 0.045)
				_cap(k, k.st("gilt"), q.map(func(p: Vector3) -> Vector3: return mid + (p - mid) * 1.12), h0, h1, GOLD)
			elif tall:
				var hgt := 0.42 if float(b[1]) > 3.0 else 0.32
				k.lathe(k.st("horn"), [[0.0, -0.04, BONE], [0.1, -0.04], [0.085, hgt * 0.3, null, true], [0.0, hgt, BONE_D]], 5, _f(Vector3(mid.x, top, mid.z)))


# A flat-topped cap over a merlon's coping: the coping's outline grown, its foot sunk into the coping (no bottom face).
static func _cap(k, st: SurfaceTool, q: Array, y0: float, y1: float, col: Color) -> void:
	var n := q.size()
	var cm := Vector3.ZERO
	for p: Vector3 in q:
		cm += p
	cm /= n
	for i in n:
		var a: Vector3 = q[i]
		var b: Vector3 = q[(i + 1) % n]
		var out := ((a + b) * 0.5 - cm).normalized()
		k.quad(st, _f(Vector3(a.x, y0, a.z)), _f(Vector3(b.x, y0, b.z)), _f(Vector3(b.x, y1, b.z)), _f(Vector3(a.x, y1, a.z)), col, out)
	k.quad(st, _f(Vector3(q[0].x, y1, q[0].z)), _f(Vector3(q[1].x, y1, q[1].z)), _f(Vector3(q[2].x, y1, q[2].z)), _f(Vector3(q[3].x, y1, q[3].z)), col, Vector3.UP)


# A flat band round a hexagonal face (apothem `apo`), standing `proud` off it, from y0 to y1 (front, top and bottom).
static func _band(k, st: SurfaceTool, c: Vector2, apo: float, y0: float, y1: float, proud: float, col: Color) -> void:
	var ro := (apo + proud) / C30
	var rin := (apo - 0.02) / C30
	var o0 := _hex(c, ro, y0)
	var o1 := _hex(c, ro, y1)
	var i0 := _hex(c, rin, y0)
	var i1 := _hex(c, rin, y1)
	for i in 6:
		var j := (i + 1) % 6
		var d := _dir(30.0 + 60.0 * i)
		k.quad(st, _f(o0[i]), _f(o0[j]), _f(o1[j]), _f(o1[i]), col, d)
		k.quad(st, _f(o1[i]), _f(o1[j]), _f(i1[j]), _f(i1[i]), col, Vector3.UP)
		k.quad(st, _f(o0[i]), _f(o0[j]), _f(i0[j]), _f(i0[i]), col, Vector3.DOWN)


# refined_village_a.gd's banners: [the middle of the banner's top on its face (raw), face out]
static func _banners() -> Array:
	var out := []
	for b: Array in [[KEEP_C, 3.0, 0, 12.6], [KEEP_C, 3.0, 2, 12.6], [Vector2(-0.15, 4.55), 2.5, 0, 4.4], [Vector2(-0.15, 4.55), 2.5, 2, 4.4],
			[Vector2(-4.05, 1.65), 1.75, 2, 7.6], [Vector2(4.05, -2.75), 1.75, 0, 7.6]]:
		var c: Vector2 = b[0]
		var d := _dir(30.0 + 60.0 * int(b[2]))
		out.append([Vector3(c.x, float(b[3]) - 1.0, c.y) + d * (float(b[1]) * C30 + 0.05), d])
	return out


# ---------------------------------------------------------------- the built castle

# The plain castle's finials go (their rods, orbs and pennants: the new finials stand on the apexes); the hip rolls
# turn gilt (heaven) or bone (hell); the banners turn white or sky with a gilt device (heaven), oxblood or black with a
# bone one (hell); in hell the dressed stone (copings, string courses, plinths, sills) turns bone and the basalt is
# lifted a little.
static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var tops := []
	for cn: Array in _cones():
		tops.append(_apex(cn))
	var off_finial := func(c: Vector3) -> bool:
		for a: Vector3 in tops:
			if c.y > a.y - 0.3 and Vector2(c.x - a.x, c.z - a.z).length() < 0.75:
				return false
		return true
	var mis := root.find_children("*", "MeshInstance3D", true, false)
	for n in mis:
		var mi := n as MeshInstance3D
		if mi.mesh == null or not (mi.mesh is ArrayMesh):
			continue
		match String(mi.name):
			"Gold":
				mi.get_parent().remove_child(mi)
				mi.free()
			"Iron":
				mi.mesh = _remesh(mi.mesh, "iron", hv, look, off_finial, Callable())
			"Canvas":
				var th := 0.7 if hv else 0.25
				var field: Color = (WHITE if look == 0 else SKY) if hv else (Color(0.46, 0.06, 0.04) if look == 0 else Color(0.09, 0.07, 0.07))
				var dev: Color = GOLD if hv else BONE
				mi.mesh = _remesh(mi.mesh, "canvas", hv, look, off_finial, func(c: Color) -> Color:
					var lum := c.r * 0.3 + c.g * 0.59 + c.b * 0.11
					return Color(dev.r, dev.g, dev.b, c.a) if lum > th else Color(field.r, field.g, field.b, c.a))
			"Lead":
				var col := GOLD if hv else BONE
				mi.mesh = _remesh(mi.mesh, "lead", hv, look, Callable(), func(c: Color) -> Color: return Color(col.r, col.g, col.b, c.a))
				mi.material_override = HH._mat("gilt" if hv else "horn")
			"Slate":
				if not hv and look == 0:   # (charred cones: a dark oxblood, not black, so the bone hips and spines read)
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
