# Heavenly / Hellish Windmill (holy_houses.gd calls build() and adjust(); see its header for the API).
# Base: medieval/building_windmill_blue (refined_village_b.gd `_windmill`): a stone base with a round-headed door,
# a stage, a white weatherboarded smock, the cap storey, an eight-sided slate cap (centred on x = z = 0, apex 8.2),
# and four sails on a hub in front (+z). Building space = the builder's, raised by Y0 (the fit only lifts it).
#
# Why the plain retheme looked broken: the sail cloth (m_cloth, read per colour) went to plaster white and the thin
# sail bars (m_lumber) to pale oak or white timber, so against a pale sky the sails read as loose white cards with
# no frame. Now: adjust() takes the sail cloth out of m_cloth (the sacks stay), gives the sail bars a colour of their
# own (gilt-oak in heaven, charred in hell) and lifts the cap's iron finial (it stood off the apex); build() puts new
# sails on the bars:
#   heaven: each sail a wing: a row of long white flight feathers with gold shafts and tips sweeping out from the
#           stock, gold coverts over their roots; a gilt sunburst hub with a halo held on its rays; gilt hip rolls,
#           eave band and a finial with a halo; a gilt arch round the door; winged halos over the smock windows.
#   hell:   tattered sails, torn strips of blood-red (Charred) or black with smouldering ember edges (Hellstone);
#           an iron boss with a skull and four spikes on the hub; bone spines up every hip of the cap, a pair of
#           great horns out of its sides, an iron spike at the apex; bone tusks round the door; skull keystones
#           over the smock windows. (Glass glows warm or ember from the core.)
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const Y0 := 0.0202                       # the fitted model's lift
const MZ := -0.25                        # the tower's middle (z)
const HUB := Vector3(0, 5.367 + Y0, 2.22)
const OCT0 := PI / 8.0
const RE := 1.96                         # cap roof: eave radius (corners), eave height, apex
const YE := 6.56 + Y0
const YA := 8.2 + Y0
# the sails (refined_village_b `_sail`): bars from R0 to R1, cloth on the trailing side out to TRAIL
const R0 := 0.85
const R1 := 3.3
const TRAIL := 0.66

const GOLD := Color(0.96, 0.8, 0.42)
const WHITE := Color(0.97, 0.96, 0.92)
const BONE := Color(0.86, 0.8, 0.68)
const BONE_TIP := Color(0.2, 0.15, 0.12)
const IRON := Color(0.13, 0.11, 0.1)

static var _adj := {}
static var _own := {}


static func build(k, hv: bool, look: int) -> void:
	for arm in 4:
		if hv:
			_wing_sail(k, arm, look)
		else:
			_torn_sail(k, arm, look)
	if hv:
		_sunburst(k)
		_holy_cap(k)
	else:
		_hell_hub(k)
		_hell_cap(k)
	_door_dress(k, hv)
	for i: int in [2, 6]:
		_smock_window(k, i, hv)


static func material(bucket: String) -> Material:
	if not _own.has(bucket):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.albedo_color = Color.WHITE
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.5 if bucket == "own_feather" else 0.95
		_own[bucket] = m
	return _own[bucket]


# ---------------------------------------------------------------- the base model, changed

static func adjust(root: Node3D, hv: bool, look: int) -> void:
	for mi in root.find_children("m_*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		if not (m.mesh is ArrayMesh):
			continue
		var nm := String(m.name)
		if nm == "m_cloth" or nm == "m_lumber" or nm == "m_iron":
			var key := "%d:%s:%s:%d" % [m.mesh.get_instance_id(), nm, hv, look]
			if not _adj.has(key):
				_adj[key] = _changed(m.mesh, nm, hv, look)
			m.mesh = _adj[key]


# (mesh space = the builder's: no Y0 here)
static func _in_sails(p: Vector3) -> bool:
	return p.z > 2.12 and p.y > 1.5


static func _changed(src: ArrayMesh, nm: String, hv: bool, look: int) -> ArrayMesh:
	var lattice := Color(0.92, 0.74, 0.38) if hv else (Color(0.16, 0.12, 0.1) if look == 0 else Color(0.2, 0.13, 0.1))
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var idx = arrays[Mesh.ARRAY_INDEX]
		if idx == null:
			idx = PackedInt32Array(range(verts.size()))
		var keep := PackedInt32Array()
		var drop := func(p: Vector3) -> bool:
			if nm == "m_cloth":
				return _in_sails(p)
			if nm == "m_iron":   # the finial post that stood off the apex
				return p.y > 8.05 and Vector2(p.x, p.z - MZ).length() < 0.11
			return false
		for t in range(0, (idx as PackedInt32Array).size(), 3):
			var a: int = idx[t]
			var b: int = idx[t + 1]
			var c: int = idx[t + 2]
			if drop.call(verts[a]) and drop.call(verts[b]) and drop.call(verts[c]):
				continue
			keep.append_array([a, b, c])
		arrays[Mesh.ARRAY_INDEX] = keep
		if nm == "m_lumber" and arrays[Mesh.ARRAY_COLOR] != null:
			var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			for i in verts.size():
				if _in_sails(verts[i]):
					var l := cols[i].get_luminance()
					var f := clampf(0.82 + (l - 0.45) * 0.6, 0.7, 1.1)
					cols[i] = Color(minf(lattice.r * f, 1.0), minf(lattice.g * f, 1.0), minf(lattice.b * f, 1.0), cols[i].a)
			arrays[Mesh.ARRAY_COLOR] = cols
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(out.get_surface_count() - 1, src.surface_get_material(si))
		out.surface_set_name(out.get_surface_count() - 1, src.surface_get_name(si))
	return out


# ---------------------------------------------------------------- the sails

# A point on sail `arm`'s plane: r out along the stock, e across toward the trailing side, z out in front of the hub.
static func _sp(arm: int, r: float, e: float, z: float) -> Vector3:
	var a := PI * 0.5 * arm
	return HUB + Vector3(cos(a), sin(a), 0) * r + Vector3(-sin(a), cos(a), 0) * e + Vector3(0, 0, z)


# Heaven: ONE wing per sail. Eight broad flight feathers lie flat just in front of the bars, square-rooted along the
# stock and overlapping like shingles (each a few mm in front of the one before, so no sky between them), their lengths
# graded so the rounded tips make a scalloped trailing edge that sweeps out longest at the sail's tip; over their
# roots a dense band of ten coverts along the stock.
static func _wing_sail(k, arm: int, look: int) -> void:
	var s: SurfaceTool = k.st("own_feather")
	var tip_gold := Color(0.93, 0.73, 0.33)
	var body := WHITE if look == 0 else Color(0.98, 0.95, 0.86)
	for j in 8:
		var f := j / 7.0
		var r := lerpf(0.98, 2.93, f)
		var sw := deg_to_rad(lerpf(0.0, 12.0, f))
		var ln := lerpf(0.5, 0.9, pow(f, 0.8))
		_feather(k, s, arm, r, -0.02, sw, ln, 0.44, 0.135 + 0.008 * j, body, tip_gold, 0.74)
	var cov := Color(0.97, 0.9, 0.7) if look == 1 else body
	for j in 10:
		var f := j / 9.0
		_feather(k, s, arm, lerpf(0.96, 3.02, f), -0.07, deg_to_rad(6.0), 0.3, 0.32, 0.205 + 0.006 * j, cov, tip_gold, 0.55)


# One feather flat in the sail plane: root at (r, e), pointing `sw` from straight across toward the sail's tip, ln
# long, w wide (square at the root, a rounded tip), at height z; a gold shaft down its middle, its last part blending
# to `tip`.
static func _feather(k, s: SurfaceTool, arm: int, r: float, e: float, sw: float, ln: float, w: float, z: float, body: Color, tip: Color, tip_from: float) -> void:
	var dir := Vector2(sin(sw), cos(sw))         # (r, e)
	var across := Vector2(dir.y, -dir.x)         # toward the hub side
	var st := [0.0, 0.3, 0.55, 0.7, 0.82, 0.91, 0.97, 1.0]
	var hw := [0.5, 0.5, 0.5, 0.47, 0.4, 0.3, 0.18, 0.0]
	var shaft := Color(0.9, 0.7, 0.32)
	var edge := body.darkened(0.04)
	var rows := []
	for i in st.size():
		var u: float = st[i]
		var c := Vector2(r, e) + dir * (u * ln)
		var h: float = float(hw[i]) * w
		var t := smoothstep(tip_from, 1.0, u)
		var vb := body.lerp(tip, t)
		var ve := edge.lerp(tip.darkened(0.06), t)
		var pts := []
		var cols := []
		for q: float in [-1.0, -0.05, 0.0, 0.05, 1.0]:
			var p2 := c + across * (q * h)
			pts.append(_sp(arm, p2.x, p2.y, z + 0.0015 * (1.0 - absf(q))))
			cols.append(shaft.lerp(tip, t * 0.5) if q == 0.0 else (ve if absf(q) == 1.0 else vb))
		rows.append([pts, cols])
	k.grp(s)
	for i in rows.size() - 1:
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		for q in 4:
			var p0: Vector3 = a[0][q]
			var p1: Vector3 = a[0][q + 1]
			var p2: Vector3 = b[0][q + 1]
			var p3: Vector3 = b[0][q]
			_tri_c(s, p0, p1, p2, a[1][q], a[1][q + 1], b[1][q + 1])
			if p3.distance_to(p2) > 0.0005:
				_tri_c(s, p0, p2, p3, a[1][q], b[1][q + 1], b[1][q])


static func _tri_c(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	# (all faces wound to face +z: the sheet is double-sided)
	if (b - a).cross(c - a).z < 0.0:
		var t := b
		b = c
		c = t
		var tc := cb
		cb = cc
		cc = tc
	s.set_color(ca)
	s.add_vertex(a)
	s.set_color(cb)
	s.add_vertex(b)
	s.set_color(cc)
	s.add_vertex(c)


# Hell: the cloth in torn strips, two to each bay between the bars, each its own length with a ragged end, bellying
# and curling a little; Charred: blood red going black at the torn ends; Hellstone: black with ember edges.
static func _torn_sail(k, arm: int, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 6661 + arm * 97 + look * 13
	var s: SurfaceTool = k.st("own_cloth")
	var bars := 7
	for b in bars:
		var ra := lerpf(R0, R1, float(b) / bars)
		var rb := lerpf(R0, R1, float(b + 1) / bars)
		var rm := (ra + rb) * 0.5
		for half in 2:
			var r_a := (ra + 0.02) if half == 0 else (rm + 0.006)
			var r_b := (rm - 0.006) if half == 0 else (rb - 0.02)
			var kind := rng.randf()
			var base := 0.12 if kind < 0.14 else (0.36 if kind < 0.45 else 0.58)
			var ends := [base + rng.randf_range(-0.06, 0.05), base + rng.randf_range(-0.09, 0.08), base + rng.randf_range(-0.06, 0.05)]
			for q in 2:
				ends[q] = clampf(ends[q], 0.1, TRAIL - 0.02)
			var curl := rng.randf_range(0.0, 0.035)
			var zs := 0.135 + 0.004 * half
			var red := Color(0.46, 0.05, 0.04).darkened(rng.randf() * 0.18) if look == 0 else Color(0.09, 0.075, 0.07).lightened(rng.randf() * 0.05)
			var burnt := Color(0.07, 0.03, 0.02) if look == 0 else Color(0.2, 0.06, 0.03)
			var at := func(col: int, f: float) -> Vector3:
				var r: float = [r_a, (r_a + r_b) * 0.5, r_b][col]
				var e := lerpf(0.07, float(ends[col]), f)
				var sag := sin(PI * clampf((e - 0.07) / (TRAIL - 0.1), 0.0, 1.0)) * 0.03
				return _sp(arm, r, e, zs + sag + curl * f * f)
			k.grp(s)
			var n := 4
			for i in n:
				var f0 := float(i) / n
				var f1 := float(i + 1) / n
				var c0 := red.lerp(burnt, smoothstep(0.5, 1.0, f0))
				var c1 := red.lerp(burnt, smoothstep(0.5, 1.0, f1))
				for col in 2:
					_tri_c(s, at.call(col, f0), at.call(col + 1, f0), at.call(col + 1, f1), c0, c0, c1)
					_tri_c(s, at.call(col, f0), at.call(col + 1, f1), at.call(col, f1), c0, c1, c1)
			if look == 1:
				# smouldering: a thin glowing band just in front of the torn end
				var g: SurfaceTool = k.st("ember")
				var ec := Color(1.0, 0.45, 0.12)
				for col in 2:
					var o0: Vector3 = at.call(col, 1.0) + Vector3(0, 0, 0.004)
					var o1: Vector3 = at.call(col + 1, 1.0) + Vector3(0, 0, 0.004)
					var i0: Vector3 = at.call(col, 0.93) + Vector3(0, 0, 0.004)
					var i1: Vector3 = at.call(col + 1, 0.93) + Vector3(0, 0, 0.004)
					k.quad(g, o0, o1, i1, i0, ec, Vector3.BACK)


# ---------------------------------------------------------------- the hub

# A gilt boss on the canister's end, twelve rays round it, the long ones holding a halo.
static func _sunburst(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var z0 := HUB.z + 0.18
	var axis := Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN)
	var c := Vector3(HUB.x, HUB.y, z0)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.26, 0.0, null, true], [0.27, 0.03, null, true], [0.22, 0.07], [0.13, 0.11], [0.06, 0.14], [0.0, 0.15]], 24, c, Callable(), axis)
	for j in 12:
		var a := TAU * (j + 0.5) / 12.0
		var d := Vector3(cos(a), sin(a), 0)
		var sd := Vector3(-sin(a), cos(a), 0)
		var ln := 0.74 if j % 2 == 0 else 0.5
		var b0 := c + d * 0.2 + Vector3(0, 0, 0.045)
		var tip := c + d * ln + Vector3(0, 0, 0.045)
		var w := 0.055 if j % 2 == 0 else 0.045
		var corners := [b0 + sd * w, b0 + Vector3(0, 0, 0.03), b0 - sd * w, b0 - Vector3(0, 0, 0.02)]
		k.grp(g)
		for q in 4:
			var p0: Vector3 = corners[q]
			var p1: Vector3 = corners[(q + 1) % 4]
			k.tri(g, p0, p1, tip, GOLD, (p0 + p1) * 0.5 - b0 + d * 0.01)
	k.torus(g, c + Vector3(0, 0, 0.045), Vector3.BACK, 0.75, 0.026, GOLD, 40, 6)


# An iron boss with a skull on it and four spikes between the stocks.
static func _hell_hub(k) -> void:
	var s: SurfaceTool = k.st("iron")
	var z0 := HUB.z + 0.18
	var axis := Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN)
	var c := Vector3(HUB.x, HUB.y, z0)
	k.lathe(s, [[0.0, 0.0, IRON], [0.3, 0.0, null, true], [0.31, 0.025, null, true], [0.27, 0.06], [0.0, 0.065]], 24, c, Callable(), axis)
	for j in 4:
		var a := PI * 0.25 + PI * 0.5 * j
		var d := Vector3(cos(a), sin(a), 0)
		var bas := Basis(Vector3.BACK, d, Vector3.BACK.cross(d))
		k.lathe(s, [[0.0, 0.0, IRON], [0.055, 0.0, null, true], [0.04, 0.12], [0.0, 0.42]], 8, c + d * 0.24 + Vector3(0, 0, 0.03), Callable(), bas)
		k.blob(k.st("ember"), c + d * 0.3 + Vector3(0, 0, 0.03), Vector3(0.05, 0.05, 0.05), Color(1, 0.5, 0.2), 4, 8)
	load("res://scripts/crooked_crypt.gd")._skull(k.st("horn"), c + Vector3(0, 0.02, 0.065), Vector3.BACK, 0.9, BONE, 1)


# ---------------------------------------------------------------- the cap

static func _corner(i: int) -> Vector3:
	var a := OCT0 + TAU * i / 8.0
	return Vector3(cos(a) * RE, YE, sin(a) * RE)


# Heaven: gilt rolls over the iron hips (a ball at each eave end), a gilt band round the eave, a gilt collar at the
# apex with the core's finial and its halo.
static func _holy_cap(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var apex := Vector3(0, YA, 0)
	for i in 8:
		var p := _corner(i)
		var a := p.lerp(apex, 0.02) + Vector3.UP * 0.04
		var b := apex + Vector3.UP * 0.04
		var dirn := (b - a).normalized()
		k.bar(g, a - dirn * 0.02, b, 0.056, GOLD, 12)
		k.blob(g, a - dirn * 0.05, Vector3.ONE * 0.075, GOLD, 5, 10)
	var band := []
	var rr := 1.83 / cos(OCT0)
	for i in 8:
		var a := OCT0 + TAU * i / 8.0
		band.append(Vector3(cos(a) * rr, YE - 0.085, sin(a) * rr))
	k.tube(g, band, 0.02, GOLD, 8, false, true)
	_collar(k, g, apex, GOLD)
	HH._finial(k, apex + Vector3.UP * 0.1, 1.05)


# A turned collar seated over the apex: its foot buried in the slates, a plain drum standing clear of them.
static func _collar(k, s: SurfaceTool, apex: Vector3, col: Color) -> void:
	k.lathe(s, [[0.0, -0.32, col], [0.23, -0.3, null, true], [0.21, -0.02], [0.2, 0.02, null, true], [0.15, 0.07], [0.09, 0.1], [0.0, 0.1]], 24, apex)


# Hell: bone spines raking up every hip, a pair of great horns out of the cap's sides, an iron spike on a collar at
# the apex.
static func _hell_cap(k) -> void:
	var apex := Vector3(0, YA, 0)
	var hs: SurfaceTool = k.st("horn")
	for i in 8:
		var p := _corner(i)
		var a := p.lerp(apex, 0.02) + Vector3.UP * 0.04
		var b := apex + Vector3.UP * 0.04
		var h := (b - a).normalized()
		var up := (Vector3.UP - h * h.y).normalized()
		var rake := (up * 0.85 - h * 0.5).normalized()
		for q in 2:
			var t := 0.24 + 0.3 * q
			var ht := 0.36 - 0.1 * q
			var at := a.lerp(b, t) - rake * 0.02
			# (a tube, not a lathe: the horn bucket carries no UVs)
			var pts := []
			var radii := []
			var cols := []
			for e: Array in [[-0.08, 0.0], [0.0, 0.046], [0.12, 0.042], [0.5, 0.026], [0.82, 0.012], [1.0, 0.0]]:
				var f: float = e[0]
				pts.append(at + rake * (f * ht) - h * (0.06 * maxf(f, 0.0) * maxf(f, 0.0) * ht))
				radii.append(e[1])
				cols.append(BONE.lerp(BONE_TIP, smoothstep(0.35, 1.0, f)))
			HH._tube(hs, pts, radii, cols, 10)
	for sx: float in [-1.0, 1.0]:
		var slope := (YA - YE) / (RE * cos(OCT0))
		var n := Vector3(sx * slope, 1.0, 0.0).normalized()
		var x0 := 1.02
		var root := Vector3(sx * x0, YA - slope * x0, 0.0) - n * 0.02
		var X := Vector3(sx, 0, 0)
		var ctl := [Vector3.ZERO, n * 0.34 + X * 0.06, X * 0.66 + Vector3.UP * 0.42 + Vector3.BACK * 0.14, X * 0.78 + Vector3.UP * 1.08 + Vector3.BACK * 0.3]
		_bone_curve(hs, root - n * 0.06, ctl, 0.15, 20, 14)
	var s: SurfaceTool = k.st("iron")
	_collar(k, s, apex, IRON)
	HH._spike(k, apex + Vector3.UP * 0.1, 0.8)


# A tapering ribbed bone along a cubic curve (offsets ctl from root), bone to a dark tip (the core's horn, any shape).
static func _bone_curve(s: SurfaceTool, root: Vector3, ctl: Array, r0: float, n: int, sides: int) -> void:
	var pts := [root - (ctl[1] as Vector3).normalized() * 0.05]   # (a point sunk behind the root closes the foot)
	var radii := [0.0]
	var cols := [BONE]
	for i in n + 1:
		var t := float(i) / n
		var u := 1.0 - t
		var lp: Vector3 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
		pts.append(root + lp)
		var rib := sin(t * 30.0) * (1.0 - t)
		radii.append(r0 * pow(1.0 - t, 0.8) * (1.0 + 0.06 * rib) if i < n else 0.0)
		cols.append(BONE.lerp(BONE_TIP, smoothstep(0.4, 0.97, t)).darkened(0.12 * maxf(-rib, 0.0)))
	HH._tube(s, pts, radii, cols, sides)


# ---------------------------------------------------------------- the door and the smock windows

# The stone base's face 0 (the door, toward the front right): its plane, battered a little.
static func _door_face() -> Array:
	var c0 := _oc(1.9, 0, 0.0)
	var c1 := _oc(1.9, 1, 0.0)
	var b0 := _oc(1.8, 0, 1.92)
	var b1 := _oc(1.8, 1, 1.92)
	var u := (c0 - c1).normalized()
	var v := ((b0 + b1) * 0.5 - (c0 + c1) * 0.5).normalized()
	var n := u.cross(v).normalized()
	if n.dot(Vector3(1, 0, 1)) < 0.0:
		n = -n
	return [c1, u, v, n, c0.distance_to(c1)]


static func _oc(r: float, i: int, y: float) -> Vector3:
	var a := OCT0 + TAU * i / 8.0
	return Vector3(cos(a) * r, y + Y0, MZ + sin(a) * r)


# Heaven: a gilt band round the round-headed door, stopping short of the stage joist over its crown, a ball at each
# end. Hell: two bone tusks rising from the doorstep up the jambs and curling in over the arch.
static func _door_dress(k, hv: bool) -> void:
	var f := _door_face()
	var o: Vector3 = f[0]
	var u: Vector3 = f[1]
	var v: Vector3 = f[2]
	var n: Vector3 = f[3]
	var mid: float = float(f[4]) * 0.5
	var at := func(s: float, t: float, d: float) -> Vector3: return o + u * (mid + s) + v * t + n * d
	var spring := 1.78 - 0.41
	if hv:
		var g: SurfaceTool = k.st("gilt")
		var rr := 0.47
		var stop := acos(0.15 / rr)
		for sd: float in [-1.0, 1.0]:
			var pts := [at.call(sd * rr, 0.08, 0.06), at.call(sd * rr, spring, 0.06)]
			for i in range(1, 9):
				var a := lerpf(0.0, stop, i / 8.0)
				pts.append(at.call(sd * rr * cos(a), spring + rr * sin(a), 0.06))
			k.tube(g, pts, 0.028, GOLD, 8)
			k.blob(g, pts[pts.size() - 1], Vector3.ONE * 0.045, GOLD, 6, 10)
	else:
		var hs: SurfaceTool = k.st("horn")
		for sd: float in [-1.0, 1.0]:
			var root: Vector3 = at.call(sd * 0.52, 0.02, 0.1)
			var ctl := [Vector3.ZERO, (at.call(sd * 0.55, 1.0, 0.12) as Vector3) - root, (at.call(sd * 0.5, 1.95, 0.15) as Vector3) - root, (at.call(sd * 0.2, 1.72, 0.17) as Vector3) - root]
			_bone_curve(hs, root, ctl, 0.08, 22, 12)


# Over the smock's two windows (faces 2 and 6): a small winged halo, or a skull keystone, on the boards.
static func _smock_window(k, i: int, hv: bool) -> void:
	var a0 := _oc(1.6, i, 2.0)
	var a1 := _oc(1.6, i + 1, 2.0)
	var b0 := _oc(1.28, i, 4.62)
	var b1 := _oc(1.28, i + 1, 4.62)
	var u := (a0 - a1).normalized()
	var mb := (a0 + a1) * 0.5
	var mt := (b0 + b1) * 0.5
	var v := (mt - mb).normalized()
	var out := u.cross(v).normalized()
	if hv:
		HH._winged_halo(k, mb.lerp(mt, 0.835) + out * 0.05, out, 0.42)
	else:
		load("res://scripts/crooked_crypt.gd")._skull(k.st("horn"), mb.lerp(mt, 0.85) + out * 0.02, out, 0.75, BONE, i % 2)
