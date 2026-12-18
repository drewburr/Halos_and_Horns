# Heavenly / Hellish Tavern (base medieval/building_tavern_blue: refined_village_a.gd `_tavern`, "the great tun": a stone
# undercroft with barred cellar lights and steps up to the door, a framed and plastered ground floor, a deck on which a
# giant cask lies along z on oak saddles, its tap low in the front head dripping to the ground, a shingled lean-to on
# the right with casks and logs under it, a little cask hung from an iron bracket on its front post as the sign).
# Third pass (note #25, Dec 18), rebuilt from an empty file. One inn, two fates:
#   heaven: the inn at Heaven's gate, where every traveller is welcome and the tun holds ambrosia. A painted sign (a
#     golden goblet under a halo) on the bracket, a garland of leaves and white roses swagged along the deck over the
#     door, brass lanterns either side of it, a mat on the landing, brass handrails up the swept steps; window boxes of
#     white roses and ivy, blue shutters at the side and back windows; a wreath of vine leaves and golden grapes round
#     the tun's boss, doves on its crown; the tap's slow drip of ambrosia caught in a silver pail; under the lean-to a
#     table laid with gilt goblets, a jug of mead and a loaf, a white rose climbing its post; at the back a vine of
#     golden grapes trained along the wall from its tub; white roses in stone troughs at the foot of the undercroft.
#   hell: a dive where the damned drink what the tun has turned to. The tun is rotting: staves sprung from its head,
#     dark wet streaks down it, a band burst and peeling, bracket fungus in clusters, the drip pooling below, ravens on
#     its crown. The sign hangs by one chain, split; the garland is dead and fallen at one end; one lantern hangs askew,
#     the other is gone but for its bracket; the handrail is broken, tankards and a jug smashed on the steps; windows
#     boarded or a shutter hanging off its hinge, cobwebs; under the lean-to the table is kicked over, a stool broken,
#     a skull drunk from as a tankard; a dead bramble up the post, a dead vine on the back wall, eyes in the cellar.
# Everything is placed in the builder's own (raw) coordinates and mapped onto the fitted model by F(). Anything resting
# on a face stands 5 mm or more off it.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const GOLD := Color(0.96, 0.8, 0.42)

# the builder's numbers (refined_village_a.gd _tavern)
const FY := 1.15            # the undercroft's top, the ground floor's foot
const ZT := 2.31            # the front wall's timber faces (plaster 2.25)
const XL := -3.01           # the left wall's timber faces (plaster -2.95)
const ZB := -2.46           # the back wall's timber faces (plaster -2.4)
const DECK_Z := 2.4         # the deck's front face (y 3.45..3.6)
const TC := Vector3(-0.8, 5.88, -0.15)   # the tun: its middle, length, radii (belly, heads)
const TL := 5.5
const RMID := 2.42
const REND := 2.2
const HZ := 2.48            # the front head's boards
const BANDS := [-1.55, 0.9] # the tun's iron bands (0.55 wide)
const BP := Vector3(3.3, 3.75, 2.42)   # the sign bracket's root on the lean-to's front post
const POST := Vector2(3.3, 2.42)       # the lean-to's front post (0.18 square)
const PAIL := Vector3(-2.09, 0.0, 3.38)   # where the tap's drips land

const ALONG_Z := Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0))


static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * 1.001425 - 0.010014, p.y * 1.008699, p.z * 1.003011 - 0.015045)


static var _own := {}
static var _cache := {}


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
		"own_stone_holy":
			m = HH.cond_mat(RV._mat("stone"), -1.0)
		"own_stone_hell":
			m = HH.cond_mat(RV._mat("stone"), 1.0)
		"own_glow_holy":
			m = RM._glow(Color(1.0, 0.84, 0.58), 1.3)
		"own_glow_hell":
			m = RM._glow(Color(0.55, 0.16, 0.07), 0.55)
		"own_wet":
			var s := StandardMaterial3D.new()
			s.vertex_color_use_as_albedo = true
			s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			s.roughness = 0.08
			s.metallic = 0.2
			m = s
		"own_metal":
			m = RM._paint(Color.WHITE, 0.3, 0.6)
		_:
			m = RM._paint(Color.WHITE, 0.8, 0.0)
	_own[bucket] = m
	return m


static func _colors(hv: bool, look: int) -> Dictionary:
	if hv:
		return {
			"paint": [Color(0.3, 0.45, 0.78), Color(0.36, 0.5, 0.8)][look],
			"white": Color(0.96, 0.96, 0.94),
			"petal": Color(0.99, 0.98, 0.95),
			"cream": Color(0.98, 0.93, 0.78),
			"leaf": Color(0.27, 0.5, 0.22),
			"leaf2": Color(0.34, 0.58, 0.27),
			"ivy": Color(0.2, 0.4, 0.2),
			"soil": Color(0.3, 0.21, 0.14),
			"grape": Color(0.95, 0.82, 0.45),
			"wood": [Color(0.8, 0.65, 0.42), Color(0.9, 0.86, 0.78)][look],
			"blue": Color(0.45, 0.62, 0.95),
			"silver": Color(0.86, 0.87, 0.9),
			"metal": GOLD,
		}
	return {
		"board": [Color(0.32, 0.27, 0.22), Color(0.38, 0.3, 0.25)][look],
		"rust": Color(0.3, 0.15, 0.08),
		"iron": Color(0.12, 0.11, 0.1),
		"pewter": Color(0.36, 0.35, 0.33),
		"dead": Color(0.2, 0.14, 0.09),
		"dead2": Color(0.3, 0.2, 0.12),
		"bone": Color(0.76, 0.69, 0.55),
		"bird": Color(0.06, 0.06, 0.075),
		"web": Color(0.8, 0.79, 0.76),
		"stone": [Color(0.33, 0.28, 0.27, 0.2), Color(0.52, 0.2, 0.15, 0.2)][look],
		"fungus": Color(0.72, 0.62, 0.42),
		"fungus2": Color(0.42, 0.3, 0.18),
		"wet": Color(0.34, 0.2, 0.05, 0.8),
		"metal": Color(0.3, 0.15, 0.08),
	}


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4420 + (0 if hv else 50) + look * 7
	var C := _colors(hv, look)
	if hv:
		_heaven(k, C, rng)
	else:
		_hell(k, C, rng)


# ================================================================ adjust: the sign's cask (and in hell its rods) taken
# away; in heaven the drips end in the pail (the drops under its rim and the splash cut).

static func adjust(root: Node3D, hv: bool, _look: int) -> void:
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		match String(mi.name):
			"Oak", "Planks", "Iron", "Stone":
				if mi.mesh is ArrayMesh:
					mi.mesh = _cut(mi.mesh, hv, false)
			"Beer":
				if hv and mi.mesh is ArrayMesh:
					mi.mesh = _cut(mi.mesh, hv, true)


static func _in(p: Vector3, lo: Vector3, hi: Vector3) -> bool:
	return p.x >= lo.x and p.x <= hi.x and p.y >= lo.y and p.y <= hi.y and p.z >= lo.z and p.z <= hi.z


static func _drop(t: Array, hv: bool, beer: bool) -> bool:
	if beer:
		return t[0].y < 0.27 and t[1].y < 0.27 and t[2].y < 0.27
	var boxes := [[Vector3(3.0, 2.98, 2.66), Vector3(3.6, 3.56, 3.33)]]
	if not hv:
		for z: float in [BP.z + 0.42, BP.z + 0.72]:
			boxes.append([Vector3(BP.x - 0.03, 3.4, z - 0.03), Vector3(BP.x + 0.03, 3.8, z + 0.03)])
	for bx: Array in boxes:
		if _in(t[0], bx[0], bx[1]) and _in(t[1], bx[0], bx[1]) and _in(t[2], bx[0], bx[1]):
			return true
	return false


static func _cut(src: ArrayMesh, hv: bool, beer: bool) -> ArrayMesh:
	var key := "%d:%s" % [src.get_instance_id(), hv]
	if _cache.has(key):
		return _cache[key]
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var idx := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] != null and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0:
			idx = arrays[Mesh.ARRAY_INDEX]
		else:
			for i in verts.size():
				idx.append(i)
		var ni := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			if not _drop([verts[idx[t]], verts[idx[t + 1]], verts[idx[t + 2]]], hv, beer):
				ni.append(idx[t])
				ni.append(idx[t + 1])
				ni.append(idx[t + 2])
		if ni.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = ni
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(out.get_surface_count() - 1, src.surface_get_material(si))
		out.surface_set_name(out.get_surface_count() - 1, src.surface_get_name(si))
	_cache[key] = out
	return out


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


static func _lathe(k, st: SurfaceTool, prof: Array, n: int, at: Vector3, bas := Basis()) -> void:
	k.lathe(st, prof, n, F(at), Callable(), bas)


static func _axis(ax: Vector3) -> Basis:
	ax = ax.normalized()
	var x := ax.cross(Vector3.FORWARD if absf(ax.z) < 0.9 else Vector3.RIGHT).normalized()
	return Basis(x, ax, x.cross(ax))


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


# A small white rose: a rumpled ball of petals with a cream heart, facing out.
static func _bloom(k, c: Vector3, out: Vector3, r: float, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("paint")
	_blob(k, st, c, Vector3(r, r * 0.85, r), C["petal"], 4, 8, 0.22)
	_blob(k, st, c + out * r * 0.6 + Vector3.UP * r * 0.15, Vector3.ONE * r * 0.5, C["cream"], 3, 6, 0.2)


# A perching bird (a dove, or a raven), feet at `feet`, facing `face` (level), scale sc.
static func _bird(k, feet: Vector3, face: Vector3, sc: float, col: Color, beak: Color, eye: Color, leg: Color, raven := false) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var st: SurfaceTool = k.st("paint")
	var est: SurfaceTool = k.st("ember") if raven else st
	var f := Vector3(face.x, 0, face.z).normalized()
	var s := Vector3.UP.cross(f).normalized()
	var bf := (f * cos(0.3) + Vector3.UP * sin(0.3)).normalized()
	var bu := bf.cross(s).normalized()
	if bu.y < 0.0:
		bu = -bu
	var c := feet + Vector3.UP * 0.085 * sc
	CH._ell(k, st, F(c), Basis(bf, bu, s), Vector3(0.11, 0.07, 0.066) * sc, col, 7, 14)
	var head := c + f * 0.1 * sc + Vector3.UP * 0.075 * sc
	k.blob(st, F(head), Vector3.ONE * (0.05 if raven else 0.046) * sc, col, 7, 12)
	if raven:
		k.blob(st, F(head - Vector3.UP * 0.035 * sc + f * 0.005 * sc), Vector3(0.04, 0.035, 0.04) * sc, col, 5, 10, 0.3)
	k.lathe(st, [[0.0, -0.004, beak], [0.017 * sc, 0.0], [0.0, (0.085 if raven else 0.05) * sc]], 8, F(head + f * 0.034 * sc - Vector3.UP * 0.004 * sc), Callable(), _axis(f + Vector3.DOWN * (0.18 if raven else 0.1)))
	for sg: float in [-1.0, 1.0]:
		k.blob(est, F(head + f * 0.022 * sc + s * sg * 0.041 * sc + Vector3.UP * 0.012 * sc), Vector3.ONE * 0.0085 * sc, eye, 4, 8)
	var td := (-f * cos(0.32) - Vector3.UP * sin(0.32)).normalized()
	CH._ell(k, st, F(c + td * 0.15 * sc), Basis(td, td.cross(s).normalized(), s), Vector3(0.1, 0.012, 0.045 if raven else 0.04) * sc, col.darkened(0.06), 4, 10)
	for sg: float in [-1.0, 1.0]:
		var wd := (bf * cos(0.25) - Vector3.UP * sin(0.25)).normalized()
		var ws := s * sg
		CH._ell(k, st, F(c + ws * 0.048 * sc + Vector3.UP * 0.012 * sc - bf * 0.03 * sc), Basis(wd, wd.cross(ws).normalized(), ws), Vector3(0.115, 0.047, 0.016) * sc, col.darkened(0.08), 5, 12)
		var hip := c - Vector3.UP * 0.05 * sc + s * sg * 0.022 * sc
		var ft := feet + s * sg * 0.022 * sc + Vector3.UP * 0.006
		k.bar(st, F(hip), F(ft), 0.0055 * sc, leg, 5)
		for t: float in [-0.5, 0.0, 0.5]:
			k.bar(st, F(ft), F(ft + f.rotated(Vector3.UP, t) * 0.035 * sc - Vector3.UP * 0.002), 0.0035 * sc, leg, 4)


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


static func _cobweb(k, corner: Vector3, da: Vector3, db: Vector3, L: float, col: Color) -> void:
	var st: SurfaceTool = k.st("paint")
	for i in 5:
		var d := da.slerp(db, float(i) / 4.0)
		_bar(k, st, corner, corner + d * L * (1.0 if i > 0 and i < 4 else 0.8), 0.0017, col, 3)
	for ring in 3:
		var rr := L * (0.3 + 0.24 * ring)
		var pts := []
		for i in 9:
			var t := lerpf(0.06, 0.94, float(i) / 8.0)
			pts.append(corner + da.slerp(db, t) * rr * (1.0 - 0.12 * sin(t * PI)))
		_tube(k, st, pts, 0.0014, col, 3)


# A shutter folded back flat on a wall (frame T: x 0 at the hinge, z out of the timber faces); broken: boards short.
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
	for yy: float in [y0 + 0.13, y1 - 0.13]:
		_lb(k, st, T, Vector3(w * 0.5, yy, 0.034), Vector3(w - 0.04, 0.08, 0.018), col.darkened(0.06), true)
		_lb(k, ms, T, Vector3(w * 0.32, yy, 0.0445), Vector3(w * 0.6, 0.032, 0.005), C["metal"], false, 0.0015)
		k.bar(ms, F(T * Vector3(-0.004, yy - 0.035, 0.02)), F(T * Vector3(-0.004, yy + 0.035, 0.02)), 0.009, C["metal"], 8)


# A window boarded up (frame T at its middle on the timber faces; half its width): two planks across its posts, a
# third crossing them in a layer of its own.
static func _boarded(k, T: Transform3D, half: float, y0: float, y1: float, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_oak_hell")
	var ir: SurfaceTool = k.st("iron")
	var out := T.basis.z.normalized()
	var len := half * 2.0 + 0.3
	for pl: Array in [[lerpf(y0, y1, 0.25), 0.05], [lerpf(y0, y1, 0.78), -0.04]]:
		var yy: float = pl[0]
		var ang: float = pl[1]
		var c := Vector3(rng.randf_range(-0.02, 0.02), yy, 0.0185)
		k.board(st, F(T * c), Vector3(len, 0.16, 0.025), (C["board"] as Color).darkened(rng.randf_range(0.0, 0.15)), T.basis * Basis(Vector3.BACK, ang), 0.005)
		for e: float in [-1.0, 1.0]:
			for q: float in [-0.045, 0.045]:
				var lp := c + Vector3(cos(ang), sin(ang), 0) * e * (len * 0.5 - 0.07) + Vector3(-sin(ang), cos(ang), 0) * q
				_nail(k, ir, T * Vector3(lp.x, lp.y, 0.031), out, C["iron"])
	var a := Vector2(-half - 0.02, y0 + 0.05)
	var b := Vector2(half + 0.02, y1 - 0.05)
	var mid := (a + b) * 0.5
	var d := (b - a).normalized()
	k.board(st, F(T * Vector3(mid.x, mid.y, 0.0465)), Vector3(a.distance_to(b) + 0.1, 0.14, 0.025), (C["board"] as Color).lightened(0.05), T.basis * Basis(Vector3.BACK, atan2(d.y, d.x)), 0.005)
	for e: float in [-1.0, 1.0]:
		var lp := mid + d * e * (a.distance_to(b) * 0.5 - 0.02)
		_nail(k, ir, T * Vector3(lp.x, lp.y, 0.0595), out, C["iron"])


static func _rubble(k, c: Vector3, r: float, C: Dictionary, rng: RandomNumberGenerator, n: int) -> void:
	var st: SurfaceTool = k.st("own_stone_hell")
	for i in n:
		var a := rng.randf() * TAU
		var dd := rng.randf_range(0.0, r)
		var s := rng.randf_range(0.05, 0.11) * (1.0 - dd / r * 0.4)
		_blob(k, st, c + Vector3(cos(a) * dd, s * 0.45 + (r - dd) * 0.2, sin(a) * dd), Vector3(s * 1.2, s * 0.8, s), C["stone"] * Color(rng.randf_range(0.8, 1.1), rng.randf_range(0.8, 1.1), rng.randf_range(0.8, 1.1), 1.0), 6, 12, 0.25)


# A climbing cane up through waypoints (raw points), wobbled a little between them.
static func _cane(rng: RandomNumberGenerator, ways: Array, wob: float) -> Array:
	var pts := [ways[0]]
	for i in range(1, ways.size()):
		var prev: Vector3 = ways[i - 1]
		var nxt: Vector3 = ways[i]
		var n := maxi(1, int(prev.distance_to(nxt) / 0.12))
		for j in n:
			var p := prev.lerp(nxt, float(j + 1) / n)
			if j < n - 1:
				p += Vector3(rng.randf_range(-wob, wob), rng.randf_range(-wob, wob) * 0.4, rng.randf_range(-wob, wob) * 0.3)
			pts.append(p)
	return pts


# A helix of points round the lean-to's front post, from y0 to y1, r out from its middle.
static func _round_post(y0: float, y1: float, turns: float, r: float, a0: float) -> Array:
	var out := []
	var n := int((y1 - y0) / 0.1)
	for i in n + 1:
		var t := float(i) / n
		var a := a0 + TAU * turns * t
		out.append(Vector3(POST.x + cos(a) * r, lerpf(y0, y1, t), POST.y + sin(a) * r))
	return out


# A goblet (lathe), its foot at `at`.
static func _goblet(k, st: SurfaceTool, at: Vector3, col: Color, sc := 1.0) -> void:
	_lathe(k, st, [[0.0, 0.0, col], [0.034 * sc, 0.0], [0.03 * sc, 0.008 * sc, null, true], [0.008 * sc, 0.02 * sc], [0.007 * sc, 0.06 * sc],
			[0.012 * sc, 0.07 * sc, null, true], [0.036 * sc, 0.1 * sc], [0.04 * sc, 0.13 * sc], [0.036 * sc, 0.128 * sc, null, true], [0.0, 0.08 * sc]], 12, at)


# A tankard (pewter or wood) standing at `at` along ax, a handle on its side s.
static func _tankard(k, st: SurfaceTool, at: Vector3, ax: Vector3, col: Color, dent := 0.0) -> void:
	var B := _axis(ax)
	_lathe(k, st, [[0.0, 0.0, col], [0.045, 0.0], [0.045 - dent, 0.06], [0.042, 0.12], [0.036, 0.12, null, true], [0.034, 0.02, col.darkened(0.5)], [0.0, 0.02]], 10, at, B)
	var hx := B.x.normalized()
	_tube(k, st, [at + B * Vector3(0.044, 0.03, 0), at + B * Vector3(0.075, 0.04, 0), at + B * Vector3(0.075, 0.09, 0), at + B * Vector3(0.042, 0.1, 0)], 0.007, col.darkened(0.1), 5)


# A wet streak down a face (out its normal): from top, `len` down, tapering, fading.
static func _streak(k, top: Vector3, out: Vector3, len: float, w: float, col: Color, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_wet")
	var side := Vector3.UP.cross(out).normalized()
	var n := 5
	var prev_a := top - side * w * 0.5
	var prev_b := top + side * w * 0.5
	for i in n:
		var t := float(i + 1) / n
		var c := top + Vector3.DOWN * len * t + side * rng.randf_range(-0.02, 0.02)
		var ww := w * lerpf(1.0, 0.35, t)
		var a := c - side * ww * 0.5
		var b := c + side * ww * 0.5
		var c0 := Color(col.r, col.g, col.b, col.a * (1.0 - float(i) / n))
		var c1 := Color(col.r, col.g, col.b, col.a * (1.0 - t))
		for v: Array in [[prev_a, c0], [b, c1], [a, c1], [prev_a, c0], [prev_b, c0], [b, c1]]:
			st.set_normal(out)
			st.set_color(v[1])
			st.set_uv(Vector2.ZERO)
			st.add_vertex(F(v[0]))
		prev_a = a
		prev_b = b


# A flat irregular pool on the ground (y), radius r (x) by r * sq (z), in own_wet.
static func _pool(k, c: Vector3, r: float, sq: float, col: Color, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_wet")
	var n := 16
	var rim := []
	for i in n:
		var a := TAU * i / n
		rim.append(c + Vector3(cos(a) * r, 0, sin(a) * r * sq) * rng.randf_range(0.7, 1.05))
	var cc := Color(col.r, col.g, col.b, col.a)
	var ce := Color(col.r, col.g, col.b, col.a * 0.4)
	for i in n:
		# (clockwise from above: Godot's front faces)
		for v: Array in [[c, cc], [rim[(i + 1) % n], ce], [rim[i], ce]]:
			st.set_normal(Vector3.UP)
			st.set_color(v[1])
			st.set_uv(Vector2.ZERO)
			st.add_vertex(F(v[0]))


# ================================================================ heaven

static func _heaven(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	_holy_sign(k, C)
	_garland(k, C, rng, true)
	for x: float in [-1.291, -0.129]:
		_lantern(k, x, C, true)
	# the mat on the landing, the brass handrails up the steps
	_box(k, k.st("paint"), Vector3(-0.71, FY + 0.012, 2.6), Vector3(0.78, 0.012, 0.46), Color(0.74, 0.62, 0.4), Basis(), 0.004)
	_box(k, k.st("paint"), Vector3(-0.71, FY + 0.0205, 2.6), Vector3(0.62, 0.004, 0.32), Color(0.38, 0.5, 0.78), Basis(), 0.001)
	for x: float in [-1.6, 0.18]:
		_rail(k, x, C, true)
	# window boxes at the front windows, shutters at the side and back windows
	for xc: float in [-2.15, 0.65]:
		_window_box(k, _frame(Vector3(xc, 0.0, ZT), Vector3.RIGHT, Vector3.BACK), C, rng)
	for zc: float in [-1.05, 0.9]:
		for s: float in [-1.0, 1.0]:
			_shutter(k, _frame(Vector3(XL, 0.0, zc + s * 0.358), Vector3(0, 0, s), Vector3(-1, 0, 0)), 2.0, 2.75, C, true)
	for s: float in [-1.0, 1.0]:
		_shutter(k, _frame(Vector3(-0.45 + s * 0.408, 0.0, ZB), Vector3(s, 0, 0), Vector3(0, 0, -1)), 2.0, 2.75, C, true)
	# the tun: a wreath of vine and golden grapes round its boss, doves on its crown; the drip caught in a silver pail
	_wreath(k, C, rng)
	var dv := [C["white"], Color(0.86, 0.6, 0.56), Color(0.08, 0.06, 0.06)]
	_bird(k, Vector3(TC.x, _crown(1.95) + 0.004, 1.95), Vector3(0.7, 0, 0.7), 1.2, dv[0], dv[1], dv[2], dv[1])
	_bird(k, Vector3(TC.x, _crown(1.55) + 0.004, 1.55), Vector3(-0.6, 0, 0.8), 1.15, dv[0], dv[1], dv[2], dv[1])
	_pail(k, C)
	# under the lean-to: a table laid, a rose up its post
	_table(k, C)
	_post_rose(k, C, rng)
	# at the back: the vine on the wall; at the undercroft's foot: white roses in troughs
	_vine(k, C, rng, true)
	for x: float in [-2.0, 0.6]:
		_trough(k, Vector3(x, 0.0, 2.75), C, rng)


static func _rt(z: float) -> float:
	var t := (z - TC.z + TL * 0.5) / TL
	return REND + (RMID - REND) * (1.0 - pow(2.0 * t - 1.0, 2.0))


static func _crown(z: float) -> float:
	return TC.y + _rt(z)


# The sign: a painted board hung from the bracket's rods (the cask taken away in adjust), a golden goblet under a halo.
static func _holy_sign(k, C: Dictionary) -> void:
	var x := BP.x
	var g: SurfaceTool = k.st("gilt")
	var zs := [BP.z + 0.42, BP.z + 0.72]
	for z: float in zs:
		k.torus(g, F(Vector3(x, 3.445, z)), Vector3.BACK, 0.016, 0.004, GOLD, 10, 4)
		k.torus(g, F(Vector3(x, 3.415, z)), Vector3.RIGHT, 0.016, 0.004, GOLD, 10, 4)
	var c := Vector3(x, 3.19, 2.99)
	_box(k, k.st("paint"), c, Vector3(0.035, 0.42, 0.56), C["paint"], Basis(), 0.006)
	for s: float in [-1.0, 1.0]:
		var fx := x + s * (0.0175 + 0.004)
		for e: Array in [[Vector3(fx, 3.385, 2.99), Vector3(0.008, 0.022, 0.54)], [Vector3(fx, 2.995, 2.99), Vector3(0.008, 0.022, 0.54)],
				[Vector3(fx, 3.19, 2.72), Vector3(0.008, 0.37, 0.022)], [Vector3(fx, 3.19, 3.26), Vector3(0.008, 0.37, 0.022)]]:
			_box(k, g, e[0], e[1], GOLD, Basis(), 0.002)
		var ex := x + s * (0.0175 + 0.008)
		var n := Vector3(s, 0, 0)
		# the goblet: bowl, knop, stem, foot (a flat gilt plate on each face)
		_plate(k, g, [Vector3(ex, 3.22, 2.9), Vector3(ex, 3.22, 3.08), Vector3(ex, 3.16, 3.065), Vector3(ex, 3.12, 3.025), Vector3(ex, 3.11, 2.99), Vector3(ex, 3.12, 2.955), Vector3(ex, 3.16, 2.915)], 0.008, GOLD, n)
		_box(k, g, Vector3(ex, 3.08, 2.99), Vector3(0.008, 0.06, 0.018), GOLD, Basis(), 0.002)
		_plate(k, g, [Vector3(ex, 3.05, 2.99), Vector3(ex, 3.03, 3.04), Vector3(ex, 3.03, 2.94)], 0.008, GOLD, n)
		k.torus(g, F(Vector3(x + s * (0.0175 + 0.013), 3.3, 2.99)), Vector3.RIGHT, 0.05, 0.008, GOLD, 20, 5)


# The garland swagged along the deck's front face on gilt hooks (heaven: leaves and white roses, blue bows at the
# hooks); hell: dead and thorny, torn off its hooks but the first, its end lying on the ledge.
static func _garland(k, C: Dictionary, rng: RandomNumberGenerator, hv: bool) -> void:
	var st: SurfaceTool = k.st("paint")
	var hooks := [-3.02, -1.87, -0.71, 0.45, 1.4]
	var z := DECK_Z + 0.05
	var path := []
	if hv:
		for i in hooks.size() - 1:
			for j in 8:
				var t := float(j) / 8.0
				path.append(Vector3(lerpf(hooks[i], hooks[i + 1], t), 3.55 - 0.2 * sin(t * PI), z))
		path.append(Vector3(hooks[-1], 3.55, z))
		for hx: float in hooks:
			_bar(k, k.st("gilt"), Vector3(hx, 3.56, DECK_Z - 0.01), Vector3(hx, 3.56, z + 0.01), 0.006, GOLD, 5)
			for sg: float in [-1.0, 1.0]:
				_blob(k, st, Vector3(hx + sg * 0.035, 3.56, z + 0.03), Vector3(0.035, 0.022, 0.01), C["blue"], 4, 8)
				_bar(k, st, Vector3(hx, 3.55, z + 0.03), Vector3(hx + sg * 0.03, 3.46, z + 0.034), 0.008, C["blue"], 5)
	else:
		_bar(k, k.st("iron"), Vector3(hooks[0], 3.56, DECK_Z - 0.01), Vector3(hooks[0], 3.56, z + 0.01), 0.006, C["rust"], 5)
		for hx: float in hooks.slice(1, 3):
			_bar(k, k.st("iron"), Vector3(hx, 3.56, DECK_Z - 0.01), Vector3(hx, 3.53, z + 0.02), 0.006, C["rust"], 5)
		# from the first hook, down across the wall plate and onto the ledge before the door
		for j in 13:
			var t := float(j) / 12.0
			var p := Vector3(lerpf(-3.02, -1.6, t), lerpf(3.55, FY + 0.03, pow(t, 0.8)) - 0.12 * sin(t * PI), z + lerpf(0.0, 0.18, t))
			path.append(p)
	var col: Color = C["leaf"].darkened(0.25) if hv else C["dead"]
	_tube(k, st, path, 0.026, col, 6)
	for i in range(0, path.size(), 1):
		var p: Vector3 = path[i]
		for q in (3 if hv else 1):
			var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 0.6), 0.6).normalized()
			_leaf(k, st, p + Vector3(0, 0, 0.012), d, Vector3(0, 0.2, 1).normalized(), rng.randf_range(0.06, 0.08), 0.04, (C["leaf"] if q % 2 == 0 else C["leaf2"]) if hv else (C["dead2"] if q % 2 == 0 else C["dead"]))
		if hv and i % 4 == 0:
			_bloom(k, p + Vector3(0, -0.01, 0.04), Vector3.BACK, 0.032, C)
		if not hv:
			for q in 2:
				var a := rng.randf() * TAU
				var nrm := Vector3(cos(a), sin(a), 0.5).normalized()
				_lathe(k, st, [[0.004, 0.0, col], [0.0, 0.018]], 4, p + nrm * 0.022, _axis(nrm))


# A lantern on a bracket off a door post (x), hanging out over the landing. Hell (lit false for the second): rusted,
# the arm bent, askew on a chain, a dim red light, one pane out; or only its bare bent bracket.
static func _lantern(k, x: float, C: Dictionary, hv: bool, lit := true) -> void:
	var ms: SurfaceTool = k.st("gilt") if hv else k.st("iron")
	var col: Color = C["metal"]
	_box(k, ms, Vector3(x, 2.82, ZT + 0.011), Vector3(0.07, 0.2, 0.01), col)
	var tip := Vector3(x, 2.89 if hv else 2.8, ZT + 0.3)
	_bar(k, ms, Vector3(x, 2.89, ZT + 0.01), tip, 0.011, col)
	_bar(k, ms, Vector3(x, 2.74, ZT + 0.01), Vector3(x, 2.89 if hv else 2.82, ZT + 0.2), 0.008, col)
	if not lit:
		return
	var top := tip + Vector3(0, -0.02, -0.03)
	var tilt := 0.0
	if not hv:
		var p := top
		for i in 3:
			var nxt := p + Vector3(0.006, -0.05, 0.002)
			k.torus(ms, F((p + nxt) * 0.5), Vector3.RIGHT if i % 2 == 0 else Vector3.BACK, 0.022, 0.005, col, 10, 4)
			p = nxt
		top = p
		tilt = 0.22
	var B := Basis(Vector3.BACK, tilt)
	var P := func(v: Vector3) -> Vector3: return F(top + B * v)
	k.torus(ms, P.call(Vector3(0, -0.022, 0)), B * Vector3.BACK, 0.018, 0.005, col, 10, 4)
	k.lathe(ms, [[0.0, -0.13, col], [0.112, -0.13], [0.112, -0.118, null, true], [0.0, -0.04]], 4, F(top), Callable(), B * Basis(Vector3.UP, PI / 4.0))
	for cx: float in [-0.068, 0.068]:
		for cz: float in [-0.068, 0.068]:
			k.bar(ms, P.call(Vector3(cx, -0.33, cz)), P.call(Vector3(cx, -0.13, cz)), 0.008, col, 6)
	k.cbox(ms, P.call(Vector3(0, -0.343, 0)), Vector3(0.165, 0.026, 0.165), 0.006, col, B)
	var gl: SurfaceTool = k.st("own_glow_holy" if hv else "own_glow_hell")
	var faces := [[Vector3(0, 0, 1), Vector3(1, 0, 0)], [Vector3(1, 0, 0), Vector3(0, 0, -1)], [Vector3(0, 0, -1), Vector3(-1, 0, 0)], [Vector3(-1, 0, 0), Vector3(0, 0, 1)]]
	for i in 4:
		var n: Vector3 = faces[i][0]
		var u: Vector3 = faces[i][1]
		if not hv and i == 0:
			continue   # (the broken pane)
		var a: Vector3 = n * 0.062 - u * 0.062
		var b: Vector3 = n * 0.062 + u * 0.062
		k.quad(gl, P.call(a + Vector3.UP * -0.326), P.call(b + Vector3.UP * -0.326), P.call(b + Vector3.UP * -0.134), P.call(a + Vector3.UP * -0.134), Color.WHITE, B * n)
		if not hv:
			k.quad(gl, P.call(a * 0.98 + Vector3.UP * -0.326), P.call(b * 0.98 + Vector3.UP * -0.326), P.call(b * 0.98 + Vector3.UP * -0.134), P.call(a * 0.98 + Vector3.UP * -0.134), Color.WHITE, -(B * n))


# A handrail up one side of the steps (x): turned newels top and bottom, a rail between. Heaven: white newels, a brass
# rail; hell: the rail broken in the middle, its lower half fallen across the steps, the bottom newel leaning.
static func _rail(k, x: float, C: Dictionary, hv: bool) -> void:
	var bot := Vector3(x, 0.2875, 3.85)
	var top := Vector3(x, FY, 2.8)
	var h := 0.85
	var st: SurfaceTool = k.st("paint") if hv else k.st("own_oak_hell")
	var col: Color = C["white"] if hv else C["board"]
	var prof := [[0.0, 0.0, col], [0.045, 0.0], [0.045, 0.06, null, true], [0.03, 0.09], [0.028, h - 0.1], [0.04, h - 0.07, null, true], [0.04, h - 0.03], [0.0, h - 0.02]]
	if hv:
		for p: Vector3 in [bot, top]:
			_lathe(k, st, prof, 10, p + Vector3(0, 0.004, 0))
			_blob(k, k.st("gilt"), p + Vector3(0, h + 0.015, 0), Vector3.ONE * 0.04, GOLD, 5, 10)
		_bar(k, k.st("gilt"), bot + Vector3(0, h - 0.05, -0.01), top + Vector3(0, h - 0.05, 0.01), 0.022, GOLD, 10)
		return
	_lathe(k, st, prof, 8, top + Vector3(0, 0.004, 0))
	_lathe(k, st, prof, 8, bot + Vector3(0, 0.004, 0), Basis(Vector3.BACK, 0.22 * signf(x + 0.7)))
	var ir: SurfaceTool = k.st("iron")
	var a := top + Vector3(0, h - 0.05, 0.01)
	var mid := a.lerp(bot + Vector3(0, h - 0.05, 0), 0.45)
	_bar(k, ir, a, mid + Vector3(0, -0.06, 0.02), 0.02, C["rust"], 8)
	# the lower half fallen across the steps
	_bar(k, ir, Vector3(x - 0.05, 0.8625 + 0.025, 3.12), Vector3(x + signf(-x - 0.7) * -0.55, 0.575 + 0.025, 3.5), 0.02, C["rust"], 8)


# A window box on brass brackets under a front window (frame T: its middle on the timber faces): white roses, blue
# forget-me-nots, ivy trailing over its edge.
static func _window_box(k, T: Transform3D, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var col: Color = C["paint"]
	var y := 1.76
	_lb(k, st, T, Vector3(0, y, 0.2), Vector3(0.8, 0.17, 0.02), col)
	_lb(k, st, T, Vector3(0, y, 0.022), Vector3(0.8, 0.17, 0.02), col)
	for e: float in [-1.0, 1.0]:
		_lb(k, st, T, Vector3(e * 0.39, y, 0.111), Vector3(0.02, 0.17, 0.158), col)
	_lb(k, st, T, Vector3(0, y - 0.075, 0.111), Vector3(0.76, 0.02, 0.158), col.darkened(0.1))
	_lb(k, st, T, Vector3(0, y + 0.092, 0.211), Vector3(0.82, 0.014, 0.012), C["white"])
	k.quad(st, F(T * Vector3(-0.38, y + 0.06, 0.032)), F(T * Vector3(0.38, y + 0.06, 0.032)), F(T * Vector3(0.38, y + 0.06, 0.19)), F(T * Vector3(-0.38, y + 0.06, 0.19)), C["soil"], Vector3.UP)
	var g: SurfaceTool = k.st("gilt")
	for x: float in [-0.28, 0.28]:
		k.bar(g, F(T * Vector3(x, y - 0.25, -0.055)), F(T * Vector3(x, y - 0.09, 0.18)), 0.008, GOLD, 6)
		k.bar(g, F(T * Vector3(x, y - 0.093, -0.055)), F(T * Vector3(x, y - 0.093, 0.19)), 0.008, GOLD, 6)
	var out := T.basis.z.normalized()
	for i in 6:
		var x := -0.33 + 0.132 * i
		var c := T * Vector3(x, y + 0.1 + rng.randf_range(0.0, 0.05), 0.08 + 0.06 * (i % 2))
		_bloom(k, c, out, rng.randf_range(0.03, 0.038), C)
		for j in 2:
			var d := (Vector3.UP * 0.6 + out * 0.3 + T.basis.x * rng.randf_range(-0.8, 0.8)).normalized()
			_leaf(k, st, c - Vector3.UP * 0.02, d, out, 0.07, 0.04, C["leaf"])
	for i in 7:
		var x := -0.36 + 0.12 * i
		_blob(k, st, T * Vector3(x + 0.04, y + 0.075, 0.17), Vector3.ONE * 0.012, C["blue"], 3, 6)
	# ivy over the front edge
	for i in 5:
		var x := -0.34 + 0.17 * i + rng.randf_range(-0.03, 0.03)
		var pts := [T * Vector3(x, y + 0.065, 0.19), T * Vector3(x, y + 0.08, 0.225), T * Vector3(x + 0.02, y - 0.05, 0.228), T * Vector3(x - 0.01, y - 0.17 - rng.randf_range(0.0, 0.1), 0.226)]
		_tube(k, st, pts, 0.004, C["ivy"].darkened(0.2), 4)
		for j in range(1, 4):
			var p: Vector3 = pts[j]
			_leaf(k, st, p + out * 0.004, (T.basis.x * (1.0 if j % 2 == 0 else -1.0) + Vector3.DOWN * 0.5).normalized(), out, 0.045, 0.035, C["ivy"])


# The wreath round the front head's boss: a ring of vine, leaves, four clusters of golden grapes.
static func _wreath(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var c := Vector3(TC.x, TC.y, HZ + 0.035)
	var R := 0.75
	k.torus(st, F(c), Vector3.BACK, R, 0.024, C["leaf"].darkened(0.35), 40, 6)
	for i in 22:
		var a := TAU * i / 22.0
		var radial := Vector3(cos(a), sin(a), 0)
		var tang := Vector3(-sin(a), cos(a), 0)
		_leaf(k, st, c + radial * R + Vector3(0, 0, 0.02), (tang + radial * rng.randf_range(-0.5, 0.5)).normalized(), Vector3.BACK, 0.13, 0.09, C["leaf"] if i % 2 == 0 else C["leaf2"])
	for i in 4:
		var a := TAU * i / 4.0 + PI * 0.25
		_grapes(k, c + Vector3(cos(a), sin(a), 0) * R + Vector3(0, 0, 0.05), 0.2, C["grape"], rng)


# A cluster of grapes hanging from `top`: berries in a cone, h long.
static func _grapes(k, top: Vector3, h: float, col: Color, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var n := 9
	for i in n:
		var t := float(i) / (n - 1)
		var r := 0.05 * (1.0 - t * 0.7)
		var a := i * 2.4
		_blob(k, st, top + Vector3(cos(a) * r, -t * h, sin(a) * r * 0.6), Vector3.ONE * rng.randf_range(0.021, 0.026), col.darkened(rng.randf_range(0.0, 0.15)), 3, 5)


# The silver pail catching the tap's drips of ambrosia: its liquid golden, gilt hoops.
static func _pail(k, C: Dictionary) -> void:
	var st: SurfaceTool = k.st("own_metal")
	var col: Color = C["silver"]
	_lathe(k, st, [[0.0, 0.004, col], [0.14, 0.004], [0.17, 0.3], [0.158, 0.3, null, true], [0.13, 0.02], [0.0, 0.02]], 18, PAIL)
	var g: SurfaceTool = k.st("gilt")
	for y: float in [0.06, 0.26]:
		var r := lerpf(0.14, 0.17, (y - 0.004) / 0.296)
		_lathe(k, g, [[r + 0.002, y - 0.012, GOLD], [r + 0.01, y - 0.008], [r + 0.01, y + 0.008], [r + 0.002, y + 0.012]], 18, PAIL)
	_lathe(k, k.st("own_glow_holy"), [[0.0, 0.0, Color.WHITE], [0.15, 0.0]], 16, PAIL + Vector3(0, 0.25, 0))
	_tube(k, g, [PAIL + Vector3(-0.165, 0.28, 0), PAIL + Vector3(-0.12, 0.42, 0), PAIL + Vector3(0, 0.46, 0), PAIL + Vector3(0.12, 0.42, 0), PAIL + Vector3(0.165, 0.28, 0)], 0.006, GOLD, 5)


# The table laid under the lean-to (heaven): two stools, gilt goblets, a jug of mead, a loaf on its board.
static func _table(k, C: Dictionary) -> void:
	var ob: SurfaceTool = k.st("own_oak_holy")
	var wood: Color = C["wood"]
	var c := Vector3(2.5, FY, 2.2)
	var top := FY + 0.74
	_box(k, ob, Vector3(c.x, top + 0.02, c.z), Vector3(0.7, 0.04, 0.5), wood, Basis(), 0.006, true)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_box(k, ob, Vector3(c.x + sx * 0.29, FY + 0.37 + 0.002, c.z + sz * 0.19), Vector3(0.736, 0.05, 0.05), wood.darkened(0.08), Basis(Vector3.BACK, PI * 0.5), 0.006, true)
	for sx: float in [-1.0, 1.0]:
		var sc := Vector3(c.x + sx * 0.52, FY, c.z)
		_lathe(k, ob, [[0.0, 0.43, wood], [0.15, 0.43], [0.15, 0.47, null, true], [0.0, 0.47]], 14, sc)
		for i in 3:
			var a := TAU * i / 3.0 + 0.3
			_bar(k, ob, sc + Vector3(cos(a) * 0.13, 0.004, sin(a) * 0.13), sc + Vector3(cos(a) * 0.08, 0.43, sin(a) * 0.08), 0.018, wood.darkened(0.1), 6)
	var g: SurfaceTool = k.st("gilt")
	var ty := top + 0.04 + 0.002
	_goblet(k, g, Vector3(2.33, ty, 2.08), GOLD)
	_goblet(k, g, Vector3(2.66, ty, 2.32), GOLD)
	# the jug: cream glaze, a blue band, a handle
	var jc := Vector3(2.72, ty, 2.06)
	var cream: Color = C["cream"]
	_lathe(k, k.st("paint"), [[0.0, 0.0, cream], [0.06, 0.0], [0.075, 0.06], [0.07, 0.12, C["blue"]], [0.05, 0.17, cream], [0.052, 0.2], [0.046, 0.2, null, true], [0.04, 0.05, Color(0.75, 0.55, 0.25)], [0.0, 0.05]], 14, jc)
	_tube(k, k.st("paint"), [jc + Vector3(-0.06, 0.16, 0), jc + Vector3(-0.11, 0.15, 0), jc + Vector3(-0.1, 0.07, 0), jc + Vector3(-0.07, 0.05, 0)], 0.01, cream, 5)
	# the loaf on its board
	_box(k, ob, Vector3(2.36, ty + 0.012, 2.33), Vector3(0.22, 0.02, 0.16), wood.darkened(0.15), Basis(), 0.004, true)
	_blob(k, k.st("paint"), Vector3(2.36, ty + 0.022 + 0.04, 2.33), Vector3(0.085, 0.045, 0.06), Color(0.82, 0.62, 0.36), 6, 12, 0.08)


# A white rose climbing round the lean-to's front post to the sign's bracket.
static func _post_rose(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var stem: Color = (C["leaf"] as Color).darkened(0.25)
	for cn: Array in [_cane(rng, _round_post(FY + 0.01, 3.62, 1.3, 0.14, 0.4), 0.015), _cane(rng, _round_post(FY + 0.01, 3.3, 1.1, 0.145, 2.6), 0.015)]:
		_tube(k, st, cn, 0.009, stem, 6)
		for j in range(2, cn.size()):
			var p: Vector3 = cn[j]
			var out := Vector3(p.x - POST.x, 0, p.z - POST.y).normalized()
			for sg: float in [-1.0, 1.0]:
				if rng.randf() < 0.3:
					continue
				var d := (out * 0.5 + Vector3.UP.cross(out) * sg + Vector3.UP * rng.randf_range(-0.2, 0.6)).normalized()
				_leaf(k, st, p + out * 0.004, d, out, rng.randf_range(0.055, 0.075), 0.04, C["leaf"] if rng.randf() < 0.5 else C["leaf2"])
			if p.y > 1.6 and rng.randf() < 0.45:
				_bloom(k, p + out * 0.035, out, rng.randf_range(0.03, 0.038), C)


# A small stone trough of white roses at the undercroft's foot (c: its front middle on the ground).
static func _trough(k, c: Vector3, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_stone_holy")
	var sc := Color(0.86, 0.85, 0.82, 0.2)
	var m := c + Vector3(0, 0, -0.0)
	_box(k, st, m + Vector3(0, 0.03, 0), Vector3(0.58, 0.06, 0.24), sc, Basis(), 0.01)
	for s: float in [-1.0, 1.0]:
		_box(k, st, m + Vector3(0, 0.16, s * 0.1), Vector3(0.56, 0.2, 0.04), sc, Basis(), 0.008)
		_box(k, st, m + Vector3(s * 0.26, 0.16, 0), Vector3(0.04, 0.2, 0.16 - 0.004), sc.darkened(0.04), Basis(), 0.008)
	_box(k, k.st("paint"), m + Vector3(0, 0.23, 0), Vector3(0.48, 0.02, 0.16), C["soil"], Basis(), 0.004)
	for i in 5:
		var p := m + Vector3(-0.2 + 0.1 * i + rng.randf_range(-0.02, 0.02), 0.3 + rng.randf_range(0.0, 0.06), rng.randf_range(-0.04, 0.04))
		_bloom(k, p, Vector3.BACK, rng.randf_range(0.032, 0.04), C)
		for j in 3:
			var a := rng.randf() * TAU
			_leaf(k, k.st("paint"), p + Vector3(0, -0.03, 0), Vector3(cos(a), 0.3, sin(a)).normalized(), Vector3.UP, 0.07, 0.04, C["leaf"] if j % 2 == 0 else C["leaf2"])


# The vine on the back wall from its tub on the ledge: a trunk up to under the deck, arms along it. Heaven: broad
# leaves and golden grapes; hell: dead, a few withered leaves, a few shrivelled black grapes, the tub cracked.
static func _vine(k, C: Dictionary, rng: RandomNumberGenerator, hv: bool) -> void:
	var st: SurfaceTool = k.st("paint")
	var tub := Vector3(-2.3, FY, -2.72)
	var tcol: Color = Color(0.82, 0.8, 0.76) if hv else Color(0.3, 0.26, 0.22)
	_lathe(k, k.st("own_stone_holy" if hv else "own_stone_hell"), [[0.0, 0.004, Color(tcol.r, tcol.g, tcol.b, 0.2)], [0.15, 0.004], [0.18, 0.3], [0.165, 0.3, null, true], [0.15, 0.26], [0.0, 0.26]], 16, tub)
	_lathe(k, st, [[0.0, 0.0, C["soil"] if hv else Color(0.12, 0.09, 0.07)], [0.155, 0.0]], 16, tub + Vector3(0, 0.268, 0))
	var z := ZB - 0.07
	var trunk := _cane(rng, [tub + Vector3(0, 0.27, 0.05), Vector3(-2.28, 1.9, z), Vector3(-2.35, 2.5, z), Vector3(-2.25, 3.0, z), Vector3(-2.1, 3.3, z)], 0.03)
	var bark: Color = Color(0.4, 0.3, 0.2) if hv else Color(0.18, 0.13, 0.1)
	_tube(k, st, trunk, 0.024, bark, 6)
	var arms := [_cane(rng, [Vector3(-2.1, 3.3, z), Vector3(-1.7, 3.33, z), Vector3(-1.3, 3.31, z)], 0.015),
			_cane(rng, [Vector3(-2.1, 3.3, z), Vector3(-2.5, 3.32, z), Vector3(-2.85, 3.3, z)], 0.015)]
	for arm: Array in arms:
		_tube(k, st, arm, 0.014, bark, 5)
		for j in range(1, arm.size()):
			var p: Vector3 = arm[j]
			if hv:
				for q in 3:
					var a := PI * 0.5 + (q - 1) * 0.9 + rng.randf_range(-0.2, 0.2)
					_leaf(k, st, p + Vector3(0, 0, -0.01), Vector3(cos(a), -sin(a) * 0.3 - 0.4, -0.25).normalized(), Vector3(0, 0, -1), 0.12, 0.1, C["leaf"] if q % 2 == 0 else C["leaf2"])
				if j % 2 == 1:
					_grapes(k, p + Vector3(0, -0.06, -0.04), 0.18, C["grape"], rng)
			elif rng.randf() < 0.4:
				_leaf(k, st, p + Vector3(0, 0, -0.01), Vector3(rng.randf_range(-0.5, 0.5), -1, -0.2).normalized(), Vector3(0, 0, -1), 0.08, 0.05, C["dead2"])
				if rng.randf() < 0.5:
					for b in 4:
						_blob(k, st, p + Vector3(rng.randf_range(-0.03, 0.03), -0.04 - 0.025 * b, -0.03), Vector3.ONE * 0.012, Color(0.1, 0.05, 0.08), 3, 5)
	for j in range(3, trunk.size(), 2):
		var p: Vector3 = trunk[j]
		if hv:
			_leaf(k, st, p + Vector3(0, 0, -0.01), Vector3(rng.randf_range(-1, 1), 0.2, -0.3).normalized(), Vector3(0, 0, -1), 0.11, 0.09, C["leaf2"])


# ================================================================ hell

static func _hell(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var ir: SurfaceTool = k.st("iron")
	_hell_sign(k, C)
	_garland(k, C, rng, false)
	_lantern(k, -1.291, C, false)
	_lantern(k, -0.129, C, false, false)
	for x: float in [-1.6, 0.18]:
		_rail(k, x, C, false)
	# smashed tankards and a cracked jug on the steps, rubble at the undercroft's foot
	_tankard(k, k.st("own_metal"), Vector3(-1.2, 0.8625 + 0.045, 3.15), Vector3(0.2, 0.0, 1.0), C["pewter"], 0.015)
	_tankard(k, k.st("own_metal"), Vector3(-0.1, 0.575 + 0.045, 3.48), Vector3(-1.0, 0.0, 0.3), C["pewter"], 0.0)
	for i in 5:
		var a := rng.randf() * TAU
		_box(k, k.st("paint"), Vector3(-0.6 + cos(a) * 0.15, 0.2875 + 0.008 + 0.004 * i, 3.82 + sin(a) * 0.1), Vector3(0.06, 0.008, 0.045), Color(0.55, 0.4, 0.28), Basis(Vector3.UP, a) * Basis(Vector3.BACK, 0.2), 0.002)
	_rubble(k, Vector3(-3.15, 0.0, 2.95), 0.28, C, rng, 10)
	_rubble(k, Vector3(2.9, 0.0, 2.9), 0.2, C, rng, 6)
	_pool(k, PAIL + Vector3(0, 0.001, 0), 0.5, 0.75, C["wet"], rng)
	# windows: the front left boarded, cobwebs at the front right; one side window boarded, the other's shutter hanging
	# off one hinge; the back window boarded
	_boarded(k, _frame(Vector3(-2.15, 0.0, ZT), Vector3.RIGHT, Vector3.BACK), 0.35, 2.0, 2.75, C, rng)
	for s: float in [-1.0, 1.0]:
		_cobweb(k, Vector3(0.65 + s * 0.345, 2.745, ZT - 0.03), Vector3(-s, 0, 0), Vector3.DOWN, 0.17, C["web"])
	_boarded(k, _frame(Vector3(XL, 0.0, -1.05), Vector3(0, 0, 1), Vector3(-1, 0, 0)), 0.35, 2.0, 2.75, C, rng)
	_shutter(k, _frame(Vector3(XL, 0.0, 0.9 + 0.358), Vector3(0, 0, 1), Vector3(-1, 0, 0), -0.45, Vector2(0.0, 2.6)), 2.0, 2.75, C, false, true)
	_boarded(k, _frame(Vector3(-0.45, 0.0, ZB), Vector3.LEFT, Vector3.FORWARD), 0.4, 2.0, 2.75, C, rng)
	# eyes in the cellar lights
	for e: Array in [[Vector3(-2.692, 0.56, 2.624), 1.0], [Vector3(-2.658, 0.56, 2.624), 1.0], [Vector3(1.208, 0.62, 2.624), 0.8], [Vector3(1.236, 0.62, 2.624), 0.8], [Vector3(1.37, 0.48, 2.624), 0.7], [Vector3(1.394, 0.48, 2.624), 0.7]]:
		var s: float = e[1]
		_blob(k, k.st("ember"), e[0], Vector3(0.009, 0.006, 0.003) * s, Color(1.0, 0.3, 0.08), 3, 6)
	_tun_rot(k, C, rng)
	var rv := [C["bird"], Color(0.13, 0.12, 0.12), Color(1, 0.3, 0.1), Color(0.08, 0.07, 0.07)]
	_bird(k, Vector3(TC.x, _crown(1.95) + 0.004, 1.95), Vector3(0.8, 0, 0.6), 1.45, rv[0], rv[1], rv[2], rv[3], true)
	_bird(k, Vector3(TC.x, _crown(-0.4) + 0.004, -0.4), Vector3(-0.7, 0, 0.7), 1.35, rv[0], rv[1], rv[2], rv[3], true)
	_kicked_over(k, C, rng)
	_bramble(k, C, rng)
	_cobweb(k, Vector3(3.3, 4.2, 2.32), Vector3.DOWN, Vector3.FORWARD, 0.25, C["web"])
	_vine(k, C, rng, false)
	_rubble(k, Vector3(0.6, 0.0, -3.3), 0.25, C, rng, 8)
	_pool(k, Vector3(-1.12, 0.001, -3.65), 0.6, 0.5, C["wet"], rng)


# The sign: its cask and rods gone (adjust); the board hangs by one chain off the bracket, split, a goblet daubed on it.
static func _hell_sign(k, C: Dictionary) -> void:
	var x := BP.x
	var ir: SurfaceTool = k.st("iron")
	var rust: Color = C["rust"]
	for z: float in [BP.z + 0.42, BP.z + 0.72]:
		k.torus(ir, F(Vector3(x, 3.75 - 0.003, z)), Vector3.BACK, 0.035, 0.006, rust, 12, 4)
	_chain(k, ir, [Vector3(x, 3.715, BP.z + 0.42), Vector3(x, 3.5, BP.z + 0.425)], 0.02, 0.006, rust)
	_chain(k, ir, [Vector3(x, 3.715, BP.z + 0.72), Vector3(x, 3.62, BP.z + 0.725)], 0.02, 0.006, rust)
	var B := Basis(Vector3.RIGHT, 0.55)
	var H := Vector3(x, 3.48, BP.z + 0.425)
	var P := func(v: Vector3) -> Vector3: return H + B * v
	var ob: SurfaceTool = k.st("own_oak_hell")
	var col: Color = C["board"]
	_box(k, ob, P.call(Vector3(0, -0.12, 0.22)), Vector3(0.56, 0.2, 0.035), col.darkened(0.1), B * ALONG_Z, 0.005, true)
	_box(k, ob, P.call(Vector3(0, -0.335, 0.2)), Vector3(0.5, 0.2, 0.035), col.darkened(0.25), B * Basis(Vector3.RIGHT, -0.05) * ALONG_Z, 0.005, true)
	k.torus(ir, F(P.call(Vector3(0, -0.012, -0.04))), Vector3.RIGHT, 0.016, 0.004, rust, 10, 4)
	# a goblet daubed in dull red on its street face
	var red := Color(0.42, 0.08, 0.05)
	var ex := 0.0175 + 0.006
	var pts := []
	for v: Vector2 in [Vector2(-0.09, 0.15), Vector2(0.09, 0.15), Vector2(0.07, 0.07), Vector2(0.015, 0.03), Vector2(0.015, -0.06), Vector2(0.06, -0.09), Vector2(-0.06, -0.09), Vector2(-0.015, -0.06), Vector2(-0.015, 0.03), Vector2(-0.07, 0.07)]:
		pts.append(P.call(Vector3(ex, -0.22 + v.y, 0.22 + v.x)))
	var g := Vector3.ZERO
	for p: Vector3 in pts:
		g += p
	g /= pts.size()
	var n := B * Vector3.RIGHT
	var st: SurfaceTool = k.st("paint")
	for i in pts.size():
		k.tri(st, F(g), F(pts[i]), F(pts[(i + 1) % pts.size()]), red, n)


# The tun gone rotten: two staves of its head sprung, wet streaks down it, a band burst and peeling off its side,
# clusters of bracket fungus.
static func _tun_rot(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var ob: SurfaceTool = k.st("own_oak_hell")
	var col: Color = (C["board"] as Color).darkened(0.1)
	for e: Array in [[-0.46, 0.15], [-0.29, 0.1]]:
		var x: float = e[0]
		var a: float = e[1]
		var bas := Basis(Vector3.RIGHT, a) * Basis(Vector3.BACK, PI * 0.5)
		var dir := Basis(Vector3.RIGHT, a) * Vector3.UP
		_box(k, ob, Vector3(x, 7.12, HZ + 0.035) + dir * 0.38, Vector3(0.76, 0.16, 0.04), col, bas, 0.005, true)
	# streaks: from the tap, from under the sprung staves, from a crack
	var wet: Color = C["wet"]
	var out := Vector3.BACK
	_streak(k, Vector3(-2.1, 4.41, HZ + 0.007), out, 0.28, 0.1, wet, rng)
	_streak(k, Vector3(-0.38, 7.08, HZ + 0.007), out, 1.4, 0.16, wet, rng)
	_streak(k, Vector3(0.55, 6.4, HZ + 0.007), out, 1.2, 0.09, wet, rng)
	_streak(k, Vector3(-1.6, 6.9, HZ + 0.007), out, 0.9, 0.08, wet, rng)
	# the front band burst on the left side: its end peeling away and hanging
	var ir: SurfaceTool = k.st("iron")
	var z := BANDS[1] as float
	var pts := []
	for i in 7:
		var t := float(i) / 6.0
		var a := deg_to_rad(lerpf(192.0, 222.0, t))
		var r := _rt(z) + 0.05 + 0.25 * t * t
		pts.append(Vector3(TC.x + cos(a) * r, TC.y + sin(a) * r - 0.15 * t * t, z))
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var d := (b - a).normalized()
		_box(k, ir, (a + b) * 0.5, Vector3(0.53, (b - a).length() + 0.01, 0.014), C["rust"], Basis(Vector3.BACK, d.cross(Vector3.BACK).normalized(), d).inverse().transposed() if false else Basis(Vector3.BACK, d, Vector3.BACK.cross(d).normalized()), 0.003)
	# bracket fungus in clusters on the staves (avoiding the bands) and low on the front head
	for cl: Array in [[-25.0, 1.75], [-35.0, 1.4], [200.0, -0.5], [210.0, 0.0], [235.0, 2.0], [-10.0, -0.6]]:
		var a0 := deg_to_rad(float(cl[0]))
		var z0: float = cl[1]
		for j in 5:
			var a := a0 + rng.randf_range(-0.09, 0.09)
			var zz := z0 + rng.randf_range(-0.18, 0.18)
			var nrm := Vector3(cos(a), sin(a), 0)
			var p := Vector3(TC.x, TC.y, zz) + nrm * _rt(zz)
			_bracket(k, p, nrm, rng.randf_range(0.05, 0.09), C, rng)
	for j in 6:
		var p := Vector3(TC.x + rng.randf_range(-0.6, 0.6), 4.25 + rng.randf_range(0.0, 0.25), HZ)
		_bracket(k, p + Vector3(0, 0, 0.02), Vector3.BACK, rng.randf_range(0.08, 0.12), C, rng)


# A bracket fungus: a half-sunk flattened shelf on a surface with normal nrm.
static func _bracket(k, p: Vector3, nrm: Vector3, s: float, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var up := (Vector3.UP - nrm * nrm.dot(Vector3.UP))
	if up.length() < 0.1:
		up = Vector3.BACK
	up = up.normalized()
	var side := nrm.cross(up).normalized()
	var col: Color = (C["fungus"] as Color).lerp(C["fungus2"], rng.randf_range(0.0, 0.7))
	CH._ell(k, k.st("paint"), F(p + nrm * s * 0.25), Basis(nrm, up, side), Vector3(s * 0.75, s * 0.28, s), col, 4, 10)
	CH._ell(k, k.st("paint"), F(p + nrm * s * 0.3 + up * s * 0.12), Basis(nrm, up, side), Vector3(s * 0.65, s * 0.12, s * 0.88), col.lightened(0.12), 3, 10)


# The table under the lean-to kicked over, a stool broken, tankards strewn, a skull drunk from as a tankard.
static func _kicked_over(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var ob: SurfaceTool = k.st("own_oak_hell")
	var col: Color = C["board"]
	# the top on its long edge, legs sticking out toward the wall
	_box(k, ob, Vector3(2.88, FY + 0.255, 2.2), Vector3(0.7, 0.5, 0.04), col, Basis(Vector3.UP, PI * 0.5) * Basis(), 0.006, true)
	for e: Array in [[FY + 0.07, 1.92, 0.72], [FY + 0.07, 2.48, 0.5], [FY + 0.44, 1.92, 0.72], [FY + 0.44, 2.48, 0.72]]:
		var y: float = e[0]
		var z: float = e[1]
		var L: float = e[2]
		_box(k, ob, Vector3(2.86 - L * 0.5, y, z), Vector3(L, 0.05, 0.05), col.darkened(0.08), Basis(), 0.006, true)
	# the broken stool: its seat on the floor, a leg snapped off beside it
	var sc := Vector3(2.15, FY, 2.25)
	_lathe(k, ob, [[0.0, 0.006, col], [0.15, 0.006], [0.15, 0.046, null, true], [0.0, 0.046]], 14, sc, Basis(Vector3.BACK, 0.12))
	_bar(k, ob, sc + Vector3(0.02, 0.06, 0.04), sc + Vector3(0.1, 0.3, 0.12), 0.018, col, 6)
	_bar(k, ob, Vector3(2.0, FY + 0.02, 2.5), Vector3(2.32, FY + 0.02, 2.58), 0.018, col.darkened(0.1), 6)
	# tankards on their sides, one stood upright
	_tankard(k, k.st("own_metal"), Vector3(2.5, FY + 0.045, 2.0), Vector3(1.0, 0.0, 0.3), C["pewter"], 0.01)
	_tankard(k, k.st("own_metal"), Vector3(2.55, FY + 0.004, 2.52), Vector3.UP, C["pewter"])
	# the skull tankard, upright: its crown sawn off and lined with a pewter rim, a spill round it
	var sk := Vector3(2.25, FY, 1.95)
	var bone: Color = C["bone"]
	_blob(k, k.st("paint"), sk + Vector3(0, 0.07, 0), Vector3(0.07, 0.065, 0.078), bone, 6, 12, 0.03)
	_blob(k, k.st("paint"), sk + Vector3(0.035, 0.035, 0), Vector3(0.05, 0.035, 0.052), bone.darkened(0.06), 5, 10)
	for sg: float in [-1.0, 1.0]:
		_blob(k, k.st("paint"), sk + Vector3(0.066, 0.075, sg * 0.026), Vector3(0.012, 0.016, 0.016), Color(0.05, 0.035, 0.03), 4, 8)
	_lathe(k, k.st("own_metal"), [[0.06, 0.0, C["pewter"]], [0.064, 0.012], [0.054, 0.012, null, true], [0.0, -0.004, Color(0.12, 0.03, 0.02)]], 14, sk + Vector3(0, 0.122, 0))
	_pool(k, Vector3(2.4, FY + 0.006, 2.1), 0.3, 0.7, C["wet"], rng)


# A dead bramble round the lean-to's front post: black canes, thorns, a few dead leaves.
static func _bramble(k, C: Dictionary, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("paint")
	var col := Color(0.24, 0.19, 0.15)
	for cn: Array in [_cane(rng, _round_post(FY + 0.01, 3.1, 1.2, 0.14, 0.6), 0.03), _cane(rng, _round_post(FY + 0.01, 2.4, 0.8, 0.15, 2.9), 0.03)]:
		_tube(k, st, cn, 0.009, col, 5)
		for j in range(1, cn.size() - 1):
			var p: Vector3 = cn[j]
			var t := ((cn[j + 1] as Vector3) - (cn[j - 1] as Vector3)).normalized()
			var out := Vector3(p.x - POST.x, 0, p.z - POST.y).normalized()
			for q in 2:
				var nrm := (out + t.cross(out) * (1.0 if q == 0 else -1.0) * 0.6).normalized()
				_lathe(k, st, [[0.0035, 0.0, col], [0.0, 0.016]], 4, p + nrm * 0.006, _axis(nrm + t * 0.4))
			if rng.randf() < 0.2:
				_leaf(k, st, p + out * 0.006, Vector3(rng.randf_range(-0.5, 0.5), -1.0, 0.0).normalized() + out * 0.3, out, 0.06, 0.032, C["dead2"])
