# Heavenly / Hellish Castle (base medieval/building_castle_blue: refined_village_a.gd `_castle`: a hexagonal keep with a
# corbelled top stage and a cone, a gatehouse with a stage on it in front, a stepped tower behind, four coned turrets).
# Third pass (note #25, Dec 18), rebuilt from an empty file. The head of the castle set (archery.gd and barracks.gd use
# the family kit at the bottom of this file: banners, rubble, broken merlons, soot, skulls, birds, flowers...).
#   heaven: the citadel of the heavenly host, in perfect order. Banners of sky with a gilt star and gilt bands, hung
#     from gilt rods; gilt hip rolls on the cones, a gilt star finial with a sky-and-gold streamer on the keep and small
#     gilt finials with sky pennants on the turrets. Gardens on the walls: window boxes of white lilies and roses under
#     the keep's windows, planters and little flowering trees on the gatehouse and back terraces, white roses climbing
#     the gatehouse, lily beds at the turrets' feet, two potted rose standards at the gate. Over the gate the host's
#     arms (a sky shield with a gilt star) between two crossed herald trumpets with sky banners; brass lanterns glowing
#     softly either side; a rack of polished spears and white shields with gilt suns by the gate; doves on the merlons.
#   hell: the same citadel stormed and sacked, now a demon hold. A third of the merlons knocked off (jagged stubs, the
#     blocks lying round the foot and on the terraces), the front turret's cone burnt and fallen in (charred rafters and
#     a king post over its open top, slates all round its foot), a burnt hole in the keep's cone, two siege craters in
#     the walls and three ballista bolts still in them, a siege stone lying by the left turret; the gate burnt out (its
#     leaves gone to charred stumps, one lying in front), soot plumes over the gate and windows; the banners torn and
#     scorched (one rod hanging off a bracket, one burnt to a rag), bent and broken finial rods with black rags; the
#     drawbridge chains hanging broken, three skulls on pikes and sharpened stakes at the gate, a sickly lantern,
#     ravens on the broken battlements. (The old horns on every cone and fangs on every merlon are gone.)
# Everything is placed in the builder's own (raw) measures and mapped onto the fitted model by _f.
extends RefCounted

const BK = preload("res://scripts/holy_houses/bird_kit.gd")
const LK = preload("res://scripts/holy_houses/lantern_kit.gd")
const HH = preload("res://scripts/holy_houses.gd")
const RM = preload("res://scripts/refined_models.gd")

const SC := Vector3(0.990847, 1.000629, 0.97559)   # the fit's scale and z offset (x and y offsets are 0)
const OZ := 0.042244
const C30 := 0.8660254
const ASHLAR := 1.0
const DRESSED := 0.2

const KEEP_C := Vector2(-0.15, -0.1)
const GATE_C := Vector2(-0.15, 4.55)     # the gatehouse (r 2.5, to 5.0)
const STAGE_C := Vector2(-0.15, 4.3)     # the stage on it (r 2.0, 5.0 - 11.3)
const BACK_C := Vector2(-0.15, -4.55)    # the stepped tower (r 2.6, to 8.3), its stage (-0.15, -4.7) r 1.9 to 13.6
# the four turrets: centre, battlement height, cone top, windowed faces
const TT := [[Vector2(-4.05, -2.75), 6.4, 10.45, [3, 4]], [Vector2(4.05, 1.65), 6.4, 10.45, [0, 1]], [Vector2(-4.05, 1.65), 8.8, 12.85, [2, 3]], [Vector2(4.05, -2.75), 8.8, 12.85, [0, 5]]]
const RUIN := 1   # the turret whose cone burnt and fell in (front right)
# every battlement: centre, radius, parapet foot, wall, merlon, overhang, merlons a side
const BATT := [
	[Vector2(-0.15, -0.1), 3.32, 18.55, 0.38, 0.38, 0.0, 3],   # the keep
	[Vector2(-0.15, 4.55), 2.5, 5.0, 0.26, 0.26, 0.14, 2],     # the gatehouse
	[Vector2(-0.15, 4.3), 2.0, 11.3, 0.4, 0.4, 0.14, 2],       # the stage on it
	[Vector2(-0.15, -4.55), 2.6, 8.3, 0.35, 0.35, 0.14, 2],    # the stepped tower
	[Vector2(-0.15, -4.7), 1.9, 13.6, 0.4, 0.4, 0.14, 2],
	[Vector2(-4.05, -2.75), 1.75, 6.4, 0.4, 0.4, 0.14, 2],
	[Vector2(4.05, 1.65), 1.75, 6.4, 0.4, 0.4, 0.14, 2],
	[Vector2(-4.05, 1.65), 1.75, 8.8, 0.4, 0.4, 0.14, 2],
	[Vector2(4.05, -2.75), 1.75, 8.8, 0.4, 0.4, 0.14, 2],
]
# the base's banners: centre, radius, face, top, length (hung 5 cm off the face, rod at top + 0.05, half width 0.38)
const BANNERS := [[Vector2(-0.15, -0.1), 3.0, 0, 12.6, 2.4], [Vector2(-0.15, -0.1), 3.0, 2, 12.6, 2.4], [Vector2(-0.15, 4.55), 2.5, 0, 4.4, 1.9],
	[Vector2(-0.15, 4.55), 2.5, 2, 4.4, 1.9], [Vector2(-4.05, 1.65), 1.75, 2, 7.6, 1.8], [Vector2(4.05, -2.75), 1.75, 0, 7.6, 1.8]]
const DOOR_HW := 0.72
const DOOR_TOP := 2.7
const DOOR_IN := 0.2      # just in front of the gate leaves (and their ring), behind the gatehouse's front face

const GOLD := Color(0.96, 0.8, 0.42)
const WHITE := Color(0.97, 0.96, 0.93)
const SKY := Color(0.42, 0.64, 0.92)
const AZURE := Color(0.27, 0.47, 0.84)
const STEEL := Color(0.82, 0.84, 0.88)
const BONE := Color(0.82, 0.77, 0.66)
const IRON := Color(0.13, 0.11, 0.1)
const RUST := Color(0.3, 0.15, 0.08)
const CHAR := Color(0.07, 0.055, 0.05)
const CHAR2 := Color(0.14, 0.1, 0.08)
const OXBLOOD := Color(0.4, 0.07, 0.05)
const BLACKCLOTH := Color(0.1, 0.085, 0.08)
const LEAF := Color(0.27, 0.5, 0.22)
const LEAF2 := Color(0.34, 0.58, 0.27)
const PETAL := Color(0.99, 0.98, 0.95)
const CREAM := Color(0.98, 0.93, 0.78)
const SOIL := Color(0.3, 0.21, 0.14)
const DEAD := Color(0.22, 0.15, 0.1)
const SLATE_H := Color(0.16, 0.14, 0.14)
const GREY := Color(0.6, 0.6, 0.57)

static var _cache := {}


static func _f(p: Vector3) -> Vector3:
	return Vector3(p.x * SC.x, p.y * SC.y, p.z * SC.z + OZ)


static func F() -> Callable:
	return func(p: Vector3) -> Vector3: return _f(p)


static func _dir(deg: float) -> Vector3:
	return Vector3(cos(deg_to_rad(deg)), 0.0, sin(deg_to_rad(deg)))


# A hex face: [the middle of face j at height y, out off it by `off` (raw), along it (right as seen from outside), out]
static func _hf(c: Vector2, r: float, j: int, y: float, off := 0.0, along := 0.0) -> Array:
	var o := _dir(30.0 + 60.0 * j)
	var u := Vector3.UP.cross(o)
	return [Vector3(c.x, y, c.y) + o * (r * C30 + off) + u * along, u, o]


static func _hp(c: Vector2, r: float, j: int, y: float, off := 0.0, along := 0.0) -> Vector3:
	return _hf(c, r, j, y, off, along)[0]


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7301 + (0 if hv else 50) + look * 7
	if hv:
		_heaven(k, look, rng)
	else:
		_hell(k, look, rng)


# ================================================================ heaven

static func _heaven(k, look: int, rng: RandomNumberGenerator) -> void:
	var f := F()
	for b: Array in BANNERS:
		var h := _hf(b[0], b[1], b[2], float(b[3]) + 0.05, 0.05)
		kit_banner(k, f, h[0], h[1], h[2], 0.38, float(b[4]), true, look, rng)
	# finials: a gilt star over the keep with a streamer, small gilt finials with sky pennants on the turrets
	kit_finial(k, f, Vector3(KEEP_C.x, 23.2, KEEP_C.y), 1.0, true, look)
	for t: Array in TT:
		kit_finial(k, f, Vector3((t[0] as Vector2).x, float(t[2]), (t[0] as Vector2).y), 0.62, false, look)
	_holy_gate(k, look, rng)
	# window boxes under the keep's and the turrets' windows
	for j: int in [0, 2]:
		kit_window_box(k, f, _hp(KEEP_C, 3.0, j, 2.6), _dir(30.0 + 60.0 * j), 0.78, true, rng)
	kit_window_box(k, f, _hp(TT[1][0], 1.75, 1, 4.1), Vector3.BACK, 0.62, true, rng)
	kit_window_box(k, f, _hp(TT[2][0], 1.75, 2, 6.5), _dir(150.0), 0.62, true, rng)
	# garlands of white roses swagged under the battlements of the gatehouse, its stage and the front turrets
	for e: Array in [[GATE_C, 2.5, 0, 5.12, 0.14], [GATE_C, 2.5, 1, 5.12, 0.14], [GATE_C, 2.5, 2, 5.12, 0.14], [STAGE_C, 2.0, 1, 11.42, 0.14],
			[TT[1][0], 1.75, 1, 6.52, 0.14], [TT[1][0], 1.75, 0, 6.52, 0.14], [TT[2][0], 1.75, 1, 8.92, 0.14], [TT[2][0], 1.75, 2, 8.92, 0.14]]:   # (none on the keep, 19 m up: triangles)
		var w := float(e[1]) * 0.5 * 0.86
		var h := _hf(e[0], e[1], e[2], e[3], float(e[4]) + 0.07)
		kit_swag(k, f, (h[0] as Vector3) - (h[1] as Vector3) * w, (h[0] as Vector3) + (h[1] as Vector3) * w, h[2], 0.32, rng)
	# white roses up the gatehouse's sides
	var h0 := _hf(GATE_C, 2.5, 0, 0.0, 0.0, -0.85)
	kit_climber(k, f, h0[0], h0[1], h0[2], 3.3, 0.36, true, rng)
	var h2 := _hf(GATE_C, 2.5, 2, 0.0, 0.0, -0.8)
	kit_climber(k, f, h2[0], h2[1], h2[2], 3.0, 0.36, true, rng)
	# lily beds at the front turrets' feet
	for e: Array in [[TT[1][0], 1], [TT[2][0], 1]]:
		var h := _hf(e[0], 1.91, e[1], 0.0, 0.22)
		kit_lily_bed(k, f, h[0], h[1], h[2], 0.55, 3, rng)
	# terrace gardens: planters along the gatehouse's front terrace and the stepped tower's back terrace
	_planter(k, f, Vector3(-0.15, 5.0, 6.3), Vector3.RIGHT, Vector3.BACK, 0.9, rng)
	_planter(k, f, Vector3(-0.15, 8.3, -6.5), Vector3.LEFT, Vector3.FORWARD, 1.3, rng)
	for sx: float in [-1.0, 1.0]:
		kit_tree(k, f, Vector3(-0.15 + sx * 0.75, 5.0, 6.3), 0.8, rng)
	# polished arms by the gate (the gatehouse's left face)
	var ar := _hf(GATE_C, 2.5, 2, 0.0, 0.2, 0.62)
	kit_arms(k, f, ar[0], ar[1], ar[2], true, look, rng)
	# doves on the gatehouse's front merlons and a turret's
	var gm := _merlons(BATT[1])
	for e: Array in [[gm, 1, 0, 0.0], [gm, 1, 1, 0.7], [_merlons(BATT[6]), 1, 0, 2.6]]:
		var m: Dictionary = _pick(e[0], e[1], e[2])
		kit_bird(k, f, m["top"] + Vector3.UP * 0.004, _dir(90.0 + float(e[3]) * 40.0), 1.3, false)


# The gate: the host's arms over it (a sky shield with a gilt star, its rim gilt) between two gilt herald trumpets
# crossed behind it with sky banners hanging from them; brass lanterns either side, two potted rose standards.
static func _holy_gate(k, look: int, rng: RandomNumberGenerator) -> void:
	var f := F()
	var h := _hf(GATE_C, 2.5, 1, 0.0)
	var o: Vector3 = h[0]
	var u: Vector3 = h[1]
	var n: Vector3 = h[2]
	var c := o + Vector3.UP * 3.95
	var g: SurfaceTool = k.st("gilt")
	for sd: float in [-1.0, 1.0]:
		# a trumpet: a long gilt tube from the mouthpiece (low, outside) up across to the bell (high, the other side)
		var a := c + u * sd * 0.78 - Vector3.UP * 0.62 + n * 0.05
		var b := c - u * sd * 0.72 + Vector3.UP * 0.6 + n * 0.05
		var d := (b - a).normalized()
		k.bar(g, f.call(a), f.call(b), 0.022, GOLD, 8)
		# (Dec 20: the bell's inside runs down to a point, a closed throat: it ended in an open ring you saw the backs through)
		k.lathe(g, [[0.022, 0.0, GOLD], [0.03, 0.12], [0.06, 0.22], [0.13, 0.28], [0.12, 0.285], [0.0, 0.22]], 10, f.call(b - d * 0.005), Callable(), kit_axis(d))
		k.lathe(g, [[0.0, -0.04, GOLD], [0.03, -0.04], [0.02, 0.0], [0.022, 0.02]], 8, f.call(a), Callable(), kit_axis(d))
		# its banner, hung from two rings below the tube
		var p0 := a.lerp(b, 0.35) + n * 0.012
		var p1 := a.lerp(b, 0.62) + n * 0.012
		var pc := (p0 + p1) * 0.5
		var w := (p1 - p0).length() * 0.5
		var tu := (p1 - p0).normalized()
		if tu.dot(u) < 0.0:
			tu = -tu
		for q: Vector3 in [p0, p1]:
			k.torus(g, f.call(q - Vector3.UP * 0.005), tu, 0.03, 0.006, GOLD, 10, 4)
		var top := pc - Vector3.UP * 0.03
		kit_cloth(k, f, top, tu, n, w, 0.42, AZURE if look == 1 else SKY, [[0.03, 0.06, GOLD]], rng, 0.0, 0.0)
		kit_star(k, f, top - Vector3.UP * 0.22 + n * 0.02, u, n, 0.08, WHITE if look == 1 else GOLD, k.st("paint" if look == 1 else "gilt"))
	# the shield over them
	var sh := []
	for e: Vector2 in [Vector2(-0.4, 0.42), Vector2(0.4, 0.42), Vector2(0.4, 0.02), Vector2(0.33, -0.22), Vector2(0.2, -0.4), Vector2(0.0, -0.5), Vector2(-0.2, -0.4), Vector2(-0.33, -0.22), Vector2(-0.4, 0.02)]:
		sh.append(c + u * e.x + Vector3.UP * e.y)
	kit_slab(k, f, sh, n, 0.065, 0.11, AZURE if look == 1 else SKY, k.st("paint"))
	var rim := []
	for p: Vector3 in sh:
		rim.append(f.call(p + n * 0.112))
	rim.append(rim[0])
	k.tube(g, rim, 0.016, GOLD, 5)
	kit_star(k, f, c + Vector3.UP * 0.02 + n * 0.116, u, n, 0.22, GOLD, g)
	# lanterns on brackets either side of the gate
	for sd: float in [-1.0, 1.0]:
		kit_lantern(k, f, o + u * sd * 1.0 + Vector3.UP * 2.55, n, true, rng)
	# potted rose standards either side of the gate
	for sd: float in [-1.0, 1.0]:
		kit_standard(k, f, o + u * sd * 1.08 + n * 0.32, rng)


# A long stone planter on a terrace: a white trough with a gilt band, white flowering shrubs and lilies in it.
static func _planter(k, f: Callable, c: Vector3, u: Vector3, n: Vector3, ln: float, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var b := Basis(u, Vector3.UP, n)
	# (Dec 20: closed underneath; the soil quad that lay inside it, under its top and never seen, went: it was an open
	# sheet whose back showed from below)
	kit_box(k, p, f.call(c + Vector3.UP * 0.15), Vector3(ln, 0.3, 0.26), Color(0.95, 0.94, 0.9), b, true)
	k.cbox(k.st("gilt"), f.call(c + Vector3.UP * 0.25), Vector3(ln + 0.012, 0.03, 0.272), 0.004, GOLD, b)
	var nb := int(ln / 0.3)
	for i in nb:
		var x := (float(i) + 0.5) / nb - 0.5
		var q := c + Vector3.UP * 0.3 + u * x * ln * 0.9
		kit_shrub(k, f, q, 0.17, rng)
		if i % 2 == 0:
			kit_lily(k, f, q + n * 0.06 + u * 0.12, rng.randf_range(0.3, 0.4), (n + u * rng.randf_range(-0.3, 0.3)).normalized(), rng)


# ================================================================ hell

static func _hell(k, look: int, rng: RandomNumberGenerator) -> void:
	var f := F()
	# torn, scorched banners: [tear, rod broken off one bracket, length kept]
	var how := [[0.55, false, 1.0], [0.45, true, 1.0], [0.8, false, 0.8], [0.95, false, 0.3], [0.5, false, 1.0], [0.6, false, 0.9]]
	for i in BANNERS.size():
		var b: Array = BANNERS[i]
		var h := _hf(b[0], b[1], b[2], float(b[3]) + 0.05, 0.05)
		kit_banner(k, f, h[0], h[1], h[2], 0.38, float(b[4]) * float(how[i][2]), false, look, rng, float(how[i][0]), bool(how[i][1]))
	# broken merlons: stubs where they stood, their blocks below
	for bi in BATT.size():
		for m: Dictionary in _gone(bi):
			kit_stub(k, f, m["q"], m["y0"], float(BATT[bi][4]), look, rng)
	_ruined_turret(k, look, rng)
	_cone_hole(k, rng)
	# finials: the keep's rod bent over with a black rag; the turrets' snapped or bent
	kit_bent_rod(k, f, Vector3(KEEP_C.x, 23.2, KEEP_C.y), 1.0, 0.7, true, rng)
	kit_bent_rod(k, f, Vector3(TT[0][0].x, 10.45, TT[0][0].y), 0.6, 0.15, false, rng)
	kit_bent_rod(k, f, Vector3(TT[2][0].x, 12.85, TT[2][0].y), 0.62, 0.9, true, rng)
	kit_bent_rod(k, f, Vector3(TT[3][0].x, 12.85, TT[3][0].y), 0.6, 0.35, false, rng)
	_hell_gate(k, look, rng)
	# siege damage: craters, bolts, a siege stone
	var c1 := _hf(KEEP_C, 3.0, 0, 8.3, 0.0, -0.75)
	kit_crater(k, f, c1[0], c1[1], c1[2], 0.5, look, rng)
	var c2 := _hf(STAGE_C, 2.0, 2, 8.9, 0.0, 0.3)
	kit_crater(k, f, c2[0], c2[1], c2[2], 0.38, look, rng)
	var c3 := _hf(BACK_C, 2.6, 4, 4.6, 0.0, 0.5)
	kit_crater(k, f, c3[0], c3[1], c3[2], 0.45, look, rng)
	for e: Array in [[KEEP_C, 3.0, 2, 10.6, 0.55], [GATE_C, 2.5, 0, 3.9, 0.8], [TT[2][0], 1.75, 1, 4.6, -0.3], [BACK_C, 2.6, 3, 6.2, -0.6]]:
		var h := _hf(e[0], e[1], e[2], e[3], 0.0, e[4])
		kit_bolt(k, f, h[0], ((h[2] as Vector3) - Vector3.UP * 0.28 + (h[1] as Vector3) * 0.22).normalized(), 1.25)
	var sb := _hp(TT[2][0], 1.91, 2, 0.0, 0.45, 0.3)
	k.blob(k.st("own_stone_hell"), f.call(sb + Vector3.UP * 0.3), Vector3(0.36, 0.33, 0.35), _stone(look, DRESSED).darkened(0.1), 7, 12, 0.12)
	kit_rubble(k, f, sb + Vector3.UP * 0.01, Vector3.RIGHT * 0.7, Vector3.BACK * 0.5, 10, look, rng)
	# rubble round the foot, under the broken battlements
	for e: Array in [[GATE_C, 2.5, 0, 0.55, 0.9], [GATE_C, 2.5, 2, 0.5, -0.7], [TT[1][0], 1.91, 0, 0.3, 0.0], [TT[1][0], 1.91, 5, 0.3, 0.2],
			[TT[1][0], 1.91, 1, 0.3, 0.5], [TT[3][0], 1.91, 0, 0.3, 0.0], [TT[0][0], 1.91, 3, 0.3, 0.0], [BACK_C, 2.76, 4, 0.3, -0.5],
			[TT[2][0], 1.91, 3, 0.3, 0.3], [KEEP_C, 3.16, 0, 0.25, 0.6]]:
		var h := _hf(e[0], e[1], e[2], 0.0, e[3], e[4])
		kit_rubble(k, f, h[0] + Vector3.UP * 0.005, (h[1] as Vector3) * 0.75, (h[2] as Vector3) * 0.32, 12, look, rng, true)
	# rubble on the gatehouse terrace and the back terrace (fallen off the keep and the stage above)
	kit_rubble(k, f, Vector3(0.55, 5.005, 6.25), Vector3.RIGHT * 0.45, Vector3.BACK * 0.15, 8, look, rng)
	kit_rubble(k, f, Vector3(-0.8, 8.305, -6.5), Vector3.RIGHT * 0.45, Vector3.BACK * 0.12, 7, look, rng)
	# soot over the keep's windows and its door onto the stage, over the stage's window
	for e: Array in [[KEEP_C, 3.0, 0, 3.7, 1.6], [KEEP_C, 3.0, 2, 7.5, 1.8], [KEEP_C, 3.0, 0, 11.0, 2.2], [KEEP_C, 3.0, 1, 13.4, 2.6],
			[STAGE_C, 2.0, 1, 8.5, 1.8], [KEEP_C, 3.32, 1, 18.2, 0.9], [TT[2][0], 1.75, 2, 7.5, 1.1], [KEEP_C, 3.0, 4, 3.7, 1.6], [BACK_C, 2.6, 4, 6.4, 1.4]]:
		var h := _hf(e[0], e[1], e[2], e[3])
		kit_soot(k, f, h[0], h[1], h[2], 0.5, float(e[4]), 0.85)
	# ravens on the broken battlements
	for e: Array in [[1, 1, 110.0], [2, 0, 40.0], [7, 2, 160.0]]:
		var m := _standing(e[0], e[1])
		if not m.is_empty():
			kit_bird(k, f, (m["top"] as Vector3) + Vector3.UP * 0.004, _dir(e[2]), 1.5, true)


# The gate, burnt out: the leaves gone to charred stumps on their hinges, black behind, the right leaf lying in front;
# soot up the face over it; the drawbridge chains hanging broken; skulls on pikes and sharpened stakes either side, a
# sickly lantern askew on its bracket.
static func _hell_gate(k, look: int, rng: RandomNumberGenerator) -> void:
	var f := F()
	var h := _hf(GATE_C, 2.5, 1, 0.0)
	var o: Vector3 = h[0]
	var u: Vector3 = h[1]
	var n: Vector3 = h[2]
	var p: SurfaceTool = k.st("paint")
	# the dark behind (the arch's outline, 3 mm in front of the old leaves)
	var back := o - n * (DOOR_IN - 0.003)
	var arch := []
	arch.append(back - u * (DOOR_HW - 0.01))
	arch.append(back + u * (DOOR_HW - 0.01))
	var spring := DOOR_TOP - DOOR_HW
	for i in 13:
		var a := float(i) / 12.0 * PI
		arch.append(back + u * cos(a) * (DOOR_HW - 0.01) + Vector3.UP * (spring + sin(a) * (DOOR_HW - 0.01)))
	var fa := []
	for q: Vector3 in arch:
		fa.append(f.call(q))
	for i in range(2, fa.size() - 1):
		k.tri(p, fa[0], fa[i], fa[i + 1], Color(0.02, 0.015, 0.015), n)
	k.tri(p, fa[0], fa[1], fa[2], Color(0.02, 0.015, 0.015), n)
	# the left leaf's charred stumps: boards burnt off at ragged heights, their iron straps bent
	var bw := 0.115
	for i in 6:
		var x := -DOOR_HW + 0.02 + bw * (float(i) + 0.5)
		var top := rng.randf_range(0.35, 1.6) * (1.0 - 0.25 * float(i) / 6.0)
		var bc := back + n * 0.03 + u * x + Vector3.UP * top * 0.5
		k.board(p, f.call(bc), Vector3(bw - 0.008, top, 0.05), CHAR2.lerp(CHAR, rng.randf()), Basis(u, Vector3.UP, n).rotated(n, rng.randf_range(-0.03, 0.03)), 0.006)
		k.cbox(p, f.call(bc + Vector3.UP * (top * 0.5 - 0.02) + n * 0.002), Vector3(bw - 0.002, 0.05, 0.052), 0.01, Color(0.03, 0.025, 0.02), Basis(u, Vector3.UP, n))
	var ir: SurfaceTool = k.st("iron")
	for yy: float in [0.3, 1.25]:
		var a := back + n * 0.062 - u * (DOOR_HW - 0.03) + Vector3.UP * yy
		var pts := [f.call(a), f.call(a + u * 0.35), f.call(a + u * 0.55 + n * 0.08 - Vector3.UP * 0.12), f.call(a + u * 0.62 + n * 0.16 - Vector3.UP * 0.3)]
		k.tube(ir, pts, 0.012, RUST, 5)
	# the right leaf, fallen out onto the ground, burnt along its top, propped on rubble
	var lf := o + n * 0.28 + u * 0.12 + Vector3.UP * 0.04
	var tilt := Basis(u, Vector3.UP, n).rotated(u, PI * 0.5 - 0.1).rotated(Vector3.UP, 0.16)
	var far := 0.0
	for i in 6:
		var x := (float(i) - 2.5) * bw
		var ln := rng.randf_range(1.15, 1.6)
		far = maxf(far, ln)
		k.board(p, f.call(lf + tilt * Vector3(x, ln * 0.5, 0.0)), Vector3(bw - 0.008, ln, 0.05), CHAR2.lerp(CHAR, rng.randf() * 0.6), tilt, 0.006)
		k.cbox(p, f.call(lf + tilt * Vector3(x, ln - 0.02, 0.0)), Vector3(bw - 0.004, 0.05, 0.052), 0.01, Color(0.03, 0.025, 0.02), tilt)
	for yy: float in [0.3, 1.0]:
		k.cbox(ir, f.call(lf + tilt * Vector3(0.0, yy, 0.032)), Vector3(0.66, 0.06, 0.012), 0.003, RUST, tilt)
	kit_rubble(k, f, o + n * (0.3 + far) + u * 0.12, u * 0.35, n * 0.15, 6, look, rng)
	kit_rubble(k, f, o + n * 0.6 - u * 0.95, u * 0.3, n * 0.25, 7, look, rng)
	# soot up the face over the gate
	kit_soot(k, f, o + Vector3.UP * DOOR_TOP, u, n, 0.9, 2.2, 1.0)
	# the drawbridge chains: from eye bolts over the gate, snapped, one hanging, one in the dirt
	var e1 := o + u * 1.0 + Vector3.UP * 3.9
	var e2 := o - u * 1.0 + Vector3.UP * 3.9
	kit_eye(k, f, e1, n)
	kit_eye(k, f, e2, n)
	kit_chain(k, f, [e1 + n * 0.08, e1 + n * 0.1 - Vector3.UP * 1.2, e1 + n * 0.12 - Vector3.UP * 2.2])
	kit_chain(k, f, [e2 + n * 0.08, e2 + n * 0.12 - Vector3.UP * 1.1, e2 + n * 0.16 - Vector3.UP * 2.0])
	kit_chain(k, f, [o - u * 0.95 + n * 0.3 + Vector3.UP * 0.02, o - u * 0.7 + n * 0.75 + Vector3.UP * 0.02, o - u * 0.2 + n * 0.85 + Vector3.UP * 0.02])
	# skulls on pikes and sharpened stakes either side of the approach
	kit_pike(k, f, o - u * 1.45 + n * 0.35, 2.1, n + u * 0.2, rng)
	kit_pike(k, f, o - u * 1.9 + n * 0.1, 1.75, n + u * 0.3, rng)
	kit_pike(k, f, o + u * 1.5 + n * 0.3, 1.95, n - u * 0.2, rng)
	for sd: float in [-1.0, 1.0]:
		for i in 3:
			var at := o + u * sd * (1.15 + 0.22 * i) + n * (0.12 + 0.05 * i)
			kit_stake(k, f, at, (n * 0.75 + Vector3.UP + u * sd * 0.15).normalized(), 1.0 - 0.1 * i)
	kit_lantern(k, f, o + u * 1.0 + Vector3.UP * 2.55, n, false, rng)


# The front right turret: its cone burnt and fallen in. The open top shows a charred floor and ash, a king post and
# rafters standing up broken out of it; the slates lie all round its foot.
static func _ruined_turret(k, look: int, rng: RandomNumberGenerator) -> void:
	var f := F()
	var t: Array = TT[RUIN]
	var c: Vector2 = t[0]
	var y: float = t[1]
	var c3 := Vector3(c.x, y, c.y)
	var p: SurfaceTool = k.st("paint")
	# the charred floor (the drum's top, 6 mm over it) and ash heaps
	var ring := []
	for i in 6:
		ring.append(f.call(c3 + _dir(60.0 * i) * 1.58 + Vector3.UP * 0.006))
	for i in range(1, 5):
		k.tri(p, ring[0], ring[i], ring[i + 1], Color(0.05, 0.04, 0.035), Vector3.UP)
	for i in 4:
		var a := rng.randf() * TAU
		k.blob(p, f.call(c3 + Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.3, 0.9) + Vector3.UP * 0.01), Vector3(rng.randf_range(0.2, 0.35), 0.07, rng.randf_range(0.15, 0.3)), Color(0.12, 0.11, 0.1), 4, 9, 0.3)
	# the king post, burnt off; rafters from the wall plate up toward it, broken short
	var kp := c3 + Vector3.UP * 1.25
	k.board(p, f.call(c3 + Vector3.UP * 0.62), Vector3(0.14, 1.24, 0.14), CHAR, Basis(Vector3.UP, 0.4), 0.01)
	k.cbox(p, f.call(kp + Vector3.UP * 0.02), Vector3(0.15, 0.06, 0.15), 0.02, Color(0.02, 0.02, 0.02), Basis(Vector3.UP, 0.4).rotated(Vector3.RIGHT, 0.2))
	for i in 6:
		if i == 2:
			continue
		var a := 60.0 * i + 15.0
		var foot := c3 + _dir(a) * 1.45 + Vector3.UP * 0.45
		var dr := (kp + Vector3.UP * 1.6 - foot).normalized()
		var ln := rng.randf_range(0.7, 1.5)
		var mid := foot + dr * ln * 0.5
		var x := dr
		var z := _dir(a).cross(Vector3.UP).normalized()
		var yb := z.cross(x).normalized()
		k.board(p, f.call(mid), Vector3(ln, 0.13, 0.08), CHAR.lerp(CHAR2, rng.randf() * 0.5), Basis(x, yb, z), 0.01)
	# a fallen rafter lying across the parapet
	k.board(p, f.call(c3 + Vector3(0.3, 0.55, 0.9)), Vector3(1.9, 0.12, 0.08), CHAR, Basis(Vector3.UP, 0.5).rotated(Vector3.BACK, 0.12), 0.01)
	# soot up the battlement's inside and out over the windows
	for j: int in [0, 1]:
		var h := _hf(c, 1.75, j, 5.1)
		kit_soot(k, f, h[0], h[1], h[2], 0.45, 1.3, 0.9)
	# the slates all round its foot
	for i in 36:
		var a := deg_to_rad(rng.randf_range(-80.0, 100.0))
		var r := rng.randf_range(1.95, 2.25)
		var at := Vector3(c.x + cos(a) * r, 0.006, c.y + sin(a) * r)
		kit_box(k, p, f.call(at), Vector3(rng.randf_range(0.14, 0.26), 0.01, rng.randf_range(0.1, 0.2)), SLATE_H.lightened(rng.randf_range(0.0, 0.15)),
			Basis(Vector3.UP, rng.randf() * TAU).rotated(Vector3.RIGHT, rng.randf_range(-0.08, 0.08)), true)   # (tilted: an edge stands off the ground, Dec 20)


# A burnt hole through the keep's cone (its front right face): dark, the charred battens across it, broken slates.
static func _cone_hole(k, rng: RandomNumberGenerator) -> void:
	var f := F()
	var c := Vector3(KEEP_C.x, 0.0, KEEP_C.y)
	var y0 := 19.0 + 4.2 * 0.1
	var apex := Vector3(KEEP_C.x, 23.2, KEEP_C.y)
	var k0 := c + _dir(0.0) * 3.0 * 0.94 + Vector3.UP * y0
	var k1 := c + _dir(60.0) * 3.0 * 0.94 + Vector3.UP * y0
	var nrm := (k1 - k0).cross(apex - k0).normalized()
	if nrm.dot(_dir(30.0)) < 0.0:
		nrm = -nrm
	var pt := func(s: float, t: float, off: float) -> Vector3: return k0.lerp(k1, s).lerp(apex, t) + nrm * off
	var p: SurfaceTool = k.st("paint")
	var hole := []
	for i in 10:
		var a := TAU * i / 10.0
		var rr := rng.randf_range(0.75, 1.0)
		hole.append(f.call(pt.call(0.5 + cos(a) * 0.17 * rr / maxf(1.0 - 0.3, 0.1), 0.3 + sin(a) * 0.12 * rr, 0.008)))
	var hc: Vector3 = f.call(pt.call(0.5, 0.3, 0.008))
	for i in 10:
		k.tri(p, hc, hole[i], hole[(i + 1) % 10], Color(0.03, 0.025, 0.02), nrm)
	var along := (k1 - k0).normalized()
	var up := nrm.cross(along).normalized()
	for t: float in [0.22, 0.3, 0.38]:
		var m: Vector3 = pt.call(0.5 + rng.randf_range(-0.04, 0.04), t, 0.03)
		k.board(p, f.call(m), Vector3(rng.randf_range(0.7, 1.1), 0.05, 0.035), CHAR, Basis(along, up, nrm), 0.005)
	for i in 9:
		var a := rng.randf() * TAU
		var m: Vector3 = pt.call(0.5 + cos(a) * rng.randf_range(0.2, 0.3), 0.3 + sin(a) * rng.randf_range(0.12, 0.17), 0.02)
		kit_box(k, p, f.call(m), Vector3(0.22, 0.012, 0.3), SLATE_H.lightened(rng.randf_range(0.0, 0.1)), Basis(along, nrm, up).rotated(nrm, rng.randf_range(-0.6, 0.6)))


# ================================================================ the battlements (raw)

# The merlons of battlement b, as the builder lays them: [{q: foot outline (4 Vector2), y0: foot, top: coping top centre,
# side, j}], `per` to a side, n = 6 (a0 0) here; kit_merlons is the general one.
static func _merlons(b: Array) -> Array:
	return kit_merlons(b[0], float(b[1]), 6, 0.0, float(b[2]), 0.3, float(b[3]), float(b[4]), int(b[6]), float(b[5]))


# A merlon of battlement bi on `side` that still stands in hell ({} if none).
static func _standing(bi: int, side: int) -> Dictionary:
	var gone := _gone(bi)
	for m: Dictionary in _merlons(BATT[bi]):
		if int(m["side"]) != side:
			continue
		var hit := false
		for g: Dictionary in gone:
			if int(g["side"]) == side and int(g["j"]) == int(m["j"]):
				hit = true
		if not hit:
			return m
	return {}


static func _pick(ms: Array, side: int, j: int) -> Dictionary:
	for m: Dictionary in ms:
		if int(m["side"]) == side and int(m["j"]) == j:
			return m
	return ms[0]


# The merlons knocked off battlement bi (the same every time: its own seed): the front and the keep worst.
static func _gone(bi: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 911 + bi * 31
	var out := []
	var p: float = [0.4, 0.45, 0.35, 0.3, 0.3, 0.35, 0.0, 0.35, 0.3][bi]
	for m: Dictionary in _merlons(BATT[bi]):
		var front := int(m["side"]) in [0, 1, 2]
		if rng.randf() < p * (1.3 if front else 0.8):
			out.append(m)
	if bi == RUIN + 5:
		var ms := _merlons(BATT[bi])
		for i in ms.size():
			if i % 3 != 1:
				out.append(ms[i])
	return out


# ================================================================ the built castle

# Heaven and hell: the plain castle's finials (rods, orbs, pennants) and banners (cloth and rods) go: the new ones stand
# there. Heaven: the hip rolls turn gilt. Hell: the knocked-off merlons go from the stone; the ruined turret's cone, its
# eave and hip rolls go.
static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var tops := [Vector3(KEEP_C.x, 23.2, KEEP_C.y)]
	for t: Array in TT:
		tops.append(Vector3((t[0] as Vector2).x, float(t[2]), (t[0] as Vector2).y))
	var rods := []
	for b: Array in BANNERS:
		var h := _hf(b[0], b[1], b[2], float(b[3]) + 0.05, 0.05)
		rods.append([(h[0] as Vector3) - (h[1] as Vector3) * 0.47, (h[0] as Vector3) + (h[1] as Vector3) * 0.47])
	var keep_iron := func(c: Vector3) -> bool:
		for a: Vector3 in tops:
			if c.y > a.y - 0.3 and Vector2(c.x - a.x, c.z - a.z).length() < 0.2:
				return false
		for r: Array in rods:
			if kit_seg_dist(c, r[0], r[1]) < 0.1:
				return false
		return true
	var gone := []
	if not hv:
		for bi in BATT.size():
			gone.append_array(_gone(bi))
	var rc: Vector2 = TT[RUIN][0]
	var ry: float = TT[RUIN][1]
	var off_ruin := func(c: Vector3) -> bool: return not (c.y > ry + 0.1 and Vector2(c.x - rc.x, c.z - rc.y).length() < 1.85)
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not (mi.mesh is ArrayMesh) or String(mi.name).begins_with("Ornament"):
			continue
		match String(mi.name):
			"Gold", "Canvas":
				mi.get_parent().remove_child(mi)
				mi.free()
			"Iron":
				mi.mesh = kit_remesh(_cache, mi.mesh, "iron", hv, look, keep_iron, Callable())
			"Lead":
				if hv:
					mi.mesh = kit_remesh(_cache, mi.mesh, "lead", hv, look, Callable(), func(c: Color) -> Color: return Color(GOLD.r, GOLD.g, GOLD.b, c.a))
					mi.material_override = HH._mat("gilt")
				else:
					mi.mesh = kit_remesh(_cache, mi.mesh, "lead", hv, look, off_ruin, Callable())
			"Slate":
				if not hv:
					mi.mesh = kit_remesh(_cache, mi.mesh, "slate", hv, look, off_ruin, Callable())
			"Stone":
				if not hv:
					mi.mesh = kit_remesh(_cache, mi.mesh, "stone", hv, look, kit_merlon_keep(gone), Callable())


static func material(bucket: String) -> Material:
	return kit_material(bucket)


# ================================================================================================================
# The castle set's family kit (archery.gd and barracks.gd use it too). Every function takes f: the map from the
# caller's builder (raw) space to the fitted model, and raw points; what it draws is mapped through f.
# ================================================================================================================

static var _mats := {}
static func kit_material(bucket: String) -> Material:
	if _mats.has(bucket):
		return _mats[bucket]
	var RV: GDScript = load("res://scripts/refined_village_a.gd")
	var m: Material
	match bucket:
		"own_stone_hell":
			m = HH.cond_mat(RV._mat("stone"), 1.0)
		"own_stone_holy":
			m = HH.cond_mat(RV._mat("stone"), -1.0)
		"own_oak_hell":
			m = HH.cond_mat(RV._mat("oak"), 1.0)
		"own_oak_holy":
			m = HH.cond_mat(RV._mat("oak"), -1.0)
		"own_glow_holy":
			m = RM._glow(Color(1.0, 0.84, 0.58), 1.3)
		"own_glow_hell":
			m = RM._glow(Color(0.6, 0.95, 0.28), 1.6)
		"own_soot":
			var s := StandardMaterial3D.new()
			s.vertex_color_use_as_albedo = true
			s.vertex_color_is_srgb = true
			s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			s.roughness = 1.0
			s.metallic_specular = 0.1
			m = s
		_:
			m = RM._paint(Color.WHITE, 0.8, 0.0)
	_mats[bucket] = m
	return m


# The theme's stone colour (as the core swaps the builder's grey), kind = ASHLAR / DRESSED (its alpha).
static func _stone(look: int, kind: float, hv := false) -> Color:
	return HH._swap(Color(GREY.r, GREY.g, GREY.b, kind), "stone", hv, look, false)


static func kit_axis(ax: Vector3) -> Basis:
	ax = ax.normalized()
	var x := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, ax, x.cross(ax))


static func kit_seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-9), 0.0, 1.0)
	return p.distance_to(a + ab * t)


# ---------------------------------------------------------------- battlements: merlons, the knocked-off ones

# The merlons of a builder's _battlement(c, r, n, a0, y, thick, wall, merl, per, over): [{q, y0, top, side, j}].
static func kit_merlons(c: Vector2, r: float, n: int, a0: float, y: float, thick: float, wall: float, merl: float, per: int, over: float) -> Array:
	var ro := r + over / cos(PI / n)
	var ri := ro - thick / cos(PI / n)
	var oc := []
	var ic := []
	for i in n:
		var a := a0 + TAU * i / n
		oc.append(c + Vector2(cos(a), sin(a)) * ro)
		ic.append(c + Vector2(cos(a), sin(a)) * ri)
	var segs := per * 2 - 1
	var out := []
	for i in n:
		var i1 := (i + 1) % n
		for j in range(0, segs, 2):
			var t0 := float(j) / segs
			var t1 := float(j + 1) / segs
			var q := [(oc[i] as Vector2).lerp(oc[i1], t0), (oc[i] as Vector2).lerp(oc[i1], t1), (ic[i] as Vector2).lerp(ic[i1], t1), (ic[i] as Vector2).lerp(ic[i1], t0)]
			var mid: Vector2 = (q[0] + q[1] + q[2] + q[3]) * 0.25
			out.append({"q": q, "y0": y + wall, "top": Vector3(mid.x, y + wall + merl + 0.07, mid.y), "side": i, "j": j / 2, "merl": merl})
	return out


static func _in_quad(p: Vector2, q: Array) -> bool:
	var sg := 0.0
	for i in 4:
		var a: Vector2 = q[i]
		var b: Vector2 = q[(i + 1) % 4]
		var cr := (b - a).cross(p - a)
		if absf(cr) < 1e-7:
			continue
		if sg == 0.0:
			sg = signf(cr)
		elif signf(cr) != sg:
			return false
	return true


# keep(centre, normal) for a mesh's triangles: false for the merlons (and their copings) in `gone`. (Dec 20: a face in
# the gone one's box that looks INTO it is its neighbour's, round the corner: the corner merlons of two sides meet end to
# end, so the standing one's end face (and its coping's) lay inside the box and went too, leaving it open.)
static func kit_merlon_keep(gone: Array) -> Callable:
	var gq := []
	for m: Dictionary in gone:
		var q: Array = m["q"]
		var mid: Vector2 = (q[0] + q[1] + q[2] + q[3]) * 0.25
		gq.append([q.map(func(p: Vector2) -> Vector2: return mid + (p - mid) * 1.12), float(m["y0"]), float((m["top"] as Vector3).y), mid])
	return func(c: Vector3, nrm: Vector3) -> bool:
		for g: Array in gq:
			if c.y > float(g[1]) + 0.004 and c.y < float(g[2]) + 0.01 and _in_quad(Vector2(c.x, c.z), g[0]):
				var to_mid: Vector2 = (g[3] as Vector2) - Vector2(c.x, c.z)
				var nh := Vector2(nrm.x, nrm.z)
				if nh.length() > 0.5 and to_mid.length() > 0.01 and nh.normalized().dot(to_mid.normalized()) > 0.3:
					continue
				return false
		return true


# A knocked-off merlon's stub: the bottom of it left standing with a ragged top (a chunk still up at one end, a block
# shifted askew on it).
static func kit_stub(k, f: Callable, m_or_q, y0: float, merl: float, look: int, rng: RandomNumberGenerator, hv := false) -> void:
	var q: Array = m_or_q
	var o0 := Vector3(q[0].x, y0, q[0].y)
	var o1 := Vector3(q[1].x, y0, q[1].y)
	var i1 := Vector3(q[2].x, y0, q[2].y)
	var i0 := Vector3(q[3].x, y0, q[3].y)
	var mid := (o0 + o1 + i1 + i0) * 0.25
	var au := ((o1 - o0) + (i1 - i0)).normalized()
	var av := ((o0 + o1) - (i0 + i1)).normalized()
	var L := ((o1 - o0).length() + (i1 - i0).length()) * 0.5 * 0.96
	var D := ((o0 + o1) * 0.5).distance_to((i0 + i1) * 0.5) * 0.96
	var st: SurfaceTool = k.st("own_stone_holy" if hv else "own_stone_hell")
	var col := _stone(look, ASHLAR, hv)
	var b := Basis(au, Vector3.UP, av)
	var h1 := merl * rng.randf_range(0.15, 0.45)
	kit_box(k, st, f.call(mid + Vector3.UP * (h1 * 0.5 - 0.01)), Vector3(L, h1 + 0.02, D), col, b)
	var sd := 1.0 if rng.randf() < 0.5 else -1.0
	var w := L * rng.randf_range(0.3, 0.45)
	var hc := merl * rng.randf_range(0.25, 0.5)
	kit_box(k, st, f.call(mid + au * sd * (L - w) * 0.5 + Vector3.UP * (h1 + hc * 0.5 - 0.02)), Vector3(w, hc, D * 0.97), col.darkened(0.05), b.rotated(av, sd * rng.randf_range(0.02, 0.08)))
	if rng.randf() < 0.5:
		var bs := Vector3(L * 0.3, 0.12, D * 0.6)
		kit_box(k, st, f.call(mid - au * sd * L * 0.22 + Vector3.UP * (h1 + 0.055)), bs, _stone(look, DRESSED, hv).darkened(0.12), b.rotated(Vector3.UP, rng.randf_range(-0.4, 0.4)).rotated(au, rng.randf_range(-0.12, 0.12)), true)   # (turned and tilted, it overhangs: closed, Dec 20)


# A plain box (no bottom: it lies on something), 10 triangles, each face its own smoothing group.
static func kit_box(k, st: SurfaceTool, c: Vector3, sz: Vector3, col: Color, bas := Basis(), bottom := false) -> void:
	var h := sz * 0.5
	var X := bas.x.normalized() * h.x
	var Y := bas.y.normalized() * h.y
	var Z := bas.z.normalized() * h.z
	var faces := [[X, Y, Z], [-X, Y, -Z], [Z, Y, -X], [-Z, Y, X], [Y, Z, X]]
	if bottom:
		faces.append([-Y, Z, -X])
	for e: Array in faces:
		var nn: Vector3 = e[0]
		var a: Vector3 = e[1]
		var b: Vector3 = e[2]
		k.grp(st)
		k.quad(st, c + nn - a - b, c + nn - a + b, c + nn + a + b, c + nn + a - b, col if nn != Y else col.lightened(0.04), nn)


# A spill of rubble on the ground round c (raw, its ground level): stone blocks and chips over a patch du x dv; with
# slates if asked.
static func kit_rubble(k, f: Callable, c: Vector3, du: Vector3, dv: Vector3, n: int, look: int, rng: RandomNumberGenerator, slates := false, hv := false) -> void:
	var st: SurfaceTool = k.st("own_stone_holy" if hv else "own_stone_hell")
	var p: SurfaceTool = k.st("paint")
	var col := _stone(look, DRESSED, hv)
	for i in n:
		var a := rng.randf_range(-1.0, 1.0)
		var b := rng.randf_range(-1.0, 1.0)
		var at := c + du * a * absf(a) + dv * b
		var r := rng.randf()
		var yaw := Basis(Vector3.UP, rng.randf() * TAU)
		if r < 0.45:
			var sz := Vector3(rng.randf_range(0.18, 0.36), rng.randf_range(0.12, 0.2), rng.randf_range(0.14, 0.26))
			var tilt := yaw.rotated(Vector3.RIGHT, rng.randf_range(-0.25, 0.25))
			kit_box(k, st, f.call(at + Vector3.UP * (sz.y * 0.42)), sz, col.darkened(rng.randf_range(0.0, 0.2)), tilt, true)   # (tilted: an edge stands off the ground; closed, Dec 20)
		elif r < 0.75 or not slates:
			var s := rng.randf_range(0.05, 0.11)
			k.blob(st, f.call(at + Vector3.UP * s * 0.4), Vector3(s * 1.2, s * 0.8, s), col.darkened(rng.randf_range(0.05, 0.25)), 2, 5, 0.3)
		else:
			kit_box(k, p, f.call(at + Vector3.UP * 0.006), Vector3(rng.randf_range(0.14, 0.24), 0.01, rng.randf_range(0.1, 0.18)), SLATE_H.lightened(rng.randf_range(0.0, 0.15)), yaw.rotated(Vector3.RIGHT, rng.randf_range(-0.1, 0.1)), true)


# ---------------------------------------------------------------- cloth

# A hanging cloth: its top edge from top - u*hw to top + u*hw, hanging down ln (a swallow tail: the corners 0.3 longer),
# folds standing out along n (never back toward the wall). cols: the field; bands: [[from, to (m down), colour]]
# across it. tear (hell): ragged, holed and scorched from the bottom up; burn: how dark the bottom goes.
static func kit_cloth(k, f: Callable, top: Vector3, u: Vector3, n: Vector3, hw: float, ln: float, field: Color, bands: Array, rng: RandomNumberGenerator, tear := 0.0, burn := 0.0) -> void:
	var p: SurfaceTool = k.st("paint")
	var NU := 6
	var NV := maxi(4, int(ln / 0.25))
	var tail := 0.3 * minf(ln / 1.5, 1.0)
	var ph := rng.randf() * TAU
	var depth := func(a: float, v: float) -> float: return v * (ln + tail * absf(a))
	var rip := func(a: float, v: float) -> float: return 0.012 * v * (1.0 + sin(a * 4.2 + v * 3.0 + ph))
	# (torn: each column of vertices ends at its own length, so the bottom edge runs in ragged slants; the bottom
	# row's vertices jagged again; a few holes, and rags where the last row keeps only one of its two triangles)
	var colf := []
	var jag := []
	for i in NU + 1:
		colf.append(1.0 - (rng.randf_range(0.0, tear * 0.5) if tear > 0.0 else 0.0))
		jag.append(rng.randf_range(0.0, tear * 0.5) / NV if tear > 0.0 else 0.0)
	var P := func(i: int, j: int, off: float) -> Vector3:
		var a := -1.0 + 2.0 * i / NU
		var v := float(j) / NV * float(colf[i])
		if j == NV:
			v -= float(jag[i])
		var d: float = depth.call(a, v)
		return top + u * a * hw - Vector3.UP * d + n * (float(rip.call(a, v)) + off)
	var cells := []
	for i in NU:
		for j in NV:
			var v := (float(j) + 0.5) / NV
			var which := 3
			if tear > 0.0 and j >= 2 and j < NV - 1 and rng.randf() < tear * v * 0.18:
				continue
			if tear > 0.0 and j == NV - 1:
				which = [1, 2, 3, 3][rng.randi() % 4]
			var dm: float = depth.call(-1.0 + 2.0 * (i + 0.5) / NU, v)
			var col := field
			for bd: Array in bands:
				if dm >= float(bd[0]) and dm <= float(bd[1]):
					col = bd[2]
			if burn > 0.0:
				col = col.lerp(CHAR, clampf(burn * pow(v, 1.6) + rng.randf_range(-0.1, 0.1) * burn, 0.0, 0.9))
			var q := [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]
			if which & 1:
				cells.append([q[0], q[1], q[2], col])
			if which & 2:
				cells.append([q[0], q[2], q[3], col])
	# (Dec 20: a closed card, each side its own smoothing group. The back sheet stood 3 mm behind, both open-rimmed: you
	# saw past the rims and through the holes and rags into their backs. Now the back shares the front's corners all
	# round its edges (the rim, the holes, the rags) and lies 1.5 mm behind it inside them: closed, and never exactly on
	# the front, where a ray meeting both at once may take either.)
	var ecount := {}
	for e: Array in cells:
		for m in 3:
			var a: Vector2i = e[m]
			var b: Vector2i = e[(m + 1) % 3]
			var key := [a, b] if (a.x < b.x or (a.x == b.x and a.y < b.y)) else [b, a]
			ecount[key] = int(ecount.get(key, 0)) + 1
	var rim := {}
	for key: Array in ecount:
		if int(ecount[key]) == 1:
			rim[key[0]] = true
			rim[key[1]] = true
	for sd: float in [1.0, -1.0]:
		k.grp(p)
		for e: Array in cells:
			var vs := []
			for m in 3:
				var g: Vector2i = e[m]
				vs.append(f.call(P.call(g.x, g.y, 0.0 if (sd > 0.0 or rim.has(g)) else -0.0015)))
			k.tri(p, vs[0], vs[1], vs[2], e[3] if sd > 0.0 else (e[3] as Color).darkened(0.12), n * sd)


# A banner on a rod: heaven sky (look 1 azure) with gilt bands and a star (white on azure), gilt rod and knobs;
# hell oxblood (look 1 black) with a bone crescent of horns, torn and scorched, a rusted rod (broken: off its left
# bracket, hanging slanted).
static func kit_banner(k, f: Callable, top: Vector3, u: Vector3, n: Vector3, hw: float, ln: float, hv: bool, look: int, rng: RandomNumberGenerator, tear := 0.0, broken := false, wall := 0.05) -> void:
	var rod: SurfaceTool = k.st("gilt" if hv else "iron")
	var rc := GOLD if hv else RUST
	var top0 := top
	var pivot := top + u * hw * 0.8
	var uu := u
	if broken:
		uu = u.rotated(n, -0.55)
		if uu.y < 0.0:
			uu = u.rotated(n, 0.55)
		top = pivot - uu * hw * 0.8
	var field: Color
	var bands := []
	if hv:
		field = SKY if look == 0 else AZURE
		bands = [[0.06, 0.12, GOLD], [ln - 0.1, ln - 0.04, GOLD]]
	else:
		field = OXBLOOD if look == 0 else BLACKCLOTH
	kit_cloth(k, f, top - Vector3.UP * 0.02, uu, n, hw, ln, field, bands, rng, tear, 0.0 if hv else 0.8)
	var dc := top - Vector3.UP * minf(0.55, ln * 0.4) + n * 0.02
	if hv:
		kit_star(k, f, dc, uu, n, 0.17, WHITE if look == 1 else GOLD, k.st("paint" if look == 1 else "gilt"))
		for sd: float in [-1.0, 1.0]:
			k.blob(rod, f.call(top + uu * sd * hw - Vector3.UP * (ln + 0.3 * minf(ln / 1.5, 1.0)) + n * 0.01), Vector3(0.025, 0.035, 0.025), GOLD, 3, 6)
	elif tear < 0.9:
		kit_horns_mark(k, f, dc, uu, n, 0.16, BONE.darkened(0.1))
	var e0 := top - uu * (hw + 0.08)
	var e1 := top + uu * (hw + 0.08)
	k.bar(rod, f.call(e0), f.call(e1), 0.018 if hv else 0.015, rc, 8)
	if hv:
		for e: Vector3 in [e0, e1]:
			k.blob(rod, f.call(e), Vector3.ONE * 0.04, GOLD, 3, 6)
	for sd: float in [-1.0, 1.0]:
		if broken and sd < 0.0:   # (the torn-out bracket: a bent stub left in the wall)
			var bs := top0 - u * hw * 0.8 - n * (wall + 0.012)
			k.tube(rod, [f.call(bs), f.call(bs + n * 0.035), f.call(bs + n * 0.05 - Vector3.UP * 0.03)], 0.012, rc, 6)
			continue
		var bp := (pivot if sd > 0.0 else top - uu * hw * 0.8)
		k.bar(rod, f.call(bp), f.call(bp - n * (wall + 0.012)), 0.012, rc, 6)


# An eight-pointed star lying on a face (n), centre c, radius r; `both`: one standing free, its back on the front's own
# corners (a closed card, each side its own smoothing group).
static func kit_star(k, f: Callable, c: Vector3, u: Vector3, n: Vector3, r: float, col: Color, st: SurfaceTool, both := false) -> void:
	var up := n.cross(u).normalized()
	if up.y < 0.0:
		up = -up
	var pts := []
	for i in 16:
		var a := TAU * i / 16.0 + PI * 0.5
		var rr := r if i % 2 == 0 else r * 0.42
		pts.append(f.call(c + (u * cos(a) + up * sin(a)) * rr))
	var cc: Vector3 = f.call(c + n * (0.0 if both else 0.002))
	for sd: float in ([1.0, -1.0] if both else [1.0]):
		if both:
			k.grp(st)
		for i in 16:
			k.tri(st, cc, pts[i], pts[(i + 1) % 16], col, n * sd)


# Hell's mark: a crescent of horns, points up (daubed in bone on the black or oxblood).
static func kit_horns_mark(k, f: Callable, c: Vector3, u: Vector3, n: Vector3, r: float, col: Color) -> void:
	var p: SurfaceTool = k.st("paint")
	var up := Vector3.UP
	var N := 12
	# (Dec 20: a closed card, the back on the front's own corners in its own smoothing group: it stands 2 cm off the
	# cloth, and through the cloth's holes you saw its open back)
	for sd: float in [1.0, -1.0]:
		k.grp(p)
		for i in N:
			var t0 := float(i) / N
			var t1 := float(i + 1) / N
			var q := []
			for t: float in [t0, t1]:
				var a := lerpf(PI - 0.35, TAU + 0.35, t)
				var o := u * cos(a) * r + up * sin(a) * r * 0.85
				var w := r * 0.42 * sin(PI * t)
				q.append([c + o, c + o * (1.0 - w / r) + up * w * 0.35])
			k.quad(p, f.call(q[0][0]), f.call(q[1][0]), f.call(q[1][1]), f.call(q[0][1]), col if sd > 0.0 else col.darkened(0.12), n * sd)


# A slab with a given outline (flat, facing n), from off0 to off1 out of the face (its sides and front; its back too
# if asked, for one standing free: a convex outline).
static func kit_slab(k, f: Callable, pts: Array, n: Vector3, off0: float, off1: float, col: Color, st: SurfaceTool, back := false) -> void:
	var m := Vector3.ZERO
	for q: Vector3 in pts:
		m += q
	m /= pts.size()
	var N := pts.size()
	for i in N:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[(i + 1) % N]
		k.tri(st, f.call(m + n * off1), f.call(a + n * off1), f.call(b + n * off1), col, n)
		k.quad(st, f.call(a + n * off0), f.call(b + n * off0), f.call(b + n * off1), f.call(a + n * off1), col.darkened(0.08), ((a + b) * 0.5 - m).normalized())
	if back:
		for i in range(1, N - 1):
			k.tri(st, f.call(pts[0] + n * off0), f.call(pts[i] + n * off0), f.call(pts[i + 1] + n * off0), col.darkened(0.08), -n)


# ---------------------------------------------------------------- soot, siege damage

# A soot plume up a face from the top of an opening (c: the head's middle on the face), widening and fading upward.
# (Dec 20: a thin closed slab, 1.5 mm, its front where the sheet was (7 mm off the face), a back and a rim: the plume
# stands out past the face's edges and over the openings, and its open rim let you see its back. Not a card with the
# back on the front's corners: there a ray meeting both at once may take either.)
static func kit_soot(k, f: Callable, c: Vector3, u: Vector3, n: Vector3, w: float, h: float, dens: float, up := Vector3.UP) -> void:
	var s: SurfaceTool = k.st("own_soot")
	var NX := 6
	var NY := 5
	var P := func(i: int, j: int, off: float) -> Vector3:
		var v := float(j) / NY
		var a := -1.0 + 2.0 * i / NX
		return f.call(c + u * a * w * (0.55 + 0.75 * v) + up * (v * h - 0.04) + n * off)
	var A := func(i: int, j: int) -> Color:
		var v := float(j) / NY
		var a := absf(-1.0 + 2.0 * i / NX)
		var e := 1.0 - smoothstep(0.35, 1.0, a)
		return Color(0.03, 0.025, 0.02, clampf(dens * e * pow(1.0 - v, 1.3) * (0.85 + 0.15 * sin(i * 2.1 + j * 1.3)), 0.0, 0.95))
	var mid: Vector3 = P.call(NX / 2, NY / 2, 0.007)
	# one triangle of corners [i, j, off], facing `out`
	var tri := func(q: Array, out: Vector3) -> void:
		var vs := []
		for e: Array in q:
			vs.append([P.call(e[0], e[1], e[2]), A.call(e[0], e[1])])
		if ((vs[1][0] as Vector3) - vs[0][0]).cross((vs[2][0] as Vector3) - vs[0][0]).dot(out) > 0.0:
			vs = [vs[0], vs[2], vs[1]]
		for e: Array in vs:
			s.set_color(e[1])
			s.set_uv(Vector2.ZERO)
			s.add_vertex(e[0])
	for side in 2:
		var off := 0.007 if side == 0 else 0.0055
		k.grp(s)
		for i in NX:
			for j in NY:
				tri.call([[i, j, off], [i + 1, j, off], [i + 1, j + 1, off]], n if side == 0 else -n)
				tri.call([[i, j, off], [i + 1, j + 1, off], [i, j + 1, off]], n if side == 0 else -n)
	# the rim: round the grid's edge, from the front to the back
	var edge := []
	for i in NX:
		edge.append([[i, 0], [i + 1, 0]])
		edge.append([[i, NY], [i + 1, NY]])
	for j in NY:
		edge.append([[0, j], [0, j + 1]])
		edge.append([[NX, j], [NX, j + 1]])
	k.grp(s)
	for e: Array in edge:
		var a: Array = e[0]
		var b: Array = e[1]
		var out: Vector3 = ((P.call(a[0], a[1], 0.007) as Vector3) + P.call(b[0], b[1], 0.007)) * 0.5 - mid
		out -= n * out.dot(n)
		tri.call([[a[0], a[1], 0.007], [b[0], b[1], 0.007], [b[0], b[1], 0.0055]], out)
		tri.call([[a[0], a[1], 0.007], [b[0], b[1], 0.0055], [a[0], a[1], 0.0055]], out)


# A siege crater in a wall face: a dark broken hollow ringed with stones standing out askew, chips round it.
static func kit_crater(k, f: Callable, c: Vector3, u: Vector3, n: Vector3, r: float, look: int, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var st: SurfaceTool = k.st("own_stone_hell")
	var up := Vector3.UP
	var N := 11
	var rim := []
	for i in N:
		var a := TAU * i / N
		rim.append(c + (u * cos(a) + up * sin(a)) * r * rng.randf_range(0.7, 1.0))
	var cc: Vector3 = f.call(c + n * 0.007)
	for i in N:
		k.tri(p, cc, f.call((rim[i] as Vector3) + n * 0.007), f.call((rim[(i + 1) % N] as Vector3) + n * 0.007), Color(0.05, 0.04, 0.035), n)
	var inner := []
	for i in N:
		inner.append(c + ((rim[i] as Vector3) - c) * 0.55)
	for i in N:
		k.tri(p, f.call(c + n * 0.009), f.call((inner[i] as Vector3) + n * 0.009), f.call((inner[(i + 1) % N] as Vector3) + n * 0.009), Color(0.012, 0.01, 0.01), n)
	var col := _stone(look, DRESSED)
	for i in N:
		var a := TAU * (i + 0.5) / N
		var d := u * cos(a) + up * sin(a)
		var at := c + d * r * rng.randf_range(0.9, 1.1) + n * rng.randf_range(0.03, 0.06)
		var bs := Basis(d.cross(n).normalized(), d, n).rotated(n, rng.randf_range(-0.3, 0.3)).rotated(d.cross(n).normalized(), rng.randf_range(0.15, 0.4))
		kit_box(k, st, f.call(at), Vector3(rng.randf_range(0.14, 0.24), rng.randf_range(0.08, 0.14), 0.1), col.darkened(rng.randf_range(0.0, 0.2)), bs, true)   # (its bottom faces the hollow: closed, Dec 20)


# A ballista bolt driven into a wall: a long shaft out of the stone along `out` (pointing away from the wall), three
# wooden vanes at its end, chips round its entry.
static func kit_bolt(k, f: Callable, at: Vector3, out: Vector3, ln: float) -> void:
	var p: SurfaceTool = k.st("paint")
	var d := out.normalized()
	var e := at + d * ln
	k.bar(p, f.call(at - d * 0.1), f.call(e), 0.024, Color(0.32, 0.24, 0.17), 6)
	var b := kit_axis(d)
	for i in 3:
		var a := TAU * i / 3.0
		var s := (b.x * cos(a) + b.z * sin(a))
		var nn := d.cross(s).normalized()
		var q0 := e - d * 0.32
		var q1 := e - d * 0.04
		# (Dec 20: both faces on the same corners, each its own smoothing group: a closed card; they stood 4 mm apart, open-rimmed)
		for sg: float in [1.0, -1.0]:
			k.grp(p)
			k.quad(p, f.call(q0 + s * 0.02), f.call(q1 + s * 0.02), f.call(q1 + s * 0.1), f.call(q0 + s * 0.12 - d * 0.06), Color(0.42, 0.33, 0.24), nn * sg)
	k.lathe(p, [[0.0, -0.02, Color(0.04, 0.035, 0.03)], [0.09, -0.02], [0.06, 0.012], [0.0, 0.015]], 8, f.call(at), Callable(), kit_axis(d))


# ---------------------------------------------------------------- iron and bone

static func kit_chain(k, f: Callable, pts: Array, r := 0.07) -> void:
	var ir: SurfaceTool = k.st("iron")
	var ln := 0.0
	for i in range(1, pts.size()):
		ln += (pts[i] as Vector3).distance_to(pts[i - 1])
	var n := maxi(3, int(ln / (r * 1.75)))
	var seg := func(t: float) -> Vector3:
		var x := t * (pts.size() - 1)
		var i := mini(int(x), pts.size() - 2)
		return (pts[i] as Vector3).lerp(pts[i + 1], x - i)
	for i in n:
		var t := (i + 0.5) / n
		var c: Vector3 = seg.call(t)
		var tg: Vector3 = ((seg.call(minf(t + 0.01, 1.0)) as Vector3) - (seg.call(maxf(t - 0.01, 0.0)) as Vector3)).normalized()
		var side := tg.cross(Vector3.UP if absf(tg.y) < 0.9 else Vector3.RIGHT).normalized()
		var ax := side if i % 2 == 0 else tg.cross(side).normalized()
		k.torus(ir, f.call(c), ax, r, r * 0.24, RUST.lerp(IRON, 0.5), 6, 3)


static func kit_eye(k, f: Callable, at: Vector3, n: Vector3) -> void:
	var ir: SurfaceTool = k.st("iron")
	k.lathe(ir, [[0.0, -0.04, IRON], [0.06, -0.04], [0.055, 0.02, null, true], [0.025, 0.05], [0.0, 0.055]], 8, f.call(at), Callable(), kit_axis(n))
	k.torus(ir, f.call(at + n * 0.08), Vector3.UP, 0.045, 0.013, RUST, 8, 4)


# A simple skull (cranium, cheekbones, jaw, dark sockets), facing `face`, s its scale (1 = life size).
static func kit_skull(k, f: Callable, c: Vector3, face: Vector3, s: float) -> void:
	var b: SurfaceTool = k.st("bone")
	var p: SurfaceTool = k.st("paint")
	var fz := Vector3(face.x, 0, face.z).normalized()
	var x := Vector3.UP.cross(fz).normalized()
	var col := BONE
	k.blob(b, f.call(c + Vector3.UP * 0.03 * s - fz * 0.01 * s), Vector3(0.075, 0.085, 0.095) * s, col, 7, 12)
	k.blob(b, f.call(c + fz * 0.05 * s - Vector3.UP * 0.035 * s), Vector3(0.062, 0.045, 0.05) * s, col.darkened(0.05), 5, 10)
	k.blob(b, f.call(c + fz * 0.045 * s - Vector3.UP * 0.085 * s), Vector3(0.048, 0.025, 0.042) * s, col.darkened(0.1), 4, 8)
	for sg: float in [-1.0, 1.0]:
		k.blob(p, f.call(c + fz * 0.078 * s + x * sg * 0.03 * s - Vector3.UP * 0.008 * s), Vector3(0.021, 0.019, 0.012) * s, Color(0.03, 0.02, 0.02), 4, 8)
	k.blob(p, f.call(c + fz * 0.093 * s - Vector3.UP * 0.042 * s), Vector3(0.009, 0.013, 0.006) * s, Color(0.03, 0.02, 0.02), 3, 6)
	for i in 5:
		k.cbox(b, f.call(c + fz * 0.092 * s + x * (float(i) - 2.0) * 0.011 * s - Vector3.UP * 0.068 * s), Vector3(0.009, 0.014, 0.008) * s, 0.002, col.lightened(0.1), Basis(x, Vector3.UP, fz))


# A skull on a pike: a charred pole, sharpened, the skull driven down on it.
static func kit_pike(k, f: Callable, base: Vector3, h: float, face: Vector3, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var lean := Vector3(rng.randf_range(-0.06, 0.06), 1.0, rng.randf_range(-0.06, 0.06)).normalized()
	var top := base + lean * h
	k.bar(p, f.call(base - lean * 0.1), f.call(top), 0.028, CHAR2, 6)
	k.lathe(p, [[0.028, 0.0, CHAR2], [0.0, 0.16]], 6, f.call(top), Callable(), kit_axis(lean))
	kit_skull(k, f, top - lean * 0.02, face, 1.0)
	k.blob(p, f.call(base + Vector3.UP * 0.02), Vector3(0.12, 0.04, 0.12), Color(0.2, 0.17, 0.14), 3, 8, 0.3)


# A sharpened stake planted slanting out (dir), charred to its point.
static func kit_stake(k, f: Callable, base: Vector3, dir: Vector3, ln: float) -> void:
	var p: SurfaceTool = k.st("paint")
	var tip := base + dir * ln
	k.bar(p, f.call(base - dir * 0.15), f.call(tip - dir * 0.18), 0.045, Color(0.3, 0.22, 0.15), 7)
	k.lathe(p, [[0.045, 0.0, Color(0.3, 0.22, 0.15)], [0.02, 0.1, CHAR2], [0.0, 0.18, CHAR]], 7, f.call(tip - dir * 0.18), Callable(), kit_axis(dir))


# A finial rod snapped or bent over (hell): a rusted rod up from the apex, kinked at `bend` of its height, a black rag
# off its end if asked.
static func kit_bent_rod(k, f: Callable, at: Vector3, s: float, bend: float, rag: bool, rng: RandomNumberGenerator) -> void:
	var ir: SurfaceTool = k.st("iron")
	k.lathe(ir, [[0.0, -0.18 * s, IRON], [0.1 * s, -0.18 * s], [0.08 * s, 0.0], [0.05 * s, 0.1 * s], [0.0, 0.12 * s]], 8, f.call(at))
	var h := 0.9 * s
	var kink := at + Vector3.UP * h * bend
	var d := Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized()
	var end := kink + (d * 0.85 + Vector3.UP * 0.2 - Vector3.UP * 0.6 * (1.0 - bend)).normalized() * h * (1.0 - bend * 0.5)
	# (Dec 20: the kink rounded over a few rings: a tube's ring stands square to the mean of its two runs and turns its
	# side along with it, and on a turn of over 90 degrees in one ring the faces twisted inside out)
	var ek := minf(0.05 * s, h * bend * 0.4)
	var k0 := kink - Vector3.UP * ek
	var k1 := kink + (end - kink).normalized() * ek
	var pts := [f.call(at)]
	for i in 4:
		var t := float(i) / 3.0
		pts.append(f.call(k0 * (1.0 - t) * (1.0 - t) + kink * 2.0 * (1.0 - t) * t + k1 * t * t))
	pts.append(f.call(end))
	k.tube(ir, pts, 0.022 * s, RUST, 6)
	if rag:
		var u := d.cross(Vector3.UP).normalized()
		kit_cloth(k, f, end - Vector3.UP * 0.02, u, d, 0.12 * s, 0.45 * s, BLACKCLOTH, [], rng, 0.8, 0.5)


# ---------------------------------------------------------------- heaven's things

# A gilt finial on an apex: a turned boss, a ball, a spike; the keep's (star) carries an eight-pointed gilt star and a
# long two-coloured streamer; the others a small sky pennant.
static func kit_finial(k, f: Callable, at: Vector3, s: float, star: bool, look: int) -> void:
	var g: SurfaceTool = k.st("gilt")
	k.lathe(g, [[0.0, -0.2 * s, GOLD], [0.13 * s, -0.2 * s], [0.12 * s, -0.04 * s, null, true], [0.06 * s, 0.06 * s], [0.035 * s, 0.14 * s], [0.0, 0.15 * s]], 10, f.call(at))
	k.blob(g, f.call(at + Vector3.UP * 0.24 * s), Vector3.ONE * 0.1 * s, GOLD, 6, 10)
	k.lathe(g, [[0.0, 0.3 * s, GOLD], [0.025 * s, 0.32 * s], [0.018 * s, 1.0 * s], [0.0, 1.25 * s]], 8, f.call(at))
	var pc := (SKY if look == 0 else AZURE)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(at.x * 100.0 + at.z * 1000.0)
	if star:
		var c := at + Vector3.UP * 1.08 * s
		for i in 8:
			var a := TAU * i / 8.0
			var d := Vector3(cos(a), sin(a), 0.0)
			var rr := (0.32 if i % 2 == 0 else 0.2) * s
			k.lathe(g, [[0.0, 0.0, GOLD], [0.045 * s, 0.0], [0.0, rr]], 4, f.call(c), Callable(), kit_axis(d))
		k.blob(g, f.call(c), Vector3(0.07, 0.07, 0.05) * s, GOLD, 5, 10)
		_streamer(k, f, at + Vector3.UP * 0.72 * s, 0.26 * s, 1.7 * s, [pc, GOLD])
	else:
		_streamer(k, f, at + Vector3.UP * 0.95 * s, 0.3 * s, 1.3 * s, [pc, GOLD])


# A two-coloured swallow-tailed streamer off a rod, flying to +x with a slow wave (both faces).
static func _streamer(k, f: Callable, at: Vector3, h: float, ln: float, cols: Array) -> void:
	var p: SurfaceTool = k.st("paint")
	var n := 6
	# (Dec 20: both faces on the same corners (sd no longer offsets them), each its own smoothing group: a closed card;
	# they stood 4 mm apart, open-rimmed)
	var pt := func(uu: float, v: float, _sd: float) -> Vector3:
		var t := uu / ln
		var w := sin(t * 5.0) * 0.1 * t
		var vv := v * (1.0 - 0.35 * t) - 0.16 * t * t
		return at + Vector3(uu + 0.03, vv, w)
	for sd: float in [-1.0, 1.0]:
		k.grp(p)
		for i in n:
			var u0 := ln * i / n
			var u1 := ln * (i + 1) / n
			for half in 2:
				var va := -h * 0.5 * half
				var vb := -h * 0.5 * (half + 1)
				var tail := i == n - 1
				var a: Vector3 = pt.call(u0, va, sd)
				var b: Vector3 = pt.call(u1, va, sd)
				var c: Vector3 = pt.call(u1, vb, sd)
				var d: Vector3 = pt.call(u0, vb, sd)
				if tail:
					if half == 0:
						c = pt.call(u1 - ln * 0.12, vb, sd)
					else:
						b = pt.call(u1 - ln * 0.12, va, sd)
				k.quad(p, f.call(a), f.call(b), f.call(c), f.call(d), cols[half], Vector3(0, 0, sd))


# A brass lantern on a wall bracket (wall point, out of the wall n): heaven polished, glowing warm; hell rusted, the
# arm bent down, hanging askew from a short chain, a sickly green light.
static func kit_lantern(k, f: Callable, at: Vector3, n: Vector3, hv: bool, _rng: RandomNumberGenerator) -> void:
	LK.wall(k, f.call(at), n, "holy" if hv else "hell", true, 0.0 if hv else 0.09)


static func kit_leaf(k, f: Callable, root: Vector3, dir: Vector3, nrm: Vector3, ln: float, wid: float, col: Color) -> void:
	var p: SurfaceTool = k.st("paint")
	dir = dir.normalized()
	var w := nrm.cross(dir).normalized()
	nrm = dir.cross(w).normalized()
	var tip: Vector3 = f.call(root + dir * ln)
	var a: Vector3 = f.call(root + dir * ln * 0.4 + w * wid * 0.5 - nrm * wid * 0.1)
	var b: Vector3 = f.call(root + dir * ln * 0.4 - w * wid * 0.5 - nrm * wid * 0.1)
	var r: Vector3 = f.call(root)
	# (Dec 20: the back sheet on the front's own corners, each in its own smoothing group: a closed card,
	# no open rim to see past; an offset back let rays slip past its edge onto the front's back. The back is split
	# across the other diagonal (a - b), so it lies just under the front's fold and never exactly on it: a ray meeting
	# two faces at once may take either.)
	k.grp(p)
	k.tri(p, r, a, tip, col, nrm)
	k.tri(p, r, tip, b, col, nrm)
	k.grp(p)
	k.tri(p, r, a, b, col.darkened(0.15), -nrm)
	k.tri(p, a, tip, b, col.darkened(0.15), -nrm)


static func kit_bloom(k, f: Callable, c: Vector3, out: Vector3, r: float) -> void:
	var p: SurfaceTool = k.st("paint")
	k.blob(p, f.call(c), Vector3(r, r * 0.85, r), PETAL, 3, 6, 0.22)
	k.blob(p, f.call(c + out * r * 0.62 + Vector3.UP * r * 0.15), Vector3.ONE * r * 0.42, CREAM, 2, 4)


# A white lily: a stem, two blades, a six-lobed trumpet facing `face`.
static func kit_lily(k, f: Callable, base: Vector3, h: float, face: Vector3, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var top := base + Vector3.UP * h + face * h * 0.18
	k.tube(p, [f.call(base), f.call(base + Vector3.UP * h * 0.55 + face * h * 0.04), f.call(top)], 0.006, LEAF, 4)
	for i in 2:
		var a := rng.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var dir := (d * 0.45 + Vector3.UP).normalized()
		kit_leaf(k, f, base + Vector3.UP * 0.01, dir, dir.cross(Vector3(-d.z, 0, d.x)), h * rng.randf_range(0.5, 0.7), 0.03, LEAF)
	var dir := (face + Vector3.UP * 0.25).normalized()
	var lobes := func(a: float) -> float: return absf(cos(a * 3.0))
	# (Dec 20: from a point at the stem and back down into a throat: the trumpet's mouth was an open ring you saw the backs through)
	k.lathe(p, [[0.0, 0.0, PETAL.darkened(0.08)], [0.016, 0.035], [0.034, 0.064, PETAL, false, 0.3], [0.055, 0.078, null, false, 0.6], [0.03, 0.06, PETAL.darkened(0.06), false, 0.4], [0.0, 0.044]], 7, f.call(top), lobes, kit_axis(dir))


# A row of lilies in a mound of soil at the foot of a wall (c on the ground, u along, n out).
static func kit_lily_bed(k, f: Callable, c: Vector3, u: Vector3, n: Vector3, hw: float, cnt: int, rng: RandomNumberGenerator) -> void:
	k.blob(k.st("paint"), f.call(c - Vector3.UP * 0.02), Vector3(hw + 0.06, 0.06, 0.18) if absf(u.x) > 0.7 else Vector3(0.18, 0.06, hw + 0.06), SOIL, 4, 12, 0.1)
	for i in cnt:
		var t := (float(i) + 0.5) / cnt - 0.5
		kit_lily(k, f, c + u * t * 2.0 * hw + n * rng.randf_range(-0.06, 0.06) + Vector3.UP * 0.02, rng.randf_range(0.45, 0.65), (n + u * rng.randf_range(-0.4, 0.4)).normalized(), rng)
		if i % 2 == 0:
			kit_shrub(k, f, c + u * (t * 2.0 * hw + 0.1) - n * 0.03, 0.12, rng)


# A little white-flowering shrub: a lumpy green ball, white blooms on it.
static func kit_shrub(k, f: Callable, c: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	k.blob(k.st("paint"), f.call(c + Vector3.UP * r * 0.8), Vector3(r, r * 0.85, r), LEAF.lerp(LEAF2, rng.randf()), 4, 8, 0.22)
	for i in 3:
		var a := rng.randf() * TAU
		var e := rng.randf_range(0.2, 1.0)
		var d := Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e))
		kit_bloom(k, f, c + Vector3.UP * r * 0.8 + d * r * 0.92, d, r * 0.22)


# A small flowering tree in a gilt-banded tub (a terrace's): a trunk, a round crown, white blossom.
static func kit_tree(k, f: Callable, base: Vector3, h: float, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	k.lathe(p, [[0.0, 0.0, Color(0.95, 0.94, 0.9)], [0.13, 0.0], [0.155, 0.26], [0.165, 0.28], [0.135, 0.28, SOIL], [0.0, 0.28]], 12, f.call(base))
	k.torus(k.st("gilt"), f.call(base + Vector3.UP * 0.22), Vector3.UP, 0.153, 0.01, GOLD, 12, 3)
	k.tube(p, [f.call(base + Vector3.UP * 0.25), f.call(base + Vector3.UP * h * 0.6 + Vector3(0.02, 0, 0.01)), f.call(base + Vector3.UP * h)], 0.025, Color(0.4, 0.3, 0.22), 6)
	var cr := base + Vector3.UP * (h + 0.16)
	k.blob(p, f.call(cr), Vector3(0.3, 0.26, 0.3), LEAF, 5, 10, 0.18)
	for i in 5:
		var a := TAU * i / 5.0 + rng.randf() * 0.4
		var e := rng.randf_range(-0.2, 1.1)
		var d := Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e))
		kit_bloom(k, f, cr + Vector3(d.x * 0.29, d.y * 0.25, d.z * 0.29), d, 0.045)


# A rose standard in a pot by a door: a white pot with a gilt band, a straight stem, a round head of white roses.
static func kit_standard(k, f: Callable, base: Vector3, rng: RandomNumberGenerator) -> void:
	kit_tree(k, f, base, 0.75, rng)


# A window box under a window (sill: the window's sill on the face, n out): heaven a sky-painted box with a gilt rim on
# gilt brackets, lilies and white roses trailing; hell a rotten box hanging off one bracket, dead stalks.
static func kit_window_box(k, f: Callable, sill: Vector3, n: Vector3, w: float, hv: bool, rng: RandomNumberGenerator) -> void:
	var u := Vector3.UP.cross(n).normalized()
	var p: SurfaceTool = k.st("paint")
	var bas := Basis(u, Vector3.UP, n)
	var c := sill - Vector3.UP * 0.2 + n * 0.11
	if not hv:
		bas = bas.rotated(n, 0.22)
	var col := SKY if hv else Color(0.24, 0.19, 0.15)
	# (Dec 20: one closed tray: outside and bottom, the rim round the top, the inside walls down to the soil (heaven) or
	# the floor (hell). Same size, boards 2 cm, same colours. It was five boxes standing on each other and a loose soil
	# sheet, whose open feet and back showed (54 triangles; now 28).)
	var hx := w * 0.5
	var ix := hx - 0.02
	var yi := 0.07 if hv else -0.07
	var P := func(x: float, y: float, z: float) -> Vector3: return f.call(c + bas * Vector3(x, y, z))
	var X := bas.x
	var Y := bas.y
	var Z := bas.z
	var rim := col.lightened(0.04)
	var bk := col.darkened(0.1)
	var faces := [
		[P.call(-hx, -0.09, 0.09), P.call(hx, -0.09, 0.09), P.call(hx, 0.09, 0.09), P.call(-hx, 0.09, 0.09), col, Z],
		[P.call(-hx, -0.09, -0.09), P.call(hx, -0.09, -0.09), P.call(hx, 0.09, -0.09), P.call(-hx, 0.09, -0.09), bk, -Z],
		[P.call(hx, -0.09, -0.09), P.call(hx, -0.09, 0.09), P.call(hx, 0.09, 0.09), P.call(hx, 0.09, -0.09), col, X],
		[P.call(-hx, -0.09, -0.09), P.call(-hx, -0.09, 0.09), P.call(-hx, 0.09, 0.09), P.call(-hx, 0.09, -0.09), col, -X],
		[P.call(-hx, -0.09, -0.09), P.call(hx, -0.09, -0.09), P.call(hx, -0.09, 0.09), P.call(-hx, -0.09, 0.09), col, -Y],
		[P.call(-hx, 0.09, 0.09), P.call(hx, 0.09, 0.09), P.call(ix, 0.09, 0.07), P.call(-ix, 0.09, 0.07), rim, Y],
		[P.call(-hx, 0.09, -0.09), P.call(hx, 0.09, -0.09), P.call(ix, 0.09, -0.07), P.call(-ix, 0.09, -0.07), bk.lightened(0.04), Y],
		[P.call(hx, 0.09, 0.09), P.call(hx, 0.09, -0.09), P.call(ix, 0.09, -0.07), P.call(ix, 0.09, 0.07), rim, Y],
		[P.call(-hx, 0.09, 0.09), P.call(-hx, 0.09, -0.09), P.call(-ix, 0.09, -0.07), P.call(-ix, 0.09, 0.07), rim, Y],
		[P.call(-ix, yi, 0.07), P.call(ix, yi, 0.07), P.call(ix, 0.09, 0.07), P.call(-ix, 0.09, 0.07), col, -Z],
		[P.call(-ix, yi, -0.07), P.call(ix, yi, -0.07), P.call(ix, 0.09, -0.07), P.call(-ix, 0.09, -0.07), bk, Z],
		[P.call(ix, yi, -0.07), P.call(ix, yi, 0.07), P.call(ix, 0.09, 0.07), P.call(ix, 0.09, -0.07), col, -X],
		[P.call(-ix, yi, -0.07), P.call(-ix, yi, 0.07), P.call(-ix, 0.09, 0.07), P.call(-ix, 0.09, -0.07), col, X],
		[P.call(-ix, yi, -0.07), P.call(ix, yi, -0.07), P.call(ix, yi, 0.07), P.call(-ix, yi, 0.07), SOIL if hv else rim, Y],
	]
	for e: Array in faces:
		k.grp(p)
		k.quad(p, e[0], e[1], e[2], e[3], e[4], e[5])
	var ms: SurfaceTool = k.st("gilt" if hv else "iron")
	for sd: float in [-1.0, 1.0]:
		if not hv and sd > 0.0:
			continue
		var x := sd * w * 0.32
		k.bar(ms, f.call(c + bas * Vector3(x, -0.25, 0) - n * 0.118), f.call(c + bas * Vector3(x, -0.09, 0) + n * 0.08), 0.009, GOLD if hv else RUST, 5)
		k.bar(ms, f.call(c + bas * Vector3(x, -0.095, 0) - n * 0.118), f.call(c + bas * Vector3(x, -0.095, 0) + n * 0.09), 0.009, GOLD if hv else RUST, 5)
	if hv:
		kit_box(k, k.st("gilt"), f.call(c + Vector3.UP * 0.088 + n * 0.091), Vector3(w + 0.01, 0.014, 0.008), GOLD, bas, true)
		var nl := int(w / 0.3)
		for i in nl:
			var x := ((float(i) + 0.5) / nl - 0.5) * w * 0.85
			kit_lily(k, f, c + u * x + Vector3.UP * 0.07 - n * 0.02, rng.randf_range(0.2, 0.28), (n + u * rng.randf_range(-0.3, 0.3)).normalized(), rng)
		for i in nl + 1:
			var x := ((float(i)) / nl - 0.5) * w * 0.9
			kit_bloom(k, f, c + u * x + Vector3.UP * 0.1 + n * 0.06, n, 0.032)
			kit_leaf(k, f, c + u * x + Vector3.UP * 0.08 + n * 0.09, (n * 0.6 + Vector3.DOWN).normalized(), (n + Vector3.UP).normalized(), 0.12, 0.045, LEAF2)
	else:
		for i in 5:
			var x := rng.randf_range(-0.4, 0.4) * w
			var b := c + bas * Vector3(x, 0.06, 0)
			var tp := b + (Vector3.UP + n * rng.randf_range(0.2, 0.8) + u * rng.randf_range(-0.5, 0.5)).normalized() * rng.randf_range(0.15, 0.3)
			k.tube(p, [f.call(b), f.call((b + tp) * 0.5 + n * 0.03), f.call(tp)], 0.004, DEAD, 3)


# Roses climbing a wall from root (on the ground at the face), along u (spread), n out: heaven white roses in leaf on
# green canes; hell a dead bramble, grey-brown, thorned, bare.
static func kit_climber(k, f: Callable, root: Vector3, u: Vector3, n: Vector3, h: float, spread: float, hv: bool, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var stem := LEAF.darkened(0.3) if hv else DEAD
	for ci in 3:
		var pts := [f.call(root + n * 0.06)]
		var raw := [root + n * 0.06]
		var x := 0.0
		var steps := 7
		for s in steps:
			var t := float(s + 1) / steps
			x = clampf(x + rng.randf_range(-0.55, 0.55) * spread + (float(ci) - 1.0) * spread * 0.15, -spread, spread)
			var q := root + u * x + Vector3.UP * h * t * rng.randf_range(0.85, 1.0) * (0.75 + 0.12 * ci) + n * (0.04 + 0.01 * (s % 2))
			raw.append(q)
			pts.append(f.call(q))
		k.tube(p, pts, 0.011 if hv else 0.009, stem, 5)
		for j in range(1, raw.size()):
			var q: Vector3 = raw[j]
			for sg: float in [-1.0, 1.0]:
				if rng.randf() < (0.1 if hv else 0.3):
					continue
				var d := (u * sg * rng.randf_range(0.5, 1.0) + Vector3.UP * rng.randf_range(-0.2, 0.8) + n * 0.3).normalized()
				if hv:
					kit_leaf(k, f, q + n * 0.004, d, (n + Vector3.UP * 0.2).normalized(), rng.randf_range(0.09, 0.13), 0.065, LEAF if rng.randf() < 0.5 else LEAF2)
				else:
					var tq := q + d * rng.randf_range(0.12, 0.25)
					k.tube(p, [f.call(q), f.call(tq)], 0.005, DEAD.lightened(0.1), 3)
					k.lathe(p, [[0.006, 0.0, DEAD], [0.0, 0.03]], 3, f.call(q + d * 0.05), Callable(), kit_axis((d + u * sg).normalized()))
			if hv and j >= 2 and rng.randf() < 0.75:
				kit_bloom(k, f, q + n * 0.04 + u * rng.randf_range(-0.04, 0.04), n, rng.randf_range(0.038, 0.05))


# A garland of white roses swagged from a to b (raw, on a face, n out of it), sagging `sag`: a leafy rope, roses
# along it and at its ends.
static func kit_swag(k, f: Callable, a: Vector3, b: Vector3, n: Vector3, sag: float, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var pts := []
	var raw := []
	for i in 8:
		var t := float(i) / 7.0
		var q := a.lerp(b, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t) + n * (0.05 + 0.03 * 4.0 * t * (1.0 - t))
		raw.append(q)
		pts.append(f.call(q))
	k.tube(p, pts, 0.032, LEAF, 5)
	var u := (b - a).normalized()
	for i in range(1, 7):
		var q: Vector3 = raw[i]
		kit_leaf(k, f, q + n * 0.02, (u * (1.0 if i % 2 == 0 else -1.0) + Vector3.DOWN * 0.6 + n * 0.3).normalized(), n, 0.1, 0.05, LEAF2)
		if i % 2 == 1:
			kit_bloom(k, f, q + n * 0.04, n, 0.045)
	for q: Vector3 in [a, b]:
		kit_bloom(k, f, q + n * 0.06, n, 0.05)


# A rack of arms against a wall (base on the ground at the wall, u along, n out): heaven polished spears and white
# shields with gilt suns and rims on a white-painted rack; hell rusted, notched blades, a split shield, a spear snapped.
static func kit_arms(k, f: Callable, base: Vector3, u: Vector3, n: Vector3, hv: bool, look: int, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var wood := Color(0.95, 0.94, 0.9) if hv else Color(0.22, 0.16, 0.12)
	var ms: SurfaceTool = k.st("gilt" if hv else "iron")
	for sd: float in [-1.0, 1.0]:
		kit_box(k, p, f.call(base + u * sd * 0.42 + Vector3.UP * 0.75), Vector3(0.07, 1.5, 0.07), wood, Basis(u, Vector3.UP, n))
		kit_box(k, p, f.call(base + u * sd * 0.42 + Vector3.UP * 0.035 + n * 0.08), Vector3(0.09, 0.07, 0.3), wood.darkened(0.1), Basis(u, Vector3.UP, n))
	for yy: float in [0.35, 1.3]:
		kit_box(k, p, f.call(base + Vector3.UP * yy + n * 0.075), Vector3(0.98, 0.06, 0.05), wood.darkened(0.05), Basis(u, Vector3.UP, n), true)
	# spears standing in the rack
	for i in 4:
		var x := -0.3 + 0.2 * i
		var broken := not hv and i == 2
		var b0 := base + u * x + n * 0.12 + Vector3.UP * 0.07
		var ln := 1.0 if broken else 2.0
		var d := (Vector3.UP - n * 0.06 + u * (rng.randf_range(-0.04, 0.04) if hv else rng.randf_range(-0.1, 0.1))).normalized()
		var tp := b0 + d * ln
		k.bar(p, f.call(b0), f.call(tp), 0.016, Color(0.55, 0.42, 0.3) if hv else Color(0.25, 0.18, 0.13), 6)
		if broken:
			k.lathe(p, [[0.016, 0.0, CHAR2], [0.008, 0.05], [0.0, 0.07]], 4, f.call(tp), Callable(), kit_axis(d))
			continue
		k.lathe(k.st("iron"), [[0.018, -0.02, STEEL if hv else RUST], [0.016, 0.06], [0.04, 0.1], [0.03, 0.2], [0.0, 0.3]], 4, f.call(tp), Callable(), kit_axis(d))
	# shields hung on the rail
	for i in 2:
		var c := base + u * (-0.24 + 0.48 * i) + Vector3.UP * 1.0 + n * 0.11
		kit_round_shield(k, f, c, (n + Vector3.UP * 0.12).normalized(), 0.28, hv, look, rng, i)


# A round shield face out (n): heaven white with a gilt rim, a gilt sun boss; hell rust-rimmed black, split, a gash.
static func kit_round_shield(k, f: Callable, c: Vector3, n: Vector3, r: float, hv: bool, look: int, rng: RandomNumberGenerator, idx := 0) -> void:
	var p: SurfaceTool = k.st("paint")
	var ms: SurfaceTool = k.st("gilt" if hv else "iron")
	var face := WHITE if hv else (OXBLOOD.darkened(0.3) if (look + idx) % 2 == 0 else BLACKCLOTH)
	var ax := kit_axis(n)
	if hv or idx == 0:
		k.lathe(p, [[0.0, -0.03, face.darkened(0.2)], [r, -0.03], [r, 0.0, face], [r * 0.6, 0.012], [0.0, 0.016]], 20, f.call(c), Callable(), ax)
	else:
		# split: one half, broken across
		k.lathe(p, [[0.0, -0.03, face.darkened(0.2)], [r, -0.03], [r, 0.0, face], [r * 0.6, 0.012], [0.0, 0.016]], 20, f.call(c - Vector3.UP * 0.04), Callable(), ax.rotated(n, 0.3))
	k.torus(ms, f.call(c), n, r, 0.014, GOLD if hv else RUST, 16, 3)
	k.blob(ms, f.call(c + n * 0.02), Vector3(0.06, 0.06, 0.06), GOLD if hv else RUST, 5, 10)
	if hv:
		var u := Vector3.UP.cross(n).normalized()
		for i in 12:
			var a := TAU * i / 12.0
			var d := (u * cos(a) + n.cross(u).normalized() * sin(a))
			k.lathe(ms, [[0.0, 0.0, GOLD], [0.016, 0.0], [0.0, r * (0.42 if i % 2 == 0 else 0.3)]], 3, f.call(c + n * 0.018 + d * 0.07), Callable(), kit_axis(d))
	else:
		var u := Vector3.UP.cross(n).normalized()
		k.cbox(p, f.call(c + n * 0.016 + u * 0.08 + Vector3.UP * 0.05), Vector3(0.02, r * 1.1, 0.006), 0.002, Color(0.04, 0.03, 0.03), Basis(u, Vector3.UP, n).rotated(n, 0.5))


# A bird perched (feet on the surface), facing `face`: a white dove or a raven.
static func kit_bird(k, f: Callable, feet: Vector3, face: Vector3, sc: float, raven: bool) -> void:
	BK.bird(k, f.call(feet), face, sc, raven)


# A cobweb across a corner: c the corner, e1 / e2 the two edges it is strung along.
static func kit_web(k, f: Callable, c: Vector3, e1: Vector3, e2: Vector3, a1: float, a2: float) -> void:
	var p: SurfaceTool = k.st("paint")
	var col := Color(0.74, 0.73, 0.7)
	var ends := []
	for i in 5:
		var a := float(i) / 4.0 * PI * 0.5
		ends.append(c + e1 * cos(a) * a1 + e2 * sin(a) * a2)
	for e: Vector3 in ends:
		k.tube(p, [f.call(c), f.call(e)], 0.0015, col, 3, false)
	for fr: float in [0.35, 0.6, 0.85]:
		for i in 4:
			var a := c.lerp(ends[i], fr)
			var b := c.lerp(ends[i + 1], fr)
			k.tube(p, [f.call(a), f.call(c.lerp((a + b) * 0.5, 0.94)), f.call(b)], 0.0012, col, 3, false)


# Planks nailed across a window (c: the opening's middle on the face, u along, n out; w x h the opening): two or
# three boards across, a diagonal over them in its own layer, each cut to length, nail heads.
static func kit_boards(k, f: Callable, c: Vector3, u: Vector3, n: Vector3, w: float, h: float, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("own_oak_hell")
	var ir: SurfaceTool = k.st("iron")
	var col := Color(0.3, 0.25, 0.2)
	var bas := Basis(u, Vector3.UP, n)
	var ys := [-h * 0.32, 0.02, h * 0.3]
	for i in ys.size():
		var y: float = ys[i]
		var ln := w + 0.24 + rng.randf_range(-0.04, 0.06)
		var rot := rng.randf_range(-0.07, 0.07)
		var bc := c + Vector3.UP * y + n * 0.022 + u * rng.randf_range(-0.04, 0.04)
		k.board(p, f.call(bc), Vector3(ln, 0.15, 0.025), col.darkened(rng.randf_range(0.0, 0.25)), bas.rotated(n, rot), 0.005)
		for sd: float in [-1.0, 1.0]:
			k.lathe(ir, [[0.0, 0.0, IRON], [0.009, 0.0], [0.009, 0.004], [0.0, 0.006]], 5, f.call(bc + bas.rotated(n, rot) * Vector3(sd * (ln * 0.5 - 0.06), 0, 0.0125)), Callable(), kit_axis(n))
	var ang := atan2(h * 0.62, w + 0.1)
	var dl := sqrt(pow(w + 0.1, 2) + pow(h * 0.62, 2)) + 0.12
	var dc := c + n * 0.05
	k.board(p, f.call(dc), Vector3(dl, 0.13, 0.025), col.darkened(0.15), bas.rotated(n, ang), 0.005)
	for sd: float in [-1.0, 1.0]:
		k.lathe(ir, [[0.0, 0.0, IRON], [0.009, 0.0], [0.009, 0.004], [0.0, 0.006]], 5, f.call(dc + bas.rotated(n, ang) * Vector3(sd * (dl * 0.5 - 0.07), 0, 0.0125)), Callable(), kit_axis(n))


# An arrow stuck in something: its tip at `at` (sunk a little), its shaft out along `out`; fletched at the end (heaven
# white with a gilt nock, hell black); broken: only the front half, snapped.
static func kit_arrow(k, f: Callable, at: Vector3, out: Vector3, ln: float, hv: bool, broken := false) -> void:
	var p: SurfaceTool = k.st("paint")
	var d := out.normalized()
	var L := ln * (0.45 if broken else 1.0)
	var e := at + d * L
	k.bar(p, f.call(at - d * 0.04), f.call(e), 0.007, Color(0.62, 0.5, 0.36) if hv else Color(0.3, 0.23, 0.17), 4)
	if broken:
		k.lathe(p, [[0.007, 0.0, Color(0.5, 0.4, 0.3)], [0.0, 0.03]], 3, f.call(e), Callable(), kit_axis(d))
		return
	var b := kit_axis(d)
	var fc := PETAL if hv else Color(0.06, 0.05, 0.05)
	for i in 2:
		var s := (b.x if i == 0 else b.z)
		for sg: float in [1.0, -1.0]:
			k.quad(p, f.call(e - d * 0.16 + s * 0.008), f.call(e - d * 0.02 + s * 0.008), f.call(e - d * 0.03 + s * 0.035), f.call(e - d * 0.17 + s * 0.04), fc, s.cross(d) * sg)
			k.quad(p, f.call(e - d * 0.16 - s * 0.008), f.call(e - d * 0.02 - s * 0.008), f.call(e - d * 0.03 - s * 0.035), f.call(e - d * 0.17 - s * 0.04), fc, s.cross(d) * sg)
	if hv:
		k.blob(k.st("gilt"), f.call(e), Vector3.ONE * 0.012, GOLD, 3, 5)


# A board-and-batten shutter folded back on a wall: its hinge edge at `hinge` (the bottom of the window's side, on the
# face the shutter lies on), opening along u, n out; w x h. ang: turned in the wall's plane about its top hinge (hell:
# hanging off it). Heaven sky-painted with gilt strap hinges; hell rotten grey boards, rusted straps.
static func kit_shutter(k, f: Callable, hinge: Vector3, u: Vector3, n: Vector3, w: float, h: float, hv: bool, look: int, ang := 0.0, rng: RandomNumberGenerator = null) -> void:
	var p: SurfaceTool = k.st("paint") if hv else k.st("own_oak_hell")
	var ms: SurfaceTool = k.st("gilt" if hv else "iron")
	var col := (SKY if look == 0 else Color(0.36, 0.55, 0.82)) if hv else Color(0.3, 0.26, 0.22)
	var mc := GOLD if hv else RUST
	var piv := hinge + Vector3.UP * (h - 0.15)
	var R := Basis(n, ang)
	var at := func(x: float, y: float, z: float) -> Vector3: return piv + R * (u * x + Vector3.UP * (y - (h - 0.15)) + n * z)
	var bas := Basis(u, Vector3.UP, n).rotated(n, ang) if ang != 0.0 else Basis(u, Vector3.UP, n)
	var bw := (w - 0.008) / 3.0
	for i in 3:
		var hh := h - (0.0 if hv else 0.06 * float(i % 2))
		k.board(p, f.call(at.call(bw * 0.5 + i * (bw + 0.004), hh * 0.5, 0.012)), Vector3(bw, hh, 0.02), col.darkened(0.04 * (i % 2)), bas, 0.004)
	for yy: float in [0.15, h - 0.15]:
		k.board(p, f.call(at.call(w * 0.5, yy, 0.03)), Vector3(w - 0.04, 0.07, 0.016), col.darkened(0.08), bas, 0.004)
		# (the strap's back laid against the rail; closed too (Dec 20): at the hinge it runs past the rail's end)
		kit_box(k, ms, f.call(at.call(w * 0.32, yy, 0.0405)), Vector3(w * 0.6, 0.005, 0.03), mc, Basis(bas.x, bas.z, -bas.y), true)
		k.bar(ms, f.call(at.call(-0.006, yy - 0.035, 0.016)), f.call(at.call(-0.006, yy + 0.035, 0.016)), 0.009, mc, 6)


# A copy of a built mesh with some triangles left out (keep(centre) false) and/or its colours changed; cached in cache.
static func kit_remesh(cache: Dictionary, src: ArrayMesh, tag: String, hv: bool, look: int, keep: Callable, recol: Callable) -> ArrayMesh:
	var key := "%d:%s:%s:%d" % [src.get_instance_id(), tag, hv, look]
	if cache.has(key):
		return cache[key]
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
			# (keep(centre), keep(centre, normal) or keep(centre, normal, colour): the normal the way the face looks)
			var na := keep.get_argument_count()
			var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
			for t in range(0, idx.size(), 3):
				var a := verts[idx[t]]
				var b := verts[idx[t + 1]]
				var c := verts[idx[t + 2]]
				var ok: bool
				if na <= 1:
					ok = keep.call((a + b + c) / 3.0)
				elif na == 2:
					ok = keep.call((a + b + c) / 3.0, (c - a).cross(b - a).normalized())
				else:
					ok = keep.call((a + b + c) / 3.0, (c - a).cross(b - a).normalized(), cols[idx[t]] if cols.size() > 0 else Color.WHITE)
				if ok:
					ni.append(idx[t])
					ni.append(idx[t + 1])
					ni.append(idx[t + 2])
			if ni.is_empty():
				continue
			arrays[Mesh.ARRAY_INDEX] = ni
		if recol.is_valid() and arrays[Mesh.ARRAY_COLOR] != null:
			var pc: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			for i in pc.size():
				pc[i] = recol.call(pc[i])
			arrays[Mesh.ARRAY_COLOR] = pc
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(out.get_surface_count() - 1, src.surface_get_material(si))
		out.surface_set_name(out.get_surface_count() - 1, src.surface_get_name(si))
	cache[key] = out
	return out
