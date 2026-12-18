# Heavenly / Hellish Home B (base medieval/building_home_B_blue: refined_village_a.gd `_home_b`, a jettied house on a
# stone undercroft, steps up to the door, the upper storey standing out over the street on its joists, a slate roof
# with the ridge along x (gables at the sides), a gabled dormer on the front slope, a stack against the back wall).
# Home A's sister (same family: wing bargeboards, gilt beading, stained glass, a cherub; horns from the boards, eave
# claws, a bone ridge, tusk door, skull keystone, lava windows, ember cracks), shaped to this house's own parts:
#   heaven: the side gables' and the dormer's barge boards are wings (a gilt plate with feathers hanging under it), a
#     winged orb finial with a tilted halo ring on spokes on the dormer (the house's street gable), gilt star finials on
#     both ridge ends, a gilt roll on the ridge with a cresting of little halos, a winged cherub head on the jetty's
#     bressumer over the door, gilt wing brackets under the jetty, gilt beads along the bressumer, window heads and sills,
#     door posts, corner notches and the undercroft's band, harlequin stained glass with a gilt roundel in every window,
#     a gilt band round the stack's cap.
#   hell: each side gable's boards run on past the apex into crossed horns, the dormer's boards grow a pair of bull horns
#     spreading up and out (the dormer is the beast's face, a skull on its king stud), every board's eave end hooks into
#     a bone claw, a backbone along the ridge with dorsal spines and ribs lying down both slopes like a carcass, tusks
#     from the landing framing the door under a skull keystone on the bressumer, bone talons gripping up under the
#     jetty, "maw" windows (bone fangs hanging from the head, iron bars, a lava sill), ember cracks along the charred
#     bressumer, barge boards, corner posts and sole plates.
# Everything is placed in the builder's own (raw) coordinates, read off _home_b, and mapped onto the fitted model by F().
# Ornaments stand off the faces they sit on (beads round and half sunk, plates 1 cm proud of the boards, panes 1.5 cm
# clear of the window frames, ribs lifted off the slates); none share a plane.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const GOLD := Color(0.96, 0.8, 0.42)
const BONE := Color(0.86, 0.8, 0.68)
const BONE_TIP := Color(0.16, 0.12, 0.1)
const IVORY := Color(0.93, 0.89, 0.78)
const IRON := Color(0.13, 0.11, 0.1)

# the builder's numbers (raw space)
const X1 := 2.25                 # walls (x mirrored)
const Z1 := 1.45                 # the ground storey's front
const Z0 := -2.55                # the back
const FY := 1.2                  # the undercroft's top
const ZJ := 1.83                 # the jettied upper storey's front
const ZC := -0.36                # the ridge (z)
const YR := 7.42
const SLOPE := 0.917808
const XB := 2.59                 # the side gables' barge boards (middle, x mirrored), 5 cm thick
const B_HI := 7.32               # ... their centre line at the apex
const B_LO := 5.088              # ... and at the eave ends, ZC +- B_A
const B_A := 2.43
const DXC := -0.25               # the dormer's middle (x)
const DZB := 2.04                # its front barge boards (middle, z)
const D_HI := 6.99
const D_LO := 6.17
const D_A := 0.9
const DOOR := 0.8                # the door's middle (x)
const ZBR := 1.91                # the bressumer's face (y 3.2 .. 3.46)
const TF_G := 1.51               # the ground front's timber face
const TF_U := 1.89               # the upper front's
# windows: [bottom middle on the plaster face, out, width, height]
const WINS := [
	[Vector3(-1.25, 1.95, Z1), Vector3.BACK, 0.9, 0.85],
	[Vector3(-1.3, 4.06, ZJ), Vector3.BACK, 0.9, 0.9],
	[Vector3(1.3, 4.06, ZJ), Vector3.BACK, 0.9, 0.9],
	[Vector3(DXC, 5.58, ZJ), Vector3.BACK, 0.7, 0.63],
	[Vector3(X1, 2.0, -0.35), Vector3.RIGHT, 0.8, 0.8],
	[Vector3(-X1, 2.0, -0.65), Vector3.LEFT, 0.8, 0.8],
	[Vector3(0.45, 2.0, Z0), Vector3.FORWARD, 0.8, 0.75],
	[Vector3(X1, 4.11, ZC), Vector3.RIGHT, 0.7, 0.8],
	[Vector3(0.0, 4.11, Z0), Vector3.FORWARD, 0.8, 0.8],
	[Vector3(X1, 5.939, ZC), Vector3.RIGHT, 0.5, 0.55],
]


# The fitted model: _fit scales the raw build by (1.0038, 1, 1) and leaves it in place (measured).
static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * 1.003824, p.y, p.z)


static func material(_bucket: String) -> Material:
	return HH._mat("horn")   # own_skull / own_bone: Kit pieces with UVs, kept out of the "horn" tubes' bucket


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7251 + (0 if hv else 100) + look
	if hv:
		_heaven(k)
	else:
		_hell(k, rng)


# A point on a side gable's board plane: g which gable (+-1), a across from the ridge (+ front), y, o out of the plane.
static func _gp(g: float, a: float, y: float, o: float) -> Vector3:
	return Vector3(g * (XB + o), y, ZC + a)


# ... and on the dormer's front board plane (a across from its middle, + to the right).
static func _dp(a: float, y: float, o: float) -> Vector3:
	return Vector3(DXC + a, y, DZB + o)


# ================================================================ heaven

static func _heaven(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	# wing barge boards: both side gables, both verges; the dormer's two
	for gs: float in [-1.0, 1.0]:
		for s: float in [-1.0, 1.0]:
			_wing_verge(k, _gp(gs, 0, B_HI, 0), _gp(gs, s * B_A, B_LO, 0), Vector3(gs, 0, 0), 0.05, 1.0, 9, 0.26, 0.6)
	for s: float in [-1.0, 1.0]:
		_wing_verge(k, _dp(0, D_HI, 0), _dp(s * D_A, D_LO, 0), Vector3.BACK, 0.08, 1.0, 6, 0.13, 0.3)
	_orb_finial(k, _dp(0, 7.13, 0))
	for gs: float in [-1.0, 1.0]:
		_star_finial(k, _gp(gs, 0, 7.465, 0))
	# the ridge: a gilt roll on the ridge tiles, a cresting of little halos standing on it with beads between
	k.bar(g, F(Vector3(-2.52, 7.47, ZC)), F(Vector3(2.52, 7.47, ZC)), 0.04, GOLD, 10)
	for i in 11:
		var x := lerpf(-2.1, 2.1, i / 10.0)
		k.torus(g, F(Vector3(x, 7.566, ZC)), Vector3.BACK, 0.07, 0.012, GOLD, 12, 4)
		if i < 10:
			k.blob(g, F(Vector3(x + 0.21, 7.505, ZC)), Vector3.ONE * 0.028, GOLD, 4, 6)
	# gilt beads: the bressumer's top and bottom edges, the undercroft's band, the corner notches, door posts,
	# window heads and sills, the dormer's sole and plate
	var r := 0.02
	_bead(k, Vector3(-2.29, 3.46, ZBR), Vector3(2.29, 3.46, ZBR), 0.022)
	_bead(k, Vector3(-2.29, 3.2, ZBR), Vector3(2.29, 3.2, ZBR), 0.022)
	_bead(k, Vector3(-2.34, 1.2, 1.54), Vector3(2.34, 1.2, 1.54), 0.025)
	for sx: float in [-1.0, 1.0]:
		_bead(k, Vector3(sx * 2.34, 1.2, -2.64), Vector3(sx * 2.34, 1.2, 1.54), 0.025)
		_bead(k, Vector3(sx * 2.28, 1.25, 1.48), Vector3(sx * 2.28, 3.12, 1.48), 0.03)
		_bead(k, Vector3(sx * 2.28, 3.5, 1.86), Vector3(sx * 2.28, 5.15, 1.86), 0.03)
		k.blob(g, F(Vector3(sx * 2.28, 1.25, 1.48)), Vector3.ONE * 0.055, GOLD, 5, 8)
		k.blob(g, F(Vector3(sx * 2.28, 5.15, 1.86)), Vector3.ONE * 0.055, GOLD, 5, 8)
	for x: float in [0.334, 1.266]:
		_bead(k, Vector3(x, 1.25, TF_G), Vector3(x, 3.12, TF_G), r)
	for y: float in [1.886, 2.864]:
		_bead(k, Vector3(-1.78, y, TF_G), Vector3(-0.72, y, TF_G), r)
	for y: float in [3.996, 5.024]:
		for sx: float in [-1.0, 1.0]:
			_bead(k, Vector3(sx * 0.77, y, TF_U), Vector3(sx * 1.83, y, TF_U), r)
	for y: float in [5.445, 6.325]:
		_bead(k, Vector3(-0.95, y, TF_U), Vector3(0.45, y, TF_U), r)
	# windows: stained glass with gilt leading and a roundel
	for w: Array in WINS:
		var ny := 3 if float(w[3]) > 0.7 else 2
		_stained(k, w[0], w[1], w[2], w[3], 2, ny)
	# a winged cherub head on the bressumer over the door
	k.blob(g, F(Vector3(DOOR, 3.34, 1.93)), Vector3(0.09, 0.1, 0.06), GOLD, 7, 12)
	k.blob(g, F(Vector3(DOOR, 3.285, 1.982)), Vector3(0.03, 0.025, 0.018), GOLD, 4, 8)
	for sx: float in [-1.0, 1.0]:
		CH._wing(k, F(Vector3(DOOR + sx * 0.07, 3.33, 1.935)), Vector3(sx, 0, 0), 0.5)
	# gilt wing brackets up under the jetty, from the posts toward the bressumer
	for x: float in [-2.165, 0.249, 1.351, 2.165]:
		CH._wing(k, F(Vector3(x, 2.82, 1.53)), Vector3.BACK, 0.7)
	# the stack's cap: a gilt band round it
	var cy := 7.3
	var ca := [Vector3(0.42, cy, -3.296), Vector3(1.58, cy, -3.296), Vector3(1.58, cy, -2.45), Vector3(0.42, cy, -2.45)]
	for i in 4:
		k.bar(g, F(ca[i]), F(ca[(i + 1) % 4]), 0.022, GOLD, 8)


static func _bead(k, a: Vector3, b: Vector3, r: float) -> void:
	k.bar(k.st("gilt"), F(a), F(b), r, GOLD, 8)


# One verge's barge board turned into a wing: a gilt plate on the board's face, a row of feathers hanging under it
# (short at the apex, long and swept toward the eave at the tip). hi / lo: the board's middle line at the apex and the
# eave end (raw), out: the board's facing; the board is 5 cm thick.
static func _wing_verge(k, hi: Vector3, lo: Vector3, out: Vector3, t0: float, t1: float, n: int, l0: float, l1: float) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var g: SurfaceTool = k.st("gilt")
	var e := (lo - hi).normalized()           # toward the eave
	var side := Vector3(e.x, 0, e.z).normalized()
	var nrm := out.cross(e).normalized()
	if nrm.y > 0.0:
		nrm = -nrm                             # below the verge
	var face := 0.025
	var L := hi.distance_to(lo)
	var a := hi + e * L * t0
	var b := hi + e * L * t1
	var c := (a + b) * 0.5 + out * (face + 0.012)
	var sc := minf(1.0, L / 3.0)
	k.cbox(g, F(c), Vector3(a.distance_to(b), 0.2 * maxf(sc, 0.7), 0.016), 0.006, GOLD, Basis(e, -nrm, e.cross(-nrm)))
	for j in n:
		var f := float(j) / (n - 1)
		var t := lerpf(t0 + 0.06, t1 - 0.03, f)
		var root := hi + e * L * t + nrm * 0.07 * maxf(sc, 0.7)
		var ln := lerpf(l0, l1, f)
		var ang := deg_to_rad(lerpf(4.0, 38.0, f))
		var dir := side * sin(ang) - Vector3.UP * cos(ang)
		var p := root + dir * (ln * 0.5 - 0.03) + out * (face + 0.03 + 0.004 * j)
		var thin := out.rotated(dir, deg_to_rad(3.0 * (j % 4) - 4.5))
		var wide := thin.cross(dir).normalized()
		CH._ell(k, g, F(p), Basis(dir, wide, dir.cross(wide)), Vector3(ln * 0.5, 0.06 * maxf(sc, 0.75), 0.015), GOLD, 4, 9)


# The dormer's apex (the house's street gable): a turned gilt stem on the boards' crossing, an orb with a wing to either
# side, a spike rising through a halo tilted toward the street (held on six spokes), a bead on the spike's tip.
static func _orb_finial(k, at: Vector3) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var g: SurfaceTool = k.st("gilt")
	var b := F(at)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.085, 0.0], [0.085, 0.05, null, true], [0.05, 0.12], [0.035, 0.26], [0.06, 0.31, null, true], [0.0, 0.34]], 14, b)
	var orb := b + Vector3.UP * 0.41
	k.blob(g, orb, Vector3.ONE * 0.085, GOLD, 8, 14)
	k.torus(g, orb, Vector3.UP, 0.086, 0.012, GOLD, 20, 5)     # (a band round its waist)
	for sx: float in [-1.0, 1.0]:
		CH._wing(k, orb + Vector3(sx * 0.06, -0.02, 0), Vector3(sx, 0, 0), 0.7)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.026, 0.0], [0.0, 0.46]], 8, orb + Vector3.UP * 0.07)
	var hc := orb + Vector3.UP * 0.3
	var ax := Vector3(0, cos(deg_to_rad(28.0)), sin(deg_to_rad(28.0)))
	var big := 0.18
	k.torus(g, hc, ax, big, 0.024, GOLD, 26, 5)
	var u1 := ax.cross(Vector3.RIGHT).normalized()
	var u2 := ax.cross(u1).normalized()
	for i in 6:
		var th := TAU * i / 6.0 + PI / 6.0
		var d := u1 * cos(th) + u2 * sin(th)
		k.bar(g, hc + d * 0.008, hc + d * (big - 0.01), 0.008, GOLD, 5)
	k.blob(g, orb + Vector3.UP * 0.52, Vector3.ONE * 0.028, GOLD, 4, 6)


# A side gable's apex: a short turned stem, a ball, a thin rod and an eight-pointed gilt star facing the street.
static func _star_finial(k, at: Vector3) -> void:
	var g: SurfaceTool = k.st("gilt")
	var b := F(at)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.07, 0.0], [0.07, 0.04, null, true], [0.04, 0.1], [0.03, 0.2], [0.0, 0.22]], 12, b)
	k.blob(g, b + Vector3.UP * 0.26, Vector3.ONE * 0.055, GOLD, 6, 10)
	k.bar(g, b + Vector3.UP * 0.3, b + Vector3.UP * 0.5, 0.014, GOLD, 6)
	var sc := b + Vector3.UP * 0.56
	k.blob(g, sc, Vector3(0.05, 0.05, 0.03), GOLD, 6, 10)
	for i in 8:
		var d := Vector3.UP.rotated(Vector3.BACK, TAU * i / 8.0)
		var ln := 0.22 if i % 2 == 0 else 0.12
		var rr := 0.028 if i % 2 == 0 else 0.02
		var y := d
		var z := Vector3.BACK
		k.lathe(g, [[0.0, 0.0, GOLD], [rr, 0.0], [0.0, ln]], 6, sc + d * 0.03, Callable(), Basis(y.cross(z), y, z))


# A window's stained glass: a grid of quarries each split on a diagonal into two colours (a harlequin), just in front of
# the glazing frame, gilt leading over the joints, and a gilt roundel ring round a golden disc in the middle.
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
	var pal := [Color(0.36, 0.58, 0.96), Color(0.92, 0.36, 0.44), Color(0.97, 0.94, 0.84), Color(0.62, 0.42, 0.9), Color(0.4, 0.78, 0.66)]
	var P := func(x: float, y: float, d: float) -> Vector3: return F(at + u * x + Vector3.UP * y + out * d)
	for i in nx:
		for j in ny:
			var xa := lerpf(x0, x1, float(i) / nx)
			var xb := lerpf(x0, x1, float(i + 1) / nx)
			var ya := lerpf(y0, y1, float(j) / ny)
			var yb := lerpf(y0, y1, float(j + 1) / ny)
			var c1: Color = pal[(i + j * 2) % pal.size()]
			var c2: Color = pal[(i * 3 + j + 2) % pal.size()]
			if (i + j) % 2 == 0:
				k.tri(st, P.call(xa, ya, pz), P.call(xb, ya, pz), P.call(xb, yb, pz), c1, out)
				k.tri(st, P.call(xa, ya, pz), P.call(xb, yb, pz), P.call(xa, yb, pz), c2, out)
				k.bar(g, P.call(xa, ya, pz + 0.008), P.call(xb, yb, pz + 0.008), 0.0055, GOLD, 4, false)
			else:
				k.tri(st, P.call(xa, ya, pz), P.call(xb, ya, pz), P.call(xa, yb, pz), c1, out)
				k.tri(st, P.call(xb, ya, pz), P.call(xb, yb, pz), P.call(xa, yb, pz), c2, out)
				k.bar(g, P.call(xb, ya, pz + 0.008), P.call(xa, yb, pz + 0.008), 0.0055, GOLD, 4, false)
	for i in nx + 1:
		var x := lerpf(x0, x1, float(i) / nx)
		k.bar(g, P.call(x, y0 - 0.01, pz + 0.01), P.call(x, y1 + 0.01, pz + 0.01), 0.009, GOLD, 4)
	for j in ny + 1:
		var y := lerpf(y0, y1, float(j) / ny)
		k.bar(g, P.call(x0 - 0.01, y, pz + 0.012), P.call(x1 + 0.01, y, pz + 0.012), 0.009, GOLD, 4)
	# the roundel: a golden disc (a fan) a few mm in front of the quarries, its gilt ring over the leading
	var rc := minf(w, h) * 0.24
	var ym := h * 0.5
	var sun := Color(1.0, 0.82, 0.4)
	for q in 16:
		var a0 := TAU * q / 16.0
		var a1 := TAU * (q + 1) / 16.0
		k.tri(st, P.call(0.0, ym, pz + 0.004), P.call(cos(a0) * rc, ym + sin(a0) * rc, pz + 0.004), P.call(cos(a1) * rc, ym + sin(a1) * rc, pz + 0.004), sun, out)
	k.torus(g, P.call(0.0, ym, pz + 0.016), out, rc, 0.012, GOLD, 14, 4)
	k.blob(g, P.call(0.0, ym, pz + 0.016), Vector3.ONE * 0.022, GOLD, 4, 8)


# ================================================================ hell

static func _hell(k, rng: RandomNumberGenerator) -> void:
	# each side gable's boards run on past the apex into two crossed horns, sweeping out from the gable
	for gs: float in [-1.0, 1.0]:
		for s: float in [-1.0, 1.0]:
			var d := Vector2(-s * 0.7365, 0.6765)   # up the verge from the s side's eave (a, y)
			var c0 := Vector2(0, B_HI) - d * 0.62
			var c1 := Vector2(0, B_HI) + d * 0.3
			var c2 := Vector2(0, B_HI) + d * 0.62 + Vector2(-s * 0.42, 0.12)
			var ctl := [_gp(gs, c0.x, c0.y, 0), _gp(gs, c1.x, c1.y, 0.02 + s * 0.04), _gp(gs, c2.x, c2.y, 0.14), _gp(gs, -s * 0.62, 8.42, 0.36)]
			_horn(k, ctl, 0.02, 0.15, 0.32, BONE, 24, 10)
			# the board's eave end hooks down into a claw
			var e := Vector2(s * 0.7365, -0.6765)
			var lo := Vector2(s * B_A, B_LO)
			var q0 := lo - e * 0.18
			var q1 := lo + e * 0.14
			var q2 := lo + e * 0.24 + Vector2(0, -0.24)
			_horn(k, [_gp(gs, q0.x, q0.y, 0), _gp(gs, q1.x, q1.y, 0), _gp(gs, q2.x, q2.y, 0.04), _gp(gs, lo.x - s * 0.04, lo.y - 0.44, 0.08)], 0.02, 0.075, 0.3, BONE, 14, 8)
	# the dormer: its boards grow a pair of bull horns spreading up and out, claws at its eaves, a skull on its king stud
	for s: float in [-1.0, 1.0]:
		var e := Vector3(s * 0.7389, -0.6738, 0)
		var root := _dp(0, D_HI, 0) + e * 0.3
		_horn(k, [root, root + Vector3(s * 0.12, 0.2, 0.08), root + Vector3(s * 0.52, 0.44, 0.18), root + Vector3(s * 0.62, 0.95, 0.1)], 0.045, 0.12, 0.25, BONE, 20, 9)
		var lo := _dp(s * D_A, D_LO, 0)
		_horn(k, [lo - e * 0.11, lo + e * 0.08, lo + e * 0.14 + Vector3(0, -0.15, 0.025), lo + Vector3(-s * 0.025, -0.27, 0.05)], 0.015, 0.05, 0.3, BONE, 10, 7)
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	var sk: SurfaceTool = k.st("own_skull")
	CC._skull(sk, F(Vector3(DXC, 6.585, TF_U)), Vector3.BACK, 0.6, BONE, 2)
	# a backbone along the ridge: vertebrae, dorsal spines leaning out from the middle, ribs lying down both slopes
	var hs: SurfaceTool = k.st("own_bone")
	for i in 10:
		var x := -2.25 + 0.5 * i
		var f := sin(PI * (0.1 + 0.8 * i / 9.0))
		var c := Vector3(x, 7.475, ZC)
		k.blob(hs, F(c), Vector3(0.13, 0.065, 0.1), BONE.darkened(0.06), 5, 9)
		var ln := 0.24 + 0.26 * f
		var lean := signf(x) * ln * 0.35
		_horn(k, [c + Vector3(0, 0.0, 0), c + Vector3(lean * 0.1, ln * 0.4, 0.0), c + Vector3(lean * 0.5, ln * 0.75, 0.0), c + Vector3(lean, ln, 0)], 0.05, 0.05, 0.02, BONE, 6, 6)
		for s: float in [-1.0, 1.0]:
			if s > 0.0 and x > -1.5 and x < 1.0:
				continue   # (the dormer's roof is there)
			_rib(k, x, s)
	# the door: a skull keystone on the bressumer, tusks from the landing framing it
	CC._skull(sk, F(Vector3(DOOR, 3.33, ZBR)), Vector3.BACK, 1.0, BONE, 0)
	for s: float in [-1.0, 1.0]:
		_horn(k, [Vector3(DOOR + s * 0.58, 1.15, 1.63), Vector3(DOOR + s * 0.66, 2.3, 1.67), Vector3(DOOR + s * 0.62, 2.95, 1.67), Vector3(DOOR + s * 0.17, 3.12, 1.69)], 0.075, 0.075, 0.02, IVORY, 18, 9, true)
	# bone knee braces under the jetty: curved struts from the wall posts up into the bressumer's underside
	for x: float in [-2.13, -0.72, 1.8, 2.13]:
		_horn(k, [Vector3(x, 2.48, 1.47), Vector3(x, 2.86, 1.53), Vector3(x, 3.1, 1.63), Vector3(x, 3.26, 1.86)], 0.05, 0.06, 0.3, BONE, 12, 8)
	# the windows: maws
	for w: Array in WINS:
		_maw(k, w[0], w[1], w[2], w[3])
	# smouldering cracks in the charred timber
	var bf := Vector3.BACK
	_crack(k, rng, Vector3(-2.2, 3.33, ZBR), Vector3(0.5, 3.33, ZBR), Vector3.UP, bf, 0.05)
	_crack(k, rng, Vector3(1.1, 3.33, ZBR), Vector3(2.2, 3.33, ZBR), Vector3.UP, bf, 0.05)
	for gs: float in [-1.0, 1.0]:
		for s: float in [-1.0, 1.0]:
			var e := Vector3(0, -0.6765, s * 0.7365)
			var hi := _gp(gs, 0, B_HI, 0.025)
			var acr := Vector3(gs, 0, 0).cross(e).normalized()
			_crack(k, rng, hi + e * 0.9, hi + e * 3.0, acr, Vector3(gs, 0, 0), 0.06)
		_crack(k, rng, Vector3(gs * 2.165, 1.45, TF_G), Vector3(gs * 2.165, 3.0, TF_G), Vector3.RIGHT, bf, 0.04)
		_crack(k, rng, Vector3(gs * 2.165, 3.7, TF_U), Vector3(gs * 2.165, 5.0, TF_U), Vector3.RIGHT, bf, 0.04)
		_crack(k, rng, Vector3(gs * 2.31, 1.285, 1.3), Vector3(gs * 2.31, 1.285, -2.3), Vector3.UP, Vector3(gs, 0, 0), 0.04)
		var de := Vector3(gs * 0.7389, -0.6738, 0)
		_crack(k, rng, _dp(0, D_HI, 0.025) + de * 0.35, _dp(0, D_HI, 0.025) + de * 1.15, Vector3(-de.y, de.x, 0), bf, 0.03)
	_crack(k, rng, Vector3(-2.2, 1.285, TF_G), Vector3(0.2, 1.285, TF_G), Vector3.UP, bf, 0.04)


# A rib from the vertebra at x down the slope on side s (+1 front): lifted off the slates by a little arch, curling a
# touch toward the nearer gable, tapering to a point that rests on the slates.
static func _rib(k, x: float, s: float) -> void:
	var nrm := Vector3(0, 0.7367, s * 0.6762)
	var N := 8
	var pts := []
	var radii := []
	var cols := []
	var out := signf(x) if absf(x) > 0.1 else 1.0
	for i in N + 1:
		var t := float(i) / N
		var a := s * (0.06 + 0.78 * t)
		var y := YR - SLOPE * (absf(a) - 0.01)
		var r := lerpf(0.045, 0.014, t) if i < N else 0.0
		var lift := 0.012 + r + 0.085 * sin(PI * minf(t * 1.12, 1.0))
		if i == 0:
			lift = 0.06
		pts.append(F(Vector3(x + out * 0.24 * pow(t, 1.5), y, ZC + a) + nrm * lift))
		radii.append(r)
		cols.append(BONE.lerp(BONE_TIP, smoothstep(0.55, 1.0, t) * 0.6))
	HH._tube(k.st("horn"), pts, radii, cols, 6)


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


# A maw window: bone fangs hanging from the opening's head (long ones at the sides, a short one in the middle), iron
# bars across, a bead of lava along the sill. at: the bottom middle on the plaster face, out: the wall's facing.
static func _maw(k, at: Vector3, out: Vector3, w: float, h: float) -> void:
	var u := Vector3.UP.cross(out).normalized()
	var ir: SurfaceTool = k.st("iron")
	var P := func(x: float, y: float, d: float) -> Vector3: return F(at + u * x + Vector3.UP * y + out * d)
	var R := func(x: float, y: float, d: float) -> Vector3: return at + u * x + Vector3.UP * y + out * d
	for x: float in [-w / 6.0, w / 6.0]:
		k.bar(ir, P.call(x, -0.01, -0.035), P.call(x, h + 0.01, -0.035), 0.016, IRON, 8)
	k.bar(ir, P.call(-w * 0.5 - 0.01, h * 0.55, -0.03), P.call(w * 0.5 + 0.01, h * 0.55, -0.03), 0.014, IRON, 8)
	k.bar(k.st("lava"), P.call(-w * 0.5 - 0.01, 0.022, -0.045), P.call(w * 0.5 + 0.01, 0.022, -0.045), 0.022, Color(1, 0.4, 0.1), 8)
	var fangs := [[-w * 0.36, 0.19], [w * 0.36, 0.19]]
	if w >= 0.65:
		fangs.append([0.0, 0.11])
	for fg: Array in fangs:
		var x: float = fg[0]
		var ln: float = fg[1] * minf(1.0, h / 0.8)
		var ix := -signf(x) * 0.015
		_horn(k, [R.call(x, h + 0.03, -0.045), R.call(x, h - ln * 0.3, -0.045), R.call(x + ix, h - ln * 0.7, -0.04), R.call(x + ix * 2.0, h - ln, -0.03)], 0.032, 0.032, 0.05, IVORY, 5, 5, true)


# A smouldering crack along a timber's face: a jagged glowing line, mostly sunk in the wood. Raw space.
static func _crack(k, rng: RandomNumberGenerator, a: Vector3, b: Vector3, across: Vector3, out: Vector3, jit: float) -> void:
	var n := maxi(3, int(a.distance_to(b) / 0.11))
	var pts := []
	for i in n + 1:
		var t := float(i) / n
		var j := rng.randf_range(-jit, jit) if i > 0 and i < n else 0.0
		pts.append(F(a.lerp(b, t) + across * j - out * 0.004))
	k.tube(k.st("ember"), pts, 0.012, Color(1, 0.45, 0.12), 5)
