# The Trash-Talk Imp (demon; Dec 13): the in-game half of the sysadmin pair (his angel is sysop_seraph.gd), a
# pro-gamer imp who wins and lets you know it. An ORIGINAL design, a nod through theme and general traits only (tall,
# lean, wavy short blonde hair, a chin strap and goatee): no real face is modelled, no real team, brand or logo. On the
# shared men's figure (tall_figure_m.gd, M), so his head, upper and lower mix with every other man's; drawn at 60% like
# every demon:
#   - his head (sysop_head.gd, "smug"): an imp's warm red skin, golden eyes, pointed ears, one corner of his mouth
#     hitched well up; a gaming headset over his hair (a padded band, closed cups with a slow rainbow ring round each,
#     a boom mic swung down to the corner of his grin);
#   - an esports jersey: near black, a sash in a magenta-violet-cyan fade across his chest from his left shoulder to his
#     right hip, a made-up crest (a shield with a pitchfork) on his right chest, magenta collar and cuffs, a flame patch
#     on each sleeve, and across his back in big letters "GG" over "EZ" (SHADER draws the letters as strokes);
#   - a gold rope chain with a little trophy cup hanging on his chest (first place, obviously); magenta sweatbands;
#   - black joggers, a slow rainbow stripe down the outside of each leg, ribbed cuffs into white high-top sneakers
#     (black toe and heel, laces, a glowing rainbow strip round the midsole);
#   - his crown (gloat_horns.gd, "horns_gloat"): two short glossy horns up through his headset's band, each from a
#     ring of rainbow light;
#   - wings: demon_wings.gd's mesh with his own skins: a dark violet membrane with a fine hex mesh in it and a strip of
#     rainbow light along the trailing edge, carbon-weave bones, magenta claws.
# Every rainbow is the same slow hue cycle (one turn in 12 s or more): colour moving, never brightness flashing.
# Model space at rest (tall_kit.gd), skinned by K's Bag; the geometry helpers are sysop_seraph.gd's (SS).
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const M = preload("res://scripts/tall/tall_figure_m.gd")
const H = preload("res://scripts/tall/sysop_head.gd")
const SS = preload("res://scripts/tall/sysop_seraph.gd")
const HORNS = preload("res://scripts/tall/gloat_horns.gd")
const DemonWings = preload("res://scripts/demon_wings.gd")
const DT = preload("res://scripts/tall/demon_tail.gd")

const NAME := "GloatImp"
const LABEL := "Trash-Talk Imp"
const ROLE := "demon"
const CROWN := "horns_gloat"
const CROWN_LABEL := "Headset horns"
const PALETTE := {
	"skin": "#c9503f",
	"jersey": "#19131f", "jersey_side": "#3a1232", "magenta": "#ff2aa6", "violet": "#8a3cff", "cyan": "#22d8ff",
	"white": "#f6f2fa", "gold": "#f2c13a", "gold_dark": "#9a6a12",
	"jogger": "#17151a", "rib": "#2a2630", "shoe": "#f5f3f7", "shoe_black": "#1b181e", "sole": "#ece8f0",
	"shell": "#141218", "cushion": "#2c2832",
}

const P_SKIN := 0.0
const P_JERSEY := 1.0      # COLOR.a: 1 the torso, 0.6 an arm, 0.3 a sleeve's hem, 0.5 the collar, 0.2 the jersey's hem
const P_JOGGER := 2.0      # UV.x round the leg (0.25 his outside)
const P_SHOE := 3.0        # COLOR.a: 1 the upper, 0.5 the sole
const P_GOLD := 4.0        # COLOR.a: 1 the trophy, 0.5 the rope chain (UV.y along)
const P_BAND := 5.0        # a sweatband
const P_SHELL := 6.0       # the headset's hard parts (and the mic's foam)
const P_CUSHION := 7.0
const P_RGB := 8.0         # a ring of rainbow light (UV.x round it)

const SLEEVE_X := 0.43

static var _cache := {}

# Sara, Dec 13: "All demons should have tails." A thin devil's tail in his own red skin, out over the joggers'
# waistband, swinging down and round with a dark violet spade on the end (his wings' violet, darker).
const DEMON_TAIL := {
	"pts": [Vector3(0, 1.2, -0.105), Vector3(0, 1.185, -0.19), Vector3(-0.02, 1.12, -0.26), Vector3(-0.06, 1.0, -0.305), Vector3(-0.11, 0.885, -0.315), Vector3(-0.17, 0.81, -0.29), Vector3(-0.22, 0.815, -0.25), Vector3(-0.245, 0.875, -0.225)],
	"r": [[0.0, 0.024], [0.3, 0.016], [1.0, 0.009]],
	"sides": 8,
	"n": 40,
	"part": DT.P_GLOSS,
	"col": "#c9503f",
	"col2": "#b23e30",
	"tip": ["spade", 1.5, "#3a1a5a", DT.P_GLOSS],
	"swish": 1.0,
	"stiff": 1.0,
}


# ================================================================ the pieces Characters asks for

static func add(sk: Skeleton3D, slot: String, role: String, skin_hex: String) -> void:
	var skin: String = skin_hex if skin_hex != "" else str(PALETTE["skin"])
	var tail := DT.Sway.ensure_bones(sk)   # (before the first K.put makes the skin)
	match slot:
		"head":
			var pal := H.IMP.duplicate()
			if skin_hex != "":
				pal["skin"] = skin_hex
			H.add(sk, role, pal, "smug")
			K.put(sk, "Gloat_Headset", _headset_mesh(), material(skin))
		"upper":
			K.put(sk, "Gloat_Body", _body_mesh(), material(skin))
			K.put(sk, "Gloat_Gear", _gear_mesh(), material(skin))
		"lower":
			K.put(sk, "Gloat_Legs", _legs_mesh(), material(skin))
			DT.put(sk, "Gloat_Tail", DEMON_TAIL if skin_hex == "" else DEMON_TAIL.merged({"col": skin, "col2": skin}, true), tail)


static func hull() -> PackedVector3Array:
	return H.hull("smug")


static func crown(hull_pts: PackedVector3Array) -> Node3D:
	return HORNS.crown(hull_pts)


# ================================================================ the headset

const CUP := Vector3(0.131, -0.024, -0.026)      # a cup's inner face, from HEAD_C (his left; mirrored)
const BAND_Z := -0.026


static func _headset_mesh() -> ArrayMesh:
	if _cache.has("headset"):
		return _cache["headset"]
	H.hull("smug")
	var b := K.Bag.new()
	b.use(K.HEAD)
	var dc := H.HEAD_C
	for s: float in [-1.0, 1.0]:
		var c := dc + Vector3(CUP.x * s, CUP.y, CUP.z)
		var ax := Vector3(s, 0, 0)
		b.paint(Color(1, 1, 1, 1), P_CUSHION)
		b.group()
		SS._lathe(b, c - ax * 0.004, ax, Vector3.UP, [[0.0, 0.0], [0.027, 0.0], [0.034, 0.002], [0.038, 0.007], [0.039, 0.013], [0.037, 0.017]], 24)
		b.paint(Color(1, 1, 1, 1), P_SHELL)
		b.group()
		SS._lathe(b, c + ax * 0.012, ax, Vector3.UP, [[0.0414, 0.0], [0.043, 0.006], [0.042, 0.015], [0.037, 0.021], [0.03, 0.0235],
				[0.0, 0.0245]], 24)
		# the light ring round the cup's outer face
		b.paint(Color(1, 1, 1, 1), P_RGB)
		_ring(b, c + ax * 0.0345, ax, 0.031, 0.0032, 28, 6)
		# the yoke up to the band
		b.paint(Color(1, 1, 1, 1), P_SHELL)
		b.group()
		b.round_tube(K.spline([c + ax * 0.016 + Vector3.UP * 0.034, c + ax * 0.018 + Vector3.UP * 0.05, c + ax * 0.014 + Vector3.UP * 0.066], 6),
				Vector3.FORWARD, 8, func(_t: float) -> float: return 0.0048)
	# the band: over the hair from one yoke to the other, padded underneath
	var pts := []
	for k in 25:
		var th := lerpf(-1.18, 1.18, float(k) / 24.0)
		var d := Vector3(sin(th), cos(th), BAND_Z * 2.0).normalized()
		var r := maxf((H._cap_r(d)).length(), (H._head_r(d)).length()) + 0.009
		pts.append(dc + d * r)
	var ends := []
	for s: float in [-1.0, 1.0]:
		ends.append(dc + Vector3(CUP.x * s + 0.014 * s, CUP.y + 0.066, CUP.z))
	pts.insert(0, ends[0])
	pts.append(ends[1])
	var path := K.spline(pts, 40)
	var cnt := path.size()
	b.paint(Color(1, 1, 1, 1), P_SHELL)
	b.group()
	b.sweep(path, Vector3.UP, 10, func(i: int, j: int) -> Vector2:
		var a := TAU * j / 10.0
		var t := float(i) / (cnt - 1)
		var w := 0.012 * (1.0 - 0.2 * absf(2.0 * t - 1.0))
		return Vector2(cos(a) * w, sin(a) * 0.0042))
	# the boom mic: from the left cup forward and down to the corner of his grin, a foam ball on its end
	var c0 := dc + Vector3(CUP.x + 0.02, CUP.y - 0.012, CUP.z + 0.03)
	var tip_dir := Vector3(0.3, -0.42, 0.86).normalized()
	var tip := H.surface(tip_dir) + tip_dir * 0.022 + Vector3(0.006, 0.0, 0.0)
	var boom := K.spline([c0, c0 + Vector3(0.002, -0.012, 0.04), dc + Vector3(0.1, -0.08, 0.1), tip], 16)
	b.group()
	b.round_tube(boom, Vector3.UP, 6, func(_t: float) -> float: return 0.0026)
	b.paint(Color(1, 1, 1, 0.5), P_SHELL)
	SS._ellipsoid(b, tip, Basis(), Vector3(0.0085, 0.0085, 0.0085), 6, 10)
	_cache["headset"] = b.commit()
	return _cache["headset"]


# A ring round c facing `ax` (UV.x round it 0..1 for the rainbow).
static func _ring(b, c: Vector3, ax: Vector3, R: float, r: float, n: int, m: int) -> void:
	var nn := ax.normalized()
	var xa := nn.cross(Vector3.UP if absf(nn.y) < 0.9 else Vector3.RIGHT).normalized()
	var ya := nn.cross(xa)
	var rows := []
	var uvs := []
	for i in n + 1:
		var a := TAU * float(i) / n
		var q := c + (xa * cos(a) + ya * sin(a)) * R
		var dd := (q - c).normalized()
		var row := []
		var urow := []
		for j in m:
			var bb := TAU * float(j) / m
			row.append(q + dd * cos(bb) * r + nn * sin(bb) * r)
			urow.append(Vector2(float(i) / n, float(j) / m))
		rows.append(row)
		uvs.append(urow)
	b.group()
	b.grid(rows, func(p: Vector3) -> Vector3:
		var f := p - c
		var fp := f - nn * f.dot(nn)
		return p - (c + fp.normalized() * R), false, uvs)


# ================================================================ the body: jersey (the torso), arms, hands

static func _body_mesh() -> ArrayMesh:
	if _cache.has("body"):
		return _cache["body"]
	var b := K.Bag.new()
	b.use(M.rule())
	b.paint(Color(1, 1, 1, 1), P_JERSEY)
	M.torso(b, 48, 1.0)
	for side: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(1, 1, 1, 0.6), P_JERSEY)
		M.arm(b, side)
		b.group()
		b.paint(Color(1, 1, 1, 1), P_SKIN)
		M.hand(b, side)
	_cache["body"] = M.true_normals(b, b.commit())
	return _cache["body"]


# ================================================================ the gear: collar, hems, chain and trophy, sweatbands

static func _gear_mesh() -> ArrayMesh:
	if _cache.has("gear"):
		return _cache["gear"]
	var b := K.Bag.new()
	b.use(M.rule())
	# the crew collar: a rib round the neck's foot
	b.paint(Color(1, 1, 1, 0.5), P_JERSEY)
	var rows := []
	for e: Array in [[1.858, -0.002], [1.862, 0.004], [1.884, 0.0055], [1.893, 0.003], [1.895, -0.001]]:
		var row := []
		for j in 48:
			row.append(SS.neck_at(float(e[0]), float(e[1]), TAU * j / 48.0))
		rows.append(row)
	b.group()
	b.tube(rows, false)
	# the jersey's hem, hanging loose over the joggers' waist
	b.paint(Color(1, 1, 1, 0.2), P_JERSEY)
	SS._band(b, [[1.0, -0.002], [1.004, 0.007], [1.03, 0.007], [1.034, -0.001]], 48)
	for side: float in [-1.0, 1.0]:
		# the short sleeves' hems
		b.paint(Color(1, 1, 1, 0.3), P_JERSEY)
		SS._arm_ring(b, side, [[SLEEVE_X - 0.03, -0.002], [SLEEVE_X - 0.026, 0.006], [SLEEVE_X - 0.004, 0.007], [SLEEVE_X, 0.003],
				[SLEEVE_X + 0.002, -0.002]], 22)
		# sweatbands
		b.paint(Color(1, 1, 1, 1), P_BAND)
		SS._arm_ring(b, side, [[0.885, -0.002], [0.889, 0.0065], [0.94, 0.0068], [0.944, -0.002]], 20)
	# the gold rope chain: round the back of his neck and down his chest to the trophy
	var pts := []
	for k in 2:
		var s := 1.0 if k == 0 else -1.0
		var seq := [M.torso_front(1.6, 0.004 * s, 0.009), M.torso_front(1.66, 0.03 * s, 0.007), M.torso_front(1.74, 0.056 * s, 0.006),
				M.torso_front(1.82, 0.074 * s, 0.0055), SS.neck_at(1.875, 0.014, 0.9 * s), SS.neck_at(1.885, 0.012, 1.7 * s),
				SS.neck_at(1.884, 0.012, 2.45 * s)]
		if k == 1:
			seq.reverse()
		pts.append_array(seq)
	pts.insert(7, SS.neck_at(1.884, 0.012, PI))
	var path := K.spline(pts, 90)
	b.paint(Color(1, 1, 1, 0.5), P_GOLD)
	b.group()
	var cnt := path.size()
	var fr: Array = K.frames(path, Vector3.FORWARD)
	var rings := []
	var u2s := []
	var along := 0.0
	for i in cnt:
		if i > 0:
			along += ((path[i] as Vector3) - (path[i - 1] as Vector3)).length()
		var ring := []
		for j in 7:
			var a := TAU * j / 7.0
			ring.append((path[i] as Vector3) + ((fr[i][0] as Vector3) * cos(a) + (fr[i][1] as Vector3) * sin(a)) * 0.0034)
		rings.append(ring)
		u2s.append(Vector2(along, 0.0))
	var base: int = b.v.size()
	for i in cnt:
		for j in 7:
			b.add(rings[i][j], Vector2(float(j) / 7.0, float(u2s[i].x)))
	for i in cnt - 1:
		for j in 7:
			var j2 := (j + 1) % 7
			var o: Vector3 = ((rings[i][j] as Vector3) + (rings[i][j2] as Vector3)) * 0.5 - (path[i] as Vector3)
			b.tri(base + i * 7 + j, base + i * 7 + j2, base + (i + 1) * 7 + j2, o)
			b.tri(base + i * 7 + j, base + (i + 1) * 7 + j2, base + (i + 1) * 7 + j, o)
	# the trophy: a little cup on a stem and a stepped foot, two handles, hanging from the chain's clasp
	var ty := 1.545
	var tn := M.torso_normal(ty, M.front_a(ty, 0.0), 1.0)
	var tc := M.torso_front(ty, 0.0, 0.026)
	var up := (Vector3.UP - tn * Vector3.UP.dot(tn) * 0.5).normalized()
	b.paint(Color(1, 1, 1, 1), P_GOLD)
	b.group()
	SS._lathe(b, tc - up * 0.03, up, Vector3.RIGHT, [[0.0, 0.0], [0.016, 0.0], [0.016, 0.005], [0.012, 0.007], [0.012, 0.01],
			[0.0045, 0.013], [0.0035, 0.024], [0.0055, 0.028], [0.013, 0.032], [0.019, 0.04], [0.021, 0.05], [0.0215, 0.056],
			[0.019, 0.057], [0.0, 0.0565]], 20)
	for s: float in [-1.0, 1.0]:
		var hc := tc - up * 0.03 + up * 0.046 + Vector3.RIGHT * s * 0.022
		SS._torus(b, hc, tn, 0.0085, 0.0022, 14, 5)
	# the clasp from the chain down to the cup's rim
	SS._torus(b, tc - up * 0.03 + up * 0.064, Vector3.RIGHT, 0.006, 0.0018, 12, 5)
	_cache["gear"] = b.commit()
	return _cache["gear"]


# ================================================================ the legs: joggers and high-tops

const JOG := [[1.2, 0.0], [1.06, 0.0], [0.95, 0.106], [0.78, 0.104], [0.6, 0.09], [0.42, 0.078], [0.28, 0.058], [0.2, 0.046],
		[0.15, 0.04]]


static func _legs_mesh() -> ArrayMesh:
	if _cache.has("legs"):
		return _cache["legs"]
	var b := K.Bag.new()
	b.use(M.rule())
	for side: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(1, 1, 1, 1), P_JOGGER)
		var rings := []
		for y: float in M.leg_ys(M.LEG_TOP, 0.21):
			rings.append(SS._trouser_ring(side, y, 24, 0.0, JOG, 0.008))
		# the ribbed cuff, gathered in round the ankle and down into the high-top
		for y: float in [0.2, 0.185, 0.17, 0.15]:
			rings.append(SS._trouser_ring(side, y, 24, 0.0, JOG, 0.0055 if y < 0.19 else 0.007))
		b.tube(rings, true)
		SS._sneaker(b, side, true)
	_cache["legs"] = b.commit()
	return _cache["legs"]


# ================================================================ his wings: demon_wings.gd's mesh, his own skins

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
			sh.code = code.replace("$COMMON", COMMON)
			var m := ShaderMaterial.new()
			m.shader = sh
			out.append(m)
		_cache["wing_mats"] = out
	return _cache["wing_mats"]


const COMMON := """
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
// the shared rainbow (the Prismatic pair's): a hue 0..1 to a colour
vec3 hue(float h) { return clamp(abs(fract(h + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); }
vec3 L(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }
"""

# The membrane: dark violet, a fine hexagonal mesh pressed into it, a strip of rainbow light along the trailing edge.
const WING_SKIN := """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley;
const vec3 SKIN = vec3(0.17, 0.08, 0.24);
const vec3 DARK = vec3(0.05, 0.03, 0.08);
const vec3 THROUGH = vec3(0.5, 0.12, 0.6);
varying vec2 pv;
varying float thin;
void vertex() {
	pv = UV;
	thin = COLOR.r;
}
$COMMON
void fragment() {
	float across = fract(pv.y);
	float panel = floor(pv.y);
	vec3 c = mix(DARK, SKIN, smoothstep(0.0, 0.4, thin)) * (0.85 + 0.25 * n3(vec3(pv.x * 9.0, across * 7.0, panel * 3.0)));
	// the hex mesh (faded out where it would shimmer)
	vec2 q = vec2(pv.x * 26.0, across * 16.0 + panel * 5.0);
	vec2 r = vec2(1.0, 1.732);
	vec2 a = mod(q, r) - r * 0.5;
	vec2 bq = mod(q - r * 0.5, r) - r * 0.5;
	vec2 g = dot(a, a) < dot(bq, bq) ? a : bq;
	float hexd = 0.5 - max(abs(g.x), dot(abs(g), normalize(vec2(1.0, 1.732))));
	float fw = fwidth(hexd);
	float mesh = (1.0 - smoothstep(0.04 - fw, 0.04 + fw, hexd)) * (1.0 - smoothstep(0.05, 0.2, fw));
	c *= 1.0 - 0.35 * mesh * smoothstep(0.1, 0.4, thin);
	// the rainbow strip along the trailing edge, its colours drifting along it (one turn in 14 s)
	float strip = smoothstep(0.945, 0.965, pv.x);
	vec3 rgb = hue(fract(across * 0.5 + panel * 0.17 - TIME * 0.07));
	c = mix(c, rgb * 0.5, strip);
	ALBEDO = L(c);
	ROUGHNESS = 0.55;
	SPECULAR = 0.4;
	BACKLIGHT = L(THROUGH) * thin * 0.5;
	EMISSION = L(rgb) * strip * 0.6;
}
"""

# The bones: carbon weave, glossy; the claws (the mesh's pale ones) magenta.
const WING_BONE := """
shader_type spatial;
render_mode diffuse_burley;
varying vec3 lp;
varying vec4 vc;
void vertex() {
	lp = VERTEX;
	vc = COLOR;
}
$COMMON
void fragment() {
	vec3 c;
	float rough;
	if (vc.r > 0.4) {
		c = vec3(1.0, 0.16, 0.65);
		rough = 0.25;
	} else {
		vec2 w = vec2(lp.x + lp.z, lp.y - lp.z) * 110.0;
		vec2 cell = floor(w);
		float chk = mod(cell.x + cell.y, 2.0);
		float t = chk > 0.5 ? fract(w.x) : fract(w.y);
		float weave = 0.5 + 0.5 * sin(t * 3.1416);
		weave = mix(weave, 0.6, smoothstep(0.3, 1.0, length(fwidth(w))));
		c = vec3(0.07, 0.065, 0.08) * (0.7 + 0.6 * weave);
		rough = 0.3;
	}
	ALBEDO = L(c);
	ROUGHNESS = rough;
	SPECULAR = 0.55;
}
"""


# ================================================================ the material

static func material(skin: String) -> ShaderMaterial:
	# (a Color sent to a vec3 uniform arrives linearised: send it as seen, the shader turns it linear once)
	var params := {"skin_col": Color(skin).linear_to_srgb()}
	for k in PALETTE:
		if k != "skin":
			params[k + "_col"] = Color(PALETTE[k]).linear_to_srgb()
	return K.material("gloat_body", "shader_type spatial;\nrender_mode diffuse_burley, cull_disabled;\n" + SHADER.replace("$COMMON", COMMON), params)


const SHADER := """
uniform vec3 skin_col;
uniform vec3 jersey_col; uniform vec3 jersey_side_col; uniform vec3 magenta_col; uniform vec3 violet_col; uniform vec3 cyan_col;
uniform vec3 white_col; uniform vec3 gold_col; uniform vec3 gold_dark_col;
uniform vec3 jogger_col; uniform vec3 rib_col; uniform vec3 shoe_col; uniform vec3 shoe_black_col; uniform vec3 sole_col;
uniform vec3 shell_col; uniform vec3 cushion_col;
varying vec3 rp;
varying float part;
varying vec4 vc;

void vertex() {
	rp = CUSTOM0.xyz;
	part = CUSTOM0.w;
	vc = COLOR;
}
$COMMON
float aa(float d) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(-fw, fw, d); }
float lin(float d, float w) { float fw = max(fwidth(d), 1e-5); return 1.0 - smoothstep(w - fw, w + fw, abs(d)); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * h); }

// block letters as strokes in a unit cell (x 0..1, y 0..1 up): the distance to the nearest stroke's middle
float glyph_g(vec2 p) {
	float d = seg(p, vec2(0.9, 1.0), vec2(0.1, 1.0));
	d = min(d, seg(p, vec2(0.1, 1.0), vec2(0.1, 0.0)));
	d = min(d, seg(p, vec2(0.1, 0.0), vec2(0.9, 0.0)));
	d = min(d, seg(p, vec2(0.9, 0.0), vec2(0.9, 0.45)));
	return min(d, seg(p, vec2(0.9, 0.45), vec2(0.52, 0.45)));
}
float glyph_e(vec2 p) {
	float d = seg(p, vec2(0.1, 0.0), vec2(0.1, 1.0));
	d = min(d, seg(p, vec2(0.1, 1.0), vec2(0.9, 1.0)));
	d = min(d, seg(p, vec2(0.1, 0.5), vec2(0.7, 0.5)));
	return min(d, seg(p, vec2(0.1, 0.0), vec2(0.9, 0.0)));
}
float glyph_z(vec2 p) {
	float d = seg(p, vec2(0.1, 1.0), vec2(0.9, 1.0));
	d = min(d, seg(p, vec2(0.9, 1.0), vec2(0.1, 0.0)));
	return min(d, seg(p, vec2(0.1, 0.0), vec2(0.9, 0.0)));
}

// the back's lettering: "GG" over "EZ" (u across as seen from behind, y up; metres)
float lettering(vec2 q, out float edge) {
	float w = 0.088;
	float h = 0.11;
	float gap = 0.026;
	float d = 9.0;
	for (int row = 0; row < 2; row++) {
		float y0 = row == 0 ? 1.68 : 1.52;
		for (int k = 0; k < 2; k++) {
			float x0 = k == 0 ? -w - gap * 0.5 : gap * 0.5;
			vec2 p = vec2((q.x - x0) / w, (q.y - y0) / h);
			// (a little italic: leaning into the win)
			p.x -= (p.y - 0.5) * 0.18;
			float g = row == 0 ? glyph_g(p) : (k == 0 ? glyph_e(p) : glyph_z(p));
			d = min(d, g * w);
		}
	}
	edge = d - 0.0125;
	return d - 0.0095;
}

void fragment() {
	vec3 c = skin_col;
	float rough = 0.55;
	float spec = 0.35;
	float metal = 0.0;
	vec3 emit = vec3(0.0);
	float ax = abs(rp.x);
	float tcyc = TIME * 0.075;
	if (part < 0.5) {
		c = skin_col * (0.985 + 0.03 * n3(rp * 140.0));
		c = mix(c, c * vec3(1.03, 0.9, 0.88), 0.4 * smoothstep(1.07, 1.1, ax));
	} else if (part < 1.5) {
		// ---- the jersey: near black with a fine mesh sheen, darker magenta side panels
		float mesh = 0.5 + 0.5 * sin(rp.x * 900.0) * sin(rp.y * 900.0);
		mesh = mix(mesh, 0.5, smoothstep(0.3, 1.0, length(fwidth(rp.xy * 900.0)) / 3.0));
		c = jersey_col * (0.92 + 0.14 * mesh);
		rough = 0.5;
		spec = 0.45;
		if (vc.a > 0.9) {
			float ang = atan(rp.x, rp.z);
			float sidep = smoothstep(1.25, 1.4, abs(ang)) * smoothstep(1.95, 1.8, abs(ang));
			c = mix(c, jersey_side_col * (0.92 + 0.14 * mesh), sidep);
			if (rp.z > 0.0) {
				// the sash: from his left shoulder to his right hip, magenta to violet to cyan, white piping
				vec2 a = vec2(0.2, 1.88);
				vec2 bb = vec2(-0.22, 1.12);
				vec2 pa = rp.xy - a;
				vec2 ba = bb - a;
				float t = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
				float dd = length(pa - ba * t);
				vec3 sc = t < 0.5 ? mix(magenta_col, violet_col, t * 2.0) : mix(violet_col, cyan_col, t * 2.0 - 1.0);
				float in_s = aa(dd - 0.052);
				c = mix(c, sc, in_s);
				c = mix(c, white_col, lin(dd - 0.058, 0.0022));
				// the crest on his right chest: a shield, gold rimmed, a white pitchfork on it
				vec2 cq = vec2(rp.x + 0.085, rp.y - 1.69);
				float sh = max(abs(cq.x) - 0.036 + max(-cq.y, 0.0) * 0.5, abs(cq.y + 0.005) - 0.042);
				sh = max(sh, length(vec2(cq.x, min(cq.y + 0.0, 0.0)) * vec2(0.82, 0.86)) - 0.044);
				c = mix(c, jersey_col * 0.6, aa(sh));
				c = mix(c, gold_col, lin(sh + 0.003, 0.0022));
				float fork = seg(cq, vec2(0.0, -0.03), vec2(0.0, 0.022));
				fork = min(fork, seg(cq, vec2(-0.016, 0.01), vec2(0.016, 0.01)));
				fork = min(fork, seg(cq, vec2(-0.016, 0.01), vec2(-0.016, 0.03)));
				fork = min(fork, seg(cq, vec2(0.016, 0.01), vec2(0.016, 0.03)));
				fork = min(fork, seg(cq, vec2(0.0, 0.01), vec2(0.0, 0.034)));
				c = mix(c, white_col, aa(fork - 0.0028) * aa(sh));
			} else {
				float edge;
				float lt = lettering(vec2(-rp.x, rp.y), edge);
				c = mix(c, magenta_col, aa(edge));
				c = mix(c, white_col, aa(lt));
			}
			if (rp.y < 1.02) {
				c = jogger_col * (0.95 + 0.06 * n3(rp * 300.0));
				rough = 0.85;
				spec = 0.2;
			}
		} else if (vc.a > 0.55 && vc.a < 0.75) {
			// an arm: the short sleeve, a flame patch on its outside; bare beyond
			if (ax > 0.43) {
				c = skin_col * (0.985 + 0.03 * n3(rp * 140.0));
				c = mix(c, c * vec3(1.03, 0.9, 0.88), 0.4 * smoothstep(1.07, 1.1, ax));
				rough = 0.55;
				spec = 0.35;
			} else {
				vec2 pq = vec2(ax - 0.36, rp.z);
				float top = rp.y - 1.821;
				if (top > 0.0) {
					float pr = max(abs(pq.x) - 0.026, abs(pq.y) - 0.022);
					c = mix(c, white_col, aa(pr - 0.004));
					// the flame: a teardrop, magenta to gold
					vec2 f = vec2(pq.y, -pq.x) / 0.02;
					float fl = length(vec2(f.x * (1.0 + 0.6 * max(f.y, 0.0)), f.y * 0.75)) - 0.65 + 0.25 * max(f.y, 0.0);
					c = mix(c, mix(magenta_col, gold_col, clamp(0.5 - f.y * 0.5, 0.0, 1.0)), aa(fl * 0.02) * aa(pr - 0.004));
				}
			}
		} else {
			// collar, sleeve hems, the jersey's hem: magenta rib with a white stripe
			float rb = 0.5 + 0.5 * sin(atan(rp.x, rp.z) * 200.0 + rp.y * 0.0);
			rb = mix(rb, 0.5, smoothstep(0.3, 1.0, fwidth(atan(rp.x, rp.z) * 200.0) / 3.0));
			c = magenta_col * (0.85 + 0.2 * rb);
			if (vc.a < 0.25) { c = jersey_col * (0.9 + 0.15 * rb); c = mix(c, magenta_col, lin(rp.y - 1.017, 0.003)); }
			if (vc.a > 0.25 && vc.a < 0.4) { c = mix(c, white_col, lin(ax - (0.43 - 0.014), 0.0025)); }
			rough = 0.7;
		}
	} else if (part < 2.5) {
		// ---- joggers: soft black fleece, ribbed cuffs, a slow rainbow stripe down the outside
		c = jogger_col * (0.92 + 0.1 * n3(rp * 260.0));
		rough = 0.9;
		spec = 0.2;
		if (rp.y < 0.205) {
			float rb = 0.5 + 0.5 * sin(UV.x * 6.2832 * 40.0);
			c = rib_col * (0.8 + 0.3 * rb);
		} else {
			float sd = abs(UV.x - 0.25);
			float st = lin(sd, 0.012);
			vec3 rgb = hue(fract(rp.y * 0.9 - tcyc));
			c = mix(c, rgb * 0.55, st);
			emit += L(rgb) * st * 0.35;
		}
	} else if (part < 3.5) {
		// ---- high-tops: white, black toe and heel, black laces; the cupsole white with a rainbow strip round it
		float xc = rp.x - sign(rp.x) * 0.145303;
		if (vc.a > 0.75) {
			c = shoe_col * (0.95 + 0.06 * n3(rp * 300.0));
			if (rp.z > 0.16 || (rp.z < -0.095 && rp.y < 0.13)) { c = shoe_black_col; }
			if (rp.y > 0.07 && abs(xc) < 0.026 && rp.z > -0.04 && rp.z < 0.14) {
				float lz = fract((rp.z + 0.04) / 0.02);
				c = mix(c, shoe_black_col, lin(lz - 0.5, 0.14));
			}
			// a magenta lightning bolt on the outer side
			vec2 bq = vec2(rp.z + 0.02, rp.y - 0.1) / 0.04;
			float bolt = min(seg(bq, vec2(0.6, 0.9), vec2(-0.1, 0.05)), min(seg(bq, vec2(-0.1, 0.05), vec2(0.25, 0.05)), seg(bq, vec2(0.25, 0.05), vec2(-0.5, -0.9))));
			if (abs(xc) > 0.03) { c = mix(c, magenta_col, aa(bolt - 0.11)); }
			rough = 0.45;
		} else {
			c = sole_col;
			float st = lin(rp.y - 0.02, 0.004);
			vec3 rgb = hue(fract(rp.z * 3.0 + (rp.x > 0.0 ? 0.0 : 0.5) - tcyc));
			c = mix(c, rgb * 0.6, st);
			emit += L(rgb) * st * 0.6;
			c *= 1.0 - 0.35 * smoothstep(0.008, 0.0, rp.y);
			rough = 0.7;
		}
	} else if (part < 4.5) {
		// ---- gold: the trophy polished, the rope chain twisted
		c = gold_col;
		if (vc.a < 0.75) {
			float tw = fract(UV.y * 260.0 + UV.x);
			c *= 0.75 + 0.35 * smoothstep(0.0, 0.5, tw) * smoothstep(1.0, 0.5, tw);
		}
		rough = 0.22;
		metal = 0.6;
		spec = 0.6;
		emit += L(gold_col) * 0.03;
	} else if (part < 5.5) {
		c = magenta_col * (0.85 + 0.2 * n3(rp * 900.0));
		c = mix(c, white_col, lin(ax - 0.9145, 0.003));
		rough = 0.95;
		spec = 0.15;
	} else if (part < 6.5) {
		c = vc.a < 0.75 ? shell_col * (0.8 + 0.4 * n3(rp * 2000.0)) : shell_col;
		rough = vc.a < 0.75 ? 0.95 : 0.28;
		spec = 0.5;
	} else if (part < 7.5) {
		c = cushion_col * (0.9 + 0.15 * n3(rp * 600.0));
		rough = 0.8;
	} else {
		vec3 rgb = hue(fract(UV.x - tcyc));
		c = rgb * 0.6;
		emit += L(rgb) * 0.9;
		rough = 0.3;
	}
	ALBEDO = L(clamp(c, 0.0, 1.0));
	ROUGHNESS = rough;
	SPECULAR = spec;
	METALLIC = metal;
	EMISSION = emit;
}
"""
