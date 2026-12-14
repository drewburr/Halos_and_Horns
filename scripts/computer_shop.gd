# The computer shop (hollow_buildings.gd kind "computer_shop"; Ted, Dec 13: a tribute to a friend of his who is in IT,
# very good at video games, a gloater while he plays and the kindest, most helpful man when he isn't, and who works
# on testing models safely in a sandbox). An ORIGINAL shop: a nod through theme and props only, no real brand, game,
# logo or person. A current-day PC repair and LAN gaming shop, 10 x 8 m, flat-roofed behind a parapet, with the
# heaven and hell themes built in ("both, the shop first, but give it heaven and hell themes built-in"):
#   look 0  heavenly: white render, gold and sky blue, marble floor; "Cloud Nine Computing"; the server wall is "the
#           cloud" (a cloud billowing on top, a halo over it), a sky screen behind the counter, halo pendant lamps,
#           wings and a halo round the name board, cloud puffs on the parapet;
#   look 1  hellish: black brick, ember red, iron, a black and red chequered floor; "Firewall & Brimstone"; behind the
#           counter a brick firewall literally aflame (slow, gentle flames in an iron trough), horns on the server
#           wall, the parapet and the pod dividers, flames along the name board;
#   looks 2 and 3  plain: grey render and polished concrete ("Reboot & Respawn"), or warm brick and lino ("Sandbox
#           Systems"); a status board behind the counter.
# Every look: a pair of glazed doors (DoorKit) propped open outward, a big fixed shop window, a casement thrown wide
# on the left (an escape: open_windows), and inside (computer_shop_inside.gd draws the fine work): three gaming pods
# along the left wall (wall-arm screens drawn by a shader, slow calm content), the server wall in the back-left
# corner (racks built in behind glass: fixtures, the floor in front left for the server-rack prop), the counter
# across the back, the repair bench and pegboard on the right, the trophy shelf ("Hall of Gloat" in hell; bare: the
# trophies are props), "the sandbox": a glass case on a pedestal by the window holding a tiny sandbox with a rubber
# duck, and posters in the shop's own style with its own jokes. Shelves, desks and counters stay bare (Ted's Market
# rule: maps place the possessable props). Bld materials: only other kinds' (MusicStore 300+, HouseKit 400+, the
# HollowBuildings set); its own shaders are dressing materials (material(): "cs_screen", "cs_led", "cs_flame").
# Screens, LEDs and flames are unshaded and stay under the glow threshold; nothing pulses faster than ~0.35 Hz.
extends RefCounted

const K = preload("res://scripts/house_kit.gd")
const MS = preload("res://scripts/music_store.gd")
const P = preload("res://scripts/kitchen_parts.gd")
const CP = preload("res://scripts/classic_props.gd")
const DK = preload("res://scripts/door_kit.gd")
const IN = preload("res://scripts/computer_shop_inside.gd")

const W := 10.0
const D := 8.0
const H := 3.9          # the walls' height to the roof slab (the parapet stands on above it)
const PARAPET := 0.75
const T := 0.25
const FLOOR := 0.15
const CEIL := 3.7       # the ceiling's underside
# [side, u, width, sill, head, 0 shut / 1 thrown wide open] (house_kit's window list)
const DISPLAY := ["front", -1.9, 4.6, 0.6, 2.6, 0]   # the shop window: one big fixed pane
const SIDE_WIN := ["left", -1.95, 1.2, 1.0, 2.4, 1]   # a casement thrown wide (a way out)
const DOOR := [2.6, 1.8, 2.6]                          # u, width, head
const SIGN := [-3.55, 3.55, 2.86, 3.6]                 # the name board: x from, to, y from, to
const NAMES := ["Cloud Nine Computing", "Firewall & Brimstone", "Reboot & Respawn", "Sandbox Systems"]
const SLOGANS := ["REPAIRS  /  UPGRADES  /  HEAVENLY LAN", "REPAIRS  /  UPGRADES  /  INFERNAL LAN",
		"REPAIRS  /  UPGRADES  /  LAN GAMING", "REPAIRS  /  UPGRADES  /  LAN GAMING"]


# The look's colours and materials. HB: hollow_buildings.gd (passed in: it preloads this script).
static func pal(look: int, HB) -> Dictionary:
	match look:
		0:
			return {"wall_m": MS.PLASTERW, "wall": Color("#f3efe7"), "trim": Color("#f8f5ee"), "base_m": HB.STONE, "base": Color("#dcd6ca"),
				"in_m": HB.PLASTER, "inner": Color("#f2f6fa"), "skirt": Color("#c9a24a"), "ceil": Color("#d3e5f4"),
				"floor_m": HB.MARBLE, "floor": Color("#efebe4"), "fix": Color("#f7f4ee"), "edge": Color("#c9a24a"), "accent": Color("#8fc3ea"),
				"top_m": HB.MARBLE, "top": Color("#f3f0ea"), "board": Color("#fbf8f1"), "ink": Color("#a57d28"), "border": Color("#8fc3ea"),
				"door": Color("#f4f1ea"), "frame": Color("#c9a24a"), "metal": DK.BRASS, "roof": Color("#c9cdd2"), "step": Color("#d8d4cc")}
		1:
			return {"wall_m": MS.BRICK_CLEAN, "wall": Color("#3b2623"), "trim": Color("#2a2523"), "base_m": HB.STONE, "base": Color("#2e2a28"),
				"in_m": HB.PLASTER, "inner": Color("#2f2826"), "skirt": Color("#8e2416"), "ceil": Color("#1f1b1a"),
				"floor_m": K.TILE, "floor": Color("#6a2118", 0.72), "fix": Color("#262220"), "edge": Color("#b8321f"), "accent": Color("#b8321f"),
				"top_m": HB.STONE, "top": Color("#2a2624"), "board": Color("#1d1a19"), "ink": Color("#d8431f"), "border": Color("#5a514c"),
				"door": Color("#2b2624"), "frame": Color("#3a3431"), "metal": DK.IRON, "roof": Color("#4a4644"), "step": Color("#4a4441")}
		2:
			return {"wall_m": MS.PLASTERW, "wall": Color("#c7ccd2"), "trim": Color("#3d4a5a"), "base_m": HB.STONE, "base": Color("#8f9399"),
				"in_m": HB.PLASTER, "inner": Color("#eceeef"), "skirt": Color("#3d4a5a"), "ceil": Color("#f2f2f0"),
				"floor_m": K.TILE, "floor": Color("#9ba1a8", 0.82), "fix": Color("#f1f2f3"), "edge": Color("#2f7fc1"), "accent": Color("#2f7fc1"),
				"top_m": HB.TIMBER, "top": Color("#b48a5e"), "board": Color("#1f3044"), "ink": Color("#f2f4f6"), "border": Color("#2f7fc1"),
				"door": Color("#3d4a5a"), "frame": Color("#3d4a5a"), "metal": Color(0.75, 0.76, 0.78), "roof": Color("#9a9ea3"), "step": Color("#a9a49a")}
	return {"wall_m": MS.BRICKW, "wall": Color("#9b5a44"), "trim": Color("#ece6d8"), "base_m": HB.STONE, "base": Color("#77706a"),
		"in_m": HB.PLASTER, "inner": Color("#f1ede4"), "skirt": Color("#2f5a46"), "ceil": Color("#f3efe6"),
		"floor_m": K.LINO, "floor": Color("#c9b48a"), "fix": Color("#efe8da"), "edge": Color("#e07a2f"), "accent": Color("#e07a2f"),
		"top_m": HB.TIMBER, "top": Color("#a87b4f"), "board": Color("#efe8da"), "ink": Color("#2f5a46"), "border": Color("#e07a2f"),
		"door": Color("#2f5a46"), "frame": Color("#ece6d8"), "metal": DK.BRASS, "roof": Color("#8f8a84"), "step": Color("#a9a49a")}


static func ops(HB) -> Dictionary:
	return {
		"front": [HB._op(DISPLAY[1], DISPLAY[2], DISPLAY[3], DISPLAY[4]), HB._op(DOOR[0], DOOR[1], FLOOR, DOOR[2], "door")],
		"left": [HB._op(SIDE_WIN[1], SIDE_WIN[2], SIDE_WIN[3], SIDE_WIN[4])],
		"right": [],
		"back": [],
	}


# The front doors (DoorKit, the same spec in build() and dress()): a pair of glazed shop doors with push bars, opening
# out and propped right back against the front (clear of the shop window's sill and the footing).
static func front_door(look: int) -> Dictionary:
	var HB = load("res://scripts/hollow_buildings.gd")
	var c := pal(look, HB)
	var sp := DK.on_wall("front", W, D, DOOR[0], FLOOR, T)
	sp.merge({"side": "front", "u": DOOR[0], "w": DOOR[1], "h": float(DOOR[2]) - FLOOR, "z_in": -T * 0.5 - 0.026,
		"style": "glazed", "leaves": 2, "swing": 1.0, "open": -1.0, "exterior": true, "bars": Vector2i(1, 1), "hardware": "push",
		"col": c["door"], "frame_col": c["frame"], "casing_col": c["trim"], "metal": c["metal"], "casing_in": [0.085, 0.04],
		"casing_out": [0.085, 0.03], "clear": [0.06, 0.06]}, true)
	return DK.make(sp)


static func build(b, look: int, HB) -> void:
	look = clampi(look, 0, 3)
	var c := pal(look, HB)
	var hw := W * 0.5
	var hd := D * 0.5
	var op := ops(HB)
	var dd := front_door(look)
	var trim: Color = c["trim"]
	# the walls, up through the parapet; a footing band; a coping on top
	b.shell(c["wall_m"], W, D, 0.0, H + PARAPET, K.holes(op), c["wall"], trim, null, true, T, true, MS.PAINT)
	b.shell(c["base_m"], W + 0.08, D + 0.08, 0.0, 0.45, K.bands(op, 0.0, [dd], 1, DK, 0), c["base"], trim, null, false, 0.24, false)
	b.shell(MS.PAINT, W + 0.1, D + 0.1, H + PARAPET, H + PARAPET + 0.08, {}, trim, trim, null, false, T + 0.1, false)
	# a string course where the roof is, outside
	b.shell(MS.PAINT, W + 0.06, D + 0.06, H - 0.02, H + 0.1, {}, Color(trim).darkened(0.08), trim, null, false, 0.22, false)
	K.shut_window(b, W, D, DISPLAY)
	K.window_collide(b, W, D, SIDE_WIN)
	DK.collide(b, dd)
	# the roof slab inside the parapet, the ceiling under it
	b.ab(MS.SCREED, Vector3(-hw + T, H, -hd + T), Vector3(hw - T, H + 0.12, hd - T), c["roof"])
	b.ab(MS.PAINT_CLEAN, Vector3(-hw + T, CEIL, -hd + T), Vector3(hw - T, H, hd - T), c["ceil"])
	# the floor and the doorstep
	b.ab(c["floor_m"], Vector3(-hw + T, 0.0, -hd + T), Vector3(hw - T, FLOOR, hd - T), c["floor"])
	HB._step(b, DOOR[0], hd, 2.4, c["step"])
	# the name board on the front, over the window and the door: a moulded surround, the board in it (the words and
	# the look's ornaments are dress()'s)
	b.ab(MS.PAINT, Vector3(SIGN[0] - 0.12, SIGN[2] - 0.08, hd), Vector3(SIGN[1] + 0.12, SIGN[3] + 0.08, hd + 0.07), c["border"], false)
	b.ab(MS.PAINT_CLEAN, Vector3(SIGN[0], SIGN[2], hd + 0.05), Vector3(SIGN[1], SIGN[3], hd + 0.11), c["board"], false)
	b.solid(Vector3(SIGN[0] - 0.12, SIGN[2] - 0.08, hd), Vector3(SIGN[1] + 0.12, SIGN[3] + 0.08, hd + 0.11))
	_inside_shell(b, HB, look, op, dd)
	IN.build(b, look, HB)


# Linings: plaster (or the look's colour) on every wall, a skirting, a cornice band under the ceiling; each runs 2 mm
# into the door's casing (house_kit.bands).
static func _inside_shell(b, HB, look: int, op: Dictionary, dd: Dictionary) -> void:
	var c := pal(look, HB)
	var dk := [dd]
	b.shell(c["in_m"], W - T * 2.0 + 0.012, D - T * 2.0 + 0.012, FLOOR + 0.01, CEIL - 0.004, K.bands(op, 0.06, dk, -1, DK, 2), c["inner"], c["trim"], null, false, 0.012, false)
	b.shell(MS.PAINT, W - T * 2.0 + 0.05, D - T * 2.0 + 0.05, FLOOR - 0.01, FLOOR + 0.12, K.bands(op, 0.14, dk, -1, DK, 3), c["skirt"], c["skirt"], null, false, 0.065, false)
	b.shell(MS.PAINT, W - T * 2.0 + 0.04, D - T * 2.0 + 0.04, CEIL - 0.12, CEIL - 0.01, {}, c["skirt"], c["skirt"], null, false, 0.045, false)


# ---------------------------------------------------------------- the dressing

static var _cache := {}


static func dress(root: Node3D, look: int) -> void:
	look = clampi(look, 0, 3)
	if not _cache.has(look):
		var HB = load("res://scripts/hollow_buildings.gd")
		var c := pal(look, HB)
		var k := {}
		DK.draw(k, front_door(look))
		K.window(k, W, D, SIDE_WIN, c["trim"], Vector2i(2, 3))
		_shop_window(k, c)
		_sign(k, look, c)
		match look:
			0: _outside_heaven(k)
			1: _outside_hell(k)
			_: _outside_plain(k, c)
		IN.dress(k, look, c)
		_cache[look] = commit(k)
	var mi := MeshInstance3D.new()
	mi.name = "Dressing"
	mi.mesh = _cache[look]
	mi.set_meta("no_collide", true)
	root.add_child(mi)
	var warm: Color = [Color(1.0, 0.96, 0.88), Color(1.0, 0.62, 0.42), Color(0.95, 0.97, 1.0), Color(1.0, 0.92, 0.8)][look]
	K.light(root, Vector3(-2.0, 3.25, 0.9), warm, 0.7, 6.0)
	K.light(root, Vector3(2.0, 3.25, 0.6), warm, 0.65, 6.0)
	K.light(root, Vector3(-0.2, 3.25, -2.5), warm, 0.6, 5.5)
	if look == 1:   # (the firewall's glow on the counter and the staff behind it: steady)
		K.light(root, Vector3(-0.2, 1.9, -3.0), Color(1.0, 0.45, 0.18), 0.55, 3.5)


# Buckets into one mesh: the house kit's materials, and this shop's own (screens, LEDs, flames, the sand).
static func commit(k: Dictionary) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var names: Array = k.keys()
	names.sort()
	for m: String in names:
		var st: SurfaceTool = k[m]
		if m == "cs_screen" or m == "cs_flame":
			st.commit(mesh)   # (normals and UVs set as drawn)
		else:
			st.index()
			st.generate_normals()
			st.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, material(m))
	return mesh


# A shop window: one big pane between steel mullion and transom, in the shell's own frame.
static func _shop_window(k: Dictionary, c: Dictionary) -> void:
	var hd := D * 0.5
	var x0: float = DISPLAY[1] - DISPLAY[2] * 0.5 + 0.014
	var x1: float = DISPLAY[1] + DISPLAY[2] * 0.5 - 0.014
	var y0: float = DISPLAY[3] + 0.014
	var y1: float = DISPLAY[4] - 0.014
	var z := hd - 0.07
	var frame: Color = c["frame"]
	var steel := K.s(k, "steel")
	# the frame inside the shell's opening: sill, head and jambs, then the transom and the mullion
	P.hbox(steel, Vector3((x0 + x1) * 0.5, y0 + 0.03, z), Vector3(x1 - x0, 0.06, 0.09), frame)
	P.hbox(steel, Vector3((x0 + x1) * 0.5, y1 - 0.03, z), Vector3(x1 - x0, 0.06, 0.088), frame)
	for x: float in [x0 + 0.03, x1 - 0.03]:
		P.hbox(steel, Vector3(x, (y0 + y1) * 0.5, z), Vector3(0.06, y1 - y0 - 0.12, 0.086), frame)
	P.hbox(steel, Vector3((x0 + x1) * 0.5, 2.2, z), Vector3(x1 - x0 - 0.12, 0.05, 0.07), frame)
	P.hbox(steel, Vector3(DISPLAY[1], (y0 + 0.06 + 2.175) * 0.5, z), Vector3(0.05, 2.175 - y0 - 0.06, 0.07), frame)
	P.hbox(K.s(k, "glass"), Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, z), Vector3(x1 - x0 - 0.1, y1 - y0 - 0.1, 0.01), Color.WHITE)


# The name board's words and the slogan under them (flat lettering a hair off the board's face).
static func _sign(k: Dictionary, look: int, c: Dictionary) -> void:
	var TF = load("res://scripts/town_fronts.gd")
	var hd := D * 0.5
	var z := hd + 0.119   # (the board is a looks-only box: it grows 4 mm)
	var st := K.s(k, "gloss")
	var mid: float = (SIGN[0] + SIGN[1]) * 0.5
	TF._text_flat(st, NAMES[look], Vector3(mid, 3.14, z), 0.32, SIGN[1] - SIGN[0] - 0.4, c["ink"])
	TF._text_flat(st, SLOGANS[look], Vector3(mid, 2.95, z), 0.1, SIGN[1] - SIGN[0] - 1.2, Color(c["ink"]).lerp(c["board"], 0.25))


# Heaven: white wings either side of the board, a gilt halo over it, cloud puffs on the parapet's corners.
static func _outside_heaven(k: Dictionary) -> void:
	var HS = load("res://scripts/house_shop.gd")
	var hd := D * 0.5
	var wing := Color(0.97, 0.96, 0.93)
	for sx: float in [-1.0, 1.0]:
		var at := Vector3(sx * (SIGN[1] + 0.17), 3.05, hd + 0.002)   # (laid on the wall, one-sided)
		HS._wing(load("res://scripts/demon_den.gd")._st(k, "wings"), at, sx, 1.15, Vector3.RIGHT, Vector3.UP, Vector3.BACK, wing, true, false)
	torus(K.s(k, "gilt"), Transform3D(Basis(Vector3.RIGHT, deg_to_rad(70.0)), Vector3(0.0, 3.9, hd + 0.3)), 0.36, 0.028, Color("#d8b65e"), 28, 8)
	var puffs := K.s(k, "paint")
	var top := H + PARAPET + 0.08
	for sx: float in [-1.0, 1.0]:
		for p: Array in [[Vector3(4.62, top - 0.06, hd - 0.12), Vector3(0.36, 0.26, 0.3)], [Vector3(4.2, top - 0.08, hd - 0.1), Vector3(0.3, 0.2, 0.26)],
				[Vector3(4.7, top - 0.08, hd - 0.55), Vector3(0.28, 0.2, 0.3)]]:
			var at: Vector3 = p[0]
			P.blob(puffs, Vector3(at.x * sx, at.y, at.z), p[1], Color(0.98, 0.98, 0.97), 0.05, at.x * sx, Color(1, 1, 1), 6)


# Hell: horns rising from the parapet's front corners, iron spikes along the front coping, flames along the board.
static func _outside_hell(k: Dictionary) -> void:
	var hd := D * 0.5
	var top := H + PARAPET + 0.08
	var bone := Color("#d9cdb5")
	for sx: float in [-1.0, 1.0]:
		horn(K.s(k, "gloss"), Vector3(sx * 4.72, top - 0.12, hd - 0.18), Vector3(sx * 0.35, 1.0, 0.15), Vector3(-sx, 0.2, 0.0), 1.15, 0.17, bone, Color("#2a1a16"))
	for i in 15:
		var x := lerpf(-4.3, 4.3, i / 14.0)
		P.lathe(K.s(k, "iron"), [[0.0, 0.0, Color(0.16, 0.14, 0.13)], [0.045, 0.0], [0.04, 0.02], [0.0, 0.3]], Vector3(x, top - 0.004, hd - 0.12), 6)
	flames(k, Vector3(SIGN[0] + 0.2, SIGN[3] + 0.075, hd + 0.03), Vector3(SIGN[1] - 0.2, SIGN[3] + 0.075, hd + 0.03), 0.45, 2, 3.0)
	# an ember line under the board
	P.hbox(K.s(k, "cs_led"), Vector3(0.0, SIGN[2] - 0.095, hd + 0.04), Vector3(SIGN[1] - SIGN[0], 0.02, 0.02), Color(0.92, 0.32, 0.1, 1.0))


# Plain: a round blade sign over the door with a power symbol on both faces.
static func _outside_plain(k: Dictionary, c: Dictionary) -> void:
	var hd := D * 0.5
	var at := Vector3(4.0, 3.05, hd + 0.42)
	var iron := K.s(k, "iron")
	P.hbox(iron, Vector3(4.0, 3.32, hd + 0.03), Vector3(0.14, 0.2, 0.06), Color(0.2, 0.21, 0.22))
	DK.tube(iron, [Vector3(4.0, 3.32, hd + 0.06), Vector3(4.0, 3.32, hd + 0.62)], 0.014, Color(0.2, 0.21, 0.22), 6)
	for z: float in [hd + 0.3, hd + 0.56]:
		DK.tube(iron, [Vector3(4.0, 3.32, z), Vector3(4.0, 3.32 - 0.07, z)], 0.006, Color(0.2, 0.21, 0.22), 6)
	var xf := Transform3D(Basis(Vector3.BACK, -PI * 0.5), at)   # (the lathe's up turned to +x: the disc faces +-x)
	P.into(K.s(k, "gloss"), xf, func(t: SurfaceTool) -> void:
		P.lathe(t, [[0.0, -0.03, c["board"]], [0.24, -0.03], [0.25, -0.02, c["border"]], [0.25, 0.02], [0.24, 0.03, c["board"]], [0.0, 0.03]], Vector3.ZERO, 32), true)
	for sd: float in [-1.0, 1.0]:
		var face := Transform3D(Basis(Vector3.UP, PI * 0.5 * sd), at + Vector3(sd * 0.0315, 0, 0))
		power_icon(K.s(k, "cs_led"), face, 0.13, Color(c["ink"], 1.0))


# ---------------------------------------------------------------- shared drawing

# A torus: its axis xf.basis.y, through xf.origin (r the ring, rt the tube).
static func torus(st: SurfaceTool, xf: Transform3D, r: float, rt: float, col: Color, seg := 24, sides := 6) -> void:
	P.grp(st)
	for i in seg:
		for j in sides:
			var pt := func(a: int, b2: int) -> Vector3:
				var u := TAU * a / seg
				var v := TAU * b2 / sides
				return xf * Vector3(cos(u) * (r + rt * cos(v)), rt * sin(v), sin(u) * (r + rt * cos(v)))
			var cen := xf * Vector3(cos(TAU * (i + 0.5) / seg) * r, 0.0, sin(TAU * (i + 0.5) / seg) * r)
			var a: Vector3 = pt.call(i, j)
			var bb: Vector3 = pt.call(i + 1, j)
			var cc: Vector3 = pt.call(i + 1, j + 1)
			var dd: Vector3 = pt.call(i, j + 1)
			CP._quad(st, a, bb, cc, dd, col, (a + cc) * 0.5 - cen)
	P.grp0(st)


# A horn from `base` along a bending path (up `dir`, curling toward `curl`), closed at both ends: ridged bone toward
# the tip, dark at the root.
static func horn(st: SurfaceTool, base: Vector3, dir: Vector3, curl: Vector3, ln: float, r: float, tip: Color, root: Color) -> void:
	var pts := [base - dir.normalized() * 0.01]
	var radii := [0.0]
	var p := base
	var d := dir.normalized()
	var n := 9
	for i in n + 1:
		var f := float(i) / n
		pts.append(p)
		radii.append(maxf(r * (1.0 - f) + 0.004, 0.004) if i < n else 0.0)
		p += d * (ln / n)
		d = (d + curl.normalized() * 0.16).normalized()
	# rings carried along the path (one frame turned bit by bit, so the joints meet), closed at both ends
	var sides := 10
	var rings := []
	var side := Vector3.RIGHT
	for i in pts.size():
		var t: Vector3 = ((pts[mini(i + 1, pts.size() - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
		side = side - t * side.dot(t)
		if side.length() < 0.01:
			side = t.cross(Vector3.FORWARD)
		side = side.normalized()
		var up := t.cross(side)
		var ring := []
		for j in sides:
			var a := TAU * j / sides
			ring.append((pts[i] as Vector3) + (side * cos(a) + up * sin(a)) * float(radii[i]))
		rings.append(ring)
	P.grp(st)
	for i in pts.size() - 1:
		var col := root.lerp(tip, smoothstep(0.1, 0.6, float(i) / (pts.size() - 1)))
		var mid: Vector3 = ((pts[i] as Vector3) + (pts[i + 1] as Vector3)) * 0.5
		for j in sides:
			var a: Vector3 = rings[i][j]
			var b2: Vector3 = rings[i + 1][j]
			var c2: Vector3 = rings[i + 1][(j + 1) % sides]
			var d2: Vector3 = rings[i][(j + 1) % sides]
			if float(radii[i]) < 0.0001:
				CP._tri(st, a, b2, c2, col, (b2 + c2) * 0.5 - mid)
			elif float(radii[i + 1]) < 0.0001:
				CP._tri(st, a, b2, d2, col, (a + d2) * 0.5 - mid)
			else:
				CP._quad(st, a, b2, c2, d2, col, (a + c2) * 0.5 - mid)
	P.grp0(st)


# Flames (cs_flame) standing from a to b, `tall` high, `layers` deep a few cm apart; `u_per_m` noise scale along.
static func flames(k: Dictionary, a: Vector3, b2: Vector3, tall: float, layers: int, u_per_m := 3.0) -> void:
	var st := uv_st(k, "cs_flame")
	var along := b2 - a
	var out := along.cross(Vector3.UP).normalized()
	for i in layers:
		var o := out * (float(i) - (layers - 1) * 0.5) * 0.035
		var seg := maxi(1, ceili(along.length() / 0.5))
		for s in seg:
			var p0 := a + along * (float(s) / seg) + o
			var p1 := a + along * (float(s + 1) / seg) + o
			var u0 := along.length() * float(s) / seg * u_per_m + i * 1.7
			var u1 := along.length() * float(s + 1) / seg * u_per_m + i * 1.7
			uv_quad(st, p0, p1, p1 + Vector3.UP * tall, p0 + Vector3.UP * tall, out, Vector2(u0, 0), Vector2(u1, 1), Color(0, float(i) * 0.37 + 0.1, 0, 1))


# A power symbol (a broken ring and a bar) on a face: xf's z is out of it.
static func power_icon(st: SurfaceTool, xf: Transform3D, r: float, col: Color) -> void:
	var n := 20
	for i in n:
		var a0 := deg_to_rad(-50.0 + 280.0 * i / n) - PI * 0.5
		var a1 := deg_to_rad(-50.0 + 280.0 * (i + 1) / n) - PI * 0.5
		var o0 := Vector3(cos(a0), -sin(a0), 0)
		var o1 := Vector3(cos(a1), -sin(a1), 0)
		CP._quad(st, xf * (o0 * r), xf * (o1 * r), xf * (o1 * r * 0.8), xf * (o0 * r * 0.8), col, xf.basis.z)
	CP._quad(st, xf * Vector3(-r * 0.1, r * 0.05, 0), xf * Vector3(r * 0.1, r * 0.05, 0), xf * Vector3(r * 0.1, r * 1.05, 0), xf * Vector3(-r * 0.1, r * 1.05, 0), col, xf.basis.z)


# Flat lettering on any face: xf's origin is the baseline's middle, its z out of the face.
static func text(st: SurfaceTool, txt: String, xf: Transform3D, h: float, fit: float, col: Color, align := 0) -> void:
	var TF = load("res://scripts/town_fronts.gd")
	P.into(st, xf, func(t: SurfaceTool) -> void:
		TF._text_flat(t, txt, Vector3.ZERO, h, fit, col, 0.0, align))


# A bucket whose vertices carry their own UV and normal (screens and flames).
static func uv_st(k: Dictionary, m: String) -> SurfaceTool:
	if not k.has(m):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		k[m] = st
	return k[m]


# A quad a-b-c-d (bottom left, bottom right, top right, top left) facing `n`, UV from uv0 (at a) to uv1 (at c).
static func uv_quad(st: SurfaceTool, a: Vector3, b2: Vector3, c: Vector3, d: Vector3, n: Vector3, uv0: Vector2, uv1: Vector2, col: Color) -> void:
	var corners := [[a, uv0], [b2, Vector2(uv1.x, uv0.y)], [c, uv1], [d, Vector2(uv0.x, uv1.y)]]
	for tri: Array in [[0, 1, 2], [0, 2, 3]]:
		var p0: Vector3 = corners[tri[0]][0]
		var p1: Vector3 = corners[tri[1]][0]
		var p2: Vector3 = corners[tri[2]][0]
		var order: Array = tri if (p1 - p0).cross(p2 - p0).dot(n) < 0.0 else [tri[0], tri[2], tri[1]]
		for j: int in order:
			st.set_color(col)
			st.set_normal(n)
			st.set_uv(corners[j][1])
			st.add_vertex(corners[j][0])


# ---------------------------------------------------------------- materials

# The screens' and LEDs' shader (unshaded, opaque). mode 0: a screen, its scene from COLOR.r * 8 (0 heaven sky,
# 1 hell lava, 2 a desktop, 3 a side-scroller, 4 a space shooter, 5 a top-down arena, 6 a status board, 7 a loader),
# COLOR.g its own phase. mode 1: an LED or glow strip in COLOR.rgb; COLOR.a 1 steady, under 1 a slow breath (a
# 3-7 s period). Colours written as seen, made linear once here; the brightest is 0.86 (0.72 linear), well under the
# glow threshold (0.95), and nothing changes brightness faster than ~0.35 Hz (scenes only drift).
const FX_SHADER := """
shader_type spatial;
render_mode unshaded, cull_back;
uniform int mode = 0;

float hh(vec2 p) {
	uvec2 q = uvec2(ivec2(floor(p)) + 32768);
	uint h = q.x * 1597334677u ^ q.y * 3812015801u;
	h = (h ^ (h >> 16u)) * 2246822519u;
	return float(h ^ (h >> 13u)) / 4294967295.0;
}
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hh(i), hh(i + vec2(1.0, 0.0)), f.x), mix(hh(i + vec2(0.0, 1.0)), hh(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	return vn(p) * 0.55 + vn(p * 2.03 + 17.0) * 0.3 + vn(p * 4.1 + 31.0) * 0.15;
}
float ring(vec2 p, vec2 c, float r, float w) {
	return smoothstep(w, w * 0.35, abs(length(p - c) - r));
}
float boxm(vec2 p, vec2 lo, vec2 hi) {
	vec2 a = smoothstep(lo - 0.004, lo + 0.004, p) * (1.0 - smoothstep(hi - 0.004, hi + 0.004, p));
	return a.x * a.y;
}

vec3 scene(int s, vec2 uv, float seed, float t) {
	vec2 a = vec2(uv.x * 1.7, uv.y);   // (screens are wide: round things in these units)
	vec3 c = vec3(0.0);
	if (s == 0) {
		c = mix(vec3(0.6, 0.79, 0.96), vec3(0.88, 0.94, 1.0), uv.y);
		float n = fbm(uv * vec2(3.0, 2.2) + vec2(t * 0.025 + seed, seed * 0.3));
		c = mix(c, vec3(0.97, 0.97, 0.95), smoothstep(0.5, 0.72, n) * 0.9);
		c = mix(c, vec3(0.96, 0.8, 0.42), ring(a, vec2(0.85, 0.62), 0.17, 0.03));
	} else if (s == 1) {
		vec2 p = uv * vec2(4.0, 3.0) + vec2(seed, -t * 0.04);
		float n = fbm(p) * 0.7 + fbm(p * 2.0 + t * 0.02) * 0.3;
		c = mix(vec3(0.12, 0.02, 0.02), vec3(0.62, 0.1, 0.03), smoothstep(0.35, 0.7, n));
		c = mix(c, vec3(0.95, 0.52, 0.14), smoothstep(0.035, 0.0, abs(n - 0.56)) * 0.8);
	} else if (s == 2) {
		c = mix(vec3(0.1, 0.3, 0.45), vec3(0.32, 0.6, 0.72), uv.y);
		float w = 0.45 + 0.08 * sin(uv.x * 5.0 + t * 0.15 + seed);
		c = mix(c, vec3(0.2, 0.5, 0.6), (1.0 - smoothstep(w - 0.01, w + 0.01, uv.y)) * 0.5);
		c = mix(c, vec3(0.14, 0.15, 0.17), 1.0 - smoothstep(0.065, 0.075, uv.y));
		for (int i = 0; i < 3; i++) {
			c = mix(c, vec3(0.7, 0.75, 0.8), boxm(uv, vec2(0.04 + float(i) * 0.06, 0.015), vec2(0.08 + float(i) * 0.06, 0.055)));
		}
	} else if (s == 3) {
		c = mix(vec3(0.5, 0.74, 0.95), vec3(0.86, 0.93, 1.0), uv.y);
		c = mix(c, vec3(1.0, 0.95, 0.7), 1.0 - smoothstep(0.06, 0.075, length(a - vec2(1.4, 0.82))));
		float x1 = uv.x + t * 0.02 + seed;
		float h1 = 0.44 + 0.07 * sin(x1 * 9.0) + 0.035 * sin(x1 * 23.0);
		c = mix(c, vec3(0.45, 0.64, 0.55), 1.0 - smoothstep(h1 - 0.006, h1 + 0.006, uv.y));
		float x2 = uv.x + t * 0.05 + seed * 2.0;
		float h2 = 0.29 + 0.05 * sin(x2 * 14.0);
		c = mix(c, vec3(0.3, 0.56, 0.32), 1.0 - smoothstep(h2 - 0.006, h2 + 0.006, uv.y));
		c = mix(c, vec3(0.55, 0.38, 0.22), 1.0 - smoothstep(0.155, 0.165, uv.y));
		float cx = fract(x2 * 3.0);
		c = mix(c, vec3(0.98, 0.84, 0.3), (1.0 - smoothstep(0.018, 0.026, length(vec2((cx - 0.5) / 1.7 * 0.6, uv.y - 0.4)))));
		float hop = 0.17 + 0.05 * abs(sin(t * 1.1 + seed));
		c = mix(c, vec3(0.88, 0.28, 0.24), boxm(uv, vec2(0.24, hop), vec2(0.28, hop + 0.08)));
		c = mix(c, vec3(0.3, 0.8, 0.4), boxm(uv, vec2(0.04, 0.91), vec2(0.3, 0.94)));
	} else if (s == 4) {
		c = mix(vec3(0.02, 0.02, 0.08), vec3(0.09, 0.05, 0.18), uv.y);
		vec2 p = a * vec2(12.0, 9.0) + vec2(seed * 5.0, t * 0.25);
		vec2 cell = floor(p);
		float r = hh(cell + 7.0);
		float d = length(fract(p) - vec2(0.3 + 0.4 * hh(cell + 3.0), 0.3 + 0.4 * hh(cell + 5.0)));
		c += vec3(0.75) * step(0.82, r) * (1.0 - smoothstep(0.06, 0.13, d));
		float pl = length(a - vec2(1.25, 0.7));
		c = mix(c, mix(vec3(0.85, 0.45, 0.2), vec3(0.5, 0.18, 0.1), smoothstep(0.0, 0.16, length(a - vec2(1.2, 0.76)))), 1.0 - smoothstep(0.14, 0.15, pl));
		float sx = 0.5 + 0.05 * sin(t * 0.4 + seed);
		vec2 q = vec2((uv.x - sx) * 1.7, uv.y - 0.1);
		float ship = step(0.0, q.y) * step(q.y, 0.1) * step(abs(q.x) * 2.2, 0.1 - q.y);
		c = mix(c, vec3(0.7, 0.85, 0.95), ship);
		c = mix(c, vec3(1.0, 0.55, 0.2), boxm(uv, vec2(sx - 0.006, 0.07), vec2(sx + 0.006, 0.1)));
	} else if (s == 5) {
		c = vec3(0.22, 0.36, 0.24) + 0.04 * vn(a * 8.0);
		vec2 g = abs(fract(a * 6.0) - 0.5);
		c = mix(c, vec3(0.3, 0.46, 0.32), (1.0 - smoothstep(0.44, 0.48, max(g.x, g.y))) * 0.0 + smoothstep(0.44, 0.49, max(g.x, g.y)) * 0.5);
		vec2 m = vec2(0.85, 0.5);
		vec2 o = vec2(cos(t * 0.35 + seed), sin(t * 0.35 + seed)) * vec2(0.32, 0.22);
		c = mix(c, vec3(0.3, 0.55, 0.95), 1.0 - smoothstep(0.045, 0.055, length(a - m - o)));
		c = mix(c, vec3(0.92, 0.3, 0.25), 1.0 - smoothstep(0.045, 0.055, length(a - m + o)));
		c = mix(c, vec3(0.1, 0.11, 0.12), boxm(uv, vec2(0.0, 0.9), vec2(1.0, 1.0)));
		c = mix(c, vec3(0.3, 0.55, 0.95), boxm(uv, vec2(0.05, 0.93), vec2(0.43, 0.97)));
		c = mix(c, vec3(0.92, 0.3, 0.25), boxm(uv, vec2(0.57, 0.93), vec2(0.66, 0.97)));
	} else if (s == 6) {
		c = vec3(0.06, 0.08, 0.1);
		vec2 g = uv * vec2(6.0, 3.0);
		vec2 f = fract(g);
		float id = floor(g.x) + floor(g.y) * 6.0;
		float tile = boxm(f, vec2(0.1, 0.14), vec2(0.9, 0.86)) * step(uv.y, 0.85);
		vec3 tc = vec3(0.22, 0.66, 0.34);
		if (abs(id - (7.0 + floor(seed))) < 0.5) {
			tc = mix(tc, vec3(0.9, 0.68, 0.2), 0.5 + 0.5 * sin(t * 1.3));
		}
		c = mix(c, tc, tile);
		c = mix(c, vec3(0.6, 0.65, 0.7), boxm(uv, vec2(0.04, 0.9), vec2(0.04 + 0.6 * fract(t * 0.01 + seed), 0.95)));
	} else {
		c = vec3(0.07, 0.08, 0.11);
		vec2 p = a - vec2(0.85, 0.5);
		float ang = atan(p.y, p.x) / 6.2832 + 0.5;
		float arc = step(fract(ang + t * 0.12), 0.3);
		c = mix(c, vec3(0.35, 0.65, 0.9), ring(a, vec2(0.85, 0.5), 0.16, 0.025) * (0.25 + 0.75 * arc));
	}
	return c;
}

void fragment() {
	vec3 c;
	if (mode == 0) {
		c = scene(int(floor(COLOR.r * 8.0 + 0.5)), UV, COLOR.g * 10.0, TIME);
		vec2 e = min(UV, 1.0 - UV);
		c *= mix(0.84, 1.0, smoothstep(0.0, 0.05, min(e.x, e.y)));
	} else {
		float ph = COLOR.a;
		float br = ph > 0.99 ? 1.0 : 0.8 + 0.2 * sin(TIME * 6.2832 / (3.0 + ph * 4.0) + ph * 37.0);
		c = COLOR.rgb * br;
	}
	ALBEDO = pow(clamp(c, 0.0, 1.0) * 0.86, vec3(2.2));
}
"""

# Flames (the firewall, the hell look's name board): standing strips, UV.x along (noise units), UV.y 0 at the foot
# to 1 at the top; COLOR.g a phase per layer. Tongues rise and sway slowly (every motion under ~0.8 Hz, the colour
# set by height, never flashing), at most 0.88 as seen (0.75 linear): under the glow threshold. Double-sided, mixed
# over what is behind (not additive).
const FLAME_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

float hh(vec2 p) {
	uvec2 q = uvec2(ivec2(floor(p)) + 32768);
	uint h = q.x * 1597334677u ^ q.y * 3812015801u;
	h = (h ^ (h >> 16u)) * 2246822519u;
	return float(h ^ (h >> 13u)) / 4294967295.0;
}
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hh(i), hh(i + vec2(1.0, 0.0)), f.x), mix(hh(i + vec2(0.0, 1.0)), hh(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float seed = COLOR.g * 10.0;
	vec2 uv = UV;
	float t = TIME;
	float tongue = 0.5 + 0.5 * sin(uv.x * 2.6 + seed + 0.8 * sin(t * 0.45 + uv.x * 0.7));
	float n = vn(vec2(uv.x * 1.3 + seed, uv.y * 1.6 - t * 0.5)) * 0.65 + vn(vec2(uv.x * 2.9 - seed, uv.y * 2.8 - t * 0.75)) * 0.35;
	float top = 0.3 + 0.62 * tongue * (0.5 + 0.5 * n);
	float a = (1.0 - smoothstep(top - 0.22, top, uv.y)) * smoothstep(0.0, 0.06, uv.y);
	float heat = clamp(1.0 - uv.y / max(top, 0.05), 0.0, 1.0) * (0.75 + 0.25 * n);
	vec3 c = mix(vec3(0.62, 0.1, 0.03), vec3(0.95, 0.42, 0.08), smoothstep(0.15, 0.55, heat));
	c = mix(c, vec3(1.0, 0.8, 0.36), smoothstep(0.62, 0.95, heat));
	ALBEDO = pow(c * 0.88, vec3(2.2));
	ALPHA = a * 0.92;
}
"""

static var _mats := {}


static func material(m: String) -> Material:
	if _mats.has(m):
		return _mats[m]
	var out: Material
	match m:
		"cs_screen", "cs_led":
			var sm := ShaderMaterial.new()
			sm.shader = _shader("fx", FX_SHADER)
			sm.set_shader_parameter("mode", 0 if m == "cs_screen" else 1)
			out = sm
		"cs_flame":
			var sm2 := ShaderMaterial.new()
			sm2.shader = _shader("flame", FLAME_SHADER)
			out = sm2
		"sand":
			out = load("res://scripts/sandbox_props.gd").material("sand")
		_:
			out = K.dmat(m)
	_mats[m] = out
	return out


static var _shaders := {}


static func _shader(key: String, code: String) -> Shader:
	if not _shaders.has(key):
		var sh := Shader.new()
		sh.code = code
		_shaders[key] = sh
	return _shaders[key]


# Every window drawn open: [the middle of its clear opening on the sill, out] (building space), for the escape test.
static func open_windows(_look: int) -> Array:
	return K.open_list(W, D, [SIDE_WIN])
