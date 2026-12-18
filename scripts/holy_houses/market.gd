# Heavenly / Hellish Market (base medieval/building_market_blue: refined_village_a.gd `_market`, a framed shop with a
# striped awning on two poles over its counter, produce bins on three trestles in front, a roof terrace with a hipped
# pavilion and its trestle table, a ladder up the left, a shingled stall on the right with bins stacked before it).
# Third pass (note #25, Dec 18), rebuilt from an empty file. Ted: "The market has fresh fruit at the demon market (why?)
# and the heavenly market has normal fresh human fruit as well." So the base's ordinary produce (its "fruit" bucket)
# is taken away (adjust) and each market sells its own:
#   heaven: the market where nobody pays. Golden apples that glow softly, pomegranates (some split, their seeds gold),
#     star fruit, bunches of pearl grapes, floury manna loaves, puffs of cloud-bread, honeycomb, a second bin of golden
#     apples. The counter: manna loaves on a board, honey jars, a vase of white lilies, a polished brass balance with a
#     golden apple in its pan. The stall: milk and honey (white jugs, a comb on a platter, cloud-bread); pearl grapes
#     hanging from its beam. A golden vine climbs the pavilion's front posts and hangs pearl grapes from its eave; a
#     white cloth on the angels' table with a bowl of pomegranates. A cream sign with a gilt frame and a golden apple
#     on the parapet; pails of white lilies by the door; a brass lantern on a bracket off the awning pole; window boxes
#     of white flowers at the back; doves on the parapet rail and one pecking crumbs by the bread. The awning
#     re-striped sky blue and cream (Morning) or white and gold (Gilded), clean.
#   hell: the market of what's gone off, run by demons for demons. Blackened, mould-furred apples crawling with
#     maggots, bunches of eyeball grapes (and a crate of loose eyeballs), ember-glowing peppers, gourds with glowing
#     carved faces, charred loaves, withered plums gone white with mould; clouds of flies (dark specks) over the worst.
#     The counter: charred loaves, a cleaver stuck in a stained block, a jar with eyeballs peeping out, a rusty scale
#     dragged down by a skull. Gourds and charred bread on the stall, ristras of ember peppers hanging from its beam
#     and from the pavilion's eave. A charred sign hanging off one nail with a worm-eaten apple core on it; a sickly
#     green lantern askew on a bent bracket; the back windows boarded; rotten apples spilled and a puddle of black rot
#     under the bins, rats at them; fallen shingles and rubble by the stall, broken crate boards; cobwebs; crows on the
#     parapet and the awning rail. The awning re-striped oxblood and soot (Charred) or ash and crimson (Hellstone),
#     grimed.
# Everything is placed in the builder's own (raw) coordinates and mapped onto the fitted model by F(). Produce that is
# turned (_rev) goes into own buckets fed only by _t3 (colour per corner, no UVs); Kit-made pieces go into others.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")
const RM = preload("res://scripts/refined_models.gd")

const GOLD := Color(0.96, 0.8, 0.42)

# _fit's scale and shift for this model (measured on the built model)
const SX := 0.997022
const SY := 0.992742
const SZ := 0.997768
const OX := -0.009094
const OY := 0.019632
const OZ := 0.024118

# the builder's numbers (raw)
const ZF := 0.45          # the front wall's plaster (timbers 3 cm proud)
const ZB := -3.9          # the back wall's
const CY := 1.13          # the counter's top (z 0.39..0.81, x -1.6..1.9)
const PAR_Z := 0.49       # the terrace parapet's front face (y 3.44..3.8), its rail y 3.8..3.88 (z 0.41..0.53)
const RAIL_Y := 3.88
const PAV_Z := 0.23       # the pavilion's front posts (x -0.4, 1.0, 2.4; 0.14 square; y 3.44..4.87)
const PAV_BEAM := 4.72    # its front eave beam's underside (z 0.16..0.30)
const POLE_X := 2.85      # the awning's poles (r 0.055, z 2.18, to y 2.7); its front rail y 2.64 z 2.18
const POLE_Z := 2.18
const STALL_TOP := 0.85   # the stall's trestle: x 3.65..4.35, z -2.65..-0.05
const STALL_BEAM := 2.11  # the stall's front beam's underside (z 0.14..0.26, x 3.1..5.3)

const APPLE := [[0.0, 0.1], [0.62, 0.0], [1.0, 0.42], [0.84, 0.86], [0.36, 1.0], [0.0, 0.86]]
const BALL := [[0.0, 0.0], [0.71, 0.146], [1.0, 0.5], [0.71, 0.854], [0.0, 1.0]]
const EYE := [[0.0, 0.0], [0.92, 0.3], [0.85, 0.78], [0.42, 0.96], [0.0, 1.0]]
const PEARL := [[0.0, 0.0], [0.87, 0.25], [0.87, 0.75], [0.0, 1.0]]
const LOAF := [[0.0, 0.0], [0.9, 0.0], [1.0, 0.16], [0.94, 0.45], [0.68, 0.78], [0.3, 0.95], [0.0, 1.0]]

# bin kinds: [item radius, grid across, extra on top, mound shade]
const KINDS := {
	"gold_apple": [0.064, 4, 5, Color(0.5, 0.33, 0.08)],
	"pomegranate": [0.078, 3, 3, Color(0.36, 0.07, 0.07)],
	"starfruit": [0.05, 3, 3, Color(0.55, 0.45, 0.12)],
	"pearl": [0.055, 2, 3, Color(0.62, 0.58, 0.5)],
	"manna": [0.078, 3, 3, Color(0.62, 0.5, 0.3)],
	"cloudbread": [0.085, 3, 2, Color(0.8, 0.76, 0.66)],
	"rotten_apple": [0.062, 4, 4, Color(0.12, 0.08, 0.04)],
	"eyes": [0.055, 2, 3, Color(0.28, 0.06, 0.05)],
	"loose_eyes": [0.05, 3, 4, Color(0.3, 0.05, 0.05)],
	"pepper": [0.03, 4, 6, Color(0.25, 0.04, 0.02)],
	"gourd": [0.11, 2, 1, Color(0.16, 0.12, 0.07)],
	"charred": [0.078, 3, 3, Color(0.09, 0.07, 0.06)],
	"plum": [0.052, 4, 4, Color(0.13, 0.06, 0.1)],
}
const HEAVEN_BINS := ["gold_apple", "pomegranate", "starfruit", "pearl", "manna", "cloudbread", "honeycomb", "gold_apple"]
const HELL_BINS := ["rotten_apple", "eyes", "pepper", "gourd", "charred", "plum", "loose_eyes", "gourd"]


static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * SX + OX, p.y * SY + OY, p.z * SZ + OZ)


static var _own := {}
static func material(bucket: String) -> Material:
	if _own.has(bucket):
		return _own[bucket]
	var m: Material
	match bucket:
		"own_fruit":
			m = RM._paint(Color.WHITE, 0.55, 0.0)
		"own_glow":
			m = _vc(0.35, 0.25, Color(1.0, 0.72, 0.3), 0.32)
		"own_pearl":
			m = _vc(0.12, 0.1, Color(0.95, 0.93, 1.0), 0.16)
		"own_eye":
			m = RM._paint(Color.WHITE, 0.12, 0.0)
		"own_ember":
			m = _vc(0.5, 0.0, Color(1.0, 0.28, 0.05), 0.7)
		"own_face":
			m = RM._glow(Color(1.0, 0.5, 0.1), 2.2)
		"own_honey", "own_jar":
			m = _vc(0.12, 0.0, Color(1.0, 0.6, 0.1), 0.1)
		"own_ooze":
			m = RM._paint(Color.WHITE, 0.06, 0.0)
		"own_lamp_holy":
			m = RM._glow(Color(1.0, 0.84, 0.58), 1.3)
		"own_lamp_hell":
			m = RM._glow(Color(0.6, 0.95, 0.28), 1.6)
		"own_fly":
			m = RM._paint(Color.WHITE, 0.3, 0.5)
		"own_oak_hell":
			m = HH.cond_mat(load("res://scripts/refined_village_a.gd")._mat("oak"), 1.0)
		_:
			m = RM._paint(Color.WHITE, 0.8, 0.0)
	_own[bucket] = m
	return m


static func _vc(rough: float, metal: float, emit: Color, e: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = rough
	m.metallic = metal
	m.emission_enabled = true
	m.emission = emit
	m.emission_energy_multiplier = e
	return m


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2525 + (0 if hv else 70) + look * 11
	var bins := _bins()
	var kinds: Array = HEAVEN_BINS if hv else HELL_BINS
	var tops := []
	for i in bins.size():
		tops.append(_heap(k, bins[i], kinds[i], rng))
	if hv:
		_heaven(k, look, rng)
	else:
		_hell(k, look, rng, tops)


# ================================================================ small parts

# A triangle in raw space, a colour per corner, wound to face `out` (only into _t3-fed buckets).
static func _t3(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color, out: Vector3) -> void:
	var A := F(a)
	var B := F(b)
	var C := F(c)
	if (B - A).cross(C - A).dot(out) > 0.0:
		var t := B
		B = C
		C = t
		var tc := cb
		cb = cc
		cc = tc
	st.set_color(ca)
	st.add_vertex(A)
	st.set_color(cb)
	st.add_vertex(B)
	st.set_color(cc)
	st.add_vertex(C)


# A turned shape in raw space: prof = [[radius, height], ...] bottom up in units of r and h, n sides, through xf (its
# local +y the axis). colf(t, a): each corner's colour (t = the profile point's index / last, a round it); shape(t, a):
# an optional multiplier on the radius (lumps, ribs, wrinkles).
static func _rev(k, st: SurfaceTool, xf: Transform3D, prof: Array, r: float, h: float, n: int, colf: Callable, shape := Callable()) -> void:
	k.grp(st)
	var last := prof.size() - 1
	var pt := func(i: int, a: float) -> Vector3:
		var rr: float = float(prof[i][0]) * r
		if shape.is_valid():
			rr *= float(shape.call(float(i) / last, a))
		return xf * Vector3(cos(a) * rr, float(prof[i][1]) * h, sin(a) * rr)
	for i in last:
		var r0: float = prof[i][0]
		var r1: float = prof[i + 1][0]
		var t0 := float(i) / last
		var t1 := float(i + 1) / last
		for j in n:
			var a0 := TAU * j / n
			var a1 := TAU * (j + 1) / n
			var am := (a0 + a1) * 0.5
			var ol := Vector3(cos(am), 0.0, sin(am)) * (float(prof[i + 1][1]) - float(prof[i][1])) * h - Vector3.UP * (r1 - r0) * r
			if ol.length() < 0.0000001:
				continue
			var o := xf.basis * ol
			var v00: Vector3 = pt.call(i, a0)
			var v01: Vector3 = pt.call(i, a1)
			var v10: Vector3 = pt.call(i + 1, a0)
			var v11: Vector3 = pt.call(i + 1, a1)
			var c00: Color = colf.call(t0, a0)
			var c01: Color = colf.call(t0, a1)
			var c10: Color = colf.call(t1, a0)
			var c11: Color = colf.call(t1, a1)
			if r0 < 0.00001:
				_t3(st, v00, v10, v11, c00, c10, c11, o)
			elif r1 < 0.00001:
				_t3(st, v00, v10, v01, c00, c10, c01, o)
			else:
				_t3(st, v00, v10, v11, c00, c10, c11, o)
				_t3(st, v00, v11, v01, c00, c11, c01, o)


static func _pose(rng: RandomNumberGenerator, tip: float) -> Basis:
	return Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-tip, tip)) * Basis(Vector3.BACK, rng.randf_range(-tip, tip))


# A Basis whose y is `ax`.
static func _axis(ax: Vector3) -> Basis:
	ax = ax.normalized()
	var x := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, ax, x.cross(ax))


# A cheap hash noise 0..1 of a few numbers.
static func _hn(a: float, b: float, c := 0.0) -> float:
	var v := sin(a * 12.9898 + b * 78.233 + c * 37.719) * 43758.5453
	return v - floor(v)


static func _box(k, st: SurfaceTool, c: Vector3, sz: Vector3, col: Color, bas := Basis(), ch := 0.003) -> void:
	k.cbox(st, F(c), sz, ch, col, bas)


static func _bar(k, st: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color, n := 6) -> void:
	k.bar(st, F(a), F(b), r, col, n)


static func _tube(k, st: SurfaceTool, pts: Array, r: float, col: Color, n := 5) -> void:
	k.tube(st, pts.map(func(p: Vector3) -> Vector3: return F(p)), r, col, n)


static func _lathe(k, st: SurfaceTool, prof: Array, n: int, at: Vector3, bas := Basis()) -> void:
	k.lathe(st, prof, n, F(at), Callable(), bas)


# A leaf (Kit tris, both sides): from root along dir, its face nrm.
static func _leaf(k, st: SurfaceTool, root: Vector3, dir: Vector3, nrm: Vector3, len: float, wid: float, col: Color) -> void:
	dir = dir.normalized()
	var w := nrm.cross(dir).normalized()
	nrm = dir.cross(w).normalized()
	var tip := F(root + dir * len)
	var a := F(root + dir * len * 0.4 + w * wid * 0.5)
	var b := F(root + dir * len * 0.4 - w * wid * 0.5)
	var R := F(root)
	var o := nrm * 0.0012
	k.tri(st, R, a, tip, col, nrm)
	k.tri(st, R, tip, b, col, nrm)
	k.tri(st, R - o, a - o, tip - o, col.darkened(0.15), -nrm)
	k.tri(st, R - o, tip - o, b - o, col.darkened(0.15), -nrm)


# A flat slab from a 2D outline (may be concave) at o in the plane u, v, th thick (Kit, into st).
static func _slab(k, st: SurfaceTool, outline: Array, T: Transform3D, th: float, col: Color) -> void:
	var idx := Geometry2D.triangulate_polygon(PackedVector2Array(outline))
	var f := []
	var b := []
	for p: Vector2 in outline:
		f.append(F(T * Vector3(p.x, p.y, th * 0.5)))
		b.append(F(T * Vector3(p.x, p.y, -th * 0.5)))
	var n := T.basis.z.normalized()
	k.grp(st)
	for t in range(0, idx.size(), 3):
		k.tri(st, f[idx[t]], f[idx[t + 1]], f[idx[t + 2]], col, n)
	k.grp(st)
	for t in range(0, idx.size(), 3):
		k.tri(st, b[idx[t]], b[idx[t + 1]], b[idx[t + 2]], col.darkened(0.1), -n)
	for i in outline.size():
		var i1 := (i + 1) % outline.size()
		var e: Vector2 = (outline[i1] as Vector2) - (outline[i] as Vector2)
		k.grp(st)
		k.quad(st, f[i], f[i1], b[i1], b[i], col.darkened(0.06), T.basis * Vector3(e.y, -e.x, 0))


# ================================================================ the bins

# The base's bins: [floor middle (raw), yaw, inner size, side height] (refined_village_a.gd _market / _crate).
static func _bins() -> Array:
	var out := []
	for e: Array in [[-1.95, 3.38, 0.1], [0.05, 3.48, -0.04], [2.05, 3.33, -0.12]]:
		var yaw: float = e[2]
		for s: float in [-1.0, 1.0]:
			var c := Vector3(float(e[0]), 0, float(e[1])) + Basis(Vector3.UP, yaw) * Vector3(s * 0.38, 0.5, 0)
			out.append([c + Vector3.UP * 0.022, yaw, Vector2(0.646, 0.646), 0.238])
	out.append([Vector3(3.8, 0.642, 1.6), -0.05, Vector2(0.846, 0.746), 0.528])
	out.append([Vector3(4.85, 0.022, 2.0), 0.4, Vector2(0.696, 0.646), 0.478])
	return out


# Heap one bin: a mound in the produce's shade and the produce on it (a jittered grid, a few more on top). Returns the
# heap's top middle (raw), for flies.
static func _heap(k, bin: Array, kind: String, rng: RandomNumberGenerator) -> Vector3:
	var fm: Vector3 = bin[0]
	var yaw: float = bin[1]
	var inner: Vector2 = bin[2]
	var hgt: float = bin[3]
	var b := Basis(Vector3.UP, yaw)
	if kind == "honeycomb":
		_comb_bin(k, fm, b, inner, hgt, rng)
		return fm + Vector3.UP * hgt
	var spec: Array = KINDS[kind]
	var r: float = spec[0]
	var shade: Color = spec[3]
	var base := maxf(hgt - r * 1.6, hgt * 0.3)
	var mound := func(u: float, v: float) -> float:
		return base + r * 1.2 * (1.0 - u * u) * (1.0 - v * v)
	var st: SurfaceTool = k.st("own_fruit")
	k.grp(st)
	var N := 4
	var P := func(u: float, v: float, y: float) -> Vector3:
		return fm + b * Vector3(u * inner.x * 0.5, mound.call(u, v) if y < 0.0 else y, v * inner.y * 0.5)
	for i in N:
		for j in N:
			var u0 := float(i) / N * 2.0 - 1.0
			var u1 := float(i + 1) / N * 2.0 - 1.0
			var v0 := float(j) / N * 2.0 - 1.0
			var v1 := float(j + 1) / N * 2.0 - 1.0
			var c := shade.darkened(0.12)
			_t3(st, P.call(u0, v0, -1.0), P.call(u1, v0, -1.0), P.call(u1, v1, -1.0), c, c, c, Vector3.UP)
			_t3(st, P.call(u0, v0, -1.0), P.call(u1, v1, -1.0), P.call(u0, v1, -1.0), c, c, c, Vector3.UP)
	var c2 := shade.darkened(0.3)
	for side: Array in [[Vector2(-1, -1), Vector2(1, -1), Vector3.FORWARD], [Vector2(1, -1), Vector2(1, 1), Vector3.RIGHT], [Vector2(1, 1), Vector2(-1, 1), Vector3.BACK], [Vector2(-1, 1), Vector2(-1, -1), Vector3.LEFT]]:
		var s0: Vector2 = side[0]
		var s1: Vector2 = side[1]
		_t3(st, P.call(s0.x, s0.y, -1.0), P.call(s1.x, s1.y, -1.0), P.call(s1.x, s1.y, 0.004), c2, c2, c2, b * (side[2] as Vector3))
		_t3(st, P.call(s0.x, s0.y, -1.0), P.call(s1.x, s1.y, 0.004), P.call(s0.x, s0.y, 0.004), c2, c2, c2, b * (side[2] as Vector3))
	var hl: float = {"starfruit": 0.07, "pepper": 0.075, "pearl": 0.07, "eyes": 0.075}.get(kind, r)
	var sp := minf(0.86, 1.0 - (hl + 0.012) / (minf(inner.x, inner.y) * 0.5))
	var n: int = spec[1]
	var nx := n if inner.x >= inner.y else maxi(2, int(round(n * inner.x / inner.y)))
	var nz := n if inner.y >= inner.x else maxi(2, int(round(n * inner.y / inner.x)))
	var spots := []
	for i in nx:
		for j in nz:
			spots.append(Vector3((((i + 0.5) / nx * 2.0 - 1.0) + rng.randf_range(-0.05, 0.05)) * sp, (((j + 0.5) / nz * 2.0 - 1.0) + rng.randf_range(-0.05, 0.05)) * sp, 0.0))
	for i in int(spec[2]):
		spots.append(Vector3(rng.randf_range(-0.5, 0.5) * sp, rng.randf_range(-0.5, 0.5) * sp, 1.0))
	for s: Vector3 in spots:
		var lift := r * (0.5 if s.z < 0.5 else 1.2)
		var at: Vector3 = fm + b * Vector3(s.x * inner.x * 0.5, float(mound.call(s.x, s.y)) + lift, s.y * inner.y * 0.5)
		var inw := b * Vector3(-s.x + rng.randf_range(-0.3, 0.3), -0.3, -s.y + rng.randf_range(-0.3, 0.3))
		_item(k, kind, at, r, rng, b, inw.normalized())
	if kind == "starfruit":
		for i in 4:
			var sc := fm + b * Vector3(rng.randf_range(-0.5, 0.5) * sp * inner.x * 0.5, base + r * 2.5 + i * 0.004, rng.randf_range(-0.5, 0.5) * sp * inner.y * 0.5)
			_star_slice(k, sc, r * 1.05, Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.35, 0.35)))
	return fm + Vector3.UP * (base + r * 2.0)


# A slice of star fruit: a flat five-pointed star, pale in the middle, a darker rim, seeds round the heart.
static func _star_slice(k, c: Vector3, R: float, b: Basis) -> void:
	var st: SurfaceTool = k.st("own_glow")
	k.grp(st)
	var th := 0.012
	var top := []
	var bot := []
	for i in 10:
		var a := PI * i / 5.0
		var p := b * (Vector3(cos(a), 0, sin(a)) * R * (1.0 if i % 2 == 0 else 0.42))
		top.append(c + p + b.y * th * 0.5)
		bot.append(c + p - b.y * th * 0.5)
	var rim := Color(0.95, 0.75, 0.2)
	var flesh := Color(1.0, 0.95, 0.62)
	var heart := Color(1.0, 0.98, 0.85)
	for i in 10:
		var i1 := (i + 1) % 10
		_t3(st, c + b.y * th * 0.5, top[i], top[i1], heart, rim if i % 2 == 0 else flesh, rim if i1 % 2 == 0 else flesh, b.y)
		_t3(st, c - b.y * th * 0.5, bot[i], bot[i1], heart, rim, rim, -b.y)
		var o: Vector3 = ((top[i] as Vector3) + (top[i1] as Vector3)) * 0.5 - c
		_t3(st, top[i], bot[i], bot[i1], rim, rim, rim, o)
		_t3(st, top[i], bot[i1], top[i1], rim, rim, rim, o)


static func _item(k, kind: String, at: Vector3, r: float, rng: RandomNumberGenerator, b: Basis, inw: Vector3) -> void:
	match kind:
		"gold_apple": _gold_apple(k, at, r, rng)
		"pomegranate": _pomegranate(k, at, r, rng, rng.randf() < 0.3)
		"starfruit": _starfruit(k, at, r, rng)
		"pearl": _bunch(k, at + Vector3.UP * 0.04, (inw + Vector3.UP * 0.25).normalized(), 0.03, rng, false, true)
		"manna": _manna(k, at, r, rng)
		"cloudbread": _cloudbread(k, at, r, rng)
		"rotten_apple": _rotten_apple(k, at, r, rng)
		"eyes": _bunch(k, at + Vector3.UP * 0.045, (inw + Vector3.UP * 0.25).normalized(), 0.033, rng, true, true)
		"loose_eyes": _eye(k, at, r * 0.85, (Vector3(rng.randf_range(-0.6, 0.6), 1.0, rng.randf_range(-0.2, 1.0))).normalized(), rng)
		"pepper": _pepper(k, at, r, rng, (b * Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 0.2), rng.randf_range(-1, 1))).normalized())
		"gourd": _gourd(k, at, r * rng.randf_range(0.85, 1.05), rng, (Vector3(rng.randf_range(-0.5, 0.5), 0, 1)).normalized())
		"charred": _charred(k, at, r, rng)
		"plum": _plum(k, at, r, rng)


# ---------------------------------------------------------------- heaven's produce

static func _gold_apple(k, at: Vector3, r: float, rng: RandomNumberGenerator, b := Basis(), posed := true) -> void:
	if posed:
		b = _pose(rng, 0.5)
	var h := r * 1.75
	var xf := Transform3D(b, at - b.y * h * 0.45)
	var base := Color(0.95, 0.7, 0.2).darkened(rng.randf_range(0.0, 0.12))
	var a0 := rng.randf() * TAU
	_rev(k, k.st("own_glow"), xf, APPLE, r, h, 6, func(t: float, a: float) -> Color:
		var s := maxf(cos(a - a0), 0.0)
		var c := base.lerp(Color(1.0, 0.94, 0.62), 0.6 * s * s * sin(t * PI))
		if t > 0.75 or t < 0.1:
			c = c.lerp(Color(0.62, 0.42, 0.1), 0.4)
		return c)
	if rng.randf() < 0.7:
		var top := xf * Vector3(0, h * 0.86, 0)
		var sd := (b.y + b.x * rng.randf_range(-0.4, 0.4)).normalized()
		_bar(k, k.st("paint"), top, top + sd * r * 0.5, r * 0.07, Color(0.4, 0.28, 0.12), 4)
		if rng.randf() < 0.5:
			_leaf(k, k.st("paint"), top + sd * r * 0.3, (sd + b.x).normalized(), b.z, r * 1.1, r * 0.5, Color(0.36, 0.58, 0.22))


static func _pomegranate(k, at: Vector3, r: float, rng: RandomNumberGenerator, split: bool) -> void:
	var skin := Color(0.68, 0.1, 0.12).darkened(rng.randf_range(0.0, 0.15))
	var a0 := rng.randf() * TAU
	var colf := func(t: float, a: float) -> Color:
		var c := skin.lerp(Color(0.92, 0.48, 0.32), 0.45 * maxf(cos(a - a0), 0.0) * sin(t * PI))
		if t > 0.7:
			c = c.lerp(Color(0.45, 0.13, 0.08), 0.6)
		return c
	if not split:
		var b := _pose(rng, 0.6)
		var h := r * 1.7
		_rev(k, k.st("own_fruit"), Transform3D(b, at - b.y * h * 0.42), [[0.0, 0.0], [0.62, 0.05], [0.98, 0.36], [0.97, 0.6], [0.7, 0.84], [0.3, 0.93], [0.36, 1.05], [0.0, 0.97]], r, h, 6, colf)
		return
	# a half lying cut face up: the gold seeds on the face
	var b := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.15, 0.15))
	var h := r * 1.15
	var xf := Transform3D(b, at - b.y * h * 0.4)
	var n := 6
	_rev(k, k.st("own_fruit"), xf, [[0.0, 0.0], [0.62, 0.08], [0.97, 0.45], [1.0, 0.7]], r, h, n, colf)
	var st: SurfaceTool = k.st("own_glow")
	k.grp(st)
	var rim := []
	var mid := []
	for j in n + 1:
		var a := TAU * j / n
		rim.append(xf * Vector3(cos(a) * r, h * 0.7, sin(a) * r))
		var am := a + PI / n
		mid.append(xf * Vector3(cos(am) * r * 0.55, h * 0.74, sin(am) * r * 0.55))
	var ctr := xf * Vector3(0, h * 0.76, 0)
	var pith := Color(0.97, 0.88, 0.68)
	for j in n:
		var sc := Color(1.0, 0.8, 0.3) if j % 2 == 0 else Color(0.75, 0.06, 0.14)
		_t3(st, rim[j], rim[j + 1], mid[j], pith, pith, sc, b.y)
		var sn := Color(1.0, 0.8, 0.3) if (j + 1) % 2 == 0 else Color(0.75, 0.06, 0.14)
		_t3(st, mid[j], rim[j + 1], mid[(j + 1) % n], sc, pith, sn, b.y)
		_t3(st, mid[j], mid[(j + 1) % n], ctr, sc, sn, Color(1.0, 0.85, 0.4), b.y)


# A star fruit: a five-ridged star section swept along its length, tapering to both ends.
static func _starfruit(k, at: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.15, 0.15), rng.randf_range(-1, 1)).normalized()
	var u := d.cross(Vector3.UP).normalized()
	var w := u.cross(d).normalized()
	var spin := rng.randf() * TAU
	var L := r * 2.7
	var st: SurfaceTool = k.st("own_glow")
	k.grp(st)
	var ridge := Color(1.0, 0.93, 0.55).darkened(rng.randf_range(0.0, 0.1))
	var groove := Color(0.82, 0.66, 0.18)
	var stations := [[0.12, 0.62], [0.5, 1.0], [0.88, 0.62]]
	var rings := []
	for s: Array in stations:
		var ring := []
		for i in 10:
			var a := spin + PI * i / 5.0
			var rr := r * (1.0 if i % 2 == 0 else 0.4) * float(s[1])
			ring.append(at + d * (float(s[0]) - 0.5) * L + (u * cos(a) + w * sin(a)) * rr)
		rings.append(ring)
	var col := func(i: int) -> Color: return ridge if i % 2 == 0 else groove
	for q in 2:
		var A: Array = rings[q]
		var B: Array = rings[q + 1]
		for i in 10:
			var i1 := (i + 1) % 10
			var o: Vector3 = ((A[i] as Vector3) + (B[i1] as Vector3)) * 0.5 - (at + d * (float(stations[q][0]) + float(stations[q + 1][0]) - 1.0) * 0.5 * L)
			_t3(st, A[i], B[i], B[i1], col.call(i), col.call(i), col.call(i1), o)
			_t3(st, A[i], B[i1], A[i1], col.call(i), col.call(i1), col.call(i1), o)
	for e: Array in [[0, at - d * L * 0.5, -1.0], [2, at + d * L * 0.5, 1.0]]:
		var R: Array = rings[e[0]]
		var tip: Vector3 = e[1]
		for i in 10:
			var i1 := (i + 1) % 10
			_t3(st, R[i], R[i1], tip, col.call(i), col.call(i1), Color(0.7, 0.55, 0.15), d * float(e[2]) + ((R[i] as Vector3) - tip).normalized() * 0.3)


# A bunch hanging from `top` along `axis`: rows of 4, 3, 2, 1 pearls (heaven) or eyeballs (hell), on a stem.
static func _bunch(k, top: Vector3, axis: Vector3, pr: float, rng: RandomNumberGenerator, eyes: bool, small := false) -> void:
	var u := axis.cross(Vector3.UP if absf(axis.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := axis.cross(u).normalized()
	var rows := [[4, 0.18, 1.45], [3, 0.42, 1.2], [2, 0.66, 0.95], [1, 0.86, 0.0]]
	var L := pr * 6.0
	if small:   # (a short bunch of big ones, to lie in a bin)
		rows = [[3, 0.2, 1.2], [2, 0.55, 0.95], [1, 0.85, 0.0]]
		L = pr * 4.2
	var stem := Color(0.55, 0.5, 0.25) if not eyes else Color(0.42, 0.08, 0.07)
	_tube(k, k.st("paint"), [top - axis * pr * 1.2, top, top + axis * L * 0.7], pr * 0.16, stem, 4)
	for row: Array in rows:
		var cnt: int = row[0]
		var off := rng.randf() * TAU
		for i in cnt:
			var a := off + TAU * i / cnt
			var c: Vector3 = top + axis * L * float(row[1]) + (u * cos(a) + w * sin(a)) * pr * float(row[2])
			var rr := pr * rng.randf_range(0.9, 1.08)
			if eyes:
				var look := ((c - (top + axis * L * float(row[1]))) + Vector3(rng.randf_range(-0.5, 0.5), 0.6, rng.randf_range(-0.2, 0.8)) * pr).normalized()
				if cnt == 1:
					look = (axis + Vector3(0, 0, 0.5)).normalized()
				_eye(k, c, rr, look, rng)
			else:
				var tint := Color(0.98, 0.88, 0.92) if rng.randf() < 0.5 else Color(0.86, 0.92, 1.0)
				var base := Color(0.96, 0.95, 0.91).darkened(rng.randf_range(0.0, 0.06))
				_rev(k, k.st("own_pearl"), Transform3D(_axis(axis), c - axis.normalized() * rr), PEARL, rr, rr * 2.0, 6, func(t: float, aa: float) -> Color:
					return base.lerp(tint, 0.5 * (0.5 + 0.5 * sin(aa * 2.0 + t * 3.0))))


static func _manna(k, at: Vector3, r: float, rng: RandomNumberGenerator, b := Basis(), posed := true) -> void:
	if posed:
		b = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.25, 0.25))
	var h := r * 0.95
	var xf := Transform3D(b, at - b.y * h * 0.45)
	var crust := Color(0.95, 0.85, 0.63).darkened(rng.randf_range(0.0, 0.08))
	var tw := rng.randf() * 0.4
	_rev(k, k.st("own_fruit"), xf, LOAF, r, h, 8, func(t: float, a: float) -> Color:
		if t < 0.2:
			return Color(0.8, 0.62, 0.38)
		var c := crust.lerp(Color(0.99, 0.98, 0.94), smoothstep(0.45, 0.85, t))
		if t >= 0.5 and t < 0.99 and absf(sin((a + tw) * 2.0)) < 0.25:
			c = Color(0.86, 0.68, 0.4)
		return c)


static func _cloudbread(k, at: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	var yaw := rng.randf() * TAU
	var d := Vector3(cos(yaw), 0, sin(yaw))
	for e: Array in [[-0.5, 0.58], [0.05, 0.66], [0.55, 0.52]]:
		var rr: float = r * float(e[1])
		var c: Vector3 = at + d * r * float(e[0]) + Vector3.UP * (rr * 0.1 - r * 0.15)
		var b := Basis().scaled(Vector3(1.0, 0.82, 1.0))
		_rev(k, k.st("own_fruit"), Transform3D(b, c - Vector3.UP * rr * 0.82), BALL, rr, rr * 2.0, 6, func(t: float, a: float) -> Color:
			return Color(0.95, 0.86, 0.62) if t < 0.2 else Color(1.0, 0.995, 0.975).darkened(0.03 * sin(a * 3.0) ** 2))


# A slab of honeycomb: hexagonal cells on its face (wax rims, honey deep in the middle), a plain back and edges.
# T: x across, y up the slab, z out of its face; size w x hg, th thick.
static func _comb(k, T: Transform3D, w: float, hg: float, th: float) -> void:
	var st: SurfaceTool = k.st("own_honey")
	k.grp(st)
	var wax := Color(1.0, 0.84, 0.42)
	var deep := Color(0.62, 0.3, 0.04)
	var amber := Color(0.88, 0.56, 0.14)
	# the slab: a box, its face 2 mm behind the cells' rims
	var hx := w * 0.5
	var hy := hg * 0.5
	var hz := th * 0.5
	var cn := []
	for e: Vector3 in [Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1), Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(-1, 1, 1)]:
		cn.append(T * Vector3(e.x * hx, e.y * hy, e.z * hz - (0.006 if e.z > 0.0 else 0.0)))
	for f: Array in [[0, 1, 2, 3, Vector3.FORWARD], [4, 7, 6, 5, Vector3.BACK], [0, 4, 5, 1, Vector3.DOWN], [3, 2, 6, 7, Vector3.UP], [0, 3, 7, 4, Vector3.LEFT], [1, 5, 6, 2, Vector3.RIGHT]]:
		var o: Vector3 = T.basis * (f[4] as Vector3)
		_t3(st, cn[f[0]], cn[f[1]], cn[f[2]], amber, amber, amber, o)
		_t3(st, cn[f[0]], cn[f[2]], cn[f[3]], amber, amber, amber, o)
	var cr := 0.026
	var dx := cr * 1.5
	var dy := cr * sqrt(3.0)
	var i := 0
	var x := -hx + cr
	while x <= hx - cr + 0.0001:
		var y := -hy + dy * 0.5 + (dy * 0.5 if i % 2 == 1 else 0.0)
		while y <= hy - dy * 0.5 + 0.0001:
			var c := T * Vector3(x, y, hz)
			for j in 6:
				var a0 := PI / 3.0 * j
				var a1 := PI / 3.0 * (j + 1)
				var p0 := T * Vector3(x + cos(a0) * cr * 0.96, y + sin(a0) * cr * 0.96, hz)
				var p1 := T * Vector3(x + cos(a1) * cr * 0.96, y + sin(a1) * cr * 0.96, hz)
				_t3(st, c - T.basis.z * 0.004, p0, p1, deep, wax, wax, T.basis.z)
			y += dy
		x += dx
		i += 1


static func _comb_bin(k, fm: Vector3, b: Basis, inner: Vector2, hgt: float, rng: RandomNumberGenerator) -> void:
	# a bed of loose comb in the bottom, four slabs stood in it on edge, leaning a little
	var st: SurfaceTool = k.st("own_honey")
	k.grp(st)
	var y := hgt * 0.75
	var c := Color(0.8, 0.5, 0.12)
	var p := func(u: float, v: float) -> Vector3: return fm + b * Vector3(u * inner.x * 0.5, y, v * inner.y * 0.5)
	_t3(st, p.call(-1, -1), p.call(1, -1), p.call(1, 1), c, c, c, Vector3.UP)
	_t3(st, p.call(-1, -1), p.call(1, 1), p.call(-1, 1), c, c, c, Vector3.UP)
	for i in 4:
		var x := (i - 1.5) * 0.19
		var lean := rng.randf_range(-0.18, 0.18)
		var sb := b * Basis(Vector3.UP, PI * 0.5 + rng.randf_range(-0.08, 0.08)) * Basis(Vector3.RIGHT, lean)
		_comb(k, Transform3D(sb, fm + b * Vector3(x, y + 0.1, rng.randf_range(-0.05, 0.05))), 0.42, 0.2, 0.035)


# ---------------------------------------------------------------- hell's produce

static func _rotten_apple(k, at: Vector3, r: float, rng: RandomNumberGenerator, squash := 1.0) -> void:
	var b := _pose(rng, 1.3)
	var h := r * 1.55 * squash
	var xf := Transform3D(b, at - b.y * h * 0.45)
	var base := Color(0.22, 0.09, 0.04).lerp(Color(0.3, 0.2, 0.05), rng.randf()).darkened(rng.randf_range(0.1, 0.4))
	var ph := rng.randf() * TAU
	var sd := rng.randf() * 100.0
	var mould := rng.randf()
	var colf := func(t: float, a: float) -> Color:
		var nz := _hn(a * 3.0, t * 5.0, sd)
		var c := base.darkened(0.3 * nz)
		if t > 0.3 and nz > 0.9 - mould * 0.12:
			c = Color(0.62, 0.66, 0.5).lerp(Color(0.4, 0.48, 0.22), _hn(a, t, sd + 1.0))   # (grey-green fur)
		return c
	var shp := func(t: float, a: float) -> float:
		return 1.0 - 0.16 * absf(sin(a * 2.0 + ph)) * sin(t * PI) - 0.06 * _hn(a, t, sd)
	_rev(k, k.st("own_fruit"), xf, APPLE, r, h, 6, colf, shp)
	if mould > 0.8:
		# a tuft of fuzz on the worst
		k.blob(k.st("paint"), F(xf * Vector3(r * 0.4, h * 0.7, 0)), Vector3(r * 0.4, r * 0.22, r * 0.35), Color(0.6, 0.64, 0.5), 3, 6, 0.35)


static func _eye(k, c: Vector3, r: float, look: Vector3, rng: RandomNumberGenerator) -> void:
	var iris: Color = [Color(0.85, 0.62, 0.05), Color(0.72, 0.1, 0.04), Color(0.45, 0.75, 0.15)][rng.randi() % 3]
	var vein := rng.randf() * TAU
	_rev(k, k.st("own_eye"), Transform3D(_axis(look), c - look.normalized() * r), EYE, r, r * 2.0, 6, func(t: float, a: float) -> Color:
		if t > 0.99:
			return Color(0.02, 0.015, 0.015)
		if t > 0.7:
			return iris
		var wht := Color(0.94, 0.91, 0.82)
		if t > 0.4 and absf(sin(a * 1.5 + vein)) > 0.85:
			wht = Color(0.85, 0.42, 0.38)   # (bloodshot)
		return wht)


# An ember pepper: a tapered, bent pod, dark at the stalk and glowing to its tip.
static func _pepper(k, at: Vector3, r: float, rng: RandomNumberGenerator, d: Vector3) -> void:
	var L := r * 4.6
	var bend := d.cross(Vector3.UP).normalized()
	if bend.length() < 0.1:
		bend = Vector3.RIGHT
	var curl := rng.randf_range(0.2, 0.5) * (1.0 if rng.randf() < 0.5 else -1.0)
	var path := []
	var rad := [0.85, 1.0, 0.85, 0.55, 0.22]
	for i in 5:
		var t := i / 4.0
		path.append(at + d * (t - 0.5) * L + bend * curl * L * t * t * 0.5)
	var st: SurfaceTool = k.st("own_ember")
	k.grp(st)
	var n := 5
	var rings := []
	for i in 5:
		var p: Vector3 = path[i]
		var tg: Vector3 = ((path[mini(i + 1, 4)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var uu := tg.cross(Vector3.UP if absf(tg.y) < 0.9 else Vector3.RIGHT).normalized()
		var ww := tg.cross(uu)
		var ring := []
		for j in n:
			var a := TAU * j / n
			ring.append(p + (uu * cos(a) + ww * sin(a)) * r * float(rad[i]))
		rings.append(ring)
	var col := func(i: int) -> Color: return Color(0.45, 0.04, 0.02).lerp(Color(1.0, 0.5, 0.08), pow(i / 4.0, 1.5))
	for i in 4:
		var A: Array = rings[i]
		var B: Array = rings[i + 1]
		for j in n:
			var j1 := (j + 1) % n
			var o: Vector3 = ((A[j] as Vector3) + (B[j1] as Vector3)) * 0.5 - ((path[i] as Vector3) + (path[i + 1] as Vector3)) * 0.5
			_t3(st, A[j], B[j], B[j1], col.call(i), col.call(i + 1), col.call(i + 1), o)
			_t3(st, A[j], B[j1], A[j1], col.call(i), col.call(i + 1), col.call(i), o)
	var tip: Vector3 = (path[4] as Vector3) + ((path[4] as Vector3) - (path[3] as Vector3)).normalized() * r * 0.6
	var R4: Array = rings[4]
	var R0: Array = rings[0]
	for j in n:
		var j1 := (j + 1) % n
		_t3(st, R4[j], R4[j1], tip, col.call(4), col.call(4), Color(1.0, 0.65, 0.15), tip - (path[4] as Vector3))
		_t3(st, R0[j], R0[j1], path[0], col.call(0), col.call(0), Color(0.3, 0.03, 0.02), (path[0] as Vector3) - (path[1] as Vector3))
	# the stalk
	var s0: Vector3 = path[0]
	_bar(k, k.st("paint"), s0 + d * r * 0.1, s0 - d * r * 0.9 + Vector3.UP * r * 0.3, r * 0.16, Color(0.14, 0.16, 0.06), 4)


# A gourd gone soft, a face cut in it that glows (face: the way it looks, level).
static func _gourd(k, at: Vector3, r: float, rng: RandomNumberGenerator, face: Vector3) -> void:
	var h := r * 1.15
	var yaw := rng.randf() * TAU
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, rng.randf_range(-0.12, 0.12))
	var xf := Transform3D(b, at - b.y * h * 0.5)
	var skin: Color = [Color(0.62, 0.34, 0.08), Color(0.42, 0.4, 0.24), Color(0.5, 0.42, 0.3)][rng.randi() % 3]
	var sd := rng.randf() * 50.0
	var colf := func(t: float, a: float) -> Color:
		var c: Color = skin.darkened(0.18 if int(round(a * 16.0 / TAU)) % 2 == 1 else 0.0)
		var nz := _hn(a * 2.0, t * 3.0, sd)
		if nz > 0.75:
			c = c.lerp(Color(0.1, 0.08, 0.05), 0.7)   # (rot)
		elif nz < 0.15:
			c = c.lerp(Color(0.55, 0.6, 0.45), 0.5)
		return c
	var shp := func(t: float, a: float) -> float:
		return 1.0 + 0.06 * cos(a * 8.0) * sin(t * PI)
	var prof := [[0.0, 0.0], [0.75, 0.07], [1.0, 0.4], [0.85, 0.76], [0.4, 0.93], [0.0, 0.97]]
	_rev(k, k.st("own_fruit"), xf, prof, r, h, 16, colf, shp)
	# the face, on the surface toward `face` (ribs stand up to 6 %: the face 9 % out of the profile)
	var st: SurfaceTool = k.st("own_face")
	k.grp(st)
	var fl := b.inverse() * face
	var fa := atan2(fl.z, fl.x)
	var S := func(da: float, y: float) -> Vector3:
		var pr := 0.0
		for i in prof.size() - 1:
			var y0: float = prof[i][1]
			var y1: float = prof[i + 1][1]
			if y >= y0 and y <= y1:
				pr = lerpf(float(prof[i][0]), float(prof[i + 1][0]), (y - y0) / maxf(y1 - y0, 0.0001))
		var rr := r * pr * 1.09 + 0.003
		return xf * Vector3(cos(fa + da) * rr, y * h, sin(fa + da) * rr)
	var fo := xf.basis * Vector3(cos(fa), 0, sin(fa))
	var g := Color.WHITE
	for sg: float in [-1.0, 1.0]:
		_t3(st, S.call(sg * 0.22, 0.56), S.call(sg * 0.5, 0.56), S.call(sg * 0.36, 0.74), g, g, g, fo)
	var mouth := [[-0.55, 0.36], [-0.38, 0.3], [-0.28, 0.36], [-0.12, 0.28], [0.0, 0.35], [0.12, 0.28], [0.28, 0.36], [0.38, 0.3], [0.55, 0.36]]
	for i in mouth.size() - 1:
		var a: Array = mouth[i]
		var bq: Array = mouth[i + 1]
		var low := 0.2 + 0.04 * absf(float(a[0]))
		_t3(st, S.call(a[0], a[1]), S.call(bq[0], bq[1]), S.call((float(a[0]) + float(bq[0])) * 0.5, low), g, g, g, fo)
	# the stalk, curled
	var top := xf * Vector3(0, h * 0.95, 0)
	var sx := b.x
	_tube(k, k.st("paint"), [top - b.y * 0.01, top + b.y * r * 0.35, top + b.y * r * 0.5 + sx * r * 0.2, top + b.y * r * 0.4 + sx * r * 0.38], r * 0.08, Color(0.18, 0.14, 0.08), 5)


static func _charred(k, at: Vector3, r: float, rng: RandomNumberGenerator, b := Basis(), posed := true) -> void:
	if posed:
		b = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.3, 0.3))
	b = b * Basis().scaled(Vector3(1.45, 1.0, 0.95))
	var h := r * 0.9
	var xf := Transform3D(b, at - b.y * h * 0.45)
	var sd := rng.randf() * 50.0
	var colf := func(t: float, a: float) -> Color:
		if t < 0.2:
			return Color(0.26, 0.13, 0.05)
		var c := Color(0.07, 0.055, 0.045).lerp(Color(0.2, 0.1, 0.04), 1.0 - t)
		var nz := _hn(a * 2.0, t * 4.0, sd)
		if nz > 0.9 and t > 0.5:
			c = Color(0.3, 0.29, 0.28)   # (ash)
		if t >= 0.6 and t < 0.99 and absf(sin(a)) < 0.2:
			c = Color(0.32, 0.14, 0.05)   # (the split crust)
		return c
	var shp := func(t: float, a: float) -> float:
		return 1.0 - 0.08 * _hn(a * 3.0, t, sd)
	_rev(k, k.st("own_fruit"), xf, LOAF, r, h, 8, colf, shp)


static func _plum(k, at: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	var b := _pose(rng, 1.0)
	var h := r * 1.7
	var xf := Transform3D(b, at - b.y * h * 0.45)
	var sd := rng.randf() * 50.0
	var furry := rng.randf()
	var colf := func(t: float, a: float) -> Color:
		var c := Color(0.17, 0.06, 0.13).lerp(Color(0.3, 0.24, 0.3), _hn(a, t, sd) * 0.5)
		if t > 0.3 and _hn(a * 2.0, t * 2.0, sd + 3.0) > 0.88 - furry * 0.15:
			c = Color(0.68, 0.7, 0.62)
		return c
	var shp := func(t: float, a: float) -> float:
		return 1.0 - 0.14 * absf(sin(a * 3.0 + t * 7.0 + sd))
	_rev(k, k.st("own_fruit"), xf, [[0.0, 0.0], [0.6, 0.04], [0.95, 0.35], [0.9, 0.7], [0.5, 0.95], [0.0, 1.0]], r, h, 6, colf, shp)


# Flies: dark specks in a loose cloud round c.
static func _flies(k, c: Vector3, rad: Vector3, n: int, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_fly")
	var col := Color(0.03, 0.03, 0.035)
	for i in n:
		var p := c + Vector3(rng.randf_range(-1, 1) * rad.x, rng.randf_range(-1, 1) * rad.y, rng.randf_range(-1, 1) * rad.z) * pow(rng.randf(), 0.5)
		var s := rng.randf_range(0.007, 0.011)
		var B := _pose(rng, PI)
		var v := [B * Vector3(s, 0, 0), B * Vector3(-s * 0.6, 0, s * 0.8), B * Vector3(-s * 0.6, 0, -s * 0.8), B * Vector3(0, s * 1.2, 0)]
		for f: Array in [[0, 1, 2], [0, 1, 3], [1, 2, 3], [2, 0, 3]]:
			var a: Vector3 = v[f[0]]
			var bb: Vector3 = v[f[1]]
			var cc: Vector3 = v[f[2]]
			k.tri(st, F(p + a), F(p + bb), F(p + cc), col, (a + bb + cc) / 3.0)


static func _maggots(k, c: Vector3, spread: float, n: int, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	for i in n:
		var p := c + Vector3(rng.randf_range(-spread, spread), rng.randf_range(0.0, 0.03), rng.randf_range(-spread, spread))
		var a := rng.randf() * TAU
		var d := Vector3(cos(a), 0.15, sin(a))
		var s := Vector3(-d.z, 0, d.x) * 0.006
		_tube(k, st, [p - d * 0.012, p + s, p + d * 0.012], 0.0045, Color(0.93, 0.89, 0.76), 4)


# ================================================================ shared dressing

# A bird (dove or crow) standing at feet, facing `face` (level); peck: its head down to the ground.
static func _bird(k, feet: Vector3, face: Vector3, sc: float, col: Color, beak: Color, crow: bool, peck := false) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var st: SurfaceTool = k.st("paint")
	var f := Vector3(face.x, 0, face.z).normalized()
	var s := Vector3.UP.cross(f).normalized()
	var tilt := -0.35 if peck else 0.25
	var bf := (f * cos(tilt) + Vector3.UP * sin(tilt)).normalized()
	var bu := bf.cross(s).normalized()
	if bu.y < 0.0:
		bu = -bu
	var c := feet + Vector3.UP * 0.085 * sc
	CH._ell(k, st, F(c), Basis(bf, bu, s), Vector3(0.11, 0.068, 0.064) * sc, col, 4, 8)
	var head := c + f * 0.1 * sc + Vector3.UP * (0.07 if not peck else -0.035) * sc
	k.blob(st, F(head), Vector3.ONE * (0.05 if crow else 0.045) * sc, col, 4, 7)
	var bd := (f + Vector3.DOWN * (0.15 if not peck else 0.9)).normalized()
	_lathe(k, st, [[0.0, -0.004, beak], [0.016 * sc, 0.0], [0.0, (0.08 if crow else 0.045) * sc]], 6, head + bd * 0.036 * sc, _axis(bd))
	for sg: float in [-1.0, 1.0]:
		k.blob(st, F(head + f * 0.022 * sc + s * sg * 0.039 * sc + Vector3.UP * 0.012 * sc), Vector3.ONE * 0.008 * sc, Color(0.02, 0.02, 0.02) if not crow else Color(0.5, 0.42, 0.2), 2, 4)
	var td := (-f * cos(0.3) - Vector3.UP * sin(0.3)).normalized()
	if peck:
		td = (-f * cos(0.3) + Vector3.UP * sin(0.5)).normalized()
	CH._ell(k, st, F(c + td * 0.14 * sc), Basis(td, td.cross(s).normalized(), s), Vector3(0.1, 0.012, 0.042) * sc, col.darkened(0.08), 2, 6)
	for sg: float in [-1.0, 1.0]:
		var wd := (bf * cos(0.2) - Vector3.UP * sin(0.2)).normalized()
		var ws := s * sg
		CH._ell(k, st, F(c + ws * 0.046 * sc + Vector3.UP * 0.01 * sc - bf * 0.03 * sc), Basis(wd, wd.cross(ws).normalized(), ws), Vector3(0.11, 0.045, 0.016) * sc, col.darkened(0.1), 3, 6)
		_bar(k, st, c - Vector3.UP * 0.05 * sc + s * sg * 0.022 * sc, feet + s * sg * 0.022 * sc + Vector3.UP * 0.004, 0.006 * sc, Color(0.75, 0.4, 0.42) if not crow else Color(0.08, 0.07, 0.06), 4)


# A lantern hanging from top, swung by tilt about z (Kit), in brass or iron; hell's has a pane out.
static func _lantern(k, top: Vector3, tilt: float, hv: bool) -> void:
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var col := GOLD if hv else Color(0.28, 0.14, 0.08)
	var B := Basis(Vector3.BACK, tilt)
	var P := func(v: Vector3) -> Vector3: return F(top + B * v)
	k.torus(ms, P.call(Vector3(0, -0.02, 0)), B * Vector3.BACK, 0.017, 0.005, col, 8, 4)
	k.lathe(ms, [[0.0, -0.12, col], [0.1, -0.12], [0.1, -0.11, null, true], [0.0, -0.035]], 4, F(top), Callable(), B * Basis(Vector3.UP, PI / 4.0))
	for cx: float in [-0.06, 0.06]:
		for cz: float in [-0.06, 0.06]:
			k.bar(ms, P.call(Vector3(cx, -0.3, cz)), P.call(Vector3(cx, -0.12, cz)), 0.007, col, 5)
	k.cbox(ms, P.call(Vector3(0, -0.312, 0)), Vector3(0.15, 0.024, 0.15), 0.005, col, B)
	var gl: SurfaceTool = k.st("own_lamp_holy" if hv else "own_lamp_hell")
	var faces := [[Vector3(0, 0, 1), Vector3(1, 0, 0)], [Vector3(1, 0, 0), Vector3(0, 0, -1)], [Vector3(0, 0, -1), Vector3(-1, 0, 0)], [Vector3(-1, 0, 0), Vector3(0, 0, 1)]]
	for i in 4:
		if not hv and i == 1:
			continue
		var n: Vector3 = faces[i][0]
		var u: Vector3 = faces[i][1]
		var a: Vector3 = n * 0.054 - u * 0.054
		var b: Vector3 = n * 0.054 + u * 0.054
		k.quad(gl, P.call(a + Vector3.UP * -0.298), P.call(b + Vector3.UP * -0.298), P.call(b + Vector3.UP * -0.124), P.call(a + Vector3.UP * -0.124), Color.WHITE, B * n)
		if not hv:
			k.quad(gl, P.call(a * 0.97 + Vector3.UP * -0.298), P.call(b * 0.97 + Vector3.UP * -0.298), P.call(b * 0.97 + Vector3.UP * -0.124), P.call(a * 0.97 + Vector3.UP * -0.124), Color.WHITE, -(B * n))


# The bracket off the left awning pole that the lantern hangs from (hell: bent down, the lantern askew).
static func _pole_lantern(k, hv: bool) -> void:
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var col := GOLD if hv else Color(0.26, 0.13, 0.07)
	var px := -POLE_X - 0.05
	var end := Vector3(-3.2, 2.47 if hv else 2.36, POLE_Z)
	_bar(k, ms, Vector3(px + 0.004, 2.47, POLE_Z), end, 0.011, col)
	_bar(k, ms, Vector3(px + 0.004, 2.27, POLE_Z), Vector3(-3.05, 2.46 if hv else 2.4, POLE_Z), 0.008, col)
	# the band round the pole
	k.torus(ms, F(Vector3(-POLE_X, 2.47, POLE_Z)), Vector3.UP, 0.062, 0.008, col, 10, 4)
	k.torus(ms, F(Vector3(-POLE_X, 2.27, POLE_Z)), Vector3.UP, 0.062, 0.008, col, 10, 4)
	if hv:
		k.blob(ms, F(end + Vector3(-0.012, 0, 0)), Vector3.ONE * 0.018, col, 4, 6)
	_lantern(k, end + Vector3(0.0, -0.012, 0), 0.0 if hv else 0.28, hv)


# The sign on the terrace parapet over the shop (heaven: cream, gilt frame, a golden apple; hell: charred, hanging
# off its one nail, a worm-eaten apple core on it, a broken end).
static func _sign(k, hv: bool, look: int, rng: RandomNumberGenerator) -> void:
	var cx := 0.6
	var cy := 3.62
	var z := PAR_Z + 0.03
	if hv:
		_box(k, k.st("paint"), Vector3(cx, cy, z), Vector3(1.6, 0.3, 0.025), Color(0.55, 0.72, 0.9))
		var g: SurfaceTool = k.st("gilt")
		for e: Array in [[Vector3(cx, cy + 0.14, z + 0.02), Vector3(1.6, 0.022, 0.016)], [Vector3(cx, cy - 0.14, z + 0.02), Vector3(1.6, 0.022, 0.016)], [Vector3(cx - 0.789, cy, z + 0.02), Vector3(0.022, 0.258, 0.016)], [Vector3(cx + 0.789, cy, z + 0.02), Vector3(0.022, 0.258, 0.016)]]:
			_box(k, g, e[0], e[1], GOLD)
		_gold_apple(k, Vector3(cx, cy - 0.025, z + 0.05), 0.1, rng, Basis(), false)
		_bar(k, g, Vector3(cx, cy + 0.07, z + 0.06), Vector3(cx + 0.015, cy + 0.115, z + 0.06), 0.008, GOLD, 5)
		_leaf(k, g, Vector3(cx + 0.01, cy + 0.095, z + 0.06), Vector3(1, 0.45, 0), Vector3.BACK, 0.1, 0.05, GOLD)
		for sx: float in [-1.0, 1.0]:
			# a bunch of pearl grapes either side, hung from a gilt knot
			k.blob(g, F(Vector3(cx + sx * 0.5, cy + 0.1, z + 0.03)), Vector3(0.022, 0.016, 0.012), GOLD, 4, 8)
			_bunch(k, Vector3(cx + sx * 0.5, cy + 0.08, z + 0.045), Vector3.DOWN, 0.019, rng, false)
			_leaf(k, g, Vector3(cx + sx * 0.5, cy + 0.1, z + 0.035), Vector3(sx, 0.3, 0), Vector3.BACK, 0.09, 0.045, GOLD)
		return
	var piv := Vector3(cx - 0.58, cy + 0.1, z)
	var T := Transform3D(Basis(Vector3.BACK, -0.21), piv) * Transform3D(Basis(), Vector3(cx, cy, z) - piv)
	var col := Color(0.17, 0.11, 0.08) if look == 0 else Color(0.32, 0.28, 0.25)
	_slab(k, k.st("paint"), [Vector2(-0.65, -0.13), Vector2(0.36, -0.13), Vector2(0.43, -0.07), Vector2(0.37, -0.02), Vector2(0.48, 0.04), Vector2(0.41, 0.09), Vector2(0.45, 0.13), Vector2(-0.65, 0.13)], T, 0.025, col)
	# the nail it hangs from, and the empty hole the other went through
	var ir: SurfaceTool = k.st("iron")
	k.lathe(ir, [[0.0, -0.01, Color(0.3, 0.16, 0.08)], [0.012, -0.01], [0.012, 0.004], [0.0, 0.008]], 6, F(piv + Vector3(0, 0, 0.014)), Callable(), _axis(Vector3.BACK))
	_bar(k, ir, Vector3(cx + 0.58, cy + 0.11, PAR_Z + 0.006), Vector3(cx + 0.6, cy + 0.07, PAR_Z + 0.05), 0.005, Color(0.3, 0.16, 0.08), 4)
	# the apple core on it, a worm out of it
	var cc := T * Vector3(-0.12, 0.0, 0.035)
	var up := T.basis.y
	var cb := Basis(T.basis.x, up, T.basis.z)
	_rev(k, k.st("own_fruit"), Transform3D(cb, cc - up * 0.1), [[0.0, 0.0], [0.5, 0.05], [0.8, 0.2], [0.34, 0.4], [0.3, 0.6], [0.75, 0.82], [0.45, 0.96], [0.0, 1.0]], 0.095, 0.24, 7, func(t: float, a: float) -> Color:
		if t < 0.15 or t > 0.85:
			return Color(0.25, 0.08, 0.05)
		return Color(0.8, 0.62, 0.3).darkened(0.45 * absf(sin(a * 2.0))))
	_bar(k, k.st("paint"), cc + up * 0.13, cc + up * 0.18 + T.basis.x * 0.02, 0.007, Color(0.2, 0.14, 0.08), 4)
	_tube(k, k.st("paint"), [cc + T.basis.z * 0.02, cc + T.basis.z * 0.06 + T.basis.x * 0.04 + up * 0.03, cc + T.basis.z * 0.07 + T.basis.x * 0.09 + up * 0.0, cc + T.basis.z * 0.06 + T.basis.x * 0.12 - up * 0.03], 0.011, Color(0.92, 0.75, 0.68), 6)
	_flies(k, cc + T.basis.z * 0.1, Vector3(0.18, 0.12, 0.08), 9, rng)


# ================================================================ heaven

static func _heaven(k, look: int, rng: RandomNumberGenerator) -> void:
	_sign(k, true, look, rng)
	_pole_lantern(k, true)
	_counter_heaven(k, rng)
	_stall_heaven(k, rng)
	_pavilion_heaven(k, rng)
	for x: float in [-2.83, -1.6]:
		_lily_pail(k, Vector3(x, 0, ZF + 0.3), rng)
	for x: float in [1.65, -1.65]:
		_window_box(k, x, rng)
	_bird(k, Vector3(-2.35, RAIL_Y, 0.47), Vector3(0.3, 0, 1), 1.0, Color(0.96, 0.96, 0.94), Color(0.85, 0.6, 0.55), false)
	_bird(k, Vector3(-2.0, RAIL_Y, 0.47), Vector3(-0.6, 0, 1), 1.0, Color(0.94, 0.94, 0.93), Color(0.85, 0.6, 0.55), false)
	_bird(k, Vector3(-0.95, 0.0, 4.15), Vector3(1, 0, 0.3), 1.0, Color(0.96, 0.96, 0.94), Color(0.85, 0.6, 0.55), false, true)
	var st: SurfaceTool = k.st("paint")
	for i in 4:
		k.blob(st, F(Vector3(-0.82 + rng.randf_range(-0.06, 0.12), 0.006, 4.18 + rng.randf_range(-0.08, 0.08))), Vector3(0.008, 0.005, 0.007), Color(0.96, 0.9, 0.75), 3, 5)


static func _counter_heaven(k, rng: RandomNumberGenerator) -> void:
	var z := 0.64
	# manna loaves on a board
	_box(k, k.st("paint"), Vector3(-1.15, CY + 0.016, z), Vector3(0.52, 0.026, 0.24), Color(0.8, 0.64, 0.42))
	for x: float in [-1.32, -1.15, -0.98]:
		_manna(k, Vector3(x, CY + 0.03 + 0.066 * 0.95 * 0.45, z), 0.066, rng, Basis(Vector3.UP, rng.randf() * TAU), false)
	# honey jars and a dipper
	var jar: SurfaceTool = k.st("own_jar")
	for e: Array in [[-0.6, 1.0], [-0.44, 0.85]]:
		var s: float = e[1]
		var x: float = e[0]
		k.lathe(jar, [[0.0, 0.0, Color(0.9, 0.56, 0.1)], [0.042 * s, 0.0], [0.05 * s, 0.02 * s], [0.05 * s, 0.09 * s], [0.036 * s, 0.11 * s], [0.0, 0.11 * s]], 10, F(Vector3(x, CY + 0.004, z + 0.02)))
		k.lathe(k.st("paint"), [[0.0, 0.0, Color(0.97, 0.95, 0.9)], [0.048 * s, 0.0], [0.05 * s, 0.025 * s], [0.0, 0.03 * s]], 10, F(Vector3(x, CY + 0.004 + 0.104 * s, z + 0.02)))
		_bar(k, k.st("gilt"), Vector3(x - 0.04 * s, CY + 0.12 * s, z + 0.02), Vector3(x + 0.04 * s, CY + 0.12 * s, z + 0.02), 0.003, GOLD, 4)
	_bar(k, k.st("paint"), Vector3(-0.32, CY + 0.012, z - 0.04), Vector3(-0.22, CY + 0.012, z + 0.08), 0.006, Color(0.75, 0.58, 0.36), 5)
	_lathe(k, k.st("own_jar"), [[0.0, -0.02, Color(0.9, 0.6, 0.15)], [0.016, -0.015], [0.016, 0.015], [0.0, 0.02]], 6, Vector3(-0.32, CY + 0.018, z - 0.04), _axis(Vector3(-0.1, 0, -0.12)))
	# a vase of white lilies
	var vx := 0.25
	_lathe(k, k.st("paint"), [[0.0, 0.0, Color(0.95, 0.96, 0.98)], [0.05, 0.0], [0.065, 0.06], [0.045, 0.17], [0.04, 0.2], [0.052, 0.22], [0.0, 0.215]], 10, Vector3(vx, CY + 0.003, z))
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		_lily(k, Vector3(vx, CY + 0.2, z), Vector3(cos(a) * 0.35, 1.0, sin(a) * 0.35 + 0.15).normalized(), rng.randf_range(0.22, 0.32), rng)
	# the brass balance, a golden apple in one pan and three gold weights in the other
	var bx := 1.35
	var g: SurfaceTool = k.st("gilt")
	_lathe(k, g, [[0.0, 0.0, GOLD], [0.07, 0.0], [0.07, 0.015], [0.03, 0.03], [0.015, 0.04], [0.0, 0.04]], 12, Vector3(bx, CY + 0.003, z))
	_bar(k, g, Vector3(bx, CY + 0.04, z), Vector3(bx, CY + 0.4, z), 0.01, GOLD, 6)
	_bar(k, g, Vector3(bx - 0.2, CY + 0.4, z), Vector3(bx + 0.2, CY + 0.4, z), 0.008, GOLD, 6)
	k.blob(g, F(Vector3(bx, CY + 0.42, z)), Vector3.ONE * 0.016, GOLD, 4, 8)
	for sx: float in [-1.0, 1.0]:
		var pc := Vector3(bx + sx * 0.2, CY + 0.17, z)
		k.lathe(g, [[0.0, 0.0, GOLD], [0.07, 0.025], [0.075, 0.03], [0.065, 0.032], [0.0, 0.01]], 12, F(pc))
		for i in 3:
			var a := TAU * i / 3.0 + 0.5
			_bar(k, g, pc + Vector3(cos(a) * 0.068, 0.028, sin(a) * 0.068), Vector3(bx + sx * 0.2, CY + 0.395, z), 0.0025, GOLD, 3)
	_gold_apple(k, Vector3(bx - 0.2, CY + 0.17 + 0.012 + 0.055 * 1.75 * 0.45, z), 0.055, rng, Basis(), false)
	for i in 3:
		_lathe(k, g, [[0.0, 0.0, GOLD], [0.02, 0.0], [0.02, 0.02], [0.008, 0.026], [0.0, 0.03]], 8, Vector3(bx + 0.2 + (i - 1) * 0.03, CY + 0.17 + 0.012, z + (0.02 if i == 1 else -0.01)))


# A white lily: a stem from base along dir, a trumpet flower at its end, two leaves.
static func _lily(k, base: Vector3, dir: Vector3, len: float, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var tip := base + dir * len
	var bend := tip + (dir + Vector3(rng.randf_range(-0.3, 0.3), -0.5, rng.randf_range(0.0, 0.5))).normalized() * 0.03
	_tube(k, st, [base, base + dir * len * 0.5, tip, bend], 0.004, Color(0.3, 0.52, 0.2), 4)
	var fd := (bend - tip).normalized()
	var fb := _axis(fd)
	_lathe(k, st, [[0.004, 0.0, Color(0.9, 0.95, 0.8)], [0.012, 0.03, Color(0.98, 0.98, 0.95)], [0.035, 0.075, Color(1, 1, 0.98)], [0.05, 0.085], [0.046, 0.087]], 6, bend, fb)
	k.blob(k.st("gilt"), F(bend + fd * 0.06), Vector3.ONE * 0.007, GOLD, 3, 4)
	for sg: float in [-1.0, 1.0]:
		var r := base + dir * len * rng.randf_range(0.2, 0.45)
		_leaf(k, st, r, (dir + Vector3(sg * 0.6, 0.1, 0.2)).normalized(), Vector3(0, 0, 1), 0.12, 0.025, Color(0.3, 0.55, 0.22))


static func _lily_pail(k, at: Vector3, rng: RandomNumberGenerator) -> void:
	_lathe(k, k.st("iron"), [[0.0, 0.0, Color(0.72, 0.74, 0.76)], [0.11, 0.0], [0.13, 0.26], [0.14, 0.27], [0.125, 0.27], [0.11, 0.02], [0.0, 0.02]], 12, at)
	k.torus(k.st("iron"), F(at + Vector3.UP * 0.1), Vector3.UP, 0.118, 0.006, Color(0.62, 0.64, 0.66), 12, 3)
	_lathe(k, k.st("paint"), [[0.0, 0.0, Color(0.3, 0.22, 0.14)], [0.118, 0.0], [0.0, 0.01]], 12, at + Vector3.UP * 0.22)
	for i in 3:
		var a := TAU * i / 3.0 + rng.randf() * 0.5
		_lily(k, at + Vector3(cos(a) * 0.05, 0.23, sin(a) * 0.05), Vector3(cos(a) * 0.3, 1.0, sin(a) * 0.3).normalized(), rng.randf_range(0.42, 0.62), rng)


# A window box under a back window (x: the window's middle): painted planks on brass brackets, white flowers.
static func _window_box(k, x: float, rng: RandomNumberGenerator) -> void:
	var z := ZB - 0.035 - 0.1
	var y := 1.2
	var pc := Color(0.55, 0.72, 0.9)
	var st: SurfaceTool = k.st("paint")
	_box(k, st, Vector3(x, y, z), Vector3(0.86, 0.16, 0.18), pc)
	_box(k, st, Vector3(x, y + 0.072, z), Vector3(0.82, 0.006, 0.14), Color(0.3, 0.21, 0.14))
	for sx: float in [-1.0, 1.0]:
		_box(k, k.st("gilt"), Vector3(x + sx * 0.3, y - 0.09, ZB - 0.035 - 0.06), Vector3(0.02, 0.04, 0.12), GOLD)
	for i in 7:
		var p := Vector3(x + (i - 3) * 0.11 + rng.randf_range(-0.02, 0.02), y + 0.08 + rng.randf_range(0.04, 0.12), z + rng.randf_range(-0.04, 0.04))
		_bar(k, st, Vector3(p.x, y + 0.076, p.z), p, 0.004, Color(0.3, 0.5, 0.2), 4)
		k.blob(st, F(p + Vector3.UP * 0.012), Vector3(0.03, 0.02, 0.03), Color(0.99, 0.98, 0.95), 3, 6, 0.3)
		if i % 2 == 0:
			_leaf(k, st, Vector3(p.x, y + 0.085, p.z), Vector3(rng.randf_range(-1, 1), 0.6, -0.8), Vector3(0, 0.3, 1), 0.07, 0.03, Color(0.3, 0.55, 0.22))


static func _stall_heaven(k, rng: RandomNumberGenerator) -> void:
	var x := 4.0
	# milk: two white jugs
	for e: Array in [[-2.38, 1.0], [-2.12, 0.8]]:
		var s: float = e[1]
		var p := Vector3(x + 0.05, STALL_TOP + 0.004, float(e[0]))
		_lathe(k, k.st("paint"), [[0.0, 0.0, Color(0.95, 0.95, 0.96)], [0.07 * s, 0.0], [0.09 * s, 0.08 * s], [0.065 * s, 0.2 * s], [0.05 * s, 0.23 * s], [0.06 * s, 0.26 * s], [0.0, 0.25 * s, Color(0.99, 0.99, 0.98)]], 10, p)
		_tube(k, k.st("paint"), [p + Vector3(0.06 * s, 0.2 * s, 0), p + Vector3(0.13 * s, 0.18 * s, 0), p + Vector3(0.11 * s, 0.07 * s, 0), p + Vector3(0.075 * s, 0.06 * s, 0)], 0.009, Color(0.95, 0.95, 0.96), 5)
	# honey: a comb on a platter
	_lathe(k, k.st("gilt"), [[0.0, 0.0, GOLD], [0.15, 0.0], [0.17, 0.02], [0.16, 0.022], [0.0, 0.008]], 14, Vector3(x, STALL_TOP + 0.003, -1.65))
	_comb(k, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, 0.3), Vector3(x, STALL_TOP + 0.033, -1.65)), 0.22, 0.16, 0.035)
	# cloud-bread on a board
	_box(k, k.st("paint"), Vector3(x, STALL_TOP + 0.016, -0.7), Vector3(0.42, 0.026, 0.7), Color(0.8, 0.64, 0.42))
	for z: float in [-0.92, -0.68, -0.44]:
		_cloudbread(k, Vector3(x + rng.randf_range(-0.06, 0.06), STALL_TOP + 0.03 + 0.07, z), 0.08, rng)
	# pearl grapes hanging from its front beam
	for bx: float in [3.7, 4.7]:
		var top := Vector3(bx, STALL_BEAM - 0.005, 0.2)
		_bar(k, k.st("gilt"), top, top - Vector3.UP * 0.03, 0.004, GOLD, 4)
		_bunch(k, top - Vector3.UP * 0.03, Vector3.DOWN, 0.02, rng, false)


static func _pavilion_heaven(k, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var vine := Color(0.42, 0.32, 0.16)
	var leaf := Color(0.42, 0.6, 0.2)
	# the golden vine up both front posts and along the eave beam's front
	for px: float in [-0.4, 2.4]:
		var pts := []
		var turns := 2.25
		var n := 22
		var a0 := PI * 0.5
		for i in n + 1:
			var t := float(i) / n
			var a := a0 + TAU * turns * t
			pts.append(Vector3(px + cos(a) * 0.112, 3.46 + t * 1.22, PAV_Z + sin(a) * 0.112))
		var inward := 1.0 if px < 1.0 else -1.0
		pts.append(Vector3(px + inward * 0.15, PAV_BEAM - 0.04, 0.33))
		pts.append(Vector3(px + inward * 0.5, PAV_BEAM - 0.03, 0.325))
		pts.append(Vector3(px + inward * 0.95, PAV_BEAM - 0.06, 0.33))
		_tube(k, st, pts, 0.011, vine, 5)
		for i in range(2, pts.size(), 3):
			var p: Vector3 = pts[i]
			var out := Vector3(p.x - px, 0, p.z - PAV_Z).normalized()
			if i > n:
				out = Vector3(0, -0.3, 1).normalized()
			_leaf(k, st, p + out * 0.01, (out + Vector3.UP * 0.4 + Vector3(rng.randf_range(-0.3, 0.3), 0, 0)).normalized(), Vector3.UP.cross(out).normalized() if absf(out.y) < 0.9 else Vector3.RIGHT, 0.11, 0.08, leaf.lerp(Color(0.85, 0.75, 0.3), rng.randf_range(0.0, 0.4)))
	for bx: float in [0.4, 1.6]:
		var top := Vector3(bx, PAV_BEAM - 0.07, 0.33)
		_bunch(k, top, Vector3(0, -1, 0.05).normalized(), 0.019, rng, false)
	# the angels' table: a white cloth, a bowl of pomegranates, a jug, two loaves
	var tx := 1.0
	var tz := -1.75
	var ty := 4.19
	var cl := Color(0.98, 0.98, 0.96)
	_box(k, st, Vector3(tx, ty + 0.004, tz), Vector3(0.88, 0.006, 1.98), cl, Basis(), 0.002)
	for sx: float in [-1.0, 1.0]:
		_box(k, st, Vector3(tx + sx * 0.446, ty - 0.07, tz), Vector3(0.006, 0.15, 1.98), cl, Basis(), 0.002)
	for sz: float in [-1.0, 1.0]:
		_box(k, st, Vector3(tx, ty - 0.07, tz + sz * 0.996), Vector3(0.898, 0.15, 0.006), cl, Basis(), 0.002)
	_lathe(k, k.st("gilt"), [[0.0, 0.0, GOLD], [0.06, 0.0], [0.06, 0.02], [0.03, 0.03], [0.14, 0.09], [0.15, 0.1], [0.13, 0.1], [0.0, 0.05]], 14, Vector3(tx, ty + 0.007, tz + 0.3))
	for i in 5:
		var a := TAU * i / 5.0
		_pomegranate(k, Vector3(tx + cos(a) * 0.065, ty + 0.12, tz + 0.3 + sin(a) * 0.065), 0.05, rng, false)
	_pomegranate(k, Vector3(tx, ty + 0.17, tz + 0.3), 0.05, rng, false)
	_lathe(k, st, [[0.0, 0.0, Color(0.95, 0.95, 0.96)], [0.06, 0.0], [0.08, 0.07], [0.055, 0.18], [0.045, 0.2], [0.055, 0.23], [0.0, 0.22]], 10, Vector3(tx + 0.15, ty + 0.007, tz - 0.4))
	for z: float in [-0.25, -0.05]:
		_manna(k, Vector3(tx - 0.15, ty + 0.007 + 0.07 * 0.95 * 0.45, tz + z), 0.07, rng, Basis(), false)


# ================================================================ hell

static func _hell(k, look: int, rng: RandomNumberGenerator, tops: Array) -> void:
	_sign(k, false, look, rng)
	_pole_lantern(k, false)
	_counter_hell(k, rng)
	_stall_hell(k, rng)
	_pavilion_hell(k, rng)
	for x: float in [1.65, -1.65]:
		_boarded(k, x, look, rng)
	_ground_hell(k, look, rng)
	# flies over the worst bins, maggots in the apples
	for i: int in [0, 4, 5]:
		_flies(k, (tops[i] as Vector3) + Vector3.UP * 0.25, Vector3(0.3, 0.18, 0.3), 22, rng)
	_maggots(k, (tops[0] as Vector3) + Vector3.UP * 0.02, 0.2, 9, rng)
	_maggots(k, (tops[5] as Vector3) + Vector3.UP * 0.01, 0.2, 6, rng)
	var crow := Color(0.06, 0.06, 0.07)
	var cb := Color(0.1, 0.09, 0.08)
	_bird(k, Vector3(2.75, RAIL_Y, 0.47), Vector3(-0.3, 0, 1), 1.05, crow, cb, true)
	_bird(k, Vector3(-2.25, RAIL_Y, 0.47), Vector3(0.8, 0, 0.6), 1.0, crow, cb, true)
	_bird(k, Vector3(1.0, 2.68, POLE_Z), Vector3(0.2, 0, 1), 1.0, crow, cb, true, true)


static func _counter_hell(k, rng: RandomNumberGenerator) -> void:
	var z := 0.64
	# charred loaves on a scorched board
	_box(k, k.st("paint"), Vector3(-1.15, CY + 0.016, z), Vector3(0.52, 0.026, 0.24), Color(0.16, 0.1, 0.06))
	for x: float in [-1.3, -1.1]:
		_charred(k, Vector3(x, CY + 0.03 + 0.07 * 0.9 * 0.45, z), 0.07, rng, Basis(Vector3.UP, PI * 0.5 + rng.randf_range(-0.3, 0.3)), false)
	# a chopping block with a cleaver stuck in it, a stain, flies
	var bx := -0.45
	_lathe(k, k.st("paint"), [[0.0, 0.0, Color(0.28, 0.18, 0.11)], [0.12, 0.0], [0.125, 0.14], [0.0, 0.14, Color(0.22, 0.08, 0.06)]], 10, Vector3(bx, CY + 0.003, z))
	var ir: SurfaceTool = k.st("iron")
	var cb := Basis(Vector3.UP, 0.4) * Basis(Vector3.BACK, 0.25)
	_box(k, ir, Vector3(bx, CY + 0.143 + 0.05, z), Vector3(0.2, 0.12, 0.006), Color(0.35, 0.22, 0.14), cb, 0.002)
	_bar(k, k.st("paint"), Vector3(bx, CY + 0.143 + 0.05, z) + cb * Vector3(0.09, 0.03, 0), Vector3(bx, CY + 0.143 + 0.05, z) + cb * Vector3(0.22, 0.05, 0), 0.014, Color(0.18, 0.12, 0.08), 6)
	_flies(k, Vector3(bx, CY + 0.35, z), Vector3(0.16, 0.12, 0.12), 12, rng)
	# a jar with eyeballs peeping out of its mouth
	var jx := 0.25
	_lathe(k, k.st("own_ooze"), [[0.0, 0.0, Color(0.2, 0.24, 0.12)], [0.06, 0.0], [0.07, 0.03], [0.07, 0.16], [0.05, 0.19], [0.05, 0.21], [0.044, 0.21], [0.044, 0.18], [0.0, 0.18]], 10, Vector3(jx, CY + 0.003, z))
	for e: Array in [[Vector3(-0.015, 0.205, 0.0), Vector3(0, 1, 0.6)], [Vector3(0.02, 0.2, 0.012), Vector3(0.5, 1, 0.8)], [Vector3(0.0, 0.23, -0.012), Vector3(-0.3, 1, 0.9)]]:
		_eye(k, Vector3(jx, CY, z) + (e[0] as Vector3), 0.024, (e[1] as Vector3).normalized(), rng)
	# the rusty scale, dragged down on one side by a skull
	var sx := 1.35
	var rust := Color(0.3, 0.15, 0.08)
	_lathe(k, ir, [[0.0, 0.0, rust], [0.07, 0.0], [0.07, 0.015], [0.03, 0.03], [0.015, 0.04], [0.0, 0.04]], 10, Vector3(sx, CY + 0.003, z))
	_bar(k, ir, Vector3(sx, CY + 0.04, z), Vector3(sx, CY + 0.4, z), 0.01, rust, 6)
	var tilt := 0.42
	var bd := Vector3(cos(tilt), -sin(tilt), 0)
	var piv := Vector3(sx, CY + 0.4, z)
	_bar(k, ir, piv - bd * 0.2, piv + bd * 0.2, 0.008, rust, 6)
	var lo := piv + bd * 0.2
	var hi := piv - bd * 0.2
	# the low pan rests on the counter, the high one swings free
	var lp := Vector3(lo.x, CY + 0.004, z)
	k.lathe(ir, [[0.0, 0.0, rust], [0.07, 0.025], [0.075, 0.03], [0.065, 0.032], [0.0, 0.01]], 10, F(lp))
	var hp := Vector3(hi.x, hi.y - 0.22, z)
	k.lathe(ir, [[0.0, 0.0, rust], [0.07, 0.025], [0.075, 0.03], [0.065, 0.032], [0.0, 0.01]], 10, F(hp))
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		_bar(k, ir, lp + Vector3(cos(a) * 0.068, 0.028, sin(a) * 0.068), lo, 0.0025, rust, 3)
		_bar(k, ir, hp + Vector3(cos(a) * 0.068, 0.028, sin(a) * 0.068), hi, 0.0025, rust, 3)
	_skull(k, lp + Vector3(0, 0.03, 0), Vector3(0, 0, 1), 0.85)


# A small skull (the one bone accent): cranium, face, eye holes, jaw.
static func _skull(k, base: Vector3, face: Vector3, sc: float) -> void:
	var st: SurfaceTool = k.st("bone")
	var bone := Color(0.78, 0.72, 0.58)
	var f := face.normalized()
	var s := Vector3.UP.cross(f).normalized()
	var c := base + Vector3.UP * 0.055 * sc
	k.blob(st, F(c), Vector3(0.05, 0.048, 0.058) * sc, bone, 6, 10)
	k.cbox(st, F(c + f * 0.035 * sc - Vector3.UP * 0.03 * sc), Vector3(0.062, 0.04, 0.04) * sc, 0.008 * sc, bone.darkened(0.05), Basis(s, Vector3.UP, f))
	var dark := Color(0.05, 0.03, 0.03)
	for sg: float in [-1.0, 1.0]:
		k.blob(st, F(c + f * 0.048 * sc + s * sg * 0.019 * sc - Vector3.UP * 0.004 * sc), Vector3(0.014, 0.012, 0.008) * sc, dark, 3, 6)
	k.blob(st, F(c + f * 0.056 * sc - Vector3.UP * 0.026 * sc), Vector3(0.006, 0.009, 0.004) * sc, dark, 3, 5)


static func _stall_hell(k, rng: RandomNumberGenerator) -> void:
	var x := 4.0
	for z: float in [-2.2]:
		_gourd(k, Vector3(x + rng.randf_range(-0.05, 0.05), STALL_TOP + 0.004 + 0.11 * 1.15 * 0.5, z), 0.11, rng, Vector3(1, 0, 0.6).normalized())
	_gourd(k, Vector3(x + 0.12, STALL_TOP + 0.004 + 0.085 * 1.15 * 0.5, -1.62), 0.085, rng, Vector3(1, 0, -0.2).normalized())
	_box(k, k.st("paint"), Vector3(x, STALL_TOP + 0.016, -0.8), Vector3(0.42, 0.026, 0.8), Color(0.16, 0.1, 0.06))
	for i in 5:
		_charred(k, Vector3(x + rng.randf_range(-0.08, 0.08), STALL_TOP + 0.03 + 0.07 * 0.9 * 0.45 + (0.05 if i == 4 else 0.0), -1.05 + i * 0.13 if i < 4 else -0.85), 0.07, rng, Basis(Vector3.UP, rng.randf_range(-0.3, 0.3)), false)
	_flies(k, Vector3(x, STALL_TOP + 0.35, -0.8), Vector3(0.2, 0.15, 0.3), 14, rng)
	for bx: float in [3.6, 4.85]:
		_ristra(k, Vector3(bx, STALL_BEAM - 0.005, 0.2), rng.randf_range(0.45, 0.65), rng)
	_cobweb(k, Vector3(5.15 - 0.075, STALL_BEAM - 0.005, 0.2), -1.0, rng)


# A ristra: ember peppers tied up a string, hanging from top.
static func _ristra(k, top: Vector3, len: float, rng: RandomNumberGenerator) -> void:
	_bar(k, k.st("paint"), top, top - Vector3.UP * len, 0.004, Color(0.4, 0.33, 0.22), 4)
	var n := int(len / 0.075)
	for i in n:
		var y := 0.07 + i * (len - 0.08) / n
		var a := i * 2.4 + rng.randf_range(-0.3, 0.3)
		var out := Vector3(cos(a), 0, sin(a))
		var p := top - Vector3.UP * y + out * 0.012
		_pepper(k, p + (out * 0.6 + Vector3.DOWN).normalized() * 0.055, 0.022, rng, (out * 0.6 + Vector3.DOWN).normalized())


static func _cobweb(k, corner: Vector3, sg: float, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var col := Color(0.8, 0.79, 0.76)
	var L := 0.22
	for i in 5:
		var a := lerpf(0.0, PI * 0.5, float(i) / 4.0)
		_bar(k, st, corner, corner + Vector3(sg * cos(a), -sin(a), 0) * L * (1.0 if i > 0 and i < 4 else 0.85), 0.0018, col, 3)
	for ring in 3:
		var rr := L * (0.3 + 0.25 * ring)
		var pts := []
		for i in 9:
			var a := lerpf(0.12, PI * 0.5 - 0.12, float(i) / 8.0)
			pts.append(corner + Vector3(sg * cos(a), -sin(a), 0) * rr * (1.0 - 0.12 * sin(float(i) / 8.0 * PI)))
		_tube(k, st, pts, 0.0015, col, 3)


static func _pavilion_hell(k, rng: RandomNumberGenerator) -> void:
	for bx: float in [0.1, 1.0 - 0.3, 1.9]:
		_ristra(k, Vector3(bx, PAV_BEAM - 0.005, PAV_Z), rng.randf_range(0.35, 0.5), rng)
	_cobweb(k, Vector3(-0.4 + 0.075, PAV_BEAM - 0.005, PAV_Z), 1.0, rng)
	_cobweb(k, Vector3(2.4 - 0.075, PAV_BEAM - 0.005, PAV_Z), -1.0, rng)
	# the demons' table: a gourd lantern and a tipped goblet, a slick of black under it
	_gourd(k, Vector3(1.0, 4.19 + 0.004 + 0.1 * 1.15 * 0.5, -1.2), 0.1, rng, Vector3(0, 0, 1))
	var ir: SurfaceTool = k.st("iron")
	_lathe(k, ir, [[0.0, 0.0, Color(0.3, 0.15, 0.08)], [0.03, 0.0], [0.03, 0.01], [0.008, 0.02], [0.008, 0.07], [0.04, 0.12], [0.035, 0.12], [0.0, 0.08]], 8, Vector3(1.05, 4.19 + 0.041, -1.65), Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.UP, 0.0))
	_puddle(k, Vector3(0.95, 4.19 + 0.003, -1.65), 0.14, rng)


# The back windows boarded up: planks nailed across, each in its own layer off the wall so none clip.
static func _boarded(k, x: float, look: int, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_oak_hell")
	var col := Color(0.32, 0.27, 0.22) if look == 0 else Color(0.38, 0.32, 0.27)
	var ir: SurfaceTool = k.st("iron")
	var planks := [[1.48, 0.06], [1.72, -0.05], [1.97, 0.08]]
	var layer := 0
	for p: Array in planks:
		var zc := ZB - 0.035 - 0.015 - layer * 0.03
		var bas := Basis(Vector3.BACK, float(p[1]))
		k.board(st, F(Vector3(x, float(p[0]), zc)), Vector3(0.98, 0.17, 0.024), col.darkened(rng.randf_range(0.0, 0.15)), bas, 0.004)
		for sx: float in [-1.0, 1.0]:
			var np := Vector3(x, float(p[0]), zc) + bas * Vector3(sx * 0.42, 0, 0) + Vector3(0, 0, -0.013)
			k.lathe(ir, [[0.0, 0.0, Color(0.28, 0.14, 0.07)], [0.008, 0.0], [0.008, 0.003], [0.0, 0.005]], 6, F(np), Callable(), _axis(Vector3.FORWARD))
		layer = 1 - layer
	# one long plank across the lot, nailed over them
	var zc2 := ZB - 0.035 - 0.015 - 2 * 0.03
	var bas2 := Basis(Vector3.BACK, 0.6 * (1.0 if x > 0.0 else -1.0))
	k.board(st, F(Vector3(x, 1.75, zc2)), Vector3(1.05, 0.14, 0.024), col.darkened(0.2), bas2, 0.004)


# A slick of black rot on the ground (or a table): a wobbly disc.
static func _puddle(k, c: Vector3, r: float, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_ooze")
	var n := 12
	var col := Color(0.06, 0.07, 0.04)
	var rim := []
	var ph := rng.randf() * TAU
	for i in n:
		var a := TAU * i / n
		rim.append(c + Vector3(cos(a), 0, sin(a)) * r * (0.75 + 0.25 * sin(a * 3.0 + ph) + rng.randf_range(-0.08, 0.08)))
	for i in n:
		_t3(st, c + Vector3.UP * 0.002, rim[i], rim[(i + 1) % n], Color(0.04, 0.05, 0.03), col, col, Vector3.UP)


static func _ground_hell(k, look: int, rng: RandomNumberGenerator) -> void:
	# spilled rotten apples under the first trestle, some trodden flat, a slick of rot, flies, rats
	_puddle(k, Vector3(-1.95, 0.006, 3.4), 0.42, rng)
	for i in 5:
		var p := Vector3(-1.95 + rng.randf_range(-0.6, 0.6), 0.0, 3.85 + rng.randf_range(0.0, 0.45))
		var sq := 1.0 if i % 3 != 0 else 0.45
		_rotten_apple(k, p + Vector3.UP * 0.062 * 1.55 * sq * 0.45 + Vector3.UP * 0.008, 0.062, rng, sq)
	_flies(k, Vector3(-1.9, 0.3, 4.05), Vector3(0.35, 0.2, 0.25), 18, rng)
	_rat(k, Vector3(-1.35, 0, 4.25), Vector3(-1, 0, 0.4), look)
	_rat(k, Vector3(3.3, 0, 2.55), Vector3(0.3, 0, -1), look)
	# fallen shingles and rubble round the stall, broken crate boards
	var sh: SurfaceTool = k.st("paint")
	var shc := Color(0.2, 0.17, 0.14) if look == 0 else Color(0.32, 0.14, 0.1)
	for i in 6:
		var p := Vector3(5.45 + rng.randf_range(-0.12, 0.15), 0.012 + i * 0.002, -1.6 + rng.randf_range(-1.2, 1.4))
		_box(k, sh, p, Vector3(0.14, 0.012, 0.32), shc.darkened(rng.randf_range(0.0, 0.2)), Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.12, 0.12)), 0.002)
	var rub := Color(0.3, 0.27, 0.25) if look == 0 else Color(0.5, 0.22, 0.17)
	for i in 7:
		var a := rng.randf() * TAU
		var d := rng.randf_range(0.0, 0.3)
		var s := rng.randf_range(0.05, 0.11)
		k.blob(sh, F(Vector3(5.2 + cos(a) * d, s * 0.4, -3.2 + sin(a) * d * 0.6)), Vector3(s * 1.2, s * 0.7, s), rub.darkened(rng.randf_range(0.0, 0.3)), 4, 7, 0.25)
	var bc := Color(0.33, 0.25, 0.17)
	_box(k, sh, Vector3(4.3, 0.013, 2.75), Vector3(0.65, 0.022, 0.08), bc, Basis(Vector3.UP, 0.5), 0.003)
	_box(k, sh, Vector3(3.3, 0.013, 2.6), Vector3(0.45, 0.022, 0.08), bc.darkened(0.1), Basis(Vector3.UP, -0.9), 0.003)
	_box(k, sh, Vector3(4.33, 0.035, 2.72), Vector3(0.4, 0.022, 0.08), bc.darkened(0.2), Basis(Vector3.UP, -0.3) * Basis(Vector3.RIGHT, 0.1), 0.003)
	# a cobweb in the corner between the left awning pole and its stay
	_cobweb(k, Vector3(-POLE_X + 0.06, 2.6, POLE_Z), 1.0, rng)


static func _rat(k, at: Vector3, face: Vector3, look: int) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var st: SurfaceTool = k.st("paint")
	var col := Color(0.2, 0.17, 0.15)
	var f := face.normalized()
	var s := Vector3.UP.cross(f).normalized()
	var c := at + Vector3.UP * 0.045
	CH._ell(k, st, F(c), Basis(f, Vector3.UP, s), Vector3(0.085, 0.045, 0.045), col, 4, 8)
	var hd := c + f * 0.085 + Vector3.UP * 0.005
	CH._ell(k, st, F(hd), Basis(f, Vector3.UP, s), Vector3(0.045, 0.028, 0.028), col, 4, 8)
	for sg: float in [-1.0, 1.0]:
		k.blob(st, F(hd - f * 0.015 + s * sg * 0.022 + Vector3.UP * 0.025), Vector3(0.012, 0.014, 0.005), Color(0.45, 0.3, 0.3), 3, 5)
		k.blob(st, F(hd + f * 0.012 + s * sg * 0.017 + Vector3.UP * 0.01), Vector3.ONE * 0.005, Color(0.6, 0.05, 0.03), 2, 4)
	k.blob(st, F(hd + f * 0.045), Vector3.ONE * 0.007, Color(0.4, 0.25, 0.25), 2, 4)
	_tube(k, st, [c - f * 0.08, c - f * 0.15 - Vector3.UP * 0.035, c - f * 0.22 + s * 0.06 - Vector3.UP * 0.04, c - f * 0.27 + s * 0.12 - Vector3.UP * 0.04], 0.005, Color(0.42, 0.3, 0.28), 4)


# ================================================================ adjust: the base's own produce, the awning

static var _cache := {}
static func adjust(root: Node3D, hv: bool, look: int) -> void:
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		match String(mi.name):
			"Fruit":
				mi.mesh = null   # (its ordinary apples, carrots and cabbages: each market brings its own, build())
			"Canvas":
				if mi.mesh is ArrayMesh:
					mi.mesh = _canvas(mi.mesh, hv, look)


# The awning re-striped (each triangle by its stripe, from its middle's x): heaven sky blue and cream / white and gold,
# clean; hell oxblood and soot / ash and crimson, grimed in blotches and darker toward its edges.
static func _canvas(src: ArrayMesh, hv: bool, look: int) -> ArrayMesh:
	var key := "%d:%s:%d" % [src.get_instance_id(), hv, look]
	if _cache.has(key):
		return _cache[key]
	var pair: Array
	if hv:
		pair = [[Color(0.5, 0.68, 0.88), Color(0.98, 0.95, 0.86)], [Color(0.98, 0.97, 0.94), Color(0.93, 0.75, 0.36)]][look]
	else:
		pair = [[Color(0.36, 0.07, 0.05), Color(0.38, 0.34, 0.29)], [Color(0.44, 0.41, 0.39), Color(0.45, 0.1, 0.07)]][look]
	var out := ArrayMesh.new()
	var w := 6.1 / 12.0
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var vs: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ix := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] != null and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0:
			ix = arrays[Mesh.ARRAY_INDEX]
		else:
			for i in vs.size():
				ix.append(i)
		var nv := vs.size()
		# de-index every per-vertex array so each triangle can take its own stripe's colour
		var na := []
		na.resize(Mesh.ARRAY_MAX)
		for slot in Mesh.ARRAY_MAX:
			if slot == Mesh.ARRAY_INDEX:
				continue
			var a = arrays[slot]
			if a == null:
				continue
			var sz: int = a.size()
			if sz == 0 or sz % nv != 0:
				continue
			var stride: int = sz / nv
			var b = a.duplicate()
			b.resize(ix.size() * stride)
			for t in ix.size():
				for e in stride:
					b[t * stride + e] = a[ix[t] * stride + e]
			na[slot] = b
		var cols := PackedColorArray()
		cols.resize(ix.size())
		var old := PackedColorArray()
		if arrays[Mesh.ARRAY_COLOR] != null:
			old = arrays[Mesh.ARRAY_COLOR]
		for t in range(0, ix.size(), 3):
			var c := (vs[ix[t]] + vs[ix[t + 1]] + vs[ix[t + 2]]) / 3.0
			var stripe := clampi(int(floor((c.x + 3.05) / w)), 0, 11)
			var col: Color = pair[stripe % 2]
			if c.z > 2.215:
				col = col.darkened(0.06)   # (the valance)
			for e in 3:
				var p := vs[ix[t + e]]
				var cc := col
				if not hv:
					var g := _hn(floor(p.x * 3.0), floor(p.z * 3.0), 0.0) * 0.35 + smoothstep(1.6, 2.25, p.z) * 0.25
					cc = cc.lerp(Color(0.08, 0.06, 0.05), g)
				if old.size() == nv:
					cc.a = old[ix[t + e]].a
				cols[t + e] = cc
		na[Mesh.ARRAY_COLOR] = cols
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), na, [], {}, flags)
		out.surface_set_material(si, src.surface_get_material(si))
		out.surface_set_name(si, src.surface_get_name(si))
	_cache[key] = out
	return out
