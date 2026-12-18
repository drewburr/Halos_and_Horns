# Heavenly / Hellish Blacksmith (base medieval/building_blacksmith_blue: refined_village_a.gd `_blacksmith`, a framed
# workshop (ridge along x, door in the front wall) against a beehive forge whose stone hood faces the street, a square
# then round stack, the anvil on its stump in the yard, a quench trough, a coal bunker, bellows and a weapon rack).
# Third pass (note #25, Dec 18), rebuilt from an empty file. One smithy, two trades:
#   heaven: the smith of Isaiah 2:4, who beats swords into ploughshares. The rack holds no swords: two new ploughshares
#     hang on it on S-hooks and a pruning hook leans against it. What else Heaven forges hangs in the bay by the door
#     on brass pegs: halos, a coil of gold harp wire, a little lyre; a fresh halo cools on the anvil. A painted sign (a
#     halo over an anvil) on a scrolled bracket with a white rose climbing the corner post to it, a brass lantern,
#     a horseshoe nailed over the forge mouth heels up (the luck held), the fire burning clean and gold, the stack's
#     smoke a small white cloud. Sky-blue shutters and a box of white lilies at the side window, lilies by the hood and
#     under the back window, a neat stack of split ash for the forge, doves on the ridge and one drinking at the trough.
#   hell: the brimstone forge, making chains for the damned. The fire roars, yellow brimstone crusts its lip, the coal
#     and the flue; a soot plume blackens the hood, black smoke pours from the cracked, iron-banded stack. The bay by
#     the door hangs with manacles, a spiked collar and a loop of chain; a red-hot shackle lies on the anvil, more chain
#     in a heap by the wall; cursed blades stand in a barrel; a skull on the rack's post. The sign hangs by one chain,
#     split, an upside-down horseshoe on it, bats on its bracket, a cobweb in its corner; the horseshoe over the mouth
#     hangs heels down. The side window is boarded, its box fallen in the grass; the back shutter hangs off one hinge,
#     its fellow fallen; slag and scorched ground by the mouth, a broken cart wheel against the wall, a collapsed charred
#     woodpile, slipped and fallen slates, a burnt patch on the roof, the quench water dark and oily.
# Everything is placed in the builder's own (raw) coordinates and mapped onto the fitted model by F(). Anything resting
# on a face stands 5 mm or more off it.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")
const FlameFX = preload("res://scripts/flame_fx.gd")

const GOLD := Color(0.96, 0.8, 0.42)

# the workshop (builder numbers)
const ZT := 1.06          # the front wall's timber faces (its plaster at 1.0)
const XT := -3.78         # the west wall's timber faces (plaster -3.72)
const ZBT := -3.68        # the back wall's timber faces (plaster -3.62)
const ZC := -1.31         # the ridge line
const HALF := 2.41        # ridge to eave, across
const YE := 2.443         # the eave (the slates' top)
const RIDGE_TOP := 3.885
const RS := 0.4961        # sin and cos of the roof's pitch (29.7 degrees)
const RC := 0.8682
# the forge
const SC := Vector2(1.45, -1.32)   # the stack
const MZ := 1.55                   # the hood's front face
const MX := 1.72                   # the mouth's middle (0.84 wide, floor 0.78, springing 1.30, crown 1.72)
const AC := Vector3(-0.15, 0.0, 3.3)   # the anvil's stump
const SIGN_X := -3.635             # the west corner post's middle

# a board turned so its grain (x) runs along z
const ALONG_Z := Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0))


# The builder's numbers -> the fitted model (_fit's scale and shift, probed Dec 17).
static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * 0.998836 - 0.012486, p.y * 1.000378 + 0.008767, p.z * 1.0015 + 0.070012)


static var _own := {}
static var _fire := {}
static var _water: Material


static func material(bucket: String) -> Material:
	if _own.has(bucket):
		return _own[bucket]
	var RV: GDScript = load("res://scripts/refined_village_a.gd")
	var RM: GDScript = load("res://scripts/refined_models.gd")
	var m: Material
	match bucket:
		"own_oak_hell":
			m = HH.cond_mat(RV._mat("oak"), 1.0)
		"own_oak_holy":
			m = HH.cond_mat(RV._mat("oak"), -1.0)
		"own_stone_hell":
			m = HH.cond_mat(RV._mat("stone"), 1.0)
		"own_glow_holy":
			m = RM._glow(Color(1.0, 0.84, 0.58), 1.3)
		"own_forge_back":
			var fb := StandardMaterial3D.new()
			fb.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			fb.vertex_color_use_as_albedo = true
			fb.vertex_color_is_srgb = true
			m = fb
		"own_cloud":
			m = load("res://scripts/cloud_houses.gd").material("cloud")
		"own_soot":
			var s := StandardMaterial3D.new()
			s.vertex_color_use_as_albedo = true
			s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			s.roughness = 1.0
			m = s
		"own_slag":
			m = RM._paint(Color.WHITE, 0.15, 0.1)
		_:
			m = RM._paint(Color.WHITE, 0.8, 0.0)
	_own[bucket] = m
	return m


static func _colors(hv: bool, look: int) -> Dictionary:
	if hv:
		return {
			"paint": [Color(0.36, 0.56, 0.84), Color(0.42, 0.6, 0.86)][look],
			"white": Color(0.96, 0.96, 0.94),
			"petal": Color(0.99, 0.98, 0.95),
			"cream": Color(0.98, 0.93, 0.78),
			"leaf": Color(0.27, 0.5, 0.22),
			"leaf2": Color(0.34, 0.58, 0.27),
			"soil": Color(0.3, 0.21, 0.14),
			"wood": [Color(0.8, 0.65, 0.42), Color(0.9, 0.86, 0.78)][look],
			"log": Color(0.72, 0.6, 0.45),
			"end": Color(0.9, 0.8, 0.62),
			"steel": Color(0.82, 0.83, 0.86),
			"metal": GOLD,
		}
	return {
		"board": [Color(0.32, 0.27, 0.22), Color(0.38, 0.3, 0.25)][look],
		"rust": Color(0.3, 0.15, 0.08),
		"iron": Color(0.12, 0.11, 0.1),
		"dead": Color(0.2, 0.14, 0.09),
		"dead2": Color(0.3, 0.2, 0.12),
		"bone": Color(0.76, 0.69, 0.55),
		"bat": Color(0.07, 0.06, 0.065),
		"web": Color(0.8, 0.79, 0.76),
		"slate": [Color(0.25, 0.21, 0.2), Color(0.42, 0.12, 0.09)][look],
		"stone": [Color(0.33, 0.28, 0.27, 0.2), Color(0.52, 0.2, 0.15, 0.2)][look],
		"char": Color(0.06, 0.05, 0.045),
		"sulphur": Color(0.86, 0.78, 0.22),
		"metal": Color(0.3, 0.15, 0.08),
	}


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3170 + (0 if hv else 50) + look * 7
	var C := _colors(hv, look)
	if hv:
		_heaven(k, C, rng)
	else:
		_hell(k, C, rng)


# The forge's fire (FlameFX cards on the coal bed), the swords off the rack in heaven, the quench water in hell.
static func adjust(root: Node3D, hv: bool, _look: int) -> void:
	if not _fire.has(hv):
		var st := FlameFX.begin()
		FlameFX.bed(st, F(Vector3(MX, 0.86, 1.27)), 0.26, 0.11, 0.42 if hv else 0.9, 0.31, {"embers": 0.3 if hv else 0.95})
		_fire[hv] = st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "ForgeFire"
	mi.mesh = _fire[hv]
	mi.material_override = FlameFX.material("gold" if hv else "hell")
	FlameFX.dress(mi)
	root.add_child(mi)
	var gone := []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = n
		var nm := String(m.name)
		if hv and nm.begins_with("Arm"):
			gone.append(m)   # (the swords: heaven's rack holds ploughshares)
		elif not hv and nm == "Water":
			if _water == null:
				var w := StandardMaterial3D.new()
				w.albedo_color = Color(0.11, 0.035, 0.025)
				w.roughness = 0.05
				w.metallic = 0.3
				_water = w
			m.material_override = _water
	for m: MeshInstance3D in gone:
		m.get_parent().remove_child(m)
		m.free()


# ================================================================ small makers (raw space in, fitted out)

static func _box(k, st: SurfaceTool, c: Vector3, sz: Vector3, col: Color, bas := Basis(), ch := 0.004, grain := false) -> void:
	if grain:
		k.board(st, F(c), sz, col, bas, ch)
	else:
		k.cbox(st, F(c), sz, ch, col, bas)


static func _bar(k, st: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color, n := 8) -> void:
	k.bar(st, F(a), F(b), r, col, n)


static func _tube(k, st: SurfaceTool, pts: Array, r: float, col: Color, n := 6) -> void:
	k.tube(st, pts.map(func(p: Vector3) -> Vector3: return F(p)), r, col, n)


static func _blob(k, st: SurfaceTool, c: Vector3, r: Vector3, col: Color, lat := 5, lon := 8, lump := 0.0) -> void:
	k.blob(st, F(c), r, col, lat, lon, lump)


static func _axis(ax: Vector3) -> Basis:
	ax = ax.normalized()
	var x := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, ax, x.cross(ax))


# A frame on a wall: local x along u, y up, z out of the face at o; turned in the wall's plane by ang about the local
# point piv (a shutter hanging off one hinge).
static func _frame(o: Vector3, u: Vector3, n: Vector3, ang := 0.0, piv := Vector2.ZERO) -> Transform3D:
	var wall := Transform3D(Basis(u, Vector3.UP, n), o)
	var turn := Transform3D(Basis(Vector3.BACK, ang), Vector3(piv.x, piv.y, 0)) * Transform3D(Basis(), Vector3(-piv.x, -piv.y, 0))
	return wall * turn


static func _lb(k, st: SurfaceTool, T: Transform3D, c: Vector3, sz: Vector3, col: Color, grain := false, ch := 0.004) -> void:
	if grain:
		k.board(st, F(T * c), sz, col, T.basis, ch)
	else:
		k.cbox(st, F(T * c), sz, ch, col, T.basis)


static func _nail(k, st: SurfaceTool, at: Vector3, out: Vector3, col: Color) -> void:
	k.lathe(st, [[0.0, -0.002, col], [0.008, -0.002], [0.008, 0.002], [0.0, 0.004]], 6, F(at), Callable(), _axis(out))


# A flat plate: the outline pts (raw, star-shaped round its middle, in a plane facing nrm), th thick.
static func _plate(k, s: SurfaceTool, pts_raw: Array, th: float, col: Color, nrm: Vector3) -> void:
	var pts := pts_raw.map(func(p: Vector3) -> Vector3: return F(p))
	var n := nrm.normalized()
	var c := Vector3.ZERO
	for p: Vector3 in pts:
		c += p
	c /= pts.size()
	var f := pts.map(func(p: Vector3) -> Vector3: return p + n * th * 0.5)
	var b := pts.map(func(p: Vector3) -> Vector3: return p - n * th * 0.5)
	var m := pts.size()
	k.grp(s)
	for i in m:
		k.tri(s, c + n * th * 0.5, f[i], f[(i + 1) % m], col, n)
	k.grp(s)
	for i in m:
		k.tri(s, c - n * th * 0.5, b[(i + 1) % m], b[i], col.darkened(0.1), -n)
	for i in m:
		var i1 := (i + 1) % m
		var o: Vector3 = ((pts[i] as Vector3) + (pts[i1] as Vector3)) * 0.5 - c
		o -= n * o.dot(n)
		k.grp(s)
		k.quad(s, f[i], f[i1], b[i1], b[i], col.darkened(0.05), o)


# A leaf: a pointed blade from root along dir, folded a little along its rib, drawn both sides. nrm: its face.
static func _leaf(k, st: SurfaceTool, root: Vector3, dir: Vector3, nrm: Vector3, len: float, wid: float, col: Color) -> void:
	dir = dir.normalized()
	var w := nrm.cross(dir).normalized()
	nrm = dir.cross(w).normalized() * signf(dir.cross(w).dot(nrm))
	var R := F(root)
	var Tp := F(root + dir * len)
	var A := F(root + dir * len * 0.38 + w * wid * 0.5 - nrm * wid * 0.12)
	var B := F(root + dir * len * 0.38 - w * wid * 0.5 - nrm * wid * 0.12)
	var o := nrm * 0.0012
	k.tri(st, R, A, Tp, col, nrm)
	k.tri(st, R, Tp, B, col, nrm)
	k.tri(st, R - o, A - o, Tp - o, col.darkened(0.15), -nrm)
	k.tri(st, R - o, Tp - o, B - o, col.darkened(0.15), -nrm)


# A white lily: a stem, three blades, a six-lobed trumpet facing `face`, stamens.
static func _lily(k, base: Vector3, h: float, face: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var top := base + Vector3.UP * h + face * h * 0.18
	_tube(k, st, [base, base + Vector3.UP * h * 0.55 + face * h * 0.04, top], 0.0055, C["leaf"], 5)
	for i in 3:
		var a := rng.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a))
		var w := Vector3(-d.z, 0, d.x)
		var dir := (d * 0.45 + Vector3.UP).normalized()
		_leaf(k, st, base + Vector3.UP * 0.01, dir, dir.cross(w), h * rng.randf_range(0.55, 0.75), 0.028, C["leaf"])
	var dir := (face + Vector3.UP * 0.2).normalized()
	var b := _axis(dir)
	var lobes := func(a: float) -> float: return absf(cos(a * 3.0))
	var p: Color = C["petal"]
	var prof := [[0.006, 0.0, p.darkened(0.08)], [0.011, 0.022], [0.02, 0.045, p], [0.036, 0.064, null, false, 0.35], [0.05, 0.072, null, false, 0.6]]
	k.lathe(st, prof, 12, F(top), lobes, b)
	var inner := []
	for i in range(prof.size() - 1, -1, -1):
		var q: Array = prof[i].duplicate()
		q[0] = float(q[0]) * 0.93
		q[1] = float(q[1]) + 0.002
		inner.append(q)
	inner[0] = [inner[0][0], inner[0][1], p.darkened(0.04), false, 0.6]
	k.lathe(st, inner, 12, F(top), lobes, b)
	for i in 3:
		var a := TAU * i / 3.0
		var tip := top + b * Vector3(cos(a) * 0.014, 0.068, sin(a) * 0.014)
		k.bar(st, F(top + dir * 0.012), F(tip), 0.0016, C["leaf2"], 3)
		k.blob(st, F(tip), Vector3(0.004, 0.006, 0.004), Color(0.82, 0.46, 0.16), 3, 5)


# A bed of white lilies: a low mound of soil (c, half extents), n lilies facing `face`.
static func _lily_bed(k, C: Dictionary, rng: RandomNumberGenerator, c: Vector3, half: Vector3, face: Vector3, n: int) -> void:
	_blob(k, k.st("paint"), c + Vector3.DOWN * 0.015, Vector3(half.x + 0.04, 0.05, half.z + 0.04), C["soil"], 5, 16, 0.1)
	for i in n:
		var t := (float(i) + 0.5) / n
		var p := c + Vector3((t - 0.5) * 2.0 * half.x, 0.02, (t - 0.5) * 2.0 * half.z) + Vector3(rng.randf_range(-0.03, 0.03), 0, rng.randf_range(-0.03, 0.03))
		_lily(k, p, rng.randf_range(0.4, 0.6), (face + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5))).normalized(), C, rng)


# A perching dove, feet at `feet`, facing `face` (level), scale sc.
static func _bird(k, feet: Vector3, face: Vector3, sc: float, col: Color, beak: Color, eye: Color, leg: Color) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var st: SurfaceTool = k.st("paint")
	var f := Vector3(face.x, 0, face.z).normalized()
	var s := Vector3.UP.cross(f).normalized()
	var bf := (f * cos(0.3) + Vector3.UP * sin(0.3)).normalized()
	var bu := bf.cross(s).normalized()
	if bu.y < 0.0:
		bu = -bu
	var c := feet + Vector3.UP * 0.085 * sc
	CH._ell(k, st, F(c), Basis(bf, bu, s), Vector3(0.11, 0.07, 0.066) * sc, col, 7, 14)
	var head := c + f * 0.1 * sc + Vector3.UP * 0.075 * sc
	k.blob(st, F(head), Vector3.ONE * 0.046 * sc, col, 7, 12)
	k.lathe(st, [[0.0, -0.004, beak], [0.017 * sc, 0.0], [0.0, 0.05 * sc]], 8, F(head + f * 0.034 * sc - Vector3.UP * 0.004 * sc), Callable(), _axis(f + Vector3.DOWN * 0.1))
	for sg: float in [-1.0, 1.0]:
		k.blob(st, F(head + f * 0.022 * sc + s * sg * 0.041 * sc + Vector3.UP * 0.012 * sc), Vector3.ONE * 0.0085 * sc, eye, 4, 8)
	var td := (-f * cos(0.32) - Vector3.UP * sin(0.32)).normalized()
	CH._ell(k, st, F(c + td * 0.15 * sc), Basis(td, td.cross(s).normalized(), s), Vector3(0.1, 0.012, 0.04) * sc, col.darkened(0.06), 4, 10)
	for sg: float in [-1.0, 1.0]:
		var wd := (bf * cos(0.25) - Vector3.UP * sin(0.25)).normalized()
		var ws := s * sg
		CH._ell(k, st, F(c + ws * 0.048 * sc + Vector3.UP * 0.012 * sc - bf * 0.03 * sc), Basis(wd, wd.cross(ws).normalized(), ws), Vector3(0.115, 0.047, 0.016) * sc, col.darkened(0.08), 5, 12)
		var hip := c - Vector3.UP * 0.05 * sc + s * sg * 0.022 * sc
		var ft := feet + s * sg * 0.022 * sc + Vector3.UP * 0.006
		k.bar(st, F(hip), F(ft), 0.0055 * sc, leg, 5)
		for t: float in [-0.5, 0.0, 0.5]:
			k.bar(st, F(ft), F(ft + f.rotated(Vector3.UP, t) * 0.035 * sc - Vector3.UP * 0.002), 0.0035 * sc, leg, 4)


# A horseshoe in the plane facing `face`, centre c, radius r, bar rb; `up` is where its heels point.
static func _horseshoe(k, s: SurfaceTool, c: Vector3, face: Vector3, up: Vector3, r: float, rb: float, col: Color) -> void:
	var x := up.cross(face).normalized()
	var pts := []
	for i in 15:
		var a := deg_to_rad(125.0 + 290.0 * i / 14.0)
		pts.append(c + (x * cos(a) + up * sin(a)) * r)
	_tube(k, s, pts, rb, col, 8)
	for e: int in [0, 14]:
		_blob(k, s, pts[e], Vector3.ONE * rb * 1.25, col, 4, 8)


# Chain links along a path (raw), every other one turned a quarter; big: a link's radius, r its wire.
static func _chain(k, st: SurfaceTool, path: Array, big: float, r: float, col: Color) -> void:
	var pts := []
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var n := maxi(1, int(a.distance_to(b) / (big * 1.5)))
		for j in n:
			pts.append(a.lerp(b, float(j) / n))
	pts.append(path[-1])
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var d := (b - a).normalized()
		var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		var ax := side if i % 2 == 0 else d.cross(side).normalized()
		k.torus(st, F((a + b) * 0.5), ax, big, r, col.darkened(0.08 * (i % 2)), 8, 3)


# A cobweb in a corner: radial threads from it between edge directions da and db (in one plane), sagging rings.
static func _cobweb(k, corner: Vector3, da: Vector3, db: Vector3, L: float, col: Color) -> void:
	var st: SurfaceTool = k.st("paint")
	for i in 5:
		var t := float(i) / 4.0
		var d := da.slerp(db, t)
		_bar(k, st, corner, corner + d * L * (1.0 if i > 0 and i < 4 else 0.8), 0.0017, col, 3)
	for ring in 3:
		var rr := L * (0.3 + 0.24 * ring)
		var pts := []
		for i in 9:
			var t := lerpf(0.06, 0.94, float(i) / 8.0)
			pts.append(corner + da.slerp(db, t) * rr * (1.0 - 0.12 * sin(t * PI)))
		_tube(k, st, pts, 0.0014, col, 3)


# ================================================================ heaven

static func _heaven(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	# the side (west) window: shutters folded back, a box of lilies and little roses
	for s: float in [-1.0, 1.0]:
		_shutter(k, _frame(Vector3(XT, 0.0, -1.31 + s * 0.408), Vector3(0, 0, s), Vector3(-1, 0, 0)), 1.1, 1.9, C, true)
	_window_box(k, _frame(Vector3(XT, 0.0, -1.31), Vector3(0, 0, 1), Vector3(-1, 0, 0)), C, rng)
	# the back window's shutters, lilies under it, the stack of split ash
	for s: float in [-1.0, 1.0]:
		_shutter(k, _frame(Vector3(-2.07 + s * 0.358, 0.0, ZBT), Vector3(s, 0, 0), Vector3(0, 0, -1)), 1.15, 1.9, C, true)
	_lily_bed(k, C, rng, Vector3(-2.07, 0.0, -3.86), Vector3(0.32, 0, 0.04), Vector3.FORWARD, 5)
	_woodpile(k, C, true, rng)
	# by the hood: a bed of lilies
	_lily_bed(k, C, rng, Vector3(0.72, 0.0, 1.22), Vector3(0.07, 0, 0.24), Vector3.LEFT, 5)
	# the bay right of the door: what Heaven's smith makes
	_holy_work(k, C)
	_sign(k, C, true)
	_lantern(k)
	_rose(k, C, rng)
	_holy_rack(k, C)
	# a fresh halo cooling on the anvil's face
	k.torus(k.st("gilt"), F(Vector3(AC.x + 0.19, 1.02 + 0.016, 3.29)), Vector3.UP, 0.085, 0.012, GOLD, 24, 6)
	# a horseshoe over the forge mouth, heels up
	_horseshoe(k, k.st("gilt"), Vector3(MX, 2.0, MZ + 0.024), Vector3.BACK, Vector3.UP, 0.085, 0.017, GOLD)
	_nail(k, k.st("gilt"), Vector3(MX, 1.922, MZ + 0.042), Vector3.BACK, GOLD)
	# the back of the mouth glows a soft gold over clean coals
	_mouth_back(k, false)
	# the stack's smoke leaves as a little white cloud
	var cl: SurfaceTool = k.st("own_cloud")
	for b: Array in [[Vector3(1.5, 6.04, -1.33), 0.17], [Vector3(1.66, 6.22, -1.42), 0.2], [Vector3(1.52, 6.36, -1.56), 0.17],
			[Vector3(1.86, 6.3, -1.36), 0.15], [Vector3(1.76, 6.5, -1.62), 0.13]]:
		var r: float = b[1]
		_blob(k, cl, b[0], Vector3(r * 1.15, r, r), Color.WHITE, 9, 16, 0.08)
	# doves: two on the ridge, one drinking at the trough
	var dv := [C["white"], Color(0.86, 0.6, 0.56), Color(0.08, 0.06, 0.06)]
	_bird(k, Vector3(-3.05, RIDGE_TOP + 0.004, ZC), Vector3(0.7, 0, 0.7), 1.0, dv[0], dv[1], dv[2], dv[1])
	_bird(k, Vector3(-2.55, RIDGE_TOP + 0.004, ZC), Vector3(-0.6, 0, 0.8), 0.95, dv[0], dv[1], dv[2], dv[1])
	_bird(k, Vector3(1.3, 0.564, 3.155), Vector3(0.15, 0, -1.0), 0.95, dv[0], dv[1], dv[2], dv[1])


# A board-and-batten shutter folded back flat on a wall (frame T: x 0 at the hinge, z out of the timber faces).
# broken: its boards split off short at the foot.
static func _shutter(k, T: Transform3D, y0: float, y1: float, C: Dictionary, hv: bool, broken := false) -> void:
	var w := 0.34
	var h := y1 - y0
	var st: SurfaceTool = k.st("paint") if hv else k.st("own_oak_hell")
	var col: Color = C["paint"] if hv else C["board"]
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var bw := (w - 0.008) / 3.0
	var up := T.basis * Basis(Vector3.BACK, PI * 0.5)
	for i in 3:
		var hh := h - (0.09 * i if broken else 0.0)
		k.board(st, F(T * Vector3(bw * 0.5 + i * (bw + 0.004), y0 + h - hh * 0.5, 0.016)), Vector3(hh, bw, 0.022), col.darkened(0.04 * (i % 2)), up, 0.004)
	for yy: float in [y0 + 0.15, y1 - 0.15]:
		_lb(k, st, T, Vector3(w * 0.5, yy, 0.034), Vector3(w - 0.04, 0.08, 0.018), col.darkened(0.06), true)
		_lb(k, ms, T, Vector3(w * 0.32, yy, 0.0445), Vector3(w * 0.6, 0.032, 0.005), C["metal"], false, 0.0015)
		k.bar(ms, F(T * Vector3(-0.004, yy - 0.035, 0.02)), F(T * Vector3(-0.004, yy + 0.035, 0.02)), 0.009, C["metal"], 8)


# The west window's box on brass brackets under the sill (frame T at the window's middle on the timber faces), planted.
static func _window_box(k, T: Transform3D, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var col: Color = C["paint"]
	_lb(k, st, T, Vector3(0, 0.91, 0.2), Vector3(0.8, 0.18, 0.02), col)
	_lb(k, st, T, Vector3(0, 0.91, 0.025), Vector3(0.8, 0.18, 0.02), col)
	for e: float in [-1.0, 1.0]:
		_lb(k, st, T, Vector3(e * 0.39, 0.91, 0.1125), Vector3(0.02, 0.18, 0.155), col)
	_lb(k, st, T, Vector3(0, 0.83, 0.1125), Vector3(0.76, 0.02, 0.155), col.darkened(0.1))
	_lb(k, st, T, Vector3(0, 1.007, 0.211), Vector3(0.82, 0.014, 0.012), C["white"])
	k.quad(st, F(T * Vector3(-0.38, 0.965, 0.035)), F(T * Vector3(0.38, 0.965, 0.035)), F(T * Vector3(0.38, 0.965, 0.19)), F(T * Vector3(-0.38, 0.965, 0.19)), C["soil"], Vector3.UP)
	var g: SurfaceTool = k.st("gilt")
	for x: float in [-0.28, 0.28]:
		k.bar(g, F(T * Vector3(x, 0.64, -0.055)), F(T * Vector3(x, 0.815, 0.18)), 0.008, GOLD, 6)
		k.bar(g, F(T * Vector3(x, 0.812, -0.055)), F(T * Vector3(x, 0.812, 0.19)), 0.008, GOLD, 6)
	var out := T.basis.z.normalized()
	for i in 3:
		var x := -0.25 + 0.25 * i + rng.randf_range(-0.04, 0.04)
		_lily(k, T * Vector3(x, 0.965, 0.09), rng.randf_range(0.16, 0.22), (out + T.basis.x * rng.randf_range(-0.3, 0.3)).normalized(), C, rng)
	for i in 5:
		var x := -0.32 + 0.16 * i
		var c := T * Vector3(x, 1.02 + rng.randf_range(0.0, 0.03), 0.15)
		_blob(k, st, c, Vector3(0.03, 0.026, 0.03), C["petal"], 5, 10, 0.22)
		_blob(k, st, c + out * 0.018 + Vector3.UP * 0.005, Vector3.ONE * 0.015, C["cream"], 4, 8, 0.2)
		for j in 2:
			var d := (out * 0.6 + Vector3.DOWN * 0.8 + T.basis.x * rng.randf_range(-0.6, 0.6)).normalized()
			_leaf(k, st, T * Vector3(x + rng.randf_range(-0.05, 0.05), 0.98, 0.2), d, (out + Vector3.UP).normalized(), 0.1, 0.045, C["leaf2"])


# The back of the forge mouth: a panel 1.5 cm in front of its dark fill, the opening less 1 cm, lit by the fire from
# below: bright over the coals, dark brick up in the arch (hot: hell's deep red glow, else heaven's soft gold).
static func _mouth_back(k, hot: bool) -> void:
	var s: SurfaceTool = k.st("own_forge_back")
	var z := MZ - 0.48 + 0.015
	var r := 0.41
	var lo := Color(0.9, 0.36, 0.1) if hot else Color(1.0, 0.82, 0.55)
	var hi := Color(0.1, 0.03, 0.02) if hot else Color(0.3, 0.2, 0.12)
	var ol := [Vector3(MX - r, 0.79, z), Vector3(MX + r, 0.79, z)]
	for i in 13:
		var a := PI * i / 12.0
		ol.append(Vector3(MX + cos(a) * r, 1.30 + sin(a) * r, z))
	var c := Vector3(MX, 0.86, z)
	for i in ol.size():
		var p: Vector3 = ol[i]
		var q: Vector3 = ol[(i + 1) % ol.size()]
		var pm := c.lerp(p, 0.5)
		var qm := c.lerp(q, 0.5)
		for t: Array in [[c, qm, pm], [pm, q, p], [pm, qm, q]]:   # (clockwise seen from the front: Godot's front faces)
			for v: Vector3 in t:
				s.set_normal(Vector3.BACK)
				s.set_color(lo.lerp(hi, smoothstep(0.8, 1.7, v.y)))
				s.set_uv(Vector2.ZERO)
				s.add_vertex(F(v))


# A neat stack of split ash against the back wall (heaven), or the same stack collapsed and charred (hell).
static func _woodpile(k, C: Dictionary, hv: bool, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var r := 0.07
	if hv:
		for row in 4:
			for i in 4 - row:
				var x := -3.48 + (i + row * 0.5) * 0.142
				var y := r + 0.004 + row * 0.122
				var col: Color = (C["log"] as Color).darkened(rng.randf_range(0.0, 0.12))
				var a := Vector3(x, y, -3.73)
				var b := Vector3(x, y, -4.16)
				k.bar(st, F(a), F(b), r, col, 8, true)
				k.lathe(st, [[r * 0.9, 0.0, C["end"]], [0.0, 0.004]], 8, F(b + Vector3(0, 0, -0.002)), Callable(), _axis(Vector3.FORWARD))
		return
	# hell: fallen, scattered, charred: [middle, yaw, height]
	var logs := [[Vector3(-3.4, r, -3.9), 0.3], [Vector3(-3.15, r, -4.05), -0.2], [Vector3(-2.8, r, -3.85), 0.9],
			[Vector3(-3.6, r, -4.32), 1.4], [Vector3(-3.27, 0.215, -3.97), 1.5], [Vector3(-2.75, r, -4.3), -0.6]]
	for e: Array in logs:
		var c: Vector3 = e[0]
		var d := Vector3(sin(float(e[1])), 0, cos(float(e[1])))
		var col: Color = (C["char"] as Color).lerp(C["board"], rng.randf_range(0.0, 0.5))
		k.bar(st, F(c - d * 0.22), F(c + d * 0.22), r, col, 8, true)


# ---------------------------------------------------------------- heaven's wares

# The bay right of the door (x -1.42..-0.59 over its rail at 1.47): halos on brass pegs, a coil of gold harp wire, a lyre.
static func _holy_work(k, C: Dictionary) -> void:
	var g: SurfaceTool = k.st("gilt")
	var z0 := 0.995
	for p: Vector2 in [Vector2(-1.22, 2.13), Vector2(-0.86, 2.16), Vector2(-1.07, 1.75), Vector2(-0.74, 1.8)]:
		_bar(k, g, Vector3(p.x, p.y, z0), Vector3(p.x, p.y, 1.085), 0.01, GOLD, 8)
		_blob(k, g, Vector3(p.x, p.y, 1.087), Vector3(0.016, 0.016, 0.008), GOLD, 4, 8)
	# the halos, hanging from their tops
	k.torus(g, F(Vector3(-1.22, 2.13 - 0.12 + 0.012, 1.04)), Vector3.BACK, 0.12, 0.012, GOLD, 28, 6)
	k.torus(g, F(Vector3(-0.86, 2.16 - 0.15 + 0.012, 1.05)), Vector3.BACK, 0.15, 0.014, GOLD.lightened(0.05), 32, 6)
	# a coil of gold wire: three turns hanging off its peg
	var coil := []
	for i in 49:
		var t := float(i) / 48.0
		var a := PI * 0.5 + TAU * 3.0 * t
		coil.append(Vector3(-1.07 + cos(a) * 0.075, 1.75 - 0.075 + 0.006 + sin(a) * 0.075, 1.02 + 0.03 * t))
	_tube(k, g, coil, 0.0045, GOLD, 5)
	# a little lyre: two horn-curved arms, a yoke, a sound box, five strings
	var lc := Vector3(-0.74, 1.62, 1.04)
	for s: float in [-1.0, 1.0]:
		_tube(k, g, [lc + Vector3(s * 0.05, -0.08, 0), lc + Vector3(s * 0.09, 0.0, 0), lc + Vector3(s * 0.075, 0.1, 0), lc + Vector3(s * 0.1, 0.16, 0)], 0.009, GOLD, 6)
	_bar(k, g, lc + Vector3(-0.095, 0.145, 0), lc + Vector3(0.095, 0.145, 0), 0.008, GOLD, 6)
	_box(k, k.st("own_oak_holy"), lc + Vector3(0, -0.1, 0), Vector3(0.13, 0.05, 0.03), C["wood"], Basis(), 0.006, true)
	for i in 5:
		var x := -0.04 + 0.02 * i
		_bar(k, g, lc + Vector3(x, -0.076, 0.004), lc + Vector3(x, 0.138, 0.004), 0.0018, GOLD.lightened(0.15), 3)


# The sign's scrolled bracket off the west corner post (droop: its end bent down).
static func _bracket(k, ms: SurfaceTool, col: Color, droop := 0.0) -> void:
	var x := SIGN_X
	_box(k, ms, Vector3(x, 2.0, ZT + 0.007), Vector3(0.07, 0.34, 0.012), col, Basis(), 0.003)
	_tube(k, ms, [Vector3(x, 2.15, ZT + 0.01), Vector3(x, 2.15, 1.5), Vector3(x, 2.15 - droop * 0.5, 1.7), Vector3(x, 2.15 - droop, 1.8)], 0.014, col, 8)
	_bar(k, ms, Vector3(x, 1.86, ZT + 0.01), Vector3(x, 2.15, 1.42), 0.011, col, 6)
	var e := Vector3(x, 2.15 - droop, 1.8)
	var pts := []
	for i in 11:
		var a := PI * 0.5 - TAU * 0.85 * i / 10.0
		var rr := lerpf(0.05, 0.02, float(i) / 10.0)
		pts.append(e + Vector3(0, -0.05 + sin(a) * rr, cos(a) * rr))
	_tube(k, ms, pts, 0.008, col, 6)


# The sign, hung across the street-front off the west corner post (its faces to +-x).
static func _sign(k, C: Dictionary, hv: bool) -> void:
	var x := SIGN_X
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	_bracket(k, ms, C["metal"] if hv else C["rust"], 0.0 if hv else 0.05)
	if hv:
		for z: float in [1.3, 1.67]:
			k.torus(ms, F(Vector3(x, 2.146, z)), Vector3.BACK, 0.022, 0.005, GOLD, 10, 4)
			_bar(k, ms, Vector3(x, 2.12, z), Vector3(x, 1.955, z), 0.006, GOLD, 5)
			k.torus(ms, F(Vector3(x, 1.952, z)), Vector3.BACK, 0.014, 0.004, GOLD, 10, 4)
		_box(k, k.st("paint"), Vector3(x, 1.75, 1.485), Vector3(0.035, 0.38, 0.52), C["paint"], Basis(), 0.006)
		var g: SurfaceTool = k.st("gilt")
		for s: float in [-1.0, 1.0]:
			var fx := x + s * (0.0175 + 0.004)
			# a gilt fillet round the board's edge
			for e: Array in [[Vector3(fx, 1.925, 1.485), Vector3(0.008, 0.022, 0.5)], [Vector3(fx, 1.575, 1.485), Vector3(0.008, 0.022, 0.5)],
					[Vector3(fx, 1.75, 1.24), Vector3(0.008, 0.326, 0.022)], [Vector3(fx, 1.75, 1.73), Vector3(0.008, 0.326, 0.022)]]:
				_box(k, g, e[0], e[1], GOLD, Basis(), 0.002)
			# the emblem: a halo over an anvil
			var ex := x + s * (0.0175 + 0.008)
			k.torus(g, F(Vector3(x + s * (0.0175 + 0.013), 1.84, 1.485)), Vector3.RIGHT, 0.055, 0.008, GOLD, 20, 5)
			_box(k, g, Vector3(ex, 1.735, 1.475), Vector3(0.008, 0.035, 0.2), GOLD, Basis(), 0.002)
			_plate(k, g, [Vector3(ex, 1.752, 1.575), Vector3(ex, 1.718, 1.575), Vector3(ex, 1.735, 1.64)], 0.008, GOLD, Vector3(s, 0, 0))
			_box(k, g, Vector3(ex, 1.69, 1.475), Vector3(0.008, 0.06, 0.07), GOLD, Basis(), 0.002)
			_box(k, g, Vector3(ex, 1.648, 1.475), Vector3(0.008, 0.028, 0.15), GOLD, Basis(), 0.002)
		return
	# hell: the board hangs from one chain at its near end, split along its length, an upside-down horseshoe on it
	var ir: SurfaceTool = k.st("iron")
	var rust: Color = C["rust"]
	k.torus(ir, F(Vector3(x, 2.146, 1.3)), Vector3.BACK, 0.022, 0.005, rust, 10, 4)
	_chain(k, ir, [Vector3(x, 2.12, 1.3), Vector3(x, 1.99, 1.305)], 0.018, 0.005, rust)
	var B := Basis(Vector3.RIGHT, 0.6)
	var H := Vector3(x, 1.975, 1.305)
	var P := func(v: Vector3) -> Vector3: return H + B * v
	var ob: SurfaceTool = k.st("own_oak_hell")
	var col: Color = C["board"]
	_box(k, ob, P.call(Vector3(0, -0.11, 0.19)), Vector3(0.52, 0.175, 0.035), col.darkened(0.1), B * ALONG_Z, 0.005, true)
	_box(k, ob, P.call(Vector3(0, -0.3, 0.17)), Vector3(0.46, 0.175, 0.035), col.darkened(0.25), B * Basis(Vector3.RIGHT, -0.04) * ALONG_Z, 0.005, true)
	k.torus(ir, F(P.call(Vector3(0, -0.012, -0.03))), Vector3.RIGHT, 0.014, 0.004, rust, 10, 4)
	_horseshoe(k, ir, P.call(Vector3(0.0175 + 0.018, -0.2, 0.2)), B * Vector3.RIGHT, B * Vector3.DOWN, 0.07, 0.014, rust)
	_nail(k, ir, P.call(Vector3(0.0175 + 0.034, -0.13, 0.2)), B * Vector3.RIGHT, C["iron"])
	# the other chain, snapped, three links left
	_chain(k, ir, [Vector3(x, 2.12, 1.67), Vector3(x, 2.0, 1.68)], 0.018, 0.005, rust)
	k.torus(ir, F(Vector3(x, 2.146, 1.67)), Vector3.BACK, 0.022, 0.005, rust, 10, 4)
	# bats hanging under the bracket, a cobweb in its corner
	for z: float in [1.47, 1.585]:
		_bat(k, Vector3(x, 2.133, z), C)
	_cobweb(k, Vector3(x, 2.13, ZT + 0.018), Vector3.DOWN, Vector3.BACK, 0.1, C["web"])


# A bat hanging by its feet from `at`, wings folded round it, facing +x.
static func _bat(k, at: Vector3, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("paint")
	var col: Color = C["bat"]
	for s: float in [-1.0, 1.0]:
		_bar(k, st, at + Vector3(0, 0, s * 0.008), at + Vector3(0, -0.025, s * 0.012), 0.003, col, 4)
	_blob(k, st, at + Vector3(0, -0.07, 0), Vector3(0.026, 0.05, 0.022), col.lightened(0.08), 5, 8)
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	for s: float in [-1.0, 1.0]:
		CH._ell(k, st, F(at + Vector3(0.004, -0.07, s * 0.018)), Basis(Vector3.DOWN, Vector3.RIGHT, Vector3.BACK), Vector3(0.06, 0.03, 0.012), col, 4, 8)
	var hd := at + Vector3(0, -0.128, 0)
	_blob(k, st, hd, Vector3(0.018, 0.016, 0.017), col.lightened(0.05), 4, 8)
	for s: float in [-1.0, 1.0]:
		k.lathe(st, [[0.007, 0.0, col], [0.0, 0.02]], 5, F(hd + Vector3(0, -0.01, s * 0.009)), Callable(), _axis(Vector3(0, -1, s * 0.4)))
		_blob(k, k.st("ember"), hd + Vector3(0.015, 0.002, s * 0.007), Vector3.ONE * 0.003, Color(1, 0.3, 0.1), 3, 5)


# A brass lantern on a bracket off the right door post, a warm soft light.
static func _lantern(k) -> void:
	var ms: SurfaceTool = k.st("gilt")
	var x := -1.509
	_box(k, ms, Vector3(x, 1.98, ZT + 0.011), Vector3(0.07, 0.2, 0.01), GOLD)
	_bar(k, ms, Vector3(x, 2.05, ZT + 0.01), Vector3(x, 2.05, ZT + 0.3), 0.011, GOLD)
	_bar(k, ms, Vector3(x, 1.9, ZT + 0.01), Vector3(x, 2.05, ZT + 0.2), 0.008, GOLD)
	var top := Vector3(x, 2.03, ZT + 0.27)
	k.torus(ms, F(top + Vector3(0, -0.005, 0)), Vector3.RIGHT, 0.018, 0.005, GOLD, 10, 4)
	k.lathe(ms, [[0.0, -0.13, GOLD], [0.112, -0.13], [0.112, -0.118, null, true], [0.0, -0.03]], 4, F(top), Callable(), Basis(Vector3.UP, PI / 4.0))
	for cx: float in [-0.068, 0.068]:
		for cz: float in [-0.068, 0.068]:
			_bar(k, ms, top + Vector3(cx, -0.33, cz), top + Vector3(cx, -0.13, cz), 0.008, GOLD, 6)
	_box(k, ms, top + Vector3(0, -0.343, 0), Vector3(0.165, 0.026, 0.165), GOLD, Basis(), 0.006)
	k.lathe(ms, [[0.03, 0.0, GOLD], [0.0, -0.05]], 8, F(top + Vector3(0, -0.356, 0)), Callable())
	var gl: SurfaceTool = k.st("own_glow_holy")
	for f: Array in [[Vector3(0, 0, 1), Vector3(1, 0, 0)], [Vector3(1, 0, 0), Vector3(0, 0, -1)], [Vector3(0, 0, -1), Vector3(-1, 0, 0)], [Vector3(-1, 0, 0), Vector3(0, 0, 1)]]:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var a: Vector3 = top + n * 0.062 - u * 0.062
		var b: Vector3 = top + n * 0.062 + u * 0.062
		k.quad(gl, F(a + Vector3.UP * -0.326), F(b + Vector3.UP * -0.326), F(b + Vector3.UP * -0.134), F(a + Vector3.UP * -0.134), Color.WHITE, n)


# A climbing cane: from root, wandering up through the given waypoints (x, y), on the plane z.
static func _cane(rng: RandomNumberGenerator, root: Vector3, ways: Array, z: float, wob: float) -> Array:
	var pts := [root]
	var prev := root
	for w: Vector2 in ways:
		var nxt := Vector3(w.x, w.y, z)
		var n := maxi(1, int(prev.distance_to(nxt) / 0.12))
		for j in n:
			var p := prev.lerp(nxt, float(j + 1) / n)
			if j < n - 1:
				p += Vector3(rng.randf_range(-wob, wob), rng.randf_range(-wob, wob) * 0.4, 0)
			pts.append(p)
		prev = nxt
	return pts


# A white rose climbing the west corner post up to the sign's bracket: three canes, leaves, roses in clusters.
static func _rose(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var z := ZT + 0.05
	var root := Vector3(-3.42, -0.02, 1.2)
	var canes := [
		_cane(rng, root, [Vector2(-3.48, 0.5), Vector2(-3.58, 1.0), Vector2(-3.56, 1.5), Vector2(-3.48, 1.85), Vector2(-3.33, 2.2)], z, 0.03),
		_cane(rng, root, [Vector2(-3.38, 0.55), Vector2(-3.28, 1.1), Vector2(-3.42, 1.6), Vector2(-3.5, 2.0), Vector2(-3.44, 2.28)], z, 0.03),
		_cane(rng, root, [Vector2(-3.36, 0.42), Vector2(-3.18, 0.9), Vector2(-3.12, 1.3), Vector2(-3.26, 1.72)], z, 0.03),
	]
	var stem: Color = (C["leaf"] as Color).darkened(0.25)
	for cn: Array in canes:
		_tube(k, st, cn, 0.009, stem, 6)
		for j in range(2, cn.size()):
			var p: Vector3 = cn[j]
			if p.y < 0.45:
				continue
			for sg: float in [-1.0, 1.0]:
				if rng.randf() < 0.25:
					continue
				var d := Vector3(sg * rng.randf_range(0.5, 1.0), rng.randf_range(-0.2, 0.8), 0.25).normalized()
				_leaf(k, st, p + Vector3(0, 0, 0.004), d, Vector3(rng.randf_range(-0.2, 0.2), 0.25, 1.0).normalized(), rng.randf_range(0.055, 0.075), 0.04, C["leaf"] if rng.randf() < 0.5 else C["leaf2"])
			if p.y > 0.8 and rng.randf() < 0.5:
				var bc := p + Vector3(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.02, 0.04), 0.035)
				var r := rng.randf_range(0.03, 0.04)
				_blob(k, st, bc, Vector3(r, r * 0.85, r), C["petal"], 5, 10, 0.22)
				_blob(k, st, bc + Vector3(0, r * 0.15, r * 0.6), Vector3.ONE * r * 0.5, C["cream"], 4, 8, 0.2)
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		_leaf(k, st, root + Vector3(0, 0.03, 0.02), Vector3(cos(a), 0.6, sin(a) * 0.5 + 0.3).normalized(), Vector3(0, 1, 0.4).normalized(), 0.09, 0.05, C["leaf"])


# Heaven's rack: no swords; two new ploughshares on S-hooks, a pruning hook leaning on the top rail.
static func _holy_rack(k, C: Dictionary) -> void:
	var g: SurfaceTool = k.st("gilt")
	var stl: SurfaceTool = k.st("iron")
	for z: float in [2.33, 2.77]:
		_tube(k, g, [Vector3(-3.35, 1.3, z), Vector3(-3.35, 1.35, z), Vector3(-3.3, 1.375, z), Vector3(-3.25, 1.35, z), Vector3(-3.248, 1.27, z), Vector3(-3.222, 1.235, z)], 0.006, GOLD, 5)
		var x := -3.212
		_plate(k, stl, [Vector3(x, 1.225, z - 0.1), Vector3(x, 1.225, z + 0.1), Vector3(x, 1.11, z + 0.115), Vector3(x, 0.93, z + 0.02), Vector3(x, 1.09, z - 0.095)], 0.01, C["steel"], Vector3.RIGHT)
		_box(k, g, Vector3(x, 1.205, z), Vector3(0.016, 0.03, 0.05), GOLD, Basis(), 0.003)
	# the pruning hook
	var foot := Vector3(-2.99, 0.0, 2.55)
	var top := Vector3(-3.245, 1.3, 2.55)
	var d := (top - foot).normalized()
	_bar(k, k.st("own_oak_holy"), foot + d * 0.01, top + d * 0.06, 0.016, C["wood"], 8)
	k.torus(g, F(top + d * 0.05), d, 0.019, 0.005, GOLD, 12, 4)
	var bl := []
	for i in 9:
		var t := float(i) / 8.0
		var a := t * PI * 0.95
		bl.append(top + d * (0.06 + 0.14 * sin(a * 0.5 + 0.2)) + Vector3(0.07 * (1.0 - cos(a)), 0.05 * sin(a), 0))
	_tube(k, stl, bl, 0.008, C["steel"], 6)


# ================================================================ hell

static func _hell(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var ir: SurfaceTool = k.st("iron")
	# the west window boarded, its box fallen in the grass, the brackets bent
	_boarded(k, C, rng)
	_fallen_box(k, C, rng)
	for z: float in [-1.59, -1.03]:
		_tube(k, ir, [Vector3(-3.727, 0.64, z), Vector3(XT - 0.07, 0.72, z), Vector3(XT - 0.12, 0.74, z + 0.03), Vector3(XT - 0.15, 0.7, z + 0.05)], 0.008, C["rust"], 5)
	# the back window: one shutter hanging off its top hinge, the other fallen; a cobweb in its corner
	_shutter(k, _frame(Vector3(-2.07 - 0.358, 0.0, ZBT), Vector3(-1, 0, 0), Vector3(0, 0, -1), -0.42, Vector2(0.0, 1.75)), 1.15, 1.9, C, false, true)
	_fallen_shutter(k, Vector3(-1.5, 0.0, -4.15), 1.2, C)
	_cobweb(k, Vector3(-1.727, 1.893, -3.655), Vector3.LEFT, Vector3.DOWN, 0.17, C["web"])
	_woodpile(k, C, false, rng)
	# what the smith makes now: manacles, a collar and chain on the bay right of the door; more chain in a heap
	_hell_work(k, C)
	_chain_heap(k, Vector3(-0.95, 0.0, 1.32), C)
	_sign(k, C, false)
	_wheel(k, C)
	_blades(k, C)
	_skull(k, Vector3(-3.3, 1.425, 2.05), Vector3.RIGHT, C)
	# a red-hot shackle on the anvil, two cold ones by the stump
	var sp := [Vector3(AC.x + 0.08, 1.037, 3.24)]
	for i in 11:
		var a := -PI * 0.5 + PI * i / 10.0
		sp.append(Vector3(AC.x + 0.14 + cos(a) * 0.05, 1.037, 3.29 + sin(a) * 0.05))
	sp.append(Vector3(AC.x + 0.08, 1.037, 3.34))
	_tube(k, k.st("ember"), sp, 0.011, Color(1.0, 0.45, 0.15), 6)
	for p: Vector3 in [Vector3(0.36, 0.0, 3.55), Vector3(0.5, 0.0, 3.4)]:
		k.torus(ir, F(p + Vector3(0, 0.012, 0)), Vector3.UP, 0.055, 0.011, C["iron"], 14, 5)
	# the forge: a horseshoe heels-down over the mouth, a soot plume up the hood, sulphur on the lip, an ember back
	_horseshoe(k, ir, Vector3(MX + 0.02, 2.02, MZ + 0.024), Vector3.BACK, Vector3(0.18, -1, 0).normalized(), 0.085, 0.017, C["rust"])
	_nail(k, ir, Vector3(MX + 0.005, 2.1, MZ + 0.042), Vector3.BACK, C["iron"])
	_plume(k)
	_mouth_back(k, true)
	_sulphur(k, C, rng)
	_slag(k, rng)
	_scorch(k, rng)
	# the stack: an iron band where it is cracking, sulphur round the flue, black smoke; its cap's broken lip below
	var cc := Vector3(SC.x, 0.0, SC.y)
	k.lathe(ir, [[0.437, 4.97, C["rust"]], [0.449, 4.975], [0.449, 5.025], [0.437, 5.03]], 24, F(cc))
	_blob(k, ir, cc + Vector3(0.0, 5.0, 0.452), Vector3(0.016, 0.02, 0.01), C["iron"], 4, 6)
	for i in 16:
		var a := TAU * i / 16.0 + rng.randf_range(-0.1, 0.1)
		_blob(k, k.st("paint"), cc + Vector3(cos(a) * 0.37, 5.903, sin(a) * 0.37), Vector3(0.05, 0.016, 0.05) * rng.randf_range(0.8, 1.2), (C["sulphur"] as Color).lerp(Color(0.55, 0.6, 0.2), rng.randf_range(0.0, 0.4)).darkened(rng.randf_range(0.0, 0.3)), 4, 8, 0.3)
	var sm: SurfaceTool = k.st("own_cloud")
	for b: Array in [[Vector3(1.47, 6.08, -1.33), 0.2], [Vector3(1.38, 6.32, -1.5), 0.25], [Vector3(1.2, 6.6, -1.62), 0.29], [Vector3(1.55, 6.45, -1.35), 0.2],
			[Vector3(0.98, 6.85, -1.85), 0.27], [Vector3(1.2, 6.95, -1.6), 0.21]]:
		var r: float = b[1]
		_blob(k, sm, b[0], Vector3(r * 1.1, r * 0.9, r), Color(0.16, 0.14, 0.13).lightened(rng.randf_range(0.0, 0.1)), 9, 16, 0.1)
	_rubble(k, Vector3(2.9, 0.0, -3.45), 0.3, C, rng, 12)
	_box(k, k.st("own_stone_hell"), Vector3(2.7, 0.08, -3.75), Vector3(0.34, 0.12, 0.2), C["stone"], Basis(Vector3.UP, 0.6) * Basis(Vector3.BACK, 0.3), 0.02)
	# the roof: a burnt patch near the stack, slates slipped; fallen slates and rubble round the foot
	_burnt(k, C, rng)
	for s: Array in [[1.0, -3.2, 0.7, 0.4], [1.0, -2.4, 1.5, -0.5], [1.0, -1.85, 0.4, 0.7], [-1.0, -3.0, 1.0, -0.4], [-1.0, -1.9, 2.0, 0.6], [-1.0, -1.0, 0.6, 0.2]]:
		_box(k, k.st("paint"), _roof_pt(s[0], s[1], s[2], 0.014), Vector3(0.2, 0.012, 0.3), (C["slate"] as Color).lightened(rng.randf_range(0.0, 0.15)), _roof_basis(s[0], s[3]), 0.002)
	_ground_slates(k, C, rng, Vector3(-0.75, 0.0, -4.0), Vector3(0.25, 0, 0.12), 6)
	_ground_slates(k, C, rng, Vector3(-3.98, 0.0, -2.7), Vector3(0.12, 0, 0.6), 4)
	_rubble(k, Vector3(-0.3, 0.0, -3.88), 0.22, C, rng, 9)


# The west window boarded: two planks nailed across its posts, a third crossing them in a layer of its own.
static func _boarded(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_oak_hell")
	var ir: SurfaceTool = k.st("iron")
	var T := _frame(Vector3(XT, 0.0, -1.31), Vector3(0, 0, 1), Vector3(-1, 0, 0))
	var out := Vector3(-1, 0, 0)
	for pl: Array in [[1.27, 0.05], [1.74, -0.04]]:
		var yy: float = pl[0]
		var ang: float = pl[1]
		var c := Vector3(rng.randf_range(-0.03, 0.03), yy, 0.0185)
		var len := 1.14
		k.board(st, F(T * c), Vector3(len, 0.17, 0.025), (C["board"] as Color).darkened(rng.randf_range(0.0, 0.15)), T.basis * Basis(Vector3.BACK, ang), 0.005)
		for e: float in [-1.0, 1.0]:
			for q: float in [-0.045, 0.045]:
				var lp := c + Vector3(cos(ang), sin(ang), 0) * e * (len * 0.5 - 0.07) + Vector3(-sin(ang), cos(ang), 0) * q
				_nail(k, ir, T * Vector3(lp.x, lp.y, 0.031), out, C["iron"])
	var a := Vector2(-0.42, 1.2)
	var b := Vector2(0.42, 1.84)
	var mid := (a + b) * 0.5
	var d := (b - a).normalized()
	k.board(st, F(T * Vector3(mid.x, mid.y, 0.0465)), Vector3(a.distance_to(b) + 0.14, 0.15, 0.025), (C["board"] as Color).lightened(0.05), T.basis * Basis(Vector3.BACK, atan2(d.y, d.x)), 0.005)
	for e: float in [-1.0, 1.0]:
		var lp := mid + d * e * (a.distance_to(b) * 0.5)
		_nail(k, ir, T * Vector3(lp.x, lp.y, 0.0595), out, C["iron"])


# The west window's box, fallen on its back in the grass, soil and dead stalks spilt out of it.
static func _fallen_box(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_oak_hell")
	var col: Color = C["board"]
	# (local: x away from the wall, y up, z along the wall; its open top faces +x)
	var T := Transform3D(Basis(Vector3.UP, 0.18), Vector3(-3.98, 0.0, -1.25))
	var bz := T.basis * ALONG_Z
	k.board(st, F(T * Vector3(-0.09, 0.012, 0)), Vector3(0.8, 0.02, 0.18), col.darkened(0.1), bz, 0.004)
	k.board(st, F(T * Vector3(-0.09, 0.18, 0)), Vector3(0.8, 0.02, 0.18), col, bz, 0.004)
	k.board(st, F(T * Vector3(-0.17, 0.096, 0)), Vector3(0.76, 0.15, 0.02), col.darkened(0.15), bz, 0.004)
	for e: float in [-1.0, 1.0]:
		_lb(k, st, T, Vector3(-0.09, 0.096, e * 0.39), Vector3(0.16, 0.15, 0.02), col, false)
	var ps: SurfaceTool = k.st("paint")
	_blob(k, ps, T * Vector3(0.06, 0.02, 0.05), Vector3(0.16, 0.05, 0.36), Color(0.16, 0.11, 0.08), 4, 12, 0.2)
	for i in 6:
		var base := T * Vector3(0.0, 0.05 + rng.randf_range(0.0, 0.08), -0.3 + 0.12 * i)
		var dir := (T.basis.x + Vector3.UP * rng.randf_range(-0.1, 0.5) + T.basis.z * rng.randf_range(-0.4, 0.4)).normalized()
		var tip := base + dir * rng.randf_range(0.16, 0.3)
		_tube(k, ps, [base, base.lerp(tip, 0.5) + Vector3.UP * 0.03, tip], 0.004, C["dead"] if i % 2 == 0 else C["dead2"], 4)
		if i % 2 == 1:
			_leaf(k, ps, base.lerp(tip, 0.6), Vector3(0.3, -1.0, 0.2), Vector3(0, 0.2, 1.0), 0.06, 0.03, C["dead2"])


# A shutter fallen flat in the grass (yaw about up).
static func _fallen_shutter(k, at: Vector3, yaw: float, C: Dictionary) -> void:
	var T := Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI * 0.5), at + Vector3(0, 0.006, 0))
	var st: SurfaceTool = k.st("own_oak_hell")
	var w := 0.34
	var h := 0.75
	var bw := (w - 0.008) / 3.0
	var along := T.basis * Basis(Vector3.BACK, PI * 0.5)
	for i in 3:
		var hh := h - 0.07 * i
		k.board(st, F(T * Vector3(-w * 0.5 + bw * 0.5 + i * (bw + 0.004), -h * 0.5 + hh * 0.5, 0.011)), Vector3(hh, bw, 0.022), (C["board"] as Color).darkened(0.05 * i), along, 0.004)
	for yy: float in [-h * 0.5 + 0.15, h * 0.5 - 0.15]:
		k.board(st, F(T * Vector3(0, yy, 0.029)), Vector3(w - 0.04, 0.08, 0.018), (C["board"] as Color).darkened(0.1), T.basis, 0.004)


# The bay right of the door: manacles on a peg, a spiked collar, a loop of heavy chain between two pegs.
static func _hell_work(k, C: Dictionary) -> void:
	var ir: SurfaceTool = k.st("iron")
	var col: Color = C["iron"]
	var rust: Color = C["rust"]
	for p: Vector2 in [Vector2(-1.25, 2.18), Vector2(-0.98, 2.2), Vector2(-0.7, 2.2), Vector2(-1.15, 1.76)]:
		_bar(k, ir, Vector3(p.x, p.y, 0.993), Vector3(p.x, p.y, 1.09), 0.011, rust, 6)
		_blob(k, ir, Vector3(p.x, p.y, 1.09), Vector3(0.016, 0.016, 0.008), rust, 4, 6)
	# manacles: links down from the peg to a swivel ring, two cuffs on short chains
	_chain(k, ir, [Vector3(-1.25, 2.165, 1.07), Vector3(-1.25, 2.04, 1.06)], 0.018, 0.005, col)
	k.torus(ir, F(Vector3(-1.25, 2.02, 1.05)), Vector3.BACK, 0.016, 0.006, col, 10, 4)
	for s: float in [-1.0, 1.0]:
		_chain(k, ir, [Vector3(-1.25 + s * 0.01, 2.005, 1.05), Vector3(-1.25 + s * 0.05, 1.96, 1.045)], 0.014, 0.004, col)
		var cc := Vector3(-1.25 + s * 0.075, 1.9, 1.035)
		k.torus(ir, F(cc), Vector3.BACK, 0.045, 0.011, col.lightened(0.05), 18, 5)
		_blob(k, ir, cc + Vector3(s * 0.05, 0.0, 0.0), Vector3(0.014, 0.022, 0.013), col, 4, 6)
	# the loop of chain, sagging between two pegs
	var loop := []
	for i in 13:
		var t := float(i) / 12.0
		loop.append(Vector3(lerpf(-0.98, -0.7, t), 2.18 - 0.36 * sin(t * PI), 1.06))
	_chain(k, ir, loop, 0.022, 0.0065, col)
	# the collar: a broad iron ring, spikes inward, hanging off its peg
	var cc := Vector3(-1.15, 1.76 - 0.1 + 0.012, 1.04)
	k.torus(ir, F(cc), Vector3.BACK, 0.1, 0.016, col, 24, 6)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var dir := Vector3(cos(a), sin(a), 0)
		k.lathe(ir, [[0.011, 0.0, col], [0.0, 0.045]], 6, F(cc + dir * 0.088), Callable(), _axis(-dir))


# A heap of chain on the ground.
static func _chain_heap(k, c: Vector3, C: Dictionary) -> void:
	var ir: SurfaceTool = k.st("iron")
	for ring in 2:
		var pts := []
		var r := 0.19 - ring * 0.07
		for i in 11:
			var a := TAU * i / 10.0 + ring * 0.7
			pts.append(c + Vector3(cos(a) * r * 1.2, 0.014 + ring * 0.028, sin(a) * r * 0.8))
		_chain(k, ir, pts, 0.024, 0.0075, (C["iron"] as Color).lerp(C["rust"], 0.3 * ring))
	_chain(k, ir, [c + Vector3(0.24, 0.014, 0.0), c + Vector3(0.45, 0.014, 0.1), c + Vector3(0.6, 0.014, 0.05)], 0.024, 0.0075, C["rust"])


# A broken cart wheel leaning against the west bay: a hub, spokes (two snapped), a felloe with a piece gone.
static func _wheel(k, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("paint")
	var ir: SurfaceTool = k.st("iron")
	var wood: Color = C["board"]
	var th := 0.16
	var c := Vector3(-3.22, 0.475, 1.2)
	var u := Vector3.RIGHT
	var v := Vector3(0, cos(th), -sin(th))
	var n := u.cross(v)
	var R := 0.45
	var rim := []
	for i in 22:
		var a := deg_to_rad(-70.0 + 300.0 * i / 21.0)
		rim.append(c + (u * cos(a) + v * sin(a)) * R)
	_tube(k, st, rim, 0.032, wood, 6)
	var tyre := []
	for i in 22:
		var a := deg_to_rad(-62.0 + 285.0 * i / 21.0)
		tyre.append(c + (u * cos(a) + v * sin(a)) * (R + 0.036))
	_tube(k, ir, tyre, 0.011, C["rust"], 5)
	k.lathe(st, [[0.0, -0.1, wood], [0.07, -0.1], [0.08, -0.05], [0.08, 0.05], [0.07, 0.1], [0.0, 0.1]], 10, F(c), Callable(), _axis(n))
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var dir := u * cos(a) + v * sin(a)
		var len := R - 0.03
		if i == 2:
			len = 0.2
		elif i == 6:
			continue
		_bar(k, st, c + dir * 0.07, c + dir * len, 0.018, wood.darkened(0.05 * (i % 2)), 6)


# A barrel of cursed blades by the west bay: black, notched, their grips bound in bone.
static func _blades(k, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("paint")
	var ir: SurfaceTool = k.st("iron")
	var c := Vector3(-3.05, 0.0, 1.66)
	var wood: Color = (C["board"] as Color).darkened(0.1)
	k.lathe(st, [[0.0, 0.0, wood], [0.23, 0.0], [0.26, 0.18], [0.27, 0.35], [0.26, 0.52], [0.23, 0.7], [0.205, 0.7], [0.2, 0.62, Color(0.05, 0.04, 0.03)], [0.0, 0.62]], 18, F(c))
	for y: float in [0.1, 0.6]:
		k.lathe(ir, [[0.256, y - 0.025, C["rust"]], [0.264, y - 0.02], [0.264, y + 0.02], [0.256, y + 0.025]], 18, F(c))
	var dark := Color(0.08, 0.07, 0.07)
	for i in 4:
		var a := TAU * i / 4.0 + 0.5
		var foot := c + Vector3(cos(a) * 0.09, 0.64, sin(a) * 0.09)
		var d := (Vector3(cos(a) * 0.18, 1.0, sin(a) * 0.18)).normalized()
		var side := d.cross(Vector3(-sin(a), 0, cos(a))).normalized()
		var flat := side.cross(d).normalized()
		var bl := 0.42 + 0.05 * (i % 2)
		var cross := foot + d * bl
		_box(k, ir, foot + d * bl * 0.5, Vector3(0.042, bl, 0.008), dark, Basis(side, d, flat), 0.002)
		for j in 3:   # notches along one edge: teeth bent out of it
			var p := foot + d * (bl * (0.35 + 0.18 * j))
			k.tri(ir, F(p + side * 0.02), F(p + side * 0.02 + d * 0.05), F(p + side * 0.045 + d * 0.01), dark, flat)
			k.tri(ir, F(p + side * 0.02), F(p + side * 0.045 + d * 0.01), F(p + side * 0.02 + d * 0.05), dark, -flat)
		_tube(k, ir, [cross + side * -0.1 - d * 0.03, cross + side * -0.05, cross + side * 0.05, cross + side * 0.1 - d * 0.03], 0.011, dark, 6)
		_bar(k, st, cross, cross + d * 0.15, 0.016, (C["bone"] as Color).darkened(0.1 * (i % 2)), 6)
		for t: float in [0.03, 0.07, 0.11]:
			k.torus(ir, F(cross + d * t), d, 0.018, 0.0035, C["rust"], 8, 3)
		_blob(k, ir, cross + d * 0.175, Vector3.ONE * 0.026, dark, 5, 8, 0.2)


# A skull on a post's top, facing `face`.
static func _skull(k, at: Vector3, face: Vector3, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("paint")
	var col: Color = C["bone"]
	var s := Vector3.UP.cross(face).normalized()
	var dark := Color(0.05, 0.035, 0.03)
	_blob(k, st, at + Vector3.UP * 0.08, Vector3(0.065, 0.06, 0.068), col, 7, 12, 0.03)
	_blob(k, st, at + Vector3.UP * 0.045 + face * 0.03, Vector3(0.046, 0.04, 0.05), col.darkened(0.05), 6, 10)
	for sg: float in [-1.0, 1.0]:
		_blob(k, st, at + Vector3.UP * 0.07 + face * 0.056 + s * sg * 0.024, Vector3(0.016, 0.016, 0.014), dark, 4, 8)
	_blob(k, st, at + Vector3.UP * 0.046 + face * 0.073, Vector3(0.008, 0.012, 0.008), dark, 3, 6)
	for i in 6:
		var p := at + Vector3.UP * 0.02 + face * 0.068 + s * (-0.025 + 0.01 * i)
		_box(k, st, p, Vector3(0.008, 0.012, 0.007), col.lightened(0.08), Basis(s, Vector3.UP, face), 0.002)


# The soot plume up the hood's face from the mouth: a fan of see-through black, thickest at the arch.
static func _plume(k) -> void:
	var st: SurfaceTool = k.st("own_soot")
	var z := MZ + 0.006
	var cols := 9
	var rows := 6
	var grid := []
	for i in rows + 1:
		var t := float(i) / rows
		var row := []
		for j in cols + 1:
			var q := float(j) / cols * 2.0 - 1.0
			var x := q * (0.5 + 0.22 * t)
			var bottom := (1.36 + sqrt(maxf(0.42 * 0.42 - x * x, 0.0)) + 0.03) if absf(x) < 0.42 else 1.39
			var outline := (2.3 + 0.45 * (1.0 - absf(x) / 0.8) - 0.09) if absf(x) < 0.8 else 2.2
			var y := minf(lerpf(bottom, 2.66, t), outline)
			var a := 0.82 * pow(1.0 - t, 1.3) * pow(1.0 - absf(q), 0.6)
			row.append([F(Vector3(MX + x, y, z)), Color(0.035, 0.03, 0.028, a)])
		grid.append(row)
	for i in rows:
		for j in cols:
			for tri: Array in [[grid[i][j], grid[i + 1][j + 1], grid[i][j + 1]], [grid[i][j], grid[i + 1][j], grid[i + 1][j + 1]]]:
				for e: Array in tri:
					st.set_normal(Vector3.BACK)
					st.set_color(e[1])
					st.set_uv(Vector2.ZERO)
					st.add_vertex(e[0])


# Brimstone: yellow crust on the mouth's sill and up its jambs, lumps of it in the coal bunker.
static func _sulphur(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var y: Color = C["sulphur"]
	for patch: Vector2 in [Vector2(MX - 0.3, 0.12), Vector2(MX + 0.06, 0.08), Vector2(MX + 0.3, 0.11)]:
		for j in 5:
			var x := patch.x + rng.randf_range(-patch.y, patch.y)
			_blob(k, st, Vector3(x, 0.784, 1.6 + rng.randf_range(-0.05, 0.06)), Vector3(rng.randf_range(0.025, 0.045), 0.008, rng.randf_range(0.02, 0.04)), Color(0.6, 0.56, 0.2).lerp(Color(0.4, 0.42, 0.16), rng.randf_range(0.0, 0.6)).darkened(rng.randf_range(0.1, 0.35)), 4, 8, 0.35)
	var cb := Vector3(3.24, 0.0, 2.85)
	for i in 7:
		var a := rng.randf() * TAU
		var r := rng.randf_range(0.0, 0.26)
		var dx := cos(a) * r
		var dz := sin(a) * r
		var h := 0.3 * maxf(0.0, 1.0 - (dx / 0.37) * (dx / 0.37) - (dz / 0.35) * (dz / 0.35))
		var s := rng.randf_range(0.05, 0.085)
		_blob(k, st, cb + Vector3(dx, h + s * 0.2, dz), Vector3(s * 1.2, s * 0.8, s), y.darkened(rng.randf_range(0.0, 0.25)), 5, 9, 0.3)


# A heap of slag by the hood: dark glassy clinker, a few lumps still glowing.
static func _slag(k, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_slag")
	var c := Vector3(0.5, 0.0, 1.68)
	for i in 14:
		var a := rng.randf() * TAU
		var d := rng.randf_range(0.0, 0.26)
		var s := rng.randf_range(0.06, 0.11) * (1.0 - d / 0.26 * 0.4)
		_blob(k, st, c + Vector3(cos(a) * d, s * 0.45 + (0.26 - d) * 0.35, sin(a) * d), Vector3(s * 1.2, s * 0.8, s), Color(0.09, 0.08, 0.085).lerp(Color(0.2, 0.12, 0.08), rng.randf_range(0.0, 0.5)), 5, 9, 0.35)
	for i in 3:
		var a := rng.randf() * TAU
		_blob(k, k.st("ember"), c + Vector3(cos(a) * 0.12, 0.1 + 0.03 * i, sin(a) * 0.12), Vector3(0.035, 0.028, 0.03), Color(1.0, 0.42, 0.12), 4, 7, 0.3)


# Scorched ground in front of the mouth.
static func _scorch(k, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var c := Vector3(MX, 0.004, 2.18)
	var n := 18
	var rim := []
	for i in n:
		var a := TAU * i / n
		rim.append(c + Vector3(cos(a) * 0.48, 0, sin(a) * 0.4) * rng.randf_range(0.75, 1.05))
	k.grp(st)
	for i in n:
		k.tri(st, F(c), F(rim[i]), F(rim[(i + 1) % n]), Color(0.09, 0.075, 0.065), Vector3.UP)
	for i in n:
		var p: Vector3 = rim[i]
		var q: Vector3 = rim[(i + 1) % n]
		k.quad(st, F(p), F(c + (p - c) * 1.25 + Vector3(0, -0.001, 0)), F(c + (q - c) * 1.25 + Vector3(0, -0.001, 0)), F(q), Color(0.3, 0.27, 0.24), Vector3.UP)


# A point on the workshop's roof (s +1 the front slope): x along the ridge, d up the slope from the eave, h off it.
static func _roof_pt(s: float, x: float, d: float, h: float) -> Vector3:
	return Vector3(x, YE + d * RS, ZC + s * HALF - s * d * RC) + Vector3(0, RC, s * RS) * h


static func _roof_basis(s: float, ang: float) -> Basis:
	var n := Vector3(0, RC, s * RS)
	var up := Vector3(0, RS, -s * RC)
	return Basis(Vector3.RIGHT.rotated(n, ang), n, up.rotated(n, ang))


# A burnt patch on the front slope by the forge: black, ragged, broken slates lying round it.
static func _burnt(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var n := 12
	var c := _roof_pt(1.0, -1.1, 1.2, 0.007)
	var rim := []
	for i in n:
		var a := TAU * i / n
		var r := rng.randf_range(0.65, 1.0)
		rim.append(_roof_pt(1.0, -1.1 + cos(a) * 0.42 * r, 1.2 + sin(a) * 0.5 * r, 0.007))
	k.grp(st)
	for i in n:
		k.tri(st, F(c), F(rim[i]), F(rim[(i + 1) % n]), Color(0.03, 0.025, 0.022), Vector3(0, RC, RS))
	for i in 8:
		var a := TAU * i / 8.0 + rng.randf_range(-0.2, 0.2)
		_box(k, st, _roof_pt(1.0, -1.1 + cos(a) * 0.46, 1.2 + sin(a) * 0.54, 0.016 + 0.003 * (i % 3)), Vector3(rng.randf_range(0.1, 0.17), 0.01, rng.randf_range(0.1, 0.2)), (C["slate"] as Color).lightened(rng.randf_range(0.05, 0.2)), _roof_basis(1.0, rng.randf_range(-0.6, 0.6)), 0.002)


# Slates fallen in the grass round c (each a little higher than the last: none share a plane).
static func _ground_slates(k, C: Dictionary, rng: RandomNumberGenerator, c: Vector3, half: Vector3, n: int) -> void:
	for i in n:
		var p := c + Vector3(rng.randf_range(-half.x, half.x), 0.012 + 0.004 * i, rng.randf_range(-half.z, half.z))
		var bas := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.06, 0.06))
		_box(k, k.st("paint"), p, Vector3(0.2, 0.012, 0.3) * rng.randf_range(0.55, 1.0), (C["slate"] as Color).darkened(rng.randf_range(0.0, 0.2)), bas, 0.002)


static func _rubble(k, c: Vector3, r: float, C: Dictionary, rng: RandomNumberGenerator, n: int) -> void:
	var st: SurfaceTool = k.st("own_stone_hell")
	for i in n:
		var a := rng.randf() * TAU
		var dd := rng.randf_range(0.0, r)
		var s := rng.randf_range(0.06, 0.12) * (1.0 - dd / r * 0.4)
		var p := c + Vector3(cos(a) * dd, s * 0.45 + (r - dd) * 0.22, sin(a) * dd)
		_blob(k, st, p, Vector3(s * 1.2, s * 0.8, s), C["stone"] * Color(rng.randf_range(0.8, 1.1), rng.randf_range(0.8, 1.1), rng.randf_range(0.8, 1.1), 1.0), 6, 12, 0.25)
