# The hellish butcher shop's inside (butcher_shop.gd is the building; its header says what it is). build() gives the
# fittings their boxes (collision and the flicker check see them), dress() their fine work. Plan (x right, +z to the
# street; the outer walls' inner faces at x +-5.75, z +-5.25, fixtures' backs 3.5 cm off them):
#   the shop      the meat case across the room (curved glass, closed glass at the back: cartoon steaks, bangers, a ham,
#                 ribs, chops, mince and devil wings on white trays, a price card each), the butcher-block till counter
#                 beside it with the register and a hanging dial scale over it; the two sealed window displays (hams
#                 and sausage strings on a rail, behind glass); the chalk menu and a magnetic knife strip on the
#                 partition; the cuts chart (a horned pig) on the right wall, a bench under the right casement, a
#                 "take a number" post; red pendant lamps;
#   the partition a tiled wall at PZ with an open doorway (ARCH) and the butcher's pass-through hatch over a steel ledge
#                 (HATCH: demons only, 0.83 m clear over the ledge);
#   the cutting room  the brick smokehouse on the left wall (sausages hanging behind its glass door, embers glowing in its
#                 firebox; its stack goes up through the roof), the mincer on a steel bench and the delivery chute in the
#                 back wall, the band saw, the two-door refrigerator and the hand sink on the right wall, the three-bowl
#                 sink against the partition, two butcher blocks (a cleaver sunk in one), a meat rail overhead with
#                 empty S-hooks, floor drains.
# Blood everywhere it's funny: splashes on the floor, the blocks and the walls, runs, handprints. Nothing loose a player
# can reach is built in: the meat is behind glass, the blocks, bench, counter and ledge are bare for the map's props
# (Ted's Market rule).
extends RefCounted

const K = preload("res://scripts/house_kit.gd")
const MS = preload("res://scripts/music_store.gd")
const P = preload("res://scripts/kitchen_parts.gd")
const CP = preload("res://scripts/classic_props.gd")
const DK = preload("res://scripts/door_kit.gd")
const BK = preload("res://scripts/bakery_kitchen.gd")
const BG = preload("res://scripts/bakery_goods.gd")

const FLOOR := 0.15
const CEIL := 3.7
const WALL_X := 5.715    # where a fixture's back stands
const WALL_Z := 5.215
const PZ := -0.8                              # the partition's middle (z), PT thick
const PT := 0.2
const TILE_TOP := 1.5
const HATCH := [-2.2, 1.5, 1.0, 1.85]         # the pass-through: middle x, width, sill, head
const LEDGE := 0.02                           # the steel ledge on its sill
const ARCH := [3.6, 1.8, 2.75]                # the doorway through: middle x, width, head
const CASE := [-5.0, 0.3, 0.45, 1.35]         # the meat case: x from, to, z back, z front of its base
const CASE_LO := 0.8                          # its deck
const CASE_HI := 1.42
const GLASS_Z := 1.33                         # its glass front's foot...
const ARC := [1.06, 1.15, 0.27]               # ...going up to the curve: its centre z, y, its radius
const CTR := [0.3, 1.7, 0.4, 1.3]             # the till counter: x from, to, z back, z front
const CTR_TOP := 0.97
const SCALE := Vector3(0.85, 1.72, 0.9)       # the hanging scale's dial (middle)
const DISPLAYS := [[-5.75, -1.03], [2.85, 5.75]]   # the window displays (x), from DZ to the front wall
const DZ := 4.45
const SHOW_Y := 0.65                          # their boards' top
const SHOW_TOP := 2.82
const BENCH := [1.9, 3.3]                     # the bench under the right casement (z)
const TICKET := Vector3(2.2, FLOOR, 1.75)
const BOARD := [-4.8, -0.2, 2.08, 3.08]       # the chalk menu on the partition: x from, to, y from, to
const KNIVES := [0.45, 1.65, 1.78]            # the knife strip: x from, to, y
const CHART := [0.5, 1.4, 1.68, 2.78]         # the cuts chart on the right wall: middle z, width, y from, to
# the cutting room
const SMOKER := [-5.75, -4.65, -4.9, -3.5]    # x from, to (its front), z from, to
const SMOKE_LO := 0.75                        # its chamber, from here...
const SMOKE_HI := 2.15                        # ...to here; its top to 2.45
const FLUE := [-5.55, -4.95, -4.5, -3.9]      # x from, to, z from, to (up to the ceiling; the chimney goes on through the roof)
const BENCH_M := [-2.9, -1.5]                 # the steel bench under the mincer (x), against the back wall
const SAW := Vector3(3.1, FLOOR, -4.85)       # the band saw's foot (middle)
const FRIDGE_Z := -4.4
const HAND_Z := -2.6
const SINK_X := 0.6
const BLOCKS := [Vector3(-2.1, FLOOR, -2.8), Vector3(1.2, FLOOR, -2.9)]   # the butcher blocks' feet (middle), 1.3 x 0.8
const BLOCK_TOP := 0.92
const RAIL := [-4.2, 4.4, -2.85, 2.95]        # the meat rail: x from, to, z, y
const DRAINS := [Vector3(-0.5, FLOOR, -2.0), Vector3(2.4, FLOOR, -4.1), Vector3(-1.2, FLOOR, 0.0)]
const LAMP_Y := 2.55   # the shades' rims
const LAMPS := [Vector3(-3.7, 0, 0.9), Vector3(-1.2, 0, 0.9), Vector3(2.4, 0, 2.9), Vector3(-2.8, 0, 3.1), Vector3(4.4, 0, 1.4),
		Vector3(-2.1, 0, -3.45), Vector3(1.2, 0, -3.5), Vector3(3.6, 0, -2.2)]
const LIGHTS := [Vector3(-2.4, 2.3, 0.9), Vector3(2.4, 2.3, 2.6), Vector3(-1.4, 2.3, -3.0), Vector3(2.6, 2.3, -3.0)]
const CARDS := ["SOUL-LOIN 6.66", "BANGERS 6.66", "DEVILLED HAM 6.66", "HELL'S RIBS 6.66", "CHOPS 6.66", "MINCE 6.66", "HELLWINGS 6.66"]
const MENU_A := ["TODAY'S CUTS", "SOUL-LOIN STEAK ..... 6.66", "BRIMSTONE BRISKET ... 6.66", "HELL'S RIBS ......... 6.66",
		"DEVILLED HAM ........ 6.66", "SINNER'S SAUSAGE .... 6.66"]
const MENU_B := [["HOUSE RULES", "ALL CUTS ARE FINAL", "NO REFUNDS. EVER.", "WE DELIVER (DOWN)", "ASK ABOUT LAYAWAY"],
		["SPECIALS", "BUY ONE SOUL,", "GET ONE DAMNED", "HAMS: SINFULLY CURED", "TIPS GO DOWN"],
		["HOT TIPS", "EVERYTHING IS", "FLAME-GRILLED.", "EVERYTHING.", "NO VEGANS (YET)"],
		["TODAY", "MEAT YOUR MAKER", "(HE'S DOWNSTAIRS)", "SAUSAGE O'CLOCK", "IS ALL DAY"]]
const CUTS := ["SINLOIN", "BRIMSKET", "BELLY", "DEVILLED HAM"]
const FOOD_RAW := Color(0.78, 0.2, 0.22, 0.875)    # (food colours: GLAZE, a wet sheen)
const FAT := Color(0.96, 0.88, 0.8, 0.875)
const BONE := Color(0.96, 0.94, 0.88, 0.0)
const CURED := Color(0.72, 0.32, 0.22, 0.875)
const BANGER := Color(0.78, 0.46, 0.4, 0.875)


static func BS() -> GDScript:
	return load("res://scripts/butcher_shop.gd")


static func CS() -> GDScript:
	return load("res://scripts/computer_shop.gd")


static func HC() -> GDScript:
	return load("res://scripts/halo_cafe.gd")


# ---------------------------------------------------------------- the boxes

static func build(b, look: int, HB, c: Dictionary) -> void:
	_partition(b, HB, c)
	# the meat case: a recessed kick, the body, the deck; its glass is dress()'s (boxes here: the front, the curve, the
	# top, the ends, the panes at the back)
	var x0: float = CASE[0]
	var x1: float = CASE[1]
	var zb: float = CASE[2]
	var zf: float = CASE[3]
	b.ab(MS.PAINT, Vector3(x0, FLOOR, zb), Vector3(x1, FLOOR + 0.1, zf - 0.06), Color(c["counter"]).darkened(0.35))
	b.ab(c["counter_m"], Vector3(x0, FLOOR + 0.1, zb), Vector3(x1, CASE_LO - 0.02, zf), c["counter"])
	b.ab(MS.PAINT_CLEAN, Vector3(x0, CASE_LO - 0.02, zb), Vector3(x1, CASE_LO, zf + 0.01), c["enamel"])
	b.solid(Vector3(x0, CASE_LO, GLASS_Z - 0.01), Vector3(x1, ARC[1], GLASS_Z + 0.01))
	var a0 := Vector3(0, ARC[1], GLASS_Z)
	var a1 := Vector3(0, CASE_HI, ARC[0])
	var dir := (a1 - a0).normalized()
	b.cbox(Vector3((x0 + x1) * 0.5, (a0.y + a1.y) * 0.5, (a0.z + a1.z) * 0.5), Vector3(x1 - x0, 0.02, a0.distance_to(a1)),
			Basis(Vector3.RIGHT, Vector3.RIGHT.cross(dir), dir).orthonormalized())
	b.solid(Vector3(x0, CASE_HI - 0.01, zb), Vector3(x1, CASE_HI + 0.01, ARC[0]))
	for x: float in [x0, x1 - 0.02]:
		b.solid(Vector3(x, CASE_LO, zb), Vector3(x + 0.02, CASE_HI, GLASS_Z))
	b.solid(Vector3(x0, CASE_LO, zb), Vector3(x1, CASE_HI, zb + 0.03))
	# the till counter: a kick, the body, the butcher-block top; the register on it; the scale hanging over it
	b.ab(MS.PAINT, Vector3(CTR[0], FLOOR, CTR[2]), Vector3(CTR[1], FLOOR + 0.1, float(CTR[3]) - 0.06), Color(c["counter"]).darkened(0.35))
	b.ab(c["counter_m"], Vector3(CTR[0], FLOOR + 0.1, CTR[2]), Vector3(CTR[1], CTR_TOP - 0.07, CTR[3]), c["counter"])
	b.solid(Vector3(CTR[0], CTR_TOP - 0.07, float(CTR[2]) - 0.02), Vector3(CTR[1], CTR_TOP, float(CTR[3]) + 0.02))
	b.solid(Vector3(1.15, CTR_TOP, 0.55), Vector3(1.6, CTR_TOP + 0.36, 0.95))
	b.solid(SCALE + Vector3(-0.19, -0.19, -0.06), SCALE + Vector3(0.19, 0.19, 0.06))
	b.solid(SCALE + Vector3(-0.2, -0.5, -0.2), SCALE + Vector3(0.2, -0.42, 0.2))
	# the window displays: a cabinet under each board, the glass behind it, its end panel, the valance over it
	for dsp: Array in DISPLAYS:
		var dx0: float = dsp[0]
		var dx1: float = dsp[1]
		b.ab(c["counter_m"], Vector3(dx0, FLOOR, DZ), Vector3(dx1, SHOW_Y, WALL_Z + 0.035), c["counter"])
		b.ab(MS.PAINT_CLEAN, Vector3(dx0, SHOW_TOP, DZ - 0.03), Vector3(dx1, SHOW_TOP + 0.18, WALL_Z + 0.035), c["counter"])
		var ex: float = dx1 - 0.045 if dx0 < -5.0 else dx0 + 0.005   # (a few mm in from the cabinet's and the valance's ends)
		b.ab(MS.PAINT_CLEAN, Vector3(ex, SHOW_Y, DZ), Vector3(ex + 0.04, SHOW_TOP, WALL_Z + 0.035), c["counter"])
		b.solid(Vector3(dx0, SHOW_Y, DZ - 0.01), Vector3(dx1, SHOW_TOP, DZ + 0.01))
	# the bench, the ticket post, the chalk menu, the chart
	b.solid(Vector3(WALL_X - 0.42, FLOOR, BENCH[0]), Vector3(WALL_X, FLOOR + 0.46, BENCH[1]))
	b.solid(TICKET + Vector3(-0.12, 0.0, -0.12), TICKET + Vector3(0.12, 1.42, 0.12))
	b.solid(Vector3(BOARD[0] - 0.06, float(BOARD[2]) - 0.06, PZ + PT * 0.5), Vector3(BOARD[1] + 0.06, float(BOARD[3]) + 0.06, PZ + PT * 0.5 + 0.06))
	b.solid(Vector3(WALL_X - 0.04, CHART[2], float(CHART[0]) - float(CHART[1]) * 0.5), Vector3(WALL_X + 0.03, CHART[3], float(CHART[0]) + float(CHART[1]) * 0.5))
	# the cutting room: the smokehouse in brick (its chamber open to the front, the glass door dress()'s), its flue
	var sx0: float = SMOKER[0]
	var sx1: float = SMOKER[1]
	var sz0: float = SMOKER[2]
	var sz1: float = SMOKER[3]
	var brick: Color = c["brick"]
	b.ab(MS.BRICK_CLEAN, Vector3(sx0, FLOOR, sz0), Vector3(sx1, SMOKE_LO, sz1), brick)
	b.ab(MS.BRICK_CLEAN, Vector3(sx0, SMOKE_LO, sz0), Vector3(sx1, SMOKE_HI, sz0 + 0.15), brick)
	b.ab(MS.BRICK_CLEAN, Vector3(sx0, SMOKE_LO, sz1 - 0.15), Vector3(sx1, SMOKE_HI, sz1), brick)
	b.ab(MS.BRICK_CLEAN, Vector3(sx0, SMOKE_HI, sz0), Vector3(sx1, SMOKE_HI + 0.3, sz1), brick)
	b.ab(MS.BRICK_CLEAN, Vector3(FLUE[0], SMOKE_HI + 0.3, FLUE[2]), Vector3(FLUE[1], CEIL, FLUE[3]), brick)
	b.solid(Vector3(sx1, SMOKE_LO, sz0), Vector3(sx1 + 0.05, SMOKE_HI, sz1))
	# the bench and mincer, the saw, the refrigerator, the sinks, the blocks, the rail
	b.solid(Vector3(BENCH_M[0], FLOOR, -WALL_Z), Vector3(BENCH_M[1], FLOOR + 0.9, -WALL_Z + 0.66))
	b.solid(Vector3(-2.45, FLOOR + 0.9, -5.0), Vector3(-1.85, FLOOR + 1.42, -4.6))
	b.solid(SAW + Vector3(-0.4, 0.0, -0.35), SAW + Vector3(0.4, 0.92, 0.35))
	b.solid(SAW + Vector3(-0.32, 0.92, -0.35), SAW + Vector3(0.32, 0.96, 0.3))
	b.solid(SAW + Vector3(-0.2, 0.96, -0.35), SAW + Vector3(0.2, 1.95, -0.1))
	b.solid(Vector3(WALL_X - 0.8, FLOOR, FRIDGE_Z - 0.65), Vector3(WALL_X, FLOOR + 2.05, FRIDGE_Z + 0.65))
	b.solid(Vector3(WALL_X - 0.4, FLOOR + 0.66, HAND_Z - 0.24), Vector3(WALL_X, FLOOR + 0.88, HAND_Z + 0.24))
	b.solid(Vector3(SINK_X - 0.9, FLOOR, PZ - PT * 0.5 - 0.035 - 0.66), Vector3(SINK_X + 0.9, FLOOR + 0.9, PZ - PT * 0.5 - 0.035))
	for bl: Vector3 in BLOCKS:
		b.solid(bl + Vector3(-0.65, 0.0, -0.4), bl + Vector3(0.65, BLOCK_TOP - FLOOR, 0.4))
	b.solid(BLOCKS[0] + Vector3(-0.3, BLOCK_TOP - FLOOR, -0.06), BLOCKS[0] + Vector3(0.1, BLOCK_TOP - FLOOR + 0.22, 0.06))
	b.solid(Vector3(RAIL[0], float(RAIL[3]) - 0.03, float(RAIL[2]) - 0.03), Vector3(RAIL[1], float(RAIL[3]) + 0.03, float(RAIL[2]) + 0.03))
	for l: Vector3 in LAMPS:
		b.solid(Vector3(l.x - 0.2, LAMP_Y, l.z - 0.2), Vector3(l.x + 0.2, LAMP_Y + 0.26, l.z + 0.2))


# The partition: a plaster core from wall to wall with the doorway and the hatch cut in it, tiled both sides to the
# rail, a rail on the tiles, a steel ledge on the hatch's sill (as wide as the wall and a little proud of it).
static func _partition(b, HB, c: Dictionary) -> void:
	var core := [HB._op(ARCH[0], ARCH[1], FLOOR, ARCH[2], "hole"), HB._op(HATCH[0], HATCH[1], HATCH[2], HATCH[3], "hole")]
	# (its ends stop just short of the walls' lining, its tiles, rail and skirting run into the walls' own at heights
	# a few mm off theirs: none of their faces lies in a plane of the walls' trim)
	b.wall(HB.PLASTER, 0, PZ, -5.738, 5.738, FLOOR, CEIL + 0.01, PT, core, c["inner"])
	var wide := [HB._op(ARCH[0], float(ARCH[1]) + 0.06, FLOOR, float(ARCH[2]) + 0.03, "hole"), HB._op(HATCH[0], float(HATCH[1]) + 0.06, float(HATCH[2]) - 0.03, HATCH[3], "hole")]
	var tile: Color = c["tile"]
	b.wall(K.TILE, 0, PZ, -5.745, 5.745, FLOOR + 0.025, TILE_TOP - 0.005, PT + 0.034, wide, Color(tile.r, tile.g, tile.b, 1.0), false)
	var wider := [HB._op(ARCH[0], float(ARCH[1]) + 0.1, FLOOR, float(ARCH[2]) + 0.05, "hole"), HB._op(HATCH[0], float(HATCH[1]) + 0.1, float(HATCH[2]) - 0.05, HATCH[3], "hole")]
	b.wall(MS.PAINT_CLEAN, 0, PZ, -5.751, 5.751, TILE_TOP - 0.03, TILE_TOP + 0.03, PT + 0.075, wider, c["rail"], false)
	b.wall(MS.PAINT_CLEAN, 0, PZ, -5.751, 5.751, FLOOR + 0.016, FLOOR + 0.125, PT + 0.065, [HB._op(ARCH[0], float(ARCH[1]) + 0.14, FLOOR - 0.02, 0.3, "hole")], c["skirt"], false)
	b.ab(MS.PAINT_CLEAN, Vector3(float(HATCH[0]) - float(HATCH[1]) * 0.5 - 0.02, HATCH[2], PZ - PT * 0.5 - 0.12),
			Vector3(float(HATCH[0]) + float(HATCH[1]) * 0.5 + 0.02, float(HATCH[2]) + LEDGE, PZ + PT * 0.5 + 0.12), Color(0.62, 0.63, 0.65))


# ---------------------------------------------------------------- the fine work

static func dress(k: Dictionary, look: int, c: Dictionary) -> void:
	_frames(k, c)
	_case(k, c)
	_meats(k)
	_counter(k, c)
	_scale(k, c)
	_displays(k, c)
	_board(k, look, c)
	_knives(k)
	_chart(k, c)
	_bench_and_ticket(k, c)
	_smoker(k, c)
	_mincer(k, c)
	_saw(k, c)
	_kitchen(k)
	for i in BLOCKS.size():
		_block(k, BLOCKS[i], i)
	_rail(k)
	for l: Vector3 in LAMPS:
		_lamp(k, l, c)
	_blood(k)


# Steel round the hatch (its jambs and head, both faces) and round the doorway's edges, over where the tiles stop.
static func _frames(k: Dictionary, c: Dictionary) -> void:
	var steel := K.s(k, "steel")
	var sc := Color(0.6, 0.61, 0.63)
	var d := PT + 0.09
	var hx0: float = float(HATCH[0]) - float(HATCH[1]) * 0.5
	var hx1: float = float(HATCH[0]) + float(HATCH[1]) * 0.5
	var y0: float = float(HATCH[2]) + LEDGE
	var y1: float = HATCH[3]
	for x: float in [hx0 - 0.025, hx1 + 0.025]:
		P.hbox(steel, Vector3(x, (y0 + y1 + 0.05) * 0.5, PZ), Vector3(0.05, y1 - y0 + 0.05, d), sc)
	P.hbox(steel, Vector3(HATCH[0], y1 + 0.025, PZ), Vector3(hx1 - hx0 + 0.1, 0.05, d), sc)
	var trim: Color = c["rail"]
	var ax0: float = float(ARCH[0]) - float(ARCH[1]) * 0.5
	var ax1: float = float(ARCH[0]) + float(ARCH[1]) * 0.5
	var paint := K.s(k, "paint")
	for x: float in [ax0 - 0.04, ax1 + 0.04]:
		P.hbox(paint, Vector3(x, (FLOOR + float(ARCH[2]) + 0.08) * 0.5, PZ), Vector3(0.08, float(ARCH[2]) - FLOOR + 0.08, PT + 0.1), trim)
	P.hbox(paint, Vector3(ARCH[0], float(ARCH[2]) + 0.04, PZ), Vector3(ax1 - ax0 + 0.16, 0.08, PT + 0.1), trim)
	# a sign over the doorway, both sides
	for sg: float in [1.0, -1.0]:
		var z := PZ + sg * (PT * 0.5 + 0.012)
		var bas := Basis() if sg > 0.0 else Basis(Vector3.UP, PI)
		P.hbox(paint, Vector3(ARCH[0], float(ARCH[2]) + 0.3, z - sg * 0.006), Vector3(1.2, 0.2, 0.012), Color("#1d1615"))
		CS().text(K.s(k, "gloss"), "CUTTING ROOM" if sg > 0.0 else "SHOP  (SMILE!)", Transform3D(bas, Vector3(ARCH[0], float(ARCH[2]) + 0.28, z + sg * 0.0005)),
				0.09, 1.1, Color("#e2552a"))


# The meat case: the curved glass front, the flat top, the end panes, sliding panes at the back, a black frame, a light
# strip under the top's front edge.
static func _case(k: Dictionary, c: Dictionary) -> void:
	var x0: float = CASE[0] + 0.012
	var x1: float = CASE[1] - 0.012
	var zb: float = CASE[2] + 0.015
	var prof := [Vector2(GLASS_Z, CASE_LO + 0.005), Vector2(GLASS_Z, ARC[1])]
	for j in range(1, 9):
		var a := PI * 0.5 * j / 8.0
		prof.append(Vector2(float(ARC[0]) + cos(a) * float(ARC[2]), float(ARC[1]) + sin(a) * float(ARC[2])))
	var glass := K.s(k, "glass")
	for i in prof.size() - 1:
		var pa: Vector2 = prof[i]
		var pb: Vector2 = prof[i + 1]
		var mid := (pa + pb) * 0.5
		var out := Vector3(0, mid.y - float(ARC[1]), mid.x - float(ARC[0])) if i > 0 else Vector3.BACK
		CP._quad(glass, Vector3(x0, pa.y, pa.x), Vector3(x1, pa.y, pa.x), Vector3(x1, pb.y, pb.x), Vector3(x0, pb.y, pb.x), Color.WHITE, out)
	CP._quad(glass, Vector3(x0, CASE_HI, ARC[0]), Vector3(x1, CASE_HI, ARC[0]), Vector3(x1, CASE_HI, zb), Vector3(x0, CASE_HI, zb), Color.WHITE, Vector3.UP)
	var end := [Vector2(zb, CASE_LO + 0.005)]
	end.append_array(prof)
	end.append(Vector2(zb, CASE_HI))
	for x: float in [x0, x1]:
		for i in range(1, end.size() - 1):
			var pa: Vector2 = end[i]
			var pb: Vector2 = end[i + 1]
			CP._tri(glass, Vector3(x, end[0].y, end[0].x), Vector3(x, pa.y, pa.x), Vector3(x, pb.y, pb.x), Color.WHITE, Vector3.RIGHT)
	# the panes at the back, in two tracks (the staff slide them)
	var n := 4
	for i in n:
		var px0 := lerpf(x0, x1, float(i) / n)
		var px1 := lerpf(x0, x1, float(i + 1) / n) + (0.04 if i < n - 1 else 0.0)
		var pz := zb + (0.004 if i % 2 == 0 else 0.022)
		P.hbox(glass, Vector3((px0 + px1) * 0.5, (CASE_LO + CASE_HI) * 0.5, pz), Vector3(px1 - px0, CASE_HI - CASE_LO - 0.01, 0.006), Color.WHITE)
	var iron := K.s(k, "iron")
	var bc := Color(0.14, 0.13, 0.13)
	for x: float in [x0, x1]:
		var pts := []
		for p: Vector2 in end:
			pts.append(Vector3(x, p.y, p.x))
		DK.tube(iron, pts, 0.011, bc, 6)
	for e: Array in [[CASE_LO + 0.006, GLASS_Z], [CASE_HI, ARC[0]], [CASE_HI, zb], [CASE_LO + 0.006, zb + 0.013]]:
		DK.tube(iron, [Vector3(x0, e[0], e[1]), Vector3(x1, e[0], e[1])], 0.011, bc, 6)
	P.hbox(K.s(k, "hc_glow"), Vector3((x0 + x1) * 0.5, CASE_HI - 0.02, float(ARC[0]) - 0.035), Vector3(x1 - x0 - 0.06, 0.012, 0.025), Color(1.0, 0.55, 0.45))
	# the case's front panel: a row of little horns on a red band
	var gloss := K.s(k, "gloss")
	P.hbox(gloss, Vector3((x0 + x1) * 0.5, 0.62, float(CASE[3]) + 0.007), Vector3(x1 - x0, 0.08, 0.014), Color(c["rail"]))
	for i in 9:
		var hx := lerpf(x0 + 0.3, x1 - 0.3, i / 8.0)
		for sx: float in [-1.0, 1.0]:
			CS().horn(gloss, Vector3(hx + sx * 0.04, 0.64, float(CASE[3]) + 0.016), Vector3(sx * 0.5, 1.0, 0.2), Vector3(-sx, 0.3, 0.0), 0.1, 0.016,
					Color("#d9cdb5"), Color("#2a1a16"))


# The meat on the case's deck, seven groups on white trays, each with its price card on a pick.
static func _meats(k: Dictionary) -> void:
	var food := K.s(k, "food")
	var china := K.s(k, "china")
	var y := CASE_LO + 0.002
	var x0: float = CASE[0] + 0.12
	var x1: float = CASE[1] - 0.12
	var w := (x1 - x0) / 7.0
	for i in 7:
		var cx := x0 + w * (i + 0.5)
		var cz := 0.9
		P.hbox(china, Vector3(cx, y + 0.008, cz), Vector3(w - 0.06, 0.016, 0.62), Color(0.97, 0.97, 0.95))
		var at := Vector3(cx, y + 0.016, cz)
		match i:
			0:
				_steak(food, at + Vector3(-0.1, 0, -0.1), 0.3, 1.35)
				_steak(food, at + Vector3(0.12, 0.004, 0.12), -0.5, 1.25)
			1:
				for j in 5:
					var z := cz - 0.22 + j * 0.11
					P.tube(food, [Vector3(cx - 0.24, at.y + 0.028, z), Vector3(cx, at.y + 0.03, z + 0.01 * (j % 2)), Vector3(cx + 0.24, at.y + 0.028, z)], 0.028, BANGER, 8)
			2:
				P.into(food, Transform3D(Basis(Vector3.FORWARD, PI * 0.5) * Basis(Vector3.UP, 0.2), at + Vector3(-0.2, 0.15, 0.0)), func(t: SurfaceTool) -> void:
					_ham(t, 1.2))
			3:
				_ribs(food, at + Vector3(0, 0, -0.05), 0.15)
			4:
				for j in 3:
					_chop(food, at + Vector3(-0.15 + j * 0.15, j * 0.002, -0.05 + 0.06 * (j % 2)), 0.4 - j * 0.3)
			5:
				P.blob(food, at, Vector3(0.22, 0.09, 0.2), Color(0.8, 0.34, 0.36, 0.875), 0.28, 1.7, Color(0.86, 0.42, 0.42, 0.875), 6)
			6:
				for j in 6:
					var a := TAU * j / 6.0
					P.blob(food, at + Vector3(cos(a) * 0.14, 0.0, sin(a) * 0.14), Vector3(0.07, 0.04, 0.045), Color(0.78, 0.2, 0.06, 0.25), 0.15, j, Color(0.9, 0.36, 0.1, 0.25), 5)
		_card(k, Vector3(cx, y + 0.16, cz + 0.33), CARDS[i])


# A T-bone steak lying flat at `at` (its foot), turned yaw, scaled s: a slab of red meat with a rim of fat, the bone's T on top.
static func _steak(st: SurfaceTool, at: Vector3, yaw: float, s: float) -> void:
	var pts := []
	for p: Vector2 in P.circle(0.13 * s, 0.06, yaw * 3.0, 16):
		pts.append(Vector2(p.x * 1.25, p.y).rotated(yaw))
	P.slab(st, pts, at.y, at.y + 0.035 * s, FOOD_RAW, Vector3(at.x, 0, at.z), FAT)
	var bas := Basis(Vector3.UP, -yaw)
	P.hbox(st, at + Vector3(0, 0.037 * s, 0) + bas * Vector3(0.02, 0, 0), Vector3(0.025, 0.006, 0.2) * s, BONE, bas)
	P.hbox(st, at + Vector3(0, 0.037 * s, 0) + bas * Vector3(0.02, 0, -0.05 * s), Vector3(0.16, 0.006, 0.022) * s, BONE, bas)


# A ham's lathe: the round cured leg, the knuckle tapering to a white bone knob (standing on its foot, 0.46 tall at s 1).
static func _ham(st: SurfaceTool, s: float) -> void:
	P.lathe(st, [[0.0, 0.0, CURED.darkened(0.1)], [0.08 * s, 0.01 * s], [0.13 * s, 0.08 * s], [0.15 * s, 0.17 * s, CURED], [0.13 * s, 0.27 * s],
			[0.08 * s, 0.34 * s], [0.045 * s, 0.37 * s, BONE], [0.035 * s, 0.41 * s], [0.045 * s, 0.44 * s], [0.0, 0.46 * s]], Vector3.ZERO, 11)


# A rack of ribs: a rounded slab of meat, bone ends standing out of its front edge.
static func _ribs(st: SurfaceTool, at: Vector3, yaw: float) -> void:
	var pts := []
	for p: Vector2 in P.round_rect(0.5, 0.34, 0.08, 3):
		pts.append(p.rotated(yaw))
	P.slab(st, pts, at.y, at.y + 0.06, Color(0.62, 0.2, 0.14, 0.875), Vector3(at.x, 0, at.z), Color(0.5, 0.16, 0.12, 0.875))
	var bas := Basis(Vector3.UP, -yaw)
	for j in 6:
		var u := -0.2 + j * 0.08
		P.tube(st, [at + bas * Vector3(u, 0.028, 0.1), at + bas * Vector3(u, 0.028, 0.22)], 0.014, BONE, 6)


# A lamb chop: a round eye of meat, its fat, a bone handle with a paper frill.
static func _chop(st: SurfaceTool, at: Vector3, yaw: float) -> void:
	var pts := []
	for p: Vector2 in P.circle(0.085, 0.08, yaw, 12):
		pts.append(p)
	P.slab(st, pts, at.y, at.y + 0.03, FOOD_RAW, Vector3(at.x, 0, at.z), FAT)
	var dir := Vector3(sin(yaw), 0.0, cos(yaw))
	P.tube(st, [at + Vector3(0, 0.015, 0) + dir * 0.05, at + Vector3(0, 0.02, 0) + dir * 0.17], 0.009, BONE, 6)
	P.tube(st, [at + Vector3(0, 0.02, 0) + dir * 0.15, at + Vector3(0, 0.02, 0) + dir * 0.19], 0.016, Color(0.98, 0.98, 0.96, 0.0), 8)


# A price card on a pick: white card, the price in red.
static func _card(k: Dictionary, at: Vector3, txt: String) -> void:
	P.hbox(K.s(k, "paint"), at, Vector3(0.2, 0.06, 0.004), Color(0.98, 0.97, 0.94))
	DK.tube(K.s(k, "iron"), [at + Vector3(0, -0.03, -0.004), at + Vector3(0, -0.14, -0.004)], 0.003, Color(0.2, 0.2, 0.2), 4)
	CS().text(K.s(k, "gloss"), txt, Transform3D(Basis(), at + Vector3(0, -0.009, 0.0025)), 0.02, 0.18, Color("#a01818"))


# The till counter's top (end-grain butcher block) and front (three panels, a small horned skull each), the register.
static func _counter(k: Dictionary, c: Dictionary) -> void:
	var wood := K.s(k, "wood")
	var x0: float = CTR[0]
	var x1: float = CTR[1]
	P.sb(wood, Vector3((x0 + x1) * 0.5, CTR_TOP - 0.035, (float(CTR[2]) + float(CTR[3])) * 0.5), Vector3(x1 - x0, 0.07, float(CTR[3]) - float(CTR[2]) + 0.04),
			0.012, Color("#b98a58"))
	var gloss := K.s(k, "gloss")
	var zf: float = float(CTR[3]) + 0.007
	for p: Array in [[x0 + 0.06, x0 + 0.68], [x0 + 0.74, x1 - 0.06]]:
		var px0: float = p[0]
		var px1: float = p[1]
		P.hbox(gloss, Vector3((px0 + px1) * 0.5, 0.52, zf), Vector3(px1 - px0, 0.56, 0.014), Color(c["counter"]).lightened(0.12))
		CS().horn(gloss, Vector3((px0 + px1) * 0.5 - 0.05, 0.62, zf + 0.008), Vector3(-0.5, 1.0, 0.2), Vector3(1.0, 0.3, 0.0), 0.12, 0.02, Color("#d9cdb5"), Color("#2a1a16"))
		CS().horn(gloss, Vector3((px0 + px1) * 0.5 + 0.05, 0.62, zf + 0.008), Vector3(0.5, 1.0, 0.2), Vector3(-1.0, 0.3, 0.0), 0.12, 0.02, Color("#d9cdb5"), Color("#2a1a16"))
	# the register: a black iron till, keys toward the butcher, the amount shown both ways, a drawer
	var iron := K.s(k, "iron")
	var r := Vector3(1.375, CTR_TOP, 0.75)
	P.sb(iron, r + Vector3(0, 0.08, 0), Vector3(0.42, 0.16, 0.38), 0.02, Color(0.12, 0.11, 0.11))
	P.hbox(iron, r + Vector3(0, 0.2, -0.08), Vector3(0.4, 0.1, 0.18), Color(0.14, 0.13, 0.13), Basis(Vector3.RIGHT, -0.5))
	for i in 3:
		for j in 4:
			P.lathe(K.s(k, "china"), [[0.0, 0.0, Color(0.95, 0.93, 0.88)], [0.016, 0.0], [0.016, 0.018], [0.0, 0.02]],
					r + Vector3(-0.12 + j * 0.08, 0.255 - i * 0.025, -0.02 - i * 0.045), 8)
	P.hbox(iron, r + Vector3(0, 0.3, 0.02), Vector3(0.24, 0.12, 0.08), Color(0.12, 0.11, 0.11))
	for sg: float in [1.0, -1.0]:
		var bas := Basis() if sg > 0.0 else Basis(Vector3.UP, PI)
		P.hbox(K.s(k, "hc_glow"), r + Vector3(0, 0.305, 0.02 + sg * 0.041), Vector3(0.18, 0.06, 0.002), Color(0.2, 0.05, 0.04))
		CS().text(K.s(k, "hc_glow"), "666", Transform3D(bas, r + Vector3(0, 0.285, 0.02 + sg * 0.0425)), 0.04, 0.16, Color(1.0, 0.35, 0.15))


# The hanging dial scale over the counter: a chain from a hook in the ceiling, the round dial (a red needle), the pan
# hung under it on three chains.
static func _scale(k: Dictionary, c: Dictionary) -> void:
	var iron := K.s(k, "iron")
	var dark := Color(0.15, 0.14, 0.14)
	DK.tube(iron, [Vector3(SCALE.x, CEIL - 0.01, SCALE.z), SCALE + Vector3(0, 0.19, 0)], 0.008, dark, 6)
	var fz := Basis(Vector3.RIGHT, PI * 0.5)
	P.into(K.s(k, "gloss"), Transform3D(fz, SCALE + Vector3(0, 0, -0.05)), func(t: SurfaceTool) -> void:
		P.lathe(t, [[0.0, 0.0, Color(c["shade"])], [0.18, 0.0], [0.185, 0.03], [0.18, 0.1], [0.16, 0.1, Color(0.97, 0.96, 0.92)], [0.0, 0.1]], Vector3.ZERO, 28))
	var face := SCALE.z + 0.052
	for i in 12:
		var a := TAU * i / 12.0
		P.hbox(K.s(k, "paint"), Vector3(SCALE.x + cos(a) * 0.13, SCALE.y + sin(a) * 0.13, face), Vector3(0.008, 0.025, 0.002), Color(0.1, 0.1, 0.1),
				Basis(Vector3.BACK, a - PI * 0.5))
	P.hbox(K.s(k, "gloss"), SCALE + Vector3(0.03, 0.05, 0.054), Vector3(0.008, 0.13, 0.003), Color(0.85, 0.1, 0.08), Basis(Vector3.BACK, -0.6))
	CS().text(K.s(k, "gloss"), "SOULS", Transform3D(Basis(), SCALE + Vector3(0, -0.07, 0.054)), 0.025, 0.1, Color(0.6, 0.1, 0.08))
	var pan := SCALE + Vector3(0, -0.5, 0)
	P.lathe(K.s(k, "steel"), [[0.0, 0.0, Color(0.75, 0.76, 0.78)], [0.12, 0.0], [0.19, 0.05], [0.2, 0.07], [0.185, 0.07], [0.11, 0.015], [0.0, 0.015]], pan, 20)
	for i in 3:
		var a := TAU * i / 3.0
		DK.tube(iron, [SCALE + Vector3(0, -0.19, 0), pan + Vector3(cos(a) * 0.19, 0.07, sin(a) * 0.19)], 0.004, dark, 4)


# The window displays (sealed behind glass): a board, the glass, a rail under the valance with hams and sausage strings
# on S-hooks, a little placard.
static func _displays(k: Dictionary, c: Dictionary) -> void:
	var food := K.s(k, "food")
	var steel := K.s(k, "steel")
	for d in DISPLAYS.size():
		var dx0: float = DISPLAYS[d][0]
		var dx1: float = DISPLAYS[d][1]
		P.hbox(K.s(k, "glass"), Vector3((dx0 + dx1) * 0.5, (SHOW_Y + SHOW_TOP) * 0.5, DZ), Vector3(dx1 - dx0 - 0.02, SHOW_TOP - SHOW_Y - 0.01, 0.01), Color.WHITE)
		var ry := SHOW_TOP - 0.16
		var rz := 4.9
		DK.tube(steel, [Vector3(dx0 + 0.08, ry, rz), Vector3(dx1 - 0.08, ry, rz)], 0.016, Color(0.72, 0.73, 0.75), 8)
		var n := int(floor((dx1 - dx0 - 0.3) / 0.62))
		for i in n:
			var x := lerpf(dx0 + 0.3, dx1 - 0.3, (i + 0.5) / n)
			var foot := Vector3(x, ry - 0.016, rz)
			var low := _s_hook(steel, foot)
			if (i + d) % 2 == 0:
				DK.tube(K.s(k, "paint"), [low, low + Vector3(0, -0.1, 0)], 0.005, Color("#d9c9a0"), 4)
				P.lathe(food, [[0.0, 0.0, Color(0.95, 0.93, 0.86, 0.0)], [0.045, 0.0], [0.04, 0.04], [0.0, 0.05]], low + Vector3(0, -0.16, 0), 10)
				P.into(food, Transform3D(Basis(Vector3.RIGHT, PI), low + Vector3(0, -0.12, 0)), func(t: SurfaceTool) -> void:
					_ham(t, 1.1))
			else:
				_links(food, low, 9, 0.3 + 0.1 * (i % 2))
		# a placard on the board, to the street
		var pl := Vector3(dx1 - 0.5 if d == 0 else dx0 + 0.5, SHOW_Y + 0.22, 4.75)
		P.hbox(K.s(k, "paint"), pl, Vector3(0.62, 0.3, 0.02), Color(c["chalk_bg"]), Basis(Vector3.RIGHT, -0.2))
		DK.tube(K.s(k, "iron"), [pl + Vector3(0, -0.1, -0.03), Vector3(pl.x, SHOW_Y + 0.002, pl.z - 0.09)], 0.008, Color(0.15, 0.14, 0.14), 6)
		var bas := Basis(Vector3.RIGHT, -0.2)
		CS().text(K.s(k, "gloss"), "FRESH FROM" if d == 0 else "HAND-CURED", Transform3D(bas, pl + bas * Vector3(0, 0.05, 0.012)), 0.06, 0.55, Color(c["chalk"]))
		CS().text(K.s(k, "gloss"), "THE PIT" if d == 0 else "IN BRIMSTONE", Transform3D(bas, pl + bas * Vector3(0, -0.06, 0.012)), 0.06, 0.55, Color(1.0, 0.45, 0.25))
		_pig_head(k, Vector3((dx0 + dx1) * 0.5 + (0.3 if d == 0 else -0.3), SHOW_Y + 0.002, 4.85), 0.2 if d == 0 else -0.2)


# The window display's centrepiece: a grinning pink pig's head on a platter, little red devil's horns, an apple in its
# mouth, parsley round it. Built facing +z, standing on `at`, turned yaw.
static func _pig_head(k: Dictionary, at: Vector3, yaw: float) -> void:
	var xf := Transform3D(Basis(Vector3.UP, yaw), at)
	var pink := Color(0.95, 0.62, 0.64)
	P.into(K.s(k, "china"), xf, func(t: SurfaceTool) -> void:
		P.lathe(t, [[0.0, 0.0, Color(0.97, 0.96, 0.93)], [0.2, 0.0], [0.27, 0.025], [0.28, 0.035], [0.26, 0.03], [0.19, 0.012], [0.0, 0.012]], Vector3.ZERO, 18))
	P.into(K.s(k, "gloss"), xf, func(t: SurfaceTool) -> void:
		P.blob(t, Vector3(0, 0.012, -0.02), Vector3(0.17, 0.15, 0.16), pink, 0.04, 2.0, pink.lightened(0.06), 7)
		P.into(t, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.12, 0.1)), func(t2: SurfaceTool) -> void:
			P.lathe(t2, [[0.0, 0.0, pink.darkened(0.05)], [0.075, 0.0], [0.075, 0.07], [0.07, 0.08, pink.darkened(0.12)], [0.0, 0.08]], Vector3.ZERO, 12))
		for sx: float in [-1.0, 1.0]:
			P.blob(t, Vector3(sx * 0.025, 0.1, 0.175), Vector3(0.012, 0.018, 0.008), Color(0.35, 0.12, 0.14), 0.0, 0.0, Color(-1, 0, 0), 4)
			P.hbox(t, Vector3(sx * 0.065, 0.2, 0.125), Vector3(0.045, 0.01, 0.01), Color(0.2, 0.08, 0.08), Basis(Vector3.BACK, sx * 0.35) * Basis(Vector3.RIGHT, -0.5))
			HC().plate(t, [Vector2(-0.05, 0.0), Vector2(0.05, 0.0), Vector2(sx * 0.03, 0.11)], Transform3D(Basis(Vector3.BACK, -sx * 0.5) * Basis(Vector3.RIGHT, -0.4),
					Vector3(sx * 0.11, 0.24, -0.03)), 0.012, pink.darkened(0.06))
			CS().horn(t, Vector3(sx * 0.06, 0.285, -0.01), Vector3(sx * 0.4, 1.0, 0.1), Vector3(-sx, 0.3, 0.0), 0.11, 0.022, Color(0.25, 0.04, 0.04), Color(0.82, 0.1, 0.08))
		P.blob(t, Vector3(0, 0.03, 0.17), Vector3(0.055, 0.05, 0.05), Color(0.8, 0.08, 0.06), 0.03, 1.0, Color(0.9, 0.2, 0.1), 6)
		P.hbox(t, Vector3(0, 0.135, 0.205), Vector3(0.006, 0.02, 0.006), Color(0.35, 0.22, 0.1))
		for i in 5:
			var a := PI * 0.15 + TAU * 0.7 * i / 4.0
			P.blob(t, Vector3(cos(a) * 0.21, 0.012, sin(a) * 0.21), Vector3(0.035, 0.022, 0.035), Color(0.22, 0.55, 0.18), 0.3, i, Color(0.3, 0.65, 0.22), 4))


# An S-hook hung from a rail at `top`: returns its lower crook.
static func _s_hook(st: SurfaceTool, top: Vector3) -> Vector3:
	var pts := []
	for j in 7:
		var t := j / 6.0
		pts.append(top + Vector3(0.0, -t * 0.13, 0.025 * sin(t * TAU)))
	DK.tube(st, pts, 0.006, Color(0.7, 0.71, 0.73), 5)
	return top + Vector3(0, -0.13, 0)


# A string of sausage links hanging in a loop from `top`: n plump links, each its own rounded tube, pinched at the twists.
static func _links(st: SurfaceTool, top: Vector3, n: int, sag: float) -> void:
	var pts := []
	for i in n + 1:
		var t := float(i) / n
		var x := (t - 0.5) * 0.36
		pts.append(top + Vector3(x, -0.02 - sag * (1.0 - pow(2.0 * t - 1.0, 2.0)) - absf(x) * 0.2, 0.0))
	for i in n:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var d := (b - a)
		P.tube(st, [a + d * 0.08, (a + b) * 0.5, b - d * 0.08], 0.022, BANGER.darkened(0.04 * (i % 2)), 6)


# The chalk menu on the partition, over the hatch: a framed board, two columns with their titles.
static func _board(k: Dictionary, look: int, c: Dictionary) -> void:
	var paint := K.s(k, "paint")
	var x0: float = BOARD[0]
	var x1: float = BOARD[1]
	var y0: float = BOARD[2]
	var y1: float = BOARD[3]
	var z := PZ + PT * 0.5 + 0.006
	P.hbox(paint, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, z + 0.012), Vector3(x1 - x0, y1 - y0, 0.024), c["chalk_bg"])
	var fr: Color = c["chalk_frame"]
	P.hbox(paint, Vector3((x0 + x1) * 0.5, y1 + 0.025, z + 0.02), Vector3(x1 - x0 + 0.1, 0.05, 0.04), fr)
	P.hbox(paint, Vector3((x0 + x1) * 0.5, y0 - 0.025, z + 0.02), Vector3(x1 - x0 + 0.1, 0.05, 0.04), fr)
	for x: float in [x0 - 0.025, x1 + 0.025]:
		P.hbox(paint, Vector3(x, (y0 + y1) * 0.5, z + 0.023), Vector3(0.05, y1 - y0, 0.046), fr)
	var chalk: Color = c["chalk"]
	var title := Color("#ff8a5a")
	var face := z + 0.0255
	var mid := (x0 + x1) * 0.6
	P.hbox(paint, Vector3(mid, (y0 + y1) * 0.5 - 0.04, face), Vector3(0.012, y1 - y0 - 0.25, 0.002), Color(chalk).darkened(0.2))
	var cols := [[MENU_A, (x0 + mid) * 0.5, mid - x0 - 0.2], [MENU_B[look], (mid + x1) * 0.5, x1 - mid - 0.2]]
	for col: Array in cols:
		var lines: Array = col[0]
		var cx: float = col[1]
		CS().text(K.s(k, "gloss"), lines[0], Transform3D(Basis(), Vector3(cx, y1 - 0.16, face)), 0.1, col[2], title)
		for i in range(1, lines.size()):
			CS().text(paint, lines[i], Transform3D(Basis(), Vector3(cx, y1 - 0.2 - i * 0.14, face)), 0.06, col[2], chalk)
	# a chalk pitchfork doodle in the corner
	var dc := Color(chalk).darkened(0.1)
	P.hbox(paint, Vector3(x1 - 0.22, y0 + 0.2, face), Vector3(0.012, 0.26, 0.002), dc, Basis(Vector3.BACK, 0.4))
	for i in 3:
		P.hbox(paint, Vector3(x1 - 0.17 + (i - 1) * 0.035 - 0.05, y0 + 0.34 + 0.0, face), Vector3(0.01, 0.07, 0.002), dc, Basis(Vector3.BACK, 0.4))


# The magnetic knife strip behind the counter: a black bar, two cleavers and three knives on it (their tips bloody).
static func _knives(k: Dictionary) -> void:
	var z := PZ + PT * 0.5 + 0.006
	var y: float = KNIVES[2]
	P.hbox(K.s(k, "iron"), Vector3((KNIVES[0] + KNIVES[1]) * 0.5, y, z + 0.012), Vector3(KNIVES[1] - KNIVES[0], 0.05, 0.024), Color(0.1, 0.1, 0.1))
	var steel := K.s(k, "steel")
	var wood := K.s(k, "wood")
	var food := K.s(k, "food")
	for i in 5:
		var x := lerpf(KNIVES[0] + 0.15, KNIVES[1] - 0.15, i / 4.0)
		var cleaver := i == 1 or i == 3
		var bw := 0.13 if cleaver else 0.04
		var bl := 0.2 if cleaver else 0.27
		P.hbox(steel, Vector3(x, y + bl * 0.5 - 0.06, z + 0.03), Vector3(bw, bl, 0.006), Color(0.8, 0.81, 0.83))
		P.hbox(wood, Vector3(x - (bw * 0.5 - 0.02 if cleaver else 0.0), y - 0.13, z + 0.032), Vector3(0.03, 0.14, 0.022), Color("#3a2216"))
		if i % 2 == 0:
			P.hbox(food, Vector3(x, y + bl - 0.08, z + 0.0335), Vector3(bw * 0.9, 0.05, 0.001), BS().BLOOD)


# The cuts chart on the right wall: a framed board, "KNOW YOUR CUTS", a fat cartoon pig with little horns (a devil's
# own), dashed lines across it and each cut's name under it.
static func _chart(k: Dictionary, c: Dictionary) -> void:
	var bas := Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT)   # (x along the wall as you face it, y up, z out into the room)
	var cz: float = CHART[0]
	var w: float = CHART[1]
	var y0: float = CHART[2]
	var y1: float = CHART[3]
	var o := Vector3(WALL_X + 0.035, (y0 + y1) * 0.5, cz)   # (the wall's face, the board's middle)
	var at := func(u: float, v: float, d: float) -> Vector3:
		return o + bas * Vector3(u, v, d)
	var paint := K.s(k, "paint")
	P.hbox(paint, at.call(0.0, 0.0, -0.012), Vector3(w, y1 - y0, 0.024), Color("#efe3c8"), bas)
	for e: Array in [[0.0, (y1 - y0) * 0.5, w + 0.08, 0.04], [0.0, -(y1 - y0) * 0.5, w + 0.08, 0.04]]:
		P.hbox(paint, at.call(e[0], e[1], -0.016), Vector3(e[2], e[3], 0.032), Color(c["chalk_frame"]), bas)
	for sx: float in [-1.0, 1.0]:
		P.hbox(paint, at.call(sx * (w * 0.5 + 0.02), 0.0, -0.016), Vector3(0.04, y1 - y0, 0.032), Color(c["chalk_frame"]), bas)
	var n := bas.z
	var ink := Color(0.2, 0.08, 0.07)
	CS().text(K.s(k, "gloss"), "KNOW YOUR CUTS", Transform3D(bas, at.call(0.0, 0.4, 0.0015)), 0.09, w - 0.2, Color("#8e1b1b"))
	var pink := Color(0.93, 0.6, 0.64)
	var gloss := K.s(k, "gloss")
	var right := bas.x
	var up := bas.y
	# the body, the head, the snout
	_oval(gloss, at.call(0.05, -0.02, 0.002), right, up, n, 0.42, 0.22, pink)
	_oval(gloss, at.call(-0.43, 0.08, 0.003), right, up, n, 0.16, 0.15, pink)
	_oval(gloss, at.call(-0.56, 0.05, 0.004), right, up, n, 0.065, 0.05, pink.darkened(0.15))
	for d: float in [-0.02, 0.02]:
		_oval(gloss, at.call(-0.56 + d, 0.05, 0.005), right, up, n, 0.01, 0.014, ink)
	_oval(gloss, at.call(-0.44, 0.14, 0.004), right, up, n, 0.018, 0.022, ink)
	for e: Array in [[-0.37, 0.2, -0.3], [-0.47, 0.21, 0.15]]:   # the ears
		var b0: Vector3 = at.call(e[0], e[1], 0.0045)
		CP._tri(gloss, b0 - right * 0.04, b0 + right * 0.04, b0 + (up * 0.09 + right * float(e[2]) * 0.1), pink.darkened(0.08), n)
	for e: Array in [[-0.4, 0.22, 0.3], [-0.5, 0.22, -0.3]]:   # the horns, little red ones
		var b1: Vector3 = at.call(e[0], e[1], 0.006)
		CP._tri(gloss, b1 - right * 0.02, b1 + right * 0.02, b1 + up * 0.08 + right * float(e[2]) * 0.06, Color(0.75, 0.08, 0.06), n)
	for lx: float in [-0.22, -0.08, 0.2, 0.34]:   # the legs
		var lb: Vector3 = at.call(lx, -0.2, 0.0015)
		CP._quad(gloss, lb - right * 0.035, lb + right * 0.035, lb + right * 0.035 - up * 0.14, lb - right * 0.035 - up * 0.14, pink.darkened(0.05), n)
	var tail := []
	for j in 9:
		var a := j / 8.0 * TAU * 1.2
		tail.append(at.call(0.48 + 0.05 * (j / 8.0) + 0.03 * cos(a), 0.06 + 0.03 * sin(a), 0.006))
	DK.tube(gloss, tail, 0.008, pink.darkened(0.1), 6)
	# the dashed lines and the cuts' names
	for i in 3:
		var lx := -0.22 + i * 0.2
		for j in 6:
			var ly := 0.17 - j * 0.07
			var p: Vector3 = at.call(lx, ly, 0.0055)
			CP._quad(gloss, p - right * 0.004, p + right * 0.004, p + right * 0.004 - up * 0.04, p - right * 0.004 - up * 0.04, ink, n)
	for i in 4:
		CS().text(K.s(k, "gloss"), CUTS[i], Transform3D(bas, at.call(-0.33 + i * 0.22, -0.43, 0.0015)), 0.035, 0.2, ink)


# A flat oval (a fan), lying on a surface: c its middle, rx, ry its half sizes along right and up.
static func _oval(st: SurfaceTool, c: Vector3, right: Vector3, up: Vector3, n: Vector3, rx: float, ry: float, col: Color) -> void:
	var m := 20 if maxf(rx, ry) > 0.05 else 10
	for i in m:
		var a0 := TAU * i / m
		var a1 := TAU * (i + 1) / m
		CP._tri(st, c, c + right * cos(a0) * rx + up * sin(a0) * ry, c + right * cos(a1) * rx + up * sin(a1) * ry, col, n)


# The bench under the right casement (padded red seat on black legs) and the "take a number" post.
static func _bench_and_ticket(k: Dictionary, c: Dictionary) -> void:
	var iron := K.s(k, "iron")
	var dark := Color(0.1, 0.09, 0.09)
	var bx := WALL_X - 0.21
	P.sb(K.s(k, "gloss"), Vector3(bx, FLOOR + 0.42, (BENCH[0] + BENCH[1]) * 0.5), Vector3(0.4, 0.08, BENCH[1] - BENCH[0]), 0.03, Color(c["shade"]))
	for z: float in [BENCH[0] + 0.1, BENCH[1] - 0.1]:
		P.hbox(iron, Vector3(bx, FLOOR + 0.19, z), Vector3(0.34, 0.38, 0.04), dark)
	var t := TICKET
	P.lathe(iron, [[0.0, 0.0, dark], [0.12, 0.0], [0.12, 0.02], [0.03, 0.04], [0.025, 1.2], [0.0, 1.2]], t, 14)
	P.into(K.s(k, "gloss"), Transform3D(Basis(Vector3.RIGHT, PI * 0.5), t + Vector3(0, 1.3, -0.05)), func(st: SurfaceTool) -> void:
		P.lathe(st, [[0.0, 0.0, Color(c["shade"])], [0.12, 0.0], [0.12, 0.1], [0.0, 0.1]], Vector3.ZERO, 20))
	for sg: float in [1.0, -1.0]:
		var bas := Basis() if sg > 0.0 else Basis(Vector3.UP, PI)
		CS().text(K.s(k, "paint"), "TAKE A", Transform3D(bas, t + Vector3(0, 1.33, sg * 0.0505)), 0.035, 0.2, Color(0.97, 0.94, 0.88))
		CS().text(K.s(k, "paint"), "NUMBER", Transform3D(bas, t + Vector3(0, 1.28, sg * 0.0505)), 0.035, 0.2, Color(0.97, 0.94, 0.88))
	P.hbox(K.s(k, "paint"), t + Vector3(0, 1.18, 0.06), Vector3(0.06, 0.04, 0.03), Color(0.97, 0.96, 0.92))
	P.hbox(K.s(k, "paint"), t + Vector3(0, 1.47, 0), Vector3(0.34, 0.07, 0.012), Color(0.1, 0.09, 0.09))
	DK.tube(iron, [t + Vector3(0, 1.4, 0), t + Vector3(0, 1.435, 0)], 0.006, dark, 6)
	for sg: float in [1.0, -1.0]:
		CS().text(K.s(k, "hc_glow"), "NOW SERVING: 666", Transform3D(Basis() if sg > 0.0 else Basis(Vector3.UP, PI), t + Vector3(0, 1.458, sg * 0.0065)),
				0.03, 0.3, Color(1.0, 0.35, 0.15))


# The smokehouse: a sooty back to its chamber, two bars across it with sausage strings and hams hanging behind a glass
# door in an iron frame (its hinges, a handle, a dial at 666), an iron firebox door under it with the embers glowing
# through its grille.
static func _smoker(k: Dictionary, c: Dictionary) -> void:
	var sx0: float = SMOKER[0]
	var fx: float = SMOKER[1]
	var sz0: float = SMOKER[2] + 0.15
	var sz1: float = SMOKER[3] - 0.15
	var mz := (sz0 + sz1) * 0.5
	var iron := K.s(k, "iron")
	var dark := Color(0.08, 0.07, 0.07)
	P.hbox(K.s(k, "paint"), Vector3(sx0 + 0.04, (SMOKE_LO + SMOKE_HI) * 0.5, mz), Vector3(0.02, SMOKE_HI - SMOKE_LO, sz1 - sz0), Color(0.12, 0.08, 0.07))
	var food := K.s(k, "food")
	var steel := K.s(k, "steel")
	for bx: float in [-5.4, -4.95]:
		DK.tube(steel, [Vector3(bx, SMOKE_HI - 0.12, sz0), Vector3(bx, SMOKE_HI - 0.12, sz1)], 0.012, Color(0.3, 0.29, 0.28), 6)
		for i in 3:
			var z := lerpf(sz0 + 0.2, sz1 - 0.2, i / 2.0)
			var low := Vector3(bx, SMOKE_HI - 0.135, z)
			if (i + int(bx < -5.0)) % 2 == 0:
				_links(food, low, 7, 0.22)
			else:
				P.into(food, Transform3D(Basis(Vector3.RIGHT, PI), low + Vector3(0, -0.04, 0)), func(t: SurfaceTool) -> void:
					_ham(t, 0.8))
	# the glass door in its frame
	P.hbox(K.s(k, "glass"), Vector3(fx + 0.025, (SMOKE_LO + SMOKE_HI) * 0.5, mz), Vector3(0.008, SMOKE_HI - SMOKE_LO - 0.02, sz1 - sz0 - 0.02), Color.WHITE)
	for e: Array in [[SMOKE_LO + 0.03, sz1 - sz0 + 0.06, 0.06], [SMOKE_HI - 0.03, sz1 - sz0 + 0.06, 0.06]]:
		P.hbox(iron, Vector3(fx + 0.025, e[0], mz), Vector3(0.04, e[2], e[1]), dark)
	for z: float in [sz0, sz1]:
		P.hbox(iron, Vector3(fx + 0.025, (SMOKE_LO + SMOKE_HI) * 0.5, z), Vector3(0.04, SMOKE_HI - SMOKE_LO, 0.06), dark)
	DK.tube(K.s(k, "brass"), [Vector3(fx + 0.05, 1.3, sz1 - 0.1), Vector3(fx + 0.09, 1.3, sz1 - 0.1), Vector3(fx + 0.09, 1.6, sz1 - 0.1),
			Vector3(fx + 0.05, 1.6, sz1 - 0.1)], 0.012, Color("#b8863a"), 8)
	var dial := Vector3(fx + 0.002, SMOKE_HI + 0.15, mz)
	P.into(K.s(k, "gloss"), Transform3D(Basis(Vector3.BACK, -PI * 0.5), dial), func(t: SurfaceTool) -> void:
		P.lathe(t, [[0.0, 0.0, Color(0.15, 0.14, 0.14)], [0.1, 0.0], [0.1, 0.03], [0.085, 0.035, Color(0.97, 0.95, 0.9)], [0.0, 0.035]], Vector3.ZERO, 20))
	var tb := Basis(Vector3.FORWARD, Vector3.UP, Vector3.RIGHT)   # (reads from the room: along -z, facing +x)
	CS().text(K.s(k, "gloss"), "666", Transform3D(tb, dial + Vector3(0.037, -0.03, 0)), 0.03, 0.12, Color("#a01818"))
	P.hbox(K.s(k, "gloss"), dial + Vector3(0.038, 0.03, 0.02), Vector3(0.002, 0.07, 0.008), Color(0.85, 0.1, 0.08), Basis(Vector3.RIGHT, 0.7))
	# the firebox: an iron door, its grille, the embers behind
	var fy := 0.42
	P.hbox(iron, Vector3(fx + 0.012, fy, mz), Vector3(0.024, 0.46, 0.7), dark)
	P.hbox(K.s(k, "hc_glow"), Vector3(fx + 0.026, fy + 0.03, mz), Vector3(0.002, 0.2, 0.5), Color(0.95, 0.3, 0.08))
	for i in 7:
		P.hbox(iron, Vector3(fx + 0.032, fy + 0.03, mz - 0.24 + i * 0.08), Vector3(0.012, 0.22, 0.022), dark)
	P.hbox(iron, Vector3(fx + 0.032, fy + 0.15, mz), Vector3(0.012, 0.022, 0.52), dark)
	P.hbox(iron, Vector3(fx + 0.032, fy - 0.09, mz), Vector3(0.012, 0.022, 0.52), dark)
	DK.tube(K.s(k, "brass"), [Vector3(fx + 0.03, fy + 0.18, mz + 0.25), Vector3(fx + 0.07, fy + 0.18, mz + 0.25), Vector3(fx + 0.07, fy + 0.18, mz + 0.15)], 0.01, Color("#b8863a"), 6)


# The mincer on its steel bench against the back wall: a red enamel body, a chrome barrel out of its front with the
# plate's holes and a ring nut, a wide hopper tray on top, a big switch.
static func _mincer(k: Dictionary, c: Dictionary) -> void:
	BG.bench(K.s(k, "steel"), Vector3((BENCH_M[0] + BENCH_M[1]) * 0.5, FLOOR, -WALL_Z + 0.33), Vector3(BENCH_M[1] - BENCH_M[0], 0.9, 0.66))
	var o := Vector3(-2.15, FLOOR + 0.9, -4.8)
	var red: Color = c["shade"]
	var gloss := K.s(k, "gloss")
	var chrome := K.s(k, "chrome")
	var cc := Color(0.86, 0.87, 0.89)
	P.sb(gloss, o + Vector3(0, 0.16, 0), Vector3(0.36, 0.32, 0.34), 0.05, red)
	var fz := Basis(Vector3.RIGHT, PI * 0.5)
	P.into(chrome, Transform3D(fz, o + Vector3(0, 0.36, 0.0)), func(t: SurfaceTool) -> void:
		P.lathe(t, [[0.0, 0.0, cc], [0.07, 0.0], [0.07, 0.3], [0.085, 0.31], [0.085, 0.36], [0.06, 0.37, Color(0.3, 0.3, 0.32)], [0.0, 0.37]], Vector3.ZERO, 16))
	P.lathe(chrome, [[0.0, 0.0, cc], [0.05, 0.0], [0.07, 0.06], [0.26, 0.1], [0.28, 0.14], [0.26, 0.14], [0.06, 0.08], [0.0, 0.08]], o + Vector3(0, 0.42, 0.12), 20)
	P.hbox(K.s(k, "iron"), o + Vector3(0.19, 0.2, 0.0), Vector3(0.02, 0.08, 0.05), Color(0.1, 0.1, 0.1))
	P.hbox(gloss, o + Vector3(0.205, 0.22, 0.0), Vector3(0.02, 0.03, 0.03), Color(0.9, 0.85, 0.1))


# The band saw: a steel cabinet, its table, the column with the upper wheel's housing in red enamel, the blade running
# down through the table behind a guard, blood on the table.
static func _saw(k: Dictionary, c: Dictionary) -> void:
	var o := SAW
	var steel := K.s(k, "steel")
	var gloss := K.s(k, "gloss")
	var red: Color = c["shade"]
	P.sb(steel, o + Vector3(0, 0.46, 0), Vector3(0.8, 0.92, 0.7), 0.02, Color(0.75, 0.76, 0.78))
	P.hbox(steel, o + Vector3(0, 0.94, -0.02), Vector3(0.64, 0.04, 0.64), Color(0.82, 0.83, 0.85))
	P.sb(gloss, o + Vector3(0, 1.45, -0.22), Vector3(0.4, 1.0, 0.24), 0.08, red)
	P.hbox(steel, o + Vector3(0, 1.32, 0.0), Vector3(0.012, 0.76, 0.03), Color(0.9, 0.9, 0.92))
	P.hbox(gloss, o + Vector3(0, 1.62, -0.03), Vector3(0.08, 0.4, 0.08), red.darkened(0.15))
	P.hbox(K.s(k, "iron"), o + Vector3(0.24, 1.1, -0.09), Vector3(0.12, 0.08, 0.05), Color(0.1, 0.1, 0.1))
	BS().splat(K.s(k, "food"), o + Vector3(0.1, 0.962, 0.05), Vector3.RIGHT, Vector3.BACK, Vector3.UP, 0.08, 71)


# The kitchen kit (the bakery's): the two-door refrigerator, the three-bowl sink against the partition, the hand sink,
# the floor drains.
static func _kitchen(k: Dictionary) -> void:
	BK._place(k, BK.xf_at(Vector3(WALL_X - 0.4, FLOOR, FRIDGE_Z), Vector3.LEFT), ["steel", "iron", "chrome", "led_blue"], func(kk: Dictionary) -> void: BK.fridge(kk, 1.3, 2))
	BK._place(k, BK.xf_at(Vector3(SINK_X, FLOOR, PZ - PT * 0.5 - 0.035 - 0.33), Vector3.FORWARD), ["polished"], func(kk: Dictionary) -> void: BK.sink(kk, 1.8))
	BK._place(k, BK.xf_at(Vector3(WALL_X + 0.015, FLOOR, HAND_Z), Vector3.LEFT), ["polished"], func(kk: Dictionary) -> void: BK.hand_sink(kk))
	for d: Vector3 in DRAINS:
		BK._place(k, Transform3D(Basis(), d + Vector3(0, 0.004, 0)), ["steel", "iron"], func(kk: Dictionary) -> void: BK.drain(kk))


# A butcher block: a thick end-grain top (a row of blocks glued up, the colours alternating), four square legs, a
# shelf under it; the first has a cleaver sunk in it. Blood on top.
static func _block(k: Dictionary, at: Vector3, i: int) -> void:
	var wood := K.s(k, "wood")
	var top := BLOCK_TOP
	var ty := top - 0.16
	for j in 6:
		var x := -0.65 + (j + 0.5) * 1.3 / 6.0
		P.hbox(wood, at + Vector3(x, (ty + top) * 0.5 - at.y, 0), Vector3(1.3 / 6.0 - 0.002, top - ty, 0.8), Color("#c09060") if j % 2 == 0 else Color("#a87848"))
	P.hbox(wood, at + Vector3(0, (ty + top) * 0.5 - at.y, 0), Vector3(1.29, top - ty - 0.006, 0.79), Color("#5a3a22"))   # (its core: nothing shows through the glue lines)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			P.hbox(wood, at + Vector3(sx * 0.55, (ty - at.y) * 0.5, sz * 0.3), Vector3(0.12, ty - at.y, 0.12), Color("#5a3a22"))
	P.hbox(wood, at + Vector3(0, 0.2, 0), Vector3(1.0, 0.03, 0.5), Color("#6a4628"))
	var food := K.s(k, "food")
	BS().splat(food, at + Vector3(0.25 - 0.4 * i, top - at.y + 0.003, 0.1), Vector3.RIGHT, Vector3.BACK, Vector3.UP, 0.13, 81 + i)
	BS().splat(food, at + Vector3(-0.35 + 0.6 * i, top - at.y + 0.003, -0.18), Vector3.RIGHT, Vector3.BACK, Vector3.UP, 0.07, 91 + i)
	for j in 3:   # (it ran down the block's front)
		BS().drip(food, at + Vector3(0.1 - 0.4 * i + j * 0.09, top - at.y - 0.01, 0.403), Vector3.RIGHT, Vector3.BACK, 0.05 + 0.035 * j, 0.012)   # (on the top's face, not below it)
	if i != 0:
		return
	# the cleaver sunk in it
	var tilt := Basis(Vector3.BACK, 0.15)
	var xf := Transform3D(tilt, at + Vector3(-0.1, top - at.y - 0.05, 0.0))
	HC().plate(K.s(k, "steel"), [Vector2(-0.2, 0.0), Vector2(0.18, 0.0), Vector2(0.2, 0.02), Vector2(0.2, 0.2), Vector2(-0.18, 0.2), Vector2(-0.2, 0.17)],
			xf, 0.012, Color(0.82, 0.83, 0.85))
	var h0 := xf * Vector3(0.2, 0.17, 0.0)
	var right := tilt * Vector3.RIGHT
	P.tube(wood, [h0, h0 + right * 0.2], 0.02, Color("#3a2216"), 10)
	for sg: float in [1.0, -1.0]:
		BS().splat(food, xf * Vector3(-0.05, 0.08, sg * 0.0065), right, tilt * Vector3.UP, Vector3.BACK * sg, 0.05, 101 + int(sg))


# The meat rail across the cutting room: a steel tube on hangers from the ceiling, empty S-hooks along it.
static func _rail(k: Dictionary) -> void:
	var steel := K.s(k, "steel")
	var sc := Color(0.72, 0.73, 0.75)
	var x0: float = RAIL[0]
	var x1: float = RAIL[1]
	var z: float = RAIL[2]
	var y: float = RAIL[3]
	P.tube(steel, [Vector3(x0, y, z), Vector3(x1, y, z)], 0.025, sc, 10)
	for x: float in [x0 + 0.2, (x0 + x1) * 0.5, x1 - 0.2]:
		P.tube(steel, [Vector3(x, y + 0.02, z), Vector3(x, CEIL - 0.005, z)], 0.015, sc, 8)
		P.hbox(steel, Vector3(x, CEIL - 0.008, z), Vector3(0.12, 0.012, 0.12), sc)
	var n := int((x1 - x0) / 0.5)
	for i in n:
		var x := x0 + 0.25 + i * (x1 - x0 - 0.5) / maxf(n - 1, 1)
		_s_hook(steel, Vector3(x, y - 0.025, z))


# A pendant lamp: a deep enamel shade in the look's red (black inside), a bulb glowing under it, the cord to a rose.
static func _lamp(k: Dictionary, l: Vector3, c: Dictionary) -> void:
	var at := Vector3(l.x, LAMP_Y, l.z)
	var shade: Color = c["shade"]
	# (both profiles run from the bottom up, inside to outside: the lathe faces then point out)
	P.lathe(K.s(k, "gloss"), [[0.0, 0.2, Color(0.1, 0.09, 0.09)], [0.04, 0.2], [0.15, 0.07], [0.19, 0.0, shade], [0.2, 0.0], [0.16, 0.08],
			[0.05, 0.22], [0.04, 0.26], [0.0, 0.26]], at, 14)
	P.lathe(K.s(k, "hc_glow"), [[0.0, 0.07, Color(1.0, 0.8, 0.6)], [0.03, 0.08], [0.05, 0.12], [0.04, 0.18], [0.0, 0.2]], at, 10)
	DK.tube(K.s(k, "iron"), [at + Vector3(0, 0.26, 0), Vector3(l.x, CEIL - 0.02, l.z)], 0.006, Color(0.1, 0.09, 0.09), 6)
	P.lathe(K.s(k, "iron"), [[0.0, CEIL - 0.026, Color(0.1, 0.09, 0.09)], [0.05, CEIL - 0.026], [0.06, CEIL - 0.004], [0.0, CEIL - 0.004]], Vector3(l.x, 0, l.z), 12)


# The blood: splashes on the floors (a trail of drops to a drain), the walls by the saw and the smokehouse, under the
# hatch, on the case and the counter; handprints on the partition and the right wall. Cartoon red, wet.
static func _blood(k: Dictionary) -> void:
	var st := K.s(k, "food")
	var B = BS()
	var fy := FLOOR + 0.004
	var i := 0
	for f: Array in [[-3.6, 0.0, 0.2], [-0.9, -0.15, 0.14], [1.2, 1.9, 0.1], [-2.3, 0.25, 0.1], [-2.7, -2.0, 0.24], [-1.3, -3.6, 0.18],
			[0.5, -2.1, 0.16], [2.0, -3.7, 0.2], [3.2, -4.2, 0.15], [4.6, -1.6, 0.09]]:
		B.splat(st, Vector3(f[0], fy, f[1]), Vector3.RIGHT, Vector3.FORWARD, Vector3.UP, f[2], 200 + i)
		i += 1
	# a trail of drops from the block to the drain
	var rng := RandomNumberGenerator.new()
	rng.seed = 666
	var a := Vector3(-1.5, fy, -2.4)
	var b := Vector3(DRAINS[0].x, fy, DRAINS[0].z)
	for j in 9:
		var p := a.lerp(b, (j + 0.5) / 9.0) + Vector3(rng.randf_range(-0.05, 0.05), 0, rng.randf_range(-0.05, 0.05))
		B._dot(st, p, Vector3.RIGHT, Vector3.FORWARD, Vector3.UP, rng.randf_range(0.018, 0.04), B.BLOOD)
	# walls: by the saw (back wall), beside the smokehouse (left wall), under the hatch (both sides)
	var bz := -WALL_Z - 0.019   # (the tiles' face)
	B.splat(st, Vector3(3.95, 1.25, bz), Vector3.RIGHT, Vector3.UP, Vector3.BACK, 0.17, 301)
	for j in 4:
		B.drip(st, Vector3(3.82 + j * 0.09, 1.16, bz + 0.0005), Vector3.RIGHT, Vector3.BACK, 0.18 + 0.11 * (j % 3), 0.014)
	var lx := -WALL_X + 0.019
	B.splat(st, Vector3(lx, 1.05, -3.2), Vector3.BACK, Vector3.UP, Vector3.RIGHT, 0.13, 302)
	for j in 2:
		B.drip(st, Vector3(lx + 0.0005, 0.98, -3.25 + j * 0.1), Vector3.BACK, Vector3.RIGHT, 0.22 + 0.1 * j, 0.013)
	var front := PZ + PT * 0.5 + 0.021
	var back := PZ - PT * 0.5 - 0.021
	for j in 3:
		B.drip(st, Vector3(float(HATCH[0]) - 0.4 + j * 0.35, float(HATCH[2]) - 0.06, front), Vector3.RIGHT, Vector3.BACK, 0.15 + 0.1 * j, 0.014)
	B.handprint(st, Vector3(2.35, 1.2, back), Vector3.LEFT, Vector3.UP, Vector3.FORWARD, 1.0, 11)
	B.handprint(st, Vector3(WALL_X - 0.019, 1.15, 1.55), Vector3.BACK, Vector3.UP, Vector3.LEFT, 1.0, 12)
	B.handprint(st, Vector3(-4.2, 1.25, back), Vector3.LEFT, Vector3.UP, Vector3.FORWARD, 0.9, 13)
	# the case's and the counter's fronts, the hatch's ledge
	B.splat(st, Vector3(-2.0, 0.38, float(CASE[3]) + 0.004), Vector3.RIGHT, Vector3.UP, Vector3.BACK, 0.09, 303)
	B.handprint(st, Vector3(0.75, 0.62, float(CTR[3]) + 0.017), Vector3.RIGHT, Vector3.UP, Vector3.BACK, 0.9, 14)
	B.splat(st, Vector3(float(HATCH[0]) + 0.3, float(HATCH[2]) + LEDGE + 0.003, PZ + 0.05), Vector3.RIGHT, Vector3.FORWARD, Vector3.UP, 0.08, 304)
