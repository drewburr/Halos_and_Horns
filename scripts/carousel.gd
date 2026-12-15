# The fairground carousel (the map builder's note S12, Dec 10: "Make it animated, if possible (have it slowly
# rotating and the horses and other figures on it go up and down)"). All original, heaven-and-hell flavoured.
# Rebuilt Dec 14 (her third note on it: "the same level of detail as the existing structures... The characters going
# up and down should have a shiny look to them", with two photos of real carousels as reference only):
#   a stone plinth (still); a turning platform with a carved, gilt-lined skirt; a centre column of arched mirrors and
#   painted panels in beaded gilt frames between fluted gilt pilasters, ringed with bulbs; a coffered ceiling (a
#   beaded gilt frame round every coffer, a red lamp in a gilt rosette, cream beams edged in gilt pearls); the
#   rounding board: sixteen facets, each a cream cartouche with C-scroll ears, a shell and acanthus round heaven's
#   winged halo or hell's horned medallion, a bevelled mirror shield on every corner, four carved crests rising
#   above it, a bulb band, rope and pearl mouldings; a striped tent roof with gilt ribs; a cupola, orb and halo.
#   The carving and gilding on the flat panels is drawn by ride_geo.gd's shader (ORNATE), the rest is geometry.
#   Twelve places on barley-twist brass poles: three winged horses, two horses, an elephant (trunk raised, tusks,
#   a quilted blanket with tassels, a jewelled band), two demon goats with ram's horns, two little dragons, a swan
#   chariot and an ember chariot (the chariots stay put, as real ones do). The figures are glossy enamel under a
#   clear coat (ride_geo ENAMEL), with gilt trim, cut stones, quilted blankets, carved manes and feathers; their
#   saddles, blankets and stones (and the elephant's hide) take each look's own colours.
# rides.gd turns it (one turn in PERIOD s) and lifts each figure on its pole (BOB m either way, one rise and fall
# in BOB_PERIOD s, neighbours out of step) from the wall clock. Figures are built once per kind, colour and look and
# shared by every carousel. Collision: a solid drum up to the canopy (nobody walks through the figures; the
# platform can't be stepped on) and the roof and cupola, which can be stood on.
# Looks: Heaven & Hell, Heavenly, Hellfire, Candy. "color" repaints the roof's coloured stripes and the board.
extends RefCounted

const G = preload("res://scripts/ride_geo.gd")

const LOOKS := ["Heaven & Hell", "Heavenly", "Hellfire", "Candy"]
const PERIOD := 24.0       # s a turn (first guess: 20-25 asked for)
const BOB_PERIOD := 3.0    # s a rise and fall (8 to a turn)
const BOB := 0.2           # m either way
const BASE_R := 4.75
const BASE_TOP := 0.3
const DECK_R := 4.5
const DECK_TOP := 0.5
const COL_R := 0.85        # the column's octagon (to the middle of a face)
const CEIL_Y := 4.0
const ROOF_Y := 4.38
const ROOF_R := 4.78
const PEAK_Y := 5.95
const SLOT_R := 3.45
const RIDE_Y := 1.85       # a horse's middle, at rest
const DRUM_R := 4.62
const RB := 4.72           # the rounding board's corners (16 flat facets, corners on the roof's ribs)
const BOARD_TOP := ROOF_Y - 0.01
const BOARD_LOW := 3.62
const BAND := 0.115        # the bulb band under the top moulding
const CEIL_IN := 0.7       # the ceiling's inner edge (inside the column, which stands up into it)

# per look: [stripe (takes the colour), stripe 2, skirt and bands, ceiling, coffers, column paint, bulbs, cartouches,
# ceiling lamps]
const PALETTE := [
	[Color(0.74, 0.1, 0.13), Color(0.97, 0.93, 0.84), Color(0.13, 0.2, 0.45), Color(0.98, 0.94, 0.84), Color(0.45, 0.64, 0.9), Color(0.96, 0.92, 0.84), Color(1.0, 0.86, 0.55), Color(0.97, 0.93, 0.82), Color(0.92, 0.2, 0.14)],
	[Color(0.45, 0.66, 0.93), Color(0.99, 0.98, 0.95), Color(0.95, 0.91, 0.82), Color(0.99, 0.97, 0.9), Color(0.94, 0.83, 0.52), Color(0.99, 0.98, 0.96), Color(1.0, 0.95, 0.8), Color(0.99, 0.97, 0.92), Color(1.0, 0.78, 0.4)],
	[Color(0.85, 0.2, 0.04), Color(0.11, 0.07, 0.08), Color(0.32, 0.04, 0.04), Color(0.2, 0.06, 0.06), Color(0.55, 0.12, 0.05), Color(0.16, 0.1, 0.1), Color(1.0, 0.5, 0.16), Color(0.22, 0.08, 0.07), Color(1.0, 0.36, 0.08)],
	[Color(0.95, 0.5, 0.7), Color(0.66, 0.91, 0.8), Color(0.62, 0.48, 0.82), Color(0.99, 0.94, 0.96), Color(0.66, 0.91, 0.8), Color(0.99, 0.96, 0.97), Color(1.0, 0.84, 0.92), Color(0.99, 0.95, 0.97), Color(0.96, 0.42, 0.72)],
]
const GOLD := Color(0.93, 0.74, 0.34)
const IVORY := Color(0.96, 0.93, 0.84)
const EYE := Color(0.1, 0.06, 0.05)

# the twelve places, round the way it turns: [figure kind, colours]
const SLOTS := [["winged", "seraph"], ["goat", "ember"], ["horse", "chestnut"], ["chariot", "swan"],
		["winged", "palomino"], ["dragon", "red"], ["elephant", "jumbo"], ["goat", "ember"], ["horse", "grey"],
		["chariot", "ember"], ["winged", "palomino"], ["dragon", "red"]]

# [coat, mane/tail, saddle, hooves, wings, blanket, stones, band (the elephant's)]
const COATS := {
	"seraph": [Color(0.96, 0.95, 0.92), Color(0.93, 0.76, 0.36), Color(0.2, 0.4, 0.84), GOLD, Color(0.99, 0.98, 0.95), Color(0.56, 0.75, 0.97), Color(0.85, 0.1, 0.2), GOLD],
	"palomino": [Color(0.9, 0.73, 0.44), Color(0.98, 0.95, 0.86), Color(0.84, 0.25, 0.4), GOLD, Color(0.99, 0.94, 0.83), Color(0.97, 0.56, 0.72), Color(0.2, 0.45, 0.95), GOLD],
	"chestnut": [Color(0.55, 0.27, 0.13), Color(0.2, 0.11, 0.06), Color(0.12, 0.45, 0.28), Color(0.14, 0.11, 0.1), Color.WHITE, Color(0.96, 0.8, 0.3), Color(0.9, 0.12, 0.2), GOLD],
	"grey": [Color(0.8, 0.81, 0.84), Color(0.32, 0.32, 0.36), Color(0.45, 0.22, 0.6), Color(0.14, 0.12, 0.12), Color.WHITE, Color(0.25, 0.6, 0.75), Color(0.96, 0.72, 0.15), GOLD],
	"ember": [Color(0.15, 0.11, 0.12), Color(0.3, 0.24, 0.24), Color(0.72, 0.08, 0.08), GOLD, Color.WHITE, Color(0.36, 0.05, 0.07), Color(1.0, 0.5, 0.1), GOLD],
	"red": [Color(0.74, 0.14, 0.1), Color(0.45, 0.05, 0.09), Color(0.15, 0.1, 0.12), GOLD, Color(0.45, 0.05, 0.09), Color(0.32, 0.13, 0.45), Color(0.15, 0.8, 0.4), GOLD],
	"jumbo": [Color(0.56, 0.57, 0.62), Color(0.28, 0.28, 0.31), Color(0.25, 0.68, 0.78), IVORY, Color.WHITE, Color(0.95, 0.45, 0.7), Color(0.9, 0.1, 0.16), Color(0.15, 0.62, 0.66)],
}
# each look's own saddles, blankets and stones (the first look is COATS as written): [saddle, blanket, stones]; the
# elephant also [.., coat, band]
const TACK := [
	{},
	{"seraph": [Color(0.97, 0.92, 0.76), Color(0.6, 0.78, 0.98), Color(0.2, 0.42, 0.95)],
		"palomino": [Color(0.58, 0.74, 0.96), Color(0.99, 0.95, 0.86), Color(0.2, 0.42, 0.95)],
		"chestnut": [Color(0.97, 0.92, 0.76), Color(0.6, 0.78, 0.98), Color(0.96, 0.72, 0.15)],
		"grey": [Color(0.76, 0.66, 0.92), Color(0.99, 0.95, 0.86), Color(0.2, 0.42, 0.95)],
		"ember": [Color(0.97, 0.92, 0.76), Color(0.6, 0.78, 0.98), Color(0.96, 0.72, 0.15)],
		"red": [Color(0.97, 0.92, 0.76), Color(0.76, 0.66, 0.92), Color(0.2, 0.42, 0.95)],
		"jumbo": [Color(0.96, 0.86, 0.52), Color(0.56, 0.73, 0.96), Color(0.2, 0.42, 0.95), Color(0.92, 0.92, 0.95), Color(0.76, 0.66, 0.93)]},
	{"seraph": [Color(0.12, 0.08, 0.09), Color(0.6, 0.06, 0.05), Color(1.0, 0.45, 0.08)],
		"palomino": [Color(0.6, 0.06, 0.05), Color(0.14, 0.08, 0.09), Color(1.0, 0.45, 0.08)],
		"chestnut": [Color(0.12, 0.08, 0.09), Color(0.6, 0.06, 0.05), Color(1.0, 0.75, 0.15)],
		"grey": [Color(0.6, 0.06, 0.05), Color(0.14, 0.08, 0.09), Color(1.0, 0.45, 0.08)],
		"ember": [Color(0.12, 0.08, 0.09), Color(0.6, 0.06, 0.05), Color(1.0, 0.45, 0.08)],
		"red": [Color(0.12, 0.08, 0.09), Color(0.42, 0.05, 0.05), Color(1.0, 0.75, 0.15)],
		"jumbo": [Color(0.12, 0.08, 0.09), Color(0.62, 0.07, 0.05), Color(1.0, 0.45, 0.08), Color(0.24, 0.21, 0.23), Color(0.95, 0.42, 0.08)]},
	{"seraph": [Color(0.97, 0.56, 0.76), Color(0.64, 0.92, 0.8), Color(0.74, 0.5, 0.95)],
		"palomino": [Color(0.64, 0.92, 0.8), Color(0.97, 0.62, 0.8), Color(0.74, 0.5, 0.95)],
		"chestnut": [Color(0.97, 0.56, 0.76), Color(0.99, 0.88, 0.5), Color(0.3, 0.75, 0.95)],
		"grey": [Color(0.74, 0.6, 0.94), Color(0.64, 0.92, 0.8), Color(0.97, 0.4, 0.7)],
		"ember": [Color(0.97, 0.56, 0.76), Color(0.74, 0.6, 0.94), Color(0.3, 0.75, 0.95)],
		"red": [Color(0.64, 0.92, 0.8), Color(0.97, 0.62, 0.8), Color(0.74, 0.5, 0.95)],
		"jumbo": [Color(0.97, 0.56, 0.76), Color(0.62, 0.92, 0.8), Color(0.95, 0.3, 0.62), Color(0.78, 0.7, 0.93), Color(0.99, 0.86, 0.4)]},
]
const TASSELS := [Color(0.2, 0.42, 0.9), Color(0.25, 0.7, 0.3), Color(0.98, 0.78, 0.2), Color(0.85, 0.12, 0.15)]

static var _figures := {}


static func size() -> Vector3:
	return Vector3(ROOF_R * 2.0, 7.35, ROOF_R * 2.0)


static func _dir(a: float) -> Vector3:
	return Vector3(cos(a), 0.0, -sin(a))


static func build(look: int) -> Dictionary:
	look = clampi(look, 0, 3)
	var pal: Array = PALETTE[look]
	# ---- the plinth (still)
	var b := G.new()
	b.paint(Color(0.7, 0.67, 0.62), G.STONE)
	b.lathe([Vector2(0.0, BASE_TOP), Vector2(BASE_R - 0.06, BASE_TOP), Vector2(BASE_R, BASE_TOP - 0.06), Vector2(BASE_R, 0.0)], 64, Vector3.ZERO, 0.0, TAU, Vector3.UP)
	var s := G.new()
	_platform(s, pal)
	_column(s, pal)
	_canopy(s, pal)
	_poles(s, pal)
	var figs := []
	for i in SLOTS.size():
		var a := TAU * float(i) / SLOTS.size()
		var d := _dir(a)
		var fwd := Vector3(-sin(a), 0.0, -cos(a))   # (the way this place travels as rides.gd turns it)
		var bas := Basis(fwd, Vector3.UP, fwd.cross(Vector3.UP))
		var kind: String = SLOTS[i][0]
		var mesh := _figure(kind, SLOTS[i][1], look)
		var y := DECK_TOP if kind == "chariot" else RIDE_Y
		figs.append([mesh, Transform3D(bas, d * SLOT_R + Vector3(0, y, 0)), PI * 0.5 * float(i), kind != "chariot"])
	var bulbs := _bulbs(pal[6])
	var tris := b.triangles() + s.triangles() + int(bulbs[3]) * (bulbs[1] as Array).size()
	for f in figs:
		tris += int((f[0] as Mesh).get_meta("tris", 0))
	return {"base": b.commit(), "spin": s.commit(), "figs": figs, "bulbs": bulbs.slice(0, 3), "tris": tris,
			"period": PERIOD, "bob_period": BOB_PERIOD, "bob": BOB, "wear": 0.0, "shapes": _shapes()}


static func _shapes() -> Array:
	var drum := CylinderShape3D.new()
	drum.radius = DRUM_R
	drum.height = ROOF_Y
	var roof := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for k in 16:
		var a := TAU * float(k) / 16.0
		pts.append(Vector3(cos(a) * ROOF_R, ROOF_Y, sin(a) * ROOF_R))
		pts.append(Vector3(cos(a) * 0.5, PEAK_Y, sin(a) * 0.5))
	roof.points = pts
	var cup := CylinderShape3D.new()
	cup.radius = 0.5
	cup.height = 0.65
	return [[drum, Transform3D(Basis(), Vector3(0, ROOF_Y * 0.5, 0))], [roof, Transform3D.IDENTITY],
			[cup, Transform3D(Basis(), Vector3(0, PEAK_Y + 0.3, 0))]]


# A basis whose y is `n` (for parts built round their own y axis: stones, bezels).
static func _bn(n: Vector3) -> Basis:
	var y := n.normalized()
	var ref := Vector3.FORWARD if absf(y.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT
	var x := y.cross(ref).normalized()
	return Basis(x, y, x.cross(y))


# ---------------------------------------------------------------- the turning structure

static func _platform(s: G, pal: Array) -> void:
	# boards on top; the skirt: a painted lip, a carved face (gilt-lined panels with a boss and acanthus, drawn by
	# the shader), a lip back in underneath; a gilt rope along the top edge
	s.paint(Color(0.62, 0.45, 0.3), G.WOOD)
	s.lathe([Vector2(COL_R + 0.05, DECK_TOP), Vector2(DECK_R - 0.04, DECK_TOP)], 48, Vector3.ZERO, 0.0, TAU, Vector3.UP)
	s.paint(pal[2], G.PAINT)
	s.lathe([Vector2(DECK_R - 0.04, DECK_TOP), Vector2(DECK_R, DECK_TOP - 0.012), Vector2(DECK_R + 0.02, DECK_TOP - 0.035)], 48)
	s.paint(pal[2], G.ORNATE, 0.0, G.ORN_SKIRT)
	s.lathe([Vector2(DECK_R + 0.02, DECK_TOP - 0.035), Vector2(DECK_R + 0.02, BASE_TOP + 0.035)], 48)
	s.paint(pal[2], G.PAINT)
	s.lathe([Vector2(DECK_R + 0.02, BASE_TOP + 0.035), Vector2(DECK_R - 0.03, BASE_TOP + 0.015), Vector2(1.0, BASE_TOP + 0.015)], 48)
	s.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
	s.torus(DECK_R + 0.022, 0.016, DECK_TOP - 0.035, 48, 3)


static func _column(s: G, pal: Array) -> void:
	var w := 2.0 * COL_R * tan(PI / 8.0)
	var h := CEIL_Y - DECK_TOP
	# the round plinth it stands on, a gilt rope round its top; a cornice and a gilt rope up under the ceiling
	s.paint(pal[2], G.PAINT)
	s.lathe([Vector2(0.0, DECK_TOP + 0.22), Vector2(COL_R + 0.12, DECK_TOP + 0.22), Vector2(COL_R + 0.16, DECK_TOP + 0.17),
			Vector2(COL_R + 0.16, DECK_TOP + 0.04), Vector2(COL_R + 0.1, DECK_TOP), Vector2(COL_R - 0.1, DECK_TOP)], 24)
	s.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
	s.torus(COL_R + 0.135, 0.022, DECK_TOP + 0.215, 24, 3)
	s.paint(pal[2], G.PAINT)
	s.lathe([Vector2(COL_R + 0.02, CEIL_Y - 0.36), Vector2(COL_R + 0.09, CEIL_Y - 0.3), Vector2(COL_R + 0.11, CEIL_Y - 0.2), Vector2(COL_R + 0.02, CEIL_Y - 0.1)], 24)
	s.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	s.torus(COL_R + 0.1, 0.026, CEIL_Y - 0.3, 24, 3)
	for k in 8:
		var a := TAU * (float(k) + 0.5) / 8.0
		var d := _dir(a)
		var side := Vector3.UP.cross(d).normalized()
		var bas := Basis(side, Vector3.UP, d)
		s.paint(pal[5], G.PAINT)
		s.box(Transform3D(bas, d * (COL_R - 0.04) + Vector3(0, DECK_TOP + (h + 0.1) * 0.5, 0)), Vector3(w + 0.02, h + 0.1, 0.08))   # (up into the ceiling)
		# the face: pilasters, frames, keystones, rails and dado, carved and gilded by the shader
		var o := d * (COL_R + 0.006)
		var y0 := DECK_TOP + 0.22
		var y1 := CEIL_Y - 0.36
		s.paint(pal[5], G.ORNATE, 0.0, G.ORN_COLUMN)
		s.quad_uv(o - side * w * 0.5 + Vector3(0, y0, 0), o + side * w * 0.5 + Vector3(0, y0, 0), o + side * w * 0.5 + Vector3(0, y1, 0),
				o - side * w * 0.5 + Vector3(0, y1, 0), d, Vector2(-w * 0.5, y0 - DECK_TOP), Vector2(w * 0.5, y0 - DECK_TOP),
				Vector2(w * 0.5, y1 - DECK_TOP), Vector2(-w * 0.5, y1 - DECK_TOP))
		# two panels a face: mirror over picture or picture over mirror, arched at the top
		for tier in 2:
			var py := DECK_TOP + (0.5 if tier == 0 else 2.0)
			var ph := 1.3 if tier == 0 else 1.15
			var pw := w - 0.16
			var mirror := (k + tier) % 2 == 0
			var po := d * (COL_R + 0.014) + Vector3(0, py, 0)
			if mirror:
				s.paint(Color(0.78, 0.82, 0.86), G.MIRROR)
			else:
				s.paint(Color.WHITE, G.PICTURE, 0.0, float((k / 2 + tier) % 2))
			var outline := [Vector2(-pw * 0.5, 0.0), Vector2(pw * 0.5, 0.0), Vector2(pw * 0.5, ph - pw * 0.5)]
			for q in range(1, 6):
				var t := PI * float(q) / 6.0
				outline.append(Vector2(cos(t) * pw * 0.5, ph - pw * 0.5 + sin(t) * pw * 0.5))
			outline.append(Vector2(-pw * 0.5, ph - pw * 0.5))
			_panel(s, po, side, Vector3.UP, d, outline, ph)


# A flat panel (its own UVs 0..1 across and up, for the picture shader), facing `n`.
static func _panel(s: G, o: Vector3, u: Vector3, v: Vector3, n: Vector3, outline: Array, ph: float) -> void:
	var mid := Vector2(0.0, ph * 0.45)
	var pw := 0.0
	for p: Vector2 in outline:
		pw = maxf(pw, absf(p.x) * 2.0)
	var uvof := func(p: Vector2) -> Vector2: return Vector2(p.x / pw + 0.5, p.y / ph)
	for i in outline.size():
		var p0: Vector2 = outline[i]
		var p1: Vector2 = outline[(i + 1) % outline.size()]
		s.tri(o + u * mid.x + v * mid.y, o + u * p0.x + v * p0.y, o + u * p1.x + v * p1.y, n, n, n,
				uvof.call(mid), uvof.call(p0), uvof.call(p1))


static func _canopy(s: G, pal: Array) -> void:
	# the ceiling: sixteen sectors from inside the column out to the rounding board; in each a coffer (carved and
	# gilded by the shader: a beaded frame, a gilt line, a rosette, the lamp's glow), a red lamp; cream beams under
	# the joins edged with gilt pearls; gilt ropes round the inner and outer edges
	for k in 16:
		var a0 := TAU * float(k) / 16.0
		var a1 := TAU * float(k + 1) / 16.0
		s.paint(pal[3], G.LIT)
		s.quad(_dir(a0) * CEIL_IN + Vector3(0, _ceil_y(CEIL_IN), 0), _dir(a1) * CEIL_IN + Vector3(0, _ceil_y(CEIL_IN), 0),
				_dir(a1) * (RB - 0.01) + Vector3(0, CEIL_Y, 0), _dir(a0) * (RB - 0.01) + Vector3(0, CEIL_Y, 0), Vector3.DOWN)
		# the coffer: a trapezoid along the sector's middle line, 1.3 m out to 3.85 m, half width 0.19 m to 0.64 m (as
		# the shader's coffer wants; its UVs in metres so the carving stays true across both triangles)
		var dm := _dir((a0 + a1) * 0.5)
		var sd := Vector3.UP.cross(dm).normalized()
		var on := func(r: float, x: float) -> Vector3:
			var p := dm * r + sd * x
			return p + Vector3(0, _ceil_y(r / cos(PI / 16.0)) - 0.017, 0)
		s.paint(pal[4], G.ORNATE, 0.0, G.ORN_COFFER)
		s.quad_uv(on.call(1.3, -0.19), on.call(1.3, 0.19), on.call(3.85, 0.64), on.call(3.85, -0.64), Vector3.DOWN,
				Vector2(-0.19, 0), Vector2(0.19, 0), Vector2(0.64, 2.55), Vector2(-0.64, 2.55))
		var lamp: Vector3 = on.call(2.9, 0.0)
		s.paint(pal[8], G.BULB)
		s.ellipsoid(lamp + Vector3(0, -0.012, 0), Vector3(0.07, 0.045, 0.07), 2, 8)
	for k in 16:
		var d := _dir(TAU * float(k) / 16.0)
		var r0 := COL_R + 0.05
		var r1 := RB - 0.07
		var p0 := d * r0 + Vector3(0, _ceil_y(r0) - 0.04, 0)
		var p1 := d * r1 + Vector3(0, _ceil_y(r1) - 0.04, 0)
		var bas := Basis(d.cross(Vector3.UP).normalized(), Vector3.UP, -d).orthonormalized()
		s.paint(pal[3], G.LIT)
		s.box(Transform3D(bas, (p0 + p1) * 0.5), Vector3(0.09, 0.07, p0.distance_to(p1)))
		var sd := d.cross(Vector3.UP).normalized()
		s.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
		for e in [-1.0, 1.0]:
			s.tube(PackedVector3Array([p0 + sd * e * 0.045 + Vector3(0, -0.035, 0), p1 + sd * e * 0.045 + Vector3(0, -0.035, 0)]), [0.011], 3, false, false)
	s.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
	var inner := PackedVector3Array()
	var outer := PackedVector3Array()
	for k in 16:
		var d := _dir(TAU * (float(k) + 0.5) / 16.0)
		inner.append(d * 1.22 + Vector3(0, _ceil_y(1.22) - 0.02, 0))
		outer.append(d * 4.6 + Vector3(0, _ceil_y(4.6) - 0.025, 0))
	s.tube(inner, [0.02], 3, true)
	s.tube(outer, [0.025], 3, true)
	# the roof: sixteen stripes, a tent that bellies a little
	var prof := [Vector2(ROOF_R, ROOF_Y), Vector2(4.15, 4.64), Vector2(3.35, 4.96), Vector2(2.45, 5.3), Vector2(1.6, 5.6),
			Vector2(0.9, 5.83), Vector2(0.5, PEAK_Y)]
	for k in 16:
		var a0 := TAU * float(k) / 16.0
		var a1 := TAU * float(k + 1) / 16.0
		if k % 2 == 0:
			s.paint(pal[0], G.PAINT, 1.0, 1.0)
		else:
			s.paint(pal[1], G.PAINT)
		s.lathe(prof, 3, Vector3.ZERO, a0, a1, Vector3.UP)
	# the underside of the roof's overhang (over the rounding board, out to the roof's edge)
	s.paint(pal[1], G.PAINT)
	s.lathe([Vector2(4.5, ROOF_Y - 0.02), Vector2(ROOF_R, ROOF_Y - 0.02)], 48, Vector3.ZERO, 0.0, TAU, Vector3.DOWN)
	# gilt ribs down every seam, a gilt rope round the edge
	s.paint(GOLD, G.BRASS)
	for k in 16:
		var d := _dir(TAU * float(k) / 16.0)
		var pts := []
		for p: Vector2 in prof:
			pts.append(d * p.x + Vector3(0, p.y + 0.014, 0))
		s.tube(PackedVector3Array(pts), [0.026], 3, false, false)
	s.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
	s.torus(ROOF_R, 0.035, ROOF_Y, 32, 4)
	_board(s, pal)
	# the cupola, the orb, its halo and two little gilt wings
	s.paint(pal[1], G.PAINT)
	s.lathe([Vector2(0.0, PEAK_Y - 0.05), Vector2(0.52, PEAK_Y - 0.05), Vector2(0.52, PEAK_Y + 0.32), Vector2(0.46, PEAK_Y + 0.36)], 24)
	s.paint(pal[0], G.PAINT, 1.0, 1.0)
	s.lathe([Vector2(0.46, PEAK_Y + 0.36), Vector2(0.4, PEAK_Y + 0.48), Vector2(0.27, PEAK_Y + 0.58), Vector2(0.1, PEAK_Y + 0.63), Vector2(0.0, PEAK_Y + 0.64)], 24)
	s.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	s.torus(0.53, 0.025, PEAK_Y + 0.33, 24, 3)
	s.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
	s.torus(0.53, 0.02, PEAK_Y, 24, 3)
	s.paint(GOLD, G.BRASS)
	var fy := PEAK_Y + 0.62
	s.lathe([Vector2(0.0, fy), Vector2(0.06, fy), Vector2(0.03, fy + 0.18), Vector2(0.025, fy + 0.25), Vector2(0.0, fy + 0.27)], 10)
	s.ellipsoid(Vector3(0, fy + 0.4, 0), Vector3(0.14, 0.14, 0.14), 5, 10)
	s.lathe([Vector2(0.0, fy + 0.52), Vector2(0.025, fy + 0.52), Vector2(0.0, fy + 0.72)], 8)
	s.torus(0.2, 0.02, fy + 0.66, 20, 4)
	for side in [-1.0, 1.0]:
		_feather_wing(s, Vector3(0, fy + 0.42, side * 0.12), Vector3(0, 0, side), 0.26, GOLD, G.BRASS, false)


# The ceiling's height at a distance from the middle (it rises a little toward the column).
static func _ceil_y(r: float) -> float:
	return lerpf(CEIL_Y + 0.07, CEIL_Y, (r - CEIL_IN) / (RB - CEIL_IN))


# Facet k of the rounding board (between corners k and k + 1): [middle of its foot line at y 0, along it, out, half width].
static func _facet(k: int) -> Array:
	var v0 := _dir(TAU * float(k) / 16.0) * RB
	var v1 := _dir(TAU * float(k + 1) / 16.0) * RB
	var o := (v0 + v1) * 0.5
	return [o, (v1 - v0).normalized(), o.normalized(), v0.distance_to(v1) * 0.5]


# The rounding board under the roof's edge, as on a real carousel: sixteen facets (in the stripe colour: they take
# the piece's "color"), each a cream cartouche (ORNATE: carved and gilded by the shader, heaven's and hell's emblems
# by turns) under a band of bulbs; a bevelled mirror shield in a gilt frame on every corner, a fan cresting over it
# and a drop under it; on four facets a carved crest rising over the board (heaven's winged halo in a sunburst,
# hell's horned medallion between bat wings); gilt rope along the top, pearls under the band and along the foot.
static func _board(s: G, pal: Array) -> void:
	var top := PackedVector3Array()
	var band := PackedVector3Array()
	var foot := PackedVector3Array()
	for k in 16:
		var f := _facet(k)
		var o: Vector3 = f[0]
		var u: Vector3 = f[1]
		var d: Vector3 = f[2]
		var hw: float = f[3]
		var bas := Basis(u, Vector3.UP, d)
		s.paint(pal[0], G.PAINT, 1.0, 0.92)
		s.box(Transform3D(bas, o - d * 0.016 + Vector3.UP * (BOARD_LOW + BOARD_TOP) * 0.5), Vector3(hw * 2.0, BOARD_TOP - BOARD_LOW, 0.03))
		s.paint(pal[2], G.PAINT)
		s.box(Transform3D(bas, o + d * 0.004 + Vector3.UP * (BOARD_TOP - 0.01 - BAND * 0.5)), Vector3(hw * 2.0 - 0.01, BAND - 0.02, 0.012))
		var c := o + d * 0.007 + Vector3.UP * ((BOARD_LOW + BOARD_TOP - BAND) * 0.5)
		s.paint(pal[7], G.ORNATE, 0.0, G.ORN_BOARD_HEAVEN if k % 2 == 0 else G.ORN_BOARD_HELL)
		s.quad_uv(c - u * 0.78 - Vector3.UP * 0.28, c + u * 0.78 - Vector3.UP * 0.28, c + u * 0.78 + Vector3.UP * 0.28, c - u * 0.78 + Vector3.UP * 0.28, d,
				Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))
		if k % 4 == 0:
			_crest(s, o + d * (ROOF_R + 0.05 - o.length()) + Vector3.UP * (ROOF_Y - 0.11), u, d, k % 8 == 4, pal)
		var v0 := o - u * hw
		top.append(v0 + d * 0.012 + Vector3(0, BOARD_TOP, 0))
		band.append(v0 + d * 0.012 + Vector3(0, BOARD_TOP - BAND, 0))
		foot.append(v0 + d * 0.006 + Vector3(0, BOARD_LOW, 0))
	s.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
	s.tube(top, [0.028], 4, true)
	s.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	s.tube(band, [0.012], 3, true)
	s.tube(foot, [0.018], 3, true)
	# the corners: a bevelled mirror in a gilt shield, a fan cresting over it, a drop under it
	var shield := [Vector2(0.0, 0.32), Vector2(0.065, 0.26), Vector2(0.115, 0.19), Vector2(0.125, 0.04), Vector2(0.1, -0.12),
			Vector2(0.06, -0.24), Vector2(0.0, -0.3), Vector2(-0.06, -0.24), Vector2(-0.1, -0.12), Vector2(-0.125, 0.04),
			Vector2(-0.115, 0.19), Vector2(-0.065, 0.26)]
	var fan := [Vector2(0.0, -0.02), Vector2(0.11, 0.02), Vector2(0.1, 0.08), Vector2(0.06, 0.13), Vector2(0.0, 0.16),
			Vector2(-0.06, 0.13), Vector2(-0.1, 0.08), Vector2(-0.11, 0.02)]
	for k in 16:
		var dv := _dir(TAU * float(k) / 16.0)
		var side := Vector3.UP.cross(dv).normalized()
		var c := dv * (RB + 0.03) + Vector3.UP * 3.93
		s.paint(GOLD, G.BRASS)
		s.card(c, side, Vector3.UP, shield, 0.03)
		s.card(c + Vector3.UP * 0.34 + dv * 0.008, side, Vector3.UP, fan, 0.018)
		s.ellipsoid(c + Vector3.UP * -0.34, Vector3(0.035, 0.05, 0.035), 2, 6)
		s.paint(Color(0.8, 0.84, 0.88), G.MIRROR)
		_panel(s, c + dv * 0.021 - Vector3.UP * 0.21, side, Vector3.UP, dv, shield.map(func(p: Vector2) -> Vector2: return p * 0.7 + Vector2(0, 0.21)), 0.434)


# A carved crest rising over a facet from `c` (its foot, on the board's face): `u` along the board, `d` out.
# Heaven: a sunburst, a gilt medallion with a painted sky, a halo over it, a feathered wing either side.
# Hell: a gilt medallion with a painted fire, ram's horns curling from it, a bat wing either side, a flame on top.
static func _crest(s: G, c: Vector3, u: Vector3, d: Vector3, hell: bool, _pal: Array) -> void:
	var m := c + Vector3.UP * 0.16
	var circle := func(r: float, n: int, cy: float) -> Array:
		var out := []
		for i in n:
			var t := TAU * float(i) / float(n)
			out.append(Vector2(cos(t) * r, cy + sin(t) * r))
		return out
	s.paint(GOLD, G.BRASS)
	if not hell:
		var star := []
		for i in 20:
			var t := PI * 0.5 + TAU * float(i) / 20.0
			var r := 0.3 if i % 2 == 0 else 0.17
			star.append(Vector2(cos(t) * r, sin(t) * r))
		s.card(m - d * 0.006, u, Vector3.UP, star, 0.014)
	s.card(m + d * 0.01, u, Vector3.UP, circle.call(0.16, 16, 0.0), 0.028)
	s.paint(Color.WHITE, G.PICTURE, 0.0, 1.0 if hell else 0.0)
	_panel(s, m + d * 0.031 - Vector3.UP * 0.125, u, Vector3.UP, d, circle.call(0.125, 14, 0.125), 0.25)
	for sd: float in [-1.0, 1.0]:
		if not hell:
			var wing_root := m + u * sd * 0.14 + d * 0.004
			_flat_wing(s, wing_root, u * sd, d, 0.42)
		else:
			# a bat's wing: the arm along the top, three finger tips, the membrane sagging in scallops between them
			var w := [Vector2(0.1, 0.05), Vector2(0.24, 0.17), Vector2(0.42, 0.25), Vector2(0.58, 0.3)]
			var tips := [Vector2(0.58, 0.3), Vector2(0.52, 0.02), Vector2(0.38, -0.1), Vector2(0.18, -0.12)]
			for i in tips.size() - 1:
				var a: Vector2 = tips[i]
				var bb: Vector2 = tips[i + 1]
				var sag := a.lerp(bb, 0.5).lerp(Vector2(0.3, 0.12), 0.35)
				w.append(sag)
				w.append(bb)
			s.paint(GOLD, G.BRASS)
			s.card(m + d * 0.002, u, Vector3.UP, w.map(func(p: Vector2) -> Vector2: return Vector2(p.x * sd, p.y)), 0.02)
			# its fingers, standing proud
			for t: Vector2 in tips.slice(1):
				s.tube(PackedVector3Array([m + u * sd * 0.12 + Vector3.UP * 0.07 + d * 0.014, m + u * sd * t.x + Vector3.UP * t.y + d * 0.014]), [0.012, 0.004], 3, false, false)
			# a ram's horn curling out of the medallion's top
			var horn := []
			var rad := []
			for i in 7:
				var t := float(i) / 6.0
				var th := PI * 0.55 - t * PI * 1.5
				var rr := 0.13 * (1.0 - 0.5 * t)
				horn.append(m + u * sd * (0.1 + 0.06 * t + cos(th) * rr * 0.6) + Vector3.UP * (0.14 + sin(th) * rr) + d * (0.03 + 0.03 * t))
				rad.append(lerpf(0.035, 0.008, t))
			s.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
			s.tube(G.spline(horn, 2), G.spline_radii(rad, 2), 5)
	if not hell:
		# the halo over the medallion, seen from the front as a ring tipped back
		var ring := PackedVector3Array()
		for i in 12:
			var t := TAU * float(i) / 12.0
			ring.append(m + Vector3.UP * (0.24 + sin(t) * 0.03) + u * cos(t) * 0.12 + d * (0.03 - sin(t) * 0.02))
		s.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
		s.tube(ring, [0.014], 3, true)
	else:
		var fl := []
		for i in 9:
			var t := PI * float(i) / 8.0
			var r := 0.12 if i % 2 == 0 else 0.065
			fl.append(Vector2(-cos(t) * r * 0.8, 0.14 + sin(t) * r))
		fl.append(Vector2(0.0, 0.12))
		s.paint(Color(0.9, 0.24, 0.05), G.ENAMEL)
		s.card(m + d * 0.03, u, Vector3.UP, fl, 0.016)


# A flat carved wing on the board's crests: rows of feathers (thick gilt card, scalloped), `along` = outward.
static func _flat_wing(s: G, root: Vector3, along: Vector3, _d: Vector3, span: float) -> void:
	var lead := [Vector2(0.0, 0.0), Vector2(0.15, 0.16), Vector2(0.38, 0.3), Vector2(0.66, 0.38), Vector2(1.0, 0.42)]
	var trail := [Vector2(1.0, 0.42), Vector2(0.86, 0.22), Vector2(0.68, 0.07), Vector2(0.46, -0.05), Vector2(0.22, -0.12), Vector2(0.04, -0.12)]
	var mid := Vector2(0.4, 0.15)
	var out := lead.duplicate()
	for i in trail.size() - 1:
		var a: Vector2 = trail[i]
		var b: Vector2 = trail[i + 1]
		var p := a.lerp(b, 0.5)
		out.append(p + (p - mid).normalized() * 0.05)
		out.append(b)
	out.remove_at(out.size() - 1)
	s.paint(GOLD, G.BRASS, 0.0, G.PAT_PLAIN)
	s.card(root, along * span, Vector3.UP * span, out, 0.04)


static func _poles(s: G, pal: Array) -> void:
	var top := _ceil_y(SLOT_R) + 0.01
	for i in SLOTS.size():
		if SLOTS[i][0] == "chariot":
			continue
		var d := _dir(TAU * float(i) / SLOTS.size())
		var at := d * SLOT_R
		s.paint(GOLD, G.TWIST)
		s.tube(PackedVector3Array([at + Vector3(0, DECK_TOP, 0), at + Vector3(0, top, 0)]), [0.032], 8, false, false)
		s.paint(GOLD, G.BRASS)
		s.lathe([Vector2(0.075, DECK_TOP), Vector2(0.045, DECK_TOP + 0.1), Vector2(0.034, DECK_TOP + 0.11)], 6, at)
		s.lathe([Vector2(0.034, top - 0.16), Vector2(0.045, top - 0.14), Vector2(0.06, top - 0.06), Vector2(0.085, top - 0.005)], 6, at)
		# a painted sleeve over the pole's foot (the skirt's colour), lipped in to the pole at its top
		s.paint(pal[2], G.PAINT)
		s.lathe([Vector2(0.045, DECK_TOP + 0.1), Vector2(0.052, DECK_TOP + 0.14), Vector2(0.052, DECK_TOP + 0.72), Vector2(0.034, DECK_TOP + 0.76)], 6, at)


# The bulbs, every one chasing round from the same clock: along the rounding board's band and foot, beside and under
# every mirror shield, along the ceiling's beams, round the column's cornice and its upper arches, up the roof ribs.
# [mesh, transforms, phases (a chase round the ring), triangles one].
static func _bulbs(c: Color) -> Array:
	var g := G.new()
	g.paint(c, G.BULB)
	g.ellipsoid(Vector3.ZERO, Vector3(0.033, 0.04, 0.033), 2, 4)
	var xfs := []
	var ph := []
	var put := func(p: Vector3, phase: float) -> void:
		xfs.append(Transform3D(Basis(), p))
		ph.append(phase)
	for k in 16:
		var d := _dir(TAU * float(k) / 16.0)
		put.call(d * 3.35 + Vector3(0, 4.96 + 0.05, 0), 0.0)
		put.call(d * 1.6 + Vector3(0, 5.6 + 0.05, 0), 0.5)
		var f := _facet(k)
		var o: Vector3 = f[0]
		var u: Vector3 = f[1]
		var fd: Vector3 = f[2]
		for q in 4:
			put.call(o + fd * 0.04 + u * (-0.63 + 0.42 * float(q)) + Vector3.UP * (BOARD_TOP - 0.01 - BAND * 0.5), float(q) / 4.0)
		for q in 3:
			put.call(o + fd * 0.02 + u * (-0.5 + 0.5 * float(q)) + Vector3.UP * (BOARD_LOW - 0.045), float(q) / 3.0)
		var side := Vector3.UP.cross(d).normalized()
		var sc := d * (RB + 0.05) + Vector3.UP * 3.93
		for e in [-1.0, 1.0]:
			put.call(sc + side * e * 0.165 + Vector3.UP * 0.04, 0.25 + e * 0.25)
		put.call(sc + Vector3.UP * -0.43, 0.75)
		for q in 2:
			var r := 2.1 + 1.3 * float(q)
			put.call(d * r + Vector3(0, _ceil_y(r) - 0.04 - 0.08, 0), float(q) / 2.0)
		var dc := _dir(TAU * (float(k) + 0.5) / 16.0)
		put.call(dc * (COL_R + 0.13) + Vector3(0, CEIL_Y - 0.36, 0), float(k % 2) / 2.0)
	var w := 2.0 * COL_R * tan(PI / 8.0)
	var pw := w - 0.16
	for k in 8:
		var d := _dir(TAU * (float(k) + 0.5) / 8.0)
		var side := Vector3.UP.cross(d).normalized()
		var ac := d * (COL_R + 0.04) + Vector3(0, DECK_TOP + 2.0 + 1.15 - pw * 0.5, 0)
		for q in 5:
			var t := PI * float(q) / 4.0
			put.call(ac + side * cos(t) * (pw * 0.5 + 0.075) + Vector3.UP * sin(t) * (pw * 0.5 + 0.075), float(q) / 5.0)
	return [g.commit(), xfs, ph, g.triangles()]


# ---------------------------------------------------------------- the figures (each faces +x; the pole is the y axis;
# +z is the outer side, the one riders see from outside)

static func _colours(name: String, look: int) -> Array:
	var c: Array = (COATS[name] as Array).duplicate()
	var t: Dictionary = TACK[look]
	if t.has(name):
		var o: Array = t[name]
		c[2] = o[0]
		c[5] = o[1]
		c[6] = o[2]
		if o.size() > 3:
			c[0] = o[3]
			c[7] = o[4]
	return c


static func _figure(kind: String, colours: String, look := 0) -> ArrayMesh:
	var key := "%s:%s:%d" % [kind, colours, look]
	if _figures.has(key):
		return _figures[key]
	var g := G.new()
	var c := _colours(colours, look) if COATS.has(colours) else []
	match kind:
		"winged": _horse(g, c, true)
		"horse": _horse(g, c, false)
		"goat": _goat(g, c)
		"dragon": _dragon(g, c)
		"elephant": _elephant(g, c)
		"chariot": _chariot(g, colours, look)
	var m := g.commit()
	m.set_meta("tris", g.triangles())
	_figures[key] = m
	return m


# Gilt collars where the pole comes out of the saddle and out of the belly.
static func _pole_collars(g: G, top: float, belly: float) -> void:
	g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	g.lathe([Vector2(0.034, top - 0.03), Vector2(0.056, top + 0.004), Vector2(0.034, top + 0.03)], 8)
	g.lathe([Vector2(0.034, belly + 0.03), Vector2(0.056, belly - 0.004), Vector2(0.034, belly - 0.035)], 8)


# A cut stone in a gilt bezel, its face looking along n.
static func _gem(g: G, p: Vector3, n: Vector3, r: float, col: Color) -> void:
	var keep := g.xf
	g.xf = keep * Transform3D(_bn(n), p)
	g.paint(GOLD, G.BRASS)
	g.lathe([Vector2(r * 1.4, -r * 0.1), Vector2(r * 1.05, r * 0.4)], 6)
	g.paint(col, G.JEWEL)
	g.ellipsoid(Vector3(0, r * 0.32, 0), Vector3(r, r * 0.6, r), 2, 6)
	g.xf = keep


# A tassel hanging from `top`: a gilt cap and a carved fringe.
static func _tassel(g: G, top: Vector3, col: Color, len := 0.085) -> void:
	var at := Vector3(top.x, 0.0, top.z)
	g.paint(GOLD, G.BRASS)
	g.lathe([Vector2(0.006, top.y + 0.004), Vector2(0.016, top.y - 0.018)], 5, at)
	g.paint(col, G.ENAMEL, 0.0, G.PAT_HAIR)
	var y0 := top.y - 0.018
	g.lathe([Vector2(0.016, y0), Vector2(0.023, y0 - len * 0.45), Vector2(0.021, y0 - len * 0.85), Vector2(0.0, y0 - len)], 5, at)


# The cross-section of a body loft at x: [middle y, half width, half height] (sections as given to G.loft).
static func _sec_at(secs: Array, x: float) -> Array:
	var n := secs.size()
	for i in n - 1:
		var a: Vector3 = secs[i][0]
		var b: Vector3 = secs[i + 1][0]
		if x <= b.x or i == n - 2:
			var t := clampf((x - a.x) / maxf(b.x - a.x, 0.0001), 0.0, 1.0)
			return [lerpf(a.y, b.y, t), lerpf(secs[i][1], secs[i + 1][1], t), lerpf(secs[i][2], secs[i + 1][2], t)]
	return [0.0, 0.1, 0.1]


# A quilted blanket draped over a body loft (squ as the loft's) from x0 to x1, `off` clear of it, hanging `drop`
# radians down from the top each way (a Callable of 0..1 along it: pi/2 reaches the widest). A gilt beaded hem and
# edges; tassels on the hems, `per_side` each side. Returns the top of the blanket at x = `seat_x`.
static func _blanket(g: G, secs: Array, squ: float, x0: float, x1: float, drop: Callable, off: float, col: Color,
		seat_x: float, per_side := 0, tassels := TASSELS, cols := 6, rows := 8) -> float:
	var e := 2.0 / squ
	var grid := []
	var hem_l := []
	var hem_r := []
	for i in cols:
		var x := lerpf(x0, x1, float(i) / float(cols - 1))
		var sec := _sec_at(secs, x)
		var ph: float = drop.call(float(i) / float(cols - 1))
		var row := PackedVector3Array()
		for j in rows:
			var a := lerpf(-ph, ph, float(j) / float(rows - 1))
			var ca := cos(a)
			var sa := sin(a)
			row.append(Vector3(x, float(sec[0]) + signf(ca) * pow(absf(ca), e) * (float(sec[2]) + off),
					signf(sa) * pow(absf(sa), e) * (float(sec[1]) + off)))
		grid.append(row)
		hem_l.append(row[0])
		hem_r.append(row[rows - 1])
	g.paint(col, G.ENAMEL, 0.0, G.PAT_QUILT)
	g.grid(grid, false, false, false, Vector3.UP)
	g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	g.tube(PackedVector3Array(hem_l), [0.012], 3, false, false)
	g.tube(PackedVector3Array(hem_r), [0.012], 3, false, false)
	g.tube(grid[0], [0.01], 3, false, false)
	g.tube(grid[cols - 1], [0.01], 3, false, false)
	for i in per_side:
		var t := (float(i) + 0.5) / float(per_side) * float(cols - 1)
		var k := clampi(int(round(t)), 0, cols - 1)
		var hl: Vector3 = hem_l[k]
		var hr: Vector3 = hem_r[k]
		_tassel(g, hl + Vector3(0, -0.005, 0), tassels[(i * 2) % tassels.size()])
		_tassel(g, hr + Vector3(0, -0.005, 0), tassels[(i * 2 + 1) % tassels.size()])
	var s := _sec_at(secs, seat_x)
	return float(s[0]) + float(s[2]) + off


# A carved saddle at (x, y = the blanket's top), `w` its half width: seat, cantle behind, pommel in front (the
# pole comes up through the seat's front), a gilt rim of pearls; stirrups hanging `hang` out either side.
static func _saddle(g: G, x: float, y: float, w: float, col: Color, hang: float) -> void:
	g.paint(col, G.ENAMEL)
	g.ellipsoid(Vector3(x, y + 0.012, 0), Vector3(0.19, 0.03, w), 3, 10)
	# a rolled cantle behind (a carved scroll at each end) and a round pommel in front
	g.ellipsoid(Vector3(x - 0.165, y + 0.035, 0), Vector3(0.04, 0.045, w * 0.86), 3, 8)
	g.paint(GOLD, G.BRASS)
	for sd: float in [-1.0, 1.0]:
		g.ellipsoid(Vector3(x - 0.165, y + 0.035, sd * w * 0.86), Vector3(0.03, 0.03, 0.012), 2, 6)
	g.paint(col, G.ENAMEL)
	g.ellipsoid(Vector3(x + 0.165, y + 0.035, 0), Vector3(0.045, 0.045, 0.06), 3, 8)
	g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	var rim := PackedVector3Array()
	for i in 12:
		var t := TAU * float(i) / 12.0
		rim.append(Vector3(x + cos(t) * 0.19, y + 0.012, sin(t) * w))
	g.tube(rim, [0.01], 3, true)
	if hang > 0.0:
		for sd: float in [-1.0, 1.0]:
			var p0 := Vector3(x + 0.02, y + 0.005, sd * w * 0.95)
			var p1 := Vector3(x + 0.03, y - 0.3, sd * hang)
			g.paint(col.darkened(0.2), G.ENAMEL)
			g.tube(PackedVector3Array([p0, p1]), [0.008], 3, false, false)
			g.paint(GOLD, G.BRASS)
			g.tube(PackedVector3Array([p1, p1 + Vector3(0.045, -0.035, 0), p1 + Vector3(0.04, -0.085, 0), p1 + Vector3(-0.04, -0.085, 0), p1 + Vector3(-0.045, -0.035, 0)]), [0.007], 3, true)


# A row of points round a loft's section (for straps, collars and bands): the section at centre c, half sizes hw, hh,
# `n` points from angle a0 to a1 (0 = top, pi/2 = +z side), pushed `out` clear; `up` the section's up, `side` its side.
static func _round(c: Vector3, side: Vector3, up: Vector3, hw: float, hh: float, a0: float, a1: float, n: int, out: float) -> PackedVector3Array:
	var pts := PackedVector3Array()
	for i in n:
		var a := lerpf(a0, a1, float(i) / float(n - 1)) if n > 1 else a0
		pts.append(c + up * cos(a) * (hh + out) + side * sin(a) * (hw + out))
	return pts


# A head as a loft along a straight line from `p0` (its back) to `p1` (the tip): stations [t, toward the jaw, half
# width, half depth]; the jaw side is the one away from `brow`. Returns [centre, half width, half depth, brow] per station.
static func _head(g: G, p0: Vector3, p1: Vector3, brow: Vector3, stations: Array, segs: int, squ: float) -> Array:
	var ax := p1 - p0
	var up := (brow - ax.normalized() * brow.dot(ax.normalized())).normalized()
	var secs := []
	for st: Array in stations:
		secs.append([p0 + ax * float(st[0]) - up * float(st[1]), st[2], st[3], up])
	g.loft(secs, segs, squ)
	return secs


# A leg through its joints (`pts`, radii per joint), its last span a hoof (or a claw) of another colour.
static func _leg(g: G, pts: Array, radii: Array, coat: Color, hoof: Color, hoof_f := G.ENAMEL, sides := 7, pat := G.PAT_PLAIN) -> void:
	var n := pts.size()
	g.paint(coat, G.ENAMEL, 0.0, pat)
	g.tube(PackedVector3Array(pts.slice(0, n - 1)), radii.slice(0, n - 1), sides, false, false)
	g.paint(hoof, hoof_f)
	var a: Vector3 = pts[n - 2]
	var b: Vector3 = pts[n - 1]
	g.tube(PackedVector3Array([a.lerp(b, 0.2), b]), [float(radii[n - 2]) * 1.06, float(radii[n - 2]) * 1.3], sides)


# A carved wing, as on a real carousel: a scalloped board of flight feathers swept up and back, a smaller board of
# coverts laid on it (carved feathers in the shader), a gilt roll along the leading edge. `out` = which side.
static func _feather_wing(g: G, root: Vector3, out: Vector3, span: float, col: Color, fin := G.ENAMEL, roll := true) -> void:
	var u := (Vector3(-0.9, 0.0, 0.0) + out * 0.38).normalized()        # back and a little out
	var v := (Vector3.UP + out * 0.32).normalized()                      # up and a little out
	var n := u.cross(v).normalized()
	if n.dot(out) < 0.0:
		n = -n
	var lead := [Vector2(0.0, 0.0), Vector2(0.06, 0.3), Vector2(0.17, 0.55), Vector2(0.34, 0.74), Vector2(0.56, 0.84), Vector2(0.82, 0.83)]
	var trail := [Vector2(0.82, 0.83), Vector2(0.74, 0.6), Vector2(0.64, 0.42), Vector2(0.51, 0.26), Vector2(0.36, 0.12), Vector2(0.2, 0.01), Vector2(0.06, -0.06)]
	for layer in 2:
		var k := 1.0 if layer == 0 else 0.6
		var outline := []
		for p: Vector2 in lead:
			outline.append(p * k)
		var mid := Vector2(0.36, 0.38) * k
		var tr: Array = trail if layer == 0 else trail.slice(1, trail.size())
		for i in tr.size() - 1:
			var a: Vector2 = tr[i] * k
			var b: Vector2 = tr[i + 1] * k
			var p := a.lerp(b, 0.5)
			outline.append(p + (p - mid).normalized() * 0.055 * k)
			outline.append(b)
		outline.remove_at(outline.size() - 1)
		var o := root + n * (0.0 if layer == 0 else span * 0.03)
		if fin == G.ENAMEL:
			g.paint(col if layer == 0 else col.darkened(0.05), G.ENAMEL, 0.0, G.PAT_FEATHER)
		else:
			g.paint(col, fin, 0.0, G.PAT_PLAIN)
		g.card(o, u * span, v * span, outline, span * 0.04 if layer == 0 else 0.0)
	if roll:
		g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
		var edge := PackedVector3Array()
		for p: Vector2 in lead:
			edge.append(root + (u * p.x + v * p.y) * span + n * span * 0.02)
		g.tube(edge, [span * 0.032], 4)


static func _horse(g: G, c: Array, winged: bool) -> void:
	var coat: Color = c[0]
	var mane: Color = c[1]
	var saddle: Color = c[2]
	var hoof: Color = c[3]
	var hoof_f := G.BRASS if hoof == GOLD else G.ENAMEL
	g.paint(coat, G.ENAMEL)
	# body: rump to chest, deeper than wide, a carved shoulder and haunch on each side
	var body := [[Vector3(-0.57, 0.05, 0), 0.05, 0.06], [Vector3(-0.53, 0.04, 0), 0.12, 0.15], [Vector3(-0.45, 0.03, 0), 0.163, 0.195],
			[Vector3(-0.33, 0.02, 0), 0.178, 0.208], [Vector3(-0.18, 0.0, 0), 0.172, 0.198], [Vector3(-0.02, -0.02, 0), 0.168, 0.193],
			[Vector3(0.14, -0.01, 0), 0.172, 0.198], [Vector3(0.28, 0.02, 0), 0.176, 0.205], [Vector3(0.39, 0.05, 0), 0.16, 0.19],
			[Vector3(0.47, 0.08, 0), 0.11, 0.14], [Vector3(0.51, 0.1, 0), 0.04, 0.06]]
	g.loft(body, 12, 2.3)
	for sd: float in [-1.0, 1.0]:
		g.ellipsoid(Vector3(0.3, 0.04, sd * 0.07), Vector3(0.13, 0.15, 0.11), 3, 8, Basis(Vector3.BACK, -0.35))
		g.ellipsoid(Vector3(-0.38, 0.0, sd * 0.075), Vector3(0.15, 0.16, 0.11), 3, 8, Basis(Vector3.BACK, 0.3))
	# neck, arched, deep front to back
	var neck := [[Vector3(0.26, 0.1, 0), 0.13, 0.17], [Vector3(0.37, 0.26, 0), 0.112, 0.145], [Vector3(0.46, 0.42, 0), 0.092, 0.115],
			[Vector3(0.53, 0.55, 0), 0.076, 0.094], [Vector3(0.575, 0.65, 0), 0.06, 0.075], [Vector3(0.6, 0.72, 0), 0.047, 0.055]]
	g.loft(neck, 12, 2.1)
	# head: poll to muzzle, the jowl deep and round, a flat brow, the nose a little dished, the muzzle flaring
	var p0 := Vector3(0.59, 0.73, 0)
	var p1 := Vector3(0.88, 0.43, 0)
	var head := _head(g, p0, p1, Vector3(0.7, 0.7, 0), [[0.0, 0.0, 0.045, 0.05], [0.1, 0.03, 0.066, 0.086], [0.27, 0.04, 0.072, 0.097],
			[0.44, 0.02, 0.06, 0.072], [0.62, 0.004, 0.049, 0.058], [0.8, 0.0, 0.052, 0.058], [0.93, 0.0, 0.046, 0.05], [1.0, 0.0, 0.024, 0.026]], 12, 2.4)
	var ax := (p1 - p0).normalized()
	var brow: Vector3 = head[0][3]
	var side := Vector3.BACK
	for sd: float in [-1.0, 1.0]:
		# a glass eye, nostrils, a pricked ear
		var e: Array = head[2]
		_eye(g, (e[0] as Vector3) + brow * 0.03 + side * sd * (float(e[1]) * 0.9), side * sd + brow * 0.25 + ax * 0.2, 0.017)
		var m: Array = head[6]
		g.paint(Color(0.12, 0.06, 0.06), G.ENAMEL)
		g.ellipsoid((m[0] as Vector3) + side * sd * float(m[1]) * 0.62 + brow * 0.012 + ax * 0.02, Vector3(0.012, 0.009, 0.008), 2, 5)
		g.paint(coat, G.ENAMEL)
		var eb := p0 + brow * 0.035 + side * sd * 0.032
		g.tube(PackedVector3Array([eb, eb + brow * 0.05 - ax * 0.015 + side * sd * 0.008, eb + brow * 0.085 - ax * 0.03 + side * sd * 0.012]), [0.021, 0.016, 0.002], 5)
	# mane: a carved mass lying over the crest of the neck and falling down its outer side (the side riders see),
	# thickest in its middle, its lower edge waved into locks that sweep back; strands carved down it; a forelock
	g.paint(mane, G.ENAMEL, 0.0, G.PAT_HAIR)
	var mane_rows := []
	for r in 6:
		mane_rows.append(PackedVector3Array())
	for j in 9:
		var s := lerpf(0.6, float(neck.size() - 1), float(j) / 8.0)
		var i0 := mini(int(s), neck.size() - 2)
		var f := s - float(i0)
		var cn := (neck[i0][0] as Vector3).lerp(neck[i0 + 1][0], f)
		var tn := ((neck[i0 + 1][0] as Vector3) - (neck[i0][0] as Vector3)).normalized()
		var upv := Vector3(-tn.y, tn.x, 0.0)
		var hw := lerpf(neck[i0][1], neck[i0 + 1][1], f)
		var hh := lerpf(neck[i0][2], neck[i0 + 1][2], f)
		var low := 1.05 + 0.32 * absf(sin(PI * float(j) / 8.0 * 3.5)) - 0.25 * float(j) / 8.0
		for r in 6:
			var u := float(r) / 5.0
			var a := lerpf(-0.3, low, u)
			var out := 0.004 + 0.034 * pow(sin(PI * minf(u * 1.15, 1.0)), 0.7)
			var p := cn + upv * cos(a) * (hh + out) + Vector3.BACK * sin(a) * (hw + out) - tn * 0.045 * u * u
			var row: PackedVector3Array = mane_rows[r]
			row.append(p)
			mane_rows[r] = row
	g.grid(mane_rows, false, false, false, Vector3.BACK)
	var fl := p0 + brow * 0.045
	g.tube(G.spline([fl - ax * 0.01, fl + ax * 0.07 + brow * 0.012 + side * 0.02, fl + ax * 0.15 + brow * -0.005 + side * 0.03], 2), [0.022, 0.024, 0.018, 0.01, 0.003], 4)
	# tail: a flowing carved tail in two locks
	g.tube(G.spline([Vector3(-0.54, 0.07, 0), Vector3(-0.66, 0.02, 0.02), Vector3(-0.75, -0.14, 0.04), Vector3(-0.77, -0.32, 0.03), Vector3(-0.71, -0.46, 0.0)], 2),
			G.spline_radii([0.04, 0.055, 0.05, 0.035, 0.008], 2), 5)
	g.tube(G.spline([Vector3(-0.67, 0.0, 0.0), Vector3(-0.74, -0.1, -0.045), Vector3(-0.72, -0.24, -0.06), Vector3(-0.64, -0.31, -0.05)], 2),
			G.spline_radii([0.03, 0.032, 0.022, 0.004], 2), 4)
	# legs: a jumper's pose (front legs tucked, one higher; hind legs reaching back), carved joints
	_leg(g, [Vector3(0.31, 0.0, 0.1), Vector3(0.35, -0.15, 0.105), Vector3(0.43, -0.26, 0.11), Vector3(0.5, -0.33, 0.11), Vector3(0.48, -0.42, 0.11),
			Vector3(0.44, -0.5, 0.11), Vector3(0.455, -0.535, 0.11), Vector3(0.49, -0.6, 0.11)], [0.08, 0.06, 0.047, 0.045, 0.034, 0.036, 0.032, 0.03], coat, hoof, hoof_f)
	_leg(g, [Vector3(0.3, 0.0, -0.1), Vector3(0.33, -0.17, -0.105), Vector3(0.38, -0.3, -0.11), Vector3(0.41, -0.4, -0.11), Vector3(0.39, -0.52, -0.11),
			Vector3(0.37, -0.62, -0.11), Vector3(0.385, -0.66, -0.11), Vector3(0.405, -0.725, -0.11)], [0.08, 0.06, 0.047, 0.045, 0.034, 0.036, 0.032, 0.03], coat, hoof, hoof_f)
	for sd: float in [-1.0, 1.0]:
		var z := sd * 0.1
		var r := 0.04 if sd > 0.0 else 0.0
		_leg(g, [Vector3(-0.36, -0.02, z), Vector3(-0.3, -0.2, z * 1.04), Vector3(-0.38, -0.3, z * 1.08), Vector3(-0.52 - r, -0.36, z * 1.1), Vector3(-0.58 - r, -0.5, z * 1.1),
				Vector3(-0.62 - r, -0.6, z * 1.1), Vector3(-0.64 - r, -0.64, z * 1.1), Vector3(-0.67 - r, -0.71, z * 1.1)], [0.1, 0.075, 0.06, 0.044, 0.034, 0.036, 0.032, 0.03], coat, hoof, hoof_f)
	# a quilted blanket under a carved saddle, stirrups, a jewelled breast collar, a bridle with jewelled rosettes
	var top := _blanket(g, body, 2.3, -0.28, 0.18, func(t: float) -> float: return lerpf(1.45, 1.95, sin(PI * t)), 0.012, c[5], -0.06)
	_saddle(g, -0.06, top, 0.15, saddle, 0.2)
	# (the breast collar: round the chest, its ends rising over the shoulders to the blanket's front corners)
	var bc := _round(Vector3(0.3, 0.0, 0), Vector3.BACK, Vector3(1.0, 0.15, 0).normalized(), 0.17, 0.19, -1.5, 1.5, 9, 0.008)
	var strap := PackedVector3Array()
	strap.append(Vector3(0.17, 0.13, -0.15))
	strap.append(Vector3(0.25, 0.07, -0.2))
	strap.append_array(bc)
	strap.append(Vector3(0.25, 0.07, 0.2))
	strap.append(Vector3(0.17, 0.13, 0.15))
	g.paint(saddle, G.ENAMEL)
	g.tube(strap, [0.013], 4)
	for k in [2, 4, 6]:
		var q: Vector3 = bc[k]
		_gem(g, q + (q - Vector3(0.3, 0.0, 0)).normalized() * 0.012, q - Vector3(0.3, 0.0, 0), 0.018, c[6])
	var nb: Array = head[5]
	var ring := _round(nb[0], Vector3.BACK, brow, nb[1], nb[2], 0.0, TAU * 0.9, 9, 0.006)
	g.paint(saddle, G.ENAMEL)
	g.tube(ring, [0.009], 3, true)
	for sd: float in [-1.0, 1.0]:
		var cheek := (nb[0] as Vector3) + Vector3.BACK * sd * (float(nb[1]) + 0.006)
		var behind := p0 + brow * 0.02 + Vector3.BACK * sd * 0.05 - ax * 0.01
		g.paint(saddle, G.ENAMEL)
		g.tube(PackedVector3Array([cheek, cheek.lerp(behind, 0.5) + Vector3.BACK * sd * 0.012, behind]), [0.008], 3, false, false)
		_gem(g, cheek.lerp(behind, 0.55) + Vector3.BACK * sd * 0.022, Vector3.BACK * sd, 0.014, c[6])
		g.paint(GOLD, G.BRASS)
		g.tube(G.spline([cheek - ax * 0.01, Vector3(0.62, 0.35, sd * 0.13), Vector3(0.42, 0.26, sd * 0.15), Vector3(0.12, top + 0.06, sd * 0.07)], 2), [0.007], 3, false, false)
	g.paint(saddle, G.ENAMEL)
	g.tube(_round(p0 + ax * 0.06, Vector3.BACK, brow, 0.05, 0.06, -1.5, 1.5, 5, 0.004), [0.008], 3, false, false)
	_pole_collars(g, top + 0.04, -0.2)
	if winged:
		for sd: float in [-1.0, 1.0]:
			_feather_wing(g, Vector3(0.2, top - 0.02, sd * 0.15), Vector3(0, 0, sd), 0.58, c[4])


# A glass eye: dark and glossy, a carved lid over it.
static func _eye(g: G, p: Vector3, n: Vector3, r: float) -> void:
	g.paint(EYE, G.JEWEL)
	g.ellipsoid(p, Vector3(r, r * 0.55, r * 0.85), 2, 6, _bn(n))


static func _goat(g: G, c: Array) -> void:
	var coat: Color = c[0]
	g.paint(coat, G.ENAMEL)
	var body := [[Vector3(-0.47, 0.06, 0), 0.05, 0.06], [Vector3(-0.43, 0.04, 0), 0.13, 0.15], [Vector3(-0.31, 0.01, 0), 0.168, 0.18],
			[Vector3(-0.1, -0.01, 0), 0.172, 0.18], [Vector3(0.1, 0.0, 0), 0.17, 0.19], [Vector3(0.27, 0.05, 0), 0.15, 0.18],
			[Vector3(0.36, 0.1, 0), 0.1, 0.13], [Vector3(0.41, 0.14, 0), 0.04, 0.05]]
	g.loft(body, 12, 2.2)
	g.loft([[Vector3(0.23, 0.12, 0), 0.12, 0.15], [Vector3(0.34, 0.27, 0), 0.095, 0.12], [Vector3(0.42, 0.42, 0), 0.075, 0.09], [Vector3(0.46, 0.5, 0), 0.05, 0.06]], 10)
	# a long narrow head with a roman nose; glowing eyes; ears out sideways; a carved beard
	g.paint(coat, G.ENAMEL)
	var p0 := Vector3(0.44, 0.55, 0)
	var p1 := Vector3(0.71, 0.29, 0)
	var head := _head(g, p0, p1, Vector3(0.7, 0.7, 0), [[0.0, 0.0, 0.05, 0.05], [0.15, 0.015, 0.072, 0.075], [0.4, 0.01, 0.06, 0.065],
			[0.7, 0.0, 0.046, 0.054], [0.9, 0.0, 0.04, 0.042], [1.0, 0.0, 0.02, 0.022]], 10, 2.3)
	var ax := (p1 - p0).normalized()
	var brow: Vector3 = head[0][3]
	for sd: float in [-1.0, 1.0]:
		var e: Array = head[1]
		g.paint(Color(1.0, 0.45, 0.08), G.BULB)
		g.ellipsoid((e[0] as Vector3) + brow * 0.028 + Vector3.BACK * sd * float(e[1]) * 0.82, Vector3(0.018, 0.013, 0.01), 2, 6)
		g.paint(coat, G.ENAMEL)
		g.tube(PackedVector3Array([Vector3(0.5, 0.53, sd * 0.05), Vector3(0.49, 0.5, sd * 0.13), Vector3(0.5, 0.47, sd * 0.17)]), [0.03, 0.025, 0.005], 5)
		# gilt ram's horns curling back and down round the ears, ridged
		var horn := []
		var rad := []
		for k in 9:
			var t := float(k) / 8.0
			var th := PI * 0.4 + t * PI * 1.6
			var rr := 0.11 * (1.0 - 0.45 * t)
			horn.append(Vector3(0.45 + cos(th) * rr, 0.5 + sin(th) * rr, sd * (0.05 + 0.11 * t)))
			rad.append(lerpf(0.044, 0.01, t))
		g.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
		g.tube(PackedVector3Array(horn), rad, 6)
	g.paint(c[1], G.ENAMEL, 0.0, G.PAT_HAIR)
	g.tube(G.spline([Vector3(0.64, 0.31, 0), Vector3(0.635, 0.22, 0), Vector3(0.6, 0.13, 0)], 2), [0.03, 0.026, 0.018, 0.01, 0.003], 5)
	# legs (a prancing goat's thinner legs, gilt hooves) and a short tail flicked up
	_leg(g, [Vector3(0.27, 0.0, 0.09), Vector3(0.3, -0.18, 0.095), Vector3(0.38, -0.28, 0.1), Vector3(0.43, -0.32, 0.1), Vector3(0.39, -0.44, 0.1),
			Vector3(0.37, -0.5, 0.1), Vector3(0.4, -0.57, 0.1)], [0.065, 0.045, 0.034, 0.033, 0.026, 0.026, 0.024], coat, GOLD, G.BRASS, 6)
	_leg(g, [Vector3(0.25, 0.0, -0.09), Vector3(0.28, -0.2, -0.095), Vector3(0.33, -0.36, -0.1), Vector3(0.35, -0.42, -0.1), Vector3(0.31, -0.58, -0.1),
			Vector3(0.31, -0.62, -0.1), Vector3(0.33, -0.68, -0.1)], [0.065, 0.045, 0.034, 0.033, 0.026, 0.026, 0.024], coat, GOLD, G.BRASS, 6)
	for sd: float in [-1.0, 1.0]:
		var z := sd * 0.09
		_leg(g, [Vector3(-0.3, -0.02, z), Vector3(-0.25, -0.2, z * 1.05), Vector3(-0.33, -0.3, z * 1.1), Vector3(-0.47, -0.36, z * 1.1), Vector3(-0.52, -0.56, z * 1.1),
				Vector3(-0.53, -0.6, z * 1.1), Vector3(-0.56, -0.66, z * 1.1)], [0.085, 0.06, 0.045, 0.032, 0.026, 0.026, 0.024], coat, GOLD, G.BRASS, 6)
	g.paint(c[1], G.ENAMEL, 0.0, G.PAT_HAIR)
	g.tube(G.spline([Vector3(-0.44, 0.08, 0), Vector3(-0.5, 0.16, 0), Vector3(-0.52, 0.25, 0)], 2), [0.035, 0.032, 0.026, 0.014, 0.003], 5)
	# a quilted blanket and a carved saddle; a spiked gilt collar with stones
	var top := _blanket(g, body, 2.2, -0.26, 0.16, func(t: float) -> float: return lerpf(1.5, 1.95, sin(PI * t)), 0.012, c[5], -0.06)
	_saddle(g, -0.06, top, 0.14, c[2], 0.0)
	var cr := _round(Vector3(0.33, 0.26, 0), Vector3.BACK, Vector3(-0.82, 0.57, 0).normalized(), 0.1, 0.125, PI, PI + TAU * 11.0 / 12.0, 12, 0.008)
	g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	g.tube(cr, [0.018], 4, true)
	for k in [2, 4, 6, 8]:
		var q: Vector3 = cr[k]
		var o := (q - Vector3(0.33, 0.26, 0)).normalized()
		g.paint(GOLD, G.BRASS)
		g.tube(PackedVector3Array([q, q + o * 0.05]), [0.012, 0.001], 4)
	_gem(g, cr[0] + Vector3(0.82, -0.57, 0) * 0.012, Vector3(0.82, -0.57, 0), 0.02, c[6])
	_pole_collars(g, top + 0.04, -0.18)


static func _dragon(g: G, c: Array) -> void:
	var body: Color = c[0]
	g.paint(body, G.ENAMEL, 0.0, G.PAT_SCALES)
	# one long loft from the tail's tip to the head's back, coiling a little
	var spine := [[Vector3(-0.98, -0.32, 0.06), 0.008, 0.01], [Vector3(-0.92, -0.18, 0.05), 0.03, 0.035], [Vector3(-0.78, -0.06, 0.02), 0.06, 0.06],
			[Vector3(-0.58, 0.0, 0), 0.1, 0.1], [Vector3(-0.36, 0.0, 0), 0.16, 0.16], [Vector3(-0.12, -0.02, 0), 0.18, 0.19],
			[Vector3(0.12, 0.0, 0), 0.17, 0.19], [Vector3(0.3, 0.1, 0), 0.13, 0.15], [Vector3(0.42, 0.27, 0), 0.095, 0.11],
			[Vector3(0.5, 0.44, 0), 0.08, 0.09], [Vector3(0.55, 0.58, 0), 0.075, 0.08], [Vector3(0.57, 0.64, 0), 0.05, 0.05]]
	g.loft(spine, 12, 2.0)
	# head: a broad skull to a blunt snout, a lower jaw dropped open, gilt horns back, glowing eyes
	g.paint(body, G.ENAMEL)
	var p0 := Vector3(0.53, 0.66, 0)
	var p1 := Vector3(0.92, 0.55, 0)
	var head := _head(g, p0, p1, Vector3(0.25, 0.97, 0), [[0.0, 0.0, 0.05, 0.05], [0.15, 0.0, 0.085, 0.072], [0.4, -0.005, 0.078, 0.06],
			[0.7, 0.0, 0.058, 0.045], [0.92, 0.0, 0.05, 0.038], [1.0, 0.0, 0.028, 0.02]], 10, 2.4)
	var brow: Vector3 = head[0][3]
	g.loft([[Vector3(0.6, 0.6, 0), 0.06, 0.03, brow], [Vector3(0.72, 0.52, 0), 0.055, 0.022, brow], [Vector3(0.84, 0.47, 0), 0.042, 0.018, brow], [Vector3(0.88, 0.46, 0), 0.02, 0.01, brow]], 8)
	g.paint(Color(0.55, 0.06, 0.08), G.ENAMEL)
	g.ellipsoid(Vector3(0.76, 0.53, 0), Vector3(0.1, 0.012, 0.04), 2, 8, Basis(Vector3.BACK, -0.2))
	for sd: float in [-1.0, 1.0]:
		g.paint(Color(1.0, 0.85, 0.2), G.BULB)
		g.ellipsoid(Vector3(0.68, 0.66, sd * 0.065), Vector3(0.022, 0.016, 0.012), 2, 6)
		g.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
		g.tube(G.spline([Vector3(0.6, 0.7, sd * 0.05), Vector3(0.54, 0.78, sd * 0.07), Vector3(0.44, 0.83, sd * 0.08)], 2), [0.026, 0.02, 0.014, 0.008, 0.002], 5)
		g.paint(Color(0.12, 0.04, 0.04), G.ENAMEL)
		g.ellipsoid(Vector3(0.9, 0.56, sd * 0.025), Vector3(0.01, 0.008, 0.007), 2, 5)
		g.paint(IVORY, G.ENAMEL)
		for k in 2:
			var tp := Vector3(0.82 - 0.08 * k, 0.535 - 0.02 * k, sd * (0.035 + 0.012 * k))
			g.tube(PackedVector3Array([tp, tp + Vector3(0.0, -0.035, 0)]), [0.008, 0.001], 4)
	# gilt spines down the back
	g.paint(GOLD, G.BRASS)
	for k in 7:
		var e: Array = spine[k + 2]
		var at: Vector3 = e[0]
		var hh: float = e[2]
		g.tube(PackedVector3Array([at + Vector3(0, hh * 0.8, 0), at + Vector3(-0.04, hh + 0.06, 0)]), [0.03 * (0.5 + hh * 3.0), 0.002], 4)
	# stubby legs with gilt claws
	for sd: float in [-1.0, 1.0]:
		_leg(g, [Vector3(0.18, -0.04, sd * 0.11), Vector3(0.22, -0.2, sd * 0.125), Vector3(0.32, -0.3, sd * 0.13), Vector3(0.38, -0.39, sd * 0.13), Vector3(0.43, -0.44, sd * 0.13)],
				[0.07, 0.05, 0.04, 0.032, 0.03], body, GOLD, G.BRASS, 6, G.PAT_SCALES)
		_leg(g, [Vector3(-0.3, -0.04, sd * 0.12), Vector3(-0.27, -0.24, sd * 0.13), Vector3(-0.44, -0.33, sd * 0.13), Vector3(-0.5, -0.45, sd * 0.13), Vector3(-0.55, -0.5, sd * 0.13)],
				[0.08, 0.055, 0.04, 0.032, 0.03], body, GOLD, G.BRASS, 6, G.PAT_SCALES)
	# bat wings: an arm and three fingers, the membrane two-sided between them
	for sd: float in [-1.0, 1.0]:
		var sh := Vector3(0.12, 0.16, sd * 0.14)
		var el := Vector3(0.02, 0.44, sd * 0.36)
		var wr := Vector3(-0.14, 0.62, sd * 0.44)
		var tips := [Vector3(-0.62, 0.58, sd * 0.5), Vector3(-0.56, 0.36, sd * 0.47), Vector3(-0.44, 0.18, sd * 0.38)]
		var hip := Vector3(-0.3, 0.12, sd * 0.14)
		g.paint(body, G.ENAMEL)
		g.tube(G.spline([sh, el, wr], 2), [0.04, 0.035, 0.03, 0.026, 0.022], 5)
		g.paint(GOLD, G.BRASS)
		for t: Vector3 in tips:
			g.tube(PackedVector3Array([wr, wr.lerp(t, 0.5) + Vector3(0, 0.03, 0), t]), [0.016, 0.011, 0.003], 4)
		g.paint(c[1], G.ENAMEL)
		g.two_sided = true
		var ring := [sh, el, wr] + tips + [hip]
		var mid := Vector3(-0.2, 0.36, sd * 0.33)
		var nn := (el - sh).cross(tips[1] - sh).normalized()
		for k in ring.size() - 1:
			var q0: Vector3 = ring[k]
			var q1: Vector3 = ring[k + 1]
			if k >= 3 and k < 5:
				var sag := q0.lerp(q1, 0.5).lerp(wr, 0.18)
				g.tri(mid, q0, sag, nn, nn, nn)
				g.tri(mid, sag, q1, nn, nn, nn)
			else:
				g.tri(mid, q0, q1, nn, nn, nn)
		g.tri(mid, hip, sh, nn, nn, nn)
		g.two_sided = false
	# a quilted blanket, a carved saddle, a jewelled gilt collar
	var top := _blanket(g, spine.slice(3, 9), 2.0, -0.32, 0.12, func(t: float) -> float: return lerpf(1.5, 1.9, sin(PI * t)), 0.012, c[5], -0.1)
	_saddle(g, -0.1, top, 0.14, c[2], 0.0)
	var cr := _round(Vector3(0.41, 0.26, 0), Vector3.BACK, Vector3(-0.83, 0.55, 0).normalized(), 0.1, 0.115, PI - 2.2, PI + 2.2, 9, 0.008)
	g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	g.tube(cr, [0.016], 4)
	for k in [2, 4, 6]:
		var q: Vector3 = cr[k]
		_gem(g, q, q - Vector3(0.41, 0.26, 0), 0.018, c[6])
	_pole_collars(g, top + 0.04, -0.21)


# The elephant (the map builder's photo of a real carousel's, as a reference for its spirit only): trunk raised and
# curling back, ivory tusks, great carved ears, a quilted blanket with a gilt hem and tassels, a carved saddle, a
# jewelled band round the neck and a gilt plate on the brow, one foreleg lifted; a painted sleeve round the pole
# under it, as on the real ones.
static func _elephant(g: G, c: Array) -> void:
	var coat: Color = c[0]
	g.paint(coat, G.ENAMEL)
	var body := [[Vector3(-0.5, 0.02, 0), 0.06, 0.07], [Vector3(-0.46, 0.02, 0), 0.17, 0.2], [Vector3(-0.36, 0.02, 0), 0.225, 0.255],
			[Vector3(-0.2, 0.02, 0), 0.25, 0.275], [Vector3(0.0, 0.03, 0), 0.255, 0.28], [Vector3(0.18, 0.06, 0), 0.25, 0.28],
			[Vector3(0.3, 0.09, 0), 0.225, 0.265], [Vector3(0.38, 0.12, 0), 0.18, 0.22], [Vector3(0.43, 0.15, 0), 0.1, 0.13]]
	g.loft(body, 14, 2.1)
	# the head: a broad dome on a short neck, two bosses on the brow, the trunk's root low in front
	g.loft([[Vector3(0.33, 0.24, 0), 0.15, 0.19], [Vector3(0.43, 0.29, 0), 0.165, 0.215], [Vector3(0.53, 0.32, 0), 0.155, 0.205],
			[Vector3(0.61, 0.3, 0), 0.12, 0.165], [Vector3(0.66, 0.25, 0), 0.07, 0.1]], 12, 2.2)
	for sd: float in [-1.0, 1.0]:
		g.ellipsoid(Vector3(0.56, 0.43, sd * 0.055), Vector3(0.075, 0.07, 0.07), 3, 8)
	# the trunk: down out of the face, then raised up in front and curling back at its tip
	var trunk := [Vector3(0.62, 0.22, 0), Vector3(0.71, 0.15, 0), Vector3(0.8, 0.17, 0), Vector3(0.86, 0.29, 0), Vector3(0.87, 0.45, 0),
			Vector3(0.83, 0.58, 0), Vector3(0.76, 0.63, 0)]
	g.paint(coat, G.ENAMEL, 0.0, G.PAT_WRINKLE)
	g.tube(G.spline(trunk, 2), G.spline_radii([0.08, 0.064, 0.052, 0.045, 0.038, 0.031, 0.024], 2), 7)
	g.paint(coat.darkened(0.35), G.ENAMEL)
	g.ellipsoid(Vector3(0.755, 0.632, 0), Vector3(0.012, 0.02, 0.02), 2, 6)
	# its mouth under the trunk, the tusks either side of it
	g.paint(Color(0.85, 0.45, 0.5), G.ENAMEL)
	g.ellipsoid(Vector3(0.64, 0.14, 0), Vector3(0.04, 0.025, 0.045), 2, 6)
	for sd: float in [-1.0, 1.0]:
		g.paint(IVORY, G.ENAMEL)
		g.tube(PackedVector3Array([Vector3(0.64, 0.18, sd * 0.07), Vector3(0.74, 0.12, sd * 0.09), Vector3(0.83, 0.15, sd * 0.1), Vector3(0.88, 0.23, sd * 0.09)]),
				[0.026, 0.022, 0.016, 0.004], 6)
		g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
		var keep := g.xf
		g.xf = keep * Transform3D(_bn(Vector3(0.1, -0.06, sd * 0.02)), Vector3(0.7, 0.147, sd * 0.08))
		g.torus(0.024, 0.008, 0.0, 8, 3)
		g.xf = keep
	_eye(g, Vector3(0.6, 0.35, 0.14), Vector3(0.3, 0.2, 1.0), 0.02)
	_eye(g, Vector3(0.6, 0.35, -0.14), Vector3(0.3, 0.2, -1.0), 0.02)
	# the ears: great carved flaps standing out a little from the head, pink inside, a wavy edge
	var ear := []
	for i in 15:
		var a := deg_to_rad(100.0) - deg_to_rad(220.0) * float(i) / 14.0
		var p := Vector2(0.04 + cos(a) * 0.23, 0.02 + sin(a) * 0.2)
		p.y -= 0.035 * maxf(0.0, -sin(a) - 0.4)     # (a lobe hanging at the bottom)
		ear.append(p)
	ear.append(Vector2(0.0, -0.06))
	for sd: float in [-1.0, 1.0]:
		var o := Vector3(0.49, 0.31, sd * 0.14)
		var eu := Vector3(-0.42, 0.0, sd * 0.91).normalized()
		g.paint(coat, G.ENAMEL)
		g.card(o, eu * 1.3, Vector3.UP * 1.3, ear, 0.022)
		g.paint(Color(0.93, 0.64, 0.68), G.ENAMEL)
		var en := eu.cross(Vector3.UP).normalized()
		if en.x < 0.0:
			en = -en
		g.card(o + en * 0.017, eu * 1.3, Vector3.UP * 1.3, ear.map(func(p: Vector2) -> Vector2: return p * 0.8 + Vector2(0.03, 0.0)), 0.0)
	# legs: thick columns, one foreleg lifted, ivory nails
	var legs := [
		[[Vector3(0.22, -0.04, 0.15), Vector3(0.25, -0.2, 0.155), Vector3(0.33, -0.3, 0.155), Vector3(0.36, -0.33, 0.155), Vector3(0.31, -0.43, 0.155), Vector3(0.3, -0.49, 0.155)],
			[0.115, 0.1, 0.088, 0.086, 0.08, 0.085]],
		[[Vector3(0.2, -0.04, -0.15), Vector3(0.22, -0.25, -0.155), Vector3(0.23, -0.45, -0.155), Vector3(0.23, -0.6, -0.155), Vector3(0.235, -0.66, -0.155)],
			[0.115, 0.1, 0.09, 0.086, 0.092]],
		[[Vector3(-0.3, -0.04, 0.155), Vector3(-0.33, -0.25, 0.16), Vector3(-0.37, -0.42, 0.16), Vector3(-0.39, -0.58, 0.16), Vector3(-0.395, -0.65, 0.16)],
			[0.135, 0.112, 0.096, 0.088, 0.094]],
		[[Vector3(-0.3, -0.04, -0.155), Vector3(-0.32, -0.25, -0.16), Vector3(-0.34, -0.42, -0.16), Vector3(-0.35, -0.58, -0.16), Vector3(-0.355, -0.65, -0.16)],
			[0.135, 0.112, 0.096, 0.088, 0.094]],
	]
	for lg: Array in legs:
		var pts: Array = lg[0]
		var rad: Array = lg[1]
		g.paint(coat, G.ENAMEL)
		g.tube(PackedVector3Array(pts), rad, 8, false, true)
		var foot: Vector3 = pts[pts.size() - 1]
		var fr: float = rad[rad.size() - 1]
		var fwd := (foot - (pts[pts.size() - 2] as Vector3)).normalized()
		var fx := Vector3(1, 0, 0) - fwd * fwd.x
		fx = fx.normalized()
		g.paint(IVORY, G.ENAMEL)
		for q in 3:
			var a := (float(q) - 1.0) * 0.55
			g.ellipsoid(foot - fwd * 0.03 + fx * cos(a) * fr * 0.95 + Vector3.BACK * sin(a) * fr * 0.95, Vector3(0.024, 0.02, 0.022), 2, 4)
	# a little tail with a carved tuft
	g.paint(coat, G.ENAMEL)
	g.tube(PackedVector3Array([Vector3(-0.49, 0.06, 0), Vector3(-0.56, -0.02, 0.01), Vector3(-0.58, -0.14, 0.02)]), [0.022, 0.016, 0.012], 5, false, false)
	g.paint(c[1], G.ENAMEL, 0.0, G.PAT_HAIR)
	g.tube(PackedVector3Array([Vector3(-0.58, -0.13, 0.02), Vector3(-0.585, -0.2, 0.025), Vector3(-0.58, -0.24, 0.02)]), [0.02, 0.026, 0.003], 5)
	# the blanket, tassels on its hems, the saddle; the jewelled band round the neck, the brow plate
	var top := _blanket(g, body, 2.1, -0.3, 0.24, func(t: float) -> float: return lerpf(1.55, 1.85, sin(PI * t)), 0.014, c[5], -0.05, 3, TASSELS, 7, 9)
	_saddle(g, -0.05, top, 0.17, c[2], 0.0)
	var band := _round(Vector3(0.37, 0.15, 0), Vector3.BACK, Vector3(-0.2, 0.98, 0).normalized(), 0.2, 0.24, 0.0, TAU * 13.0 / 14.0, 14, 0.008)
	g.paint(c[7], G.ENAMEL)
	g.tube(band, [0.026], 4, true)
	g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	for e: float in [-0.024, 0.024]:
		var edge := PackedVector3Array()
		for q: Vector3 in band:
			edge.append(q + Vector3(0.98, 0.2, 0) * e)
		g.tube(edge, [0.008], 3, true)
	for k in [2, 4, 6, 8, 10, 12]:
		var q: Vector3 = band[k]
		_gem(g, q + (q - Vector3(0.37, 0.15, 0)).normalized() * 0.022, q - Vector3(0.37, 0.15, 0), 0.016, c[6] if k % 4 == 2 else c[5])
	g.paint(GOLD, G.BRASS)
	var plate := [Vector2(0.0, 0.1), Vector2(0.05, 0.05), Vector2(0.06, -0.02), Vector2(0.03, -0.08), Vector2(0.0, -0.11),
			Vector2(-0.03, -0.08), Vector2(-0.06, -0.02), Vector2(-0.05, 0.05)]
	var pn := Vector3(0.85, 0.53, 0).normalized()
	var pu := Vector3(0.53, -0.85, 0) * -1.0
	g.card(Vector3(0.645, 0.4, 0), Vector3.BACK, pu, plate, 0.016)
	_gem(g, Vector3(0.645, 0.4, 0) + pn * 0.012, pn, 0.024, c[6])
	# the pole's sleeve under the belly: painted, ringed in gilt
	g.paint(c[6].darkened(0.1), G.ENAMEL)
	g.lathe([Vector2(0.05, -0.24), Vector2(0.056, -0.28), Vector2(0.052, -0.5), Vector2(0.034, -0.56)], 8)
	g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	g.lathe([Vector2(0.055, -0.31), Vector2(0.066, -0.34), Vector2(0.055, -0.37)], 8)
	_pole_collars(g, top + 0.04, -0.235)


# A bench chariot (origin on the deck, facing +x): floor, quilted seat, back, side panels shaped as wings (feathered for
# the swan, a bat wing's points for the ember chariot) with a painted oval in a gilt ring, a figurehead.
static func _chariot(g: G, which: String, look: int) -> void:
	var swan := which == "swan"
	var body := Color(0.97, 0.96, 0.92) if swan else Color(0.45, 0.05, 0.06)
	var cushion: Color = (_colours("seraph" if swan else "ember", look) as Array)[5]
	g.paint(body, G.ENAMEL)
	g.box(Transform3D(Basis(), Vector3(0.0, 0.08, 0)), Vector3(1.2, 0.1, 0.74))
	g.box(Transform3D(Basis(), Vector3(-0.3, 0.2, 0)), Vector3(0.38, 0.2, 0.66))
	g.box(Transform3D(Basis(), Vector3(-0.56, 0.5, 0)), Vector3(0.08, 0.82, 0.74))
	g.box(Transform3D(Basis(), Vector3(0.56, 0.3, 0)), Vector3(0.08, 0.42, 0.74))
	g.paint(cushion, G.ENAMEL, 0.0, G.PAT_QUILT)
	g.ellipsoid(Vector3(-0.3, 0.33, 0), Vector3(0.2, 0.045, 0.33), 3, 10)
	g.box(Transform3D(Basis(Vector3.BACK, 0.12), Vector3(-0.505, 0.6, 0)), Vector3(0.03, 0.46, 0.6))
	g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
	g.tube(PackedVector3Array([Vector3(0.0, 0.135, 0.375), Vector3(0.0, 0.135, -0.375)]), [0.012], 3, false, false)
	# the sides
	var outline := []
	if swan:
		outline = [Vector2(-0.6, 0.02), Vector2(0.62, 0.02), Vector2(0.62, 0.36)]
		var crest := [Vector2(0.62, 0.36), Vector2(0.36, 0.5), Vector2(0.1, 0.64), Vector2(-0.16, 0.8), Vector2(-0.42, 0.96), Vector2(-0.66, 1.06)]
		for i in crest.size() - 1:
			var a: Vector2 = crest[i]
			var b: Vector2 = crest[i + 1]
			var nrm := Vector2(-(b - a).y, (b - a).x).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			for q in 2:
				var s := float(q + 1) / 3.0
				outline.append(a.lerp(b, s) + nrm * 0.06 * sin(PI * s))
			outline.append(b)
		outline.append(Vector2(-0.7, 0.7))
	else:
		outline = [Vector2(-0.6, 0.02), Vector2(0.62, 0.02), Vector2(0.62, 0.36), Vector2(0.4, 0.5), Vector2(0.3, 0.62),
				Vector2(0.18, 0.55), Vector2(0.02, 0.78), Vector2(-0.1, 0.68), Vector2(-0.28, 0.96), Vector2(-0.38, 0.84),
				Vector2(-0.62, 1.08), Vector2(-0.66, 0.6)]
	for sd in [-1.0, 1.0]:
		if swan:
			g.paint(body, G.ENAMEL, 0.0, G.PAT_FEATHER)
		else:
			g.paint(body, G.ENAMEL, 0.0, G.PAT_SCALES)
		g.card(Vector3(0, 0, sd * 0.39), Vector3.RIGHT, Vector3.UP, outline, 0.04)
		g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
		var rim := PackedVector3Array()
		for k in range(2, outline.size()):
			var p: Vector2 = outline[k]
			rim.append(Vector3(p.x, p.y, sd * 0.415))
		g.tube(rim, [0.014], 4, false, true)
		# an oval painting on each side in a gilt ring: heaven's sky for the swan, hell's fire for the ember chariot
		var oval := []
		var ring := PackedVector3Array()
		var o := Vector3(-0.02, 0.15, sd * 0.416)
		for k in 16:
			var t := TAU * float(k) / 16.0
			var p := Vector2(cos(t) * 0.3, 0.17 + sin(t) * 0.16)
			oval.append(p)
			ring.append(o + Vector3(p.x, p.y, sd * 0.004))
		g.paint(Color.WHITE, G.PICTURE, 0.0, 0.0 if swan else 1.0)
		_panel(g, o, Vector3.RIGHT, Vector3.UP, Vector3(0, 0, sd), oval, 0.34)
		g.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
		g.tube(ring, [0.016], 4, true)
		_gem(g, Vector3(-0.02, 0.4, sd * 0.43), Vector3(0, 0, sd), 0.022, (_colours("seraph" if swan else "ember", look) as Array)[6])
	g.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
	g.tube(PackedVector3Array([Vector3(0.6, 0.52, -0.37), Vector3(0.6, 0.52, 0.37)]), [0.022], 6)
	g.tube(PackedVector3Array([Vector3(-0.56, 0.92, -0.37), Vector3(-0.56, 0.92, 0.37)]), [0.022], 6)
	if swan:
		# the swan at the front: breast, an S-curved neck, head and an orange beak with a black knob
		g.paint(body, G.ENAMEL, 0.0, G.PAT_FEATHER)
		g.ellipsoid(Vector3(0.66, 0.36, 0), Vector3(0.14, 0.2, 0.2), 5, 12)
		g.paint(body, G.ENAMEL)
		g.tube(G.spline([Vector3(0.7, 0.45, 0), Vector3(0.82, 0.62, 0), Vector3(0.78, 0.86, 0), Vector3(0.68, 1.02, 0), Vector3(0.72, 1.14, 0)], 3),
				G.spline_radii([0.08, 0.055, 0.045, 0.042, 0.045], 3), 10)
		g.ellipsoid(Vector3(0.76, 1.16, 0), Vector3(0.075, 0.055, 0.05), 4, 10)
		g.paint(Color(0.96, 0.5, 0.12), G.ENAMEL)
		g.tube(PackedVector3Array([Vector3(0.8, 1.15, 0), Vector3(0.88, 1.12, 0), Vector3(0.93, 1.09, 0)]), [0.028, 0.02, 0.006], 8)
		g.paint(Color(0.06, 0.05, 0.05), G.ENAMEL)
		g.ellipsoid(Vector3(0.815, 1.165, 0), Vector3(0.02, 0.025, 0.03), 2, 6)
		for sd in [-1.0, 1.0]:
			_eye(g, Vector3(0.775, 1.18, sd * 0.042), Vector3(0, 0, sd), 0.011)
		g.paint(GOLD, G.BRASS, 0.0, G.GILT_BEADS)
		g.torus(0.06, 0.012, 0.0, 14, 3, Vector3(0.7, 0.98, 0))
		_gem(g, Vector3(0.79, 0.48, 0), Vector3(1, 0.2, 0), 0.026, (_colours("seraph", look) as Array)[6])
	else:
		# an ember crest at the front: a little horned imp's face over a gilt flame
		g.paint(GOLD, G.BRASS)
		var fl := []
		for k in 13:
			var t := PI * float(k) / 12.0
			var r := 0.34 if k % 2 == 0 else 0.22
			fl.append(Vector2(-cos(t) * r * 0.9, sin(t) * r))
		fl.append(Vector2(0.0, -0.02))
		g.card(Vector3(0.62, 0.5, 0), Vector3.FORWARD, Vector3.UP, fl, 0.03)
		g.paint(Color(0.7, 0.08, 0.06), G.ENAMEL)
		g.ellipsoid(Vector3(0.68, 0.62, 0), Vector3(0.09, 0.11, 0.12), 5, 10)
		g.paint(Color(1.0, 0.55, 0.1), G.BULB)
		for sd in [-1.0, 1.0]:
			g.ellipsoid(Vector3(0.76, 0.65, sd * 0.045), Vector3(0.012, 0.016, 0.02), 2, 6)
		g.paint(GOLD, G.BRASS, 0.0, G.GILT_ROPE)
		for sd in [-1.0, 1.0]:
			g.tube(G.spline([Vector3(0.68, 0.7, sd * 0.07), Vector3(0.7, 0.8, sd * 0.11), Vector3(0.66, 0.88, sd * 0.1)], 2), [0.022, 0.018, 0.014, 0.008, 0.002], 5)
		g.paint(Color(0.3, 0.04, 0.05), G.ENAMEL)
		g.ellipsoid(Vector3(0.765, 0.56, 0), Vector3(0.01, 0.012, 0.05), 2, 6)
