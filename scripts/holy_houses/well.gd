# Heavenly / Hellish Well (base medieval/building_well_blue: refined_village_a.gd `_well`, a round rubble well-head
# with a dressed coping, two oak posts on stone pads carrying a little shingled roof (ridge along x, gable ends at the
# sides), a windlass between the posts with rope wound on its drum, a bucket standing on the back of the rim).
# Second pass (v0.15.2, Dec 17): the theme is built INTO the well:
#   heaven: a gilt roll capping the coping's outer and inner edges, the four verges of the roof turned into wings (a gilt
#     plate on each barge board, a row of feathers hanging under it), a gilt bead along both eaves, a winged sunburst
#     halo finial on the middle of the ridge, gilt flanges on the windlass drum, a gilt chain (the rope's hanging run is
#     taken out in adjust()) down to a gilt-shelled bucket of glowing water, and holy light welling up out of the shaft
#     (a glowing disc well below the rim and a soft additive shaft of light rising out of it).
#   hell: every post a spine (bone vertebrae up the oak) with three ribs bowing out each way under the roof: a ribcage
#     over the well; the barge boards of both gables run on past the apex into crossed ribbed horns, their eave ends hook
#     down into claws; a skull clamped on the windlass drum; an iron chain to the bucket, which holds lava; ember in the
#     coping's joints and cracks down the rubble; lava glowing up out of the shaft with a heat haze over it.
# Everything is placed in the builder's raw coordinates (copied from _well) and mapped onto the fitted model by F()
# (_fit's scale for this building, measured; no offset). Ornaments stand off the faces they sit on; none share a plane.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const GOLD := Color(0.96, 0.8, 0.42)
const BONE := Color(0.86, 0.8, 0.68)
const BONE_TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)

# the builder's numbers (raw space)
const RO := 1.18          # shaft wall, outside
const RI := 0.8           # ... inside (16-gon corners)
const COP_O := 1.25       # coping, outer edge
const COP_I := 0.75       # ... inner edge
const COP_Y := 1.05       # ... top (+-0.01 stone to stone)
const PX := 1.36          # the posts' centres (x mirrored), 0.19 square
const YR := 4.86          # ridge (roof's top face)
const YE := 3.2           # eaves
const HALF := 2.22        # eave (z mirrored)
const XB := 1.71          # the barge boards' middle (x mirrored), 5 cm thick, 24 cm deep
const B_LO := Vector2(2.24, 3.08)   # a board's centre line at the eave (z mirrored, y) ...
const B_HI := Vector2(0.0, 4.76)    # ... and at the apex
const AY := 1.75          # the windlass axle
const BK := Vector3(0.55, 1.05, -0.62)   # the bucket's foot (r 0.2, 0.34 high, bail up to 1.57)

const BEAM_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
void fragment() {
	float f = abs(dot(normalize(NORMAL), normalize(VIEW)));
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	ALBEDO = c * COLOR.a * f * f * 0.55;
}
"""
const GLOW_SHADER := """
shader_type spatial;
render_mode cull_back;
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	ALBEDO = c;
	ROUGHNESS = 1.0;
	EMISSION = c * 2.4;
}
"""
static var _own := {}
static var _ropes := {}


# The fitted model: _fit scales the raw build by (1.000256, 1.006294, 0.974048), no offset.
static func F(p: Vector3) -> Vector3:
	return Vector3(p.x * 1.000256, p.y * 1.006294, p.z * 0.974048)


static func material(bucket: String) -> Material:
	if bucket == "own_beam" or bucket == "own_glow":
		if not _own.has(bucket):
			var sh := Shader.new()
			sh.code = BEAM_SHADER if bucket == "own_beam" else GLOW_SHADER
			var m := ShaderMaterial.new()
			m.shader = sh
			_own[bucket] = m
		return _own[bucket]
	return HH._mat("horn")   # own_bone, own_skull: Kit-built bone (UVs) kept apart from the UV-less horn tubes


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9151 + (0 if hv else 100) + look
	if hv:
		_heaven(k)
	else:
		_hell(k, rng)
	_chain(k, hv)


# The rope's hanging run (from the drum to the bucket) goes: the chain takes its place. Rope more than 14 cm off the
# axle is dropped (the wound coils reach 13 cm).
static func adjust(root: Node3D, _hv: bool, _look: int) -> void:
	for mi in root.find_children("Rope", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if not (m.mesh is ArrayMesh):
			continue
		var key := m.mesh.get_instance_id()
		if not _ropes.has(key):
			_ropes[key] = _strip_rope(m.mesh)
		m.mesh = _ropes[key]
	for mi in root.find_children("OrnamentOwnBeam", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _strip_rope(src: ArrayMesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	for s in src.get_surface_count():
		var arr := src.surface_get_arrays(s)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(vs.size()))
		var keep := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			var ok := true
			for q in 3:
				var v: Vector3 = vs[idx[t + q]]
				if Vector2(v.y - AY, v.z).length() > 0.14:
					ok = false
			if ok:
				keep.append_array([idx[t], idx[t + 1], idx[t + 2]])
		arr[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		out.surface_set_material(s, src.surface_get_material(s))
	return out


# ================================================================ heaven

static func _heaven(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	# the coping capped in gilt: a roll on its outer and inner edges (half sunk in the stones' top corners)
	k.torus(g, F(Vector3(0, COP_Y, 0)), Vector3.UP, COP_O, 0.03, GOLD, 56, 6)
	k.torus(g, F(Vector3(0, COP_Y, 0)), Vector3.UP, COP_I, 0.022, GOLD, 44, 6)
	# a thin gilt band round the rubble, just under the coping's overhang
	k.torus(g, F(Vector3(0, 0.84, 0)), Vector3.UP, RO, 0.016, GOLD, 56, 5)
	# wing barge boards on all four verges
	for ex: float in [-1.0, 1.0]:
		for s: float in [-1.0, 1.0]:
			_wing_verge(k, ex, s, 7)
	# wing brackets: a gilt wing spreading from each post's top, on its inner side (clear of the oak braces), front and back
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			CH._wing(k, F(Vector3(sx * (PX - 0.125), 2.78, sz * 0.06)), Vector3(0, 0, sz), 0.95)
		k.blob(g, F(Vector3(sx * (PX - 0.1), 2.8, 0)), Vector3(0.022, 0.07, 0.07), GOLD, 5, 10)
	# a gilt bead along both eaves (on the shingles' lower edge)
	for sz: float in [-1.0, 1.0]:
		k.bar(g, F(Vector3(-1.69, YE - 0.025, sz * (HALF + 0.005))), F(Vector3(1.69, YE - 0.025, sz * (HALF + 0.005))), 0.03, GOLD, 8)
	# the ridge: a small gilt ball on each end over the boards' apex, the halo finial in the middle
	for ex: float in [-1.0, 1.0]:
		k.blob(g, F(Vector3(ex * 1.72, 4.93, 0)), Vector3.ONE * 0.06, GOLD, 6, 10)
	_halo_finial(k, Vector3(0, 4.9, 0))
	# the windlass: gilt flanges at the drum's ends
	for sx: float in [-1.0, 1.0]:
		k.torus(g, F(Vector3(sx * 0.475, AY, 0)), Vector3.RIGHT, 0.12, 0.018, GOLD, 20, 5)
	# the bucket in a gilt shell (1.2 cm clear of the staves), a rolled lip, two hoops; glowing water in it
	k.lathe(g, [[0.193, 1.035, GOLD], [0.212, 1.222], [0.193, 1.392]], 20, F(Vector3(BK.x, 0, BK.z)))
	k.torus(g, F(Vector3(BK.x, 1.395, BK.z)), Vector3.UP, 0.19, 0.014, GOLD, 20, 5)
	for y: float in [1.1, 1.34]:
		k.torus(g, F(Vector3(BK.x, y, BK.z)), Vector3.UP, 0.2 + (0.0 if y > 1.3 else -0.004) + 0.008, 0.01, GOLD, 20, 4)
	_disc(k, "own_glow", Vector3(BK.x, 1.335, BK.z), 0.165, Color(1.0, 0.98, 0.9), Color(1.0, 0.82, 0.48), 16)
	# holy light welling up the shaft
	_disc(k, "own_glow", Vector3(0, 0.66, 0), 0.775, Color(1.0, 0.98, 0.9), Color(1.0, 0.8, 0.45), 32)
	_beam(k, 0.68, 2.35, 0.74, 0.5, Color(1.0, 0.9, 0.6))


# One verge's barge board turned into a wing: a gilt plate over the board's outer face, a row of feathers hanging under
# it (short at the apex, long and swept toward the eave). ex: which gable end, s: which slope (z side).
static func _wing_verge(k, ex: float, s: float, n: int) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var g: SurfaceTool = k.st("gilt")
	var hi := Vector3(0, B_HI.y, B_HI.x)
	var lo := Vector3(0, B_LO.y, s * B_LO.x)
	var e := (lo - hi).normalized()            # toward the eave (in the y-z plane)
	var nrm := Vector3(0, e.z, -e.y)
	if nrm.y > 0.0:
		nrm = -nrm                              # below the verge
	var xf := ex * (XB + 0.025)                 # the board's outer face
	var L := hi.distance_to(lo)
	var a := hi + e * L * 0.04
	var b := lo
	var c := (a + b) * 0.5
	c.x = xf + ex * 0.012
	var ox := Vector3(ex, 0, 0)
	k.cbox(g, F(c), Vector3(a.distance_to(b), 0.2, 0.016), 0.006, GOLD, Basis(e, -nrm, ox) if ex > 0.0 else Basis(e, nrm, -ox))
	for j in n:
		var f := float(j) / (n - 1)
		var t := lerpf(0.1, 0.96, f)
		var root := hi + e * L * t + nrm * 0.07
		var ln := lerpf(0.3, 0.58, f)
		var ang := deg_to_rad(lerpf(6.0, 34.0, f))
		var dir := Vector3(0, -cos(ang), s * sin(ang))
		var p := root + dir * (ln * 0.5 - 0.03)
		p.x = xf + ex * (0.03 + 0.004 * j)
		var thin := ox.rotated(dir, deg_to_rad(3.0 * (j % 4) - 4.5))
		var wide := thin.cross(dir).normalized()
		CH._ell(k, g, F(p), Basis(dir, wide, dir.cross(wide)), Vector3(ln * 0.5, 0.1, 0.016), GOLD, 3, 8)


# The ridge's middle: a turned gilt finial on the ridge tiles, a ball with a little wing to either side, a spike, and on
# its tip a halo standing up facing the street, a sunburst of rays from a boss in its middle.
static func _halo_finial(k, at: Vector3) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var g: SurfaceTool = k.st("gilt")
	var b := F(at)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.09, 0.0], [0.09, 0.05, null, true], [0.05, 0.12], [0.035, 0.26], [0.06, 0.31, null, true], [0.0, 0.35]], 14, b)
	var ball := b + Vector3.UP * 0.4
	k.blob(g, ball, Vector3.ONE * 0.065, GOLD, 7, 12)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.026, 0.0], [0.0, 0.18]], 8, ball + Vector3.UP * 0.05)
	for sx: float in [-1.0, 1.0]:
		CH._wing(k, ball + Vector3(sx * 0.05, -0.02, 0), Vector3(sx, 0, 0), 0.65)
	var hc := ball + Vector3.UP * 0.4
	k.torus(g, hc, Vector3.BACK, 0.18, 0.024, GOLD, 32, 6)
	k.blob(g, hc, Vector3(0.05, 0.05, 0.032), GOLD, 6, 10)
	for i in 8:
		var d := Vector3.UP.rotated(Vector3.BACK, TAU * i / 8.0 + PI / 8.0)
		k.bar(g, hc + d * 0.04, hc + d * 0.165, 0.01 if i % 2 == 0 else 0.007, GOLD, 6)


# ================================================================ hell

static func _hell(k, rng: RandomNumberGenerator) -> void:
	var hs: SurfaceTool = k.st("own_bone")
	# the posts: vertebrae up the oak, three ribs bowing out each way from the upper ones
	for sx: float in [-1.0, 1.0]:
		for y: float in [0.36, 0.63, 0.9, 1.17, 1.44, 1.97, 2.31, 2.65]:
			k.blob(hs, F(Vector3(sx * PX, y, 0)), Vector3(0.165, 0.08, 0.165), BONE.darkened(0.04 + 0.03 * fmod(y * 7.0, 1.0)), 5, 10)
		for i in 3:
			var y0: float = [1.97, 2.31, 2.65][i]
			var reach := 0.9 + 0.12 * i
			for sz: float in [-1.0, 1.0]:
				var r0 := Vector3(sx * PX, y0, sz * 0.1)
				_horn(k, [r0, r0 + Vector3(0, 0.1, sz * 0.45), Vector3(sx * (PX - 0.06), y0 - 0.15, sz * reach), Vector3(sx * (PX - 0.38), y0 - 0.62, sz * (reach - 0.12))], 0.055, 0.058, 0.15, BONE, 12, 7)
	# the gables: both boards run on past the apex into crossed horns, their eave ends hook down into claws
	for ex: float in [-1.0, 1.0]:
		var hi := Vector3(ex * XB, B_HI.y, 0)
		var ox := Vector3(ex, 0, 0)
		for s: float in [-1.0, 1.0]:
			var d := Vector3(0, B_HI.y - B_LO.y, -s * B_LO.x).normalized()   # up the verge from the s side's eave
			_horn(k, [hi - d * 0.55, hi + d * 0.28 + ox * 0.02 + Vector3(0, 0, s * 0.03), hi + d * 0.58 + Vector3(0, 0.12, -s * 0.36) + ox * 0.12, Vector3(ex * (XB + 0.24), B_HI.y + 0.92, -s * 0.52)], 0.02, 0.13, 0.32, BONE, 22, 9)
			var lo := Vector3(ex * XB, B_LO.y, s * B_LO.x)
			var e := -d
			_horn(k, [lo - e * 0.16, lo + e * 0.12, lo + e * 0.2 + Vector3(0, -0.2, 0) + ox * 0.03, lo + Vector3(0, -0.4, -s * 0.05) + ox * 0.06], 0.02, 0.07, 0.3, BONE, 12, 7)
	# a skull clamped on the windlass drum (iron straps round the drum either side of it)
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	CC._skull(k.st("own_skull"), F(Vector3(-0.12, AY + 0.02, 0.112)), Vector3.BACK, 0.62, BONE, 0)
	for x: float in [-0.27, 0.03]:
		k.torus(k.st("iron"), F(Vector3(x, AY, 0)), Vector3.RIGHT, 0.128, 0.012, IRON, 20, 4)
	# ember: in the coping's joints (across the top and down the outer face), and cracks down the rubble
	var em: SurfaceTool = k.st("ember")
	var EC := Color(1, 0.45, 0.12)
	for i in 12:
		var a := TAU * i / 12.0
		var u := Vector3(cos(a), 0, sin(a))
		k.tube(em, [F(u * (COP_I + 0.01) + Vector3.UP * (COP_Y - 0.008)), F(u * (COP_O - 0.01) + Vector3.UP * (COP_Y - 0.008))], 0.013, EC, 5)
		k.tube(em, [F(u * (COP_O - 0.002) + Vector3.UP * (COP_Y - 0.012)), F(u * (COP_O - 0.002) + Vector3.UP * 0.935)], 0.012, EC, 5)
	for i in 5:
		var a := TAU * (i + rng.randf_range(0.1, 0.9)) / 5.0
		var pts := []
		var y := 0.9
		while y > 0.15:
			var aa := a + rng.randf_range(-0.05, 0.05)
			pts.append(F(Vector3(cos(aa), 0, sin(aa)) * (RO * cos(PI / 28.0) - 0.004) + Vector3.UP * y))
			y -= rng.randf_range(0.08, 0.14)
		k.tube(em, pts, 0.011, EC, 5)
	# lava in the bucket, lava welling up the shaft (a few dark crusts floating on it) and a heat haze over it
	_disc(k, "own_glow", Vector3(BK.x, 1.335, BK.z), 0.165, Color(1.0, 0.72, 0.25), Color(0.9, 0.22, 0.04), 16)
	_disc(k, "own_glow", Vector3(0, 0.66, 0), 0.775, Color(1.0, 0.78, 0.3), Color(0.85, 0.16, 0.03), 32)
	var cr: SurfaceTool = k.st("paint")
	for i in 5:
		var a := TAU * (i + rng.randf_range(0.0, 0.6)) / 5.0
		var rr := rng.randf_range(0.25, 0.55)
		k.blob(cr, F(Vector3(cos(a) * rr, 0.665, sin(a) * rr)), Vector3(rng.randf_range(0.07, 0.12), 0.012, rng.randf_range(0.06, 0.1)), Color(0.12, 0.08, 0.07), 3, 8, 0.25)
	_beam(k, 0.68, 1.7, 0.74, 0.62, Color(1.0, 0.35, 0.08))


# A ribbed horn (or rib, claw) along a cubic curve: radius r0 at the root (sunk in what it grows from), rmax by `full`
# of the way, tapering to a point; bone to a dark tip. Raw space.
static func _horn(k, ctl: Array, r0: float, rmax: float, full: float, col: Color, N: int, sides: int) -> void:
	var pts := []
	var radii := []
	var cols := []
	for i in N + 1:
		var t := float(i) / N
		var u := 1.0 - t
		var p: Vector3 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
		pts.append(F(p))
		var r := lerpf(r0, rmax, t / full) if t < full else rmax * pow((1.0 - t) / (1.0 - full), 0.85)
		var rib := sin(t * 34.0) * (1.0 - t)
		radii.append(r * (1.0 + 0.06 * rib) if i < N else 0.0)
		cols.append(col.lerp(BONE_TIP, smoothstep(0.4, 0.97, t)).darkened(0.12 * maxf(-rib, 0.0)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# ================================================================ both

# The chain from the back of the windlass drum, sagging over the shaft to the bucket's bail: oval links, each turned a
# quarter from the last. Gilt for heaven, iron for hell.
static func _chain(k, hv: bool) -> void:
	var st: SurfaceTool = k.st("gilt" if hv else "iron")
	var col := GOLD if hv else IRON
	var p0 := Vector3(0.42, AY - 0.04, -0.125)
	var p1 := Vector3(0.5, 1.3, -0.42)
	var p2 := Vector3(0.55, 1.585, -0.62)
	var path := []
	for i in 61:
		var t := i / 60.0
		path.append(p0 * (1.0 - t) * (1.0 - t) + p1 * 2.0 * (1.0 - t) * t + p2 * t * t)
	var step := 0.05
	var acc := 0.0
	var n := 0
	for i in range(1, path.size()):
		var a: Vector3 = path[i - 1]
		var b: Vector3 = path[i]
		acc += a.distance_to(b)
		if acc < step:
			continue
		acc = 0.0
		var c := b
		var tg := (b - a).normalized()
		var side := tg.cross(Vector3.UP).normalized() if absf(tg.y) < 0.95 else Vector3.RIGHT
		side = side.rotated(tg, (PI * 0.5) * (n % 2))
		var pts := []
		for q in 8:
			var ang := TAU * q / 8.0
			pts.append(F(c + tg * cos(ang) * 0.032 + side * sin(ang) * 0.017))
		k.tube(st, pts, 0.0065, col, 4, false, true)
		n += 1


# A flat glowing disc facing up (bright in the middle), well clear of anything level near it.
static func _disc(k, bucket: String, c: Vector3, r: float, mid: Color, rim: Color, n: int) -> void:
	var st: SurfaceTool = k.st(bucket)
	k.grp(st)
	var cc := F(c)
	var r1 := 0.55
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var e0 := F(c + Vector3(cos(a0), 0, sin(a0)) * r)
		var e1 := F(c + Vector3(cos(a1), 0, sin(a1)) * r)
		var m0 := F(c + Vector3(cos(a0), 0, sin(a0)) * r * r1)
		var m1 := F(c + Vector3(cos(a1), 0, sin(a1)) * r * r1)
		var mc := mid.lerp(rim, 0.45)
		_ctri(st, cc, m0, m1, mid, mc, mc, Vector3.UP)
		_ctri(st, m0, e0, e1, mc, rim, rim, Vector3.UP)
		_ctri(st, m0, e1, m1, mc, rim, mc, Vector3.UP)


# A soft column of light rising out of the shaft: an open cone, alpha fading out toward the top (additive, unlit).
static func _beam(k, y0: float, y1: float, r0: float, r1: float, col: Color) -> void:
	var st: SurfaceTool = k.st("own_beam")
	k.grp(st)
	var n := 32
	var rings := 4
	for j in rings:
		var ta := float(j) / rings
		var tb := float(j + 1) / rings
		var ya := lerpf(y0, y1, ta)
		var yb := lerpf(y0, y1, tb)
		var ra := lerpf(r0, r1, ta)
		var rb := lerpf(r0, r1, tb)
		var ca := Color(col.r, col.g, col.b, pow(1.0 - ta, 1.6))
		var cb := Color(col.r, col.g, col.b, pow(1.0 - tb, 1.6))
		for i in n:
			var a0 := TAU * i / n
			var a1 := TAU * (i + 1) / n
			var d0 := Vector3(cos(a0), 0, sin(a0))
			var d1 := Vector3(cos(a1), 0, sin(a1))
			var out := (d0 + d1) * 0.5
			var p00 := F(d0 * ra + Vector3.UP * ya)
			var p01 := F(d1 * ra + Vector3.UP * ya)
			var p10 := F(d0 * rb + Vector3.UP * yb)
			var p11 := F(d1 * rb + Vector3.UP * yb)
			_ctri(st, p00, p10, p11, ca, cb, cb, out)
			_ctri(st, p00, p11, p01, ca, cb, ca, out)


# A triangle with a colour per corner, wound as the Kit winds them (clockwise seen from `out`).
static func _ctri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color, out: Vector3) -> void:
	if (b - a).cross(c - a).dot(out) > 0.0:
		var t := b
		b = c
		c = t
		var tc := cb
		cb = cc
		cc = tc
	for v in [[a, ca], [b, cb], [c, cc]]:
		st.set_color(v[1])
		st.set_uv(Vector2.ZERO)
		st.add_vertex(v[0])
