# Heavenly / Hellish Town building A (the florist's: two storeys, a shopfront with a fascia and a canvas awning, a
# flat roof behind a coped parapet; town_buildings.gd "A"). holy_houses.gd builds and recolours it, then calls build()
# here for the ornaments and adjust() for the windows. Everything is placed off town_buildings.gd's own numbers
# (metres, front +z, origin bottom middle): front wall z 2.362, sides x +-2.7, back z -3.038, the string course
# 3.38..3.83 (its corona face 0.225 out), upper windows at x -1.8 / 0 / 1.8 (4.09..5.39, a keystone to 5.63), the top
# cornice 6.53..6.975 (corona 0.225 out, the coping's flat top at 6.975 from 0.27 behind the face to 0.175 in front),
# the shop door at x -1.8 (1.04 wide, 0.262 back in a lobby), the fascia 2.36..2.72 (its face 2.382), the awning's
# scalloped valance 0.9 out (z 3.26), its lowest edge at 2.897.
#   heaven: gilt beads along the string course, the cornice's lip and up the front corners; a winged halo over every
#     upper window and two on the shop fascia; slim gilt colonnettes either side of the shop door and a white door with
#     a gilt halo knocker; gilt tassels under the awning's scallops; a marble plinth on the parapet carrying a gilt
#     sunburst halo with spread wings, gilt urn finials with halos on the four corners; a winged sun on each side wall;
#     every window glows warm gold.
#   hell: bone horns growing out of the parapet's four corners, a row of bone spines along the front and side copings;
#     horned skull keystones over the upper windows; a tusk door frame (two tusks rising from iron collars either side
#     of the shop door, their tips meeting a horned skull on the fascia) round a charred, iron-strapped door; fangs
#     hanging from the awning's scallops; glowing lava fissures up the piers and the side and back walls; every window
#     glows ember.
# Every piece is sunk a few mm into what it stands on or against (no coplanar faces, nothing floating).
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ZF := 2.362         # the front wall's face
const ZB := -3.038        # the back wall's face
const XW := 2.7           # the side walls
const TOP := 6.975        # the parapet's top
const WIN_X := [-1.8, 0.0, 1.8]
const DOOR_X := -1.8
const FASCIA_Z := 2.382   # the fascia board's face
const VAL_Z := 3.26       # the awning's valance (a 4 mm plate, 3.258..3.262)
const VAL_LOW := 2.897    # the valance's scallops at their lowest

const GOLD := Color(0.96, 0.8, 0.42)
const MARBLE := Color(0.95, 0.93, 0.89)
const BONE := Color(0.86, 0.8, 0.68)
const IVORY := Color(0.92, 0.87, 0.74)
const HORN_TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)
const CHAR := Color(0.12, 0.08, 0.07)


static func build(k, hv: bool, _look: int) -> void:
	if hv:
		_heaven(k)
	else:
		_hell(k)


# The windows (one glass mesh: the upper sashes and the shop's display lights) glow: warm gold (the core's pane_holy
# read as blank paper on these big shop lights, so a deeper gold of our own) / the core's ember.
static func adjust(root: Node3D, hv: bool, _look: int) -> void:
	for mi in root.find_children("Town_glass", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = material("own_pane") if hv else HH._mat("pane_hell")


static var _mats := {}

static func material(bucket: String) -> Material:
	if bucket != "own_pane":
		return HH._mat("horn")   # (own_skull, own_bone: bone, in SurfaceTools of their own: the tubes in "horn" carry no UVs)
	if not _mats.has(bucket):
		var p := StandardMaterial3D.new()
		p.albedo_color = Color(0.86, 0.64, 0.32)
		p.roughness = 0.25
		p.emission_enabled = true
		p.emission = Color(1.0, 0.7, 0.32)
		p.emission_energy_multiplier = 0.7
		_mats[bucket] = p
	return _mats[bucket]


# ---------------------------------------------------------------- heaven

static func _heaven(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	# gilt beads: along the string course's corona, the cornice's lip, the frieze's foot, and up the front corners
	k.bar(g, Vector3(-XW + 0.005, 3.70, ZF + 0.231), Vector3(XW - 0.005, 3.70, ZF + 0.231), 0.024, GOLD, 10)
	k.bar(g, Vector3(-XW + 0.005, 6.912, ZF + 0.229), Vector3(XW - 0.005, 6.912, ZF + 0.229), 0.02, GOLD, 10)
	k.bar(g, Vector3(-XW + 0.005, 6.575, ZF + 0.036), Vector3(XW - 0.005, 6.575, ZF + 0.036), 0.016, GOLD, 8)
	for sx: float in [-1.0, 1.0]:
		for seg: Array in [[0.0, 3.4], [3.82, 6.54]]:
			k.bar(g, Vector3(sx * XW, seg[0], ZF), Vector3(sx * XW, seg[1], ZF), 0.04, GOLD, 12)
		for y: float in [3.33, 3.88]:
			k.blob(g, Vector3(sx * XW, y, ZF), Vector3.ONE * 0.062, GOLD, 5, 10)
	# a winged halo over each upper window, two on the fascia
	for x: float in WIN_X:
		_emblem(k, Vector3(x, 6.04, ZF), Vector3.BACK, 0.15, 0.85)
	for x: float in [DOOR_X, 0.98]:
		_emblem(k, Vector3(x, 2.535, FASCIA_Z), Vector3.BACK, 0.1, 0.5)
	# a winged sun on each side wall, upstairs
	for sx: float in [-1.0, 1.0]:
		_emblem(k, Vector3(sx * XW, 5.15, -0.34), Vector3(sx, 0, 0), 0.22, 1.05, true)
	# the shop door: gilt colonnettes on its frame, a white door with raised panels and a gilt halo knocker
	for x: float in [DOOR_X - 0.56, DOOR_X + 0.56]:
		k.lathe(g, [[0.0, 0.0, GOLD], [0.052, 0.0], [0.052, 0.035, null, true], [0.04, 0.06], [0.031, 0.09, null, true],
				[0.031, 1.96], [0.04, 1.985, null, true], [0.056, 2.05], [0.056, 2.085, null, true], [0.0, 2.085]], 12, Vector3(x, 0.14, 2.418))
	_door(k, MARBLE, true)
	# gilt tassels under the awning's scallops
	_fringe(k, true)
	# the parapet: a marble plinth carrying a gilt sunburst halo with spread wings; urn finials on the corners
	var cz := 2.31
	k.cbox(k.st("paint"), Vector3(0, 7.03, cz), Vector3(0.66, 0.15, 0.34), 0.02, MARBLE)
	k.cbox(g, Vector3(0, 7.095, cz), Vector3(0.7, 0.03, 0.38), 0.008, GOLD)
	var hc := Vector3(0, 7.5, cz)
	k.torus(g, hc, Vector3.BACK, 0.36, 0.045, GOLD, 28, 6)
	k.blob(g, hc, Vector3(0.1, 0.1, 0.06), GOLD, 5, 10)
	for i in 12:
		var a := TAU * i / 12.0 + PI / 12.0
		var d := Vector3(cos(a), sin(a), 0.0)
		_cone(k, g, hc + d * 0.07, d, (0.27 if i % 2 == 0 else 0.17), 0.028, GOLD, 5)
	for sx: float in [-1.0, 1.0]:
		_wing(k, Vector3(sx * 0.3, 7.16, cz), Vector3(sx, 0, 0), Vector3.BACK, 1.25)
	for c: Vector3 in [Vector3(-2.55, 0, 2.31), Vector3(2.55, 0, 2.31), Vector3(-2.55, 0, -2.99), Vector3(2.55, 0, -2.99)]:
		_urn(k, Vector3(c.x, TOP - 0.02, c.z), Vector3.BACK if c.z > 0.0 else Vector3.FORWARD)


# A gilt halo on a wall face (c on the face, n out of it) with a little sun in it, and a gilt wing either side spread
# along the face. `rays`: a full sunburst inside the ring.
static func _emblem(k, c: Vector3, n: Vector3, r: float, wsc: float, rays := false) -> void:
	var g: SurfaceTool = k.st("gilt")
	var side := Vector3.UP.cross(n).normalized()
	var bar := r * 0.15
	k.torus(g, c + n * bar * 0.55, n, r, bar, GOLD, 20 if r > 0.12 else 16, 6)
	var thin := r * 0.2
	var big := r * 0.36
	k.blob(g, c + n * thin * 0.4, Vector3(lerpf(big, thin, absf(n.x)), big, lerpf(big, thin, absf(n.z))), GOLD, 4, 8)
	if rays:
		for i in 8:
			var a := TAU * i / 8.0
			var d := side * cos(a) + Vector3.UP * sin(a)
			_cone(k, g, c + d * big * 0.8 + n * thin * 0.35, d, r - bar * 0.4 - big * 0.8 if i % 2 == 0 else r * 0.45, r * 0.09, GOLD, 4)
	for s: float in [-1.0, 1.0]:
		_wing(k, c + side * s * (r + bar * 0.3) - Vector3.UP * r * 0.3, side * s, n, wsc)


# A gilt wing at root, spread toward o (level, along a wall) and up, lying flat against the wall whose normal is n:
# a shoulder and five feathers fanned from nearly upright to level, each turned a few degrees from the next.
static func _wing(k, root: Vector3, o: Vector3, n: Vector3, sc: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var up := Vector3.UP
	var at := root + n * 0.026 * sc
	_ell(k, g, at + o * 0.05 * sc + up * 0.03 * sc, Basis(o, up, n), Vector3(0.12, 0.08, 0.04) * sc, 4, 8)
	var fan := [[80.0, 0.34], [61.0, 0.45], [42.0, 0.52], [23.0, 0.47], [5.0, 0.36]]
	for j in fan.size():
		var ang := deg_to_rad(float(fan[j][0]))
		var ln: float = float(fan[j][1]) * sc
		var dir := (o * cos(ang) + up * sin(ang)).normalized()
		var th := n.rotated(dir, deg_to_rad(4.0 * j - 8.0))
		var wide := th.cross(dir).normalized()
		_ell(k, g, at + dir * (ln * 0.5 + 0.03 * sc), Basis(dir, wide, th), Vector3(ln * 0.5, 0.055 * sc, 0.017 * sc), 4, 6)


# An ellipsoid at c, half-sizes r along bas's three axes (x the long one, its poles), in gold.
static func _ell(k, st: SurfaceTool, c: Vector3, bas: Basis, r: Vector3, lat: int, lon: int) -> void:
	k.grp(st)
	var grid := []
	for i in lat + 1:
		var t := PI * i / lat
		var row := []
		for j in lon:
			var a := TAU * j / lon
			row.append(c + bas.x * (-cos(t) * r.x) + bas.y * (cos(a) * sin(t) * r.y) + bas.z * (sin(a) * sin(t) * r.z))
		grid.append(row)
	for i in lat:
		for j in lon:
			var j1 := (j + 1) % lon
			var v00: Vector3 = grid[i][j]
			var v01: Vector3 = grid[i][j1]
			var v10: Vector3 = grid[i + 1][j]
			var v11: Vector3 = grid[i + 1][j1]
			var out := (v00 + v11) * 0.5 - c
			if i == 0:
				k.tri(st, v00, v10, v11, GOLD, out)
			elif i == lat - 1:
				k.tri(st, v00, v10, v01, GOLD, out)
			else:
				k.quad(st, v00, v10, v11, v01, GOLD, out)


# A cone from a (base radius r) along dir, len long, to a point.
static func _cone(k, st: SurfaceTool, a: Vector3, dir: Vector3, ln: float, r: float, col: Color, n: int) -> void:
	var d := dir.normalized()
	var x := d.cross(Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(d)
	k.lathe(st, [[0.0, 0.0, col], [r, 0.0], [r * 0.7, ln * 0.45], [0.0, ln]], n, a, Callable(), Basis(x, d, z))


# A gilt urn finial on the coping (base sunk 2 cm), a halo standing on its flame, facing `face`.
static func _urn(k, base: Vector3, face: Vector3) -> void:
	var g: SurfaceTool = k.st("gilt")
	k.lathe(g, [[0.0, 0.0, GOLD], [0.13, 0.0], [0.13, 0.06, null, true], [0.075, 0.09, null, true], [0.12, 0.18],
			[0.135, 0.26], [0.08, 0.35], [0.045, 0.385, null, true], [0.065, 0.42], [0.03, 0.5], [0.0, 0.56]], 12, base)
	k.torus(g, base + Vector3.UP * (0.56 + 0.13 - 0.03), face, 0.13, 0.022, GOLD, 18, 6)


# The shop door: a leaf in the lobby's back (in front of the dark board behind it, clear of the lobby's sides),
# heaven white with raised panels and a gilt halo knocker, hell charred with iron straps, studs and a ring.
static func _door(k, col: Color, hv: bool) -> void:
	var s: SurfaceTool = k.st("paint")
	var zc := 2.087
	var zf := zc + 0.025
	k.cbox(s, Vector3(DOOR_X, 1.193, zc), Vector3(1.03, 2.094, 0.05), 0.008, col)
	if hv:
		for p: Array in [[0.62, 0.7], [1.66, 0.95]]:
			for sx: float in [-1.0, 1.0]:
				k.cbox(s, Vector3(DOOR_X + sx * 0.235, p[0], zf + 0.008), Vector3(0.36, p[1], 0.024), 0.01, col.darkened(0.04))
		k.torus(k.st("gilt"), Vector3(DOOR_X, 1.2, zf + 0.012), Vector3.BACK, 0.085, 0.014, GOLD, 16, 6)
		k.blob(k.st("gilt"), Vector3(DOOR_X + 0.4, 1.12, zf + 0.02), Vector3(0.03, 0.03, 0.03), GOLD, 5, 10)
	else:
		var ir: SurfaceTool = k.st("iron")
		for y: float in [0.42, 1.2, 1.98]:
			k.cbox(ir, Vector3(DOOR_X, y, zf + 0.004), Vector3(0.99, 0.075, 0.016), 0.004, IRON)
			for i in 3:
				k.blob(ir, Vector3(DOOR_X - 0.4 + 0.4 * i, y, zf + 0.012), Vector3(0.018, 0.018, 0.012), IRON, 3, 6)
		k.torus(ir, Vector3(DOOR_X + 0.3, 0.98, zf + 0.026), Vector3.BACK, 0.07, 0.013, IRON, 16, 6)
		k.blob(ir, Vector3(DOOR_X + 0.3, 1.065, zf + 0.012), Vector3(0.03, 0.03, 0.02), IRON, 4, 8)


# Under each of the valance's scallops (18 stripes over -2.64..2.64, two scallops a stripe): a gilt tassel, or a fang.
static func _fringe(k, hv: bool) -> void:
	var stripes := 18
	var w := 5.28 / stripes
	for i in stripes:
		for t: float in [0.25, 0.75]:
			var x := -2.64 + w * (i + t)
			if hv:
				var top := VAL_LOW + 0.02
				k.lathe(k.st("gilt"), [[0.0, 0.0, GOLD], [0.02, 0.02], [0.026, 0.055], [0.01, 0.1], [0.0, 0.135]],
						5, Vector3(x, top - 0.135, VAL_Z))
			else:
				var ln := 0.17 if (i + int(t > 0.5)) % 2 == 0 else 0.11
				var top := VAL_LOW + 0.025
				k.lathe(k.st("own_bone"), [[0.0, 0.0, HORN_TIP.lerp(BONE, 0.45)], [0.012, ln * 0.3, BONE], [0.024, ln * 0.75], [0.028, ln], [0.0, ln + 0.02]],
						5, Vector3(x, top - ln - 0.02, VAL_Z))


# ---------------------------------------------------------------- hell

static func _hell(k) -> void:
	# horns out of the parapet's corners (the front two big, the back two smaller), sweeping out, up and back in
	for sx: float in [-1.0, 1.0]:
		for e: Array in [[2.45, 1.0, 1.0], [-3.13, -1.0, 0.7]]:
			var fz: float = e[1]
			_horn(k, Vector3(sx * 2.6, 6.8, e[0]), [Vector3(-0.12 * sx, 0, -0.1 * fz), Vector3(0.42 * sx, -0.03, 0.3 * fz),
					Vector3(0.62 * sx, 0.58, 0.46 * fz), Vector3(0.3 * sx, 1.2, 0.22 * fz)], e[2], 18, 9)
	# bone spines along the front coping, and along the two side copings
	var hs: SurfaceTool = k.st("own_bone")
	for i in 9:
		var x := -2.0 + 0.5 * i
		_spine(k, hs, Vector3(x, TOP - 0.02, 2.31), 0.36 if i % 2 == 0 else 0.25, 0.065, Vector3.BACK)
	for sx: float in [-1.0, 1.0]:
		for i in 4:
			_spine(k, hs, Vector3(sx * 2.55, TOP - 0.02, 1.5 - 1.2 * i), 0.3 if i % 2 == 0 else 0.21, 0.055, Vector3(sx, 0, 0))
	# horned skull keystones over the upper windows (over the stone keystone, their backs cut 1 mm off the wall)
	var sk: SurfaceTool = k.st("own_skull")
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	for i in WIN_X.size():
		var x: float = WIN_X[i]
		CC._skull(sk, Vector3(x, 5.565, ZF + 0.013), Vector3.BACK, 0.88, BONE, i % 2)
		for s: float in [-1.0, 1.0]:
			_horn(k, Vector3(x + s * 0.085, 5.58, ZF + 0.05), [Vector3(0, 0, -0.08), Vector3(0.45 * s, -0.05, 0.32), Vector3(1.05 * s, 0.2, 0.45), Vector3(s, 1.05, 0.6)], 0.27, 10, 7)
	# the shop door: a horned skull on the fascia over it, two tusks rising from iron collars either side to meet it
	CC._skull(sk, Vector3(DOOR_X, 2.609, FASCIA_Z + 0.002), Vector3.BACK, 0.86, BONE, 1)
	for s: float in [-1.0, 1.0]:
		_tusk(k, s)
	_door(k, CHAR, false)
	_fringe(k, false)
	# lava fissures: up the front's piers, across the side walls and the back
	var rng := RandomNumberGenerator.new()
	rng.seed = 6611
	var F := {"o": Vector3(0, 0, ZF), "r": Vector3.RIGHT, "n": Vector3.BACK}
	_fissure(k, F, Vector2(-2.5, 3.86), Vector2(0.1, 1), 13, 0.03, Rect2(-2.66, 3.86, 0.32, 2.62), rng)
	_fissure(k, F, Vector2(-0.95, 3.86), Vector2(0.15, 1), 14, 0.034, Rect2(-1.26, 3.86, 0.72, 1.95), rng)
	_fissure(k, F, Vector2(0.85, 3.86), Vector2(-0.1, 1), 12, 0.03, Rect2(0.54, 3.86, 0.72, 1.95), rng)
	_fissure(k, F, Vector2(2.48, 6.45), Vector2(-0.05, -1), 12, 0.028, Rect2(2.34, 3.9, 0.32, 2.58), rng)
	for sx: float in [-1.0, 1.0]:
		# (a side face: u runs toward the back on the right, toward the front on the left; u = -z or z)
		var S := {"o": Vector3(sx * XW, 0, 0), "r": Vector3(0, 0, -sx), "n": Vector3(sx, 0, 0)}
		var box := Rect2(-2.15 if sx > 0.0 else -2.95, 0.04, 5.1, 6.82)
		var fr := -sx   # (toward the front, in u)
		_fissure(k, S, Vector2(fr * -0.4, 0.0), Vector2(fr * 0.2, 1), 24, 0.045, box, rng)
		_fissure(k, S, Vector2(fr * 1.6, 6.85), Vector2(fr * -0.25, -1), 15, 0.036, box, rng)
		_fissure(k, S, Vector2(fr * -2.3, 2.2), Vector2(fr * 0.9, 0.6), 12, 0.03, box, rng)
	var Bk := {"o": Vector3(0, 0, ZB), "r": Vector3.LEFT, "n": Vector3.FORWARD}
	_fissure(k, Bk, Vector2(0.6, 0.0), Vector2(-0.15, 1), 20, 0.04, Rect2(-0.9, 0.04, 3.0, 6.4), rng)


# A horn from root along a cubic curve (ctl: its four points, relative to root, at scale 1; the first is where it
# starts inside what it grows out of): a tapering ribbed tube, bone to a black tip (the core's _horn, any curve).
# Out of the parapet's corners: out to the side and the front or back, up, and the tip curling back in.
static func _horn(k, root: Vector3, ctl: Array, sc: float, N: int, sides: int) -> void:
	var pts := [root + (ctl[0] as Vector3) * sc]
	var radii := [0.0]
	var cols := [BONE]
	ctl = [Vector3.ZERO, ctl[1], ctl[2], ctl[3]]
	for i in N + 1:
		var t := float(i) / N
		var u := 1.0 - t
		var lp: Vector3 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
		pts.append(root + lp * sc)
		var rib := sin(t * 34.0) * (1.0 - t)
		radii.append(0.17 * sc * pow(1.0 - t, 0.75) * (1.0 + 0.06 * rib) if i < N else 0.0)
		cols.append(BONE.lerp(HORN_TIP, smoothstep(0.4, 0.97, t)).darkened(0.12 * maxf(-rib, 0.0)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# A bone spine on a coping (base sunk 2 cm), leaning a little toward `lean`, bone to a dark tip.
static func _spine(k, st: SurfaceTool, base: Vector3, h: float, r: float, lean: Vector3) -> void:
	var ax := Vector3.UP.cross(lean).normalized()
	var bas := Basis(ax, deg_to_rad(12.0))
	k.lathe(st, [[0.0, 0.0, BONE], [r, 0.0], [r * 0.82, h * 0.25], [r * 0.45, h * 0.6, BONE.lerp(HORN_TIP, 0.35)], [0.0, h, HORN_TIP]], 6, base, Callable(), bas)


# A tusk beside the shop door (s -1 left, +1 right of it): from an iron collar on the pavement, up past the door's
# frame, then curving in over the door head to meet the skull on the fascia. Ivory, browning to its tip.
static func _tusk(k, s: float) -> void:
	var xr := DOOR_X + s * 0.7
	var z := 2.56
	var p0 := Vector3(xr, 0.02, z)
	var p1 := Vector3(xr + s * 0.07, 1.35, z + 0.02)
	var p2 := Vector3(xr - s * 0.04, 2.42, z + 0.06)
	var p3 := Vector3(DOOR_X + s * 0.17, 2.56, z + 0.01)
	var pts := []
	var radii := []
	var cols := []
	var N := 22
	for i in N + 1:
		var t := float(i) / N
		var u := 1.0 - t
		pts.append(p0 * u * u * u + p1 * 3.0 * u * u * t + p2 * 3.0 * u * t * t + p3 * t * t * t)
		radii.append(0.1 * pow(1.0 - t, 0.6) if i < N else 0.0)
		var c := IVORY.lerp(Color(0.6, 0.48, 0.32), smoothstep(0.55, 1.0, t)).lerp(Color(0.55, 0.47, 0.38), 1.0 - smoothstep(0.0, 0.14, t))
		cols.append(c.darkened(0.1 if i % 3 == 1 else 0.0))   # (growth rings)
	HH._tube(k.st("horn"), pts, radii, cols, 10)
	# an iron band round it halfway up
	var bi := 9
	var tg: Vector3 = ((pts[bi + 1] as Vector3) - (pts[bi - 1] as Vector3)).normalized()
	k.torus(k.st("iron"), pts[bi], tg, float(radii[bi]) + 0.006, 0.016, IRON, 16, 6)
	k.lathe(k.st("iron"), [[0.13, 0.0, IRON], [0.13, 0.05, null, true], [0.112, 0.07], [0.112, 0.17, null, true], [0.128, 0.19],
			[0.128, 0.23, null, true], [0.1, 0.25], [0.0, 0.25]], 14, Vector3(xr, 0.0, z))


# A glowing fissure on a wall face f ({o, r, n}: a point is o + r u + up y + n d), from start heading along `dir`,
# jagged, tapering, kept inside box (u, y); now and then a branch. Drawn as a low ridge (two sloped faces, sunk 3 mm
# at its edges), so where branches cross, their faces cross at an angle rather than lying in one plane.
static func _fissure(k, f: Dictionary, start: Vector2, dir: Vector2, steps: int, w0: float, box: Rect2, rng: RandomNumberGenerator, depth := 0) -> void:
	var main := dir.normalized()
	var pts := [start]
	var p := start
	var d := main
	var branches := []
	for i in steps:
		d = (d.rotated(rng.randf_range(-0.75, 0.75)) + main * 0.7).normalized()
		var q := p + d * rng.randf_range(0.11, 0.24)
		q.x = clampf(q.x, box.position.x, box.end.x)
		q.y = clampf(q.y, box.position.y, box.end.y)
		if q.distance_to(p) < 0.05:
			break
		pts.append(q)
		p = q
		if depth == 0 and i > 1 and i < steps - 3 and rng.randf() < 0.28:
			branches.append([pts.size() - 1, main.rotated(rng.randf_range(0.55, 1.0) * (1.0 if rng.randf() < 0.5 else -1.0))])
	var n := pts.size()
	if n < 2:
		return
	var widths := []
	for i in n:
		widths.append(lerpf(w0, 0.003, pow(float(i) / (n - 1), 0.8)))
	_ridge(k, f, pts, widths)
	for b: Array in branches:
		var at: int = b[0]
		_fissure(k, f, pts[at], b[1], maxi(3, (n - at) / 2), float(widths[at]) * 0.7, box, rng, depth + 1)


static func _ridge(k, f: Dictionary, pts: Array, widths: Array) -> void:
	var st: SurfaceTool = k.st("lava")
	var o: Vector3 = f["o"]
	var r: Vector3 = f["r"]
	var nn: Vector3 = f["n"]
	var P := func(u: float, y: float, d: float) -> Vector3:
		return o + r * u + Vector3.UP * y + nn * d
	var n := pts.size()
	var L := []
	var R := []
	var M := []
	for i in n:
		var t: Vector2
		if i == 0:
			t = (pts[1] as Vector2) - (pts[0] as Vector2)
		elif i == n - 1:
			t = (pts[i] as Vector2) - (pts[i - 1] as Vector2)
		else:
			t = ((pts[i + 1] as Vector2) - (pts[i] as Vector2)).normalized() + ((pts[i] as Vector2) - (pts[i - 1] as Vector2)).normalized()
		t = t.normalized()
		var pp := Vector2(-t.y, t.x) * float(widths[i])
		var c: Vector2 = pts[i]
		L.append(P.call(c.x - pp.x, c.y - pp.y, -0.003))
		R.append(P.call(c.x + pp.x, c.y + pp.y, -0.003))
		M.append(P.call(c.x, c.y, 0.004 + float(widths[i]) * 0.25))
	for i in n - 1:
		var seg: Vector2 = (pts[i + 1] as Vector2) - (pts[i] as Vector2)
		var side := Vector2(-seg.y, seg.x).normalized()
		var s3 := r * side.x + Vector3.UP * side.y
		k.quad(st, L[i], L[i + 1], M[i + 1], M[i], Color.WHITE, nn - s3)
		k.quad(st, R[i], M[i], M[i + 1], R[i + 1], Color.WHITE, nn + s3)
