# The Sugarwing Seraph (angel; Dec 13): a pastry-chef angel, half of the bakery pair (her demon is
# brimstone_saucier.gd). A tribute to a friend who runs a bakery, by theme and props only: an ORIGINAL character, never
# anyone's likeness, nothing taken from a film, game or brand. On the shared women's figure (tall_figure.gd, F), so her
# head, upper and lower mix with every other woman's:
#   - her head (sugarwing_head.gd): a warm, friendly face, her hair up in a coiled bun, a dab of flour on one cheek;
#   - a crisp white double-breasted chef's jacket: a stand collar piped in gold, the left front lapped over the right
#     with its edge standing proud, two rows of five gold buttons, turned-back cuffs piped in gold, the forearms
#     dusted with flour, a hem round her hips;
#   - a cream bistro apron tied at her waist (the strings round her and a bow at her left hip, its tails hanging), down
#     to her knees, a little winged whisk embroidered on it in gold thread, flour on it too; a piping bag (a cloth cone
#     twisted shut, a gold star nozzle) tucked in the strings at her right hip;
#   - baker's-check trousers (cream with a fine sky-blue check), white kitchen clogs on cork-brown soles;
#   - her crown ("toque_halo", crown()): a tall pleated chef's toque, its puffed top crowned by a gold halo ring that
#     floats just above it (the hat itself is the halo's stand); fitted to any head by its hull;
#   - wings: the Summer angel's feather kit (season_summer.gd's meshes) in cream warming to gold at the tips.
# The apron is the lower's and hangs on F.skirt_weights (the hips, easing onto the thighs toward its hem), so it swings
# with her stride; everything else lies on the body with F.rule().
# brimstone_saucier.gd borrows the small geometry helpers here (lathe, ring, clog, apron_slab).
# Model space at rest (tall_kit.gd: KayKit units, +Z her front, +X her left, the T-pose), skinned by K's Bag.
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const F = preload("res://scripts/tall/tall_figure.gd")
const H = preload("res://scripts/tall/sugarwing_head.gd")
const SW = preload("res://scripts/tall/season_summer.gd")

const NAME := "SugarwingSeraph"
const LABEL := "Sugarwing Seraph"
const ROLE := "angel"
const CROWN := "toque_halo"
const CROWN_LABEL := "Toque halo"

# Colours as seen (the shader turns them linear once). Her skin is her head's.
const PALETTE := {
	"skin": "#efc6a6",
	"jacket": "#fbf9f4", "jacket_shade": "#d8d6d2", "gold": "#e4b24c", "gold_dark": "#8e621c",
	"apron": "#efdab0", "apron_shade": "#bfa274", "thread": "#c98d22", "string": "#e2bf72",
	"trouser": "#f6f3ec", "check": "#6f9ccf", "clog": "#f8f6f2", "sole": "#a87a4e",
	"flour": "#ffffff", "bag": "#efe8da", "cream": "#fff6ea",
}

const P_SKIN := 0.0
const P_JACKET := 1.0      # the torso and sleeves (the trousers painted on the torso below HEM_Y)
const P_TRIM := 2.0        # COLOR.a: 1 the collar, 0.8 the lapped front's edge, 0.5 a cuff, 0.3 the hem
const P_GOLD := 3.0        # buttons, the nozzle
const P_APRON := 4.0
const P_STRING := 5.0      # the apron strings and bow
const P_TROUSER := 6.0     # UV.x round the leg
const P_CLOG := 7.0        # COLOR.a: 1 the upper, 0.5 the sole
const P_BAG := 8.0         # the piping bag's cloth; COLOR.a 0.5 the cream at its nozzle

const HEM_Y := 1.095       # the jacket's hem
const CUFF_X := 0.905      # the cuffs' inner edge (out from her middle); bare wrist from CUFF_X + CUFF_W
const CUFF_W := 0.045
const PANEL_X := 0.074     # the lapped left front's edge (x, her left)
const BTN_X := 0.046       # the buttons' columns (both sides)
const BTN_YS := [1.79, 1.705, 1.615, 1.525, 1.44]
const BELT_Y := 1.372      # the apron strings round her waist
const APRON_HEM := 0.6
const APRON_TH := 1.62     # the apron's reach round her from the front (radians each way)
const TROUSER_HEM := 0.165

static var _cache := {}


# ================================================================ the pieces Characters asks for

static func add(sk: Skeleton3D, slot: String, role: String, skin_hex: String) -> void:
	F.use_cup(F.CUP_C)
	F.use_open(-1.0)
	var skin := skin_hex if skin_hex != "" else str(PALETTE["skin"])
	match slot:
		"head":
			var pal := {}
			if skin_hex != "":
				pal["skin"] = skin_hex
			H.add(sk, role, pal)
		"upper":
			K.put(sk, "Sugarwing_Body", _body_mesh(), material(skin))
			K.put(sk, "Sugarwing_Trim", _trim_mesh(), material(skin))
		"lower":
			K.put(sk, "Sugarwing_Legs", _legs_mesh(), material(skin))
			K.put(sk, "Sugarwing_Apron", _apron_mesh(), material(skin, true))
	F.use_cup(F.CUP_C)
	F.use_open(-1.0)


static func hull() -> PackedVector3Array:
	return H.hull()


# ================================================================ small geometry helpers (brimstone_saucier.gd uses them too)

# A surface of revolution round `ax` through c: prof rows [radius, height along ax].
static func lathe(b, c: Vector3, ax: Vector3, prof: Array, segs: int) -> void:
	var a := ax.normalized()
	var u := a.cross(Vector3.UP if absf(a.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := a.cross(u)
	var rows := []
	for e in prof:
		var row := []
		for j in segs:
			var t := TAU * j / segs
			row.append(c + a * float(e[1]) + (u * cos(t) + v * sin(t)) * float(e[0]))
		rows.append(row)
	b.grid(rows, func(p: Vector3) -> Vector3:
		var f := p - c
		var o := f - a * f.dot(a)
		return o if o.length() > 1e-5 else a * signf(f.dot(a) + 1e-6), true)


# A ring (a torus) round c facing `nrm`.
static func ring(b, c: Vector3, nrm: Vector3, R: float, r: float, n := 32, m := 8) -> void:
	var a := nrm.normalized()
	var u := a.cross(Vector3.UP if absf(a.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := a.cross(u)
	var rows := []
	for i in n:
		var t := TAU * i / n
		var q := c + (u * cos(t) + v * sin(t)) * R
		var d := (q - c).normalized()
		var row := []
		for j in m:
			var s := TAU * j / m
			row.append(q + d * cos(s) * r + a * sin(s) * r)
		rows.append(row)
	rows.append(rows[0])
	b.grid(rows, func(p: Vector3) -> Vector3:
		var f := p - c
		var fp := f - a * f.dot(a)
		return p - (c + fp.normalized() * R), true)


# A kitchen clog round a foot at x (fig: tall_figure.gd or tall_figure_m.gd): a deep rounded upper over the foot, an
# open heel, on a thick flat sole. Paint part `p` (COLOR.a 1 the upper, 0.5 the sole).
static func clog(b, fig, side: float, p: float, k := 1.0) -> void:
	b.group()
	b.paint(Color(1, 1, 1, 1), p)
	fig.foot(b, side, 0.012 * k)
	# the sole: a rounded slab under it, heel to toe
	var x: float = fig.HIP_X * side
	var z0 := -0.122 * k
	var z1 := 0.222 * k
	var rows := []
	var n := 14
	for i in n + 1:
		var t := float(i) / n
		var z := lerpf(z0, z1, t)
		var w := (0.046 + 0.012 * sin(PI * clampf(t * 1.2, 0.0, 1.0)) - 0.03 * pow(smoothstep(0.82, 1.0, t), 1.6)) * k
		w *= lerpf(0.75, 1.0, sqrt(smoothstep(0.0, 0.12, t)))
		var top := 0.034 * k - 0.006 * smoothstep(0.55, 1.0, t)
		var row := []
		for j in 16:
			var an := TAU * j / 16.0
			var cx := cos(an)
			var sy := sin(an)
			var yy := (top * 0.5 + sy * top * 0.55)
			yy = clampf(yy, 0.0, top)
			row.append(Vector3(x + cx * w, yy, z))
		rows.append(row)
	b.group()
	b.paint(Color(1, 1, 1, 0.5), p)
	b.tube(rows, true)


# ================================================================ the body: jacket (torso, sleeves), hands

static func _body_mesh() -> ArrayMesh:
	if _cache.has("body"):
		return _cache["body"]
	var b := K.Bag.new()
	b.use(F.rule())
	b.paint(Color(1, 1, 1, 1), P_JACKET)
	F.torso(b, 64, 1.0)
	for side: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(1, 1, 1, 0.6), P_JACKET)
		F.arm(b, side, P_JACKET)
		b.group()
		b.paint(Color(1, 1, 1, 1), P_SKIN)
		F.hand(b, side)
	_cache["body"] = F.true_normals(b, b.commit())
	return _cache["body"]


# ================================================================ the jacket's trim: collar, lapped front, buttons, cuffs, hem

static func _trim_mesh() -> ArrayMesh:
	if _cache.has("trim"):
		return _cache["trim"]
	var b := K.Bag.new()
	b.use(F.rule())
	_collar(b)
	_panel_edge(b)
	_buttons(b)
	for side: float in [-1.0, 1.0]:
		_cuff(b, side)
	_hem(b)
	_cache["trim"] = b.commit()
	return _cache["trim"]


# The neck's ellipse at y (the head's neck or the torso's sheath over it), `d` out, `a` round (0 her left, PI/2 front).
static func neck_at(y: float, d: float, a: float) -> Vector3:
	var r := F.neck_skin_r(y) + d
	return Vector3(cos(a) * r, y, F.neck_zc(y) + sin(a) * r * 1.05)


# The stand collar: a band round the foot of her neck, its front edges meeting under her chin, gold piping on top.
static func _collar(b) -> void:
	b.group()
	b.paint(Color(1, 1, 1, 1), P_TRIM)
	var rows := []
	var segs := 56
	for e in [[1.872, 0.0015], [1.876, 0.006], [1.895, 0.0068], [1.915, 0.0068], [1.93, 0.0062], [1.936, 0.0052],
			[1.937, 0.0026], [1.934, 0.0004]]:
		var row := []
		for k in segs:
			row.append(neck_at(float(e[0]), float(e[1]), TAU * k / segs))
		rows.append(row)
	b.grid(rows, func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z - F.neck_zc(p.y)), true)


# The lapped left front's edge: a strip standing a little proud down her front at PANEL_X, rounded over.
static func _panel_edge(b) -> void:
	b.group()
	b.paint(Color(1, 1, 1, 0.8), P_TRIM)
	var rows := []
	var n := 40
	for i in n + 1:
		var y := lerpf(1.872, HEM_Y - 0.004, float(i) / n)
		# (up top it curves round toward her neck, where the collar takes over)
		var x := PANEL_X - 0.03 * smoothstep(1.8, 1.875, y)
		var row := []
		for j in 7:
			var v := -1.0 + 2.0 * j / 6.0
			var lift := 0.0026 * sqrt(maxf(1.0 - pow(absf(v), 4.0), 0.0)) + 0.0009
			row.append(F.torso_front(y, x + v * 0.006, lift, 1.0))
		rows.append(row)
	b.grid(rows, func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z + 0.2), false)


# Two rows of five gold buttons: little domes with a rim.
static func _buttons(b) -> void:
	for y: float in BTN_YS:
		for s: float in [-1.0, 1.0]:
			var x := BTN_X * s
			var a := F.front_a(y, x)
			var nrm := F.torso_normal(y, a, 1.0)
			var c := F.torso_front(y, x, 0.0005, 1.0)
			b.group()
			b.paint(Color(1, 1, 1, 1), P_GOLD)
			lathe(b, c, nrm, [[0.0, -0.001], [0.0085, -0.001], [0.0092, 0.0012], [0.0085, 0.0028], [0.006, 0.0042], [0.0, 0.0048]], 14)


# A turned-back cuff near each wrist (gold piping painted along its outer edge).
static func _cuff(b, side: float) -> void:
	b.group()
	b.paint(Color(1, 1, 1, 0.5), P_TRIM)
	var rings := []
	var n := 24
	for e in [[CUFF_X - 0.002, 0.001], [CUFF_X + 0.002, 0.0065], [CUFF_X + 0.02, 0.0072], [CUFF_X + CUFF_W - 0.004, 0.0068],
			[CUFF_X + CUFF_W, 0.0045], [CUFF_X + CUFF_W + 0.001, 0.0008]]:
		var r := []
		for j in n:
			r.append(F.arm_point(side, float(e[0]), TAU * j / n, float(e[1])))
		rings.append(r)
	b.tube(rings, false)


# The jacket's hem: a soft band round her hips.
static func _hem(b) -> void:
	b.group()
	b.paint(Color(1, 1, 1, 0.3), P_TRIM)
	var rows := []
	var segs := 72
	for e in [[0.012, 0.001], [0.009, 0.0045], [-0.004, 0.0052], [-0.009, 0.0044], [-0.011, 0.001]]:
		var row := []
		for k in segs:
			row.append(F.torso_th(HEM_Y + float(e[0]), TAU * k / segs, float(e[1]), 1.0))
		rows.append(row)
	b.grid(rows, func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z), true)


# ================================================================ the legs: check trousers, clogs

static func _legs_mesh() -> ArrayMesh:
	if _cache.has("legs"):
		return _cache["legs"]
	var b := K.Bag.new()
	b.use(F.rule())
	for side: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(1, 1, 1, 1), P_TROUSER)
		var rings := []
		var uv2s := []
		for y: float in F.leg_ys(F.LEG_TOP, TROUSER_HEM):
			var r := []
			# (straight-legged: easing out a little below the knee, over the clog's top at the hem)
			var d := 0.006 + 0.008 * smoothstep(0.62, 0.3, y) + 0.004 * smoothstep(0.26, TROUSER_HEM, y)
			for j in 24:
				r.append(F.leg_point(side, y, TAU * j / 24.0, d))
			rings.append(r)
			uv2s.append(Vector2(y, side))
		# (the hem turned in: a short lip back up inside)
		var inner := []
		for j in 24:
			inner.append(F.leg_point(side, TROUSER_HEM + 0.012, TAU * j / 24.0, 0.004))
		rings.append(inner)
		uv2s.append(Vector2(TROUSER_HEM, side))
		b.tube(rings, false, uv2s)
		clog(b, F, side, P_CLOG)
	_cache["legs"] = b.commit()
	return _cache["legs"]


# ================================================================ the apron, its strings and bow, the piping bag

# Where the apron hangs at height y, `th` round from her front toward her left, `d` off it: on her waist and hips
# above HIP_Y, then straight down from the hips' widest, easing a little out toward the hem.
static func apron_pt(fig, y: float, th: float, d: float, top: float, hem: float) -> Vector3:
	var ease := lerpf(0.0065, 0.012, smoothstep(top, fig.HIP_Y, y))
	if y >= fig.HIP_Y:
		var p: Vector3 = fig.torso_th(y, th, ease + d, 1.0)
		return p
	var q: Vector3 = fig.torso_th(fig.HIP_Y, th, ease + d, 1.0)
	var o := Vector3(q.x, 0.0, q.z + 0.01).normalized()
	# (out a little toward the hem, the front most: it falls over her thighs, clear of their swing)
	var k := smoothstep(fig.HIP_Y, hem, y)
	var front := maxf(cos(th), 0.0)
	return Vector3(q.x, y, q.z) + o * (0.018 * k + 0.004) + Vector3(0.0, 0.0, 0.028 * k * front * front)


# The apron's cloth as a thin slab (outer face, inner face a cloth's thickness in, pinched shut along its hem), from
# `top` to `hem`, `th1` each way round from the front. UV: x across (0..1 from her right to her left), y the height.
static func apron_slab(b, fig, top: float, hem: float, th1: float, cols := 44, rows_n := 20, thick := 0.003) -> void:
	var rows := []
	var uv2s := []
	for i in rows_n + 1:
		var t := float(i) / rows_n
		var y := lerpf(top, hem, t)
		var outer := []
		var inner := []
		for j in cols + 1:
			var th := lerpf(-th1, th1, float(j) / cols)
			var p := apron_pt(fig, y, th, 0.0, top, hem)
			var o := Vector3(p.x, 0.0, p.z).normalized()
			outer.append(p)
			inner.append(p - o * thick)
		inner.reverse()
		rows.append(outer + inner)
		uv2s.append(Vector2(y, 0.0))
	# (its hem: the two faces meet)
	var last: Array = rows[rows.size() - 1]
	var hemrow := []
	var nn := last.size()
	for j in nn:
		hemrow.append(((last[j] as Vector3) + (last[nn - 1 - j] as Vector3)) * 0.5 + Vector3(0, -0.002, 0))
	rows.append(hemrow)
	uv2s.append(Vector2(hem, 0.0))
	b.tube(rows, false, uv2s)


static func _apron_mesh() -> ArrayMesh:
	if _cache.has("apron"):
		return _cache["apron"]
	var b := K.Bag.new()
	b.use(F.skirt_rule())
	b.group()
	b.paint(Color(1, 1, 1, 1), P_APRON)
	apron_slab(b, F, BELT_Y - 0.004, APRON_HEM, APRON_TH)
	# the strings: a band right round her waist over the apron's top
	b.use(F.rule())
	b.group()
	b.paint(Color(1, 1, 1, 1), P_STRING)
	var rows := []
	var segs := 72
	for e in [[0.011, 0.007], [0.009, 0.0105], [-0.009, 0.0105], [-0.011, 0.007]]:
		var row := []
		for k in segs:
			row.append(F.torso_th(BELT_Y + float(e[0]), TAU * k / segs, float(e[1]), 1.0))
		rows.append(row)
	b.grid(rows, func(p: Vector3) -> Vector3: return Vector3(p.x, 0.0, p.z), true)
	bow(b, F, BELT_Y, 0.95, 1.0, APRON_HEM)
	b.use(F.skirt_rule())
	_piping_bag(b)
	_cache["apron"] = b.commit()
	return _cache["apron"]


# The bow at `th` round the body (two soft loops and two tails hanging down the apron), on fig's body at height y.
static func bow(b, fig, y: float, th: float, k: float, hem: float) -> void:
	var c: Vector3 = fig.torso_th(y, th, 0.019, 1.0)
	var o := Vector3(c.x, 0.0, c.z).normalized()
	var across := Vector3.UP.cross(o).normalized()
	b.group()
	b.paint(Color(1, 1, 1, 1), P_STRING)
	# the knot
	lathe(b, c - o * 0.006, o, [[0.0, 0.0], [0.011 * k, 0.0], [0.0125 * k, 0.005], [0.011 * k, 0.01], [0.0, 0.012]], 12)
	# the loops: flattened rings either side of the knot, tipped a little down
	for s: float in [-1.0, 1.0]:
		var lc := c + across * s * 0.024 * k + Vector3(0, 0.004, 0)
		var pts := []
		for i in 25:
			var t := TAU * i / 24.0
			pts.append(lc + across * s * (cos(t) * 0.02 * k) + Vector3(0, sin(t) * 0.011 * k - 0.004 * s * cos(t), 0) + o * (0.002 * sin(t)))
		b.group()
		b.sweep(pts, o, 8, func(_i: int, j: int) -> Vector2:
			var an := TAU * j / 8.0
			return Vector2(cos(an) * 0.0045 * k, sin(an) * 0.0016 * k), false)
	# the tails: down over the apron, flaring a touch, their ends cut on a slant
	for s: float in [-1.0, 1.0]:
		var pts := []
		for i in 13:
			var t := float(i) / 12.0
			var yy := y - 0.01 - t * 0.13 * k
			pts.append(apron_pt(fig, yy, th + s * (0.06 + 0.09 * t), 0.006 + 0.002 * sin(t * PI), y, hem))
		b.group()
		var cnt := pts.size()
		b.sweep(pts, o, 8, func(i: int, j: int) -> Vector2:
			var t := float(i) / (cnt - 1)
			var an := TAU * j / 8.0
			return Vector2(cos(an) * lerpf(0.0055, 0.0075, t) * k, sin(an) * 0.0014 * k), true)


# A piping bag tucked into the strings at her right hip: a cloth cone twisted shut at the top, a gold star nozzle at
# its point, a little cream showing in it.
static func _piping_bag(b) -> void:
	var th := -0.92
	var top := F.torso_th(BELT_Y + 0.05, th, 0.03, 1.0)
	var o := Vector3(top.x, 0.0, top.z).normalized()
	var down := (Vector3(0, -1, 0) + o * 0.12 + Vector3(0, 0, 0.18)).normalized()
	b.group()
	b.paint(Color(1, 1, 1, 1), P_BAG)
	# (the cone: [radius, along]; the twist at the top, the fullest under the strings, tapering to the nozzle)
	var prof := [[0.0, -0.02], [0.006, -0.018], [0.008, -0.006], [0.006, 0.004], [0.016, 0.018], [0.024, 0.04], [0.025, 0.06],
			[0.021, 0.09], [0.014, 0.12], [0.008, 0.142], [0.006, 0.15]]
	lathe(b, top, down, prof, 16)
	# the nozzle: a gold cone with a star point
	b.group()
	b.paint(Color(1, 1, 1, 1), P_GOLD)
	var nc := top + down * 0.148
	lathe(b, nc, down, [[0.0068, 0.0], [0.0075, 0.004], [0.0045, 0.02], [0.0032, 0.024], [0.0, 0.025]], 10)
	# a curl of cream at its tip
	b.group()
	b.paint(Color(1, 1, 1, 0.5), P_BAG)
	lathe(b, nc + down * 0.025, down, [[0.0, -0.002], [0.0035, 0.0], [0.0042, 0.004], [0.003, 0.009], [0.0, 0.011]], 8)


# ================================================================ her crown: the toque and its halo

const TOQUE_TILT := 0.1          # leaning back (radians)
const TOQUE_BAND := 0.056        # the band's height
const TOQUE_H := 0.255           # the column's height to the puff's top
const PLEATS := 18
const HALO_UP := 0.045           # the halo's gap above the puff
const HALO_R := 0.118

# The hat's frame (model space): [the band's foot (on her forehead), up, front, her left].
static func toque_frame() -> Array:
	var up := Vector3(0.0, cos(TOQUE_TILT), -sin(TOQUE_TILT))
	var fr := (Vector3.BACK - up * up.z).normalized()
	var lf := up.cross(fr).normalized()
	return [H.HEAD_C + Vector3(0.0, 0.074, -0.006), up, fr, lf]


# The band's radius by angle (0 her front, toward her left): just outside her hair there, smoothed round.
static func _band_r() -> PackedFloat32Array:
	if _cache.has("band_r"):
		return _cache["band_r"]
	var hf := toque_frame()
	var o: Vector3 = hf[0]
	var up: Vector3 = hf[1]
	var raw := PackedFloat32Array()
	raw.resize(64)
	var pts := PackedVector3Array()
	for m in [H._skin_mesh(), H._hair_mesh(), H._bun_mesh()]:
		pts.append_array((m as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	for p in pts:
		var f := p - o
		var h := f.dot(up)
		if h < -0.012 or h > 0.07:
			continue
		var fp := f - up * h
		var a := atan2(fp.dot(hf[3]), fp.dot(hf[2]))
		var bin := int(roundf(fposmod(a, TAU) / TAU * 64.0)) % 64
		raw[bin] = maxf(raw[bin], fp.length())
	var out := PackedFloat32Array()
	out.resize(64)
	for k in 64:
		var s := 0.0
		for m in range(-4, 5):
			s += maxf(raw[(k + m + 64) % 64], 0.09)
		out[k] = s / 9.0 + 0.007
	_cache["band_r"] = out
	return out


static func _r0(a: float) -> float:
	var t := _band_r()
	var f := fposmod(a / TAU, 1.0) * 64.0
	var i := int(f) % 64
	return lerpf(t[i], t[(i + 1) % 64], f - floorf(f))


# The toque's radius at h up its axis (a share of the band's): the band, the pleated column flaring a little, the puff
# billowing out over it and rounding over to the top.
static func _toque_k(h: float) -> float:
	return K.curve([[0.0, 1.0], [TOQUE_BAND, 1.01], [0.1, 1.06], [0.16, 1.12], [0.19, 1.2], [0.215, 1.27], [0.235, 1.26],
			[0.248, 1.13], [0.254, 0.85], [TOQUE_H, 0.0]], h)


static func toque_point(a: float, h: float, d := 0.0) -> Vector3:
	var hf := toque_frame()
	var dir: Vector3 = (hf[2] as Vector3) * cos(a) + (hf[3] as Vector3) * sin(a)
	var r := _r0(a) * _toque_k(h)
	# the pleats: soft folds round the column, fading into the band below and the puff above
	var pl := smoothstep(TOQUE_BAND + 0.004, TOQUE_BAND + 0.03, h) * (1.0 - smoothstep(0.2, 0.235, h))
	r *= 1.0 + 0.032 * pl * cos(a * PLEATS)
	# the puff's own soft lumps where the pleats gather into it
	var pf := smoothstep(0.19, 0.22, h) * (1.0 - smoothstep(0.245, TOQUE_H, h))
	r *= 1.0 + 0.025 * pf * cos(a * PLEATS * 0.5 + 0.7)
	return (hf[0] as Vector3) + (hf[1] as Vector3) * h + dir * (r + d)


static func toque_mesh() -> ArrayMesh:
	if _cache.has("toque"):
		return _cache["toque"]
	var b := K.Bag.new()
	b.use(K.HEAD)
	var n := PLEATS * 4
	var hs := [-0.006, 0.0, 0.008, 0.02, 0.034, 0.046, TOQUE_BAND, TOQUE_BAND + 0.012, 0.085, 0.11, 0.135, 0.16, 0.18,
			0.195, 0.207, 0.218, 0.228, 0.236, 0.243, 0.248, 0.252, 0.2545, TOQUE_H - 0.0004, TOQUE_H]
	var rows := []
	var uvs := []
	for h: float in hs:
		var row := []
		var uvr := []
		# (the band's foot tucked in a touch under the hair line)
		var dd := -0.004 if h < 0.0 else 0.0
		for k in n:
			row.append(toque_point(TAU * k / n, h, dd))
			uvr.append(Vector2(float(k) / n, h))
		rows.append(row)
		uvs.append(uvr)
	b.group()
	b.paint(Color(1, 1, 1, 1), 0.0)
	var hf := toque_frame()
	var axis_o: Vector3 = hf[0]
	var axis_u: Vector3 = hf[1]
	b.grid(rows, func(p: Vector3) -> Vector3:
		var f := p - axis_o
		var r := f - axis_u * f.dot(axis_u)
		return r + axis_u * 0.2 * smoothstep(0.2, 0.25, f.dot(axis_u)), true, uvs)
	# the inside of the band (seen from below)
	var inner := []
	for h: float in [-0.006, 0.03]:
		var row := []
		for k in n:
			row.append(toque_point(TAU * k / n, h, -0.004 if h < 0.0 else -0.006))
		inner.append(row)
	b.group()
	b.grid(inner, func(p: Vector3) -> Vector3:
		var f := p - axis_o
		return -(f - axis_u * f.dot(axis_u)), true)
	# the halo: a gold ring floating just above the puff, the faintest tilt
	b.group()
	b.paint(Color(1, 1, 1, 1), 1.0)
	var hc: Vector3 = axis_o + axis_u * (TOQUE_H + HALO_UP)
	ring(b, hc, (axis_u + Vector3(0.0, 0.0, 0.08)).normalized(), HALO_R, 0.0085, 56, 8)
	var m := b.commit_rigid()
	# (in head-bone space: the crown hangs on the head bone)
	var to_bone := K.space("head")
	var arr := m.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	for i in v.size():
		v[i] = to_bone * v[i]
		nn[i] = (to_bone.basis * nn[i]).normalized()
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nn
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	_cache["toque"] = out
	return out


# Fitted to any head the hull describes (scaled to its width, its top set on that head's top), as the shako is.
static func fit(mi: Node3D, own: PackedVector3Array, hull_pts: PackedVector3Array) -> void:
	var top0 := -INF
	var hs0 := 0.0
	for p in own:
		top0 = maxf(top0, p.y)
		hs0 = maxf(hs0, absf(p.x))
	var top := -INF
	var hs := 0.0
	for p in hull_pts:
		top = maxf(top, p.y)
		hs = maxf(hs, absf(p.x))
	var k := clampf(hs / hs0, 0.6, 2.2) if hs0 > 0.0 and hs > 0.0 else 1.0
	mi.scale = Vector3.ONE * k
	mi.position = Vector3(0, top - top0 * k, 0) if top > -INF else Vector3.ZERO


static func crown(hull_pts: PackedVector3Array) -> Node3D:
	var n := Node3D.new()
	n.name = "ToqueHalo"
	var mi := MeshInstance3D.new()
	mi.name = "Toque"
	mi.mesh = toque_mesh()
	mi.material_override = K.material("sugarwing_toque", TOQUE_SHADER, {"cloth_col": Color(PALETTE["jacket"]).linear_to_srgb(),
			"gold_col": Color(PALETTE["gold"]).linear_to_srgb()})
	fit(mi, H.hull(), hull_pts)
	n.add_child(mi)
	return n


const TOQUE_SHADER := """
shader_type spatial;
render_mode diffuse_burley;
uniform vec3 cloth_col;
uniform vec3 gold_col;
varying vec3 rp;
varying float part;
void vertex() {
	rp = CUSTOM0.xyz;
	part = CUSTOM0.w;
}
float h3(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float lin(float d, float w) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(w - fw, w + fw, abs(d)); }
void fragment() {
	vec3 c;
	float rough;
	float spec;
	float metal = 0.0;
	vec3 emit = vec3(0.0);
	if (part < 0.5) {
		// crisp white cotton: a faint weave, the folds' hollows a little cool; a gold stitched line round the band's top
		float h = UV.y;
		c = cloth_col * (0.96 + 0.05 * n3(rp * 600.0));
		c = mix(c, c * vec3(0.9, 0.92, 0.97), 0.25 * (1.0 - smoothstep(0.0, 0.03, h)));
		float st = lin(h - 0.05, 0.0016);
		float dash = step(0.35, fract(UV.x * 220.0));
		dash = mix(dash, 0.65, smoothstep(0.3, 1.0, fwidth(UV.x * 220.0)));
		c = mix(c, gold_col, st * dash * 0.9);
		rough = 0.78;
		spec = 0.25;
	} else {
		// the halo: warm polished gold, a soft glow (well under the glow threshold, steady)
		c = gold_col;
		rough = 0.22;
		spec = 0.6;
		metal = 0.65;
		emit = pow(gold_col, vec3(2.2)) * 0.35;
	}
	ALBEDO = pow(clamp(c, 0.0, 1.0), vec3(2.2));
	ROUGHNESS = rough;
	SPECULAR = spec;
	METALLIC = metal;
	EMISSION = emit;
}
"""


# ================================================================ wings: the Summer angel's feathers, cream to gold

const WING_ROOT := Vector3(0.085, 1.7, -0.14)    # (the women's: friskers.gd's, choir_cherub.gd's)
const WING_PALETTE := {"cream": "#fbf1df", "honey": "#efd39a", "gold": "#d9a440", "tip": "#b7832a", "under": "#fff7ea"}


static func wings(_skin := "") -> Node3D:
	var n := Node3D.new()
	n.name = "Wings"
	var pal := {}
	for k in WING_PALETTE:
		pal[k + "_col"] = Color(WING_PALETTE[k]).linear_to_srgb()
	var mat := K.material("sugarwing_wing", WING_SHADER, pal)
	for side: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.name = "L" if side < 0 else "R"
		wing.position = Vector3(WING_ROOT.x * side, WING_ROOT.y, WING_ROOT.z)
		n.add_child(wing)
		var meshes: Array = SW._wing_meshes(side)
		var joints := [Vector3.ZERO, SW._wj(SW.G_ELBOW, side), SW._wj(SW.G_WRIST, side)]
		var parent: Node3D = wing
		var at := Vector3.ZERO
		for k in 3:
			var sec := Node3D.new()
			sec.name = ["Arm", "Forearm", "Hand"][k]
			sec.position = (joints[k] as Vector3) - at
			at = joints[k]
			parent.add_child(sec)
			var mi := MeshInstance3D.new()
			mi.name = "Feathers"
			mi.mesh = meshes[k]
			mi.material_override = mat
			mi.position = -(joints[k] as Vector3)
			sec.add_child(mi)
			parent = sec
	return n


# (season_summer.gd's feather meshes: UV.x across the vane -1..1, UV.y along it 0 root .. 1 tip, UV2 (seed, length),
# CUSTOM0.w the kind: 0 primaries, 1 secondaries, 2 coverts, 3 the leading edge; COLOR.g pale, COLOR.b how deep.)
const WING_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec3 cream_col; uniform vec3 honey_col; uniform vec3 gold_col; uniform vec3 tip_col; uniform vec3 under_col;
varying float kind;
varying vec2 sl;
varying vec4 vc;

void vertex() {
	kind = CUSTOM0.w;
	sl = UV2;
	vc = COLOR;
}

float h1(float n) { n = fract(n * 0.1031); n *= n + 33.33; n *= n + n; return fract(n); }

void fragment() {
	float v = UV.x;
	float u = UV.y;
	float seed = sl.x;
	float len = sl.y;
	float pale = vc.g;
	float deep = vc.b;
	vec3 cream = pow(cream_col, vec3(2.2));
	vec3 honey = pow(honey_col, vec3(2.2));
	vec3 gold = pow(gold_col, vec3(2.2));
	vec3 tipc = pow(tip_col, vec3(2.2));
	vec3 under = pow(under_col, vec3(2.2));
	vec3 col = cream;
	float metal = 0.0;
	if (kind > 2.5) {
		// the leading edge: little cream feathers in offset scallops
		col = mix(cream, honey, 0.12);
		vec2 sp = vec2(UV.y * 150.0, UV.x * 14.0);
		sp.x += 0.5 * floor(sp.y);
		float sc = length(vec2(fract(sp.x) - 0.5, (fract(sp.y) - 0.15) * 0.6));
		col *= mix(0.9 + 0.12 * smoothstep(0.15, 0.5, sc), 0.97, smoothstep(0.25, 0.9, fwidth(sp.x)));
	} else {
		float av = abs(v);
		// cream, a buttery wash deepening toward the tips, then a band of gold at the ends of the flight feathers
		float wash = (kind > 1.5 ? 0.35 : 0.25 + 0.3 * deep) * (1.0 - pale * 0.6);
		col = mix(cream, honey, wash * smoothstep(0.2, 0.8, u));
		if (kind < 1.5) {
			float g = smoothstep(0.74, 0.9, u) * (kind < 0.5 ? 1.0 : 0.8);
			col = mix(col, mix(gold, tipc, smoothstep(0.92, 1.0, u) * 0.6), g);
			metal = 0.35 * g;
		} else {
			col = mix(col, honey, smoothstep(0.8, 0.97, u) * 0.4);
		}
		if (!FRONT_FACING) {
			col = mix(col, under, 0.5);
		}
		float bph = (u * len - av * 0.025) * 650.0;
		float barbs = 0.5 + 0.5 * sin(bph + seed * 40.0);
		barbs = mix(barbs, 0.5, smoothstep(0.2, 0.7, fwidth(bph) / 6.2832));
		col *= 0.94 + 0.09 * barbs;
		float rw = mix(0.03, 0.008, u);
		float rl = (1.0 - smoothstep(rw, rw + 2.0 * fwidth(v), av)) * (1.0 - smoothstep(0.75, 0.95, u));
		col = mix(col, cream * 1.05, rl * 0.5);
		col *= 1.0 - 0.18 * (1.0 - smoothstep(0.0, 0.45, u)) * (kind > 1.5 ? 0.7 : 1.0);
		col *= 1.0 - 0.07 * smoothstep(0.7, 1.0, av);
		col *= 0.96 + 0.08 * h1(seed * 29.0);
	}
	ALBEDO = clamp(col, 0.0, 1.0);
	ROUGHNESS = mix(0.72, 0.4, metal * 2.0);
	SPECULAR = 0.3 + metal * 0.4;
	METALLIC = metal;
	BACKLIGHT = honey * 0.18;
	RIM = 0.25;
	RIM_TINT = 0.4;
}
"""


# ================================================================ the material

static func material(skin: String, two_sided := false) -> ShaderMaterial:
	# (a Color sent to a vec3 uniform arrives linearised: send it as seen, the shader turns it linear once)
	var params := {"skin_col": Color(skin).linear_to_srgb()}
	for k in PALETTE:
		if k != "skin":
			params[k + "_col"] = Color(PALETTE[k]).linear_to_srgb()
	var head := "shader_type spatial;\nrender_mode diffuse_burley%s;\n" % [", cull_disabled" if two_sided else ""]
	var code := SHADER.replace("$HEM_Y", "%.4f" % HEM_Y).replace("$CUFF_X", "%.4f" % CUFF_X).replace("$CUFF_W", "%.4f" % CUFF_W) \
			.replace("$PANEL_X", "%.4f" % PANEL_X).replace("$APRON_HEM", "%.4f" % APRON_HEM).replace("$BELT_Y", "%.4f" % BELT_Y)
	return K.material("sugarwing" + ("2" if two_sided else ""), head + code, params)


const SHADER := """
uniform vec3 skin_col;
uniform vec3 jacket_col; uniform vec3 jacket_shade_col; uniform vec3 gold_col; uniform vec3 gold_dark_col;
uniform vec3 apron_col; uniform vec3 apron_shade_col; uniform vec3 thread_col; uniform vec3 string_col;
uniform vec3 trouser_col; uniform vec3 check_col; uniform vec3 clog_col; uniform vec3 sole_col;
uniform vec3 flour_col; uniform vec3 bag_col; uniform vec3 cream_col;
varying vec3 rp;
varying float part;
varying vec4 vc;

const float HEM_Y = $HEM_Y;
const float CUFF_X = $CUFF_X;
const float CUFF_W = $CUFF_W;
const float PANEL_X = $PANEL_X;
const float APRON_HEM = $APRON_HEM;
const float BELT_Y = $BELT_Y;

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
float aa(float d) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(-fw, fw, d); }
float lin(float d, float w) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(w - fw, w + fw, abs(d)); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * h); }

// a dusting of flour: soft clouds with fine specks in them (faded to a plain haze where the specks would shimmer)
float flour(vec3 p, float amount) {
	float cloud = smoothstep(0.45, 0.8, n3(p * 38.0) * 0.7 + n3(p * 90.0) * 0.3);
	float k = 2600.0;
	float sp = smoothstep(0.62, 0.8, n3(p * k));
	sp = mix(sp, 0.3, smoothstep(0.3, 1.0, length(fwidth(p)) * k));
	return clamp(amount * (cloud * 0.55 + sp * cloud * 0.6), 0.0, 1.0);
}

// baker's check: a fine two-way stripe in the check colour over cream (faded out where it would shimmer)
float check(vec2 q) {
	vec2 g = abs(fract(q) - 0.5);
	vec2 s = smoothstep(0.32, 0.2, g);
	float m = max(s.x, s.y) * 0.55 + s.x * s.y * 0.45;
	return mix(m, 0.32, smoothstep(0.25, 0.9, length(fwidth(q))));
}

// The embroidery on the apron: a little whisk with a wing either side (q metres from its middle, y up).
float whisk(vec2 q) {
	float d = seg(q, vec2(0.0, -0.05), vec2(0.0, -0.012));
	// the wire balloon: three loops as thin ellipse outlines
	for (int k = 0; k < 3; k++) {
		float rx = 0.0045 + 0.0085 * float(k);
		vec2 e = vec2(q.x / rx, (q.y - 0.018) / 0.032);
		float r = length(e);
		float ed = abs(r - 1.0) * min(rx, 0.032);
		if (q.y < -0.012) { ed = 9.0; }
		d = min(d, ed);
	}
	return d;
}
float wing(vec2 q) {
	// three feather lobes fanning out and up from the whisk's handle
	float d = 9.0;
	for (int k = 0; k < 3; k++) {
		float a = 0.35 + 0.42 * float(k);
		vec2 dir = vec2(cos(a), sin(a));
		vec2 o = vec2(0.012, -0.004) + dir * (0.018 - 0.002 * float(k));
		vec2 lq = vec2(dot(q - o, dir), dot(q - o, vec2(-dir.y, dir.x)));
		float r = length(lq / vec2(0.016 - 0.002 * float(k), 0.0055));
		d = min(d, (r - 1.0) * 0.005);
	}
	return d;
}

void fragment() {
	vec3 c = skin_col;
	float rough = 0.6;
	float spec = 0.3;
	float metal = 0.0;
	vec3 emit = vec3(0.0);
	float ax = abs(rp.x);
	if (part < 0.5) {
		c = skin_col * (0.985 + 0.03 * n3(rp * 140.0));
		rough = 0.55;
		spec = 0.35;
		// (flour on the backs of her hands, a little)
		c = mix(c, flour_col, flour(rp, 0.35) * smoothstep(1.0, 1.05, ax));
	} else if (part < 1.5) {
		if (rp.y < HEM_Y && ax < 0.3) {
			// below the jacket's hem: the trousers
			float m = check(vec2(rp.x * 90.0, rp.y * 90.0));
			c = mix(trouser_col, check_col, m * 0.6);
			rough = 0.85;
			spec = 0.2;
		} else if (ax > CUFF_X + CUFF_W - 0.002) {
			c = skin_col * (0.985 + 0.03 * n3(rp * 140.0));
			rough = 0.55;
			spec = 0.35;
		} else {
			// crisp white cotton twill: a faint diagonal weave, cool in the shade
			float tw = 0.5 + 0.5 * sin((rp.x + rp.y + rp.z) * 1400.0);
			tw = mix(tw, 0.5, smoothstep(0.3, 1.0, fwidth((rp.x + rp.y + rp.z) * 1400.0) / 3.0));
			c = jacket_col * (0.95 + 0.05 * tw);
			// the lapped front: a soft shadow just right of its edge (on her right of it), down from the collar
			if (rp.z > 0.0 && ax < 0.3) {
				float ex = rp.x - (PANEL_X - 0.03 * smoothstep(1.8, 1.875, rp.y));
				c = mix(c, jacket_shade_col, smoothstep(0.012, 0.0, -ex) * step(ex, 0.0) * 0.35 * step(HEM_Y, rp.y));
			}
			// flour on the forearms, thickest toward the cuffs, and a puff on her front
			float fa = smoothstep(0.62, 0.86, ax) * step(0.3, ax);
			fa += 0.45 * exp(-pow((rp.y - 1.22) / 0.08, 2.0) - pow((rp.x + 0.04) / 0.09, 2.0)) * step(0.0, rp.z) * step(ax, 0.3);
			c = mix(c, flour_col, flour(rp, fa) * 0.8);
			rough = 0.72;
			spec = 0.28;
		}
	} else if (part < 2.5) {
		c = jacket_col * (0.96 + 0.04 * n3(rp * 500.0));
		rough = 0.7;
		spec = 0.28;
		if (vc.a > 0.9) {
			// the collar: gold piping along its top edge
			c = mix(c, gold_col, smoothstep(1.929, 1.933, rp.y));
			metal = 0.4 * smoothstep(1.929, 1.933, rp.y);
		} else if (vc.a > 0.4 && vc.a < 0.6) {
			// a cuff: gold piping at its outer edge, flour over it
			float g = lin(ax - (CUFF_X + CUFF_W - 0.004), 0.0028);
			c = mix(c, gold_col, g);
			metal = 0.4 * g;
			c = mix(c, flour_col, flour(rp, 0.6) * 0.8 * (1.0 - g));
		}
	} else if (part < 3.5) {
		// gold: polished, a soft warm sheen
		c = gold_col * (0.9 + 0.1 * n3(rp * 2000.0));
		rough = 0.25;
		spec = 0.6;
		metal = 0.7;
	} else if (part < 4.5) {
		// the apron: cream linen, darker in its hem's turn; the embroidered winged whisk; flour on it
		float wv = n3(vec3(rp.x * 900.0, rp.y * 300.0, rp.z * 900.0));
		wv = mix(wv, 0.5, smoothstep(0.3, 1.0, length(fwidth(rp)) * 900.0));
		c = apron_col * (0.94 + 0.08 * wv);
		c = mix(c, apron_shade_col, smoothstep(APRON_HEM + 0.02, APRON_HEM, rp.y) * 0.35);
		if (rp.z > 0.0) {
			vec2 q = vec2(rp.x, rp.y - 0.98);
			float dw = whisk(q) - 0.0011;
			float dl = wing(vec2(-q.x, q.y));
			float dr = wing(q);
			float ins = max(aa(dw), max(aa(dl), aa(dr)));
			// (the stitches: fine satin stitch lines across the thread, fading where they'd shimmer)
			float stc = 0.5 + 0.5 * sin((q.x * 0.7 + q.y) * 2600.0);
			stc = mix(stc, 0.5, smoothstep(0.3, 1.0, fwidth((q.x * 0.7 + q.y) * 2600.0) / 3.0));
			vec3 th = thread_col * (0.85 + 0.25 * stc);
			c = mix(c, th, ins);
			// (the wings' outlines a shade deeper)
			c = mix(c, thread_col * 0.7, max(lin(dl, 0.0006), lin(dr, 0.0006)) * 0.6);
			metal = 0.3 * ins;
			rough = mix(0.8, 0.45, ins);
		} else {
			rough = 0.8;
		}
		float fa = 0.5 * exp(-pow((rp.y - 1.05) / 0.16, 2.0)) * step(0.0, rp.z);
		c = mix(c, flour_col, flour(rp + vec3(0.3), fa) * 0.7);
		spec = 0.22;
	} else if (part < 5.5) {
		c = string_col * (0.92 + 0.1 * n3(rp * 700.0));
		rough = 0.8;
		spec = 0.22;
	} else if (part < 6.5) {
		float m = check(vec2(UV.x * 48.0, rp.y * 90.0));
		c = mix(trouser_col, check_col, m * 0.6);
		c *= 0.94 + 0.06 * n3(rp * 300.0);
		rough = 0.85;
		spec = 0.2;
	} else if (part < 7.5) {
		if (vc.a > 0.75) {
			c = clog_col * (0.97 + 0.04 * n3(rp * 400.0));
			rough = 0.3;
			spec = 0.5;
		} else {
			c = sole_col * (0.85 + 0.2 * n3(rp * vec3(200.0, 900.0, 200.0)));
			rough = 0.9;
			spec = 0.15;
		}
	} else {
		if (vc.a > 0.75) {
			c = bag_col * (0.93 + 0.08 * n3(rp * 600.0));
			rough = 0.6;
			spec = 0.35;
		} else {
			c = cream_col;
			rough = 0.35;
			spec = 0.4;
		}
	}
	ALBEDO = L(clamp(c, 0.0, 1.0));
	ROUGHNESS = rough;
	SPECULAR = spec;
	METALLIC = metal;
	EMISSION = emit;
}
"""
