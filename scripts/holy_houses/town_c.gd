# Heavenly / Hellish Town building C, note #25 rebuild (town_buildings.gd "C": three storeys of red brick, x -2.7..2.7,
# front face z 2.70, back -2.70; storeys 3.15 m; bands 3.38..3.83 and 6.53..6.98 out 0.225; windows 0.76 wide, sills
# 0.94 and heads 2.24 over each floor: x 0 / 1.8 downstairs under moulded hoods, x -1.8 / 0 / 1.8 above (stone heads
# with keystones, then gauged arches); the front door at x -1.8 (opening -2.34..-1.26, 0.266 deep, head 2.307, a stone
# head and keystone to 2.577, a step out to 0.19); the coping's top 10.125 round a felted flat roof (deck 9.93); a back
# door at x 1.1..2.1). Helpers are town_a.gd's.
#
# Heaven: a house of three blessed families, one to a floor. Its brick a clean blush (Gilded: honey), every joint
# crisp, the trim fresh white. The front door stands open into a lit hall; a brass lamp beside it, a brass plate with
# three bell pushes, the milk on the step. Every window has its box: white roses and lilies trailing ivy, the ground
# floor's on iron stays. A gilt birdcage hung out by a first-floor window, its golden bird singing. White linen and a
# blue-striped sheet drying on a line across the roof; doves on the cornice; white roses up the left side, the back
# door framed in roses, a bird bath and potted lilies in the yard.
# Hell: the tenement where the fire started on the top floor. Soot rises black from every top window to the cornice;
# a rope of knotted sheets hangs from one of them over the band where someone got out; a charred curtain hangs from
# another. The ground floor is boarded, the front door nailed up with planks and chained and padlocked, a horned skull
# over it; a box fallen and smashed on the pavement, another hanging off its bracket; the birdcage rusted, empty, its
# door open; the washing line snapped, a burnt sheet draped over the parapet; a burnt hole in the roof; a scorched
# mattress against the back wall, a fallen length of downpipe; dead brambles, cobwebs, ravens, rubble at the foot,
# spalled brick and a settlement crack down the side.
extends RefCounted

const CW = preload("res://scripts/cobweb.gd")
const HH = preload("res://scripts/holy_houses.gd")
# hell: the town walls are long quads cut round the windows; cut them where they sag too (holy_houses.gd _sliced)
const SLUMP_SLICED := true
const TA = preload("res://scripts/holy_houses/town_a.gd")

const ZF := 2.70
const ZB := -2.70
const XW := 2.7
const TOP := 10.125
const DECK := 9.93
const ROWS := [[0.0, 1.8], [-1.8, 0.0, 1.8], [-1.8, 0.0, 1.8]]
const SILL := [0.94, 4.09, 7.24]
const DA := -2.28           # the door's frame, inside: -2.28..-1.32
const DC := -1.32
const DHEAD := 2.247

const GOLD := Color(0.96, 0.8, 0.42)
const WHITE := Color(0.97, 0.96, 0.93)
const RUST := Color(0.3, 0.14, 0.07)
const BONE := Color(0.84, 0.79, 0.68)
const CHAR := Color(0.06, 0.05, 0.045)
const SOIL := Color(0.21, 0.15, 0.105)


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2531 + look
	if hv:
		_heaven(k, look, rng)
	else:
		_hell(k, look, rng)


# ---------------------------------------------------------------- heaven

static func _heaven(k, look: int, rng: RandomNumberGenerator) -> void:
	var F := TA.front(ZF)
	var p: SurfaceTool = k.st("paint")
	# the door, shut, the lit hall through its glass, a brass lamp, the bell plate, the milk on the step
	TA.pane(k, F, DA, 0.142, DC, DHEAD, -0.29, 1, true)
	TA.shut_leaf(k, F, (DA + DC) * 0.5, DC - DA - 0.01, DHEAD - 0.15, -0.266, true, TA.HOLY_DOOR[look])   # (shut: Ted, Dec 19)
	TA.wall_lantern(k, F, -2.58, 1.95, 0.0, true, true, 0.0)
	var g: SurfaceTool = k.st("gilt")
	k.cbox(g, TA.P(F, -0.95, 1.35, 0.011), Vector3(0.09, 0.24, 0.01), 0.003, GOLD, TA.B(F))
	for i in 3:
		k.lathe(g, [[0.0, 0.0, GOLD], [0.016, 0.0], [0.014, 0.008], [0.0, 0.012]], 10, TA.P(F, -0.95, 1.43 - i * 0.075, 0.016), Callable(), TA.yb(Vector3.BACK))
	for i in 3:
		var at := TA.P(F, -1.52 + i * 0.085, 0.142, 0.1)
		k.lathe(p, [[0.0, 0.0, WHITE], [0.036, 0.0], [0.04, 0.02], [0.04, 0.13], [0.02, 0.19], [0.018, 0.21], [0.0, 0.212, Color(0.9, 0.76, 0.4)]], 10, at)
	# window boxes: the ground floor's on iron stays under the sills, the others on the bands
	var box: Color = [Color(0.45, 0.62, 0.82), Color(0.97, 0.96, 0.92)][look]
	for x: float in ROWS[0]:
		_stays(k, F, x, true)
		TA.window_box(k, F, x, 0.685, 1.0, box, true, rng)
	for st in [1, 2]:
		for x: float in ROWS[st]:
			TA.window_box(k, F, x, 3.836 if st == 1 else 6.986, 1.0, box, true, rng)
	_birdcage(k, F, true)
	_laundry(k, true, rng)
	for e: Array in [[-1.1, 0.2], [0.9, -0.5], [2.3, 2.8]]:
		TA.bird(k, Vector3(e[0], TOP, ZF - 0.02), Vector3(cos(e[1]), 0, sin(e[1])), true)
	# roses up the left side and round the back door; a bird bath and lilies in the yard
	TA.climber(k, TA.left(XW), 1.4, 0.7, 6.2, true, rng)
	var Bk := TA.back(ZB)
	TA.climber(k, Bk, -2.45, 0.22, 2.9, true, rng)
	TA.climber(k, Bk, -0.72, 0.3, 3.1, true, rng)
	_bath(k, TA.P(Bk, 0.6, 0.0, 0.6), true)
	TA.bird(k, TA.P(Bk, 0.6, 0.78, 0.47), Vector3(0.4, 0, 1), true)
	for u: float in [1.4, 2.0]:
		TA.bucket(k, TA.P(Bk, u, 0.0, 0.3), 0.13, 0.28, Color(0.93, 0.92, 0.88))
		TA.bunch(k, TA.P(Bk, u, 0.26, 0.3), 0.08, 6, ["lily"], rng)


# Two iron stays under a ground-floor box (its foot at 0.685, 0.08..0.28 out): from the wall below up to its front.
static func _stays(k, F: Dictionary, x: float, hv: bool) -> void:
	var ir: SurfaceTool = k.st("gilt" if hv else "iron")
	var col := GOLD if hv else RUST
	for s: float in [-1.0, 1.0]:
		var u := x + s * 0.36
		k.tube(ir, [TA.P(F, u, 0.42, -0.01), TA.P(F, u, 0.5, 0.06), TA.P(F, u, 0.678, 0.25)], 0.008, col, 5)
		k.bar(ir, TA.P(F, u, 0.678, -0.01), TA.P(F, u, 0.678, 0.27), 0.007, col, 5)


# A birdcage hung out on a bracket by the first floor's middle window: heaven gilt with a golden bird; hell rusted,
# hanging crooked, its door open, empty.
static func _birdcage(k, F: Dictionary, hv: bool) -> void:
	var st: SurfaceTool = k.st("gilt" if hv else "iron")
	var col := GOLD if hv else RUST
	var u := 0.74
	k.cbox(st, TA.P(F, u, 5.2, 0.007), Vector3(0.06, 0.16, 0.012), 0.003, col, TA.B(F))
	var tipp := TA.P(F, u, 5.26, 0.34)
	k.tube(st, [TA.P(F, u, 5.26, 0.005), TA.P(F, u, 5.27, 0.2), tipp], 0.009, col, 6)
	k.tube(st, [TA.P(F, u, 5.14, 0.005), TA.P(F, u, 5.2, 0.15), TA.P(F, u, 5.255, 0.3)], 0.006, col, 5)
	var tilt := Basis() if hv else Basis(Vector3.BACK, 0.22)
	var top := tipp + Vector3.DOWN * 0.08
	k.torus(st, tipp + Vector3.DOWN * 0.025, Vector3.RIGHT, 0.022, 0.004, col, 10, 4)
	var c := top + tilt * Vector3.DOWN * 0.15
	var xf := Transform3D(tilt, c)
	# the dome, the floor tray, the bars
	# (from its closed underside up: Dec 20, it was traced top-down, inside out and open below)
	k.lathe(st, [[0.0, 0.03, col], [0.115, 0.03, null, true], [0.115, 0.04], [0.1, 0.08], [0.05, 0.13], [0.0, 0.15]], 12, c, Callable(), tilt)
	k.lathe(st, [[0.12, -0.16, col], [0.12, -0.12, null, true], [0.0, -0.12]], 12, c, Callable(), tilt)
	k.lathe(st, [[0.0, -0.16, col], [0.12, -0.16]], 12, c, Callable(), tilt)
	var bars := 12
	for i in bars:
		var a := TAU * i / bars
		if not hv and i == 2:
			continue   # (the door: open, swung out)
		k.bar(st, xf * Vector3(cos(a) * 0.112, -0.12, sin(a) * 0.112), xf * Vector3(cos(a) * 0.112, 0.035, sin(a) * 0.112), 0.003, col, 4, false)
	k.torus(st, xf * Vector3(0, -0.03, 0), tilt * Vector3.UP, 0.112, 0.004, col, 16, 4)
	if hv:
		k.bar(st, xf * Vector3(-0.09, -0.02, 0), xf * Vector3(0.09, -0.02, 0), 0.004, col, 4)
		var b := xf * Vector3(0.0, 0.015, 0)
		k.blob(st, b, Vector3(0.035, 0.024, 0.022), col, 4, 8)
		k.blob(st, b + Vector3(0.03, 0.02, 0), Vector3.ONE * 0.016, col, 4, 8)
		k.cbox(st, b + Vector3(-0.045, -0.006, 0), Vector3(0.035, 0.004, 0.02), 0.001, col, Basis(Vector3.BACK, 0.4))
	else:
		var a := TAU * 2.0 / bars
		var hinge := xf * Vector3(cos(a) * 0.112, -0.12, sin(a) * 0.112)
		var out := (xf.basis * Vector3(cos(a), 0, sin(a))).normalized()
		var side := out.cross(Vector3.UP).normalized()
		for j in 3:
			var o := hinge + side * (j - 1) * 0.025
			k.bar(st, o, o + out * 0.1 + Vector3.DOWN * 0.08, 0.003, col, 4, false)


# A washing line across the roof between two iron T-posts: heaven white linen, a blue-striped sheet, pillowcases;
# hell the line snapped, one post bent over, black rags on what is left, a burnt sheet draped over the front parapet.
static func _laundry(k, hv: bool, rng: RandomNumberGenerator) -> void:
	var ir: SurfaceTool = k.st("iron")
	var col := Color(0.24, 0.27, 0.32) if hv else RUST
	var z := -0.15
	var y := DECK + 1.65
	for sx: float in [-1.0, 1.0]:
		var b := Vector3(sx * 2.2, DECK, z)
		if not hv and sx > 0.0:
			k.tube(ir, [b, b + Vector3.UP * 0.6, b + Vector3(-0.35, 1.1, 0.1), b + Vector3(-0.8, 1.25, 0.15)], 0.022, col, 6)
			continue
		k.lathe(ir, [[0.0, 0.0, col], [0.07, 0.0], [0.07, 0.04], [0.025, 0.06], [0.0, 0.06]], 10, b)
		k.bar(ir, b, b + Vector3.UP * (y - DECK + 0.05), 0.022, col, 8)
		k.bar(ir, b + Vector3(0, y - DECK + 0.05, -0.25), b + Vector3(0, y - DECK + 0.05, 0.25), 0.016, col, 6)
	var line := Color(0.85, 0.84, 0.8) if hv else Color(0.3, 0.28, 0.25)
	var p: SurfaceTool = k.st("paint")
	if hv:
		var pts := []
		for i in 11:
			var t := float(i) / 10.0
			pts.append(Vector3(lerpf(-2.2, 2.2, t), y + 0.04 - 0.14 * sin(PI * t), z + 0.0))
		k.tube(p, pts, 0.005, line, 4, false)
		# sheets: each three billowing strips hung from the line, a peg at each end
		var items := [[-1.55, 0.85, 0.95, WHITE], [-0.45, 0.85, 0.95, Color(0.93, 0.95, 1.0)], [0.55, 0.5, 0.4, WHITE], [1.25, 0.5, 0.4, Color(0.98, 0.96, 0.88)]]
		for it: Array in items:
			var u0: float = it[0]
			var w: float = it[1]
			var h: float = it[2]
			var c: Color = it[3]
			var n := 3
			for j in n:
				var ua := u0 + w * j / n
				var ub := u0 + w * (j + 1) / n
				var um := (ua + ub) * 0.5
				var ty := y + 0.04 - 0.14 * sin(PI * (um + 2.2) / 4.4)
				var dz := 0.03 * sin(j * 2.1 + u0 * 3.0)
				var strip := c if not (it == items[1] and j == 1) else Color(0.55, 0.72, 0.92)
				k.cbox(p, Vector3(um, ty - h * 0.5, z + dz), Vector3(ub - ua + 0.004, h, 0.006), 0.002, strip, Basis(Vector3.RIGHT, 0.04 * sin(j + u0)))
			for e: float in [u0 + 0.03, u0 + w - 0.03]:
				var ty := y + 0.04 - 0.14 * sin(PI * (e + 2.2) / 4.4)
				k.cbox(p, Vector3(e, ty + 0.01, z), Vector3(0.012, 0.05, 0.02), 0.002, Color(0.85, 0.75, 0.55))
	else:
		# the line snapped: from the standing post down to the deck, a few rags still pegged on
		var pts := [Vector3(-2.2, y + 0.04, z), Vector3(-1.4, y - 0.5, z + 0.05), Vector3(-0.7, DECK + 0.25, z + 0.1), Vector3(-0.2, DECK + 0.02, z + 0.2)]
		k.tube(p, pts, 0.005, line, 4, false)
		for i in 3:
			var at: Vector3 = (pts[0] as Vector3).lerp(pts[1], 0.25 + i * 0.3)
			TA.rag(k, at, Vector3(0.05, 0, 0.04), rng.randf_range(0.25, 0.5), rng.randf_range(0.1, 0.22), TA._rag_col(rng), rng, Vector3(0.6, -0.4, 0).normalized())
		# a burnt sheet draped over the front parapet
		_drape(k, [Vector3(0.6, TOP + 0.02, ZF - 0.5), Vector3(0.6, TOP + 0.02, ZF + 0.2), Vector3(0.62, TOP - 0.03, ZF + 0.26),
				Vector3(0.64, TOP - 0.6, ZF + 0.262), Vector3(0.62, TOP - 1.15, ZF + 0.24), Vector3(0.66, TOP - 1.5, ZF + 0.25)], 0.75, Color(0.34, 0.31, 0.27), rng)


# A sheet laid along a path (pts, its middle line), w wide across x, in four strips of thin board; it chars and
# tears toward its foot.
static func _drape(k, pts: Array, w: float, col: Color, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var t := float(i) / (pts.size() - 1)
		var dn := (b - a).normalized()
		var ax := Vector3.RIGHT
		var bz := ax.cross(dn).normalized()
		ax = dn.cross(bz).normalized()
		var ww := w * (1.0 - 0.35 * t * t)
		var c := col.lerp(CHAR, clampf(t * 1.1 + rng.randf_range(-0.1, 0.1), 0.0, 0.9))
		k.cbox(p, (a + b) * 0.5, Vector3(ww, a.distance_to(b) + 0.012, 0.006), 0.002, c, Basis(ax, dn, bz))


# A bird bath in the yard (heaven white stone; hell cracked, its bowl black with tar).
static func _bath(k, at: Vector3, hv: bool) -> void:
	var p: SurfaceTool = k.st("paint")
	var c := Color(0.94, 0.93, 0.9) if hv else Color(0.28, 0.25, 0.24)
	k.lathe(p, [[0.0, 0.0, c], [0.18, 0.0], [0.18, 0.05, null, true], [0.08, 0.1], [0.06, 0.5], [0.09, 0.62], [0.26, 0.68, null, true],
			[0.28, 0.74], [0.25, 0.75], [0.0, 0.72, Color(0.62, 0.78, 0.9) if hv else Color(0.03, 0.025, 0.02)]], 16, at)


# ---------------------------------------------------------------- hell

static func _hell(k, look: int, rng: RandomNumberGenerator) -> void:
	var F := TA.front(ZF)
	var p: SurfaceTool = k.st("paint")
	# the front door nailed up, chained and padlocked, a horned skull over it; the dim hall through the gaps
	TA.pane(k, F, DA, 0.142, DC, DHEAD, -0.29, 2, true)
	TA.boards(k, F, -2.49, -1.11, [0.45, 0.86, 1.3, 1.72, 2.12], 0.03, rng, -1)
	_padlock_chain(k, F)
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	CC._skull(k.st("bone"), TA.P(F, -1.8, 2.84, 0.002), Vector3(0, 0.25, 1).normalized(), 0.7, BONE, 0)   # (looking a little up: its chin tucked in, a tooth root showed from below)
	TA.wall_lantern(k, F, -2.6, 1.95, 0.0, false, true, 0.18)
	# the ground floor boarded
	for x: float in ROWS[0]:
		TA.boards(k, F, x - 0.55, x + 0.55, [1.12, 1.42, 1.72, 1.98], 0.012, rng, -1)
	# a box fallen and smashed on the pavement under the left window; the first floor's boxes dead or hanging
	_smashed_box(k, F, 0.1, rng)
	TA.window_box(k, F, -1.8, 3.836, 1.0, Color(0.2, 0.14, 0.11), false, rng)
	TA.hanging_box(k, F, 1.8, 3.836, 1.0, rng)
	TA.window_box(k, F, -1.8, 6.986, 1.0, Color(0.2, 0.14, 0.11), false, rng)
	_birdcage(k, F, false)
	# the top floor's fire: knotted sheets out of the right window, a charred curtain out of the middle one
	_rope(k, F)
	TA.rag(k, TA.P(F, -0.05, 7.262, 0.092), Vector3(0, 0, 0.1), 0.27, 0.32, Color(0.12, 0.08, 0.07), rng, Vector3.RIGHT)
	TA.rag(k, TA.P(F, 0.14, 7.262, 0.1), Vector3(0.05, 0, 0.12), 0.22, 0.2, Color(0.2, 0.06, 0.05), rng, Vector3.RIGHT)
	_laundry(k, false, rng)
	TA.roof_hole(k, Vector3(0.95, DECK, 1.35), 1.0, 0.9, rng)
	for e: Array in [[-2.0, 0.6], [-0.6, 2.2], [1.9, -0.4]]:
		TA.bird(k, Vector3(e[0], TOP, ZF - 0.02), Vector3(cos(e[1]), 0, sin(e[1])), false)
	# webs in the top windows' reveals
	CW.web(k, TA.P(F, -1.8 - 0.375, 8.54 - 0.006, -0.04), Vector3.RIGHT, Vector3.DOWN, 0.22, 0.18)
	CW.web(k, TA.P(F, 1.8 + 0.375, 5.39 - 0.006, -0.04), Vector3.LEFT, Vector3.DOWN, 0.18, 0.15)
	# dead brambles up the left side; the back: a scorched mattress, the fallen downpipe, a dead heap
	TA.climber(k, TA.left(XW), 1.4, 0.7, 5.4, false, rng)
	var Bk := TA.back(ZB)
	_mattress(k, Bk, 0.35, rng)
	k.tube(k.st("iron"), [TA.P(Bk, 2.0, 0.045, 0.6), TA.P(Bk, 0.9, 0.045, 1.2)], 0.045, Color(0.1, 0.09, 0.09), 10)
	k.cbox(k.st("iron"), TA.P(Bk, 2.12, 0.1, 0.55), Vector3(0.26, 0.2, 0.18), 0.01, Color(0.1, 0.09, 0.09), TA.B(Bk) * Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, 0.4))
	TA.boards(k, Bk, -2.25, -0.95, [0.6, 1.05, 1.5, 1.92], 0.03, rng, -1)
	CW.web(k, TA.P(Bk, -1.1 - 0.005, 2.2 - 0.006, -0.06), Vector3.RIGHT, Vector3.DOWN, 0.2, 0.16)
	var spots := []
	for i in 12:
		spots.append(TA.P(F, rng.randf_range(-0.9, 2.6), 0.0, rng.randf_range(0.12, 0.45)))
	for i in 16:
		var sx := -1.0 if i % 2 == 0 else 1.0
		spots.append(Vector3(sx * rng.randf_range(2.78, 3.0), 0.0, rng.randf_range(-2.5, 2.5)))
	for i in 8:
		spots.append(TA.P(Bk, rng.randf_range(-2.6, -0.4), 0.0, rng.randf_range(0.25, 0.5)))
	TA.rubble(k, spots, look, rng)
	for c: Vector3 in [Vector3(-2.95, 0.07, 1.6), Vector3(2.9, 0.07, -1.1)]:
		k.cbox(p, c, Vector3(0.46, 0.14, 0.26), 0.01, [Color(0.3, 0.27, 0.26), Color(0.25, 0.14, 0.12)][look], Basis(Vector3.UP, rng.randf_range(0, TAU)) * Basis(Vector3.RIGHT, 0.12))


static func _padlock_chain(k, F: Dictionary) -> void:
	var ir: SurfaceTool = k.st("iron")
	for u: float in [-2.42, -1.18]:
		k.cbox(ir, TA.P(F, u, 1.1, 0.063), Vector3(0.05, 0.1, 0.012), 0.003, RUST, TA.B(F))
	var pts := []
	for i in 9:
		var t := float(i) / 8.0
		pts.append(TA.P(F, lerpf(-2.42, -1.18, t), 1.1 - 0.16 * sin(PI * t), 0.085))
	TA.chain(k, pts)
	var lk := TA.P(F, -1.8, 0.86, 0.1)
	k.cbox(ir, lk, Vector3(0.08, 0.09, 0.035), 0.008, Color(0.22, 0.14, 0.08), TA.B(F))
	k.torus(ir, lk + Vector3.UP * 0.06, Vector3.BACK, 0.028, 0.007, RUST, 10, 4)


# The knotted sheets: out of the top floor's right window, over its sill and the band, down past the floor below.
static func _rope(k, F: Dictionary) -> void:
	var p: SurfaceTool = k.st("paint")
	var col := Color(0.42, 0.39, 0.35)
	var pts := [TA.P(F, 2.0, 7.33, -0.03), TA.P(F, 2.05, 7.3, 0.1), TA.P(F, 2.12, 7.08, 0.15), TA.P(F, 2.2, 6.995, 0.262),
			TA.P(F, 2.25, 6.7, 0.275), TA.P(F, 2.3, 6.1, 0.2), TA.P(F, 2.34, 5.3, 0.16), TA.P(F, 2.37, 4.55, 0.15)]
	k.tube(p, pts, 0.028, col, 7)
	for i in range(2, pts.size() - 1):
		k.blob(p, (pts[i] as Vector3).lerp(pts[i + 1], 0.5), Vector3(0.05, 0.06, 0.05), col.darkened(0.15), 4, 8, 0.3)
	# its frayed tail
	var e: Vector3 = pts[pts.size() - 1]
	for j in 3:
		k.tube(p, [e, e + Vector3((j - 1) * 0.04, -0.22, 0.02)], 0.012, col.darkened(0.25), 4)


static func _smashed_box(k, F: Dictionary, u: float, rng: RandomNumberGenerator) -> void:
	var wd: SurfaceTool = k.st("own_wood")
	var c := Color(0.2, 0.15, 0.12, 0.55)
	k.board(wd, TA.P(F, u - 0.2, 0.06, 0.5), Vector3(0.7, 0.112, 0.02), c, TA.B(F) * Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, -0.3), 0.004)
	k.board(wd, TA.P(F, u + 0.35, 0.012, 0.62), Vector3(0.45, 0.02, 0.2), c, TA.B(F) * Basis(Vector3.UP, -0.5), 0.004)
	k.board(wd, TA.P(F, u - 0.55, 0.06, 0.4), Vector3(0.02, 0.112, 0.2), c, TA.B(F) * Basis(Vector3.UP, 0.9) * Basis(Vector3.BACK, 0.2), 0.004)
	k.blob(k.st("soil"), TA.P(F, u, 0.02, 0.42), Vector3(0.38, 0.04, 0.2), SOIL, 4, 10, 0.4)
	for i in 7:
		var b := TA.P(F, u + rng.randf_range(-0.4, 0.4), 0.03, rng.randf_range(0.3, 0.55))
		var tip := b + Vector3(rng.randf_range(-0.25, 0.25), 0.06, rng.randf_range(0.0, 0.25))
		TA.flower(k, b, tip, "dead", rng)


static func _mattress(k, Bk: Dictionary, u: float, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var bas := TA.B(Bk) * Basis(Vector3.RIGHT, -0.22)
	var c := TA.P(Bk, u, 0.95, 0.3)
	for i in 6:
		var y := -0.8 + i * 0.32
		var col := Color(0.42, 0.4, 0.36).lerp(CHAR, 0.3 + 0.12 * i + rng.randf_range(0.0, 0.2))
		k.cbox(p, c + bas * Vector3(0, y, 0), Vector3(0.95, 0.31, 0.14), 0.03, col, bas)
	k.blob(p, c + bas * Vector3(0.2, 0.6, 0.075), Vector3(0.22, 0.18, 0.02), CHAR, 4, 10, 0.4)


# ---------------------------------------------------------------- adjust

const PAL := [
	[Color(0.7, 0.29, 0.22), 1.0, [Color(0.9, 0.75, 0.68), Color(0.92, 0.8, 0.58), Color(0.32, 0.1, 0.08), Color(0.23, 0.19, 0.18)]],
]


static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var ops := [[0, -1.8, 0.54, 2.31, 0.14, 0.8], [0, 0.0, 0.38, 2.24, 0.94, 0.6], [0, 1.8, 0.38, 2.24, 0.94, 0.6],
		[0, -1.8, 0.38, 5.39, 4.09, 0.7], [0, 0.0, 0.38, 5.39, 4.09, 0.6], [0, 1.8, 0.38, 5.39, 4.09, 0.8],
		[0, -1.8, 0.38, 8.54, 7.24, 1.7], [0, 0.0, 0.38, 8.54, 7.24, 1.8], [0, 1.8, 0.38, 8.54, 7.24, 1.6],
		[1, -1.6, 0.5, 2.2, 0.0, 0.6]]
	var cracks := [[3, -1.6, 9.6, -0.5, 5.6, 0.013], [3, -0.5, 5.6, -0.8, 3.9, 0.008], [3, -1.0, 7.6, -2.0, 6.7, 0.005],
		[0, 0.9, 3.35, 0.75, 2.45, 0.008], [2, 1.5, 0.2, 0.5, 3.1, 0.01], [1, 0.4, 9.8, -0.5, 6.3, 0.009]]
	TA.retheme(root, hv, look, "C", PAL, ops, cracks, TOP, "town_c")


static func material(bucket: String) -> Material:
	return TA.shared_material(bucket)
