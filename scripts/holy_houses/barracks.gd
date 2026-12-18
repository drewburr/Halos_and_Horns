# Heavenly / Hellish Barracks: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# Base: medieval/building_barracks_blue (refined_village_a.gd _barracks): four square towers with corbelled
# battlements and slate pyramid roofs round a hipped hall, curtain walls between them, a round-arched gate in a
# porch, a shield (once with crossed swords) over it, banners on the front towers, a sword rack by the gate.
# One family with the castle (castle.gd):
#   heaven: gilt caps on every merlon and a gilt band round every parapet and corbel course, a gilt collar where each
#     pyramid leaves its battlements and a tall gilt spire finial through a level halo on every tower, the hip rolls
#     gilt, white or sky banners with a gilt diamond (gilt balls on their rods), gilt sunbursts over the towers' upper
#     windows; over the gate: the shield turned white / sky with a gilt sunburst fanned out behind it and a winged
#     sword on it, a winged halo above it, the arch beaded in gilt on gilt imposts and jambs, the porch cap banded in
#     gilt; round shields on the front towers, each with a gilt sunburst and rim.
#   hell: the dressed stone turns bone (copings, corbels, plinths, voussoirs), the basalt lifted a little, a bone
#     fang on every merlon, bone hip rolls with bone spines along them, curling horns out of the two outward faces of
#     every pyramid, an iron spike finial with an ember collar and two big horns on every tower, oxblood or black
#     banners with a bone diamond, horned skulls over the towers' upper windows; at the gate two tusks out of the
#     ground framing the arch under a horned skull keystone, the shield dark with a horned skull on it, a chain swagged
#     between the front towers over it; skull-faced round shields on the front towers, a bone spear rack by the gate.
# The plain barracks' crossed swords over the gate and its lead finials are taken off in adjust() (the new emblem and
# finials stand there). Everything is placed in the builder's own (raw) measures and put through _f(), the fit
# refined_village_a.gd gives the barracks (measured on the built model, Dec 17).
# Buckets: "gilt", "paint", "iron", "ember" (core); "horn" only for the UV-less tubes (HH._tube: horns, tusks);
# "own_bone" for Kit-built bone (lathes: fangs, spines, the rack), "own_skull" for the crypt's relief skulls.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")
const CC = preload("res://scripts/crooked_crypt.gd")

const SC := Vector3(0.997691, 1.0, 0.995339)   # the fit's scale and z offset (x and y offsets are 0)
const OZ := -0.009954
const S2 := 1.4142136

# the builder's numbers
const TH := 1.62                    # a tower's half side
const TOWERS := [Vector2(-2.52, -2.9), Vector2(2.52, -2.9), Vector2(-2.52, 2.3), Vector2(2.52, 2.3)]
const PAR_Y := 7.6                  # parapet foot
const PAR_O := 1.77                 # parapet outer apothem (TH + overhang)
const PAR_I := 1.45                 # inner
const MERL_TOP := 8.62              # merlon coping top
const KICK_R := 1.994               # the pyramid's corner radius at its kick
const KICK_Y := 8.25
const APEX_Y := 9.78
const BAND_A := 1.75                # the corbelled band (4.3 - 4.5)
const WALL_Z := 3.88                # the front curtain wall over the porch
const TOWER_FZ := 3.92              # the front towers' front faces
const PZ := 4.45                    # the porch face
const ARCH_C := Vector2(0.0, 1.92)  # the gate arch's centre (radius 0.68)
const SHIELD := Vector3(0.0, 4.3, 3.97)

const GOLD := Color(0.96, 0.8, 0.42)
const WHITE := Color(0.97, 0.96, 0.92)
const SKY := Color(0.55, 0.76, 0.96)
const STEEL := Color(0.86, 0.88, 0.92)
const BONE := Color(0.86, 0.8, 0.68)
const BONE_D := Color(0.62, 0.55, 0.44)
const TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)
const EMBER := Color(1.0, 0.5, 0.2)
const OXBLOOD := Color(0.46, 0.06, 0.04)
const BLACK := Color(0.09, 0.07, 0.07)
const CHAR := Color(0.16, 0.11, 0.09)

static var _cache := {}


static func _f(p: Vector3) -> Vector3:
	return Vector3(p.x * SC.x, p.y * SC.y, p.z * SC.z + OZ)


static func _dir(deg: float) -> Vector3:
	return Vector3(cos(deg_to_rad(deg)), 0.0, sin(deg_to_rad(deg)))


static func _along(d: Vector3) -> Basis:
	var y := d.normalized()
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))


static func _t3(c: Vector2, y: float) -> Vector3:
	return Vector3(c.x, y, c.y)


# a tower's two outward faces (degrees of their outward direction: 90 = +z, 0 = +x)
static func _out_faces(c: Vector2) -> Array:
	return [90.0 if c.y > 0.0 else 270.0, 0.0 if c.x > 0.0 else 180.0]


static func _pyr_rad(y: float) -> float:   # the pyramid's corner radius at height y
	return KICK_R * (APEX_Y - y) / (APEX_Y - KICK_Y)


static func _pyr_n(deg: float) -> Vector3:   # the outward normal of the pyramid face facing deg
	return (_dir(deg) * (APEX_Y - KICK_Y) + Vector3.UP * KICK_R / S2).normalized()


# ---------------------------------------------------------------- build

static func build(k, hv: bool, look: int) -> void:
	for c: Vector2 in TOWERS:
		_battlement(k, c, hv)
		if hv:
			_holy_tower(k, c)
		else:
			_hell_tower(k, c)
	if hv:
		_holy_front(k, look)
	else:
		_hell_front(k, look)
	# the hall's short ridge (refined_village_a.gd's _hip: apex 8.6, z -0.43 .. -0.13)
	HH._ridge(k, _f(Vector3(0, 8.64, -0.43)), _f(Vector3(0, 8.64, -0.13)), 0.15, hv)


# ---------------------------------------------------------------- battlements (both)

static func _corners(c: Vector2, apo: float, y: float) -> Array:
	var out := []
	for i in 4:
		out.append(_t3(c, y) + _dir(45.0 + 90.0 * i) * apo * S2)
	return out


static func _battlement(k, c: Vector2, hv: bool) -> void:
	var oc := _corners(c, PAR_O, 0.0)
	var ic := _corners(c, PAR_I, 0.0)
	if hv:
		_band(k, k.st("gilt"), c, PAR_O, PAR_Y + 0.05, PAR_Y + 0.15, 0.024)
		_band(k, k.st("gilt"), c, BAND_A, 4.345, 4.455, 0.022)
		for i in 4:
			var i1 := (i + 1) % 4
			for j: int in [0, 2, 4]:
				var t0 := j / 5.0
				var t1 := (j + 1) / 5.0
				var q := [(oc[i] as Vector3).lerp(oc[i1], t0), (oc[i] as Vector3).lerp(oc[i1], t1), (ic[i] as Vector3).lerp(ic[i1], t1), (ic[i] as Vector3).lerp(ic[i1], t0)]
				var mid: Vector3 = (q[0] + q[1] + q[2] + q[3]) * 0.25
				# (two sides' corner merlons meet: their caps stand at two heights, never in one plane)
				_cap(k, k.st("gilt"), q.map(func(p: Vector3) -> Vector3: return mid + (p - mid) * 1.12), MERL_TOP - 0.03, MERL_TOP + (0.03 if i % 2 == 0 else 0.045))
	else:
		# a bone fang on every merlon: one in each side's middle, one in each corner
		var bn: SurfaceTool = k.st("own_bone")
		var spots := []
		for i in 4:
			spots.append(((oc[i] as Vector3).lerp(oc[(i + 1) % 4], 0.5) + (ic[i] as Vector3).lerp(ic[(i + 1) % 4], 0.5)) * 0.5)
			spots.append(_t3(c, 0.0) + _dir(45.0 + 90.0 * i) * (PAR_O - 0.16) * S2)
		for p: Vector3 in spots:
			k.lathe(bn, [[0.0, -0.04, BONE], [0.1, -0.04], [0.085, 0.11, null, true], [0.0, 0.36, BONE_D]], 6, _f(Vector3(p.x, MERL_TOP, p.z)))


# A flat-topped cap over a merlon's coping, its foot sunk into the coping (no bottom face).
static func _cap(k, st: SurfaceTool, q: Array, y0: float, y1: float) -> void:
	var cm := Vector3.ZERO
	for p: Vector3 in q:
		cm += p
	cm /= q.size()
	for i in q.size():
		var a: Vector3 = q[i]
		var b: Vector3 = q[(i + 1) % q.size()]
		var out := ((a + b) * 0.5 - cm).normalized()
		k.quad(st, _f(Vector3(a.x, y0, a.z)), _f(Vector3(b.x, y0, b.z)), _f(Vector3(b.x, y1, b.z)), _f(Vector3(a.x, y1, a.z)), GOLD, out)
	k.quad(st, _f(Vector3(q[0].x, y1, q[0].z)), _f(Vector3(q[1].x, y1, q[1].z)), _f(Vector3(q[2].x, y1, q[2].z)), _f(Vector3(q[3].x, y1, q[3].z)), GOLD, Vector3.UP)


# A flat band round a square face (apothem apo), standing `proud` off it, y0 to y1 (front, top and bottom).
static func _band(k, st: SurfaceTool, c: Vector2, apo: float, y0: float, y1: float, proud: float) -> void:
	var o0 := _corners(c, apo + proud, y0)
	var o1 := _corners(c, apo + proud, y1)
	var i0 := _corners(c, apo - 0.02, y0)
	var i1 := _corners(c, apo - 0.02, y1)
	for i in 4:
		var j := (i + 1) % 4
		var d := _dir(90.0 + 90.0 * i)
		k.quad(st, _f(o0[i]), _f(o0[j]), _f(o1[j]), _f(o1[i]), GOLD, d)
		k.quad(st, _f(o1[i]), _f(o1[j]), _f(i1[j]), _f(i1[i]), GOLD, Vector3.UP)
		k.quad(st, _f(o0[i]), _f(o0[j]), _f(i0[j]), _f(i0[i]), GOLD, Vector3.DOWN)


# ---------------------------------------------------------------- heaven

static func _holy_tower(k, c: Vector2) -> void:
	var s := 0.8
	var g: SurfaceTool = k.st("gilt")
	# a gilt collar where the pyramid leaves its battlements (riding on the hip rolls)
	var yc := MERL_TOP + 0.14 * s
	var ring := []
	for i in 4:
		ring.append(_f(_t3(c, yc) + _dir(45.0 + 90.0 * i) * (_pyr_rad(yc) + 0.06 * s)))
	k.tube(g, ring, 0.055 * s, GOLD, 8, false, true)
	# the spire finial: a collar sunk over the apex, a turned neck, an orb, a long spike through a level halo
	var at := _f(_t3(c, APEX_Y))
	var dep := 0.32 * s
	var cr := maxf(_pyr_rad(APEX_Y - dep * 0.6), 0.1)
	k.lathe(g, [[0.0, -dep, GOLD], [cr * 0.9, -dep], [cr * 1.05, -dep * 0.45, null, true], [0.1 * s, 0.05 * s], [0.06 * s, 0.18 * s],
		[0.05 * s, 0.38 * s], [0.1 * s, 0.44 * s, null, true], [0.04 * s, 0.5 * s], [0.0, 0.5 * s]], 12, at)
	k.blob(g, at + Vector3.UP * 0.68 * s, Vector3.ONE * 0.19 * s, GOLD, 6, 12)
	k.lathe(g, [[0.0, 0.8 * s, GOLD], [0.05 * s, 0.84 * s], [0.032 * s, 1.2 * s], [0.0, 2.05 * s]], 8, at)
	k.torus(g, at + Vector3.UP * 1.62 * s, Vector3.UP, 0.5 * s, 0.06 * s, GOLD, 24, 5)
	for i in 4:
		var d := _dir(45.0 + 90.0 * i)
		k.lathe(g, [[0.0, 0.0, GOLD], [0.022 * s, 0.0], [0.0, 0.3 * s]], 5, at + Vector3.UP * 1.62 * s + d * 0.02 * s, Callable(), _along(d))
	# a gilt sunburst over the upper window of each outward face (window 4.65 - 5.72)
	for deg: float in _out_faces(c):
		var d := _dir(deg)
		var p := _t3(c, 6.08) + d * (TH + 0.05)
		k.torus(g, _f(p), d, 0.16, 0.03, GOLD, 16, 4)
		var sd := d.cross(Vector3.UP)
		for r in 7:
			var a := deg_to_rad(-72.0 + 24.0 * r)
			var rd := Vector3.UP * cos(a) + sd * sin(a)
			k.lathe(g, [[0.0, 0.0, GOLD], [0.032, 0.0], [0.0, 0.24 if r % 2 == 0 else 0.16]], 4, _f(p + rd * 0.19 - d * 0.015), Callable(), _along(rd))


static func _holy_front(k, look: int) -> void:
	var g: SurfaceTool = k.st("gilt")
	var p: SurfaceTool = k.st("paint")
	# the porch cap banded in gilt (cap: x +-1.12, z 3.9 .. 4.52, y 3.1 .. 3.26)
	k.cbox(g, _f(Vector3(0, 3.18, 4.532)), Vector3(2.29, 0.08, 0.04), 0.008, GOLD)
	for sx: float in [-1.0, 1.0]:
		k.cbox(g, _f(Vector3(sx * 1.132, 3.18, 4.22)), Vector3(0.04, 0.08, 0.56), 0.008, GOLD)
	# the gate: gilt jamb strips, imposts at the springing, a bead round the arch on the voussoirs' faces
	for sx: float in [-1.0, 1.0]:
		k.cbox(g, _f(Vector3(sx * 0.75, 1.07, PZ + 0.004)), Vector3(0.09, 1.7, 0.05), 0.01, GOLD)
		k.cbox(g, _f(Vector3(sx * 0.79, ARCH_C.y + 0.02, PZ + 0.04)), Vector3(0.2, 0.08, 0.12), 0.012, GOLD)
	var arc := []
	for i in 17:
		var a := PI * i / 16.0
		arc.append(_f(Vector3(ARCH_C.x + cos(a) * 0.72, ARCH_C.y + 0.06 + sin(a) * 0.72, PZ + 0.09)))
	k.tube(g, arc, 0.025, GOLD, 8)
	# behind the shield a gilt sunburst on the wall (rays kept clear of the towers, the porch cap and the halo above)
	for i in 13:
		var a := deg_to_rad(-120.0 + 20.0 * i)
		var dr := Vector2(sin(a), cos(a))
		var ln := 0.95
		if absf(dr.x) > 0.01:
			ln = minf(ln, 0.8 / absf(dr.x))
		if dr.y > 0.01:
			ln = minf(ln, 0.67 / dr.y)
		elif dr.y < -0.01:
			ln = minf(ln, 0.78 / -dr.y)
		ln *= 1.0 if i % 2 == 0 else 0.86
		var d3 := Vector3(dr.x, dr.y, 0.0)
		k.lathe(g, [[0.0, 0.0, GOLD], [0.05, 0.0], [0.0, ln - 0.42]], 5, _f(Vector3(SHIELD.x, SHIELD.y, WALL_Z + 0.02) + d3 * 0.42), Callable(), _along(d3))
	# the winged sword on the shield (the shield's face is at z 4.03): a steel blade point down, a gilt guard, grip
	# and pommel, gilt wings out of the guard
	var bz := 4.046
	_plate(k, p, [Vector2(-0.04, 0.46), Vector2(-0.04, -0.26), Vector2(0.0, -0.4), Vector2(0.04, -0.26), Vector2(0.04, 0.46)], Vector3(SHIELD.x, 4.0, bz), 0.02, STEEL)
	k.cbox(g, _f(Vector3(0, 4.48, 4.05)), Vector3(0.34, 0.05, 0.05), 0.012, GOLD)
	k.bar(g, _f(Vector3(0, 4.5, 4.05)), _f(Vector3(0, 4.66, 4.05)), 0.022, GOLD, 8)
	k.blob(g, _f(Vector3(0, 4.69, 4.05)), Vector3.ONE * 0.04, GOLD, 5, 10)
	for sx: float in [-1.0, 1.0]:
		load("res://scripts/cloud_houses.gd")._wing(k, _f(Vector3(sx * 0.14, 4.5, 4.064)), Vector3(sx, 0, 0), 0.55)
	# a winged halo over it, on the wall under the coping
	HH._winged_halo(k, _f(Vector3(0, 5.02, WALL_Z - 0.04)), Vector3.BACK, 0.75)
	# gilt balls on the banner rods' ends (rods: y 4.02, x +-0.5 about the towers, z 3.97)
	for bx: float in [-2.52, 2.52]:
		for e: float in [-1.0, 1.0]:
			k.blob(g, _f(Vector3(bx + e * 0.52, 4.02, 3.97)), Vector3.ONE * 0.045, GOLD, 5, 10)
	# round shields on the front towers, each with a gilt rim and a gilt sunburst
	for sx: float in [-1.0, 1.0]:
		var c := Vector3(sx * 3.52, 2.7, TOWER_FZ + 0.012)
		_round_shield(k, c, WHITE if look == 0 else SKY, true)
		k.blob(g, _f(c + Vector3(0, 0, 0.09)), Vector3(0.07, 0.07, 0.035), GOLD, 5, 10)
		for r in 12:
			var a := TAU * r / 12.0
			var rd := Vector3(cos(a), sin(a), 0.0)
			var r0 := 0.1
			var r1 := 0.32 if r % 2 == 0 else 0.24
			var a0 := c + rd * r0 + Vector3(0, 0, _dome(r0) + 0.008)
			var a1 := c + rd * r1 + Vector3(0, 0, _dome(r1) + 0.004)
			k.lathe(g, [[0.0, 0.0, GOLD], [0.026, 0.0], [0.0, a0.distance_to(a1)]], 4, _f(a0), Callable(), _along(a1 - a0))


# A flat plate: a convex outline (x, y) at o, facing +z, th thick (from o.z back), its edges round.
static func _plate(k, st: SurfaceTool, pts: Array, o: Vector3, th: float, col: Color) -> void:
	var n := pts.size()
	var fr := pts.map(func(q: Vector2) -> Vector3: return _f(o + Vector3(q.x, q.y, th * 0.5)))
	var bk := pts.map(func(q: Vector2) -> Vector3: return _f(o + Vector3(q.x, q.y, -th * 0.5)))
	for i in range(1, n - 1):
		k.tri(st, fr[0], fr[i], fr[i + 1], col, Vector3.BACK)
		k.tri(st, bk[0], bk[i], bk[i + 1], col.darkened(0.2), Vector3.FORWARD)
	for i in n:
		var j := (i + 1) % n
		var e: Vector2 = (pts[j] as Vector2) - (pts[i] as Vector2)
		k.grp(st)
		k.quad(st, fr[i], fr[j], bk[j], bk[i], col.darkened(0.1), Vector3(e.y, -e.x, 0.0))


# ---------------------------------------------------------------- the round shields (both)

const RS := 0.42

static func _dome(r: float) -> float:   # the shield's face height (out from its back) at radius r
	if r < RS * 0.5:
		return 0.095 - 0.01 * r / (RS * 0.5)
	return 0.085 - 0.025 * (r - RS * 0.5) / (RS * 0.46)


static func _round_shield(k, c: Vector3, field: Color, hv: bool) -> void:
	k.lathe(k.st("paint"), [[0.0, 0.0, field.darkened(0.25)], [RS, 0.0], [RS, 0.04], [RS * 0.96, 0.06, field], [RS * 0.5, 0.085], [0.0, 0.095]], 20, _f(c), Callable(), _along(Vector3.BACK))
	if hv:
		k.torus(k.st("gilt"), _f(c + Vector3(0, 0, 0.05)), Vector3.BACK, RS - 0.012, 0.026, GOLD, 24, 5)
	else:
		k.torus(k.st("iron"), _f(c + Vector3(0, 0, 0.05)), Vector3.BACK, RS - 0.012, 0.026, IRON, 20, 5)


# ---------------------------------------------------------------- hell

static func _hell_tower(k, c: Vector2) -> void:
	var s := 0.8
	var bn: SurfaceTool = k.st("own_bone")
	# bone spines along every hip, above the merlons
	var t_lo := (MERL_TOP + 0.1 - KICK_Y) / (APEX_Y - KICK_Y)
	var apex := _t3(c, APEX_Y)
	for i in 4:
		var d := _dir(45.0 + 90.0 * i)
		var kp := _t3(c, KICK_Y) + d * KICK_R
		var L := (apex - kp).normalized()
		var no := (d - L * d.dot(L)).normalized()
		var ts := [0.12, 0.38, 0.62]
		for ti in ts.size():
			var t: float = t_lo + (1.0 - t_lo) * float(ts[ti])
			var hp := kp.lerp(apex, t)
			var ln := 0.42 * (1.0 - 0.25 * ti / ts.size())
			var dr := (no + L * 0.55).normalized()
			k.lathe(bn, [[0.0, -0.05, BONE], [0.07, -0.05], [0.056, ln * 0.35, null, true], [0.0, ln, BONE_D]], 6, _f(hp - no * 0.02), Callable(), _along(dr))
	# curling horns out of the two outward faces, just over the battlements
	var yh := MERL_TOP + 0.3 * s
	for deg: float in _out_faces(c):
		var hp := _t3(c, yh) + _dir(deg) * _pyr_rad(yh) / S2
		_horn(k, hp, _pyr_n(deg), _dir(deg).cross(Vector3.UP), 0.95 * s)
	# the spike finial: an iron collar sunk over the apex, an ember ring, a tall spike, two big horns sweeping out
	var at := _f(apex)
	var dep := 0.34 * s
	var cr := maxf(_pyr_rad(APEX_Y - dep * 0.6), 0.1)
	var ir: SurfaceTool = k.st("iron")
	k.lathe(ir, [[0.0, -dep, IRON], [cr * 0.9, -dep], [cr * 1.08, -dep * 0.4, null, true], [0.13 * s, 0.1 * s], [0.09 * s, 0.26 * s, null, true],
		[0.05 * s, 0.3 * s], [0.07 * s, 0.6 * s, null, true], [0.0, 2.0 * s]], 8, at)
	k.torus(k.st("ember"), at + Vector3.UP * 0.2 * s, Vector3.UP, 0.12 * s, 0.035 * s, EMBER, 12, 4)
	k.blob(k.st("ember"), at + Vector3.UP * 0.72 * s, Vector3(0.1, 0.12, 0.1) * s, EMBER, 4, 8)
	var fwd := Vector3.BACK if c.y > 0.0 else Vector3.FORWARD
	for sd: float in [-1.0, 1.0]:
		var side := Vector3(sd, 0, 0)
		_horn(k, apex + Vector3.UP * 0.06 * s + side * 0.08 * s, (side + Vector3.UP * 0.15).normalized(), fwd, 1.05 * s)
	# a skull over the upper window of the front towers' outward faces (window top 5.72; k under the crypt's fine
	# subdivision, horns only on the gate's skulls: triangles)
	if c.y > 0.0:
		for deg: float in _out_faces(c):
			var d := _dir(deg)
			CC._skull(k.st("own_skull"), _f(_t3(c, 5.92) + d * (TH + 0.005)), d, 0.86, Color(0.84, 0.79, 0.68), 0)


# A horn out of a surface at root (raw), growing along o, then curling up, a little sweep toward `side`: bone to a black
# tip, its root sunk well into the surface (castle.gd's).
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


# A horned skull (the crypt's relief skull, k = 1.4 * sc, set in the face at `at` (fitted)), horns from its temples.
static func _skull_key(k, at: Vector3, out: Vector3, sc: float) -> void:
	var o := Vector3(out.x, 0, out.z).normalized()
	var side := o.cross(Vector3.UP).normalized()
	CC._skull(k.st("own_skull"), at, o, 1.4 * sc, Color(0.84, 0.79, 0.68), 0)
	for s: float in [-1.0, 1.0]:
		HH._horn(k, at + side * s * 0.16 * sc + Vector3.UP * 0.14 * sc + o * 0.08 * sc, Basis(side * s, Vector3.UP, o), 0.42 * sc)


static func _hell_front(k, look: int) -> void:
	var hn: SurfaceTool = k.st("horn")
	# two tusks out of the ground framing the gate, their tips curling in over the arch
	for sd: float in [-1.0, 1.0]:
		var x0 := sd * 0.9
		var ctl := [Vector3(x0, -0.2, PZ + 0.36), Vector3(x0 + sd * 0.12, 1.2, PZ + 0.42), Vector3(x0 + sd * 0.04, 2.35, PZ + 0.36),
			Vector3(sd * 0.42, 2.62, PZ + 0.2)]
		var pts := []
		var radii := []
		var cols := []
		var N := 12
		for i in N + 1:
			var t := float(i) / N
			var u := 1.0 - t
			var lp: Vector3 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
			pts.append(_f(lp))
			radii.append(0.13 * pow(1.0 - t, 0.7) if i < N else 0.0)
			cols.append(BONE.lerp(BONE_D, smoothstep(0.5, 1.0, t)).darkened(0.08 * float(i % 2)))
		HH._tube(hn, pts, radii, cols, 8)
	# a horned skull keystone over the arch (under the porch cap at 3.1)
	_skull_key(k, _f(Vector3(0, 2.8, PZ + 0.065)), Vector3.BACK, 0.9)
	# the shield over the gate: a horned skull on it (its face at z 4.03)
	_skull_key(k, _f(Vector3(SHIELD.x, SHIELD.y - 0.02, 4.03)), Vector3.BACK, 1.15)
	# a chain swagged between the front towers over the shield
	_chain(k, Vector3(-1.25, 5.55, TOWER_FZ), Vector3(1.25, 5.55, TOWER_FZ), 0.42, Vector3.BACK)
	# skull-faced round shields on the front towers
	for sx: float in [-1.0, 1.0]:
		var c := Vector3(sx * 3.52, 2.7, TOWER_FZ + 0.012)
		_round_shield(k, c, OXBLOOD if look == 0 else BLACK, false)
		CC._skull(k.st("own_skull"), _f(c + Vector3(0, -0.02, 0.088)), Vector3.BACK, 0.8, Color(0.84, 0.79, 0.68), 1)
		for r in 6:
			var a := TAU * (r + 0.5) / 6.0
			var sp := c + Vector3(cos(a), sin(a), 0.0) * 0.33
			k.blob(k.st("iron"), _f(sp + Vector3(0, 0, _dome(0.33))), Vector3(0.03, 0.03, 0.022), IRON, 4, 8)
	_spear_rack(k)


# A bone spear rack right of the gate: two femur uprights, a femur across them, four spears leaning on it.
static func _spear_rack(k) -> void:
	var bn: SurfaceTool = k.st("own_bone")
	var z := 4.3
	var fem := [[0.0, 0.0, BONE_D], [0.095, 0.0], [0.1, 0.06, BONE], [0.065, 0.18], [0.054, 0.6], [0.06, 1.1], [0.1, 1.23, null, true], [0.09, 1.31], [0.0, 1.37, BONE_D]]
	for x: float in [1.38, 2.48]:
		k.lathe(bn, fem, 8, _f(Vector3(x, 0.0, z)))
		k.blob(bn, _f(Vector3(x, 1.33, z)), Vector3(0.085, 0.06, 0.085), BONE, 4, 8)
	var bar := [[0.0, 0.0, BONE_D], [0.06, 0.0], [0.065, 0.05, BONE], [0.04, 0.14], [0.034, 0.6], [0.04, 1.06], [0.065, 1.15, null, true], [0.06, 1.2], [0.0, 1.24, BONE_D]]
	k.lathe(bn, bar, 8, _f(Vector3(1.31, 1.2, z + 0.06)), Callable(), _along(Vector3.RIGHT))
	var ir: SurfaceTool = k.st("iron")
	var pt: SurfaceTool = k.st("paint")
	for x: float in [1.62, 1.86, 2.1, 2.3]:
		var foot := Vector3(x + (x - 1.95) * 0.06, 0.0, 4.6)
		var touch := Vector3(x, 1.2, z + 0.06 + 0.034 + 0.024)
		var d := (touch - foot).normalized()
		var top := foot + d * 2.0
		k.bar(pt, _f(foot), _f(top), 0.022, CHAR, 6)
		k.lathe(ir, [[0.0, -0.06, IRON], [0.03, -0.06], [0.03, 0.0], [0.055, 0.09], [0.0, 0.3]], 4, _f(top), Callable(), _along(d))


# A chain swagged from a to b (raw, on faces facing `out`), sagging `sag`, from two iron eye bolts.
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


# "own_bone" (Kit-built bone: lathes and blobs carry UVs) and "own_skull" (the crypt's skulls): the core's bone.
static func material(_bucket: String) -> Material:
	return HH._mat("horn")


# ---------------------------------------------------------------- the built barracks

# The plain barracks' crossed swords over the gate go (the emblem stands there now) and its lead finials (the new ones
# stand on the apexes); the shield turns white / sky (heaven) or oxblood / black (hell); the hip rolls turn gilt or
# bone; the banners white or sky with a gilt diamond (heaven), oxblood or black with a bone one (hell); in hell the
# dressed stone turns bone, the basalt is lifted a little and the charred slate turns a dark oxblood.
static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var in_crest := func(c: Vector3) -> bool: return absf(c.x) < 0.85 and c.y > 3.4 and c.y < 5.2 and c.z > 3.95
	var field: Color = (WHITE if look == 0 else SKY) if hv else (OXBLOOD if look == 0 else BLACK)
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not (mi.mesh is ArrayMesh) or String(mi.name).begins_with("Ornament"):
			continue
		match String(mi.name):
			"Gold":
				mi.mesh = _remesh(mi.mesh, "gold", hv, look, func(c: Vector3) -> bool: return not in_crest.call(c), Callable())
			"Iron":
				mi.mesh = _remesh(mi.mesh, "iron", hv, look, func(c: Vector3) -> bool: return not (in_crest.call(c) and c.z > 4.058), Callable())
			"Paint":
				mi.mesh = _remesh(mi.mesh, "paint", hv, look, func(c: Vector3) -> bool: return not (in_crest.call(c) and c.z > 4.04),
					func(col: Color, v: Vector3) -> Color:
						if absf(v.x) < 0.57 and v.y > 3.58 and v.y < 4.87 and v.z > 3.96 and v.z < 4.036:
							var f := field if v.z > 4.02 else field.darkened(0.2)
							return Color(f.r, f.g, f.b, col.a)
						return col)
			"Lead":
				var lc := GOLD if hv else BONE
				mi.mesh = _remesh(mi.mesh, "lead", hv, look, func(c: Vector3) -> bool: return c.y < 9.5,
					func(col: Color, _v: Vector3) -> Color: return Color(lc.r, lc.g, lc.b, col.a))
				mi.material_override = HH._mat("gilt" if hv else "horn")
			"Canvas":
				var dev: Color = GOLD if hv else BONE
				var pc: PackedColorArray = (mi.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_COLOR]
				var lo := 1.0
				var hi := 0.0
				for col: Color in pc:
					lo = minf(lo, col.get_luminance())
					hi = maxf(hi, col.get_luminance())
				var th := (lo + hi) * 0.5
				mi.mesh = _remesh(mi.mesh, "canvas", hv, look, Callable(), func(col: Color, _v: Vector3) -> Color:
					var u := dev if col.get_luminance() > th else field
					return Color(u.r, u.g, u.b, col.a))
			"Slate":
				if not hv and look == 0:
					mi.mesh = _remesh(mi.mesh, "slate", hv, look, Callable(), func(col: Color, _v: Vector3) -> Color:
						return Color(minf(col.r * 1.55, 1.0), col.g * 0.85, col.b * 0.8, col.a))
			"Stone":
				if not hv:
					var lift := 1.22 if look == 0 else 1.06
					var bone := Color(0.8, 0.74, 0.62) if look == 0 else Color(0.78, 0.71, 0.58)
					mi.mesh = _remesh(mi.mesh, "stone", hv, look, Callable(), func(col: Color, _v: Vector3) -> Color:
						if col.a < 0.4:
							var l := clampf((col.r * 0.3 + col.g * 0.59 + col.b * 0.11) / 0.3, 0.8, 1.1)
							return Color(bone.r * l, bone.g * l, bone.b * l, col.a)
						return Color(minf(col.r * lift, 1.0), minf(col.g * lift, 1.0), minf(col.b * lift, 1.0), col.a))


# A copy of a built mesh (raw space) with some triangles left out (keep(centre) false) and/or its colours changed
# (recol(colour, vertex)); cached.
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
				pc[i] = recol.call(pc[i], verts[i])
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
