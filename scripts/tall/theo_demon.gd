# The Griefer (demon; Dec 15, "Demon Theo" until v0.15): a skin for the game's owner, "Theo" in game, from his wife's pictures (a friendly
# stylized game character from general traits only, never a portrait). The demon half of a pair (his angel is another
# file). On the shared men's figure (tall_figure_m.gd, M), so his head, upper and lower mix with every other man's;
# drawn at 60% like every demon:
#   - his head (theo_demon_head.gd, on man_face.gd since v0.15): a warm ruddy skin, glowing blue eyes, pointed ears,
#     dark brown-black hair swept back, a short dark brown beard flecked with silver and a big wicked grin;
#   - chunky dark armour built of square blocks: a breastplate of blocks over the chest and belly, a square core on his
#     breastbone with green-lit squares in it (a plus of light: no face, nothing borrowed), a lit square on each
#     pectoral block, a collar of blocks round the neck, blocks down the back, a belt with a lit buckle and block faulds
#     over the hips; boxy pauldrons in two tiers, boxy four-faced bracers; every block's sides glow green, so the seams
#     between them are lines of green light;
#   - bare upper arms and hands in his skin; green lightning crawling round his forearms and fists (theo_demon_bolts.gd: a
#     few slow bolts that grow along their paths, hold and draw back again; steady light, nothing flashes);
#   - a black cat with amber eyes sitting on his right pauldron by his neck (theo_demon_cat.gd: rigid on the chest bone,
#     alive in its shader on its own clock, as lantern_guide_eagle.gd's eagle is);
#   - armoured legs: block thigh plates, square knee cops, block greaves, dark sabatons with three claws each;
#   - a demon's tail in his own skin, segmented, its grooves glowing green, a dark spike at the tip (demon_tail.gd);
#   - his crown (theo_demon_horns.gd, "horns_theo"): dark segmented horns with green glowing cracks;
#   - wings: demon_wings.gd's mesh, a near-black membrane crazed with faint green cracks, dark bones.
# Dec 16, reworked from the new pictures (he loves building redstone circuits; his favourite colour is green): steel
# blocks now, their seams and lit squares redstone red; a green quilted under-suit with green sleeves (bare hands); no
# faulds: a long green coat skirt from the belt to his shins (`_coat_mesh`, on Krampus's CoatPanels, the angel's skirt
# shape drawn in to his waist; open in front, a vent behind for the tail) with a pixel-stepped lighter border and
# redstone lines; red lightning; red horns; red wings set with glowing redstone crystals; a red tail; blue eyes; the
# cat's eyes yellow-green. (Nothing taken from any game's textures or logos: just circuits and pixels.)
# Model space at rest (tall_kit.gd), skinned by K's Bag.
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const M = preload("res://scripts/tall/tall_figure_m.gd")
const H = preload("res://scripts/tall/theo_demon_head.gd")
const HORNS = preload("res://scripts/tall/theo_demon_horns.gd")
const CAT = preload("res://scripts/tall/theo_demon_cat.gd")
const BOLTS = preload("res://scripts/tall/theo_demon_bolts.gd")
const DemonWings = preload("res://scripts/demon_wings.gd")
const DT = preload("res://scripts/tall/demon_tail.gd")
const TA = preload("res://scripts/tall/theo_angel.gd")
const KR = preload("res://scripts/tall/krampus.gd")

const NAME := "TheoDemon"
const LABEL := "The Griefer"   # (v0.15, Dec 17: was "Demon Theo"; the id stays TheoDemon so owners keep him)
const ROLE := "demon"
const CROWN := "horns_theo"
const CROWN_LABEL := "Rift horns"
const PALETTE := {
	"skin": "#c48a6c",        # (v0.15: a warm ruddy human tone; was grey-green #526330)
	# (Dec 16, the rework from the new pictures: steel plate with redstone-red light in its seams and squares, a green
	# quilted under-suit and sleeves, a long green coat skirt with redstone lines, a brown belt)
	"armour": "#5a5f65", "armour_hi": "#b8bdc3", "suit": "#173d1d", "suit_hi": "#2c6a32",
	"glow": "#ff3a22", "glow_deep": "#a0120a", "belt": "#5a3720", "nail": "#151715",
	"coat": "#2a7232", "coat_dark": "#0f3314", "coat_hi": "#7cc86e",
}

const P_SKIN := 0.0
const P_SUIT := 1.0       # the dark under-suit (the torso and legs under the blocks)
const P_PLATE := 2.0      # a block: COLOR.a 1 its top, 0.6 the bevel, 0.2 its sides (they glow); COLOR.r what is lit on it
const P_BELT := 3.0
const P_CLAW := 4.0
const P_COAT := 5.0       # the coat skirt: UV.x round from his right front edge (m), UV2.x the row's length, UV2.y
                          # the back vent's edge (m round from the front edge); back faces its dark lining

const SKIN_Y := 1.915      # the torso above this is his skin (the neck's foot, over the collar blocks)

static var _cache := {}

# Every demon has a tail (demon_tail.gd): (Dec 16) a devil's red, whatever his skin, segmented, the grooves glowing
# redstone red, a dark spike; out through the coat skirt's back vent.
const DEMON_TAIL := {
	"pts": [Vector3(0, 1.17, -0.11), Vector3(0, 1.13, -0.19), Vector3(0.02, 1.04, -0.25), Vector3(0.06, 0.93, -0.28),
		Vector3(0.11, 0.83, -0.28), Vector3(0.16, 0.77, -0.25), Vector3(0.2, 0.775, -0.21), Vector3(0.225, 0.825, -0.19)],
	"r": [[0.0, 0.026], [0.3, 0.018], [1.0, 0.01]],
	"sides": 8,
	"n": 44,
	"part": DT.P_ROUGH,
	"col": "#8e1d14",
	"col2": "#5a0f0a",
	"seg": [10, 0.16, 1.0, "#ff3a22"],
	"tip": ["spike", 0.06, "#24100c", DT.P_GLOSS],
	"swish": 0.9,
	"stiff": 1.1,
}


# ================================================================ the pieces Characters asks for

static func add(sk: Skeleton3D, slot: String, role: String, skin_hex: String) -> void:
	var skin: String = skin_hex if skin_hex != "" else str(PALETTE["skin"])
	var tail := DT.Sway.ensure_bones(sk)   # (before the first K.put makes the skin)
	var panels: bool = KR.CoatPanels.ensure_bones(sk)    # (and the coat skirt's panels)
	match slot:
		"head":
			var pal := {}
			if skin_hex != "":
				pal["skin"] = skin_hex
				pal["tan"] = Color(skin_hex).darkened(0.1).to_html(false)
			H.add(sk, role, pal)
		"upper":
			K.put(sk, "TheoDemon_Body", _body_mesh(), material(skin))
			K.put(sk, "TheoDemon_Plates", _plates_mesh(), material(skin))
			K.put(sk, "TheoDemon_Coat", KR.CoatPanels.remapped(_coat_mesh(), sk, panels), material(skin, true))
			if panels:
				var cp: SkeletonModifier3D = KR.CoatPanels.new()
				cp.name = "CoatPanels"
				sk.add_child(cp)
			var swing: SkeletonModifier3D = load("res://scripts/tall/gown_modifier.gd").new()
			swing.name = "CoatStride"
			swing.keep = LEG_SWING["keep"]
			swing.crouched = LEG_SWING["crouched"]
			sk.add_child(swing)
			BOLTS.add(sk)
			# his cat, on the block over his right shoulder
			CAT.add(sk, perch(-1.0), -1.0)
		"lower":
			K.put(sk, "TheoDemon_Legs", _legs_mesh(), material(skin))
			DT.put(sk, "TheoDemon_Tail", DEMON_TAIL, tail)


static func hull() -> PackedVector3Array:
	return H.hull()


static func crown(hull_pts: PackedVector3Array) -> Node3D:
	return HORNS.crown(hull_pts)


# ================================================================ blocks of armour

# A boxy section round an axis: the radius factor at phi for a rounded square (superellipse of exponent n).
static func _sq(phi: float, n := 5.0) -> float:
	var c := absf(cos(phi))
	var s := absf(sin(phi))
	return 1.0 / pow(pow(c, n) + pow(s, n), 1.0 / n)


# A block lying over a surface. f(u, v, d) -> the point at (u, v), d off the surface. Its top at d1 (blended toward the
# flat quad through its corners by `flat`), bevelled by `bev` metres down to the sides, which run to d0 (just under the
# surface it lies on). COLOR: r what the shader lights on its top (passed in), a 1 the top, 0.6 the bevel, 0.2 the
# sides. UV on the top: 0..1 across it (u, v).
static func _block(b, f: Callable, u0: float, u1: float, v0: float, v1: float, d0: float, d1: float, bev: float,
		nu: int, nv: int, flat := 0.0, lit := 0.0) -> void:
	var um := (u0 + u1) * 0.5
	var vm := (v0 + v1) * 0.5
	var wu: float = ((f.call(u1, vm, d1) as Vector3) - (f.call(u0, vm, d1) as Vector3)).length()
	var wv: float = ((f.call(um, v1, d1) as Vector3) - (f.call(um, v0, d1) as Vector3)).length()
	var bu := (u1 - u0) * clampf(bev / maxf(wu, 1e-4), 0.0, 0.3)
	var bv := (v1 - v0) * clampf(bev / maxf(wv, 1e-4), 0.0, 0.3)
	var deep: Vector3 = f.call(um, vm, d0 - 0.06)
	var out := func(p: Vector3) -> Vector3: return p - deep
	# a point on the block's surface at (u, v) over the rectangle [ua, ub] x [va, vb], d off the body, flattened
	var pt := func(u: float, v: float, d: float, ua: float, ub: float, va: float, vb: float, fl: float) -> Vector3:
		var p: Vector3 = f.call(u, v, d)
		if fl <= 0.0:
			return p
		var s := (u - ua) / (ub - ua)
		var t := (v - va) / (vb - va)
		var q: Vector3 = ((f.call(ua, va, d) as Vector3).lerp(f.call(ub, va, d), s)).lerp((f.call(ua, vb, d) as Vector3).lerp(f.call(ub, vb, d), s), t)
		return p.lerp(q, fl)
	var ia := u0 + bu
	var ib := u1 - bu
	var ja := v0 + bv
	var jb := v1 - bv
	# the top
	b.group()
	b.paint(Color(lit, 0, 0, 1), P_PLATE)
	var rows := []
	var uvs := []
	for i in nv + 1:
		var v := lerpf(ja, jb, float(i) / nv)
		var row := []
		var uvr := []
		for j in nu + 1:
			var u := lerpf(ia, ib, float(j) / nu)
			row.append(pt.call(u, v, d1, ia, ib, ja, jb, flat))
			uvr.append(Vector2(float(j) / nu, float(i) / nv))
		rows.append(row)
		uvs.append(uvr)
	b.grid(rows, out, false, uvs)
	# round its edge: the top's rim, the bevel's foot (the full rectangle), the side's foot under the surface
	var per := []
	for j in nu:
		per.append(Vector2(float(j) / nu, 0.0))
	for i in nv:
		per.append(Vector2(1.0, float(i) / nv))
	for j in nu:
		per.append(Vector2(1.0 - float(j) / nu, 1.0))
	for i in nv:
		per.append(Vector2(0.0, 1.0 - float(i) / nv))
	var ra := []
	var rb := []
	var rc := []
	for e: Vector2 in per:
		ra.append(pt.call(lerpf(ia, ib, e.x), lerpf(ja, jb, e.y), d1, ia, ib, ja, jb, flat))
		rb.append(pt.call(lerpf(u0, u1, e.x), lerpf(v0, v1, e.y), d1 - bev * 0.8, u0, u1, v0, v1, flat))
		rc.append(f.call(lerpf(u0, u1, e.x), lerpf(v0, v1, e.y), d0))
	b.group()
	b.paint(Color(lit, 0, 0, 0.6), P_PLATE)
	b.grid([ra, rb], out, true)
	b.group()
	b.paint(Color(lit, 0, 0, 0.2), P_PLATE)
	b.grid([rb, rc], out, true)


# The torso as a block's surface: u the angle round from his front (th, toward his left), v the height.
static func _torso_f() -> Callable:
	return func(u: float, v: float, d: float) -> Vector3: return M.torso_th(v, u, d, 1.0)


# A boxy sleeve round his arm (pauldrons, bracers): u round from the top (phi), v out along it (x).
static func _arm_box(side: float, puff := 0.0, sqn := 5.0) -> Callable:
	return func(u: float, v: float, d: float) -> Vector3:
		var c := M.arm_center(side, v)
		var r := 0.5 * (K.curve(M._col(M.ARM, 2), v) + K.curve(M._col(M.ARM, 3), v)) + M.DELTOID * smoothstep(0.42, 0.3, v) * 0.6 + puff
		return c + Vector3(0.0, cos(u), sin(u)) * (r + d) * _sq(u, sqn)


static func _leg_f(side: float) -> Callable:
	return func(u: float, v: float, d: float) -> Vector3: return M.leg_point(side, v, u, d)


# ================================================================ the body: under-suit, bare arms and hands

static func _body_mesh() -> ArrayMesh:
	if _cache.has("body"):
		return _cache["body"]
	var b := K.Bag.new()
	b.use(M.rule())
	b.paint(Color(1, 1, 1, 1), P_SUIT)
	M.torso(b, 48, 1.0, 0.0)
	for side: float in [-1.0, 1.0]:
		# (Dec 16) green quilted sleeves, bare hands
		b.group()
		b.paint(Color(1, 1, 1, 0.5), P_SUIT)
		M.arm(b, side)
		b.group()
		b.paint(Color(1, 1, 1, 1), P_SKIN)
		M.hand(b, side)
	_cache["body"] = M.true_normals(b, b.commit())
	return _cache["body"]


# ================================================================ the armour over the upper body

# The pauldrons' inner tier: [x0, x1, phi, d] (the cat sits on the right one's top)
const PAD_A := [0.165, 0.335, 1.72, 0.03]
const PAD_B := [0.3, 0.43, 1.85, 0.024]
const PAD_H := 0.024      # how thick the blocks stand (d1 - d0 over the surface they lie on)


# Where the cat sits: on the inner pauldron's top over his shoulder (model space).
static func perch(side: float) -> Vector3:
	var f := _arm_box(side, 0.0, 10.0)
	var p: Vector3 = f.call(0.0, 0.215, float(PAD_A[3]) + PAD_H)
	return p + Vector3(0.0, -0.002, 0.0)


# The inner pauldron's skinning: the body's rule, but next to his neck (under the cat) all chest, so the perch keeps
# still (lantern_guide.gd's pad does the same).
static func _pad_weights(p: Vector3) -> Dictionary:
	var w := M.body_weights(p)
	var keep := smoothstep(0.255, 0.33, absf(p.x))
	var out := {}
	var s := 0.0
	for k in w:
		var v: float = w[k]
		if String(k).begins_with("upperarm") or String(k).begins_with("lowerarm"):
			v *= keep
		if v > 0.0:
			out[k] = v
			s += v
	if s <= 0.0:
		return {"chest": 1.0}
	for k in out:
		out[k] = out[k] / s
	return out


static func _plates_mesh() -> ArrayMesh:
	if _cache.has("plates"):
		return _cache["plates"]
	var b := K.Bag.new()
	b.use(M.rule())
	var tf := _torso_f()
	var h := PAD_H
	# the core on his breastbone (lit: a plus of squares), the blocks over each pectoral (a lit square each)
	_block(b, tf, -0.27, 0.27, 1.6, 1.795, 0.0, 0.03, 0.007, 6, 6, 0.7, 1.0)
	for s: float in [-1.0, 1.0]:
		_block(b, tf, 0.3 * s if s > 0.0 else -0.98, 0.98 if s > 0.0 else -0.3, 1.605, 1.85, 0.0, 0.022, 0.006, 6, 6, 0.6, 0.5)
	# above the core, under the collar
	_block(b, tf, -0.27, 0.27, 1.805, 1.872, 0.0, 0.016, 0.005, 5, 3, 0.6)
	# the belly: two rows of four blocks
	for row in [[1.455, 1.59], [1.33, 1.445]]:
		for col in [[-0.98, -0.53], [-0.49, -0.035], [0.035, 0.49], [0.53, 0.98]]:
			_block(b, tf, float(col[0]), float(col[1]), float(row[0]), float(row[1]), 0.0, 0.017, 0.005, 4, 4, 0.6)
	# the back: two columns of three
	for row in [[1.46, 1.6], [1.61, 1.735], [1.745, 1.86]]:
		for col in [[2.25, 3.09], [-3.09, -2.25]]:
			_block(b, tf, float(col[0]), float(col[1]), float(row[0]), float(row[1]), 0.0, 0.018, 0.005, 5, 4, 0.6)
	# the collar: blocks round the neck's foot
	for col in [[-0.95, -0.08], [0.08, 0.95], [1.0, 2.1], [-2.1, -1.0], [2.15, 3.08], [-3.08, -2.15]]:
		_block(b, tf, float(col[0]), float(col[1]), 1.865, 1.918, -0.002, 0.014, 0.004, 5, 2, 0.4)
	# the belt (a dark leather band) with a lit square buckle; the faulds under it
	b.group()
	b.paint(Color(1, 1, 1, 1), P_BELT)
	var rows := []
	for e in [[1.318, 0.001], [1.322, 0.007], [1.372, 0.007], [1.376, 0.001]]:
		var ring := []
		for k in 64:
			ring.append(M.torso_th(float(e[0]), TAU * k / 64.0, float(e[1]), 1.0))
		rows.append(ring)
	b.grid(rows, func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z - 0.0), true)
	_block(b, tf, -0.16, 0.16, 1.311, 1.383, 0.004, 0.02, 0.005, 3, 3, 0.6, 0.5)
	# (Dec 16: no faulds under it now; the coat skirt hangs from the belt)
	# the pauldrons: the inner tier (all chest by his neck, the cat's perch), the outer riding the arm
	for side: float in [-1.0, 1.0]:
		var fa := _arm_box(side, 0.0, 10.0)
		b.use(_pad_weights)
		_block(b, fa, -float(PAD_A[2]), float(PAD_A[2]), float(PAD_A[0]), float(PAD_A[1]), float(PAD_A[3]) - 0.012,
				float(PAD_A[3]) + h, 0.007, 22, 6, 0.0)
		b.use(M.rule())
		_block(b, fa, -float(PAD_B[2]), float(PAD_B[2]), float(PAD_B[0]), float(PAD_B[1]), float(PAD_B[3]) - 0.012,
				float(PAD_B[3]) + h * 0.85, 0.006, 22, 5, 0.0)
		# the bracers: two lengths of four flat faces each round the forearm (the seams on the corners glow)
		var fb := _arm_box(side, 0.004)
		for seg in [[0.665, 0.795], [0.805, 0.935]]:
			for k in 4:
				var a0 := -PI * 0.25 + PI * 0.5 * k + 0.03
				var a1 := a0 + PI * 0.5 - 0.06
				_block(b, fb, a0, a1, float(seg[0]), float(seg[1]), 0.0, 0.016, 0.004, 3, 4, 0.85, 0.5 if k == 0 and seg[0] < 0.7 else 0.0)
	_cache["plates"] = b.commit()
	return _cache["plates"]


# ================================================================ the coat skirt (Dec 16)

# From under the belt to his shins, open down the front (his armoured legs show) and with a vent up the back for his
# tail; on Krampus's four coat panels, in the shape of his angel's skirt (theo_angel.gd's SKIRT, its folds and panel
# weights), drawn in to his waist at the top. Two-sided: the back faces are its dark lining.
const COAT_TOP := 1.352
const COAT_HEM := 0.47
const VENT_TOP := 1.2
const LEG_SWING := {
	"keep": {"upperleg.l": 0.85, "upperleg.r": 0.85, "lowerleg.l": 0.88, "lowerleg.r": 0.88},
	"crouched": {"upperleg.l": 0.55, "upperleg.r": 0.55, "lowerleg.l": 0.7, "lowerleg.r": 0.7},
}


# Half the front opening (radians round from his front), and half the back vent.
static func _front_gap(y: float) -> float:
	return lerpf(0.34, 0.92, pow(smoothstep(COAT_TOP, COAT_HEM, y), 0.9))


static func _vent_gap(y: float) -> float:
	return 0.26 * smoothstep(VENT_TOP, VENT_TOP - 0.1, y)


# A point of the skirt: `a` round as theo_angel.gd's (PI/2 his front), drawn in to the torso near the top.
static func _coat_point(y: float, a: float) -> Vector3:
	var p: Vector3 = TA._skirt_point(y, a)
	var k := smoothstep(1.2, COAT_TOP, y)
	if k > 0.0:
		p = p.lerp(M.torso_th(y, PI * 0.5 - a, 0.006, 1.0), k)
	return p


static func _coat_mesh() -> ArrayMesh:
	if _cache.has("coat"):
		return _cache["coat"]
	var b := K.Bag.new()
	b.use(TA._skirt_weights)
	b.paint(Color(1, 1, 1, 1), P_COAT)
	var nr := 26
	var cols := 22
	# two halves, each from its front edge round to the back vent (his right: a from PI/2 down; his left: up)
	for side: float in [-1.0, 1.0]:
		var rows := []
		var uvs := []
		var uv2s := []
		for i in nr + 1:
			var y := lerpf(COAT_TOP, COAT_HEM, float(i) / nr)
			var a0 := PI * 0.5 + side * _front_gap(y)
			var a1 := PI * 0.5 + side * (PI - _vent_gap(y))
			var row := []
			for j in cols + 1:
				var p := _coat_point(y, lerpf(a0, a1, float(j) / cols))
				if i == nr:
					p.y -= 0.005 * K.noise2(j * 0.7 + side * 9.0, 2.0)
				row.append(p)
			var arc := [0.0]
			for j in cols:
				arc.append(float(arc[j]) + (row[j + 1] as Vector3).distance_to(row[j]))
			var u := []
			var u2 := []
			for j in cols + 1:
				u.append(Vector2(arc[j], y))
				u2.append(Vector2(arc[cols], float(arc[cols])))
			if side < 0.0:    # (each row runs with `a` rising, as his angel's skirt's)
				row.reverse()
				u.reverse()
			rows.append(row)
			uvs.append(u)
			uv2s.append(u2)
		b.grid(rows, func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z - 0.02), false, uvs, uv2s)
	_cache["coat"] = b.commit()
	return _cache["coat"]


# ================================================================ the legs: under-suit, blocks, clawed sabatons

static func _legs_mesh() -> ArrayMesh:
	if _cache.has("legs"):
		return _cache["legs"]
	var b := K.Bag.new()
	b.use(M.rule())
	for side: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(1, 1, 1, 1), P_SUIT)
		M.leg(b, side)
		var lf := _leg_f(side)
		# thighs: a block in front, one on the outside
		_block(b, lf, -0.75, 0.72, 0.79, 1.07, 0.0, 0.016, 0.005, 5, 5, 0.55)
		_block(b, lf, 0.8, 1.85, 0.77, 1.05, 0.0, 0.015, 0.005, 4, 5, 0.55)
		# the knee: a square cop standing out (a lit square on it)
		_block(b, lf, -0.85, 0.85, 0.565, 0.69, 0.0, 0.024, 0.006, 5, 4, 0.6, 0.5)
		# the greaves: the front, both sides, the calf
		_block(b, lf, -0.8, 0.8, 0.22, 0.535, 0.0, 0.018, 0.005, 5, 6, 0.6)
		_block(b, lf, 0.86, 1.75, 0.24, 0.51, 0.0, 0.015, 0.005, 3, 5, 0.55)
		_block(b, lf, -1.75, -0.86, 0.24, 0.51, 0.0, 0.015, 0.005, 3, 5, 0.55)
		_block(b, lf, 2.0, 4.28, 0.3, 0.5, 0.0, 0.012, 0.004, 5, 4, 0.4)
		# the sabatons: the foot in dark plate, three claws over the toes
		b.group()
		b.paint(Color(0, 0, 0, 0.75), P_PLATE)
		M.foot(b, side, 0.006)
		b.paint(Color(1, 1, 1, 1), P_CLAW)
		for k in 3:
			var x := (M.HIP_X + (float(k) - 1.0) * 0.024) * side
			var root := Vector3(x, 0.028, 0.188 - absf(float(k) - 1.0) * 0.012)
			var path := K.spline([root, root + Vector3(0.0, 0.004, 0.025), root + Vector3(0.0, -0.008, 0.046), root + Vector3(0.0, -0.024, 0.057)], 8)
			b.group()
			b.round_tube(path, Vector3.UP, 6, func(t: float) -> float: return 0.0078 * (1.0 - 0.92 * t))
	_cache["legs"] = b.commit()
	return _cache["legs"]


# ================================================================ his wings: demon_wings.gd's mesh, a crazed membrane

const WING_POS := Vector3(0.12, 1.71, -0.2)
const WING_SCALE := 0.86


static func wings(_skin := "") -> Node3D:
	var n := Node3D.new()
	n.name = "Wings"
	var mats := _wing_materials()
	for side: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.name = "L" if side < 0 else "R"
		wing.position = Vector3(WING_POS.x * side, WING_POS.y, WING_POS.z)
		n.add_child(wing)
		var mi := MeshInstance3D.new()
		mi.name = "Wing"
		mi.mesh = DemonWings.mesh(side)
		mi.scale = Vector3.ONE * WING_SCALE
		mi.set_surface_override_material(0, mats[0])
		mi.set_surface_override_material(1, mats[1])
		wing.add_child(mi)
	return n


static func _wing_materials() -> Array:
	if not _cache.has("wing_mats"):
		var out := []
		for code in [WING_SKIN, WING_BONE]:
			var sh := Shader.new()
			sh.code = code
			var m := ShaderMaterial.new()
			m.shader = sh
			out.append(m)
		_cache["wing_mats"] = out
	return _cache["wing_mats"]


# The membrane (demon_wings.gd's UV: x 0 at the bones .. 1 the trailing edge, y the panel + across): (Dec 16, from the
# new pictures) a devil's red, dark by the bones and warming to orange-red toward the trailing edge and where it is thin,
# faintly veined, set with little redstone crystals (long diamonds, lit steady from inside: no flashing).
const WING_SKIN := """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley;
varying vec2 pv;
varying float thin;
void vertex() {
	pv = UV;
	thin = COLOR.r;
}
uint hu(uvec3 v) {
	v = v * 1664525u + 1013904223u;
	v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
	v.x ^= v.x >> 16u; v.y ^= v.y >> 16u; v.z ^= v.z >> 16u;
	v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
	return v.x ^ v.y ^ v.z;
}
float hi(ivec3 c) { return float(hu(uvec3(c)) & 16777215u) / 16777215.0; }
float n3(vec3 p) {
	ivec3 i = ivec3(floor(p));
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hi(i), hi(i + ivec3(1, 0, 0)), f.x), mix(hi(i + ivec3(0, 1, 0)), hi(i + ivec3(1, 1, 0)), f.x), f.y),
			mix(mix(hi(i + ivec3(0, 0, 1)), hi(i + ivec3(1, 0, 1)), f.x), mix(hi(i + ivec3(0, 1, 1)), hi(i + ivec3(1, 1, 1)), f.x), f.y), f.z);
}
float edges(vec2 p, int seed) {
	vec2 ip = floor(p);
	vec2 fp = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			ivec3 c = ivec3(ivec2(ip + g), seed);
			vec2 o = vec2(hi(c), hi(c + ivec3(0, 0, 7)));
			vec2 r = g + o - fp;
			float d = dot(r, r);
			if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) { d2 = d; }
		}
	}
	return sqrt(d2) - sqrt(d1);
}
void fragment() {
	float across = fract(pv.y);
	float panel = floor(pv.y);
	vec3 c = mix(vec3(0.22, 0.03, 0.025), vec3(0.62, 0.16, 0.06), smoothstep(0.05, 0.95, pv.x) * 0.75 + smoothstep(0.1, 0.7, thin) * 0.25);
	c *= 0.85 + 0.25 * n3(vec3(pv.x * 9.0, across * 7.0, panel * 3.0));
	vec2 q = vec2(pv.x * 7.0, across * 5.0 + panel * 11.0);
	float e = edges(q, 5);
	float vein = (1.0 - smoothstep(0.015, 0.05, e)) * smoothstep(0.45, 0.7, n3(vec3(q * 0.6, 2.0)));
	vein = mix(vein, vein * 0.4, smoothstep(0.3, 1.0, length(fwidth(q))));
	c *= 1.0 - 0.35 * vein;
	// the crystals: one in about a third of the cells, set a little off its middle
	vec2 cq = vec2(pv.x * 5.0, across * 3.0 + panel * 7.0);
	ivec3 ci = ivec3(ivec2(floor(cq)), 41);
	vec2 cf = fract(cq) - 0.5 - (vec2(hi(ci + ivec3(0, 0, 3)), hi(ci + ivec3(0, 0, 5))) - 0.5) * 0.3;
	float dm = abs(cf.x) / 0.11 + abs(cf.y) / 0.22;
	float fw = max(fwidth(dm), 1e-4);
	float gem = (1.0 - smoothstep(1.0 - fw, 1.0 + fw, dm)) * step(hi(ci), 0.34) * step(pv.x, 0.9);
	gem *= 1.0 - smoothstep(0.4, 1.2, length(fwidth(cq)) * 4.0);
	vec3 red = vec3(1.0, 0.2, 0.12);
	c = mix(c, mix(red, vec3(1.0, 0.75, 0.6), smoothstep(0.6, 0.0, dm) * 0.5), gem);
	ALBEDO = pow(c, vec3(2.2));
	ROUGHNESS = mix(0.6, 0.2, gem);
	SPECULAR = mix(0.3, 0.7, gem);
	EMISSION = pow(red, vec3(2.2)) * gem * 0.8;
	BACKLIGHT = pow(vec3(0.6, 0.12, 0.05), vec3(2.2)) * thin * 0.5;
}
"""

const WING_BONE := """
shader_type spatial;
render_mode diffuse_burley;
varying vec3 lp;
varying vec4 vc;
void vertex() {
	lp = VERTEX;
	vc = COLOR;
}
float h3(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void fragment() {
	vec3 c;
	float rough;
	// (Dec 16: dark brown-red bones, claws near black)
	if (vc.r > 0.4) {
		c = vec3(0.07, 0.04, 0.035);
		rough = 0.3;
	} else {
		c = vec3(0.2, 0.1, 0.08) * (0.7 + 0.6 * n3(lp * 60.0));
		rough = 0.55;
	}
	ALBEDO = pow(c, vec3(2.2));
	ROUGHNESS = rough;
	SPECULAR = 0.4;
}
"""


# ================================================================ the material

static func material(skin: String, two_sided := false) -> ShaderMaterial:
	var params := {"skin_col": Color(skin).linear_to_srgb()}
	for k in PALETTE:
		if k != "skin":
			params[k + "_col"] = Color(PALETTE[k]).linear_to_srgb()
	params["coat_hem"] = COAT_HEM
	return K.material("theo_demon" + ("2" if two_sided else ""), ("shader_type spatial;\nrender_mode diffuse_burley%s;\n" % (", cull_disabled" if two_sided else "")) + SHADER.replace("$SKIN_Y", "%.4f" % SKIN_Y), params)


const SHADER := """
uniform vec3 skin_col;
uniform vec3 armour_col; uniform vec3 armour_hi_col; uniform vec3 suit_col; uniform vec3 suit_hi_col;
uniform vec3 glow_col; uniform vec3 glow_deep_col; uniform vec3 belt_col; uniform vec3 nail_col;
uniform vec3 coat_col; uniform vec3 coat_dark_col; uniform vec3 coat_hi_col;
uniform float coat_hem;
varying vec3 rp;
varying float part;
varying vec4 vc;

const float SKIN_Y = $SKIN_Y;

void vertex() {
	rp = CUSTOM0.xyz;
	part = CUSTOM0.w;
	vc = COLOR;
}

uint hu(uvec3 v) {
	v = v * 1664525u + 1013904223u;
	v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
	v.x ^= v.x >> 16u; v.y ^= v.y >> 16u; v.z ^= v.z >> 16u;
	v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
	return v.x ^ v.y ^ v.z;
}
float hi(ivec3 c) { return float(hu(uvec3(c)) & 16777215u) / 16777215.0; }
float n3(vec3 p) {
	ivec3 i = ivec3(floor(p));
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hi(i), hi(i + ivec3(1, 0, 0)), f.x), mix(hi(i + ivec3(0, 1, 0)), hi(i + ivec3(1, 1, 0)), f.x), f.y),
			mix(mix(hi(i + ivec3(0, 0, 1)), hi(i + ivec3(1, 0, 1)), f.x), mix(hi(i + ivec3(0, 1, 1)), hi(i + ivec3(1, 1, 1)), f.x), f.y), f.z);
}
vec3 L(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }
// inside a square (centre, half size) in UV, softened by the pixel
float sq_in(vec2 uv, vec2 c, float hs) {
	vec2 d = abs(uv - c) - vec2(hs);
	float m = max(d.x, d.y);
	float fw = max(fwidth(m), 1e-4);
	return 1.0 - smoothstep(-fw, fw, m);
}

// redstone circuit lines (Dec 16, as his angel's): right-angle lines joining the middles of a grid's cells (`cell`
// metres), a square pad where a line ends or three or more meet. 1 on a line or a pad.
float band_(float d, float w) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(w - fw, w + fw, abs(d)); }
float seg_d(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * h); }
float circuit(vec2 q, float cell, int seed) {
	vec2 g = q / cell;
	ivec2 i = ivec2(floor(g));
	vec2 f = fract(g) - 0.5;
	float rt = step(hi(ivec3(i, seed)), 0.36);
	float lt = step(hi(ivec3(i - ivec2(1, 0), seed)), 0.36);
	float up = step(hi(ivec3(i, seed + 17)), 0.3);
	float dn = step(hi(ivec3(i - ivec2(0, 1), seed + 17)), 0.3);
	float d = 9.0;
	if (rt > 0.5) { d = min(d, seg_d(f, vec2(0.0), vec2(0.6, 0.0))); }
	if (lt > 0.5) { d = min(d, seg_d(f, vec2(0.0), vec2(-0.6, 0.0))); }
	if (up > 0.5) { d = min(d, seg_d(f, vec2(0.0), vec2(0.0, 0.6))); }
	if (dn > 0.5) { d = min(d, seg_d(f, vec2(0.0), vec2(0.0, -0.6))); }
	float deg = rt + lt + up + dn;
	if (deg > 0.5 && (deg < 1.5 || deg > 2.5)) { d = min(d, max(abs(f.x), abs(f.y)) - 0.1); }
	float fw = max(fwidth(g.x) + fwidth(g.y), 1e-4);
	float ln = 1.0 - smoothstep(0.06 - fw, 0.06 + fw, d);
	return mix(ln, 0.08, smoothstep(0.12, 0.4, fw));
}

vec3 skin(vec3 p) {
	vec3 c = skin_col * (0.94 + 0.12 * n3(p * 45.0)) * (0.985 + 0.03 * n3(p * 140.0));
	c = mix(c, c * vec3(1.05, 1.04, 0.88), smoothstep(0.35, 0.75, n3(p * 18.0 + vec3(2.3))) * 0.5);
	c = mix(c, c * vec3(0.66, 0.72, 0.64), smoothstep(0.6, 0.88, n3(p * 26.0 + vec3(7.1))) * 0.35);
	return c;
}

void fragment() {
	vec3 c = skin_col;
	float rough = 0.55;
	float spec = 0.35;
	float metal = 0.0;
	vec3 emit = vec3(0.0);
	float ax = abs(rp.x);
	if (part < 0.5) {
		c = skin(rp);
		// dark claws for nails at the fingertips
		float tip = smoothstep(1.135, 1.15, ax);
		c = mix(c, nail_col, tip);
		rough = mix(0.5, 0.25, tip);
		spec = mix(0.38, 0.6, tip);
	} else if (part < 1.5) {
		// the under-suit: green quilted cloth in small squares (the torso above the collar is his skin; the sleeves,
		// COLOR.a 0.5, are all suit)
		vec2 q = vec2((rp.x + rp.z) * 60.0, rp.y * 60.0);
		vec2 g = abs(fract(q) - 0.5);
		float seam = smoothstep(0.4, 0.5, max(g.x, g.y));
		seam = mix(seam, 0.25, smoothstep(0.3, 1.0, length(fwidth(q))));
		c = mix(suit_hi_col, suit_col, 0.5 + 0.4 * seam) * (0.9 + 0.15 * n3(rp * 300.0));
		rough = 0.7;
		spec = 0.3;
		float sk = smoothstep(SKIN_Y - 0.004, SKIN_Y + 0.004, rp.y) * step(0.75, vc.a);
		c = mix(c, skin(rp), sk);
		rough = mix(rough, 0.5, sk);
	} else if (part < 2.5) {
		float a = vc.a;
		// dark plate like cold iron gone to stone: broad mottling, fine grain, nicks; lighter on the bevel
		float mott = n3(rp * 40.0);
		float grain = n3(rp * vec3(600.0, 160.0, 600.0));
		grain = mix(grain, 0.5, smoothstep(0.3, 1.0, length(fwidth(rp)) * 600.0));
		c = armour_col * (0.86 + 0.22 * mott) * (0.94 + 0.1 * grain);
		float nick = smoothstep(0.82, 0.9, n3(rp * 220.0));
		c = mix(c, armour_hi_col, nick * 0.3);
		rough = 0.4;
		spec = 0.5;
		metal = 0.5;
		if (a > 0.85) {
			// the top: a faint inner border pressed in, and what is lit on it
			vec2 uv = UV;
			vec2 e = min(uv, 1.0 - uv);
			float rim = 1.0 - smoothstep(0.06, 0.1, min(e.x, e.y));
			c *= 1.0 - 0.15 * rim * (1.0 - smoothstep(0.02, 0.05, min(e.x, e.y)));
			float lit = 0.0;
			if (vc.r > 0.75) {
				// the core: a square frame, then a plus of five lit squares in it (the middle brightest)
				float frame = sq_in(uv, vec2(0.5), 0.4) * (1.0 - sq_in(uv, vec2(0.5), 0.36));
				c = mix(c, armour_hi_col * 0.8, frame);
				lit = sq_in(uv, vec2(0.5), 0.12);
				float arms = sq_in(uv, vec2(0.5, 0.21), 0.07) + sq_in(uv, vec2(0.5, 0.79), 0.07)
						+ sq_in(uv, vec2(0.21, 0.5), 0.07) + sq_in(uv, vec2(0.79, 0.5), 0.07);
				lit = max(lit, arms * 0.7);
			} else if (vc.r > 0.25) {
				// one lit square near its inner top corner (on a pectoral block: toward the breastbone)
				vec2 cc = vec2(rp.x > 0.0 ? 0.25 : 0.75, 0.68);
				if (rp.y < 1.42 || ax > 0.6) { cc = vec2(0.5); }
				lit = sq_in(uv, cc, 0.1);
				c = mix(c, armour_hi_col * 0.7, sq_in(uv, cc, 0.14) * (1.0 - lit));
			}
			if (lit > 0.0) {
				vec3 g = mix(glow_deep_col, glow_col, 0.6 + 0.4 * lit);
				c = mix(c, g * 0.7, lit);
				emit += L(g) * lit * 1.2;
				rough = mix(rough, 0.3, lit);
				metal = mix(metal, 0.0, lit);
			}
		} else if (a > 0.7) {
			// plain plate (the sabatons)
		} else if (a > 0.4) {
			// the bevel: worn bright on its edge
			c = mix(c, armour_hi_col * (0.9 + 0.2 * grain), 0.55);
			rough = 0.38;
			spec = 0.55;
		} else {
			// the sides: redstone-red light in the seams between the blocks
			// (lit along its top edge; a tall side, the pauldrons', goes dark plate lower down)
			vec3 g = mix(glow_col, glow_deep_col, 0.35);
			float band = 1.0 - smoothstep(0.3, 0.65, UV.y);
			c = mix(c * 0.7, g * 0.5, band);
			emit += L(g) * 0.9 * band;
			rough = 0.6;
			metal = 0.0;
		}
	} else if (part < 3.5) {
		// the belt: dark leather, a stitched line along each edge
		c = belt_col * (0.85 + 0.25 * n3(rp * vec3(80.0, 400.0, 80.0)));
		float e = min(abs(rp.y - 1.326), abs(rp.y - 1.368));
		float st = (1.0 - smoothstep(0.0006, 0.0011, e)) * step(0.5, fract((rp.x + rp.z) * 180.0));
		c = mix(c, belt_col * 1.8, st * 0.6);
		rough = 0.6;
		spec = 0.35;
	} else if (part > 4.5) {
		if (!FRONT_FACING) {
			// the coat's lining: dark green
			c = coat_dark_col * (0.8 + 0.2 * n3(rp * 60.0));
			rough = 0.8;
			spec = 0.25;
		} else {
			// the coat skirt: green wool with soft folds; a lighter green border down its front edges and round the
			// hem, stepped like pixels on its inner side; redstone lines over the cloth
			float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
			c = coat_col * (0.93 + 0.1 * n3(rp * vec3(30.0, 8.0, 30.0)));
			c = mix(coat_dark_col, c, 0.6 + 0.4 * pow(facing, 0.5));
			float e = UV.x < UV2.x * 0.5 ? UV.x : 9.0;            // from the front edge (the vent's edge plain)
			float hh = rp.y - coat_hem;
			float step_w = 0.024 + 0.012 * mod(floor(UV.x / 0.024) + floor(rp.y / 0.024), 2.0);
			float be = min(e, hh);
			float bord = 1.0 - smoothstep(step_w - 0.001, step_w + 0.001, be);
			c = mix(c, mix(coat_col, coat_hi_col, 0.55), bord);
			c = mix(c, coat_dark_col, band_(be - step_w - 0.002, 0.0012));
			float rs = circuit(vec2(UV.x, rp.y), 0.036, 21) * step(0.05, be);
			float dust = n3(rp * 900.0);
			float sig = 0.8 + 0.2 * sin(rp.y * 9.0 + rp.x * 5.0 - TIME * 1.3);
			c = mix(c, mix(glow_deep_col, glow_col, 0.5 + 0.5 * dust), rs);
			emit += L(glow_col) * rs * 0.7 * sig * (0.85 + 0.3 * dust);
			rough = mix(0.82, 0.5, rs);
			spec = 0.28;
		}
	} else {
		// claws: dark, glossy
		c = nail_col * (0.9 + 0.2 * n3(rp * 500.0));
		rough = 0.22;
		spec = 0.6;
	}
	ALBEDO = L(clamp(c, 0.0, 1.0));
	ROUGHNESS = rough;
	SPECULAR = spec;
	METALLIC = metal;
	EMISSION = emit;
}
"""
