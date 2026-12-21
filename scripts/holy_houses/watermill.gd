# Heavenly / Hellish Watermill (base medieval/building_watermill_blue: refined_village_b.gd `_watermill_body`: a
# stone storey (x +-2.62, z -0.5..2.68, to 2.9) with a round-headed door on the right (+x) wall and small windows,
# two framed storeys over it (jettied at 4.95, wall plate 7.05), a stone stair up the front-left to a landing and the
# upper door, a slate roof (ridge along x at z 1.42, 9.2) with a dormer each side, finial posts at the gables; at the
# back an overshot wheel (axle along z at (0, 3.65), rims at z -2.95 / -1.02, buckets out to r 3.12) on a stone pier
# (z -3.708..-3.08); two sacks by the side door).
# Third pass (note #25, Dec 18), rebuilt from an empty file. The base model had no water: now each has its own.
#   heaven: the mill on the river of the water of life (Revelation 22). A little cloud at the head of a wooden flume
#     pours crystal water into it; the flume runs on a trestle over the wheel and the water falls onto the buckets,
#     runs off them below into a clear pool edged with white stone, white water lilies on it. It grinds the wheat of
#     heaven: golden sheaves by the side door, an open sack of white flour with a gilt cord, a mat on the step, a
#     brass lantern. Somebody loves it: blue shutters at the front windows, a window box of lilies on the stone sill,
#     a white rose climbing the stair and its newel post, pots of white flowers up the steps, lilies along the left
#     wall, small gilt finials on the gable posts, doves.
#   hell: the tar mill that grinds teeth ("weeping and gnashing of teeth"): its flume runs with black tar, leaking at
#     the head down the trestle and through a gap where a side board fell off; tar pours over the wheel (buckets
#     broken out of it, tar dripping off the rest) into a black pool with bubbles, its kerb broken, a fish's skeleton
#     on it. By the side door an open sack heaped with teeth, teeth spilt in the grass, the door chained and
#     padlocked. Neglect: windows boarded, shutters hanging off one hinge, soot over the windows, a hole burnt through
#     the roof, slates slipped and fallen, rubble, dead brambles, a cobweb in the wheel's arms, a sickly lantern,
#     ravens; the skull set in the pier's back like a keystone.
# The fit is identity: everything is placed in the builder's coordinates. The shared parts are the mills' kit in
# lumbermill.gd.
extends RefCounted

const CW = preload("res://scripts/cobweb.gd")
const HH = preload("res://scripts/holy_houses.gd")
const LM = preload("res://scripts/holy_houses/lumbermill.gd")
const WM = preload("res://scripts/holy_houses/windmill.gd")
const CC = preload("res://scripts/crooked_crypt.gd")

const GOLD := Color(0.96, 0.8, 0.42)
const WC := Vector3(0, 3.65, 0)        # the wheel's middle (x, y)
const WR := 3.12                       # to its buckets' outer edge
const WZ0 := -2.95                     # its rims (z)
const WZ1 := -1.02
const ZC := -1.985                     # the wheel's (and the flume's) middle in z
const FX0 := 0.35                      # the flume: its open end over the wheel ...
const FX1 := 3.42                      # ... its head over the trestle
const FY := 6.95                       # its floor's underside
const TX := 3.3                        # the trestle's legs (x)
const PZ0 := -3.708                    # the pier
const PZ1 := -3.08
const BROKEN := [2, 7, 13, 18, 24, 29, 35]   # hell: buckets gone (of 40, from +x anticlockwise)


static func F(p: Vector3) -> Vector3:
	return p


static func material(bucket: String) -> Material:
	return LM.mat(bucket)


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5161 + (0 if hv else 70) + look * 13
	var C := LM.pal(hv, look)
	_flume(k, hv, C, rng)
	_pool(k, hv, C, rng)
	_backing(k, hv)
	if hv:
		_heaven(k, C, rng)
	else:
		_hell(k, C, rng, look)


# (Dec 20, Ted saw a see-through slit on the Hellish mill.) The base's framed storeys (refined_village_b.gd `_framed`)
# leave ~1 cm gaps beside the window and door posts (the casement and the door are narrower than their openings, and
# a side panel under 2 cm isn't drawn), in both looks: where one lined up with an opening across the mill, sky showed
# through. A dark sheet 1 cm inside the posts behind each framed wall (2.9..7.05): a gap shows shade now. Closed cards
# (backs on the same corners), meeting at the corners.
static func _backing(k, hv: bool) -> void:
	var p: SurfaceTool = k.st("paint")
	var col := Color(0.09, 0.075, 0.06) if hv else Color(0.035, 0.03, 0.028)
	var i := 0.15
	var xa := -2.62 + i
	var xb := 2.62 - i
	var za := -0.5 + i
	var zb := 2.68 - i
	for w: Array in [[Vector3(xa, 0, zb), Vector3(xb, 0, zb), Vector3.BACK], [Vector3(xb, 0, za), Vector3(xa, 0, za), Vector3.FORWARD],
			[Vector3(xb, 0, zb), Vector3(xb, 0, za), Vector3.RIGHT], [Vector3(xa, 0, za), Vector3(xa, 0, zb), Vector3.LEFT]]:
		var a: Vector3 = w[0]
		var b: Vector3 = w[1]
		for n: Vector3 in [w[2], -w[2]]:
			k.grp(p)
			k.quad(p, a + Vector3.UP * 2.9, b + Vector3.UP * 2.9, b + Vector3.UP * 7.05, a + Vector3.UP * 7.05, col, n)


# Hell: buckets knocked out of the wheel.
static var _adj := {}
static func adjust(root: Node3D, hv: bool, look: int) -> void:
	if hv:
		return
	for mi in root.find_children("m_lumber", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		if not (m.mesh is ArrayMesh):
			continue
		var key := "%d" % m.mesh.get_instance_id()
		if not _adj.has(key):
			_adj[key] = LM.recut(m.mesh, func(p: Vector3) -> bool: return _gone(p))
		m.mesh = _adj[key]


static func _gone(p: Vector3) -> bool:
	if p.z < WZ0 + 0.04 or p.z > WZ1 - 0.04:
		return false
	var d := Vector2(p.x - WC.x, p.y - WC.y)
	var r := d.length()
	if r < 2.795 or r > 3.2:
		return false
	var a := fposmod(d.angle(), TAU)
	for i: int in BROKEN:
		if absf(angle_difference(a, TAU * i / 40.0)) < 0.075:
			return true
	return false


# ================================================================ both: the flume, the pool

# The flume (launder): a wooden trough on a trestle at +x, struts back to the mill's wall, running over the wheel's
# top; water (heaven) or tar (hell) in it and pouring off its open end onto the buckets.
static func _flume(k, hv: bool, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var ob: SurfaceTool = k.st("own_oak_holy" if hv else "own_oak_hell")
	var wood: Color = Color(0.62, 0.48, 0.34) if hv else C["board"].darkened(0.3)
	var L := FX1 - FX0
	var xm := (FX0 + FX1) * 0.5
	# the trough: a floor, two sides (hell: a length of the near side gone), a closed head
	k.board(ob, Vector3(xm, FY + 0.025, ZC), Vector3(L, 0.05, 0.76), wood, Basis(), 0.006)
	for sz: float in [-1.0, 1.0]:
		var z := ZC + sz * 0.355
		if not hv and sz > 0.0:
			for e: Array in [[FX0, 1.2], [1.95, FX1]]:
				k.board(ob, Vector3((float(e[0]) + float(e[1])) * 0.5, FY + 0.175, z), Vector3(float(e[1]) - float(e[0]), 0.25, 0.05), wood.darkened(0.05), Basis(), 0.006)
		else:
			k.board(ob, Vector3(xm, FY + 0.175, z), Vector3(L, 0.25, 0.05), wood.darkened(0.05), Basis(), 0.006)
	k.board(ob, Vector3(FX1 - 0.025, FY + 0.175, ZC), Vector3(0.05, 0.25, 0.66), wood.darkened(0.08), Basis(), 0.006)
	for x: float in [0.9, 1.6, 2.3, 3.0]:   # (cleats round it)
		k.board(ob, Vector3(x, FY - 0.02, ZC), Vector3(0.08, 0.04, 0.84), wood.darkened(0.12), Basis(), 0.004)
		for sz: float in [-1.0, 1.0]:
			if not hv and sz > 0.0 and x > 1.15 and x < 2.0:
				continue
			k.board(ob, Vector3(x, FY + 0.13, ZC + sz * 0.4), Vector3(0.08, 0.3, 0.04), wood.darkened(0.12), Basis(), 0.004)
	# the trestle: two legs, a cap beam under the trough, a cross brace, knee braces out under it
	for sz: float in [-1.0, 1.0]:
		k.board(ob, Vector3(TX, (FY - 0.04) * 0.5, ZC + sz * 0.42), Vector3(0.12, FY - 0.04, 0.12), wood.darkened(0.1), Basis(), 0.008)
		var a := Vector3(TX - 0.06, 6.15, ZC + sz * 0.3)
		var b := Vector3(2.5, FY - 0.04, ZC + sz * 0.3)
		_beam(k, ob, a, b, Vector3.BACK, 0.09, 0.09, wood.darkened(0.15))
	k.board(ob, Vector3(TX, FY - 0.09, ZC), Vector3(0.14, 0.1, 1.04), wood.darkened(0.05), Basis(), 0.006)
	_beam(k, ob, Vector3(TX + 0.1, 0.5, ZC - 0.36), Vector3(TX + 0.1, 6.6, ZC + 0.36), Vector3.RIGHT, 0.07, 0.07, wood.darkened(0.18))
	k.board(ob, Vector3(TX, 1.2, ZC), Vector3(0.07, 0.1, 0.72), wood.darkened(0.15), Basis(), 0.005)
	# iron struts from its end back to the mill's wall
	var ir: SurfaceTool = k.st("gilt" if hv else "iron")
	for sz: float in [-1.0, 1.0]:
		LM.bar(k, ir, Vector3(0.6, FY - 0.012, ZC + sz * 0.3), Vector3(0.6, 6.78, -0.53), 0.018, C["metal"], 6)
		k.cbox(ir, Vector3(0.6, 6.78, -0.533), Vector3(0.09, 0.12, 0.012), 0.003, C["metal"])
	# the water or tar in it, and pouring off its end onto the wheel
	var st: SurfaceTool = k.st("own_water" if hv else "own_tar")
	var col := Color(0.72, 0.9, 1.0, 0.55) if hv else Color(0.03, 0.025, 0.02)
	var ys := FY + (0.14 if hv else 0.12)
	k.quad(st, Vector3(FX0, ys, ZC - 0.33), Vector3(FX1 - 0.05, ys, ZC - 0.33), Vector3(FX1 - 0.05, ys, ZC + 0.33), Vector3(FX0, ys, ZC + 0.33), col, Vector3.UP)
	var prev := []
	for i in 7:
		var t := float(i) / 6.0
		var x := FX0 - 0.95 * t
		var y := ys - 0.06 * t - (ys - 6.79) * t * t
		var w := 0.3 - 0.04 * t
		var row := [Vector3(x, y, ZC - w), Vector3(x, y, ZC + w)]
		if i > 0:
			k.quad(st, prev[0], prev[1], row[1], row[0], col, Vector3(0.3, 1, 0))
		prev = row
	# off the buckets at the bottom left, falling into the pool
	var a0 := deg_to_rad(212.0)
	var top := WC + Vector3(cos(a0), sin(a0), 0) * (WR - 0.05)
	var prev2 := []
	for i in 6:
		var t := float(i) / 5.0
		var p := top + Vector3(-0.12 * t, -(top.y - 0.08) * t, 0)
		var w := 0.26 + 0.06 * t
		var row := [p + Vector3(0, 0, ZC - 0.15 - w), p + Vector3(0, 0, ZC - 0.15 + w)]
		if i > 0:
			k.quad(st, prev2[0], prev2[1], row[1], row[0], col, Vector3(-1, 0, 0))
		prev2 = row


static func _beam(k, st: SurfaceTool, a: Vector3, b: Vector3, wdir: Vector3, wid: float, dep: float, col: Color) -> void:
	var d := b - a
	var L := d.length()
	d /= L
	var y := (wdir - d * wdir.dot(d)).normalized()
	k.board(st, (a + b) * 0.5, Vector3(L, wid, dep), col, Basis(d, y, d.cross(y)), 0.005)


# The pool under the wheel (the tailrace): a bed, the water (heaven) or tar (hell) on it, a kerb of stones round it.
static func _pool(k, hv: bool, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var x0 := -2.9
	var x1 := 2.9
	var z0 := -3.06
	var z1 := -0.94
	k.quad(k.st("paint"), Vector3(x0, 0.012, z0), Vector3(x1, 0.012, z0), Vector3(x1, 0.012, z1), Vector3(x0, 0.012, z1), Color(0.16, 0.32, 0.38) if hv else Color(0.02, 0.02, 0.02), Vector3.UP)
	var st: SurfaceTool = k.st("own_water" if hv else "own_tar")
	var col := Color(0.62, 0.86, 0.96, 0.6) if hv else Color(0.03, 0.025, 0.02)
	k.quad(st, Vector3(x0, 0.07, z0), Vector3(x1, 0.07, z0), Vector3(x1, 0.07, z1), Vector3(x0, 0.07, z1), col, Vector3.UP)
	var ks: SurfaceTool = k.st("own_stone_holy" if hv else "own_stone_hell")
	var sc: Color = Color(0.93, 0.91, 0.87, 0.2) if hv else C["stone"]
	var runs := [[Vector3(x0 - 0.07, 0, z1 + 0.07), Vector3(x1 + 0.07, 0, z1 + 0.07)], [Vector3(x1 + 0.07, 0, z1 + 0.07), Vector3(x1 + 0.07, 0, z0 - 0.07)],
		[Vector3(x0 - 0.07, 0, z0 - 0.07), Vector3(x0 - 0.07, 0, z1 + 0.07)], [Vector3(1.16, 0, z0 - 0.07), Vector3(x1 + 0.07, 0, z0 - 0.07)],
		[Vector3(x0 - 0.07, 0, z0 - 0.07), Vector3(-1.16, 0, z0 - 0.07)]]
	var n := 0
	for r: Array in runs:
		var a: Vector3 = r[0]
		var b: Vector3 = r[1]
		var cnt := maxi(1, int(round(a.distance_to(b) / 0.55)))
		var d := (b - a).normalized()
		for i in cnt:
			n += 1
			var c := a.lerp(b, (i + 0.5) / cnt)
			var ln := a.distance_to(b) / cnt - 0.02
			var bas := Basis(d, Vector3.UP, d.cross(Vector3.UP))
			if not hv and n % 5 == 2:
				# a stone knocked out, lying askew in the grass
				var inward := bas.z * -signf(bas.z.dot(c - Vector3(0, 0, -2.0)))
				k.cbox(ks, c + inward * 0.3 + Vector3.UP * 0.035, Vector3(ln * 0.9, 0.12, 0.14), 0.02, sc, bas * Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.25))
				continue
			k.cbox(ks, c + Vector3.UP * 0.065, Vector3(ln, 0.13, 0.14), 0.02, sc.darkened(rng.randf() * (0.08 if hv else 0.15)), bas)


# ================================================================ heaven

static func _heaven(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	# the cloud at the flume's head, pouring
	var cs: SurfaceTool = k.st("own_cloud")
	var cc := Vector3(FX1 - 0.15, 7.95, ZC)
	for e: Array in [[Vector3(0, 0, 0), Vector3(0.36, 0.22, 0.42)], [Vector3(0.22, 0.08, 0.18), Vector3(0.24, 0.18, 0.24)], [Vector3(-0.2, 0.06, -0.2), Vector3(0.26, 0.17, 0.24)], [Vector3(0.05, 0.16, -0.05), Vector3(0.22, 0.17, 0.22)]]:
		k.blob(cs, cc + (e[0] as Vector3), e[1], Color(1, 1, 1), 6, 12, 0.12)
	var ws: SurfaceTool = k.st("own_water")
	var wcol := Color(0.75, 0.92, 1.0, 0.55)
	k.quad(ws, cc + Vector3(-0.12, -0.12, -0.1), cc + Vector3(-0.12, -0.12, 0.1), Vector3(cc.x - 0.16, FY + 0.15, ZC + 0.12), Vector3(cc.x - 0.16, FY + 0.15, ZC - 0.12), wcol, Vector3.LEFT)
	# splashes where the water lands on the buckets
	for i in 7:
		k.blob(p, Vector3(-0.62 + rng.randf_range(-0.1, 0.1), 6.82 + rng.randf_range(0.0, 0.08), ZC + rng.randf_range(-0.3, 0.3)), Vector3.ONE * rng.randf_range(0.018, 0.03), Color(0.92, 0.97, 1.0), 3, 6)
	# water lilies on the pool: pads, white flowers
	for e: Array in [[Vector3(-2.35, 0, -2.75), true], [Vector3(-2.05, 0, -2.55), false], [Vector3(-2.6, 0, -1.25), true], [Vector3(2.2, 0, -2.8), true], [Vector3(2.5, 0, -2.5), false], [Vector3(1.55, 0, -1.2), true], [Vector3(2.45, 0, -1.3), false], [Vector3(-1.4, 0, -2.85), false]]:
		var c: Vector3 = e[0]
		var r := rng.randf_range(0.12, 0.17)
		var notch := rng.randf() * TAU
		_pad(k, c + Vector3.UP * 0.074, r, notch, C)
		if e[1]:
			_water_lily(k, c + Vector3(rng.randf_range(-0.04, 0.04), 0.082, rng.randf_range(-0.04, 0.04)), C, rng)
	# the side door: a brass lantern, a mat, golden sheaves, an open sack of flour with a gilt cord
	LM.lantern(k, Transform3D(Basis(Vector3.FORWARD, Vector3.UP, Vector3.RIGHT), Vector3(2.62 + 0.016, 2.0, 0.42)), true, C)
	k.cbox(p, Vector3(2.84, 0.008, 1.08), Vector3(0.34, 0.012, 0.8), 0.004, Color(0.56, 0.42, 0.26))
	for z: float in [0.12, 0.42]:
		_sheaf(k, Vector3(2.9, 0, z), C, rng)
	WM.sack(k, Vector3(3.0, 0, 2.85), 0.24, 0.5, Color(0.86, 0.8, 0.66), Color(0.99, 0.98, 0.95), rng, 0.5)
	k.torus(k.st("gilt"), Vector3(3.0, 0.5 * 0.85, 2.85), Vector3.UP, 0.24 * 0.95 * 1.065 + 0.012, 0.009, GOLD, 18, 4)
	# shutters at the front's four upper windows; a window box of lilies on the stone sill below
	for t: int in [0, 1]:
		for xc: float in [-0.655, 0.655]:
			var o := _fwin(xc, t)
			for side: float in [-1.0, 1.0]:
				LM.shutter(k, _shutter_T(o, side), 0.24, o["head"] - o["sill"], C, true)
	var T := Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK), Vector3(0.98, 1.095, 2.7))
	LM.planter(k, T, 0.6, C, true, rng)
	# a white rose up the stair's face and round its newel post; pots of white flowers up the steps
	var path := []
	for i in 10:
		var t := float(i) / 9.0
		path.append(Vector3(-2.05 - 0.4 * t + 0.08 * sin(t * 9.0), 0.02 + t * 2.84, 3.72))
	path.append(Vector3(-2.44, 2.96, 3.69))
	for i in 9:
		var t := float(i) / 8.0
		var a := PI * 0.25 + t * TAU * 1.2
		path.append(Vector3(-2.5 + cos(a) * 0.085, 3.0 + t * 0.75, 3.6 + sin(a) * 0.085))
	LM.cane(k, path, rng, Vector3.BACK, true, C, 0.65)
	for i: int in [1, 3, 6]:
		_pot(k, Vector3(-1.25 + 0.3 * i + 0.16, 2.9 - 0.29 * (i + 1) + 0.012, 3.3), C, rng)
	# lilies along the left wall; small gilt finials on the gable posts; doves
	LM.lily_bed(k, Vector3(-2.86, 0, 1.05), Vector3(0.06, 0, 0.75), Vector3.LEFT, 5, C, rng)
	for sx: float in [-1.0, 1.0]:
		k.lathe(k.st("gilt"), [[0.0, 0.0, GOLD], [0.06, 0.0], [0.07, 0.03, null, true], [0.035, 0.09], [0.03, 0.16], [0.055, 0.21, null, true], [0.0, 0.28]], 14, Vector3(sx * 2.98, 9.36, 1.42))
	LM.bird(k, Vector3(-1.6, 9.295, 1.42), Vector3(0.6, 0, 0.8), 1.2, false, C)
	LM.bird(k, Vector3(1.8, 9.295, 1.42), Vector3(-0.7, 0, 0.7), 1.2, false, C)
	LM.bird(k, Vector3(2.05, FY + 0.304, ZC + 0.355), Vector3(-0.6, 0, 0.8), 1.15, false, C)


# The front's upper windows (from _framed): xc the bay's middle, t the storey.
static func _fwin(xc: float, t: int) -> Dictionary:
	var ya := 2.9 if t == 0 else 4.95
	var hh := 2.05 if t == 0 else 2.1
	return {"c": Vector3(xc, ya, 2.68), "u": Vector3.RIGHT, "out": Vector3.BACK, "ww": 0.51, "sill": ya + 0.95, "head": ya + minf(1.95, hh - 0.5)}


static func _shutter_T(o: Dictionary, side: float) -> Transform3D:
	var u: Vector3 = o["u"]
	var c: Vector3 = o["c"]
	var hinge: Vector3 = Vector3(c.x, o["sill"], c.z) + u * side * (o["ww"] * 0.5 + 0.13) + (o["out"] as Vector3) * 0.03
	return Transform3D(Basis(u * side, Vector3.UP, o["out"]), hinge)


# A lily pad: a flat green disc with its notch.
static func _pad(k, c: Vector3, r: float, notch: float, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("paint")
	var n := 12
	var g: Color = C["leaf"].darkened(0.05)
	# (Dec 20: a closed card: the underside on the same corners, each side its own smoothing group)
	for sd: float in [1.0, -1.0]:
		k.grp(st)
		for i in n:
			var a0 := notch + 0.35 + (TAU - 0.35) * i / n
			var a1 := notch + 0.35 + (TAU - 0.35) * (i + 1) / n
			k.tri(st, c + Vector3.UP * 0.002, c + Vector3(cos(a0) * r, 0, sin(a0) * r), c + Vector3(cos(a1) * r, 0, sin(a1) * r), g.lightened(0.05 * (i % 2)), Vector3.UP * sd)


# A white water lily: two rings of pointed petals, a golden heart.
static func _water_lily(k, c: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var lobes := func(a: float) -> float: return absf(cos(a * 4.0))
	k.lathe(st, [[0.075, 0.03, Color(0.99, 0.99, 0.97), false, 0.45], [0.04, 0.005], [0.0, 0.0]], 16, c, lobes)
	k.lathe(st, [[0.05, 0.05, Color(0.99, 0.98, 0.95), false, 0.4], [0.03, 0.02], [0.0, 0.01]], 16, c, func(a: float) -> float: return absf(cos(a * 4.0 + PI / 8.0)))
	k.blob(st, c + Vector3.UP * 0.03, Vector3(0.016, 0.012, 0.016), Color(0.95, 0.75, 0.25), 3, 6)


# A sheaf of wheat standing on its butts: a bundle of straw, tied at its waist, the ears fanned out at its head.
static func _sheaf(k, c: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var straw := Color(0.9, 0.74, 0.36)
	var wave := func(a: float) -> float: return sin(a * 11.0) * 0.5 + sin(a * 7.0) * 0.5
	k.lathe(st, [[0.0, 0.0, straw.darkened(0.15)], [0.13, 0.0], [0.11, 0.18, straw, false, 0.06], [0.075, 0.5, null, false, 0.05], [0.09, 0.7, null, false, 0.06], [0.13, 0.84, null, false, 0.08], [0.0, 0.88]], 14, c, wave)
	k.torus(st, c + Vector3.UP * 0.5, Vector3.UP, 0.08, 0.014, straw.darkened(0.25), 14, 4)
	var ear := Color(0.93, 0.76, 0.34)
	for i in 16:
		var a := TAU * i / 16.0 + rng.randf_range(-0.15, 0.15)
		var d := Vector3(cos(a), 0, sin(a))
		var tilt := rng.randf_range(0.25, 0.6)
		var dir := (Vector3.UP + d * tilt).normalized()
		var base := c + Vector3.UP * 0.8 + d * 0.07
		LM.bar(k, st, base, base + dir * 0.12, 0.005, straw, 3)
		k.blob(st, base + dir * 0.18, Vector3(0.022, 0.06, 0.022) * Vector3(1, 1, 1), ear.darkened(rng.randf() * 0.12), 3, 6, 0.2)


# A small pot of white flowers on a step.
static func _pot(k, c: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	k.lathe(k.st("own_stone_holy"), [[0.0, 0.0, Color(0.92, 0.9, 0.86, 0.2)], [0.08, 0.0], [0.1, 0.17, null, true], [0.12, 0.2, null, true], [0.12, 0.22], [0.1, 0.22, null, true], [0.097, 0.195], [0.0, 0.195]], 14, c)
	k.lathe(k.st("soil"), [[0.0, 0.0, C["soil"]], [0.101, 0.0], [0.0, 0.03]], 12, c + Vector3.UP * 0.2)   # (Dec 20: closed underneath)
	for i in 5:
		var a := TAU * i / 5.0 + rng.randf()
		var d := Vector3(cos(a), 0, sin(a))
		var root := c + Vector3.UP * 0.215 + d * 0.03
		var tip := root + (Vector3.UP + d * 0.5).normalized() * rng.randf_range(0.1, 0.17)
		LM.bar(k, k.st("paint"), root, tip, 0.004, C["leaf"], 3)
		LM.leaf(k, k.st("paint"), root, (d + Vector3.UP * 0.6).normalized(), d.cross(Vector3.UP).cross(d).normalized(), 0.07, 0.03, C["leaf2"])
		LM.bloom(k, tip, d, 0.03, C)


# ================================================================ hell

static func _hell(k, C: Dictionary, rng: RandomNumberGenerator, look: int) -> void:
	var tar: SurfaceTool = k.st("own_tar")
	var tc := Color(0.03, 0.025, 0.02)
	var ir: SurfaceTool = k.st("iron")
	# (no tar leaking down the trestle or dripping off the trough and buckets: Ted, Dec 19; it only pours over the wheel)
	for i in 30:   # (those drips: its random numbers are still drawn, so nothing else moves)
		rng.randf()
	# bubbles on the pool
	for i in 9:
		var c := Vector3(rng.randf_range(-2.7, 2.7), 0.07, rng.randf_range(-2.9, -1.1))
		var r := rng.randf_range(0.03, 0.07)
		k.blob(tar, c, Vector3(r, r * 0.7, r), tc, 4, 8)
	for i in 30:   # (the drips off the buckets: its random numbers are still drawn, so nothing else moves)
		rng.randf()
	# a fish's skeleton on the kerb
	_fish_bones(k, Vector3(-1.0, 0.14, -0.87), C)
	# the side door chained and padlocked; teeth: an open sack of them, more spilt in the grass
	var a := Vector3(2.67, 1.15, 0.46)
	var b := Vector3(2.67, 1.15, 1.7)
	for q: Vector3 in [a, b]:
		k.torus(ir, q + Vector3(-0.045, 0, 0), Vector3.FORWARD, 0.03, 0.008, C["metal"], 10, 4)
	var pts := []
	for i in 13:
		var t := i / 12.0
		pts.append(a.lerp(b, t) + Vector3.DOWN * 0.18 * 4.0 * t * (1.0 - t) + Vector3(0.0, 0, 0))
	LM.chain(k, pts, 0.042, C["metal"])
	var lp: Vector3 = pts[6] + Vector3(0.02, -0.07, 0)
	k.cbox(ir, lp, Vector3(0.045, 0.1, 0.09), 0.01, C["metal"].lightened(0.05))
	LM.lantern(k, Transform3D(Basis(Vector3.FORWARD, Vector3.UP, Vector3.RIGHT), Vector3(2.62 + 0.016, 2.0, 0.42)), false, C)
	var sc := Vector3(3.0, 0, 2.85)
	WM.sack(k, sc, 0.24, 0.5, Color(0.36, 0.3, 0.24), C["ash"], rng, 0.0)
	var top := sc.y + 0.5 * 0.94
	for i in 26:
		var ang := rng.randf() * TAU
		var rr := sqrt(rng.randf()) * 0.19
		var y := top + 0.24 * 0.42 * sqrt(maxf(0.0, 1.0 - pow(rr / (0.24 * 0.92), 2.0)))
		_tooth(k, sc + Vector3(cos(ang) * rr, y - sc.y + 0.008, sin(ang) * rr), C, rng)
	for i in 22:
		var ang := rng.randf_range(-0.6, 1.4)
		var rr := rng.randf_range(0.48, 0.85)
		_tooth(k, sc + Vector3(cos(ang) * rr * -0.6, 0.012, sin(ang) * rr * 0.8 + 0.1), C, rng)
	# windows: the stone one boarded, one upper boarded, the rest's shutters hanging off; soot up from them
	LM.boarded(k, Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK), Vector3(0.98, 1.12, 2.7)), 0.72, 0.66, C, rng)
	var ob := _fwin(0.655, 0)
	LM.boarded(k, Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK), Vector3(0.655, ob["sill"], 2.68 + 0.024)), 0.77, ob["head"] - ob["sill"], C, rng)
	for e: Array in [[-0.655, 0, 1.0, -0.32], [-0.655, 1, -1.0, -0.3], [0.655, 1, 1.0, -0.28]]:
		var o := _fwin(e[0], e[1])
		var h: float = o["head"] - o["sill"]
		var T := _shutter_T(o, e[2]) * Transform3D(Basis(), Vector3(0, h, 0)) * Transform3D(Basis(Vector3.BACK, e[3]), Vector3.ZERO) * Transform3D(Basis(), Vector3(0, -h, 0))
		LM.shutter(k, T, 0.24, h, C, false)
	for e: Array in [[-0.655, 0, 0.3], [0.655, 0, 0.3], [-0.655, 1, 0.42], [0.655, 1, 0.42]]:
		var o := _fwin(e[0], e[1])
		LM.soot(k, Vector3(e[0], o["head"] + 0.05, 2.68 + 0.034), Vector3.RIGHT, Vector3.BACK, 0.6, e[2], rng)
	LM.soot(k, Vector3(0.98, 1.85, 2.71), Vector3.RIGHT, Vector3.BACK, 0.55, 0.6, rng)
	# the roof: a hole burnt through the front slope, slates slipped; slates and rubble below; brambles
	_roof_hole(k, C, rng)
	for e: Array in [[-2.4, 0.6, 0.3], [2.0, 1.4, -0.2], [1.5, 0.5, 0.5], [-1.6, 2.2, -0.4], [2.5, 2.4, 0.1]]:
		LM.slate(k, _roof_pt(e[0], e[1], 0.016), _roof_basis(e[2]), C["slate"].darkened(rng.randf_range(0.15, 0.35)), 0.8)
	LM.scatter_slates(k, Vector3(-0.4, 0, 3.95), Vector2(0.5, 0.15), 5, C, rng)
	LM.scatter_slates(k, Vector3(-2.9, 0, -0.1), Vector2(0.12, 0.4), 3, C, rng)
	LM.rubble(k, Vector3(2.3, 0, 3.45), 0.22, C, rng, 8)
	LM.rubble(k, Vector3(-3.0, 0, 2.2), 0.2, C, rng, 7)
	LM.bramble(k, Vector3(-2.85, 0, 3.45), Vector3(-1, 0, 0.6), 4, C, rng)
	LM.bramble(k, Vector3(3.0, 0, -0.35), Vector3(1, 0, 0.3), 4, C, rng)
	# a cobweb between two of the wheel's arms, one under the trestle's cap
	var a1 := 0.2 + TAU * 4.0 / 8.0
	var a2 := 0.2 + TAU * 5.0 / 8.0
	LM.web(k, WC + Vector3(cos((a1 + a2) * 0.5), sin((a1 + a2) * 0.5), 0) * (0.08 / sin((a2 - a1) * 0.5)) + Vector3(0, 0, WZ0 - 0.03), Vector3(cos(a1), sin(a1), 0), Vector3(cos(a2), sin(a2), 0), 1.2, rng)
	LM.web(k, Vector3(TX, FY - 0.15, ZC + 0.35), Vector3.DOWN, Vector3.FORWARD, 0.4, rng)
	# the skull set in the pier's back; ravens on the ridge, the flume, the stair's newel post
	CC._skull(k.st("own_skull"), Vector3(0, 2.95, PZ0), Vector3.FORWARD, 1.1, C["bone"], 1)
	LM.bird(k, Vector3(-1.6, 9.295, 1.42), Vector3(0.6, 0, 0.8), 1.3, true, C)
	LM.bird(k, Vector3(2.15, FY + 0.304, ZC - 0.355), Vector3(-0.7, 0, -0.6), 1.3, true, C)
	LM.bird(k, Vector3(-2.5, 3.862, 3.6), Vector3(0.5, 0, 0.9), 1.25, true, C)


# A tooth: a white crown, its roots.
static func _tooth(k, c: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var col := Color(0.93, 0.9, 0.8).darkened(rng.randf() * 0.15)
	var B := Basis(Vector3(rng.randf_range(-1, 1), rng.randf_range(0.2, 1), rng.randf_range(-1, 1)).normalized().cross(Vector3.RIGHT).normalized(), rng.randf() * TAU)
	var up := B * Vector3.UP
	k.blob(st, c, Vector3(0.022, 0.018, 0.02), col, 3, 6, 0.25)
	for s: float in [-1.0, 1.0]:
		var root := c - up * 0.012 + (B * Vector3.RIGHT) * s * 0.009
		k.lathe(st, [[0.007, 0.0, col.darkened(0.08)], [0.0, 0.026]], 4, root, Callable(), LM.axis(-up))


# A fish's skeleton lying on its side (along x): its skull, spine, ribs, tail.
static func _fish_bones(k, c: Vector3, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("paint")
	var bone: Color = C["bone"].lightened(0.1)
	LM.bar(k, st, c + Vector3(-0.14, 0, 0), c + Vector3(0.13, 0, 0), 0.006, bone, 4)
	k.blob(st, c + Vector3(-0.17, 0.01, 0), Vector3(0.045, 0.03, 0.025), bone, 4, 8, 0.2)
	k.blob(st, c + Vector3(-0.18, 0.018, 0.02), Vector3(0.008, 0.008, 0.006), Color(0.05, 0.04, 0.04), 3, 5)
	for i in 7:
		var x := -0.1 + i * 0.03
		var h := 0.05 * (1.0 - absf(i - 2.5) / 5.0)
		for s: float in [-1.0, 1.0]:
			LM.bar(k, st, c + Vector3(x, 0, 0), c + Vector3(x + 0.02, 0.004, s * h), 0.003, bone, 3)
	k.tri(st, c + Vector3(0.13, 0.002, 0), c + Vector3(0.19, 0.004, 0.045), c + Vector3(0.19, 0.004, -0.045), bone, Vector3.UP)


# The front slope of the roof: x along the ridge, d up it from the eave, h off the slates.
static func _roof_pt(x: float, d: float, h: float) -> Vector3:
	var up := Vector3(0, 2.0, -2.24).normalized()
	var n := Vector3(0, 2.24, 2.0).normalized()
	return Vector3(x, 7.2, 3.66) + up * d + n * (h + 0.03)


static func _roof_basis(ang: float) -> Basis:
	var up := Vector3(0, 2.0, -2.24).normalized()
	var n := Vector3(0, 2.24, 2.0).normalized()
	return Basis(Vector3.RIGHT.rotated(n, ang), n, up.rotated(n, ang))


static func _roof_hole(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var x0 := -2.0
	var d0 := 1.5
	var n := 11
	var rim := []
	for i in n:
		var a := TAU * i / n
		rim.append(Vector2(sin(a) * 0.55, cos(a) * 0.4) * rng.randf_range(0.72, 1.0))
	var nrm := Vector3(0, 2.24, 2.0).normalized()
	var P := func(v: Vector2, h: float) -> Vector3: return _roof_pt(x0 + v.x, d0 + v.y, h)
	var c: Vector3 = P.call(Vector2.ZERO, 0.004)
	k.grp(st)
	for i in n:
		var p: Vector2 = rim[i]
		var q: Vector2 = rim[(i + 1) % n]
		k.tri(st, c, P.call(p * 0.55, 0.004), P.call(q * 0.55, 0.004), Color(0.03, 0.02, 0.02), nrm)
		k.quad(st, P.call(p * 0.55, 0.004), P.call(p, 0.004), P.call(q, 0.004), P.call(q * 0.55, 0.004), Color(0.08, 0.055, 0.045), nrm)
	# (Dec 20: its back, a shallow cone on the same rim (its point 4 mm under) facing the slates, its own smoothing group: closed)
	k.grp(st)
	for i in n:
		k.tri(st, P.call(Vector2.ZERO, 0.0), P.call(rim[i], 0.004), P.call(rim[(i + 1) % n], 0.004), Color(0.03, 0.02, 0.02), -nrm)
	for dd: float in [-0.12, 0.11]:
		k.board(k.st("own_oak_hell"), P.call(Vector2(rng.randf_range(-0.03, 0.03), dd), 0.018), Vector3(0.75, 0.045, 0.022), Color(0.28, 0.2, 0.15), _roof_basis(rng.randf_range(-0.05, 0.05)) * Basis(Vector3.RIGHT, -PI * 0.5), 0.004)
	for i in 8:
		var a := TAU * i / 8.0 + rng.randf_range(-0.15, 0.15)
		var p := Vector2(sin(a) * 0.55, cos(a) * 0.4) * rng.randf_range(0.92, 1.08)
		LM.slate(k, P.call(p, 0.012 + 0.003 * (i % 3)), _roof_basis(rng.randf_range(-0.6, 0.6)), C["slate"].darkened(rng.randf_range(0.1, 0.35)), 0.7)
