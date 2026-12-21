# Heavenly / Hellish Barracks (base medieval/building_barracks_blue: refined_village_a.gd `_barracks`: four square towers
# with corbelled battlements and slate pyramids round a hipped hall, curtain walls between them, a round-arched gate in
# a porch, a painted shield with crossed swords over it, banners on the front towers, a sword rack by the gate).
# Third pass (note #25, Dec 18), rebuilt from an empty file. One of the castle set (castle.gd's family kit).
#   heaven: the quarters of the heavenly host, kept in perfect order. The host's white shields with gilt suns hung in
#     a row along the front towers' parapets; sky banners with gilt bands and stars on gilt rods; gilt hip rolls and
#     small gilt finials flying sky-and-gold streamers; a rack of polished spears and shields by the gate beside the
#     sword rack; brass lanterns glowing softly either side of the porch, white roses trained up the front towers,
#     window boxes of lilies and roses under the tall windows, garlands under the battlements, lily beds at the foot,
#     a swept step; doves on the battlements.
#   hell: the same barracks stormed and now quartered by a demon warband. The gate battered in (the leaves smashed to
#     charred stumps, the battering ram still lying across the step), soot up the porch; the front left tower's
#     battlements knocked half away and the front right tower's pyramid burnt through (charred rafters in the hole);
#     merlons gone here and there, the blocks and slates round the foot; banners torn and scorched (one hanging off a
#     bracket); the curtain walls' windows boarded up with nailed planks and a tower window too; manacles chained to
#     the wall by the gate; sharpened stakes along the front; the warband's cookfire (a rusted cauldron on a tripod
#     over embers, a bone in it) by the right tower; one skull on a pike; a sickly lantern; cobwebs in the porch;
#     ravens on the battlements.
# Everything is placed in the builder's own (raw) measures and mapped onto the fitted model by _f.
extends RefCounted

const CW = preload("res://scripts/cobweb.gd")
const HH = preload("res://scripts/holy_houses.gd")
const CK = preload("res://scripts/holy_houses/castle.gd")

const SC := Vector3(0.997691, 1.0, 0.995339)   # the fit's scale and z offset (x and y offsets are 0)
const OZ := -0.009954
const S2 := 1.4142136

const TH := 1.62                    # a tower's half side
const TOWERS := [Vector2(-2.52, -2.9), Vector2(2.52, -2.9), Vector2(-2.52, 2.3), Vector2(2.52, 2.3)]
const TOP := 7.6                    # the parapets' foot
const ROOF0 := 8.08                 # a pyramid's eave, its apex
const APEX := 9.78
const ROOF_R := 2.1213              # its corner radius ((TH - 0.12) * S2)
const TZF := 3.92                   # the front towers' front faces
const PZ := 4.45                    # the porch's face, its half width, the gate's half width and top
const PW := 1.05
const GW := 0.68
const GTOP := 2.6
const GATE_BACK := 3.85             # the gate leaves stand at the back of the porch (their face 3.87)
const BAN := [Vector2(-2.52, 3.97), Vector2(2.52, 3.97)]   # the banners: rod (x, z) at y 4.02, half width 0.44
const SIDE_WIN := [[4.07, 0.0, -0.56], [-4.07, -0.6, -0.04]]   # the side curtains' windows: x, z0, z1 (3.0 - 4.3)
const BACK_WIN := [-0.3, 0.3, -4.45]                           # the back curtain's: x0, x1, z (3.2 - 4.5)

const GOLD := CK.GOLD
const RUST := CK.RUST
const CHAR := CK.CHAR
const CHAR2 := CK.CHAR2

static var _cache := {}


static func _f(p: Vector3) -> Vector3:
	return Vector3(p.x * SC.x, p.y * SC.y, p.z * SC.z + OZ)


static func F() -> Callable:
	return func(p: Vector3) -> Vector3: return _f(p)


static func material(bucket: String) -> Material:
	return CK.kit_material(bucket)


# A tower's side s (0 +z, 1 -x, 2 -z, 3 +x): [the middle of the face at height y, out by off, along (right seen from
# outside), out]
static func _tf(ti: int, s: int, y: float, off := 0.0, along := 0.0) -> Array:
	var c: Vector2 = TOWERS[ti]
	var o: Vector3 = [Vector3.BACK, Vector3.LEFT, Vector3.FORWARD, Vector3.RIGHT][s]
	var u := Vector3.UP.cross(o)
	return [Vector3(c.x, y, c.y) + o * (TH + off) + u * along, u, o]


static func _merlons(ti: int) -> Array:
	return CK.kit_merlons(TOWERS[ti], TH * S2, 4, PI * 0.25, TOP, 0.32, 0.5, 0.45, 3, 0.15)


# The merlons knocked off in hell (tower index -> its own seeded pick): the front left tower worst.
static func _gone(ti: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1201 + ti * 17
	var p: float = [0.15, 0.3, 0.6, 0.2][ti]
	var out := []
	for m: Dictionary in _merlons(ti):
		if rng.randf() < p:
			out.append(m)
	return out


static func build(k, hv: bool, look: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 6101 + (0 if hv else 50) + look * 7
	if hv:
		_heaven(k, look, rng)
	else:
		_hell(k, look, rng)


# ================================================================ heaven

static func _heaven(k, look: int, rng: RandomNumberGenerator) -> void:
	var f := F()
	for b: Vector2 in BAN:
		CK.kit_banner(k, f, Vector3(b.x, 4.02, b.y), Vector3.RIGHT, Vector3.BACK, 0.44, 2.05, true, look, rng, 0.0, false, 0.05)
	for tc: Vector2 in TOWERS:
		CK.kit_finial(k, f, Vector3(tc.x, APEX, tc.y), 0.6, false, look)
	# the host's shields hung along the front towers' parapets (outer face at TH + 0.15), and the outer sides'
	for ti: int in [2, 3]:
		for s: int in [0, 3 if ti == 3 else 1]:
			for a: float in [-0.9, 0.0, 0.9]:
				var h := _tf(ti, s, TOP + 0.25, 0.15 + 0.035, a)
				CK.kit_round_shield(k, f, h[0], h[2], 0.2, true, look, rng)
	# the gate: lanterns on the towers either side, roses trained up them, the swept step's lily beds
	for sd: float in [-1.0, 1.0]:
		CK.kit_lantern(k, f, Vector3(sd * 1.32, 2.45, TZF), Vector3.BACK, true, rng)
		CK.kit_climber(k, f, Vector3(sd * 1.55, 0.0, TZF), Vector3.RIGHT, Vector3.BACK, 3.6, 0.3, true, rng)
		CK.kit_lily_bed(k, f, Vector3(sd * 3.45, 0.0, TZF + 0.32), Vector3.RIGHT, Vector3.BACK, 0.45, 3, rng)
	# a gilt star on the shield over the gate
	CK.kit_star(k, f, Vector3(0.0, 4.55, 4.05), Vector3.RIGHT, Vector3.BACK, 0.12, GOLD, k.st("gilt"))
	# polished spears and shields beside the sword rack (left of the gate) and on the right
	CK.kit_arms(k, f, Vector3(2.45, 0.0, TZF + 0.14), Vector3.RIGHT, Vector3.BACK, true, look, rng)
	# window boxes under the towers' tall windows and the curtains' windows
	for ti in 4:
		var front := ti >= 2
		for s: int in [0 if front else 2, 3 if (ti % 2 == 1) else 1]:
			var h := _tf(ti, s, 4.65)
			CK.kit_window_box(k, f, h[0], h[2], 0.7, true, rng)
	for w: Array in SIDE_WIN:
		CK.kit_window_box(k, f, Vector3(w[0], 3.0, (float(w[1]) + float(w[2])) * 0.5), Vector3.RIGHT * signf(w[0]), 0.62, true, rng)
	CK.kit_window_box(k, f, Vector3(0.0, 3.2, BACK_WIN[2]), Vector3.FORWARD, 0.66, true, rng)
	# garlands under the front towers' and the front wall's battlements
	for ti: int in [2, 3]:
		var h := _tf(ti, 0, TOP - 0.16, 0.15 + 0.03)
		CK.kit_swag(k, f, (h[0] as Vector3) - Vector3.RIGHT * 1.35, (h[0] as Vector3) + Vector3.RIGHT * 1.35, Vector3.BACK, 0.36, rng)
	CK.kit_swag(k, f, Vector3(-0.85, 5.95, 3.97), Vector3(0.85, 5.95, 3.97), Vector3.BACK, 0.3, rng)
	# doves
	for e: Array in [[2, 0, 1, 80.0], [3, 0, 2, 120.0], [1, 3, 0, 20.0]]:
		var m := _pick(_merlons(e[0]), e[1], e[2])
		CK.kit_bird(k, f, (m["top"] as Vector3) + Vector3.UP * 0.004, CK._dir(e[3]), 1.3, false)


static func _pick(ms: Array, side: int, j: int) -> Dictionary:
	for m: Dictionary in ms:
		if int(m["side"]) == side and int(m["j"]) == j:
			return m
	return ms[0]


# ================================================================ hell

static func _hell(k, look: int, rng: RandomNumberGenerator) -> void:
	var f := F()
	CK.kit_banner(k, f, Vector3(BAN[0].x, 4.02, BAN[0].y), Vector3.RIGHT, Vector3.BACK, 0.44, 1.9, false, look, rng, 0.6, false, 0.05)
	CK.kit_banner(k, f, Vector3(BAN[1].x, 4.02, BAN[1].y), Vector3.RIGHT, Vector3.BACK, 0.44, 1.6, false, look, rng, 0.75, true, 0.05)
	for ti in 4:
		for m: Dictionary in _gone(ti):
			CK.kit_stub(k, f, m["q"], m["y0"], 0.45, look, rng)
	# finials: snapped and bent
	CK.kit_bent_rod(k, f, Vector3(TOWERS[0].x, APEX, TOWERS[0].y), 0.6, 0.3, true, rng)
	CK.kit_bent_rod(k, f, Vector3(TOWERS[1].x, APEX, TOWERS[1].y), 0.6, 0.6, false, rng)
	CK.kit_bent_rod(k, f, Vector3(TOWERS[2].x, APEX, TOWERS[2].y), 0.6, 0.15, false, rng)
	_roof_hole(k, rng)
	_hell_gate(k, look, rng)
	# boarded windows: the curtains' and the front right tower's tall front window
	for w: Array in SIDE_WIN:
		var n := Vector3.RIGHT * signf(w[0])
		CK.kit_boards(k, f, Vector3(w[0], 3.65, (float(w[1]) + float(w[2])) * 0.5), Vector3.UP.cross(n), n, 0.56, 1.3, rng)
	CK.kit_boards(k, f, Vector3(0.0, 3.85, BACK_WIN[2]), Vector3.RIGHT, Vector3.FORWARD, 0.6, 1.3, rng)
	var tw := _tf(3, 0, 5.185)
	CK.kit_boards(k, f, tw[0], tw[1], tw[2], 0.6, 1.07, rng)
	# soot over the towers' windows and the porch
	for e: Array in [[2, 0, 5.72], [2, 1, 5.72], [3, 3, 5.72], [0, 2, 5.72], [1, 3, 5.72], [2, 1, 3.35], [3, 3, 3.35]]:
		var h := _tf(e[0], e[1], e[2])
		CK.kit_soot(k, f, h[0], h[1], h[2], 0.4, 1.5, 0.85)
	# rubble round the foot (under the broken battlements most), slates
	for e: Array in [[2, 0, -0.9, 0.35], [2, 1, 0.4, 0.3], [3, 0, 0.8, 0.3], [3, 3, -0.5, 0.3], [0, 1, 0.0, 0.3], [1, 2, 0.6, 0.3], [0, 2, -0.4, 0.3], [1, 3, 0.4, 0.3]]:
		var h := _tf(e[0], e[1], 0.005, 0.12 + float(e[3]), e[2])
		CK.kit_rubble(k, f, h[0], (h[1] as Vector3) * 0.8, (h[2] as Vector3) * 0.25, 12, look, rng, true)
	# sharpened stakes along the front of the towers, slanting out
	for sd: float in [-1.0, 1.0]:
		for i in 3:
			var x := sd * ((1.75 if sd > 0.0 else 3.0) + 0.5 * i)
			CK.kit_stake(k, f, Vector3(x, 0.0, TZF + 0.22), (Vector3.BACK * 0.8 + Vector3.UP + Vector3.RIGHT * sd * 0.1).normalized(), 1.05 + 0.1 * (i % 2))
	# the warband's cookfire by the right tower, a skull on a pike by the left
	_cookfire(k, f, Vector3(3.5, 0.0, TZF + 0.62), rng)
	CK.kit_pike(k, f, Vector3(-1.2, 0.0, TZF + 0.85), 2.0, Vector3.BACK + Vector3.RIGHT * 0.3, rng)
	# ravens on the battlements
	for e: Array in [[3, 0, 80.0], [0, 3, 30.0], [2, 1, 150.0]]:
		var m := _standing(e[0], e[1])
		if not m.is_empty():
			CK.kit_bird(k, f, (m["top"] as Vector3) + Vector3.UP * 0.004, CK._dir(e[2]), 1.5, true)


static func _standing(ti: int, side: int) -> Dictionary:
	var gone := _gone(ti)
	for m: Dictionary in _merlons(ti):
		if int(m["side"]) != side:
			continue
		var hit := false
		for g: Dictionary in gone:
			if int(g["j"]) == int(m["j"]) and int(g["side"]) == side:
				hit = true
		if not hit:
			return m
	return {}


# The gate (shut, the barracks' own charred leaves; it held); the ram across the step; soot up the
# porch; manacles chained to the right tower; a sickly lantern on the left; cobwebs in the porch's top corners.
static func _hell_gate(k, look: int, rng: RandomNumberGenerator) -> void:
	var f := F()
	var p: SurfaceTool = k.st("paint")
	for i in 30:   # (the gate was battered in; it is shut now, Ted, Dec 19: its random numbers are still drawn, so nothing else moves)
		rng.randf()
	# the ram: an oak trunk with an iron cap and bands, rope slings, lying across the step, one end up on it
	var a0 := Vector3(-1.5, 0.2, PZ + 0.55)
	var a1 := Vector3(1.6, 0.42, PZ + 0.32)
	var d := (a1 - a0).normalized()
	k.lathe(p, [[0.0, 0.0, Color(0.33, 0.25, 0.18)], [0.17, 0.0], [0.19, 0.1], [0.19, a0.distance_to(a1) - 0.32], [0.0, a0.distance_to(a1) - 0.32]], 10, f.call(a0), Callable(), CK.kit_axis(d))
	var ir: SurfaceTool = k.st("iron")
	k.lathe(ir, [[0.0, 0.0, CK.IRON], [0.2, 0.0], [0.21, 0.2], [0.14, 0.3], [0.0, 0.32]], 10, f.call(a1 - d * 0.32), Callable(), CK.kit_axis(d))
	for t: float in [0.3, 0.65]:
		k.torus(ir, f.call(a0.lerp(a1, t)), d, 0.195, 0.018, RUST, 12, 3)
		k.torus(k.st("paint"), f.call(a0.lerp(a1, t + 0.05)), d, 0.2, 0.02, Color(0.42, 0.36, 0.26), 12, 3)
	CK.kit_rubble(k, f, Vector3(0.9, 0.005, PZ + 0.45), Vector3.RIGHT * 0.5, Vector3.BACK * 0.2, 8, look, rng)
	# soot up the porch face and the wall over it
	CK.kit_soot(k, f, Vector3(0.0, GTOP + 0.05, PZ + 0.03), Vector3.RIGHT, Vector3.BACK, 0.7, 2.6, 1.0)
	# manacles on a chain from a ring in the right tower's face
	var e := Vector3(1.4, 1.9, TZF)
	CK.kit_eye(k, f, e, Vector3.BACK)
	CK.kit_chain(k, f, [e + Vector3(0, -0.04, 0.09), e + Vector3(-0.05, -0.55, 0.11), e + Vector3(0.1, -0.95, 0.12)], 0.045)
	for sd: float in [-1.0, 1.0]:
		k.torus(ir, f.call(e + Vector3(0.1 + sd * 0.09, -1.03, 0.14)), Vector3.RIGHT * 0.3 + Vector3.BACK, 0.06, 0.014, RUST, 10, 3)
	CK.kit_lantern(k, f, Vector3(-1.32, 2.45, TZF), Vector3.BACK, false, rng)
	for sd: float in [-1.0, 1.0]:
		CW.web(k, f.call(Vector3(sd * (PW + 0.004), 2.9, TZF + 0.004)), Vector3(sd, -0.8, 0.0), Vector3(0.0, -1.0, 1.0), 0.36, 0.38)


# The warband's cookfire: a ring of stones, charred logs and embers, a rusted cauldron on an iron tripod, a bone in it.
static func _cookfire(k, f: Callable, c: Vector3, rng: RandomNumberGenerator) -> void:
	var st: SurfaceTool = k.st("own_stone_hell")
	var p: SurfaceTool = k.st("paint")
	var ir: SurfaceTool = k.st("iron")
	for i in 9:
		var a := TAU * i / 9.0
		k.blob(st, f.call(c + Vector3(cos(a) * 0.36, 0.05, sin(a) * 0.36)), Vector3(0.09, 0.07, 0.08), Color(0.3, 0.27, 0.26, 0.2), 3, 6, 0.2)
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		var dd := Vector3(cos(a), 0, sin(a))
		k.bar(p, f.call(c + dd * 0.28 + Vector3.UP * 0.05), f.call(c - dd * 0.05 + Vector3.UP * 0.1), 0.04, CHAR, 6)
	k.blob(k.st("ember"), f.call(c + Vector3.UP * 0.04), Vector3(0.18, 0.05, 0.18), Color(1.0, 0.45, 0.15), 4, 10, 0.3)
	for i in 3:
		var a := TAU * i / 3.0 + PI * 0.5
		var foot := c + Vector3(cos(a) * 0.5, 0.0, sin(a) * 0.5)
		k.bar(ir, f.call(foot), f.call(c + Vector3.UP * 1.05), 0.014, RUST, 5)
	k.bar(ir, f.call(c + Vector3.UP * 1.05), f.call(c + Vector3.UP * 0.72), 0.008, CK.IRON, 4)
	var cc := c + Vector3.UP * 0.42
	k.lathe(ir, [[0.0, -0.22, RUST.darkened(0.3)], [0.18, -0.2], [0.27, -0.05], [0.26, 0.15], [0.28, 0.17], [0.24, 0.17, Color(0.08, 0.05, 0.03)], [0.0, 0.12]], 14, f.call(cc))
	k.torus(ir, f.call(cc + Vector3.UP * 0.3), Vector3.FORWARD, 0.22, 0.008, CK.IRON, 12, 3)
	k.bar(k.st("bone"), f.call(cc + Vector3(-0.08, 0.1, 0.03)), f.call(cc + Vector3(0.12, 0.36, -0.06)), 0.022, CK.BONE, 6)
	k.blob(k.st("bone"), f.call(cc + Vector3(0.12, 0.37, -0.06)), Vector3(0.04, 0.035, 0.035), CK.BONE, 4, 8)


# A burnt hole through the front right tower's pyramid (its front face): the dark under, charred battens and rafters
# across it, broken slates round the edge.
static func _roof_hole(k, rng: RandomNumberGenerator) -> void:
	var f := F()
	var tc: Vector2 = TOWERS[3]
	var yk := ROOF0 + (APEX - ROOF0) * 0.1
	var apex := Vector3(tc.x, APEX, tc.y)
	var k0 := Vector3(tc.x, yk, tc.y) + CK._dir(45.0) * ROOF_R * 0.94
	var k1 := Vector3(tc.x, yk, tc.y) + CK._dir(135.0) * ROOF_R * 0.94
	var nrm := (k1 - k0).cross(apex - k0).normalized()
	if nrm.z < 0.0:
		nrm = -nrm
	var pt := func(s: float, t: float, off: float) -> Vector3: return k0.lerp(k1, s).lerp(apex, t) + nrm * off
	var p: SurfaceTool = k.st("paint")
	var N := 10
	var rim := []
	for i in N:
		var a := TAU * i / N
		rim.append(f.call(pt.call(0.45 + cos(a) * 0.2 * rng.randf_range(0.75, 1.0), 0.3 + sin(a) * 0.17 * rng.randf_range(0.75, 1.0), 0.035)))
	var hc: Vector3 = f.call(pt.call(0.45, 0.3, 0.035))
	for i in N:
		k.tri(p, hc, rim[i], rim[(i + 1) % N], Color(0.03, 0.025, 0.02), nrm)
	var along := (k1 - k0).normalized()
	var up := nrm.cross(along).normalized()
	if up.y < 0.0:
		up = -up
	for t: float in [0.2, 0.3, 0.4]:
		k.board(p, f.call(pt.call(0.45 + rng.randf_range(-0.03, 0.03), t, 0.06)), Vector3(rng.randf_range(0.5, 0.75), 0.045, 0.03), CHAR, Basis(along, up, nrm), 0.005)
	k.board(p, f.call(pt.call(0.4, 0.3, 0.1)), Vector3(0.09, 0.85, 0.06), CHAR, Basis(along, up, nrm).rotated(nrm, 0.25), 0.008)
	for i in 8:
		var a := rng.randf() * TAU
		var m: Vector3 = pt.call(0.45 + cos(a) * rng.randf_range(0.22, 0.3), 0.3 + sin(a) * rng.randf_range(0.18, 0.24), 0.04)
		CK.kit_box(k, p, f.call(m), Vector3(0.2, 0.012, 0.26), Color(0.09, 0.08, 0.08).lightened(rng.randf_range(0.0, 0.05)), Basis(along, nrm, up).rotated(nrm, rng.randf_range(-0.6, 0.6)))
	CK.kit_soot(k, f, pt.call(0.45, 0.47, 0.025), along, nrm, 0.25, 0.55, 0.6, up)


# ================================================================ the built barracks

# The plain banners (cloth and rods) and the lead finials go (the new ones hang and stand there). Heaven: the hip rolls
# turn gilt. Hell: the knocked-off merlons go from the stone.
static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var rods := []
	for b: Vector2 in BAN:
		rods.append([Vector3(b.x - 0.5, 4.02, b.y), Vector3(b.x + 0.5, 4.02, b.y)])
		for e: float in [-0.5, 0.5]:
			rods.append([Vector3(b.x + e, 4.02, b.y), Vector3(b.x + e, 4.02, TZF - 0.02)])
	var keep_iron := func(c: Vector3) -> bool:
		for r: Array in rods:
			if CK.kit_seg_dist(c, r[0], r[1]) < 0.06:
				return false
		return true
	# (the turned lead finial goes, the hip rolls' tips under it stay: cut at a height they were left open, Dec 20. The
	# finial is told by its own colour, the one at the top of the mesh: the rolls are a darker lead.)
	var fin := [Color()]
	var off_finial := func(c: Vector3, _n: Vector3, col: Color) -> bool: return c.y < 9.5 or not col.is_equal_approx(fin[0])
	var gone := []
	if not hv:
		for ti in 4:
			gone.append_array(_gone(ti))
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not (mi.mesh is ArrayMesh) or String(mi.name).begins_with("Ornament"):
			continue
		match String(mi.name):
			"Canvas":
				mi.get_parent().remove_child(mi)
				mi.free()
			"Iron":
				mi.mesh = CK.kit_remesh(_cache, mi.mesh, "iron", hv, look, keep_iron, Callable())
			"Lead":
				fin[0] = _top_colour(mi.mesh)
				if hv:
					mi.mesh = CK.kit_remesh(_cache, mi.mesh, "lead", hv, look, off_finial, func(c: Color) -> Color: return Color(GOLD.r, GOLD.g, GOLD.b, c.a))
					mi.material_override = HH._mat("gilt")
				else:
					mi.mesh = CK.kit_remesh(_cache, mi.mesh, "lead", hv, look, off_finial, Callable())
			"Stone":
				if not hv:
					mi.mesh = CK.kit_remesh(_cache, mi.mesh, "stone", hv, look, CK.kit_merlon_keep(gone), Callable())


# The colour of a mesh's highest vertex (the lead finial's tip).
static func _top_colour(m: ArrayMesh) -> Color:
	var best := -INF
	var out := Color()
	for si in m.get_surface_count():
		var a := m.surface_get_arrays(si)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		if a[Mesh.ARRAY_COLOR] == null:
			continue
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
		for i in v.size():
			if v[i].y > best:
				best = v[i].y
				out = c[i]
	return out
