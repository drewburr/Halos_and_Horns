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
static func dish(k: Dictionary, foot: Vector3, look: Vector3, r: float, col: Color, metal: Color, roof_up := Vector3.UP) -> void:
	# (Dec 18: after a photo of a real one: the post's bracket holds the dish from behind, and the feed stands out in
	# front on an arm that comes up from under the dish's lower rim.)
	var P = load("res://scripts/kitchen_parts.gd")
	var DK = load("res://scripts/door_kit.gd")
	var st := K.s(k, "steel")
	var dir := look.normalized()
	var side := Vector3.UP.cross(dir).normalized()
	var low := side.cross(dir).normalized()                        # along the dish's face, toward its lower rim
	var bas := Basis(side, dir, low)
	var top := foot + Vector3(0, 0.62, 0)
	# the foot: a plate lying on the roof, four bolts, a collar, the post
	var tilt := Basis(Quaternion(Vector3.UP, roof_up.normalized()))
	P.hbox(st, foot + roof_up * 0.012, Vector3(0.26, 0.024, 0.26), metal, tilt)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var at: Vector3 = foot + tilt * Vector3(sx * 0.095, 0.022, sz * 0.095)
			DK.tube(st, [at, at + roof_up * 0.014], 0.013, metal.darkened(0.25), 6)
	DK.tube(st, [foot, foot + Vector3(0, 0.07, 0)], 0.04, metal.darkened(0.1), 10)
	DK.tube(st, [foot, top], 0.026, metal, 10)
	# the bracket: a clamp round the post's head, a short neck, a plate screwed to the dish's back
	var c := top + dir * 0.12                                       # the bottom of the dish's bowl
	DK.tube(st, [top - Vector3(0, 0.07, 0), top + Vector3(0, 0.035, 0)], 0.04, metal.darkened(0.12), 10)
	DK.tube(st, [top - dir * 0.02, c], 0.03, metal, 8)
	P.hbox(st, c - dir * 0.004, Vector3(0.17, 0.03, 0.17), metal.darkened(0.06), bas)
	# the dish: a shallow lathed bowl with a rolled rim, opening along `look`
	var deep := r * 0.24
	var outer := []
	var inner := []
	for i in 7:
		var t := float(i) / 6.0
		outer.append([r * t, deep * t * t])
		inner.push_front([r * 0.985 * t, deep * t * t + 0.012])
	(outer[0] as Array).append(col.darkened(0.12))
	(inner[0] as Array).append(col)
	var prof := outer + [[r * 1.012, deep + 0.002, col.lightened(0.06)], [r * 1.016, deep + 0.012], [r * 1.0, deep + 0.019]] + inner
	P.into(K.s(k, "gloss"), Transform3D(bas, c + dir * 0.008), func(s: SurfaceTool) -> void:
		P.lathe(s, prof, Vector3.ZERO, 28), true)
	# the arm: from the bracket, out under the lower rim and up to the feed in front of the bowl
	var feed := c + dir * (r * 1.12) + low * (r * 0.42)
	var under := c + bas * Vector3(0, deep - 0.012, r * 1.06)
	DK.tube(st, [c + low * 0.07 - dir * 0.018, under, feed], 0.014, metal, 8)
	# the feed: a holder at the arm's end, and the horn (body, neck, cap) looking back into the bowl
	var to := (c + dir * 0.03 - feed).normalized()
	var across := side
	var hb := Basis(across, to, across.cross(to).normalized())
	P.hbox(st, feed, Vector3(0.05, 0.035, 0.06), metal.darkened(0.15), hb)
	P.into(K.s(k, "gloss"), Transform3D(hb, feed - to * 0.05), func(s: SurfaceTool) -> void:
		P.lathe(s, [[0.0, -0.05, col.darkened(0.18)], [0.03, -0.05], [0.036, -0.04], [0.036, 0.03], [0.022, 0.045, col.darkened(0.05)], [0.022, 0.085], [0.042, 0.1, col], [0.042, 0.125], [0.034, 0.133], [0.0, 0.137]], Vector3.ZERO, 14), true)