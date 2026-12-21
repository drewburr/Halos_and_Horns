# Heavenly / Hellish Archery range (base medieval/building_archeryrange_blue: refined_village_a.gd `_archery`: an
# octagonal stone tower with its door on the front face, arrow slits, a corbelled band, a jettied framed top stage with
# a big target on its front and a slate spire; a two-storey framed hall on its left with a gable roof along x; a yard in
# front with two targets on easels, boulders, a bow rack and a basket of arrows).
# Third pass (note #25, Dec 18), rebuilt from an empty file. One of the castle set (castle.gd's family kit).
#   heaven: the host's archers practise here, and every arrow finds the gold. The targets are painted sky, white and
#     gold, ringed in gilt, three white-fletched arrows in each centre; a gilt arrow weathervane on the spire and gilt
#     hip rolls; sky banners with gilt bands down the tower; brass lanterns and a garland at the tower door, white roses
#     trained up the tower and the hall's end, lily beds; the hall's windows with sky shutters folded back and window
#     boxes of lilies; a white quiver with gilt bands hung on the bow rack; a white shooting line pegged across the yard
#     and a wind flag on a white pole; doves on the hall's ridge and the big target.
#   hell: the range was abandoned, then taken over: its new archers shoot at a straw angel. The effigy stands in the
#     lane (a sack body in a torn grey robe, a bent tin halo on a wire, one plank wing left on, the other on the ground,
#     chained to its post) stuck full of black-fletched arrows; arrows everywhere else too (all round the targets, in
#     the stage wall round the big one, in the hall's wall and the ground), snapped bows under the rack, a quiver
#     spilled. The targets are charred and grimy; the spire burnt through (charred battens in the hole, slates down in
#     the yard), its finial bent; the hall's roof burnt through too, soot up it; its windows boarded, shutters hanging
#     off one hinge, a rotten window box, plaster fallen off its back wall to the laths; torn and scorched banners, one
#     off its bracket; the wind flag snapped; dead brambles; cobwebs over the hall door; a sickly lantern; one skull on a
#     pike in the yard; ravens.
# Everything is placed in the builder's own (raw) measures and mapped onto the fitted model by _f.
extends RefCounted

const CW = preload("res://scripts/cobweb.gd")
const HH = preload("res://scripts/holy_houses.gd")
const CK = preload("res://scripts/holy_houses/castle.gd")

const SC := Vector3(0.991291, 0.999071, 0.994371)   # the fit's scale and offset
const OF := Vector3(0.0188, 0.009991, -0.021646)

const TC := Vector2(2.0, -1.62)    # the tower: shaft apothem (R 2.6), plinth's (to 0.65), the band's (5.62 - 6.28)
const APO := 2.4021
const APO_PL := 2.5314
const APO_ST := 2.642              # the framed top stage's plaster (6.48 - 8.53), windows 7.08 - 7.98 on all but face 1
const SP_TOP := 10.62
const HX0 := -4.95                 # the hall: x, its front and back plaster, the ridge
const HX1 := -0.352
const HZ1 := 1.1
const HZ0 := -3.62
const HZC := -1.26
const RIDGE_Y := 6.145
const PROUD := 0.065               # clear of the framing's timbers (their faces 5.7 cm off the plaster)
const RACK := [-1.45, -0.45]       # the bow rack's posts (z 1.6, to 1.5 high; the bar at 1.42)
const RACK_Z := 1.6
const EFFIGY := Vector3(-2.15, 0.0, 3.1)
const WIND := Vector3(0.7, 0.0, 3.55)

const GOLD := CK.GOLD
const WHITE := CK.WHITE
const SKY := CK.SKY
const AZURE := CK.AZURE
const RUST := CK.RUST
const CHAR := CK.CHAR
const CHAR2 := CK.CHAR2
const STRAW := Color(0.62, 0.5, 0.3)

static var _cache := {}


static func _f(p: Vector3) -> Vector3:
	return p * SC + OF


static func F() -> Callable:
	return func(p: Vector3) -> Vector3: return _f(p)


static func material(bucket: String) -> Material:
	return CK.kit_material(bucket)


# The tower's face j (1 the front, +z; j's normal at 45 (j + 1) degrees): [the middle at height y, apothem + off out,
# along (right seen from outside), u, n]
static func _tw(j: int, y: float, apo: float, off := 0.0, along := 0.0) -> Array:
	var n := CK._dir(45.0 * (j + 1))
	var u := Vector3.UP.cross(n)
	return [Vector3(TC.x, y, TC.y) + n * (apo + off) + u * along, u, n]


# The three targets: [centre, face normal, radius, half thickness] (the front's at c + n * th)
static func _targets() -> Array:
	var out := [[Vector3(2.0, 7.43, 1.2023), Vector3.BACK, 0.72, 0.72 * 0.22]]
	for e: Array in [[-3.2, 1.8, 0.4], [-3.4, 4.15, 0.2]]:
		var b := Basis(Vector3.UP, float(e[2]))
		out.append([Vector3(e[0], 1.05, e[1]), (b * Vector3(0.96, 0.27, 0)).normalized(), 0.55, 0.55 * 0.22])
	return out


# A point on a target's face: at radius rr, angle a (from its right), out of it by off
static func _tp(t: Array, rr: float, a: float, off := 0.0) -> Vector3:
	var y: Vector3 = t[1]
	var x := Vector3.UP.cross(y).normalized()
	var z := x.cross(y)
	return (t[0] as Vector3) + (x * cos(a) + z * sin(a)) * rr * float(t[2]) + y * (float(t[3]) + off)


# The hall's windows: [middle of the bottom on the plaster, along, out, width, height]
static func _hw(i: int) -> Array:
	match i:
		0: return [Vector3(-3.9, 1.1, HZ1), Vector3.RIGHT, Vector3.BACK, 0.7, 0.8]           # front, left
		1: return [Vector3(-1.902, 1.1, HZ1), Vector3.RIGHT, Vector3.BACK, 0.7, 0.8]         # front, right (by the door)
		2: return [Vector3(-2.649, 3.1, HZ1), Vector3.RIGHT, Vector3.BACK, 0.7, 0.8]         # front, upper
		3: return [Vector3(-2.102, 1.1, HZ0), Vector3.LEFT, Vector3.FORWARD, 0.7, 0.8]       # back
		4: return [Vector3(HX0, 1.1, -2.07), Vector3.FORWARD, Vector3.LEFT, 0.7, 0.8]        # left end, back one
		5: return [Vector3(HX0, 1.1, -0.45), Vector3.FORWARD, Vector3.LEFT, 0.7, 0.8]        # left end, front one
		_: return [Vector3(HX0, 3.1, -1.28), Vector3.FORWARD, Vector3.LEFT, 0.7, 0.8]        # left end, upper


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4401 + (0 if hv else 50) + look * 7
	if hv:
		_heaven(k, look, rng)
	else:
		_hell(k, look, rng)


# ================================================================ heaven

static func _heaven(k, look: int, rng: RandomNumberGenerator) -> void:
	var f := F()
	_vane(k, f)
	# banners down the tower's two front corner faces (under the corbels, over the slits) and its back
	for e: Array in [[0, 0.95], [2, 0.95], [5, 2.2]]:
		var h := _tw(e[0], 5.18, APO, 0.06)
		CK.kit_banner(k, f, h[0], h[1], h[2], 0.36, e[1], true, look, rng, 0.0, false, 0.06)
	# the targets: a gilt rim, three arrows in the gold
	for t: Array in _targets():
		var s: float = float(t[2]) / 0.72
		k.torus(k.st("gilt"), f.call((t[0] as Vector3) + (t[1] as Vector3) * float(t[3]) * 0.8), t[1], float(t[2]) * 0.985, 0.02 * s, GOLD, 16, 4)
		for i in 3:
			var a := TAU * i / 3.0 + rng.randf() * 0.6
			var dir := ((t[1] as Vector3) + Vector3(rng.randf_range(-0.06, 0.06), rng.randf_range(-0.04, 0.06), rng.randf_range(-0.06, 0.06))).normalized()
			CK.kit_arrow(k, f, _tp(t, rng.randf_range(0.04, 0.13), a, -0.03), dir, 0.62, true)
	# the tower door: lanterns, a garland over it, lily beds either side; roses up the two front corner faces
	for sd: float in [-1.0, 1.0]:
		var h := _tw(1, 2.2, APO, 0.0, sd * 0.74)
		CK.kit_lantern(k, f, h[0], h[2], true, rng)
		CK.kit_lily_bed(k, f, Vector3(TC.x + sd * 0.8, 0.0, 1.17), Vector3.RIGHT, Vector3.BACK, 0.2, 2, rng)
	var g0 := _tw(1, 2.52, APO, 0.0, -0.62)
	var g1 := _tw(1, 2.52, APO, 0.0, 0.62)
	CK.kit_swag(k, f, g0[0], g1[0], Vector3.BACK, 0.16, rng)
	for e: Array in [[0, 0.56], [2, -0.56]]:
		var h := _tw(e[0], 0.0, APO, 0.15, e[1])
		CK.kit_climber(k, f, h[0], h[1], h[2], 3.1, 0.26, true, rng)
	# the hall: window boxes under every window but the back one, sky shutters folded back on four, roses on its end
	for i in 7:
		var w := _hw(i)
		if i != 3:
			CK.kit_window_box(k, f, (w[0] as Vector3) + (w[2] as Vector3) * 0.05, w[2], 0.66, true, rng)
		if i in [0, 2, 3, 4]:
			for sd: float in [-1.0, 1.0]:
				var hinge: Vector3 = (w[0] as Vector3) + (w[1] as Vector3) * sd * float(w[3]) * 0.5 + (w[2] as Vector3) * PROUD
				CK.kit_shutter(k, f, hinge, (w[1] as Vector3) * sd, w[2], 0.34, 0.8, true, look)
	CK.kit_climber(k, f, Vector3(HX0 - 0.12, 0.0, -1.1), Vector3.FORWARD, Vector3.LEFT, 2.0, 0.16, true, rng)
	CK.kit_lily_bed(k, f, Vector3(-3.75, 0.0, HZ1 + 0.22), Vector3.RIGHT, Vector3.BACK, 0.3, 2, rng)
	CK.kit_lantern(k, f, Vector3(-0.44, 2.05, HZ1 + 0.058), Vector3.BACK, true, rng)
	# the yard: a quiver on the rack, the shooting line, the wind flag
	_quiver(k, f, rng)
	var p: SurfaceTool = k.st("paint")
	var lx := 0.35
	for z: float in [1.95, 3.0, 4.2]:
		k.bar(p, f.call(Vector3(lx, -0.05, z)), f.call(Vector3(lx, 0.12, z)), 0.022, WHITE, 6)
		k.blob(k.st("gilt"), f.call(Vector3(lx, 0.13, z)), Vector3.ONE * 0.028, GOLD, 3, 6)
	k.bar(p, f.call(Vector3(lx, 0.085, 1.95)), f.call(Vector3(lx, 0.085, 4.2)), 0.008, WHITE, 4)
	k.bar(p, f.call(WIND - Vector3.UP * 0.1), f.call(WIND + Vector3.UP * 2.5), 0.03, WHITE, 8)
	k.lathe(k.st("gilt"), [[0.0, 2.48, GOLD], [0.05, 2.5], [0.06, 2.56], [0.0, 2.64]], 8, f.call(Vector3(WIND.x, 0.0, WIND.z)))
	CK._streamer(k, f, WIND + Vector3.UP * 2.42, 0.22, 1.0, [SKY if look == 0 else AZURE, GOLD])
	CK.kit_box(k, k.st("own_stone_holy"), f.call(WIND + Vector3.UP * 0.06), Vector3(0.24, 0.12, 0.24), Color(0.6, 0.6, 0.57, 0.2))
	# doves
	CK.kit_bird(k, f, Vector3(-3.6, RIDGE_Y + 0.004, HZC), CK._dir(70.0), 1.3, false)
	CK.kit_bird(k, f, Vector3(-1.5, RIDGE_Y + 0.004, HZC), CK._dir(200.0), 1.3, false)
	CK.kit_bird(k, f, Vector3(2.12, 8.155, 1.22), CK._dir(100.0), 1.2, false)


# A gilt arrow weathervane on the spire's apex (its lead finial goes): a turned boss and ball, a rod, the arrow
# swinging on it (heading +x), a small star on top.
static func _vane(k, f: Callable) -> void:
	var g: SurfaceTool = k.st("gilt")
	var a := Vector3(TC.x, 0.0, TC.y)
	k.lathe(g, [[0.0, 10.47, GOLD], [0.13, 10.5], [0.12, 10.6, null, true], [0.07, 10.7], [0.04, 10.78], [0.0, 10.8]], 10, f.call(a))
	k.blob(g, f.call(a + Vector3.UP * 10.86), Vector3.ONE * 0.065, GOLD, 5, 10)
	k.bar(g, f.call(a + Vector3.UP * 10.78), f.call(a + Vector3.UP * 11.62), 0.016, GOLD, 6)
	var c := a + Vector3.UP * 11.3
	k.bar(g, f.call(c - Vector3.RIGHT * 0.42), f.call(c + Vector3.RIGHT * 0.3), 0.012, GOLD, 6)
	k.torus(g, f.call(c), Vector3.UP, 0.024, 0.008, GOLD, 8, 3)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.075, 0.0], [0.0, 0.18]], 4, f.call(c + Vector3.RIGHT * 0.3), Callable(), CK.kit_axis(Vector3.RIGHT))
	CK.kit_slab(k, f, [c - Vector3.RIGHT * 0.42 + Vector3.UP * 0.02, c - Vector3.RIGHT * 0.3 + Vector3.UP * 0.02, c - Vector3.RIGHT * 0.36 + Vector3.UP * 0.15, c - Vector3.RIGHT * 0.5 + Vector3.UP * 0.15], Vector3.BACK, -0.004, 0.004, GOLD, g, true)
	CK.kit_slab(k, f, [c - Vector3.RIGHT * 0.42 - Vector3.UP * 0.02, c - Vector3.RIGHT * 0.5 - Vector3.UP * 0.15, c - Vector3.RIGHT * 0.36 - Vector3.UP * 0.15, c - Vector3.RIGHT * 0.3 - Vector3.UP * 0.02], Vector3.BACK, -0.004, 0.004, GOLD, g, true)
	CK.kit_star(k, f, a + Vector3.UP * 11.66, Vector3.RIGHT, Vector3.BACK, 0.09, GOLD, g, true)   # (fins and star free in the air: closed, Dec 20)


# A white leather quiver with gilt bands hung on the rack's right post, five white-fletched arrows in it.
static func _quiver(k, f: Callable, rng: RandomNumberGenerator) -> void:
	var c := Vector3(RACK[1], 0.0, RACK_Z + 0.04 + 0.085)
	var p: SurfaceTool = k.st("paint")
	k.lathe(p, [[0.0, 0.74, WHITE.darkened(0.06)], [0.06, 0.74], [0.075, 0.8], [0.075, 1.28], [0.07, 1.3, WHITE.darkened(0.25)], [0.0, 1.22]], 10, f.call(c))
	for y: float in [0.86, 1.2]:
		k.torus(k.st("gilt"), f.call(c + Vector3.UP * y), Vector3.UP, 0.077, 0.008, GOLD, 10, 3)
	k.bar(p, f.call(c + Vector3(0.0, 1.27, -0.07)), f.call(Vector3(RACK[1], 1.44, RACK_Z + 0.045)), 0.012, Color(0.55, 0.42, 0.3), 4)
	for i in 5:
		var a := TAU * i / 5.0
		var d := (Vector3(cos(a) * 0.12, 1.0, sin(a) * 0.12)).normalized()
		CK.kit_arrow(k, f, c + Vector3(cos(a) * 0.035, 1.0, sin(a) * 0.035), d, 0.5, true)


# ================================================================ hell

static func _hell(k, look: int, rng: RandomNumberGenerator) -> void:
	var f := F()
	CK.kit_bent_rod(k, f, Vector3(TC.x, SP_TOP, TC.y), 0.85, 0.45, true, rng)
	_spire_hole(k, f, rng)
	_hall_hole(k, f, rng)
	# banners: torn, scorched, one off its bracket
	var hb := [[0, 0.95, 0.65, false], [2, 0.95, 0.5, true], [5, 2.0, 0.8, false]]
	for e: Array in hb:
		var h := _tw(e[0], 5.18, APO, 0.06)
		CK.kit_banner(k, f, h[0], h[1], h[2], 0.36, e[1], false, look, rng, e[2], e[3], 0.06)
	# the targets: more arrows all over them, black-fletched, a couple snapped
	for t: Array in _targets():
		for i in 4:
			var a := rng.randf() * TAU
			var dir := ((t[1] as Vector3) + Vector3(rng.randf_range(-0.25, 0.25), rng.randf_range(-0.15, 0.2), rng.randf_range(-0.25, 0.25))).normalized()
			CK.kit_arrow(k, f, _tp(t, rng.randf_range(0.45, 0.92), a, -0.03), dir, 0.62, false, i == 3)
	# misses in the stage wall round the big target and in the hall's front
	for e: Array in [[1, 7.95, -0.85], [1, 7.1, 0.9], [1, 8.3, 0.55], [0, 7.6, -0.75], [2, 6.9, 0.7]]:
		var h := _tw(e[0], e[1], APO_ST, 0.0, e[2])
		var d := ((h[2] as Vector3) + Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(-0.1, 0.25), rng.randf_range(-0.2, 0.2))).normalized()
		CK.kit_arrow(k, f, (h[0] as Vector3) - (h[2] as Vector3) * 0.02, d, 0.62, false, rng.randf() < 0.3)
	for q: Vector3 in [Vector3(-3.0, 1.55, HZ1), Vector3(-1.1, 2.55, HZ1), Vector3(-2.75, 2.75, HZ1), Vector3(-4.6, 1.2, HZ1)]:
		var d := (Vector3.BACK + Vector3(rng.randf_range(0.1, 0.5), rng.randf_range(-0.05, 0.25), 0.0)).normalized()
		CK.kit_arrow(k, f, q + Vector3.BACK * 0.03, d, 0.62, false)
	# arrows stuck in the ground round the targets and the effigy, slanting back toward the shooters
	for i in 9:
		var q := Vector3(rng.randf_range(-4.1, -1.2), 0.0, rng.randf_range(1.55, 4.4))
		if Vector2(q.x - EFFIGY.x, q.z - EFFIGY.z).length() < 0.35:
			continue
		var d := Vector3(rng.randf_range(0.6, 1.0), rng.randf_range(0.5, 0.9), rng.randf_range(-0.3, 0.3)).normalized()
		CK.kit_arrow(k, f, q - Vector3.UP * 0.02, d, 0.62, false, i % 4 == 3)
	_effigy(k, f, look, rng)
	# the hall: boarded windows, shutters hanging off a hinge, a rotten window box, soot over the upper window; the
	# plaster fallen off the back wall
	for i: int in [0, 3, 4, 2]:
		var w := _hw(i)
		var c: Vector3 = (w[0] as Vector3) + Vector3.UP * float(w[4]) * 0.5 + (w[2] as Vector3) * 0.06
		CK.kit_boards(k, f, c, w[1], w[2], w[3], w[4], rng)
	for e: Array in [[1, -1.0, -0.42], [5, 1.0, 0.38], [6, -1.0, -0.3]]:
		var w := _hw(e[0])
		var sd: float = e[1]
		var hinge: Vector3 = (w[0] as Vector3) + (w[1] as Vector3) * sd * float(w[3]) * 0.5 + (w[2] as Vector3) * PROUD
		CK.kit_shutter(k, f, hinge, (w[1] as Vector3) * sd, w[2], 0.34, 0.8, false, look, e[2])
	var w5 := _hw(5)
	CK.kit_window_box(k, f, (w5[0] as Vector3) + (w5[2] as Vector3) * 0.05, w5[2], 0.66, false, rng)
	var w2 := _hw(2)
	CK.kit_soot(k, f, (w2[0] as Vector3) + Vector3.UP * 0.78, Vector3.RIGHT, Vector3.BACK, 0.42, 0.45, 0.8)
	CK.kit_soot(k, f, Vector3(-0.927, 2.22, HZ1), Vector3.RIGHT, Vector3.BACK, 0.4, 0.75, 0.7)
	_laths(k, f, rng)
	for i in 2:
		var tw := _tw(i * 2, 4.05, APO)
		CK.kit_soot(k, f, tw[0], tw[1], tw[2], 0.28, 1.0, 0.75)
	var d0 := _tw(1, 2.0, APO)
	CK.kit_soot(k, f, d0[0], d0[1], d0[2], 0.55, 1.4, 0.7)
	var sw := _tw(0, 7.98, APO_ST)
	CK.kit_boards(k, f, (sw[0] as Vector3) - Vector3.UP * 0.45 + (sw[2] as Vector3) * 0.06, sw[1], sw[2], 0.64, 0.9, rng)
	CW.web(k, f.call(Vector3(-1.298, 2.247, HZ1 - 0.057)), Vector3.RIGHT, Vector3.DOWN, 0.26, 0.28, Vector3.BACK)
	CW.web(k, f.call(Vector3(-0.556, 2.247, HZ1 - 0.057)), Vector3.LEFT, Vector3.DOWN, 0.24, 0.26, Vector3.BACK)
	CK.kit_lantern(k, f, Vector3(-0.44, 2.05, HZ1 + 0.058), Vector3.BACK, false, rng)
	# dead brambles up the tower and the hall's end
	var br := _tw(2, 0.0, APO, 0.15, -0.56)
	CK.kit_climber(k, f, br[0], br[1], br[2], 2.6, 0.26, false, rng)
	CK.kit_climber(k, f, Vector3(HX0 - 0.12, 0.0, -2.9), Vector3.FORWARD, Vector3.LEFT, 1.8, 0.16, false, rng)
	# the yard: snapped bows under the rack, a spilled quiver, the snapped wind flag, slates and rubble down from the
	# holes, the skull on its pike
	_rack_wreck(k, f, rng)
	_wind_snapped(k, f, rng)
	CK.kit_rubble(k, f, Vector3(0.85, 0.005, 1.3), Vector3.RIGHT * 0.45, Vector3.BACK * 0.25, 9, look, rng, true)
	CK.kit_rubble(k, f, Vector3(-2.55, 0.005, HZ1 + 0.38), Vector3.RIGHT * 0.35, Vector3.BACK * 0.15, 9, look, rng, true)
	CK.kit_pike(k, f, Vector3(-0.35, 0.0, 4.2), 1.9, (Vector3.BACK + Vector3.RIGHT * 0.5).normalized(), rng)
	# ravens
	CK.kit_bird(k, f, Vector3(-2.3, RIDGE_Y + 0.004, HZC), CK._dir(60.0), 1.5, true)
	CK.kit_bird(k, f, Vector3(1.85, 8.155, 1.2), CK._dir(120.0), 1.4, true)


# The straw angel in the lane, facing the shooters (+x): a post and crossbar, a stuffed sack body and head, a torn grey
# robe, a bent tin halo on a wire, one plank wing on its arm and the other down in the dirt, a chain round the post, and
# a dozen arrows in it.
static func _effigy(k, f: Callable, look: int, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var b := EFFIGY
	var fw := Vector3.RIGHT
	var sd := Vector3.BACK
	var wood := Color(0.27, 0.2, 0.14)
	k.bar(p, f.call(b - Vector3.UP * 0.2), f.call(b + Vector3.UP * 1.72), 0.045, wood, 6)
	k.bar(p, f.call(b + Vector3.UP * 1.38 - sd * 0.55), f.call(b + Vector3.UP * 1.38 + sd * 0.55), 0.035, wood, 6)
	k.blob(p, f.call(b + Vector3.UP * 0.02), Vector3(0.16, 0.04, 0.16), Color(0.22, 0.17, 0.12), 3, 8, 0.3)
	var body := b + Vector3.UP * 1.08
	k.blob(p, f.call(body), Vector3(0.15, 0.36, 0.22), STRAW, 5, 9, 0.18)
	var head := b + Vector3.UP * 1.66
	k.blob(p, f.call(head), Vector3(0.12, 0.14, 0.12), Color(0.55, 0.45, 0.31), 4, 8, 0.15)
	for e: float in [-1.0, 1.0]:   # stitched-cross eyes
		var ec := head + fw * 0.118 + sd * e * 0.045 + Vector3.UP * 0.02
		for g: float in [-1.0, 1.0]:
			k.bar(p, f.call(ec + (Vector3.UP + sd * g) * 0.016), f.call(ec - (Vector3.UP + sd * g) * 0.016), 0.004, CHAR, 3)
	# the halo, knocked askew on its wire
	var ir: SurfaceTool = k.st("iron")
	var tin := Color(0.5, 0.48, 0.44)
	var hc := head + Vector3.UP * 0.24 - fw * 0.03 + sd * 0.04
	k.tube(ir, [f.call(head - fw * 0.11 + Vector3.UP * 0.04), f.call(head - fw * 0.13 + Vector3.UP * 0.18), f.call(hc - fw * 0.15)], 0.006, RUST, 4)
	k.torus(ir, f.call(hc), (Vector3.UP + sd * 0.55 + fw * 0.2).normalized(), 0.15, 0.013, tin, 14, 4)
	# the robe off the crossbar, in front of the sack
	CK.kit_cloth(k, f, b + Vector3.UP * 1.36 + fw * 0.17, sd, fw, 0.3, 1.0, Color(0.62, 0.6, 0.56) if look == 0 else Color(0.5, 0.5, 0.5), [], rng, 0.75, 0.6)
	# the wing still on (the arm's far end, fanned up and back), its boards grimy white
	var wc := Color(0.78, 0.76, 0.7) if look == 0 else Color(0.66, 0.65, 0.62)
	var root := b + Vector3.UP * 1.38 - sd * 0.5 - fw * 0.06
	for i in 3:
		var ang := 0.55 + 0.3 * i
		var dirw := (-sd * cos(ang) + Vector3.UP * sin(ang)).normalized()
		var ln := 0.75 - 0.15 * i
		var bas := Basis(dirw.cross(fw), dirw, fw).orthonormalized()
		k.board(p, f.call(root + dirw * ln * 0.5 - fw * 0.03 * i), Vector3(0.11, ln, 0.02), wc.darkened(0.08 * i), bas, 0.004)
	# the other wing on the ground below, two of its boards scattered
	for i in 2:
		var gc := b + sd * (0.6 + 0.25 * i) + fw * (0.25 - 0.3 * i) + Vector3.UP * (0.012 + 0.022 * i)
		var bas := Basis(Vector3.UP, 0.4 + 1.1 * i) * Basis(Vector3.RIGHT, -PI * 0.5)
		k.board(p, f.call(gc), Vector3(0.11, 0.7 - 0.12 * i, 0.02), wc.darkened(0.15), bas, 0.004)
	# a chain round the post down to a ring stake
	CK.kit_chain(k, f, [b + Vector3.UP * 0.55 + fw * 0.07, b + Vector3.UP * 0.25 + fw * 0.3 + sd * 0.1, b + fw * 0.48 + sd * 0.14 + Vector3.UP * 0.05], 0.04)
	k.torus(ir, f.call(b + Vector3.UP * 0.55), Vector3.UP, 0.06, 0.012, RUST, 10, 3)
	k.bar(ir, f.call(b + fw * 0.5 + sd * 0.14 - Vector3.UP * 0.1), f.call(b + fw * 0.5 + sd * 0.14 + Vector3.UP * 0.08), 0.014, RUST, 5)
	# the arrows: in the sack, the head, the robe
	for i in 11:
		var a := rng.randf_range(-1.2, 1.2)
		var yy := rng.randf_range(-0.28, 0.3)
		var q: Vector3
		if i < 2:
			q = head + (fw * cos(a) + sd * sin(a)) * 0.115 + Vector3.UP * rng.randf_range(-0.05, 0.06)
		else:
			q = body + Vector3.UP * yy + (fw * cos(a) * 0.15 + sd * sin(a) * 0.22) * sqrt(maxf(0.0, 1.0 - pow(yy / 0.36, 2))) * 0.95
			if absf(a) < 0.55:
				q = Vector3(b.x + 0.175, q.y, q.z)   # (through the robe)
		var d := (fw + sd * rng.randf_range(-0.35, 0.35) + Vector3.UP * rng.randf_range(-0.05, 0.25)).normalized()
		CK.kit_arrow(k, f, q - d * 0.02, d, 0.62, false, i % 5 == 4)


# The rack's bows snapped and thrown down under it, its quiver spilled on the ground.
static func _rack_wreck(k, f: Callable, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var wood := Color(0.36, 0.26, 0.17)
	for i in 3:
		var c := Vector3(lerpf(RACK[0], RACK[1], 0.2 + 0.3 * i), 0.0, RACK_Z + 0.35 + 0.1 * (i % 2))
		var yaw := rng.randf_range(-0.6, 0.6)
		var ax := Basis(Vector3.UP, yaw) * Vector3.RIGHT
		var bl := Basis(Vector3.UP, yaw) * Vector3.BACK
		var pts := []
		for j in 5:
			var t := float(j) / 4.0
			pts.append(f.call(c + ax * (t - 0.5) * 0.7 + bl * sin(t * PI) * 0.12 + Vector3.UP * 0.02))
		k.tube(p, pts, 0.014, wood, 5)
		var c2 := c + ax * 0.42 + bl * 0.15
		k.tube(p, [f.call(c2 + Vector3.UP * 0.02), f.call(c2 + ax * 0.2 + bl * 0.06 + Vector3.UP * 0.02), f.call(c2 + ax * 0.38 - bl * 0.02 + Vector3.UP * 0.02)], 0.013, wood, 5)
	var q := Vector3(0.0, 0.0, RACK_Z + 0.55)
	k.lathe(p, [[0.0, 0.0, Color(0.25, 0.2, 0.15)], [0.07, 0.0], [0.075, 0.06], [0.075, 0.5], [0.0, 0.5]], 9, f.call(q + Vector3.UP * 0.075), Callable(), CK.kit_axis(Vector3(0.9, 0.0, 0.4).normalized()))
	for i in 4:
		var d := Vector3(0.9, 0.0, 0.4).normalized().rotated(Vector3.UP, rng.randf_range(-0.5, 0.5))
		CK.kit_arrow(k, f, q + Vector3(0.5, 0.04, 0.2) + d * 0.05 * i + Vector3(0, 0, 0.06 * i), d, 0.6, false)


# The wind flag snapped: the stump of its pole in the stone, the top half lying in the yard with a black rag.
static func _wind_snapped(k, f: Callable, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var pole := Color(0.34, 0.3, 0.26)
	CK.kit_box(k, k.st("own_stone_hell"), f.call(WIND + Vector3.UP * 0.06), Vector3(0.24, 0.12, 0.24), Color(0.6, 0.6, 0.57, 0.2))
	k.bar(p, f.call(WIND - Vector3.UP * 0.1), f.call(WIND + Vector3.UP * 1.15), 0.03, pole, 8)
	k.lathe(p, [[0.03, 0.0, pole], [0.016, 0.06, CHAR2], [0.0, 0.14, CHAR2]], 6, f.call(WIND + Vector3.UP * 1.15), Callable(), CK.kit_axis(Vector3(0.2, 1.0, 0.0).normalized()))
	var a := WIND + Vector3(0.25, 0.035, 0.2)
	var e := a + Vector3(1.25, 0.0, -0.25)
	k.bar(p, f.call(a), f.call(e), 0.03, pole, 8)
	CK.kit_cloth(k, f, WIND + Vector3(0.035, 1.08, 0.0), Vector3.FORWARD, Vector3.RIGHT, 0.1, 0.4, CK.BLACKCLOTH, [], rng, 0.8, 0.6)


# The plaster fallen off the hall's back wall between two studs: the laths behind, lumps on the ground.
static func _laths(k, f: Callable, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var n := Vector3.FORWARD
	var u := Vector3.LEFT
	var c := Vector3(-3.7, 1.82, HZ0)
	var N := 10
	var rim := []
	for i in N:
		var a := TAU * i / N
		rim.append(c + u * cos(a) * 0.27 * rng.randf_range(0.8, 1.0) + Vector3.UP * sin(a) * 0.31 * rng.randf_range(0.8, 1.0) + n * 0.005)
	for i in N:
		k.tri(p, f.call(c + n * 0.005), f.call(rim[i]), f.call(rim[(i + 1) % N]), Color(0.16, 0.13, 0.1), n)
	for j in 8:
		var y := -0.27 + 0.075 * j
		var hw := 0.27 * sqrt(maxf(0.0, 1.0 - pow(y / 0.31, 2))) - 0.02
		if hw < 0.05:
			continue
		k.board(p, f.call(c + Vector3.UP * y + n * 0.014 + u * rng.randf_range(-0.02, 0.02)), Vector3(hw * 2.0, 0.035, 0.01), Color(0.4, 0.31, 0.22), Basis(u, Vector3.UP, n), 0.002)
	for i in 6:
		var q := Vector3(c.x + rng.randf_range(-0.35, 0.35), 0.03, HZ0 - 0.2 - rng.randf_range(0.0, 0.25))
		CK.kit_box(k, p, f.call(q), Vector3(rng.randf_range(0.06, 0.13), 0.035, rng.randf_range(0.05, 0.1)), Color(0.72, 0.7, 0.64), Basis(Vector3.UP, rng.randf() * TAU))


# A burnt hole through the spire's front face: the dark under, charred battens across, broken slates round it, soot up
# the slope.
static func _spire_hole(k, f: Callable, rng: RandomNumberGenerator) -> void:
	var nrm := Vector3(0.0, 1.0, 0.7268).normalized()
	var up := Vector3(0.0, 0.7268, -1.0).normalized()
	var at := func(x: float, z: float, off: float) -> Vector3: return Vector3(x, 9.4425 - 0.7268 * z, z) + nrm * off
	_hole(k, f, at, Vector3.RIGHT, up, nrm, Vector2(2.15, 0.3), 0.27, 0.22, rng)


# A burnt hole through the hall roof's front slope, likewise, its slates down in front.
static func _hall_hole(k, f: Callable, rng: RandomNumberGenerator) -> void:
	var nrm := Vector3(0.0, 1.0, 0.7147).normalized()
	var up := Vector3(0.0, 0.7147, -1.0).normalized()
	var at := func(x: float, z: float, off: float) -> Vector3: return Vector3(x, 5.1866 - 0.7147 * z, z) + nrm * off
	_hole(k, f, at, Vector3.RIGHT, up, nrm, Vector2(-2.95, 0.05), 0.42, 0.33, rng)


# A hole in a roof plane (at(x, z, off): its surface): centre c (x, z), half sizes rx along x, rz up the slope.
static func _hole(k, f: Callable, at: Callable, u: Vector3, up: Vector3, nrm: Vector3, c: Vector2, rx: float, rz: float, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var zs := up.z   # (a step up the slope moves z by this much per metre)
	var pt := func(x: float, s: float, off: float) -> Vector3: return at.call(c.x + x, c.y + s * zs, off)
	var N := 11
	var rim := []
	for i in N:
		var a := TAU * i / N
		rim.append(f.call(pt.call(cos(a) * rx * rng.randf_range(0.7, 1.0), sin(a) * rz * rng.randf_range(0.7, 1.0), 0.035)))
	var hc: Vector3 = f.call(pt.call(0.0, 0.0, 0.035))
	for i in N:
		k.tri(p, hc, rim[i], rim[(i + 1) % N], Color(0.03, 0.025, 0.02), nrm)
	for s: float in [-0.5, 0.05, 0.5]:
		k.board(p, f.call(pt.call(rng.randf_range(-0.05, 0.05), s * rz, 0.06)), Vector3(rx * rng.randf_range(1.6, 2.2), 0.045, 0.03), CHAR, Basis(u, up, nrm), 0.005)
	k.board(p, f.call(pt.call(-rx * 0.3, 0.0, 0.1)), Vector3(0.08, rz * 2.3, 0.05), CHAR2, Basis(u, up, nrm).rotated(nrm, 0.2), 0.006)
	for i in 9:
		var a := rng.randf() * TAU
		var m: Vector3 = pt.call(cos(a) * rx * rng.randf_range(1.05, 1.3), sin(a) * rz * rng.randf_range(1.05, 1.3), 0.04)
		CK.kit_box(k, p, f.call(m), Vector3(0.2, 0.012, 0.26), Color(0.09, 0.08, 0.08).lightened(rng.randf_range(0.0, 0.05)), Basis(u, nrm, -up).rotated(nrm, rng.randf_range(-0.6, 0.6)))
	CK.kit_soot(k, f, pt.call(0.0, rz * 0.9, 0.025), u, nrm, rx * 0.9, rz * 2.6, 0.7, up)


# ================================================================ the built range

# The lead finial goes (the vane or the bent rod stands there); heaven: the hip rolls turn gilt and the plain arrows in
# the targets go (the new ones are in the gold). The targets are repainted from the plain model's colours.
static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var off_finial := func(c: Vector3) -> bool: return not (c.y > 10.38 and Vector2(c.x - TC.x, c.z - TC.y).length() < 0.2)
	var off_targets := func(c: Vector3) -> bool:
		for t: Array in _targets():
			var y: Vector3 = t[1]
			var d := c - (t[0] as Vector3)
			var along := d.dot(y)
			if along > float(t[3]) - 0.1 and along < float(t[3]) + 0.75 and (d - y * along).length() < float(t[2]):
				return false
		return true
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not (mi.mesh is ArrayMesh) or String(mi.name).begins_with("Ornament"):
			continue
		match String(mi.name):
			"Lead":
				if hv:
					mi.mesh = CK.kit_remesh(_cache, mi.mesh, "lead", hv, look, off_finial, func(c: Color) -> Color: return Color(GOLD.r, GOLD.g, GOLD.b, c.a))
					mi.material_override = HH._mat("gilt")
				else:
					mi.mesh = CK.kit_remesh(_cache, mi.mesh, "lead", hv, look, off_finial, Callable())
			"Planks", "Canvas":
				if hv:
					mi.mesh = CK.kit_remesh(_cache, mi.mesh, String(mi.name), hv, look, off_targets, Callable())
			"Paint":
				mi.mesh = _targets_mesh(hv, look)


# The targets' painted faces, repainted from the plain model's own colours (straw, white, black, blue, red, gold):
# heaven sky and white rings round a gold centre on pale straw; hell charred straw, grimy rings, a burnt-black centre.
const TARGET_SRC := [Color(0.68, 0.58, 0.38), Color(0.9, 0.88, 0.82), Color(0.12, 0.12, 0.13), Color(0.2, 0.38, 0.68), Color(0.75, 0.15, 0.12), Color(0.9, 0.72, 0.2)]
static func _targets_mesh(hv: bool, look: int) -> ArrayMesh:
	var key := "paint:%s:%d" % [hv, look]
	if _cache.has(key):
		return _cache[key]
	var to: Array
	if hv:
		to = [Color(0.93, 0.87, 0.7), WHITE, SKY, WHITE, SKY, GOLD] if look == 0 else [Color(0.93, 0.87, 0.7), WHITE, AZURE, WHITE, AZURE, GOLD]
	else:
		to = [Color(0.26, 0.2, 0.13), Color(0.5, 0.46, 0.39), Color(0.1, 0.08, 0.07), Color(0.3, 0.26, 0.22), CK.OXBLOOD, Color(0.08, 0.06, 0.05)]
		if look == 1:
			to[1] = Color(0.42, 0.4, 0.36)
			to[3] = Color(0.22, 0.2, 0.19)
	var h: Node3D = load("res://scripts/models.gd")._raw(HH.BASES["archery"]["m"])
	var src: ArrayMesh = null
	for n in h.find_children("*", "MeshInstance3D", true, false):
		if String(n.name) == "Paint":
			src = (n as MeshInstance3D).mesh
	h.free()
	var out := CK.kit_remesh(_cache, src, "targets", hv, look, Callable(), func(c: Color) -> Color:
		var best := 0
		var bd := 9.0
		for i in TARGET_SRC.size():
			var s: Color = TARGET_SRC[i]
			var dd := Vector3(c.r - s.r, c.g - s.g, c.b - s.b).length_squared()
			if dd < bd:
				bd = dd
				best = i
		var t: Color = to[best]
		return Color(t.r, t.g, t.b, c.a))
	_cache[key] = out
	return out
