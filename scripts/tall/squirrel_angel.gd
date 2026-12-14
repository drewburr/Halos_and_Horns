# The Squirrel Angel, "DJ Sqrltail_" (angel; the Squirrel Angel / Skunk Demon pair, Dec 10: Ted's "A squirrel angel and
# a matching skunk demon for mr squirrel tail and his wife"). A tribute to a friend who DJs, by theme and props only: an
# ORIGINAL anthropomorphic red squirrel, never anyone's likeness.
#   - (Dec 13, the note with its picture: "share the same upper body model as winter, amari, rowan") he is on the SHARED
#     men's figure (tall_figure_m.gd, M; Characters.TALL_FIGURE "man"), and his pieces follow its rules so they mix with
#     every other man's: his upper is the whole torso from the crotch up (the tracksuit trousers' hips drawn on its own
#     surface below HIP_TOP, his fur above), his sleeves and his hands; his lower is his legs from M.LEG_TOP down, his
#     feet and his tail. Another man's head goes into his torso's neck sheath, his head's neck into another man's;
#   - russet fur with a cream front from throat to crotch (it shows up the open jacket), furry hands with small dark
#     claws, long squirrel feet with four toes;
#   - a gold lame tracksuit (Dec 13): an open zip jacket, the zip pulled down to his belly, its V showing the cream fur
#     of his chest, a stand collar, ribbed cuffs and hem, two cream stripes down each sleeve and each side, slanted
#     zip pockets; matching trousers with the stripes down the outside seams and ribbed ankle cuffs (his bare furry feet
#     below). The foil is drawn in the head file's shader (P_LAME: crinkled, metallic, its own faint light so it reads
#     gold under any sky; the stripes from COLOR.r, the ribbing from UV.x);
#   - orange DJ headphones round his neck (black band, Dutch-orange cups, silver rims), resting on the collar;
#   - a huge fluffy tail out of the trousers' back under the jacket's hem, down and up behind him in a tall S, tufted
#     all over (locks round a lobed shell), on helper bones of its own (Sway);
#   - shimmering gold feathered wings (the Knight's feathers in GOLD_WING_SHADER: a soft sheen with the view and a few
#     slow glints, all under WingMotion.glow_guard's caps);
#   - his head (bigger since Dec 13) and glasses: squirrel_angel_head.gd; his crown, the Equalizer halo: eq_halo.gd (the
#     acorn halo he wore before is its own crown now: squirrel_angel_acorn.gd).
# Model space at rest (tall_kit.gd), skinned by the Bag; one material (the head file's) for all of him but the
# lenses, the wings and the crown.
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const M = preload("res://scripts/tall/tall_figure_m.gd")
const SH = preload("res://scripts/tall/squirrel_angel_head.gd")
const HH = preload("res://scripts/tall/hellhound_head.gd")
const EQ = preload("res://scripts/tall/eq_halo.gd")
const Knight = preload("res://scripts/tall/knight.gd")

const NAME := "SquirrelAngel"
const LABEL := "DJ Sqrltail_"
const ROLE := "angel"
const CROWN := "eq_halo"
const CROWN_LABEL := "Equalizer halo"
const PALETTE := SH.PALETTE

static var _cache := {}


# ---------------- the pieces Characters asks for ----------------

static func add(sk: Skeleton3D, slot: String, _role: String, skin_hex: String) -> void:
	var tail := Sway.ensure_bones(sk)   # (before the first K.put makes the skin)
	var m := SH.material(skin_hex)
	match slot:
		"head":
			SH.add(sk, m)
		"upper":
			K.put(sk, "SquirrelAngel_Body", _upper_mesh(), m)
			K.put(sk, "SquirrelAngel_Jacket", _jacket_mesh(), m)
			K.put(sk, "SquirrelAngel_Gear", _gear_mesh(), m)
		"lower":
			K.put(sk, "SquirrelAngel_Legs", _lower_mesh(), m)
			K.put(sk, "SquirrelAngel_Tail", Sway.remapped(_tail_mesh(), sk, tail), m)
			if tail and sk.get_node_or_null("SquirrelAngelSway") == null:
				var s := Sway.new()
				s.name = "SquirrelAngelSway"
				sk.add_child(s)


static func hull() -> PackedVector3Array:
	return SH.hull()


# ---------------- small tools ----------------

static func g(x: float, s: float) -> float:
	return exp(-(x / s) * (x / s))


static func _at(p: Vector3) -> Callable:
	var w: Dictionary = M.body_weights(p)
	return func(_q: Vector3) -> Dictionary: return w


static func _const_w(w: Dictionary) -> Callable:
	return func(_p: Vector3) -> Dictionary: return w


static func torso_out(y: float, a: float, d: float) -> Vector3:
	return M.torso_out(y, a, d, 0.0)


static func torso_nrm(y: float, a: float) -> Vector3:
	return (M.torso_out(y, a, 0.02, 0.0) - M.torso_out(y, a, 0.0, 0.0)).normalized()


# A strap along points on him ([point, its outward normal] each): a flat band `w` wide and `t` thick, edges rounded.
# UV.x round its section, UV2.x metres along it. closed: the last point joins the first.
static func _strap(b, pts: Array, w: float, t: float, part: float, closed := false) -> void:
	var rings := []
	var u2 := []
	var along := 0.0
	var cnt := pts.size()
	for i in cnt + (1 if closed else 0):
		var e: Array = pts[i % cnt]
		var p: Vector3 = e[0]
		var nrm: Vector3 = e[1]
		var prev: Vector3 = pts[(i - 1 + cnt) % cnt][0] if (closed or i > 0) else p
		var nxt: Vector3 = pts[(i + 1) % cnt][0] if (closed or i < cnt - 1) else p
		var tg := (nxt - prev).normalized()
		var across := tg.cross(nrm).normalized()
		var up := across.cross(tg).normalized()
		if up.dot(nrm) < 0.0:
			up = -up
		if i > 0:
			along += p.distance_to(pts[(i - 1) % cnt][0])
		var ring := []
		for j in 8:
			var a := TAU * j / 8.0
			var ca := cos(a)
			var sa := sin(a)
			var sx := signf(ca) * pow(absf(ca), 0.35)
			var sy := signf(sa) * pow(absf(sa), 0.35)
			ring.append(p + across * sx * w * 0.5 + up * (t * 0.5 + sy * t * 0.5))
		rings.append(ring)
		u2.append(Vector2(along, 0.0))
	b.group()
	b.paint(Color(0, 0, 0, 1), part)
	b.tube(rings, not closed, u2)


# A lathe round axis `ax` from `c`: [[radius, height along ax]] rings, capped.
static func _lathe(b, c: Vector3, ax: Vector3, prof: Array, segs: int, part: float) -> void:
	var u := ax.cross(Vector3.UP if absf(ax.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := ax.cross(u).normalized()
	var rings := []
	for e in prof:
		var ring := []
		for j in segs:
			var a := TAU * j / segs
			ring.append(c + ax * float(e[1]) + (u * cos(a) + v * sin(a)) * maxf(float(e[0]), 0.0005))
		rings.append(ring)
	b.group()
	b.paint(Color(1, 1, 1, 1), part)
	b.tube(rings, true)



# ---------------- the upper body: the torso (trousers' hips, fur), wrists, hands ----------------

const HIP_TOP := 1.2          # the trousers' hips (the torso's own surface, gold lame) up to here, under the jacket; fur above

static func _upper_mesh() -> ArrayMesh:
	if _cache.has("upper"):
		return _cache["upper"]
	var b := K.Bag.new()
	b.use(M.rule())
	# the trousers' seat and hips (bridge 1: fitted cloth), a stripe down each side (a = 0 his left, PI his right)
	b.group()
	b.paint(Color(1, 0, 0, 0.6), SH.P_LAME)
	var base: int = b.v.size()
	M.torso(b, 40, 1.0, 0.0, M.CROTCH_Y, HIP_TOP, true)
	_seam_col(b, base, 40, M.torso_ys(M.CROTCH_Y, HIP_TOP, true).size(), [10, 30])
	# his fur from there up into the neck's sheath (only the jacket's V shows it)
	b.group()
	b.paint(Color(0, 0, 0, 1), SH.P_FUR)
	M.torso(b, 40, 1.0, 0.0, HIP_TOP, M.TOP_Y)
	for side: float in [-1.0, 1.0]:
		# the wrist out of the cuff (the sleeves are the jacket's), the hand
		b.group()
		b.paint(Color(0, 0, 0, 1), SH.P_FUR)
		M.arm_tube(b, side, 0.925, 0.985, 0.0, 16, false)
		_hand(b, side)
	_cache["upper"] = HH.finish(M.true_normals(b, b.commit()))
	return _cache["upper"]


# Give every ring of a tube (base, n a ring, `rings` of them) COLOR.r = its arc distance from the nearest of the
# columns `seams`, x STRIPE_K; anything after the rings (caps) gets 1. The other channels stay as painted.
static func _seam_col(b, base: int, n: int, rings: int, seams: Array) -> void:
	for i in rings:
		var o := base + i * n
		var best := PackedFloat32Array()
		best.resize(n)
		best.fill(INF)
		for j0: int in seams:
			for dirn: int in [1, -1]:
				var acc := 0.0
				var prev := j0
				best[j0] = 0.0
				for k in range(1, n):
					var j := posmod(j0 + k * dirn, n)
					acc += b.v[o + prev].distance_to(b.v[o + j])
					best[j] = minf(best[j], acc)
					prev = j
		for j in n:
			var c: Color = b.col[o + j]
			c.r = minf(best[j] * SH.STRIPE_K, 1.0)
			b.col[o + j] = c
	for k in range(base + rings * n, b.v.size()):
		var c: Color = b.col[k]
		c.r = 1.0
		b.col[k] = c


# ---------------- the jacket (Dec 13: "a gold lame track suit with the squirrel's chest exposed") ----------------

const HEM_Y0 := 1.132         # the ribbed hem band's foot
const HEM_Y1 := 1.192         # its top (inside the jacket's body)
const JK_Y0 := 1.182          # the jacket's body from here (over the band's top)
const ZIP_Y := 1.44           # the zip pulled down to here: closed below, open in a V above
const V_TOP := 1.868          # the V's top (the collar's ends)
const V_X0 := 0.006           # half the gap at the zip
const V_X := 0.074            # half the V's width at its top
const NECK_JY := 1.89         # the neckline round his sides and back
const SLEEVE_END := 0.905
const CUFF := [0.891, 0.953]  # the ribbed cuff (x along the arm)
const ROWS_J := 20

# How far the jacket stands off him at (y, a): roomy over his belly (a blouson), close over his shoulders.
static func jd(y: float, a: float) -> float:
	var s := sin(a)
	var d := 0.013 + 0.006 * smoothstep(0.1, 0.8, s) * smoothstep(1.19, 1.3, y) * smoothstep(1.78, 1.6, y) \
			+ 0.003 * smoothstep(-0.2, -0.8, s) * g(y - 1.6, 0.15)
	return d * lerpf(1.0, 0.62, smoothstep(1.78, 1.89, y))


# A point on the jacket at (y, a), `extra` further out (drawn in under the arm's roots, where the sleeves grow out).
static func jk_pt(y: float, a: float, extra := 0.0) -> Vector3:
	return M.torso_out(y, a, jd(y, a) + extra - M._root_dip(y, a) * 2.5, 1.0)


# Half the V's width at y.
static func _x_open(y: float) -> float:
	return lerpf(V_X0, V_X, pow(clampf((y - ZIP_Y) / (V_TOP - ZIP_Y), 0.0, 1.0), 0.8))


# The top of the jacket's column at th (0 his front, toward his left): on the V's edge if the column is inside the V,
# else the neckline (rising from the V's top to it).
static func _col_top(th: float) -> float:
	var xt := absf(M.torso_th(V_TOP, th, 0.0, 1.0).x)
	if xt >= V_X:
		return lerpf(V_TOP, NECK_JY, smoothstep(V_X, V_X + 0.035, xt))
	var y := 1.7
	for it in 5:
		var x := absf(M.torso_th(y, th, 0.0, 1.0).x)
		y = ZIP_Y + (V_TOP - ZIP_Y) * pow(clampf((x - V_X0) / (V_X - V_X0), 0.0, 1.0), 1.25)
	return y


# The columns of one side's panel (th from the zip round to his back): even, the side seam (PI / 2) one of them, more
# where the top edge climbs fast (the V), so no long slivers cross it.
static func _panel_ths() -> Array:
	if _cache.has("ths"):
		return _cache["ths"]
	var base := []
	for j in 13:
		base.append(lerpf(0.022, PI * 0.5, j / 12.0))
	for j in range(1, 13):
		base.append(lerpf(PI * 0.5, PI, j / 12.0))
	var ths := [base[0]]
	for j in range(1, base.size()):
		var t0: float = base[j - 1]
		var t1: float = base[j]
		var k := maxi(1, ceili(absf(_col_top(t1) - _col_top(t0)) / 0.04))
		for m in range(1, k + 1):
			ths.append(lerpf(t0, t1, float(m) / k))
	_cache["ths"] = ths
	return ths


static func _row_y(y0: float, y1: float, v: float) -> float:
	return lerpf(y0, y1, 1.0 - pow(1.0 - v, 1.35))


static func _jacket_mesh() -> ArrayMesh:
	if _cache.has("jacket"):
		return _cache["jacket"]
	var b := K.Bag.new()
	b.use(M.rule())
	var ths: Array = _panel_ths()
	var seam_j := 0
	for j in ths.size():
		if absf(float(ths[j]) - PI * 0.5) < absf(float(ths[seam_j]) - PI * 0.5):
			seam_j = j
	for side: float in [-1.0, 1.0]:
		# ---- the body: one panel a side from the zip (and the V's edge) round to the middle of his back
		b.group()
		b.paint(Color(1, 0, 0, 1), SH.P_LAME)
		var rows := []
		for i in ROWS_J + 1:
			var row := []
			for th: float in ths:
				var y := _row_y(JK_Y0, _col_top(th), float(i) / ROWS_J)
				row.append(jk_pt(y, PI * 0.5 - th * side))
			rows.append(row)
		var base: int = b.v.size()
		b.grid(rows, func(p: Vector3) -> Vector3: return Vector3(p.x, 0.12 * maxf(p.y - 1.8, 0.0) * 10.0, p.z))
		# the side's stripes: down the seam column (distance along each row)
		var n := ths.size()
		for i in ROWS_J + 1:
			var o := base + i * n
			var dist := PackedFloat32Array()
			dist.resize(n)
			dist[seam_j] = 0.0
			for j in range(seam_j + 1, n):
				dist[j] = dist[j - 1] + b.v[o + j].distance_to(b.v[o + j - 1])
			for j in range(seam_j - 1, -1, -1):
				dist[j] = dist[j + 1] + b.v[o + j].distance_to(b.v[o + j + 1])
			for j in n:
				b.col[o + j] = Color(minf(dist[j] * SH.STRIPE_K, 1.0), 0, 0, 1)
		# ---- the zip's tape and teeth: up the closed front from the hem, then up the V's edge to the collar
		var edge := []
		for k in 9:
			var y := lerpf(HEM_Y0 + 0.004, ZIP_Y, k / 8.0)
			edge.append(jk_pt(y, PI * 0.5 - 0.022 * side, 0.0028))
		for th: float in ths:
			var top := _col_top(th)
			if top <= ZIP_Y + 0.001:
				continue
			edge.append(jk_pt(top, PI * 0.5 - th * side, 0.0028))
			if top >= V_TOP - 0.0005:
				break
		var zl := 0.0
		for k in range(1, edge.size()):
			zl += (edge[k] as Vector3).distance_to(edge[k - 1])
		b.group()
		b.paint(Color(0, 0, zl * 0.5, 1), SH.P_ZIP)
		b.round_tube(edge, Vector3.FORWARD, 6, func(_t: float) -> float: return 0.0031, true)
		# ---- the sleeve: grown out of the jacket at the arm's root, roomy, gathered into the cuff
		b.group()
		b.paint(Color(1, 0, 0, 0.8), SH.P_LAME)
		var srings := []
		var xs := _sleeve_xs()
		for x: float in xs:
			var ring := []
			for j in 24:
				ring.append(_sleeve_pt(side, x, TAU * j / 24.0))
			srings.append(ring)
		base = b.v.size()
		b.tube(srings, false)
		_seam_col(b, base, 24, srings.size(), [0])   # (phi 0: the arm's top in the T-pose, its outside hanging down)
		# ---- the ribbed cuff: snug round the wrist, its foot rolled under
		var crings := []
		var x0: float = CUFF[0]
		var x1: float = CUFF[1]
		for e in [[x0, 0.004], [x0 + 0.004, 0.0072], [x1 - 0.004, 0.0072], [x1, 0.0045], [x1 - 0.003, 0.0005]]:
			var ring := []
			for j in 24:
				ring.append(M.arm_point(side, float(e[0]), TAU * j / 24.0, float(e[1])))
			crings.append(ring)
		b.group()
		b.paint(Color(1, 0, 48.0 / 400.0, 0.4), SH.P_LAME)
		b.tube(crings, false)
	# ---- the ribbed hem band, all the way round (the zip runs over it)
	var hrings := []
	for e in [[HEM_Y0 - 0.002, 0.0045], [HEM_Y0 + 0.003, 0.0098], [HEM_Y1 - 0.004, 0.0106], [HEM_Y1, 0.0098]]:
		var ring := []
		for j in 72:
			ring.append(M.torso_out(float(e[0]), TAU * j / 72.0 - PI * 0.5, float(e[1]), 1.0))
		hrings.append(ring)
	b.group()
	b.paint(Color(1, 0, 150.0 / 400.0, 0.4), SH.P_LAME)
	b.tube(hrings, false)
	_collar(b, ths)
	_zip_pull(b)
	_cache["jacket"] = HH.finish(b.commit())
	return _cache["jacket"]


# The stand collar: from one end of the V round the back of his neck to the other, a band standing up off the
# neckline and leaning out, more so at its open front ends; the jacket's top edge tucked inside it.
const COLLAR := [[0.0016, -0.009], [0.004, 0.01], [0.0085, 0.028], [0.0118, 0.0365], [0.0085, 0.0405], [0.0035, 0.035],
		[-0.0005, 0.016], [-0.0042, -0.007]]

static func _collar(b, ths: Array) -> void:
	var th_v := 0.3
	for th: float in ths:
		if _col_top(th) >= V_TOP - 0.0005:
			th_v = th
			break
	var n := 52
	var rings := []
	for k in n + 1:
		var th := lerpf(th_v, TAU - th_v, float(k) / n)
		var tf := minf(th, TAU - th)   # (the matching angle on his left)
		var a := PI * 0.5 - th
		var base := jk_pt(_col_top(tf), a)
		var o := Vector3(base.x, 0.0, base.z - M.neck_zc(base.y)).normalized()
		var ends := smoothstep(0.45, 0.0, tf - th_v)
		var lean := 0.22 + 0.5 * ends
		var ring := []
		for e in COLLAR:
			var up := float(e[1]) * (1.0 - 0.15 * ends)
			ring.append(base + o * (float(e[0]) + maxf(up, 0.0) * lean) + Vector3.UP * up)
		rings.append(ring)
	b.group()
	b.paint(Color(1, 0, 0, 0.2), SH.P_LAME)
	b.tube(rings, true)


# The zip's slider where it stops, and its pull tab hanging from it.
static func _zip_pull(b) -> void:
	var a := PI * 0.5
	var c := jk_pt(ZIP_Y + 0.002, a, 0.0062)
	var n := M.torso_normal(ZIP_Y, a, 1.0)
	b.group()
	b.paint(Color(0, 0, 0.02, 1), SH.P_ZIP)
	b.blob(c, 6, 10, func(d: Vector3) -> Vector3: return d * Vector3(0.0075, 0.011, 0.0042))
	var tab := []
	for k in 5:
		var t := float(k) / 4.0
		var y := ZIP_Y - 0.004 - 0.024 * t
		tab.append([jk_pt(y, a, 0.0072 + 0.002 * sin(PI * t)), n])
	b.use(M.rule())
	_strap(b, tab, 0.0085, 0.0022, SH.P_GOLD)


# The sleeve's ring positions: close at the root, round the shoulder and the elbow.
static func _sleeve_xs() -> Array:
	var out := []
	var x := M.ARM_X0
	while x < SLEEVE_END - 0.002:
		out.append(x)
		var step := 0.028
		step = minf(step, lerpf(0.028, 0.005, g(x - M.ARM_X0, 0.025)))
		step = minf(step, lerpf(0.028, 0.008, g(x - 0.3, 0.07)))
		step = minf(step, lerpf(0.028, 0.014, g(x - M.ELBOW_X, 0.05)))
		step = minf(step, lerpf(0.028, 0.012, g(x - 0.88, 0.03)))
		x += step
	out.append(SLEEVE_END)
	return out


# The sleeve at x, phi (Winter's coat sleeve's way): out of the jacket at the root (the jacket's distance where each
# part of the root's foot loop lies), then a roomy sleeve that stops following the arm's muscles, gathered in a
# little over the cuff.
static func _sleeve_raw(side: float, x: float, phi: float) -> Vector3:
	var s := clampf((x - M.ARM_X0) / (M.ARM_JOIN - M.ARM_X0), 0.0, 1.0)
	var f: Array = M._foot(phi)
	var fy := float(f[4].x)
	var fa := float(f[4].y)
	var at_foot := jd(fy, fa) - M._root_dip(fy, fa) * 2.5
	var d := lerpf(at_foot, 0.011, smoothstep(0.0, 1.0, s))
	d += 0.004 * smoothstep(0.4, 0.85, x)
	return M.arm_point(side, x, phi, d)


static func _sleeve_pt(side: float, x: float, phi: float) -> Vector3:
	var here := _sleeve_raw(side, x, phi)
	var stiff := smoothstep(0.36, 0.48, x)
	if stiff <= 0.0:
		return here
	var c := M.arm_center(side, x)
	var x0 := 0.46
	var r0 := (_sleeve_raw(side, x0, phi) - M.arm_center(side, x0)).length()
	var a := lerpf(r0, r0 + 0.004, clampf((x - x0) / (SLEEVE_END - x0), 0.0, 1.0))
	var m := (M.arm_point(side, x, phi) - c).length() + 0.009
	var r := _smaxf(a, m, 0.006)
	# gathered over the cuff (its last few cm come in toward the wrist, bunched)
	var gather := smoothstep(0.83, SLEEVE_END, x)
	r = lerpf(r, m + 0.004, gather * 0.7)
	var fold := 0.0035 * pow(sin(clampf((x - 0.56) / 0.15, 0.0, 1.0) * PI * 2.5), 2.0) * smoothstep(0.54, 0.58, x) \
			* smoothstep(0.72, 0.68, x) * smoothstep(-0.4, 0.7, sin(phi)) \
			+ 0.003 * pow(sin(clampf((x - 0.8) / 0.09, 0.0, 1.0) * PI * 3.0), 2.0) * gather
	var stiffp := c + (here - c).normalized() * (r + fold)
	return here.lerp(stiffp, stiff)


static func _smaxf(a: float, b: float, k: float) -> float:
	return 0.5 * (a + b + sqrt((a - b) * (a - b) + k * k))


# ---------------- gear: the headphones round his neck, a cream tuft on his chest ----------------

const CUP_TH := 0.66      # the cups' place round his neck (from his front toward his side)
const CUP_Y := 1.852      # ... and how high on him (they rest on the jacket at the foot of the collar)

# [cushion's middle, axis (the cushion faces back along it), outward] for one side.
static func _cup_frame(side: float) -> Array:
	var a := PI * 0.5 - CUP_TH * side
	var s := jk_pt(CUP_Y, a)
	var n := M.torso_normal(CUP_Y, a, 1.0)
	var out := Vector3(n.x, 0.0, n.z).normalized()
	var ax := (n * 0.7 + Vector3.UP * 0.72).normalized()
	var c := s + n * 0.004 + Vector3.UP * 0.006 + out * 0.012
	return [c, ax, out]


static func _gear_mesh() -> ArrayMesh:
	if _cache.has("gear"):
		return _cache["gear"]
	var b := K.Bag.new()
	b.use(_at(Vector3(0.0, 1.87, -0.01)))
	var tops := []
	for side: float in [-1.0, 1.0]:
		var f := _cup_frame(side)
		var c: Vector3 = f[0]
		var ax: Vector3 = f[1]
		# cushion (black), shell (orange), a silver rim and an orange cap
		_lathe(b, c, ax, [[0.03, -0.001], [0.043, 0.0], [0.048, 0.006], [0.046, 0.013]], 24, SH.P_DARK)
		_lathe(b, c, ax, [[0.044, 0.012], [0.051, 0.016], [0.051, 0.03], [0.045, 0.037]], 24, SH.P_CUP)
		_lathe(b, c, ax, [[0.046, 0.0355], [0.042, 0.04], [0.034, 0.041]], 24, SH.P_SILVER)
		_lathe(b, c, ax, [[0.035, 0.0405], [0.022, 0.0435], [0.0, 0.0445]], 24, SH.P_CUP)
		# the yoke: a silver fork from the band down to the cup's back edge (the edge toward his neck)
		var zc := M.neck_zc(1.9)
		var inward := (Vector3(0, c.y, zc) - c)
		inward = (inward - ax * inward.dot(ax)).normalized()
		tops.append(c + ax * 0.02 + inward * 0.055)
		b.group()
		b.paint(Color(1, 1, 1, 1), SH.P_SILVER)
		b.round_tube(K.spline([c + ax * 0.02 + inward * 0.049, c + ax * 0.022 + inward * 0.058], 3), ax, 6,
				func(_t: float) -> float: return 0.006)
	# the band: from each cup's yoke round the back of his neck, lying on the collar, padded, black
	var zc := M.neck_zc(1.9)
	var t0: Vector3 = tops[0]     # (his right cup's: the sides went -1, +1)
	var t1: Vector3 = tops[1]
	var a0 := atan2(t0.z - zc, t0.x)      # (his front is +z: both near PI / 2, the right one above it)
	var a1 := atan2(t1.z - zc, t1.x)
	if a1 < a0:
		a1 += TAU                          # (so from a0 up to a1 passes 3 PI / 2: round his back)
	var pts := []
	var n := 24
	for i in n + 1:
		var t := float(i) / n
		var a := lerpf(a0, a1, t)
		var back := 1.0 - absf(t - 0.5) * 2.0
		var r := lerpf(Vector2(t0.x, t0.z - zc).length(), 0.13, smoothstep(0.0, 0.35, minf(t, 1.0 - t)))
		var y := lerpf(t0.y, 1.935, smoothstep(0.0, 0.35, minf(t, 1.0 - t))) + 0.004 * back
		var p := Vector3(cos(a) * r, y, zc + sin(a) * r)
		if i == 0:
			p = t0
		elif i == n:
			p = t1
		pts.append([p, Vector3(cos(a), 0.4, sin(a)).normalized()])
	_strap(b, pts, 0.024, 0.01, SH.P_DARK)
	# a tuft of cream fur on his chest under the throat (in the jacket's V)
	for k in 3:
		var u := float(k) - 1.0
		var a := PI * 0.5 + u * 0.12
		var r0 := torso_out(1.83 - 0.01 * absf(u), a, -0.003)
		var nrm := torso_nrm(1.83, a)
		var dir := (Vector3(u * 0.25, -1.0, 0.0) + nrm * 0.3).normalized()
		b.use(_at(r0))
		HH.lock(b, [r0, r0 + dir * 0.022 + nrm * 0.004, r0 + dir * 0.042 + nrm * 0.006, r0 + dir * 0.055 + nrm * 0.004], nrm,
				0.022, 0.007, 1.0, SH.P_LOCK, 6, 6)
	_cache["gear"] = HH.finish(b.commit())
	return _cache["gear"]
static func _claw(b, pts: Array, r: float) -> void:
	b.group()
	b.paint(Color(1, 1, 1, 1), SH.P_CLAW)
	b.round_tube(K.spline(pts, 4), Vector3.UP, 5, func(t: float) -> float: return r * (1.0 - pow(t, 1.2) * 0.95))


static func _finger(b, pts: Array, r: float, claw_len: float) -> void:
	var path := K.spline(pts, 6)
	var cnt := path.size()
	b.group()
	b.paint(Color(0, 0, 0, 1), SH.P_FUR)
	b.round_tube(path, Vector3.UP, 7, func(t: float) -> float:
		return r * (1.0 - 0.22 * t) * (1.0 + 0.1 * g(t - 0.45, 0.08) + 0.08 * g(t - 0.78, 0.07)))
	var last: Vector3 = path[cnt - 1]
	var dir: Vector3 = (last - (path[cnt - 2] as Vector3)).normalized()
	_claw(b, [last - dir * r * 0.7, last + dir * claw_len * 0.55 + Vector3.DOWN * claw_len * 0.1,
			last + dir * claw_len * 0.85 + Vector3.DOWN * claw_len * 0.5], r * 0.7)


# A furry hand: a slim palm, four long fingers a little curled, a thumb forward, each with a small dark claw.
static func _hand(b, side: float) -> void:
	var z0 := K.curve(M.ARM_ZS, 1.0) + 0.004
	var y0 := M.ARM_Y
	var rings := []
	for i in 8:
		var t := float(i) / 7.0
		var x := lerpf(0.962, 1.072, t)
		var hw := lerpf(0.041, 0.043, smoothstep(0.0, 0.45, t)) - 0.004 * smoothstep(0.85, 1.0, t)
		var hh := lerpf(0.029, 0.017, smoothstep(0.0, 0.7, t))
		var ring := []
		for j in 16:
			var a := TAU * j / 16.0
			var up := sin(a)
			ring.append(Vector3(x * side, y0 + up * hh - 0.002, z0 + cos(a) * hw))
		rings.append(ring)
	b.group()
	b.paint(Color(0, 0, 0, 1), SH.P_FUR)
	b.tube(rings, false)
	b.group()
	b.blob(Vector3(1.067 * side, y0 - 0.004, z0), 6, 10, func(d: Vector3) -> Vector3: return d * Vector3(0.013, 0.016, 0.04))
	for f in 4:
		var z := z0 + lerpf(0.03, -0.03, f / 3.0)
		var len: float = [0.088, 0.098, 0.093, 0.076][f]
		var x0 := 1.062
		var spread := (z - z0) * 1.2
		var pts := [Vector3(x0 * side, y0 - 0.001, z), Vector3((x0 + len * 0.42) * side, y0 - 0.005, z0 + spread),
				Vector3((x0 + len * 0.78) * side, y0 - 0.015, z0 + spread * 1.12), Vector3((x0 + len) * side, y0 - 0.03, z0 + spread * 1.18)]
		_finger(b, pts, 0.0098 if f < 3 else 0.009, 0.02)
	var thumb := [Vector3(0.982 * side, y0 - 0.006, z0 + 0.032), Vector3(1.024 * side, y0 - 0.014, z0 + 0.056),
			Vector3(1.056 * side, y0 - 0.024, z0 + 0.063)]
	_finger(b, thumb, 0.011, 0.017)



# ---------------- the lower body: the trousers' legs, ankle cuffs, feet ----------------

# The tracksuit's trousers from the men's LEG_TOP (inside the hips: the hips are the upper's) down to ribbed ankle cuffs,
# a little roomy below the knee and gathered into the cuff, a cream stripe pair down each outside seam; his fur below.
const CUFF_Y := 0.158         # the ankle cuff's foot
const CUFF_TOP := 0.205       # its top

static func _lower_mesh() -> ArrayMesh:
	if _cache.has("lower"):
		return _cache["lower"]
	var b := K.Bag.new()
	_trousers(b)
	for side: float in [-1.0, 1.0]:
		_foot(b, side)
	_cache["lower"] = HH.finish(b.commit())
	return _cache["lower"]


# How far the trouser leg stands off his leg at y: close over the thigh, roomy from the knee down, gathered at the cuff.
static func _ease(y: float) -> float:
	var e := 0.006 + maxf(0.0, 0.064 - M.leg_r(y)) * 0.85 * smoothstep(0.66, 0.5, y)
	return lerpf(e, 0.011, smoothstep(CUFF_TOP + 0.06, CUFF_TOP + 0.004, y))


static func _trousers(b) -> void:
	b.use(M.rule())
	for side: float in [-1.0, 1.0]:
		# the leg, down to inside the cuff (column 5 of 20 is the outside: a = PI / 2)
		b.group()
		b.paint(Color(1, 0, 0, 0.6), SH.P_LAME)
		var base: int = b.v.size()
		var rings := []
		var ys: Array = M.leg_ys(M.LEG_TOP, CUFF_TOP + 0.03)
		ys.append(CUFF_TOP + 0.012)
		ys.append(CUFF_TOP + 0.003)
		for y: float in ys:
			var ring := []
			for j in 20:
				ring.append(M.leg_point(side, y, TAU * j / 20.0, _ease(y)))
			rings.append(ring)
		var tuck := []
		for j in 20:
			tuck.append(M.leg_point(side, CUFF_TOP - 0.008, TAU * j / 20.0, 0.0045))
		rings.append(tuck)
		b.tube(rings, false)
		_seam_col(b, base, 20, rings.size(), [5])
		# the ribbed cuff: snug round the ankle, its foot rolled under onto the fur
		rings = []
		for e in [[CUFF_Y - 0.004, 0.0015], [CUFF_Y + 0.001, 0.0062], [CUFF_TOP - 0.003, 0.0078], [CUFF_TOP + 0.002, 0.004],
				[CUFF_TOP - 0.004, 0.001]]:
			var ring := []
			for j in 20:
				ring.append(M.leg_point(side, float(e[0]), TAU * j / 20.0, float(e[1])))
			rings.append(ring)
		b.group()
		b.paint(Color(1, 0, 46.0 / 400.0, 0.4), SH.P_LAME)
		b.tube(rings, false)
		# his fur from inside the cuff down to the foot
		b.group()
		b.paint(Color(0, 0, 0, 1), SH.P_FUR)
		M.leg_tube(b, side, CUFF_TOP - 0.01, M.LEG_BOT, 0.0, 20, true)


# A long squirrel foot flat on the floor, heel to toes, broadening to four toes with small dark claws.
static func _foot(b, side: float) -> void:
	var x := M.HIP_X * side
	b.use(K.LEG_L if side > 0.0 else K.LEG_R)
	var path := K.spline([Vector3(x, 0.07, -0.105), Vector3(x, 0.08, -0.045), Vector3(x, 0.058, 0.06), Vector3(x, 0.04, 0.15),
			Vector3(x, 0.032, 0.195)], 14)
	var cnt := path.size()
	b.group()
	b.paint(Color(0, 0, 0, 1), SH.P_FUR)
	b.sweep(path, Vector3.UP, 14, func(i: int, j: int) -> Vector2:
		var t := float(i) / (cnt - 1)
		var a := TAU * j / 14.0
		var w := lerpf(0.036, 0.05, smoothstep(0.25, 0.95, t)) - 0.012 * smoothstep(0.93, 1.0, t)
		var h := lerpf(0.062, 0.03, smoothstep(0.15, 1.0, t)) * lerpf(0.75, 1.0, sqrt(smoothstep(0.0, 0.15, t)))
		var yy := sin(a) * h
		yy = maxf(yy, -((path[i] as Vector3).y - 0.004))
		return Vector2(cos(a) * w * (1.0 - 0.3 * smoothstep(0.92, 1.0, t)), yy), true)
	for k in 4:
		var u := float(k) / 3.0 - 0.5
		var tz := 0.205 - 0.03 * absf(u) * 2.0
		var c := Vector3(x + u * 0.072 * side, 0.022, tz)
		b.group()
		b.paint(Color(0, 0, 0, 1), SH.P_FUR)
		b.blob(c, 6, 10, func(d: Vector3) -> Vector3: return d * Vector3(0.0145, 0.019, 0.03))
		var fwd := Vector3(u * 0.4 * side, 0.0, 1.0).normalized()
		var tip := c + fwd * 0.026 + Vector3(0, 0.004, 0)
		_claw(b, [tip - fwd * 0.006, tip + fwd * 0.012, tip + fwd * 0.02 + Vector3(0, -0.014, 0)], 0.0058)



# ---------------- the tail (its own bones: Sway) ----------------

# Out of the trousers' back under the jacket's hem, down behind him and up in a tall S, its tip curling back. Skinned to
# four bones in a chain (Sway).
const TAIL := [Vector3(0.0, 1.095, -0.1), Vector3(0.0, 1.05, -0.2), Vector3(0.0, 1.05, -0.33), Vector3(0.0, 1.13, -0.46),
		Vector3(0.0, 1.32, -0.55), Vector3(0.0, 1.58, -0.585), Vector3(0.0, 1.82, -0.57), Vector3(0.0, 2.03, -0.53),
		Vector3(0.0, 2.2, -0.53), Vector3(0.0, 2.3, -0.61), Vector3(0.0, 2.29, -0.73), Vector3(0.0, 2.2, -0.78),
		Vector3(0.0, 2.12, -0.74)]
const TAIL_SPLIT := [0.2, 0.45, 0.72]
const TAIL_N := 56


static func _tail_path() -> Array:
	if not _cache.has("tail_path"):
		_cache["tail_path"] = K.spline(TAIL, TAIL_N)
	return _cache["tail_path"]


static func _tail_r(t: float) -> float:
	return K.curve([[0.0, 0.032], [0.07, 0.05], [0.2, 0.095], [0.4, 0.13], [0.6, 0.14], [0.78, 0.125], [0.9, 0.09],
			[0.97, 0.045], [1.0, 0.01]], t)


static func _tail_weights(t: float) -> Dictionary:
	var w := {}
	var ks := []
	for s in TAIL_SPLIT:
		ks.append(smoothstep(float(s) - 0.07, float(s) + 0.07, t))
	var ws := [1.0 - ks[0], ks[0] - ks[1], ks[1] - ks[2], ks[2]]
	for i in 4:
		if ws[i] > 0.001:
			w[Sway.BONES[i][2]] = ws[i]
	return w


static func _tail_mesh() -> ArrayMesh:
	if _cache.has("tail"):
		return _cache["tail"]
	var b := K.Bag.new()
	var path := _tail_path()
	var cnt := path.size()
	var fr: Array = K.frames(path, Vector3(1.0, 0.0, 0.0))
	var sides := 22
	var base: int = b.v.size()
	b.group()
	b.use(func(_p: Vector3) -> Dictionary: return {})
	for i in cnt:
		var t := float(i) / (cnt - 1)
		var r := _tail_r(t)
		var tg: Vector3 = fr[i][2]
		for j in sides:
			var a := TAU * j / sides
			# tufts: soft ridges spiralling along it, their crests standing out (a ragged, fluffy outline)
			var x := float(j) / sides * 7.0 + t * 6.0
			var tooth := 1.0 - absf(fposmod(x, 1.0) * 2.0 - 1.0)
			var lobe := (0.26 * tooth * tooth - 0.08) * smoothstep(0.03, 0.2, t) * (1.0 - smoothstep(0.93, 1.0, t))
			var rr := r * (1.0 + lobe)
			b.paint(Color(tg.x * 0.5 + 0.5, tg.y * 0.5 + 0.5, tg.z * 0.5 + 0.5, tooth * tooth), SH.P_TAIL)
			b.add((path[i] as Vector3) + (fr[i][0] as Vector3) * cos(a) * rr + (fr[i][1] as Vector3) * sin(a) * rr,
					Vector2(float(j) / sides, t))
	for i in cnt - 1:
		var mid: Vector3 = ((path[i] as Vector3) + (path[i + 1] as Vector3)) * 0.5
		for j in sides:
			var j2 := (j + 1) % sides
			var a := base + i * sides + j
			var bb := base + i * sides + j2
			var c := base + (i + 1) * sides + j2
			var d := base + (i + 1) * sides + j
			var o: Vector3 = (b.v[a] + b.v[bb] + b.v[c] + b.v[d]) * 0.25 - mid
			b.tri(a, bb, c, o)
			b.tri(a, c, d, o)
	for i in cnt:
		b.use(_const_w(_tail_weights(float(i) / (cnt - 1))))
		var ri: int = b.cur_rule
		for j in sides:
			b.wfn[base + i * sides + j] = ri
	# locks all over it, lying along it toward the tip and flaring out: the fluff
	var rng := RandomNumberGenerator.new()
	rng.seed = 4417
	# (thin wisps, many, scattered: broad blades in rows read as a pinecone)
	for i in 190:
		var t := lerpf(0.08, 0.96, pow(rng.randf(), 0.85))
		var k0 := int(t * (cnt - 1))
		var r := _tail_r(t)
		var tg: Vector3 = fr[k0][2]
		b.use(_const_w(_tail_weights(t)))
		var a := rng.randf() * TAU
		var out: Vector3 = ((fr[k0][0] as Vector3) * cos(a) + (fr[k0][1] as Vector3) * sin(a)).normalized()
		var root: Vector3 = (path[k0] as Vector3) + out * r * 0.8
		var L := r * rng.randf_range(1.0, 1.5) * (1.0 - 0.4 * smoothstep(0.85, 0.96, t))
		var dir := (tg * 0.85 + out * rng.randf_range(0.25, 0.45)).normalized()
		var side := out.cross(tg).normalized() * rng.randf_range(-0.15, 0.15)
		# (lying along it and curling back in at the tip: soft, not bristling)
		HH.lock(b, [root, root + dir * L * 0.35, root + dir * L * 0.7 + tg * L * 0.1 - out * L * 0.04 + side * L,
				root + dir * L + tg * L * 0.3 - out * L * 0.2 + side * L * 1.6],
				out, r * rng.randf_range(0.3, 0.45), r * 0.1, 0.0, SH.P_LOCK, 5, 4)
	# a crest of locks off the curled tip
	var tipi := cnt - 1
	b.use(_const_w(_tail_weights(1.0)))
	var ttg: Vector3 = fr[tipi][2]
	for k in 4:
		var a := TAU * k / 4.0
		var out: Vector3 = ((fr[tipi][0] as Vector3) * cos(a) + (fr[tipi][1] as Vector3) * sin(a)).normalized()
		var root: Vector3 = (path[tipi - 2] as Vector3)
		var dir := (ttg * 0.9 + out * 0.2).normalized()
		HH.lock(b, [root, root + dir * 0.025, root + dir * 0.045 - out * 0.004, root + dir * 0.055 - out * 0.012], out, 0.032, 0.009, 0.0, SH.P_LOCK, 6, 6)
	_cache["tail"] = HH.finish(b.commit())
	return _cache["tail"]


# What sways: the tail, on four helper bones in a chain off his hips (each at rest exactly on the hips, so without Sway
# the tail just follows them). Every frame, after the animation and the crouch, Sway turns each about its pivot: a lazy
# sway side to side that runs up the tail, a squirrel's flick now and then, a damped spring pushed by his motion
# (streaming back as he runs, held back off his wings as he bends forward). (hellhound.gd's Sway, a squirrel's.)
class Sway extends SkeletonModifier3D:
	# [bone, parent, the stand-in bone the mesh is written with, yaw range, pitch range (+ forward), stiffness,
	#  damping, sway amplitude (radians), sway phase lag]
	const BONES := [
		["squirrel.tail0", "hips", "kneeIK.l", Vector2(-0.3, 0.3), Vector2(-0.9, 0.2), 40.0, 6.0, 0.05, 0.0],
		["squirrel.tail1", "squirrel.tail0", "kneeIK.r", Vector2(-0.35, 0.35), Vector2(-0.5, 0.3), 32.0, 5.0, 0.07, 0.7],
		["squirrel.tail2", "squirrel.tail1", "elbowIK.l", Vector2(-0.45, 0.45), Vector2(-0.5, 0.4), 26.0, 4.0, 0.09, 1.4],
		["squirrel.tail3", "squirrel.tail2", "elbowIK.r", Vector2(-0.6, 0.6), Vector2(-0.6, 0.6), 22.0, 3.2, 0.12, 2.1],
	]

	var _b := []
	var _th := []
	var _om := []
	var _last := Vector3.ZERO
	var _vel := Vector3.ZERO
	var _acc := Vector3.ZERO
	var _t := 0.0
	var _ph := 0.0
	var _known := false
	var _ordered := false

	static func ensure_bones(sk: Skeleton3D) -> bool:
		if sk.find_bone(BONES[0][0]) >= 0:
			return true
		if sk.has_meta("tall_skin"):
			return false
		if sk.find_bone("hips") < 0:
			return false
		for e in BONES:
			var i := sk.add_bone(e[0])
			sk.set_bone_parent(i, sk.find_bone(e[1]))
			sk.set_bone_rest(i, Transform3D.IDENTITY)
			sk.reset_bone_pose(i)
		return true

	static func remapped(mesh: ArrayMesh, sk: Skeleton3D, have: bool) -> ArrayMesh:
		var key := "sway" if have else "plain"
		if mesh.has_meta(key):
			return mesh.get_meta(key)
		var swap := {}
		for e in BONES:
			swap[K.bone_index(e[2])] = sk.find_bone(e[0]) if have else K.bone_index("hips")
		var arr := mesh.surface_get_arrays(0)
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		for i in bones.size():
			if swap.has(bones[i]):
				bones[i] = swap[bones[i]]
		arr[Mesh.ARRAY_BONES] = bones
		var fmt := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		if arr[Mesh.ARRAY_CUSTOM1] != null:
			fmt |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fmt)
		mesh.set_meta(key, out)
		return out

	# Where each bone turns: the tail's root, then its path at each split.
	static func pivots() -> Array:
		var path := K.spline(TAIL, TAIL_N)
		var out := [TAIL[0]]
		for s in TAIL_SPLIT:
			out.append(path[int(round(float(s) * (path.size() - 1)))])
		return out

	func _process_modification_with_delta(delta: float) -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		if not _ordered:
			_ordered = true
			if get_index() < get_parent().get_child_count() - 1:
				get_parent().move_child.call_deferred(self, -1)
		if _b.is_empty():
			var pv := pivots()
			for i in BONES.size():
				var e: Array = BONES[i]
				var bi := sk.find_bone(e[0])
				var pi := sk.find_bone(e[1])
				if bi < 0 or pi < 0:
					_b.clear()
					return
				_b.append([bi, sk.get_bone_global_rest(pi).affine_inverse() * (pv[i] as Vector3)])
				_th.append(Vector2.ZERO)
				_om.append(Vector2.ZERO)
			_ph = float(get_instance_id() % 1000) * 0.37
		var dt := clampf(delta, 0.0, 1.0 / 20.0)
		_t += dt
		var gx := sk.global_transform
		var gb := gx.basis.orthonormalized()
		var hips := sk.find_bone("hips")
		var hp := sk.get_bone_global_pose(hips)
		var turn := (hp.basis * sk.get_bone_global_rest(hips).basis.inverse()).orthonormalized()
		var at := gx * hp.origin
		var vl := Vector3.ZERO
		var al := Vector3.ZERO
		if _known and dt > 0.0:
			var v := (at - _last) / dt
			var nv := _vel.lerp(v, 1.0 - exp(-dt * 6.0))
			_acc = _acc.lerp((nv - _vel) / dt, 1.0 - exp(-dt * 6.0))
			_vel = nv
			vl = turn.inverse() * (gb.inverse() * _vel)
			al = turn.inverse() * (gb.inverse() * _acc)
			if not vl.is_finite() or vl.length() > 40.0:
				vl = Vector3.ZERO
			if not al.is_finite() or al.length() > 80.0:
				al = Vector3.ZERO
		_last = at
		var speed := Vector2(vl.x, vl.z).length() / maxf(gx.basis.get_scale().x, 0.01)
		var run := clampf(speed / 7.0, 0.0, 1.0)
		# (the hips' pitch: bent forward in a crouch the tail leans back so it stays off his back and wings)
		var bend := clampf(-(turn * Vector3.UP).z, -1.0, 1.0)
		# a flick now and then: the upper tail snaps forward and back
		var flick := pow(maxf(sin(_t * 0.85 + _ph), 0.0), 18.0) * (1.0 - run)
		for i in BONES.size():
			var e: Array = BONES[i]
			var bi: int = _b[i][0]
			var piv: Vector3 = _b[i][1]
			var sw := float(e[7]) * (1.0 - 0.5 * run) * (sin(_t * 1.7 + _ph - float(e[8])) + 0.3 * sin(_t * 0.71 + _ph * 1.7 - float(e[8])))
			var lean := -(0.62 if i == 0 else 0.12) * run - (0.55 if i == 0 else 0.0) * maxf(bend, 0.0)
			lean += flick * (0.0 if i < 2 else 0.35) * sin(_t * 14.0)
			var push := Vector2(-al.x * 0.01, -al.z * 0.008) * (1.0 + i * 0.4)
			var lo := Vector2((e[3] as Vector2).x, (e[4] as Vector2).x)
			var hi := Vector2((e[3] as Vector2).y, (e[4] as Vector2).y)
			var aim := (Vector2(sw, lean) + push).clamp(lo, hi)
			var th: Vector2 = _th[i]
			var om: Vector2 = _om[i]
			om += (float(e[5]) * (aim - th) - float(e[6]) * om) * dt
			th += om * dt
			th = th.clamp(lo, hi)
			_th[i] = th
			_om[i] = om
			var bs := Basis(Vector3.UP, th.x) * Basis(Vector3.RIGHT, th.y)
			sk.set_bone_pose_position(bi, piv - bs * piv)
			sk.set_bone_pose_rotation(bi, bs.get_rotation_quaternion())
		_known = true



# ---------------- his crown: the Equalizer halo (eq_halo.gd) ----------------

static func crown(hull_pts: PackedVector3Array) -> Node3D:
	return EQ.crown(hull_pts)


# ---------------- wings: the Knight's feathers in shimmering gold ----------------

const WING_K := 1.1          # a touch bigger than the Knight's (the picture's wings are big)

static func wings(_skin := "") -> Node3D:
	var n := Node3D.new()
	n.name = "Wings"
	# (Dec 13, the note: "Change his wings to be shimmery and gold to match his track suit")
	var mat := K.material("squirrel_wing_gold", GOLD_WING_SHADER, {"main_col": Color("#d69b2e").linear_to_srgb(),
			"tip_col": Color("#efc65c").linear_to_srgb(), "shade_col": Color("#8a5614").linear_to_srgb(),
			"hi_col": Color("#ffd97c").linear_to_srgb()})
	for side: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.name = "L" if side < 0 else "R"
		wing.position = Vector3(Knight.WING_ROOT.x * side, Knight.WING_ROOT.y, Knight.WING_ROOT.z)
		n.add_child(wing)
		var mi := MeshInstance3D.new()
		mi.name = "Feathers"
		mi.mesh = Knight._wing_mesh(side)
		mi.material_override = mat
		mi.scale = Vector3.ONE * WING_K
		wing.add_child(mi)
	return n


# Gold feathers (UV.x across a vane -1..1, UV.y along it, UV2 its seed and length, CUSTOM0.w its kind: the Knight's
# mesh). Gold by colour, not by mirror (WingMotion.glow_guard caps a wing's gloss, metal and glow anyway): a warm sheen
# that grows toward glancing angles, so the gold shifts as the wings move; barbs; and a few small glints, each fixed on
# its feather and seen over a broad range of angles (they fade in and out slowly, never blink), faded out where they'd
# be smaller than a pixel. Integer hashes only.
const GOLD_WING_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec3 main_col; uniform vec3 tip_col; uniform vec3 shade_col; uniform vec3 hi_col;
varying float kind;
varying vec2 sl;

void vertex() {
	kind = CUSTOM0.w;
	sl = UV2;
}

uint ih(uint x) { x ^= x >> 16u; x *= 2146121005u; x ^= x >> 15u; x *= 2221713035u; x ^= x >> 16u; return x; }
float hs(float n) { return float(ih(uint(int(floor(n * 1000.0)) + 50000)) & 16777215u) / 16777215.0; }
float hv(vec2 p) { ivec2 c = ivec2(floor(p)); return float(ih(uint(c.x + 70000) ^ ih(uint(c.y + 90000))) & 16777215u) / 16777215.0; }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hv(i), hv(i + vec2(1, 0)), f.x), mix(hv(i + vec2(0, 1)), hv(i + vec2(1, 1)), f.x), f.y); }

void fragment() {
	float v = UV.x;
	float u = UV.y;
	float seed = sl.x;
	float len = sl.y;
	// the round tip (the mesh ends square)
	float tip = sqrt(max(0.0, 1.0 - pow(max(u - 0.72, 0.0) / 0.28, 2.0)));
	float av = abs(v) / max(tip, 0.001);
	float edge = 0.95 - 0.06 * vn(vec2(u * 24.0 * len + seed * 50.0, sign(v) * 3.0));
	if (av > edge) { discard; }
	float barbs = 0.5 + 0.5 * sin((u * len - av * 0.03) * 700.0);
	barbs = mix(barbs, 0.5, smoothstep(0.15, 0.6, fwidth(u * len * 700.0) / 6.2832));
	vec3 col = mix(main_col, tip_col, smoothstep(0.55, 1.0, u) * 0.55);
	col *= 0.9 + 0.12 * barbs;
	col = mix(col, shade_col, (1.0 - smoothstep(0.0, 0.35, u)) * 0.5);
	col = mix(col, shade_col, smoothstep(0.55, 0.9, av) * 0.3);
	col *= 0.94 + 0.1 * hs(seed * 29.0);
	float quill = 1.0 - smoothstep(0.02, 0.06 * (1.0 - u * 0.7), av);
	col = mix(col, tip_col, quill * 0.6);
	// the sheen: brighter, paler gold toward glancing angles (so it shifts as the wing turns), a little along the barbs
	float fres = 1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	float sheen = pow(fres, 1.8) * (0.75 + 0.25 * barbs);
	col = mix(col, hi_col, sheen * 0.3);
	// glints: one cell in twenty-two along a feather holds a small bright fleck, turned its own way
	vec2 gp = vec2(u * len * 90.0, (v * 0.5 + 0.5) * 5.0 + seed * 37.0);
	vec2 gc = floor(gp);
	float on = step(0.955, hv(gc + vec2(seed * 211.0, 0.0)));
	vec2 gf = fract(gp) - 0.5;
	float dot_shape = 1.0 - smoothstep(0.12, 0.38, length(gf * vec2(1.0, 1.6)));
	vec3 gd = normalize(vec3(hv(gc + 3.1) - 0.5, hv(gc + 7.7) - 0.5, 0.7));
	float facing = smoothstep(0.55, 0.92, abs(dot(normalize(NORMAL + gd * 0.6), VIEW)));
	float small = 1.0 - smoothstep(0.25, 0.7, max(fwidth(gp.x), fwidth(gp.y)));
	float glint = on * dot_shape * facing * small;
	col = mix(col, hi_col, glint * 0.55);
	ALBEDO = pow(col, vec3(2.2));
	ROUGHNESS = 0.62;
	METALLIC = 0.2;
	SPECULAR = 0.35;
	EMISSION = pow(hi_col, vec3(2.2)) * (glint * 0.22 + sheen * 0.05);
	BACKLIGHT = vec3(0.34, 0.27, 0.12);
}
"""
