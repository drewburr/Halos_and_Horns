# Heavenly / Hellish Blacksmith (holy_houses.gd calls build() and adjust(); see its header for the API).
# Base: medieval/building_blacksmith_blue (refined_village_a.gd `_blacksmith`): a framed workshop (slate roof, ridge
# along x, gables facing -x and +x) against a beehive forge with a square-then-round chimney, the forge mouth under a
# stone hood facing the street (+z). Positions are the builder's own numbers taken through its _fit (F below).
#
#   heaven  gilt verge strips with a fringe of gilt feathers hanging off each bargeboard (the gables' wings), a turned
#           gilt finial on each gable apex, gilt cresting on the ridge, gilt rolls on both eaves; on the chimney a gilt
#           band round the crown and a halo standing on two gilt posts over the flue; the forge mouth ringed in gilt,
#           its back glowing a soft holy gold behind gold flames; on the hood a sunburst on a sky-blue disc with a gilt
#           horseshoe; a gilt band round the dome's springing; three gilt horseshoes on nails beside the door.
#   hell    a pair of horns grown out of each gable's bargeboards at the apex, a spine of bone vertebrae along the
#           ridge, a crown of bone fangs round the chimney top; the forge mouth roaring (hell flames before a lava
#           back, a lava-glowing rim round the arch) under a relief skull keystone; an ember seam round the dome's
#           springing; two tusks framing the workshop door; on a charred batten beside it bone tongs and a chain,
#           each on its own iron hook.
# Everything stands on (or is sunk a little into) the face it belongs to; nothing lies in another face's plane.
# Buckets: "gilt", "paint", "iron", "ember", "lava", "horn" (only the core's UV-less _tube horns and tusks), "bone"
# (only the crypt's relief skull: its own vertex format), "own_bone" (Kit-built bone: spines, fangs, tongs),
# "own_holyglow" (the heavenly forge's back).
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")
const FlameFX = preload("res://scripts/flame_fx.gd")
const RM = preload("res://scripts/refined_models.gd")

const GOLD := Color(0.96, 0.8, 0.42)
const ENAMEL := Color(0.5, 0.7, 0.93)
const BONE := Color(0.86, 0.8, 0.68)
const TUSK := Color(0.9, 0.85, 0.72)
const TUSK_TIP := Color(0.55, 0.45, 0.3)
const IRON := Color(0.13, 0.11, 0.1)
const CHAR := Color(0.11, 0.08, 0.07)

# the workshop (builder numbers)
const X0 := -3.72
const X1 := -0.42
const ZC := -1.31            # the ridge line
const YR := 3.82
const HALF := 2.41           # ridge to eave, across
const YE := 2.4429           # the eave
const RIDGE_TOP := 3.885     # the ridge tiles' top
const BARGE_W := -3.83       # the bargeboards' middles (0.05 thick, 0.24 wide)
const BARGE_E := -0.37
# the forge
const FC := Vector3(1.72, 0.0, -1.12)
const RB := 2.12
const SC := Vector2(1.45, -1.32)   # the chimney
const MZ := 1.55                   # the hood's front face
const MX := 1.72                   # the mouth's middle
const M_R := 0.42                  # the mouth: 0.84 wide, floor 0.78, arch springing at 1.30, crown 1.72
const M_Y0 := 0.78
const M_SPRING := 1.30

static var _fire := {}
static var _own := {}


# The builder's numbers -> the fitted model (Models._raw scales the build onto the catalog box: probed Dec 17).
static func F(x: float, y: float, z: float) -> Vector3:
	return Vector3(x * 0.998836 - 0.012486, y * 1.000378 + 0.008767, z * 1.0015 + 0.070012)


static func material(bucket: String) -> Material:
	if not _own.has(bucket):
		match bucket:
			"own_holyglow":
				_own[bucket] = RM._glow(Color(1.0, 0.84, 0.5), 1.3)
			_:   # own_bone: as the core's bone
				_own[bucket] = RM._paint(Color.WHITE, 0.55, 0.0)
	return _own[bucket]


static func build(k, hv: bool, look: int) -> void:
	if hv:
		_heaven(k)
	else:
		_hell(k)


# The forge's fire: FlameFX cards on the coal bed in the mouth (gold for heaven, hell's palette for hell).
static func adjust(root: Node3D, hv: bool, _look: int) -> void:
	if not _fire.has(hv):
		var st := FlameFX.begin()
		FlameFX.bed(st, F(MX, 0.86, 1.27), 0.26, 0.11, 0.55 if hv else 0.85, 0.31, {"embers": 0.35 if hv else 0.9})
		_fire[hv] = st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "ForgeFire"
	mi.mesh = _fire[hv]
	mi.material_override = FlameFX.material("gold" if hv else "hell")
	FlameFX.dress(mi)
	root.add_child(mi)


# ---------------------------------------------------------------- shared

# A point on a bargeboard: gable at bx (its middle), side s (+1 the front verge), t metres down the verge from the
# apex, `up` metres across the board (toward its top edge), `out` metres out from the gable (ox = -1 west, +1 east).
static func _verge(bx: float, ox: float, s: float, t: float, up: float, out: float) -> Vector3:
	var hi := Vector2(ZC, YR - 0.1)
	var d := Vector2(s * (HALF + 0.02), (YE - 0.12) - (YR - 0.1)).normalized()   # (z, y) down the verge
	var n := Vector2(-d.y, d.x)                                                   # (z, y) across, toward the top
	if n.y < 0.0:
		n = -n
	var p := hi + d * t + n * up
	return F(bx + ox * out, p.y, p.x)


# The mouth's outline pushed out by `off`, at the hood face + dz: up the left jamb from y_lo, over the arch, down.
static func _arch_path(off: float, y_lo: float, dz: float) -> Array:
	var r := M_R + off
	var pts := [F(MX - r, y_lo, MZ + dz)]
	for i in 15:
		var a := PI - PI * i / 14.0
		pts.append(F(MX + cos(a) * r, M_SPRING + sin(a) * r, MZ + dz))
	pts.append(F(MX + r, y_lo, MZ + dz))
	return pts


# A glowing panel at the back of the mouth's reveal (1.5 cm in front of its dark fill), the opening less 1 cm.
static func _mouth_back(k, bucket: String, col: Color) -> void:
	var s: SurfaceTool = k.st(bucket)
	var z := MZ - 0.48 + 0.015
	var r := M_R - 0.01
	var ol := [F(MX - r, M_Y0 + 0.01, z), F(MX + r, M_Y0 + 0.01, z)]
	for i in 13:
		var a := PI * i / 12.0
		ol.append(F(MX + cos(a) * r, M_SPRING + sin(a) * r, z))
	var c := F(MX, 1.15, z)
	k.grp(s)
	for i in ol.size():
		k.tri(s, c, ol[i], ol[(i + 1) % ol.size()], col, Vector3.BACK)


# A horseshoe in the plane facing `face` (open end up), centre c, radius r, bar rb.
static func _horseshoe(k, s: SurfaceTool, c: Vector3, face: Vector3, r: float, rb: float, col: Color) -> void:
	var x := Vector3.UP.cross(face).normalized()
	var pts := []
	for i in 15:
		var a := deg_to_rad(125.0 + 290.0 * i / 14.0)
		pts.append(c + (x * cos(a) + Vector3.UP * sin(a)) * r)
	k.tube(s, pts, rb, col, 8)
	for e: int in [0, 14]:   # the heels: little calkins
		k.blob(s, pts[e], Vector3.ONE * rb * 1.25, col, 4, 8)


# A turned cone (fang, spine) from base b along `ax`, length h, base radius r.
static func _fang(k, s: SurfaceTool, b: Vector3, ax: Vector3, h: float, r: float, col: Color, tip: Color, n := 7) -> void:
	ax = ax.normalized()
	var x := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(ax)
	k.lathe(s, [[0.0, 0.0, col], [r, 0.0], [r * 0.82, h * 0.35], [r * 0.45, h * 0.7, col.lerp(tip, 0.5)], [0.0, h]], n, b, Callable(), Basis(x, ax, z))


# A tapering tube along a cubic Bezier (horns, tusks: the core's UV-less _tube, into "horn" only).
static func _curve_horn(k, ctl: Array, r0: float, c0: Color, c1: Color, n := 16, sides := 9) -> void:
	var pts := []
	var radii := []
	var cols := []
	for i in n + 1:
		var t := float(i) / n
		var u := 1.0 - t
		pts.append((ctl[0] as Vector3) * u * u * u + (ctl[1] as Vector3) * 3.0 * u * u * t + (ctl[2] as Vector3) * 3.0 * u * t * t + (ctl[3] as Vector3) * t * t * t)
		var rib := sin(t * 26.0) * (1.0 - t)
		radii.append(r0 * pow(1.0 - t, 0.8) * (1.0 + 0.05 * rib) if i < n else 0.0)
		cols.append(c0.lerp(c1, smoothstep(0.35, 0.97, t)).darkened(0.1 * maxf(-rib, 0.0)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# ---------------------------------------------------------------- heaven

static func _heaven(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	# the gables: a gilt strip along each bargeboard's top, a fringe of gilt feathers off its lower edge (longer toward
	# the eave: a wing laid along the verge), a turned finial on the apex
	for gb: Array in [[BARGE_W, -1.0], [BARGE_E, 1.0]]:
		var bx: float = gb[0]
		var ox: float = gb[1]
		for s: float in [-1.0, 1.0]:
			var a := _verge(bx, ox, s, 0.06, 0.09, 0.035)
			var b := _verge(bx, ox, s, 2.78, 0.09, 0.035)
			var along := (b - a).normalized()
			var across := (_verge(bx, ox, s, 1.0, 0.2, 0.033) - _verge(bx, ox, s, 1.0, 0.0, 0.033)).normalized()
			k.cbox(g, (a + b) * 0.5, Vector3((b - a).length(), 0.05, 0.016), 0.004, GOLD, Basis(along, across, along.cross(across)))
			for i in 10:
				var t := 0.36 + i * 0.25
				var ln := lerpf(0.28, 0.7, pow(float(i) / 9.0, 1.3))
				var root := _verge(bx, ox, s, t, -0.05, 0.025 + 0.02 + (i % 2) * 0.006)
				var down := -across
				var dir := (down * cos(deg_to_rad(45.0)) + along * sin(deg_to_rad(45.0))).normalized()
				var thin := Vector3(ox, 0, 0).rotated(dir, deg_to_rad(4.0 if i % 2 == 0 else -4.0))
				var wide := thin.cross(dir).normalized()
				thin = dir.cross(wide).normalized()
				CH._ell(k, g, root + dir * ln * 0.5, Basis(dir, wide, thin), Vector3(ln * 0.5, 0.075, 0.016), GOLD, 3, 8)
			# a row of short coverts over the primaries' roots, in the gaps (in front of them, turned another way)
			for i in 9:
				var t := 0.49 + i * 0.25
				var ln := lerpf(0.2, 0.34, float(i) / 8.0)
				var root := _verge(bx, ox, s, t, -0.03, 0.025 + 0.05)
				var dir := (-across * cos(deg_to_rad(28.0)) + along * sin(deg_to_rad(28.0))).normalized()
				var thin := Vector3(ox, 0, 0).rotated(dir, deg_to_rad(-7.0 if i % 2 == 0 else 7.0))
				var wide := thin.cross(dir).normalized()
				thin = dir.cross(wide).normalized()
				CH._ell(k, g, root + dir * ln * 0.5, Basis(dir, wide, thin), Vector3(ln * 0.5, 0.065, 0.014), GOLD.lightened(0.06), 3, 8)
		# the apex finial: a boss on the boards' meeting, a stem, a ball
		var top := _verge(bx, ox, 1.0, 0.0, 0.1, 0.0)
		top = Vector3(F(bx, 0, 0).x, top.y, F(0, 0, ZC).z)
		k.lathe(g, [[0.0, 0.0, GOLD], [0.07, 0.0], [0.06, 0.06, null, true], [0.03, 0.12], [0.025, 0.3], [0.0, 0.31]], 10, top - Vector3.UP * 0.02)
		k.blob(g, top + Vector3.UP * 0.36, Vector3.ONE * 0.065, GOLD, 5, 10)
	# the ridge: gilt cresting (a ball on a stem every ~45 cm, set into the ridge tiles)
	for i in 8:
		var p := F(lerpf(-3.62, -0.6, i / 7.0), RIDGE_TOP - 0.02, ZC)
		k.lathe(g, [[0.0, 0.0, GOLD], [0.045, 0.0], [0.02, 0.09], [0.0, 0.1]], 8, p)
		k.blob(g, p + Vector3.UP * 0.14, Vector3.ONE * (0.05 if i % 2 == 0 else 0.04), GOLD, 4, 8)
	# gilt rolls along both eaves (half sunk in the slates' edge)
	for s: float in [-1.0, 1.0]:
		var ez := ZC + s * (HALF - 0.017)
		k.bar(g, F(X0 - 0.08, YE - 0.038, ez), F(X1 + 0.02, YE - 0.038, ez), 0.03, GOLD, 10)
	# the chimney: a gilt band round the crown, a halo standing on two posts over the flue
	var cc := F(SC.x, 0.0, SC.y)
	k.lathe(g, [[0.53, 5.7 + 0.009, GOLD], [0.548, 5.72 + 0.009], [0.555, 5.78 + 0.009], [0.548, 5.84 + 0.009], [0.53, 5.86 + 0.009]], 28, Vector3(cc.x, 0, cc.z))
	var hy := 5.9 + 0.009 + 0.46
	for sx: float in [-1.0, 1.0]:
		var foot := Vector3(cc.x + sx * 0.44, 5.9 + 0.009, cc.z)
		k.lathe(g, [[0.0, -0.01, GOLD], [0.055, -0.01], [0.05, 0.04, null, true], [0.025, 0.08], [0.0, 0.09]], 10, foot)
		k.bar(g, foot, Vector3(foot.x, hy, foot.z), 0.022, GOLD, 8)
	k.torus(g, Vector3(cc.x, hy, cc.z), Vector3.BACK, 0.44, 0.04, GOLD, 32, 6)
	k.blob(g, Vector3(cc.x, hy + 0.44 + 0.05, cc.z), Vector3.ONE * 0.06, GOLD, 5, 10)
	# the dome: a gilt band at its springing (on the cornice's edge)
	var fc := F(FC.x, 1.255, FC.z)
	k.torus(g, fc, Vector3.UP, RB - 0.005, 0.032, GOLD, 56, 5)
	# the forge mouth: a gilt roll round the opening, its back a soft holy gold, gold flames (adjust)
	k.tube(g, _arch_path(0.06, M_Y0 + 0.06, 0.012), 0.03, GOLD, 8)
	_mouth_back(k, "own_holyglow", Color(1.0, 0.9, 0.7))
	# the sign on the hood: a sky-blue enamel disc, gilt rays round it, a gilt horseshoe on it
	var sc := F(MX, 2.14, MZ)
	var fb := Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN)   # (a lathe turned to face +z)
	k.lathe(k.st("paint"), [[0.0, -0.01, ENAMEL], [0.15, -0.01], [0.155, 0.025, null, true], [0.14, 0.04], [0.0, 0.04]], 24, sc, Callable(), fb)
	k.lathe(g, [[0.15, 0.0, GOLD], [0.168, 0.012], [0.168, 0.03], [0.15, 0.046]], 24, sc, Callable(), fb)
	for i in 16:
		var a := TAU * i / 16.0 + PI * 0.5
		var dir := Vector3(cos(a), sin(a), 0.0)
		var ln := 0.13 if i % 2 == 0 else 0.08
		CH._ell(k, g, sc + dir * (0.175 + ln * 0.5) + Vector3.BACK * 0.002, Basis(dir, Vector3(-dir.y, dir.x, 0.0), Vector3.BACK), Vector3(ln * 0.5, 0.022, 0.012), GOLD, 3, 6)
	_horseshoe(k, g, sc + Vector3.BACK * 0.048 + Vector3.UP * 0.005, Vector3.BACK, 0.085, 0.017, GOLD)
	# three gilt horseshoes on gilt nails in the bay right of the door
	for e: Array in [[-1.27, 1.93], [-1.0, 2.04], [-0.73, 1.93]]:
		var c := F(e[0], e[1], 1.0 + 0.033)
		_horseshoe(k, g, c, Vector3.BACK, 0.075, 0.015, GOLD)
		var ny := float(e[1]) - 0.075 + 0.015 + 0.009
		k.bar(g, F(e[0], ny, 0.985), F(e[0], ny, 1.058), 0.007, GOLD, 6)
		k.blob(g, F(e[0], ny, 1.06), Vector3(0.014, 0.014, 0.006), GOLD, 4, 8)


# ---------------------------------------------------------------- hell

static func _hell(k) -> void:
	var bn: SurfaceTool = k.st("own_bone")
	var ir: SurfaceTool = k.st("iron")
	# the gables: two horns out of the bargeboards just under the apex, curling up and out, black-tipped
	for gb: Array in [[BARGE_W, -1.0], [BARGE_E, 1.0]]:
		var bx: float = gb[0]
		var ox: float = gb[1]
		for s: float in [-1.0, 1.0]:
			var root := _verge(bx, ox, s, 0.3, 0.0, 0.045)
			var o := Vector3(ox, 0, 0)
			var side := Vector3(0, 0, s)
			_curve_horn(k, [root - o * 0.05 + side * -0.04, root + Vector3.UP * 0.3 + side * 0.12 + o * 0.05,
				root + Vector3.UP * 0.62 + side * 0.55 + o * 0.12, root + Vector3.UP * 1.05 + side * 0.36 + o * 0.16], 0.095, HH.HORN, HH.HORN_TIP, 18, 9)
	# the ridge: a spine of vertebrae, each with a bone spike leaning west, tallest in the middle
	for i in 10:
		var t := i / 9.0
		var p := F(lerpf(-3.6, -0.62, t), RIDGE_TOP - 0.022, ZC)
		var col := BONE.darkened(0.06 * (i % 2))
		k.lathe(bn, [[0.0, 0.0, col], [0.07, 0.0], [0.082, 0.03], [0.06, 0.06], [0.0, 0.065]], 8, p)
		var h := 0.2 + 0.26 * sin(PI * (0.1 + 0.8 * t))
		_fang(k, bn, p + Vector3.UP * 0.03, Vector3(-0.22, 1.0, 0.0), h, 0.045, col, HH.HORN_TIP, 7)
	# the chimney: a crown of bone fangs round its top, leaning out
	var cc := F(SC.x, 0.0, SC.y)
	for i in 7:
		var a := TAU * i / 7.0 + 0.3
		var rad := Vector3(cos(a), 0, sin(a))
		var b := Vector3(cc.x, 5.9 + 0.009 - 0.02, cc.z) + rad * 0.43
		var ax := Vector3.UP.rotated(Vector3.UP.cross(rad).normalized(), 0.28)
		_fang(k, bn, b, ax, 0.3 + 0.08 * (i % 2), 0.065, BONE, HH.HORN_TIP, 7)
	# the dome: a seam of embers at its springing
	k.torus(k.st("ember"), F(FC.x, 1.255, FC.z), Vector3.UP, RB - 0.003, 0.022, Color(1.0, 0.45, 0.15), 56, 5)
	# the forge mouth: a lava back behind hell's flames (adjust), a lava rim round the opening, a skull keystone
	_mouth_back(k, "lava", Color(1.0, 0.55, 0.25))
	k.tube(k.st("lava"), _arch_path(0.035, M_Y0 + 0.05, 0.006), 0.02, Color(1.0, 0.5, 0.2), 8)
	load("res://scripts/crooked_crypt.gd")._skull(k.st("bone"), F(MX, 2.03, MZ), Vector3.BACK, 1.45, Color(0.84, 0.79, 0.68), 0)
	# the workshop door: two tusks out of the ground either side, curving in over it
	for e: Array in [[-2.74, 1.0], [-1.4, -1.0]]:
		var x0: float = e[0]
		var inw: float = e[1]
		_curve_horn(k, [F(x0, -0.06, 1.17), F(x0 - inw * 0.06, 1.1, 1.23), F(x0 + inw * 0.02, 1.95, 1.25), F(x0 + inw * 0.36, 2.3, 1.2)], 0.085, TUSK, TUSK_TIP, 16, 9)
	# beside it a charred batten across the two posts, two iron J-hooks: bone tongs on one, a chain on the other
	k.board(k.st("paint"), F(-1.0, 2.12, 1.078), Vector3(0.98, 0.1, 0.045), CHAR)
	for hx: float in [-1.22, -0.8]:
		var hp := [F(hx, 2.12, 1.08), F(hx, 2.12, 1.14), F(hx, 2.09, 1.165), F(hx, 2.05, 1.17), F(hx, 2.025, 1.18), F(hx, 2.03, 1.205), F(hx, 2.06, 1.215)]
		k.tube(ir, hp, 0.011, IRON, 6)
	# the tongs: a ring over the hook, two bone reins down to an iron rivet, short curved jaws
	var tc := F(-1.22, 2.0, 1.18)
	k.torus(bn, tc, Vector3.RIGHT, 0.028, 0.008, BONE, 12, 5)
	var piv := F(-1.22, 1.62, 1.18)
	for sx: float in [-1.0, 1.0]:
		var top := tc + Vector3(sx * 0.012, -0.024, 0.0)
		k.tube(bn, [top, top.lerp(piv, 0.5) + Vector3(sx * 0.022, 0, 0), piv + Vector3(sx * 0.006, 0.0, sx * 0.006)], 0.011, BONE.darkened(0.04 * (sx + 1.0)), 6)
		k.tube(bn, [piv + Vector3(-sx * 0.006, 0.0, sx * 0.006), piv + Vector3(-sx * 0.03, -0.08, sx * 0.006), piv + Vector3(-sx * 0.012, -0.16, sx * 0.006)], 0.012, BONE, 6)
	k.lathe(ir, [[0.0, -0.022, IRON], [0.018, -0.022], [0.02, -0.012], [0.02, 0.012], [0.018, 0.022], [0.0, 0.022]], 8, piv, Callable(), Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN))
	# the chain: links turned alternately, ending in a bone hook
	var cy := 2.0
	for i in 9:
		var lc := F(-0.8, cy, 1.18)
		k.torus(ir, lc, Vector3.RIGHT if i % 2 == 0 else Vector3.BACK, 0.024, 0.0065, IRON, 10, 4)
		cy -= 0.04
	var hb := F(-0.8, cy + 0.01, 1.18)
	k.tube(bn, [hb, hb + Vector3(0, -0.07, 0), hb + Vector3(0, -0.12, 0.03), hb + Vector3(0, -0.1, 0.07), hb + Vector3(0, -0.06, 0.075)], 0.012, BONE, 6)
