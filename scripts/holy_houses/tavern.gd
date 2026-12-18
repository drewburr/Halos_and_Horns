# Heavenly / Hellish Tavern: this pair's own dressing (holy_houses.gd calls build() and adjust(); see its header).
# Base: medieval/building_tavern_blue (refined_village_a.gd `_tavern`, "the great tun"): a stone undercroft with steps
# up to the door, a framed and plastered ground floor, a deck with a giant cask (the tun) lying along z on oak saddles,
# a shingled lean-to on the right (+x), and a little cask hung from an iron bracket on the lean-to's front post as the
# inn sign. There are no gables: the tun's round front head is the building's face, the lean-to's verges its barges.
# Heaven: the tun's front head carries a gilt winged halo (the boss its jewel) with a sunburst above and below it, a
# gilt bead round both chimes and a sunburst on the back head; a standing halo finial on the tun's crown and on the
# deck's left corners; leaded stained glass in every window; gilt beads along the frame's sole and wall plates; a
# feather frieze with a little halo on the deck's edge over the door; the lean-to's verges hung with gilt feathers
# (wing barge boards); the sign a gilt winged goblet under a halo on the bracket's tip.
# Hell: a great skull set in the tun's front head between two horns grown out of its rim, a smaller skull on the back
# head; a spine of vertebrae with raked dorsal spines along the tun's crown; horns grown along both lean-to verges,
# hooking up past the eave; bone bars over the lava-lit windows, skulls over the front ones; a skull keystone over the
# door between two tusks rising from the landing; the sign's bracket sheathed in bone, a horned iron goblet of lava
# hung from it on chains.
# All coordinates are the builder's (raw) and go through F() onto the fitted model (_fit scales it by under 1 %).
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

# _fit's scale and shift for this model (measured on the built model, Dec 17)
const SX := 1.001425
const SY := 1.008699
const SZ := 1.003011
const OX := -0.010014
const OZ := -0.015045

# the builder's numbers (refined_village_a.gd _tavern)
const FY := 1.15
const X0 := -2.95
const X1 := 1.35
const Z0 := -2.4
const Z1 := 2.25
const UY := 3.45            # the deck's underside (FY + G); its top UY + 0.15, its front edge Z1 + 0.15
const TC := Vector3(-0.8, 5.88, -0.15)
const TL := 5.5
const RMID := 2.42
const REND := 2.2
const HZ := 2.48            # the front head's boards (the chime's face at 2.6)
const HZB := -2.78          # the back head's
const BANDS := [-1.55, 0.9] # the tun's iron bands (0.55 wide, ~4 cm proud with their studs)
const BP := Vector3(3.3, 3.75, 2.42)   # the sign bracket's root on the lean-to's front post
const DOOR_X := -0.71
const VZ := [2.71, -3.01]  # the lean-to's verges (front, back)

const GOLD := Color(0.96, 0.8, 0.42)
const BONE := Color(0.86, 0.8, 0.68)
const TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)

static var _cache := {}


static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * SX + OX, p.y * SY, p.z * SZ + OZ)


static func _CH() -> GDScript:
	return load("res://scripts/cloud_houses.gd")


static func build(k, hv: bool, look: int) -> void:
	if hv:
		_heaven(k)
	else:
		_hell(k)


# the tun's radius at z (its staves)
static func _rt(z: float) -> float:
	var t := (z - TC.z + TL * 0.5) / TL
	return REND + (RMID - REND) * (1.0 - pow(2.0 * t - 1.0, 2.0))


# the tun's top at z, over the bands' studs where they are
static func _crown(z: float) -> float:
	var y := TC.y + _rt(z)
	for b: float in BANDS:
		if absf(z - b) < 0.31:
			y += 0.045
	return y


# the lean-to roof's verge line (its top) at x
static func _verge_y(x: float) -> float:
	return 4.5 + (3.52 - x) * 0.6 / 2.14


# Every glazed window: [origin (the wall's start, at FY), along, out, [x0, x1, y0, y1]] (the glass 0.13 behind the face)
static func _windows() -> Array:
	var W := X1 - X0
	var D := Z1 - Z0
	var f := Vector3(X0, FY, Z1)
	var b := Vector3(X1, FY, Z0)
	var l := Vector3(X0, FY, Z0)
	return [
		[f, Vector3.RIGHT, Vector3.BACK, [0.45, 1.15, 0.85, 1.6]],
		[f, Vector3.RIGHT, Vector3.BACK, [W - 1.05, W - 0.35, 0.85, 1.6]],
		[b, Vector3.LEFT, Vector3.FORWARD, [1.4, 2.2, 0.85, 1.6]],
		[l, Vector3.BACK, Vector3.LEFT, [1.0, 1.7, 0.85, 1.6]],
		[l, Vector3.BACK, Vector3.LEFT, [D - 1.7, D - 1.0, 0.85, 1.6]],
	]


static func _hash(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


# ---------------------------------------------------------------- shared little makers

# A flat plate of the outline pts (fitted, star-shaped round its middle, in a plane facing nrm), th thick.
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


# A smooth curve through the control points (Catmull-Rom), `per` samples a span.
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


# A horn (tusk, spine) along RAW control points, radius r(t) from `rad` = [t, r] stops, bone going dark toward the tip
# from `dark` on (1: never), ribbed if `rib`. Into the core's "horn" bucket (UV-less tubes only).
static func _horn(k, ctl_raw: Array, rad: Array, sides: int, per := 3, dark := 0.55, rib := true, col := BONE) -> void:
	var pts := _curve(ctl_raw.map(func(p: Vector3) -> Vector3: return F(p)), per)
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


# A feather: a flattened ellipsoid from root (raw) along dir, lying on a face whose normal is n, `lift` off it.
static func _feather(k, s: SurfaceTool, root: Vector3, dir: Vector3, n: Vector3, ln: float, wd: float, th: float, lift: float, col: Color, lat := 4, lon := 10) -> void:
	var d := dir.normalized()
	var w := n.cross(d).normalized()
	var c := root + d * ln * 0.5 + n * (th + lift)
	_CH()._ell(k, s, F(c), Basis(d, w, n), Vector3(ln * 0.5, wd, th), col, lat, lon)


# A wing in relief on a face (normal n): its shoulder at root, spreading toward `side`, `up` the face's up.
static func _relief_wing(k, root: Vector3, side: Vector3, up: Vector3, n: Vector3, sc: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var prim := [[74.0, 0.52], [56.0, 0.78], [40.0, 0.98], [25.0, 1.1], [11.0, 1.1], [-3.0, 0.98], [-16.0, 0.8]]
	for j in prim.size():
		var a := deg_to_rad(float(prim[j][0]))
		var d := side * cos(a) + up * sin(a)
		_feather(k, g, root + d * 0.06 * sc, d, n, float(prim[j][1]) * sc, 0.085 * sc, 0.028 * sc, 0.006 + 0.005 * j, GOLD.darkened(0.05 * (j % 2)))
	var cov := [[62.0, 0.36], [42.0, 0.44], [22.0, 0.48], [3.0, 0.44], [-13.0, 0.34]]
	for j in cov.size():
		var a := deg_to_rad(float(cov[j][0]))
		var d := side * cos(a) + up * sin(a)
		_feather(k, g, root + d * 0.04 * sc, d, n, float(cov[j][1]) * sc, 0.075 * sc, 0.026 * sc, 0.05 * sc + 0.004 * j, GOLD.lightened(0.04))
	_CH()._ell(k, g, F(root + n * 0.075 * sc), Basis(side, up, n), Vector3(0.16, 0.12, 0.05) * sc, GOLD, 5, 10)


# Rays of a sunburst on a face (normal n, up `up`): from radius r0 to the given lengths, at the given angles (degrees
# from `side`).
static func _rays(k, c: Vector3, side: Vector3, up: Vector3, n: Vector3, r0: float, angles: Array, long: float, short: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	for i in angles.size():
		var a := deg_to_rad(float(angles[i]))
		var d := side * cos(a) + up * sin(a)
		var p := d.cross(n).normalized()
		var L := long if i % 2 == 0 else short
		var b := c + d * r0
		var hw := 0.075 if i % 2 == 0 else 0.06
		var pts := [b - p * hw, b + d * (L - r0) * 0.7 - p * hw * 0.25, b + d * (L - r0), b + d * (L - r0) * 0.7 + p * hw * 0.25, b + p * hw]
		_plate(k, g, pts.map(func(q: Vector3) -> Vector3: return F(q + n * (0.014 + 0.003 * (i % 2)))), 0.018, GOLD.darkened(0.06 * (i % 2)), n)


# A gilt finial with a halo standing on its ball, facing +z: at = its foot (raw), sc its size.
static func _halo_finial(k, at: Vector3, sc: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var a := F(at)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.17 * sc, 0.0], [0.16 * sc, 0.05 * sc], [0.09 * sc, 0.12 * sc, null, true], [0.05 * sc, 0.2 * sc], [0.04 * sc, 0.34 * sc], [0.0, 0.36 * sc]], 14, a)
	var ball := a + Vector3.UP * 0.44 * sc
	k.blob(g, ball, Vector3.ONE * 0.09 * sc, GOLD, 6, 12)
	var R := 0.3 * sc
	var rr := 0.035 * sc
	var c := ball + Vector3.UP * (0.09 * sc + 0.06 * sc + R + rr)
	k.bar(g, ball + Vector3.UP * 0.07 * sc, c - Vector3.UP * (R + rr * 0.3), 0.022 * sc, GOLD, 8)
	k.torus(g, c, Vector3.BACK, R, rr, GOLD, 32 if sc > 0.8 else 22, 6 if sc > 0.8 else 5)
	# a little star in the ring: four spokes and a bead
	for i in 4:
		var d := Vector3(cos(PI * 0.25 + PI * 0.5 * i), sin(PI * 0.25 + PI * 0.5 * i), 0.0)
		k.bar(g, c, c + d * (R - rr * 0.5), 0.009 * sc, GOLD, 5)
	k.blob(g, c, Vector3.ONE * 0.04 * sc, GOLD, 5, 10)


# Bone made with the kit (UVs): a shaft from a to b (raw) with knuckles at both ends.
static func _bone(k, a: Vector3, b: Vector3, r: float, knob := 1.6) -> void:
	var s: SurfaceTool = k.st("own_bone")
	var d := (b - a).normalized()
	var pts := []
	for i in 7:
		pts.append(F(a.lerp(b, i / 6.0)))
	k.tube(s, pts, r, BONE.darkened(0.04), 8, false)
	for e: Vector3 in [a, b]:
		var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		for sg: float in [-1.0, 1.0]:
			k.blob(s, F(e + side * sg * r * 0.55), Vector3.ONE * r * knob * 0.72, BONE, 4, 6)


static func _skull(k, c: Vector3, face: Vector3, sz: float, variant: int) -> void:
	load("res://scripts/crooked_crypt.gd")._skull(k.st("own_skull"), F(c), face, sz, Color(0.86, 0.8, 0.68), variant)


# ---------------------------------------------------------------- heaven

static func _heaven(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var C := Vector3(TC.x, TC.y, HZ)
	# the front head: a halo round the boss, wings to either side, rays above and below (the lower ones over the door)
	k.torus(g, F(C + Vector3.BACK * 0.05), Vector3.BACK, 0.62, 0.045, GOLD, 48, 6)
	for s: float in [-1.0, 1.0]:
		_relief_wing(k, C + Vector3(s * 0.72, 0.1, 0.0), Vector3(s, 0, 0), Vector3.UP, Vector3.BACK, 1.0)
	_rays(k, C, Vector3.RIGHT, Vector3.UP, Vector3.BACK, 0.72, [60.0, 75.0, 90.0, 105.0, 120.0], 1.55, 1.25)
	_rays(k, C, Vector3.RIGHT, Vector3.UP, Vector3.BACK, 0.72, [240.0, 255.0, 270.0, 285.0, 300.0], 1.6, 1.3)
	# the back head: a halo and a full sunburst round a gilt boss
	var B := Vector3(TC.x, TC.y, HZB)
	k.torus(g, F(B + Vector3.FORWARD * 0.05), Vector3.BACK, 0.55, 0.045, GOLD, 40, 6)
	var ring := []
	for i in 16:
		ring.append(11.25 + 22.5 * i)
	_rays(k, B, Vector3.LEFT, Vector3.UP, Vector3.FORWARD, 0.66, ring, 1.6, 1.2)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.3, 0.0], [0.3, 0.04], [0.22, 0.08], [0.08, 0.1], [0.0, 0.1]], 20, F(B), Callable(), Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.DOWN))
	# gilt beads round both chimes (their faces run from r 2.08 to 2.2)
	for e: Array in [[TC.z + TL * 0.5, 1.0], [TC.z - TL * 0.5, -1.0]]:
		k.torus(g, F(Vector3(TC.x, TC.y, float(e[0]) + float(e[1]) * 0.012)), Vector3.BACK, 2.14, 0.034, GOLD, 60, 5)
	# a standing halo on the tun's crown (between the bands), smaller ones on the deck's left corners
	_halo_finial(k, Vector3(TC.x, TC.y + RMID - 0.03, -0.3), 1.0)
	for z: float in [Z1 + 0.02, Z0 - 0.02]:
		_halo_finial(k, Vector3(X0 - 0.02, UY + 0.15 - 0.01, z), 0.55)
	for w: Array in _windows():
		_stained(k, w[0], w[1], w[2], w[3])
	_frame_beads(k)
	_door_frieze(k)
	for vz: float in VZ:
		_wing_barge(k, vz, 1.0 if vz > 0.0 else -1.0)
	_holy_sign(k)


# Gilt beads along the frame's sole plate (its top edge) and wall plate (its bottom edge) on the front, left and back
# (the right is under the lean-to). The timbers' faces stand 6 cm proud of the plaster.
static func _frame_beads(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	for y: float in [FY + 0.17, FY + 2.3 - 0.17]:
		k.tube(g, [F(Vector3(X0, y, Z1 + 0.06)), F(Vector3(X1, y, Z1 + 0.06))], 0.017, GOLD, 6)
		k.tube(g, [F(Vector3(X0 - 0.06, y, Z0)), F(Vector3(X0 - 0.06, y, Z1))], 0.017, GOLD, 6)
		k.tube(g, [F(Vector3(X0, y, Z0 - 0.06)), F(Vector3(X1, y, Z0 - 0.06))], 0.017, GOLD, 6)


# Over the door, on the deck's front edge (z Z1 + 0.15, y UY..UY + 0.15): a little halo with a spread of feathers to
# either side, and a gilt bead along the edge's top.
static func _door_frieze(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var z := Z1 + 0.15
	var yc := UY + 0.075
	k.torus(g, F(Vector3(DOOR_X, yc, z + 0.016)), Vector3.BACK, 0.05, 0.013, GOLD, 16, 5)
	for s: float in [-1.0, 1.0]:
		for i in 6:
			var root := Vector3(DOOR_X + s * (0.08 + 0.11 * i), yc + (0.012 if i % 2 == 0 else -0.012), z)
			var d := Vector3(s, -0.12 if i % 2 == 0 else 0.1, 0)
			_feather(k, g, root, d, Vector3.BACK, 0.2 - 0.012 * i, 0.034, 0.011, 0.003 + 0.002 * (i % 2), GOLD.darkened(0.05 * (i % 2)), 3, 6)
	k.tube(g, [F(Vector3(X0 - 0.15, UY + 0.15, z)), F(Vector3(X1 + 0.02, UY + 0.15, z))], 0.016, GOLD, 6)
	# a gilt arch over the door's round head, standing on the posts beside it and touching the wall plate at its crown
	var arc := []
	for i in 25:
		var a := PI * i / 24.0
		arc.append(F(Vector3(DOOR_X + cos(a) * 0.56, FY + 1.6 + sin(a) * 0.56, Z1 + 0.085)))
	k.tube(g, arc, 0.024, GOLD, 8)
	for s: float in [-1.0, 1.0]:
		k.blob(g, F(Vector3(DOOR_X + s * 0.56, FY + 1.6, Z1 + 0.085)), Vector3(0.045, 0.03, 0.045), GOLD, 4, 8)
	k.blob(g, F(Vector3(DOOR_X, FY + 2.16, Z1 + 0.09)), Vector3(0.05, 0.05, 0.03), GOLD, 5, 10)


# The lean-to's verge (z vz, out sz) as a wing: a gilt bead along it and feathers hanging from it, short at the top,
# long at the eave, sweeping down and out.
static func _wing_barge(k, vz: float, sz: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var z := vz + sz * 0.06   # (the rafter at the verge stands 2 cm past it)
	var n := Vector3(0, 0, sz)
	k.tube(g, [F(Vector3(1.42, _verge_y(1.42) - 0.02, vz + sz * 0.03)), F(Vector3(3.56, _verge_y(3.56) - 0.02, vz + sz * 0.03))], 0.026, GOLD, 6)
	var N := 13
	for i in N:
		var t := float(i) / (N - 1)
		var x := lerpf(1.58, 3.47, t)
		var root := Vector3(x, _verge_y(x) - 0.05, z)
		var a := deg_to_rad(lerpf(-74.0, -36.0, t))
		var d := Vector3(cos(a), sin(a), 0)
		_feather(k, g, root, d, n, lerpf(0.28, 0.64, t), 0.072, 0.016, 0.004 + 0.004 * (i % 2), GOLD.darkened(0.06 * (i % 2)), 4, 8)


# The sign: the cask is gone (adjust); the rods hang a gilt goblet by its rim, wings spread from its bowl, and the
# bracket's tip wears a standing halo.
static func _holy_sign(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var gc := Vector3(BP.x, 3.45 - 0.46, BP.z + 0.57)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.1, 0.0], [0.1, 0.015], [0.035, 0.045, null, true], [0.022, 0.12], [0.045, 0.15, null, true], [0.022, 0.18], [0.06, 0.22, null, true], [0.12, 0.3], [0.148, 0.4], [0.152, 0.46], [0.136, 0.46], [0.128, 0.43], [0.0, 0.43]], 16, F(gc))
	for s: float in [-1.0, 1.0]:
		_CH()._wing(k, F(gc + Vector3(s * 0.12, 0.32, 0)), Vector3(s, 0, 0), 0.6)
	var tip := BP + Vector3(0, 0, 0.87)
	k.blob(g, F(tip), Vector3.ONE * 0.045, GOLD, 6, 10)
	var R := 0.15
	var c := tip + Vector3.UP * (0.04 + 0.05 + R + 0.018)
	k.bar(g, F(tip + Vector3.UP * 0.03), F(c - Vector3.UP * (R + 0.005)), 0.012, GOLD, 6)
	k.torus(g, F(c), Vector3.BACK, R, 0.018, GOLD, 28, 6)


# The stained glass in one window (the plain glass, the Glass mesh, is taken away in adjust()): diamond quarries
# (sapphire round the border, gold in the top row, sky, rose, gold, white and a little green in the body) a hair in
# front of where the glass was, gilt cames over their lines.
static func _stained(k, o: Vector3, u: Vector3, out: Vector3, h: Array) -> void:
	var x0: float = h[0]
	var x1: float = h[1]
	var y0: float = h[2]
	var y1: float = h[3]
	var ol := PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])
	var w := x1 - x0
	var cx := (x0 + x1) * 0.5
	var at := func(p: Vector2, f: float) -> Vector3: return F(o + u * p.x + Vector3.UP * p.y + out * (f - 0.13))
	var s: SurfaceTool = k.st("stained")
	var c := 0.16
	var aa := x0 - cx
	var ab := (x1 - cx) + (y1 - y0)
	var ba := (x0 - cx) - (y1 - y0)
	var bb := x1 - cx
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
			var edge := minf(minf(mid.x - x0, x1 - mid.x), minf(mid.y - y0, y1 - mid.y))
			var hv := _hash(i + w * 7.0 + o.x, j + o.z * 3.0)
			var col: Color
			if edge < c * 0.45:
				col = Color(0.2, 0.34, 0.85) if (i + j) % 2 == 0 else Color(0.32, 0.5, 0.95)
			elif mid.y > y1 - c * 1.2:
				col = Color(1.0, 0.86, 0.42) if hv < 0.6 else Color(1.0, 0.97, 0.85)
			else:
				col = body[int(hv * 5.99) if hv < 0.93 else 4]
			for poly: PackedVector2Array in parts:
				var tri := Geometry2D.triangulate_polygon(poly)
				for t in range(0, tri.size(), 3):
					k.tri(s, at.call(poly[tri[t]], 0.003), at.call(poly[tri[t + 1]], 0.003), at.call(poly[tri[t + 2]], 0.003), col, out)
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
				k.quad(g, at.call(a2 - n2, 0.011), at.call(b2 - n2, 0.011), at.call(b2 + n2, 0.011), at.call(a2 + n2, 0.011), GOLD, out)


# ---------------------------------------------------------------- hell

static func _hell(k) -> void:
	var C := Vector3(TC.x, TC.y, HZ)
	# the front head: a great skull (the boss is taken away in adjust()), two horns grown out of the rim
	_skull(k, C + Vector3(0, 0.15, 0), Vector3.BACK, 6.2, 0)
	for s: float in [-1.0, 1.0]:
		var a := deg_to_rad(38.0)
		var rd := Vector3(s * sin(a), cos(a), 0)
		var side := Vector3(s, 0, 0)
		var r0 := C + rd * 1.9 + Vector3.BACK * 0.02
		var ctl := [r0, r0 + rd * 0.12 + Vector3.BACK * 0.3, r0 + rd * 0.45 + side * 0.25 + Vector3.BACK * 0.55,
			r0 + rd * 0.7 + side * 0.65 + Vector3.UP * 0.25 + Vector3.BACK * 0.65, r0 + side * 1.05 + Vector3.UP * 1.25 + Vector3.BACK * 0.6,
			r0 + side * 1.0 + Vector3.UP * 1.75 + Vector3.BACK * 0.45, r0 + side * 0.72 + Vector3.UP * 2.0 + Vector3.BACK * 0.3]
		_horn(k, ctl, [[0.0, 0.2], [0.25, 0.22], [0.55, 0.15], [0.85, 0.07], [1.0, 0.012]], 10, 4)
	_head_cracks(k, C)
	# the back head: a smaller skull
	_skull(k, Vector3(TC.x, TC.y + 0.1, HZB), Vector3.FORWARD, 2.4, 1)
	_spine(k)
	for vz: float in VZ:
		_verge_horn(k, vz, 1.0 if vz > 0.0 else -1.0)
	for w: Array in _windows():
		_bone_bars(k, w[0], w[1], w[2], w[3])
	# skulls over the front windows, in the plaster between the head rail and the wall plate
	for w: Array in _windows().slice(0, 2):
		var h: Array = w[3]
		_skull(k, (w[0] as Vector3) + Vector3((float(h[0]) + float(h[1])) * 0.5, 1.97, 0.0), Vector3.BACK, 0.62, 1)
	_door(k)
	_hell_sign(k)


# Glowing cracks splitting the front head's boards out from under the skull (clear of the horns' roots and the tap):
# jagged strips a few mm proud of the boards, tapering, one fork each.
static func _head_cracks(k, C: Vector3) -> void:
	var s: SurfaceTool = k.st("ember")
	var col := Color(1.0, 0.45, 0.15)
	for ci: int in 7:
		var a0: float = deg_to_rad([8.0, 90.0, 160.0, 186.0, 262.0, 302.0, 338.0][ci])
		var pts := []
		var a := a0
		var r := 0.82
		for j in 6:
			pts.append(Vector2(cos(a), sin(a)) * r)
			a += (_hash(ci * 3.1, j * 1.7) - 0.5) * 0.5
			r += 0.2 + 0.08 * _hash(j * 2.3, ci * 0.9)
			r = minf(r, 1.98)
		_crack(k, s, C, pts, 0.034, col)
		var m: Vector2 = pts[2]
		var fa := a0 + (0.55 if ci % 2 == 0 else -0.55)
		_crack(k, s, C, [m, m + Vector2(cos(fa), sin(fa)) * 0.22, m + Vector2(cos(fa + 0.2), sin(fa + 0.2)) * 0.42], 0.018, col)


static func _crack(k, s: SurfaceTool, C: Vector3, pts: Array, w0: float, col: Color) -> void:
	var n := pts.size()
	for i in n - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var p := (b - a).normalized().orthogonal()
		var wa := lerpf(w0, 0.006, float(i) / (n - 1)) * 0.5
		var wb := lerpf(w0, 0.006, float(i + 1) / (n - 1)) * 0.5
		var at := func(q: Vector2) -> Vector3: return F(C + Vector3(q.x, q.y, 0.004))
		k.quad(s, at.call(a - p * wa), at.call(b - p * wb), at.call(b + p * wb), at.call(a + p * wa), col, Vector3.BACK)


# Vertebrae along the tun's crown from head to head, each with a dorsal spine raked back, tallest in the middle.
static func _spine(k) -> void:
	var s: SurfaceTool = k.st("own_bone")
	var z0 := TC.z - TL * 0.5 + 0.2
	var z1 := TC.z + TL * 0.5 - 0.2
	var n := 12
	for i in n:
		var t := float(i) / (n - 1)
		var z := lerpf(z1, z0, t)
		var y := _crown(z) + 0.085
		var c := BONE.darkened(0.05 * (i % 2))
		k.lathe(s, [[0.075, -0.09, c], [0.11, -0.06], [0.12, 0.0], [0.11, 0.06], [0.075, 0.09]], 8, F(Vector3(TC.x, y, z)), Callable(), Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN))
		var hh := 0.3 + 0.45 * sin(PI * clampf(t * 1.08, 0.0, 1.0))
		var b := Vector3(TC.x, y + 0.09, z)
		_horn(k, [b, b + Vector3(0, hh * 0.45, -0.05 * hh), b + Vector3(0, hh * 0.8, -0.18 * hh), b + Vector3(0, hh, -0.38 * hh)], [[0.0, 0.07], [0.3, 0.05], [1.0, 0.007]], 6, 2, 0.6, false)
		# the transverse processes, little ribs to the sides
		for sx: float in [-1.0, 1.0]:
			var p := Vector3(TC.x + sx * 0.08, y - 0.02, z)
			var q := Vector3(TC.x + sx * 0.34, _crown(z) - 0.024 + 0.005, z)
			k.tube(s, [F(p), F(p.lerp(q, 0.5) + Vector3.UP * 0.03), F(q)], 0.024, c, 6)


# A horn grown along the lean-to's verge (z vz, out sz): rooted at its top by the deck, running down its face and
# hooking out past the eave and up.
static func _verge_horn(k, vz: float, sz: float) -> void:
	var z := vz + sz * 0.1
	var ctl := [Vector3(1.5, _verge_y(1.5) - 0.02, z - sz * 0.03), Vector3(2.1, _verge_y(2.1) - 0.01, z), Vector3(2.8, _verge_y(2.8), z),
		Vector3(3.42, _verge_y(3.42) - 0.02, z), Vector3(3.68, _verge_y(3.68) - 0.05, z + sz * 0.04), Vector3(3.83, 4.5, z + sz * 0.06),
		Vector3(3.85, 4.76, z + sz * 0.04), Vector3(3.74, 4.94, z)]
	_horn(k, ctl, [[0.0, 0.06], [0.45, 0.09], [0.62, 0.1], [0.85, 0.06], [1.0, 0.01]], 8, 3)


# Bone bars over a window: two knuckled bones from its sill rail to its head rail (rails' faces 5.7 cm proud).
static func _bone_bars(k, o: Vector3, u: Vector3, out: Vector3, h: Array) -> void:
	var x0: float = h[0]
	var x1: float = h[1]
	for f: float in [0.33, 0.67]:
		var x := lerpf(x0, x1, f)
		var a := o + u * x + Vector3.UP * (float(h[2]) - 0.05) + out * 0.085
		var b := o + u * x + Vector3.UP * (float(h[3]) + 0.05) + out * 0.085
		_bone(k, a, b, 0.024, 1.7)


# The door: a skull keystone on the wall plate over its arch, tusks rising from the landing either side and curving in.
static func _door(k) -> void:
	_skull(k, Vector3(DOOR_X, FY + 2.15, Z1 + 0.06), Vector3.BACK, 0.75, 0)
	for s: float in [-1.0, 1.0]:
		var ctl := [Vector3(DOOR_X + s * 0.76, FY - 0.02, Z1 + 0.2), Vector3(DOOR_X + s * 0.8, FY + 0.7, Z1 + 0.24),
			Vector3(DOOR_X + s * 0.76, FY + 1.4, Z1 + 0.26), Vector3(DOOR_X + s * 0.6, FY + 1.85, Z1 + 0.25), Vector3(DOOR_X + s * 0.38, FY + 2.07, Z1 + 0.21)]
		_horn(k, ctl, [[0.0, 0.085], [0.35, 0.08], [0.75, 0.05], [1.0, 0.006]], 8, 3, 0.85, false, Color(0.9, 0.85, 0.72))


# The sign: cask and rods gone (adjust); the bracket sheathed in bone, two chains down to a horned iron goblet of lava.
static func _hell_sign(k) -> void:
	var s: SurfaceTool = k.st("own_bone")
	var a := BP + Vector3(0, 0, 0.1)
	var b := BP + Vector3(0, 0, 0.84)
	k.tube(s, [F(a), F(a.lerp(b, 0.5)), F(b)], 0.042, BONE.darkened(0.04), 8, false)
	k.blob(s, F(b + Vector3(0, 0, 0.03)), Vector3(0.07, 0.065, 0.06), BONE, 6, 10)
	k.blob(s, F(a + Vector3(0, 0, -0.01)), Vector3(0.075, 0.07, 0.03), BONE, 5, 10)
	# the brace: knuckled bone over the iron
	var ba := BP + Vector3(0, -0.45 + 0.45 * 0.19, 0.095)   # (on the iron brace's line, at the post's face)
	var bb := BP + Vector3(0, 0, 0.5)
	var pts := []
	for i in 9:
		pts.append(F(ba.lerp(bb, i / 8.0)))
	k.tube(s, pts, 0.034, BONE.darkened(0.08), 7, false)
	k.blob(s, F(ba + Vector3(0, -0.01, -0.02)), Vector3(0.06, 0.06, 0.03), BONE, 5, 8)
	# chains from the arm to the goblet's rim
	var ir: SurfaceTool = k.st("iron")
	var gc := Vector3(BP.x, 3.43 - 0.46, BP.z + 0.57)
	for dz: float in [-0.13, 0.13]:
		var top := Vector3(BP.x, BP.y - 0.04, gc.z + dz)
		var bot := Vector3(BP.x, gc.y + 0.46, gc.z + dz)
		var n := 4
		for i in n:
			var p := top.lerp(bot, (i + 0.5) / n)
			k.torus(ir, F(p), Vector3.BACK if i % 2 == 0 else Vector3.RIGHT, 0.05, 0.012, IRON, 8, 4)
	var dark := Color(0.16, 0.1, 0.09)
	k.lathe(ir, [[0.0, 0.0, dark], [0.1, 0.0], [0.1, 0.015], [0.035, 0.045, null, true], [0.022, 0.12], [0.05, 0.15, null, true], [0.022, 0.18], [0.06, 0.22, null, true], [0.12, 0.3], [0.148, 0.4], [0.155, 0.46], [0.138, 0.46], [0.13, 0.43], [0.0, 0.43]], 16, F(gc))
	k.blob(k.st("lava"), F(gc + Vector3.UP * 0.432), Vector3(0.128, 0.012, 0.128), Color(1, 0.5, 0.2), 4, 16)
	for sd: float in [-1.0, 1.0]:
		var r := gc + Vector3(sd * 0.13, 0.33, 0)
		_horn(k, [r, r + Vector3(sd * 0.1, 0.02, 0), r + Vector3(sd * 0.2, 0.12, 0.01), r + Vector3(sd * 0.2, 0.28, 0.02), r + Vector3(sd * 0.12, 0.36, 0.02)], [[0.0, 0.035], [0.3, 0.04], [1.0, 0.005]], 7, 3)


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
			"Oak", "Planks", "Stone", "Iron":
				if mi.mesh is ArrayMesh:
					mi.mesh = _cut(mi.mesh, hv)
	for mi: MeshInstance3D in gone:
		mi.get_parent().remove_child(mi)
		mi.free()


static func _in(p: Vector3, lo: Vector3, hi: Vector3) -> bool:
	return p.x >= lo.x and p.x <= hi.x and p.y >= lo.y and p.y <= hi.y and p.z >= lo.z and p.z <= hi.z


# the triangles taken away: the sign's cask (both), its rods and the front head's boss (hell)
static func _drop(t: Array, hv: bool) -> bool:
	var boxes := [[Vector3(3.08, 3.05, 2.72), Vector3(3.52, 3.49, 3.27)]]
	if not hv:
		for z: float in [BP.z + 0.42, BP.z + 0.72]:
			boxes.append([Vector3(BP.x - 0.03, 3.4, z - 0.03), Vector3(BP.x + 0.03, 3.8, z + 0.03)])
	for bx: Array in boxes:
		if _in(t[0], bx[0], bx[1]) and _in(t[1], bx[0], bx[1]) and _in(t[2], bx[0], bx[1]):
			return true
	if not hv:
		var all := true
		for p: Vector3 in t:
			if p.z < 2.47 or p.z > 2.575 or Vector2(p.x - TC.x, p.y - TC.y).length() > 0.34:
				all = false
		if all:
			return true
	return false


static func _cut(src: ArrayMesh, hv: bool) -> ArrayMesh:
	var key := "%d:%s" % [src.get_instance_id(), hv]
	if _cache.has(key):
		return _cache[key]
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var idx := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] != null and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0:
			idx = arrays[Mesh.ARRAY_INDEX]
		else:
			for i in verts.size():
				idx.append(i)
		var ni := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			if not _drop([verts[idx[t]], verts[idx[t + 1]], verts[idx[t + 2]]], hv):
				ni.append(idx[t])
				ni.append(idx[t + 1])
				ni.append(idx[t + 2])
		if ni.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = ni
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


# "own_bone" (kit-built bone: lathes, blobs, tubes with UVs) and "own_skull" (the crypt's relief skulls): the core's
# horn material, kept out of the "horn" bucket whose tubes carry no UVs.
static func material(_bucket: String) -> Material:
	return HH._mat("horn")
