# Master Builder (angel; Dec 15, "Angel Theo" until v0.15; the angel half of a pair the players asked for, drawn by Ted's wife: an idle sheet of eight
# frames and a portrait). A friendly stylized game character carrying the picture's traits (hair, beard, colouring,
# build, outfit), in the tall skins' style; not a portrait. On the tall men's figure (tall_figure_m.gd, M), built from
# the Alchemist's coat (alchemist.gd: its coat body, skirt on Krampus's coat panels, standing collar and boots):
#   - his head (theo_angel_head.gd, from a copy of amari_head.gd): a man in his forties, short dark-brown hair greying
#     at the sides, a neat short grey-brown beard, kind blue-grey eyes, a gentle closed smile;
#   - a long charcoal-brown coat to his ankles, open down the front, lined in emerald satin (the skirt two-sided: its
#     back faces are the lining, as are the wide sleeves'), copper-bordered bands down both front edges and round the
#     hem with a running key pattern, little copper four-point stars scattered over the cloth; a standing collar
#     lined in emerald with a copper diamond brooch and an amber stone at the throat;
#   - a dark steel breastplate in the coat's opening (lames below the chest, a ridge down the middle, copper rivets),
#     and dark plated pauldrons (a domed cap and two lames, copper-rimmed) over the shoulders;
#   - wide bell sleeves with copper key-pattern cuffs, a dark under-sleeve to the wrist, bare hands;
#   - a brown leather belt with a square steel buckle; under it a long dark tabard down the coat's open front, copper
#     bordered, a key band and a diamond over its pointed end; dark trousers; dark leather boots with two straps each;
#   - big emerald-green feathered wings (theo_angel_wings.gd), on steel mount plates on the coat's back;
#   - his black cat (theo_angel_cat.gd): sitting on his right shoulder's pauldron (where the picture has it), amber
#     eyes, a tiny gold halo of its own; rigid on the chest bone and alive in its own shader on its own clock;
#   - no crown of his own: the picture's plain gold halo is the team's default.
# Dec 16, reworked from the new pictures (he loves building redstone circuits; his favourite colour is green): the same
# shapes, repainted. The coat a green wool with gold trim and a cream lining, the copper stars gone for redstone-red
# circuit lines (right-angle traces with square pads, glowing softly, a slow signal swelling through them: `circuit()`);
# the breastplate and pauldrons brown leather (lines tooled into the breastplate), leather bracers under the sleeves,
# dark-brown trousers, brown boots; the stones at the throat and on the tabard's point redstone, glowing; vibrant blue
# eyes; the cat's eyes yellow-green. (Nothing taken from any game's textures or logos: just circuits and pixels.)
# Model space at rest (tall_kit.gd: KayKit units, +Z his front, +X his left, the T-pose), skinned by K's Bag; one shader
# (SHADER) paints everything but his head, his wings and the cat from the rest position, part id, COLOR and UVs.
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const M = preload("res://scripts/tall/tall_figure_m.gd")
const H = preload("res://scripts/tall/theo_angel_head.gd")
const KR = preload("res://scripts/tall/krampus.gd")
const CAT = preload("res://scripts/tall/theo_angel_cat.gd")

const NAME := "TheoAngel"
const LABEL := "Master Builder"   # (v0.15, Dec 17: was "Angel Theo"; the id stays TheoAngel so owners keep him)
const ROLE := "angel"
const CROWN := ""
const CROWN_LABEL := ""
# Colours as seen (matched to the picture by eye; the shader turns them linear once).
const PALETTE := {
	"skin": "#d9b293",
	# (Dec 16, the rework from the new pictures: a green tunic-coat, gold trim, a cream lining, brown leather where the
	# steel was, redstone-red circuit lines and stones)
	"coat": "#1f5c26", "coat_dark": "#0b2a10", "coat_hi": "#4c9a52",
	"copper": "#cfa548", "copper_dark": "#5e4515", "copper_hi": "#fbe7a8",
	"lining": "#ece4d0", "lining_dark": "#a89c82", "lining_hi": "#ffffff",
	"steel": "#7a4a2a", "steel_dark": "#2e1a0e", "steel_hi": "#c89a70",
	"cloth": "#3a2a1f",
	"leather": "#6b3c21", "leather_dark": "#32190b",
	"boot": "#5b3a22", "sole": "#1c140e",
	"gem": "#ff3a22",
	"red": "#ff2f1c", "red_deep": "#7a0c06",
}

# Part ids (CUSTOM0.w, SHADER).
const P_SKIN := 0.0
const P_COAT := 1.0        # COLOR.a: 1 the body (UV.x round from his left front edge, m; UV2.x the row's length), 0.8 the
                           # skirt (the same from his right front edge), 0.6 a sleeve (UV.x round 0..1), 0.5 the collar's
                           # outside (UV.y 0 its foot .. 1 its top). Back faces: the emerald lining.
const P_LINING := 2.0      # the collar's inside
const P_COPPER := 3.0
const P_STEEL := 4.0       # COLOR.a: 1 the breastplate, 0.8 a pauldron's cap, 0.6 a lame, 0.5 a wing's mount plate, 0.3 plain
const P_CLOTH := 5.0       # COLOR.a: 1 the trousers, 0.6 the under-sleeve
const P_BOOT := 6.0        # COLOR.a: 1 the leather, 0.5 the sole, 0.3 a strap
const P_LEATHER := 7.0     # the belt and the mounts' strap (UV.x across -1..1, UV.y along in m)
const P_GEM := 8.0
const P_TABARD := 9.0      # UV.x across (m, 0 its middle), UV.y down from its top (m); UV2.x how far above its point (m)

# (the ankle-length coat shortens his stride a little: gown_modifier.gd, before the rig's crouch)
const LEG_SWING := {
	"keep": {"upperleg.l": 0.74, "upperleg.r": 0.74, "lowerleg.l": 0.76, "lowerleg.r": 0.76},
	"crouched": {"upperleg.l": 0.45, "upperleg.r": 0.45, "lowerleg.l": 0.6, "lowerleg.r": 0.6},
}

static var _cache := {}


# ================================================================ the pieces Characters asks for

static func add(sk: Skeleton3D, slot: String, role: String, skin_hex: String) -> void:
	var skin: String = skin_hex if skin_hex != "" else str(H.PALETTE["skin"])
	var m := material(skin, false)
	var two := material(skin, true)
	var panels: bool = KR.CoatPanels.ensure_bones(sk)    # (before the first K.put makes the skin)
	match slot:
		"head":
			var pal := {}
			if skin_hex != "":
				pal["skin"] = skin_hex
			H.add(sk, role, pal)
		"upper":
			K.put(sk, "TA_Body", _body_mesh(), m)
			K.put(sk, "TA_Plate", _plate_mesh(), m)
			K.put(sk, "TA_Coat", _coat_mesh(), m)
			K.put(sk, "TA_Sleeves", _sleeves_mesh(), two)
			K.put(sk, "TA_Skirt", KR.CoatPanels.remapped(_skirt_mesh(), sk, panels), two)
			K.put(sk, "TA_Tabard", KR.CoatPanels.remapped(_tabard_mesh(), sk, panels), two)
			K.put(sk, "TA_Trims", _trims_mesh(), m)
			K.put(sk, "TA_Belt", _belt_mesh(), m)
			K.put(sk, "TA_Pauldrons", _pauldrons_mesh(), m)
			K.put(sk, "TA_WingMounts", _wing_mounts_mesh(), m)
			# his cat on his right shoulder (rigid on the chest bone, alive in its shader)
			CAT.add(sk, cat_perch())
			if panels:
				var cp: SkeletonModifier3D = KR.CoatPanels.new()
				cp.name = "CoatPanels"
				sk.add_child(cp)
			var swing: SkeletonModifier3D = load("res://scripts/tall/gown_modifier.gd").new()
			swing.name = "CoatStride"
			swing.keep = LEG_SWING["keep"]
			swing.crouched = LEG_SWING["crouched"]
			sk.add_child(swing)
		"lower":
			K.put(sk, "TA_Legs", _legs_mesh(), m)


static func hull() -> PackedVector3Array:
	return H.hull()


# (no crown of his own: the team's plain gold halo)
static func crown(_hull: PackedVector3Array) -> Node3D:
	var n := Node3D.new()
	n.name = "TheoAngelCrown"
	return n


static func wings(skin := "") -> Node3D:
	return load("res://scripts/tall/theo_angel_wings.gd").wings(skin)


# ================================================================ small tools

static func g(x: float, s: float) -> float:
	return exp(-(x / s) * (x / s))


static func _smaxf(a: float, b: float, k: float) -> float:
	return 0.5 * (a + b + sqrt((a - b) * (a - b) + k * k))


# The torso angle (M.torso_point's a) of a point near the torso.
static func _surf_a(p: Vector3) -> float:
	var y := clampf(p.y, M.CROTCH_Y, M.TOP_Y)
	var hw := K.curve(M._col(M.TORSO, 1), y)
	var hd := K.curve(M._col(M.TORSO, 2), y)
	var zc := K.curve(M._col(M.TORSO, 3), y)
	return atan2((p.z - zc) / hd, p.x / hw)


static func _surf_n(p: Vector3) -> Vector3:
	return M.torso_normal(clampf(p.y, 1.0, 1.94), _surf_a(p), 1.0)


# A lathe round `axis` through c: prof = [[r, h], ...] (bottom middle, out, up, back in at the top).
static func _lathe(b, c: Vector3, axis: Vector3, x0: Vector3, prof: Array, segs: int) -> void:
	var ax := axis.normalized()
	var xa := (x0 - ax * x0.dot(ax)).normalized()
	var ya := ax.cross(xa)
	var base: int = b.v.size()
	var m := prof.size()
	for i in m:
		for j in segs:
			var a := TAU * j / segs
			var r := float(prof[i][0])
			b.add(c + ax * float(prof[i][1]) + (xa * cos(a) + ya * sin(a)) * r, Vector2(float(j) / segs, float(i) / (m - 1)))
	for i in m - 1:
		var dr := float(prof[i + 1][0]) - float(prof[i][0])
		var dh := float(prof[i + 1][1]) - float(prof[i][1])
		for j in segs:
			var j2 := (j + 1) % segs
			var a := TAU * (j + 0.5) / segs
			var o := (xa * cos(a) + ya * sin(a)) * dh - ax * dr
			b.tri(base + i * segs + j, base + i * segs + j2, base + (i + 1) * segs + j2, o)
			b.tri(base + i * segs + j, base + (i + 1) * segs + j2, base + (i + 1) * segs + j, o)


# A domed copper rivet at p facing n, r its radius.
static func _rivet(b, p: Vector3, n: Vector3, r: float) -> void:
	b.group()
	b.paint(Color(1, 1, 1, 1), P_COPPER)
	var x0 := Vector3.UP.cross(n)
	if x0.length_squared() < 0.01:
		x0 = Vector3.RIGHT
	_lathe(b, p - n * 0.001, n, x0, [[0.0, 0.0], [r, 0.0], [r * 0.9, r * 0.45], [r * 0.5, r * 0.72], [0.0, r * 0.8]], 7)


# ================================================================ the coat's shape (the Alchemist's)

const WAIST := 1.3             # the coat body's bottom (inside the skirt's top, under the belt)
const SKIRT_TOP := 1.352       # (under the belt's top edge)
const HEM_Y := 0.215           # the skirt's hem (at his ankles: the boots show under it)
const NECK_TOP := 1.893        # the coat body's top (the collar stands on it)

# The opening's half width down his front (x on the coat's surface): narrow at his throat, widest over his chest.
const OPEN := [[1.26, 0.07], [1.37, 0.072], [1.45, 0.078], [1.55, 0.086], [1.65, 0.09], [1.75, 0.086], [1.82, 0.078],
		[1.87, 0.07], [1.9, 0.066]]


static func open_x(y: float) -> float:
	return K.curve(OPEN, y)


# The opening's edge as an angle from his front (th: 0 his front, + his left).
static func th_open(y: float) -> float:
	return PI * 0.5 - M.front_a(minf(y, M.TOP_Y), open_x(y))


# How far the coat stands off his body at (y, a): a little room over the chest (and the breastplate), straight past
# the belly.
const FRONT_FILL := [[1.25, 0.012], [1.36, 0.017], [1.45, 0.021], [1.55, 0.02], [1.64, 0.017], [1.72, 0.014], [1.8, 0.009],
		[1.87, 0.003], [1.95, 0.0]]
static func coat_d(y: float, a: float) -> float:
	var s := sin(a)
	var front := smoothstep(0.15, 0.8, s)
	var back := smoothstep(0.2, 0.85, -s)
	return 0.014 + K.curve(FRONT_FILL, y) * front + 0.004 * back * g(y - 1.68, 0.12)


# The breastplate's distance off him (inside the coat by half a centimetre and more).
static func plate_d(y: float, a: float) -> float:
	return 0.0068 + 0.6 * K.curve(FRONT_FILL, y) * smoothstep(0.15, 0.8, sin(a))


# A point on the coat at (y, a), `extra` further out (drawn in under each arm's root, where the sleeve covers it).
static func coat_pt(y: float, a: float, extra := 0.0) -> Vector3:
	var dip := M._root_dip(y, a) * 2.5
	return M.torso_out(y, a, coat_d(y, a) + extra - dip, 1.0)


# ================================================================ the body: trousers over his hips, under-sleeves, hands

static func _body_mesh() -> ArrayMesh:
	if _cache.has("body"):
		return _cache["body"]
	var b := K.Bag.new()
	b.use(M.rule())
	# the trousers over his hips (seen up the open front of the skirt), up inside the breastplate
	b.paint(Color(1, 1, 1, 1), P_CLOTH)
	M.torso(b, 16, 1.0, 0.004, M.CROTCH_Y, 1.33)
	for side: float in [-1.0, 1.0]:
		# the dark under-sleeve from inside the bell sleeve down to his wrist, then his bare wrist and hand
		b.group()
		b.paint(Color(1, 1, 1, 0.6), P_CLOTH)
		M.arm_tube(b, side, 0.72, 0.952, 0.0035, 14, false)
		b.group()
		b.paint(Color(1, 1, 1, 1), P_SKIN)
		M.arm_tube(b, side, 0.944, 0.985, 0.0, 14, false)
		b.group()
		M.hand(b, side, 0.0)
	_cache["body"] = b.commit()
	return _cache["body"]


# ================================================================ the breastplate (in the coat's opening)

const PLATE_TOP := 1.888
const PLATE_LO := 1.3          # (its bottom under the belt)


static func _plate_mesh() -> ArrayMesh:
	if _cache.has("plate"):
		return _cache["plate"]
	var b := K.Bag.new()
	b.use(M.rule())
	b.paint(Color(1, 1, 1, 1), P_STEEL)
	var cols := 30
	var nr := 26
	var rows := []
	for i in nr + 1:
		var v := float(i) / nr
		var row := []
		var y := lerpf(PLATE_LO, PLATE_TOP, v)
		for j in cols + 1:
			var th := lerpf(-1.25, 1.25, float(j) / cols)
			var a := PI * 0.5 - th
			row.append(M.torso_out(y, a, plate_d(y, a), 1.0))
		rows.append(row)
	b.grid(rows, func(p: Vector3) -> Vector3: return _surf_n(p))
	# copper rivets at each lame's ends, just inside the coat's opening
	for y: float in [1.405, 1.455, 1.505, 1.555]:
		for side: float in [-1.0, 1.0]:
			var x := (open_x(y) - 0.016) * side
			var a := M.front_a(y, x)
			var p := M.torso_out(y, a, plate_d(y, a), 1.0)
			_rivet(b, p, _surf_n(p), 0.0052)
	_cache["plate"] = b.commit()
	return _cache["plate"]


# ================================================================ the coat: body

static func _coat_mesh() -> ArrayMesh:
	if _cache.has("coat"):
		return _cache["coat"]
	var b := K.Bag.new()
	b.use(M.rule())
	b.paint(Color(1, 1, 1, 1), P_COAT)
	var cols := 44
	var rows := []
	var uvs := []
	var uv2s := []
	for y: float in _coat_ys():
		var t0 := th_open(y)
		var row := []
		for j in cols + 1:
			var th := lerpf(t0, TAU - t0, float(j) / cols)
			row.append(coat_pt(y, PI * 0.5 - th))
		var arc := [0.0]
		for j in cols:
			arc.append(float(arc[j]) + (row[j + 1] as Vector3).distance_to(row[j]))
		var u := []
		var u2 := []
		for j in cols + 1:
			u.append(Vector2(arc[j], y))
			u2.append(Vector2(arc[cols], 0.0))
		rows.append(row)
		uvs.append(u)
		uv2s.append(u2)
	b.grid(rows, func(p: Vector3) -> Vector3: return _surf_n(p), false, uvs, uv2s)
	_cache["coat"] = b.commit()
	return _cache["coat"]


# The coat body's ring heights: closer over the shoulders and round the chest's fullest.
static func _coat_ys() -> Array:
	var out := [WAIST]
	var y := WAIST
	while y < NECK_TOP - 0.004:
		var step := 0.03
		step = minf(step, lerpf(0.03, 0.008, g(y - 1.9, 0.05)))
		step = minf(step, lerpf(0.03, 0.016, g(y - 1.62, 0.06)))
		y = minf(y + step, NECK_TOP)
		out.append(y)
	if out[-1] < NECK_TOP:
		out.append(NECK_TOP)
	return out


# ================================================================ the sleeves: wide bells, lined in emerald

const SLEEVE_END := 0.915
const BELL := 0.026            # how much wider than the forearm the sleeve's mouth is


static func _sleeves_mesh() -> ArrayMesh:
	if _cache.has("sleeves"):
		return _cache["sleeves"]
	var b := K.Bag.new()
	b.use(M.rule())
	for side: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(1, 1, 1, 0.6), P_COAT)
		var srings := []
		for x: float in _sleeve_xs():
			var ring := []
			for j in 18:
				ring.append(_sleeve_pt(side, x, TAU * j / 18.0))
			srings.append(ring)
		# (the mouth turned in a little: its lining shows round the cuff's edge)
		var last: Array = srings[-1]
		var lip := []
		var cend := M.arm_center(side, SLEEVE_END)
		for p: Vector3 in last:
			lip.append(p - ((p - cend) * Vector3(0, 1, 1)).normalized() * 0.006 - Vector3(0.004 * side, 0, 0))
		srings.append(lip)
		b.tube(srings, false)
	_cache["sleeves"] = b.commit()
	return _cache["sleeves"]


static func _sleeve_xs() -> Array:
	var out := []
	var x := M.ARM_X0
	while x < SLEEVE_END - 0.002:
		out.append(x)
		var step := 0.028
		step = minf(step, lerpf(0.028, 0.005, g(x - M.ARM_X0, 0.025)))
		step = minf(step, lerpf(0.028, 0.012, g(x - 0.26, 0.07)))
		step = minf(step, lerpf(0.028, 0.014, g(x - M.ELBOW_X, 0.05)))
		step = minf(step, lerpf(0.028, 0.016, g(x - SLEEVE_END, 0.06)))
		x += step
	out.append(SLEEVE_END)
	return out


# The sleeve at x, phi: out of the coat at the root (the coat's distance out where each part of the root's foot loop
# lies), then close over the upper arm, opening into a bell from below the elbow to the cuff.
static func _sleeve_raw(side: float, x: float, phi: float) -> Vector3:
	var s := clampf((x - M.ARM_X0) / (M.ARM_JOIN - M.ARM_X0), 0.0, 1.0)
	var f: Array = M._foot(phi)
	var fy := float(f[4].x)
	var fa := float(f[4].y)
	var at_foot := coat_d(fy, fa) - M._root_dip(fy, fa) * 2.5
	var d := lerpf(at_foot, 0.0085, smoothstep(0.0, 1.0, s))
	if s >= 1.0:
		d = 0.0085
	d += 0.003 * smoothstep(0.5, 0.9, x)
	return M.arm_point(side, x, phi, d)


static func _sleeve_pt(side: float, x: float, phi: float) -> Vector3:
	var here := _sleeve_raw(side, x, phi)
	var stiff := 0.6 * smoothstep(0.4, 0.55, x)
	if stiff <= 0.0:
		return here
	var c := M.arm_center(side, x)
	var x0 := 0.46
	var r0 := (_sleeve_raw(side, x0, phi) - M.arm_center(side, x0)).length()
	var t := clampf((x - x0) / (SLEEVE_END - x0), 0.0, 1.0)
	var a := r0 + 0.004 * t + BELL * pow(smoothstep(0.62, SLEEVE_END, x), 1.5)
	var m := (M.arm_point(side, x, phi) - c).length() + 0.0065
	var r := _smaxf(a, m, 0.006)
	var fold := 0.004 * pow(sin(clampf((x - 0.56) / 0.15, 0.0, 1.0) * PI * 2.5), 2.0) * smoothstep(0.54, 0.58, x) \
			* smoothstep(0.72, 0.68, x) * smoothstep(-0.4, 0.7, sin(phi))
	# (the bell's mouth in soft folds)
	fold += 0.004 * sin(phi * 5.0 + 0.7) * smoothstep(0.7, SLEEVE_END, x)
	var stiffp := c + (here - c).normalized() * (r + fold)
	return here.lerp(stiffp, stiff)


# ================================================================ the skirt: on Krampus's four coat panels

# [y, half width, half depth, centre z]: from the waist (just outside the coat's body there) flaring to the hem; it
# hangs straighter behind than at the sides (the wings fold down his back).
const SKIRT := [[0.215, 0.35, 0.262, -0.006], [0.42, 0.332, 0.245, -0.005], [0.6, 0.306, 0.226, -0.004],
		[0.8, 0.281, 0.206, -0.002], [0.98, 0.257, 0.186, 0.0], [1.1, 0.239, 0.167, -0.003], [1.2, 0.224, 0.151, -0.004],
		[1.29, 0.212, 0.14, -0.002], [1.36, 0.205, 0.136, 0.004]]


static func _skirt_col(k: int) -> Array:
	var key := "skirt_col_%d" % k
	if not _cache.has(key):
		_cache[key] = SKIRT.map(func(r): return [r[0], r[k]])
	return _cache[key]


static func _skirt_point(y: float, a: float) -> Vector3:
	var hw := K.curve(_skirt_col(1), y)
	var hd := K.curve(_skirt_col(2), y)
	var zc := K.curve(_skirt_col(3), y)
	var c := cos(a)
	var s := sin(a)
	var p := Vector3(signf(c) * pow(absf(c), 0.85) * hw, y, signf(s) * pow(absf(s), 0.85) * hd + zc)
	# soft folds, deepening toward the hem
	var fold := 1.0 + 0.03 * sin(a * 7.0 + 1.1) * smoothstep(1.25, 0.6, y) + 0.012 * sin(a * 13.0 + 0.4) * smoothstep(1.1, 0.5, y)
	return Vector3(p.x * fold, y, zc + (p.z - zc) * fold)


# The skirt's opening down his front (x of each front edge): the coat's at the waist, widening to the hem.
static func _skirt_open_x(y: float) -> float:
	return lerpf(open_x(SKIRT_TOP), 0.175, pow(smoothstep(SKIRT_TOP, HEM_Y, y), 1.1))


# Half the opening as an angle round the skirt (found where its edge has that x).
static func _gap(y: float) -> float:
	var want := _skirt_open_x(y)
	var lo := 0.0
	var hi := 1.3
	for i in 20:
		var mid := (lo + hi) * 0.5
		if _skirt_point(y, PI * 0.5 - mid).x < want:
			lo = mid
		else:
			hi = mid
	return (lo + hi) * 0.5


static func _skirt_weights(p: Vector3) -> Dictionary:
	var dz := p.z - 0.02
	var a := absf(atan2(p.x, dz))
	var h := smoothstep(1.33, 1.02, p.y)
	var fr := smoothstep(2.05, 1.05, a)
	var sl := smoothstep(-0.22, 0.22, p.x / maxf(Vector2(p.x, dz).length(), 0.001))
	var out := {}
	var base := M.body_weights(p)
	for k in base:
		out[k] = base[k] * (1.0 - h)
	var st: Array = KR.CoatPanels.STANDINS
	out[st[0]] = h * sl * fr + 0.0001
	out[st[1]] = h * (1.0 - sl) * fr + 0.0001
	out[st[2]] = h * sl * (1.0 - fr) + 0.0001
	out[st[3]] = h * (1.0 - sl) * (1.0 - fr) + 0.0001
	return M._top4(out)


static func _skirt_mesh() -> ArrayMesh:
	if _cache.has("skirt"):
		return _cache["skirt"]
	var b := K.Bag.new()
	b.use(_skirt_weights)
	b.paint(Color(1, 1, 1, 0.8), P_COAT)
	var rows := []
	var uvs := []
	var uv2s := []
	var cols := 52
	var nr := 30
	for i in nr + 1:
		var t := float(i) / nr
		var y := lerpf(SKIRT_TOP, HEM_Y, t)
		var gp := _gap(y)
		var row := []
		for j in cols + 1:
			var a := PI * 0.5 - gp - (TAU - 2.0 * gp) * float(j) / cols
			var p := _skirt_point(y, a)
			if i == nr:
				p.y -= 0.006 * K.noise2(j * 0.6, 2.0)
			row.append(p)
		var arc := [0.0]
		for j in cols:
			arc.append(float(arc[j]) + (row[j + 1] as Vector3).distance_to(row[j]))
		var u := []
		var u2 := []
		for j in cols + 1:
			u.append(Vector2(arc[j], y))
			u2.append(Vector2(arc[cols], 0.0))
		rows.append(row)
		uvs.append(u)
		uv2s.append(u2)
	# (rows run his left edge round behind him to his right: reversed, so UV.x starts at his right front edge)
	for i in rows.size():
		rows[i].reverse()
		var L: float = (uv2s[i][0] as Vector2).x
		var u: Array = uvs[i]
		u.reverse()
		for j in u.size():
			u[j] = Vector2(L - (u[j] as Vector2).x, (u[j] as Vector2).y)
	b.grid(rows, func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z - 0.02), false, uvs, uv2s)
	# a copper roll down each front edge and round the hem
	b.paint(Color(1, 1, 1, 1), P_COPPER)
	for side: float in [-1.0, 1.0]:
		var pts := []
		for i in 31:
			var y := lerpf(SKIRT_TOP - 0.004, HEM_Y + 0.003, float(i) / 30.0)
			pts.append(_skirt_point(y, PI * 0.5 - _gap(y) * side))
		b.group()
		b.round_tube(pts, Vector3.BACK, 6, func(_t: float) -> float: return 0.0026)
	_cache["skirt"] = b.commit()
	return _cache["skirt"]


# ================================================================ the tabard: down the skirt's opening from the belt

const TABARD_TOP := 1.33
const TABARD_TIP := 0.3        # its point (the sides end higher: TABARD_V above it)
const TABARD_V := 0.075


static func tabard_w(y: float) -> float:
	return lerpf(0.074, 0.092, smoothstep(TABARD_TOP, TABARD_TIP, y))


static func _tabard_mesh() -> ArrayMesh:
	if _cache.has("tabard"):
		return _cache["tabard"]
	var b := K.Bag.new()
	b.use(_skirt_weights)
	b.paint(Color(1, 1, 1, 1), P_TABARD)
	var rows := []
	var uvs := []
	var uv2s := []
	var nu := 14
	var nv := 30
	for i in nv + 1:
		var v := float(i) / nv
		var row := []
		var urow := []
		var u2row := []
		for j in nu + 1:
			var u := lerpf(-1.0, 1.0, float(j) / nu)
			var bot := TABARD_TIP + TABARD_V * absf(u)
			var y := lerpf(TABARD_TOP, bot, v)
			var w := tabard_w(y)
			var x := u * w
			var zf := _skirt_point(y, PI * 0.5).z
			# (in front of the skirt's front line, curving back a little at its sides; a soft swing of folds)
			var z := zf + 0.007 - 0.22 * x * x + 0.002 * sin(u * 5.0 + 0.5) * smoothstep(1.1, 0.5, y)
			row.append(Vector3(x, y, z))
			urow.append(Vector2(x, TABARD_TOP - y))
			u2row.append(Vector2(y - bot, w))
		rows.append(row)
		uvs.append(urow)
		uv2s.append(u2row)
	b.grid(rows, func(_p: Vector3) -> Vector3: return Vector3(0, 0, 1), false, uvs, uv2s)
	_cache["tabard"] = b.commit()
	return _cache["tabard"]


# ================================================================ the trims: collar, front edges, cuffs, brooch

# A point on the collar: th round from his front (toward his left), v 0 its foot (inside the coat's top) .. 1 its top;
# off: + outward, - inward (its two faces).
static func collar_pt(th: float, v: float, off: float) -> Vector3:
	var a := PI * 0.5 - th
	var y0 := NECK_TOP - 0.012
	var p0 := coat_pt(NECK_TOP, a)
	var zc := M.neck_zc(NECK_TOP)
	var hv := Vector2(p0.x, (p0.z - zc) / 1.05)
	var r0 := hv.length() - 0.003
	var dirh := hv / maxf(r0, 1e-5)
	dirh = dirh.normalized()
	var back := 0.5 - 0.5 * cos(th)
	var ytop := lerpf(1.94, 1.972, back)
	var y := lerpf(y0, ytop, v)
	var r := r0 + 0.003 * v + 0.007 * v * v + off
	return Vector3(dirh.x * r, y, zc + dirh.y * r * 1.05)


static func _trims_mesh() -> ArrayMesh:
	if _cache.has("trims"):
		return _cache["trims"]
	var b := K.Bag.new()
	b.use(M.rule())
	b.paint(Color(1, 1, 1, 1), P_COPPER)
	# ---- the front edges: a copper roll from his waist up the opening to the collar
	for side: float in [-1.0, 1.0]:
		var edge := []
		for i in 26:
			var y := lerpf(WAIST + 0.004, NECK_TOP - 0.002, float(i) / 25.0)
			var a := M.front_a(y, open_x(y) * side)
			edge.append(coat_pt(y, a, 0.0016))
		b.group()
		b.round_tube(edge, Vector3.UP, 6, func(_t: float) -> float: return 0.0028, false)
	# ---- the standing collar: round the back of his neck from one front edge to the other, flaring out; coat cloth
	# outside, emerald inside, a copper roll round its top and down its front edges (riding the chest: the neck turns
	# in it)
	b.use(["chest"])
	var tc := th_open(NECK_TOP)
	var ccols := 32
	var cr := 8
	var outs := []
	var ins := []
	var cuv := []
	for i in cr + 1:
		var v := float(i) / cr
		var ro := []
		var ri := []
		var u := []
		for j in ccols + 1:
			var th := lerpf(tc, TAU - tc, float(j) / ccols)
			ro.append(collar_pt(th, v, 0.0022))
			ri.append(collar_pt(th, v, -0.0022))
			u.append(Vector2(float(j) / ccols, v))
		outs.append(ro)
		ins.append(ri)
		cuv.append(u)
	var zc := M.neck_zc(NECK_TOP)
	b.group()
	b.paint(Color(1, 1, 1, 0.5), P_COAT)
	b.grid(outs, func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z - zc), false, cuv)
	b.group()
	b.paint(Color(1, 1, 1, 1), P_LINING)
	b.grid(ins, func(p: Vector3) -> Vector3: return -Vector3(p.x, 0.0, p.z - zc), false, cuv)
	b.paint(Color(1, 1, 1, 1), P_COPPER)
	var top := []
	for j in ccols + 1:
		top.append(collar_pt(lerpf(tc, TAU - tc, float(j) / ccols), 1.0, 0.0))
	b.group()
	b.round_tube(top, Vector3.UP, 6, func(_t: float) -> float: return 0.0029, false)
	for e: float in [tc, TAU - tc]:
		var fe := []
		for i in cr + 1:
			fe.append(collar_pt(e, float(i) / cr, 0.0))
		b.group()
		b.round_tube(fe, Vector3.UP, 6, func(_t: float) -> float: return 0.0029, false)
	# ---- the brooch at his throat: a copper diamond, an amber stone in it
	var by := 1.862
	var bz := M.neck_zc(by) + (M.neck_skin_r(by) + 0.006) * 1.05
	var bc := Vector3(0.0, by, maxf(bz, M.torso_out(by, PI * 0.5, plate_d(by, PI * 0.5), 1.0).z) + 0.004)
	var fwd := Vector3(0, 0.2, 1).normalized()
	b.group()
	b.paint(Color(1, 1, 1, 1), P_COPPER)
	_lathe(b, bc, fwd, Vector3.UP, [[0.0, -0.002], [0.026, -0.002], [0.025, 0.003], [0.018, 0.006], [0.0, 0.006]], 4)
	b.group()
	b.paint(Color(1, 1, 1, 1), P_GEM)
	_lathe(b, bc + fwd * 0.005, fwd, Vector3(1, 1, 0), [[0.0, -0.001], [0.0125, -0.001], [0.0125, 0.003], [0.0075, 0.0068],
			[0.0, 0.0075]], 8)
	# ---- the cuffs: a copper roll round each sleeve's mouth
	b.use(M.rule())
	for side: float in [-1.0, 1.0]:
		var ring := []
		for j in 19:
			var p := _sleeve_pt(side, SLEEVE_END - 0.002, TAU * float(j % 18) / 18.0)
			ring.append(p)
		b.group()
		b.paint(Color(1, 1, 1, 1), P_COPPER)
		b.round_tube(ring, Vector3.RIGHT, 5, func(_t: float) -> float: return 0.0028, false)
	_cache["trims"] = b.commit()
	return _cache["trims"]


# ================================================================ the belt: brown leather, a square steel buckle

const BELT_Y := 1.333
const BELT_H := 0.022          # half its height
const BELT_T := 0.0035         # its thickness


# The belt's line round him at height y, angle a: outside both the coat's body and the skirt's top there.
static func _belt_pt(y: float, a: float, off: float) -> Vector3:
	var p1 := coat_pt(y, a, 0.004)
	var p2 := _skirt_point(y, a)
	var zc := K.curve(_skirt_col(3), y)
	var r1 := Vector2(p1.x, p1.z - zc)
	var r2 := Vector2(p2.x, p2.z - zc)
	var dir := r1.normalized() if r1.length() > 1e-5 else Vector2(0, 1)
	var r := maxf(r1.length(), r2.dot(dir)) + 0.004 + off
	return Vector3(dir.x * r, y, zc + dir.y * r)


static func _belt_mesh() -> ArrayMesh:
	if _cache.has("belt"):
		return _cache["belt"]
	var b := K.Bag.new()
	b.use(M.rule())
	b.paint(Color(1, 1, 1, 1), P_LEATHER)
	var n := 56
	var rows := []
	var uvs := []
	var zc := K.curve(_skirt_col(3), BELT_Y)
	# a closed strap: outer face, bottom edge, inner face, top edge (UV.x across, UV.y along in m)
	var vs := [[1.0, 0.0], [-1.0, 0.0], [-1.0, -1.0], [1.0, -1.0], [1.0, 0.0]]
	for k in vs.size():
		var row := []
		var urow := []
		for j in n + 1:
			var a := PI * 0.5 + TAU * float(j % n) / n
			var e: Array = vs[k]
			row.append(_belt_pt(BELT_Y + float(e[0]) * BELT_H, a, BELT_T * (float(e[1]) * 2.0 + 1.0)))
			urow.append(Vector2(float(e[0]), TAU * 0.27 * float(j) / n))
		rows.append(row)
		uvs.append(urow)
	b.grid(rows, func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z - zc), false, uvs)
	# the buckle: a square steel frame at his front, its bar and prong; the strap's end tucked through
	var f := _belt_pt(BELT_Y, PI * 0.5, BELT_T + 0.002)
	var out := Vector3(0, 0, 1)
	var hw := 0.03
	var hh := 0.03
	var frame := [f + Vector3(-hw, -hh, 0), f + Vector3(hw, -hh, 0), f + Vector3(hw, hh, 0), f + Vector3(-hw, hh, 0), f + Vector3(-hw, -hh, 0)]
	b.group()
	b.paint(Color(1, 1, 1, 0.3), P_STEEL)
	b.sweep(frame, out, 4, func(_i: int, j: int) -> Vector2:
		var c: Vector2 = [Vector2(-0.0055, -0.0032), Vector2(0.0055, -0.0032), Vector2(0.0055, 0.0032), Vector2(-0.0055, 0.0032)][j]
		return c, false)
	b.group()
	b.round_tube([f + Vector3(-hw * 0.2, -hh + 0.004, 0.002), f + Vector3(-hw * 0.2, hh - 0.004, 0.002)], Vector3.BACK, 5,
			func(_t: float) -> float: return 0.0028)
	b.group()
	b.round_tube([f + Vector3(-hw * 0.2, 0, 0.004), f + Vector3(hw * 0.95, 0, 0.0045)], Vector3.UP, 5,
			func(t: float) -> float: return 0.0024 * (1.0 - 0.4 * t))
	# copper studs along the belt
	for da: float in [0.62, -0.62, 1.15, -1.15, 1.75, -1.75, 2.45, -2.45]:
		var a := PI * 0.5 + da
		var p := _belt_pt(BELT_Y, a, BELT_T + 0.0005)
		var nn := Vector3(p.x, 0.0, p.z - zc).normalized()
		_rivet(b, p, nn, 0.0048)
	_cache["belt"] = b.commit()
	return _cache["belt"]


# ================================================================ the pauldrons: a domed steel cap and two lames
# (MF's rule: they roll over as the arm comes down; on the arm's chart, phi 0 the top, + toward his front)

const CAP_X0 := 0.14
const CAP_X1 := 0.36
const CAP_PHI := 2.1


static func _cap_d(x: float, phi: float) -> float:
	var s := clampf((x - CAP_X0) / (CAP_X1 - CAP_X0), 0.0, 1.0)
	var dome := pow(sin(PI * (0.1 + 0.82 * s)), 0.6)
	return 0.026 + 0.021 * dome * (1.0 - 0.3 * pow(absf(phi) / CAP_PHI, 2.0))


const LAMES := [[0.338, 0.405, 1.92, 0.034], [0.385, 0.45, 1.8, 0.029]]


static func _pauldrons_mesh() -> ArrayMesh:
	if _cache.has("pauldrons"):
		return _cache["pauldrons"]
	var b := K.Bag.new()
	b.use(M.rule())
	for side: float in [-1.0, 1.0]:
		_pauldron(b, side)
	_cache["pauldrons"] = b.commit()
	return _cache["pauldrons"]


static func _pauldron(b, side: float) -> void:
	# the lames first (each tucked under the one above, the first under the cap)
	for l: Array in LAMES:
		b.group()
		b.paint(Color(1, 1, 1, 0.6), P_STEEL)
		var lrows := []
		var luvs := []
		var x0: float = l[0]
		var x1: float = l[1]
		var pm: float = l[2]
		var d0: float = l[3]
		for i in 5:
			var t := float(i) / 4.0
			var x := lerpf(x0, x1, t)
			var row := []
			var uvr := []
			for j in 20:
				var s := float(j) / 19.0
				var phi := lerpf(-pm, pm, s)
				var d := d0 + 0.004 * sin(PI * t) - 0.006 * pow(absf(s * 2.0 - 1.0), 4.0) - 0.002 * t
				row.append(M.arm_point(side, x, phi, d))
				uvr.append(Vector2(s, t))
			lrows.append(row)
			luvs.append(uvr)
		var lc := Vector3((x0 + x1) * 0.5 * side, M.ARM_Y, 0.0)
		b.grid(lrows, func(p: Vector3) -> Vector3: return Vector3(0, p.y - lc.y, p.z - lc.z), false, luvs)
	# the cap
	b.group()
	b.paint(Color(1, 1, 1, 0.8), P_STEEL)
	var nx := 13
	var nphi := 22
	var rows := []
	var uvs := []
	for i in nx:
		var x := lerpf(CAP_X0, CAP_X1, float(i) / (nx - 1))
		var row := []
		var uvr := []
		for j in nphi:
			var phi := lerpf(-CAP_PHI, CAP_PHI, float(j) / (nphi - 1))
			row.append(M.arm_point(side, x, phi, _cap_d(x, phi)))
			uvr.append(Vector2(float(j) / (nphi - 1), float(i) / (nx - 1)))
		rows.append(row)
		uvs.append(uvr)
	var jc := Vector3(M.JOINT.x * side, M.JOINT.y - 0.03, 0.0)
	b.grid(rows, func(p: Vector3) -> Vector3: return p - jc, false, uvs)
	# the rolled copper rim round its front, outer end and back
	b.group()
	b.paint(Color(1, 1, 1, 1), P_COPPER)
	var path := []
	for k in 10:
		var x := lerpf(CAP_X0 + 0.02, CAP_X1, float(k) / 9.0)
		path.append(M.arm_point(side, x, -CAP_PHI, _cap_d(x, -CAP_PHI) + 0.001))
	for k in range(1, 17):
		var phi := lerpf(-CAP_PHI, CAP_PHI, float(k) / 16.0)
		path.append(M.arm_point(side, CAP_X1, phi, _cap_d(CAP_X1, phi) + 0.001))
	for k in range(1, 10):
		var x := lerpf(CAP_X1, CAP_X0 + 0.02, float(k) / 9.0)
		path.append(M.arm_point(side, x, CAP_PHI, _cap_d(x, CAP_PHI) + 0.001))
	b.round_tube(path, Vector3.UP, 6, func(_t: float) -> float: return 0.0055)
	# copper rivets along the cap's front and back edges
	for e: float in [-1.0, 1.0]:
		for k in 3:
			var x := lerpf(0.2, 0.33, k / 2.0)
			var phi := e * (CAP_PHI - 0.2)
			var c := M.arm_point(side, x, phi, _cap_d(x, phi))
			_rivet(b, c, (c - M.arm_center(side, x)).normalized(), 0.0055)


# Where the cat's feet are: on top of his right pauldron, near his neck, a little behind its ridge.
static func cat_perch() -> Vector3:
	var x := 0.215
	var phi := -0.12
	return M.arm_point(-1.0, x, phi, _cap_d(x, phi) + 0.001)


# ================================================================ the wings' mounts
# Each wing comes out of a steel plate riveted on the coat's back (copper rivets, a copper rim), a copper cup round its
# leading edge where it leaves the plate, and a leather strap across his back joining the two plates.
const MOUNT_R := Vector2(0.05, 0.062)   # the plate's half width, half height
const MOUNT_H := 0.008                  # its dome


# A point on the coat's back at (x, y) (x along his width), `off` out along its normal; [point, normal].
static func _back_pt(x: float, y: float, off: float) -> Array:
	var a := -PI * 0.5
	for i in 30:   # (the back angle whose point is at x)
		var p := coat_pt(y, a)
		a += (x - p.x) * 3.0
	var n := M.torso_normal(minf(y, 1.94), a, 1.0)
	return [coat_pt(y, a) + n * off, n]


static func _wing_mounts_mesh() -> ArrayMesh:
	if _cache.has("mounts"):
		return _cache["mounts"]
	var AW = load("res://scripts/tall/theo_angel_wings.gd")
	var b := K.Bag.new()
	b.use(M.rule())
	var root0: Vector3 = AW.WING_ROOT
	var segs := 20
	var rhos := [0.0, 0.3, 0.55, 0.75, 0.88, 0.95, 1.0]
	var dome := [1.0, 0.97, 0.88, 0.72, 0.5, 0.3, 0.0]
	for side: float in [-1.0, 1.0]:
		var c := Vector2(root0.x * side + 0.012 * side, root0.y + 0.006)
		var at := func(rho: float, th: float, lift: float) -> Array:
			var x := c.x + cos(th) * MOUNT_R.x * rho
			var y := c.y + sin(th) * MOUNT_R.y * rho
			var s: Array = _back_pt(x, y, 0.0)
			var q: Vector3 = s[0]
			var n: Vector3 = s[1]
			return [q + n * lift, n]
		# the plate
		b.group()
		b.paint(Color(1, 1, 1, 0.5), P_STEEL)
		var rows := []
		var uvs := []
		for i in rhos.size():
			var row := []
			var urow := []
			for j in segs + 1:
				var th := TAU * j / segs
				var e: Array = at.call(maxf(float(rhos[i]), 0.0005), th, 0.0012 + MOUNT_H * float(dome[i]))
				row.append(e[0])
				urow.append(Vector2(float(rhos[i]), th * 0.056))
			rows.append(row)
			uvs.append(urow)
		var cen: Vector3 = _back_pt(c.x, c.y, -0.05)[0]
		b.grid(rows, func(p: Vector3) -> Vector3: return p - cen, false, uvs)
		# the copper rim round its edge
		b.group()
		b.paint(Color(1, 1, 1, 1), P_COPPER)
		var ring := []
		for j in segs + 1:
			var th := TAU * j / segs
			var e: Array = at.call(0.95, th, 0.0012 + MOUNT_H * 0.3)
			var p: Vector3 = e[0]
			var n: Vector3 = e[1]
			var tg := Vector3(-sin(th) * MOUNT_R.x, cos(th) * MOUNT_R.y, 0.0).normalized()
			var sd := tg.cross(n).normalized()
			var r5 := []
			for k in 5:
				var ph := TAU * k / 5.0
				r5.append(p + (n * sin(ph) + sd * cos(ph)) * 0.0024)
			ring.append(r5)
		b.tube(ring, false)
		# four rivets
		for k in 4:
			var th := PI * 0.25 + PI * 0.5 * k
			var e: Array = at.call(0.78, th, 0.0012 + MOUNT_H * 0.62)
			_rivet(b, e[0], e[1], 0.0052)
		# the cup round the wing's leading edge, where it leaves the plate: its floor hides the edge's root
		var ax: Vector3 = (AW._wj(AW.G_ELBOW, side) as Vector3).normalized()
		var dn0: Vector2 = AW._edge_dn(0.0)
		var root: Vector3 = Vector3(root0.x * side, root0.y, root0.z) + (AW._wing_warp(Vector3(dn0.x * 0.012 * side, dn0.y * 0.012, 0.0)) as Vector3) * AW.WING_SCALE
		var x0 := Vector3(0, 0, -1).cross(ax).normalized()
		b.group()
		b.paint(Color(1, 1, 1, 1), P_COPPER)
		_lathe(b, root + ax * 0.004, ax, x0, [[0.0, -0.016], [0.047, -0.016], [0.052, -0.004], [0.05, 0.01], [0.046, 0.016],
				[0.042, 0.014], [0.042, -0.004], [0.0, -0.004]], 16)
	# the strap across his back between the plates
	b.group()
	b.paint(Color(1, 1, 1, 1), P_LEATHER)
	var n_s := 16
	var srows := []
	var suvs := []
	var x_end := root0.x + 0.012 - MOUNT_R.x * 0.7
	for i in n_s + 1:
		var x := lerpf(-x_end, x_end, float(i) / n_s)
		var y := root0.y + 0.006 - 0.012 * (1.0 - pow(x / x_end, 2.0))
		var row := []
		var urow := []
		for v: float in [-1.0, -0.85, 0.85, 1.0]:
			var e: Array = _back_pt(x, y + v * 0.011, 0.0)
			var q: Vector3 = e[0]
			var nn: Vector3 = e[1]
			row.append(q + nn * (0.0025 + (0.002 if absf(v) < 0.9 else 0.0005)))
			urow.append(Vector2(v, x))
		srows.append(row)
		suvs.append(urow)
	var sc: Vector3 = _back_pt(0.0, root0.y, -0.05)[0]
	b.grid(srows, func(p: Vector3) -> Vector3: return p - sc, false, suvs)
	_cache["mounts"] = b.commit()
	return _cache["mounts"]


# ================================================================ trousers and boots

const BOOT_TOP := 0.37


static func _legs_mesh() -> ArrayMesh:
	if _cache.has("legs"):
		return _cache["legs"]
	var b := K.Bag.new()
	b.use(M.rule())
	for side: float in [-1.0, 1.0]:
		# the trousers, down into the boots
		b.group()
		b.paint(Color(1, 1, 1, 1), P_CLOTH)
		var rings := []
		for y: float in M.leg_ys(M.LEG_TOP, BOOT_TOP - 0.05):
			var ring := []
			for j in 12:
				ring.append(M.leg_point(side, y, TAU * j / 12.0, 0.007 + 0.006 * smoothstep(0.9, 0.55, y)))
			rings.append(ring)
		b.tube(rings, false)
		# the boot's shaft: from its rolled top down to the foot, inside the shoe's top
		b.group()
		b.paint(Color(1, 1, 1, 1), P_BOOT)
		var shaft := []
		var ys := [BOOT_TOP + 0.012, BOOT_TOP + 0.01, BOOT_TOP, BOOT_TOP - 0.03, 0.3, 0.25, 0.21, 0.17, 0.13, 0.1, 0.075]
		var dd := [0.004, 0.018, 0.02, 0.019, 0.016, 0.015, 0.014, 0.013, 0.012, 0.012, 0.011]
		for k in ys.size():
			var ring := []
			var y: float = ys[k]
			for j in 16:
				ring.append(M.leg_point(side, y, TAU * j / 16.0, float(dd[k])))
			shaft.append(ring)
		b.tube(shaft, false)
		# two straps round the shaft, each with a copper buckle on his outside
		for sy: float in [0.205, 0.29]:
			var srings := []
			for e: float in [-0.011, 0.011]:
				var ring := []
				for j in 24:
					var a := TAU * j / 24.0
					var y := sy + e + 0.012 * cos(a)       # (lower at the back, as a strap sits round an ankle)
					ring.append(M.leg_point(side, y, a, _shaft_d(y) + 0.0042))
				srings.append(ring)
			b.group()
			b.paint(Color(1, 1, 1, 0.3), P_BOOT)
			b.tube(srings, false)
			var a0 := PI * 0.5
			var bp := M.leg_point(side, sy + 0.012 * cos(a0), a0, _shaft_d(sy) + 0.0072)
			var out := Vector3(side, 0, 0)
			var fwd := Vector3(0, 0, 1)
			b.paint(Color(1, 1, 1, 1), P_COPPER)
			var fr := []
			for i in 17:
				var an := TAU * float(i % 16) / 16.0
				var cx := cos(an)
				var cy := sin(an)
				fr.append(bp + fwd * signf(cx) * pow(absf(cx), 0.5) * 0.013 + Vector3.UP * signf(cy) * pow(absf(cy), 0.5) * 0.0155)
			b.group()
			b.round_tube(fr, out, 5, func(_t: float) -> float: return 0.0019, false)
			b.group()
			b.round_tube([bp - fwd * 0.013 + out * 0.001, bp + fwd * 0.002 + out * 0.0028], out, 5, func(_t: float) -> float: return 0.0014)
		_boot_foot(b, side)
	_cache["legs"] = b.commit()
	return _cache["legs"]


static func _shaft_d(y: float) -> float:
	return lerpf(0.011, 0.016, smoothstep(0.1, 0.3, y))


# The boot's foot (Winter's): rings round it, the sole a slab under it with a raised heel and a gap under the arch.
const SHOE_Z0 := -0.13
const SHOE_Z1 := 0.224
const SHOE_W := [[0.0, 0.036], [0.2, 0.04], [0.45, 0.048], [0.62, 0.051], [0.78, 0.048], [0.9, 0.04], [1.0, 0.027]]
const SHOE_TOP := [[0.0, 0.11], [0.1, 0.12], [0.28, 0.122], [0.42, 0.11], [0.58, 0.082], [0.74, 0.064], [0.88, 0.055], [1.0, 0.042]]
const SOLE_TOP := [[0.0, 0.03], [0.22, 0.03], [0.3, 0.022], [0.45, 0.017], [0.6, 0.014], [1.0, 0.013]]


static func _shoe_end(t: float) -> float:
	return pow(maxf(1.0 - pow(absf(2.0 * t - 1.0), 7.0), 0.0), 0.5)


static func _boot_foot(b, side: float) -> void:
	var x0 := M.HIP_X * side
	var nr := 24
	var ns := 14
	var rings := []
	var srings := []
	for i in nr + 1:
		var t := float(i) / nr
		t = 0.5 - 0.5 * cos(t * PI)
		var z := lerpf(SHOE_Z0, SHOE_Z1, t)
		var re := _shoe_end(t)
		var w := K.curve(SHOE_W, t) * re + 0.0004
		var top := K.curve(SHOE_TOP, t)
		var bot := K.curve(SOLE_TOP, t) - 0.001
		var mid := (top + bot) * 0.5
		var hh := (top - bot) * 0.5 * lerpf(0.4, 1.0, re) + 0.0004
		var xin := 0.004 * smoothstep(0.5, 1.0, t)
		var ring := []
		for j in ns:
			var a := TAU * j / ns
			var cx := cos(a)
			var sy := sin(a)
			var e := 2.0 / 2.7
			var px := signf(cx) * pow(absf(cx), e) * w
			var py := signf(sy) * pow(absf(sy), e if sy > 0.0 else 0.45) * hh
			ring.append(Vector3(x0 + px - xin * side, mid + py, z))
		rings.append(ring)
		var sw := K.curve(SHOE_W, t) * re + 0.0034 * lerpf(0.3, 1.0, re)
		var arch := smoothstep(0.24, 0.3, t) * smoothstep(0.5, 0.42, t)
		var s0 := 0.0 + 0.012 * arch
		var s1 := K.curve(SOLE_TOP, t) + 0.0015
		var sring := []
		for j in 10:
			var corner: Vector2 = [Vector2(1, -1), Vector2(1, -0.2), Vector2(1, 0.6), Vector2(0.92, 1), Vector2(0.5, 1),
					Vector2(-0.5, 1), Vector2(-0.92, 1), Vector2(-1, 0.6), Vector2(-1, -0.2), Vector2(-1, -1)][j]
			sring.append(Vector3(x0 + corner.x * sw - xin * side, lerpf(s0, s1, corner.y * 0.5 + 0.5), z))
		srings.append(sring)
	b.group()
	b.paint(Color(1, 1, 1, 1), P_BOOT)
	b.tube(rings, true)
	b.group()
	b.paint(Color(1, 1, 1, 0.5), P_BOOT)
	b.tube(srings, true)


# ================================================================ the material

static func material(skin: String, two_sided: bool) -> ShaderMaterial:
	# (a Color reaches a vec3 uniform darker: linear_to_srgb() undoes that, so the shader's pow 2.2 gets it as written)
	var params := {"skin_col": Color(skin)}   # (the skin as every other body takes it, so a Wardrobe skin matches)
	for k in PALETTE:
		if k != "skin":
			params[k + "_col"] = Color(PALETTE[k]).linear_to_srgb()
	params["hem_y"] = HEM_Y
	params["sleeve_end"] = SLEEVE_END
	return K.material("theo_angel" + ("2" if two_sided else ""),
			("shader_type spatial;\nrender_mode diffuse_burley%s;\n" % (", cull_disabled" if two_sided else "")) + SHADER, params)


const SHADER := """
uniform vec3 skin_col;
uniform float hem_y;
uniform float sleeve_end;
uniform vec3 coat_col; uniform vec3 coat_dark_col; uniform vec3 coat_hi_col;
uniform vec3 copper_col; uniform vec3 copper_dark_col; uniform vec3 copper_hi_col;
uniform vec3 lining_col; uniform vec3 lining_dark_col; uniform vec3 lining_hi_col;
uniform vec3 steel_col; uniform vec3 steel_dark_col; uniform vec3 steel_hi_col;
uniform vec3 cloth_col; uniform vec3 leather_col; uniform vec3 leather_dark_col;
uniform vec3 boot_col; uniform vec3 sole_col; uniform vec3 gem_col;
uniform vec3 red_col; uniform vec3 red_deep_col;
varying vec3 rp;
varying float part;
varying vec4 vcol;

void vertex() {
	rp = CUSTOM0.xyz;
	part = CUSTOM0.w;
	vcol = COLOR;
}

float h3(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float band(float d, float w) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(w - fw, w + fw, abs(d)); }
float inside(float d) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(-fw, fw, d); }
float crease(float d, float w) { return exp(-pow(d / w, 2.0)) - 0.5 * exp(-pow((d - w * 1.6) / w, 2.0)); }
float seg_d(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * h); }

// polished copper: the room's light faked from the reflected view, warm, no light of its own
vec3 copperc(vec3 n, vec3 view, mat4 ivm) {
	vec3 rv = (ivm * vec4(reflect(-view, n), 0.0)).xyz;
	float sky = smoothstep(-0.3, 0.8, rv.y);
	float fres = pow(1.0 - clamp(dot(n, view), 0.0, 1.0), 3.0);
	vec3 c = mix(copper_dark_col, copper_col, 0.35 + 0.65 * sky);
	return mix(c, copper_hi_col, fres * 0.4 + 0.25 * pow(sky, 6.0));
}

// dark blued steel, the same faked room light, cooler and duller
vec3 steelc(vec3 n, vec3 view, mat4 ivm) {
	vec3 rv = (ivm * vec4(reflect(-view, n), 0.0)).xyz;
	float sky = smoothstep(-0.4, 0.9, rv.y);
	float fres = pow(1.0 - clamp(dot(n, view), 0.0, 1.0), 3.0);
	vec3 c = mix(steel_dark_col, steel_col, 0.3 + 0.7 * sky);
	return mix(c, steel_hi_col, fres * 0.3 + 0.18 * pow(sky, 5.0));
}

// fine wool, a twill on the diagonal (faded where it would shimmer)
vec3 wool(vec3 base, vec3 p) {
	float tw = 0.5 + 0.5 * sin((p.y * 0.7 + (p.x + p.z) * 0.7) * 2400.0);
	tw = mix(tw, 0.5, smoothstep(0.3, 1.0, fwidth(p.y * 1700.0)));
	float blot = n3(p * 26.0);
	return base * (0.95 + 0.03 * tw + 0.05 * blot);
}

// redstone circuit lines (Dec 16): right-angle lines joining the middles of a grid's cells (`cell` metres; each link
// there or not by the cell's hash), a square pad where a line ends or three or more meet. 1 on a line or a pad.
float circuit(vec2 q, float cell, float seed) {
	vec2 g = q / cell;
	vec2 i = floor(g);
	vec2 f = fract(g) - 0.5;
	float rt = step(h3(vec3(i, seed)), 0.36);
	float lt = step(h3(vec3(i - vec2(1.0, 0.0), seed)), 0.36);
	float up = step(h3(vec3(i, seed + 17.0)), 0.3);
	float dn = step(h3(vec3(i - vec2(0.0, 1.0), seed + 17.0)), 0.3);
	float d = 9.0;
	if (rt > 0.5) { d = min(d, seg_d(f, vec2(0.0), vec2(0.6, 0.0))); }
	if (lt > 0.5) { d = min(d, seg_d(f, vec2(0.0), vec2(-0.6, 0.0))); }
	if (up > 0.5) { d = min(d, seg_d(f, vec2(0.0), vec2(0.0, 0.6))); }
	if (dn > 0.5) { d = min(d, seg_d(f, vec2(0.0), vec2(0.0, -0.6))); }
	float deg = rt + lt + up + dn;
	if (deg > 0.5 && (deg < 1.5 || deg > 2.5)) { d = min(d, max(abs(f.x), abs(f.y)) - 0.1); }
	float fw = max(fwidth(g.x) + fwidth(g.y), 1e-4);
	float ln = 1.0 - smoothstep(0.055 - fw, 0.055 + fw, d);
	return mix(ln, 0.07, smoothstep(0.12, 0.4, fw));
}

// a running key (a square spiral hooked onto a line along the band's foot): q.x along in band heights, q.y 0..1 across
float key(vec2 q) {
	vec2 f = vec2(fract(q.x), q.y);
	float d = seg_d(f, vec2(-0.1, 0.12), vec2(1.1, 0.12));
	d = min(d, seg_d(f, vec2(0.12, 0.12), vec2(0.12, 0.88)));
	d = min(d, seg_d(f, vec2(0.12, 0.88), vec2(0.88, 0.88)));
	d = min(d, seg_d(f, vec2(0.88, 0.88), vec2(0.88, 0.36)));
	d = min(d, seg_d(f, vec2(0.88, 0.36), vec2(0.36, 0.36)));
	d = min(d, seg_d(f, vec2(0.36, 0.36), vec2(0.36, 0.64)));
	d = min(d, seg_d(f, vec2(0.36, 0.64), vec2(0.64, 0.64)));
	float fw = max(fwidth(q.x), 1e-4);
	float k = 1.0 - smoothstep(0.075 - fw, 0.075 + fw, d);
	return mix(k, 0.3, smoothstep(0.15, 0.4, fw));
}

// a bordered band (e: 0 at its outer edge .. w its inner): copper lines at both edges, `inner` between (0..1)
float bordered(float e, float w, float inner) {
	float ln = band(e - 0.004, 0.0022) + band(e - (w - 0.004), 0.0016);
	return clamp(max(ln, inner) * step(0.0, e) * step(e, w), 0.0, 1.0);
}

void fragment() {
	vec3 c = vec3(1.0);
	float rough = 0.8;
	float spec = 0.3;
	float metal = 0.0;
	vec3 back = vec3(0.0);
	float rim = 0.1;
	vec3 nv = normalize(NORMAL);
	float a = vcol.a;
	float facing = clamp(dot(nv, VIEW), 0.0, 1.0);
	float fres = pow(1.0 - facing, 2.0);
	float cop = 0.0;           // copper (gold) thread on cloth
	float rs = 0.0;            // redstone: the glowing red circuit lines
	vec3 emit = vec3(0.0);
	if (part < 0.5) {
		c = skin_col * (0.97 + 0.05 * n3(rp * 120.0));
		rough = 0.55;
		spec = 0.4;
		back = skin_col * vec3(0.55, 0.22, 0.16) * 0.3;
		rim = 0.15;
	} else if (part < 1.5) {
		if (!FRONT_FACING) {
			// the lining: emerald satin, a soft sheen
			c = mix(lining_dark_col, lining_col, 0.55 + 0.45 * facing) + lining_hi_col * 0.12 * fres;
			c *= 0.9 + 0.1 * n3(rp * 40.0);
			rough = 0.38;
			spec = 0.45;
			back = lining_col * 0.12;
		} else {
			// the coat: green wool, a little lighter facing the light, redstone circuit lines over it
			vec3 wn = (INV_VIEW_MATRIX * vec4(nv, 0.0)).xyz;
			c = wool(coat_col, rp);
			c = mix(coat_dark_col, c, 0.6 + 0.4 * pow(facing, 0.5));
			c *= 0.9 + 0.12 * smoothstep(-0.7, 0.6, wn.y);
			float ax = abs(rp.x);
			if (a > 0.9) {
				// the body: copper-bordered bands down both front edges with stars in them; a seam down the back
				float L = UV2.x;
				float e = min(UV.x, L - UV.x);
				cop = bordered(e, 0.036, 0.0);
				rs = circuit(vec2(UV.x, UV.y), 0.032, 1.0) * step(0.046, e);
				c *= 1.0 - 0.1 * band(rp.x, 0.0006) * step(rp.z, -0.02);
			} else if (a > 0.75) {
				// the skirt: the front bands carried on down, a key band round the hem, stars; soft folds
				float L = UV2.x;
				float e = min(UV.x, L - UV.x);
				float hh = rp.y - hem_y;
				float fb = bordered(e, 0.036, 0.0);
				float hb = bordered(hh, 0.07, key(vec2(UV.x / 0.05, (hh - 0.012) / 0.05)) * step(0.012, hh) * step(hh, 0.062));
				cop = max(fb * step(0.07, hh), hb);
				rs = circuit(vec2(UV.x, rp.y), 0.038, 2.0) * step(0.046, e) * step(0.08, hh);
				c *= 1.0 - 0.06 * smoothstep(0.3, 1.0, sin(UV.x * 40.0 + 1.3)) * smoothstep(1.3, 0.5, rp.y);
				c *= 1.0 - 0.12 * band(abs(UV.x - L * 0.5), 0.0007) * smoothstep(0.9, 0.85, rp.y);
			} else if (a > 0.55) {
				// a sleeve: folds in the crook of the elbow; a copper key band round the cuff; stars
				float ex = ax - 0.629;
				float f = 0.0;
				for (int k = -1; k <= 1; k++) {
					float kk = float(k);
					f += crease(ex - kk * 0.022 - (rp.y - 1.82) * 0.35 * kk, 0.0035) * (1.0 - 0.3 * abs(kk));
				}
				c *= 1.0 - 0.12 * f * smoothstep(-0.02, 0.03, rp.z) * exp(-pow(ex / 0.05, 2.0));
				float ce = sleeve_end - ax;
				cop = bordered(ce, 0.064, key(vec2(UV.x * 9.0, (ce - 0.011) / 0.046)) * step(0.011, ce) * step(ce, 0.057));
				rs = circuit(vec2(UV.x * 0.32, ax), 0.032, 3.0) * step(0.07, ce);
				// a copper band round the upper arm, under the pauldron's last lame
				float ua = ax - 0.47;
				cop = max(cop, band(ua, 0.0024) + band(ua - 0.01, 0.0009));
			} else {
				// the collar's outside: a copper line round it under the roll
				cop = band(UV.y - 0.8, 0.02);
			}
			cop = clamp(cop, 0.0, 1.0);
			rough = 0.84;
			spec = 0.28;
			back = vec3(0.05);
			rim = 0.16;
		}
	} else if (part < 2.5) {
		// the collar's lining: emerald satin
		c = mix(lining_dark_col, lining_col, 0.55 + 0.45 * facing) + lining_hi_col * 0.12 * fres;
		rough = 0.38;
		spec = 0.45;
		back = lining_col * 0.12;
	} else if (part < 3.5) {
		c = copperc(nv, VIEW, INV_VIEW_MATRIX);
		metal = 0.5;
		rough = 0.3;
		spec = 0.6;
	} else if (part < 4.5) {
		// (Dec 16: brown leather now, boiled hard and waxed: the same shapes, the faked room light, no metal)
		c = steelc(nv, VIEW, INV_VIEW_MATRIX);
		metal = 0.05;
		rough = 0.46;
		spec = 0.42;
		float hm = 0.9 + 0.1 * n3(rp * 160.0);
		c *= hm;
		if (a > 0.9) {
			// the breastplate: a ridge down the middle catching the light, lames below the chest (a dark line and a
			// shade under each one's edge), a copper border just under the collar
			float ax = abs(rp.x);
			c = mix(c, c * 1.35 + 0.02, exp(-pow(rp.x / 0.006, 2.0)) * smoothstep(1.42, 1.6, rp.y) * 0.5);
			float ly = (1.58 - rp.y) / 0.05;
			if (ly > 0.0) {
				float lf = fract(ly);
				c *= 1.0 - 0.45 * band(lf, 0.04) - 0.14 * smoothstep(0.75, 1.0, lf);
				c = mix(c, c * 1.25, smoothstep(0.08, 0.0, lf) * 0.4);
			}
			// the chest's lower edge, an arch over the lames, copper-edged
			float arch = rp.y - (1.585 + 0.05 * smoothstep(0.0, 0.12, ax));
			c = mix(c, copperc(nv, VIEW, INV_VIEW_MATRIX), band(arch, 0.0025) * 0.85);
			// redstone lines tooled into the leather above the lames
			rs = circuit(vec2(rp.x + 0.5, rp.y), 0.03, 4.0) * step(0.0, arch) * step(0.012, ax) * step(rp.y, 1.86);
		} else if (a > 0.7) {
			// a pauldron's cap: a fine engraved line inside its rim
			float e = min(min(UV.x, 1.0 - UV.x), 1.0 - UV.y);
			c *= 1.0 - 0.3 * band(e - 0.07, 0.008);
		} else if (a > 0.55) {
			c *= 0.88;
		}
	} else if (part < 5.5) {
		// dark wool: the trousers (a crease down each front), the under-sleeve (Dec 16: a leather bracer, two straps)
		c = wool(cloth_col, rp * 1.2);
		c = mix(cloth_col * 0.55, c, 0.6 + 0.4 * facing);
		if (a > 0.9) {
			float lx = abs(rp.x) - 0.145;
			c *= 1.0 + 0.08 * band(lx, 0.0015) * step(0.0, rp.z) * step(rp.y, 1.0);
		} else {
			float ax = abs(rp.x);
			c = mix(leather_col, leather_dark_col, 0.25) * (0.9 + 0.16 * n3(rp * 500.0));
			c = mix(c, c * 1.5, fres * 0.4);
			float sx = min(abs(ax - sleeve_end - 0.035), abs(ax - sleeve_end - 0.1));
			c = mix(c, leather_dark_col * 0.7, band(sx, 0.007));
			c = mix(c, copperc(nv, VIEW, INV_VIEW_MATRIX), band(sx, 0.0014) * 0.6);
		}
		rough = 0.86;
		back = vec3(0.03);
		rim = 0.14;
	} else if (part < 6.5) {
		if (a > 0.75) {
			// boots: dark brown leather, waxed, a little scuffed at the toe
			c = boot_col * (0.92 + 0.12 * n3(rp * 90.0));
			c = mix(c, c * 1.8 + 0.04, fres * 0.5);
			c *= 1.0 + 0.15 * smoothstep(0.16, 0.22, rp.z) * step(rp.y, 0.08);
			rough = 0.32;
			spec = 0.5;
		} else if (a > 0.4) {
			c = sole_col;
			rough = 0.6;
			spec = 0.25;
		} else {
			c = leather_dark_col * (0.95 + 0.1 * n3(rp * 300.0));
			c = mix(c, c * 1.6, fres * 0.5);
			rough = 0.5;
			spec = 0.4;
		}
	} else if (part < 7.5) {
		// brown leather: darker at its edges, stitched along both, a little worn
		float u = UV.x;
		c = mix(leather_col, leather_dark_col, smoothstep(0.65, 1.0, abs(u)) * 0.6);
		c *= 0.9 + 0.16 * n3(vec3(rp * 500.0));
		float st = band(abs(u) - 0.78, 0.035) * step(0.5, fract(UV.y * 160.0));
		st *= 1.0 - smoothstep(0.3, 1.0, fwidth(UV.y * 160.0));
		c = mix(c, vec3(0.78, 0.62, 0.42), st * 0.7);
		c = mix(c, c * 1.5, fres * 0.4);
		rough = 0.55;
		spec = 0.4;
		rim = 0.15;
	} else if (part > 8.5) {
		// the tabard: dark green wool, gold lines just inside its edges, a key band and a redstone diamond over its
		// point, redstone lines
		c = wool(coat_dark_col * 1.25, rp);
		c = mix(coat_dark_col, c, 0.6 + 0.4 * pow(facing, 0.5));
		float w = UV2.y;
		float ex = w - abs(UV.x);
		float ab = UV2.x;                       // above its pointed end
		float e = min(ex, ab * 0.75);
		cop = band(e - 0.007, 0.0022) + band(e - 0.014, 0.0012);
		float kb = ab - 0.07;
		cop = max(cop, key(vec2(UV.x / 0.035 + 0.5, (kb - 0.006) / 0.032)) * step(0.006, kb) * step(kb, 0.038) * step(0.018, ex));
		cop = max(cop, band(kb - 0.002, 0.0012) + band(kb - 0.042, 0.0012) * step(0.016, ex));
		vec2 dq = vec2(UV.x, ab - 0.03);
		float dm = abs(dq.x) / 0.022 + abs(dq.y) / 0.024;
		cop = max(cop, band(dm - 0.75, 0.06));
		rs = max(1.0 - smoothstep(0.42, 0.5, dm), circuit(vec2(UV.x, UV.y), 0.03, 5.0) * step(0.022, ex) * step(0.12, ab));
		rs *= step(0.0, ex);
		cop = clamp(cop, 0.0, 1.0) * step(0.0, ex);
		rough = 0.84;
		spec = 0.28;
		back = vec3(0.04);
		rim = 0.16;
	} else {
		// the redstone: deep red, its facets catching the light, a soft glow of its own (steady: no flashing)
		vec3 rv = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, nv), 0.0)).xyz;
		float sky = smoothstep(-0.2, 0.9, rv.y);
		c = mix(gem_col * 0.45, gem_col * 1.15, 0.4 + 0.6 * facing) + vec3(1.0, 0.9, 0.7) * pow(sky, 8.0) * 0.4;
		emit += pow(gem_col, vec3(2.2)) * 0.45;
		rough = 0.12;
		spec = 0.7;
	}
	if (cop > 0.0) {
		vec3 cc = copperc(nv, VIEW, INV_VIEW_MATRIX);
		c = mix(c, cc, cop);
		metal = mix(metal, 0.45, cop);
		rough = mix(rough, 0.35, cop);
		spec = mix(spec, 0.55, cop);
	}
	if (rs > 0.0) {
		// redstone: grainy red dust, a slow signal running through it (a gentle swell well under 1 Hz, never a flash)
		float dust = n3(rp * 900.0);
		float sig = 0.8 + 0.2 * sin(rp.y * 9.0 + rp.x * 5.0 - TIME * 1.3);
		c = mix(c, mix(red_deep_col, red_col, 0.5 + 0.5 * dust), rs);
		emit += pow(red_col, vec3(2.2)) * rs * 0.7 * sig * (0.85 + 0.3 * dust);
		rough = mix(rough, 0.5, rs);
		metal = mix(metal, 0.0, rs);
	}
	ALBEDO = pow(clamp(c, 0.0, 1.0), vec3(2.2));
	ROUGHNESS = clamp(rough, 0.05, 1.0);
	SPECULAR = clamp(spec, 0.0, 1.0);
	METALLIC = metal;
	BACKLIGHT = pow(clamp(back, 0.0, 1.0), vec3(2.2));
	RIM = rim;
	RIM_TINT = 0.4;
	EMISSION = emit;
}
"""
