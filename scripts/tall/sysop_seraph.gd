# The Sysop Seraph (angel; Dec 13): a guardian of uptime, the helpful, kind half of the sysadmin pair (his demon is
# gloat_imp.gd). An ORIGINAL design, a nod through theme and general traits only (tall, lean, wavy short blonde hair,
# a chin strap and goatee): no real face is modelled. On the shared men's figure (tall_figure_m.gd, M: torso, arms,
# hands; his head is sysop_head.gd, "kind"), so his head, upper and lower mix with every other man's:
#   - a crisp white band-collar shirt, the top button open, the sleeves rolled to just below the elbow (a rolled cuff
#     each side, its pale blue lining showing);
#   - over it a sky-blue knitted sweater vest: a V neck, ribbed bands at the neck, armholes and hem, each with a thin
#     gold stripe (painted on the shirt's torso, SHADER);
#   - a lanyard round his neck (sky blue, little halos printed along it) with an access badge: a halo-and-wings mark, a
#     plain silhouette for a photo, a barcode and a green "all systems up" light;
#   - a brown leather belt with a brushed silver buckle; a tool pouch on his right hip (a screwdriver and a pen standing
#     in it); a coiled blue patch cable clipped on a carabiner behind his left hip;
#   - his SANDBOX: a little glass cube clipped at his left hip, sand inside in a dune, a tiny rubber duck sitting on it
#     (the safe place to try things), the glass its own see-through mesh;
#   - stone-grey cargo trousers (a patch pocket with a flap on each thigh) breaking over white sneakers with sky-blue
#     heel tabs and gold eyelets;
#   - his crown (sysop_halo.gd, "uptime_halo"): a ring of status lights with a slow loading glow running round it;
#   - wings: the Delivery Boy's articulated feather kit (boop.gd's meshes) in white, with fine circuit traces running
#     along the vanes toward silver tips, a faint cyan pulse travelling out along them (well under 1 Hz).
# gloat_imp.gd borrows the geometry helpers here (_lathe, _torus, _box, _band, _arm_ring, _sneaker, _trouser_ring).
# Model space at rest (tall_kit.gd: KayKit units, +Z his front, +X his left, the T-pose), skinned by K's Bag.
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const M = preload("res://scripts/tall/tall_figure_m.gd")
const H = preload("res://scripts/tall/sysop_head.gd")
const HALO = preload("res://scripts/tall/sysop_halo.gd")
const BP = preload("res://scripts/tall/boop.gd")

const NAME := "SysopSeraph"
const LABEL := "Sysop Seraph"
const ROLE := "angel"
const CROWN := "uptime_halo"
const CROWN_LABEL := "Uptime halo"
const PALETTE := {
	"skin": "#eabb9a",
	"shirt": "#f7f8fa", "shirt_shade": "#c9d3e0", "lining": "#a9cdec",
	"vest": "#7db6e6", "vest_dark": "#4f86bd", "gold": "#e8b94a",
	"trouser": "#a49c8c", "trouser_dark": "#6f685c",
	"leather": "#7a4a26", "leather_dark": "#4a2a12", "metal": "#c8ccd2",
	"lanyard": "#5aa2e0", "badge": "#fbfbf8", "cable": "#2f6fd6", "handle": "#f0a830",
	"sneaker": "#f4f4f2", "sole": "#d8d8d4", "tab": "#7db6e6",
	"sand": "#e6cf96", "duck": "#ffd21e", "beak": "#ff8a1c",
	"wing_white": "#fbfcff", "wing_ivory": "#eef2f8", "wing_shade": "#c8d2e2", "trace": "#57d8f0", "tip": "#d6dde8",
}

# Part ids (CUSTOM0.w, SHADER).
const P_SKIN := 0.0
const P_SHIRT := 1.0       # COLOR.a: 1 the torso (vest painted on it), 0.6 an arm, 0.3 a rolled cuff, 0.5 the collar
const P_TROUSER := 2.0     # COLOR.a: 1 the legs, 0.5 a pocket or its flap
const P_SHOE := 3.0        # COLOR.a: 1 the upper, 0.5 the sole
const P_LEATHER := 4.0
const P_METAL := 5.0
const P_LANYARD := 6.0     # UV.y along it (metres)
const P_BADGE := 7.0       # UV its face (0..1)
const P_CABLE := 8.0
const P_HANDLE := 9.0
const P_SAND := 10.0
const P_DUCK := 11.0       # COLOR.r 1 the beak

const ROLL_X := 0.655      # the sleeves end here (rolled), the forearm bare beyond
const BELT_Y0 := 1.098
const BELT_Y1 := 1.146

static var _cache := {}


# ================================================================ the pieces Characters asks for

static func add(sk: Skeleton3D, slot: String, role: String, skin_hex: String) -> void:
	var skin: String = skin_hex if skin_hex != "" else str(PALETTE["skin"])
	match slot:
		"head":
			var pal := {}
			if skin_hex != "":
				pal["skin"] = skin_hex
			H.add(sk, role, pal, "kind")
		"upper":
			K.put(sk, "Sysop_Body", _body_mesh(), material(skin, false))
			K.put(sk, "Sysop_Gear", _gear_mesh(), material(skin, true))
			var gl := K.put(sk, "Sysop_Glass", _glass_mesh(), _glass_material())
			gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"lower":
			K.put(sk, "Sysop_Legs", _legs_mesh(), material(skin, false))


static func hull() -> PackedVector3Array:
	return H.hull("kind")


static func crown(hull_pts: PackedVector3Array) -> Node3D:
	return HALO.crown(hull_pts)


# ================================================================ small tools (gloat_imp.gd uses these too)

static func g(x: float, s: float) -> float:
	return exp(-(x / s) * (x / s))


# A lathe round `axis` through c: prof = [[r, h], ...] (bottom middle, out, up, back in at the top).
static func _lathe(b, c: Vector3, axis: Vector3, x0: Vector3, prof: Array, segs: int, local_uv := false) -> void:
	var ax := axis.normalized()
	var xa := (x0 - ax * x0.dot(ax)).normalized()
	var ya := ax.cross(xa)
	var base: int = b.v.size()
	var m := prof.size()
	var rmax := 0.0
	for e in prof:
		rmax = maxf(rmax, float(e[0]))
	for i in m:
		for j in segs:
			var a := TAU * j / segs
			var r := float(prof[i][0])
			var uv := Vector2(cos(a), sin(a)) * r / maxf(rmax, 1e-5) if local_uv else Vector2(float(j) / segs, float(i) / (m - 1))
			b.add(c + ax * float(prof[i][1]) + (xa * cos(a) + ya * sin(a)) * r, uv)
	for i in m - 1:
		var dr := float(prof[i + 1][0]) - float(prof[i][0])
		var dh := float(prof[i + 1][1]) - float(prof[i][1])
		for j in segs:
			var j2 := (j + 1) % segs
			var a := TAU * (j + 0.5) / segs
			var o := (xa * cos(a) + ya * sin(a)) * dh - ax * dr
			b.tri(base + i * segs + j, base + i * segs + j2, base + (i + 1) * segs + j2, o)
			b.tri(base + i * segs + j, base + (i + 1) * segs + j2, base + (i + 1) * segs + j, o)


# A ring round c in the plane facing `nrm`: radius R, wire r.
static func _torus(b, c: Vector3, nrm: Vector3, R: float, r: float, n := 12, m := 5) -> void:
	var nn := nrm.normalized()
	var xa := nn.cross(Vector3.UP if absf(nn.y) < 0.9 else Vector3.RIGHT).normalized()
	var ya := nn.cross(xa)
	var rows := []
	for i in n + 1:
		var a := TAU * float(i % n) / n
		var q := c + (xa * cos(a) + ya * sin(a)) * R
		var d := (q - c).normalized()
		var row := []
		for j in m:
			var bb := TAU * float(j) / m
			row.append(q + d * cos(bb) * r + nn * sin(bb) * r)
		rows.append(row)
	b.group()
	b.grid(rows, func(p: Vector3) -> Vector3:
		var f := p - c
		var fp := f - nn * f.dot(nn)
		return p - (c + fp.normalized() * R), true)


# A box at c in the frame bs (its columns the axes), half sizes h; UV on each face -1..1.
static func _box(b, c: Vector3, bs: Basis, h: Vector3) -> void:
	for ax in 3:
		for s: float in [-1.0, 1.0]:
			b.group()
			var n: Vector3 = bs[ax] * s
			var u: Vector3 = bs[(ax + 1) % 3]
			var v: Vector3 = bs[(ax + 2) % 3]
			var hu: float = h[(ax + 1) % 3]
			var hv: float = h[(ax + 2) % 3]
			var o: Vector3 = c + n * h[ax]
			var i0: int = b.add(o - u * hu - v * hv, Vector2(-1, -1))
			var i1: int = b.add(o + u * hu - v * hv, Vector2(1, -1))
			var i2: int = b.add(o + u * hu + v * hv, Vector2(1, 1))
			var i3: int = b.add(o - u * hu + v * hv, Vector2(-1, 1))
			b.tri(i0, i1, i2, n)
			b.tri(i0, i2, i3, n)


static func _ellipsoid(b, c: Vector3, bs: Basis, r: Vector3, lat := 6, lon := 10) -> void:
	b.group()
	b.blob(c, lat, lon, func(d: Vector3) -> Vector3: return bs * (d * r))


# A band round the torso: rows [y, d] (d out from the fitted surface), n round.
static func _band(b, rows: Array, n := 48) -> void:
	var rings := []
	for e in rows:
		rings.append(M.torso_ring(float(e[0]), n, float(e[1]), 1.0))
	b.group()
	b.tube(rings, false)


# A ring round an arm: rows [x, d], n round.
static func _arm_ring(b, side: float, rows: Array, n := 22) -> void:
	var rings := []
	for e in rows:
		var ring := []
		for j in n:
			ring.append(M.arm_point(side, float(e[0]), TAU * j / n, float(e[1])))
		rings.append(ring)
	b.group()
	b.tube(rings, false)


# The neck's centre and radii at y (for collars and chains).
static func neck_at(y: float, d: float, th: float) -> Vector3:
	var r := H.neck_skin(y) + d
	return Vector3(sin(th) * r, y, cos(th) * r * 1.05 + M.neck_zc(y))


# ================================================================ the body: shirt (the torso), arms, hands

static func _body_mesh() -> ArrayMesh:
	if _cache.has("body"):
		return _cache["body"]
	var b := K.Bag.new()
	b.use(M.rule())
	b.paint(Color(1, 1, 1, 1), P_SHIRT)
	var base := b.v.size()
	M.torso(b, 48, 1.0)
	# (up under the band collar the shirt gathers in round his neck, so the collar stands snug on it)
	for i in range(base, b.v.size()):
		var p: Vector3 = b.v[i]
		var t := smoothstep(1.86, 1.895, p.y)
		if t <= 0.0:
			continue
		var zc := M.neck_zc(p.y)
		var hv := Vector2(p.x, (p.z - zc) / 1.05)
		var rt := hv.length()
		var nr := lerpf(rt, minf(rt, H.neck_skin(p.y) + 0.0015), t)
		hv *= nr / maxf(rt, 1e-5)
		b.v[i] = Vector3(hv.x, p.y, hv.y * 1.05 + zc)
	for side: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(1, 1, 1, 0.6), P_SHIRT)
		M.arm(b, side)
		b.group()
		b.paint(Color(1, 1, 1, 1), P_SKIN)
		M.hand(b, side)
	_cache["body"] = M.true_normals(b, b.commit())
	return _cache["body"]


# ================================================================ the gear: collar, cuffs, belt, lanyard, pouch, cable, sandbox

static func _gear_mesh() -> ArrayMesh:
	if _cache.has("gear"):
		return _cache["gear"]
	var b := K.Bag.new()
	b.use(M.rule())
	# ---- the band collar: standing round his neck, open at the throat (the top button undone)
	b.paint(Color(1, 1, 1, 0.5), P_SHIRT)
	_collar(b, 0.3, 1.873, 1.918)
	# ---- the rolled cuffs: a fat roll of the sleeve just below each elbow, both ends tucked into the arm
	for side: float in [-1.0, 1.0]:
		b.paint(Color(1, 1, 1, 0.3), P_SHIRT)
		_arm_ring(b, side, [[ROLL_X - 0.05, -0.002], [ROLL_X - 0.045, 0.005], [ROLL_X - 0.03, 0.009], [ROLL_X - 0.012, 0.011],
				[ROLL_X, 0.009], [ROLL_X + 0.006, 0.004], [ROLL_X + 0.008, -0.002]], 22)
	# ---- the belt (over the shirt's tuck), its buckle at the front
	b.paint(Color(1, 1, 1, 1), P_LEATHER)
	_band(b, [[BELT_Y0 - 0.002, -0.002], [BELT_Y0, 0.005], [BELT_Y1, 0.005], [BELT_Y1 + 0.002, -0.002]], 48)
	var bf := M.torso_front((BELT_Y0 + BELT_Y1) * 0.5, 0.0, 0.006)
	b.paint(Color(1, 1, 1, 1), P_METAL)
	_box(b, bf + Vector3(0, 0, 0.002), Basis(), Vector3(0.03, 0.024, 0.003))
	b.paint(Color(1, 1, 1, 0.5), P_METAL)
	_box(b, bf + Vector3(0.006, 0, 0.0055), Basis(), Vector3(0.012, 0.016, 0.0012))
	# ---- the lanyard: from behind his neck round both sides and down his chest to a clip, the badge under it
	_lanyard(b)
	# ---- the tool pouch on his right hip, a screwdriver and a pen standing in it
	var pa := M.front_a(1.08, -0.15)
	var pc := M.torso_out(1.07, pa, 0.03)
	var pn := M.torso_normal(1.07, pa, 1.0)
	var px := Vector3.UP.cross(pn).normalized()
	var pb := Basis(px, Vector3.UP, pn)
	b.paint(Color(1, 1, 1, 1), P_LEATHER)
	_box(b, pc, pb, Vector3(0.036, 0.05, 0.02))
	b.paint(Color(1, 1, 1, 0.5), P_LEATHER)
	_box(b, pc + pn * 0.021 + Vector3.UP * 0.034, pb * Basis(Vector3.RIGHT, -0.18), Vector3(0.037, 0.018, 0.0025))
	# its loop over the belt
	_box(b, M.torso_out((BELT_Y0 + BELT_Y1) * 0.5, pa, 0.008), pb, Vector3(0.016, 0.03, 0.0025))
	# the screwdriver: an amber handle, a silver shaft down inside
	var sd0 := pc + px * 0.012 + pn * -0.004 + Vector3.UP * 0.035
	b.paint(Color(1, 1, 1, 1), P_HANDLE)
	_lathe(b, sd0, Vector3.UP, px, [[0.0, 0.0], [0.009, 0.0], [0.0105, 0.012], [0.0105, 0.04], [0.0085, 0.052], [0.0, 0.056]], 10)
	b.paint(Color(1, 1, 1, 1), P_METAL)
	_lathe(b, sd0 - Vector3.UP * 0.03, Vector3.UP, px, [[0.0, 0.0], [0.003, 0.0], [0.003, 0.032], [0.0, 0.032]], 6)
	# the pen: sky blue with a silver clip
	var pe := pc - px * 0.016 + pn * -0.006 + Vector3.UP * 0.04
	b.paint(Color(1, 1, 1, 0.5), P_CABLE)
	_lathe(b, pe, Vector3.UP, px, [[0.0, 0.0], [0.005, 0.0], [0.005, 0.036], [0.003, 0.042], [0.0, 0.043]], 8)
	b.paint(Color(1, 1, 1, 1), P_METAL)
	_box(b, pe + pn * 0.0058 + Vector3.UP * 0.026, pb, Vector3(0.0018, 0.012, 0.0009))
	# ---- the patch cable: a carabiner on the belt behind his left hip, three loops of blue cable hanging from it
	var ca := -0.62
	var cc := M.torso_out(1.08, ca, 0.0)
	var cn := M.torso_normal(1.08, ca, 1.0)
	var cx := Vector3.UP.cross(cn).normalized()
	b.paint(Color(1, 1, 1, 1), P_METAL)
	var top := cc + cn * 0.012 + Vector3.UP * 0.05
	b.group()
	b.round_tube(K.spline([top + cx * 0.006, top + Vector3.UP * 0.012, top - cx * 0.008 + Vector3.UP * 0.004, top - cx * 0.008 - Vector3.UP * 0.032,
			top - Vector3.UP * 0.04, top + cx * 0.008 - Vector3.UP * 0.03, top + cx * 0.006], 18), cn, 6, func(_t: float) -> float: return 0.0022)
	b.paint(Color(1, 1, 1, 1), P_CABLE)
	for k in 3:
		var lc := top - Vector3.UP * (0.075 + 0.004 * k) + cn * (0.012 + 0.006 * k) + cx * (0.006 * (k - 1))
		_torus(b, lc, cn.rotated(Vector3.UP, 0.12 * (k - 1)), 0.042 - 0.003 * k, 0.0042, 22, 6)
	# ---- the sandbox: a glass cube clipped at his left hip (the glass is _glass_mesh), sand and a duck inside
	var sb := _sandbox_frame()
	var c0: Vector3 = sb[0]
	var bs: Basis = sb[1]
	var hs := SANDBOX_H
	b.paint(Color(1, 1, 1, 1), P_METAL)
	# its clip up to the belt and the frame's twelve edges
	_box(b, c0 + bs.y * (hs + 0.022) - bs.z * 0.004, bs, Vector3(0.008, 0.024, 0.0025))
	for ax in 3:
		for s1: float in [-1.0, 1.0]:
			for s2: float in [-1.0, 1.0]:
				var hv := Vector3(hs, hs, hs)
				var o := Vector3.ZERO
				o[(ax + 1) % 3] = s1 * hs
				o[(ax + 2) % 3] = s2 * hs
				var hh := Vector3(0.0026, 0.0026, 0.0026)
				hh[ax] = hs + 0.0026
				_box(b, c0 + bs * o, bs, hh)
	# the sand: a dune, higher at the back, rippled
	b.paint(Color(1, 1, 1, 1), P_SAND)
	var n := 8
	var rows := []
	for i in n + 1:
		var row := []
		for j in n + 1:
			var u := lerpf(-hs + 0.002, hs - 0.002, float(i) / n)
			var w := lerpf(-hs + 0.002, hs - 0.002, float(j) / n)
			var hgt := -hs * 0.35 + 0.012 * smoothstep(hs, -hs, w) + 0.003 * sin(u * 160.0 + w * 60.0)
			row.append(c0 + bs * Vector3(u, hgt, w))
		rows.append(row)
	b.group()
	b.grid(rows, func(_p: Vector3) -> Vector3: return bs.y)
	# (the sand's sides down to the floor of the cube)
	for e: Array in [[0, 0], [n, 0], [0, 1], [n, 1]]:
		var strip := []
		for k in n + 1:
			var p: Vector3 = rows[e[0]][k] if e[1] == 0 else rows[k][e[0]]
			strip.append(p)
		var low := []
		for p: Vector3 in strip:
			var q := bs.inverse() * (p - c0)
			low.append(c0 + bs * Vector3(q.x, -hs + 0.002, q.z))
		var o_dir: Vector3 = (bs.x if e[1] == 0 else bs.z) * (1.0 if e[0] == n else -1.0)
		b.group()
		b.grid([strip, low], func(_p: Vector3) -> Vector3: return o_dir)
	# the duck, sitting on the dune, looking out
	var dk := c0 + bs * Vector3(0.004, -hs * 0.35 + 0.012 * 0.5 + 0.012, 0.004)
	b.paint(Color(0, 0, 0, 1), P_DUCK)
	_ellipsoid(b, dk, bs, Vector3(0.011, 0.008, 0.0135), 6, 10)
	_ellipsoid(b, dk + bs * Vector3(0.0, 0.011, 0.007), bs, Vector3(0.0072, 0.0072, 0.0072), 6, 10)
	b.paint(Color(1, 0, 0, 1), P_DUCK)
	_ellipsoid(b, dk + bs * Vector3(0.0, 0.0095, 0.0145), bs, Vector3(0.004, 0.0018, 0.0042), 4, 8)
	_cache["gear"] = b.commit()
	return _cache["gear"]


const SANDBOX_H := 0.034      # the cube's half size


# Where the sandbox hangs: [its middle, its frame].
static func _sandbox_frame() -> Array:
	var a := M.front_a(1.02, 0.17)
	var n := M.torso_normal(1.02, a, 1.0)
	n.y = 0.0
	n = n.normalized()
	var c := M.torso_out(1.02, a, 0.0) + n * (SANDBOX_H + 0.012) + Vector3.DOWN * 0.012
	var x := Vector3.UP.cross(n).normalized()
	return [c, Basis(x, Vector3.UP, n)]


# A band collar round his neck from y0 to y1, open by `gap` radians either side of his throat.
static func _collar(b, gap: float, y0: float, y1: float) -> void:
	var n := 40
	var rows := []
	for e: Array in [[y0 - 0.004, -0.002], [y0, 0.0035], [y1 - 0.004, 0.0045], [y1, 0.0035], [y1 + 0.0015, 0.0012]]:
		var row := []
		for j in n + 1:
			var th := lerpf(gap, TAU - gap, float(j) / n)
			# (the front edges round off toward the top)
			var y: float = e[0]
			var edge := 1.0 - smoothstep(0.0, 0.25, minf(th - gap, TAU - gap - th))
			y -= edge * 0.012 * smoothstep(y0, y1, y)
			row.append(neck_at(y, float(e[1]), th))
		rows.append(row)
	b.group()
	b.grid(rows, func(p: Vector3) -> Vector3:
		return Vector3(p.x, 0.0, (p.z - M.neck_zc(p.y)) / 1.05))


# The lanyard and badge.
const BADGE_Y := 1.565
static func _lanyard(b) -> void:
	b.paint(Color(1, 1, 1, 1), P_LANYARD)
	var pts := []
	# up his left front, round behind his neck, down his right front
	for k in 2:
		var s := 1.0 if k == 0 else -1.0
		var seq := [M.torso_front(1.635, 0.006 * s, 0.006), M.torso_front(1.7, 0.026 * s, 0.006), M.torso_front(1.78, 0.05 * s, 0.006),
				M.torso_front(1.845, 0.066 * s, 0.0055), neck_at(1.89, 0.012, 0.85 * s), neck_at(1.895, 0.011, 1.6 * s),
				neck_at(1.893, 0.011, 2.4 * s)]
		if k == 0:
			pts.append_array(seq)
		else:
			seq.reverse()
			pts.append_array(seq)
	pts.insert(7, neck_at(1.892, 0.011, PI))
	var path := K.spline(pts, 70)
	var cnt := path.size()
	var u2 := 0.0
	b.group()
	var fr: Array = K.frames(path, Vector3.FORWARD)
	var rings := []
	var along := []
	for i in cnt:
		if i > 0:
			u2 += ((path[i] as Vector3) - (path[i - 1] as Vector3)).length()
		var p: Vector3 = path[i]
		# the ribbon lies flat on him: across = along x the path's side that is least toward his body
		var out := Vector3(p.x, 0.0, p.z - M.neck_zc(clampf(p.y, 1.84, 2.0))).normalized() if p.y > 1.86 else M.torso_normal(clampf(p.y, 1.0, 1.85), M.front_a(clampf(p.y, 1.0, 1.85), p.x), 1.0)
		var t: Vector3 = (fr[i][2] as Vector3) if fr[i].size() > 2 else ((path[mini(i + 1, cnt - 1)] as Vector3) - (path[maxi(i - 1, 0)] as Vector3)).normalized()
		var across := t.cross(out).normalized()
		rings.append([p + across * 0.0065, p + across * 0.0065 + out * 0.0016, p - across * 0.0065 + out * 0.0016, p - across * 0.0065])
		along.append(u2)
	var base: int = b.v.size()
	for i in cnt:
		for j in 4:
			b.add(rings[i][j], Vector2(float(j) / 3.0, along[i]))
	for i in cnt - 1:
		for j in 4:
			var j2 := (j + 1) % 4
			var o: Vector3 = ((rings[i][j] as Vector3) + (rings[i][j2] as Vector3)) * 0.5 - (path[i] as Vector3)
			b.tri(base + i * 4 + j, base + i * 4 + j2, base + (i + 1) * 4 + j2, o)
			b.tri(base + i * 4 + j, base + (i + 1) * 4 + j2, base + (i + 1) * 4 + j, o)
	# the clip
	var cl := M.torso_front(1.625, 0.0, 0.009)
	var cn := M.torso_normal(1.625, M.front_a(1.625, 0.0), 1.0)
	var cb := Basis(Vector3.RIGHT, cn.cross(Vector3.RIGHT).normalized() * -1.0, cn)
	if cb.y.y < 0.0:
		cb.y = -cb.y
	b.paint(Color(1, 1, 1, 1), P_METAL)
	_box(b, cl, cb, Vector3(0.006, 0.012, 0.0022))
	# the badge: a card in a clear sleeve hanging from it
	var bc := M.torso_front(BADGE_Y, 0.0, 0.0085)
	var bn := M.torso_normal(BADGE_Y, M.front_a(BADGE_Y, 0.0), 1.0)
	var bup := (Vector3.UP - bn * Vector3.UP.dot(bn)).normalized()
	var bx := bup.cross(bn).normalized()
	var bb := Basis(-bx, bup, bn)
	b.paint(Color(1, 1, 1, 1), P_BADGE)
	b.group()
	var w := 0.03
	var hh := 0.043
	var th := 0.0016
	# its face (UV 0..1), back and edges
	for s: float in [1.0, -1.0]:
		var o := bc + bn * th * s
		var i0: int = b.add(o + bb * Vector3(-w, -hh, 0), Vector2(0 if s > 0 else 1, 1))
		var i1: int = b.add(o + bb * Vector3(w, -hh, 0), Vector2(1 if s > 0 else 0, 1))
		var i2: int = b.add(o + bb * Vector3(w, hh, 0), Vector2(1 if s > 0 else 0, 0))
		var i3: int = b.add(o + bb * Vector3(-w, hh, 0), Vector2(0 if s > 0 else 1, 0))
		b.tri(i0, i1, i2, bn * s)
		b.tri(i0, i2, i3, bn * s)
		b.group()
	b.paint(Color(1, 1, 1, 0.5), P_BADGE)
	for e: Array in [[Vector3(-w, -hh, 0), Vector3(w, -hh, 0), -bup], [Vector3(w, -hh, 0), Vector3(w, hh, 0), -bx],
			[Vector3(w, hh, 0), Vector3(-w, hh, 0), bup], [Vector3(-w, hh, 0), Vector3(-w, -hh, 0), bx]]:
		var a0 := bc + bb * (e[0] as Vector3)
		var a1 := bc + bb * (e[1] as Vector3)
		b.group()
		b.grid([[a0 + bn * th, a1 + bn * th], [a0 - bn * th, a1 - bn * th]], func(_p: Vector3) -> Vector3: return e[2])


# ================================================================ the glass of the sandbox

static func _glass_mesh() -> ArrayMesh:
	if _cache.has("glass"):
		return _cache["glass"]
	var b := K.Bag.new()
	b.use(M.rule())
	var sb := _sandbox_frame()
	b.paint(Color(1, 1, 1, 1), 0.0)
	_box(b, sb[0], sb[1], Vector3.ONE * (SANDBOX_H - 0.0004))
	_cache["glass"] = b.commit()
	return _cache["glass"]


static func _glass_material() -> ShaderMaterial:
	return K.material("sysop_glass", GLASS_SHADER)


const GLASS_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, normalize(-VERTEX)), 0.0, 1.0), 3.0);
	// (a little frosted toward the edges: UV is -1..1 on each face)
	float e = smoothstep(0.75, 1.0, max(abs(UV.x), abs(UV.y)));
	ALBEDO = vec3(0.82, 0.92, 1.0);
	ALPHA = 0.1 + 0.3 * f + 0.12 * e;
	ROUGHNESS = 0.06;
	SPECULAR = 0.7;
	METALLIC = 0.0;
}
"""


# ================================================================ the legs: cargo trousers and sneakers

const STRAIGHT := [[1.2, 0.0], [1.06, 0.0], [0.95, 0.12], [0.78, 0.122], [0.58, 0.118], [0.36, 0.113], [0.12, 0.11]]


static func _smaxf(a: float, b: float, k: float) -> float:
	return 0.5 * (a + b + sqrt((a - b) * (a - b) + k * k))


# A point of a trouser leg at y, `a` round from the front toward his outside: never closer than `table`(y) to the
# leg's line, and always `off` off the leg.
static func _trouser_pt(side: float, y: float, a: float, extra := 0.0, table := STRAIGHT, off := 0.009) -> Vector3:
	var c := M.leg_center(side, y)
	var p := M.leg_point(side, y, a, 0.0)
	var dv := p - c
	dv.y = 0.0
	var dist := dv.length()
	var dir := dv / maxf(dist, 1e-5)
	var r := _smaxf(dist + off, K.curve(table, y), 0.008) + extra
	return c + dir * r


static func _trouser_ring(side: float, y: float, n: int, extra := 0.0, table := STRAIGHT, off := 0.009) -> Array:
	var ring := []
	for j in n:
		ring.append(_trouser_pt(side, y, TAU * j / n, extra, table, off))
	return ring


static func _legs_mesh() -> ArrayMesh:
	if _cache.has("legs"):
		return _cache["legs"]
	var b := K.Bag.new()
	b.use(M.rule())
	for side: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(1, 1, 1, 1), P_TROUSER)
		var rings := []
		for y: float in M.leg_ys(M.LEG_TOP, 0.13):
			rings.append(_trouser_ring(side, y, 24))
		# the hem: breaking over the sneaker in front, lower behind; turned in
		for e: Array in [[0.0, 0.0], [0.0, -0.004]]:
			var ring := []
			for j in 24:
				var a := TAU * j / 24.0
				ring.append(_trouser_pt(side, 0.092 + 0.02 * (0.5 + 0.5 * cos(a)), a, float(e[1])))
			rings.append(ring)
		var ring_in := []
		for j in 24:
			var a := TAU * j / 24.0
			ring_in.append(_trouser_pt(side, 0.092 + 0.02 * (0.5 + 0.5 * cos(a)) + 0.012, a, -0.005))
		rings.append(ring_in)
		b.tube(rings, false)
		# a cargo pocket on the outside of each thigh, and its flap
		b.paint(Color(1, 1, 1, 0.5), P_TROUSER)
		_patch(b, side, 0.63, 0.8, 1.05, 0.48, 0.0062, 0.0024)
		_patch(b, side, 0.785, 0.835, 1.07, 0.52, 0.0098, 0.0072)
		_sneaker(b, side, false)
	_cache["legs"] = b.commit()
	return _cache["legs"]


# A patch on the outside of a trouser leg from y0 to y1, centred `a_mid` round, `a_half` either side: puffed `d` in the
# middle, `d0` at its edge (UV: -1..1 across, 0..1 up).
static func _patch(b, side: float, y0: float, y1: float, a_mid: float, a_half: float, d: float, d0: float) -> void:
	var rows := []
	var uvs := []
	var n := 7
	var m := 6
	for i in m + 1:
		var row := []
		var uv_row := []
		var y := lerpf(y0, y1, float(i) / m)
		for j in n + 1:
			var u := lerpf(-1.0, 1.0, float(j) / n)
			var edge := maxf(absf(u), absf(2.0 * float(i) / m - 1.0))
			var dd := lerpf(d, d0, pow(edge, 4.0))
			row.append(_trouser_pt(side, y, a_mid + u * a_half, dd))
			uv_row.append(Vector2(u, float(i) / m))
		rows.append(row)
		uvs.append(uv_row)
	b.group()
	b.grid(rows, func(p: Vector3) -> Vector3:
		var c := M.leg_center(side, p.y)
		return Vector3(p.x - c.x, 0.0, p.z - c.z), false, uvs)
	# its edges down to the trouser leg (a little wall all round)
	var loop := []
	for j in n + 1:
		loop.append(rows[0][j])
	for i in range(1, m + 1):
		loop.append(rows[i][n])
	for j in range(n - 1, -1, -1):
		loop.append(rows[m][j])
	for i in range(m - 1, 0, -1):
		loop.append(rows[i][0])
	var low := []
	for p: Vector3 in loop:
		var c := M.leg_center(side, p.y)
		var dv := Vector3(p.x - c.x, 0.0, p.z - c.z)
		low.append(p - dv.normalized() * (d0 + 0.0015))
	loop.append(loop[0])
	low.append(low[0])
	b.group()
	b.grid([loop, low], func(p: Vector3) -> Vector3:
		var c := M.leg_center(side, p.y)
		return Vector3(p.x - c.x, 0.0, p.z - c.z))


# A sneaker along the foot (heel at SN_Z0, toe at SN_Z1): rings round it (a rounded box, ends closed round), a thick
# cupsole under it. `high`: a high-top (its collar up round the ankle). UV.x round (0..1), UV.y along (0 heel, 1 toe).
const SN_Z0 := -0.13
const SN_Z1 := 0.228
const SN_W := [[0.0, 0.037], [0.2, 0.041], [0.45, 0.048], [0.62, 0.052], [0.78, 0.05], [0.9, 0.043], [1.0, 0.03]]
const SN_W_HIGH := [[0.0, 0.043], [0.2, 0.046], [0.45, 0.049], [0.62, 0.052], [0.78, 0.05], [0.9, 0.043], [1.0, 0.03]]
const SN_TOP := [[0.0, 0.1], [0.12, 0.114], [0.3, 0.11], [0.45, 0.097], [0.6, 0.079], [0.75, 0.066], [0.9, 0.057], [1.0, 0.047]]
const SN_TOP_HIGH := [[0.0, 0.172], [0.12, 0.178], [0.3, 0.168], [0.42, 0.142], [0.55, 0.094], [0.7, 0.07], [0.9, 0.058], [1.0, 0.048]]
const SN_SOLE := [[0.0, 0.036], [0.3, 0.032], [0.6, 0.03], [0.85, 0.03], [1.0, 0.032]]


static func _sneaker(b, side: float, high: bool) -> void:
	var x0 := M.HIP_X * side
	var nr := 26
	var ns := 18
	var rings := []
	var srings := []
	var wt: Array = SN_W_HIGH if high else SN_W
	var tt: Array = SN_TOP_HIGH if high else SN_TOP
	for i in nr + 1:
		var t := float(i) / nr
		t = 0.5 - 0.5 * cos(t * PI)
		var z := lerpf(SN_Z0, SN_Z1, t)
		var re := pow(maxf(1.0 - pow(absf(2.0 * t - 1.0), 6.0), 0.0), 0.5)
		var w := K.curve(wt, t) * re + 0.0004
		var top := K.curve(tt, t)
		var bot := K.curve(SN_SOLE, t) - 0.004
		var mid := (top + bot) * 0.5
		var hh := (top - bot) * 0.5 * lerpf(0.45, 1.0, re) + 0.0004
		var ring := []
		for j in ns:
			var a := TAU * j / ns
			var cx := cos(a)
			var sy := sin(a)
			var px := signf(cx) * pow(absf(cx), 0.7) * w
			var py := signf(sy) * pow(absf(sy), 0.7 if sy > 0.0 else 0.4) * hh
			ring.append(Vector3(x0 + px, mid + py, z))
		rings.append(ring)
		# the cupsole: a rounded slab, proud of the upper all round, the toe's bumper turned up
		var sw := K.curve(wt, t) * re + 0.0045 * lerpf(0.4, 1.0, re)
		var s1 := K.curve(SN_SOLE, t) + 0.004 * smoothstep(0.85, 1.0, t)
		var sring := []
		for j in 12:
			var corner: Vector2 = [Vector2(1, -1), Vector2(1.04, -0.5), Vector2(1.05, 0.1), Vector2(1.03, 0.7), Vector2(0.94, 1),
					Vector2(0.4, 1.02), Vector2(-0.4, 1.02), Vector2(-0.94, 1), Vector2(-1.03, 0.7), Vector2(-1.05, 0.1),
					Vector2(-1.04, -0.5), Vector2(-1, -1)][j]
			sring.append(Vector3(x0 + corner.x * sw, lerpf(0.0, s1, corner.y * 0.5 + 0.5), z))
		srings.append(sring)
	b.group()
	b.paint(Color(1, 1, 1, 1), P_SHOE)
	b.tube(rings, true)
	b.group()
	b.paint(Color(1, 1, 1, 0.5), P_SHOE)
	b.tube(srings, true)


# ================================================================ his wings: the feather kit, white with circuit traces

static func wings(_skin := "") -> Node3D:
	var n := Node3D.new()
	n.name = "Wings"
	var pal := {}
	for k in ["wing_white", "wing_ivory", "wing_shade", "trace", "tip", "metal"]:
		pal[k + "_col"] = Color(PALETTE[k]).linear_to_srgb()
	var mat := K.material("sysop_wing", WING_SHADER, pal)
	for side: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.name = "L" if side < 0 else "R"
		wing.position = Vector3(BP.WING_ROOT.x * side, BP.WING_ROOT.y, BP.WING_ROOT.z)
		n.add_child(wing)
		var meshes: Array = BP._wing_meshes(side)
		var joints := [Vector3.ZERO, BP._wj(BP.G_ELBOW, side), BP._wj(BP.G_WRIST, side)]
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


# (boop.gd's feather meshes: UV.x across the vane -1..1, UV.y along it 0 root .. 1 tip, UV2 (seed, length), CUSTOM0.w the
# kind: 0 primaries, 1 secondaries, 2 coverts, 3 the leading edge; COLOR.b how deep in the wing.)
const WING_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec3 wing_white_col; uniform vec3 wing_ivory_col; uniform vec3 wing_shade_col; uniform vec3 trace_col;
uniform vec3 tip_col; uniform vec3 metal_col;
varying float kind;
varying vec2 sl;
varying vec4 vc;

void vertex() {
	kind = CUSTOM0.w;
	sl = UV2;
	vc = COLOR;
}

uint hu(uint x) { x ^= x >> 16u; x *= 2246822519u; x ^= x >> 13u; x *= 3266489917u; x ^= x >> 16u; return x; }
float h1(float n) { return float(hu(uint(int(floor(n * 97.0 + 0.5)) + 4096)) & 65535u) / 65535.0; }
float line(float d, float w) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(w - fw, w + fw, abs(d)); }

void fragment() {
	float v = UV.x;
	float u = UV.y;
	float seed = sl.x;
	float len = sl.y;
	float deep = vc.b;
	vec3 col;
	float trace = 0.0;
	float silver = 0.0;
	if (kind > 2.5) {
		col = mix(wing_white_col, wing_ivory_col, 0.15);
		vec2 sp = vec2(UV.y * 150.0, UV.x * 14.0);
		sp.x += 0.5 * floor(sp.y);
		float sc = length(vec2(fract(sp.x) - 0.5, (fract(sp.y) - 0.15) * 0.6));
		col *= mix(0.95 + 0.06 * smoothstep(0.15, 0.5, sc), 0.98, smoothstep(0.25, 0.9, fwidth(sp.x)));
	} else {
		float av = abs(v);
		col = mix(wing_white_col, wing_ivory_col, (1.0 - smoothstep(0.0, 0.5, u)) * 0.5);
		if (!FRONT_FACING) { col = mix(col, wing_shade_col, 0.2 + 0.25 * deep); }
		float ph = (u * len - av * 0.025) * 650.0;
		float barbs = 0.5 + 0.5 * sin(ph + seed * 40.0);
		barbs = mix(barbs, 0.5, smoothstep(0.2, 0.7, fwidth(ph) / 6.2832));
		col *= 0.97 + 0.04 * barbs;
		// the quill: a fine silver line
		float rw = mix(0.03, 0.008, u);
		float rl = (1.0 - smoothstep(rw, rw + 2.0 * fwidth(v), av)) * (1.0 - smoothstep(0.8, 0.97, u));
		silver = max(silver, rl * 0.6);
		// circuit traces: two lines either side of the quill, running out along the vane, stepping out at 45 degrees
		// once or twice and ending in a little pad (the big feathers only; faded where they would shimmer)
		if (kind < 1.5) {
			float k1 = h1(seed * 7.0);
			for (int t = 0; t < 2; t++) {
				float side = t == 0 ? 1.0 : -1.0;
				float off = 0.32 + 0.2 * h1(seed * 13.0 + float(t));
				float step_u = 0.35 + 0.3 * k1;
				// the line's distance from the quill: off, then a 45-degree jog out to off + 0.22 after step_u
				float jog = clamp((u - step_u) * len * 9.0, 0.0, 0.22);
				float want = off + jog;
				float dv = v * side - want;
				float on = line(dv, 0.035) * smoothstep(0.12, 0.2, u) * (1.0 - smoothstep(0.84, 0.86, u));
				// the pad at its end
				vec2 pd = vec2((v * side - want) * 1.0, (u - 0.85) * len * 6.0);
				float pad = 1.0 - smoothstep(0.06, 0.06 + 2.0 * fwidth(pd.x), length(pd));
				trace = max(trace, max(on, pad));
			}
			trace *= 1.0 - smoothstep(0.25, 0.6, fwidth(v) * 12.0);
			// silver tips
			silver = max(silver, smoothstep(0.88, 0.97, u) * (kind < 0.5 ? 0.7 : 0.5));
		}
		col *= 1.0 - 0.12 * (1.0 - smoothstep(0.0, 0.45, u)) * (kind > 1.5 ? 0.7 : 1.0);
		col *= 1.0 - 0.06 * smoothstep(0.7, 1.0, av);
		col *= 0.975 + 0.04 * h1(seed * 29.0);
	}
	col = mix(col, mix(tip_col, metal_col, 0.5), silver);
	col = mix(col, trace_col * 0.85, trace * 0.75);
	// a soft pulse travelling out along the traces: one every 5 s, gentle
	float pulse = exp(-pow((fract(TIME * 0.2 - seed * 0.13) - u) * 6.0, 2.0));
	ALBEDO = pow(col, vec3(2.2));
	ROUGHNESS = mix(0.82, 0.35, silver);
	METALLIC = silver * 0.55;
	SPECULAR = 0.3;
	EMISSION = pow(trace_col, vec3(2.2)) * trace * (0.12 + 0.35 * pulse);
	BACKLIGHT = vec3(0.29, 0.3, 0.32) * (1.0 - silver);
}
"""


# ================================================================ the material

static func material(skin: String, two_sided: bool) -> ShaderMaterial:
	# (a Color sent to a vec3 uniform arrives linearised: send it as seen, the shader turns it linear once)
	var params := {"skin_col": Color(skin).linear_to_srgb()}
	for k in PALETTE:
		if k != "skin":
			params[k + "_col"] = Color(PALETTE[k]).linear_to_srgb()
	return K.material("sysop_body" + ("2" if two_sided else ""),
			("shader_type spatial;\nrender_mode diffuse_burley%s;\n" % (", cull_disabled" if two_sided else "")) + SHADER, params)


const SHADER := """
uniform vec3 skin_col;
uniform vec3 shirt_col; uniform vec3 shirt_shade_col; uniform vec3 lining_col;
uniform vec3 vest_col; uniform vec3 vest_dark_col; uniform vec3 gold_col;
uniform vec3 trouser_col; uniform vec3 trouser_dark_col;
uniform vec3 leather_col; uniform vec3 leather_dark_col; uniform vec3 metal_col;
uniform vec3 lanyard_col; uniform vec3 badge_col; uniform vec3 cable_col; uniform vec3 handle_col;
uniform vec3 sneaker_col; uniform vec3 sole_col; uniform vec3 tab_col;
uniform vec3 sand_col; uniform vec3 duck_col; uniform vec3 beak_col;
varying vec3 rp;
varying float part;
varying vec4 vc;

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
float aa(float d) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(-fw, fw, d); }
float lin(float d, float w) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(w - fw, w + fw, abs(d)); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * h); }
// fine stripes faded to their average before they shimmer
float stripes(float x, float duty) {
	float fw = fwidth(x);
	return mix(1.0 - step(duty, fract(x)), 1.0 - duty, smoothstep(0.2, 0.6, fw));
}

// ---- the sweater vest over the shirt (the torso): > 0 inside it; and how near its banded edges
float vest_in(vec3 p, out float band) {
	float ax = abs(p.x);
	bool front = p.z > -0.02;
	float top = front ? 1.54 + ax * 2.4 : 1.845;
	float d_top = top - p.y;
	float d_hem = p.y - 1.13;
	vec2 ah = vec2((ax - 0.252) / 0.112, (p.y - 1.835) / 0.215);
	float d_arm = (length(ah) - 1.0) * 0.1;
	float d = min(min(d_top, d_hem), d_arm);
	band = min(min(d_top, d_arm), d_hem + 0.0);
	return d;
}

void fragment() {
	vec3 c = skin_col;
	float rough = 0.55;
	float spec = 0.35;
	float metal = 0.0;
	vec3 emit = vec3(0.0);
	float ax = abs(rp.x);
	if (part < 0.5) {
		c = skin_col * (0.985 + 0.03 * n3(rp * 140.0));
		// knuckles and nails a touch pinker
		c = mix(c, c * vec3(1.02, 0.93, 0.9), 0.4 * smoothstep(1.07, 1.1, ax));
	} else if (part < 1.5) {
		// ---- the shirt: crisp white, a faint blue hairline check
		float chk = stripes(rp.y * 260.0, 0.08) * 0.5 + stripes((rp.x + rp.z) * 260.0, 0.08) * 0.5;
		c = mix(shirt_col, shirt_shade_col, 0.06 + 0.08 * chk);
		rough = 0.78;
		spec = 0.3;
		if (vc.a > 0.9) {
			// the torso: skin in the open throat, the placket and buttons, the vest over it, trousers under the belt
			float th = rp.y - 1.835;
			if (rp.z > 0.0 && th > 0.0 && ax < th * 0.75 + 0.002) {
				c = skin_col;
				rough = 0.55;
			}
			float pl = lin(rp.x + 0.004, 0.0009) + lin(rp.x - 0.011, 0.0007);
			c *= 1.0 - 0.18 * pl * step(0.0, rp.z) * step(rp.y, 1.84);
			float by = fract((rp.y - 1.6) / 0.085);
			float btn = 1.0 - smoothstep(0.0045, 0.0055, length(vec2(rp.x - 0.004, (by - 0.5) * 0.085)));
			c = mix(c, shirt_shade_col * 0.92, btn * step(0.0, rp.z) * step(rp.y, 1.84));
			float band;
			float vi = vest_in(rp, band);
			if (vi > 0.0) {
				// knit: fine vertical ribs, the bands (neck, armholes, hem) in a denser darker rib with a gold stripe
				float ang = atan(rp.x, rp.z);
				float rib = 0.5 + 0.5 * sin(ang * 140.0);
				rib = mix(rib, 0.5, smoothstep(0.3, 1.0, fwidth(ang * 140.0) / 3.0));
				c = vest_col * (0.9 + 0.12 * rib) * (0.96 + 0.06 * n3(rp * 300.0));
				float edge = 1.0 - smoothstep(0.0, 0.016, band);
				float rb = 0.5 + 0.5 * sin(ang * 260.0);
				rb = mix(rb, 0.5, smoothstep(0.3, 1.0, fwidth(ang * 260.0) / 3.0));
				c = mix(c, vest_dark_col * (0.92 + 0.12 * rb), edge);
				c = mix(c, gold_col, lin(band - 0.008, 0.0016) * 0.9);
				// (its edge a soft shadow on the shirt)
				rough = 0.92;
				spec = 0.2;
			} else if (vi > -0.004) {
				c *= 0.86 + 0.14 * smoothstep(-0.004, 0.0, -vi);
			}
			if (rp.y < 1.104) {
				c = trouser_col * (0.94 + 0.08 * n3(rp * 220.0));
				c *= 1.0 - 0.25 * lin(rp.x, 0.0012) * step(0.0, rp.z);
				rough = 0.86;
			}
		} else if (vc.a > 0.55 && vc.a < 0.75) {
			// an arm: the sleeve to the roll, the forearm bare beyond; soft creases toward the roll
			if (ax > 0.655) {
				c = skin_col * (0.985 + 0.03 * n3(rp * 140.0));
				rough = 0.55;
				spec = 0.35;
			} else {
				float cr = n3(vec3(ax * 60.0, rp.y * 90.0, rp.z * 90.0));
				c *= 1.0 - 0.1 * smoothstep(0.5, 0.65, ax) * smoothstep(0.45, 0.75, cr);
			}
		} else if (vc.a < 0.4) {
			// a rolled cuff: the sleeve's pale blue lining shows in a band round its middle
			float m = abs(ax - (0.655 - 0.022));
			c = mix(c, lining_col, 1.0 - smoothstep(0.008, 0.011, m));
			c *= 0.93 + 0.07 * n3(rp * 400.0);
		}
	} else if (part < 2.5) {
		// ---- cargo trousers: stone twill, a darker side seam and knee
		float tw = 0.5 + 0.5 * sin((rp.y * 0.7 + rp.x + rp.z) * 1400.0);
		tw = mix(tw, 0.5, smoothstep(0.3, 0.9, fwidth((rp.y * 0.7 + rp.x + rp.z) * 1400.0) / 3.0));
		c = trouser_col * (0.93 + 0.06 * tw) * (0.95 + 0.08 * n3(rp * 60.0));
		rough = 0.88;
		spec = 0.22;
		if (vc.a < 0.75) {
			// pocket and flap: a stitched edge
			vec2 q = UV;
			float st = max(abs(q.x), abs(2.0 * q.y - 1.0));
			c *= 0.97;
			float stitch = lin(st - 0.86, 0.02) * step(0.5, fract(q.x * 6.0 + q.y * 6.0));
			c = mix(c, trouser_dark_col, stitch * 0.6);
		}
	} else if (part < 3.5) {
		// ---- sneakers: white leather, a sky-blue heel tab, gold eyelets up the throat; the cupsole off-white
		if (vc.a > 0.75) {
			c = sneaker_col * (0.95 + 0.06 * n3(rp * 300.0));
			float zl = rp.z;
			float xc = rp.x - sign(rp.x) * 0.145303;
			// the heel tab
			if (zl < -0.105 && rp.y > 0.06) { c = tab_col; }
			// a sky-blue side stripe sweeping from the heel up toward the laces
			float sweep = abs(rp.y - (0.06 + 0.25 * (zl + 0.08))) ;
			if (abs(xc) > 0.03 && zl > -0.06 && zl < 0.1) { c = mix(c, tab_col, lin(sweep, 0.006)); }
			// laces and eyelets
			if (rp.y > 0.075 && abs(xc) < 0.03 && zl > -0.02 && zl < 0.13) {
				float lz = fract((zl + 0.02) / 0.022);
				c = mix(c, shirt_col * 0.97, lin(lz - 0.5, 0.12));
				float ey = 1.0 - smoothstep(0.0025, 0.0035, length(vec2(abs(xc) - 0.018, (lz - 0.5) * 0.022)));
				c = mix(c, gold_col, ey);
				metal = max(metal, ey * 0.6);
			}
			rough = 0.5;
		} else {
			c = sole_col * (0.95 + 0.05 * n3(rp * 500.0));
			c *= 1.0 - 0.35 * smoothstep(0.008, 0.0, rp.y);
			rough = 0.75;
		}
	} else if (part < 4.5) {
		c = (vc.a > 0.75 ? leather_col : leather_col * 0.9) * (0.88 + 0.16 * n3(rp * 260.0));
		rough = 0.6;
		spec = 0.35;
	} else if (part < 5.5) {
		c = metal_col * (0.92 + 0.1 * n3(vec3(rp.x * 900.0, rp.y * 40.0, rp.z * 40.0)));
		rough = 0.32;
		metal = 0.85;
	} else if (part < 6.5) {
		// ---- the lanyard: sky blue, little white halos printed along it
		c = lanyard_col;
		float s = fract(UV.y / 0.03);
		vec2 q = vec2((UV.x - 0.5) * 0.013, (s - 0.5) * 0.03);
		float ring = lin(length(q * vec2(1.0, 1.8)) - 0.0035, 0.0007);
		c = mix(c, vec3(1.0), ring * 0.85);
		rough = 0.7;
	} else if (part < 7.5) {
		// ---- the badge: a white card, a sky band across the top with a halo-and-wings mark, a photo silhouette,
		// a barcode, a green light
		if (vc.a < 0.75 || !FRONT_FACING) {
			c = badge_col * 0.9;
		} else {
			vec2 q = UV;
			c = badge_col;
			if (q.y < 0.24) {
				c = lanyard_col;
				vec2 m = vec2((q.x - 0.5) * 6.0, (q.y - 0.12) * 8.6);
				float halo = lin(length(m * vec2(1.0, 2.6) - vec2(0.0, -0.9) * vec2(1.0, 2.6)) - 0.28, 0.06);
				float wl = 1.0 - smoothstep(0.0, 0.05, seg(vec2(abs(m.x), m.y), vec2(0.12, 0.15), vec2(0.75, -0.25)) - 0.08);
				c = mix(c, vec3(1.0), max(halo, wl));
			}
			// the photo: a soft grey square, a plain head-and-shoulders shape in it
			vec2 ph = (q - vec2(0.5, 0.47)) / vec2(0.5, 0.3);
			if (abs(ph.x) < 0.62 && abs(ph.y) < 0.62) {
				c = vec3(0.82, 0.86, 0.9);
				float head = length(vec2(ph.x, ph.y + 0.12) * vec2(1.0, 0.85)) - 0.26;
				float body = (length(vec2(ph.x / 0.55, (ph.y - 0.66) / 0.4)) - 1.0) * 0.3;
				c = mix(c, vec3(0.55, 0.62, 0.7), aa(min(head, body)));
			}
			// the barcode
			if (q.y > 0.8 && q.y < 0.93 && q.x > 0.14 && q.x < 0.86) {
				float bar = step(0.5, hi(ivec3(int(floor(q.x * 46.0)), 3, 7)));
				c = mix(c, vec3(0.1), bar);
			}
			// the green light
			float gl = 1.0 - smoothstep(0.035, 0.045, length((q - vec2(0.85, 0.72)) * vec2(1.0, 1.43)));
			c = mix(c, vec3(0.2, 0.85, 0.35), gl);
			emit += vec3(0.05, 0.45, 0.12) * gl * 0.6;
		}
		rough = 0.25;
		spec = 0.6;
	} else if (part < 8.5) {
		c = cable_col * (0.95 + 0.06 * n3(rp * 400.0));
		rough = 0.3;
		spec = 0.55;
	} else if (part < 9.5) {
		c = handle_col * (0.9 + 0.1 * n3(rp * 300.0));
		rough = 0.2;
		spec = 0.6;
	} else if (part < 10.5) {
		c = sand_col * (0.86 + 0.2 * n3(rp * 2200.0));
		rough = 0.95;
		spec = 0.15;
	} else {
		c = vc.r > 0.5 ? beak_col : duck_col;
		rough = 0.35;
		spec = 0.5;
	}
	ALBEDO = pow(clamp(c, 0.0, 1.0), vec3(2.2));
	ROUGHNESS = rough;
	SPECULAR = spec;
	METALLIC = metal;
	EMISSION = emit;
}
"""
