# The Doom Herald's head (his character is doom_herald.gd: a heavy-plated angel meant to strike fear into demons). An
# ORIGINAL face, no one's likeness: general traits only (the glasses and the goatee are the nods). Built from a copy of
# amari_head.gd (the men's head on man_face.gd, MF: the same skull, jaw, HEAD_C / HEAD_R, so every crown fits), with:
#   - warm light-tan skin; MF's squared jaw and soft U chin;
#   - a stern, set face: the mouth closed and level, its corners pressed a touch down; the brows low and drawn in toward
#     the nose (a frown), the upper lids lowered a little over a level, focused stare; steel blue-grey eyes;
#   - short dark-brown hair: Amari's crop shell and fade (a crisp line-up, the sides faded), a little fuller on top,
#     painted as fine straight hair instead of coils;
#   - a goatee: a moustache joined down round the mouth's corners to a full chin beard (Amari's beard without its jaw
#     and sideburns), the skin pushed out where it grows (no shell: shells read as masks), with a stubble fade at its
#     edge;
#   - wire-rim glasses (glasses_mesh / lens_mesh, rigid on the head bone): thin gold-steel rims round softly squared
#     lenses, a keyhole bridge with nose pads, arms back over the ears.
# Model space at rest, KayKit units, +Z his front, +X his left; skinned by tall_kit.gd's Bag.
#
#   add(sk, role, palette)   the head, ears, neck, hair and glasses on the skeleton (palette overrides PALETTE keys)
#   hull()                   head and hair points above y 1.97 in head-bone space (crowns, halos, horns fit to it)
#   surface(dir)             the skin's surface point the way `dir` points from HEAD_C (model space)
#   material(palette)        its shader (one for skin and hair)
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const M = preload("res://scripts/tall/tall_figure_m.gd")
const MF = preload("res://scripts/tall/man_face.gd")

const HEAD_C := Vector3(0.0, 2.093, 0.016)     # (tall_head_m's: crowns and halos fit the same)
const HEAD_R := Vector3(0.119, 0.17, 0.153)
const DC := HEAD_C
const DR := HEAD_R

# Colours as seen (the shader turns them linear).
const PALETTE := {
	"skin": "#d6a684",
	"hair": "#3a281c", "hair_dark": "#160f0a", "hair_light": "#7d6656",
	"eyes": "#5d7f9c", "eyes_ring": "#1d2a38",
	"brows": "#2e2017", "lashes": "#120c08", "lids": "#a8745a",
	"lips": "#b0705e", "lips_low": "#bf7e6a", "blush": "#d08870",
	"teeth": "#f5f0e6", "mouth": "#4a1c16",
	"rim": "#c9a35a", "rim_dark": "#5e4620", "lens": "#e4eef4",
}

const P_SKIN := 0.0
const P_HAIR := 1.0
const P_RIM := 2.0       # the glasses' wire (gold-steel)

# Where the face's features are (from HEAD_C).
const EYE := MF.EYE
const EYE_W := 0.0238
const NOSE_Y := MF.NOSE_Y
const MOUTH_Y := -0.0716      # the closed mouth's line at its middle
const MOUTH_W := 0.0292
const GRIN := -0.0009         # (the corners pressed a touch down: stern)
const CHIN_Y := MF.CHIN_Y
const EAR := MF.EAR

# The painted hairline (the line-up and the fade's lower edge) by the angle round the head (0 the front, PI the back):
# a soft natural front (a touch lower in the middle, the temples a little receded), short sideburns down to the beard, round over the ears,
# a low tapered nape.
const HAIRLINE := [[0.0, 0.078], [0.2, 0.08], [0.4, 0.087], [0.55, 0.086], [0.68, 0.075], [0.8, 0.058], [0.95, 0.05], [1.07, 0.045],
		[1.17, 0.0], [1.3, -0.012], [1.42, -0.008], [1.5, 0.03], [1.62, 0.036], [1.85, 0.03], [2.1, -0.01], [2.45, -0.058],
		[2.8, -0.084], [3.1416, -0.09]]
# Where the fade reaches the top's full density (at the front the line-up: no fade).
const FADE_TOP := [[0.0, 0.078], [0.2, 0.08], [0.4, 0.087], [0.55, 0.086], [0.68, 0.075], [0.9, 0.058], [1.2, 0.05], [1.7, 0.058],
		[2.2, 0.04], [2.7, 0.012], [3.1416, 0.0]]

# Model-space rest points.
const ANCHORS := {
	"ear_l": Vector3(0.119, 2.058, -0.01), "ear_r": Vector3(-0.119, 2.058, -0.01),
	"brow": Vector3(0.0, 2.13, 0.172), "chin": Vector3(0.0, 1.969, 0.162),
	"crown": Vector3(0.0, 2.29, 0.0), "nape": Vector3(0.0, 2.0, -0.075),
}

static var _cache := {}


# ---------------- the contract ----------------

static func add(sk: Skeleton3D, _role: String, palette := {}) -> void:
	var one := material(palette)
	K.put(sk, "Herald_Skin", _skin_mesh(), one)
	K.put(sk, "Herald_Hair", _hair_mesh(), one)
	K.put(sk, "Herald_Glasses", glasses_mesh(), one)
	var lens := K.put(sk, "Herald_Lenses", lens_mesh(), lens_material())
	lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func hull() -> PackedVector3Array:
	if _cache.has("hull"):
		return _cache["hull"]
	_skin_mesh()
	_hair_mesh()
	var out := PackedVector3Array()
	var to_bone := K.space("head")
	for k in ["skin_pts", "hair_pts"]:
		for p: Vector3 in (_cache[k] as PackedVector3Array):
			if p.y > 1.97:
				out.append(to_bone * p)
	_cache["hull"] = out
	return out


static func surface(dir: Vector3) -> Vector3:
	return DC + _head_r(dir.normalized())


# ---------------- small tools ----------------

static func g2(x: float, y: float, sx: float, sy: float) -> float:
	return exp(-(x / sx) * (x / sx) - (y / sy) * (y / sy))


static func _smax(a: float, b: float, k: float) -> float:
	var h := maxf(k - absf(a - b), 0.0) / k
	return maxf(a, b) + h * h * k * 0.25


# n + 1 values from lo to hi, spaced 1 / dens(value) apart.
static func _spread(n: int, lo: float, hi: float, dens: Callable) -> Array:
	var steps := 800
	var cum := [0.0]
	for k in steps:
		cum.append(float(cum[k]) + float(dens.call(lerpf(lo, hi, (k + 0.5) / steps))))
	var total: float = cum[steps]
	var out := []
	var kk := 0
	for i in n + 1:
		var want := total * i / n
		while kk < steps - 1 and float(cum[kk + 1]) < want:
			kk += 1
		var f := clampf((want - float(cum[kk])) / maxf(float(cum[kk + 1]) - float(cum[kk]), 1e-9), 0.0, 1.0)
		out.append(lerpf(lo, hi, (kk + f) / steps))
	return out


# ---------------- the mouth (the same curves are in SHADER) ----------------
# m = x / MOUTH_W. Closed: the lips meet along mline, the corners pressed a touch down (GRIN < 0). (season_winter_head's
# curves, a man's lips: not full.)

static func _m(x: float) -> float:
	return clampf(x / MOUTH_W, -1.0, 1.0)


static func mline(x: float) -> float:
	var m := _m(x)
	return MOUTH_Y + 0.0008 * m * m + GRIN * pow(smoothstep(0.15, 1.0, absf(m)), 1.6) - 0.0003 * exp(-pow(x / 0.006, 2.0))


# The upper lip's top (its border with the skin, a soft cupid's bow) and the lower lip's bottom.
static func lip_top(x: float) -> float:
	var m := _m(x)
	var ax := absf(x)
	var bow := 0.0046 + 0.0007 * exp(-pow((ax - 0.0056) / 0.0032, 2.0)) - 0.0007 * exp(-pow(x / 0.0022, 2.0))
	return mline(x) + bow * pow(maxf(1.0 - m * m, 0.0), 0.55)


static func lip_bot(x: float) -> float:
	var m := _m(x)
	return mline(x) - 0.0066 * pow(maxf(1.0 - m * m, 0.0), 0.62)


# ---------------- the beard (the same mask is in SHADER) ----------------
# Signed distance (roughly, metres of face) inside the beard: > 0 where it grows.
static func beard_sd(q: Vector3) -> float:
	var ax := absf(q.x)
	var y := q.y
	var az := atan2(ax, q.z)
	# the goatee: the moustache over the upper lip, carried down past the mouth's corners into a full chin beard (an
	# oval round the mouth and chin, squared off a little at the bottom; nothing on the cheeks or along the jaw)
	var mr := minf(ax / MOUTH_W, 1.3)
	var mtop := minf(NOSE_Y - 0.0118, lip_top(q.x) + 0.0098 * (1.0 - 0.45 * mr * mr))
	var ex := ax / (MOUTH_W + 0.0068 + 0.004 * smoothstep(MOUTH_Y - 0.01, MOUTH_Y - 0.04, y))
	var ey := (y - MOUTH_Y + 0.006) / 0.05
	var sd := minf(mtop - y, (1.0 - pow(pow(ex, 2.6) + pow(absf(ey), 2.6), 1.0 / 2.6)) * 0.03)
	sd = minf(sd, (0.62 - az) * 0.08)
	# a clean margin round the lips: narrow over the upper lip, wider at the corners and under the lower lip
	var dy := maxf(y - lip_top(q.x), lip_bot(q.x) - y)
	var dl := maxf(dy, ax - MOUTH_W)
	var margin := lerpf(0.0024, 0.0007, smoothstep(MOUTH_Y - 0.003, MOUTH_Y + 0.004, y)) + 0.0006 * smoothstep(0.75, 1.0, ax / MOUTH_W)
	sd = minf(sd, dl - margin)
	# a neat neckline, clear of the neck
	var nz := q.z + DC.z - M.neck_zc(q.y + DC.y)
	var dn := Vector2(q.x, nz / 1.05).length() - 0.074
	sd = minf(sd, dn - 0.013)
	return sd


# How far the beard stands off the skin there (0 outside it): fullest on the chin, thin in the moustache.
static func beard_th(q: Vector3) -> float:
	var sd := beard_sd(q)
	if sd <= 0.0:
		return 0.0
	var ax := absf(q.x)
	var th := 0.002 + 0.0024 * g2(q.x, q.y - CHIN_Y - 0.002, 0.026, 0.022)
	th -= 0.0008 * smoothstep(MOUTH_Y - 0.004, MOUTH_Y + 0.006, q.y) * (1.0 - smoothstep(0.036, 0.05, ax))   # the moustache
	return maxf(th, 0.001) * smoothstep(0.0, 0.004, sd)


# ---------------- the head's surface (man_face.gd, MF) ----------------
# The skull and face are MF's; on top of it his own closed mouth (MF's own lips off) and his goatee, the skin pushed out
# where it grows.
const FACE := {"eye": EYE, "eye_w": EYE_W, "lips": 0.0, "mouth_w": MOUTH_W, "jaw": 0.03}


static func _head_r(d: Vector3) -> Vector3:
	var p := MF.surface(d, FACE)
	var u := p.normalized()
	# (the skin's lowest rows stop inside the figure's neck instead of running on down it)
	var nz := p.z + DC.z - M.neck_zc(p.y + DC.y)
	if p.y < -0.118 and Vector2(p.x, nz).length() < 0.071:
		p *= -0.118 / p.y
	if d.z > 0.0:
		p.z += _mouth_z(p) * smoothstep(0.25, 0.75, d.z)
	return p + u * beard_th(p)


# His closed mouth on MF's face, as a push forward: lips (a man's, not full), the seam, the corners
# (season_winter_head.gd's). The brows' frown: a little knot of muscle pushed forward between them.
static func _mouth_z(p: Vector3) -> float:
	var x := p.x
	var y := p.y
	var ax := absf(x)
	var z := 0.0
	var ph := smoothstep(NOSE_Y - 0.009, NOSE_Y - 0.013, y) * smoothstep(MOUTH_Y + 0.008, MOUTH_Y + 0.013, y)
	z += 0.0008 * exp(-pow((ax - 0.0042) / 0.0018, 2.0)) * ph - 0.0005 * exp(-pow(x / 0.002, 2.0)) * ph
	var m := clampf(x / MOUTH_W, -1.3, 1.3)
	var ml := mline(x)
	var yu := lip_top(x)
	var hu := maxf((yu - ml) * 0.5, 0.0006)
	z += 0.0021 * exp(-pow((y - ml - hu) / (hu + 0.0016), 2.0)) * exp(-pow(m / 1.02, 8.0))       # upper lip
	var yl := lip_bot(x)
	var hl := maxf((ml - yl) * 0.5, 0.0006)
	z += 0.0029 * exp(-pow((y - ml + hl) / (hl + 0.0018), 2.0)) * exp(-pow(m / 0.98, 8.0))       # lower lip
	z -= 0.0009 * exp(-pow((y - ml) / 0.0009, 2.0)) * exp(-pow(m / 1.05, 8.0))                     # the seam
	z -= 0.0012 * g2(ax - MOUTH_W - 0.0008, y - mline(MOUTH_W), 0.0042, 0.0042)                    # the corners
	# the frown: the brows' inner ends drawn down and together, a soft knot over the bridge of the nose
	z += 0.0016 * g2(ax - 0.014, y - EYE.y - 0.016, 0.009, 0.007)
	z -= 0.0007 * g2(x, y - EYE.y - 0.014, 0.0035, 0.009)
	return z


# ---------------- the hair ----------------

# The shell over the scalp: under the skin below HAIRLINE, crossing it just over that line, then standing a short
# crop's depth off it (a few millimetres at the line-up, barely off the skin low in the fade, fuller over the top).
# SHADER paints it and the skin under it with the same function of the rest position (scalp()), so wherever the two
# cross the colour is the same: no seam, however they cross.
static func _cap_r(d: Vector3) -> Vector3:
	var p := _head_r(d)
	var az := atan2(absf(p.x), p.z)
	var line := K.profile(HAIRLINE, az)
	var top := maxf(K.profile(FADE_TOP, az), line + 0.004)
	var mm := smoothstep(line - 0.0025, line + 0.0025, p.y)
	var fr := smoothstep(0.3, 0.85, d.z)
	var side_v := 0.0006 + 0.0042 * smoothstep(line, top + 0.03, p.y)
	var front_v := 0.0028 + 0.0024 * smoothstep(line, line + 0.03, p.y)
	var vol := lerpf(side_v, front_v, fr) + 0.001 * smoothstep(0.5, 0.95, d.y)
	return p + d * lerpf(-0.005, vol, mm)


static func _hair_mesh() -> ArrayMesh:
	if _cache.has("hair"):
		return _cache["hair"]
	var b := K.Bag.new()
	b.use(K.HEAD)
	b.paint(Color(1, 1, 1, 1), P_HAIR)
	var pts := PackedVector3Array()
	var lat := 22
	var lon := 72
	var rows := []
	for i in lat + 1:
		rows.append([])
	for j in lon:
		var ph := TAU * j / lon
		var dir := Vector3(sin(ph), 0, cos(ph))
		var want := K.profile(HAIRLINE, minf(ph, TAU - ph)) - 0.007
		var lo := -PI * 0.5
		var hi := PI * 0.5
		for k in 24:
			var mid := (lo + hi) * 0.5
			if _head_r(dir * cos(mid) + Vector3.UP * sin(mid)).y < want:
				lo = mid
			else:
				hi = mid
		var e0 := (lo + hi) * 0.5
		for i in lat + 1:
			var v := float(i) / lat
			var e := lerpf(e0, PI * 0.5, pow(v, 1.6))
			var p: Vector3 = DC + _cap_r(dir * cos(e) + Vector3.UP * sin(e))
			rows[i].append(p)
			pts.append(p)
	b.grid(rows, func(p: Vector3) -> Vector3: return p - DC, true)
	_cache["hair_pts"] = pts
	_cache["hair"] = b.commit()
	return _cache["hair"]


# ---------------- the head: skin, ears, neck ----------------

static func _skin_mesh() -> ArrayMesh:
	if _cache.has("skin"):
		return _cache["skin"]
	var b := K.Bag.new()
	b.use(K.HEAD)
	b.paint(Color(1, 1, 1), P_SKIN)
	# rows closest through the face (and closer still at the mouth and the eyes), columns closest at the front
	var ths := _spread(70, 0.0, PI, func(th: float) -> float:
		return 1.0 + 2.4 * smoothstep(0.25, 0.5, th) * smoothstep(2.2, 1.9, th) + 2.4 * exp(-pow((th - 1.08) / 0.16, 2.0)) \
				+ 1.4 * exp(-pow((th - 1.62) / 0.12, 2.0)))
	var phs := _spread(72, -PI, PI, func(ph: float) -> float:
		return 1.0 + 2.4 * exp(-pow(ph / 0.85, 2.0)) + 1.4 * exp(-pow(ph / 0.35, 2.0)))
	var rows := []
	var pts := PackedVector3Array()
	for th: float in ths:
		var row := []
		for j in 72:
			var ph: float = phs[j]
			var p: Vector3 = DC + _head_r(Vector3(sin(th) * sin(ph), -cos(th), sin(th) * cos(ph)))
			row.append(p)
			pts.append(p)
		rows.append(row)
	b.grid(rows, func(p: Vector3) -> Vector3: return p - DC, true)
	_cache["skin_pts"] = pts
	for s: float in [-1.0, 1.0]:
		b.group()
		_ear(b, s)
	# the neck, down into the torso's sheath (M.NECK), skinned chest-to-head as the figure's neck is (COLOR.a 0.5: plain
	# skin in SHADER, so where the torso's sheath dives into it the two are one colour)
	b.group()
	b.use(M.rule())
	b.paint(Color(1, 1, 1, 0.5), P_SKIN)
	M.neck(b, 2.04, 11, 36)
	_cache["skin"] = M.true_normals(b, b.commit())
	return _cache["skin"]


# An ear: turned out and a little forward, the top leaning back; a rolled rim, a soft bowl, a lobe.
static func _ear(b, s: float) -> void:
	var c := DC + EAR * Vector3(s, 1, 1)
	var out := Vector3(s, 0.0, 0.3).normalized()
	var up := Vector3(0.0, 1.0, -0.22).normalized()
	up = (up - out * up.dot(out)).normalized()
	var fwd := out.cross(up) * s
	b.blob(c, 9, 12, func(d: Vector3) -> Vector3:
		var u := d.x * s
		var v := d.y
		var w := d.z
		var lobe := lerpf(0.76, 1.0, smoothstep(-0.9, 0.1, v))
		var rr := v * v + w * w
		var bowl := 0.0056 * maxf(0.0, 1.0 - rr / 0.5) if u > 0.0 else 0.0
		var rim := 0.0013 * exp(-pow((rr - 0.75) / 0.12, 2.0)) if u > 0.0 else 0.0
		return out * (u * 0.012 - bowl + rim + 0.003) + up * (v * 0.03) + fwd * (w * 0.0175 * lobe))


# ---------------- the glasses (rigid on the head bone) ----------------

const LENS_HW := 0.0272        # a lens's half width and half height (a softly squared oval)
const LENS_HH := 0.0196
const LENS_E := 3.2            # (the superellipse's power: 2 an oval, higher squarer)
const LENS_OUT := 0.0175       # the lens's middle in front of the skin at the eye
const RIM_R := 0.0019          # the wire's radius (not thinner: a thinner wire shimmers at game distance)


# The skin's front point at (x, y) from HEAD_C (a few steps of aiming the ray).
static func _front_at(x: float, y: float) -> Vector3:
	var d := Vector3(x, y, 0.12).normalized()
	var p := Vector3.ZERO
	for k in 4:
		p = _head_r(d)
		d = Vector3(x, y, maxf(p.z, 0.02)).normalized()
	return _head_r(d)


# A lens's frame: [centre (model space), facing, across (toward his outside), up].
static func lens_frame(s: float) -> Array:
	var ex := EYE.x * 1.04
	var ey := EYE.y + 0.0012
	var front := _front_at(ex * s, ey)
	var c := DC + Vector3(ex * s, ey, front.z + LENS_OUT)
	# turned a little out round the face (a wrap) and tilted so the lens's foot sits a touch nearer the cheek
	var fwd := Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, 0.1 * s).rotated(Vector3(1, 0, 0), -0.08)
	var across := Vector3.UP.cross(fwd).normalized() * -1.0
	if across.x * s < 0.0:
		across = -across
	var up := fwd.cross(across).normalized()
	if up.y < 0.0:
		up = -up
	return [c, fwd, across, up]


# The lens outline's point at angle a (0 his outside, PI/2 up), `grow` out from it.
static func _rim_pt(f: Array, a: float, grow := 0.0) -> Vector3:
	var ca := cos(a)
	var sa := sin(a)
	var r := pow(pow(absf(ca) / LENS_HW, LENS_E) + pow(absf(sa) / LENS_HH, LENS_E), -1.0 / LENS_E)
	# (the top line a little straighter and the outer corner a touch higher: a firm, squared look)
	r *= 1.0 + 0.04 * maxf(sa, 0.0) * maxf(ca, 0.0)
	return (f[0] as Vector3) + ((f[2] as Vector3) * ca + (f[3] as Vector3) * sa) * (r + grow)


# A point beside his head: `az` round from the front (toward side s), height y from HEAD_C, `off` off the hair/skin.
static func _beside(s: float, az: float, y: float, off: float) -> Vector3:
	var d := Vector3(sin(az) * s, 0.0, cos(az))
	var hz := 0.12
	var dd := Vector3(d.x * hz, y, d.z * hz).normalized()
	for k in 4:
		var p := _cap_r(dd)
		hz = Vector2(p.x, p.z).length()
		dd = Vector3(d.x * hz, y, d.z * hz).normalized()
	var q := _head_r(dd)
	var qc := _cap_r(dd)
	if qc.length() > q.length():
		q = qc
	var n := Vector3(q.x, 0.0, q.z).normalized()
	return DC + q + n * off


static func glasses_mesh() -> ArrayMesh:
	if _cache.has("glasses"):
		return _cache["glasses"]
	var b := K.Bag.new()
	b.use(K.HEAD)
	b.paint(Color(1, 1, 1, 1), P_RIM)
	var inner := []
	for s: float in [-1.0, 1.0]:
		var f := lens_frame(s)
		# the rim: a round wire all the way round the lens (a closed loop, no seam)
		var path := []
		for i in 30:
			path.append(_rim_pt(f, TAU * i / 30.0, RIM_R * 0.4))
		b.group()
		_loop_tube(b, path, f[1], 5, RIM_R)
		inner.append(_rim_pt(f, PI - 0.38, RIM_R * 0.4))
		# the hinge: a little block at the outer top corner, and the arm back along his head over the ear
		var hinge := _rim_pt(f, 0.42, RIM_R * 1.2)
		var hb := (hinge - (f[0] as Vector3)).normalized()
		b.group()
		b.round_tube([hinge - hb * 0.002, hinge + hb * 0.003 - (f[1] as Vector3) * 0.003, hinge + hb * 0.004 - (f[1] as Vector3) * 0.007],
				Vector3.UP, 6, func(_t: float) -> float: return 0.0026)
		var h0 := hinge + hb * 0.004 - (f[1] as Vector3) * 0.007
		var arm := [h0, _beside(s, 0.98, EYE.y + 0.006, 0.0042), _beside(s, 1.28, 0.017, 0.0036), _beside(s, 1.55, 0.022, 0.0034),
				_beside(s, 1.78, 0.024, 0.0034), _beside(s, 1.98, 0.006, 0.0028), _beside(s, 2.08, -0.016, 0.0026)]
		b.group()
		b.round_tube(K.spline(arm, 14), Vector3.UP, 5, func(t: float) -> float: return lerpf(0.0021, 0.0017, t))
		# a nose pad on a little arm from the inner rim, resting on the side of his nose
		var pad_at := _rim_pt(f, PI + 0.55, 0.0)
		var nose := DC + _front_at(0.0115 * s, NOSE_Y + 0.023) + Vector3(0.0022 * s, 0.0, 0.0)
		b.group()
		b.round_tube([pad_at, pad_at.lerp(nose, 0.5) + Vector3(0, 0, 0.003), nose], Vector3.UP, 5, func(_t: float) -> float: return 0.0011)
		b.group()
		var pn := Vector3(s * 0.8, 0.0, 0.6).normalized()
		b.blob(nose, 4, 8, func(d: Vector3) -> Vector3:
			return Vector3(d.x * 0.0018 + pn.x * 0.0, d.y * 0.0042, d.z * 0.0028))
	# the bridge: a keyhole arch over his nose between the two rims
	var mid := DC + _front_at(0.0, EYE.y + 0.004) + Vector3(0, 0.004, 0.009)
	var br := [inner[0], (inner[0] as Vector3).lerp(mid, 0.55) + Vector3(0, 0.0025, 0.002), mid,
			(inner[1] as Vector3).lerp(mid, 0.55) + Vector3(0, 0.0025, 0.002), inner[1]]
	b.group()
	b.round_tube(K.spline(br, 14), Vector3.UP, 6, func(_t: float) -> float: return RIM_R * 1.05)
	_cache["glasses"] = b.commit()
	return _cache["glasses"]


# A round tube carried round a closed loop (no seam where it starts), its section turned by `up0`'s side.
static func _loop_tube(b, path: Array, fwd: Vector3, sides: int, r: float) -> void:
	var n := path.size()
	var rings := []
	for i in n + 1:
		var k := i % n
		var p: Vector3 = path[k]
		var t: Vector3 = ((path[(k + 1) % n] as Vector3) - (path[(k + n - 1) % n] as Vector3)).normalized()
		var up := (fwd - t * fwd.dot(t)).normalized()
		var side := t.cross(up).normalized()
		var ring := []
		for j in sides:
			var a := TAU * j / sides
			ring.append(p + (side * cos(a) + up * sin(a)) * r)
		rings.append(ring)
	b.tube(rings, false)


# The lenses: a softly domed disc in each rim.
static func lens_mesh() -> ArrayMesh:
	if _cache.has("lens"):
		return _cache["lens"]
	var b := K.Bag.new()
	b.use(K.HEAD)
	b.paint(Color(1, 1, 1, 1), 0.0)
	for s: float in [-1.0, 1.0]:
		var f := lens_frame(s)
		var rows := []
		for i in 5:
			var k := float(i) / 4.0
			var row := []
			for j in 20:
				var a := TAU * j / 20.0
				var p := (f[0] as Vector3).lerp(_rim_pt(f, a, RIM_R * 0.2), k)
				row.append(p + (f[1] as Vector3) * 0.0016 * (1.0 - k * k))
			rows.append(row)
		b.group()
		var fw: Vector3 = f[1]
		b.grid(rows, func(_p: Vector3) -> Vector3: return fw, true)
	_cache["lens"] = b.commit()
	return _cache["lens"]


static func lens_material() -> ShaderMaterial:
	return K.material("herald_lens", LENS_SHADER, {"tint_col": Color(PALETTE["lens"]).linear_to_srgb()})


const LENS_SHADER := """
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, diffuse_burley;
uniform vec3 tint_col;
void fragment() {
	float fr = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.0);
	ALBEDO = pow(tint_col, vec3(2.2));
	ROUGHNESS = 0.05;
	SPECULAR = 0.85;
	ALPHA = 0.06 + 0.5 * fr;
}
"""


# ---------------- the material ----------------

static func material(palette := {}) -> ShaderMaterial:
	var params := {}
	for k in PALETTE:
		params[k + "_col"] = Color(PALETTE[k]).linear_to_srgb()
	for k in palette:
		if PALETTE.has(k):
			params[k + "_col"] = Color(palette[k]).linear_to_srgb()
	return K.material("herald_head", "shader_type spatial;\nrender_mode diffuse_burley;\n" + _code(), params)


static func _v3(v: Vector3) -> String:
	return "vec3(%.5f, %.5f, %.5f)" % [v.x, v.y, v.z]


static func _table(name: String, t: Array) -> String:
	var a := []
	var y := []
	for r in t:
		a.append("%.4f" % r[0])
		y.append("%.4f" % r[1])
	return "const float %s_A[%d] = float[%d](%s);\nconst float %s_Y[%d] = float[%d](%s);\n" % [name, t.size(), t.size(),
			", ".join(a), name, t.size(), t.size(), ", ".join(y)]


static func _code() -> String:
	if _cache.has("code"):
		return _cache["code"]
	var consts := "const vec3 DC = %s;\nconst vec2 EYE = vec2(%.5f, %.5f);\nconst float EYE_W = %.5f;\nconst vec3 EAR = %s;\n" \
			% [_v3(DC), EYE.x, EYE.y, EYE_W, _v3(DC + EAR)]
	consts += "const float NOSE_Y = %.5f;\nconst float MOUTH_Y = %.5f;\nconst float MOUTH_W = %.5f;\nconst float CHIN_Y = %.5f;\nconst float GRIN = %.5f;\n" \
			% [NOSE_Y, MOUTH_Y, MOUTH_W, CHIN_Y, GRIN]
	consts += _table("HL", HAIRLINE) + _table("HE", FADE_TOP)
	consts += "float hl_tab(float az) {\n\tfloat y = HL_Y[0];\n\tfor (int i = 0; i < %d; i++) { if (az > HL_A[i]) { float k = clamp((az - HL_A[i]) / (HL_A[i + 1] - HL_A[i]), 0.0, 1.0); y = mix(HL_Y[i], HL_Y[i + 1], k * k * (3.0 - 2.0 * k)); } }\n\treturn y;\n}\n" % (HAIRLINE.size() - 1)
	consts += "float he_tab(float az) {\n\tfloat y = HE_Y[0];\n\tfor (int i = 0; i < %d; i++) { if (az > HE_A[i]) { float k = clamp((az - HE_A[i]) / (HE_A[i + 1] - HE_A[i]), 0.0, 1.0); y = mix(HE_Y[i], HE_Y[i + 1], k * k * (3.0 - 2.0 * k)); } }\n\treturn y;\n}\n" % (FADE_TOP.size() - 1)
	var code := SHADER.replace("$CONSTS", consts)
	_cache["code"] = code
	return code


const SHADER := """
uniform vec3 skin_col;
uniform vec3 hair_col; uniform vec3 hair_dark_col; uniform vec3 hair_light_col;
uniform vec3 eyes_col; uniform vec3 eyes_ring_col; uniform vec3 brows_col; uniform vec3 lashes_col; uniform vec3 lids_col;
uniform vec3 lips_col; uniform vec3 lips_low_col; uniform vec3 blush_col; uniform vec3 teeth_col; uniform vec3 mouth_col;
uniform vec3 rim_col; uniform vec3 rim_dark_col; uniform vec3 lens_col;
varying vec3 rp;
varying float part;
varying vec4 vcol;

$CONSTS

vec3 unit(vec3 v, vec3 fb) { float l2 = dot(v, v); return l2 > 1e-20 ? v * inversesqrt(l2) : fb; }
float at2(float y, float x) { return atan(y, abs(x) < 1e-12 ? 1e-12 : x); }

void vertex() {
	part = CUSTOM0.w;
	rp = CUSTOM0.xyz;
	vcol = COLOR;
}

float pw(float x, float y) { return pow(abs(x), y); }
float h3(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float band(float d, float w) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(w - fw, w + fw, abs(d)); }
float inside(float d) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(-fw, fw, d); }
float seg_d(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * h); }

// ---- the mouth (doom_herald_head.gd's curves: closed, the corners pressed down a touch)
float mm(float x) { return clamp(x / MOUTH_W, -1.0, 1.0); }
float mline(float x) { float m = mm(x); return MOUTH_Y + 0.0008 * m * m + GRIN * pw(smoothstep(0.15, 1.0, abs(m)), 1.6) - 0.0003 * exp(-pw(x / 0.006, 2.0)); }
float lip_top(float x) {
	float m = mm(x);
	float bow = 0.0046 + 0.0007 * exp(-pw((abs(x) - 0.0056) / 0.0032, 2.0)) - 0.0007 * exp(-pw(x / 0.0022, 2.0));
	return mline(x) + bow * pw(max(1.0 - m * m, 0.0), 0.55);
}
float lip_bot(float x) { float m = mm(x); return mline(x) - 0.0066 * pw(max(1.0 - m * m, 0.0), 0.62); }
float soft_in(float d, float w) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(-w - fw, w + fw, d); }

// ---- the goatee's mask (doom_herald_head.gd's beard_sd)
float neck_zc(float y) { return -0.006 + 0.012 * (y - 1.84) / 0.2; }
float beard_sd(vec3 q) {
	float ax = abs(q.x);
	float y = q.y;
	float az = at2(ax, q.z);
	float mr = min(ax / MOUTH_W, 1.3);
	float mtop = min(NOSE_Y - 0.0118, lip_top(q.x) + 0.0098 * (1.0 - 0.45 * mr * mr));
	float ex = ax / (MOUTH_W + 0.0068 + 0.004 * smoothstep(MOUTH_Y - 0.01, MOUTH_Y - 0.04, y));
	float ey = (y - MOUTH_Y + 0.006) / 0.05;
	float sd = min(mtop - y, (1.0 - pow(pow(ex, 2.6) + pow(abs(ey), 2.6), 1.0 / 2.6)) * 0.03);
	sd = min(sd, (0.62 - az) * 0.08);
	float dy = max(y - lip_top(q.x), lip_bot(q.x) - y);
	float dl = max(dy, ax - MOUTH_W);
	float margin = mix(0.0024, 0.0007, smoothstep(MOUTH_Y - 0.003, MOUTH_Y + 0.004, y)) + 0.0006 * smoothstep(0.75, 1.0, ax / MOUTH_W);
	sd = min(sd, dl - margin);
	float nz = q.z + DC.z - neck_zc(q.y + DC.y);
	float dn = length(vec2(q.x, nz / 1.05)) - 0.074;
	sd = min(sd, dn - 0.013);
	return sd;
}

// short straight hair: fine strands running back over the head (along the meridians), a soft sheen; `beard` combs
// them down instead
vec3 coils(vec3 p, float lit) {
	vec3 q = p - DC;
	float az = at2(q.x, q.z);
	vec3 sc = vec3(az * 0.13 * 1100.0, q.y * 140.0, 0.0);
	float fw = length(fwidth(sc.xy));
	float n1 = mix(n3(sc), 0.5, smoothstep(0.5, 1.4, fw));
	float n2 = n3(p * 260.0 + 7.0);
	vec3 col = mix(hair_dark_col, hair_col * 1.2, 0.4 + 0.6 * n2);
	col *= 0.8 + 0.4 * n1;
	col = mix(col, hair_light_col * 0.7, lit * smoothstep(0.55, 0.95, n1) * 0.4);
	return col;
}

vec3 skin_base(vec3 p) { return skin_col * (0.97 + 0.05 * n3(p * 140.0)); }

// the hair on the scalp (the skin's paint and the shell's, the same): the line-up crisp, the fade under the top dense up
// high and the skin showing through lower down at the sides and the nape
vec4 scalp(vec3 p, vec3 q) {
	float az = at2(abs(q.x), q.z);
	float line = hl_tab(az);
	float top = he_tab(az);
	float dl = q.y - line;
	float fw = max(fwidth(dl), 1e-5);
	float hl = smoothstep(-0.0012 - fw, 0.0012 + fw, dl);
	float lo_a = mix(0.9, 0.6, smoothstep(1.35, 1.75, az)) + 0.1 * (1.0 - smoothstep(0.6, 0.8, az)) - 0.08 * smoothstep(2.4, 3.0, az);
	float fade = mix(lo_a, 1.0, smoothstep(line, max(top, line + 0.004), q.y));
	float grain = 0.75 + 0.5 * n3(p * 1600.0);
	float a = clamp(fade * mix(grain, 1.0, fade * fade), 0.0, 1.0);
	return vec4(coils(p, 0.3 + 0.7 * smoothstep(0.03, 0.12, q.y)), hl * a);
}

// ---- the eyes: a level, focused stare (the upper lid lowered over the iris's top, lowest toward the nose under the
// frown; the lower lid straight); t -1 at the inner corner .. 1 the outer
float lid_up(float t) { float k = max(1.0 - t * t, 0.0); return 0.0081 * pw(k, 0.55) + 0.0009 * t - 0.0005; }
float lid_lo(float t) { float k = max(1.0 - t * t, 0.0); return -0.0036 * pw(k, 0.8) + 0.0009 * t + 0.0005; }

vec4 eye(vec2 q, float side, out float wet) {
	wet = 0.0;
	float W = EYE_W;
	float t = clamp(q.x / W, -1.0, 1.0);
	float up = lid_up(t);
	float lo = lid_lo(t);
	float din = max(max(q.y - up, lo - q.y), abs(q.x) - W);
	vec3 col = vec3(0.0);
	float cov = 0.0;
	if (din < 0.004) {
		vec3 white = vec3(0.93, 0.9, 0.86) * (1.0 - 0.16 * smoothstep(0.4, 1.0, abs(t)));
		white = mix(white, white * vec3(0.7, 0.64, 0.62), smoothstep(-0.0065, 0.0, q.y - up));
		vec2 ic = vec2(0.0004 * side, 0.0012);
		vec2 iq = (q - ic) / vec2(0.0112, 0.0116);
		float r = length(iq);
		float ang = at2(iq.y, iq.x);
		vec3 iris = mix(eyes_col * 1.35, eyes_ring_col, smoothstep(-0.9, 0.9, iq.y) * 0.75);
		float streak = 0.5 + 0.5 * sin(ang * 31.0 + sin(ang * 5.0) * 2.0);
		iris *= 0.8 + 0.32 * streak * smoothstep(0.32, 0.85, r);
		iris = mix(iris, vec3(0.62, 0.38, 0.16), (1.0 - smoothstep(0.32, 0.55, r)) * 0.35);
		iris = mix(iris, eyes_ring_col * 0.6, smoothstep(0.82, 0.98, r));
		iris = mix(iris, vec3(0.02, 0.015, 0.012), 1.0 - smoothstep(0.3, 0.35, r));
		float in_iris = inside(r - 1.0);
		col = mix(white, iris, in_iris);
		// the catchlights: bright and kind
		vec2 g1 = ic + vec2(-0.0033 * side, 0.0036);
		vec2 g2 = ic + vec2(0.003 * side, -0.003);
		float glint = inside(length(q - g1) - 0.0022);
		glint = max(glint, inside(length(q - g2) - 0.0009) * 0.75);
		col = mix(col, vec3(1.0), glint * in_iris);
		wet = 1.0;
		cov = inside(din);
	}
	// the lash line: a firm dark upper line, thickening to the outer corner; a soft lower one
	float lw = mix(0.0016, 0.0026, smoothstep(-0.5, 1.0, t));
	float lash = band(q.y - up - lw * 0.42, lw * 0.58) * (1.0 - smoothstep(W * 0.97, W * 1.05, abs(q.x)));
	float low_line = band(q.y - lo + 0.0003, 0.0004) * smoothstep(-0.6, 0.3, t) * (1.0 - smoothstep(W * 0.9, W, abs(q.x))) * 0.6;
	float crease = band(q.y - up - 0.0042 + 0.0014 * t * t, 0.0005) * (1.0 - smoothstep(0.5, 0.95, abs(t + 0.05))) * 0.35;
	col = mix(col, lashes_col, lash);
	cov = max(cov, lash);
	col = mix(col, lashes_col * 1.5 + 0.04, low_line * (1.0 - cov));
	cov = max(cov, low_line);
	col = mix(col, skin_col * vec3(0.62, 0.52, 0.48), crease * (1.0 - cov));
	cov = max(cov, crease);
	return vec4(col, cov);
}

vec3 face(vec3 base, vec3 p, inout float rough, inout float spec) {
	vec2 f = p.xy - DC.xy;
	float ax = abs(f.x);
	float side = f.x < 0.0 ? -1.0 : 1.0;
	vec3 c = base;
	// contour: the sides of the face, under the cheekbones, the temples
	c *= 1.0 - 0.025 * smoothstep(0.075, 0.11, ax) * smoothstep(0.02, -0.08, f.y) * smoothstep(0.02, 0.06, p.z - DC.z);
	c *= 1.0 - 0.06 * smoothstep(0.078, 0.104, ax) * smoothstep(0.02, 0.06, f.y);
	c *= 1.0 - 0.012 * exp(-pw((ax - 0.074) / 0.018, 2.0) - pw((f.y + 0.05) / 0.02, 2.0));
	// light on the forehead, the bridge and tip of the nose, the cheekbones (a warm glow on deep skin)
	vec3 glow = c * vec3(1.16, 1.1, 1.04);
	c = mix(c, glow, exp(-pw(f.x / 0.034, 2.0) - pw((f.y - 0.058) / 0.022, 2.0)) * 0.4);
	c = mix(c, glow, exp(-pw(f.x / 0.0055, 2.0) - pw((f.y + 0.008) / 0.024, 2.0)) * 0.5);
	c = mix(c, glow * 1.04, exp(-pw(f.x / 0.007, 2.0) - pw((f.y - NOSE_Y - 0.003) / 0.005, 2.0)) * 0.5);
	// the cheekbones: a lit band running up and back from under the eye toward the ear, a soft shade under it
	float cb = f.y + 0.008 - 0.22 * (ax - 0.062);
	c = mix(c, glow * 1.03, exp(-pw((ax - 0.07) / 0.024, 2.0) - pw(cb / 0.0075, 2.0)) * 0.6);
	c *= 1.0 - 0.025 * exp(-pw((ax - 0.074) / 0.022, 2.0) - pw((cb + 0.02) / 0.01, 2.0));
	// warmth in the lifted cheeks
	float bl = exp(-pw((ax - 0.054) / 0.02, 2.0) - pw((f.y + 0.03) / 0.016, 2.0));
	c = mix(c, blush_col, bl * 0.08);
	// the nose: a shade under its tip, rounded nostrils, the creases round its wings
	c *= 1.0 - 0.12 * exp(-pw(f.x / 0.011, 2.0) - pw((f.y - NOSE_Y + 0.0105) / 0.0028, 2.0));
	vec2 nq = vec2(ax, f.y) - vec2(0.0098, NOSE_Y - 0.0074);
	nq = vec2(nq.x * 0.94 + nq.y * 0.34, -nq.x * 0.34 + nq.y * 0.94);
	float nd = length(nq / vec2(0.0042, 0.0019)) - 1.0;
	c = mix(c, c * vec3(0.5, 0.4, 0.37), inside(nd) * 0.6);
	c *= 1.0 - 0.18 * exp(-pw(max(nd, 0.0) / 0.5, 2.0)) * (1.0 - inside(nd));
	// the wings: a soft crease round each, lit on top
	float wing = length((vec2(ax, f.y) - vec2(0.0152, NOSE_Y - 0.0032)) / vec2(0.0078, 0.0068));
	c *= 1.0 - 0.18 * exp(-pw((wing - 1.05) / 0.16, 2.0)) * smoothstep(0.016, 0.021, ax) * smoothstep(NOSE_Y - 0.009, NOSE_Y - 0.004, f.y);
	c = mix(c, c * 1.1, exp(-pw((ax - 0.0148) / 0.004, 2.0) - pw((f.y - NOSE_Y + 0.0005) / 0.003, 2.0)) * 0.5);
	// the nose-to-mouth lines: faint, firm (a set face, no smile)
	float s = ax - (0.025 + 0.012 * smoothstep(-0.03, -0.07, f.y));
	float wy = smoothstep(-0.026, -0.034, f.y) * smoothstep(-0.075, -0.064, f.y);
	c *= 1.0 - 0.09 * exp(-pw(s / 0.0022, 2.0)) * wy;
	// a shadow of stubble over the jaw and cheeks below the cheekbones, and on the upper lip's sides
	float stub = smoothstep(-0.012, -0.03, f.y + 0.2 * (ax - 0.05)) * smoothstep(0.015, 0.03, ax + 0.4 * max(-0.06 - f.y, 0.0));
	stub *= 1.0 - smoothstep(0.075, 0.1, ax) * smoothstep(-0.05, -0.02, f.y);
	c = mix(c, c * vec3(0.8, 0.79, 0.8), stub * 0.22 * (0.85 + 0.3 * n3(p * 1800.0)));
	// the frown: a vertical crease or two between the brows, a little shade under the brows' inner ends
	float fr = exp(-pw((ax - 0.0045) / 0.0011, 2.0) - pw((f.y - EYE.y - 0.016) / 0.0065, 2.0));
	c *= 1.0 - 0.16 * fr;
	c *= 1.0 - 0.1 * exp(-pw((ax - 0.022) / 0.01, 2.0) - pw((f.y - EYE.y - 0.009) / 0.004, 2.0));
	// the lids
	vec2 q = vec2(ax - EYE.x, f.y - EYE.y);
	float lt = clamp(q.x / EYE_W, -1.0, 1.0);
	float ly = q.y - lid_up(lt);
	float shadow = smoothstep(0.008, 0.0, ly) * step(0.0, ly) * smoothstep(1.25, 0.6, abs(q.x / EYE_W - 0.1));
	c = mix(c, lids_col, shadow * 0.45);
	// deep-set: a little shade in the socket's inner corner and under the brow
	c *= 1.0 - 0.1 * exp(-pw((ax - EYE.x + 0.017) / 0.007, 2.0) - pw((f.y - EYE.y - 0.004) / 0.007, 2.0));
	// a faint line under the lower lid
	float under = band(q.y - (lid_lo(lt) - 0.0046 + 0.0018 * lt * lt), 0.00045) * smoothstep(-0.7, -0.2, lt) * (1.0 - smoothstep(0.75, 1.05, lt));
	c = mix(c, c * vec3(0.8, 0.72, 0.7), under * 0.35);
	// brows: heavy, dark and low, drawn down and in toward the nose (the frown), the outer ends level; fine hairs
	vec2 bq = vec2(ax - EYE.x + 0.0015, f.y - EYE.y - 0.0185);
	float bt = bq.x / 0.028;
	float arch = 0.0008 * exp(-pw((bt - 0.3) / 0.7, 2.0)) - 0.0012 * smoothstep(0.6, 1.1, bt) + 0.0026 * bt - 0.0016 * smoothstep(-0.2, -1.0, bt);
	float by = bq.y - arch;
	float bw = mix(0.0054, 0.0016, smoothstep(-0.1, 1.05, bt)) * (0.7 + 0.3 * smoothstep(-1.1, -0.55, bt));
	float ang = mix(1.2, -0.06, smoothstep(-0.95, -0.35, bt));
	vec2 hd2 = vec2(cos(ang), sin(ang));
	float across = dot(vec2(bq.x, by), vec2(-hd2.y, hd2.x));
	float alongb = dot(vec2(bq.x, by), hd2);
	float hs = across * 5200.0 + 2.2 * n3(vec3(alongb * 900.0, across * 300.0, 4.0));
	float hairs = smoothstep(0.15, 0.85, 0.5 + 0.5 * sin(hs)) * (0.55 + 0.45 * n3(vec3(alongb * 1500.0, floor(hs / 6.2832), 7.0)));
	float far_b = smoothstep(0.6, 2.0, fwidth(hs));
	hairs = mix(hairs, 0.5, far_b);
	float edge = abs(by) / bw + 0.3 * (hairs - 0.5) * (1.0 - far_b);
	float brow = (1.0 - smoothstep(0.62, 1.06, edge)) * smoothstep(-1.12, -0.78, bt + 0.12 * (hairs - 0.5)) * (1.0 - smoothstep(0.9, 1.08, bt));
	brow *= (0.62 + 0.38 * hairs) * mix(0.8, 1.0, smoothstep(-1.0, -0.4, bt));
	vec3 bc = mix(brows_col * 1.9, brows_col, hairs);
	c = mix(c, bc, clamp(brow, 0.0, 1.0) * 0.95);
	// the eyes
	float wet;
	vec4 e = eye(q, side, wet);
	c = mix(c, e.rgb, e.a);
	if (e.a > 0.5 && wet > 0.5) { rough = 0.18; spec = 0.3; }
	// the mouth: closed and set, natural lips (a little colour), the seam dark, the corners tucked in
	float ml = mline(f.x);
	float yu = lip_top(f.x);
	float yl = lip_bot(f.x);
	float am = abs(f.x / MOUTH_W);
	float in_m = 1.0 - smoothstep(0.96, 1.04, am);
	float up_l = soft_in(f.y - yu, 0.0004) * inside(ml - f.y) * in_m;
	float lo_l = soft_in(yl - f.y, 0.0006) * inside(f.y - ml) * in_m;
	vec3 lu = lips_col * (0.9 + 0.08 * smoothstep(ml, yu, f.y));
	c = mix(c, lu, up_l * 0.72);
	vec3 ll = mix(lips_low_col, lips_col, smoothstep(ml - 0.002, ml, f.y) * 0.5);
	ll = mix(ll, ll * 1.12, exp(-pw(f.x / 0.009, 2.0) - pw((f.y - (ml + yl) * 0.5) / 0.0016, 2.0)) * 0.5);
	c = mix(c, ll, lo_l * 0.72);
	if (lo_l > 0.4 || up_l > 0.4) { rough = 0.4; spec = 0.38; }
	c = mix(c, mouth_col, band(f.y - ml, 0.0003 + 0.0002 * am) * in_m * (0.55 + 0.3 * am));
	float cy = mline(MOUTH_W);
	vec2 cq = vec2(ax - MOUTH_W - 0.0002, f.y - cy);
	c = mix(c, mouth_col, exp(-pw(cq.x / 0.0014, 2.0) - pw(cq.y / 0.0011, 2.0)) * 0.45);
	// the soft shade under the lower lip
	c *= 1.0 - 0.08 * exp(-pw(f.x / 0.014, 2.0) - pw((f.y - lip_bot(0.0) + 0.0035) / 0.0025, 2.0));
	spec = mix(spec, 0.55, exp(-pw((ax - 0.068) / 0.02, 2.0) - pw((f.y + 0.004) / 0.012, 2.0)) * 0.6);
	return c;
}

void fragment() {
	vec3 c = skin_col;
	float rough = 0.5;
	float spec = 0.45;
	vec3 back = skin_col * vec3(0.6, 0.36, 0.28) * 0.22;
	float rim = 0.22;
	vec3 nv = unit(NORMAL, vec3(0.0, 0.0, 1.0));
	NORMAL = nv;
	vec3 vv = unit(-VERTEX, vec3(0.0, 0.0, 1.0));
	// a soft velvet fuzz on hair and beard at grazing angles (short hair catching the light round its outline)
	float fuzz = pw(1.0 - clamp(dot(nv, vv), 0.0, 1.0), 2.5);
	vec3 q = rp - DC;
	float hair_a = 0.0;
	vec3 hair_c = vec3(0.0);
	bool neck = vcol.a < 0.75;
	if (part > 1.5) {
		// the glasses' wire: gold-steel, polished, a bright edge where it turns toward the light
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, nv), 0.0)).xyz;
		float sky = smoothstep(-0.3, 0.6, r.y);
		vec3 m = mix(rim_dark_col, rim_col, 0.35 + 0.65 * sky);
		ALBEDO = pow(clamp(m, 0.0, 1.0), vec3(2.2));
		METALLIC = 0.75;
		ROUGHNESS = 0.28;
		SPECULAR = 0.6;
		RIM = 0.0;
	} else {
	if (part < 0.5) {
		c = skin_base(rp);
		if (!neck && q.y > -0.18 && q.z > 0.02 && abs(q.x) < 0.14) {
			c = face(c, rp, rough, spec);
		}
		vec3 eq = vec3(abs(rp.x), rp.y, rp.z) - EAR;
		if (abs(rp.x) > 0.09) {
			float ear = exp(-dot(eq.yz / vec2(0.036, 0.024), eq.yz / vec2(0.036, 0.024)));
			c = mix(c, blush_col, ear * 0.16);
			c *= 1.0 - 0.22 * exp(-dot(eq.yz / vec2(0.014, 0.009), eq.yz / vec2(0.014, 0.009))) * smoothstep(0.11, 0.116, abs(rp.x));
		}
		if (!neck && q.y < -0.1) {
			c *= 1.0 - 0.16 * smoothstep(-0.225, -0.17, q.y) * smoothstep(-0.12, -0.155, q.y) * smoothstep(-0.02, 0.04, q.z);
		}
	} else {
		// the hair's shell: painted as the skin under it is (beard and scalp), so where the two cross there is no seam
		c = skin_base(rp);
	}
	{
		if (!neck) {
			// the goatee: dense, combed down, its edge fading out through a couple of millimetres of stubble
			float bsd = beard_sd(q);
			float fwb = max(fwidth(bsd), 1e-5);
			float beard = smoothstep(-0.0022 - fwb, 0.0012 + fwb, bsd);
			if (beard > 0.0) {
				float grain = n3(vec3(rp.x * 2600.0, rp.y * 700.0, rp.z * 2600.0));
				beard *= mix(0.35 + 0.75 * grain, 1.0, smoothstep(0.0, 0.0016, bsd));
				hair_a = clamp(beard, 0.0, 1.0) * 0.96;
				vec3 sc = vec3(rp.x * 1300.0, rp.y * 260.0, rp.z * 1300.0);
				float st = mix(n3(sc), 0.5, smoothstep(0.5, 1.4, length(fwidth(sc))));
				hair_c = mix(hair_dark_col, hair_col * 1.15, 0.3 + 0.55 * n3(rp * 300.0)) * (0.78 + 0.42 * st);
				hair_c = mix(hair_c, hair_light_col * 0.6, smoothstep(0.6, 0.95, st) * 0.3);
				hair_c *= 0.88 + 0.16 * smoothstep(0.0, 0.004, bsd);
			}
			// the hair on the skin (the shell over it is painted the same)
			if (q.y > -0.15) {
				vec4 h = scalp(rp, q);
				hair_c = mix(hair_c, h.rgb, h.a);
				hair_a = max(hair_a, h.a);
			}
		}
	}
	if (hair_a > 0.0) {
		vec3 hc = hair_c + hair_light_col * fuzz * 0.16;
		c = mix(c, hc, hair_a);
		rough = mix(rough, 0.85, hair_a);
		spec = mix(spec, 0.14, hair_a);
		rim = mix(rim, 0.45, hair_a);
		back = mix(back, hair_col * 0.2, hair_a);
	}
	ALBEDO = pow(clamp(c, 0.0, 1.0), vec3(2.2));
	ROUGHNESS = clamp(rough, 0.05, 1.0);
	SPECULAR = clamp(spec, 0.0, 1.0);
	BACKLIGHT = pow(clamp(back, 0.0, 1.0), vec3(2.2));
	RIM = rim;
	RIM_TINT = 0.5;
	}
}
"""
