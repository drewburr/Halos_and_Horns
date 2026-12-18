# Heavenly / Hellish Lumber mill (holy_houses.gd calls build(); see its header for the API).
# Base: medieval/building_lumbermill_blue (refined_village_b.gd `_lumbermill_body`): a tall framed mill tower on a
# stone plinth (x -2.5..0.3, z -3.15..-0.45), a closed ground storey (door at the front left), an open drying loft, a
# gallery round the top room, a slate roof with its ridge along x (gables facing -x and +x, bargeboards at x -2.69 and
# 0.49), a lean-to off the +x side over the saw bench (a big circular blade in the y-z plane at (1.55, 1.5, -0.45)), a
# jib crane over the yard holding a log, log stacks and single logs about the yard.
#
#   heaven  every verge's bargeboard is a wing: a gilt plate with a row of gilt feathers hanging under it (short at the
#           apex, long and swept at the eave); a turned gilt finial with little wings and a sunburst halo on both ridge
#           ends; a cresting of gilt feathers along the ridge; gilt beads on the eaves' fascias, round the gallery
#           (fascia and rail) and round every window and both doors; pairs of gilt wings as the gallery's brackets; a
#           winged cherub head over the ground door; the saw blade (gilt by the recolour) with a sky-blue enamel disc
#           and a gilt sunburst hub, ringed in gilt; gilt bands round every log in the yard, on the bench and the crane.
#   hell    each gable's bargeboards run on past the apex into a pair of crossed ribbed horns, and their eave ends hook
#           down into bone claws; a spine of vertebrae along the ridge; ember cracks along the charred bargeboards, the
#           gallery's fascia and the loft posts; a ribcage of bone ribs bowing out of the open loft's front bays; iron
#           chains swagged under the gallery; a skull keystone over the ground door, framed by two tusks from the
#           plinth; iron bars, a lava sill and a small skull in the windows; the saw blade (charred iron by the recolour)
#           ringed with jagged bone and iron teeth whose tips glow like embers, a bone ring on its face, a skull on its
#           hub each side; glowing ember cracks across the logs' sawn ends and along their tops.
# Everything is in the builder's own numbers, mapped onto the fitted model by F() (probed Dec 17: _fit only lifts this
# one 8.2 mm). Ornaments stand off the faces they sit on (beads round and half sunk, plates 4 mm proud, flat pieces
# clear of the blade's faces); none share a plane.
# Buckets: "gilt", "paint", "iron", "ember", "horn" (only the core's UV-less _tube horns, tusks, ribs, spines),
# "own_bone" (Kit-built bone: vertebrae, the saw's bone teeth and ring), "own_skull" (the crypt's relief skulls).
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const GOLD := Color(0.96, 0.8, 0.42)
const ENAMEL := Color(0.5, 0.7, 0.93)
const BONE := Color(0.86, 0.8, 0.68)
const BONE_TIP := Color(0.16, 0.12, 0.1)
const IVORY := Color(0.93, 0.89, 0.78)
const IRON := Color(0.13, 0.11, 0.1)
const EMBER := Color(1.0, 0.45, 0.12)

# the builder's numbers (raw space)
const X0 := -2.5
const X1 := 0.3
const Z0 := -3.15
const Z1 := -0.45
const YG := 6.0              # the gallery's floor
const YR := 9.5              # the ridge (the bargeboards' centre line at the apex)
const ZR := -1.8             # the ridge line
const YE := 7.93             # the bargeboards' centre line at the eave ends
const HALF := 1.7            # ridge to eave, across
const XB := [-2.69, 0.49]    # the bargeboards' middles (0.05 thick, 0.2 deep)
const GX0 := -2.95           # the gallery
const GX1 := 0.75
const GZ0 := -3.51
const GZ1 := -0.05
const SAW := Vector3(1.55, 1.5, -0.45)   # the blade's centre (in the y-z plane, 1 cm thick, r 1.25)
# the walls' openings: [origin, along, width, height, kind] as _framed got them
const OPENINGS := [
	[Vector3(-2.5, 1.0, -0.45), Vector3.RIGHT, 1.4, 2.5, "door"],
	[Vector3(-1.1, 1.0, -3.15), Vector3.LEFT, 1.4, 2.5, "window"],
	[Vector3(0.3, 1.0, -0.45), Vector3.FORWARD, 1.35, 2.5, "window"],
	[Vector3(-2.5, 1.0, -1.8), Vector3.BACK, 1.35, 2.5, "window"],
	[Vector3(-2.5, 6.0, -0.45), Vector3.RIGHT, 1.4, 2.27, "window"],
	[Vector3(-1.1, 6.0, -0.45), Vector3.RIGHT, 1.4, 2.27, "door"],
	[Vector3(0.3, 6.0, -3.15), Vector3.LEFT, 1.4, 2.27, "window"],
	[Vector3(0.3, 6.0, -1.8), Vector3.FORWARD, 1.35, 2.27, "window"],
	[Vector3(-2.5, 6.0, -3.15), Vector3.BACK, 1.35, 2.27, "window"],
]
# the yard's logs, measured on the built model (sawn ends probed): z-stack [x, y, front end z, back end z];
# x-stack [z, y, -x end, +x end]; singles [a, b, r]
const ZSTACK := [[-3.02, 0.198, 0.015, -2.395], [-3.42, 0.198, 0.115, -2.345], [-3.82, 0.198, 0.365, -2.19],
	[-3.22, 0.544, 0.245, -2.32], [-3.62, 0.544, 0.345, -2.22], [-3.42, 0.89, 0.215, -2.235]]
const ZSTACK_R := 0.19
const XSTACK := [[0.81, 0.165, -3.28, -2.25], [1.15, 0.165, -3.355, -2.26], [1.49, 0.165, -3.415, -2.375],
	[0.98, 0.46, -3.23, -2.175], [1.32, 0.46, -3.355, -2.32]]
const XSTACK_R := 0.165
const LOGS := [[Vector3(0.5, 0.19, 1.32), Vector3(2.7, 0.2, 1.38), 0.19], [Vector3(2.9, 0.17, 0.9), Vector3(3.9, 0.17, 1.6), 0.17],
	[Vector3(1.55, 1.22, -2.8), Vector3(1.55, 1.22, -1.62), 0.26], [Vector3(-1.85, 8.2, 3.05), Vector3(0.05, 8.23, 3.05), 0.26]]


static func F(p: Vector3) -> Vector3:
	return p + Vector3(0, 0.0082, 0.00017)


static func material(_bucket: String) -> Material:
	return HH._mat("bone")   # own_bone, own_skull: Kit-built and crypt bone (they carry UVs), apart from the tubes in "horn"


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8231 + (0 if hv else 100) + look
	if hv:
		_heaven(k)
	else:
		_hell(k, rng)


# The opening of _framed's window or door: its middle on the frame's face, the out direction, along, width, sill, head.
static func _opening(o: Array) -> Dictionary:
	var org: Vector3 = o[0]
	var u: Vector3 = o[1]
	var w: float = o[2]
	var h: float = o[3]
	var out := u.cross(Vector3.UP).normalized()
	var win: bool = o[4] == "window"
	var y1 := h - 0.15
	var ww := minf(0.7, w - 0.8) if win else minf(0.95, w - 0.6)
	var sill := 0.95 if win else 0.15
	var head := minf(sill + 1.0, y1 - 0.35) if win else minf(2.05, y1 - 0.3)
	return {"c": org + u * w * 0.5 + out * 0.02, "y0": org.y, "u": u, "out": out, "ww": ww, "sill": sill, "head": head, "win": win}


# ================================================================ heaven

static func _heaven(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	# wing bargeboards on all four verges, a halo finial on both ridge ends
	for gi in 2:
		var gs := -1.0 if gi == 0 else 1.0
		for s: float in [-1.0, 1.0]:
			_wing_verge(k, XB[gi], gs, s, 0.07, 1.0, 10)
		_halo_finial(k, Vector3(XB[gi], 9.56, ZR), 1.25)
	# feathers cresting the ridge roll (gilt already: the recolour golds the iron roll)
	for i in 11:
		var x := lerpf(-2.42, 0.22, i / 10.0)
		var dir := Vector3(0.24 * (1.0 if i % 2 == 0 else -1.0), 1, 0).normalized()
		var thin := Vector3.BACK.rotated(dir, deg_to_rad(5.0 * (i % 3) - 5.0))
		var wide := thin.cross(dir).normalized()
		var ln := 0.3 if i % 2 == 0 else 0.22
		CH._ell(k, g, F(Vector3(x, 9.585, ZR)) + dir * ln * 0.5, Basis(dir, wide, dir.cross(wide)), Vector3(ln * 0.5, 0.065, 0.016), GOLD, 4, 8)
	# gilt beads: the eaves' fascias (front faces at z -0.1 / -3.5), round the gallery's fascia and along its rail
	_bead(k, Vector3(-2.72, 7.87, -0.1), Vector3(0.52, 7.87, -0.1), 0.02)
	_bead(k, Vector3(-2.72, 7.87, -3.5), Vector3(0.52, 7.87, -3.5), 0.02)
	var gc := [Vector3(GX0, 0, GZ0), Vector3(GX1, 0, GZ0), Vector3(GX1, 0, GZ1), Vector3(GX0, 0, GZ1)]
	for i in 4:
		var a: Vector3 = gc[i]
		var b: Vector3 = gc[(i + 1) % 4]
		var out := Vector3.UP.cross((b - a).normalized())
		for y: float in [5.79, 5.97]:
			_bead(k, a + out * 0.05 + Vector3.UP * y, b + out * 0.05 + Vector3.UP * y, 0.018)
		_bead(k, a - out * 0.05 + Vector3.UP * 6.955, b - out * 0.05 + Vector3.UP * 6.955, 0.022)
	# the gallery's brackets: a pair of gilt wings beside each front one, fanned out and up under the gallery
	for e: Array in [[Vector3(0.21, 0, -0.45), Vector3.BACK], [Vector3(-1.1, 0, -0.45), Vector3.BACK]]:
		var o: Vector3 = e[1]
		var side := o.cross(Vector3.UP).normalized()
		for sd: float in [-1.0, 1.0]:
			CH._wing(k, F((e[0] as Vector3) + Vector3.UP * 5.12 + side * sd * 0.075 - o * 0.03), o, 0.95)
	# windows and doors: gilt beads up the jambs, along the head and the sill
	for op: Array in OPENINGS:
		var d := _opening(op)
		var c: Vector3 = d["c"]
		var u: Vector3 = d["u"]
		var hw: float = d["ww"] * 0.5 + 0.075
		var y0: float = d["y0"]
		var lo: float = y0 + (d["sill"] if d["win"] else 0.15)
		var hi: float = y0 + d["head"]
		for sx: float in [-1.0, 1.0]:
			_bead(k, Vector3(c.x, lo, c.z) + u * sx * hw, Vector3(c.x, hi + 0.12, c.z) + u * sx * hw, 0.02)
		_bead(k, Vector3(c.x, hi + 0.06, c.z) - u * (hw + 0.07), Vector3(c.x, hi + 0.06, c.z) + u * (hw + 0.07), 0.02)
		if d["win"]:
			_bead(k, Vector3(c.x, lo - 0.06, c.z) - u * (hw + 0.07), Vector3(c.x, lo - 0.06, c.z) + u * (hw + 0.07), 0.02)
	# a winged cherub head over the ground door (on the panel between the door's head and the wall plate)
	k.blob(g, F(Vector3(-1.8, 3.26, -0.44)), Vector3(0.1, 0.105, 0.07), GOLD, 7, 12)
	k.blob(g, F(Vector3(-1.8, 3.215, -0.39)), Vector3(0.032, 0.028, 0.02), GOLD, 4, 8)
	for sx: float in [-1.0, 1.0]:
		CH._wing(k, F(Vector3(-1.8 + sx * 0.08, 3.22, -0.46)), Vector3(sx, 0, 0), 0.6)
	_saw_heaven(k)
	# gilt bands round the logs
	for l: Array in ZSTACK:
		_band(k, Vector3(l[0], l[1], l[2] - 0.22), Vector3.BACK, ZSTACK_R * 1.06)
	for l: Array in XSTACK:
		_band(k, Vector3(l[2] + 0.2, l[1], l[0]), Vector3.RIGHT, XSTACK_R * 1.08)
	for l: Array in LOGS:
		var a: Vector3 = l[0]
		var b: Vector3 = l[1]
		var ts := [0.06, 0.5, 0.94] if l[2] > 0.25 and a.y > 5.0 else [0.2, 0.8]
		for t: float in ts:
			_band(k, a.lerp(b, t), b - a, float(l[2]) * lerpf(1.0, 0.93, t) * 1.07)
	_band(k, Vector3(-3.0, 0.4, 2.3), Vector3.UP, 0.3)   # the chopping block


static func _bead(k, a: Vector3, b: Vector3, r: float) -> void:
	k.bar(k.st("gilt"), F(a), F(b), r, GOLD, 6)


static func _band(k, c: Vector3, axis: Vector3, r: float) -> void:
	k.torus(k.st("gilt"), F(c), axis, r, 0.024, GOLD, 14, 4)


# One verge's bargeboard as a wing: a gilt plate on the board's outer face, a row of feathers hanging under it (short
# at the apex, long and swept toward the eave). xb: the board's middle, gs: its gable's out (x), s: +1 the front verge.
static func _wing_verge(k, xb: float, gs: float, s: float, t0: float, t1: float, n: int) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var g: SurfaceTool = k.st("gilt")
	var hi := Vector3(0, YR, ZR)
	var lo := Vector3(0, YE, ZR + s * HALF)
	var e := (lo - hi).normalized()            # down the verge
	var nrm := Vector3(0, e.z, -e.y)
	if nrm.y > 0.0:
		nrm = -nrm                              # under the verge
	var xf := xb + gs * 0.025                   # the board's outer face
	var L := hi.distance_to(lo)
	var a := hi + e * L * t0
	var b := hi + e * L * t1
	var c := (a + b) * 0.5
	c.x = xf + gs * 0.012
	var up := -nrm
	k.cbox(g, F(c), Vector3(a.distance_to(b), 0.2, 0.016), 0.006, GOLD, Basis(e, up, e.cross(up)))
	for j in n:
		var f := float(j) / (n - 1)
		var t := lerpf(t0 + 0.06, t1 - 0.03, f)
		var root := hi + e * L * t + nrm * 0.07
		var ln := lerpf(0.3, 0.68, f)
		var ang := deg_to_rad(lerpf(4.0, 38.0, f))
		var dir := Vector3(0, -cos(ang), s * sin(ang))
		var p := root + dir * (ln * 0.5 - 0.03)
		p.x = xf + gs * (0.032 + 0.004 * j)
		var thin := Vector3.RIGHT.rotated(dir, deg_to_rad(3.0 * (j % 4) - 4.5))
		var wide := thin.cross(dir).normalized()
		CH._ell(k, g, F(p), Basis(dir, wide, dir.cross(wide)), Vector3(ln * 0.5, 0.065, 0.016), GOLD, 4, 8)


# A ridge end: a turned gilt finial on the boards' crossing, a ball with a little wing either side, a spike, and over
# it a halo standing up to face the street, a sunburst of rays from a boss in its middle.
static func _halo_finial(k, at: Vector3, sc: float) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var g: SurfaceTool = k.st("gilt")
	var b := F(at)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.05 * sc, 0.0], [0.075 * sc, 0.05 * sc, null, true], [0.05 * sc, 0.13 * sc], [0.035 * sc, 0.3 * sc], [0.065 * sc, 0.36 * sc, null, true], [0.0, 0.4 * sc]], 14, b)
	var ball := b + Vector3.UP * 0.46 * sc
	k.blob(g, ball, Vector3.ONE * 0.075 * sc, GOLD, 7, 12)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.03 * sc, 0.0], [0.0, 0.2 * sc]], 8, ball + Vector3.UP * 0.06 * sc)
	for sx: float in [-1.0, 1.0]:
		CH._wing(k, ball + Vector3(sx * 0.06 * sc, -0.02 * sc, 0), Vector3(sx, 0, 0), 0.75 * sc)
	var hc := ball + Vector3.UP * 0.46 * sc
	k.torus(g, hc, Vector3.BACK, 0.2 * sc, 0.026 * sc, GOLD, 24, 5)
	k.blob(g, hc, Vector3(0.055, 0.055, 0.035) * sc, GOLD, 6, 10)
	for i in 8:
		var d := Vector3.UP.rotated(Vector3.BACK, TAU * i / 8.0 + PI / 8.0)
		k.bar(g, hc + d * 0.045 * sc, hc + d * 0.185 * sc, (0.011 if i % 2 == 0 else 0.008) * sc, GOLD, 6)


# The saw: a sky-blue enamel disc on each face of the (gilt) blade, a gilt sunburst on it from a gilt boss on the hub,
# a gilt ring round the disc and a little halo round the boss.
static func _saw_heaven(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var pnt: SurfaceTool = k.st("paint")
	var n := 40
	for sx: float in [-1.0, 1.0]:
		var X := Vector3(sx, 0, 0)
		var at := func(a: float, r: float, d: float) -> Vector3: return F(SAW + Vector3(0, sin(a), cos(a)) * r + X * d)
		for i in n:
			var a0 := TAU * i / n
			var a1 := TAU * (i + 1) / n
			k.tri(pnt, at.call(0.0, 0.0, 0.008), at.call(a0, 0.95, 0.008), at.call(a1, 0.95, 0.008), ENAMEL, X)
		k.torus(g, F(SAW + X * 0.01), Vector3.RIGHT, 0.95, 0.016, GOLD, 36, 4)
		for i in 16:
			var a := TAU * i / 16.0 + PI / 16.0
			var ln := 0.86 if i % 2 == 0 else 0.62
			var hw := 0.075 if i % 2 == 0 else 0.06
			k.tri(g, at.call(a - hw, 0.2, 0.014), at.call(a + hw, 0.2, 0.014), at.call(a, ln, 0.014), GOLD, X)
		k.blob(g, F(SAW + X * 0.065), Vector3(0.035, 0.2, 0.2), GOLD, 6, 14)
		k.torus(g, F(SAW + X * 0.02), Vector3.RIGHT, 0.3, 0.016, GOLD, 20, 4)


# ================================================================ hell

static func _hell(k, rng: RandomNumberGenerator) -> void:
	for gi in 2:
		var xb: float = XB[gi]
		var gs := -1.0 if gi == 0 else 1.0
		var hi := Vector3(xb, YR, ZR)
		for s: float in [-1.0, 1.0]:
			# the boards run on past the apex into crossed horns
			var d := Vector3(0, 0.6785, -s * 0.7347)   # up the verge from the s side's eave
			var ctl := [hi - d * 0.62, hi + d * 0.3 + Vector3(gs * (0.02 + s * 0.04), 0, 0), hi + d * 0.62 + Vector3(gs * 0.12, 0.12, -s * 0.42), hi + Vector3(gs * 0.26, 1.16, -s * 0.58)]
			_horn(k, ctl, 0.02, 0.15, 0.32, BONE, 18, 8)
			# a bone claw hooked down from the board's eave end
			var e := -d
			var lo := Vector3(xb, YE, ZR + s * HALF)
			_horn(k, [lo - e * 0.18, lo + e * 0.14, lo + e * 0.24 + Vector3(gs * 0.04, -0.24, 0), lo + Vector3(gs * 0.08, -0.44, -s * 0.04)], 0.02, 0.075, 0.3, BONE, 14, 8)
			# smouldering cracks along the charred board's outer face
			_crack(k, rng, hi - d * HALF / 0.7347 * 0.18 + Vector3(gs * 0.025, 0, 0), hi - d * HALF / 0.7347 * 0.92 + Vector3(gs * 0.025, 0, 0), Vector3(0, -d.z, d.y), Vector3(gs, 0, 0), 0.05)
	# a spine of vertebrae along the ridge, its spines swept toward -x, its side processes down the slopes
	var hs: SurfaceTool = k.st("own_bone")
	var n := 8
	for i in n:
		var x := lerpf(-2.42, 0.22, float(i) / (n - 1))
		var f := sin(PI * (0.15 + 0.7 * float(i) / (n - 1)))
		var c := Vector3(x, 9.555, ZR)
		k.blob(hs, F(c), Vector3(0.13, 0.065, 0.1), BONE.darkened(0.06), 5, 9)
		var ln := 0.3 + 0.32 * f
		_horn(k, [c + Vector3(0.03, 0, 0), c + Vector3(0, ln * 0.4, 0), c + Vector3(-ln * 0.2, ln * 0.75, 0), c + Vector3(-ln * 0.45, ln, 0)], 0.055, 0.055, 0.02, BONE, 8, 7)
		for sz: float in [-1.0, 1.0]:
			_horn(k, [c + Vector3(0, -0.01, sz * 0.04), c + Vector3(0.01, -0.08, sz * 0.12), c + Vector3(0, -0.15, sz * 0.18), c + Vector3(-0.04, -0.235, sz * 0.245)], 0.03, 0.03, 0.02, BONE, 5, 6)
	# a ribcage in the open loft's two front bays: ribs from the loft floor's edge bowing out to the head beam
	for bay: float in [-1.755, -0.445]:
		for sd: float in [-1.0, 1.0]:
			var x := bay + sd * 0.27
			_rib(k, [Vector3(x, 3.46, -0.53), Vector3(x + sd * 0.2, 4.15, -0.2), Vector3(x + sd * 0.2, 5.05, -0.2), Vector3(x + sd * 0.02, 5.8, -0.53)], 0.05, 0.034, BONE, 14, 6)
		_rib(k, [Vector3(bay, 3.46, -0.5), Vector3(bay, 4.1, -0.3), Vector3(bay, 5.1, -0.3), Vector3(bay, 5.8, -0.52)], 0.055, 0.04, IVORY, 12, 6)
	# chains swagged under the gallery's front (clear of the crane's mast), on iron staples
	for sw: Array in [[-2.88, -1.67], [-0.45, 0.68]]:
		_chain(k, Vector3(sw[0], 5.82, 0.05), Vector3(sw[1], 5.82, 0.05), 0.36)
		for x: float in sw:
			k.torus(k.st("iron"), F(Vector3(x, 5.86, 0.0)), Vector3.RIGHT, 0.04, 0.012, IRON, 10, 4)
	# cracks in the gallery's front fascia (face z 0.0) and up the loft's front posts (faces z -0.45)
	_crack(k, rng, Vector3(-2.85, 5.9, 0.0), Vector3(-1.2, 5.86, 0.0), Vector3.UP, Vector3.BACK, 0.04)
	_crack(k, rng, Vector3(-0.6, 5.88, 0.0), Vector3(0.65, 5.9, 0.0), Vector3.UP, Vector3.BACK, 0.04)
	for x: float in [-2.41, -1.1, 0.21]:
		_crack(k, rng, Vector3(x, 3.7, -0.45), Vector3(x, 5.6, -0.45), Vector3.RIGHT, Vector3.BACK, 0.035)
	# the ground door: a skull keystone on its head beam, tusks from the plinth framing it
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	var sk: SurfaceTool = k.st("own_skull")
	CC._skull(sk, F(Vector3(-1.8, 3.13, -0.43)), Vector3.BACK, 0.95, BONE, 0)
	for s: float in [-1.0, 1.0]:
		_horn(k, [Vector3(-1.8 + s * 0.62, 0.94, -0.37), Vector3(-1.8 + s * 0.67, 2.0, -0.33), Vector3(-1.8 + s * 0.67, 2.95, -0.33), Vector3(-1.8 + s * 0.22, 3.28, -0.33)], 0.085, 0.085, 0.02, IVORY, 18, 9, true)
	# the windows: bars, a lava sill; small skulls over the street-side ones
	for i in OPENINGS.size():
		var d := _opening(OPENINGS[i])
		if not d["win"]:
			continue
		_hell_window(k, d)
		if i in [3, 4, 8]:
			var c: Vector3 = d["c"]
			CC._skull(sk, F(Vector3(c.x, d["y0"] + d["head"] + 0.06, c.z)), d["out"], 0.5, BONE, 2)
	_saw_hell(k, rng)
	# the logs: ember cracks across their sawn ends and along their tops
	for l: Array in ZSTACK:
		_end_cracks(k, rng, Vector3(l[0], l[1], l[2]), Vector3.BACK, ZSTACK_R * 0.6)
	for l: Array in XSTACK:
		_end_cracks(k, rng, Vector3(l[2], l[1], l[0]), Vector3.LEFT, XSTACK_R * 0.6)
	for l: Array in LOGS:
		var a: Vector3 = l[0]
		var b: Vector3 = l[1]
		var r: float = l[2]
		var ax := (b - a).normalized()
		_end_cracks(k, rng, a, -ax, r * 0.62)
		_end_cracks(k, rng, b, ax, r * 0.58)
		var top := Vector3.UP - ax * ax.y
		var pts := []
		var m := 9
		for i in m + 1:
			var t := lerpf(0.1, 0.9, float(i) / m)
			var side := ax.cross(top).normalized() * (rng.randf_range(-0.05, 0.05) * r if i > 0 and i < m else 0.0)
			pts.append(F(a.lerp(b, t) + (top.normalized() * r * lerpf(1.0, 0.93, t) + side).normalized() * r * lerpf(1.0, 0.93, t) * 0.99))
		k.tube(k.st("ember"), pts, 0.016, EMBER, 5)


# A ribbed horn (or tusk, spine, claw) along a cubic curve: radius r0 at the root (sunk in what it grows from), rmax
# by `full` of the way, tapering to a point; bone to a dark tip. Raw space.
static func _horn(k, ctl: Array, r0: float, rmax: float, full: float, col: Color, N: int, sides: int, pale_tip := false) -> void:
	var pts := []
	var radii := []
	var cols := []
	for i in N + 1:
		var t := float(i) / N
		pts.append(F(_bez(ctl, t)))
		var r := lerpf(r0, rmax, t / full) if t < full else rmax * pow((1.0 - t) / (1.0 - full), 0.85)
		var rib := sin(t * 34.0) * (1.0 - t) if not pale_tip else 0.0
		radii.append(r * (1.0 + 0.06 * rib) if i < N else 0.0)
		var tip := col.lerp(Color(0.97, 0.94, 0.86), 0.6) if pale_tip else BONE_TIP
		cols.append(col.lerp(tip, smoothstep(0.4, 0.97, t)).darkened(0.12 * maxf(-rib, 0.0)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# A rib bone: knobbed at both ends (re), slimmer between (rm), both ends sunk in what it spans. Raw space.
static func _rib(k, ctl: Array, re: float, rm: float, col: Color, N: int, sides: int) -> void:
	var pts := []
	var radii := []
	var cols := []
	for i in N + 1:
		var t := float(i) / N
		pts.append(F(_bez(ctl, t)))
		var m := absf(t - 0.5) * 2.0
		radii.append(lerpf(rm, re, pow(m, 4.0)) * (1.0 + 0.05 * sin(t * 40.0)))
		cols.append(col.darkened(0.08 * pow(m, 2.0)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


static func _bez(ctl: Array, t: float) -> Vector3:
	var u := 1.0 - t
	return ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t


# An iron chain hanging from a to b, sagging `sag` at its middle: round links, each turned a quarter to the last.
static func _chain(k, a: Vector3, b: Vector3, sag: float) -> void:
	var ir: SurfaceTool = k.st("iron")
	var pts := []
	for i in 41:
		var t := i / 40.0
		pts.append(a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t))
	var step := 0.078
	var acc := 0.0
	var idx := 0
	for i in 40:
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var seg := p0.distance_to(p1)
		var dir := (p1 - p0) / seg
		while acc <= seg:
			var c := p0 + dir * acc
			var side := dir.cross(Vector3.BACK).normalized()
			var axis := side if idx % 2 == 0 else Vector3.BACK
			k.torus(ir, F(c), axis, 0.045, 0.012, IRON, 6, 4)
			idx += 1
			acc += step
		acc -= seg


# Iron bars across a window's opening (ends in its head and sill) and a bead of lava along its sill.
static func _hell_window(k, d: Dictionary) -> void:
	var ir: SurfaceTool = k.st("iron")
	var c: Vector3 = d["c"]
	var u: Vector3 = d["u"]
	var out: Vector3 = d["out"]
	var w: float = d["ww"]
	var y0: float = d["y0"] + d["sill"]
	var y1: float = d["y0"] + d["head"]
	var P := func(x: float, y: float, dz: float) -> Vector3: return F(Vector3(c.x, y, c.z) + u * x + out * dz)
	for x: float in [-w / 6.0, w / 6.0]:
		k.bar(ir, P.call(x, y0 - 0.02, -0.07), P.call(x, y1 + 0.02, -0.07), 0.016, IRON, 8)
	k.bar(ir, P.call(-w * 0.5 - 0.01, (y0 + y1) * 0.5, -0.065), P.call(w * 0.5 + 0.01, (y0 + y1) * 0.5, -0.065), 0.014, IRON, 8)
	k.bar(k.st("lava"), P.call(-w * 0.5 + 0.005, y0 + 0.012, -0.08), P.call(w * 0.5 - 0.005, y0 + 0.012, -0.08), 0.024, Color(1, 0.4, 0.1), 8)


# A smouldering crack along a timber's face: a jagged glowing line, mostly sunk in the wood. Raw space.
static func _crack(k, rng: RandomNumberGenerator, a: Vector3, b: Vector3, across: Vector3, out: Vector3, jit: float) -> void:
	var n := maxi(3, int(a.distance_to(b) / 0.11))
	var pts := []
	for i in n + 1:
		var t := float(i) / n
		var j := rng.randf_range(-jit, jit) if i > 0 and i < n else 0.0
		pts.append(F(a.lerp(b, t) + across.normalized() * j - out * 0.004))
	k.tube(k.st("ember"), pts, 0.012, EMBER, 5)


# Glowing cracks across a log's sawn end (centre c, facing n): a few jagged rays from the heart and a ring.
static func _end_cracks(k, rng: RandomNumberGenerator, c: Vector3, n: Vector3, r: float) -> void:
	n = n.normalized()
	var u := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := n.cross(u)
	var a0 := rng.randf() * TAU
	var rays := 3
	for i in rays:
		var a := a0 + TAU * i / rays + rng.randf_range(-0.4, 0.4)
		var pts := []
		for j in 4:
			var t := float(j) / 3.0
			var aa := a + (rng.randf_range(-0.25, 0.25) if j > 0 else 0.0)
			pts.append(F(c + (u * cos(aa) + v * sin(aa)) * r * lerpf(0.05, 1.0, t) - n * 0.004))
		k.tube(k.st("ember"), pts, 0.011, EMBER, 4)


# The saw: a ring of jagged teeth round the (charred iron) blade, bone and iron in turn, each tip glowing like an
# ember; a bone ring on the blade's face, a relief skull on each end of the hub.
static func _saw_hell(k, rng: RandomNumberGenerator) -> void:
	var ir: SurfaceTool = k.st("iron")
	var bn: SurfaceTool = k.st("own_bone")
	var em: SurfaceTool = k.st("ember")
	var N := 18
	var valley := []
	var tip := []
	for i in N:
		valley.append(1.19 + rng.randf_range(-0.03, 0.03))
		tip.append([TAU * (i + 0.72 + rng.randf_range(-0.08, 0.08)) / N, 1.4 + rng.randf_range(-0.05, 0.08)])
	var hw := 0.016
	for i in N:
		var a0 := TAU * i / N
		var a1 := TAU * (i + 1) / N
		var I0 := Vector2(a0, 1.0)
		var I1 := Vector2(a1, 1.0)
		var V0 := Vector2(a0, valley[i])
		var V1 := Vector2(a1, valley[(i + 1) % N])
		var T := Vector2(tip[i][0], tip[i][1])
		# in the blade's plane: polar (angle, radius) -> a point (z, y)
		var pz := func(p: Vector2) -> Vector2: return Vector2(cos(p.x), sin(p.x)) * p.y
		var vi0: Vector2 = pz.call(V0)
		var vi1: Vector2 = pz.call(V1)
		var tp: Vector2 = pz.call(T)
		var m0 := vi0.lerp(tp, 0.6)
		var m1 := vi1.lerp(tp, 0.6)
		var base := [pz.call(I0), vi0, m0, m1, vi1, pz.call(I1)]
		var st: SurfaceTool = bn if i % 2 == 0 else ir
		var col := BONE if i % 2 == 0 else IRON
		_slab(k, st, base, hw, col, [1, 3, 5])
		_slab(k, em, [m0, tp, m1], hw, EMBER, [0, 1])
	k.torus(bn, F(SAW), Vector3.RIGHT, 0.82, 0.035, BONE, 40, 6)
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	for sx: float in [-1.0, 1.0]:
		CC._skull(k.st("own_skull"), F(SAW + Vector3(sx * 0.06, 0, 0)), Vector3(sx, 0, 0), 0.75, BONE, 1)


# A flat slab in the blade's plane: outline pts (z, y offsets from the blade's centre, round it), +-hw either side;
# its rim drawn on the outline edges listed in `rim` (edge i: pts[i] -> pts[i + 1]).
static func _slab(k, st: SurfaceTool, pts: Array, hw: float, col: Color, rim: Array) -> void:
	var n := pts.size()
	var ctr := Vector2.ZERO
	for p: Vector2 in pts:
		ctr += p
	ctr /= n
	var P := func(p: Vector2, x: float) -> Vector3: return F(SAW + Vector3(x, p.y, p.x))
	for sx: float in [-1.0, 1.0]:
		for i in n:
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[(i + 1) % n]
			k.tri(st, P.call(ctr, sx * hw), P.call(a, sx * hw), P.call(b, sx * hw), col, Vector3(sx, 0, 0))
	for i: int in rim:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		var mid := (a + b) * 0.5 - ctr
		var e := b - a
		var o := Vector2(e.y, -e.x)
		if o.dot(mid) < 0.0:
			o = -o
		k.quad(st, P.call(a, -hw), P.call(b, -hw), P.call(b, hw), P.call(a, hw), col, Vector3(0, o.y, o.x))
