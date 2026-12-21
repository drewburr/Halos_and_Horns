# A row of books on a shelf (the Running List, Dec 21: "a row of books that is expandable (like the border row of house
# (back))"): the edging kind "edge_books" (ground_block.gd), pulled out by its tabs like any edging, 5 cm a step.
# The books are book_set.gd's own (boards, round spine, pages, gilt), each its own thickness, height, depth and cloth;
# runs of a set in one cloth, now and then one leaning on its neighbour, a small pile lying flat, or a gap.
# Whole books only, and stretching never moves one: the row is a window on one endless shelf laid out along the world
# (in metre blocks, each seeded by where it is), so a piece shows the books that stand where it stands. Pull an end out
# and new books come into view there, the rest stay exactly as they were; every player sees the same ones. Where the
# window cuts through a book or a pile, slim books stand in the space left, so each end is a whole, upright book.
# Size: the longer of x and z is the run, the shorter how deep the books are, y how tall the tallest may be. The block's
# colour, when it has one, becomes every cloth's (in shades of it). One mesh a material; Low: plainer spines, no gilt.
extends RefCounted

const Books = preload("res://scripts/book_set.gd")
const CP = preload("res://scripts/classic_props.gd")

const BLOCK := 1.0       # the endless shelf is laid out a metre at a time
const GAP := 0.0025      # between two standing books
const MAX_RUN := 12.0
const DEPTH := Vector2(0.1, 0.34)
const TALL := Vector2(0.1, 0.5)
const COLS := [Color(0.55, 0.14, 0.12), Color(0.15, 0.27, 0.47), Color(0.17, 0.36, 0.22), Color(0.48, 0.29, 0.14), Color(0.36, 0.2, 0.42),
		Color(0.72, 0.55, 0.24), Color(0.2, 0.2, 0.23), Color(0.62, 0.33, 0.16), Color(0.3, 0.43, 0.45), Color(0.36, 0.2, 0.11),
		Color(0.27, 0.15, 0.09), Color(0.34, 0.1, 0.08), Color(0.62, 0.52, 0.37), Color(0.83, 0.78, 0.66)]
const LABELS := [Color(0.86, 0.79, 0.62), Color(0.13, 0.1, 0.09), Color(0.5, 0.1, 0.1), Color(0.9, 0.86, 0.76)]


# The size it is drawn (and solid) at: depth and height within reason, a few metres at most.
static func fit(size: Vector3) -> Vector3:
	var along_x := size.x >= size.z
	var run := clampf(maxf(size.x, size.z), 0.15, MAX_RUN)
	var deep := clampf(minf(size.x, size.z), DEPTH.x, DEPTH.y)
	var y := clampf(size.y, TALL.x, TALL.y)
	return Vector3(run, y, deep) if along_x else Vector3(deep, y, run)


# Where along the endless shelf a piece's run starts: its middle's place along its run, less half its length.
static func start_of(pos: Vector3, rot_deg: Vector3, size: Vector3) -> float:
	var b := Basis.from_euler(rot_deg * (PI / 180.0))
	var along := b * (Vector3.RIGHT if size.x >= size.z else Vector3.FORWARD)
	return snappedf(pos.dot(along) - maxf(size.x, size.z) * 0.5, 0.001)


# ground_block.gd's parts: [[mesh, material, shadow, transform], ...]. `at`: start_of(...); `turn` as _build_edging's.
static func parts(run: float, tall: float, deep: float, color: Color, plain: bool, at: float, q: int, turn: Basis) -> Array:
	var units := []
	for b in range(floori(at / BLOCK), floori((at + run) / BLOCK) + 1):
		units.append_array(_block(b, tall, deep, plain, color))
	var lo := at + 0.001
	var hi := at + run - 0.001
	var keep := units.filter(func(u: Array) -> bool: return float(u[0]) >= lo and float(u[1]) <= hi)
	var books := []
	if keep.is_empty():
		books = _fill(lo, hi, tall, deep, plain, color)
	else:
		books = _fill(lo, float(keep[0][0]) - GAP, tall, deep, plain, color)
		for u: Array in keep:
			books.append_array(u[2])
		books.append_array(_fill(float(keep[keep.size() - 1][1]) + GAP, hi, tall, deep, plain, color))
	var k := {"Cloth": CP._begin(), "Pages": CP._begin(), "Gilt": CP._begin()}
	var arc := 4 if q >= 2 else (3 if q == 1 else 2)
	var shift := Transform3D(turn, Vector3.ZERO) * Transform3D(Basis(), Vector3(-at - run * 0.5, 0, 0))
	for e: Array in books:
		var look: Dictionary = e[5]
		if q == 0:
			look = {"round": look.get("round", 0.3)}
		Books.shelved(k, shift * (e[0] as Transform3D), e[1], e[2], e[3], e[4], look, arc)
	var mats := Books._materials()
	var out := []
	for m: String in ["Cloth", "Pages", "Gilt"]:
		var mesh: ArrayMesh = (k[m] as SurfaceTool).commit()
		if mesh.get_surface_count() > 0:
			out.append([mesh, mats[m], GeometryInstance3D.SHADOW_CASTING_SETTING_ON, Transform3D()])
	return out


# One metre of the endless shelf: [[from, to, books], ...] along it, each entry one book or a leaning pair or a pile (or a
# gap: no books). A book: [transform (its foot's middle, spine to +z), thick, tall, deep, cloth, look].
static func _block(b: int, tall: float, deep: float, plain: bool, color: Color) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("books|%d|%d|%d" % [b, roundi(tall * 100.0), roundi(deep * 100.0)])
	var out := []
	var x := b * BLOCK + 0.001
	var end := (b + 1) * BLOCK - 0.001
	var spec := []
	var left := 0
	while end - x > 0.014:
		var room := end - x
		var r := rng.randf()
		if r < 0.045 and room > 0.32 and tall > 0.14:   # a pile lying flat
			var u := _pile(rng, x, tall, deep, plain, color)
			out.append(u)
			x = float(u[1]) + GAP
			left = 0
			continue
		if r < 0.1 and room > 0.3:   # one leaning on the one before it
			var s := _spec(rng, tall, deep, plain, color)
			var lean := _spec(rng, tall, deep, plain, color)
			var t: float = minf(lean[0], 0.045)
			var h: float = minf(lean[1], float(s[1]) - 0.012)
			var a := rng.randf_range(0.2, 0.42)
			var px := x + float(s[0]) + 0.001 + h * sin(a)
			var bas := Basis(Vector3.BACK, a)
			var to := px + t * cos(a)
			out.append([x, to, [_stand(x, s, deep, rng), [Transform3D(bas, Vector3(px, 0.0, _z(deep, lean[2], rng)) - bas * Vector3(-t * 0.5, 0, 0)), t, h, lean[2], lean[3], lean[4]]]])
			x = to + GAP
			left = 0
			continue
		if r < 0.13 and room > 0.1:   # a gap
			var w := rng.randf_range(0.025, 0.06)
			out.append([x, x + w, []])
			x += w
			left = 0
			continue
		if left <= 0:   # a book, or a set of them in one cloth
			spec = _spec(rng, tall, deep, plain, color)
			left = rng.randi_range(2, 5) if rng.randf() < 0.28 else 1
		var one := spec.duplicate()
		if float(one[0]) > room - GAP:
			one[0] = room - GAP
		out.append([x, x + float(one[0]), [_stand(x, one, deep, rng)]])
		x += float(one[0]) + GAP
		left -= 1
	return out


# Slim books standing from x0 to x1 (the ends of a window), seeded by where they stand.
static func _fill(x0: float, x1: float, tall: float, deep: float, plain: bool, color: Color) -> Array:
	var out := []
	if x1 - x0 < 0.012:
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("books_end|%d|%d|%d" % [roundi(x0 * 1000.0), roundi(tall * 100.0), roundi(deep * 100.0)])
	var x := x0
	while x1 - x > 0.012:
		var s := _spec(rng, tall, deep, plain, color)
		var room := x1 - x
		var t: float = s[0]
		if t > room - GAP or room - GAP - t < 0.014:   # (the last one takes what is left)
			t = room - GAP if room - GAP <= 0.072 else minf(t, (room - GAP) * 0.5)
		s[0] = t
		out.append(_stand(x, s, deep, rng))
		x += t + GAP
	return out


static func _stand(x: float, s: Array, deep: float, rng: RandomNumberGenerator) -> Array:
	return [Transform3D(Basis(), Vector3(x + float(s[0]) * 0.5, 0.0, _z(deep, s[2], rng))), s[0], s[1], s[2], s[3], s[4]]


# Spines a little uneven at the front.
static func _z(deep: float, d: float, rng: RandomNumberGenerator) -> float:
	return deep * 0.5 - rng.randf_range(0.0, 0.008) - d * 0.5


# [thick, tall, deep, cloth, look] for one book.
static func _spec(rng: RandomNumberGenerator, tall: float, deep: float, plain: bool, color: Color) -> Array:
	var t := rng.randf_range(0.022, 0.068) if rng.randf() < 0.85 else rng.randf_range(0.015, 0.024)
	var h := tall * (rng.randf_range(0.62, 1.0) if rng.randf() < 0.85 else rng.randf_range(0.48, 0.62))
	var d := (deep - 0.01) * rng.randf_range(0.72, 1.0)
	var col: Color = COLS[rng.randi() % COLS.size()]
	if not plain:   # (the block's colour: every book a shade of it)
		col = Color.from_hsv(fposmod(color.h + rng.randf_range(-0.03, 0.03), 1.0), clampf(color.s * rng.randf_range(0.75, 1.1), 0.0, 1.0), clampf(color.v * rng.randf_range(0.62, 1.12), 0.0, 1.0))
	col = col.lightened(rng.randf_range(0.0, 0.1)) if rng.randf() < 0.5 else col.darkened(rng.randf_range(0.0, 0.14))
	var look := {"round": rng.randf_range(0.18, 0.36), "at": rng.randf_range(0.5, 0.72), "tall": rng.randf_range(0.1, 0.2)}
	if rng.randf() < 0.6:
		look["label"] = LABELS[rng.randi() % LABELS.size()]
	var r := rng.randf()
	if r < 0.45:
		look["rules"] = 1 if look.has("label") and rng.randf() < 0.5 else 2
	elif r < 0.6:
		look["cords"] = rng.randi_range(3, 4)
		look.erase("label")
	return [t, h, d, col, look]


# Two to four books lying in a pile, spines out, the biggest at the bottom.
static func _pile(rng: RandomNumberGenerator, x: float, tall: float, deep: float, plain: bool, color: Color) -> Array:
	var wide := minf(minf(tall * 0.95, deep + 0.06), 0.26)
	var lie := Basis(Vector3.UP, Vector3.LEFT, Vector3.BACK)   # (its thickness up, its foot to the right, its spine still out)
	var at := 0.0
	var books := []
	for i in rng.randi_range(2, 4):
		var s := _spec(rng, tall, deep, plain, color)
		var t: float = minf(s[0], 0.05)
		var h := wide * (1.0 - 0.08 * i) - rng.randf_range(0.0, 0.015)
		if at + t > tall * 0.7:
			break
		var tw := Basis(Vector3.UP, rng.randf_range(-0.05, 0.05))
		books.append([Transform3D(tw * lie, Vector3(x + wide * 0.5, at + t * 0.5 + 0.0004, _z(deep, s[2], rng)) + tw * Vector3(h * 0.5, 0, 0)), t, h, s[2], s[3], s[4]])
		at += t + 0.0008
	return [x, x + wide, books]
