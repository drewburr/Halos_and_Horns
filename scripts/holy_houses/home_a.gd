# Heavenly / Hellish Home A (base medieval/building_home_A_blue: refined_village_a.gd `_home_a`, a small framed
# cottage, ridge along z, the door in the front gable, two windows down each side, a stack against the back gable).
# Second pass (v0.15.2, Dec 17): the first read as a recolour with cattle horns stuck on the gables; this one builds
# the theme INTO the frame:
#   heaven: gilt bargeboards that are wings (a gilt plate on each verge with a row of feathers hanging under it,
#     short at the apex, long toward the eave), a sunburst-halo finial with little wings at the front apex, gilt beads
#     along the frame (plates, corner posts, door posts, the door head, window heads, the gable's sill and collar),
#     gilt corner bosses, a gilt roll and feather cresting on the ridge, stained-glass panes with gilt leading in every
#     window, a winged cherub head over the door, a halo knocker on the door.
#   hell: the front bargeboards run on past the apex into two crossed ribbed horns (the gable is the beast's brow),
#     the eave ends of all four boards hook down into bone claws, a spine of vertebrae with swept-back spines along
#     the ridge, a skull keystone over the door with two tusks rising from the footing to frame it, small
#     skulls over every window, iron bars and a lava sill in every window, smouldering ember cracks along the charred
#     bargeboards, plates and posts.
# Everything is placed in the builder's own (raw) coordinates, copied from _home_a, and mapped onto the fitted model by
# F() (the scale and offset _fit gives this building, measured). Ornaments stand off the faces they sit on (beads are
# round and half sunk, plates 1 cm proud, panes 1.5 cm clear of the window frames); none share a plane.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const GOLD := Color(0.96, 0.8, 0.42)
const BONE := Color(0.86, 0.8, 0.68)
const BONE_TIP := Color(0.16, 0.12, 0.1)
const IVORY := Color(0.93, 0.89, 0.78)
const IRON := Color(0.13, 0.11, 0.1)

# the builder's numbers (raw space)
const FY := 0.42
const YW := 2.72
const YR := 4.72
const APEX := Vector2(0.0, 4.62)        # the barge boards' centre line at the apex
const EAVE := Vector2(2.29, 2.185)      # ... and at the eave end (x mirrored)
const ZB_F := 2.59                       # the front barge boards' middle (z), 5 cm thick
const ZB_B := -2.03                      # the back ones
const ZT_F := 2.24                       # the front wall's timber faces
const ZT_B := -1.98                      # the back wall's
const XT := 1.78                         # the side walls' timber faces (x mirrored)
const XP := 1.72                         # the side walls' plaster
const ZP_F := 2.18                       # the front wall's plaster
# windows: [centre on the plaster face, out, width, bottom, top]
const SIDE_WIN_Z := [1.08, -0.82]


# The fitted model: _fit scales the raw build by (0.9994, 1, 0.9869) and moves it -0.074 in z.
static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * 0.999403, p.y, p.z * 0.986898 - 0.074017)


static func material(_bucket: String) -> Material:
	return HH._mat("horn")   # own_skull: the crypt's skulls carry UV2, so they get a bucket of their own


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7151 + (0 if hv else 100) + look
	if hv:
		_heaven(k, look)
	else:
		_hell(k, rng)


# ================================================================ heaven

static func _heaven(k, _look: int) -> void:
	var g: SurfaceTool = k.st("gilt")
	# wing bargeboards: front both verges from the apex, back ones clear of the stack
	for s: float in [-1.0, 1.0]:
		_wing_verge(k, s, ZB_F, 1.0, 0.045, 1.0, 15)
		_wing_verge(k, s, ZB_B, -1.0, 0.3, 1.0, 10)
	_halo_finial(k, Vector3(0, 4.7, 2.6))
	# gilt beads along the frame
	var r := 0.02
	for y: float in [0.505, 2.635]:
		_bead(k, Vector3(-1.7, y, ZT_F), Vector3(1.7, y, ZT_F), r)
		_bead(k, Vector3(-1.7, y, ZT_B), Vector3(1.7, y, ZT_B), r)
		for sx: float in [-1.0, 1.0]:
			_bead(k, Vector3(sx * XT, y, -1.9), Vector3(sx * XT, y, 2.16), r)
	for sx: float in [-1.0, 1.0]:
		_bead(k, Vector3(sx * 0.561, 0.6, ZT_F), Vector3(sx * 0.561, 2.54, ZT_F), r)   # door posts
		for zc: float in [ZT_F - 0.03, ZT_B + 0.03]:   # the corner notches between the wall frames
			_bead(k, Vector3(sx * 1.75, 0.44, zc), Vector3(sx * 1.75, 2.7, zc), 0.032)
			k.blob(g, F(Vector3(sx * 1.75, 2.635, zc)), Vector3.ONE * 0.06, GOLD, 5, 8)
			k.blob(g, F(Vector3(sx * 1.75, 0.505, zc)), Vector3.ONE * 0.06, GOLD, 5, 8)
		for zw: float in SIDE_WIN_Z:
			_bead(k, Vector3(sx * XT, 2.104, zw - 0.36), Vector3(sx * XT, 2.104, zw + 0.36), r)
	_bead(k, Vector3(-0.47, 2.434, ZT_F), Vector3(0.47, 2.434, ZT_F), r)   # door head
	_bead(k, Vector3(-0.32, 3.168, ZT_F), Vector3(0.32, 3.168, ZT_F), r)   # gable window sill beam
	_bead(k, Vector3(-0.29, 4.16, ZT_F), Vector3(0.29, 4.16, ZT_F), r)     # collar
	# the ridge: a gilt roll on the ridge tiles and a cresting of little upright feathers
	k.bar(g, F(Vector3(0, 4.77, -1.85)), F(Vector3(0, 4.77, 2.56)), 0.04, GOLD, 10)
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	for i in 9:
		var z := lerpf(-1.5, 2.2, i / 8.0)
		var dir := Vector3(0, 1, 0.22 * (1.0 if i % 2 == 0 else -1.0)).normalized()
		var thin := Vector3.RIGHT.rotated(dir, deg_to_rad(5.0 * (i % 3) - 5.0))
		var wide := thin.cross(dir).normalized()
		var ln := 0.24 if i % 2 == 0 else 0.18
		CH._ell(k, g, F(Vector3(0, 4.79, z)) + dir * ln * 0.5, Basis(dir, wide, dir.cross(wide)), Vector3(ln * 0.5, 0.055, 0.014), GOLD, 4, 9)
	# windows: stained glass with gilt leading
	for sx: float in [-1.0, 1.0]:
		for zw: float in SIDE_WIN_Z:
			_stained(k, Vector3(sx * XP, 1.17, zw), Vector3(sx, 0, 0), 0.7, 0.87, 2, 3)
	_stained(k, Vector3(0, 3.224, ZP_F), Vector3.BACK, 0.55, 0.6, 2, 2)
	# a winged cherub head over the door (on the gable's plaster, under its window)
	k.blob(g, F(Vector3(0, 2.9, 2.235)), Vector3(0.1, 0.11, 0.07), GOLD, 7, 12)
	k.blob(g, F(Vector3(0, 2.85, 2.3)), Vector3(0.035, 0.03, 0.02), GOLD, 4, 8)   # (its chin and mouth, a little boss)
	for sx: float in [-1.0, 1.0]:
		CH._wing(k, F(Vector3(sx * 0.08, 2.9, 2.215)), Vector3(sx, 0, 0), 0.55)
	# a halo knocker on the door: a boss, a ring under it, a feather inside
	k.blob(g, F(Vector3(0, 1.545, 2.085)), Vector3.ONE * 0.032, GOLD, 6, 10)
	k.torus(g, F(Vector3(0, 1.45, 2.105)), Vector3.BACK, 0.085, 0.014, GOLD, 24, 6)
	CH._ell(k, g, F(Vector3(0, 1.45, 2.105)), Basis(Vector3.DOWN, Vector3.RIGHT, Vector3.BACK), Vector3(0.06, 0.022, 0.009), GOLD, 4, 8)
	# the stack's cap: a gilt band round it
	var cy := 5.24
	var ca := [Vector3(-0.515, cy, -2.535), Vector3(0.515, cy, -2.535), Vector3(0.515, cy, -1.885), Vector3(-0.515, cy, -1.885)]
	for i in 3:
		k.bar(g, F(ca[i]), F(ca[i + 1]), 0.022, GOLD, 8)
	k.bar(g, F(ca[3]), F(ca[0]), 0.022, GOLD, 8)


static func _bead(k, a: Vector3, b: Vector3, r: float) -> void:
	k.bar(k.st("gilt"), F(a), F(b), r, GOLD, 8)


# One verge's barge board turned into a wing: a gilt plate over the board, a row of feathers hanging under it
# (short at the apex, long and swept toward the eave at the tip). s: which side, zb: the board's middle, out: +1 front.
static func _wing_verge(k, s: float, zb: float, out: float, t0: float, t1: float, n: int) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var g: SurfaceTool = k.st("gilt")
	var hi := Vector3(APEX.x, APEX.y, 0)
	var lo := Vector3(s * EAVE.x, EAVE.y, 0)
	var e := (lo - hi).normalized()           # toward the eave
	var nrm := Vector3(-e.y, e.x, 0)
	if nrm.y > 0.0:
		nrm = -nrm                             # below the verge
	var zf := zb + out * 0.025                 # the board's face
	var L := hi.distance_to(lo)
	var a := hi + e * L * t0
	var b := hi + e * L * t1
	var c := (a + b) * 0.5
	c.z = zf + out * 0.012
	k.cbox(g, F(c), Vector3(a.distance_to(b), 0.2, 0.016), 0.006, GOLD, Basis(e, -nrm, Vector3.BACK))
	for j in n:
		var f := float(j) / (n - 1)
		var t := lerpf(t0 + 0.06, t1 - 0.03, f)
		var root := hi + e * L * t + nrm * 0.07
		var ln := lerpf(0.26, 0.6, f)
		var ang := deg_to_rad(lerpf(4.0, 38.0, f))
		var dir := Vector3(s * sin(ang), -cos(ang), 0)
		var p := root + dir * (ln * 0.5 - 0.03)
		p.z = zf + out * (0.03 + 0.004 * j)
		var thin := Vector3.BACK.rotated(dir, deg_to_rad(3.0 * (j % 4) - 4.5))
		var wide := thin.cross(dir).normalized()
		CH._ell(k, g, F(p), Basis(dir, wide, dir.cross(wide)), Vector3(ln * 0.5, 0.06, 0.015), GOLD, 4, 9)


# The front apex: a turned gilt finial on the crossing of the boards, a ball with a little wing to either side, a
# spike, and on its tip a halo standing up facing the street, a sunburst of rays from a boss in its middle.
static func _halo_finial(k, at: Vector3) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var g: SurfaceTool = k.st("gilt")
	var b := F(at)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.1, 0.0], [0.1, 0.06, null, true], [0.06, 0.14], [0.04, 0.32], [0.07, 0.38, null, true], [0.0, 0.42]], 14, b)
	var ball := b + Vector3.UP * 0.48
	k.blob(g, ball, Vector3.ONE * 0.075, GOLD, 7, 12)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.03, 0.0], [0.0, 0.2]], 8, ball + Vector3.UP * 0.06)
	for sx: float in [-1.0, 1.0]:
		CH._wing(k, ball + Vector3(sx * 0.06, -0.02, 0), Vector3(sx, 0, 0), 0.75)
	var hc := ball + Vector3.UP * (0.26 + 0.2)
	k.torus(g, hc, Vector3.BACK, 0.2, 0.026, GOLD, 32, 6)
	k.blob(g, hc, Vector3(0.055, 0.055, 0.035), GOLD, 6, 10)
	for i in 8:
		var d := Vector3.UP.rotated(Vector3.BACK, TAU * i / 8.0 + PI / 8.0)
		k.bar(g, hc + d * 0.045, hc + d * 0.185, 0.011 if i % 2 == 0 else 0.008, GOLD, 6)


# A window's stained glass: a grid of coloured cells just in front of the glazing frame, gilt leading over the joints.
# at: the opening's bottom middle on the plaster face, out: the wall's facing, w x h the opening.
static func _stained(k, at: Vector3, out: Vector3, w: float, h: float, nx: int, ny: int) -> void:
	var u := Vector3.UP.cross(out).normalized()
	var st: SurfaceTool = k.st("stained")
	var g: SurfaceTool = k.st("gilt")
	var inset := 0.004
	var x0 := -w * 0.5 + inset
	var x1 := w * 0.5 - inset
	var y0 := inset
	var y1 := h - inset
	var pz := -0.055
	var pal := [Color(0.92, 0.36, 0.44), Color(0.36, 0.58, 0.96), Color(1.0, 0.8, 0.36), Color(0.97, 0.94, 0.84), Color(0.62, 0.42, 0.9)]
	var P := func(x: float, y: float, d: float) -> Vector3: return F(at + u * x + Vector3.UP * y + out * d)
	for i in nx:
		for j in ny:
			var xa := lerpf(x0, x1, float(i) / nx)
			var xb := lerpf(x0, x1, float(i + 1) / nx)
			var ya := lerpf(y0, y1, float(j) / ny)
			var yb := lerpf(y0, y1, float(j + 1) / ny)
			var col: Color = pal[(i * 2 + j * 3 + nx) % pal.size()]
			# each cell a diamond of a second colour inside a frame of the first (a lozenge pane)
			var xm := (xa + xb) * 0.5
			var ym := (ya + yb) * 0.5
			var c2: Color = pal[(i + j * 2 + 2) % pal.size()]
			var fo := out
			k.tri(st, P.call(xa, ya, pz), P.call(xm, ya, pz), P.call(xa, ym, pz), col, fo)
			k.tri(st, P.call(xm, ya, pz), P.call(xb, ya, pz), P.call(xb, ym, pz), col, fo)
			k.tri(st, P.call(xb, ym, pz), P.call(xb, yb, pz), P.call(xm, yb, pz), col, fo)
			k.tri(st, P.call(xa, ym, pz), P.call(xm, yb, pz), P.call(xa, yb, pz), col, fo)
			k.quad(st, P.call(xm, ya, pz), P.call(xb, ym, pz), P.call(xm, yb, pz), P.call(xa, ym, pz), c2, fo)
			# the diamond's leading
			var d := [Vector2(xm, ya), Vector2(xb, ym), Vector2(xm, yb), Vector2(xa, ym)]
			for q in 4:
				var p0: Vector2 = d[q]
				var p1: Vector2 = d[(q + 1) % 4]
				k.bar(g, P.call(p0.x, p0.y, pz + 0.008), P.call(p1.x, p1.y, pz + 0.008), 0.0055, GOLD, 5, false)
	for i in nx + 1:
		var x := lerpf(x0, x1, float(i) / nx)
		k.bar(g, P.call(x, y0 - 0.01, pz + 0.01), P.call(x, y1 + 0.01, pz + 0.01), 0.009, GOLD, 6)
	for j in ny + 1:
		var y := lerpf(y0, y1, float(j) / ny)
		k.bar(g, P.call(x0 - 0.01, y, pz + 0.012), P.call(x1 + 0.01, y, pz + 0.012), 0.009, GOLD, 6)


# ================================================================ hell

static func _hell(k, rng: RandomNumberGenerator) -> void:
	# the front boards run on into two crossed horns over the apex
	for s: float in [-1.0, 1.0]:
		var d := Vector3(-s * 0.685, 0.729, 0)          # up the verge from the s side's eave
		var hi := Vector3(APEX.x, APEX.y, ZB_F)
		var ctl := [hi - d * 0.62, hi + d * 0.3 + Vector3(0, 0, 0.02 + s * 0.04), hi + d * 0.62 + Vector3(-s * 0.42, 0.12, 0.12), Vector3(-s * 0.58, 5.78, ZB_F + 0.26)]
		_horn(k, ctl, 0.02, 0.15, 0.32, BONE, 24, 10)
	# claws hooked down from every board's eave end
	for zb: float in [ZB_F, ZB_B]:
		var o := 1.0 if zb > 0.0 else -1.0
		for s: float in [-1.0, 1.0]:
			var e := Vector3(s * 0.685, -0.729, 0)
			var lo := Vector3(s * EAVE.x, EAVE.y, zb)
			_horn(k, [lo - e * 0.18, lo + e * 0.14, lo + e * 0.24 + Vector3(0, -0.24, o * 0.04), lo + Vector3(-s * 0.04, -0.44, o * 0.08)], 0.02, 0.075, 0.3, BONE, 14, 8)
	# a spine along the ridge
	var hs: SurfaceTool = k.st("own_bone")   # (blobs carry UVs, the tubes in "horn" don't: kept apart)
	var n := 9
	for i in n:
		var z := lerpf(-1.55, 2.2, float(i) / (n - 1))
		var f := sin(PI * (0.15 + 0.7 * float(i) / (n - 1)))
		var c := Vector3(0, 4.775, z)
		k.blob(hs, F(c), Vector3(0.1, 0.065, 0.13), BONE.darkened(0.06), 5, 9)
		var ln := 0.28 + 0.3 * f
		var top := c + Vector3(0, ln, -ln * 0.45)
		_horn(k, [c + Vector3(0, 0.0, 0.03), c + Vector3(0, ln * 0.4, 0.0), c + Vector3(0, ln * 0.75, -ln * 0.2), top], 0.055, 0.055, 0.02, BONE, 8, 7)
		for sx: float in [-1.0, 1.0]:
			_horn(k, [c + Vector3(sx * 0.04, -0.01, 0), c + Vector3(sx * 0.12, -0.08, 0.01), c + Vector3(sx * 0.18, -0.14, 0.0), c + Vector3(sx * 0.24, -0.205, -0.04)], 0.03, 0.03, 0.02, BONE, 5, 6)
	# the door: a skull keystone on its head and the wall plate, tusks from the footing framing it
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	var sk: SurfaceTool = k.st("own_skull")
	CC._skull(sk, F(Vector3(0, 2.555, ZT_F)), Vector3.BACK, 1.0, BONE, 0)
	for s: float in [-1.0, 1.0]:
		_horn(k, [Vector3(s * 0.66, -0.05, 2.26), Vector3(s * 0.7, 1.25, 2.33), Vector3(s * 0.7, 2.15, 2.33), Vector3(s * 0.23, 2.4, 2.34)], 0.085, 0.085, 0.02, IVORY, 18, 9, true)
	# the windows: iron bars, a lava sill, a small skull over each
	for sx: float in [-1.0, 1.0]:
		for zw: float in SIDE_WIN_Z:
			_hell_window(k, Vector3(sx * XP, 1.17, zw), Vector3(sx, 0, 0), 0.7, 0.87)
			CC._skull(sk, F(Vector3(sx * XP, 2.36, zw)), Vector3(sx, 0, 0), 0.55, BONE, 2)
	_hell_window(k, Vector3(0, 3.224, ZP_F), Vector3.BACK, 0.55, 0.6)
	CC._skull(sk, F(Vector3(0, 3.95, ZP_F)), Vector3.BACK, 0.45, BONE, 2)
	# smouldering cracks in the charred timber
	var bf := Vector3.BACK
	for s: float in [-1.0, 1.0]:
		var e := Vector3(s * 0.685, -0.729, 0)
		var nrm := Vector3(0.729, s * 0.685, 0) * (-1.0 if s > 0.0 else 1.0)
		var hi := Vector3(APEX.x, APEX.y, 0)
		_crack(k, rng, hi + e * 1.0 + Vector3(0, 0, ZB_F + 0.025), hi + e * 3.0 + Vector3(0, 0, ZB_F + 0.025), nrm, bf, 0.06)
		_crack(k, rng, hi + e * 1.2 + Vector3(0, 0, ZB_B - 0.025), hi + e * 3.0 + Vector3(0, 0, ZB_B - 0.025), nrm, Vector3.FORWARD, 0.06)
		_crack(k, rng, Vector3(s * 1.635, 0.7, ZT_F), Vector3(s * 1.635, 2.45, ZT_F), Vector3.RIGHT, bf, 0.04)
		_crack(k, rng, Vector3(s * XT, 2.635, 1.9), Vector3(s * XT, 2.635, -1.7), Vector3.UP, Vector3(s, 0, 0), 0.045)
		_crack(k, rng, Vector3(s * XT, 0.505, 1.6), Vector3(s * XT, 0.505, -0.4), Vector3.UP, Vector3(s, 0, 0), 0.04)
	_crack(k, rng, Vector3(-1.6, 2.635, ZT_F), Vector3(-0.7, 2.635, ZT_F), Vector3.UP, bf, 0.045)
	_crack(k, rng, Vector3(0.75, 2.635, ZT_F), Vector3(1.6, 2.635, ZT_F), Vector3.UP, bf, 0.045)
	_crack(k, rng, Vector3(-0.28, 4.16, ZT_F), Vector3(0.28, 4.16, ZT_F), Vector3.UP, bf, 0.04)


# A ribbed horn (or tusk, spine, claw) along a cubic curve: radius r0 at the root (sunk in what it grows from), rmax
# by `full` of the way, tapering to a point; bone to a dark tip. Raw space.
static func _horn(k, ctl: Array, r0: float, rmax: float, full: float, col: Color, N: int, sides: int, pale_tip := false) -> void:
	var pts := []
	var radii := []
	var cols := []
	for i in N + 1:
		var t := float(i) / N
		var u := 1.0 - t
		var p: Vector3 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
		pts.append(F(p))
		var r := lerpf(r0, rmax, t / full) if t < full else rmax * pow((1.0 - t) / (1.0 - full), 0.85)
		var rib := sin(t * 34.0) * (1.0 - t) if not pale_tip else 0.0
		radii.append(r * (1.0 + 0.06 * rib) if i < N else 0.0)
		var tip := col.lerp(Color(0.97, 0.94, 0.86), 0.6) if pale_tip else BONE_TIP
		cols.append(col.lerp(tip, smoothstep(0.4, 0.97, t)).darkened(0.12 * maxf(-rib, 0.0)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# Iron bars across the opening (their ends in the reveals) and a bead of lava along its sill.
static func _hell_window(k, at: Vector3, out: Vector3, w: float, h: float) -> void:
	var u := Vector3.UP.cross(out).normalized()
	var ir: SurfaceTool = k.st("iron")
	var P := func(x: float, y: float, d: float) -> Vector3: return F(at + u * x + Vector3.UP * y + out * d)
	for x: float in [-w / 6.0, w / 6.0]:
		k.bar(ir, P.call(x, -0.01, -0.035), P.call(x, h + 0.01, -0.035), 0.016, IRON, 8)
	k.bar(ir, P.call(-w * 0.5 - 0.01, h * 0.55, -0.03), P.call(w * 0.5 + 0.01, h * 0.55, -0.03), 0.014, IRON, 8)
	k.bar(k.st("lava"), P.call(-w * 0.5 - 0.01, 0.022, -0.045), P.call(w * 0.5 + 0.01, 0.022, -0.045), 0.022, Color(1, 0.4, 0.1), 8)


# A smouldering crack along a timber's face: a jagged glowing line, mostly sunk in the wood. Raw space.
static func _crack(k, rng: RandomNumberGenerator, a: Vector3, b: Vector3, across: Vector3, out: Vector3, jit: float) -> void:
	var n := maxi(3, int(a.distance_to(b) / 0.11))
	var pts := []
	for i in n + 1:
		var t := float(i) / n
		var j := rng.randf_range(-jit, jit) if i > 0 and i < n else 0.0
		pts.append(F(a.lerp(b, t) + across * j - out * 0.004))
	k.tube(k.st("ember"), pts, 0.012, Color(1, 0.45, 0.12), 5)
