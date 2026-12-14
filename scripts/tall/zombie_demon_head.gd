# The Zombie Demon's head, jaw, neck and ears, and his crown (zombie_demon.gd is the body, the wings and the one shader
# that paints them all). From Ted's picture (Dec 9, tools/previews/concepts/dec9/zombie.png, an idea, not a model):
# a rotting green head, glowing eyes, a grin hanging open, horns cracked with embers. Dec 13, Ted's second picture
# (.ted_notes/running/2026-12-13/x7n6uv3cne1f.png: "more similar to" it; an idea, nothing copied): the face is his
# green skin now, not a bone mask. Goofy-spooky, never gory:
#   - the head: a big gaunt skull shape (the tall skeleton's way of building one: rows of a table-shaped cranium with
#     the face's features pushed into it), all green skin: a bald scalp with a few sores, a low brow over sunken
#     sockets bruised plum round two glowing eyes (one size), sharp cheekbones over hollow cheeks, an upside-down-heart
#     nose hole, a lipless grin of big blunt crooked teeth (one missing);
#   - big pointed ears of the same green skin standing out from the sides, their tips rising;
#   - the jaw: its own rigid piece on the head bone, green skin, hanging a little open at rest (a zombie's gape) and
#     hinged under the ears (scripts/mouth_rig.gd drops it further now and then standing about): blunt lower teeth
#     (one missing), a purple tongue, and a string of green drool from the corner of the lip (goofy);
#   - the neck: the men's figure's (tall_figure_m.gd, so the torso's sheath fits round it), green skin; the shader
#     sews a ring of stitches round it (his head was sewn back on);
#   - the crown "horns_zombie": two big horns from the top of the skull, up and out, their tips hooking in toward each
#     other, ringed as they grew, embers glowing in the cracks between the rings; the left tip broken off short.
# Model space at rest (tall_kit.gd). Part ids are zombie_demon.gd's (the same numbers).
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const M = preload("res://scripts/tall/tall_figure_m.gd")

const P_SKIN := 0.0
const P_BONE := 1.0
const P_CLAW := 5.0
const P_EYE := 6.0
const P_SKULL := 7.0
const P_TOOTH := 8.0
const P_HORN := 9.0
const P_GOO := 10.0
const P_MOUTH := 12.0

# The skull is shaped in its tables' units and drawn SK times bigger about BASE (where the neck meets it).
const SK := 1.12
const BASE := Vector3(0.0, 1.99, -0.03)
const ZC := -0.008
const TOP := 2.37
# [y, half width], [y, how far the face comes forward], [y, how far the back goes back] (from ZC), [y, the face's
# narrowing below the cheekbones]
const SK_W := [[1.99, 0.0], [1.992, 0.022], [1.997, 0.044], [2.006, 0.064], [2.02, 0.082], [2.04, 0.097], [2.07, 0.11],
		[2.11, 0.127], [2.16, 0.139], [2.2, 0.144], [2.24, 0.14], [2.27, 0.131], [2.3, 0.1165], [2.32, 0.102],
		[2.335, 0.0875], [2.35, 0.0675], [2.36, 0.0485], [2.366, 0.031], [2.37, 0.0]]
const SK_ZF := [[1.99, 0.0], [1.992, 0.03], [1.997, 0.054], [2.006, 0.076], [2.02, 0.104], [2.035, 0.124], [2.06, 0.134],
		[2.1, 0.138], [2.15, 0.142], [2.2, 0.138], [2.24, 0.1341], [2.27, 0.1258], [2.3, 0.1116], [2.32, 0.0977],
		[2.335, 0.0839], [2.35, 0.0649], [2.36, 0.0466], [2.366, 0.0298], [2.37, 0.0]]
const SK_ZB := [[1.99, 0.0], [1.992, 0.03], [1.997, 0.055], [2.006, 0.078], [2.02, 0.1], [2.04, 0.118], [2.07, 0.138],
		[2.11, 0.152], [2.16, 0.162], [2.2, 0.166], [2.24, 0.1614], [2.27, 0.1505], [2.3, 0.1338], [2.32, 0.1175],
		[2.335, 0.1011], [2.35, 0.0787], [2.36, 0.0561], [2.366, 0.0362], [2.37, 0.0]]
const SK_N := [[1.99, 0.8], [2.02, 0.7], [2.05, 0.66], [2.08, 0.72], [2.11, 0.86], [2.14, 0.96], [2.17, 1.0], [2.35, 1.0]]

const SOCKET := Vector2(0.056, 2.162)     # the right socket's middle (tables); his left one is BIG times the size
const SOCKET_R := 0.036
const BIG := 1.0                       # (Dec 13: both eyes one size, as in Ted's picture)
const SOCKET_DEPTH := 0.056
const EYE_R := 0.0185
const NOSE_Y := 2.074
const TEETH_Y := 2.031
const HINGE_T := Vector3(0.0, 2.072, -0.03)
const GAPE := 0.25                    # radians the jaw hangs open at rest
const JAW_OPEN := 0.22                    # and how much further the idle mouth drops it
const FOREHEAD_Y := 2.272                 # the little skull on his forehead

static var _cache := {}


# ---------------- small tools ----------------

const HUNCH := Vector3(0.0, -0.065, 0.085)   # the whole head carried forward and down (he slouches)


# Tables -> model space: the cranium drawn narrower, flatter on top and shorter at the back (a brute's skull, not a
# round one), then SK times bigger about BASE, then hunched forward. Everything on the head goes through here.
static func xf(p: Vector3) -> Vector3:
	var q := p
	q.x *= 1.0 - 0.13 * smoothstep(2.08, 2.26, p.y)
	if q.z < ZC:
		q.z = ZC + (q.z - ZC) * (1.0 - 0.15 * smoothstep(2.06, 2.24, p.y))
	q.y -= 0.055 * smoothstep(2.17, 2.37, p.y)
	return BASE + (q - BASE) * SK + HUNCH


# How far a point of his neck (model space) is carried with the head: none at the shoulders, all of it in the skull.
static func hunch(p: Vector3) -> Vector3:
	return p + HUNCH * smoothstep(1.84, 2.0, p.y) * (1.0 - smoothstep(0.07, 0.17, absf(p.x)))


# The jaw's hinge, model space.
static func hinge() -> Vector3:
	return xf(HINGE_T)


# The skull's middle (model space): the shader's bone / skin line goes round it.
static func centre() -> Vector3:
	return xf(Vector3(0.0, 2.17, ZC))


static func g(x: float, s: float) -> float:
	return exp(-(x / s) * (x / s))


static func _sp(x: float, e: float) -> float:
	return signf(x) * pow(absf(x), e)


static func _ih(x: int, y: int, z: int) -> float:
	var h: int = x * 374761393 + y * 668265263 + z * 1274126177
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / 16777215.0


# Smooth value noise from the integer hash, 0..1 (lumps in the geometry: never the sin hash).
static func vn(p: Vector3) -> float:
	var ix := floori(p.x)
	var iy := floori(p.y)
	var iz := floori(p.z)
	var f := p - Vector3(ix, iy, iz)
	f = f * f * (Vector3(3, 3, 3) - 2.0 * f)
	var x0 := lerpf(lerpf(_ih(ix, iy, iz), _ih(ix + 1, iy, iz), f.x), lerpf(_ih(ix, iy + 1, iz), _ih(ix + 1, iy + 1, iz), f.x), f.y)
	var x1 := lerpf(lerpf(_ih(ix, iy, iz + 1), _ih(ix + 1, iy, iz + 1), f.x), lerpf(_ih(ix, iy + 1, iz + 1), _ih(ix + 1, iy + 1, iz + 1), f.x), f.y)
	return lerpf(x0, x1, f.z)


# A pointed cone (a spike, a fang, a claw) from root along pts (a curve through them), radius r0 at the root to a point;
# `sq` squashes its section (along `up`). UV.y runs root 0 .. tip 1 (the shader's tip colour).
static func cone(b, pts: Array, up: Vector3, r0: float, sides := 7, n := 8, sq := 1.0, blunt := 0.0) -> void:
	var path := K.spline(pts, n)
	var cnt := path.size()
	b.group()
	b.sweep(path, up, sides, func(i: int, j: int) -> Vector2:
		var t := float(i) / (cnt - 1)
		var a := TAU * j / sides
		var r := r0 * maxf(pow(1.0 - t, 1.1), blunt) + 0.0004
		return Vector2(cos(a) * r, sin(a) * r * sq), true)


# ---------------- the skull ----------------

# Its surface before the features, at height y and angle a round it (0 its left, PI/2 its front).
static func _skull_pt(y: float, a: float) -> Vector3:
	var w := K.curve(SK_W, y)
	var zf := K.curve(SK_ZF, y)
	var zb := K.curve(SK_ZB, y)
	var c := cos(a)
	var s := sin(a)
	var e := 2.12
	var x := _sp(c, 2.0 / e) * w
	if s > 0.0:
		x *= lerpf(1.0, K.curve(SK_N, y), s * s)
	return Vector3(x, y, _sp(s, 2.0 / e) * (zf if s > 0.0 else zb) + ZC)


# How far forward the bare face is at (x, y): found along its row.
static func _front(x: float, y: float) -> float:
	var lo := 0.0
	var hi := PI * 0.5
	for i in 24:
		var mid := (lo + hi) * 0.5
		if _skull_pt(y, mid).x > absf(x):
			lo = mid
		else:
			hi = mid
	return _skull_pt(y, (lo + hi) * 0.5).z


# The nose hole: an upside-down heart (1 inside, soft-edged), at face point (|x|, y).
static func _nose(ax: float, y: float) -> float:
	var u := (y - NOSE_Y) / 0.038
	var halfw := 0.0175 * pow(clampf(u, 0.0, 1.0), 0.55) * (1.0 - 0.35 * smoothstep(0.82, 1.05, u))
	var m := smoothstep(halfw + 0.004, halfw - 0.004, ax) * smoothstep(-0.06, 0.1, u) * smoothstep(1.1, 0.9, u)
	return m * (1.0 - smoothstep(0.75, 1.0, u) * exp(-pow(ax / 0.005, 2.0)))


# The brow's line over the socket at |x| (tables): lower toward the middle, a scowl.
static func brow_y(ax: float, big: float) -> float:
	return SOCKET.y + SOCKET_R * big * 0.9 - 0.08 * maxf(0.078 - ax, 0.0)


# The face's features carved into a point of the skull: [moved point, shade (1 lit .. 0 deep)].
static func _features(p: Vector3) -> Array:
	var fw := smoothstep(0.02, 0.075, p.z)
	var ax := absf(p.x)
	var sx := signf(p.x) if p.x != 0.0 else 1.0
	var big := BIG if p.x > 0.0 else 1.0
	var rr := SOCKET_R * big
	var shade := 1.0
	var q := p
	var yb := brow_y(ax, big)
	# the sockets: deep bowls, clipped across their tops by the brow (it overhangs them)
	var d := Vector2((ax - SOCKET.x) / rr, (p.y - SOCKET.y) / (rr * 1.04))
	var r := d.length()
	var bowl := smoothstep(1.12, 0.55, r)
	bowl = bowl * bowl * (3.0 - 2.0 * bowl)
	bowl *= smoothstep(yb + 0.006, yb - 0.008, p.y)
	q.z -= SOCKET_DEPTH * bowl * fw
	shade -= 0.72 * bowl * fw
	# the brow ridge: a heavy shelf along that line, fading out at the temples; a knot over the nose
	var ridge := exp(-pow((p.y - yb - 0.008) / 0.015, 2.0)) * smoothstep(0.15, 0.08, ax)
	q.z += 0.024 * ridge * fw
	shade -= 0.25 * exp(-pow((p.y - yb + 0.01) / 0.008, 2.0)) * smoothstep(0.15, 0.08, ax) * fw
	q.z += 0.011 * g(ax, 0.018) * g(p.y - (yb + 0.004), 0.016) * fw
	# the nose
	var nose := _nose(ax, p.y)
	q.z -= 0.022 * nose * fw
	shade -= 0.55 * nose * fw
	# cheekbones: sharp, standing out past the gaunt hollow cheeks under them
	var cheek := g(ax - 0.094, 0.026) * g(p.y - 2.106, 0.019)
	q.x += sx * 0.026 * cheek
	q.z += 0.011 * cheek * fw
	var side := smoothstep(0.08, 0.12, ax)
	q.x += sx * 0.007 * g(p.y - 2.098, 0.011) * smoothstep(-0.04, 0.02, p.z) * side
	q.x -= sx * 0.013 * g(p.y - 2.06, 0.02) * smoothstep(-0.02, 0.03, p.z) * side
	q.x -= sx * 0.008 * g(p.y - 2.17, 0.035) * g(p.z - 0.06, 0.04) * side
	# the upper jaw pushed forward a little under the nose: a snarl
	q.z += 0.012 * smoothstep(2.085, 2.045, p.y) * smoothstep(1.995, 2.025, p.y) * fw * smoothstep(0.095, 0.035, ax)
	# the mouth: inside, below the upper teeth, in shadow
	if p.y < TEETH_Y + 0.006 and p.z > 0.0:
		shade = minf(shade, lerpf(1.0, 0.2, smoothstep(TEETH_Y + 0.006, TEETH_Y - 0.008, p.y)))
	return [q, clampf(shade, 0.08, 1.0)]


# The skull's surface point (features carved) on the face at tables (x, y), and its outward normal (model space).
static func face_point(x: float, y: float) -> Array:
	var z := _front(x, y)
	var p: Vector3 = _features(Vector3(x, y, z))[0]
	var c := Vector3(0.0, 2.17, ZC)
	return [xf(p), (p - c).normalized()]


static func head_mesh() -> ArrayMesh:
	if _cache.has("head"):
		return _cache["head"]
	var b := K.Bag.new()
	b.use(K.HEAD)
	var ys := []
	var y := 1.99
	while y < TOP:
		ys.append(y)
		y += 0.0062 if (y > 2.02 and y < 2.22) else (0.003 if y < 2.0 or y > 2.361 else 0.012)
	ys.append(TOP)
	var cols := 60
	var base: int = b.v.size()
	b.group()
	for yy: float in ys:
		for j in cols:
			var u := -1.0 + 2.0 * j / cols
			var f := _features(_skull_pt(yy, PI * 0.5 + PI * signf(u) * pow(absf(u), 1.6)))
			b.paint(Color(f[1], 1.0, 1.0, 0.5), P_SKULL)
			b.add(xf(f[0] as Vector3))
	# (every quad wound the same way: the sockets' walls face every which way)
	var probe := base + (ys.size() / 2) * cols
	var back_out: bool = (b.v[probe + 1] - b.v[probe]).cross(b.v[probe + cols + 1] - b.v[probe]).dot(b.v[probe] - centre()) > 0.0
	for i in ys.size() - 1:
		for j in cols:
			var j2 := (j + 1) % cols
			var a0 := base + i * cols + j
			var a1 := base + i * cols + j2
			var a2 := base + (i + 1) * cols + j2
			var a3 := base + (i + 1) * cols + j
			if back_out:
				b.idx.append_array([a0, a2, a1, a0, a3, a2])
			else:
				b.idx.append_array([a0, a1, a2, a0, a2, a3])
	# the maw behind the teeth: dark, lit from his throat (seen when the jaw drops)
	b.paint(Color(1, 1, 1, 0.5), P_MOUTH)
	b.group()
	var mc := xf(Vector3(0.0, 2.03, 0.045))
	b.blob(mc, 8, 14, func(dd: Vector3) -> Vector3: return dd * Vector3(0.066, 0.026, 0.062) * SK)
	_teeth(b, true)
	# the eyes: an ember deep in each socket, his left one bigger
	for sx: float in [-1.0, 1.0]:
		var big := BIG if sx > 0.0 else 1.0
		b.paint(Color(1, 1, 1, 0.5), P_EYE)
		b.group()
		var ec := eye_c(sx)
		var er := EYE_R * big * SK
		b.blob(ec, 7, 12, func(dd: Vector3) -> Vector3: return dd * Vector3(er, er * 1.05, er * 0.6))
	# (Dec 13: no little forehead skull and no scalp spikes: his bald green scalp, as in Ted's picture)
	_ears(b)
	_cache["head"] = b.commit()
	return _cache["head"]


# An eye's middle (model space): deep in its socket.
static func eye_c(sx: float) -> Vector3:
	var front := _front(SOCKET.x, SOCKET.y)
	var big := BIG if sx > 0.0 else 1.0
	return xf(Vector3(SOCKET.x * sx, SOCKET.y - 0.002, front - SOCKET_DEPTH * (0.92 + 0.08 * big) + 0.013 * big))


# ---------------- the teeth ----------------
# Ted, Dec 13: "The zombie teeth need to be updated to look like the skeleton minion". The Minion's set
# (tall_skeleton_minion.gd, rebuilt Dec 10) on his own mouth, a touch bigger: six a side in each jaw (the hindmost molar left out), each its own,
# close together along the arch: incisors (flat biting edges), canines (a touch long), premolars (two cusps), molars
# (four), leaning out a little at the front. Each is rooted under a roll of his skin whose edge is scalloped round the
# teeth (the Minion's "gum line": drawn back over a tooth's middle so a band of brown root shows, coming down between
# two teeth). Ivory going brown at the neck, a cavity in one (zombie_demon.gd's shader, the Minion's colouring). One
# upper and one lower tooth missing, as before.
# [kind (0 incisor, 1 canine, 2 premolar, 3 molar), width along the arch, depth, crown length], middle out (the
# Minion's tables' sizes, times T_K).
const T_UP := [[0, 0.0118, 0.0068, 0.022], [0, 0.0098, 0.0064, 0.019], [1, 0.0102, 0.0085, 0.027], [2, 0.0094, 0.0092, 0.018],
		[2, 0.0092, 0.0092, 0.0175], [3, 0.0128, 0.0112, 0.0152]]
const T_LO := [[0, 0.0088, 0.006, 0.0185], [0, 0.0094, 0.0062, 0.0185], [1, 0.0098, 0.0078, 0.023], [2, 0.0094, 0.0084, 0.0165],
		[2, 0.0096, 0.0088, 0.0158], [3, 0.0136, 0.0108, 0.0135]]
const T_K := 1.06
const T_GAP := 0.0007
const NECK_UP := TEETH_Y + 0.006          # the upper teeth's necks (enamel meets root)
# Each kind's section along it: [height (root: metres, crown: times its length), width, depth (times its own)].
# (Five rings, eight sides at the front and six behind: the Minion's shapes for fewer triangles.)
const T_PROF := [
	[[-0.008, 0.62, 0.5], [0.3, 0.97, 0.95], [0.72, 1.0, 0.6], [0.9, 0.98, 0.38], [1.0, 0.92, 0.24]],
	[[-0.008, 0.62, 0.5], [0.3, 0.97, 0.97], [0.7, 0.78, 0.78], [0.88, 0.42, 0.45], [1.0, 0.06, 0.08]],
	[[-0.008, 0.64, 0.5], [0.3, 0.97, 0.99], [0.72, 0.99, 0.99], [0.9, 0.9, 0.9], [1.0, 0.58, 0.6]],
	[[-0.008, 0.68, 0.5], [0.3, 0.98, 0.99], [0.72, 1.0, 1.0], [0.9, 0.96, 0.95], [1.0, 0.8, 0.76]]]


# A jaw's arch (x >= 0, from the middle of the mouth out, tables): [points along the teeth's necks (their lip faces lined
# up on it: _teeth sets the thicker ones back), arc length in plan].
# The upper follows his face's surface just under the skin (as far in as it is anywhere up the roots, so none shows
# through his hollow cheeks); the lower along the front of the top of the jaw (jaw_mesh's bar, before it hangs open).
static func _arch_tab(lower: bool) -> Array:
	var key := "arch_lo" if lower else "arch_up"
	if _cache.has(key):
		return _cache[key]
	var pts := []
	if lower:
		var line := _jaw_line()
		var path := line.map(func(e: Array) -> Vector3: return e[0])
		var fr: Array = K.frames(path, Vector3.BACK)
		var mid := (line.size() - 1) / 2
		for i in range(mid, -1, -1):
			# (the top of the bar's section there, as jaw_mesh sweeps it)
			var top := Vector3(0.0, -INF, 0.0)
			for j in 48:
				var a := TAU * j / 48.0
				var q: Vector3 = (path[i] as Vector3) + (fr[i][0] as Vector3) * _sp(cos(a), 0.7) * float(line[i][1]) \
						+ (fr[i][1] as Vector3) * _sp(sin(a), 0.7) * float(line[i][2])
				if q.y > top.y:
					top = q
			pts.append(top + Vector3(0.0, 0.0012, 0.0))
	else:
		for i in 121:
			var x := 0.085 * i / 120.0
			var z := INF
			for dy: float in [0.0, 0.006, 0.012]:
				z = minf(z, (_features(Vector3(x, NECK_UP + dy, _front(x, NECK_UP + dy)))[0] as Vector3).z)
			pts.append(Vector3(x, NECK_UP, z - 0.0025))
	var cum := [0.0]
	for i in range(1, pts.size()):
		var d: Vector3 = (pts[i] as Vector3) - (pts[i - 1] as Vector3)
		cum.append(float(cum[-1]) + Vector2(d.x, d.z).length())
	_cache[key] = [pts, cum]
	return _cache[key]


# [the arch's point at arc length s, along it (away from the middle), out (the lip side)] (x >= 0).
static func _arch_at(s: float, lower: bool) -> Array:
	var t: Array = _arch_tab(lower)
	var pts: Array = t[0]
	var cum: Array = t[1]
	var i := 0
	while i < pts.size() - 2 and float(cum[i + 1]) < s:
		i += 1
	var f := clampf((s - float(cum[i])) / maxf(float(cum[i + 1]) - float(cum[i]), 1e-6), 0.0, 1.0)
	var d: Vector3 = (pts[i + 1] as Vector3) - (pts[i] as Vector3)
	var along := Vector3(d.x, 0.0, d.z).normalized()
	return [(pts[i] as Vector3).lerp(pts[i + 1], f), along, Vector3(-along.z, 0.0, along.x)]


# Each tooth's middle along its arch (arc length), middle out.
static func _tooth_s(lower: bool) -> Array:
	var out := []
	var s := T_GAP * 0.5
	for r: Array in (T_LO if lower else T_UP):
		out.append(s + float(r[1]) * T_K * 0.5)
		s += float(r[1]) * T_K + T_GAP
	return out


# How far the gum's edge stands back from the necks at arc length s (the scallops): over a tooth's middle it has drawn
# back and a band of its root shows, between two teeth it comes down nearly to the necks.
static func _edge(s: float, lower: bool) -> float:
	var ss := _tooth_s(lower)
	var rows: Array = T_LO if lower else T_UP
	var best := 0
	for i in ss.size():
		if absf(float(ss[i]) - s) < absf(float(ss[best]) - s):
			best = i
	var half := float(rows[best][1]) * T_K * 0.5 + T_GAP * 0.5
	if s > float(ss[-1]) + half:
		return 0.0024
	return 0.0006 + 0.0016 * cos(PI * 0.5 * clampf(absf(s - float(ss[best])) / half, 0.0, 1.0))


# One jaw's teeth (upper on the skull, lower on the jaw) and the roll of skin they're rooted in.
static func _teeth(b, upper: bool) -> void:
	var lower := not upper
	var rows: Array = T_LO if lower else T_UP
	var ss := _tooth_s(lower)
	for sx: float in [-1.0, 1.0]:
		for i in rows.size():
			if (upper and sx > 0.0 and i == 1) or (lower and sx < 0.0 and i == 3):
				continue          # (knocked out)
			var r: Array = rows[i]
			var kind: int = r[0]
			var a := _arch_at(float(ss[i]), lower)
			var c: Vector3 = a[0]
			var along := Vector3((a[1] as Vector3).x * sx, 0.0, (a[1] as Vector3).z)
			var out := Vector3((a[2] as Vector3).x * sx, 0.0, (a[2] as Vector3).z)
			var lean: float = [0.24, 0.12, 0.06, 0.02][kind]
			# (a little crooked: a zombie's)
			var ax := (Vector3(0.0, 1.0 if lower else -1.0, 0.0) + out * lean * (0.7 if lower else 1.0)
					+ along * 0.05 * sin(i * 2.9 + sx * 1.3)).normalized()
			var seed := float(i) / 7.0 * 0.5 + (0.5 if sx > 0.0 else 0.0)
			var cavity := upper and sx < 0.0 and i == 4
			var back := (float(r[2]) - float(rows[0][2])) * T_K * 0.5
			_tooth(b, kind, Vector3(c.x * sx, c.y, c.z) - out * back, ax, along, out, float(r[1]) * T_K, float(r[2]) * T_K,
					float(r[3]) * T_K, seed, cavity, 8 if i < 3 else 6)
	_gums(b, lower)


# One tooth: rings round its long axis from its root (in the skin) out to its tip, each its kind's section (tables in,
# drawn through xf), the tip closed. Paint: COLOR.g 0.5 at the neck .. 1 at the tip (< 0.5 the root), b its own shade,
# a a cavity.
static func _tooth(b, kind: int, neck: Vector3, ax: Vector3, md: Vector3, out: Vector3, w: float, d: float, L: float,
		seed: float, cavity: bool, sides: int) -> void:
	var e: float = [0.75, 1.0, 0.9, 0.65][kind]
	var rings := []
	var hs := []
	for pr: Array in T_PROF[kind]:
		var f: float = pr[0]
		var h := f if f <= 0.0 else f * L
		var hw := w * 0.5 * float(pr[1])
		var hd := d * 0.5 * float(pr[2])
		var ring := []
		for j in sides:
			var an := TAU * (j + 0.5) / sides
			var ca := cos(an)
			var sa := sin(an)
			var hh := h
			if f > 0.85:
				var top := smoothstep(0.85, 1.0, f)
				if kind == 3:
					hh -= 0.0026 * (1.0 - absf(sin(2.0 * an))) * top
				elif kind == 2:
					hh -= 0.0018 * (1.0 - maxf(sa, 0.0)) * top
			var bulge := 1.0 + 0.08 * maxf(sa, 0.0)
			ring.append(xf(neck + ax * hh + md * _sp(ca, e) * hw + out * _sp(sa, e) * hd * bulge))
		rings.append(ring)
		hs.append(0.5 + 0.5 * clampf(h / L, -1.0, 1.0))
	var base: int = b.v.size()
	b.paint(Color(1.0, 0.5, seed, 1.0 if cavity else 0.0), P_TOOTH)
	b.group()
	b.tube(rings, false)
	# the tip closed (the root end is buried in his skin)
	var last: Array = rings[-1]
	var tc := Vector3.ZERO
	for p: Vector3 in last:
		tc += p / sides
	var m: int = b.add(tc, Vector2(0.5, 0.5))
	var tip_out: Vector3 = tc - xf(neck)
	var rb: int = base + (rings.size() - 1) * sides
	for j in sides:
		b.tri(m, rb + j, rb + (j + 1) % sides, tip_out)
	# (each vertex's height along the tooth, for the paint: ring by ring, then the tip)
	var cc: PackedColorArray = b.col
	var nr := rings.size()
	for vi in range(base, b.v.size()):
		var k := vi - base
		var col := cc[vi]
		col.g = hs[k / sides] if k < nr * sides else hs[-1]
		cc[vi] = col
	b.col = cc


# The roll of skin along a jaw's arch that the teeth are rooted in, just proud of his face (upper) or along the top of
# his jaw (lower), its edge scalloped round the teeth (_edge): sampled over each tooth's middle and between teeth.
static func _gums(b, lower: bool) -> void:
	var rows: Array = T_LO if lower else T_UP
	var ss := _tooth_s(lower)
	var cuts := [0.0]
	for i in ss.size():
		var half := float(rows[i][1]) * T_K * 0.5
		if i > 0:
			cuts.append(float(ss[i]))
		cuts.append(float(ss[i]) + half + T_GAP * 0.5)
	cuts.append(float(cuts[-1]) + 0.005)
	var rg := 0.0028                       # the roll's half height
	var path := []
	for k in range(-(cuts.size() - 1), cuts.size()):
		var s: float = cuts[absi(k)]
		var sx := 1.0 if k >= 0 else -1.0
		var a := _arch_at(s, lower)
		var p: Vector3 = a[0]
		var out := Vector3((a[2] as Vector3).x * sx, 0.0, (a[2] as Vector3).z)
		var y := p.y + ((-_edge(s, lower) - rg) if lower else (_edge(s, lower) + rg))
		path.append(xf(Vector3(p.x * sx, y, p.z) + out * 0.001))
	var cnt := path.size()
	if lower:
		b.paint(Color(0.5, 0.5, 0.5, 0.42), P_SKIN)
	else:
		b.paint(Color(0.8, 1.0, 1.0, 0.5), P_SKULL)
	b.group()
	b.sweep(path, Vector3.UP, 5, func(i: int, j: int) -> Vector2:
		var t := absf(float(i) / (cnt - 1) * 2.0 - 1.0)
		var an := TAU * (j + 0.25) / 5.0
		var k := (1.0 - 0.5 * smoothstep(0.85, 1.0, t)) * SK
		return Vector2(cos(an) * 0.003 * k, sin(an) * rg * k))


# A little bone skull worn on his forehead, between the horns (from the picture).
static func _forehead_skull(b) -> void:
	var fp := face_point(0.0, FOREHEAD_Y)
	var at: Vector3 = fp[0]
	var n: Vector3 = fp[1]
	var up := (Vector3.UP - n * n.dot(Vector3.UP)).normalized()
	var rt := up.cross(n).normalized()
	var c := at + n * 0.004 + up * 0.002
	var k := 1.1
	b.paint(Color(1, 1, 1, 0.5), P_BONE)
	b.group()
	b.blob(c, 8, 12, func(d: Vector3) -> Vector3:
		var q := Vector3(d.x * 0.019, d.y * 0.018 if d.y > 0.0 else d.y * 0.013, d.z * 0.011) * k
		return rt * q.x + up * q.y + n * q.z)
	b.group()
	var jc := c - up * 0.016 * k + n * 0.001
	b.blob(jc, 5, 10, func(d: Vector3) -> Vector3:
		var q := Vector3(d.x * 0.012, d.y * 0.007, d.z * 0.008) * k
		return rt * q.x + up * q.y + n * q.z)
	# its sockets and nose: dark dots set into it
	b.paint(Color(1, 1, 1, 0.5), P_MOUTH)
	for sx: float in [-1.0, 1.0]:
		b.group()
		var sc := c + rt * 0.0074 * sx * k - up * 0.0015 * k + n * 0.0085 * k
		b.blob(sc, 4, 8, func(d: Vector3) -> Vector3: return (rt * d.x * 0.0052 + up * d.y * 0.0055 + n * d.z * 0.003) * k)
	b.group()
	b.blob(c - up * 0.0085 * k + n * 0.0085 * k, 3, 6, func(d: Vector3) -> Vector3: return (rt * d.x * 0.0024 + up * d.y * 0.003 + n * d.z * 0.002) * k)


# Three small bone spikes each side of his scalp, behind the horns, raking back.
static func _scalp_spikes(b) -> void:
	b.paint(Color(1, 1, 1, 0.5), P_BONE)
	for sx: float in [-1.0, 1.0]:
		for k in 3:
			var yy := 2.315 - 0.04 * k
			# (round the back: the angle from his front toward his side)
			var th := 1.95 + 0.34 * k
			var p := _skull_pt(yy, PI * 0.5 - th) if sx > 0.0 else _skull_pt(yy, PI * 0.5 + th)
			var c := Vector3(0.0, 2.17, ZC)
			var n := (p - c).normalized()
			var dir := (n + Vector3(0.0, 0.55, -0.45)).normalized()
			var len := 0.045 - 0.008 * k
			var root := xf(p - n * 0.006)
			cone(b, [root, root + dir * len * 0.55 + Vector3(0, 0.003, 0), root + dir * len + Vector3(0, -0.004, -0.004)], Vector3.UP,
					0.0115 - 0.0015 * k, 7, 6)


# Big pointed ears of his green skin standing out from the sides of his head, their tips rising (Dec 13, Ted's
# picture: they were swept back), cupped toward the front.
static func _ears(b) -> void:
	for sx: float in [-1.0, 1.0]:
		var root := xf(_skull_pt(2.13, PI * 0.5 - 1.62) if sx > 0.0 else _skull_pt(2.13, PI * 0.5 + 1.62))
		root += Vector3(-0.006 * sx, 0.0, 0.0)
		var pts := [root, root + Vector3(0.055 * sx, 0.01, -0.01), root + Vector3(0.105 * sx, 0.032, -0.02),
				root + Vector3(0.15 * sx, 0.066, -0.03)]
		var path := K.spline(pts, 16)
		var cnt := path.size()
		var face := Vector3(0.2 * sx, 0.0, 1.0).normalized()
		b.paint(Color(0.5, 0.5, 0.5, 0.42), P_SKIN)
		b.group()
		b.sweep(path, face, 10, func(i: int, j: int) -> Vector2:
			var t := float(i) / (cnt - 1)
			var a := TAU * j / 10.0
			var w := 0.042 * pow(1.0 - t, 0.75) * (0.55 + 0.45 * smoothstep(0.0, 0.2, t)) + 0.0012
			var th := 0.0075 * (1.0 - 0.6 * t) + 0.0012
			var cup := -0.009 * (1.0 - t) * (1.0 - cos(a) * cos(a))
			return Vector2(cos(a) * w, sin(a) * th + cup), true)


# His head's points in head-bone space (horns and halos sit on it): the cranium.
static func hull() -> PackedVector3Array:
	if _cache.has("hull"):
		return _cache["hull"]
	var out := PackedVector3Array()
	var to_bone := K.space("head")
	for i in 6:
		var y := lerpf(2.12, TOP, float(i) / 5.0)
		for j in 24:
			out.append(to_bone * xf(_skull_pt(y, TAU * j / 24.0)))
	out.append(to_bone * xf(Vector3(0.0, TOP, ZC)))
	_cache["hull"] = out
	return out


# ---------------- the jaw ----------------

static func _gape(p: Vector3) -> Vector3:
	var h := hinge()
	var q := p - h
	var c := cos(GAPE)
	var s := sin(GAPE)
	return h + Vector3(q.x, q.y * c - q.z * s, q.y * s + q.z * c)


# The jaw's bar: its centreline (one side, hinge to chin, tables, before it hangs open) and its half height along it
# (0 at the hinges .. 1 at the chin).
const JAW_HALF := [Vector3(0.081, 2.074, -0.024), Vector3(0.087, 2.05, -0.016), Vector3(0.088, 2.026, -0.002),
		Vector3(0.084, 2.003, 0.042), Vector3(0.07, 1.99, 0.086), Vector3(0.042, 1.982, 0.106), Vector3(0.0, 1.978, 0.112)]
const JAW_TH := [[0.0, 0.016], [0.3, 0.015], [0.6, 0.013], [0.85, 0.011], [1.0, 0.0105]]
const JAW_H := [[0.0, 0.026], [0.25, 0.025], [0.55, 0.026], [0.7, 0.028], [0.85, 0.026], [0.95, 0.021], [1.0, 0.017]]


# The bar's control points, hinge to hinge (tables).
static func _jaw_pts() -> Array:
	var pts := []
	for p: Vector3 in JAW_HALF:
		pts.append(Vector3(p.x, p.y, p.z + ZC))
	for i in range(JAW_HALF.size() - 2, -1, -1):
		var p: Vector3 = JAW_HALF[i]
		pts.append(Vector3(-p.x, p.y, p.z + ZC))
	return pts


# Its centreline as jaw_mesh sweeps it (tables), each sample [point, the section's half sizes there].
static func _jaw_line() -> Array:
	var path := K.spline(_jaw_pts(), 44)
	var cnt := path.size()
	var out := []
	for i in cnt:
		var t := absf(float(i) / (cnt - 1) * 2.0 - 1.0)
		out.append([path[i], K.curve(JAW_TH, t), K.curve(JAW_H, t)])
	return out


static func jaw_mesh() -> ArrayMesh:
	if _cache.has("jaw"):
		return _cache["jaw"]
	var b := K.Bag.new()
	b.use(["head"])
	b.paint(Color(0.5, 0.5, 0.5, 0.42), P_SKIN)    # (Dec 13: his green skin, the face no longer a bone mask)
	var pts := []
	for p: Vector3 in _jaw_pts():
		pts.append(xf(p))
	var path := K.spline(pts, 44)
	var cnt := path.size()
	b.group()
	b.sweep(path, Vector3.BACK, 10, func(i: int, j: int) -> Vector2:
		var t := absf(float(i) / (cnt - 1) * 2.0 - 1.0)
		var a := TAU * j / 10.0
		var th := K.curve(JAW_TH, t)
		var h := K.curve(JAW_H, t)
		return Vector2(_sp(cos(a), 0.7) * th, _sp(sin(a), 0.7) * h) * SK)
	for sx: float in [-1.0, 1.0]:
		b.group()
		var kc := xf(Vector3(0.081 * sx, 2.075, -0.024 + ZC))
		b.blob(kc, 6, 8, func(d: Vector3) -> Vector3: return d * Vector3(0.012, 0.01, 0.015) * SK)
	_teeth(b, false)
	# the floor of his mouth: dark, filling the jaw's bowl
	b.paint(Color(1, 1, 1, 0.5), P_MOUTH)
	b.group()
	var fc := xf(Vector3(0.0, 2.004, 0.036 + ZC))
	b.blob(fc, 7, 12, func(d: Vector3) -> Vector3: return d * Vector3(0.068, 0.021, 0.062) * SK)
	# the tongue: lying in the jaw's bowl
	b.paint(Color(1, 1, 1, 0.9), P_MOUTH)
	b.group()
	var tc := xf(Vector3(0.0, 1.998, 0.05 + ZC))
	b.blob(tc, 7, 12, func(d: Vector3) -> Vector3:
		var q := d * Vector3(0.042, 0.011, 0.052) * SK
		q.y += 0.006 * (1.0 - d.x * d.x) * maxf(d.y, 0.0) * SK
		return q)
	# a string of green drool from his lip, left of the chin, a drop at its end (goofy)
	var lip := xf(Vector3(0.036, 1.97, 0.112 + ZC))
	var dpath := [lip, lip + Vector3(0.002, -0.022, 0.004), lip + Vector3(0.0, -0.045, 0.006), lip + Vector3(0.003, -0.062, 0.005)]
	var dp := K.spline(dpath, 12)
	var dn := dp.size()
	b.paint(Color(1, 1, 1, 0.5), P_GOO)
	b.group()
	b.sweep(dp, Vector3.BACK, 6, func(i: int, j: int) -> Vector2:
		var t := float(i) / (dn - 1)
		var a := TAU * j / 6.0
		var r := lerpf(0.0052, 0.0021, smoothstep(0.0, 0.5, t)) + 0.0008 * sin(t * 18.0)
		return Vector2(cos(a), sin(a)) * r, true)
	b.group()
	var drop: Vector3 = dp[dn - 1] + Vector3(0.0, -0.007, 0.0)
	b.blob(drop, 6, 9, func(d: Vector3) -> Vector3:
		var r := 0.0068 * (1.0 - 0.45 * smoothstep(-0.2, 1.0, d.y))
		return Vector3(d.x * r, d.y * 0.0085, d.z * r))
	# hung open a little at rest
	for i in b.v.size():
		b.v[i] = _gape(b.v[i])
	_cache["jaw"] = b.commit_rigid()
	return _cache["jaw"]


# ---------------- the neck ----------------

static func neck_mesh() -> ArrayMesh:
	if _cache.has("neck"):
		return _cache["neck"]
	var b := K.Bag.new()
	b.use(M.rule())
	b.paint(Color(0.5, 0.5, 0.5, 0.5), P_SKIN)
	b.group()
	M.neck(b, 2.06)
	for i in b.v.size():
		b.v[i] = hunch(b.v[i])
	var m := M.true_normals(b, b.commit())
	_cache["neck"] = m
	return m


# ---------------- the crown: ember-cracked horns ----------------

# Two big horns from the top of the skull, out and up, their tips hooking in toward each other; ringed as they grew,
# the shader's embers glowing in the cracks between the rings. His left one is broken off short (the break glows).
# Built for his head and fitted to whatever head the hull describes (scaled to its width, set on its top).
static func crown(hull_pts: PackedVector3Array, mat: Material) -> Node3D:
	var n := Node3D.new()
	n.name = "ZombieHorns"
	var mi := MeshInstance3D.new()
	mi.name = "Horns"
	mi.mesh = horn_mesh()
	mi.material_override = mat
	var own := hull()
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
	var k := hs / hs0 if hs0 > 0.0 and hs > 0.0 else 1.0
	mi.scale = Vector3.ONE * k
	mi.position = Vector3(0, top - top0 * k, 0) if top > -INF else Vector3.ZERO
	n.add_child(mi)
	return n


static func horn_mesh() -> ArrayMesh:
	if _cache.has("horns"):
		return _cache["horns"]
	var b := K.Bag.new()
	b.use(K.HEAD)
	var to_bone := K.space("head")
	for sx: float in [-1.0, 1.0]:
		var rel := [Vector3(0.062, 2.285, 0.012), Vector3(0.118, 2.322, 0.0), Vector3(0.17, 2.38, -0.016),
				Vector3(0.198, 2.46, -0.02), Vector3(0.196, 2.545, -0.004), Vector3(0.168, 2.615, 0.026),
				Vector3(0.124, 2.655, 0.052)]
		var broken := sx > 0.0
		var cut := 0.74 if broken else 1.0      # (his left one ends here, broken)
		var pts := []
		for q: Vector3 in rel:
			pts.append(to_bone * xf(Vector3(q.x * sx, q.y, q.z)))
		var path := K.spline(pts, 54)
		var keep := int(round((path.size() - 1) * cut)) + 1
		path = path.slice(0, keep)
		var cnt := path.size()
		b.paint(Color(1, 1, 1, 0.0 if broken else 0.5), P_HORN)
		b.group()
		b.sweep(path, to_bone.basis * Vector3.BACK, 12, func(i: int, j: int) -> Vector2:
			var t := float(i) / (cnt - 1) * cut
			var a := TAU * j / 12.0
			var r := lerpf(0.044, 0.0035, pow(t, 0.85)) * SK
			if broken:
				r = maxf(r, 0.0105 * SK) * (1.0 - 0.18 * smoothstep(0.96, 1.0, float(i) / (cnt - 1)))
			# the rings it grew in: a ridge every few centimetres, sharper toward the root
			var ring := 0.06 * pow(absf(sin(t * 46.0)), 0.5) * (1.0 - 0.7 * t)
			var flat := 1.0 - 0.12 * maxf(0.0, cos(a))
			return Vector2(cos(a) * flat, sin(a)) * r * (1.0 + ring), true)
	_cache["horns"] = b.commit_rigid()
	return _cache["horns"]
