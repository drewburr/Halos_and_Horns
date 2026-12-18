# Heavenly / Hellish Town building C (city/building_C_withoutBase: three storeys of brick, a flat roof behind a coped
# parapet, the front door at the left; town_buildings.gd "C"). holy_houses.gd calls build(); see its header for the API.
# Everything is placed off town_buildings.gd's own numbers (metres, front +z, bottom middle on the origin): walls
# x -2.7..2.7, front face z 2.70, back -2.70; storeys 3.15 m; bands 3.38..3.83 and 6.53..6.98 out 0.225; the cornice
# 9.68..10.125 (corona out 0.225, frieze face out 0.03); the coping's top at 10.125 (the front cornice's top from z 2.43
# to 2.875); windows 0.76 wide, sills 0.94 and heads 2.24 over each floor (x 0, 1.8 downstairs; -1.8, 0, 1.8 above),
# heads: a moulded hood (to +0.17, out 0.1), a stone lintel with a keystone (to +0.24, out 0.045), a gauged brick arch
# (to +0.24, out 0.012); the door at x -1.8, its stone head and keystone to 2.577.
# Heaven: warm glowing windows; a gilt architrave and a gilt fanlight sunburst over every window; gilt beads along the
# bands, the corners and the cornice, gilt rosettes on the frieze; the door between gilt columns under a winged sun;
# gilt urns with standing halos on the coping corners and a winged sunburst on a marble plinth over the middle.
# Hell: lava-lit windows; a bone skull over every window head and a bigger one over the door, framed by two great tusks
# rising from the pavement; riveted iron corner straps between the bands, iron spikes along the band tops; horns grown
# out of the coping at its four corners (an ember seam round each root), bone fangs along the front coping and a horned
# skull plinth over the middle.
# Every piece stands on or a few mm off the face it belongs to; none shares a plane with another.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ZF := 2.70          # the front wall's face
const ZB := -2.70
const XW := 2.7           # half the width
const TOP := 10.125       # the coping's top
const COR0 := 9.68        # the cornice's foot
const BANDS := [3.38, 6.53]
const BAND_H := 0.45
const ROWS := [[0.0, 1.8], [-1.8, 0.0, 1.8], [-1.8, 0.0, 1.8]]
const WIN_HW := 0.38
const LINTEL_TOP := [0.17, 0.24, 0.24]   # over the head, per storey (hood, keystone, gauged arch)
const DOOR_X := -1.8

const GOLD := Color(0.96, 0.8, 0.42)
const GOLD_D := Color(0.86, 0.66, 0.3)
const MARBLE := Color(0.95, 0.93, 0.88)
const BONE := Color(0.86, 0.8, 0.68)
const IVORY := Color(0.9, 0.86, 0.74)
const TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)
const RED_STONE := Color(0.32, 0.09, 0.07)


static func build(k, hv: bool, look: int) -> void:
	if hv:
		_heaven(k, look)
	else:
		_hell(k, look)


# The glass glows (warm gold for heaven, ember for hell) instead of the town's dim rooms.
# Heaven's Gilded look: the brick (the town shader's kinds 10 and 9 in the vertex alpha) honey sandstone instead of
# the core's near-white, so the two looks differ at a glance; stone, frames and the rest stay as themed.
static func adjust(root: Node3D, hv: bool, look: int) -> void:
	for mi in root.find_children("Town_*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		if String(m.name) == "Town_glass":
			m.material_override = HH._mat("pane_holy" if hv else "pane_hell")
		elif hv and look == 1 and m.mesh is ArrayMesh:
			m.mesh = _honey(m.mesh)


static var _honeyed := {}

const HONEY := Color(0.9, 0.74, 0.5)


static func _honey(src: ArrayMesh) -> ArrayMesh:
	var key := src.get_instance_id()
	if _honeyed.has(key):
		return _honeyed[key]
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var cols = arrays[Mesh.ARRAY_COLOR]
		if cols != null:
			var pc: PackedColorArray = cols
			for i in pc.size():
				var c := pc[i]
				var mode := int(round(c.a * 10.0))
				if mode == 10 or mode == 9:
					var r := clampf((c.r * 0.3 + c.g * 0.59 + c.b * 0.11) / 0.88, 0.72, 1.12)
					pc[i] = Color(minf(HONEY.r * r, 1.0), minf(HONEY.g * r, 1.0), minf(HONEY.b * r, 1.0), c.a)
			arrays[Mesh.ARRAY_COLOR] = pc
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:   # (custom channels keep their formats, as the core's _recolor does)
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(si, src.surface_get_material(si))
	_honeyed[key] = out
	return out


static func _sill(st: int) -> float:
	return 3.15 * st + 0.94


static func _head(st: int) -> float:
	return 3.15 * st + 2.24


# ================================================================ heaven

static func _heaven(k, _look: int) -> void:
	var g: SurfaceTool = k.st("gilt")
	# window architraves and fanlights
	for st in 3:
		for x: float in ROWS[st]:
			var y0 := _sill(st)
			var y1 := _head(st)
			for sd: float in [-1.0, 1.0]:
				var u := x + sd * (WIN_HW + 0.05)
				k.cbox(g, Vector3(u, (y0 - 0.014 + y1 - 0.006) * 0.5, ZF + 0.017), Vector3(0.045, y1 - 0.006 - y0 + 0.014, 0.026), 0.006, GOLD)
			_fan(k, Vector3(x, y1 + float(LINTEL_TOP[st]) + 0.025, ZF), 0.34, 7, false)
	# gilt beads along the bands' fascias and the cornice's corona, rosettes on the frieze between the brackets
	for b: float in BANDS:
		k.bar(g, Vector3(-XW + 0.01, b + 0.32, ZF + 0.237), Vector3(XW - 0.01, b + 0.32, ZF + 0.237), 0.018, GOLD, 8)
	k.bar(g, Vector3(-XW + 0.01, COR0 + 0.365, ZF + 0.228), Vector3(XW - 0.01, COR0 + 0.365, ZF + 0.228), 0.016, GOLD, 8)
	for j in range(1, 10):
		var u := -XW + 0.54 * j
		k.blob(g, Vector3(u, COR0 + 0.1, ZF + 0.034), Vector3(0.045, 0.045, 0.016), GOLD, 5, 10)
	# gilt beads up the front corners, storey by storey (their ends inside the bands and the cornice)
	for sx: float in [-1.0, 1.0]:
		for seg: Array in [[0.0, BANDS[0] + 0.02], [BANDS[0] + BAND_H - 0.02, BANDS[1] + 0.02], [BANDS[1] + BAND_H - 0.02, COR0 + 0.02]]:
			k.bar(g, Vector3(sx * XW, seg[0], ZF), Vector3(sx * XW, seg[1], ZF), 0.028, GOLD, 10)
	_heaven_door(k)
	# urns on the coping's corners (halos standing on the front pair), a winged sunburst on a plinth in the middle
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var at := Vector3(sx * 2.565, TOP - 0.012, sz * 2.65)
			k.lathe(g, [[0.12, 0.0, GOLD], [0.12, 0.05], [0.065, 0.1, null, true], [0.13, 0.24], [0.065, 0.4], [0.085, 0.44, null, true], [0.0, 0.47]], 16, at)
			if sz > 0.0:
				k.torus(g, at + Vector3(0, 0.47 + 0.155, 0), Vector3.BACK, 0.16, 0.022, GOLD, 26, 6)
			else:
				k.blob(g, at + Vector3(0, 0.52, 0), Vector3.ONE * 0.06, GOLD, 6, 12)
	_crest(k)


# A fanlight sunburst on a wall (c: the middle of its foot, on the face): a gilt half disc, rays (long and short by
# turns, each at its own depth so none share a plane), a half ring through the long rays' tips. Its face is +z.
static func _fan(k, c: Vector3, r: float, n: int, big: bool) -> void:
	var g: SurfaceTool = k.st("gilt")
	var hub := r * 0.3
	# the half disc
	var segs := 10
	var dz := 0.03 if big else 0.028
	for i in segs:
		var a0 := PI * i / segs
		var a1 := PI * (i + 1) / segs
		var p0 := Vector3(cos(a0), sin(a0), 0) * hub
		var p1 := Vector3(cos(a1), sin(a1), 0) * hub
		k.tri(g, c + Vector3(0, 0, dz), c + p0 + Vector3(0, 0, dz), c + p1 + Vector3(0, 0, dz), GOLD, Vector3.BACK)
		k.quad(g, c + p0 + Vector3(0, 0, 0.004), c + p1 + Vector3(0, 0, 0.004), c + p1 + Vector3(0, 0, dz), c + p0 + Vector3(0, 0, dz), GOLD, (p0 + p1))
	k.quad(g, c + Vector3(-hub, 0, 0.004), c + Vector3(hub, 0, 0.004), c + Vector3(hub, 0, dz), c + Vector3(-hub, 0, dz), GOLD, Vector3.DOWN)
	# the rays
	var w := 0.05 if big else 0.04
	for i in n:
		var a := deg_to_rad(lerpf(12.0, 168.0, float(i) / (n - 1)))
		var long := i % 2 == 0
		_ray(k, g, c, a, hub * 0.85, r if long else r * 0.7, w, 0.004, 0.02 if long else 0.016)
	# the half ring
	var pts := []
	for i in 17:
		var a := PI * i / 16.0
		pts.append(c + Vector3(cos(a) * r, sin(a) * r, 0.022))
	k.tube(g, pts, 0.014, GOLD, 6)


# One tapering ray in a wall's plane (+z out): from radius r0 (w wide) to a point at r1; faces at depth d1, sides back
# to d0 (no back: it is against the wall).
static func _ray(k, g: SurfaceTool, c: Vector3, a: float, r0: float, r1: float, w: float, d0: float, d1: float) -> void:
	var dir := Vector3(cos(a), sin(a), 0)
	var side := Vector3(-sin(a), cos(a), 0)
	var bl := c + dir * r0 - side * w * 0.5
	var br := c + dir * r0 + side * w * 0.5
	var tp := c + dir * r1
	var f := Vector3(0, 0, d1)
	var b := Vector3(0, 0, d0)
	k.tri(g, bl + f, br + f, tp + f, GOLD, Vector3.BACK)
	k.quad(g, bl + b, tp + b, tp + f, bl + f, GOLD, -side + dir * 0.1)
	k.quad(g, br + b, br + f, tp + f, tp + b, GOLD, side + dir * 0.1)


# The same, standing free (seen from both sides): faces at +-t.
static func _ray2(k, g: SurfaceTool, c: Vector3, a: float, r0: float, r1: float, w: float, t: float) -> void:
	var dir := Vector3(cos(a), sin(a), 0)
	var side := Vector3(-sin(a), cos(a), 0)
	var bl := c + dir * r0 - side * w * 0.5
	var br := c + dir * r0 + side * w * 0.5
	var tp := c + dir * r1
	var f := Vector3(0, 0, t)
	k.tri(g, bl + f, br + f, tp + f, GOLD, Vector3.BACK)
	k.tri(g, bl - f, br - f, tp - f, GOLD, Vector3.FORWARD)
	k.quad(g, bl - f, tp - f, tp + f, bl + f, GOLD, -side + dir * 0.1)
	k.quad(g, br - f, br + f, tp + f, tp - f, GOLD, side + dir * 0.1)


# The front door: two gilt columns either side of its stone head, a winged sun over the keystone.
static func _heaven_door(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	for x: float in [-2.565, -1.035]:
		k.lathe(g, [[0.07, 0.0, GOLD], [0.07, 0.05], [0.058, 0.08, null, true], [0.045, 0.11, null, true], [0.04, 1.2],
				[0.045, 2.1], [0.06, 2.2, null, true], [0.075, 2.27], [0.075, 2.3, null, true], [0.0, 2.3]], 16, Vector3(x, -0.01, ZF + 0.04))
		k.blob(g, Vector3(x, 2.35, ZF + 0.04), Vector3.ONE * 0.05, GOLD, 6, 12)
	# the sun: rays on the wall, a disc, a halo round it, wings out of its sides
	var c := Vector3(DOOR_X, 2.88, ZF)
	var n := 13
	for i in n:
		var a := deg_to_rad(lerpf(0.0, 180.0, float(i) / (n - 1)))
		var long := i % 2 == 0
		_ray(k, g, c, a, 0.13, 0.46 if long else 0.33, 0.06, 0.004, 0.02 if long else 0.016)
	k.blob(g, c + Vector3(0, 0, 0.03), Vector3(0.15, 0.15, 0.03), GOLD, 6, 18)
	k.torus(g, c + Vector3(0, 0, 0.04), Vector3.BACK, 0.19, 0.022, GOLD, 28, 6)
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	for sd: float in [-1.0, 1.0]:
		CH._wing(k, c + Vector3(sd * 0.2, -0.04, 0.042), Vector3(sd, 0, 0), 0.85)


# Over the middle of the front parapet: a marble plinth on the coping, a gilt sunburst standing on it in a halo,
# a gilt wing out of either side.
static func _crest(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var z := 2.64
	k.cbox(k.st("paint"), Vector3(0, TOP + 0.075, z), Vector3(0.44, 0.19, 0.3), 0.02, MARBLE)
	var ptop := TOP + 0.17
	k.lathe(g, [[0.14, 0.0, GOLD], [0.14, 0.03], [0.0, 0.03]], 20, Vector3(0, ptop - 0.002, z))
	var c := Vector3(0, ptop + 0.36, z)
	k.torus(g, c, Vector3.BACK, 0.31, 0.035, GOLD, 30, 6)
	k.blob(g, c, Vector3(0.11, 0.11, 0.04), GOLD, 6, 16)
	var n := 16
	for i in n:
		var a := TAU * i / n + PI * 0.5
		var long := i % 2 == 0
		_ray2(k, g, c, a, 0.09, 0.31 if long else 0.22, 0.06, 0.015 if long else 0.011)
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	for sd: float in [-1.0, 1.0]:
		CH._wing(k, Vector3(sd * 0.21, ptop - 0.01, z), Vector3(sd, 0, 0), 1.25)


# ================================================================ hell

static func _hell(k, look: int) -> void:
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	var hs: SurfaceTool = k.st("horn")
	# a skull over every window head, sitting on the wall just above the hood, keystone or arch
	var v := 0
	for st in 3:
		for x: float in ROWS[st]:
			var kk := 0.85
			var bottom := _head(st) + float(LINTEL_TOP[st]) + 0.012
			CC._skull(hs, Vector3(x, bottom + 0.2432 * kk, ZF), Vector3.BACK, kk, BONE.darkened(0.04 * (v % 3)), v % 3)
			v += 1
	_hell_door(k)
	# riveted iron straps round the two front corners, storey by storey (ends inside the bands and the cornice)
	var ir: SurfaceTool = k.st("iron")
	for sx: float in [-1.0, 1.0]:
		for seg: Array in [[0.03, BANDS[0] + 0.02], [BANDS[0] + BAND_H - 0.02, BANDS[1] + 0.02], [BANDS[1] + BAND_H - 0.02, COR0 + 0.02]]:
			var y0: float = seg[0]
			var y1: float = seg[1]
			var ym := (y0 + y1) * 0.5
			# the front leaf and the side leaf (they meet in an L just off the corner)
			k.cbox(ir, Vector3(sx * (XW - 0.07), ym, ZF + 0.012), Vector3(0.15, y1 - y0, 0.016), 0.004, IRON)
			k.cbox(ir, Vector3(sx * (XW + 0.012), ym, ZF - 0.07), Vector3(0.016, y1 - y0, 0.13), 0.004, IRON)
			for i in 2:
				var y := lerpf(y0 + 0.45, y1 - 0.45, float(i))
				_rivet(k, Vector3(sx * (XW - 0.07), y, ZF + 0.02), Vector3.BACK)
				_rivet(k, Vector3(sx * (XW + 0.02), y, ZF - 0.07), Vector3(sx, 0, 0))
	# a jaw of bone teeth hanging from under each band (rooted inside its fascia, out through the moulding under it)
	for b: float in BANDS:
		for i in 12:
			var x := lerpf(-2.4, 2.4, i / 11.0)
			var ln := 0.26 if i % 2 == 0 else 0.2
			var c := IVORY.darkened(0.05 * (i % 3))
			var r := Vector3(x, b + 0.26, ZF + 0.17)
			HH._tube(hs, [r, r + Vector3(0, -ln * 0.5, 0.004), r + Vector3(0, -ln, 0.02)], [0.03, 0.024, 0.0], [c, c, Color(0.55, 0.45, 0.3)], 8)
	# horns grown out of the coping's corners, an ember seam where each comes out
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var sc := 1.0 if sz > 0.0 else 0.72
			var root := Vector3(sx * 2.5, TOP, sz * 2.64)
			_horn(k, root, Vector3(sx, 0, sz * 0.8).normalized(), sc, 18 if sz > 0.0 else 14)
			k.torus(k.st("ember"), root + Vector3(0, 0.008, 0), Vector3.UP, 0.165 * sc, 0.022, Color(1, 0.45, 0.15), 20, 6)
	# bone fangs along the front coping, curving out over the street
	for x: float in [-1.65, -0.9, 0.9, 1.65]:
		var ln := 0.42 if absf(x) > 1.2 else 0.32
		var r := Vector3(x, TOP - 0.03, 2.66)
		_fang(k, [r, r + Vector3(0, ln * 0.55, 0.0), r + Vector3(0, ln * 0.9, 0.08), r + Vector3(0, ln, 0.2)], 0.055, 10, IVORY, 8)
	# the middle: a red stone plinth on the coping, a skull in its face, two horns off its top
	var z := 2.64
	k.cbox(k.st("paint"), Vector3(0, TOP + 0.18, z), Vector3(0.5, 0.42, 0.32), 0.02, RED_STONE if look == 0 else Color(0.2, 0.16, 0.15))
	CC._skull(hs, Vector3(0, TOP + 0.29, z + 0.16), Vector3.BACK, 0.85, BONE, 1)
	for sd: float in [-1.0, 1.0]:
		_horn(k, Vector3(sd * 0.13, TOP + 0.39, z), Vector3(sd, 0, 0.0), 0.55, 12)


# A dome rivet head on a face (out: the face's outward normal).
static func _rivet(k, at: Vector3, out: Vector3) -> void:
	var up := out.normalized()
	var x := up.cross(Vector3.UP if absf(up.y) < 0.9 else Vector3.RIGHT).normalized()
	var bas := Basis(x, up, x.cross(up))
	k.lathe(k.st("ember"), [[0.02, -0.004, Color(1, 0.5, 0.2)], [0.015, 0.006], [0.0, 0.011]], 8, at, Callable(), bas)


# A horn grown from `root` (on a surface facing up): its first few cm below the surface, up, bending `out`, the tip
# turning up again. Bone to a black tip, ribbed.
static func _horn(k, root: Vector3, out: Vector3, sc: float, sides: int) -> void:
	var ctl := [Vector2(0.0, -0.07), Vector2(0.04, 0.5), Vector2(0.62, 0.68), Vector2(0.74, 1.32)]   # (out, up)
	var pts := []
	var radii := []
	var cols := []
	var N := 13
	for i in N + 1:
		var t := float(i) / N
		var u := 1.0 - t
		var lp: Vector2 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
		pts.append(root + (out * lp.x + Vector3.UP * lp.y) * sc)
		var rib := sin(t * 34.0) * (1.0 - t)
		radii.append(0.17 * sc * pow(1.0 - t, 0.85) * (1.0 + 0.05 * rib) * (1.1 if i == 0 else 1.0) if i < N else 0.0)
		cols.append(BONE.lerp(TIP, smoothstep(0.4, 0.97, t)).darkened(0.12 * maxf(-rib, 0.0)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# A tapering bone fang or tusk along a cubic curve (4 control points), r at the root.
static func _fang(k, ctl: Array, r: float, sides: int, col := IVORY, n := 10) -> void:
	var pts := []
	var radii := []
	var cols := []
	for i in n + 1:
		var t := float(i) / n
		var u := 1.0 - t
		pts.append((ctl[0] as Vector3) * u * u * u + (ctl[1] as Vector3) * 3.0 * u * u * t + (ctl[2] as Vector3) * 3.0 * u * t * t + (ctl[3] as Vector3) * t * t * t)
		radii.append(r * pow(1.0 - t, 0.7) if i < n else 0.0)
		cols.append(col.lerp(Color(0.5, 0.4, 0.26), smoothstep(0.5, 1.0, t)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# The front door: two great tusks rising from the pavement either side, bowing in over the door; a skull over the
# keystone between their tips.
static func _hell_door(k) -> void:
	for sd: float in [-1.0, 1.0]:
		var m := func(p: Vector3) -> Vector3:
			return Vector3(DOOR_X + sd * (p.x - DOOR_X), p.y, p.z)
		var ctl := [m.call(Vector3(-2.53, -0.05, ZF + 0.14)), m.call(Vector3(-2.62, 1.3, ZF + 0.15)),
				m.call(Vector3(-2.48, 2.65, ZF + 0.17)), m.call(Vector3(-2.04, 3.1, ZF + 0.24))]
		_fang(k, ctl, 0.088, 14, IVORY, 14)
	# a charred leaf in the doorway (frame's inside x -2.28..-1.32, head 2.247; the dark board behind at z 2.389),
	# iron straps with studs, a ring, and lava light in the gap under it (over the stone sill, behind the threshold)
	var zc := 2.415
	var zf := zc + 0.02
	k.cbox(k.st("paint"), Vector3(DOOR_X, (0.185 + 2.243) * 0.5, zc), Vector3(0.95, 2.243 - 0.185, 0.04), 0.008, Color(0.12, 0.08, 0.07))
	k.cbox(k.st("ember"), Vector3(DOOR_X, 0.17, zc - 0.004), Vector3(0.9, 0.028, 0.026), 0.004, Color(1, 0.45, 0.12))
	var ir: SurfaceTool = k.st("iron")
	for y: float in [0.45, 1.2, 1.95]:
		k.cbox(ir, Vector3(DOOR_X, y, zf + 0.004), Vector3(0.93, 0.075, 0.016), 0.004, IRON)
		for i in 4:
			k.lathe(ir, [[0.018, -0.002, IRON], [0.013, 0.008], [0.0, 0.012]], 8, Vector3(DOOR_X - 0.39 + 0.26 * i, y, zf + 0.012), Callable(), Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN))
	k.torus(ir, Vector3(DOOR_X + 0.3, 0.98, zf + 0.026), Vector3.BACK, 0.07, 0.013, IRON, 18, 6)
	k.lathe(ir, [[0.03, -0.002, IRON], [0.024, 0.012], [0.0, 0.02]], 10, Vector3(DOOR_X + 0.3, 1.062, zf), Callable(), Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN))
	load("res://scripts/crooked_crypt.gd")._skull(k.st("horn"), Vector3(DOOR_X, 2.59 + 0.2432 * 0.88, ZF), Vector3.BACK, 0.88, BONE, 2)
