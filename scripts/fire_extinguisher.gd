# A free-standing fire extinguisher prop (Ted's wife, Dec 15: "Please add a fire extinguisher prop. When e is pressed
# some flame retardant foam should shoot out of the nozzle"). A 6 kg-sized foam extinguisher, 64 cm to the lever: a
# glossy red seamless tank on a black rubber foot ring, a domed shoulder into a chrome valve head with a pressure
# gauge facing front (white dial, red and green zones, a needle), a black squeeze lever over a fixed carry handle
# (rubber sleeve on its grip), a safety pin through the head with a pull ring and a green tamper tag, a black rubber
# hose looping down the left side and back into the swivel grip of a black horn nozzle, which rests forward in a
# clip on a band round the tank. A wrapped label on the front: a black band with FOAM in white block letters of our
# own, three fire-class pictograms (triangle, square, circle) and lines of small print. Proportions follow the
# bakery's wall extinguisher (bakery.gd), a little bigger.
#
# E (PropAnims kind "foam", prop_animator `_foam`, foam_spray.gd): the pin slides out, the horn tilts up to aim, the
# lever squeezes down and the horn sprays a cone of white foam for SPRAY_TO - SPRAY_FROM seconds (it lands, heaps and
# fades on the floor), the gauge's needle sags, then everything goes back. Looks only: nobody is hurt.
#
# Parts by name (prop_animator finds them by prefix): "Lever*" (turns about LEVER_HINGE), "Pin*" (slides out along
# +x: the pin, its ring and the tag), "Horn*" (the horn and its grip, tilting about HORN_PIVOT where the hose goes in),
# "Needle*" (turns about the gauge's axis through GAUGE_C). Built like printer_prop.gd (kitchen_parts' kit): buckets
# "Part:material", one MeshInstance each, named the same on every copy. Stands on its origin, front +z, the horn on
# its left (-x). Colours as seen (vertex colours, sRGB). No textures, no particles, no randomness.
extends RefCounted

const P = preload("res://scripts/kitchen_parts.gd")
const CP = preload("res://scripts/classic_props.gd")

const ID := "fire_extinguisher"
const HEIGHT := 0.645
const TYPES := {
	# (hp / speed / mass: first guesses, a little heavier than its size says: a steel tank full of foam)
	ID: {"shape": "cylinder", "radius": 0.12, "height": HEIGHT, "label": "Fire extinguisher", "hp": 55, "speed": 7.1, "mass": 1.0,
			"cat": "Decorations"},
}

const RED := Color(0.8, 0.07, 0.06)
const RED_D := Color(0.62, 0.05, 0.05)
const BLACK := Color(0.07, 0.07, 0.075)
const PAINT_K := Color(0.1, 0.1, 0.11)
const CHROME := Color(0.8, 0.81, 0.83)
const CHROME_D := Color(0.6, 0.61, 0.63)
const CREAM := Color(0.96, 0.94, 0.87)
const INK := Color(0.32, 0.32, 0.34)
const WHITE := Color(0.97, 0.97, 0.96)
const GREEN := Color(0.16, 0.66, 0.3)
const ZONE_RED := Color(0.86, 0.16, 0.12)
const NEEDLE_C := Color(0.9, 0.2, 0.08)
const TAG := Color(0.2, 0.72, 0.32)
const INSIDE := Color(0.035, 0.035, 0.04)

const R := 0.085            # the tank's radius
const SIDES := 28           # (round: 28 facets on 17 cm, well inside the 2.5 mm rule)
const TOP := 0.44           # where the straight side ends and the shoulder begins
const LEVER_HINGE := Vector3(0.0, 0.612, 0.018)
const HX := -0.132          # the horn's axis (along +z), on the tank's left
const HY := 0.25
const HORN_Z0 := -0.128     # the back of its grip, where the hose goes in
const HORN_PIVOT := Vector3(HX, HY, HORN_Z0)
const MOUTH_AT := 0.192     # how far along the horn the foam starts (just inside the mouth, 0.229)
const GAUGE_C := Vector3(0.0, 0.574, 0.025)
const GAUGE_TILT := 0.3     # (its face tilted up a little, toward whoever looks down at it)
const PIN_Y := 0.6
const PIN_Z := 0.004

# ---------------------------------------------------------------- the E action's timing (s from the press)
const PIN_OUT := 0.16       # the pin is out
const AIM_FROM := 0.12      # the horn lifts and the lever goes down
const SPRAY_FROM := 0.3     # the foam starts...
const SPRAY_TO := 2.05      # ...and stops
const DONE := 2.35          # lever up, horn down
const ANIM_TIME := 2.6      # the pin back in: all at rest again
const AIM := 0.2            # rad the horn tilts up
const SQUEEZE := 0.33       # rad the lever goes down
const PIN_TRAVEL := 0.034   # m the pin slides out
const NEEDLE_DROP := 0.95   # rad the needle sags while it sprays

static var _mats := {}
static var _cache := []


static func has(type_name: String) -> bool:
	return type_name == ID


static func types() -> Dictionary:
	return TYPES.duplicate(true)


static func make(_type_name := ID) -> Node3D:
	var root := Node3D.new()
	if _cache.is_empty():
		var k := {}
		_build(k)
		var names: Array = k.keys()
		names.sort()
		for n: String in names:
			_cache.append([n, CP._end(k[n], true)])
	for e: Array in _cache:
		var n: String = e[0]
		var mi := MeshInstance3D.new()
		mi.name = n.get_slice(":", 0) + n.get_slice(":", 1).capitalize().replace(" ", "")
		mi.mesh = e[1]
		mi.material_override = material(n.get_slice(":", 1))
		root.add_child(mi)
	return root


static func material(n: String) -> Material:
	if _mats.has(n):
		return _mats[n]
	var m: StandardMaterial3D
	match n:
		"enamel":   # (baked red enamel under a clear coat)
			m = _plain(0.32)
			m.clearcoat_enabled = true
			m.clearcoat = 0.55
			m.clearcoat_roughness = 0.18
		"chrome":
			m = _plain(0.28)
			m.metallic = 0.6   # (any higher only mirrors the flat sky of a preview: see the coins, CLAUDE.md)
		"paint": m = _plain(0.45)
		"plastic": m = _plain(0.5)
		"paper": m = _plain(0.72)
		_: m = _plain(0.72)   # ("rubber": the foot ring, the hose, the handle's sleeve; smooth, a soft sheen)
	_mats[n] = m
	return m


static func _plain(rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = rough
	return m


static func _s(k: Dictionary, n: String) -> SurfaceTool:
	if not k.has(n):
		k[n] = P.begin()
	return k[n]


static func _sb(st: SurfaceTool, c: Vector3, s: Vector3, r: float, col: Color, bas := Basis(), n := 3) -> void:
	P.grp(st)
	P.sb(st, c, s, r, col, bas, n)
	P.grp0(st)


# A basis whose z runs along `dir` and whose x stays level (for bars laid along a path).
static func _along(dir: Vector3) -> Basis:
	var z := dir.normalized()
	var x := Vector3.UP.cross(z)
	if x.length() < 0.01:
		x = Vector3.RIGHT
	x = x.normalized()
	if x.dot(Vector3.RIGHT) < 0.0 and absf(z.x) < 0.5:
		x = -x
	var y := z.cross(x).normalized()
	return Basis(x, y, z)


# A flat bar along a path (a stamped lever, a handle): rounded boxes end to end, `w` across (x) and `t` thick.
static func _bar(st: SurfaceTool, pts: Array, w: float, t: float, col: Color) -> void:
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var bas := _along(b - a)
		_sb(st, (a + b) * 0.5, Vector3(w, t, a.distance_to(b) + t * 0.9), t * 0.45, col, bas, 2)


# ---------------------------------------------------------------- the extinguisher

static func _build(k: Dictionary) -> void:
	_tank(k)
	_valve(k)
	_gauge(k)
	_handles(k)
	_pin(k)
	_horn(k)
	_hose(k)
	_clip(k)
	_label(_s(k, "Label:paper"))


static func _tank(k: Dictionary) -> void:
	# the rubber foot ring (closed over the top, inside the tank), then the tank from inside it up over the shoulder
	P.lathe(_s(k, "Boot:rubber"), [[0.0, 0.004, BLACK], [0.072, 0.0], [0.083, 0.0015], [0.0885, 0.007], [0.0895, 0.015],
			[0.0895, 0.036], [0.0884, 0.042], [0.0858, 0.046], [0.0, 0.046]], Vector3.ZERO, SIDES)
	var prof := [[0.0, 0.03, RED], [R, 0.03], [R, TOP]]
	for i in range(1, 11):   # the shoulder: a quarter of a squashed circle into the neck
		var th := 1.25 * i / 10.0
		prof.append([R * cos(th), TOP + 0.078 * sin(th)])
	prof.append([0.0, TOP + 0.078 * sin(1.25) + 0.002])
	P.lathe(_s(k, "Tank:enamel"), prof, Vector3.ZERO, SIDES)


static func _valve(k: Dictionary) -> void:
	var ch := _s(k, "Valve:chrome")
	# the collar screwed into the neck, the forged head on it
	P.lathe(ch, [[0.0, 0.508, CHROME], [0.0285, 0.508], [0.0295, 0.512], [0.0295, 0.529], [0.0262, 0.534], [0.022, 0.537],
			[0.0, 0.537]], Vector3.ZERO, 22)
	_sb(ch, Vector3(0.0, 0.566, 0.0), Vector3(0.044, 0.06, 0.05), 0.009, CHROME, Basis(), 3)
	# the cheeks the lever hangs between, and its hinge pin
	for sx: float in [-1.0, 1.0]:
		_sb(ch, Vector3(sx * 0.0155, 0.604, 0.012), Vector3(0.004, 0.03, 0.03), 0.0018, CHROME_D, Basis(), 2)
	P.tube(ch, [LEVER_HINGE + Vector3(-0.0185, 0, 0), LEVER_HINGE + Vector3(0.0185, 0, 0)], 0.0028, CHROME_D, 8)
	# the outlet on the left: a boss, a hex nut, the hose's crimped ferrule
	var side := Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-0.02, 0.566, 0.0))   # (the lathe's y runs to -x)
	P.into(ch, side, func(t: SurfaceTool) -> void:
		P.lathe(t, [[0.0, 0.0, CHROME], [0.0115, 0.0], [0.0115, 0.012], [0.0, 0.012]], Vector3.ZERO, 14))
	P.into(ch, side, func(t: SurfaceTool) -> void:
		P.lathe(t, [[0.0, 0.011, CHROME_D], [0.0135, 0.011], [0.0135, 0.024], [0.0, 0.024]], Vector3.ZERO, 6))
	P.into(ch, side, func(t: SurfaceTool) -> void:
		P.lathe(t, [[0.0, 0.023, CHROME], [0.0108, 0.023], [0.0108, 0.04], [0.0102, 0.042], [0.0, 0.042]], Vector3.ZERO, 14))


# The basis of the gauge: its lathe's y is the gauge's axis (out of the head, tilted up by GAUGE_TILT); its -z is
# twelve o'clock on the dial, +x three o'clock.
static func gauge_basis() -> Basis:
	return Basis(Vector3.RIGHT, PI * 0.5 - GAUGE_TILT)


static func gauge_axis() -> Vector3:
	return gauge_basis() * Vector3.UP


static func _gauge(k: Dictionary) -> void:
	var xf := Transform3D(gauge_basis(), GAUGE_C)
	# the case and its bezel, open over the dial
	P.into(_s(k, "Valve:chrome"), xf, func(t: SurfaceTool) -> void:
		P.lathe(t, [[0.0, -0.004, CHROME], [0.0185, -0.004], [0.0205, -0.001], [0.0212, 0.002], [0.0212, 0.0098], [0.0198, 0.0128],
				[0.0178, 0.0132], [0.0172, 0.0108]], Vector3.ZERO, 24))
	# the dial: white, a red zone each end, green at the top, ticks; the needle over it
	P.into(_s(k, "Dial:plastic"), xf, _dial)
	P.into(_s(k, "Needle:paint"), xf, _needle)


static func _dial(t: SurfaceTool) -> void:
	P.lathe(t, [[0.0172, 0.0108, WHITE], [0.0, 0.0108]], Vector3.ZERO, 24)
	var face := 0.0112
	_arc(t, face, 0.0108, 0.0148, deg_to_rad(-125.0), deg_to_rad(-80.0), ZONE_RED, 6)
	_arc(t, face, 0.0108, 0.0148, deg_to_rad(-32.0), deg_to_rad(32.0), GREEN, 8)
	_arc(t, face, 0.0108, 0.0148, deg_to_rad(80.0), deg_to_rad(125.0), ZONE_RED, 6)
	for i in 7:
		var th := deg_to_rad(-120.0 + 40.0 * i)
		_arc(t, face + 0.0004, 0.0132, 0.0158, th - 0.03, th + 0.03, INK, 1)


# Built pointing at twelve o'clock (-z), its hub on the axis.
static func _needle(t: SurfaceTool) -> void:
	P.hbox(t, Vector3(0.0, 0.0124, -0.0055), Vector3(0.0016, 0.0006, 0.0142), NEEDLE_C)
	P.lathe(t, [[0.0, 0.0119, NEEDLE_C], [0.0026, 0.0119], [0.0026, 0.0131], [0.0, 0.0131]], Vector3.ZERO, 10)


# A flat ring sector on the dial (local: y up the gauge's axis, angles clockwise from twelve o'clock).
static func _arc(st: SurfaceTool, y: float, r0: float, r1: float, a0: float, a1: float, col: Color, steps: int) -> void:
	var at := func(r: float, a: float) -> Vector3:
		return Vector3(sin(a) * r, y, -cos(a) * r)
	P.grp(st)
	for i in steps:
		var aa := lerpf(a0, a1, float(i) / steps)
		var ab := lerpf(a0, a1, float(i + 1) / steps)
		CP._quad(st, at.call(r0, aa), at.call(r1, aa), at.call(r1, ab), at.call(r0, ab), col, Vector3.UP)
	P.grp0(st)


static func _handles(k: Dictionary) -> void:
	# the squeeze lever: from its hinge back over the carry handle, rising, its tip rolled down
	_bar(_s(k, "Lever:paint"), [LEVER_HINGE + Vector3(0, 0.0, 0.006), Vector3(0, 0.623, -0.03), Vector3(0, 0.632, -0.08),
			Vector3(0, 0.635, -0.125), Vector3(0, 0.628, -0.148)], 0.024, 0.006, PAINT_K)
	# the carry handle under it, fixed to the head
	var hp := [Vector3(0, 0.58, -0.012), Vector3(0, 0.578, -0.06), Vector3(0, 0.571, -0.113), Vector3(0, 0.557, -0.142)]
	_bar(_s(k, "Handle:paint"), hp, 0.026, 0.0065, PAINT_K)
	var gb := _along(hp[2] - hp[1])
	_sb(_s(k, "HandleGrip:rubber"), Vector3(0, 0.5735, -0.093), Vector3(0.03, 0.0125, 0.062), 0.005, BLACK, gb, 3)
	for i in 4:   # (finger ridges on the sleeve's underside)
		_sb(_s(k, "HandleGrip:rubber"), Vector3(0, 0.5735, -0.093) + gb * Vector3(0, -0.006, -0.021 + 0.014 * i),
				Vector3(0.028, 0.004, 0.006), 0.0018, BLACK, gb, 2)


static func _pin(k: Dictionary) -> void:
	var ch := _s(k, "Pin:chrome")
	var x1 := 0.03
	P.tube(ch, [Vector3(-0.021, PIN_Y, PIN_Z), Vector3(x1, PIN_Y, PIN_Z)], 0.0022, CHROME, 8)
	# the pull ring, hanging from the pin's end
	var c := Vector3(x1 + 0.003, PIN_Y - 0.0125, PIN_Z)
	var ring := []
	for i in 17:
		var a := TAU * i / 16.0
		ring.append(c + Vector3(0.0, cos(a) * 0.0125, sin(a) * 0.0125))
	P.tube(ch, ring, 0.0019, CHROME, 6)
	# the tamper tag: a thin green tie through the ring and its little seal
	var tie := [c + Vector3(0.0, -0.0125, 0.0), c + Vector3(0.0, -0.024, 0.004), c + Vector3(0.0, -0.032, 0.002)]
	P.tube(_s(k, "PinSeal:plastic"), tie, 0.0012, TAG, 5)
	_sb(_s(k, "PinSeal:plastic"), c + Vector3(0.0, -0.039, 0.002), Vector3(0.005, 0.014, 0.011), 0.0018, TAG, Basis(), 2)


# The horn and its swivel grip: a lathe along +z from the grip's back (HORN_PIVOT), the flare's inside dark.
static func horn_profile() -> Array:
	var prof := [[0.0, 0.0, CHROME], [0.0112, 0.0], [0.0112, 0.012, BLACK], [0.0118, 0.014]]
	for i in 4:   # (the grip's rings)
		var y0 := 0.016 + i * 0.01
		prof.append_array([[0.0124, y0], [0.0124, y0 + 0.005], [0.0116, y0 + 0.007], [0.0116, y0 + 0.009]])
	prof.append_array([[0.0112, 0.058], [0.0098, 0.064], [0.0098, 0.068], [0.0135, 0.072], [0.016, 0.09], [0.0195, 0.11],
			[0.024, 0.13], [0.0295, 0.15], [0.0355, 0.17], [0.0415, 0.19], [0.0455, 0.21], [0.047, 0.224], [0.0468, 0.228],
			[0.0452, 0.2295, INSIDE], [0.0415, 0.214], [0.034, 0.185], [0.0255, 0.155], [0.017, 0.125], [0.0105, 0.1],
			[0.0, 0.092]])
	return prof


static func _horn(k: Dictionary) -> void:
	var xf := Transform3D(Basis(Vector3.RIGHT, PI * 0.5), HORN_PIVOT)   # (the lathe's y runs to +z)
	var prof := horn_profile()
	P.into(_s(k, "HornFerrule:chrome"), xf, func(t: SurfaceTool) -> void:
		P.lathe(t, prof.slice(0, 3), Vector3.ZERO, 22))
	var rest := prof.slice(2)
	P.into(_s(k, "Horn:plastic"), xf, func(t: SurfaceTool) -> void:
		P.lathe(t, rest, Vector3.ZERO, 22))


static func _hose(k: Dictionary) -> void:
	# out of the valve, down the tank's left side behind the horn, then one easy bend (4.5 cm round) forward into the
	# back of the horn's grip (a tighter bend turned the tube inside out)
	var path := [Vector3(-0.05, 0.566, 0.0), Vector3(-0.07, 0.566, -0.002), Vector3(-0.095, 0.556, -0.012),
			Vector3(-0.118, 0.528, -0.032), Vector3(-0.136, 0.48, -0.062), Vector3(-0.147, 0.415, -0.1),
			Vector3(-0.149, 0.345, -0.178)]
	var c := Vector3(HX, HY + 0.045, -0.14)
	for i in range(0, 9):
		var th := PI * 0.5 * (1.0 - i / 8.0)
		var p := c + Vector3(0.0, -0.045 * cos(th), -0.045 * sin(th))
		p.x = lerpf(-0.146, HX, i / 8.0)
		path.append(p)
	path.append(HORN_PIVOT + Vector3(0, 0, 0.006))
	P.tube(_s(k, "Hose:rubber"), P.soften(path, 0.3, 3, 0.4), 0.0095, BLACK, 10)


# The band round the tank, an arm, and the ring the horn rests in.
static func _clip(k: Dictionary) -> void:
	var st := _s(k, "Clip:paint")
	P.lathe(st, [[0.0838, 0.24, PAINT_K], [0.0876, 0.2412], [0.0876, 0.2588], [0.0838, 0.26]], Vector3.ZERO, SIDES)   # (its edges tucked into the tank)
	_sb(st, Vector3(-0.0975, HY, -0.012), Vector3(0.022, 0.014, 0.01), 0.0025, PAINT_K, Basis(), 2)
	var ring := []
	var c := Vector3(HX, HY, -0.012)
	for i in 21:
		var a := TAU * i / 20.0
		ring.append(c + Vector3(cos(a), sin(a), 0.0) * 0.0245)
	P.tube(st, ring, 0.0028, PAINT_K, 6)


# ---------------------------------------------------------------- the label

const LB_Y0 := 0.285
const LB_Y1 := 0.43
const LB_BAND := 0.395      # the black band above this
const LB_FACETS := [4, 10]  # (facets 4..9: centred on +z)


# A point on the tank's surface `lift` out from its corners: u across (metres, + to the right seen from the front), v up.
static func _wrap(u: float, v: float, lift: float) -> Vector3:
	var a := PI * 0.5 - u / R
	return Vector3(cos(a) * (R + lift), v, sin(a) * (R + lift))


static func _label(st: SurfaceTool) -> void:
	# the paper, on the tank's own facets, 1.5 mm proud of them
	P.grp(st)
	for j in range(LB_FACETS[0], LB_FACETS[1]):
		var a0 := TAU * j / SIDES
		var a1 := TAU * (j + 1) / SIDES
		var am := (a0 + a1) * 0.5
		var r := R + 0.0015
		for row: Array in [[LB_Y0, LB_BAND, CREAM], [LB_BAND, LB_Y1, BLACK]]:
			CP._quad(st, Vector3(cos(a0) * r, row[0], sin(a0) * r), Vector3(cos(a1) * r, row[0], sin(a1) * r),
					Vector3(cos(a1) * r, row[1], sin(a1) * r), Vector3(cos(a0) * r, row[1], sin(a0) * r), row[2], Vector3(cos(am), 0, sin(am)))
		# its edge: the paper's thickness down into the tank, so nothing shows through the gap under it
		var ri := R - 0.001
		CP._quad(st, Vector3(cos(a0) * ri, LB_Y0, sin(a0) * ri), Vector3(cos(a1) * ri, LB_Y0, sin(a1) * ri),
				Vector3(cos(a1) * r, LB_Y0, sin(a1) * r), Vector3(cos(a0) * r, LB_Y0, sin(a0) * r), CREAM, Vector3.DOWN)
		CP._quad(st, Vector3(cos(a0) * ri, LB_Y1, sin(a0) * ri), Vector3(cos(a1) * ri, LB_Y1, sin(a1) * ri),
				Vector3(cos(a1) * r, LB_Y1, sin(a1) * r), Vector3(cos(a0) * r, LB_Y1, sin(a0) * r), BLACK, Vector3.UP)
	for e: Array in [[TAU * LB_FACETS[0] / SIDES, -1.0], [TAU * LB_FACETS[1] / SIDES, 1.0]]:
		var a: float = e[0]
		var out := Vector3(-sin(a), 0.0, cos(a)) * float(e[1])   # (along the tank, away from the paper)
		var ri := R - 0.001
		var r := R + 0.0015
		for row: Array in [[LB_Y0, LB_BAND, CREAM], [LB_BAND, LB_Y1, BLACK]]:
			CP._quad(st, Vector3(cos(a) * ri, row[0], sin(a) * ri), Vector3(cos(a) * r, row[0], sin(a) * r),
					Vector3(cos(a) * r, row[1], sin(a) * r), Vector3(cos(a) * ri, row[1], sin(a) * ri), row[2], out)
	# what's printed on it, a further 1.5 mm out: FOAM across the band, the class pictograms, lines of small print
	var lift := 0.003
	var lh := 0.022
	var lw := 0.0135
	var gap := 0.0052
	var u0 := -(lw * 4.0 + gap * 3.0) * 0.5
	for i in 4:
		for s: Array in _letter("FOAM"[i]):
			var a: Vector2 = s[0]
			var b: Vector2 = s[1]
			_stroke(st, Vector2(u0 + (lw + gap) * i + a.x * lw, LB_BAND + 0.0065 + a.y * lh),
					Vector2(u0 + (lw + gap) * i + b.x * lw, LB_BAND + 0.0065 + b.y * lh), 0.0034, lift, WHITE)
	var py := 0.301
	var ps := 0.016
	_shape(st, [Vector2(-0.03 - ps * 0.5, py), Vector2(-0.03 + ps * 0.5, py), Vector2(-0.03, py + ps * 0.92)], lift, GREEN)
	_shape(st, [Vector2(-ps * 0.45, py), Vector2(ps * 0.45, py), Vector2(ps * 0.45, py + ps * 0.9), Vector2(-ps * 0.45, py + ps * 0.9)], lift, ZONE_RED)
	var circ := []
	for i in 14:
		var ang := TAU * i / 14.0
		circ.append(Vector2(0.03 + cos(ang) * ps * 0.48, py + ps * 0.46 + sin(ang) * ps * 0.48))
	_shape(st, circ, lift, Color(0.16, 0.36, 0.78))
	var lines := [[0.0, 0.088], [0.004, 0.08], [-0.002, 0.084], [0.0, 0.072], [-0.01, 0.06]]
	for i in lines.size():
		var y := 0.33 + 0.0118 * i
		var w: float = lines[i][1]
		var cx: float = lines[i][0]
		_stroke(st, Vector2(cx - w * 0.5, y), Vector2(cx + w * 0.5, y), 0.0032 if i > 0 else 0.0042, lift, INK)
	P.grp0(st)


# Block letters of our own: strokes in a 1 x 1 box.
static func _letter(ch: String) -> Array:
	match ch:
		"F": return [[Vector2(0.08, 0.0), Vector2(0.08, 1.0)], [Vector2(0.0, 0.96), Vector2(0.9, 0.96)], [Vector2(0.0, 0.52), Vector2(0.72, 0.52)]]
		"A": return [[Vector2(0.05, 0.0), Vector2(0.5, 1.0)], [Vector2(0.5, 1.0), Vector2(0.95, 0.0)], [Vector2(0.24, 0.38), Vector2(0.76, 0.38)]]
		"M": return [[Vector2(0.06, 0.0), Vector2(0.06, 1.0)], [Vector2(0.06, 1.0), Vector2(0.5, 0.42)], [Vector2(0.5, 0.42), Vector2(0.94, 1.0)],
				[Vector2(0.94, 1.0), Vector2(0.94, 0.0)]]
	var o := []   # "O": an oval in ten strokes
	for i in 10:
		var a0 := TAU * i / 10.0
		var a1 := TAU * (i + 1) / 10.0
		o.append([Vector2(0.5 + 0.43 * cos(a0), 0.5 + 0.47 * sin(a0)), Vector2(0.5 + 0.43 * cos(a1), 0.5 + 0.47 * sin(a1))])
	return o


# A straight stroke from a to b (u, v), w wide, wrapped onto the tank in short pieces so it follows the curve.
static func _stroke(st: SurfaceTool, a: Vector2, b: Vector2, w: float, lift: float, col: Color) -> void:
	var d := (b - a)
	var n := Vector2(-d.y, d.x).normalized() * w * 0.5
	var ext := d.normalized() * w * 0.35   # (a little past each end, so the strokes of a letter join)
	a -= ext
	b += ext
	var pieces := maxi(1, ceili(absf(b.x - a.x) / 0.006))
	for i in pieces:
		var p0 := a.lerp(b, float(i) / pieces)
		var p1 := a.lerp(b, float(i + 1) / pieces)
		var um := (p0.x + p1.x) * 0.5
		var out := Vector3(cos(PI * 0.5 - um / R), 0.0, sin(PI * 0.5 - um / R))
		CP._quad(st, _wrap(p0.x - n.x, p0.y - n.y, lift), _wrap(p1.x - n.x, p1.y - n.y, lift),
				_wrap(p1.x + n.x, p1.y + n.y, lift), _wrap(p0.x + n.x, p0.y + n.y, lift), col, out)


# A small flat shape (a convex outline in u, v), wrapped onto the tank.
static func _shape(st: SurfaceTool, pts: Array, lift: float, col: Color) -> void:
	var c := Vector2.ZERO
	for p: Vector2 in pts:
		c += p
	c /= pts.size()
	var out := Vector3(cos(PI * 0.5 - c.x / R), 0.0, sin(PI * 0.5 - c.x / R))
	for i in pts.size():
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[(i + 1) % pts.size()]
		CP._tri(st, _wrap(c.x, c.y, lift), _wrap(p0.x, p0.y, lift), _wrap(p1.x, p1.y, lift), col, out)


# ---------------------------------------------------------------- the E action's poses

static func _ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


# How far each moving part has gone at time t after the press: [pin out (m), lever down (rad), horn up (rad),
# horn swing (rad), needle drop (rad)]. Everything from t alone, so every screen plays the same thing.
static func pose_at(t: float) -> Array:
	if t <= 0.0 or t >= ANIM_TIME:
		return [0.0, 0.0, 0.0, 0.0, 0.0]
	var pin := PIN_TRAVEL * _ease(t / PIN_OUT) * (1.0 - _ease((t - DONE) / (ANIM_TIME - DONE)))
	var on := _ease((t - AIM_FROM) / (SPRAY_FROM - AIM_FROM)) * (1.0 - _ease((t - SPRAY_TO) / (DONE - SPRAY_TO)))
	var spraying := clampf((t - SPRAY_FROM) / 0.2, 0.0, 1.0) * (1.0 - clampf((t - SPRAY_TO) / 0.15, 0.0, 1.0))
	var lever := SQUEEZE * on + 0.012 * sin(t * 41.0) * spraying   # (a hand's tremble on it while it sprays)
	var horn := AIM * on + 0.03 * sin(t * 6.3) * spraying
	var swing := 0.07 * sin(t * 3.4 + 0.4) * spraying   # (sweeping the foam a little side to side)
	var sag := NEEDLE_DROP * _ease((t - SPRAY_FROM) / (SPRAY_TO - SPRAY_FROM)) * (1.0 - _ease((t - SPRAY_TO) / (ANIM_TIME - SPRAY_TO)))
	return [pin, lever, horn, swing, sag]


# Where the foam leaves the horn at rest (prop space), and which way it points.
static func mouth_rest() -> Vector3:
	return HORN_PIVOT + Vector3(0.0, 0.0, MOUTH_AT)
