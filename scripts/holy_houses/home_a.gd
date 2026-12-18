# Heavenly / Hellish Home A (base medieval/building_home_A_blue: refined_village_a.gd `_home_a`, a small framed
# cottage, ridge along z, the door in the front gable, two windows down each side, a stack against the back gable).
# Third pass (note #25, Dec 18), rebuilt from an empty file. One cottage, two fates:
#   heaven: a cottage somebody loves. Every window has its shutters folded back (painted sky blue, brass strap hinges)
#     and a painted window box of white lilies and little white roses on brass brackets; a white rose climbs a white
#     trellis beside the door; a wreath of white roses on the door, a brass lantern glowing softly on its bracket, a
#     swept step with a mat and the broom leaning by it; lily beds under the front and back walls, a straw bee skep on a
#     bench behind (milk and honey); clean painted gutters and downpipes; two white doves on the ridge, a small gilt
#     star on the front apex, the hearth's smoke leaving the pot as a little cloud.
#   hell: the same cottage abandoned and taken over. Two windows boarded up with nailed planks, the others' shutters
#     hanging off one hinge or fallen in the grass, a window box hanging by one bracket with dead stalks; the rose is a
#     dead bramble on a broken trellis; a ram's skull nailed over the door, a cobwebbed doorway, a rusted lantern
#     with a sickly green light hanging askew on a chain; a gnawed bone pile by the step, a heavy chain and broken
#     spiked collar at the back (something big is kept here); one gutter fallen and hanging, the other gone but for
#     its brackets and a length in the grass; slates slipped on the roof and fallen round the foot with rubble, a
#     burnt hole in the roof, an iron band round the cracking stack; ravens on the ridge and on the stack.
# Everything is placed in the builder's own (raw) coordinates (measured off _home_a) and mapped onto the fitted model
# by F(). Anything that rests on a face stands 5 mm or more off it; boards that cross lie in their own layers.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const GOLD := Color(0.96, 0.8, 0.42)

# the builder's numbers (raw space)
const XT := 1.78          # the side walls' timber faces (x mirrored)
const ZT_F := 2.24        # the front wall's timber faces
const ZP_F := 2.18        # the front wall's (and gable's) plaster
const ZB_P := -2.44       # the chimney breast's back face
const WIN_Z := [1.08, -0.82]   # the side windows' middles (z)
const WY0 := 1.17         # their bottom and top
const WY1 := 2.04
const WW := 0.7           # and width
const EAVE_X := 2.27      # the roof's top surface at the eave
const EAVE_Y := 2.305
const RS := 0.730         # sin and cos of the roof's pitch (46.9 degrees)
const RC := 0.683
const RIDGE_Y := 4.785    # the top of the ridge tiles
const DOOR_X := 0.48      # the door's half width; its head, and the face of its leaf
const DOOR_Y1 := 2.37
const DOOR_Z := 2.07


# The fitted model: _fit scales the raw build by (0.9994, 1, 0.9869) and moves it -0.074 in z.
static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * 0.999403, p.y, p.z * 0.986898 - 0.074017)


static var _own := {}
static func material(bucket: String) -> Material:
	if _own.has(bucket):
		return _own[bucket]
	var RV: GDScript = load("res://scripts/refined_village_a.gd")
	var RM: GDScript = load("res://scripts/refined_models.gd")
	var m: Material
	match bucket:
		"own_oak_hell":
			m = HH.cond_mat(RV._mat("oak"), 1.0)
		"own_oak_holy":
			m = HH.cond_mat(RV._mat("oak"), -1.0)
		"own_stone_hell":
			m = HH.cond_mat(RV._mat("stone"), 1.0)
		"own_glow_holy":
			m = RM._glow(Color(1.0, 0.84, 0.58), 1.3)
		"own_glow_hell":
			m = RM._glow(Color(0.6, 0.95, 0.28), 1.6)
		"own_cloud":
			m = load("res://scripts/cloud_houses.gd").material("cloud")
		_:
			m = RM._paint(Color.WHITE, 0.8, 0.0)
	_own[bucket] = m
	return m


static func _colors(hv: bool, look: int) -> Dictionary:
	if hv:
		return {
			"paint": [Color(0.44, 0.63, 0.86), Color(0.5, 0.68, 0.88)][look],
			"white": Color(0.96, 0.96, 0.94),
			"petal": Color(0.99, 0.98, 0.95),
			"cream": Color(0.98, 0.93, 0.78),
			"leaf": Color(0.27, 0.5, 0.22),
			"leaf2": Color(0.34, 0.58, 0.27),
			"soil": Color(0.3, 0.21, 0.14),
			"wood": [Color(0.8, 0.65, 0.42), Color(0.93, 0.91, 0.86)][look],
			"straw": Color(0.86, 0.71, 0.4),
			"metal": GOLD,
		}
	return {
		"board": [Color(0.34, 0.29, 0.24), Color(0.38, 0.32, 0.27)][look],
		"rust": Color(0.3, 0.15, 0.08),
		"dead": Color(0.2, 0.14, 0.09),
		"dead2": Color(0.3, 0.2, 0.12),
		"bone": Color(0.72, 0.65, 0.5),
		"bird": Color(0.06, 0.06, 0.075),
		"web": Color(0.8, 0.79, 0.76),
		"slate": [Color(0.25, 0.21, 0.2), Color(0.42, 0.12, 0.09)][look],
		"stone": [Color(0.33, 0.28, 0.27, 0.2), Color(0.52, 0.2, 0.15, 0.2)][look],
		"char": Color(0.07, 0.055, 0.05),
		"metal": Color(0.3, 0.15, 0.08),
	}


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2518 + (0 if hv else 50) + look * 7
	var C := _colors(hv, look)
	if hv:
		_heaven(k, C, rng)
	else:
		_hell(k, C, rng)


# ================================================================ frames and small parts

# A frame on a wall: local x along u, y up, z out of the face at o; optionally turned in the wall's plane by ang about
# the local point piv (a shutter hanging off one hinge, a box off one bracket).
static func _frame(o: Vector3, u: Vector3, n: Vector3, ang := 0.0, piv := Vector2.ZERO) -> Transform3D:
	var wall := Transform3D(Basis(u, Vector3.UP, n), o)
	var turn := Transform3D(Basis(Vector3.BACK, ang), Vector3(piv.x, piv.y, 0)) * Transform3D(Basis(), Vector3(-piv.x, -piv.y, 0))
	return wall * turn


# A box in a frame's local space (grain: a board, its UV along its length for the oak shader).
static func _lb(k, st: SurfaceTool, T: Transform3D, c: Vector3, sz: Vector3, col: Color, grain := false, ch := 0.004) -> void:
	if grain:
		k.board(st, F(T * c), sz, col, T.basis, ch)
	else:
		k.cbox(st, F(T * c), sz, ch, col, T.basis)


# A box in raw space.
static func _box(k, st: SurfaceTool, c: Vector3, sz: Vector3, col: Color, bas := Basis(), ch := 0.004, grain := false) -> void:
	if grain:
		k.board(st, F(c), sz, col, bas, ch)
	else:
		k.cbox(st, F(c), sz, ch, col, bas)


static func _bar(k, st: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color, n := 8) -> void:
	k.bar(st, F(a), F(b), r, col, n)


static func _tube(k, st: SurfaceTool, pts: Array, r: float, col: Color, n := 6) -> void:
	k.tube(st, pts.map(func(p: Vector3) -> Vector3: return F(p)), r, col, n)


# A nail head standing on a face (out = the face's normal).
static func _nail(k, st: SurfaceTool, at: Vector3, out: Vector3, col: Color) -> void:
	var x := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized()
	k.lathe(st, [[0.0, -0.002, col], [0.008, -0.002], [0.008, 0.002], [0.0, 0.004]], 6, F(at), Callable(), Basis(x, out, x.cross(out)))


# A leaf: a pointed blade from root along dir, folded a little along its rib, drawn both sides. nrm: its face.
static func _leaf(k, st: SurfaceTool, root: Vector3, dir: Vector3, nrm: Vector3, len: float, wid: float, col: Color) -> void:
	dir = dir.normalized()
	var w := nrm.cross(dir).normalized()
	nrm = dir.cross(w).normalized() * signf(dir.cross(w).dot(nrm))
	var tip := root + dir * len
	var a := root + dir * len * 0.38 + w * wid * 0.5 - nrm * wid * 0.12
	var b := root + dir * len * 0.38 - w * wid * 0.5 - nrm * wid * 0.12
	var R := F(root)
	var Tp := F(tip)
	var A := F(a)
	var B := F(b)
	var o := nrm * 0.0012
	k.tri(st, R, A, Tp, col, nrm)
	k.tri(st, R, Tp, B, col, nrm)
	k.tri(st, R - o, A - o, Tp - o, col.darkened(0.15), -nrm)
	k.tri(st, R - o, Tp - o, B - o, col.darkened(0.15), -nrm)


# A Basis whose y is `ax` (for a lathe turned round ax).
static func _axis(ax: Vector3) -> Basis:
	ax = ax.normalized()
	var x := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, ax, x.cross(ax))


# ================================================================ heaven

static func _heaven(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	for sx: float in [-1.0, 1.0]:
		for zw: float in WIN_Z:
			for side: float in [-1.0, 1.0]:
				_shutter(k, _shutter_frame(sx, zw, side), C, true)
			var T := _window_box(k, sx, zw, C, true)
			_box_planting(k, T, C, rng)
		_gutter(k, sx, -1.97, 2.53, C["white"], k.st("paint"))
		_gutter_brackets(k, sx, [-1.6, -0.4, 0.8, 2.0], k.st("gilt"), GOLD)
		_downpipe(k, sx, C["white"], true)
	_star_finial(k)
	_bird(k, Vector3(0.0, RIDGE_Y + 0.004, 1.75), Vector3(0.6, 0, 0.8), 1.0, C["white"], Color(0.86, 0.6, 0.56), Color(0.08, 0.06, 0.06), k.st("paint"), k.st("paint"), Color(0.86, 0.6, 0.56))
	_bird(k, Vector3(0.0, RIDGE_Y + 0.004, 1.15), Vector3(-0.5, 0, 0.85), 0.95, C["white"], Color(0.86, 0.6, 0.56), Color(0.08, 0.06, 0.06), k.st("paint"), k.st("paint"), Color(0.86, 0.6, 0.56))
	_hearth_cloud(k)
	_lantern_set(k, C, true)
	_wreath(k, C, rng)
	_doormat(k)
	_broom(k, C)
	_trellis(k, C, true, rng)
	_rose(k, C, rng)
	_lily_bed(k, C, rng, Vector3(1.12, 0, 2.36), Vector3(0.3, 0, 0.07), Vector3.BACK, 6)
	_lily_bed(k, C, rng, Vector3(1.1, 0, -2.2), Vector3(0.28, 0, 0.07), Vector3.FORWARD, 5)
	_skep_bench(k, C)


# A shutter's frame: hinged at the window's edge on `side` (z), opening away from it along the wall.
static func _shutter_frame(sx: float, zw: float, side: float, ang := 0.0, piv := Vector2.ZERO) -> Transform3D:
	return _frame(Vector3(sx * XT, 0.0, zw + side * (WW * 0.5 + 0.008)), Vector3(0, 0, side), Vector3(sx, 0, 0), ang, piv)


# A board-and-batten shutter folded back flat on the wall (local x 0 at the hinge, z out of the timber faces).
static func _shutter(k, T: Transform3D, C: Dictionary, hv: bool) -> void:
	var w := 0.34
	var h := WY1 - WY0
	var st: SurfaceTool = k.st("paint") if hv else k.st("own_oak_hell")
	var col: Color = C["paint"] if hv else C["board"]
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var bw := (w - 0.008) / 3.0
	for i in 3:
		_lb(k, st, T, Vector3(bw * 0.5 + i * (bw + 0.004), WY0 + h * 0.5, 0.016), Vector3(bw, h - (0.0 if hv else 0.03 * (i % 2)), 0.022), col.darkened(0.04 * (i % 2)), true)
	for yy: float in [WY0 + 0.15, WY1 - 0.15]:
		_lb(k, st, T, Vector3(w * 0.5, yy, 0.034), Vector3(w - 0.04, 0.08, 0.018), col.darkened(0.06), true)
		_lb(k, ms, T, Vector3(w * 0.32, yy, 0.0445), Vector3(w * 0.6, 0.032, 0.005), C["metal"], false, 0.0015)
		k.bar(ms, F(T * Vector3(-0.004, yy - 0.035, 0.02)), F(T * Vector3(-0.004, yy + 0.035, 0.02)), 0.009, C["metal"], 8)


# A window box on brackets under a side window's sill. Returns its frame (local x along the wall, z out).
static func _window_box(k, sx: float, zw: float, C: Dictionary, hv: bool, ang := 0.0, piv := Vector2.ZERO) -> Transform3D:
	var T := _frame(Vector3(sx * XT, 0.0, zw), Vector3(0, 0, 1), Vector3(sx, 0, 0), ang, piv)
	var st: SurfaceTool = k.st("paint") if hv else k.st("own_oak_hell")
	var col: Color = C["paint"] if hv else C["board"]
	var g := not hv
	_lb(k, st, T, Vector3(0, 0.99, 0.2), Vector3(0.8, 0.18, 0.02), col, g)           # front
	_lb(k, st, T, Vector3(0, 0.99, 0.02), Vector3(0.8, 0.18, 0.02), col, g)          # back
	for e: float in [-1.0, 1.0]:
		_lb(k, st, T, Vector3(e * 0.39, 0.99, 0.11), Vector3(0.02, 0.18, 0.16), col, g)
	_lb(k, st, T, Vector3(0, 0.91, 0.11), Vector3(0.76, 0.02, 0.16), col.darkened(0.1), g)
	if hv:
		# a rail of white moulding round its top, the soil inside
		_lb(k, k.st("paint"), T, Vector3(0, 1.087, 0.211), Vector3(0.82, 0.014, 0.012), C["white"])
		var s: SurfaceTool = k.st("paint")
		var a := F(T * Vector3(-0.38, 1.045, 0.03))
		var b := F(T * Vector3(0.38, 1.045, 0.03))
		var c := F(T * Vector3(0.38, 1.045, 0.19))
		var d := F(T * Vector3(-0.38, 1.045, 0.19))
		k.quad(s, a, b, c, d, C["soil"], Vector3.UP)
	return T


static func _box_brackets(k, T: Transform3D, ms: SurfaceTool, col: Color, which := [-1.0, 1.0]) -> void:
	for e: float in which:
		var x := e * 0.3
		k.bar(ms, F(T * Vector3(x, 0.72, -0.004)), F(T * Vector3(x, 0.895, 0.18)), 0.008, col, 6)
		k.bar(ms, F(T * Vector3(x, 0.892, -0.004)), F(T * Vector3(x, 0.892, 0.19)), 0.008, col, 6)


# Its planting: lilies at the back, little white roses and trailing leaves at the front.
static func _box_planting(k, T: Transform3D, C: Dictionary, rng: RandomNumberGenerator) -> void:
	_box_brackets(k, T, k.st("gilt"), GOLD)
	var out := (T.basis.z).normalized()
	for i in 3:
		var x := -0.25 + 0.25 * i + rng.randf_range(-0.04, 0.04)
		_lily(k, T * Vector3(x, 1.045, 0.08), rng.randf_range(0.2, 0.3), (out + T.basis.x * rng.randf_range(-0.3, 0.3)).normalized(), C, rng)
	for i in 5:
		var x := -0.32 + 0.16 * i
		var c := T * Vector3(x, 1.1 + rng.randf_range(0.0, 0.03), 0.15)
		_bloom(k, c, out, 0.03, C)
		for j in 2:
			var d := (out * 0.6 + Vector3.DOWN * 0.8 + T.basis.x * rng.randf_range(-0.6, 0.6)).normalized()
			_leaf(k, k.st("paint"), T * Vector3(x + rng.randf_range(-0.05, 0.05), 1.06, 0.2), d, (out + Vector3.UP).normalized(), 0.1, 0.045, C["leaf2"])


# A small white rose: a rumpled ball of petals with a cream heart.
static func _bloom(k, c: Vector3, out: Vector3, r: float, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("paint")
	k.blob(st, F(c), Vector3(r, r * 0.85, r), C["petal"], 5, 10, 0.22)
	k.blob(st, F(c + out * r * 0.6 + Vector3.UP * r * 0.15), Vector3.ONE * r * 0.5, C["cream"], 4, 8, 0.2)


# A white lily: a stem, three long blades, a six-petalled trumpet facing `face`, three stamens.
static func _lily(k, base: Vector3, h: float, face: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var top := base + Vector3.UP * h + face * h * 0.18
	_tube(k, st, [base, base + Vector3.UP * h * 0.55 + face * h * 0.04, top], 0.0055, C["leaf"], 5)
	for i in 3:
		var a := rng.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var w := Vector3(-d.z, 0, d.x)
		var dir := (d * 0.45 + Vector3.UP).normalized()
		_leaf(k, st, base + Vector3.UP * 0.01, dir, dir.cross(w), h * rng.randf_range(0.55, 0.75), 0.028, C["leaf"])
	var dir := (face + Vector3.UP * 0.2).normalized()
	_trumpet(k, st, top, dir, C)


static func _trumpet(k, st: SurfaceTool, at: Vector3, dir: Vector3, C: Dictionary) -> void:
	var b := _axis(dir)
	var lobes := func(a: float) -> float: return absf(cos(a * 3.0))
	var p: Color = C["petal"]
	var prof := [[0.006, 0.0, p.darkened(0.08)], [0.011, 0.022], [0.02, 0.045, p], [0.036, 0.064, null, false, 0.35], [0.05, 0.072, null, false, 0.6]]
	k.lathe(st, prof, 12, F(at), lobes, b)
	var inner := []
	for i in range(prof.size() - 1, -1, -1):
		var q: Array = prof[i].duplicate()
		q[0] = float(q[0]) * 0.93
		q[1] = float(q[1]) + 0.002
		if q.size() > 2 and i == prof.size() - 1:
			q[2] = p.darkened(0.04)
		inner.append(q)
	inner[0] = [inner[0][0], inner[0][1], p.darkened(0.04), false, 0.6]
	k.lathe(st, inner, 12, F(at), lobes, b)
	for i in 3:
		var a := TAU * i / 3.0
		var tip := at + b * Vector3(cos(a) * 0.014, 0.068, sin(a) * 0.014)
		k.bar(st, F(at + dir * 0.012), F(tip), 0.0016, C["leaf2"], 3)
		k.blob(st, F(tip), Vector3(0.004, 0.006, 0.004), Color(0.82, 0.46, 0.16), 3, 5)


# The gutter: a half-round channel under the eave from z0 to z1 (or along any path). st, col: its finish.
static func _gutter_prof() -> Array:
	var out := []
	for i in 9:
		var a := PI + PI * i / 8.0
		out.append(Vector2(cos(a), sin(a)) * 0.065)
	for i in 9:
		var a := TAU - PI * i / 8.0
		out.append(Vector2(cos(a), sin(a)) * 0.057)
	return out


static func _gutter(k, sx: float, z0: float, z1: float, col: Color, st: SurfaceTool) -> void:
	_gutter_path(k, [Vector3(sx * 2.24, 2.15, z0), Vector3(sx * 2.24, 2.15, z1)], col, st)


static func _gutter_path(k, path: Array, col: Color, st: SurfaceTool) -> void:
	var ups := []
	for p in path:
		ups.append(Vector3.UP)
	k.sweep(st, _gutter_prof(), path.map(func(p: Vector3) -> Vector3: return F(p)), ups, col)


# Hangers from the roof's underside round the gutter.
static func _gutter_brackets(k, sx: float, zs: Array, st: SurfaceTool, col: Color) -> void:
	for z: float in zs:
		var pts := [Vector3(sx * 2.105, 2.34, z), Vector3(sx * 2.165, 2.17, z)]
		for i in 7:
			var a := PI + PI * i / 6.0
			pts.append(Vector3(sx * (2.24 + cos(a) * 0.072), 2.15 + sin(a) * 0.072, z))
		_tube(k, st, pts, 0.006, col, 5)


# A downpipe from the gutter's outlet at the front, in round the eave and down the corner post to a shoe.
static func _downpipe(k, sx: float, col: Color, hv: bool) -> void:
	var st: SurfaceTool = k.st("paint") if hv else k.st("iron")
	var z := 2.09
	var pts := [Vector3(2.24, 2.1, z), Vector3(2.24, 1.98, z), Vector3(2.0, 1.86, z), Vector3(1.835, 1.74, z), Vector3(1.82, 1.6, z),
			Vector3(1.82, 0.64, z), Vector3(1.86, 0.55, z), Vector3(1.95, 0.51, z)]
	_tube(k, st, pts.map(func(p: Vector3) -> Vector3: return Vector3(p.x * sx, p.y, p.z)), 0.033, col, 12)
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	for y: float in [0.9, 1.4]:
		k.torus(ms, F(Vector3(sx * 1.82, y, z)), Vector3.UP, 0.037, 0.006, GOLD if hv else col, 14, 4)
		_box(k, ms, Vector3(sx * 1.791, y, z), Vector3(0.012, 0.03, 0.05), GOLD if hv else col)


# The front apex: a turned gilt post on the crossing of the barge boards, a ball, and a small eight-pointed star.
static func _star_finial(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var z := 2.59
	k.lathe(g, [[0.0, 0.0, GOLD], [0.034, 0.0], [0.034, 0.1, null, true], [0.046, 0.115, null, true], [0.046, 0.135], [0.026, 0.16, null, true],
			[0.02, 0.22], [0.03, 0.245, null, true], [0.0, 0.25]], 14, F(Vector3(0, 4.7, z)))
	k.blob(g, F(Vector3(0, 4.99, z)), Vector3.ONE * 0.042, GOLD, 8, 14)
	k.lathe(g, [[0.012, 0.0, GOLD], [0.004, 0.09], [0.0, 0.1]], 8, F(Vector3(0, 5.02, z)))
	# the star: eight points round a boss, faceted front and back
	var c := F(Vector3(0, 5.15, z))
	var rim := []
	for i in 16:
		var a := TAU * i / 16.0
		var r := 0.12 if i % 2 == 0 else 0.042
		if i % 4 == 2:
			r = 0.085
		rim.append(c + Vector3(sin(a) * r, cos(a) * r, 0))
	for f: float in [1.0, -1.0]:
		var top := c + Vector3(0, 0, 0.024 * f)
		for i in 16:
			k.tri(g, top, rim[i], rim[(i + 1) % 16], GOLD, Vector3(0, 0, f) + ((rim[i] + rim[(i + 1) % 16]) * 0.5 - c) * 4.0)


# A perching bird (a dove, or a raven), feet at `feet`, facing `face` (level), scale sc.
static func _bird(k, feet: Vector3, face: Vector3, sc: float, col: Color, beak: Color, eye: Color, st: SurfaceTool, eye_st: SurfaceTool, leg: Color, raven := false) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var f := Vector3(face.x, 0, face.z).normalized()
	var s := Vector3.UP.cross(f).normalized()
	var bf := (f * cos(0.3) + Vector3.UP * sin(0.3)).normalized()
	var bu := bf.cross(s).normalized()
	if bu.y < 0.0:
		bu = -bu
	var c := feet + Vector3.UP * 0.085 * sc
	CH._ell(k, st, F(c), Basis(bf, bu, s), Vector3(0.11, 0.07, 0.066) * sc, col, 7, 14)
	var head := c + f * 0.1 * sc + Vector3.UP * 0.075 * sc
	k.blob(st, F(head), Vector3.ONE * (0.05 if raven else 0.046) * sc, col, 7, 12)
	if raven:   # (the raven's ruff under its chin)
		k.blob(st, F(head - Vector3.UP * 0.035 * sc + f * 0.005 * sc), Vector3(0.04, 0.035, 0.04) * sc, col, 5, 10, 0.3)
	k.lathe(st, [[0.0, -0.004, beak], [0.017 * sc, 0.0], [0.0, (0.085 if raven else 0.05) * sc]], 8, F(head + f * 0.034 * sc - Vector3.UP * 0.004 * sc), Callable(), _axis(f + Vector3.DOWN * (0.18 if raven else 0.1)))
	for sg: float in [-1.0, 1.0]:
		k.blob(eye_st, F(head + f * 0.022 * sc + s * sg * 0.041 * sc + Vector3.UP * 0.012 * sc), Vector3.ONE * 0.0085 * sc, eye, 4, 8)
	# the tail, long and level (raven: wedge), the folded wings on the sides
	var td := (-f * cos(0.32) - Vector3.UP * sin(0.32)).normalized()
	var tn := td.cross(s).normalized()
	CH._ell(k, st, F(c + td * 0.15 * sc), Basis(td, tn, s), Vector3(0.1, 0.012, 0.04 if not raven else 0.045) * sc, col.darkened(0.06), 4, 10)
	for sg: float in [-1.0, 1.0]:
		var wd := (bf * cos(0.25) - Vector3.UP * sin(0.25)).normalized()
		var ws := s * sg
		var wn := wd.cross(ws).normalized()
		CH._ell(k, st, F(c + ws * 0.048 * sc + Vector3.UP * 0.012 * sc - bf * 0.03 * sc), Basis(wd, wn, ws), Vector3(0.115, 0.047, 0.016) * sc, col.darkened(0.08), 5, 12)
		var hip := c - Vector3.UP * 0.05 * sc + s * sg * 0.022 * sc
		k.bar(st, F(hip), F(feet + s * sg * 0.022 * sc + Vector3.UP * 0.006), 0.0055 * sc, leg, 5)
		for t: float in [-0.5, 0.0, 0.5]:
			var td2 := (f.rotated(Vector3.UP, t) * 0.035 * sc)
			k.bar(st, F(feet + s * sg * 0.022 * sc + Vector3.UP * 0.006), F(feet + s * sg * 0.022 * sc + td2 + Vector3.UP * 0.004), 0.0035 * sc, leg, 4)


# The hearth's smoke, leaving the right pot as a little cloud drifting back.
static func _hearth_cloud(k) -> void:
	var st: SurfaceTool = k.st("own_cloud")
	var white := Color(1, 1, 1)
	for b: Array in [[Vector3(0.2, 5.74, -2.36), 0.1], [Vector3(0.26, 5.87, -2.47), 0.13], [Vector3(0.17, 5.99, -2.6), 0.12], [Vector3(0.33, 6.0, -2.42), 0.1], [Vector3(0.27, 6.1, -2.72), 0.09]]:
		var r: float = b[1]
		k.blob(st, F(b[0]), Vector3(r * 1.15, r, r), white, 9, 16, 0.08)


# The lantern on its bracket by the door (on the right door post's face). Heaven: polished brass, a warm soft light.
# Hell: rusted, the arm bent down, hanging askew from a short chain, a sickly light, one pane broken out.
static func _lantern_set(k, C: Dictionary, hv: bool) -> void:
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var col: Color = C["metal"]
	var x := 0.561
	_box(k, ms, Vector3(x, 2.28, ZT_F + 0.011), Vector3(0.07, 0.2, 0.01), col)
	var tip := Vector3(x, 2.33 if hv else 2.24, 2.5)
	_bar(k, ms, Vector3(x, 2.34, ZT_F + 0.01), tip, 0.011, col)
	_bar(k, ms, Vector3(x, 2.2, ZT_F + 0.01), Vector3(x, 2.33 if hv else 2.25, 2.4), 0.008, col)
	k.torus(ms, F(tip + Vector3(0, 0.03, 0.025)), Vector3.RIGHT, 0.028, 0.006, col, 12, 4)
	var hook := tip + Vector3(0, -0.02, -0.03)
	if hv:
		_lantern(k, hook, 0.0, C, true)
	else:
		# three links of chain, then the lantern askew
		var p := hook
		for i in 3:
			var nxt := p + Vector3(0.006, -0.05, 0.002)
			k.torus(ms, F((p + nxt) * 0.5), Vector3.RIGHT if i % 2 == 0 else Vector3.BACK, 0.022, 0.005, col, 10, 4)
			p = nxt
		_lantern(k, p, 0.2, C, false)


static func _lantern(k, top: Vector3, tilt: float, C: Dictionary, hv: bool) -> void:
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var col: Color = C["metal"]
	var B := Basis(Vector3.BACK, tilt)
	var P := func(v: Vector3) -> Vector3: return F(top + B * v)
	k.torus(ms, P.call(Vector3(0, -0.022, 0)), B * Vector3.BACK, 0.018, 0.005, col, 10, 4)
	var b45 := B * Basis(Vector3.UP, PI / 4.0)
	k.lathe(ms, [[0.0, -0.13, col], [0.112, -0.13], [0.112, -0.118, null, true], [0.0, -0.04]], 4, F(top), Callable(), b45)
	for cx: float in [-0.068, 0.068]:
		for cz: float in [-0.068, 0.068]:
			k.bar(ms, P.call(Vector3(cx, -0.33, cz)), P.call(Vector3(cx, -0.13, cz)), 0.008, col, 6)
	k.cbox(ms, P.call(Vector3(0, -0.343, 0)), Vector3(0.165, 0.026, 0.165), 0.006, col, B)
	k.lathe(ms, [[0.03, 0.0, col], [0.0, -0.05]], 8, P.call(Vector3(0, -0.356, 0)), Callable(), B)
	var gl: SurfaceTool = k.st("own_glow_holy" if hv else "own_glow_hell")
	var glc := Color(1, 1, 1)
	var faces := [[Vector3(0, 0, 1), Vector3(1, 0, 0)], [Vector3(1, 0, 0), Vector3(0, 0, -1)], [Vector3(0, 0, -1), Vector3(-1, 0, 0)], [Vector3(-1, 0, 0), Vector3(0, 0, 1)]]
	for i in 4:
		var n: Vector3 = faces[i][0]
		var u: Vector3 = faces[i][1]
		var y0 := -0.326
		var y1 := -0.134
		var a: Vector3 = n * 0.062 - u * 0.062
		var b: Vector3 = n * 0.062 + u * 0.062
		if not hv and i == 0:
			continue   # (the broken pane)
		k.quad(gl, P.call(a + Vector3.UP * y0), P.call(b + Vector3.UP * y0), P.call(b + Vector3.UP * y1), P.call(a + Vector3.UP * y1), glc, B * n)
		if not hv:   # (seen from inside through the broken one)
			k.quad(gl, P.call(a * 0.98 + Vector3.UP * y0), P.call(b * 0.98 + Vector3.UP * y0), P.call(b * 0.98 + Vector3.UP * y1), P.call(a * 0.98 + Vector3.UP * y1), glc, -(B * n))
	if not hv:
		# shards left in the broken pane's frame
		var n: Vector3 = faces[0][0]
		var u: Vector3 = faces[0][1]
		k.tri(gl, P.call(n * 0.062 - u * 0.062 + Vector3.UP * -0.326), P.call(n * 0.062 + u * 0.01 + Vector3.UP * -0.326), P.call(n * 0.062 - u * 0.062 + Vector3.UP * -0.25), glc, B * n)
		k.tri(gl, P.call(n * 0.062 + u * 0.062 + Vector3.UP * -0.134), P.call(n * 0.062 - u * 0.03 + Vector3.UP * -0.134), P.call(n * 0.062 + u * 0.062 + Vector3.UP * -0.2), glc, B * n)
		k.lathe(k.st("bone"), [[0.0, 0.0, Color(0.7, 0.68, 0.55)], [0.016, 0.0], [0.016, 0.05], [0.0, 0.055]], 8, P.call(Vector3(0, -0.33, 0)), Callable(), B)
		k.blob(gl, P.call(Vector3(0, -0.262, 0)), Vector3(0.009, 0.016, 0.009), glc, 4, 6)


# A wreath of white roses and leaves on the door.
static func _wreath(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var c := Vector3(0, 1.86, DOOR_Z + 0.03)
	var st: SurfaceTool = k.st("paint")
	k.torus(st, F(c), Vector3.BACK, 0.14, 0.022, C["leaf"].darkened(0.2), 24, 6)
	for i in 14:
		var a := TAU * i / 14.0
		var radial := Vector3(cos(a), sin(a), 0)
		var root := c + radial * 0.14 + Vector3(0, 0, 0.012)
		var tang := Vector3(-sin(a), cos(a), 0)
		_leaf(k, st, root, (tang + radial * rng.randf_range(-0.4, 0.4)).normalized(), Vector3.BACK, 0.075, 0.04, C["leaf"] if i % 2 == 0 else C["leaf2"])
	for i in 7:
		var a := TAU * (i + 0.5) / 7.0 + 0.2
		_bloom(k, c + Vector3(cos(a), sin(a), 0) * 0.14 + Vector3(0, 0, 0.03), Vector3.BACK, 0.03, C)
	# a satin bow at the bottom
	var bc := c + Vector3(0, -0.15, 0.035)
	for sg: float in [-1.0, 1.0]:
		k.blob(st, F(bc + Vector3(sg * 0.035, 0.005, 0)), Vector3(0.035, 0.022, 0.01), Color(0.6, 0.76, 0.95), 4, 8)
		_bar(k, st, bc, bc + Vector3(sg * 0.03, -0.09, 0.004), 0.008, Color(0.6, 0.76, 0.95), 5)
	k.blob(st, F(bc), Vector3.ONE * 0.014, Color(0.56, 0.72, 0.92), 4, 8)


static func _doormat(k) -> void:
	var st: SurfaceTool = k.st("paint")
	_box(k, st, Vector3(0, 0.212, 2.43), Vector3(0.72, 0.012, 0.3), Color(0.74, 0.62, 0.4), Basis(), 0.004)
	_box(k, st, Vector3(0, 0.2205, 2.43), Vector3(0.6, 0.004, 0.2), Color(0.66, 0.52, 0.32), Basis(), 0.001)


# A broom leaning on the wall beside the door, its head on the step's end.
static func _broom(k, C: Dictionary) -> void:
	var foot := Vector3(0.74, 0.0, 2.36)
	var top := Vector3(0.68, 1.42, ZT_F + 0.02)
	var d := (top - foot).normalized()
	var st: SurfaceTool = k.st("own_oak_holy")
	_bar(k, st, foot + d * 0.2, top, 0.014, C["wood"], 8)
	var b := _axis(d)
	k.lathe(k.st("paint"), [[0.012, 0.0, C["straw"]], [0.045, 0.06], [0.07, 0.18], [0.075, 0.24], [0.0, 0.245]], 12, F(foot + d * 0.245 + Vector3.UP * 0.0), Callable(), _axis(-d))
	k.torus(k.st("gilt"), F(foot + d * 0.2), d, 0.022, 0.005, GOLD, 12, 4)


# The trellis left of the door: a frame of slats with a diamond lattice in two layers behind it (each layer its own
# plane, 5 mm apart). Hell: rotten, slats gone, its top rail hanging off one nail.
static func _trellis(k, C: Dictionary, hv: bool, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint") if hv else k.st("own_oak_hell")
	var col: Color = C["white"] if hv else C["board"]
	var x0 := -1.48
	var x1 := -0.76
	var y0 := 0.5
	var y1 := 2.34
	var zA := ZT_F + 0.012
	var zB := ZT_F + 0.029
	var zF := ZT_F + 0.047
	var w := 0.024
	var step := 0.17
	var lines := []
	var c := x0 - (y1 - y0)
	while c < x1 + (y1 - y0):
		lines.append([c, 1.0])
		lines.append([c, -1.0])
		c += step
	var i := 0
	for ln: Array in lines:
		i += 1
		if not hv and rng.randf() < 0.32:
			continue
		var sgn: float = ln[1]
		# the line x = c + sgn * (y - y0), clipped to the frame's middle lines
		var seg := _clip_line(Vector2(float(ln[0]), y0), Vector2(sgn, 1.0).normalized(), Vector2(x0, y0), Vector2(x1, y1))
		if seg.is_empty():
			continue
		var a: Vector2 = seg[0]
		var b: Vector2 = seg[1]
		if a.distance_to(b) < 0.05:
			continue
		var z := zA if sgn > 0.0 else zB
		var mid := (a + b) * 0.5
		var dir := (b - a).normalized()
		var bas := Basis(Vector3(dir.x, dir.y, 0), Vector3(-dir.y, dir.x, 0), Vector3.BACK)
		_box(k, st, Vector3(mid.x, mid.y, z), Vector3(a.distance_to(b), w, 0.012), col.darkened(0.03 * (i % 3)), bas, 0.003, not hv)
	# the frame (in front)
	var fw := 0.036
	var frame := [[Vector2(x0, (y0 + y1) * 0.5), Vector2(fw, y1 - y0 + fw)], [Vector2(x1, (y0 + y1) * 0.5), Vector2(fw, y1 - y0 + fw)],
			[Vector2((x0 + x1) * 0.5, y0), Vector2(x1 - x0 - fw - 0.002, fw)], [Vector2((x0 + x1) * 0.5, (y0 + y1) * 0.5), Vector2(x1 - x0 - fw - 0.002, fw * 0.8)]]
	for fr: Array in frame:
		var cc: Vector2 = fr[0]
		var sz: Vector2 = fr[1]
		_box(k, st, Vector3(cc.x, cc.y, zF), Vector3(sz.x, sz.y, 0.016), col, Basis(), 0.004, not hv)
	var top_c := Vector3((x0 + x1) * 0.5, y1, zF)
	if hv:
		_box(k, st, top_c, Vector3(x1 - x0 - fw - 0.002, fw, 0.016), col)
		# little finials on the posts
		for xx: float in [x0, x1]:
			k.lathe(st, [[0.0, 0.0, col], [0.016, 0.0], [0.016, 0.02], [0.022, 0.035], [0.0, 0.06]], 8, F(Vector3(xx, y1 + fw * 0.5, zF)))
	else:
		# the top rail hangs from its left nail, in a layer of its own in front
		var L := x1 - x0
		var ang := -0.42
		var dir := Vector3(cos(ang), sin(ang), 0)
		var piv := Vector3(x0 + 0.01, y1, zF + 0.018)
		_box(k, st, piv + dir * L * 0.5, Vector3(L, fw, 0.016), col, Basis(dir, Vector3(-dir.y, dir.x, 0), Vector3.BACK), 0.004, true)
		_nail(k, k.st("iron"), piv + Vector3(0, 0, 0.008), Vector3.BACK, C["metal"])


# A line through p along d, clipped to the rectangle [lo, hi]: [a, b] or [].
static func _clip_line(p: Vector2, d: Vector2, lo: Vector2, hi: Vector2) -> Array:
	var t0 := -1e9
	var t1 := 1e9
	for ax in 2:
		if absf(d[ax]) < 1e-6:
			if p[ax] < lo[ax] or p[ax] > hi[ax]:
				return []
			continue
		var ta := (lo[ax] - p[ax]) / d[ax]
		var tb := (hi[ax] - p[ax]) / d[ax]
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
	if t1 <= t0:
		return []
	return [p + d * t0, p + d * t1]


# A climbing cane: from root, wandering up through the given waypoints (x, y), on the plane z.
static func _cane(rng: RandomNumberGenerator, root: Vector3, ways: Array, z: float, wob: float) -> Array:
	var pts := [root]
	var prev := root
	for w: Vector2 in ways:
		var nxt := Vector3(w.x, w.y, z)
		var n := maxi(1, int(prev.distance_to(nxt) / 0.12))
		for j in n:
			var t := float(j + 1) / n
			var p := prev.lerp(nxt, t)
			if j < n - 1:
				p += Vector3(rng.randf_range(-wob, wob), rng.randf_range(-wob, wob) * 0.4, 0)
			pts.append(p)
		prev = nxt
	return pts


# The white rose on the trellis: three canes from the ground, leaves along them, roses in clusters.
static func _rose(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var z := ZT_F + 0.075
	var root := Vector3(-1.12, -0.02, 2.33)
	var canes := [
		_cane(rng, root, [Vector2(-1.15, 0.45), Vector2(-1.32, 1.0), Vector2(-1.38, 1.6), Vector2(-1.25, 2.1), Vector2(-1.02, 2.32)], z, 0.03),
		_cane(rng, root, [Vector2(-1.1, 0.5), Vector2(-1.02, 1.1), Vector2(-1.12, 1.7), Vector2(-0.95, 2.2)], z, 0.03),
		_cane(rng, root, [Vector2(-1.08, 0.42), Vector2(-0.88, 0.9), Vector2(-0.84, 1.4), Vector2(-1.2, 1.9), Vector2(-1.42, 2.25)], z, 0.03),
	]
	var stem: Color = (C["leaf"] as Color).darkened(0.25) #C["leaf"].darkened(0.25)
	for cn: Array in canes:
		_tube(k, st, cn, 0.009, stem, 6)
		for j in range(2, cn.size()):
			var p: Vector3 = cn[j]
			if p.y < 0.45:
				continue
			for sg: float in [-1.0, 1.0]:
				if rng.randf() < 0.25:
					continue
				var d := Vector3(sg * rng.randf_range(0.5, 1.0), rng.randf_range(-0.2, 0.8), 0.25).normalized()
				_leaf(k, st, p + Vector3(0, 0, 0.004), d, Vector3(rng.randf_range(-0.2, 0.2), 0.25, 1.0).normalized(), rng.randf_range(0.055, 0.075), 0.04, C["leaf"] if rng.randf() < 0.5 else C["leaf2"])
			if p.y > 0.8 and rng.randf() < 0.45:
				var bc := p + Vector3(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.02, 0.04), 0.035)
				_bloom(k, bc, Vector3.BACK, rng.randf_range(0.03, 0.04), C)
				if rng.randf() < 0.5:
					k.blob(st, F(bc + Vector3(rng.randf_range(0.04, 0.06) * (1.0 if rng.randf() < 0.5 else -1.0), 0.03, -0.005)), Vector3(0.012, 0.018, 0.012), C["leaf2"].lerp(C["petal"], 0.5), 4, 6)
	# a few leaves round its foot
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		var d := Vector3(cos(a), 0.6, sin(a) * 0.5 + 0.3).normalized()
		_leaf(k, st, root + Vector3(0, 0.03, 0.02), d, Vector3(0, 1, 0.4).normalized(), 0.09, 0.05, C["leaf"])


# A bed of white lilies at the foot of a wall: a low mound of soil, lilies facing `face`.
static func _lily_bed(k, C: Dictionary, rng: RandomNumberGenerator, c: Vector3, half: Vector3, face: Vector3, n: int) -> void:
	k.blob(k.st("paint"), F(c + Vector3.DOWN * 0.015), Vector3(half.x + 0.04, 0.05, half.z + 0.04), C["soil"], 5, 16, 0.1)
	for i in n:
		var t := (float(i) + 0.5) / n
		var p := c + Vector3((t - 0.5) * 2.0 * half.x, 0.02, rng.randf_range(-half.z, half.z) * 0.6)
		_lily(k, p, rng.randf_range(0.42, 0.62), (face + Vector3(rng.randf_range(-0.5, 0.5), 0, 0)).normalized(), C, rng)


# Behind: a bench against the back wall with a straw bee skep on it.
static func _skep_bench(k, C: Dictionary) -> void:
	var ob: SurfaceTool = k.st("own_oak_holy")
	var wood: Color = C["wood"]
	var x := -1.08
	var z := -2.25
	_box(k, ob, Vector3(x, 0.43, z), Vector3(0.56, 0.04, 0.26), wood, Basis(), 0.006, true)
	for e: float in [-1.0, 1.0]:
		_box(k, ob, Vector3(x + e * 0.22, 0.205, z), Vector3(0.05, 0.41, 0.2), wood.darkened(0.08), Basis(), 0.006, true)
	var st: SurfaceTool = k.st("paint")
	var prof := []
	var col: Color = C["straw"]
	var nr := 9
	for i in nr + 1:
		var t := float(i) / nr
		var a := t * PI * 0.5
		var r := 0.16 * cos(a) + 0.005
		var y := 0.27 * sin(a)
		prof.append([r, y, col.darkened(0.08 if i % 2 == 0 else 0.0)])
		if i < nr:
			var a2 := (t + 0.5 / nr) * PI * 0.5
			prof.append([0.16 * cos(a2) + 0.017, 0.27 * sin(a2)])
	prof[0][0] = 0.16
	prof.insert(0, [0.0, 0.0, col])
	prof.append([0.0, 0.275])
	k.lathe(st, prof, 18, F(Vector3(x, 0.455, z)))
	# its little doorway at the foot, facing out
	k.blob(st, F(Vector3(x, 0.47, z - 0.152)), Vector3(0.035, 0.022, 0.012), Color(0.12, 0.08, 0.05), 4, 8)


# ================================================================ hell

static func _hell(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var ob: SurfaceTool = k.st("own_oak_hell")
	# right side: the front window boarded, the back one's shutter hanging off its top hinge, its box hanging by one
	# bracket with dead stalks
	_boarded(k, 1.0, 1.08, C, rng, 3)
	var h := WY1 - WY0
	_shutter(k, _shutter_frame(1.0, -0.82, -1.0, 0.38, Vector2(0.0, WY1 - 0.15)), C, false)
	var T := _window_box(k, 1.0, -0.82, C, false, 0.55, Vector2(0.4, 1.08))
	_box_brackets(k, _frame(Vector3(XT, 0.0, -0.82), Vector3(0, 0, 1), Vector3(1, 0, 0)), k.st("iron"), C["metal"], [1.0])
	_dead_stalks(k, T, C, rng)
	_fallen_shutter(k, Vector3(2.08, 0.0, -0.1), 0.5, C)
	# left side: the back window boarded, the front one's shutters: one hanging, one fallen in the grass
	_boarded(k, -1.0, -0.82, C, rng, 2)
	_shutter(k, _shutter_frame(-1.0, 1.08, 1.0, -0.5, Vector2(0.0, WY1 - 0.15)), C, false)
	_fallen_shutter(k, Vector3(-2.06, 0.0, 0.35), -0.4, C)
	_box_brackets(k, _frame(Vector3(-XT, 0.0, 1.08), Vector3(0, 0, 1), Vector3(-1, 0, 0)), k.st("iron"), C["metal"])
	# the gutters: right one fallen from its front half, left one gone but for brackets and a length in the grass
	var ir: SurfaceTool = k.st("iron")
	_gutter(k, 1.0, -1.97, 0.35, C["metal"], ir)
	_gutter_path(k, [Vector3(2.235, 2.13, 0.37), Vector3(2.215, 1.4, 1.2), Vector3(2.2, 0.75, 1.9)], C["metal"], ir)
	_gutter_brackets(k, 1.0, [-1.6, -0.4], ir, C["metal"])
	_bent_brackets(k, 1.0, [0.8, 2.0], C)
	_bent_brackets(k, -1.0, [-1.6, -0.4, 0.8, 2.0], C)
	_gutter_path(k, [Vector3(-2.02, 0.068, -1.4), Vector3(-2.12, 0.068, 0.4)], C["metal"], ir)
	_downpipe_stub(k, C)
	# the roof: a burnt hole, slates slipped; slates and rubble fallen round the foot
	_burnt_hole(k, C, rng)
	_slipped(k, 1.0, C, rng, [[0.5, 1.4, 0.3], [0.9, -1.5, -0.5], [2.4, 0.4, 0.6], [0.35, 2.2, -0.2], [1.8, 1.9, 0.9]])
	_slipped(k, -1.0, C, rng, [[0.6, -1.2, 0.4], [1.3, 0.2, -0.6], [0.4, 1.6, 0.2], [2.1, -0.4, 1.1]])
	_ground_slates(k, 1.0, C, rng, 7)
	_ground_slates(k, -1.0, C, rng, 6)
	_rubble(k, Vector3(2.15, 0.0, 1.72), 0.3, C, rng, 14)
	_rubble(k, Vector3(-0.98, 0.0, -2.3), 0.22, C, rng, 10)
	# the stack: an iron band round it where it is cracking, a raven on its cap
	_stack_band(k, C)
	# ravens on the ridge
	var eye: SurfaceTool = k.st("ember")
	_bird(k, Vector3(0, RIDGE_Y + 0.004, 1.95), Vector3(0.7, 0, 0.7), 1.3, C["bird"], Color(0.13, 0.12, 0.12), Color(1, 0.3, 0.1), ir, eye, Color(0.08, 0.07, 0.07), true)
	_bird(k, Vector3(0, RIDGE_Y + 0.004, 0.15), Vector3(1.0, 0, -0.2), 1.25, C["bird"], Color(0.13, 0.12, 0.12), Color(1, 0.3, 0.1), ir, eye, Color(0.08, 0.07, 0.07), true)
	_bird(k, Vector3(0.43, 5.304, -2.06), Vector3(0.0, 0, -1.0), 1.1, C["bird"], Color(0.13, 0.12, 0.12), Color(1, 0.3, 0.1), ir, eye, Color(0.08, 0.07, 0.07), true)
	# the door: a ram's skull nailed over it, cobwebs in its corners, the sickly lantern; a bone pile by the step
	_ram_skull(k, C)
	for sg: float in [-1.0, 1.0]:
		_cobweb(k, Vector3(sg * DOOR_X, DOOR_Y1, 2.13), sg, C, rng)
	_lantern_set(k, C, false)
	_bones(k, Vector3(1.05, 0.0, 2.42), C, rng)
	# the dead bramble on the broken trellis
	_trellis(k, C, false, rng)
	_bramble(k, C, rng)
	# behind: something big is kept on a chain
	_chain(k, C, rng)
	_bones(k, Vector3(0.95, 0.0, -2.3), C, rng)


# A side window boarded over: n planks nailed across its posts (the crossing one in a layer of its own in front).
static func _boarded(k, sx: float, zw: float, C: Dictionary, rng: RandomNumberGenerator, n: int) -> void:
	var T := _frame(Vector3(sx * XT, 0.0, zw), Vector3(0, 0, 1), Vector3(sx, 0, 0))
	var st: SurfaceTool = k.st("own_oak_hell")
	var ir: SurfaceTool = k.st("iron")
	var out := Vector3(sx, 0, 0)
	var flat := [[1.33, 0.06], [1.86, -0.05]] if n == 3 else [[1.45, -0.04]]
	for pl: Array in flat:
		var yy: float = pl[0]
		var ang: float = pl[1]
		var bas := T.basis * Basis(Vector3.BACK, ang)
		var c := Vector3(rng.randf_range(-0.03, 0.03), yy, 0.0175)
		var len := 1.0 + rng.randf_range(-0.04, 0.04)
		k.board(st, F(T * c), Vector3(len, 0.16, 0.025), C["board"].darkened(rng.randf_range(0.0, 0.15)), bas, 0.005)
		for e: float in [-1.0, 1.0]:
			for q: float in [-0.04, 0.04]:
				var lp := c + Vector3(cos(ang), sin(ang), 0) * e * (len * 0.5 - 0.06) + Vector3(-sin(ang), cos(ang), 0) * q
				_nail(k, ir, T * Vector3(lp.x, lp.y, 0.03), out, C["metal"])
	# the crossing plank
	var a := Vector2(-0.43, 1.22)
	var b := Vector2(0.43, 1.98) if n == 3 else Vector2(0.42, 1.95)
	var mid := (a + b) * 0.5
	var d := (b - a).normalized()
	var bas2 := T.basis * Basis(Vector3.BACK, atan2(d.y, d.x))
	k.board(st, F(T * Vector3(mid.x, mid.y, 0.0475)), Vector3(a.distance_to(b) + 0.12, 0.15, 0.025), C["board"].lightened(0.05), bas2, 0.005)
	for e: float in [-1.0, 1.0]:
		var lp := mid + d * e * (a.distance_to(b) * 0.5)
		_nail(k, ir, T * Vector3(lp.x, lp.y, 0.06), out, C["metal"])


# Dead stalks hanging out of a window box.
static func _dead_stalks(k, T: Transform3D, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	for i in 7:
		var x := -0.3 + 0.1 * i + rng.randf_range(-0.03, 0.03)
		var base := T * Vector3(x, 1.05, 0.1)
		var up := T.basis.y.normalized()
		var out := T.basis.z.normalized()
		var h := rng.randf_range(0.18, 0.32)
		var bend := rng.randf_range(0.4, 1.0)
		var pts := [base, base + up * h * 0.5 + out * 0.02, base + up * h * (1.0 - bend * 0.4) + out * h * bend * 0.5, base + up * h * (0.8 - bend * 0.9) + out * h * bend * 0.8]
		var col: Color = C["dead"] if i % 2 == 0 else C["dead2"]
		_tube(k, st, pts, 0.004, col, 4)
		if i % 3 == 0:
			k.blob(st, F(pts[-1]), Vector3(0.018, 0.022, 0.018), Color(0.22, 0.06, 0.05), 4, 7, 0.3)
		else:
			_leaf(k, st, pts[1], (out - up * 0.8).normalized(), T.basis.x.normalized(), 0.06, 0.03, C["dead2"])


# A shutter fallen in the grass at the foot of a side wall (yaw about up).
static func _fallen_shutter(k, at: Vector3, yaw: float, C: Dictionary) -> void:
	var T := Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI * 0.5), at + Vector3(0, 0.006, 0))
	# (local: x across, y along its length on the ground, z up)
	var st: SurfaceTool = k.st("own_oak_hell")
	var w := 0.34
	var h := WY1 - WY0
	var bw := (w - 0.008) / 3.0
	for i in 3:
		var hh := h - 0.06 * i
		k.board(st, F(T * Vector3(-w * 0.5 + bw * 0.5 + i * (bw + 0.004), -h * 0.5 + hh * 0.5, 0.011)), Vector3(bw, hh, 0.022), C["board"].darkened(0.05 * i), T.basis, 0.004)
	for yy: float in [-h * 0.5 + 0.15, h * 0.5 - 0.15]:
		k.board(st, F(T * Vector3(0, yy, 0.029)), Vector3(w - 0.04, 0.08, 0.018), C["board"].darkened(0.1), T.basis, 0.004)


# Gutter brackets left with nothing in them, bent down.
static func _bent_brackets(k, sx: float, zs: Array, C: Dictionary) -> void:
	for z: float in zs:
		var pts := [Vector3(sx * 2.105, 2.34, z), Vector3(sx * 2.165, 2.17, z), Vector3(sx * 2.19, 2.08, z + 0.01), Vector3(sx * 2.26, 2.03, z + 0.02)]
		_tube(k, k.st("iron"), pts, 0.006, C["metal"], 5)


# The right downpipe's foot still clipped to the corner post, broken off above; its upper length in the rubble.
static func _downpipe_stub(k, C: Dictionary) -> void:
	var ir: SurfaceTool = k.st("iron")
	var z := 2.09
	_tube(k, ir, [Vector3(1.82, 1.15, z), Vector3(1.82, 0.64, z), Vector3(1.86, 0.55, z), Vector3(1.95, 0.51, z)], 0.033, C["metal"], 12)
	k.torus(ir, F(Vector3(1.82, 0.9, z)), Vector3.UP, 0.037, 0.006, C["metal"], 14, 4)
	_box(k, ir, Vector3(1.791, 0.9, z), Vector3(0.012, 0.03, 0.05), C["metal"])
	_tube(k, ir, [Vector3(2.0, 0.04, 1.45), Vector3(2.26, 0.075, 1.0)], 0.033, C["metal"], 12)


# A burnt hole through the right slope toward the back: black inside, charred battens across it, broken slates at its rim.
static func _roof_pt(sx: float, d: float, z: float, h: float) -> Vector3:
	return Vector3(sx * EAVE_X, EAVE_Y, z) + Vector3(-sx * RC, RS, 0) * d + Vector3(sx * RS, RC, 0) * h


static func _roof_basis(sx: float, ang: float) -> Basis:
	var n := Vector3(sx * RS, RC, 0)
	var up := Vector3(-sx * RC, RS, 0)
	var along := Vector3.BACK
	return Basis(along.rotated(n, ang), n, up.rotated(n, ang))


static func _burnt_hole(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var d0 := 1.65
	var z0 := -0.45
	var n := 11
	var rim := []
	for i in n:
		var a := TAU * i / n
		var r := rng.randf_range(0.7, 1.0)
		rim.append(Vector2(sin(a) * 0.46 * r, cos(a) * 0.38 * r))
	var c := F(_roof_pt(1.0, d0, z0, 0.007))
	var nrm := Vector3(RS, RC, 0)
	var P := func(v: Vector2) -> Vector3: return F(_roof_pt(1.0, d0 + v.y, z0 + v.x, 0.007))
	for i in n:
		var p: Vector2 = rim[i]
		var q: Vector2 = rim[(i + 1) % n]
		# (the dim red of the room below in the middle, black charred edges round it)
		k.tri(st, c, P.call(p * 0.55), P.call(q * 0.55), Color(0.42, 0.1, 0.03), nrm)
		k.quad(st, P.call(p * 0.55), P.call(p), P.call(q), P.call(q * 0.55), Color(0.02, 0.015, 0.015), nrm)
	# battens across it (they run along the roof)
	for dd: float in [-0.1, 0.13]:
		var lo := -0.36
		var hi := 0.36
		_box(k, k.st("own_oak_hell"), _roof_pt(1.0, d0 + dd, z0 + rng.randf_range(-0.03, 0.03), 0.02), Vector3(hi - lo, 0.022, 0.045), Color(0.42, 0.3, 0.2), _roof_basis(1.0, rng.randf_range(-0.05, 0.05)), 0.004, true)
	# broken slates round its rim, lying on the roof
	for i in 11:
		var a := TAU * i / 11.0 + rng.randf_range(-0.15, 0.15)
		var p := Vector2(sin(a) * 0.46, cos(a) * 0.38) * rng.randf_range(0.88, 1.05)
		_box(k, k.st("paint"), _roof_pt(1.0, d0 + p.y, z0 + p.x, 0.016 + 0.003 * (i % 3)), Vector3(rng.randf_range(0.1, 0.18), 0.01, rng.randf_range(0.1, 0.2)), C["slate"].lightened(rng.randf_range(0.05, 0.25)), _roof_basis(1.0, rng.randf_range(-0.6, 0.6)), 0.002)


# Slates slipped askew on a slope: [up the slope, along z, turn].
static func _slipped(k, sx: float, C: Dictionary, rng: RandomNumberGenerator, at: Array) -> void:
	for s: Array in at:
		_box(k, k.st("paint"), _roof_pt(sx, float(s[0]), float(s[1]), 0.012), Vector3(0.2, 0.012, 0.3), C["slate"].lightened(rng.randf_range(0.0, 0.12)), _roof_basis(sx, float(s[2])), 0.002)


# Slates fallen at the foot of a side wall, lying in the grass (each a little higher than the last: none share a plane),
# one leaning on the footing.
static func _ground_slates(k, sx: float, C: Dictionary, rng: RandomNumberGenerator, n: int) -> void:
	var st: SurfaceTool = k.st("paint")
	for i in n:
		var z := lerpf(-1.6, 1.7, (float(i) + rng.randf_range(0.0, 0.8)) / n)
		var x := sx * rng.randf_range(1.95, 2.25)
		var bas := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.06, 0.06))
		var sz := Vector3(0.2, 0.012, 0.3) * rng.randf_range(0.55, 1.0)
		_box(k, st, Vector3(x, 0.012 + 0.004 * i, z), sz, C["slate"].darkened(rng.randf_range(0.0, 0.2)), bas, 0.002)
	# one leaning on the footing
	var tilt := Basis(Vector3.BACK, sx * 0.75)
	_box(k, st, Vector3(sx * 1.92, 0.15, -0.6), Vector3(0.012, 0.3, 0.2), C["slate"], tilt, 0.002)


# A heap of fallen stones (and a slate or two on it).
static func _rubble(k, c: Vector3, r: float, C: Dictionary, rng: RandomNumberGenerator, n: int) -> void:
	var st: SurfaceTool = k.st("own_stone_hell")
	for i in n:
		var a := rng.randf() * TAU
		var dd := rng.randf_range(0.0, r)
		var s := rng.randf_range(0.07, 0.14) * (1.0 - dd / r * 0.4)
		var p := c + Vector3(cos(a) * dd, s * 0.45 + (r - dd) * 0.25, sin(a) * dd)
		k.blob(st, F(p), Vector3(s * 1.2, s * 0.8, s), C["stone"] * Color(rng.randf_range(0.8, 1.1), rng.randf_range(0.8, 1.1), rng.randf_range(0.8, 1.1), 1.0), 6, 12, 0.25)
	for i in 2:
		_box(k, k.st("paint"), c + Vector3(rng.randf_range(-0.1, 0.1), r * 0.55 + 0.03 * i, rng.randf_range(-0.1, 0.1)), Vector3(0.14, 0.012, 0.2), C["slate"], Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, 0.4 + 0.3 * i), 0.002)


# An iron band round the stack, bolted at the corners.
static func _stack_band(k, C: Dictionary) -> void:
	var ir: SurfaceTool = k.st("iron")
	var col: Color = C["metal"]
	var y := 4.96
	var x0 := 0.42 + 0.007
	var za := ZB_P - 0.007
	var zb := -1.9 + 0.007
	_box(k, ir, Vector3(0, y, za), Vector3(x0 * 2.0 + 0.012, 0.05, 0.008), col, Basis(), 0.002)
	_box(k, ir, Vector3(0, y, zb), Vector3(x0 * 2.0 + 0.012, 0.05, 0.008), col, Basis(), 0.002)
	for sx: float in [-1.0, 1.0]:
		_box(k, ir, Vector3(sx * x0, y, (za + zb) * 0.5), Vector3(0.008, 0.05, zb - za + 0.012), col, Basis(), 0.002)
		for zz: float in [za, zb]:
			k.blob(ir, F(Vector3(sx * (x0 + 0.004), y, zz + (0.004 if zz > -2.0 else -0.004))), Vector3.ONE * 0.012, col.darkened(0.2), 4, 6)


# A ram's skull nailed to the gable over the door: the brain case, the long face hanging down, dark sockets and nose,
# two horns curling round beside it.
static func _ram_skull(k, C: Dictionary) -> void:
	var bn: SurfaceTool = k.st("bone")
	var col: Color = C["bone"]
	var z := ZP_F
	var top := Vector3(0, 3.0, z + 0.052)
	k.blob(bn, F(top), Vector3(0.075, 0.06, 0.046), col, 8, 14, 0.06)
	# the face: an ellipsoid tapering down to the muzzle
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var fd := Vector3(0, -1, 0.22).normalized()
	CH._ell(k, bn, F(top + fd * 0.1), Basis(Vector3.RIGHT, fd, Vector3.RIGHT.cross(fd)), Vector3(0.045, 0.11, 0.034), col.darkened(0.04), 8, 12)
	k.blob(bn, F(top + fd * 0.2 + Vector3(0, 0, 0.004)), Vector3(0.034, 0.03, 0.03), col.darkened(0.08), 6, 10)
	var dark := Color(0.06, 0.04, 0.035)
	for sg: float in [-1.0, 1.0]:
		k.blob(bn, F(top + Vector3(sg * 0.042, -0.03, 0.03)), Vector3(0.019, 0.016, 0.014), dark, 5, 8)
		k.blob(bn, F(top + fd * 0.215 + Vector3(sg * 0.012, 0, 0.026)), Vector3(0.007, 0.012, 0.006), dark, 4, 6)
		# a horn: a ribbed spiral round beside the face, from the top of the skull out, down and forward
		var pts := []
		var radii := []
		var cols := []
		var N := 30
		var hc := Vector3(sg * 0.13, 2.95, z + 0.06)
		for i in N + 1:
			var t := float(i) / N
			var a := lerpf(PI * 0.62, PI * 0.62 - TAU * 1.05, t)
			var rr := lerpf(0.085, 0.03, t)
			var p := hc + Vector3(sg * cos(a) * rr * -1.0, sin(a) * rr, 0.02 + 0.05 * t)
			if i == 0:
				p = top + Vector3(sg * 0.045, 0.035, -0.004)
			pts.append(F(p))
			var rib := sin(t * 60.0)
			radii.append(lerpf(0.027, 0.006, pow(t, 1.3)) * (1.0 + 0.07 * rib) if i < N else 0.0)
			cols.append(Color(0.5, 0.42, 0.32).lerp(Color(0.12, 0.09, 0.07), smoothstep(0.5, 1.0, t)).darkened(0.1 * maxf(-rib, 0.0)))
		HH._tube(k.st("horn"), pts, radii, cols, 9)
	# the nail through its brow
	_nail(k, k.st("iron"), top + Vector3(0, 0.01, 0.046), Vector3.BACK, C["metal"])


# A cobweb across a top corner of the door's recess: radial threads from the corner, sagging threads across them.
static func _cobweb(k, corner: Vector3, sg: float, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var col: Color = C["web"]
	var dirs := []
	for i in 5:
		var a := lerpf(0.0, PI * 0.5, float(i) / 4.0)
		dirs.append(Vector3(-sg * cos(a), -sin(a), 0))
	var L := 0.2
	for d: Vector3 in dirs:
		_bar(k, st, corner, corner + d * L * (1.0 if absf(d.x) > 0.01 and absf(d.y) > 0.01 else 0.8), 0.0018, col, 3)
	for ring in 3:
		var rr := L * (0.3 + 0.25 * ring)
		var pts := []
		for i in 9:
			var a := lerpf(0.12, PI * 0.5 - 0.12, float(i) / 8.0)
			var sag := 1.0 - 0.12 * sin(float(i) / 8.0 * PI)
			pts.append(corner + Vector3(-sg * cos(a), -sin(a), 0) * rr * sag)
		_tube(k, st, pts, 0.0015, col, 3)


# Gnawed bones in a heap: long bones with knobbed ends, a few curved ribs.
static func _bones(k, c: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var bn: SurfaceTool = k.st("bone")
	var col: Color = C["bone"]
	for i in 5:
		var yaw := rng.randf() * TAU
		var d := Vector3(cos(yaw), rng.randf_range(-0.05, 0.12), sin(yaw)).normalized()
		var L := rng.randf_range(0.22, 0.32)
		var m := c + Vector3(rng.randf_range(-0.12, 0.12), 0.022 + 0.022 * (i % 3), rng.randf_range(-0.08, 0.08))
		var a := m - d * L * 0.5
		var b := m + d * L * 0.5
		var cc := col.darkened(rng.randf_range(0.0, 0.15))
		_bar(k, bn, a, b, 0.017, cc, 8)
		var side := d.cross(Vector3.UP).normalized()
		for e: Vector3 in [a, b]:
			k.blob(bn, F(e + side * 0.013), Vector3.ONE * 0.027, cc, 5, 8)
			k.blob(bn, F(e - side * 0.013), Vector3.ONE * 0.024, cc, 5, 8)
	for i in 3:
		var yaw := rng.randf() * TAU
		var f := Vector3(cos(yaw), 0, sin(yaw))
		var s := Vector3(-f.z, 0, f.x)
		var o := c + Vector3(rng.randf_range(-0.1, 0.1), 0.012, rng.randf_range(-0.1, 0.1))
		var pts := []
		for j in 7:
			var t := float(j) / 6.0
			pts.append(o + f * sin(t * PI * 0.8) * 0.12 + s * (t * 0.2) + Vector3.UP * (0.012 + 0.03 * sin(t * PI)))
		_tube(k, bn, pts, 0.006, col.darkened(0.05), 5)


# The dead bramble on the broken trellis: black canes wandering up and back down, thorns, a few dead leaves and hips.
static func _bramble(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var z := ZT_F + 0.1
	var root := Vector3(-1.12, -0.02, 2.36)
	var canes := [
		_cane(rng, root, [Vector2(-1.2, 0.5), Vector2(-1.4, 1.0), Vector2(-1.3, 1.5), Vector2(-1.0, 1.75), Vector2(-0.88, 1.45)], z, 0.05),
		_cane(rng, root, [Vector2(-1.05, 0.55), Vector2(-0.9, 1.15), Vector2(-1.15, 1.95), Vector2(-1.38, 2.2)], z, 0.05),
		_cane(rng, root, [Vector2(-1.15, 0.4), Vector2(-1.38, 0.62), Vector2(-1.45, 0.45)], z, 0.04),
		_cane(rng, root, [Vector2(-1.0, 0.45), Vector2(-0.82, 0.75), Vector2(-0.95, 1.05), Vector2(-0.8, 1.3)], z, 0.04),
	]
	var col: Color = Color(0.27, 0.22, 0.18)
	for cn: Array in canes:
		_tube(k, st, cn, 0.0095, col, 5)
		for j in range(1, cn.size() - 1):
			var p: Vector3 = cn[j]
			var t := ((cn[j + 1] as Vector3) - (cn[j - 1] as Vector3)).normalized()
			for q in 2:
				var a := rng.randf() * TAU
				var nrm := t.cross(Vector3.BACK).normalized().rotated(t, a)
				if nrm.z < -0.2:
					nrm = -nrm
				k.lathe(st, [[0.0035, 0.0, col], [0.0, 0.016]], 4, F(p + t * 0.03 * q + nrm * 0.005), Callable(), _axis(nrm + t * 0.4))
			if p.y > 0.5 and rng.randf() < 0.18:
				_leaf(k, st, p, Vector3(rng.randf_range(-0.6, 0.6), -1.0, 0.3).normalized(), Vector3(0, 0.2, 1.0), 0.06, 0.032, C["dead2"])
			if p.y > 0.8 and rng.randf() < 0.12:
				k.blob(st, F(p + Vector3(0, -0.02, 0.012)), Vector3(0.013, 0.017, 0.013), Color(0.24, 0.05, 0.04), 4, 7)


# A heavy chain from an iron ring on the chimney breast's back, down in a heap and out to a broken spiked collar.
static func _chain(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var ir: SurfaceTool = k.st("iron")
	var col: Color = C["metal"]
	var x := 0.15
	_box(k, ir, Vector3(x, 0.8, ZB_P - 0.012), Vector3(0.1, 0.1, 0.012), col.darkened(0.2), Basis(), 0.003)
	k.blob(ir, F(Vector3(x, 0.8, ZB_P - 0.022)), Vector3(0.022, 0.022, 0.012), col, 5, 8)
	k.torus(ir, F(Vector3(x, 0.73, ZB_P - 0.04)), Vector3.RIGHT, 0.055, 0.012, col, 16, 6)
	var path := [Vector3(x, 0.675, ZB_P - 0.04), Vector3(x + 0.01, 0.35, ZB_P - 0.06), Vector3(x + 0.03, 0.04, ZB_P - 0.1), Vector3(x + 0.2, 0.025, ZB_P - 0.2),
			Vector3(x + 0.12, 0.03, ZB_P - 0.28), Vector3(x + 0.3, 0.025, ZB_P - 0.3)]
	# links along the path, every other one turned a quarter
	var pts := []
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var n := maxi(1, int(a.distance_to(b) / 0.06))
		for j in n:
			pts.append(a.lerp(b, float(j) / n))
	pts.append(path[-1])
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var d := (b - a).normalized()
		var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		var ax := side if i % 2 == 0 else d.cross(side)
		var m := (a + b) * 0.5
		if m.y < 0.05:
			m.y = 0.022 if i % 2 == 0 else 0.012
			ax = Vector3.UP if i % 2 == 1 else side
		k.torus(ir, F(m), ax, 0.026, 0.008, col.darkened(0.1 * (i % 2)), 10, 4)
	# the collar: an open ring of thick iron lying in the grass, spikes inward
	var cc := Vector3(x + 0.45, 0.022, ZB_P - 0.26)
	var ring := []
	for i in 15:
		var a := lerpf(0.5, TAU - 0.3, float(i) / 14.0)
		ring.append(cc + Vector3(cos(a), 0, sin(a)) * 0.13)
	_tube(k, ir, ring, 0.016, col, 8)
	for i in 8:
		var a := lerpf(0.8, TAU - 0.6, float(i) / 7.0)
		var p := cc + Vector3(cos(a), 0, sin(a)) * 0.125
		k.lathe(ir, [[0.01, 0.0, col], [0.0, 0.05]], 6, F(p), Callable(), _axis(-Vector3(cos(a), -0.1, sin(a))))
