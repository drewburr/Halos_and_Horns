# Roofs of their own for the walk-in shops (Ted, Dec 14: "The Halo Cafe, Music Store and Computer shop all have the
# same roof. Please make them all unique. Same goes for Infernal Laundromat and the Pawn Shop." They were all a flat
# concrete slab inside a parapet with a painted coping). Each building now draws its own form with these Bld helpers:
#   halo café      a barrel vault in standing-seam metal behind an arched front parapet that carries the crest
#   music store    a sawtooth of three slated north-light teeth behind the stepped front, glazing facing the back
#   computer shop  a box-profile skillion rising to the back behind the front parapet: solar panels, a dish
#   laundromat     a corrugated gable along the depth (gable ends front and back), a louvred ridge vent, dryer stacks
#   pawn shop      a hipped roof of clay pantiles rising behind the parapet and the false front, a brick chimney
# Every piece here is a closed solid (house_kit.prism) with something to bump into; neighbours never share a plane
# (the flicker check): slabs that cross at a ridge or a joint differ in length by a centimetre.
extends RefCounted

const K = preload("res://scripts/house_kit.gd")


# A wall's infill (a gable end, a raked side, a lunette) on a wall's OUTER face: pts are points in that face as
# Vector2(along, y), where along is x on the front and back, z on the sides; th thick, inward.
static func infill(b, m: int, side: String, w: float, d: float, pts: Array, th: float, col: Color) -> void:
	var p3 := []
	for p: Vector2 in pts:
		match side:
			"front":
				p3.append(Vector3(p.x, p.y, d * 0.5))
			"back":
				p3.append(Vector3(p.x, p.y, -d * 0.5))
			"left":
				p3.append(Vector3(-w * 0.5, p.y, p.x))
			_:
				p3.append(Vector3(w * 0.5, p.y, p.x))
	var out: Vector3 = {"front": Vector3.BACK, "back": Vector3.FORWARD, "left": Vector3.LEFT}.get(side, Vector3.RIGHT)
	K.prism(b, m, p3, th, col, true, out)


# A box along a to c (a barge board, a coping stone on an arch, a ridge): `across` is roughly its width's direction,
# size = (width, height). Looks-only unless collide.
static func rake(b, m: int, a: Vector3, c: Vector3, across: Vector3, size: Vector2, col: Color, collide := false) -> void:
	var dir := (c - a).normalized()
	var y := dir.cross(across).normalized()
	if y.y < 0.0:
		y = -y
	var x := y.cross(dir).normalized()
	b.box(m, (a + c) * 0.5, Vector3(size.x, size.y, a.distance_to(c)), col, collide, Basis(x, y, dir))


# ---------------------------------------------------------------- a barrel vault (along z)

# Its top surface is a circle through (+-half, y_edge) and (0, y_edge + rise).
static func vault_r(half: float, rise: float) -> float:
	return (half * half + rise * rise) / (2.0 * rise)


static func vault_y(x: float, half: float, y_edge: float, rise: float) -> float:
	var r := vault_r(half, rise)
	return y_edge + rise - r + sqrt(maxf(r * r - x * x, 0.0))


# n flat pans th thick carried out to +-(half + oh), from z0 to z1. (Every other pan is 1 cm shorter at each end:
# neighbours cross under their shared edge, and their ends would share a plane there.)
static func vault(b, m: int, half: float, y_edge: float, rise: float, oh: float, n: int, th: float, z0: float, z1: float, col: Color) -> void:
	var r := vault_r(half, rise)
	var yc := y_edge + rise - r
	var amax := asin(clampf((half + oh) / r, -1.0, 1.0))
	for i in n:
		var a0 := -amax + 2.0 * amax * i / n
		var a1 := -amax + 2.0 * amax * (i + 1) / n
		var e := 0.01 if i % 2 == 1 else 0.0
		var p0 := Vector3(r * sin(a0), yc + r * cos(a0), 0.0)
		var p1 := Vector3(r * sin(a1), yc + r * cos(a1), 0.0)
		K.prism(b, m, [p0 + Vector3(0, 0, z0 + e), p1 + Vector3(0, 0, z0 + e), p1 + Vector3(0, 0, z1 - e), p0 + Vector3(0, 0, z1 - e)], th, col)


# The points of an arc of the vault's top surface (raised by `lift`) from x0 to x1, n steps: Vector2(x, y).
static func vault_arc(x0: float, x1: float, n: int, half: float, y_edge: float, rise: float, lift: float) -> Array:
	var out := []
	for i in n + 1:
		var x := lerpf(x0, x1, float(i) / n)
		out.append(Vector2(x, vault_y(x, half, y_edge, rise) + lift))
	return out


# ---------------------------------------------------------------- a gable along z, a hip, a skillion

# Two slabs from eaves at +-(half + oh) to a ridge at x = 0 running z0..z1; the slabs' top surface passes through
# (+-half, y_edge). Returns the ridge's height (top surface). (The left slab is 1 cm shorter at each end.)
static func gable_z(b, m: int, half: float, oh: float, y_edge: float, pitch: float, z0: float, z1: float, th: float, col: Color) -> float:
	var yr := y_edge + half * pitch
	var ye := y_edge - oh * pitch
	for sx: float in [-1.0, 1.0]:
		var e := 0.01 if sx < 0.0 else 0.0
		var x := sx * (half + oh)
		K.prism(b, m, [Vector3(x, ye, z0 + e), Vector3(x, ye, z1 - e), Vector3(0.0, yr, z1 - e), Vector3(0.0, yr, z0 + e)], th, col)
	return yr


# The top surface's height over x on a gable_z roof.
static func gable_y(x: float, half: float, y_edge: float, pitch: float) -> float:
	return y_edge + (half - absf(x)) * pitch


# A hipped roof over the rectangle x0..x1, z0..z1 (its top surface at y round the edge), every slope at `pitch`. The
# ridge runs along the longer side. Returns [ridge y, ridge end a, ridge end b].
static func hip(b, m: int, x0: float, x1: float, z0: float, z1: float, y: float, pitch: float, th: float, col: Color) -> Array:
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	var hx := (x1 - x0) * 0.5
	var hz := (z1 - z0) * 0.5
	var run := minf(hx, hz)
	var yr := y + run * pitch
	var ra: Vector3
	var rb: Vector3
	if hx >= hz:
		ra = Vector3(cx - (hx - run), yr, cz)
		rb = Vector3(cx + (hx - run), yr, cz)
		K.prism(b, m, [Vector3(x0, y, z1), Vector3(x1, y, z1), rb, ra], th, col)   # front
		K.prism(b, m, [Vector3(x1, y, z0), Vector3(x0, y, z0), ra, rb], th, col)   # back
		K.prism(b, m, [Vector3(x0, y, z0), Vector3(x0, y, z1), ra], th, col)       # left
		K.prism(b, m, [Vector3(x1, y, z1), Vector3(x1, y, z0), rb], th, col)       # right
	else:
		ra = Vector3(cx, yr, cz - (hz - run))
		rb = Vector3(cx, yr, cz + (hz - run))
		K.prism(b, m, [Vector3(x1, y, z0), Vector3(x1, y, z1), rb, ra], th, col)
		K.prism(b, m, [Vector3(x0, y, z1), Vector3(x0, y, z0), ra, rb], th, col)
		K.prism(b, m, [Vector3(x0, y, z0), Vector3(x1, y, z0), ra], th, col)
		K.prism(b, m, [Vector3(x1, y, z1), Vector3(x0, y, z1), rb], th, col)
	return [yr, ra, rb]


# ---------------------------------------------------------------- dressing helpers

# A satellite dish on a short mast: its foot at `foot`, the dish looking along `look` (tilted up), radius r.
static func dish(k: Dictionary, foot: Vector3, look: Vector3, r: float, col: Color, metal: Color) -> void:
	var P = load("res://scripts/kitchen_parts.gd")
	var DK = load("res://scripts/door_kit.gd")
	var st := K.s(k, "steel")
	var top := foot + Vector3(0, 0.75, 0)
	DK.tube(st, [foot, top], 0.025, metal, 8)
	P.hbox(st, foot + Vector3(0, 0.015, 0), Vector3(0.22, 0.03, 0.22), metal)
	var dir := look.normalized()
	var c := top + dir * 0.06 + Vector3(0, r * 0.25, 0)
	# the dish: a shallow lathed bowl, its rim toward `look` (the lathe's up turned onto dir)
	var up := dir
	var side := Vector3.UP.cross(up).normalized()
	if side.length() < 0.1:
		side = Vector3.RIGHT
	var bas := Basis(side, up, side.cross(up)).orthonormalized()
	P.into(K.s(k, "gloss"), Transform3D(bas, c), func(t: SurfaceTool) -> void:
		P.lathe(t, [[0.0, -0.002, col], [r * 0.6, 0.03], [r, 0.11], [r - 0.012, 0.115], [r * 0.6, 0.045], [0.0, 0.02]], Vector3.ZERO, 20), true)
	# the arm out to the feed horn, and the horn
	var feed := c + dir * (r * 0.75)
	DK.tube(st, [c + bas * Vector3(0, 0.02, -r * 0.9), feed], 0.012, metal, 6)
	P.hbox(st, feed, Vector3(0.07, 0.07, 0.09), col.darkened(0.2), Basis.looking_at(dir, Vector3.UP))
	DK.tube(st, [top, c - dir * 0.03], 0.03, metal, 8)
