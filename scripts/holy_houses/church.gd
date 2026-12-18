# Heavenly / Hellish Church (base medieval/building_church_blue: refined_village_a.gd `_church`, a rubble nave along z
# with two gabled bays a side and a lancet behind them, a big pointed east window in the back gable, a square ashlar
# west tower at the front (+z) with the arched door under a gabled stone hood, a lancet and three louvred belfry
# openings, a broach spire with lead hips and a gilt winged orb on top).
# Third pass (note #25, Dec 18), rebuilt from an empty file. One church, two fates:
#   heaven: Heaven's own church, open and kept. Every window is stained glass; the east window has white stone
#     Y-tracery with an oculus round a gilt boss. The doors stand open, folded back against the hall, a blue runner
#     down the floor and the far end glowing warm; brass lanterns either side, the herald's two gilt trumpets crossed
#     on the door hood, two stone urns of angel's trumpets (white, hanging bells) flanking the step. The belfry is lit
#     warm behind its louvres, a halo floats over the winged orb, small gilt finials on the bay gables. A churchyard
#     of white lilies in kerbed beds (east end, under both lancets, beside the tower), a blush rose climbing the east
#     wall, doves on the ridge and on the belfry sill.
#   hell: the same church desecrated and left. The bell has fallen through the tower and lies in the broken doorway;
#     one door leaf hangs off its top hinge, the other leans against the tower; the chain that barred them lies snapped
#     with its padlock. Beyond, a dark hall lit by the embers of a fire. The spire is cracked and leans, its slates
#     burst at the crack and holed; its winged orb has toppled to the ground beside the tower (a wing snapped off),
#     the bare rod bent over. The stained glass is smashed (shards left in the frames and in the grass), windows boarded,
#     the east window's tracery broken. Gravestones knocked over, a skull by one; a dead bramble on the east wall,
#     dead stalks; a burnt hole in the roof, slipped and fallen slates, rubble; cobwebs; ravens.
# Coordinates are the builder's own (raw); F() maps them onto the fitted model (_fit scales it by under 1.2 %).
# Nothing that rests on a face is nearer than 5 mm to it; crossing boards lie in their own layers.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

# _fit's scale and shift for this model (measured on the built model)
const SX := 0.994203
const SY := 0.996947
const SZ := 0.988588
const OZ := 0.014829

# the builder's numbers (refined_village_a.gd _church)
const NX := 2.45           # nave walls
const NZ0 := -3.1          # its east gable
const YE := 2.35           # the nave roof's top at the eave (x = EX)
const YR := 5.3            # and at the ridge
const EX := 2.98
const TZ := 1.7            # the tower's middle (z), half width, top
const TH := 1.6
const TOP := 5.7
const BX := 2.95           # the bays' gable faces (x mirrored)
const BAYS := [-0.6, 1.4]
const FZ := 3.3            # the tower's front face
const FLOOR := 0.34        # the tower plinth's top: the doorway's floor
const HALL_X := 0.535      # the hall drawn inside the open door
const HALL_Y := 2.42
const HALL_Z := 0.75
const RIDGE_TOP := 5.366   # the nave's ridge tiles' top

const GOLD := Color(0.96, 0.8, 0.42)
const IRON := Color(0.13, 0.11, 0.1)
const RUST := Color(0.3, 0.15, 0.08)
const BRONZE := Color(0.42, 0.3, 0.16)
const BONE := Color(0.76, 0.7, 0.57)
const WHITE := Color(0.97, 0.96, 0.93)
const PETAL := Color(0.99, 0.98, 0.95)
const LEAF := Color(0.26, 0.48, 0.21)
const LEAF2 := Color(0.34, 0.57, 0.27)
const SOIL := Color(0.29, 0.2, 0.13)
const DEAD := Color(0.25, 0.2, 0.15)
const WEB := Color(0.8, 0.79, 0.76)
const BIRD := Color(0.06, 0.06, 0.075)

# the hell spire's crack and lean (raw space): above LEAN_Y it turns by LEAN_MAX toward LEAN_DIR
const LEAN_Y := 6.55
const LEAN_MAX := 0.26
const LEAN_DIR := Vector3(0.8, 0.0, -0.6)


static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * SX, p.y * SY, p.z * SZ + OZ)


static var _own := {}
static func material(bucket: String) -> Material:
	if _own.has(bucket):
		return _own[bucket]
	var RV: GDScript = load("res://scripts/refined_village_a.gd")
	var RM: GDScript = load("res://scripts/refined_models.gd")
	var m: Material
	match bucket:
		"own_stone_holy":
			m = HH.cond_mat(RV._mat("stone"), -1.0)
		"own_stone_hell":
			m = HH.cond_mat(RV._mat("stone"), 1.0)
		"own_oak_holy":
			m = HH.cond_mat(RV._mat("oak"), -1.0)
		"own_oak_hell":
			m = HH.cond_mat(RV._mat("oak"), 1.0)
		"own_glow_holy":
			m = RM._glow(Color(1.0, 0.84, 0.58), 1.3)
		"own_glow_belfry":
			m = RM._glow(Color(1.0, 0.8, 0.5), 0.9)
		"own_shard":
			var g := StandardMaterial3D.new()
			g.vertex_color_use_as_albedo = true
			g.roughness = 0.1
			g.metallic = 0.1
			g.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
			g.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = g
		_:
			m = RM._paint(Color.WHITE, 0.8, 0.0)
	_own[bucket] = m
	return m


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2525 + (0 if hv else 61) + look * 13
	if hv:
		_heaven(k, look, rng)
	else:
		_hell(k, look, rng)


# ================================================================ the openings and small makers

# An opening: [centre of its foot on the face, out, half width, bottom, top, depth of the glass behind the face]
static func _op(nm: String) -> Array:
	match nm:
		"east": return [Vector3(0, 0, NZ0), Vector3.FORWARD, 0.5, 1.1, 3.75, 0.3]
		"lan_r": return [Vector3(NX, 0, -2.2), Vector3.RIGHT, 0.25, 0.95, 2.25, 0.25]
		"lan_l": return [Vector3(-NX, 0, -2.2), Vector3.LEFT, 0.25, 0.95, 2.25, 0.25]
		"bay_r0": return [Vector3(BX, 0, -0.6), Vector3.RIGHT, 0.24, 0.42, 1.5, 0.2]
		"bay_r1": return [Vector3(BX, 0, 1.4), Vector3.RIGHT, 0.24, 0.42, 1.5, 0.2]
		"bay_l0": return [Vector3(-BX, 0, -0.6), Vector3.LEFT, 0.24, 0.42, 1.5, 0.2]
		"bay_l1": return [Vector3(-BX, 0, 1.4), Vector3.LEFT, 0.24, 0.42, 1.5, 0.2]
		"tower": return [Vector3(0, 0, FZ), Vector3.BACK, 0.2, 3.42, 3.94, 0.24]
		"bel_f": return [Vector3(0, 0, FZ), Vector3.BACK, 0.42, 4.2, 5.35, 0.24]
		"bel_l": return [Vector3(-TH, 0, TZ), Vector3.LEFT, 0.42, 4.2, 5.35, 0.24]
		"bel_r": return [Vector3(TH, 0, TZ), Vector3.RIGHT, 0.42, 4.2, 5.35, 0.24]
	return [Vector3(0, 0, FZ), Vector3.BACK, 0.55, 0.0, 2.35, 0.24]   # "door"


# The opening's frame: x along the face (seen from outside, left to right), y up, z out; origin at its foot's middle.
static func _T(op: Array) -> Transform3D:
	var n: Vector3 = op[1]
	return Transform3D(Basis(Vector3.UP.cross(n), Vector3.UP, n), op[0])


# A pointed (equilateral) arch's outline in the frame (x from -hw to hw), counter-clockwise from the bottom left.
static func _arch(hw: float, y0: float, y1: float, seg := 6) -> Array:
	var w := hw * 2.0
	var spring := y1 - w * 0.866
	var pts := [Vector2(-hw, y0), Vector2(hw, y0)]
	for i in seg + 1:
		var a := deg_to_rad(60.0) * i / seg
		pts.append(Vector2(-hw + cos(a) * w, spring + sin(a) * w))
	for i in range(1, seg):
		var a := deg_to_rad(120.0) + deg_to_rad(60.0) * i / seg
		pts.append(Vector2(hw + cos(a) * w, spring + sin(a) * w))
	return pts


static func _axis(ax: Vector3) -> Basis:
	ax = ax.normalized()
	var x := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, ax, x.cross(ax))


static func _box(k, st: SurfaceTool, c: Vector3, sz: Vector3, col: Color, bas := Basis(), ch := 0.004, grain := false) -> void:
	if grain:
		k.board(st, F(c), sz, col, bas, ch)
	else:
		k.cbox(st, F(c), sz, ch, col, bas)


static func _bar(k, st: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color, n := 6) -> void:
	k.bar(st, F(a), F(b), r, col, n)


static func _tube(k, st: SurfaceTool, pts: Array, r: float, col: Color, n := 5) -> void:
	k.tube(st, pts.map(func(p: Vector3) -> Vector3: return F(p)), r, col, n)


# A flat plate of a (star-shaped) outline in T's xy plane, th thick (z from -th/2 to th/2).
static func _plate(k, s: SurfaceTool, T: Transform3D, pts: Array, th: float, col: Color) -> void:
	var n := T.basis.z.normalized()
	var m := pts.size()
	var c := Vector2.ZERO
	for p: Vector2 in pts:
		c += p
	c /= m
	var f := func(p: Vector2, z: float) -> Vector3: return F(T * Vector3(p.x, p.y, z))
	var h := th * 0.5
	k.grp(s)
	for i in m:
		k.tri(s, f.call(c, h), f.call(pts[i], h), f.call(pts[(i + 1) % m], h), col, n)
	k.grp(s)
	for i in m:
		k.tri(s, f.call(c, -h), f.call(pts[(i + 1) % m], -h), f.call(pts[i], -h), col.darkened(0.12), -n)
	for i in m:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % m]
		var e := b - a
		var o2 := Vector2(e.y, -e.x).normalized()
		if o2.dot((a + b) * 0.5 - c) < 0.0:
			o2 = -o2
		k.grp(s)
		k.quad(s, f.call(a, h), f.call(b, h), f.call(b, -h), f.call(a, -h), col.darkened(0.06), T.basis * Vector3(o2.x, o2.y, 0))


static func _nail(k, st: SurfaceTool, at: Vector3, out: Vector3, col: Color) -> void:
	var x := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized()
	k.lathe(st, [[0.0, -0.002, col], [0.008, -0.002], [0.008, 0.002], [0.0, 0.004]], 6, F(at), Callable(), Basis(x, out, x.cross(out)))


# A leaf blade from root along dir, folded a little along its rib, both sides drawn.
static func _leaf(k, st: SurfaceTool, root: Vector3, dir: Vector3, nrm: Vector3, len: float, wid: float, col: Color) -> void:
	dir = dir.normalized()
	var w := nrm.cross(dir).normalized()
	nrm = dir.cross(w).normalized() * signf(dir.cross(w).dot(nrm))
	var tip := F(root + dir * len)
	var a := F(root + dir * len * 0.38 + w * wid * 0.5 - nrm * wid * 0.12)
	var b := F(root + dir * len * 0.38 - w * wid * 0.5 - nrm * wid * 0.12)
	var R := F(root)
	var o := nrm * 0.0012
	k.tri(st, R, a, tip, col, nrm)
	k.tri(st, R, tip, b, col, nrm)
	k.tri(st, R - o, a - o, tip - o, col.darkened(0.15), -nrm)
	k.tri(st, R - o, tip - o, b - o, col.darkened(0.15), -nrm)


# A perching bird (a dove, or a raven), feet at `feet`, facing `face` (level), scale sc.
static func _bird(k, feet: Vector3, face: Vector3, sc: float, raven: bool) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var st: SurfaceTool = k.st("iron") if raven else k.st("paint")
	var eye_st: SurfaceTool = k.st("ember") if raven else k.st("paint")
	var col := BIRD if raven else WHITE
	var beak := Color(0.13, 0.12, 0.12) if raven else Color(0.86, 0.6, 0.56)
	var eye := Color(1, 0.3, 0.1) if raven else Color(0.08, 0.06, 0.06)
	var leg := Color(0.08, 0.07, 0.07) if raven else Color(0.86, 0.6, 0.56)
	var f := Vector3(face.x, 0, face.z).normalized()
	var s := Vector3.UP.cross(f).normalized()
	var bf := (f * cos(0.3) + Vector3.UP * sin(0.3)).normalized()
	var bu := bf.cross(s).normalized()
	if bu.y < 0.0:
		bu = -bu
	var c := feet + Vector3.UP * 0.085 * sc
	CH._ell(k, st, F(c), Basis(bf, bu, s), Vector3(0.11, 0.07, 0.066) * sc, col, 6, 12)
	var head := c + f * 0.1 * sc + Vector3.UP * 0.075 * sc
	k.blob(st, F(head), Vector3.ONE * (0.05 if raven else 0.046) * sc, col, 6, 10)
	if raven:
		k.blob(st, F(head - Vector3.UP * 0.035 * sc + f * 0.005 * sc), Vector3(0.04, 0.035, 0.04) * sc, col, 4, 8, 0.3)
	k.lathe(st, [[0.0, -0.004, beak], [0.017 * sc, 0.0], [0.0, (0.085 if raven else 0.05) * sc]], 8, F(head + f * 0.034 * sc - Vector3.UP * 0.004 * sc), Callable(), _axis(f + Vector3.DOWN * (0.18 if raven else 0.1)))
	for sg: float in [-1.0, 1.0]:
		k.blob(eye_st, F(head + f * 0.022 * sc + s * sg * 0.041 * sc + Vector3.UP * 0.012 * sc), Vector3.ONE * 0.0085 * sc, eye, 3, 6)
	var td := (-f * cos(0.32) - Vector3.UP * sin(0.32)).normalized()
	var tn := td.cross(s).normalized()
	CH._ell(k, st, F(c + td * 0.15 * sc), Basis(td, tn, s), Vector3(0.1, 0.012, 0.045 if raven else 0.04) * sc, col.darkened(0.06), 4, 10)
	for sg: float in [-1.0, 1.0]:
		var wd := (bf * cos(0.25) - Vector3.UP * sin(0.25)).normalized()
		var ws := s * sg
		var wn := wd.cross(ws).normalized()
		CH._ell(k, st, F(c + ws * 0.048 * sc + Vector3.UP * 0.012 * sc - bf * 0.03 * sc), Basis(wd, wn, ws), Vector3(0.115, 0.047, 0.016) * sc, col.darkened(0.08), 4, 10)
		var hip := c - Vector3.UP * 0.05 * sc + s * sg * 0.022 * sc
		var foot := feet + s * sg * 0.022 * sc + Vector3.UP * 0.006
		k.bar(st, F(hip), F(foot), 0.0055 * sc, leg, 4)
		for t: float in [-0.5, 0.0, 0.5]:
			k.bar(st, F(foot), F(foot + f.rotated(Vector3.UP, t) * 0.035 * sc - Vector3.UP * 0.002), 0.0035 * sc, leg, 3)


# The nave roof: a point d up the slope from the eave (side sx), at z, h off the slates; a basis on the slope.
static func _rpt(sx: float, d: float, z: float, h: float) -> Vector3:
	return Vector3(sx * EX, YE, z) + Vector3(-sx * 2.97, 2.95, 0).normalized() * d + Vector3(sx * 2.95, 2.97, 0).normalized() * h


static func _rbas(sx: float, ang: float) -> Basis:
	var n := Vector3(sx * 2.95, 2.97, 0).normalized()
	var up := Vector3(-sx * 2.97, 2.95, 0).normalized()
	return Basis(Vector3.BACK.rotated(n, ang), n, up.rotated(n, ang))


# ================================================================ the doorway (both: the leaf of planks is gone)

# The hall inside the open door: two side walls, a ceiling and a far wall, all facing in (the plinth's top is its floor).
static func _hall(k, hv: bool, look: int) -> void:
	var s: SurfaceTool = k.st("paint")
	var z0 := FZ - 0.245
	var z1 := HALL_Z
	var y0 := FLOOR - 0.03
	# the walls in bands, each with its own colour (shading toward the far end and up: depth, not a flat slab)
	var near := Color(0.9, 0.86, 0.78) if hv else Color(0.1, 0.08, 0.075)
	var far := Color(0.98, 0.9, 0.72) if hv else Color(0.2, 0.06, 0.035)
	var top := Color(0.72, 0.66, 0.56) if hv else Color(0.04, 0.035, 0.035)
	var NB := 4
	for i in NB:
		var za := lerpf(z0, z1, float(i) / NB)
		var zb := lerpf(z0, z1, float(i + 1) / NB)
		var ca := near.lerp(far, float(i) / NB)
		for sx: float in [-1.0, 1.0]:
			var x := sx * HALL_X
			for j in 2:
				var ya := lerpf(y0, HALL_Y, j * 0.5)
				var yb := lerpf(y0, HALL_Y, (j + 1) * 0.5)
				k.grp(s)
				k.quad(s, F(Vector3(x, ya, za)), F(Vector3(x, ya, zb)), F(Vector3(x, yb, zb)), F(Vector3(x, yb, za)), ca.lerp(top, j * 0.6), Vector3(-sx, 0, 0))
		k.grp(s)
		k.quad(s, F(Vector3(-HALL_X, HALL_Y, za)), F(Vector3(HALL_X, HALL_Y, za)), F(Vector3(HALL_X, HALL_Y, zb)), F(Vector3(-HALL_X, HALL_Y, zb)), top.darkened(0.3), Vector3.DOWN)
	for j in 3:
		var ya := lerpf(y0, HALL_Y, j / 3.0)
		var yb := lerpf(y0, HALL_Y, (j + 1) / 3.0)
		k.grp(s)
		k.quad(s, F(Vector3(-HALL_X, ya, z1)), F(Vector3(HALL_X, ya, z1)), F(Vector3(HALL_X, yb, z1)), F(Vector3(-HALL_X, yb, z1)), far.lerp(top, j * 0.45), Vector3.BACK)
	if hv:
		# the altar at the far end: a white stone table, its cloth, two candles lit; a small stained window over it.
		# A blue runner with gilt edges down the floor.
		var blue: Color = [Color(0.36, 0.55, 0.84), Color(0.62, 0.22, 0.24)][look]
		_box(k, s, Vector3(0, FLOOR + 0.004, (z0 + z1) * 0.5 + 0.22), Vector3(0.42, 0.006, z0 - z1 - 0.1), blue, Basis(), 0.002)
		for sx: float in [-1.0, 1.0]:
			_box(k, k.st("gilt"), Vector3(sx * 0.2, FLOOR + 0.008, (z0 + z1) * 0.5 + 0.22), Vector3(0.02, 0.004, z0 - z1 - 0.1), GOLD, Basis(), 0.001)
		var az := z1 + 0.25
		_box(k, k.st("own_stone_holy"), Vector3(0, FLOOR + 0.42, az), Vector3(0.62, 0.84, 0.36), Color(0.95, 0.93, 0.9, 0.2), Basis(), 0.01)
		_box(k, s, Vector3(0, FLOOR + 0.85, az), Vector3(0.7, 0.024, 0.42), WHITE, Basis(), 0.004)
		_box(k, s, Vector3(0, FLOOR + 0.72, az + 0.215), Vector3(0.7, 0.24, 0.008), WHITE, Basis(), 0.002)
		_box(k, k.st("gilt"), Vector3(0, FLOOR + 0.6, az + 0.221), Vector3(0.7, 0.02, 0.006), GOLD, Basis(), 0.002)
		for sx: float in [-1.0, 1.0]:
			var cb := Vector3(sx * 0.24, FLOOR + 0.862, az - 0.05)
			k.lathe(k.st("gilt"), [[0.0, 0.0, GOLD], [0.045, 0.0], [0.04, 0.015], [0.012, 0.03], [0.01, 0.12], [0.03, 0.14], [0.03, 0.15], [0.0, 0.15]], 10, F(cb))
			k.lathe(s, [[0.0, 0.15, WHITE], [0.016, 0.15], [0.016, 0.33], [0.0, 0.335]], 8, F(cb))
			k.blob(k.st("own_glow_holy"), F(cb + Vector3.UP * 0.36), Vector3(0.012, 0.026, 0.012), Color.WHITE, 4, 6)
		_window_lancet(k, Vector3(0, FLOOR + 1.15, z1 + 0.006), 0.16, 0.78)
	else:
		# rubble on the floor
		for i in 4:
			var p := Vector3(0.38 * (1.0 if i % 2 == 0 else -1.0) + 0.04 * i, FLOOR + 0.04, z1 + 0.35 + 0.35 * i)
			k.blob(k.st("own_stone_hell"), F(p), Vector3(0.09, 0.06, 0.08), Color(HH.HELL["stone"][look].r, HH.HELL["stone"][look].g, HH.HELL["stone"][look].b, 0.6), 4, 8, 0.25)


# A small stained-glass lancet on the hall's far wall: coloured panes radiating from a gilt boss, gilt cames round it.
static func _window_lancet(k, foot: Vector3, hw: float, h: float) -> void:
	var st: SurfaceTool = k.st("stained")
	var cols := [Color(0.75, 0.12, 0.16), Color(0.15, 0.3, 0.85), Color(0.95, 0.7, 0.2), Color(0.2, 0.6, 0.35), Color(0.55, 0.25, 0.75)]
	var pts := _arch(hw, 0.0, h, 4)
	var c := Vector2(0, h * 0.55)
	for i in pts.size():
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		k.tri(st, F(foot + Vector3(c.x, c.y, 0)), F(foot + Vector3(a.x, a.y, 0)), F(foot + Vector3(b.x, b.y, 0)), cols[i % cols.size()], Vector3.BACK)
	var g: SurfaceTool = k.st("gilt")
	var ring := pts.map(func(p: Vector2) -> Vector3: return F(foot + Vector3(p.x, p.y, 0.008)))
	ring.append(ring[0])
	k.tube(g, ring, 0.008, GOLD, 4)
	k.blob(g, F(foot + Vector3(c.x, c.y, 0.01)), Vector3(0.02, 0.02, 0.008), GOLD, 4, 8)


# A door leaf (half the pointed door): the frame T has x across the leaf from its hinge edge (0) to its meeting edge
# (0.55), y up from the doorway's floor, z out of its face. ragged: its foot burnt away (hell).
static func _door_leaf(k, T: Transform3D, hv: bool, ragged: bool, rng: RandomNumberGenerator) -> void:
	var w := 0.54
	var spring := 2.35 - 1.1 * 0.866 - FLOOR
	var pts := []
	var foot := 0.005
	if ragged:
		var n := 6
		for i in n + 1:
			var x := w * i / n
			pts.append(Vector2(x, 0.16 + rng.randf_range(0.0, 0.14) * (1.0 if i % 2 == 0 else 0.5)))
	else:
		pts.append(Vector2(0, foot))
		pts.append(Vector2(w, foot))
	# the meeting edge up to the apex, then the arch down to the hinge edge's top (an arch of radius 1.1 round the far
	# springing, x = 1.1 here)
	var top := 2.35 - FLOOR - 0.01
	for i in 7:
		var x := w - w * i / 6.0
		var y := spring + sqrt(maxf(1.1 * 1.1 - (x - 1.1) * (x - 1.1), 0.0)) - 0.01
		pts.append(Vector2(x, minf(y, top)))
	var s: SurfaceTool = k.st("paint")
	var col := Color(0.94, 0.93, 0.9) if hv else Color(0.13, 0.095, 0.08)
	_plate(k, s, T, pts, 0.045, col)
	# the joints between its boards, 3 mm proud: thin fillets
	for j in 3:
		var x := w * (j + 1) / 4.0
		var yt := minf(spring + sqrt(maxf(1.21 - (x - 1.1) * (x - 1.1), 0.0)) - 0.03, top - 0.02)
		var yb := 0.03 if not ragged else 0.32
		k.cbox(s, F(T * Vector3(x, (yb + yt) * 0.5, 0.0255)), Vector3(0.012, yt - yb, 0.006), 0.002, col.darkened(0.25), T.basis)
	# its strap hinges on the face, a ring handle near the meeting edge
	var ms: SurfaceTool = k.st("gilt" if hv else "iron")
	var mc := GOLD if hv else RUST
	for yy: float in [0.35, spring - 0.2]:
		if ragged and yy < 0.5:
			continue
		var c := T * Vector3(w * 0.36, yy, 0.026)
		k.cbox(ms, F(c), Vector3(w * 0.66, 0.05, 0.006), 0.002, mc, T.basis)
	k.torus(ms, F(T * Vector3(w - 0.09, 1.0, 0.05)), T.basis.z, 0.045, 0.007, mc, 12, 4)
	k.bar(ms, F(T * Vector3(w - 0.09, 1.045, 0.02)), F(T * Vector3(w - 0.09, 1.045, 0.045)), 0.012, mc, 6)


# ================================================================ heaven

static func _heaven(k, look: int, rng: RandomNumberGenerator) -> void:
	_hall(k, true, look)
	# the doors folded back against the hall's walls
	for sx: float in [-1.0, 1.0]:
		var hinge := Vector3(sx * 0.5, FLOOR, FZ - 0.26)
		var ang := deg_to_rad(84.0)
		var across := Vector3(-sx * cos(ang), 0, -sin(ang))   # from the hinge toward the meeting edge
		# (its face, once the door's outside, now turned to the hall's middle; the right leaf's frame is mirrored)
		var T := Transform3D(Basis(across, Vector3.UP, across.cross(Vector3.UP).normalized() * -sx), hinge)
		_door_leaf(k, T, true, false, rng)
	_belfry_glow(k)
	_halo(k)
	_tracery(k, true, look)
	_lanterns(k)
	_hood_trumpets(k)
	for sx: float in [-1.0, 1.0]:
		_urn(k, Vector3(sx * 1.18, 0.0, 3.6), look, rng)
	for sx: float in [-1.0, 1.0]:
		for zc: float in BAYS:
			_bay_finial(k, sx, zc)
	# the churchyard: kerbed beds of white lilies
	_lily_bed(k, look, rng, Vector3(0, 0, -3.33), Vector2(0.85, 0.12), Vector3.FORWARD, 7)
	for sx: float in [-1.0, 1.0]:
		_lily_bed(k, look, rng, Vector3(sx * 2.7, 0, -2.0), Vector2(0.14, 0.58), Vector3(sx, 0, 0), 5)
		_lily_bed(k, look, rng, Vector3(sx * 2.06, 0, 2.68), Vector2(0.29, 0.11), Vector3.BACK, 3)
	_climber(k, rng, true)
	# doves: two on the ridge at the east end, one on the belfry's sill
	_bird(k, Vector3(0, RIDGE_TOP, -2.55), Vector3(0.6, 0, -0.8), 1.15, false)
	_bird(k, Vector3(0, RIDGE_TOP, -1.75), Vector3(-0.7, 0, 0.6), 1.1, false)
	_bird(k, Vector3(0.22, 4.206, 3.335), Vector3(1.0, 0, 0.35), 1.0, false)


# The belfry lit warm: a glowing sheet behind the louvres of each opening, 8 mm in front of the dark backing.
static func _belfry_glow(k) -> void:
	var g: SurfaceTool = k.st("own_glow_belfry")
	for nm: String in ["bel_f", "bel_l", "bel_r"]:
		var op := _op(nm)
		var T := _T(op)
		var d := -float(op[5]) + 0.0055
		var pts := _arch(float(op[2]) - 0.01, float(op[3]) + 0.01, float(op[4]) - 0.01)
		var c := Vector2.ZERO
		for p: Vector2 in pts:
			c += p
		c /= pts.size()
		for i in pts.size():
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[(i + 1) % pts.size()]
			k.tri(g, F(T * Vector3(c.x, c.y, d)), F(T * Vector3(a.x, a.y, d)), F(T * Vector3(b.x, b.y, d)), Color.WHITE, T.basis.z)


# A halo floating over the winged orb, tipped a little to the front.
static func _halo(k) -> void:
	var c := Vector3(0, 9.93, TZ + 0.01)
	k.torus(k.st("gilt"), F(c), Vector3(0, 1, 0.22), 0.14, 0.014, GOLD, 32, 6)
	k.torus(k.st("own_glow_holy"), F(c), Vector3(0, 1, 0.22), 0.14, 0.006, Color.WHITE, 32, 4)


# The east window's head: Y-tracery (two pointed lights under the main arch) and an oculus with a quatrefoil, 3 cm in
# front of the window's frame. Heaven: white stone, a gilt boss. Hell: broken, the right light's arch and part of the
# ring gone (their pieces lie in the grass below).
static func _tracery(k, hv: bool, look: int) -> void:
	var op := _op("east")
	var T := _T(op)
	var st: SurfaceTool = k.st("own_stone_holy" if hv else "own_stone_hell")
	var col := Color(0.93, 0.91, 0.87, 0.2) if hv else Color(HH.HELL["stone"][look].r, HH.HELL["stone"][look].g, HH.HELL["stone"][look].b, 0.2).lightened(0.25)
	col.a = 0.2
	var d := -0.3 + 0.09
	var spring := 3.75 - 0.866
	var r := 0.025
	var P := func(x: float, y: float) -> Vector3: return F(T * Vector3(x, y, d))
	# the two lights' heads: each an equilateral arch of width 0.5 springing at the main spring
	for side: float in [-1.0, 1.0]:
		if not hv and side > 0.0:
			continue
		var x0 := -0.5 if side < 0.0 else 0.0
		var x1 := x0 + 0.5
		var pts := []
		for i in 9:
			var a := deg_to_rad(60.0) * i / 8.0
			pts.append(P.call(x0 + cos(a) * 0.5, spring + sin(a) * 0.5))
		for i in range(1, 9):
			var a := deg_to_rad(120.0) + deg_to_rad(60.0) * i / 8.0
			pts.append(P.call(x1 + cos(a) * 0.5, spring + sin(a) * 0.5))
		k.tube(st, pts, r, col, 6)
	# the oculus and its quatrefoil
	var oc := Vector2(0.0, 3.47)
	var ring := []
	var n := 20 if hv else 13
	for i in n + 1:
		var a := TAU * i / 20.0 + (0.0 if hv else 1.2)
		ring.append(P.call(oc.x + cos(a) * 0.155, oc.y + sin(a) * 0.155))
	k.tube(st, ring, r, col, 6)
	if hv:
		for q in 4:
			var a := TAU * q / 4.0 + PI * 0.25
			k.torus(st, P.call(oc.x + cos(a) * 0.062, oc.y + sin(a) * 0.062), T.basis.z, 0.05, 0.011, col, 14, 4)
		k.blob(k.st("gilt"), F(T * Vector3(oc.x, oc.y, d + 0.012)), Vector3(0.026, 0.026, 0.016), GOLD, 5, 10)
		# a short stone stub joining the oculus down to where the lights' heads meet
		k.bar(st, P.call(0.0, 3.315), P.call(0.0, 3.29), r * 0.9, col, 6)


# Brass lanterns on brackets either side of the door, glowing softly.
static func _lanterns(k) -> void:
	var ms: SurfaceTool = k.st("gilt")
	for sx: float in [-1.0, 1.0]:
		var x := sx * 1.08
		_box(k, ms, Vector3(x, 2.42, FZ + 0.011), Vector3(0.08, 0.22, 0.012), GOLD, Basis(), 0.002)
		var tip := Vector3(x, 2.47, FZ + 0.26)
		_bar(k, ms, Vector3(x, 2.48, FZ + 0.01), tip, 0.011, GOLD)
		_bar(k, ms, Vector3(x, 2.33, FZ + 0.01), Vector3(x, 2.47, FZ + 0.16), 0.008, GOLD)
		k.torus(ms, F(tip + Vector3(0, 0.03, 0.02)), Vector3.RIGHT, 0.026, 0.006, GOLD, 12, 4)
		var top := tip + Vector3(0, -0.02, -0.01)
		k.torus(ms, F(top + Vector3(0, -0.02, 0)), Vector3.BACK, 0.018, 0.005, GOLD, 10, 4)
		var b45 := Basis(Vector3.UP, PI / 4.0)
		k.lathe(ms, [[0.0, -0.13, GOLD], [0.11, -0.13], [0.11, -0.118, null, true], [0.0, -0.04]], 4, F(top), Callable(), b45)
		for cx: float in [-0.066, 0.066]:
			for cz: float in [-0.066, 0.066]:
				_bar(k, ms, top + Vector3(cx, -0.33, cz), top + Vector3(cx, -0.13, cz), 0.008, GOLD)
		_box(k, ms, top + Vector3(0, -0.343, 0), Vector3(0.16, 0.026, 0.16), GOLD, Basis(), 0.006)
		k.lathe(ms, [[0.03, 0.0, GOLD], [0.0, -0.05]], 8, F(top + Vector3(0, -0.356, 0)), Callable())
		var gl: SurfaceTool = k.st("own_glow_holy")
		for f: Array in [[Vector3.BACK, Vector3.RIGHT], [Vector3.RIGHT, Vector3.FORWARD], [Vector3.FORWARD, Vector3.LEFT], [Vector3.LEFT, Vector3.BACK]]:
			var nn: Vector3 = f[0]
			var u: Vector3 = f[1]
			var a := top + nn * 0.06 - u * 0.06
			var b := top + nn * 0.06 + u * 0.06
			k.quad(gl, F(a + Vector3.UP * -0.326), F(b + Vector3.UP * -0.326), F(b + Vector3.UP * -0.134), F(a + Vector3.UP * -0.134), Color.WHITE, nn)


# The herald's two gilt trumpets crossed on the door hood's gable, a white ribbon bow where they cross.
static func _hood_trumpets(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var ends := [[Vector3(-0.38, 2.56, 3.53), Vector3(0.28, 2.93, 3.53)], [Vector3(0.38, 2.56, 3.565), Vector3(-0.28, 2.93, 3.565)]]
	for e: Array in ends:
		var a: Vector3 = e[0]
		var b: Vector3 = e[1]
		var dir := (b - a).normalized()
		_bar(k, g, a + dir * 0.03, b - dir * 0.02, 0.011, GOLD, 8)
		# mouthpiece, a knop halfway, the bell
		k.lathe(g, [[0.0, -0.035, GOLD], [0.016, -0.03], [0.008, 0.0], [0.012, 0.03]], 10, F(a + dir * 0.01), Callable(), _axis(dir))
		k.blob(g, F(a.lerp(b, 0.45)), Vector3(0.02, 0.02, 0.02), GOLD, 4, 8)
		k.lathe(g, [[0.012, 0.0, GOLD], [0.016, 0.04], [0.026, 0.075], [0.045, 0.1], [0.04, 0.104, GOLD.darkened(0.3)], [0.0, 0.07]], 14, F(b - dir * 0.03), Callable(), _axis(dir))
	var bow := Vector3(0, 2.735, 3.6)
	var s: SurfaceTool = k.st("paint")
	for sx: float in [-1.0, 1.0]:
		k.blob(s, F(bow + Vector3(sx * 0.045, 0.01, 0)), Vector3(0.042, 0.026, 0.012), WHITE, 4, 8)
		_leaf(k, s, bow + Vector3(sx * 0.01, -0.01, 0.0), Vector3(sx * 0.35, -1.0, 0.0), Vector3.BACK, 0.16, 0.04, WHITE)
	k.blob(s, F(bow), Vector3(0.018, 0.02, 0.016), WHITE, 4, 8)


# A stone urn on a square foot, planted with angel's trumpets: woody stems, broad leaves, white bells hanging down.
static func _urn(k, at: Vector3, look: int, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_stone_holy")
	var sc := Color(0.93, 0.91, 0.87, 0.2) if look == 0 else Color(0.95, 0.87, 0.74, 0.2)
	_box(k, st, at + Vector3(0, 0.05, 0), Vector3(0.28, 0.1, 0.28), sc, Basis(), 0.012)
	k.lathe(st, [[0.0, 0.1, sc], [0.07, 0.1], [0.06, 0.16], [0.12, 0.24], [0.17, 0.36], [0.17, 0.42], [0.19, 0.44], [0.19, 0.47], [0.15, 0.47], [0.0, 0.44]], 16, F(at))
	k.lathe(k.st("gilt"), [[0.172, 0.385, GOLD], [0.176, 0.39], [0.176, 0.405], [0.172, 0.41]], 16, F(at))
	var s: SurfaceTool = k.st("paint")
	k.lathe(s, [[0.15, 0.452, SOIL], [0.0, 0.452]], 12, F(at))
	var stem := Color(0.42, 0.36, 0.26)
	var tops := []
	for i in 3:
		var a := TAU * i / 3.0 + rng.randf() * 0.5
		var top := at + Vector3(cos(a) * 0.2, 1.05 + rng.randf_range(0.0, 0.2), sin(a) * 0.14)
		_tube(k, s, [at + Vector3(cos(a) * 0.03, 0.45, sin(a) * 0.03), at + Vector3(cos(a) * 0.08, 0.75, sin(a) * 0.06), top], 0.013, stem, 5)
		tops.append(top)
	for top: Vector3 in tops:
		# a crown of broad, soft oval leaves, drooping a little
		for j in 7:
			var a := TAU * j / 7.0 + rng.randf() * 0.5
			var d := Vector3(cos(a), rng.randf_range(-0.35, 0.15), sin(a)).normalized()
			_broad_leaf(k, s, top - Vector3.UP * 0.02, d, 0.24, 0.13, LEAF.darkened(rng.randf_range(0.0, 0.15)))
		# two or three trumpets hanging from under the crown: apricot, flaring to five points
		for j in 2 + int(rng.randf() < 0.6):
			var a := rng.randf() * TAU
			var hang := (Vector3(cos(a) * 0.4, -1.0, sin(a) * 0.4)).normalized()
			var root := top + Vector3(cos(a) * 0.07, -0.05, sin(a) * 0.07)
			var lobes := func(t: float) -> float: return absf(cos(t * 2.5))
			var tint := Color(1.0, 0.8, 0.58).lerp(Color(1.0, 0.9, 0.7), rng.randf())
			k.lathe(s, [[0.007, 0.0, LEAF2], [0.012, 0.06], [0.014, 0.1, tint.lightened(0.3)], [0.024, 0.2, tint], [0.05, 0.26, null, false, 0.3], [0.075, 0.29, null, false, 0.6]], 12, F(root), lobes, _axis(hang))
			k.lathe(s, [[0.07, 0.288, tint.darkened(0.12), false, 0.6], [0.046, 0.258, null, false, 0.3], [0.02, 0.19], [0.0, 0.14]], 12, F(root), lobes, _axis(hang))


# A broad oval leaf (both sides), from root along dir, cupped a little, its face turned up.
static func _broad_leaf(k, st: SurfaceTool, root: Vector3, dir: Vector3, len: float, wid: float, col: Color) -> void:
	dir = dir.normalized()
	var w := Vector3.UP.cross(dir).normalized()
	var nrm := dir.cross(w).normalized()
	if nrm.y < 0.0:
		nrm = -nrm
	var ring := []
	for i in 7:
		var t := float(i) / 6.0
		var half := sin(t * PI) * wid * 0.5
		var droop := -0.25 * t * t * len
		ring.append([root + dir * t * len + Vector3.UP * droop, half])
	for i in 6:
		var a: Array = ring[i]
		var b: Array = ring[i + 1]
		var pa: Vector3 = a[0]
		var pb: Vector3 = b[0]
		var ha: float = a[1]
		var hb: float = b[1]
		var cup := nrm * 0.015
		var o := nrm * 0.0015
		for sg: float in [-1.0, 1.0]:
			var qa := pa + w * ha * sg + cup * (ha / maxf(wid * 0.5, 0.001))
			var qb := pb + w * hb * sg + cup * (hb / maxf(wid * 0.5, 0.001))
			k.quad(st, F(pa), F(pb), F(qb), F(qa), col, nrm)
			k.quad(st, F(pa - o), F(pb - o), F(qb - o), F(qa - o), col.darkened(0.15), -nrm)


# A small gilt finial (an orb on a short spike) on a bay's ridge end.
static func _bay_finial(k, sx: float, zc: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var base := Vector3(sx * 3.0, 2.31, zc)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.03, 0.0], [0.03, 0.02], [0.012, 0.05], [0.008, 0.16], [0.0, 0.2]], 8, F(base))
	k.blob(g, F(base + Vector3.UP * 0.11), Vector3.ONE * 0.032, GOLD, 5, 10)


# A bed of lilies with a low dressed-stone kerb: c its middle on the ground, half its size (x, z), facing `face`.
static func _lily_bed(k, look: int, rng: RandomNumberGenerator, c: Vector3, half: Vector2, face: Vector3, n: int) -> void:
	var st: SurfaceTool = k.st("own_stone_holy")
	var sc := Color(0.93, 0.91, 0.87, 0.2) if look == 0 else Color(0.95, 0.87, 0.74, 0.2)
	var s: SurfaceTool = k.st("paint")
	k.quad(s, F(c + Vector3(-half.x, 0.012, -half.y)), F(c + Vector3(half.x, 0.012, -half.y)), F(c + Vector3(half.x, 0.012, half.y)), F(c + Vector3(-half.x, 0.012, half.y)), SOIL, Vector3.UP)
	for sz: float in [-1.0, 1.0]:
		_box(k, st, c + Vector3(0, 0.035, sz * (half.y + 0.025)), Vector3(half.x * 2.0 + 0.1, 0.07, 0.05), sc, Basis(), 0.008)
	for sx: float in [-1.0, 1.0]:
		_box(k, st, c + Vector3(sx * (half.x + 0.025), 0.033, 0), Vector3(0.05, 0.066, half.y * 2.0), sc, Basis(), 0.008)
	var long_x := half.x > half.y
	for i in n:
		var t := (float(i) + 0.5) / n * 2.0 - 1.0
		var p := c + (Vector3(t * half.x * 0.85, 0.012, rng.randf_range(-0.4, 0.4) * half.y) if long_x else Vector3(rng.randf_range(-0.4, 0.4) * half.x, 0.012, t * half.y * 0.85))
		var f := (face + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4))).normalized()
		_lily(k, s, p, rng.randf_range(0.34, 0.5), f, rng)


static func _lily(k, s: SurfaceTool, base: Vector3, h: float, face: Vector3, rng: RandomNumberGenerator) -> void:
	var top := base + Vector3.UP * h + face * h * 0.15
	_tube(k, s, [base, base + Vector3.UP * h * 0.6 + face * h * 0.04, top], 0.005, LEAF, 4)
	for i in 3:
		var a := rng.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var w := Vector3(-d.z, 0, d.x)
		var dir := (d * 0.45 + Vector3.UP).normalized()
		_leaf(k, s, base + Vector3.UP * 0.01, dir, dir.cross(w), h * rng.randf_range(0.45, 0.65), 0.026, LEAF)
	var dir := (face + Vector3.UP * 0.25).normalized()
	var b := _axis(dir)
	var lobes := func(a: float) -> float: return absf(cos(a * 3.0))
	k.lathe(s, [[0.006, 0.0, PETAL.darkened(0.1)], [0.011, 0.022], [0.02, 0.045, PETAL], [0.036, 0.064, null, false, 0.35], [0.05, 0.072, null, false, 0.6]], 10, F(top), lobes, b)
	k.lathe(s, [[0.046, 0.072, PETAL.darkened(0.05), false, 0.6], [0.033, 0.064, null, false, 0.35], [0.018, 0.046], [0.0, 0.02]], 10, F(top), lobes, b)
	for i in 3:
		var a := TAU * i / 3.0
		var tip := top + b * Vector3(cos(a) * 0.013, 0.064, sin(a) * 0.013)
		k.bar(s, F(top + dir * 0.02), F(tip), 0.0016, LEAF2, 3)
		k.blob(s, F(tip), Vector3(0.004, 0.006, 0.004), Color(0.82, 0.46, 0.16), 2, 4)


# The east wall's climber, left of the window: heaven a white rose in flower, hell a dead bramble.
static func _climber(k, rng: RandomNumberGenerator, hv: bool) -> void:
	var s: SurfaceTool = k.st("paint")
	var z := NZ0 - 0.1
	var root := Vector3(-1.45, 0.0, z)
	var ways := [
		[Vector2(-1.3, 0.6), Vector2(-1.02, 1.2), Vector2(-0.95, 1.8), Vector2(-0.82, 2.45)],
		[Vector2(-1.6, 0.7), Vector2(-1.9, 1.3), Vector2(-1.78, 1.9), Vector2(-1.96, 2.45)],
		[Vector2(-1.45, 0.9), Vector2(-1.36, 1.6), Vector2(-1.55, 2.2), Vector2(-1.3, 2.75)],
		[Vector2(-1.25, 0.4), Vector2(-1.05, 0.72), Vector2(-0.88, 0.95)],
	]
	if not hv:
		ways = [
			[Vector2(-1.25, 0.55), Vector2(-1.0, 1.0), Vector2(-1.12, 1.6), Vector2(-0.86, 1.95), Vector2(-0.95, 1.7)],
			[Vector2(-1.62, 0.5), Vector2(-1.95, 0.95), Vector2(-1.7, 1.45), Vector2(-1.92, 1.85)],
			[Vector2(-1.5, 0.7), Vector2(-1.38, 1.25), Vector2(-1.58, 2.05), Vector2(-1.4, 2.3), Vector2(-1.5, 2.1)],
			[Vector2(-1.3, 0.35), Vector2(-1.1, 0.5), Vector2(-0.95, 0.38)],
		]
	var col := Color(0.32, 0.4, 0.2) if hv else Color(0.24, 0.19, 0.15)
	for w: Array in ways:
		var pts := [root]
		for i in w.size():
			var p: Vector2 = w[i]
			pts.append(Vector3(p.x + rng.randf_range(-0.04, 0.04), p.y, z + rng.randf_range(-0.012, 0.012)))
		# (subdivide for a gentle wander)
		var fine := []
		for i in pts.size() - 1:
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			fine.append(a)
			fine.append(a.lerp(b, 0.5) + Vector3(rng.randf_range(-0.03, 0.03), 0, 0))
		fine.append(pts[-1])
		_tube(k, s, fine, 0.013, col, 5)
		for j in range(1, fine.size()):
			var p: Vector3 = fine[j]
			var t := ((fine[j] as Vector3) - (fine[j - 1] as Vector3)).normalized()
			if hv:
				for sg: float in [-1.0, 1.0]:
					var d := (t * 0.5 + Vector3(sg, 0.2, 0) * 0.8 + Vector3(0, 0, -0.3)).normalized()
					_leaf(k, s, p, d, Vector3(0, 0.1, -1.0), 0.1, 0.055, LEAF.darkened(rng.randf_range(0.0, 0.2)))
				if p.y > 0.5 and j % 2 == 0:
					var bc := p + Vector3(rng.randf_range(-0.04, 0.04), 0.02, -0.035)
					k.blob(s, F(bc), Vector3(0.05, 0.045, 0.04), Color(1.0, 0.84, 0.84), 4, 8, 0.22)
					k.blob(s, F(bc + Vector3(0, 0.004, -0.03)), Vector3.ONE * 0.02, Color(0.93, 0.62, 0.66), 3, 6)
			else:
				# thorns, a few dead leaves, a shrivelled hip here and there
				for q in 2:
					var nrm := t.cross(Vector3.BACK).normalized().rotated(t, rng.randf() * TAU)
					if nrm.z > 0.2:
						nrm = -nrm
					k.lathe(s, [[0.0035, 0.0, col], [0.0, 0.018]], 4, F(p + t * 0.03 * q + nrm * 0.006), Callable(), _axis(nrm + t * 0.4))
				if p.y > 0.5 and rng.randf() < 0.3:
					_leaf(k, s, p, Vector3(rng.randf_range(-0.6, 0.6), -1.0, -0.3).normalized(), Vector3(0, 0.2, -1.0), 0.06, 0.03, Color(0.32, 0.22, 0.13))
				if p.y > 0.8 and rng.randf() < 0.2:
					k.blob(s, F(p + Vector3(0, -0.02, -0.014)), Vector3(0.013, 0.017, 0.013), Color(0.24, 0.05, 0.04), 3, 6)


# ================================================================ hell

static func _hell(k, look: int, rng: RandomNumberGenerator) -> void:
	_hall(k, false, look)
	_embers(k, rng)
	_fallen_bell(k)
	# one leaf hangs off its top hinge, swung in and dropped; the other leans against the tower right of the door
	var ang := deg_to_rad(38.0)
	var across := Vector3(cos(ang), 0, -sin(ang))
	var hinge_top := Vector3(-0.33, FLOOR + 1.85, FZ - 0.26)   # (torn off its lower hinge, the top one wrenched out)
	var sag := -0.1
	var B := Basis(across, Vector3.UP, across.cross(Vector3.UP).normalized())
	var Tsag := Transform3D(Basis(B.z, sag), Vector3.ZERO)
	var T := Transform3D(Tsag.basis * B, hinge_top + Tsag.basis * (B * Vector3(0, -1.85, 0)))
	_door_leaf(k, T, false, true, rng)
	var lean := asin((3.62 - 0.0225 - (FZ + 0.01)) / 2.0)
	var Tl := Transform3D(Basis(Vector3.RIGHT, -lean), Vector3(0.92, 0.0, 3.62))
	_door_leaf(k, Tl, false, false, rng)
	_snapped_chain(k)
	_cobweb(k, Vector3(TH, 2.15, 2.4), 1.0)
	_cobweb(k, Vector3(-TH, 1.7, 2.4), -1.0)
	_raven_spots(k)
	# the spire: cracked and leaning (adjust), its slates burst at the crack, holes; the rod bent; the orb fallen
	_spire_damage(k, look, rng)
	_fallen_orb(k)
	# the glass: smashed, shards left in the frames and lying below; some windows boarded
	for nm: String in ["east", "lan_r", "bay_r0", "bay_l1", "tower"]:
		_shards(k, _op(nm), rng)
	for nm: String in ["bay_r1", "lan_l", "bay_l0"]:
		_boards(k, _op(nm), rng)
	_east_boards(k, rng)
	_tracery(k, false, look)
	_tracery_bits(k, look, rng)
	# the churchyard knocked about
	_headstone(k, look, Vector3(2.8, 0, -2.5), PI * 0.5, 0.42, 0)
	_headstone(k, look, Vector3(-2.06, 0, 2.86), 0.15, 0.55, 0)
	_headstone(k, look, Vector3(-2.62, 0, -2.45), PI * 0.5 + 0.3, 0.0, 1)
	_headstone(k, look, Vector3(1.35, 0, -3.48), PI + 0.2, -0.3, 2)
	_headstone(k, look, Vector3(-1.5, 0, -3.52), PI - 0.15, 0.22, 0)
	_skull(k, Vector3(1.75, 0.0, -3.42), PI * 0.8)
	_climber(k, rng, false)
	for c: Vector3 in [Vector3(2.72, 0, -1.5), Vector3(-0.85, 0, -3.45), Vector3(-2.72, 0, -1.6), Vector3(-2.15, 0, 2.62)]:
		_dead_stalks(k, c, rng)
	# the roof: a burnt hole in the left slope, slipped slates, slates and rubble fallen round the foot
	_burnt_hole(k, look, rng)
	_slipped(k, look, rng)
	_ground_slates(k, look, rng)
	_rubble(k, look, Vector3(2.2, 0.0, 2.66), 0.2, rng, 10)
	_rubble(k, look, Vector3(-1.2, 0.0, 3.5), 0.18, rng, 7)
	_rubble(k, look, Vector3(0.75, 0.0, -3.45), 0.2, rng, 8)


# Embers of a fire on the hall's floor near its far end, charred sticks across them.
static func _embers(k, rng: RandomNumberGenerator) -> void:
	var c := Vector3(0.05, FLOOR, HALL_Z + 0.45)
	var e: SurfaceTool = k.st("ember")
	for i in 9:
		var a := rng.randf() * TAU
		var r := rng.randf_range(0.0, 0.17)
		k.blob(e, F(c + Vector3(cos(a) * r, 0.018, sin(a) * r)), Vector3(0.05, 0.022, 0.04) * rng.randf_range(0.6, 1.0), Color.WHITE, 3, 6)
	var o: SurfaceTool = k.st("own_oak_hell")
	for i in 3:
		var yaw := TAU * i / 3.0 + 0.3
		_box(k, o, c + Vector3(0, 0.05 + 0.03 * i, 0), Vector3(0.42, 0.04, 0.045), Color(0.1, 0.08, 0.07), Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, 0.12), 0.006, true)


# The bell, fallen through the tower, lying on its side across the doorway's floor, its mouth to the front right; its
# broken headstock behind it, the clapper thrown clear.
static func _fallen_bell(k) -> void:
	var ir: SurfaceTool = k.st("iron")
	var L := 0.6
	var rm := 0.31
	var rc := 0.17
	var phi := atan((rm - rc) / L)
	var hd := Vector3(0.5, 0, 0.866)
	var ax := (hd * cos(phi) + Vector3.UP * sin(phi)).normalized()
	var mouth := Vector3(0.06, FLOOR + 0.004 + rm * cos(phi), FZ - 0.03)
	var crown := mouth - ax * L
	var b := _axis(ax)
	var ver := Color(0.3, 0.4, 0.33)
	var prof := [[0.0, -0.01, BRONZE.darkened(0.1)], [0.15, -0.005], [0.17, 0.03], [0.172, 0.12, BRONZE], [0.18, 0.25], [0.2, 0.37], [0.24, 0.48, BRONZE.lerp(ver, 0.4)],
		[0.29, 0.56, BRONZE], [rm, 0.6, BRONZE.lightened(0.1)], [0.27, 0.6, BRONZE.darkened(0.45)], [0.22, 0.5], [0.17, 0.3], [0.13, 0.12], [0.0, 0.05]]
	k.lathe(ir, prof, 22, F(crown), Callable(), b)
	k.lathe(ir, [[0.243, 0.47, BRONZE.darkened(0.05)], [0.255, 0.48], [0.262, 0.5], [0.25, 0.51]], 22, F(crown), Callable(), b)
	# the crown's iron loop (canons), half torn
	k.torus(ir, F(crown - ax * 0.05), b.x, 0.06, 0.014, IRON, 12, 5)
	# the headstock: a charred beam on the floor behind it, an iron strap still round it
	var o: SurfaceTool = k.st("own_oak_hell")
	var beam_c := Vector3(-0.22, FLOOR + 0.065, 2.32)
	var bb := Basis(Vector3.UP, 0.45)
	_box(k, o, beam_c, Vector3(0.5, 0.12, 0.13), Color(0.14, 0.1, 0.08), bb, 0.01, true)
	_box(k, ir, beam_c + bb.x * 0.12, Vector3(0.05, 0.134, 0.144), RUST, bb, 0.003)
	# the clapper, lying on the ground in front, left of the step
	var cl := Vector3(-0.42, 0.0, 3.62)
	var cd := Vector3(0.9, 0.0, 0.4).normalized()
	_bar(k, ir, cl + Vector3.UP * 0.025, cl + cd * 0.34 + Vector3.UP * 0.02, 0.016, IRON, 6)
	k.blob(ir, F(cl + cd * 0.38 + Vector3.UP * 0.045), Vector3.ONE * 0.045, IRON.lightened(0.05), 5, 10)


# The chain that barred the doors, snapped, lying on the ground with its padlock.
static func _snapped_chain(k) -> void:
	var ir: SurfaceTool = k.st("iron")
	var path := [Vector3(-0.68, 0.014, 3.48), Vector3(-0.85, 0.014, 3.62), Vector3(-1.05, 0.014, 3.56), Vector3(-1.2, 0.014, 3.66)]
	var pts := []
	for i in path.size() - 1:
		for j in 4:
			pts.append((path[i] as Vector3).lerp(path[i + 1], j / 4.0))
	pts.append(path[-1])
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var d := (b - a).normalized()
		var m := (a + b) * 0.5
		var ax := Vector3.UP if i % 2 == 0 else d.cross(Vector3.UP).normalized()
		m.y = 0.012 if i % 2 == 0 else 0.026
		k.torus(ir, F(m), ax, 0.024, 0.0075, RUST.darkened(0.1 * (i % 2)), 10, 4)
	# the padlock, its shackle sprung open
	var pl := Vector3(-0.6, 0.03, 3.44)
	_box(k, ir, pl, Vector3(0.1, 0.06, 0.12), RUST.darkened(0.2), Basis(Vector3.UP, 0.4), 0.01)
	_tube(k, ir, [pl + Vector3(-0.03, 0.03, 0.02), pl + Vector3(-0.03, 0.08, 0.03), pl + Vector3(0.02, 0.1, 0.05), pl + Vector3(0.05, 0.07, 0.07)], 0.009, IRON, 6)


# A cobweb in the re-entrant corner between the tower's side (x = ±TH) and the west front (z = 2.4).
static func _cobweb(k, corner: Vector3, sx: float) -> void:
	var st: SurfaceTool = k.st("paint")
	var ea := Vector3(sx, 0, 0)    # along the west front
	var eb := Vector3(0, 0, 1)     # along the tower's side
	var c := corner + ea * 0.006 + eb * 0.006
	var dirs := []
	for i in 6:
		var a := lerpf(0.0, PI * 0.5, i / 5.0)
		dirs.append((ea * cos(a) + eb * sin(a)) * 0.24 + Vector3.DOWN * 0.13 * sin(PI * i / 5.0) + Vector3.DOWN * 0.04)
	dirs.append(Vector3.DOWN * 0.26)
	for d: Vector3 in dirs:
		_bar(k, st, c, c + d, 0.0016, WEB, 3)
	for ring in 3:
		var rr := 0.3 + 0.25 * ring
		var pts := []
		for i in 6:
			pts.append(c + (dirs[i] as Vector3) * rr + Vector3.DOWN * 0.012 * ring)
		_tube(k, st, pts, 0.0014, WEB, 3)


static func _raven_spots(k) -> void:
	_bird(k, Vector3(0.2, 4.206, 3.335), Vector3(1.0, 0, 0.45), 1.25, true)
	_bird(k, Vector3(0, RIDGE_TOP, -2.75), Vector3(0.5, 0, -0.85), 1.3, true)
	_bird(k, Vector3(0, RIDGE_TOP, -1.25), Vector3(-0.9, 0, 0.3), 1.25, true)


# ---------------------------------------------------------------- the spire

static func _lean_axis() -> Vector3:
	return Vector3.UP.cross(LEAN_DIR).normalized()


static func _lean_ang(y: float) -> float:
	return LEAN_MAX * smoothstep(LEAN_Y - 0.12, LEAN_Y + 0.22, y)


static func _lean(p: Vector3) -> Vector3:
	var a := _lean_ang(p.y)
	if a <= 0.0:
		return p
	var piv := Vector3(0, LEAN_Y, TZ)
	return piv + (p - piv).rotated(_lean_axis(), a)


# A point on the spire's face toward o (a level axis), at height y, t along the face, off out of it.
static func _spt(o: Vector3, y: float, t: float, off: float) -> Vector3:
	var hw := 1.5604 * (8.95 - y) / 2.745
	var n := (o * 0.869 + Vector3.UP * 0.494)
	return Vector3(0, y, TZ) + o * hw + Vector3.UP.cross(o) * t + n * off


static func _sbas(o: Vector3) -> Basis:
	var n := (o * 0.869 + Vector3.UP * 0.494)
	var up := (-o * 0.494 + Vector3.UP * 0.869)
	return Basis(Vector3.UP.cross(o), up, n)


static func _spire_damage(k, look: int, rng: RandomNumberGenerator) -> void:
	var slate: Color = HH.HELL["roof"][look]
	var s: SurfaceTool = k.st("paint")
	var rot := func(y: float) -> Basis: return Basis(_lean_axis(), _lean_ang(y))
	# slates burst out along the crack, on every face
	for o: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		var hw := 1.5604 * (8.95 - LEAN_Y) / 2.745
		for i in 4:
			var t := lerpf(-hw * 0.75, hw * 0.75, (i + rng.randf_range(0.2, 0.8)) / 4.0)
			var y := LEAN_Y + rng.randf_range(-0.03, 0.05)
			var p := _lean(_spt(o, y, t, 0.03))
			var bas: Basis = rot.call(y) * _sbas(o) * Basis(Vector3.RIGHT, rng.randf_range(0.35, 0.7)) * Basis(Vector3.UP, rng.randf_range(-0.4, 0.4))
			_box(k, s, p, Vector3(rng.randf_range(0.13, 0.2), rng.randf_range(0.12, 0.2), 0.012), slate.lightened(rng.randf_range(0.0, 0.2)), bas, 0.002)
	# two holes where slates have fallen: dark battens showing
	for h: Array in [[Vector3.RIGHT, 7.25, 0.25, 0.34], [Vector3.BACK, 7.75, -0.15, 0.26]]:
		var o: Vector3 = h[0]
		var yc: float = h[1]
		var tc: float = h[2]
		var r: float = h[3]
		var bas: Basis = rot.call(yc) * _sbas(o)
		var rim := []
		for i in 9:
			var a := TAU * i / 9.0
			var rr := r * rng.randf_range(0.7, 1.0)
			rim.append(Vector2(cos(a) * rr, sin(a) * rr * 0.8))
		var c := _lean(_spt(o, yc, tc, 0.006))
		var P := func(v: Vector2) -> Vector3: return _lean(_spt(o, yc + v.y * 0.869, tc + v.x, 0.006))
		for i in rim.size():
			k.tri(s, F(c), F(P.call(rim[i])), F(P.call(rim[(i + 1) % rim.size()])), Color(0.03, 0.025, 0.025), bas.z)
		for dy: float in [-0.08, 0.1]:
			var bc := _lean(_spt(o, yc + dy * 0.869, tc, 0.022))
			_box(k, k.st("own_oak_hell"), bc, Vector3(r * 1.7, 0.035, 0.022), Color(0.3, 0.22, 0.16), bas, 0.004, true)


# The winged orb, toppled from the spire into the nook right of the tower: on its side, one wing up, the other
# snapped off and lying by it; tarnished.
static func _fallen_orb(k) -> void:
	var ir: SurfaceTool = k.st("iron")
	var col := Color(0.45, 0.33, 0.15)
	var c := Vector3(1.96, 0.1, 3.1)
	var T := Transform3D(Basis(Vector3.BACK, -1.15) * Basis(Vector3.UP, 0.5), c)
	k.lathe(ir, [[0.0, -0.12, col], [0.046, -0.112], [0.084, -0.086], [0.108, -0.046], [0.116, 0.0], [0.108, 0.046], [0.084, 0.086], [0.046, 0.112], [0.0, 0.12]], 16, F(c), Callable(), T.basis)
	k.lathe(ir, [[0.112, -0.02, col.darkened(0.15)], [0.123, -0.013], [0.123, 0.013], [0.112, 0.02]], 18, F(c), Callable(), T.basis)
	_wing(k, ir, T, -1.0, col)
	# the snapped wing in the grass
	var Tw := Transform3D(Basis(Vector3.UP, 2.3) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.08), Vector3(2.3, 0.03, 3.36))
	_wing(k, ir, Tw * Transform3D(Basis(), Vector3(-0.2, -0.1, 0)), 1.0, col)
	# the torn end of the rod still in it
	k.bar(ir, F(T * Vector3(0, 0.1, 0)), F(T * Vector3(0, 0.3, 0)), 0.026, IRON, 6)


# A wing of feathers (the base's design: seven primaries fanning out from the orb's side under an arm of coverts),
# side s, in T's xy plane; every feather its own plate 7 mm in front of the last.
static func _wing(k, st: SurfaceTool, T: Transform3D, s: float, col: Color) -> void:
	for i in 7:
		var t := i / 6.0
		var a := Vector2(0.09, 0.02)
		var m := Vector2(0.17, 0.17)
		var b := Vector2(0.34, 0.2)
		var root := a.lerp(m, t).lerp(m.lerp(b, t), t)
		var ang := deg_to_rad(lerpf(-75.0, 50.0, t))
		var d := Vector2(cos(ang), sin(ang))
		var p := Vector2(-d.y, d.x)
		var L := lerpf(0.12, 0.17, t)
		var w := 0.028
		var pts := [root - p * 0.012, root - p * w + d * L * 0.35, root - p * w * 0.75 + d * L * 0.8, root + d * L, root + p * w * 0.8 + d * L * 0.8, root + p * w + d * L * 0.35, root + p * 0.012]
		pts = pts.map(func(q: Vector2) -> Vector2: return Vector2(q.x * s, q.y))
		if s < 0.0:
			pts.reverse()
		_plate(k, st, T * Transform3D(Basis(), Vector3(0, 0, (i - 3) * 0.007)), pts, 0.006, col.darkened(0.05 * (i % 2)))


# ---------------------------------------------------------------- the windows

# Smashed stained glass: jagged shards of colour left round the opening's edge (in front of the smoked glass, in the
# frame's rebate), the rest broken out; more shards lying in the grass below.
static func _shards(k, op: Array, rng: RandomNumberGenerator) -> void:
	var T := _T(op)
	var s: SurfaceTool = k.st("own_shard")
	var cols := [Color(0.5, 0.06, 0.08), Color(0.1, 0.16, 0.5), Color(0.62, 0.4, 0.08), Color(0.12, 0.36, 0.16), Color(0.34, 0.1, 0.4)]
	var hw: float = op[2]
	var y0: float = op[3]
	var y1: float = op[4]
	var d := -float(op[5]) + 0.012
	var ol := _arch(hw - 0.004, y0 + 0.004, y1 - 0.004)
	var cen := Vector2(0, (y0 + y1) * 0.5 - 0.1)
	for i in ol.size():
		var a: Vector2 = ol[i]
		var b: Vector2 = ol[(i + 1) % ol.size()]
		var n := maxi(1, int(a.distance_to(b) / 0.1))
		for j in n:
			if rng.randf() < 0.3:
				continue
			var p0 := a.lerp(b, float(j) / n)
			var p1 := a.lerp(b, float(j + 1) / n)
			var mid := (p0 + p1) * 0.5
			var tip := mid + (cen - mid).normalized() * rng.randf_range(0.05, 0.2) * (hw / 0.35 if hw < 0.35 else 1.0) + (p1 - p0).normalized() * rng.randf_range(-0.03, 0.03)
			var col: Color = cols[rng.randi() % cols.size()]
			k.tri(s, F(T * Vector3(p0.x, p0.y, d)), F(T * Vector3(p1.x, p1.y, d)), F(T * Vector3(tip.x, tip.y, d)), col, T.basis.z)
	# shards in the grass below
	for i in 7:
		var c := T * Vector3(rng.randf_range(-hw - 0.2, hw + 0.2), 0.0, rng.randf_range(0.12, 0.34))
		c.y = 0.006 + 0.002 * i
		var r := rng.randf_range(0.025, 0.05)
		var a := rng.randf() * TAU
		var col: Color = cols[rng.randi() % cols.size()]
		k.tri(s, F(c + Vector3(cos(a), 0, sin(a)) * r), F(c + Vector3(cos(a + 2.2), 0, sin(a + 2.2)) * r * 0.8), F(c + Vector3(cos(a + 4.0), 0, sin(a + 4.0)) * r), col, Vector3.UP)


# Planks nailed across an opening (on the face, 5 mm off it), the crossing one in a layer of its own in front.
static func _boards(k, op: Array, rng: RandomNumberGenerator) -> void:
	var T := _T(op)
	var st: SurfaceTool = k.st("own_oak_hell")
	var ir: SurfaceTool = k.st("iron")
	var hw: float = op[2]
	var y0: float = op[3]
	var y1: float = op[4]
	var spring := y1 - hw * 2.0 * 0.866
	var len := hw * 2.0 + 0.26
	var n := 3 if spring - y0 > 0.9 else 2
	var rows := []
	for i in n:
		rows.append(lerpf(y0 + 0.16, spring + 0.05, float(i) / maxf(n - 1, 1)))
	var boardc := Color(0.46, 0.4, 0.33)
	for i in rows.size():
		var yy: float = rows[i]
		var ang := rng.randf_range(-0.07, 0.07)
		var c := Vector3(rng.randf_range(-0.03, 0.03), yy, 0.0175)
		var l := len + rng.randf_range(-0.05, 0.05)
		k.board(st, F(T * c), Vector3(l, 0.15, 0.025), boardc.darkened(rng.randf_range(0.0, 0.2)), T.basis * Basis(Vector3.BACK, ang), 0.005)
		for e: float in [-1.0, 1.0]:
			var lp := c + Vector3(cos(ang), sin(ang), 0) * e * (l * 0.5 - 0.05)
			_nail(k, ir, T * Vector3(lp.x, lp.y, 0.031), T.basis.z, RUST)
	# the crossing plank, corner to corner, in front
	var a := Vector2(-hw - 0.06, y0 + 0.12)
	var b := Vector2(hw + 0.06, spring + 0.12)
	var dir := (b - a)
	var ang2 := atan2(dir.y, dir.x)
	var cc := (a + b) * 0.5
	k.board(st, F(T * Vector3(cc.x, cc.y, 0.0445)), Vector3(dir.length() + 0.12, 0.13, 0.024), boardc.darkened(0.12), T.basis * Basis(Vector3.BACK, ang2), 0.005)
	for e: float in [-1.0, 1.0]:
		var lp := cc + dir.normalized() * e * (dir.length() * 0.5)
		_nail(k, ir, T * Vector3(lp.x, lp.y, 0.057), T.basis.z, RUST)


# Two planks across the east window's lower lights.
static func _east_boards(k, rng: RandomNumberGenerator) -> void:
	var T := _T(_op("east"))
	var st: SurfaceTool = k.st("own_oak_hell")
	var ir: SurfaceTool = k.st("iron")
	for row: Array in [[1.42, 0.05, 0.0175], [1.95, -0.09, 0.0435]]:
		var yy: float = row[0]
		var ang: float = row[1]
		var d: float = row[2]
		var l := 1.28
		k.board(st, F(T * Vector3(0.0, yy, d)), Vector3(l, 0.16, 0.025), Color(0.44, 0.38, 0.31).darkened(rng.randf_range(0.0, 0.15)), T.basis * Basis(Vector3.BACK, ang), 0.005)
		for e: float in [-1.0, 1.0]:
			var lp := Vector2(cos(ang), sin(ang)) * e * (l * 0.5 - 0.05) + Vector2(0, yy)
			_nail(k, ir, T * Vector3(lp.x, lp.y, d + 0.0135), T.basis.z, RUST)


# Pieces of the broken tracery lying in the grass under the east window.
static func _tracery_bits(k, look: int, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_stone_hell")
	var col := Color(HH.HELL["stone"][look].r, HH.HELL["stone"][look].g, HH.HELL["stone"][look].b, 0.2).lightened(0.25)
	col.a = 0.2
	for i in 3:
		var c := Vector3(rng.randf_range(-0.5, 0.5), 0.026, NZ0 - rng.randf_range(0.22, 0.38))
		var yaw := rng.randf() * TAU
		var pts := []
		for j in 5:
			var a := lerpf(0.0, 1.0, j / 4.0)
			pts.append(c + Vector3(cos(yaw + a) * 0.22, 0.0, sin(yaw + a) * 0.22) - Vector3(cos(yaw + 0.5) * 0.2, 0, sin(yaw + 0.5) * 0.2))
		_tube(k, st, pts, 0.025, col, 6)


# ---------------------------------------------------------------- the churchyard

# A headstone (round-headed slab) knocked about: foot on the ground at `foot`, facing yaw (0 = +z), tipped by tilt
# (toward its face +); kind 1: lying on its back broken in two; kind 2: its head snapped off and lying by it.
static func _headstone(k, look: int, foot: Vector3, yaw: float, tilt: float, kind: int) -> void:
	var st: SurfaceTool = k.st("own_stone_hell")
	var base: Color = HH.HELL["stone"][look]
	var col := Color(base.r, base.g, base.b, 0.2).lightened(0.18)
	col.a = 0.2
	var w := 0.4
	var h := 0.62
	var th := 0.08
	var outline := func(lo: float, hi: float) -> Array:
		var pts := []
		pts.append(Vector2(-w * 0.5, lo))
		pts.append(Vector2(w * 0.5, lo))
		var cy := h - w * 0.5
		for i in 9:
			var a := PI * i / 8.0
			var p := Vector2(cos(a) * w * 0.5, cy + sin(a) * w * 0.5)
			if p.y >= lo and p.y <= hi:
				pts.append(p)
		if hi < cy:
			pts = [Vector2(-w * 0.5, lo), Vector2(w * 0.5, lo), Vector2(w * 0.5, hi), Vector2(-w * 0.5, hi)]
		return pts
	var Y := Basis(Vector3.UP, yaw)
	match kind:
		0:
			var T := Transform3D(Y * Basis(Vector3.RIGHT, tilt), foot - Vector3.UP * 0.06)
			_plate(k, st, T, outline.call(0.0, h), th, col)
			# a little earth heaved up at its foot
			k.blob(k.st("paint"), F(foot + Y * Vector3(0, 0.0, -signf(tilt) * 0.06)), Vector3(0.26, 0.05, 0.12), SOIL.darkened(0.2), 3, 8, 0.3)
		1:
			# on its back, in two pieces a little apart
			var T := Transform3D(Y * Basis(Vector3.RIGHT, -PI * 0.5), foot + Vector3.UP * (th * 0.5 + 0.004))
			_plate(k, st, T, outline.call(0.0, 0.3), th, col)
			var T2 := Transform3D(Y * Basis(Vector3.UP, 0.18) * Basis(Vector3.RIGHT, -PI * 0.5), foot + Y * Vector3(0.03, 0, -0.05) + Vector3.UP * (th * 0.5 + 0.006))
			var top: Array = outline.call(0.3, h)
			top[0] = Vector2(-w * 0.5, 0.33)
			top[1] = Vector2(w * 0.5, 0.31)
			_plate(k, st, T2, top, th, col.darkened(0.05))
		2:
			var T := Transform3D(Y * Basis(Vector3.RIGHT, tilt * 0.3), foot - Vector3.UP * 0.05)
			var lower := [Vector2(-w * 0.5, 0.0), Vector2(w * 0.5, 0.0), Vector2(w * 0.5, 0.34), Vector2(0.05, 0.4), Vector2(-0.08, 0.37), Vector2(-w * 0.5, 0.42)]
			_plate(k, st, T, lower, th, col)
			var Tt := Transform3D(Y * Basis(Vector3.UP, 0.9) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.12), foot + Y * Vector3(0.36, 0, 0.12) + Vector3.UP * 0.05)
			var top := [Vector2(-w * 0.5, -0.12), Vector2(w * 0.5, -0.08)]
			for i in 9:
				var a := PI * i / 8.0
				top.append(Vector2(cos(a) * w * 0.5, sin(a) * w * 0.5))
			_plate(k, st, Tt, top, th, col.darkened(0.04))


# One skull in the grass (the accent, not the idea).
static func _skull(k, at: Vector3, yaw: float) -> void:
	var bn: SurfaceTool = k.st("bone")
	var f := Vector3(sin(yaw), 0, cos(yaw))
	var s := Vector3.UP.cross(f).normalized()
	var c := at + Vector3.UP * 0.07
	k.blob(bn, F(c), Vector3(0.075, 0.068, 0.088), BONE, 6, 12, 0.05)
	k.blob(bn, F(c + f * 0.055 - Vector3.UP * 0.03), Vector3(0.055, 0.045, 0.05), BONE.darkened(0.05), 5, 10)
	var dark := Color(0.06, 0.04, 0.035)
	for sg: float in [-1.0, 1.0]:
		k.blob(bn, F(c + f * 0.083 + s * sg * 0.028 - Vector3.UP * 0.008), Vector3(0.019, 0.017, 0.01), dark, 4, 8)
	k.blob(bn, F(c + f * 0.1 - Vector3.UP * 0.035), Vector3(0.008, 0.012, 0.006), dark, 3, 6)
	for i in 5:
		_box(k, bn, c + f * 0.098 + s * (i - 2) * 0.011 - Vector3.UP * 0.06, Vector3(0.009, 0.013, 0.008), BONE.lightened(0.05), Basis(Vector3.UP, yaw), 0.002)


# Dead stalks in the grass: brown, bent, their heads hanging.
static func _dead_stalks(k, c: Vector3, rng: RandomNumberGenerator) -> void:
	var s: SurfaceTool = k.st("paint")
	for i in 5:
		var p := c + Vector3(rng.randf_range(-0.12, 0.12), 0.0, rng.randf_range(-0.12, 0.12))
		var h := rng.randf_range(0.25, 0.45)
		var lean := Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized()
		var top := p + Vector3.UP * h + lean * 0.06
		var droop := top + lean * 0.05 - Vector3.UP * 0.06
		_tube(k, s, [p, p + Vector3.UP * h * 0.6 + lean * 0.02, top, droop], 0.0045, DEAD.lightened(rng.randf_range(0.0, 0.1)), 4)
		k.blob(s, F(droop), Vector3(0.014, 0.018, 0.014), Color(0.18, 0.13, 0.09), 3, 6)
		_leaf(k, s, p + Vector3.UP * 0.05, (lean + Vector3.DOWN * 0.4).normalized(), Vector3.UP, 0.09, 0.02, Color(0.3, 0.22, 0.13))


# ---------------------------------------------------------------- the roof and the foot

# A burnt hole through the left slope toward the east end: the dim red of embers in the middle, charred black round
# it, charred battens across, broken slates at its rim.
static func _burnt_hole(k, look: int, rng: RandomNumberGenerator) -> void:
	var slate: Color = HH.HELL["roof"][look]
	var st: SurfaceTool = k.st("paint")
	var sx := -1.0
	var d0 := 1.9
	var z0 := -1.9
	var n := 11
	var rim := []
	for i in n:
		var a := TAU * i / n
		var r := rng.randf_range(0.7, 1.0)
		rim.append(Vector2(sin(a) * 0.5 * r, cos(a) * 0.4 * r))
	var nrm := Vector3(sx * 2.95, 2.97, 0).normalized()
	var c := F(_rpt(sx, d0, z0, 0.007))
	var P := func(v: Vector2) -> Vector3: return F(_rpt(sx, d0 + v.y, z0 + v.x, 0.007))
	for i in n:
		var p: Vector2 = rim[i]
		var q: Vector2 = rim[(i + 1) % n]
		k.tri(st, c, P.call(p * 0.55), P.call(q * 0.55), Color(0.4, 0.09, 0.03), nrm)
		k.quad(st, P.call(p * 0.55), P.call(p), P.call(q), P.call(q * 0.55), Color(0.02, 0.015, 0.015), nrm)
	for dd: float in [-0.12, 0.14]:
		_box(k, k.st("own_oak_hell"), _rpt(sx, d0 + dd, z0, 0.02), Vector3(0.9, 0.022, 0.045), Color(0.36, 0.26, 0.18), _rbas(sx, rng.randf_range(-0.05, 0.05)), 0.004, true)
	for i in 11:
		var a := TAU * i / 11.0 + rng.randf_range(-0.15, 0.15)
		var p := Vector2(sin(a) * 0.5, cos(a) * 0.4) * rng.randf_range(0.9, 1.05)
		_box(k, st, _rpt(sx, d0 + p.y, z0 + p.x, 0.016 + 0.003 * (i % 3)), Vector3(rng.randf_range(0.1, 0.18), 0.01, rng.randf_range(0.1, 0.2)), slate.lightened(rng.randf_range(0.05, 0.2)), _rbas(sx, rng.randf_range(-0.6, 0.6)), 0.002)


# Slates slipped askew on the nave's right slope (east of the tower) and on the left.
static func _slipped(k, look: int, rng: RandomNumberGenerator) -> void:
	var slate: Color = HH.HELL["roof"][look]
	for s: Array in [[1.0, 0.6, -2.6, 0.4], [1.0, 1.3, -1.4, -0.5], [1.0, 2.6, -0.6, 0.6], [1.0, 0.4, -0.3, -0.2], [1.0, 1.9, -2.9, 0.9], [1.0, 3.2, -2.0, -0.3],
			[-1.0, 0.7, -0.6, 0.5], [-1.0, 3.0, -2.8, -0.6], [-1.0, 0.5, -3.0, 0.2]]:
		_box(k, k.st("paint"), _rpt(s[0], s[1], s[2], 0.014), Vector3(0.2, 0.012, 0.3), slate.lightened(rng.randf_range(0.0, 0.14)), _rbas(s[0], s[3]), 0.002)


# Slates fallen at the foot of both sides and round the tower, lying in the grass (each a little higher than the last).
static func _ground_slates(k, look: int, rng: RandomNumberGenerator) -> void:
	var slate: Color = HH.HELL["roof"][look]
	var st: SurfaceTool = k.st("paint")
	var spots := []
	for sx: float in [-1.0, 1.0]:
		for i in 7:
			spots.append(Vector3(sx * rng.randf_range(3.08, 3.28), 0, lerpf(-3.0, 2.3, (i + rng.randf()) / 7.0)))
	for i in 6:
		spots.append(Vector3(rng.randf_range(1.75, 2.45), 0, rng.randf_range(2.55, 3.4)))
	for i in 3:
		spots.append(Vector3(rng.randf_range(-2.4, -1.75), 0, rng.randf_range(2.55, 3.4)))
	for i in spots.size():
		var p: Vector3 = spots[i]
		p.y = 0.008 + 0.0035 * (i % 9)
		var bas := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.06, 0.06))
		_box(k, st, p, Vector3(0.2, 0.012, 0.3) * rng.randf_range(0.5, 1.0), slate.darkened(rng.randf_range(0.0, 0.2)), bas, 0.002)


static func _rubble(k, look: int, c: Vector3, r: float, rng: RandomNumberGenerator, n: int) -> void:
	var st: SurfaceTool = k.st("own_stone_hell")
	var base: Color = HH.HELL["stone"][look]
	for i in n:
		var a := rng.randf() * TAU
		var dd := rng.randf_range(0.0, r)
		var s := rng.randf_range(0.06, 0.12) * (1.0 - dd / r * 0.4)
		var p := c + Vector3(cos(a) * dd, s * 0.45 + (r - dd) * 0.2, sin(a) * dd)
		var col := Color(base.r * rng.randf_range(0.85, 1.15), base.g * rng.randf_range(0.85, 1.15), base.b * rng.randf_range(0.85, 1.15), 0.6)
		k.blob(st, F(p), Vector3(s * 1.2, s * 0.8, s), col, 4, 8, 0.25)


# ================================================================ adjust: the doorway opened, glass, the spire

static var _cache := {}

static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var gone := []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		if not (mi.mesh is ArrayMesh):
			continue
		match String(mi.name):
			"Planks":
				gone.append(mi)   # (the door's leaf: drawn open here)
			"Glass":
				if hv:
					mi.material_override = HH._mat(HH.glass_name(true, look, 1))
			"Gold":
				if not hv:
					gone.append(mi)   # (the winged orb lies fallen by the tower)
			"Iron":
				mi.mesh = _edit(mi.mesh, "iron%s" % hv, not hv, true, -1)
			"Slate", "Lead":
				if not hv:
					mi.mesh = _edit(mi.mesh, "lean", true, false, -1)
			"Stone":
				if not hv:
					mi.mesh = _edit(mi.mesh, "tone", false, false, look)
	for mi: MeshInstance3D in gone:
		mi.get_parent().remove_child(mi)
		mi.free()


# A cached copy of src: leaned (the spire above its crack; the iron rod bent over besides), with the door's hinges and
# ring dropped (door), or the hell stone's tones by kind (tone >= 0).
static func _edit(src: ArrayMesh, tag: String, lean: bool, door: bool, tone: int) -> ArrayMesh:
	var key := "%d:%s:%d" % [src.get_instance_id(), tag, tone]
	if _cache.has(key):
		return _cache[key]
	var out := ArrayMesh.new()
	var tones: Dictionary = {}
	var base := Color()
	if tone >= 0:
		tones = [{0.6: Color(0.3, 0.26, 0.25), 1.0: Color(0.38, 0.33, 0.31), 0.2: Color(0.52, 0.48, 0.44)},
			{0.6: Color(0.5, 0.19, 0.14), 1.0: Color(0.4, 0.21, 0.17), 0.2: Color(0.6, 0.53, 0.47)}][tone]
		base = HH.HELL["stone"][tone]
	var ax := _lean_axis()
	var piv := Vector3(0, LEAN_Y, TZ)
	var rod0 := _lean(Vector3(0, 8.95, TZ))
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var vs: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ns = arrays[Mesh.ARRAY_NORMAL]
		if lean:
			for i in vs.size():
				var v := vs[i]
				var a := _lean_ang(v.y)
				if a <= 0.0:
					continue
				var w := piv + (v - piv).rotated(ax, a)
				var b := 0.0
				if tag.begins_with("iron") and v.y > 8.97:
					b = 1.25 * smoothstep(8.97, 9.25, v.y)
					w = rod0 + (w - rod0).rotated(ax, b)
				vs[i] = w
				if ns != null and (ns as PackedVector3Array).size() > i:
					ns[i] = (ns[i] as Vector3).rotated(ax, a + b)
			arrays[Mesh.ARRAY_VERTEX] = vs
			if ns != null:
				arrays[Mesh.ARRAY_NORMAL] = ns
		if tone >= 0:
			var cols = arrays[Mesh.ARRAY_COLOR]
			if cols != null and (cols as PackedColorArray).size() > 0:
				var pc: PackedColorArray = cols
				for i in pc.size():
					var c := pc[i]
					var best := 0.6
					for t: float in tones:
						if absf(c.a - t) < absf(c.a - best):
							best = t
					var tc: Color = tones[best]
					var r := clampf(c.get_luminance() / maxf(base.get_luminance(), 0.01), 0.6, 1.4)
					pc[i] = Color(minf(tc.r * r, 1.0), minf(tc.g * r, 1.0), minf(tc.b * r, 1.0), c.a)
				arrays[Mesh.ARRAY_COLOR] = pc
		if door:
			# drop the triangles of the door's hinges and ring (they hung on the leaf of planks)
			var idx = arrays[Mesh.ARRAY_INDEX]
			var tri := PackedInt32Array()
			if idx == null or (idx as PackedInt32Array).is_empty():
				for i in vs.size():
					tri.append(i)
			else:
				tri = idx
			var keep := PackedInt32Array()
			for i in range(0, tri.size() - 2, 3):
				var m := (vs[tri[i]] + vs[tri[i + 1]] + vs[tri[i + 2]]) / 3.0
				if absf(m.x) < 0.62 and m.y < 2.45 and m.z > 2.95 and m.z < 3.25:
					continue
				keep.append(tri[i])
				keep.append(tri[i + 1])
				keep.append(tri[i + 2])
			arrays[Mesh.ARRAY_INDEX] = keep
		var fmt: int = src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(si, src.surface_get_material(si))
		out.surface_set_name(si, src.surface_get_name(si))
	_cache[key] = out
	return out
