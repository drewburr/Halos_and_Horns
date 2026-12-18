# Heavenly / Hellish Watermill (holy_houses.gd calls build() and adjust(); see its header for the API).
# Base: medieval/building_watermill_blue (refined_village_b.gd `_watermill`): a stone storey (x +-2.62, z -0.5..2.68,
# to 2.9) with a round-headed door in its right wall (x = 2.62, z 1.08), two framed storeys over it (jetty beam at
# 4.95, wall plate 7.05), a stair up the front left to the upper door, a slate roof with its ridge along x (y 9.2,
# z 1.42; eaves 7.2 at z 3.66 and -0.82), bargeboards and finial posts at the gables (x +-2.98), a dormer front and
# back, and at the back an overshot wheel (axle along z at x 0, y 3.65; rims at z -2.95 and -1.02, radius 3.12) on a
# stone pier (z -3.08..-3.708). Building space = the builder's (the fit leaves it as it is).
#
# adjust() recolours the wheel (its rims, arms, buckets and sole are told apart per triangle in m_lumber):
#   heaven: white rims, gold arms, white buckets going gold at their lips; the iron hub and axle gilded;
#   hell:   charred rims and sole, bone arms (spokes) and bone buckets (paddles); the hub stays iron.
# build():
#   heaven: gilt halo bands round both faces of the wheel, gilt sun rays laid on the arms, a sunburst with a halo on
#           the pier where the axle ends; a race of glowing water under the wheel between marble kerbs; feathered
#           gilt wings hanging from every bargeboard (white ones on the golden roof), halo finials on the gable posts
#           and dormers, gilt cresting on the ridge, winged halos in both gables, over the upper door and over the
#           side door (with a gilt arch round it), gilt bands along the jetty and the stone storey's coping.
#   hell:   iron straps round the wheel's faces, bone claws out of its rims, an iron boss on the pier with a skull and
#           an ember ring; a race of lava under the wheel between basalt kerbs; great bone horns grown out of the
#           verges at both gables and spurs lower down, iron spikes on the gable posts and dormers, a vertebra ridge,
#           horned skulls on the gables' king posts, a skull over the upper door, tusks up the side door with a skull
#           keystone, an iron chain swagged along the jetty. (Glass glows warm or ember from the core.)
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")
const CC = preload("res://scripts/crooked_crypt.gd")

const WC := Vector3(0, 3.65, 0)        # the wheel's middle (x, y)
const WZ0 := -2.95                     # its rims (z)
const WZ1 := -1.02
const RI := 2.78                       # the sole (inner edge of the felloes)
const RF := 2.93                       # the felloes' middle
const PZ0 := -3.708                    # the pier's back face
const PZ1 := -3.08                     # its front face
const YR := 9.2                        # the ridge
const ZR := 1.42
const SLOPE := 2.0 / 2.24
const XB := 3.005                      # the bargeboards' outer face (|x|)
const DOOR := Vector3(2.62, 0.0, 1.08) # the side door: wall face x, its middle z (0.95 wide, round head, 2.0 high)

const GOLD := Color(0.96, 0.8, 0.42)
const WHITE := Color(0.97, 0.96, 0.92)
const BONE := Color(0.86, 0.8, 0.68)
const BONE_TIP := Color(0.2, 0.15, 0.12)
const IRON := Color(0.13, 0.11, 0.1)

static var _adj := {}
static var _own := {}


static func build(k, hv: bool, look: int) -> void:
	if hv:
		_holy_wheel(k)
		_holy_roof(k, look)
		_holy_walls(k)
	else:
		_hell_wheel(k, look)
		_hell_roof(k)
		_hell_walls(k)
	_race(k, hv)


static func material(bucket: String) -> Material:
	if _own.has(bucket):
		return _own[bucket]
	var m: Material
	if bucket == "own_bone" or bucket == "own_skull":
		m = HH._mat("horn")
	elif bucket == "own_water":
		var w := StandardMaterial3D.new()
		w.albedo_color = Color(0.78, 0.9, 1.0)
		w.roughness = 0.08
		w.metallic_specular = 0.8
		w.emission_enabled = true
		w.emission = Color(0.6, 0.8, 1.0)
		w.emission_energy_multiplier = 0.7
		m = w
	else:   # own_gfeather (gilt) / own_wfeather (white): thin sheets, seen from both sides
		var f := StandardMaterial3D.new()
		f.vertex_color_use_as_albedo = true
		f.vertex_color_is_srgb = true
		f.albedo_color = Color.WHITE
		f.cull_mode = BaseMaterial3D.CULL_DISABLED
		f.metallic = 0.55 if bucket == "own_gfeather" else 0.0
		f.roughness = 0.32 if bucket == "own_gfeather" else 0.6
		m = f
	_own[bucket] = m
	return m


# ---------------------------------------------------------------- the base model, changed

static func adjust(root: Node3D, hv: bool, look: int) -> void:
	for mi in root.find_children("m_*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		if not (m.mesh is ArrayMesh):
			continue
		var nm := String(m.name)
		if nm == "m_lumber" or (nm == "m_iron" and hv):
			var key := "%d:%s:%s:%d" % [m.mesh.get_instance_id(), nm, hv, look]
			if not _adj.has(key):
				_adj[key] = _recoloured(m.mesh, nm, hv, look)
			m.mesh = _adj[key]


# Which part of the wheel a triangle (its centroid) belongs to: "" not the wheel, "hub", "arm", "felloe", "sole",
# "bucket".
static func _part(c: Vector3) -> String:
	if c.z < WZ0 - 0.2 or c.z > WZ1 + 0.2:
		return ""
	var r := Vector2(c.x - WC.x, c.y - WC.y).length()
	if r > 3.2:
		return ""
	if r < 0.42:
		return "hub"
	if absf(c.z - WZ0) < 0.09 or absf(c.z - WZ1) < 0.09:
		return "felloe" if r > 2.76 else "arm"
	if c.z < WZ0 or c.z > WZ1:
		return ""
	return "sole" if r < 2.79 else "bucket"


static func _wheel_col(part: String, r: float, src: Color, hv: bool, look: int) -> Color:
	var base: Color
	match part:
		"felloe":
			base = Color(0.95, 0.93, 0.88) if hv else (Color(0.1, 0.07, 0.06) if look == 0 else Color(0.15, 0.075, 0.055))
		"arm":
			base = GOLD if hv else BONE
		"sole":
			base = Color(0.86, 0.8, 0.68) if hv else Color(0.05, 0.035, 0.03)
		"bucket":
			if hv:
				base = WHITE.lerp(GOLD, smoothstep(2.98, 3.1, r))
			else:
				base = Color(0.8, 0.74, 0.62).lerp(Color(0.35, 0.27, 0.2), smoothstep(3.0, 3.12, r))
		_:
			return src
	var f := clampf(0.9 + (src.get_luminance() - 0.4) * 0.5, 0.8, 1.08)
	return Color(minf(base.r * f, 1.0), minf(base.g * f, 1.0), minf(base.b * f, 1.0), src.a)


static func _recoloured(src: ArrayMesh, nm: String, hv: bool, look: int) -> ArrayMesh:
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if arrays[Mesh.ARRAY_COLOR] != null:
			var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			var idx = arrays[Mesh.ARRAY_INDEX]
			if idx == null:
				idx = PackedInt32Array(range(verts.size()))
			var done := {}
			for t in range(0, (idx as PackedInt32Array).size(), 3):
				var c := (verts[idx[t]] + verts[idx[t + 1]] + verts[idx[t + 2]]) / 3.0
				var part := _part(c)
				if part == "":
					continue
				for q in 3:
					var vi: int = idx[t + q]
					if done.has(vi):
						continue
					done[vi] = true
					if nm == "m_iron":
						if part == "hub" or Vector2(verts[vi].x - WC.x, verts[vi].y - WC.y).length() < 0.42:
							var f := clampf(0.85 + cols[vi].get_luminance() * 0.4, 0.85, 1.1)
							cols[vi] = Color(minf(GOLD.r * f, 1.0), minf(GOLD.g * f, 1.0), minf(GOLD.b * f, 1.0), cols[vi].a)
					else:
						var p := verts[vi]
						cols[vi] = _wheel_col(part, Vector2(p.x - WC.x, p.y - WC.y).length(), cols[vi], hv, look)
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


# ---------------------------------------------------------------- the wheel

# A ring along the felloes' 20-sided polygon at radius r, on the outer face of rim z (out: -1 the back, +1 the front).
static func _rim_ring(k, s: SurfaceTool, r: float, z: float, rad: float, col: Color) -> void:
	var pts := []
	for i in 20:
		var a := TAU * i / 20.0
		pts.append(WC + Vector3(cos(a) * r, sin(a) * r, z))
	k.grp(s)
	k.tube(s, pts, rad, col, 6, false, true)


static func _holy_wheel(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	for e: Array in [[WZ0, -1.0], [WZ1, 1.0]]:
		var zf: float = float(e[0]) + float(e[1]) * (0.05 + 0.026)
		for r: float in [2.88, 3.03]:
			_rim_ring(k, g, r, zf, 0.021, GOLD)
		# sun rays laid on the arms' outer faces: broad at the hub, to a point at the rim
		var zr: float = float(e[0]) + float(e[1]) * 0.082
		for i in 8:
			var a := TAU * i / 8.0 + 0.2
			var d := Vector3(cos(a), sin(a), 0)
			var sd := Vector3(-sin(a), cos(a), 0)
			var n := Vector3(0, 0, float(e[1]))
			var b0 := WC + d * 0.45 + Vector3(0, 0, zr)
			var tip := WC + d * 2.72 + Vector3(0, 0, zr)
			var corners := [b0 + sd * 0.05, b0 + n * 0.012, b0 - sd * 0.05, b0 - n * 0.002]
			k.grp(g)
			for q in 4:
				var p0: Vector3 = corners[q]
				var p1: Vector3 = corners[(q + 1) % 4]
				k.tri(g, p0, p1, tip, GOLD, (p0 + p1) * 0.5 - b0 - d * 0.01)
			k.tri(g, corners[0], corners[1], corners[2], GOLD, -d)
			k.tri(g, corners[0], corners[2], corners[3], GOLD, -d)
	_sunburst(k)


# A gilt sun on the pier's back face where the axle ends: a boss, twelve rays, the long ones holding a halo.
static func _sunburst(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var n := Vector3.FORWARD
	var c := Vector3(WC.x, WC.y, PZ0 - 0.004)
	var axis := Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.2, 0.0, null, true], [0.21, 0.025, null, true], [0.17, 0.06], [0.1, 0.09], [0.05, 0.11], [0.0, 0.12]], 24, c, Callable(), axis)
	for j in 12:
		var a := TAU * (j + 0.5) / 12.0
		var d := Vector3(cos(a), sin(a), 0)
		var sd := Vector3(-sin(a), cos(a), 0)
		var ln := 0.56 if j % 2 == 0 else 0.38
		var b0 := c + d * 0.16 + n * 0.035
		var tip := c + d * ln + n * 0.035
		var w := 0.045 if j % 2 == 0 else 0.035
		var corners := [b0 + sd * w, b0 + n * 0.025, b0 - sd * w, b0 - n * 0.02]
		k.grp(g)
		for q in 4:
			var p0: Vector3 = corners[q]
			var p1: Vector3 = corners[(q + 1) % 4]
			k.tri(g, p0, p1, tip, GOLD, (p0 + p1) * 0.5 - b0 + d * 0.01)
	k.torus(g, c + n * 0.035, n, 0.565, 0.02, GOLD, 40, 6)


static func _hell_wheel(k, look: int) -> void:
	var s: SurfaceTool = k.st("iron")
	for e: Array in [[WZ0, -1.0], [WZ1, 1.0]]:
		_rim_ring(k, s, RF, float(e[0]) + float(e[1]) * (0.05 + 0.029), 0.026, IRON)
	# bone claws out of the felloes' outer faces, raking back against the turn
	var hs: SurfaceTool = k.st("horn")
	for e: Array in [[WZ0, 0], [WZ1, 2]]:
		for q in 5:
			var i: int = int(e[1]) + 4 * q
			var a := TAU * (i + 0.5) / 20.0
			var d := Vector3(cos(a), sin(a), 0)
			var t := Vector3(-sin(a), cos(a), 0)
			var root := WC + d * 3.05 + Vector3(0, 0, float(e[0]))
			_bone_curve(hs, root, [Vector3.ZERO, d * 0.18, d * 0.34 + t * 0.1, d * 0.42 + t * 0.3], 0.065, 8, 7)
	# the pier: an iron boss where the axle ends, a skull on it, an ember ring round it, four spikes
	var n := Vector3.FORWARD
	var c := Vector3(WC.x, WC.y, PZ0 - 0.004)
	var axis := Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP)
	k.lathe(s, [[0.0, 0.0, IRON], [0.27, 0.0, null, true], [0.28, 0.025, null, true], [0.245, 0.055], [0.0, 0.06]], 24, c, Callable(), axis)
	for j in 4:
		var a := PI * 0.25 + PI * 0.5 * j
		var d := Vector3(cos(a), sin(a), 0)
		var bas := Basis(n, d, n.cross(d))
		k.lathe(s, [[0.0, 0.0, IRON], [0.045, 0.0, null, true], [0.033, 0.09], [0.0, 0.3]], 8, c + d * 0.24 + n * 0.03, Callable(), bas)
	k.torus(k.st("ember"), c + n * 0.022, n, 0.32, 0.024, Color(1, 0.45, 0.15), 32, 6)
	CC._skull(k.st("own_skull"), c + n * 0.06, n, 0.8, BONE, look)


# ---------------------------------------------------------------- the race under the wheel

# A shallow channel between the pier and the mill, across the whole wheel: glowing water (heaven) or lava (hell)
# between kerbs (white marble or black basalt).
static func _race(k, hv: bool) -> void:
	var x0 := -3.2
	var x1 := 3.2
	var za := -3.0
	var zb := -0.995
	var y := 0.04
	var w: SurfaceTool = k.st("own_water" if hv else "lava")
	var col := Color(0.8, 0.9, 1.0) if hv else Color(1.0, 0.35, 0.08)
	k.quad(w, Vector3(x0, y, za), Vector3(x1, y, za), Vector3(x1, y, zb), Vector3(x0, y, zb), col, Vector3.UP)
	var p: SurfaceTool = k.st("paint")
	var kc := Color(0.93, 0.92, 0.89) if hv else Color(0.1, 0.085, 0.08)
	for z: float in [za - 0.04, zb + 0.04]:
		k.cbox(p, Vector3(0, 0.045, z), Vector3(x1 - x0 + 0.16, 0.13, 0.07), 0.015, kc)
	for x: float in [x0 - 0.04, x1 + 0.04]:
		k.cbox(p, Vector3(x, 0.04, (za + zb) * 0.5), Vector3(0.07, 0.12, zb - za + 0.02), 0.015, kc.darkened(0.04))


# ---------------------------------------------------------------- the roof

# A point on gable sx's bargeboard (its outer face, +o out of it): t 0 at the ridge .. 1 at the eave on rake sz.
static func _verge(sx: float, sz: float, t: float, o: float) -> Vector3:
	return Vector3(sx * (XB + o), YR - 2.0 * t, ZR + sz * 2.18 * t)


static func _holy_roof(k, look: int) -> void:
	var fb := "own_gfeather" if look == 0 else "own_wfeather"
	var body := GOLD if look == 0 else WHITE
	var tip := Color(1.0, 0.93, 0.72) if look == 0 else GOLD
	var shaft := Color(0.82, 0.6, 0.26) if look == 0 else Color(0.9, 0.72, 0.36)
	var s: SurfaceTool = k.st(fb)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var d := Vector3(0, -2.0, sz * 2.18).normalized()       # down the rake
			var pd := Vector3(0, -0.737, -sz * 0.676).normalized()  # square to it, downward
			var X := Vector3(sx, 0, 0)
			# a wing hanging from the board: nine long flight feathers sweeping toward the eave, coverts over their roots
			for j in 9:
				var f := j / 8.0
				var sw := deg_to_rad(lerpf(30.0, 62.0, f))
				var dir := (pd * cos(sw) + d * sin(sw)).normalized()
				var root := _verge(sx, sz, lerpf(0.07, 0.9, f), 0.005 + 0.008 * (j % 2)) - pd * 0.02
				_feather(s, root, dir, X, lerpf(0.4, 0.72, pow(f, 0.9)), lerpf(0.15, 0.19, f), body, tip, shaft)
			for j in 9:
				var f := (j + 0.5) / 9.0
				var sw := deg_to_rad(lerpf(35.0, 60.0, f))
				var dir := (pd * cos(sw) + d * sin(sw)).normalized()
				var root := _verge(sx, sz, lerpf(0.05, 0.92, f), 0.021 + 0.008 * (j % 2)) + pd * 0.03
				_feather(s, root, dir, X, 0.26, 0.15, body.lerp(WHITE, 0.25), body, shaft)
		HH._finial(k, Vector3(sx * 2.98, 9.355, ZR), 0.8)
	HH._ridge(k, Vector3(-2.55, 9.265, ZR), Vector3(2.55, 9.265, ZR), 0.55, true)
	for z: float in [3.06, -0.22]:
		HH._finial(k, Vector3(0, 9.14, z), 0.5)


# One feather flat in the plane square to `x_out`: root, pointing `dir`, ln long, w wide (square at the root, a
# rounded tip), its shaft standing a few mm proud; body colour going to `tip` over its last part.
static func _feather(s: SurfaceTool, root: Vector3, dir: Vector3, x_out: Vector3, ln: float, w: float, body: Color, tip: Color, shaft: Color) -> void:
	var across := x_out.cross(dir).normalized()
	var st := [0.0, 0.35, 0.65, 0.85, 0.95, 1.0]
	var hw := [0.5, 0.5, 0.45, 0.33, 0.17, 0.0]
	var rows := []
	for i in st.size():
		var u: float = st[i]
		var c := root + dir * (u * ln)
		var h: float = float(hw[i]) * w
		var t := smoothstep(0.55, 1.0, u)
		var vb := body.lerp(tip, t)
		var pts := [c - across * h, c + x_out * 0.004 * (1.0 - u), c + across * h]
		var cols := [vb.darkened(0.05), shaft.lerp(tip, t * 0.6), vb.darkened(0.05)]
		rows.append([pts, cols])
	for i in rows.size() - 1:
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		for q in 2:
			_tri_c(s, a[0][q], a[0][q + 1], b[0][q + 1], a[1][q], a[1][q + 1], b[1][q + 1], x_out)
			if (b[0][q] as Vector3).distance_to(b[0][q + 1]) > 0.0005:
				_tri_c(s, a[0][q], b[0][q + 1], b[0][q], a[1][q], b[1][q + 1], b[1][q], x_out)


static func _tri_c(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color, out: Vector3) -> void:
	if (b - a).cross(c - a).dot(out) > 0.0:   # (wound like the Kit's: facing out)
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


static func _hell_roof(k) -> void:
	var hs: SurfaceTool = k.st("horn")
	for sx: float in [-1.0, 1.0]:
		var X := Vector3(sx, 0, 0)
		for sz: float in [-1.0, 1.0]:
			var Z := Vector3(0, 0, sz)
			# a great horn out of the verge under the ridge, sweeping out, up and toward its own eave
			var root := _verge(sx, sz, 0.22, -0.03)
			_bone_curve(hs, root, [Vector3.ZERO, X * 0.32 + Z * 0.04, X * 0.62 + Vector3.UP * 0.36 + Z * 0.3, X * 0.6 + Vector3.UP * 0.98 + Z * 0.55], 0.1, 18, 12)
			# a spur lower down the board
			var r2 := _verge(sx, sz, 0.62, -0.03)
			_bone_curve(hs, r2, [Vector3.ZERO, X * 0.16, X * 0.3 + Vector3.UP * 0.12 + Z * 0.06, X * 0.34 + Vector3.UP * 0.4 + Z * 0.14], 0.06, 9, 8)
		_iron_spike(k, Vector3(sx * 2.98, 9.355, ZR), 0.6)
	for z: float in [3.06, -0.22]:
		_iron_spike(k, Vector3(0, 9.14, z), 0.42)
	# the vertebra ridge: a row of bone centra along the roll, a spine raking up out of each
	var bs: SurfaceTool = k.st("own_bone")
	for i in 11:
		var x := lerpf(-2.45, 2.45, i / 10.0)
		k.blob(bs, Vector3(x, 9.3, ZR), Vector3(0.12, 0.08, 0.1), BONE.darkened(0.04 * (i % 2)), 5, 10)
		var pts := [Vector3(x, 9.3, ZR), Vector3(x + 0.01, 9.35, ZR), Vector3(x + 0.05, 9.5, ZR), Vector3(x + 0.11, 9.64, ZR), Vector3(x + 0.16, 9.73, ZR)]
		var radii := [0.0, 0.042, 0.032, 0.018, 0.0]
		var cols := [BONE, BONE, BONE, BONE.lerp(BONE_TIP, 0.5), BONE_TIP]
		HH._tube(hs, pts, radii, cols, 8)


# ---------------------------------------------------------------- the walls

static func _holy_walls(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	# gilt bands along the jetty beam (front and back) and round the stone storey's coping (clear of the stair)
	k.tube(g, [Vector3(-2.6, 4.95, 2.812), Vector3(2.6, 4.95, 2.812)], 0.02, GOLD, 8)
	k.tube(g, [Vector3(-2.6, 4.95, -0.632), Vector3(2.6, 4.95, -0.632)], 0.02, GOLD, 8)
	var yc := 2.83
	var ring := [Vector3(-1.2, yc, 2.743), Vector3(2.683, yc, 2.743), Vector3(2.683, yc, -0.563), Vector3(-2.683, yc, -0.563), Vector3(-2.683, yc, 2.743)]
	k.tube(g, ring, 0.02, GOLD, 8)
	for p: Vector3 in [ring[0], ring[4]]:
		k.blob(g, p, Vector3.ONE * 0.034, GOLD, 5, 10)
	# winged halos: over the upper door (on the jetty beam), in each gable (on the king post over the collar)
	HH._winged_halo(k, Vector3(-1.965, 4.86, 2.77), Vector3.BACK, 0.45)
	for sx: float in [-1.0, 1.0]:
		_sun_medallion(k, g, Vector3(sx * 2.735, 8.45, ZR), Vector3(sx, 0, 0))
	# the side door: a gilt arch round its head down the jambs, a winged halo over its crown
	var rr := 0.53
	var spring := 2.0 - 0.475
	for sd: float in [-1.0, 1.0]:
		var pts := [_door_at(sd * rr, 0.62, 0.05), _door_at(sd * rr, spring, 0.05)]
		for i in range(1, 9):
			var a := lerpf(0.0, PI * 0.5 - 0.12, i / 8.0)
			pts.append(_door_at(sd * rr * cos(a), spring + rr * sin(a), 0.05))
		k.tube(g, pts, 0.026, GOLD, 8)
		k.blob(g, pts[0], Vector3.ONE * 0.042, GOLD, 5, 10)
	HH._winged_halo(k, _door_at(0.0, 2.06, 0.0), Vector3.RIGHT, 0.4)


static func _door_at(s: float, y: float, d: float) -> Vector3:
	return Vector3(DOOR.x + d, y, DOOR.z - s)


static func _hell_walls(k) -> void:
	var hs: SurfaceTool = k.st("horn")
	var sk: SurfaceTool = k.st("own_skull")
	# the side door: two tusks out of the wall beside the jambs, curling in over the arch; a skull keystone
	for sd: float in [-1.0, 1.0]:
		var root := _door_at(sd * 0.6, 0.78, -0.02)
		var ctl := [Vector3.ZERO, _door_at(sd * 0.63, 1.35, 0.12) - root, _door_at(sd * 0.56, 2.25, 0.15) - root, _door_at(sd * 0.2, 2.2, 0.17) - root]
		_bone_curve(hs, root, ctl, 0.075, 20, 10)
	CC._skull(sk, _door_at(0.0, 2.2, 0.0), Vector3.RIGHT, 0.75, BONE, 0)
	# a skull over the upper door, on the jetty beam
	CC._skull(sk, Vector3(-1.965, 4.95, 2.79), Vector3.BACK, 0.85, BONE, 1)
	# horned skulls on the gables' king posts, over the collar
	for sx: float in [-1.0, 1.0]:
		var o := Vector3(sx, 0, 0)
		var side := o.cross(Vector3.UP).normalized()
		var at := Vector3(sx * 2.735, 8.42, ZR)
		CC._skull(sk, at, o, 0.75, BONE, 0)
		for s: float in [-1.0, 1.0]:
			var hr := at + side * s * 0.1 + Vector3.UP * 0.08 + o * 0.03
			_bone_curve(hs, hr, [Vector3.ZERO, side * s * 0.12 + o * 0.04, side * s * 0.26 + Vector3.UP * 0.06 + o * 0.08, side * s * 0.26 + Vector3.UP * 0.3 + o * 0.1], 0.045, 9, 7)
	# an iron chain swagged along the jetty beam over the lower windows, on three eye bolts
	var ir: SurfaceTool = k.st("iron")
	var xs := [-1.3, 0.0, 1.3]
	for x: float in xs:
		k.blob(ir, Vector3(x, 4.9, 2.8), Vector3.ONE * 0.042, IRON, 5, 8)
	for i in 2:
		_chain(k, ir, Vector3(xs[i], 4.88, 2.85), Vector3(xs[i + 1], 4.88, 2.85), 0.3)


# Iron links along a hanging curve from a to b (sagging `sag` in the middle), alternately flat and edge-on.
static func _chain(k, s: SurfaceTool, a: Vector3, b: Vector3, sag: float) -> void:
	var curve := func(t: float) -> Vector3: return a.lerp(b, t) + Vector3.DOWN * (sag * 4.0 * t * (1.0 - t))
	var samples := []
	var total := 0.0
	var prev: Vector3 = curve.call(0.0)
	for i in 101:
		var p: Vector3 = curve.call(i / 100.0)
		total += p.distance_to(prev)
		samples.append([total, p])
		prev = p
	var step := 0.085
	var n := int(total / step)
	var j := 0
	for li in n + 1:
		var want := li * total / n
		while j < samples.size() - 2 and float(samples[j + 1][0]) < want:
			j += 1
		var p0: Vector3 = samples[j][1]
		var p1: Vector3 = samples[j + 1][1]
		var tan := (p1 - p0).normalized()
		var axis := Vector3.BACK if li % 2 == 0 else tan.cross(Vector3.BACK).normalized()
		k.torus(s, p0, axis, 0.046, 0.012, IRON, 8, 4)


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


# An iron spike with a glowing ember bead at its collar (the core's, without its little horns: the verges have theirs).
static func _iron_spike(k, top: Vector3, sc: float) -> void:
	k.lathe(k.st("iron"), [[0.0, 0.0, IRON], [0.16 * sc, 0.0], [0.12 * sc, 0.1 * sc, null, true], [0.06 * sc, 0.2 * sc], [0.0, 1.15 * sc]], 8, top)
	k.blob(k.st("ember"), top + Vector3.UP * 0.2 * sc, Vector3(0.1, 0.07, 0.1) * sc, Color(1, 0.5, 0.2), 5, 10)


# A gilt sun on a gable's king post: a boss, eight rays, a halo held on the long ones.
static func _sun_medallion(k, g: SurfaceTool, at: Vector3, out: Vector3) -> void:
	var c := at + out * 0.004
	var u := Vector3.UP
	var v := out.cross(u).normalized()
	k.blob(g, c + out * 0.02, Vector3.ONE * 0.075, GOLD, 5, 10)
	for j in 8:
		var a := TAU * j / 8.0
		var d := u * cos(a) + v * sin(a)
		var sd := u * -sin(a) + v * cos(a)
		var ln := 0.24 if j % 2 == 0 else 0.16
		var b0 := c + d * 0.06 + out * 0.02
		var tip := c + d * ln + out * 0.02
		var corners := [b0 + sd * 0.028, b0 + out * 0.018, b0 - sd * 0.028, b0 - out * 0.016]
		k.grp(g)
		for q in 4:
			var p0: Vector3 = corners[q]
			var p1: Vector3 = corners[(q + 1) % 4]
			k.tri(g, p0, p1, tip, GOLD, (p0 + p1) * 0.5 - b0 + d * 0.01)
	k.torus(g, c + out * 0.02, out, 0.245, 0.016, GOLD, 28, 5)
