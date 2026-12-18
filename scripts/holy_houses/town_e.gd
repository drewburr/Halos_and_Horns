# Heavenly / Hellish Town building E, note #25 rebuild: the bakery (town_buildings.gd "E": three storeys, nine metres
# wide, x -4.5..4.5, front face z 2.362, back -3.038; a shopfront across the ground floor (-4.32..4.32) with two
# display windows (-4.10..-0.6 and 0.6..4.10, stallrisers to 0.56, sills out 0.06, glass 0.635..2.02) either side of
# the door in its lobby at x 0 (-0.52..0.52, the door's face 0.262 back), pilasters at the ends (-4.32..-4.10 and
# 4.10..4.32), the fascia 2.36..2.72, a striped awning out 0.9 m; five windows a floor upstairs (x -3.6 .. 3.6, sills
# 4.09 / 7.24 standing over the bands 3.38..3.83 and 6.53..6.98); the coping 10.125 round a felted flat roof (deck
# 9.93); a back door at x 2.9..3.9). Helpers are town_a.gd's.
#
# Heaven: the bakery of Heaven, where the manna is baked. The door stands open into the warm lit shop; white benches
# along both windows carry wicker baskets heaped with golden loaves, a tall basket of long loaves by the door, white
# flour sacks with a gold band stacked by the pilaster, a baker's peel leaning on the other; brass lamps on the
# pilasters; a gilt wheat sheaf on the fascia over the door; doves pecking up the crumbs. Window boxes of white
# roses and lilies on the first floor and in the middle of the second. On the roof the oven's tall brick flue with its
# pots, kept clean. Roses up the right side; at the back a neat stack of oven logs and the morning's flour delivery.
# Brick a warm cream over buff (Gilded: honey over cream), the shopfront sage (Gilded: cream), the awning sage and
# white (Gilded: gold), all of it clean and polished.
# Hell: the bakery where the oven fire got out. Soot rolls up the whole front from the shop, the awning burnt to rags,
# the left window boarded, the right smashed with two planks left; the door shut, charred, chained and padlocked, its
# glass gone; the benches collapsed, baskets kicked over, loaves burnt to black lumps, the sacks slashed and spilling
# ash-grey flour, rats at it; a horned skull on the fascia; a sickly lamp, the other smashed. Upstairs boarded and
# smashed windows, a box hanging off, dead boxes, cobwebs. The flue split, a pot fallen on the roof beside a burnt
# hole; the log stack at the back burnt to a charcoal heap; dead brambles, ravens, rubble, spalled brick and cracks.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")
const TA = preload("res://scripts/holy_houses/town_a.gd")

const ZF := 2.362
const ZB := -3.038
const XW := 4.5
const TOP := 10.125
const DECK := 9.93
const UP_X := [-3.6, -1.8, 0.0, 1.8, 3.6]
const L0 := -0.52
const L1 := 0.52
const LZ := -0.262
const BENCHES := [[-3.85, -0.85], [0.85, 3.85]]

const GOLD := Color(0.96, 0.8, 0.42)
const WHITE := Color(0.97, 0.96, 0.93)
const RUST := Color(0.3, 0.14, 0.07)
const BONE := Color(0.84, 0.79, 0.68)
const CHAR := Color(0.06, 0.05, 0.045)
const CRUST := Color(0.78, 0.52, 0.24)
const WICKER := Color(0.62, 0.46, 0.26)


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2551 + look
	if hv:
		_heaven(k, look, rng)
	else:
		_hell(k, look, rng)


# ---------------------------------------------------------------- heaven

static func _heaven(k, look: int, rng: RandomNumberGenerator) -> void:
	var F := TA.front(ZF)
	TA.pane(k, F, L0, 0.142, L1, 2.247, LZ - 0.02, 1, true)
	k.cbox(k.st("paint"), TA.P(F, 0.0, 0.15, -0.13), Vector3(0.82, 0.012, 0.2), 0.004, Color(0.62, 0.5, 0.32))
	for s: float in [-1.0, 1.0]:
		TA.wall_lantern(k, F, s * 4.21, 1.9, 0.06, true, true, 0.0)
	_sheaf(k, TA.P(F, 0.0, 2.54, 0.026), 0.3)
	for b: Array in BENCHES:
		_bench(k, F, b[0], b[1], true, rng)
	_long_loaves(k, TA.P(F, 0.7, 0.0, 0.34), rng)
	_sacks(k, F, 4.15, 0.36, true, rng)
	_peel(k, F, -4.05, true)
	for e: Array in [[-2.2, 0.85, 0.5], [-1.5, 0.95, -0.9], [2.6, 0.8, 2.2]]:
		TA.bird(k, TA.P(F, e[0], 0.0, e[1]), Vector3(cos(e[2]), 0, sin(e[2])), true, true)
	TA.bird(k, TA.P(F, 3.77, 0.42, 0.42), Vector3(0.9, 0, 0.4), true)
	var box: Color = [Color(0.62, 0.76, 0.62), Color(0.97, 0.95, 0.9)][look]
	for x: float in UP_X:
		TA.window_box(k, F, x, 3.836, 1.0, box, true, rng)
	for x: float in [-1.8, 0.0, 1.8]:
		TA.window_box(k, F, x, 6.986, 1.0, box, true, rng)
	_flue(k, true, look)
	for e: Array in [[-3.3, 0.4], [-0.4, 2.6], [3.0, -0.3]]:
		TA.bird(k, Vector3(e[0], TOP, ZF - 0.02), Vector3(cos(e[1]), 0, sin(e[1])), true)
	TA.climber(k, TA.right(XW), -1.6, 0.65, 6.0, true, rng)
	var Bk := TA.back(ZB)
	_logs(k, Bk, -1.8, -0.2, true, rng)
	_sacks(k, Bk, -2.45, 0.3, true, rng)
	TA.climber(k, Bk, -4.2, 0.2, 2.9, true, rng)


# A gilt wheat sheaf on a face at c (h tall): stalks gathered at a band, fanning out to ears above and cut ends below.
static func _sheaf(k, c: Vector3, h: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var n := 9
	for i in n:
		var s := (float(i) / (n - 1) - 0.5) * 2.0
		var dz := 0.012 + 0.006 * (i % 2)
		var top := c + Vector3(s * h * 0.32, h * 0.5 - absf(s) * h * 0.08, dz)
		var bot := c + Vector3(s * h * 0.2, -h * 0.48, dz)
		k.tube(g, [bot, c + Vector3(s * 0.01, 0, dz), top], 0.0045, GOLD, 4)
		var d := (top - c).normalized()
		k.lathe(g, [[0.0, 0.0, GOLD], [0.012, 0.02], [0.013, 0.05], [0.0, 0.08]], 6, top, Callable(), TA.yb(d))
	k.torus(g, c + Vector3(0, -0.01, 0.015), Vector3.UP, 0.035, 0.008, GOLD, 12, 4)


# A white bench along a display window carrying wicker baskets of loaves (heaven); hell: one end's legs gone, the top
# down on the pavement, baskets tipped, the loaves burnt black, scattered.
static func _bench(k, F: Dictionary, u0: float, u1: float, hv: bool, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var um := (u0 + u1) * 0.5
	var top := 0.42
	var dc := 0.33
	if hv:
		k.cbox(p, TA.P(F, um, top - 0.02, dc), Vector3(u1 - u0, 0.04, 0.34), 0.008, WHITE, TA.B(F))
		for uu: float in [u0 + 0.08, u1 - 0.08]:
			for dd: float in [dc - 0.13, dc + 0.13]:
				k.cbox(p, TA.P(F, uu, (top - 0.04) * 0.5, dd), Vector3(0.05, top - 0.04, 0.05), 0.006, WHITE)
		var n := 4
		for i in n:
			var u := lerpf(u0 + 0.38, u1 - 0.38, float(i) / (n - 1))
			_basket(k, TA.P(F, u, top, dc), 0.19, rng, true)
	else:
		var wd: SurfaceTool = k.st("own_wood")
		var c := Color(0.2, 0.15, 0.12, 0.45)
		var tilt := 0.13
		var bas := TA.B(F) * Basis(Vector3.BACK, tilt)
		var lift := (u1 - u0) * 0.5 * sin(tilt)
		k.board(wd, TA.P(F, um, top - 0.02 - lift + 0.03, dc), Vector3(u1 - u0, 0.04, 0.34), c, bas, 0.006)
		for dd: float in [dc - 0.13, dc + 0.13]:
			var lt := top - 0.02 - lift + 0.03 + (u1 - 0.1 - um) * tan(tilt) - 0.026
			k.board(wd, TA.P(F, u1 - 0.1, lt * 0.5, dd), Vector3(0.05, lt, 0.05), c, TA.B(F), 0.004)
		k.board(wd, TA.P(F, u0 + 0.5, 0.025, dc + 0.4), Vector3(0.05, 0.05, 0.38), c, TA.B(F) * Basis(Vector3.UP, 0.7), 0.004)
		for i in 3:
			var at := TA.P(F, lerpf(u0 + 0.3, u1 - 0.6, i / 2.0) + rng.randf_range(-0.15, 0.15), 0.0, dc + 0.4 + rng.randf_range(0.0, 0.3))
			_tipped_basket(k, at, rng)


# A wicker basket (rim radius r) standing at `at`, heaped with loaves.
static func _basket(k, at: Vector3, r: float, rng: RandomNumberGenerator, hv: bool) -> void:
	var p: SurfaceTool = k.st("paint")
	k.lathe(p, [[0.0, 0.0, WICKER.darkened(0.1)], [r * 0.75, 0.0], [r, 0.11, WICKER, true], [r * 1.04, 0.12], [r * 0.97, 0.125], [0.0, 0.07, WICKER.darkened(0.3)]], 12, at)
	k.torus(p, at + Vector3.UP * 0.118, Vector3.UP, r * 1.0, 0.012, WICKER.lightened(0.08), 14, 3)
	for i in 6:
		var a := TAU * i / 5.0 + rng.randf_range(-0.2, 0.2)
		var rr := r * 0.5 if i < 5 else 0.0
		var c := at + Vector3(cos(a) * rr, 0.1 + (0.05 if i == 5 else 0.0), sin(a) * rr)
		_loaf(k, c, rng.randf_range(0.0, TAU), rng.randf() < 0.4, rng, hv)


# A loaf: a round cob (or a long bloomer) with a pale scored top; hell burnt black and split.
static func _loaf(k, c: Vector3, yaw: float, long: bool, rng: RandomNumberGenerator, hv: bool) -> void:
	var p: SurfaceTool = k.st("paint")
	var col := TA.jit(CRUST, rng, 0.1) if hv else Color(0.05, 0.04, 0.035).lerp(Color(0.16, 0.08, 0.04), rng.randf() * 0.4)
	var sz := Vector3(0.13, 0.065, 0.08) if long else Vector3(0.085, 0.06, 0.085)
	var bas := Basis(Vector3.UP, yaw)
	var d := bas * Vector3.RIGHT
	k.blob(p, c + Vector3.UP * sz.y * 0.5, Vector3(sz.x, sz.y, sz.z) if absf(d.x) > 0.7 else Vector3(sz.z, sz.y, sz.x), col, 4, 8, 0.06)
	var score := col.lightened(0.35) if hv else Color(0.2, 0.1, 0.04)
	for j in (3 if long else 2):
		var off := (j - (1.0 if long else 0.5)) * (0.06 if long else 0.05)
		var a := c + Vector3.UP * sz.y * 1.42 + d * off
		var ac := Vector3(0, 0, sz.z * 0.5) if absf(d.x) > 0.7 else Vector3(sz.z * 0.5, 0, 0)
		k.bar(p, a - ac, a + ac, 0.006, score, 3, false)


static func _long_loaves(k, at: Vector3, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	k.lathe(p, [[0.0, 0.0, WICKER.darkened(0.15)], [0.09, 0.0], [0.11, 0.38, WICKER, true], [0.115, 0.4], [0.0, 0.36, WICKER.darkened(0.3)]], 12, at)
	for i in 6:
		var a := TAU * i / 6.0
		var b := at + Vector3(cos(a) * 0.05, 0.15, sin(a) * 0.05)
		var t := b + Vector3(cos(a) * 0.12, 0.6 + rng.randf_range(-0.05, 0.08), sin(a) * 0.12)
		k.tube(p, [b, b.lerp(t, 0.5), t], 0.028, TA.jit(CRUST, rng, 0.08), 7)
		k.blob(p, t, Vector3.ONE * 0.028, CRUST.darkened(0.08), 3, 7)


# Flour sacks stacked at u on face f, d out: white with a gold band (heaven); hell slashed, slumped, ash-grey flour
# spilled round them, a rat at it.
static func _sacks(k, f: Dictionary, u: float, d: float, hv: bool, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var cloth := Color(0.95, 0.93, 0.88) if hv else Color(0.36, 0.33, 0.3)
	var spots := [[0.0, 0.0, -0.12], [0.0, 0.0, 0.2], [0.0, 0.25, 0.04]]
	for i in spots.size():
		var s: Array = spots[i]
		var c := TA.P(f, u + float(s[0]), 0.16 + float(s[1]), d + float(s[2]))
		if not hv and i == 2:
			continue
		k.blob(p, c, Vector3(0.2, 0.16 if hv else 0.12, 0.15), cloth, 5, 10, 0.12)
		if hv:
			k.torus(k.st("gilt"), c + Vector3.UP * 0.02, Vector3.UP, 0.17, 0.008, GOLD, 16, 4)
		k.blob(p, c + Vector3.UP * (0.15 if hv else 0.1), Vector3(0.06, 0.05, 0.06), cloth.darkened(0.06), 3, 8)
	if not hv:
		var ash := Color(0.55, 0.53, 0.5)
		k.blob(p, TA.P(f, u + 0.05, 0.01, d + 0.25), Vector3(0.32, 0.02, 0.2), ash, 3, 10, 0.4)
		k.cbox(p, TA.P(f, u - 0.02, 0.17, d + 0.14), Vector3(0.12, 0.08, 0.01), 0.002, CHAR, TA.B(f) * Basis(Vector3.BACK, 0.6))
		_rat(k, TA.P(f, u - 0.2, 0.0, d + 0.45), (TA.B(f) * Vector3(0.6, 0, -0.8)).normalized())


static func _peel(k, F: Dictionary, u: float, hv: bool) -> void:
	var wd: SurfaceTool = k.st("own_wood")
	var c := Color(0.66, 0.52, 0.34, 1.0) if hv else Color(0.2, 0.14, 0.1, 0.25)
	var foot := TA.P(F, u, 0.0, 0.42)
	var top := TA.P(F, u + 0.03, 1.55, 0.07)
	var ax := (top - foot).normalized()
	var bas := Basis(TA.B(F).x, ax, TA.B(F).x.cross(ax).normalized())
	k.board(wd, foot + ax * 0.2, Vector3(0.3, 0.4, 0.012), c, bas, 0.004)
	k.board(wd, foot + ax * 0.9, Vector3(0.035, 1.0, 0.03), c, bas, 0.006)


# A rat at `at`, facing dir: body, head, ears, a long tail.
static func _rat(k, at: Vector3, dir: Vector3) -> void:
	var p: SurfaceTool = k.st("paint")
	var col := Color(0.12, 0.1, 0.09)
	var b := at + Vector3.UP * 0.04
	k.lathe(p, [[0.0, -0.08, col], [0.03, -0.06], [0.042, -0.01], [0.035, 0.04], [0.015, 0.08], [0.0, 0.1]], 8, b, Callable(), TA.yb(dir))
	var side := dir.cross(Vector3.UP).normalized()
	for s: float in [-1.0, 1.0]:
		k.blob(p, b + dir * 0.06 + Vector3.UP * 0.025 + side * s * 0.015, Vector3(0.011, 0.012, 0.004), Color(0.3, 0.18, 0.17), 3, 6)
	k.tube(p, [b - dir * 0.08, b - dir * 0.15 - Vector3.UP * 0.035 + side * 0.04, b - dir * 0.24 - Vector3.UP * 0.038 + side * 0.02], 0.005, Color(0.3, 0.2, 0.19), 4)


# The oven's flue on the roof (back right): a brick stack, a stone cap, two pots. Hell: split down one side, a pot
# gone (lying on the deck), the other cracked and leaning, bricks off its top on the felt.
static func _flue(k, hv: bool, look: int) -> void:
	var p: SurfaceTool = k.st("paint")
	var c := Vector3(3.0, DECK, -2.0)
	var brick: Color = [Color(0.95, 0.89, 0.8), Color(0.95, 0.85, 0.64)][look] if hv else [Color(0.1, 0.06, 0.05), Color(0.16, 0.13, 0.12)][look]
	var stone: Color = [Color(0.94, 0.93, 0.9), Color(0.96, 0.9, 0.78)][look] if hv else Color(0.2, 0.18, 0.17)
	var pot := Color(0.86, 0.66, 0.5) if hv else Color(0.3, 0.17, 0.12)
	k.cbox(p, c + Vector3.UP * 0.85, Vector3(0.8, 1.7, 0.6), 0.02, brick)
	k.cbox(p, c + Vector3.UP * 1.74, Vector3(0.92, 0.08, 0.72), 0.01, stone)
	# the brick courses (slim dark joints 3 mm proud: drawn bands round it)
	for i in 6:
		var y := 0.25 + i * 0.25
		k.cbox(p, c + Vector3.UP * y, Vector3(0.806, 0.012, 0.606), 0.002, brick.darkened(0.25))
	if hv:
		for s: float in [-1.0, 1.0]:
			k.lathe(p, [[0.0, 0.0, pot], [0.11, 0.0], [0.13, 0.04], [0.09, 0.32], [0.11, 0.36], [0.11, 0.38], [0.075, 0.38], [0.0, 0.2, Color(0.1, 0.08, 0.07)]], 14, c + Vector3(s * 0.2, 1.78, 0))
		k.lathe(k.st("gilt"), [[0.0, 0.0, GOLD], [0.13, 0.0], [0.13, 0.03], [0.0, 0.12]], 12, c + Vector3(0.2, 2.17, 0))
	else:
		k.lathe(p, [[0.0, 0.0, pot], [0.11, 0.0], [0.13, 0.04], [0.09, 0.2], [0.07, 0.2], [0.0, 0.1, CHAR]], 12, c + Vector3(-0.2, 1.78, 0), Callable(), Basis(Vector3.BACK, 0.25))
		k.lathe(p, [[0.0, 0.0, pot], [0.11, 0.0], [0.13, 0.04], [0.09, 0.32], [0.11, 0.36], [0.11, 0.38], [0.075, 0.38], [0.0, 0.2, CHAR]], 14, c + Vector3(-0.9, 0.13, 0.3), Callable(), TA.yb(Vector3(1.0, 0.05, 0.4)))
		# the split: a dark gash 4 mm proud down the stack's front, bricks fallen off the top
		var pts := [c + Vector3(0.1, 1.69, 0.306), c + Vector3(0.05, 1.35, 0.306), c + Vector3(0.14, 1.0, 0.306), c + Vector3(0.08, 0.55, 0.306)]
		for i in pts.size() - 1:
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			k.cbox(p, (a + b) * 0.5, Vector3(0.025 - i * 0.006, a.distance_to(b), 0.008), 0.002, Color(0.01, 0.01, 0.01), Basis(Vector3.BACK, atan2(b.x - a.x, a.y - b.y)))
		for i in 4:
			k.cbox(p, c + Vector3(-0.5 + i * 0.22, 0.035, 0.45 + (i % 2) * 0.1), Vector3(0.215, 0.065, 0.102), 0.01, Color(0.14, 0.08, 0.06), Basis(Vector3.UP, i * 0.9))


# A stack of oven logs against the back wall (Bk u0..u1): heaven neat; hell burnt down to a charcoal heap.
static func _logs(k, Bk: Dictionary, u0: float, u1: float, hv: bool, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	if not hv:
		k.blob(p, TA.P(Bk, (u0 + u1) * 0.5, 0.05, 0.36), Vector3(0.8, 0.18, 0.3), Color(0.04, 0.035, 0.03), 5, 14, 0.4)
		for i in 9:
			var a := TA.P(Bk, rng.randf_range(u0, u1), 0.1 + rng.randf_range(0.0, 0.1), rng.randf_range(0.2, 0.55))
			var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 0.3), rng.randf_range(-1, 1)).normalized()
			k.bar(p, a - d * 0.18, a + d * 0.18, rng.randf_range(0.04, 0.06), Color(0.05, 0.04, 0.035).lerp(Color(0.3, 0.27, 0.25), rng.randf() * 0.3), 7)
		return
	var n := int((u1 - u0) / 0.125)
	for row in 4:
		var off := 0.06 if row % 2 == 1 else 0.0
		for i in n - (1 if row % 2 == 1 else 0):
			var u := u0 + 0.065 + i * 0.125 + off
			var y := 0.06 + row * 0.108
			var dd := rng.randf_range(-0.02, 0.02)
			var col := TA.jit(Color(0.52, 0.38, 0.24), rng, 0.12)
			k.lathe(p, [[0.0, 0.0, Color(0.8, 0.68, 0.5)], [0.058, 0.0, col, true], [0.06, 0.004], [0.06, 0.376], [0.058, 0.38, Color(0.8, 0.68, 0.5), true], [0.0, 0.38]], 7, TA.P(Bk, u, y, 0.12 + dd), Callable(), TA.yb(Bk["n"]))


static func _tipped_basket(k, at: Vector3, rng: RandomNumberGenerator) -> void:
	var p: SurfaceTool = k.st("paint")
	var ax := Vector3(rng.randf_range(-1, 1), 0.0, rng.randf_range(0.2, 1.0)).normalized()
	var w := Color(0.18, 0.12, 0.08)
	# upside down on the pavement, its rim on the ground, a little askew
	k.lathe(p, [[0.0, 0.0, w], [0.14, 0.0], [0.19, 0.11, null, true], [0.2, 0.12], [0.18, 0.125], [0.0, 0.07, CHAR]], 12, at + Vector3.UP * 0.128, Callable(), Basis(Vector3.RIGHT, PI) * Basis(Vector3.FORWARD, rng.randf_range(-0.08, 0.08)))
	for i in 4:
		var c := at + ax * rng.randf_range(0.26, 0.6) + ax.cross(Vector3.UP) * rng.randf_range(-0.2, 0.2)
		c.y = 0.0
		_loaf(k, c, rng.randf_range(0, TAU), rng.randf() < 0.4, rng, false)


# ---------------------------------------------------------------- hell

static func _hell(k, look: int, rng: RandomNumberGenerator) -> void:
	var F := TA.front(ZF)
	var p: SurfaceTool = k.st("paint")
	# the door: shut, charred, its glass gone, chained and padlocked; the dark shop behind
	TA.pane(k, F, L0, 0.142, L1, 2.247, LZ - 0.04, 2, true)
	_shut_leaf(k, F, rng)
	var ir: SurfaceTool = k.st("iron")
	for s: float in [-1.0, 1.0]:
		k.cbox(ir, TA.P(F, s * 0.56, 1.15, 0.032), Vector3(0.05, 0.1, 0.014), 0.003, RUST, TA.B(F))
	var pts := []
	for i in 9:
		var t := float(i) / 8.0
		pts.append(TA.P(F, lerpf(-0.56, 0.56, t), 1.15 - 0.14 * sin(PI * t), 0.06))
	TA.chain(k, pts)
	k.cbox(ir, TA.P(F, 0.0, 0.94, 0.075), Vector3(0.08, 0.09, 0.035), 0.008, Color(0.22, 0.14, 0.08), TA.B(F))
	# the windows: the left boarded, the right smashed with two planks left on it
	TA.boards(k, F, -4.05, -0.65, [0.84, 1.15, 1.47, 1.79, 2.1], 0.032, rng, 3)
	TA.boards(k, F, 0.65, 4.05, [1.06, 1.62], 0.032, rng, 1)
	TA.rags(k, F, -4.3, 4.3, 3.345, 0.06, 10, 0.24, 0.45, rng)
	for i in 8:
		var u := rng.randf_range(-4.2, 4.2)
		TA.rag(k, Vector3(u, 3.02, ZF + 0.88), Vector3(0.0, 0.0, 0.03), rng.randf_range(0.2, 0.62), rng.randf_range(0.07, 0.16), TA._rag_col(rng), rng, Vector3.RIGHT)
	for b: Array in BENCHES:
		_bench(k, F, b[0], b[1], false, rng)
	_sacks(k, F, 4.15, 0.36, false, rng)
	_peel(k, F, -4.05, false)
	_rat(k, TA.P(F, -2.0, 0.0, 0.95), Vector3(0.8, 0, 0.6).normalized())
	TA.wall_lantern(k, F, -4.21, 1.9, 0.06, false, true, 0.15)
	TA.wall_lantern(k, F, 4.21, 1.9, 0.06, false, false, -0.5)
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	CC._skull(k.st("bone"), TA.P(F, 0.0, 2.56, 0.022), Vector3.BACK, 0.8, BONE, 1)
	for s: float in [-1.0, 1.0]:
		var r := TA.P(F, s * 0.08, 2.62, 0.06)
		HH._tube(k.st("horn"), [r, r + Vector3(s * 0.08, 0.04, 0.03), r + Vector3(s * 0.14, -0.04, 0.05), r + Vector3(s * 0.1, -0.12, 0.05)], [0.025, 0.02, 0.013, 0.0], [BONE, BONE.darkened(0.2), Color(0.3, 0.24, 0.2), Color(0.16, 0.12, 0.1)], 6)
	# upstairs
	TA.boards(k, F, -3.6 - 0.55, -3.6 + 0.55, [4.32, 4.62, 4.94, 5.24], 0.012, rng, -1)
	TA.boards(k, F, 1.8 - 0.55, 1.8 + 0.55, [4.32, 4.62, 4.94, 5.24], 0.012, rng, -1)
	TA.boards(k, F, -0.55, 0.55, [7.47, 7.77, 8.09, 8.36], 0.012, rng, -1)
	TA.hanging_box(k, F, -1.8, 3.836, 1.0, rng)
	TA.window_box(k, F, 0.0, 3.836, 1.0, Color(0.2, 0.14, 0.11), false, rng)
	TA.window_box(k, F, 3.6, 3.836, 1.0, Color(0.2, 0.14, 0.11), false, rng)
	TA.window_box(k, F, -1.8, 6.986, 1.0, Color(0.2, 0.14, 0.11), false, rng)
	TA.web(k, TA.P(F, 3.6 - 0.375, 8.54 - 0.006, -0.04), Vector3.RIGHT, Vector3.DOWN, 0.22, 0.18)
	TA.web(k, TA.P(F, 0.375, 5.39 - 0.006, -0.04), Vector3.LEFT, Vector3.DOWN, 0.2, 0.16)
	TA.web(k, TA.P(F, L1 - 0.005, 2.247 - 0.006, -0.1), Vector3.LEFT, Vector3.DOWN, 0.22, 0.2)
	# the roof: the split flue, a burnt hole, ravens
	_flue(k, false, look)
	TA.roof_hole(k, Vector3(1.3, DECK, 0.9), 1.4, 1.0, rng)
	for e: Array in [[-3.6, 0.5], [-1.0, 2.5], [2.2, 0.2], [4.0, -2.0]]:
		TA.bird(k, Vector3(e[0], TOP, ZF - 0.02), Vector3(cos(e[1]), 0, sin(e[1])), false)
	TA.climber(k, TA.right(XW), -1.6, 0.65, 5.2, false, rng)
	var Bk := TA.back(ZB)
	_logs(k, Bk, -1.8, -0.2, false, rng)
	TA.boards(k, Bk, -4.05, -2.75, [0.55, 0.98, 1.42, 1.85], 0.03, rng, 2)
	_rat(k, TA.P(Bk, -1.2, 0.0, 0.75), Vector3(0.5, 0, 0.9).normalized())
	TA.web(k, TA.P(Bk, -2.9 - 0.005, 2.2 - 0.006, -0.06), Vector3.RIGHT, Vector3.DOWN, 0.2, 0.16)
	var spots := []
	for i in 10:
		spots.append(TA.P(F, rng.randf_range(-4.45, -4.12), 0.0, rng.randf_range(0.1, 0.3)))
	for i in 18:
		var sx := -1.0 if i % 2 == 0 else 1.0
		spots.append(Vector3(sx * rng.randf_range(4.58, 4.8), 0.0, rng.randf_range(-2.9, 2.2)))
	for i in 12:
		spots.append(TA.P(Bk, rng.randf_range(0.2, 3.9), 0.0, rng.randf_range(0.1, 0.4)))
	TA.rubble(k, spots, look, rng)
	for c: Vector3 in [Vector3(4.7, 0.07, 1.0), Vector3(-4.72, 0.07, -1.4), Vector3(-2.0, 0.07, ZB - 0.32)]:
		k.cbox(p, c, Vector3(0.48, 0.14, 0.26), 0.01, [Color(0.3, 0.27, 0.26), Color(0.25, 0.14, 0.12)][look], Basis(Vector3.UP, rng.randf_range(0, TAU)) * Basis(Vector3.RIGHT, 0.12))


# The shop door shut in its lobby (its face at LZ): charred stiles and rails, the lower panel, the glass gone from
# the upper light.
static func _shut_leaf(k, F: Dictionary, _rng: RandomNumberGenerator) -> void:
	var wd: SurfaceTool = k.st("own_wood")
	var col := Color(0.22, 0.12, 0.09)
	var th := 0.035
	var w := 1.03
	var h := 2.1
	var d := LZ - th * 0.5
	for s: float in [-1.0, 1.0]:
		k.board(wd, TA.P(F, s * (w * 0.5 - 0.06), 0.145 + h * 0.5, d), Vector3(0.12, h, th), Color(col.r, col.g, col.b, 0.35), TA.B(F), 0.006)
	for e: Array in [[0.11, 0.22], [h * 0.47, 0.14], [h - 0.06, 0.12]]:
		k.board(wd, TA.P(F, 0.0, 0.145 + float(e[0]), d), Vector3(w - 0.24, float(e[1]), th), Color(col.r, col.g, col.b, 0.3), TA.B(F), 0.006)
	k.board(wd, TA.P(F, 0.0, 0.145 + (0.22 + h * 0.47 - 0.07) * 0.5, d - 0.004), Vector3(w - 0.24, h * 0.47 - 0.07 - 0.22, 0.022), Color(col.r, col.g, col.b, 0.2), TA.B(F), 0.004)
	var gp: SurfaceTool = k.st("own_gloss")
	var gy0 := 0.145 + h * 0.47 + 0.07
	var gx := w * 0.5 - 0.12
	for cn: Array in [[-gx, gy0, 1.0, 1.0], [gx, gy0, -1.0, 1.0], [gx, 0.145 + h - 0.12, -1.0, -1.0]]:
		var a := TA.P(F, cn[0], cn[1], d)
		var b := a + Vector3(float(cn[2]) * 0.22, 0, 0)
		var c := a + Vector3(0, float(cn[3]) * 0.3, 0)
		k.tri(gp, a, b, c, Color(0.08, 0.08, 0.09), Vector3.BACK)
		k.tri(gp, a, c, b, Color(0.08, 0.08, 0.09), Vector3.FORWARD)


# ---------------------------------------------------------------- adjust

const PAL := [
	[Color(0.8, 0.52, 0.3), 1.0, [Color(0.93, 0.84, 0.72), Color(0.96, 0.9, 0.76), Color(0.2, 0.1, 0.07), Color(0.32, 0.15, 0.11)]],
	[Color(0.7, 0.32, 0.24), 1.0, [Color(0.95, 0.9, 0.82), Color(0.95, 0.85, 0.62), Color(0.3, 0.1, 0.08), Color(0.22, 0.18, 0.17)]],
	[Color(0.9, 0.87, 0.78), 0.6, [Color(0.62, 0.76, 0.62), Color(0.96, 0.93, 0.84), Color(0.3, 0.08, 0.05), Color(0.12, 0.1, 0.1)]],
	[Color(0.86, 0.28, 0.2), 0.3, [Color(0.64, 0.78, 0.64), Color(0.95, 0.78, 0.42), Color(0.2, 0.05, 0.04), Color(0.1, 0.09, 0.09)]],
]


static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var ops := [[0, -2.35, 1.75, 2.3, 0.6, 1.4], [0, 2.35, 1.75, 2.3, 0.6, 1.1], [0, 0.0, 0.56, 2.25, 0.14, 1.0]]
	var wts1 := [0.9, 0.8, 0.7, 1.0, 0.8]
	var wts2 := [0.6, 1.0, 0.8, 0.7, 0.9]
	for i in UP_X.size():
		ops.append([0, UP_X[i], 0.38, 5.39, 4.09, wts1[i]])
		ops.append([0, UP_X[i], 0.38, 8.54, 7.24, wts2[i]])
	ops.append([1, -3.4, 0.5, 2.2, 0.0, 0.7])
	var cracks := [[0, 0.9, 4.0, 1.2, 6.4, 0.008], [0, -2.7, 7.2, -2.5, 9.5, 0.007], [2, -0.4, 9.7, 0.6, 5.6, 0.012],
		[2, 0.6, 5.6, 0.2, 3.2, 0.008], [3, 1.6, 0.1, 0.4, 3.6, 0.01], [1, -1.0, 9.8, 0.2, 6.2, 0.009], [1, 2.6, 0.2, 2.0, 2.8, 0.007]]
	TA.retheme(root, hv, look, "E", PAL, ops, cracks, TOP, "town_e")


static func material(bucket: String) -> Material:
	return TA.shared_material(bucket)
