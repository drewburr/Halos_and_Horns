# Heavenly / Hellish Home B (base medieval/building_home_B_blue: refined_village_a.gd `_home_b`, a jettied house on a
# stone undercroft, steps up to a landing at the door, the upper storey standing out over the street on its joists, a
# slate roof with the ridge along x (gables at the sides), a gabled dormer on the front slope, a stack at the back).
# Third pass (note #25, Dec 18), rebuilt from an empty file. Not Home A's cottage: a family's town house, two fates:
#   heaven: a house that is lived in and looked after by a household that grows things. An old white wisteria climbs
#     the front corner and is trained along the jetty's bressumer, its pale racemes hanging over the street; lavender
#     at the foot of the undercroft; painted shutters folded back on the ground-floor windows, brass hay-rack baskets of
#     white flowers and trailing ivy under the upper ones; a white-painted handrail with a brass rail up the steps,
#     white geraniums in pots on each step, a white cat asleep on the landing by a saucer of milk; a brass lantern
#     glowing softly from the bressumer; a canary in a gilt cage on the right-hand corner; a painted sundial with a
#     gilt gnomon on the blind left wall; a tidy log store against the back with a chopping block; doves on the ridge, a
#     small gilt finial on the dormer.
#   hell: the same house gone to ruin and something kept in its cellar. The jetty has dropped and is propped on two
#     raw timber props on wedges; the wisteria is dead, its vine torn off the bressumer and hanging, black seed pods;
#     the door is boarded with a notice nailed on it; windows boarded, a shutter hanging off one hinge and its pair in
#     the grass, a rag hanging out of a broken upper window, a rusted basket hanging by one end; the handrail snapped
#     and lying down the steps, pots broken; bats hanging under the jetty, cobwebs; ember eyes and clawed fingers at the
#     cellar grating, a chain run in through its bars; a sickly lantern hanging askew; a gibbet cage with a skull where
#     the canary was, a raven on it; the sundial split and its gnomon bent; the log store fallen in and charred, a
#     broken ladder against the back, the back gutter hanging; slipped slates, a burnt hole in the back slope, slates
#     and rubble at the foot, a raven on the stack.
# Everything is placed in the builder's own (raw) coordinates (measured off _home_b) and mapped onto the fitted model
# by F(). Anything that rests on a face stands 5 mm or more off it; boards that cross lie in their own layers.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const GOLD := Color(0.96, 0.8, 0.42)

# the builder's numbers (raw space)
const TF := 0.06           # the frame's timbers stand this proud of the plaster
const ZUC := 1.51          # the undercroft's front face
const ZBR := 1.92          # the jetty's bressumer: its face, underside, top
const YBR0 := 3.2
const YBR1 := 3.46
const YJ := 3.165          # the joists' undersides (they run z 1.40 .. 1.82)
const JOISTS := [-2.1, -1.68, -1.26, -0.84, -0.42, 0.0, 0.42, 0.84, 1.26, 1.68, 2.1]
const ZC := -0.36          # the ridge (z), the slopes' half span (to the eave), the eave's and ridge's tops
const HALF := 2.41
const YE := 5.208
const RS := 0.6762         # sin and cos of the pitch (42.5 degrees)
const RC := 0.7367
const RIDGE_Y := 7.488     # the top of the ridge tiles
const XT := 2.31           # the side walls' timber faces (x mirrored)
const ZTB := -2.61         # the back wall's timber face
# windows: [bottom middle on the plaster face, along (left to right seen from outside), out, width, height]
const WINS := {
	"gf": [Vector3(-1.25, 1.95, 1.45), Vector3.RIGHT, Vector3.BACK, 0.9, 0.85],
	"gr": [Vector3(2.25, 2.0, -0.35), Vector3.FORWARD, Vector3.RIGHT, 0.8, 0.8],
	"gl": [Vector3(-2.25, 2.0, -0.65), Vector3.BACK, Vector3.LEFT, 0.8, 0.8],
	"uf1": [Vector3(-1.3, 4.06, 1.83), Vector3.RIGHT, Vector3.BACK, 0.9, 0.9],
	"uf2": [Vector3(1.3, 4.06, 1.83), Vector3.RIGHT, Vector3.BACK, 0.9, 0.9],
	"ur": [Vector3(2.25, 4.11, -0.36), Vector3.FORWARD, Vector3.RIGHT, 0.7, 0.8],
	"ub": [Vector3(0.0, 4.11, -2.55), Vector3.LEFT, Vector3.FORWARD, 0.8, 0.8],
	"dm": [Vector3(-0.25, 5.58, 1.83), Vector3.RIGHT, Vector3.BACK, 0.7, 0.63],
}
const RAIL_X := 1.34       # the handrail's line up the steps' open side


# The fitted model: _fit scales the raw build by (1.0038, 1, 1) and leaves it in place (measured).
static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * 1.003824, p.y, p.z)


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
		_:
			m = RM._paint(Color.WHITE, 0.8, 0.0)
	_own[bucket] = m
	return m


static func _colors(hv: bool, look: int) -> Dictionary:
	if hv:
		return {
			"paint": [Color(0.46, 0.64, 0.52), Color(0.8, 0.56, 0.56)][look],
			"white": Color(0.96, 0.96, 0.94),
			"petal": Color(0.99, 0.98, 0.95),
			"cream": Color(0.98, 0.9, 0.62),
			"leaf": Color(0.25, 0.48, 0.21),
			"leaf2": Color(0.36, 0.58, 0.27),
			"ivy": Color(0.18, 0.38, 0.17),
			"moss": Color(0.33, 0.42, 0.2),
			"soil": Color(0.3, 0.21, 0.14),
			"bark": Color(0.4, 0.33, 0.27),
			"wist": [Color(0.84, 0.8, 0.97), Color(0.86, 0.75, 0.95)][look],
			"lav": Color(0.55, 0.45, 0.8),
			"sage": Color(0.48, 0.58, 0.45),
			"clay": Color(0.74, 0.44, 0.3),
			"sky": [Color(0.52, 0.7, 0.9), Color(0.36, 0.5, 0.78)][look],
			"log": Color(0.46, 0.34, 0.24),
			"end": Color(0.86, 0.72, 0.52),
			"metal": GOLD,
		}
	return {
		"board": [Color(0.34, 0.29, 0.24), Color(0.38, 0.32, 0.27)][look],
		"raw": Color(0.5, 0.42, 0.33),
		"rust": Color(0.3, 0.15, 0.08),
		"dead": Color(0.2, 0.14, 0.09),
		"dead2": Color(0.3, 0.2, 0.12),
		"bark": Color(0.17, 0.14, 0.13),
		"pod": Color(0.24, 0.18, 0.12),
		"bone": Color(0.72, 0.65, 0.5),
		"bird": Color(0.06, 0.06, 0.075),
		"web": Color(0.8, 0.79, 0.76),
		"slate": [Color(0.25, 0.21, 0.2), Color(0.42, 0.12, 0.09)][look],
		"stone": [Color(0.33, 0.28, 0.27, 0.2), Color(0.52, 0.2, 0.15, 0.2)][look],
		"char": Color(0.07, 0.055, 0.05),
		"clay": Color(0.42, 0.24, 0.17),
		"skin": Color(0.3, 0.17, 0.15),
		"rag": Color(0.42, 0.37, 0.3),
		"paper": Color(0.6, 0.52, 0.38),
		"sky": Color(0.2, 0.19, 0.2),
		"metal": Color(0.3, 0.15, 0.08),
	}


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3518 + (0 if hv else 50) + look * 7
	var C := _colors(hv, look)
	if hv:
		_heaven(k, C, rng)
	else:
		_hell(k, C, rng)


# ================================================================ frames and small parts

# A window's frame: local x along the wall (0 = the window's middle), y = the world's height, z out of the timber faces.
static func _wf(key: String) -> Transform3D:
	var w: Array = WINS[key]
	var c: Vector3 = w[0]
	var n: Vector3 = w[2]
	return Transform3D(Basis(w[1], Vector3.UP, n), Vector3(c.x, 0.0, c.z) + n * TF)


# T turned in its own plane by ang about the local point piv (a shutter hanging off one hinge, a basket off one hook).
static func _turn(T: Transform3D, ang: float, piv: Vector2) -> Transform3D:
	return T * Transform3D(Basis(Vector3.BACK, ang), Vector3(piv.x, piv.y, 0)) * Transform3D(Basis(), Vector3(-piv.x, -piv.y, 0))


static func _lb(k, st: SurfaceTool, T: Transform3D, c: Vector3, sz: Vector3, col: Color, grain := false, ch := 0.004) -> void:
	if grain:
		k.board(st, F(T * c), sz, col, T.basis, ch)
	else:
		k.cbox(st, F(T * c), sz, ch, col, T.basis)


static func _box(k, st: SurfaceTool, c: Vector3, sz: Vector3, col: Color, bas := Basis(), ch := 0.004, grain := false) -> void:
	if grain:
		k.board(st, F(c), sz, col, bas, ch)
	else:
		k.cbox(st, F(c), sz, ch, col, bas)


static func _bar(k, st: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color, n := 8) -> void:
	k.bar(st, F(a), F(b), r, col, n)


static func _tube(k, st: SurfaceTool, pts: Array, r: float, col: Color, n := 6) -> void:
	k.tube(st, pts.map(func(p: Vector3) -> Vector3: return F(p)), r, col, n)


static func _nail(k, st: SurfaceTool, at: Vector3, out: Vector3, col: Color) -> void:
	var x := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized()
	k.lathe(st, [[0.0, -0.002, col], [0.008, -0.002], [0.008, 0.002], [0.0, 0.004]], 6, F(at), Callable(), Basis(x, out, x.cross(out)))


# A Basis whose y is `ax` (for a lathe turned round ax).
static func _axis(ax: Vector3) -> Basis:
	ax = ax.normalized()
	var x := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, ax, x.cross(ax))


# A leaf: a pointed blade from root along dir, folded a little along its rib, drawn both sides. nrm: its face.
static func _leaf(k, st: SurfaceTool, root: Vector3, dir: Vector3, nrm: Vector3, len: float, wid: float, col: Color) -> void:
	dir = dir.normalized()
	var w := nrm.cross(dir).normalized()
	nrm = dir.cross(w).normalized() * signf(dir.cross(w).dot(nrm))
	var tip := root + dir * len
	var a := root + dir * len * 0.38 + w * wid * 0.5 - nrm * wid * 0.12
	var b := root + dir * len * 0.38 - w * wid * 0.5 - nrm * wid * 0.12
	var o := nrm * 0.0012
	k.tri(st, F(root), F(a), F(tip), col, nrm)
	k.tri(st, F(root), F(tip), F(b), col, nrm)
	k.tri(st, F(root - o), F(a - o), F(tip - o), col.darkened(0.15), -nrm)
	k.tri(st, F(root - o), F(tip - o), F(b - o), col.darkened(0.15), -nrm)


# A flat slab: the polygon pts (local x, y) of frame T, from z 0 to z th (fanned from its middle: star-shaped only).
static func _slab(k, st: SurfaceTool, T: Transform3D, pts: Array, th: float, col: Color, side_col := Color(-1, 0, 0)) -> void:
	var m := Vector2.ZERO
	for p: Vector2 in pts:
		m += p
	m /= pts.size()
	var sc := col.darkened(0.25) if side_col.r < 0.0 else side_col
	var n := pts.size()
	var nz := T.basis.z.normalized()
	k.grp(st)
	for i in n:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		k.tri(st, F(T * Vector3(m.x, m.y, th)), F(T * Vector3(a.x, a.y, th)), F(T * Vector3(b.x, b.y, th)), col, nz)
		k.tri(st, F(T * Vector3(m.x, m.y, 0)), F(T * Vector3(b.x, b.y, 0)), F(T * Vector3(a.x, a.y, 0)), sc, -nz)
	k.grp(st)
	for i in n:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		var e := b - a
		var o := T.basis * Vector3(e.y, -e.x, 0)
		if o.dot(T.basis * Vector3(a.x - m.x, a.y - m.y, 0)) < 0.0:
			o = -o
		k.quad(st, F(T * Vector3(a.x, a.y, 0)), F(T * Vector3(b.x, b.y, 0)), F(T * Vector3(b.x, b.y, th)), F(T * Vector3(a.x, a.y, th)), sc, o)


# The top of the step (or landing) under z.
static func _step_y(z: float) -> float:
	if z > 2.846:
		return 0.3
	if z > 2.396:
		return 0.6
	if z > 1.946:
		return 0.9
	return 1.2


# ================================================================ heaven

static func _heaven(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	for key: String in ["gf", "gr", "gl"]:
		for side: float in [-1.0, 1.0]:
			_shutter(k, key, side, C, true)
	for key: String in ["uf1", "uf2", "ur"]:
		var T := _basket(k, key, C, true)
		_basket_planting(k, key, T, C, rng)
	_wisteria(k, C, rng, true)
	for x: float in [-1.92, -0.9, -0.42]:
		_lavender(k, Vector3(x, 0.0, 1.69), C, rng, true)
	_rail_holy(k, C)
	for z: float in [3.07, 2.17]:
		_geranium(k, Vector3(0.32, _step_y(z), z), C, rng)
	_cat(k, C)
	_lantern_set(k, C, true)
	_cage_bracket(k, C, true)
	_birdcage(k, C)
	_sundial(k, C, true, rng)
	_log_store(k, C, rng)
	_chopping_block(k, C)
	_breast_rose(k, C, rng)
	var ps: SurfaceTool = k.st("paint")
	_bird(k, Vector3(-1.75, RIDGE_Y, ZC), Vector3(0.7, 0, 0.7), 1.0, C["white"], Color(0.86, 0.6, 0.56), Color(0.08, 0.06, 0.06), ps, ps, Color(0.86, 0.6, 0.56))
	_bird(k, Vector3(1.9, RIDGE_Y, ZC), Vector3(0.2, 0, -1.0), 1.0, C["white"], Color(0.86, 0.6, 0.56), Color(0.08, 0.06, 0.06), ps, ps, Color(0.86, 0.6, 0.56))
	_dormer_finial(k)
	_door_bunch(k, C, rng)


# A bunch of lavender hung head-down on the door, tied with a ribbon.
static func _door_bunch(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var tie := Vector3(0.8, 2.72, 1.42)
	_nail(k, k.st("gilt"), Vector3(0.8, 2.8, 1.405), Vector3.BACK, GOLD)
	_bar(k, st, Vector3(0.8, 2.795, 1.41), tie + Vector3(0, 0.02, 0), 0.003, Color(0.86, 0.9, 0.98), 3)
	for i in 12:
		var a := TAU * i / 12.0
		var spread := rng.randf_range(0.03, 0.08)
		var top := tie + Vector3(cos(a) * 0.012, 0.05 + rng.randf_range(0.0, 0.03), sin(a) * 0.006)
		var tip := tie + Vector3(cos(a) * spread, -rng.randf_range(0.24, 0.32), 0.012 + absf(sin(a)) * 0.02)
		_bar(k, st, top, tip, 0.0028, C["leaf2"].darkened(0.1), 3)
		var d := (tip - top).normalized()
		k.blob(st, F(tip - d * 0.035), Vector3(0.011, 0.04, 0.011), C["lav"].darkened(rng.randf_range(0.0, 0.2)), 3, 5)
	k.torus(st, F(tie), Vector3.UP, 0.02, 0.007, Color(0.6, 0.76, 0.95), 10, 4)
	for sg: float in [-1.0, 1.0]:
		k.blob(st, F(tie + Vector3(sg * 0.035, 0.0, 0.02)), Vector3(0.032, 0.02, 0.008), Color(0.6, 0.76, 0.95), 4, 8)
		_bar(k, st, tie + Vector3(0, 0, 0.02), tie + Vector3(sg * 0.03, -0.09, 0.024), 0.007, Color(0.6, 0.76, 0.95), 4)


# A shutter folded back flat on the wall beside a window (side -1 its left, +1 its right, seen from outside): three
# boards on two battens, strap hinges on pintles in the post. ang/piv: turned in the wall's plane (hell: off a hinge).
static func _shutter(k, key: String, side: float, C: Dictionary, hv: bool, ang := 0.0, piv := Vector2.ZERO) -> void:
	var W: Array = WINS[key]
	var w: float = float(W[3]) * 0.5
	var h: float = W[4]
	var y0: float = (W[0] as Vector3).y
	var x0: float = side * (float(W[3]) * 0.5 + 0.006)
	var T := _turn(_wf(key), ang, piv)
	var st: SurfaceTool = k.st("paint") if hv else k.st("own_oak_hell")
	var col: Color = C["paint"] if hv else C["board"]
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var bw := (w - 0.008) / 3.0
	for i in 3:
		var hh := h - (0.0 if hv else 0.05 * (i % 2))
		_lb(k, st, T, Vector3(x0 + side * (bw * 0.5 + i * (bw + 0.004)), y0 + hh * 0.5, 0.016), Vector3(bw, hh, 0.022), col.darkened(0.04 * (i % 2)), true)
	for yy: float in [y0 + 0.13, y0 + h - 0.13]:
		_lb(k, st, T, Vector3(x0 + side * w * 0.5, yy, 0.034), Vector3(w - 0.04, 0.07, 0.018), col.darkened(0.07), true)
		_lb(k, ms, T, Vector3(x0 + side * w * 0.33, yy, 0.0445), Vector3(w * 0.6, 0.03, 0.005), C["metal"], false, 0.0015)
		k.bar(ms, F(T * Vector3(x0 - side * 0.012, yy - 0.035, 0.02)), F(T * Vector3(x0 - side * 0.012, yy + 0.035, 0.02)), 0.009, C["metal"], 8)
	if hv:
		# a little heart cut through the middle board: drawn as a dark inlay on it
		var hc := Vector3(x0 + side * (bw * 1.5 + 0.004), y0 + h * 0.5, 0.0275)
		k.blob(st, F(T * (hc + Vector3(-0.011, 0.008, 0))), Vector3(0.014, 0.014, 0.002), col.darkened(0.45), 4, 8)
		k.blob(st, F(T * (hc + Vector3(0.011, 0.008, 0))), Vector3(0.014, 0.014, 0.002), col.darkened(0.45), 4, 8)
		_lb(k, st, T, hc + Vector3(0, -0.006, 0), Vector3(0.022, 0.022, 0.003), col.darkened(0.45), false, 0.001)


# A hay-rack basket under a window's sill rail: a half-round cage of brass (hell: rusted iron) ribs, lined with moss,
# hooked onto the wall. Returns its frame.
static func _basket(k, key: String, C: Dictionary, hv: bool, ang := 0.0, piv := Vector2.ZERO) -> Transform3D:
	var W: Array = WINS[key]
	var L: float = float(W[3]) - 0.06
	var y0: float = (W[0] as Vector3).y
	var T := _turn(_wf(key), ang, piv)
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var mc: Color = C["metal"]
	var ay := y0 - 0.15
	var R := 0.15
	var zc := R + 0.014
	var arc := func(x: float, r: float) -> Array:
		var pts := []
		for i in 9:
			var a := PI * i / 8.0
			pts.append(T * Vector3(x, ay - r * sin(a), zc + r * cos(a)))
		return pts
	for i in 5:
		var x := lerpf(-L * 0.5, L * 0.5, i / 4.0)
		_tube(k, ms, arc.call(x, R), 0.0055, mc, 5)
	for a: float in [0.0, PI * 0.5, PI]:
		var p := Vector3(0, ay - R * sin(a), zc + R * cos(a))
		k.bar(ms, F(T * (p - Vector3(L * 0.5 + 0.01, 0, 0))), F(T * (p + Vector3(L * 0.5 + 0.01, 0, 0))), 0.007, mc, 6)
	# the hooks over the back rim, into the wall
	for e: float in [-1.0, 1.0]:
		var x := e * L * 0.35
		_tube(k, ms, [T * Vector3(x, ay + 0.03, -0.01), T * Vector3(x, ay + 0.03, zc - R + 0.004), T * Vector3(x, ay - 0.012, zc - R + 0.004)], 0.006, mc, 5)
	if hv:
		# the moss lining (a hair inside the ribs) and its soil
		var lst: SurfaceTool = k.st("paint")
		var r2 := R - 0.008
		for i in 8:
			var a0 := PI * i / 8.0
			var a1 := PI * (i + 1) / 8.0
			var p0 := Vector3(0, ay - r2 * sin(a0), zc + r2 * cos(a0))
			var p1 := Vector3(0, ay - r2 * sin(a1), zc + r2 * cos(a1))
			var hx := Vector3(L * 0.5 - 0.01, 0, 0)
			var out := T.basis * Vector3(0, -sin((a0 + a1) * 0.5), cos((a0 + a1) * 0.5))
			k.quad(lst, F(T * (p0 - hx)), F(T * (p0 + hx)), F(T * (p1 + hx)), F(T * (p1 - hx)), C["moss"].darkened(0.06 * (i % 2)), out)
		for e: float in [-1.0, 1.0]:
			var cc := T * Vector3(e * (L * 0.5 - 0.01), ay, zc)
			for i in 8:
				var a0 := PI * i / 8.0
				var a1 := PI * (i + 1) / 8.0
				k.tri(lst, F(cc), F(T * Vector3(e * (L * 0.5 - 0.01), ay - r2 * sin(a0), zc + r2 * cos(a0))), F(T * Vector3(e * (L * 0.5 - 0.01), ay - r2 * sin(a1), zc + r2 * cos(a1))), C["moss"], T.basis.x * e)
		k.quad(lst, F(T * Vector3(-L * 0.5, ay - 0.02, zc - R + 0.01)), F(T * Vector3(L * 0.5, ay - 0.02, zc - R + 0.01)), F(T * Vector3(L * 0.5, ay - 0.02, zc + R - 0.01)), F(T * Vector3(-L * 0.5, ay - 0.02, zc + R - 0.01)), C["soil"], T.basis.y)
	return T


# Its planting: white star flowers and their leaves on top, ivy trailing over the front.
static func _basket_planting(k, key: String, T: Transform3D, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var W: Array = WINS[key]
	var L: float = float(W[3]) - 0.06
	var y0: float = (W[0] as Vector3).y
	var ay := y0 - 0.15
	var st: SurfaceTool = k.st("paint")
	var out := T.basis.z.normalized()
	var up := T.basis.y.normalized()
	var n := int(L / 0.11)
	for i in n:
		var x := lerpf(-L * 0.42, L * 0.42, float(i) / maxf(n - 1, 1))
		var c := T * Vector3(x + rng.randf_range(-0.02, 0.02), ay + rng.randf_range(0.03, 0.09), rng.randf_range(0.08, 0.24))
		_flower(k, c, (out * 0.5 + up).normalized(), 0.032, C)
		for j in 3:
			var a := rng.randf() * TAU
			var d := (T.basis.x.normalized() * cos(a) + out * sin(a) + up * 0.4).normalized()
			_leaf(k, st, c - up * 0.03, d, up, 0.07, 0.04, C["leaf"] if j % 2 == 0 else C["leaf2"])
	# ivy over the front rim, down the cage
	for i in 4:
		var x := lerpf(-L * 0.36, L * 0.36, i / 3.0) + rng.randf_range(-0.03, 0.03)
		var drop := rng.randf_range(0.18, 0.34)
		var pts := [T * Vector3(x, ay - 0.005, 0.26), T * Vector3(x + 0.02, ay - 0.01, 0.33), T * Vector3(x + 0.03, ay - drop * 0.5, 0.345), T * Vector3(x + 0.01, ay - drop, 0.335)]
		_tube(k, st, pts, 0.003, C["ivy"], 3)
		for j in 5:
			var t := (j + 0.5) / 5.0
			var p: Vector3 = (pts[2] as Vector3).lerp(pts[3], t) if t > 0.5 else (pts[1] as Vector3).lerp(pts[2], t * 2.0)
			var d := (T.basis.x.normalized() * (1.0 if j % 2 == 0 else -1.0) + out * 0.6 - up * 0.4).normalized()
			_leaf(k, st, p, d, out, 0.045, 0.035, C["ivy"].lightened(0.08 * (j % 2)))


# A small white star flower (a petunia seen from above): five petals round a cream heart, facing `face`.
static func _flower(k, c: Vector3, face: Vector3, r: float, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("paint")
	var b := _axis(face)
	for i in 5:
		var a := TAU * i / 5.0
		var d := b * Vector3(cos(a), 0.25, sin(a))
		_leaf(k, st, c, d, face, r, r * 0.9, C["petal"])
	k.blob(st, F(c + face * 0.004), Vector3.ONE * r * 0.28, C["cream"], 3, 6)


# The wisteria: an old twisted trunk up the front-left corner, trained along the bressumer and up the upper storey's
# corner; heaven: leaves and hanging racemes; hell: dead, the bressumer run torn away and hanging, seed pods.
static func _wisteria(k, C: Dictionary, rng: RandomNumberGenerator, hv: bool) -> void:
	var st: SurfaceTool = k.st("paint")
	var bark: Color = C["bark"]
	var trunk := [Vector3(-2.21, -0.02, 1.7), Vector3(-2.19, 0.45, 1.68), Vector3(-2.23, 0.95, 1.66), Vector3(-2.2, 1.35, 1.65),
			Vector3(-2.22, 1.9, 1.645), Vector3(-2.19, 2.5, 1.65), Vector3(-2.22, 2.9, 1.69), Vector3(-2.21, 3.08, 1.86),
			Vector3(-2.18, 3.14, 1.98), Vector3(-2.12, 3.24, 2.0)]
	_tube(k, st, trunk.slice(0, 4), 0.055, bark, 9)
	_tube(k, st, trunk.slice(3, 7), 0.045, bark, 8)
	_tube(k, st, trunk.slice(6), 0.034, bark, 7)
	k.blob(st, F(trunk[0] + Vector3(0, 0.06, 0)), Vector3(0.09, 0.08, 0.07), bark.darkened(0.08), 5, 9, 0.3)
	# a second stem twining round it
	var tw := []
	for i in 40:
		var t := i / 39.0
		var f := t * (trunk.size() - 1)
		var j := mini(int(f), trunk.size() - 2)
		var p: Vector3 = (trunk[j] as Vector3).lerp(trunk[j + 1], f - j)
		var a := t * 15.0
		tw.append(p + Vector3(cos(a) * 0.045, 0, sin(a) * 0.035 + 0.01))
	_tube(k, st, tw.slice(0, 34), 0.016, bark.lightened(0.06), 5)
	# the up-branch on the upper storey's corner
	var upb := [Vector3(-2.12, 3.24, 2.0), Vector3(-2.19, 3.5, 1.99), Vector3(-2.17, 3.95, 1.968), Vector3(-2.2, 4.35, 1.962), Vector3(-2.15, 4.65, 1.958)]
	if hv:
		_tube(k, st, upb, 0.02, bark, 6)
		var run := []
		var x := -2.12
		while x < 0.16:
			run.append(Vector3(x, 3.27 + 0.03 * sin(x * 5.0), 2.0 + 0.008 * sin(x * 7.0)))
			x += 0.16
		run.append(Vector3(0.28, 3.33, 1.99))
		run.append(Vector3(0.36, 3.4, 1.985))
		_tube(k, st, run, 0.022, bark, 6)
		# racemes hanging off the run and the up-branch; compound leaves between them
		for i in 13:
			var rx := lerpf(-2.0, 0.24, i / 12.0) + rng.randf_range(-0.04, 0.04)
			var top := Vector3(rx, 3.255 + 0.03 * sin(rx * 5.0), 2.012 + 0.03 * (i % 2))
			_raceme(k, top, rng.randf_range(0.26, 0.46), Vector3(rng.randf_range(-0.14, 0.14), 0, rng.randf_range(0.02, 0.14)), C, rng)
		for yy: float in [3.62, 3.98, 4.38]:
			_raceme(k, Vector3(-2.16, yy, 1.995), rng.randf_range(0.22, 0.32), Vector3(0.12, 0, 0.2), C, rng)
		for i in 11:
			var rx := lerpf(-2.0, 0.3, (i + 0.5) / 11.0)
			var at := Vector3(rx, 3.27 + 0.03 * sin(rx * 5.0) + 0.015, 2.01)
			var d := Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(0.3, 1.0) * (1.0 if i % 2 == 0 else -0.6), 0.5).normalized()
			_cleaf(k, at, d, C, rng)
		for yy: float in [3.45, 3.9, 4.4, 4.62]:
			_cleaf(k, Vector3(-2.17, yy, 1.98), Vector3(rng.randf_range(0.3, 0.9), rng.randf_range(-0.2, 0.6), 0.45).normalized(), C, rng)
	else:
		# the up-branch snapped off; the run still nailed along the left end, torn away and hanging from there
		_tube(k, st, upb.slice(0, 3), 0.02, bark, 6)
		var run := [Vector3(-2.12, 3.27, 2.0), Vector3(-1.8, 3.24, 2.003), Vector3(-1.45, 3.29, 2.0), Vector3(-1.15, 3.26, 2.006),
				Vector3(-0.92, 3.12, 2.04), Vector3(-0.78, 2.86, 2.06), Vector3(-0.7, 2.55, 2.05), Vector3(-0.74, 2.3, 2.03), Vector3(-0.82, 2.18, 2.0)]
		_tube(k, st, run, 0.021, bark, 6)
		for p: Vector3 in [Vector3(-1.8, 3.24, 2.0), Vector3(-1.45, 3.29, 2.0)]:
			_bar(k, k.st("iron"), p + Vector3(0, 0.0, -0.03), p + Vector3(0, 0.0, -0.075), 0.006, C["metal"], 5)
		for i in 9:
			var t := (i + 0.5) / 9.0
			var f := t * (run.size() - 1)
			var j := mini(int(f), run.size() - 2)
			var p: Vector3 = (run[j] as Vector3).lerp(run[j + 1], f - j)
			_pod(k, p + Vector3(0, -0.02, 0.015), rng.randf_range(0.1, 0.16), Vector3(rng.randf_range(-0.2, 0.2), 0, 0.1), C, rng)
		for i in 3:
			_leaf(k, st, Vector3(-1.9 + 0.35 * i, 3.25, 2.02), Vector3(0.2, -1.0, 0.3), Vector3(0, 0.2, 1), 0.05, 0.025, C["dead2"])


# A raceme of wisteria hanging from top: a tapering cone of florets, pale at the top, greenish at the tip.
static func _raceme(k, top: Vector3, L: float, tilt: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var d := (Vector3.DOWN + tilt).normalized()
	var b := _axis(d)
	var c1: Color = C["wist"]
	var c0: Color = c1.darkened(0.12)
	var c2: Color = c1.lerp(C["leaf2"], 0.5)
	var wave := func(a: float) -> float: return sin(a * 4.0 + top.x * 9.0)
	var prof := [[0.008, 0.0, c0]]
	var n := int(L / 0.04)
	for i in range(1, n + 1):
		var t := float(i) / n
		var r := 0.054 * sin(minf(t * 4.0, 1.0) * PI * 0.5) * (1.0 - t * t * 0.85) * (1.0 if i % 2 == 0 else 0.72)
		var col: Color = c0.lerp(c1, minf(t * 3.0, 1.0)).lerp(c2, smoothstep(0.65, 1.0, t))
		prof.append([r, L * t * 0.97, col, false, 0.2])
	prof.append([0.0, L, c2])
	k.lathe(st, prof, 6, F(top), wave, b)
	for i in 3:
		var t := rng.randf_range(0.08, 0.7)
		var a := rng.randf() * TAU
		var r := 0.05 * (1.0 - t * 0.7)
		k.blob(st, F(top + b * Vector3(cos(a) * r, L * t, sin(a) * r)), Vector3.ONE * 0.016, c1.lightened(0.06), 3, 4)


# A compound leaf: a stalk with four pairs of leaflets and one at its tip.
static func _cleaf(k, at: Vector3, dir: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var L := rng.randf_range(0.15, 0.2)
	var side := dir.cross(Vector3.BACK).normalized()
	if side.length() < 0.1:
		side = Vector3.RIGHT
	var nrm := side.cross(dir).normalized()
	if nrm.z < 0.0:
		nrm = -nrm
	_bar(k, st, at, at + dir * L, 0.0028, C["leaf"], 3)
	var col: Color = C["leaf"] if rng.randf() < 0.5 else C["leaf2"]
	for i in 4:
		var p := at + dir * L * (0.3 + 0.18 * i)
		for s: float in [-1.0, 1.0]:
			_leaf(k, st, p, (side * s + dir * 0.5).normalized(), nrm, 0.055, 0.024, col)
	_leaf(k, st, at + dir * L, dir, nrm, 0.055, 0.024, col)


# A wisteria seed pod: long, flat, velvety, hanging.
static func _pod(k, top: Vector3, L: float, tilt: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var d := (Vector3.DOWN + tilt).normalized()
	var s := d.cross(Vector3.BACK).normalized()
	CH._ell(k, k.st("paint"), F(top + d * L * 0.5), Basis(s, d, s.cross(d)), Vector3(0.016, L * 0.5, 0.007), C["pod"].darkened(rng.randf_range(0.0, 0.2)), 4, 8)


# Lavender: a grey-green mound and a fan of stems, each with its spike (hell: dead, grey, no colour left).
static func _lavender(k, base: Vector3, C: Dictionary, rng: RandomNumberGenerator, hv: bool) -> void:
	var st: SurfaceTool = k.st("paint")
	var mound: Color = C["sage"] if hv else Color(0.3, 0.28, 0.24)
	k.blob(st, F(base + Vector3(0, 0.03, 0)), Vector3(0.1, 0.06, 0.07), mound.darkened(0.1), 4, 8, 0.4)
	for i in 10:
		var a := TAU * i / 10.0 + rng.randf_range(-0.2, 0.2)
		var d := Vector3(cos(a) * 0.8, rng.randf_range(0.5, 1.0), sin(a) * 0.55).normalized()
		_leaf(k, st, base + Vector3(cos(a) * 0.03, 0.04, sin(a) * 0.02), d, Vector3(-sin(a), 0, cos(a)), rng.randf_range(0.1, 0.16), 0.018, mound.darkened(rng.randf_range(0.0, 0.15)))
	for i in 17:
		var a := rng.randf() * TAU
		var s := rng.randf_range(0.1, 0.6)
		var d := Vector3(cos(a) * s, 1.0, sin(a) * s * 0.6).normalized()
		if not hv:
			d = (d + Vector3(cos(a), -0.2, sin(a) * 0.6) * rng.randf_range(0.0, 0.9)).normalized()
		var L := rng.randf_range(0.3, 0.46)
		var root := base + Vector3(cos(a) * 0.04, 0.05, sin(a) * 0.03)
		var tip := root + d * L
		_bar(k, st, root, tip, 0.003, (C["leaf2"] if hv else C["dead"]), 3)
		var sp: Color = C["lav"].darkened(rng.randf_range(0.0, 0.22)) if hv else C["dead2"].lightened(0.1)
		k.blob(st, F(tip - d * 0.035), Vector3(0.012, 0.045, 0.012), sp, 3, 5)


# The handrail up the steps' open side: white-painted turned newels and slim balusters, a polished brass rail
# ramping up to the landing and level to a rosette on the door post.
static func _rail_holy(k, C: Dictionary) -> void:
	var ps: SurfaceTool = k.st("paint")
	var g: SurfaceTool = k.st("gilt")
	var wc: Color = C["white"]
	for z: float in [3.07, 1.72]:
		var y0 := _step_y(z)
		var top := y0 + 0.85
		k.lathe(ps, [[0.04, 0.0, wc], [0.04, 0.05, null, true], [0.026, 0.08, null, true], [0.022, top - y0 - 0.12], [0.03, top - y0 - 0.08, null, true],
				[0.03, top - y0 - 0.04], [0.0, top - y0 - 0.04]], 10, F(Vector3(RAIL_X, y0 - 0.004, z)))
		k.blob(g, F(Vector3(RAIL_X, top + 0.01, z)), Vector3.ONE * 0.034, GOLD, 6, 10)
	for z: float in [2.85, 2.62, 2.4, 2.17, 1.85]:
		var y0 := _step_y(z)
		_bar(k, ps, Vector3(RAIL_X, y0 - 0.004, z), Vector3(RAIL_X, _rail_y(z), z), 0.011, wc, 6)
	var path := [Vector3(RAIL_X, _rail_y(3.07), 3.07), Vector3(RAIL_X, _rail_y(2.17), 2.17), Vector3(RAIL_X, 1.96, 1.98), Vector3(RAIL_X, 2.035, 1.82), Vector3(RAIL_X, 2.05, 1.7), Vector3(RAIL_X, 2.05, 1.535)]
	_tube(k, g, path, 0.019, GOLD, 10)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.045, 0.0], [0.045, 0.006], [0.025, 0.016], [0.0, 0.016]], 14, F(Vector3(RAIL_X, 2.05, 1.514)), Callable(), _axis(Vector3.BACK))


static func _rail_y(z: float) -> float:
	if z >= 2.17:
		return 1.15 + (3.07 - z) * 0.6667
	if z >= 1.98:
		return lerpf(1.96, 1.75, (z - 1.98) / 0.19)
	if z >= 1.82:
		return lerpf(2.035, 1.96, (z - 1.82) / 0.16)
	return lerpf(2.05, 2.035, (z - 1.7) / 0.12)


# A terracotta pot of white geraniums on a step.
static func _geranium(k, foot: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var cl: Color = C["clay"]
	k.lathe(st, [[0.0, 0.0, cl.darkened(0.15)], [0.075, 0.0], [0.09, 0.14, cl], [0.105, 0.145, null, true], [0.105, 0.175], [0.092, 0.175, null, true], [0.088, 0.16, C["soil"]], [0.0, 0.16]], 14, F(foot + Vector3(0, 0.003, 0)))
	var top := foot + Vector3(0, 0.16, 0)
	for i in 6:
		var a := TAU * i / 6.0 + rng.randf_range(-0.2, 0.2)
		var c := top + Vector3(cos(a) * 0.08, 0.04 + rng.randf_range(0.0, 0.03), sin(a) * 0.08)
		k.blob(st, F(c), Vector3(0.05, 0.012, 0.05), C["leaf"].darkened(rng.randf_range(0.0, 0.15)), 3, 8)
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		var stem_top := top + Vector3(cos(a) * 0.05, rng.randf_range(0.17, 0.24), sin(a) * 0.05)
		_bar(k, st, top + Vector3(0, 0.02, 0), stem_top, 0.004, C["leaf2"], 3)
		for j in 5:
			var b := TAU * j / 5.0
			k.blob(st, F(stem_top + Vector3(cos(b) * 0.024, 0.01 + 0.012 * (j % 2), sin(b) * 0.024)), Vector3.ONE * 0.019, C["petal"], 3, 5)


# A white cat asleep on the landing, curled with its tail round its paws; a saucer of milk by it.
static func _cat(k, C: Dictionary) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var st: SurfaceTool = k.st("paint")
	var wc := Color(0.97, 0.96, 0.94)
	var y := 1.2
	var c := Vector3(0.48, y + 0.068, 1.72)
	var yaw := 0.35
	var bas := Basis(Vector3.UP, yaw)
	CH._ell(k, st, F(c), bas, Vector3(0.16, 0.072, 0.11), wc, 7, 14)
	var head := c + bas * Vector3(-0.15, 0.0, 0.06)
	k.blob(st, F(head), Vector3(0.058, 0.05, 0.055), wc, 7, 12)
	k.blob(st, F(head + bas * Vector3(-0.035, -0.012, 0.022)), Vector3(0.028, 0.022, 0.026), wc, 5, 8)   # the muzzle
	var pink := Color(0.9, 0.62, 0.62)
	k.blob(st, F(head + bas * Vector3(-0.06, -0.004, 0.03)), Vector3(0.008, 0.006, 0.008), pink, 3, 6)
	for s: float in [-1.0, 1.0]:
		var ep := head + bas * Vector3(-0.01, 0.042, s * 0.028)
		k.lathe(st, [[0.022, 0.0, wc], [0.0, 0.04]], 6, F(ep), Callable(), _axis((bas * Vector3(-0.2, 1.0, s * 0.35))))
		k.lathe(st, [[0.012, 0.004, pink], [0.0, 0.03]], 5, F(ep + bas * Vector3(-0.008, 0.0, 0)), Callable(), _axis((bas * Vector3(-0.2, 1.0, s * 0.35))))
		# closed eyes: a short dark arc each
		var e0 := head + bas * Vector3(-0.05, 0.014, s * 0.02)
		_bar(k, st, e0 + bas * Vector3(0, 0, -0.009), e0 + bas * Vector3(0.003, -0.002, 0.009), 0.0022, Color(0.3, 0.26, 0.24), 3)
	# front paws tucked under the chin, the tail curled round the front
	for s: float in [-1.0, 1.0]:
		k.blob(st, F(c + bas * Vector3(-0.17, -0.05, s * 0.03 + 0.07)), Vector3(0.03, 0.018, 0.022), wc, 4, 8)
	var tail := []
	for i in 9:
		var a := lerpf(-0.2, PI * 0.95, i / 8.0)
		tail.append(c + bas * Vector3(0.12 * cos(a) - 0.02, -0.052, 0.13 * sin(a) + 0.0))
	_tube(k, st, tail, 0.022, wc.darkened(0.04), 7)
	# the saucer, its milk
	var sc := Vector3(0.72, y, 1.6)
	k.lathe(st, [[0.0, 0.002, wc], [0.06, 0.002], [0.075, 0.02], [0.07, 0.022, null, true], [0.06, 0.012, Color(0.99, 0.98, 0.95)], [0.0, 0.012]], 16, F(sc))


# The lantern on its bracket from the bressumer, over the landing's right side. Heaven: polished brass, a soft warm
# light. Hell: rusted, the arm bent down, hanging askew from a short chain, a sickly light, one pane broken out.
static func _lantern_set(k, C: Dictionary, hv: bool) -> void:
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var col: Color = C["metal"]
	var x := 1.56
	_box(k, ms, Vector3(x, 3.33, ZBR + 0.011), Vector3(0.07, 0.22, 0.012), col)
	var tip := Vector3(x, 3.38 if hv else 3.27, 2.3)
	_bar(k, ms, Vector3(x, 3.39, ZBR + 0.01), tip, 0.011, col)
	_bar(k, ms, Vector3(x, 3.24, ZBR + 0.01), Vector3(x, 3.37 if hv else 3.28, 2.18), 0.008, col)
	k.torus(ms, F(tip + Vector3(0, -0.01, 0.0)), Vector3.RIGHT, 0.026, 0.006, col, 12, 4)
	var hook := tip + Vector3(0, -0.03, 0.0)
	if hv:
		_lantern(k, hook, 0.0, C, true)
	else:
		var p := hook
		for i in 3:
			var nxt := p + Vector3(0.006, -0.05, 0.002)
			k.torus(ms, F((p + nxt) * 0.5), Vector3.RIGHT if i % 2 == 0 else Vector3.BACK, 0.022, 0.005, col, 10, 4)
			p = nxt
		_lantern(k, p, 0.22, C, false)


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
			continue
		k.quad(gl, P.call(a + Vector3.UP * y0), P.call(b + Vector3.UP * y0), P.call(b + Vector3.UP * y1), P.call(a + Vector3.UP * y1), glc, B * n)
		if not hv:
			k.quad(gl, P.call(a * 0.98 + Vector3.UP * y0), P.call(b * 0.98 + Vector3.UP * y0), P.call(b * 0.98 + Vector3.UP * y1), P.call(a * 0.98 + Vector3.UP * y1), glc, -(B * n))
	if not hv:
		var n: Vector3 = faces[0][0]
		var u: Vector3 = faces[0][1]
		k.tri(gl, P.call(n * 0.062 - u * 0.062 + Vector3.UP * -0.326), P.call(n * 0.062 + u * 0.01 + Vector3.UP * -0.326), P.call(n * 0.062 - u * 0.062 + Vector3.UP * -0.25), glc, B * n)
		k.lathe(k.st("bone"), [[0.0, 0.0, Color(0.7, 0.68, 0.55)], [0.016, 0.0], [0.016, 0.05], [0.0, 0.055]], 8, P.call(Vector3(0, -0.33, 0)), Callable(), B)
		k.blob(gl, P.call(Vector3(0, -0.262, 0)), Vector3(0.009, 0.016, 0.009), glc, 4, 6)


# The bracket on the right-hand front corner post (x 2.31, z 1.365): a plate, an arm out with a scrolled stay.
const CAGE_Z := 1.365
static func _cage_bracket(k, C: Dictionary, hv: bool) -> void:
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var col: Color = C["metal"]
	_box(k, ms, Vector3(XT + 0.006, 3.0, CAGE_Z), Vector3(0.012, 0.24, 0.07), col)
	var tip := Vector3(2.66, 3.07, CAGE_Z) if hv else Vector3(2.62, 2.96, CAGE_Z)
	_bar(k, ms, Vector3(XT + 0.01, 3.07, CAGE_Z), tip, 0.011, col)
	var sc := []
	for i in 9:
		var t := i / 8.0
		sc.append(Vector3(XT + 0.01 + 0.24 * t, 2.9 + 0.16 * sin(t * PI * 0.5) + (0.0 if hv else -0.05 * t), CAGE_Z))
	_tube(k, ms, sc, 0.008, col, 6)
	k.torus(ms, F(tip + Vector3(-0.01, -0.02, 0)), Vector3.BACK, 0.02, 0.005, col, 10, 4)


# The canary's cage: a gilt dome of wires on a base ring and a tray, a perch, a yellow canary on it.
static func _birdcage(k, C: Dictionary) -> void:
	var g: SurfaceTool = k.st("gilt")
	var hook := Vector3(2.65, 3.03, CAGE_Z)
	var top := hook + Vector3(0, -0.015, 0)
	k.torus(g, F(top), Vector3.RIGHT, 0.02, 0.005, GOLD, 10, 4)
	var R := 0.12
	var y1 := top.y - 0.03          # the dome's top
	var ys := y1 - 0.13             # where the dome springs
	var y0 := ys - 0.22             # the base ring
	var c := Vector3(top.x, 0, top.z)
	for i in 10:
		var a := TAU * i / 10.0
		var d := Vector3(cos(a), 0, sin(a))
		var pts := [c + d * R + Vector3.UP * y0, c + d * R + Vector3.UP * ys]
		for j in range(1, 5):
			var t := j / 4.0
			pts.append(c + d * R * cos(t * PI * 0.5) + Vector3.UP * (ys + (y1 - ys) * sin(t * PI * 0.5)))
		_tube(k, g, pts, 0.003, GOLD, 4)
	for y: float in [y0 + 0.004, y0 + 0.11, ys]:
		k.torus(g, F(c + Vector3.UP * y), Vector3.UP, R, 0.006 if y != ys else 0.004, GOLD, 20, 3)
	k.lathe(g, [[0.0, -0.02, GOLD], [R + 0.01, -0.02], [R + 0.01, 0.0, null, true], [0.0, 0.0]], 20, F(c + Vector3.UP * (y0 - 0.006)))
	k.blob(g, F(c + Vector3.UP * (y1 + 0.006)), Vector3.ONE * 0.016, GOLD, 5, 8)
	_bar(k, g, c + Vector3(-R * 0.95, y0 + 0.08, 0), c + Vector3(R * 0.95, y0 + 0.08, 0), 0.004, GOLD, 5)
	# the canary on its perch
	var ps: SurfaceTool = k.st("paint")
	_bird(k, c + Vector3(0.01, y0 + 0.084, 0), Vector3(0.3, 0, 1.0), 0.42, Color(0.98, 0.84, 0.26), Color(0.92, 0.66, 0.4), Color(0.05, 0.04, 0.04), ps, ps, Color(0.8, 0.6, 0.45))


# The sundial on the blind left wall of the upper storey (x -2.31 timber face): a painted plate, hour lines, a gnomon.
# Hell: split in two across, the lower piece slipped, the gnomon bent down, most of its lines gone.
static func _sundial(k, C: Dictionary, hv: bool, rng: RandomNumberGenerator) -> void:
	var T := Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(-XT - 0.006, 0, -0.36))
	var ps: SurfaceTool = k.st("paint")
	var g: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var mc: Color = C["metal"]
	var pc: Color = C["sky"]
	var S := 0.43
	var yc := 4.45
	var root := Vector2(0, yc + 0.26)
	if hv:
		_slab(k, ps, T, [Vector2(-S, yc - S), Vector2(S, yc - S), Vector2(S, yc + S), Vector2(-S, yc + S)], 0.02, pc)
		# a white moulded border, the gilt hour lines fanning down from the gnomon's root, a small gilt sun there
		for e: Array in [[Vector3(0, yc + S - 0.02, 0.026), Vector3(2.0 * S, 0.04, 0.014)], [Vector3(0, yc - S + 0.02, 0.026), Vector3(2.0 * S, 0.04, 0.014)],
				[Vector3(-S + 0.02, yc, 0.026), Vector3(0.04, 2.0 * S - 0.08, 0.014)], [Vector3(S - 0.02, yc, 0.026), Vector3(0.04, 2.0 * S - 0.08, 0.014)]]:
			_lb(k, ps, T, e[0], e[1], C["white"])
		for i in 11:
			var a := lerpf(-1.3, 1.3, i / 10.0)
			var d := Vector2(sin(a), -cos(a))
			var L := 0.42 if i % 2 == 0 else 0.35
			var a3 := Vector3(root.x + d.x * 0.07, root.y + d.y * 0.07, 0.0225)
			var b3 := Vector3(root.x + d.x * L, root.y + d.y * L, 0.0225)
			var mid := (a3 + b3) * 0.5
			var len := a3.distance_to(b3)
			var bas := T.basis * Basis(Vector3.BACK, atan2(d.y, d.x))
			k.cbox(g, F(T * mid), Vector3(len, 0.009, 0.003), 0.001, mc, bas)
			k.blob(g, F(T * Vector3(b3.x + d.x * 0.02, b3.y + d.y * 0.02, 0.024)), Vector3(0.011, 0.011, 0.004) * (1.4 if i % 5 == 0 else 1.0), mc, 3, 6)
		k.lathe(g, [[0.0, 0.0, mc], [0.045, 0.0], [0.04, 0.008], [0.0, 0.014]], 12, F(T * Vector3(root.x, root.y, 0.021)), Callable(), _axis(T.basis.z))
		for i in 12:
			var a := TAU * i / 12.0
			var d := Vector3(cos(a), sin(a), 0)
			k.lathe(g, [[0.008, 0.0, mc], [0.0, 0.03]], 4, F(T * Vector3(root.x + d.x * 0.045, root.y + d.y * 0.045, 0.024)), Callable(), _axis(T.basis * d))
		_gnomon(k, g, T, root, 0.0, mc)
	else:
		# two pieces split along a jagged line; the lower one slipped down and turned
		var cut := [Vector2(-S, yc + 0.02), Vector2(-0.18, yc + 0.07), Vector2(-0.05, yc - 0.02), Vector2(0.09, yc + 0.05), Vector2(0.22, yc - 0.04), Vector2(S, yc + 0.0)]
		var up := [Vector2(-S, yc + S), Vector2(-S, yc + 0.02)]
		up.append_array(cut.slice(1))
		up.append(Vector2(S, yc + S))
		_slab(k, ps, T, up, 0.02, pc)
		var lo := [Vector2(-S, yc - S), Vector2(S, yc - S)]
		var rc := cut.duplicate()
		rc.reverse()
		lo.append_array(rc)
		var T2 := _turn(T, -0.09, Vector2(S, yc - S)) * Transform3D(Basis(), Vector3(0, -0.05, 0.004))
		_slab(k, ps, T2, lo, 0.02, pc.darkened(0.15))
		# the hour lines left on the upper piece, rusted; nails at the corners
		for i in [2, 4, 7]:
			var a := lerpf(-1.3, 1.3, i / 10.0)
			var d := Vector2(sin(a), -cos(a))
			var L := 0.2
			var a3 := Vector3(root.x + d.x * 0.07, root.y + d.y * 0.07, 0.0225)
			var b3 := Vector3(root.x + d.x * L, root.y + d.y * L, 0.0225)
			k.cbox(g, F(T * ((a3 + b3) * 0.5)), Vector3(a3.distance_to(b3), 0.009, 0.003), 0.001, mc, T.basis * Basis(Vector3.BACK, atan2(d.y, d.x)))
		for p: Vector2 in [Vector2(-S + 0.04, yc + S - 0.04), Vector2(S - 0.04, yc + S - 0.04)]:
			_nail(k, k.st("iron"), T * Vector3(p.x, p.y, 0.02), T.basis.z, mc)
		_gnomon(k, g, T, root, 0.75, mc)


# The gnomon: a triangular plate standing out of the dial's face on its root, in the plane across the wall; bent
# down by `bend` (hell).
static func _gnomon(k, st: SurfaceTool, T: Transform3D, root: Vector2, bend: float, col: Color) -> void:
	var r := T * Vector3(root.x, root.y, 0.02)
	var out := T.basis.z.normalized()
	var dn := Vector3.DOWN
	var dir := (out * cos(bend) + dn * sin(bend)).normalized()
	var tip := r + dir * 0.26
	var low := r + dn * 0.3 + out * 0.004
	var s := T.basis.x.normalized() * 0.004
	k.tri(st, F(r + s), F(tip + s), F(low + s), col, s)
	k.tri(st, F(r - s), F(tip - s), F(low - s), col, -s)
	k.quad(st, F(tip + s), F(tip - s), F(low - s), F(low + s), col, (dir + dn).normalized())


# A tidy log store against the back wall left of the stack: two posts, a ledger on the wall, a pent roof of boards,
# logs stacked end-out on two bearers.
static func _log_store(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var ob: SurfaceTool = k.st("own_oak_holy")
	var wc := Color(0.6, 0.47, 0.33)
	for x: float in [-2.1, -0.36]:
		_box(k, ob, Vector3(x, 0.655, -2.97), Vector3(0.07, 1.31, 0.07), wc, Basis(Vector3.UP, PI * 0.5), 0.006, true)
	_box(k, ob, Vector3(-1.23, 1.345, -2.97), Vector3(1.92, 0.07, 0.08), wc.darkened(0.05), Basis(), 0.006, true)
	_box(k, ob, Vector3(-1.23, 1.5, ZTB - 0.025), Vector3(1.94, 0.08, 0.03), wc.darkened(0.05), Basis(), 0.006, true)
	var a := Vector3(0, 1.5525, ZTB - 0.01)
	var b := Vector3(0, 1.3925, -2.97)
	var dz := (b - a).normalized()
	var ext := a + dz * ((b - a).length() + 0.1)
	var bas := Basis(Vector3.RIGHT, dz.cross(Vector3.RIGHT).normalized() * -1.0, dz)
	if bas.determinant() < 0.0:
		bas = Basis(Vector3.RIGHT, dz.cross(Vector3.RIGHT).normalized(), dz)
	for i in 7:
		var x := lerpf(-2.13, -0.33, (i + 0.5) / 7.0)
		var mid := (a + ext) * 0.5 + Vector3(x, 0.0025 * (i % 2), 0)
		_box(k, ob, mid, Vector3(0.255, 0.025, a.distance_to(ext)), wc.darkened(0.03 * (i % 3)), bas, 0.004, true)
	for z: float in [-2.7, -2.92]:
		_box(k, ob, Vector3(-1.23, 0.025, z), Vector3(1.8, 0.05, 0.06), wc.darkened(0.15), Basis(), 0.005, true)
	var st: SurfaceTool = k.st("paint")
	for j in 6:
		var x := -2.0 + (j % 2) * 0.064
		var y := 0.05 + 0.062 + j * 0.112
		while x < -0.44:
			var r := rng.randf_range(0.052, 0.062)
			var z0 := -2.955 + rng.randf_range(-0.012, 0.012)
			k.lathe(st, [[r, 0.0, C["log"].darkened(rng.randf_range(0.0, 0.15))], [r, 0.29, C["end"]], [0.0, 0.29]], 6,
					F(Vector3(x, y, z0)), Callable(), _axis(Vector3.BACK))
			x += 0.128


static func _chopping_block(k, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("paint")
	var c := Vector3(2.05, 0.0, -2.95)
	k.lathe(st, [[0.0, -0.01, C["end"]], [0.17, -0.01, C["log"]], [0.165, 0.34, C["end"]], [0.0, 0.34]], 12, F(c))
	# the hatchet, its blade sunk in the block's top, the helve leaning out
	var bl := c + Vector3(0.02, 0.36, 0.0)
	var d := Vector3(0.55, 0.8, 0.25).normalized()
	_box(k, k.st("iron"), bl, Vector3(0.12, 0.08, 0.016), Color(0.55, 0.56, 0.58), Basis(Vector3.BACK, 0.25), 0.003)
	_bar(k, k.st("own_oak_holy"), bl + Vector3(0.01, 0.035, 0), bl + Vector3(0.01, 0.035, 0) + d * 0.42, 0.014, C["end"].darkened(0.1), 8)


# A white rose climbing the chimney breast's west face (x 0.2), tied in to the stone.
static func _breast_rose(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var x := 0.2 - 0.024
	for c in 3:
		var z := lerpf(-3.15, -2.7, c / 2.0)
		var pts := [Vector3(x - 0.06, -0.01, z + 0.02)]
		var y := 0.25
		while y < 3.75 - c * 0.5:
			pts.append(Vector3(x, y, z + 0.09 * sin(y * 2.3 + c * 2.0)))
			y += 0.25
		_tube(k, st, pts, 0.009, C["leaf"].darkened(0.3), 5)
		for i in range(1, pts.size()):
			var p: Vector3 = pts[i]
			for j in 2:
				var d := Vector3(-0.4, rng.randf_range(-0.6, 0.9), rng.randf_range(-1.0, 1.0)).normalized()
				_leaf(k, st, p + Vector3(0, j * 0.09 - 0.05, 0), d, Vector3.LEFT, 0.07, 0.042, C["leaf"] if j % 2 == 0 else C["leaf2"])
			if p.y > 0.5 and (i + c) % 2 == 0:
				var bc := p + Vector3(-0.03, rng.randf_range(-0.05, 0.05), rng.randf_range(-0.05, 0.05))
				k.blob(st, F(bc), Vector3(0.032, 0.036, 0.036), C["petal"], 4, 8, 0.22)
				k.blob(st, F(bc + Vector3(-0.022, 0.004, 0)), Vector3.ONE * 0.015, C["cream"], 3, 6, 0.2)


# The dormer's apex: a small turned gilt finial with a ball.
static func _dormer_finial(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var at := Vector3(-0.25, 7.11, 2.04)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.03, 0.0], [0.03, 0.06, null, true], [0.04, 0.075, null, true], [0.02, 0.1], [0.016, 0.15], [0.0, 0.16]], 12, F(at))
	k.blob(g, F(at + Vector3(0, 0.19, 0)), Vector3.ONE * 0.038, GOLD, 7, 12)
	k.lathe(g, [[0.01, 0.0, GOLD], [0.0, 0.1]], 8, F(at + Vector3(0, 0.22, 0)))


# A perching bird (a dove, a canary, or a raven), feet at `feet`, facing `face` (level), scale sc.
static func _bird(k, feet: Vector3, face: Vector3, sc: float, col: Color, beak: Color, eye: Color, st: SurfaceTool, eye_st: SurfaceTool, leg: Color, raven := false) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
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
		k.blob(st, F(head - Vector3.UP * 0.035 * sc + f * 0.005 * sc), Vector3(0.04, 0.035, 0.04) * sc, col, 5, 10, 0.3)
	k.lathe(st, [[0.0, -0.004, beak], [0.017 * sc, 0.0], [0.0, (0.085 if raven else 0.05) * sc]], 8, F(head + f * 0.034 * sc - Vector3.UP * 0.004 * sc), Callable(), _axis(f + Vector3.DOWN * (0.18 if raven else 0.1)))
	for sg: float in [-1.0, 1.0]:
		k.blob(eye_st, F(head + f * 0.022 * sc + s * sg * 0.041 * sc + Vector3.UP * 0.012 * sc), Vector3.ONE * 0.0085 * sc, eye, 4, 8)
	var td := (-f * cos(0.32) - Vector3.UP * sin(0.32)).normalized()
	var tn := td.cross(s).normalized()
	CH._ell(k, st, F(c + td * 0.15 * sc), Basis(td, tn, s), Vector3(0.1, 0.012, 0.04 if not raven else 0.045) * sc, col.darkened(0.06), 4, 10)
	for sg: float in [-1.0, 1.0]:
		var wd := (bf * cos(0.25) - Vector3.UP * sin(0.25)).normalized()
		var ws := s * sg
		var wn := wd.cross(ws).normalized()
		CH._ell(k, st, F(c + ws * 0.048 * sc + Vector3.UP * 0.012 * sc - bf * 0.03 * sc), Basis(wd, wn, ws), Vector3(0.115, 0.047, 0.016) * sc, col.darkened(0.08), 4, 10)
		var hip := c - Vector3.UP * 0.05 * sc + s * sg * 0.022 * sc
		k.bar(st, F(hip), F(feet + s * sg * 0.022 * sc + Vector3.UP * 0.006), 0.0055 * sc, leg, 5)
		for t: float in [-0.5, 0.0, 0.5]:
			var td2 := (f.rotated(Vector3.UP, t) * 0.035 * sc)
			k.bar(st, F(feet + s * sg * 0.022 * sc + Vector3.UP * 0.006), F(feet + s * sg * 0.022 * sc + td2 + Vector3.UP * 0.004), 0.0035 * sc, leg, 4)


# ================================================================ hell

static func _hell(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var ir: SurfaceTool = k.st("iron")
	# the windows: ground front and left boarded; the right one's shutter hanging off its top hinge, its pair in the
	# grass; upper front left boarded, upper front right broken with a rag hanging out; the right one's shutter
	# hanging; the back one's basket hanging by one hook; the dormer boarded
	_boarded(k, "gf", C, rng, 3)
	_boarded(k, "gl", C, rng, 2)
	_shutter(k, "gr", -1.0, C, false, 0.45, Vector2(-0.406, 2.67))
	_fallen_shutter(k, Vector3(2.55, 0.0, -1.2), 0.4, C, 0.4, 0.8)
	_boarded(k, "uf1", C, rng, 3)
	_rag(k, C, rng)
	_shutter(k, "ur", 1.0, C, false, -0.5, Vector2(0.356, 4.78))
	var T := _basket(k, "ur", C, false, -0.6, Vector2(-0.224, 3.99))
	_dead_stalks(k, T, WINS["ur"], C, rng)
	_boarded(k, "dm", C, rng, 1)
	for key: String in ["uf2", "ur", "gr"]:
		var W: Array = WINS[key]
		for sg: float in [-1.0, 1.0]:
			var Tw := _wf(key)
			_cobweb(k, Tw, Vector3(sg * float(W[3]) * 0.5, (W[0] as Vector3).y + float(W[4]), 0.01), sg, C)
	# the door boarded across, a notice nailed on it
	_door_boards(k, C, rng)
	# the jetty has dropped: two props under the bressumer; bats and cobwebs under it
	for x: float in [-1.98, 1.96]:
		_prop(k, x, C, rng)
	for b: Array in [[-0.63, 1.62, 0.3], [-0.6, 1.72, -0.4], [1.05, 1.58, 0.8], [1.47, 1.7, -0.2]]:
		_bat(k, Vector3(b[0], YJ + 0.135, b[1]), b[2], C)
	for b: Array in [[-1.26, 1.0], [0.42, -1.0], [1.68, 1.0]]:
		var jx: float = b[0]
		var sg: float = b[1]
		var Tz := Transform3D(Basis(), Vector3(0, 0, 1.6))
		_cobweb(k, Tz, Vector3(jx - sg * 0.058, 3.296, 0.0), sg, C, 0.22)
	_wisteria(k, C, rng, false)
	_lavender(k, Vector3(-0.4, 0.0, 1.7), C, rng, false)
	# the cellar: something in it
	_cellar(k, C)
	# the steps: the rail snapped, the pots broken
	_rail_hell(k, C)
	_pots_hell(k, C, rng)
	_bones(k, Vector3(0.75, 1.2, 1.7), C, rng, 2)
	_lantern_set(k, C, false)
	_cage_bracket(k, C, false)
	_gibbet(k, C, rng)
	_sundial(k, C, false, rng)
	# behind: the log store fallen in, a broken ladder, the gutter hanging
	_log_store_hell(k, C, rng)
	_ladder(k, C)
	_gutter_hell(k, C)
	# the roof: a burnt hole in the back slope, slates slipped; slates and rubble round the foot
	_burnt_hole(k, C, rng)
	_slipped(k, 1.0, C, rng, [[0.6, -1.9, 0.3], [1.2, 1.4, -0.4], [2.6, 1.9, 0.5], [0.9, 2.1, 0.2], [2.8, -1.8, -0.6], [1.5, -2.1, 0.8], [0.4, 0.9, -0.2]])
	_slipped(k, -1.0, C, rng, [[0.6, -0.4, 0.4], [1.3, 2.0, -0.3], [2.4, 0.2, 0.6], [2.9, -2.2, -0.2], [0.8, 1.9, 0.9], [2.0, 1.2, 0.3]])
	_ground_slates(k, C, rng, [[-1.5, 2.25], [-1.1, 2.55], [-0.2, 1.95], [1.65, 2.45], [2.15, 2.65], [-0.6, 2.75], [-2.5, 0.6], [2.5, -1.9], [-0.1, -3.05], [2.35, -3.15], [-2.52, -2.1]])
	_rubble(k, Vector3(-0.92, 0.0, 1.9), 0.22, C, rng, 12)
	_rubble(k, Vector3(2.05, 0.0, -2.92), 0.24, C, rng, 12)
	_rubble(k, Vector3(2.45, 0.0, 0.7), 0.18, C, rng, 8)
	# ravens: on the gibbet (in _gibbet) and on the stack's cap
	var eye: SurfaceTool = k.st("ember")
	_bird(k, Vector3(1.47, 7.362, -2.72), Vector3(0.3, 0, 1.0), 1.25, C["bird"], Color(0.13, 0.12, 0.12), Color(1, 0.3, 0.1), ir, eye, Color(0.08, 0.07, 0.07), true)
	_bird(k, Vector3(0.6, RIDGE_Y, ZC), Vector3(1.0, 0, 0.3), 1.2, C["bird"], Color(0.13, 0.12, 0.12), Color(1, 0.3, 0.1), ir, eye, Color(0.08, 0.07, 0.07), true)


# A window boarded over: n planks nailed across its posts (with n > 1, one crosses the others in a layer of its own).
static func _boarded(k, key: String, C: Dictionary, rng: RandomNumberGenerator, n: int) -> void:
	var W: Array = WINS[key]
	var T := _wf(key)
	var w: float = W[3]
	var h: float = W[4]
	var y0: float = (W[0] as Vector3).y
	var st: SurfaceTool = k.st("own_oak_hell")
	var ir: SurfaceTool = k.st("iron")
	var out: Vector3 = W[2]
	var flat := []
	if n == 1:
		flat = [[y0 + h * 0.45, 0.12]]
	elif n == 2:
		flat = [[y0 + h * 0.55, -0.04]]
	else:
		flat = [[y0 + h * 0.25, 0.05], [y0 + h * 0.8, -0.05]]
	for pl: Array in flat:
		var yy: float = pl[0]
		var ang: float = pl[1]
		var bas := T.basis * Basis(Vector3.BACK, ang)
		var c := Vector3(rng.randf_range(-0.03, 0.03), yy, 0.0175)
		var len := w + 0.26 + rng.randf_range(-0.04, 0.04)
		k.board(st, F(T * c), Vector3(len, 0.16, 0.025), C["board"].darkened(rng.randf_range(0.0, 0.15)), bas, 0.005)
		for e: float in [-1.0, 1.0]:
			for q: float in [-0.04, 0.04]:
				var lp := c + Vector3(cos(ang), sin(ang), 0) * e * (len * 0.5 - 0.06) + Vector3(-sin(ang), cos(ang), 0) * q
				_nail(k, ir, T * Vector3(lp.x, lp.y, 0.03), out, C["metal"])
	if n > 1:
		var a := Vector2(-w * 0.5 - 0.05, y0 + 0.08)
		var b := Vector2(w * 0.5 + 0.05, y0 + h - 0.06)
		var mid := (a + b) * 0.5
		var d := (b - a).normalized()
		k.board(st, F(T * Vector3(mid.x, mid.y, 0.0475)), Vector3(a.distance_to(b) + 0.1, 0.15, 0.025), C["board"].lightened(0.05), T.basis * Basis(Vector3.BACK, atan2(d.y, d.x)), 0.005)
		for e: float in [-1.0, 1.0]:
			var lp := mid + d * e * (a.distance_to(b) * 0.5)
			_nail(k, ir, T * Vector3(lp.x, lp.y, 0.06), out, C["metal"])


# A shutter fallen in the grass (yaw about up), w x h.
static func _fallen_shutter(k, at: Vector3, yaw: float, C: Dictionary, w: float, h: float) -> void:
	var T := Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI * 0.5), at + Vector3(0, 0.006, 0))
	var st: SurfaceTool = k.st("own_oak_hell")
	var bw := (w - 0.008) / 3.0
	for i in 3:
		var hh := h - 0.06 * i
		k.board(st, F(T * Vector3(-w * 0.5 + bw * 0.5 + i * (bw + 0.004), -h * 0.5 + hh * 0.5, 0.011)), Vector3(bw, hh, 0.022), C["board"].darkened(0.05 * i), T.basis, 0.004)
	for yy: float in [-h * 0.5 + 0.13, h * 0.5 - 0.13]:
		k.board(st, F(T * Vector3(0, yy, 0.029)), Vector3(w - 0.04, 0.07, 0.018), C["board"].darkened(0.1), T.basis, 0.004)


# A rag (a torn curtain) hanging out of the upper front right window, over its sill rail and down the wall.
static func _rag(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var T := _wf("uf2")
	var st: SurfaceTool = k.st("paint")
	var path := [Vector3(0, 4.125, -0.15), Vector3(0, 4.09, -0.05), Vector3(0, 4.078, 0.008), Vector3(0, 4.03, 0.026), Vector3(0, 3.9, 0.03), Vector3(0, 3.72, 0.036), Vector3(0, 3.56, 0.045)]
	var N := 6
	var hw := 0.17
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		for j in N:
			var x0 := lerpf(-hw, hw, float(j) / N) + 0.12
			var x1 := lerpf(-hw, hw, float(j + 1) / N) + 0.12
			var ta := 0.0
			var tb := 0.0
			if i == path.size() - 2:   # the torn hem
				tb = rng.randf_range(0.0, 0.14)
			var A := T * Vector3(x0, a.y, a.z)
			var B := T * Vector3(x1, a.y, a.z)
			var Bb := T * Vector3(x1, b.y + tb, b.z + 0.004 * sin(j * 1.7))
			var Ab := T * Vector3(x0, b.y + tb * 0.6, b.z + 0.004 * sin(j * 1.7 + 1.0))
			var nrm := T.basis * (Vector3(0, b.z - a.z, a.y - b.y)).normalized()
			if nrm.dot(T.basis.z) < 0.0:
				nrm = -nrm
			var col: Color = C["rag"].darkened(0.08 * ((i + j) % 3))
			k.quad(st, F(A), F(B), F(Bb), F(Ab), col, nrm)
			k.quad(st, F(A - nrm * 0.0015), F(B - nrm * 0.0015), F(Bb - nrm * 0.0015), F(Ab - nrm * 0.0015), col.darkened(0.2), -nrm)


# Dead stalks hanging out of the rusted basket.
static func _dead_stalks(k, T: Transform3D, W: Array, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var L: float = float(W[3]) - 0.06
	var ay: float = (W[0] as Vector3).y - 0.15
	var up := T.basis.y.normalized()
	var out := T.basis.z.normalized()
	for i in 7:
		var x := lerpf(-L * 0.4, L * 0.4, i / 6.0) + rng.randf_range(-0.03, 0.03)
		var base := T * Vector3(x, ay - 0.06, 0.15)
		var h := rng.randf_range(0.15, 0.28)
		var bend := rng.randf_range(0.4, 1.0)
		var pts := [base, base + up * h * 0.5 + out * 0.02, base + up * h * (1.0 - bend * 0.4) + out * h * bend * 0.5, base + up * h * (0.8 - bend * 0.9) + out * h * bend * 0.8]
		_tube(k, st, pts, 0.004, C["dead"] if i % 2 == 0 else C["dead2"], 4)
		_leaf(k, st, pts[1], (out - up * 0.8).normalized(), T.basis.x.normalized(), 0.05, 0.026, C["dead2"])


# A cobweb across a corner in frame T's plane (local z): radial threads from the corner, sagging threads across them.
static func _cobweb(k, T: Transform3D, corner: Vector3, sg: float, C: Dictionary, L := 0.18) -> void:
	var st: SurfaceTool = k.st("paint")
	var col: Color = C["web"]
	for i in 5:
		var a := lerpf(0.0, PI * 0.5, i / 4.0)
		var d := Vector3(-sg * cos(a), -sin(a), 0)
		_bar(k, st, T * corner, T * (corner + d * L * (1.0 if i > 0 and i < 4 else 0.8)), 0.0016, col, 3)
	for ring in 3:
		var rr := L * (0.3 + 0.25 * ring)
		var pts := []
		for i in 9:
			var a := lerpf(0.12, PI * 0.5 - 0.12, i / 8.0)
			var sag := 1.0 - 0.12 * sin(i / 8.0 * PI)
			pts.append(T * (corner + Vector3(-sg * cos(a), -sin(a), 0) * rr * sag))
		_tube(k, st, pts, 0.0014, col, 3)


# The door: two planks across its posts and a third crossing them, a notice nailed on.
static func _door_boards(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var T := Transform3D(Basis(), Vector3(0.8, 0.0, 1.45 + TF))
	var st: SurfaceTool = k.st("own_oak_hell")
	var ir: SurfaceTool = k.st("iron")
	for pl: Array in [[1.62, 0.04], [2.78, -0.06]]:
		var c := Vector3(rng.randf_range(-0.02, 0.02), pl[0], 0.0175)
		var ang: float = pl[1]
		k.board(st, F(T * c), Vector3(1.22, 0.17, 0.025), C["raw"].darkened(rng.randf_range(0.1, 0.25)), Basis(Vector3.BACK, ang), 0.005)
		for e: float in [-1.0, 1.0]:
			for q: float in [-0.045, 0.045]:
				_nail(k, ir, T * (c + Vector3(cos(ang), sin(ang), 0) * e * 0.54 + Vector3(-sin(ang), cos(ang), 0) * q + Vector3(0, 0, 0.0125)), Vector3.BACK, C["metal"])
	var a := Vector2(-0.56, 1.34)
	var b := Vector2(0.56, 3.06)
	var d := (b - a).normalized()
	var mid := (a + b) * 0.5
	k.board(st, F(T * Vector3(mid.x, mid.y, 0.0475)), Vector3(a.distance_to(b) + 0.06, 0.16, 0.025), C["board"].lightened(0.06), Basis(Vector3.BACK, atan2(d.y, d.x)), 0.005)
	for e: float in [-1.0, 1.0]:
		var lp := mid + d * e * (a.distance_to(b) * 0.5 - 0.02)
		_nail(k, ir, T * Vector3(lp.x, lp.y, 0.0605), Vector3.BACK, C["metal"])
	# the notice: a torn sheet on the crossing plank, writing in lines, one nail
	var N := T * Transform3D(Basis(Vector3.BACK, 0.06), Vector3(mid.x + 0.03, mid.y + 0.05, 0.0605))
	var pts := [Vector2(-0.13, -0.17), Vector2(-0.02, -0.19), Vector2(0.06, -0.16), Vector2(0.13, -0.18), Vector2(0.14, 0.05), Vector2(0.12, 0.17), Vector2(-0.12, 0.18), Vector2(-0.14, 0.02)]
	_slab(k, k.st("paint"), N, pts, 0.002, C["paper"])
	for i in 9:
		var y := 0.12 - i * 0.03
		var w := 0.2 - (0.08 if i == 0 else 0.0) - 0.04 * (i % 3)
		k.cbox(k.st("paint"), F(N * Vector3(-0.1 + w * 0.5, y, 0.0026)), Vector3(w, 0.007, 0.001), 0.0003, Color(0.15, 0.08, 0.06), N.basis)
	_nail(k, ir, N * Vector3(0, 0.15, 0.003), Vector3.BACK, C["metal"])


# A prop under the dropped jetty: a sole board on the ground, a pair of folding wedges, a raw post, a head plate under
# the bressumer, iron dogs across the joints.
static func _prop(k, x: float, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_oak_hell")
	var raw: Color = C["raw"]
	var z := 1.85
	_box(k, st, Vector3(x, 0.02, z), Vector3(0.24, 0.06, 0.5), raw.darkened(0.2), Basis(), 0.006, true)
	# the folding wedges: two thin slopes driven in from either side, one on the other
	_box(k, st, Vector3(x, 0.0645, z), Vector3(0.3, 0.025, 0.16), raw.darkened(0.1), Basis(Vector3.BACK, 0.05), 0.004, true)
	_box(k, st, Vector3(x, 0.0865, z), Vector3(0.3, 0.025, 0.15), raw.darkened(0.05), Basis(Vector3.BACK, -0.05), 0.004, true)
	_box(k, st, Vector3(x, (0.1 + 3.152) * 0.5, z), Vector3(0.14, 3.052, 0.14), raw.darkened(rng.randf_range(0.0, 0.1)), Basis(), 0.008, true)
	_box(k, st, Vector3(x, 3.177, z), Vector3(0.32, 0.05, 0.17), raw, Basis(), 0.005, true)
	var ir: SurfaceTool = k.st("iron")
	for p: Array in [[Vector3(x, 3.1, z + 0.073), 0.1], [Vector3(x, 0.16, z + 0.073), 0.12]]:
		var c: Vector3 = p[0]
		var h: float = p[1]
		_tube(k, ir, [c + Vector3(0, -h, -0.03), c + Vector3(0, -h, 0.004), c + Vector3(0, h, 0.004), c + Vector3(0, h, -0.03)], 0.008, C["metal"], 5)


# A bat hanging under a joist: feet hooked on, body and folded wings down, head at the bottom, ears down, ember eyes.
static func _bat(k, top: Vector3, yaw: float, C: Dictionary) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var st: SurfaceTool = k.st("paint")
	var col := Color(0.09, 0.075, 0.07)
	var b := Basis(Vector3.UP, yaw)
	var hook := Vector3(top.x, top.y - 0.002, top.z)
	for s: float in [-1.0, 1.0]:
		_bar(k, st, hook + b * Vector3(s * 0.012, 0, 0), hook + b * Vector3(s * 0.01, -0.03, 0), 0.0035, col, 4)
	var c := hook + Vector3(0, -0.085, 0)
	CH._ell(k, st, F(c), b, Vector3(0.03, 0.055, 0.025), col, 6, 10)
	for s: float in [-1.0, 1.0]:
		CH._ell(k, st, F(c + b * Vector3(s * 0.022, 0.005, 0.006)), b * Basis(Vector3.FORWARD, s * 0.15), Vector3(0.022, 0.07, 0.03), col.lightened(0.04), 5, 9)
	var head := c + Vector3(0, -0.07, 0)
	k.blob(st, F(head), Vector3(0.022, 0.024, 0.022), col, 5, 8)
	for s: float in [-1.0, 1.0]:
		k.lathe(st, [[0.009, 0.0, col], [0.0, 0.03]], 4, F(head + b * Vector3(s * 0.012, -0.015, 0)), Callable(), _axis(b * Vector3(s * 0.4, -1.0, 0)))
		k.blob(k.st("ember"), F(head + b * Vector3(s * 0.009, -0.004, 0.02)), Vector3.ONE * 0.0045, Color(1, 0.4, 0.15), 3, 5)


# The cellar grating: two ember eyes in the dark behind the bars, clawed fingers round two bars, a chain from a ring in
# the wall running in between them.
static func _cellar(k, C: Dictionary) -> void:
	var em: SurfaceTool = k.st("ember")
	for x: float in [-1.5, -1.34]:
		k.blob(em, F(Vector3(x, 0.63, 1.37)), Vector3(0.02, 0.011, 0.006), Color(1, 0.45, 0.12), 4, 8)
		_box(k, k.st("paint"), Vector3(x, 0.63, 1.3775), Vector3(0.004, 0.02, 0.002), Color(0.02, 0.01, 0.01), Basis(), 0.0005)
	var sk: SurfaceTool = k.st("bone")
	for h: Array in [[-1.67, 0.55, -1.0], [-1.25, 0.6, 1.0]]:
		var bx: float = h[0]
		var y: float = h[1]
		var s: float = h[2]
		for f in 3:
			var fy := y + (f - 1) * 0.035
			var side := s * 0.016
			var pts := [Vector3(bx + side * 1.6, fy, 1.36), Vector3(bx + side, fy, 1.42), Vector3(bx + side * 0.5, fy + 0.006, 1.452), Vector3(bx - side * 0.3, fy - 0.012, 1.458)]
			_tube(k, sk, pts, 0.0075, C["skin"], 5)
			var tip: Vector3 = pts[-1]
			k.lathe(sk, [[0.006, 0.0, Color(0.05, 0.04, 0.04)], [0.0, 0.03]], 5, F(tip), Callable(), _axis(Vector3(-s * 0.6, -0.8, -0.3)))
	var ir: SurfaceTool = k.st("iron")
	var ring := Vector3(-0.98, 0.6, ZUC + 0.025)
	_box(k, ir, Vector3(-0.98, 0.66, ZUC + 0.006), Vector3(0.06, 0.06, 0.012), C["metal"].darkened(0.2), Basis(), 0.003)
	k.torus(ir, F(ring), Vector3.BACK, 0.045, 0.01, C["metal"], 14, 5)
	var path := [ring + Vector3(0, -0.045, 0.01), Vector3(-1.02, 0.4, 1.6), Vector3(-1.1, 0.4, 1.56), Vector3(-1.15, 0.47, 1.47), Vector3(-1.2, 0.5, 1.36)]
	_chain(k, ir, path, C["metal"], 0.022, 0.006)


# A chain of links along a path, every other link turned a quarter.
static func _chain(k, ir: SurfaceTool, path: Array, col: Color, big: float, r: float) -> void:
	var pts := []
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var n := maxi(1, int(a.distance_to(b) / (big * 2.2)))
		for j in n:
			pts.append(a.lerp(b, float(j) / n))
	pts.append(path[-1])
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var d := (b - a).normalized()
		var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		var ax := side if i % 2 == 0 else d.cross(side)
		k.torus(ir, F((a + b) * 0.5), ax, big, r, col.darkened(0.1 * (i % 2)), 10, 4)


# The handrail snapped: the landing newel still up, leaning; the next bent; the lower two broken off as stubs; the
# rail torn from the bottom, lying down the steps.
static func _rail_hell(k, C: Dictionary) -> void:
	var ir: SurfaceTool = k.st("iron")
	var col: Color = C["metal"]
	_bar(k, ir, Vector3(RAIL_X, 1.196, 1.72), Vector3(RAIL_X + 0.03, 2.05, 1.73), 0.02, col, 8)
	_bar(k, ir, Vector3(RAIL_X, 0.896, 2.17), Vector3(RAIL_X + 0.06, 1.7, 2.2), 0.011, col, 6)
	for s: Array in [[3.07, 0.3, 0.24], [2.62, 0.6, 0.12], [2.4, 0.6, 0.3]]:
		var z: float = s[0]
		var y: float = s[1]
		_bar(k, ir, Vector3(RAIL_X, y - 0.004, z), Vector3(RAIL_X, y + float(s[2]), z), 0.011 if z != 3.07 else 0.02, col, 6)
	var path := [Vector3(RAIL_X, 2.05, 1.535), Vector3(RAIL_X + 0.03, 2.05, 1.73), Vector3(RAIL_X + 0.05, 1.9, 1.95), Vector3(RAIL_X + 0.06, 1.72, 2.19),
			Vector3(RAIL_X + 0.09, 1.3, 2.45), Vector3(RAIL_X + 0.12, 0.85, 2.7), Vector3(RAIL_X + 0.16, 0.5, 2.95), Vector3(RAIL_X + 0.2, 0.322, 3.18)]
	_tube(k, ir, path, 0.018, col, 8)
	k.lathe(ir, [[0.0, 0.0, col], [0.045, 0.0], [0.045, 0.006], [0.025, 0.016], [0.0, 0.016]], 12, F(Vector3(RAIL_X, 2.05, 1.514)), Callable(), _axis(Vector3.BACK))


static func _pots_hell(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var cl: Color = C["clay"]
	# the bottom one whole, dead stalks in it
	var f := Vector3(0.32, 0.303, 3.07)
	k.lathe(st, [[0.0, 0.0, cl.darkened(0.15)], [0.075, 0.0], [0.09, 0.14, cl], [0.105, 0.145, null, true], [0.105, 0.175], [0.092, 0.175, null, true], [0.088, 0.16, Color(0.15, 0.11, 0.08)], [0.0, 0.16]], 12, F(f))
	for i in 5:
		var a := TAU * i / 5.0
		var d := Vector3(cos(a) * 0.6, 1.0, sin(a) * 0.6).normalized()
		var r := f + Vector3(0, 0.16, 0)
		_tube(k, st, [r, r + d * 0.12, r + d * 0.16 + Vector3(cos(a), -0.6, sin(a)) * 0.08], 0.003, C["dead"], 3)
	# the middle one smashed: its foot, shards and soil
	var g := Vector3(0.3, 0.603, 2.62)
	k.lathe(st, [[0.0, 0.0, cl.darkened(0.15)], [0.075, 0.0], [0.082, 0.06, cl], [0.0, 0.03, Color(0.15, 0.11, 0.08)]], 12, F(g))
	for i in 6:
		var a := rng.randf() * TAU
		var p := g + Vector3(cos(a) * rng.randf_range(0.1, 0.2), 0.006 + 0.003 * i, sin(a) * rng.randf_range(0.06, 0.15))
		_box(k, st, p, Vector3(rng.randf_range(0.04, 0.07), 0.008, rng.randf_range(0.03, 0.05)), cl.darkened(rng.randf_range(0.0, 0.2)), Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.2, 0.2)), 0.002)
	k.blob(st, F(g + Vector3(0.12, 0.0, 0.04)), Vector3(0.09, 0.022, 0.06), Color(0.15, 0.11, 0.08), 4, 8, 0.3)
	# the top one knocked over on its side
	var h := Vector3(0.36, 0.9 + 0.105, 2.2)
	var b := _axis(Vector3(-0.3, -0.1, 1.0))
	k.lathe(st, [[0.0, -0.09, cl.darkened(0.15)], [0.075, -0.09], [0.09, 0.05, cl], [0.105, 0.055, null, true], [0.105, 0.085], [0.092, 0.085, null, true], [0.088, 0.07, Color(0.15, 0.11, 0.08)], [0.0, 0.07]], 12, F(h), Callable(), b)
	k.blob(st, F(h + b * Vector3(0, 0.12, 0) + Vector3(0, -0.07, 0)), Vector3(0.08, 0.02, 0.06), Color(0.15, 0.11, 0.08), 4, 8, 0.3)


# Gnawed bones: long bones with knobbed ends (n of them).
static func _bones(k, c: Vector3, C: Dictionary, rng: RandomNumberGenerator, n := 5) -> void:
	var bn: SurfaceTool = k.st("bone")
	var col: Color = C["bone"]
	for i in n:
		var yaw := rng.randf() * TAU
		var d := Vector3(cos(yaw), rng.randf_range(-0.03, 0.08), sin(yaw)).normalized()
		var L := rng.randf_range(0.2, 0.3)
		var m := c + Vector3(rng.randf_range(-0.1, 0.1), 0.022 + 0.022 * (i % 3), rng.randf_range(-0.06, 0.06))
		var a := m - d * L * 0.5
		var b := m + d * L * 0.5
		var cc := col.darkened(rng.randf_range(0.0, 0.15))
		_bar(k, bn, a, b, 0.016, cc, 8)
		var side := d.cross(Vector3.UP).normalized()
		for e: Vector3 in [a, b]:
			k.blob(bn, F(e + side * 0.012), Vector3.ONE * 0.025, cc, 5, 8)
			k.blob(bn, F(e - side * 0.012), Vector3.ONE * 0.022, cc, 5, 8)


# A skull: the brain case, the face, dark sockets and nose, a row of teeth; facing `face`.
static func _skull(k, c: Vector3, face: Vector3, sc: float, C: Dictionary) -> void:
	var bn: SurfaceTool = k.st("bone")
	var col: Color = C["bone"]
	var f := face.normalized()
	var s := Vector3.UP.cross(f).normalized()
	var u := f.cross(s).normalized()
	var B := Basis(s, u, f)
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	CH._ell(k, bn, F(c), B, Vector3(0.07, 0.068, 0.085) * sc, col, 7, 12)
	CH._ell(k, bn, F(c + B * Vector3(0, -0.045, 0.05) * sc), B, Vector3(0.055, 0.04, 0.04) * sc, col.darkened(0.05), 5, 10)
	var dark := Color(0.05, 0.035, 0.03)
	for g: float in [-1.0, 1.0]:
		k.blob(bn, F(c + B * Vector3(g * 0.028, -0.01, 0.07) * sc), Vector3(0.019, 0.017, 0.012) * sc, dark, 4, 8)
	k.blob(bn, F(c + B * Vector3(0, -0.04, 0.082) * sc), Vector3(0.008, 0.012, 0.006) * sc, dark, 3, 6)
	for i in 6:
		var x := (i - 2.5) * 0.011
		k.cbox(bn, F(c + B * Vector3(x, -0.075, 0.07) * sc), Vector3(0.009, 0.014, 0.008) * sc, 0.001, col.lightened(0.05), B)


# The gibbet cage hanging where the canary was: a rusted cage of iron straps on a chain, a skull and bones in it, a
# raven on top.
static func _gibbet(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var ir: SurfaceTool = k.st("iron")
	var col: Color = C["metal"]
	var hook := Vector3(2.61, 2.94, CAGE_Z)
	var p := hook
	for i in 3:
		var nxt := p + Vector3(0.004, -0.05, 0.003)
		k.torus(ir, F((p + nxt) * 0.5), Vector3.RIGHT if i % 2 == 0 else Vector3.BACK, 0.022, 0.006, col, 10, 4)
		p = nxt
	var B := Basis(Vector3.RIGHT, 0.1) * Basis(Vector3.BACK, -0.08)
	var top := p + Vector3(0, -0.02, 0)
	var P := func(v: Vector3) -> Vector3: return top + B * v
	var H := 0.5
	var rx := 0.15
	var rz := 0.13
	var shape := func(t: float) -> float: return lerpf(0.35, 1.0, smoothstep(0.0, 0.22, t)) * lerpf(1.0, 0.8, smoothstep(0.6, 1.0, t))
	for i in 8:
		var a := TAU * i / 8.0
		var pts := []
		for j in 9:
			var t := j / 8.0
			var f: float = shape.call(t)
			pts.append(P.call(Vector3(cos(a) * rx * f, -H * t, sin(a) * rz * f)))
		_tube(k, ir, pts, 0.008, col.darkened(0.08 * (i % 2)), 4)
	for t: float in [0.0, 0.35, 0.7, 1.0]:
		var pts := []
		var f: float = shape.call(t)
		for i in 17:
			var a := TAU * i / 16.0
			pts.append(P.call(Vector3(cos(a) * rx * f, -H * t, sin(a) * rz * f)))
		_tube(k, ir, pts, 0.009, col, 4)
	for a: float in [0.0, PI * 0.5]:
		_bar(k, ir, P.call(Vector3(cos(a) * rx * 0.8, -H, sin(a) * rz * 0.8)), P.call(Vector3(-cos(a) * rx * 0.8, -H, -sin(a) * rz * 0.8)), 0.008, col, 4)
	k.torus(ir, F(P.call(Vector3(0, 0.02, 0))), B * Vector3.BACK, 0.025, 0.006, col, 10, 4)
	_skull(k, P.call(Vector3(0.01, -H + 0.075, 0.0)), B * Vector3(1.0, 0.1, 0.3), 0.85, C)
	var bn: SurfaceTool = k.st("bone")
	_bar(k, bn, P.call(Vector3(-0.08, -H + 0.04, 0.05)), P.call(Vector3(0.1, -H + 0.2, 0.18)), 0.012, C["bone"], 6)
	k.blob(bn, F(P.call(Vector3(0.1, -H + 0.2, 0.18))), Vector3.ONE * 0.02, C["bone"], 4, 7)
	for i in 3:
		var pts := []
		for j in 6:
			var t := j / 5.0
			pts.append(P.call(Vector3(-0.07 + 0.04 * i, -H + 0.03 + 0.12 * sin(t * PI * 0.8), -0.08 + 0.15 * t)))
		_tube(k, bn, pts, 0.005, C["bone"].darkened(0.08), 4)
	var eye: SurfaceTool = k.st("ember")
	_bird(k, P.call(Vector3(0, 0.003, 0)), Vector3(-0.4, 0, 1.0), 1.15, C["bird"], Color(0.13, 0.12, 0.12), Color(1, 0.3, 0.1), ir, eye, Color(0.08, 0.07, 0.07), true)


# The log store fallen in: the right post snapped and lying, the beam dropped to the ground at that end, the roof
# boards slid down it, a few charred logs left and the rest scattered.
static func _log_store_hell(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_oak_hell")
	var wc: Color = C["board"]
	_box(k, st, Vector3(-2.1, 0.655, -2.97), Vector3(0.07, 1.31, 0.07), wc, Basis(Vector3.UP, PI * 0.5), 0.006, true)
	_box(k, st, Vector3(-0.9, 0.18, -2.97), Vector3(0.07, 0.36, 0.07), wc, Basis(Vector3.UP, PI * 0.5), 0.006, true)
	_box(k, st, Vector3(-0.72, 0.04, -3.18), Vector3(0.07, 0.95, 0.07), wc.darkened(0.1), Basis(Vector3.UP, 0.9) * Basis(Vector3.RIGHT, PI * 0.5), 0.006, true)
	# the beam from the standing post's top down to the ground
	var a := Vector3(-2.1, 1.345, -2.97)
	var b := Vector3(-0.85, 0.06, -3.02)
	var d := (b - a).normalized()
	_box(k, st, (a + b) * 0.5, Vector3(a.distance_to(b) + 0.06, 0.07, 0.08), wc.darkened(0.05), Basis(Vector3.BACK, atan2(d.y, d.x)), 0.006, true)
	_box(k, st, Vector3(-1.23, 1.5, ZTB - 0.025), Vector3(1.94, 0.08, 0.03), wc.darkened(0.05), Basis(), 0.006, true)
	# roof boards: from the ledger down onto the beam (each a little steeper to the right), two slid to the ground
	for i in 5:
		var x := lerpf(-2.05, -1.2, i / 4.0)
		var t := (x - a.x) / (b.x - a.x)
		var by := lerpf(a.y, b.y, t) + 0.05
		var p0 := Vector3(x, 1.555, ZTB - 0.012)
		var p1 := Vector3(x, by, -3.0)
		var dd := (p1 - p0).normalized()
		var ext := p0 + dd * (p0.distance_to(p1) + 0.1)
		var bas := Basis(Vector3.RIGHT, dd.cross(Vector3.RIGHT).normalized(), dd)
		if bas.determinant() < 0.0:
			bas = Basis(Vector3.RIGHT, -dd.cross(Vector3.RIGHT).normalized(), dd)
		_box(k, st, (p0 + ext) * 0.5 + Vector3(0, 0.003 * (i % 2), 0), Vector3(0.2, 0.025, p0.distance_to(ext)), wc.darkened(0.04 * (i % 3)), bas, 0.004, true)
	for i in 2:
		_box(k, st, Vector3(-0.55 + 0.22 * i, 0.016 + 0.026 * i, -3.2 + 0.05 * i), Vector3(0.24, 0.025, 0.5), wc.darkened(0.1), Basis(Vector3.UP, 0.5 + 0.7 * i), 0.004, true)
	# charred logs: a few still stacked at the left, the rest scattered on the ground
	var ps: SurfaceTool = k.st("paint")
	for j in 2:
		for i in 4 - j:
			var x := -2.0 + i * 0.13 + j * 0.065
			k.lathe(ps, [[0.0, 0.0, Color(0.16, 0.1, 0.07)], [0.06, 0.0, C["char"]], [0.06, 0.29, Color(0.16, 0.1, 0.07)], [0.0, 0.29]], 7, F(Vector3(x, 0.062 + j * 0.112, -2.955)), Callable(), _axis(Vector3.BACK))
	for i in 9:
		var yaw := rng.randf() * TAU
		var x := rng.randf_range(-2.1, -0.4)
		var z := rng.randf_range(-3.35, -3.05)
		var ax := Vector3(cos(yaw), 0, sin(yaw))
		k.lathe(ps, [[0.0, 0.0, Color(0.16, 0.1, 0.07)], [0.06, 0.0, C["char"]], [0.06, 0.29, Color(0.16, 0.1, 0.07)], [0.0, 0.29]], 7, F(Vector3(x, 0.058 + 0.012 * (i % 3), z) - ax * 0.145), Callable(), _axis(ax))


# A broken ladder against the back wall, two rungs gone and one hanging.
static func _ladder(k, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("own_oak_hell")
	var col: Color = C["board"].lightened(0.06)
	var foot := Vector3(0, 0.0, -3.22)
	var top := Vector3(0, 4.72, ZTB - 0.04)
	var d := (top - foot).normalized()
	for x: float in [-0.66, -0.3]:
		var a := foot + Vector3(x, 0.02, 0)
		var b := top + Vector3(x + (0.0 if x < -0.5 else 0.0), 0, 0)
		_box(k, st, (a + b) * 0.5, Vector3(0.05, a.distance_to(b), 0.07), col, Basis(Vector3.RIGHT, atan2(d.z, d.y)), 0.006, true)
	var n := 15
	for i in n:
		if i == 5 or i == 9 or i == 10:
			continue
		var p := foot + d * (0.3 + i * 0.3) + Vector3(-0.48, 0.0, 0.0)
		if i == 11:
			_bar(k, st, p + Vector3(-0.17, 0, 0.0), p + Vector3(0.06, -0.24, 0.03), 0.016, col.darkened(0.1), 6)
			continue
		_bar(k, st, p + Vector3(-0.205, 0, 0), p + Vector3(0.205, 0, 0), 0.016, col.darkened(0.06 * (i % 2)), 6)


# The back gutter: still on its brackets at the left, sagging, broken off and hanging down to the ground.
static func _gutter_prof() -> Array:
	var out := []
	for i in 9:
		var a := PI + PI * i / 8.0
		out.append(Vector2(cos(a), sin(a)) * 0.065)
	for i in 9:
		var a := TAU - PI * i / 8.0
		out.append(Vector2(cos(a), sin(a)) * 0.057)
	return out


static func _gutter_hell(k, C: Dictionary) -> void:
	var ir: SurfaceTool = k.st("iron")
	var col: Color = C["metal"]
	var gz := -2.75
	var path := [Vector3(-2.52, 5.06, gz), Vector3(-1.9, 5.04, gz), Vector3(-1.4, 4.98, gz - 0.01), Vector3(-1.15, 4.86, gz - 0.03), Vector3(-0.95, 3.6, gz - 0.12), Vector3(-0.9, 2.2, gz - 0.25), Vector3(-0.92, 0.9, gz - 0.38), Vector3(-1.0, 0.08, gz - 0.48)]
	var ups := []
	for i in path.size():
		var a: Vector3 = path[maxi(i - 1, 0)]
		var b: Vector3 = path[mini(i + 1, path.size() - 1)]
		var dd := (b - a).normalized()
		var s := clampf(-dd.y, 0.0, 1.0)
		var w := Vector3.UP * (1.0 - s) + Vector3.FORWARD * s
		ups.append((w - dd * w.dot(dd)).normalized())
	k.sweep(ir, _gutter_prof(), path.map(func(p: Vector3) -> Vector3: return F(p)), ups, col)
	for x: float in [-2.2, -1.6]:
		var pts := [Vector3(x, 5.22, gz + 0.12), Vector3(x, 5.12, gz + 0.04)]
		for i in 7:
			var a := PI + PI * i / 6.0
			pts.append(Vector3(x, 5.05 + sin(a) * 0.072, gz + cos(a) * 0.072))
		_tube(k, ir, pts, 0.006, col, 5)
	for x: float in [-0.6, 0.0]:
		_tube(k, ir, [Vector3(x, 5.22, gz + 0.12), Vector3(x, 5.12, gz + 0.04), Vector3(x, 5.03, gz - 0.02), Vector3(x + 0.03, 4.98, gz - 0.09)], 0.006, col, 5)


# The roof (front slope sz +1, back -1): a point d up the slope from the eave, at x, h off the slates.
static func _roof_pt(sz: float, d: float, x: float, h: float) -> Vector3:
	return Vector3(x, YE, ZC + sz * HALF) + Vector3(0, RS, -sz * RC) * d + Vector3(0, RC, sz * RS) * h


static func _roof_basis(sz: float, ang: float) -> Basis:
	var n := Vector3(0, RC, sz * RS)
	return Basis(n, ang) * Basis(Vector3.RIGHT, n, Vector3.RIGHT.cross(n))


static func _burnt_hole(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var sz := -1.0
	var d0 := 1.75
	var x0 := -1.45
	var n := 11
	var rim := []
	for i in n:
		var a := TAU * i / n
		var r := rng.randf_range(0.7, 1.0)
		rim.append(Vector2(sin(a) * 0.46 * r, cos(a) * 0.38 * r))
	var c := F(_roof_pt(sz, d0, x0, 0.008))
	var nrm := Vector3(0, RC, sz * RS)
	var P := func(v: Vector2) -> Vector3: return F(_roof_pt(sz, d0 + v.y, x0 + v.x, 0.008))
	for i in n:
		var p: Vector2 = rim[i]
		var q: Vector2 = rim[(i + 1) % n]
		k.tri(st, c, P.call(p * 0.55), P.call(q * 0.55), Color(0.42, 0.1, 0.03), nrm)
		k.quad(st, P.call(p * 0.55), P.call(p), P.call(q), P.call(q * 0.55), Color(0.02, 0.015, 0.015), nrm)
	for dd: float in [-0.1, 0.13]:
		_box(k, k.st("own_oak_hell"), _roof_pt(sz, d0 + dd, x0 + rng.randf_range(-0.03, 0.03), 0.021), Vector3(0.72, 0.022, 0.045), Color(0.42, 0.3, 0.2), _roof_basis(sz, rng.randf_range(-0.05, 0.05)), 0.004, true)
	for i in 11:
		var a := TAU * i / 11.0 + rng.randf_range(-0.15, 0.15)
		var p := Vector2(sin(a) * 0.46, cos(a) * 0.38) * rng.randf_range(0.88, 1.05)
		_box(k, k.st("paint"), _roof_pt(sz, d0 + p.y, x0 + p.x, 0.017 + 0.003 * (i % 3)), Vector3(rng.randf_range(0.1, 0.18), 0.01, rng.randf_range(0.1, 0.2)), C["slate"].lightened(rng.randf_range(0.05, 0.25)), _roof_basis(sz, rng.randf_range(-0.6, 0.6)), 0.002)


# Slates slipped askew on a slope: [up the slope, x, turn].
static func _slipped(k, sz: float, C: Dictionary, rng: RandomNumberGenerator, at: Array) -> void:
	for s: Array in at:
		_box(k, k.st("paint"), _roof_pt(sz, float(s[0]), float(s[1]), 0.013), Vector3(0.2, 0.012, 0.3), C["slate"].lightened(rng.randf_range(0.0, 0.12)), _roof_basis(sz, float(s[2])), 0.002)


# Slates fallen in the grass round the foot (each a little higher than the last: none share a plane).
static func _ground_slates(k, C: Dictionary, rng: RandomNumberGenerator, at: Array) -> void:
	var st: SurfaceTool = k.st("paint")
	var i := 0
	for p: Array in at:
		var bas := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.06, 0.06))
		var sz := Vector3(0.3, 0.012, 0.2) * rng.randf_range(0.55, 1.0)
		_box(k, st, Vector3(p[0], 0.012 + 0.004 * (i % 5), p[1]), sz, C["slate"].darkened(rng.randf_range(0.0, 0.2)), bas, 0.002)
		i += 1


static func _rubble(k, c: Vector3, r: float, C: Dictionary, rng: RandomNumberGenerator, n: int) -> void:
	var st: SurfaceTool = k.st("own_stone_hell")
	for i in n:
		var a := rng.randf() * TAU
		var dd := rng.randf_range(0.0, r)
		var s := rng.randf_range(0.07, 0.13) * (1.0 - dd / r * 0.4)
		var p := c + Vector3(cos(a) * dd, s * 0.45 + (r - dd) * 0.25, sin(a) * dd)
		k.blob(st, F(p), Vector3(s * 1.2, s * 0.8, s), C["stone"] * Color(rng.randf_range(0.8, 1.1), rng.randf_range(0.8, 1.1), rng.randf_range(0.8, 1.1), 1.0), 5, 10, 0.25)
	for i in 2:
		_box(k, k.st("paint"), c + Vector3(rng.randf_range(-0.1, 0.1), r * 0.55 + 0.03 * i, rng.randf_range(-0.1, 0.1)), Vector3(0.2, 0.012, 0.14), C["slate"], Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, 0.4 + 0.3 * i), 0.002)
