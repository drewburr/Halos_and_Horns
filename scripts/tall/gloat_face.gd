# The Trash-Talk Imp's own face on the shared man's head (sysop_head.gd's "smug" variant asks for it; the Sysop Seraph's
# "kind" never does): a cocky winner's grin, hooded eyes with one brow cocked, and short sturdy imp's ears.
# Ted, Dec 20, on the first grin (one corner of a shut mouth pulled up): "The current smirk looks unnatural and creepy, so
# it needs to be smoothed out a bit". So the mouth is a real grin: one smooth curve from corner to corner, his left end
# longer and higher, opening on his upper teeth; and the face goes with it: the cheek on that side bunches up, the fold from
# the nose curves round the corner, the lower lid pushes up under that eye.
#
# The mouth's curves are here (they shape the skin and the beard) and in GLSL (they paint it): keep the two the same.
#   P[pick]         the grins that can be picked (Ted chooses): "A" wide and open, "B" shut on one side
#   push(p)         how far the mouth, cheeks and folds stand out of the face at p (from HEAD_C)
#   shader(code)    sysop_head.gd's SHADER with the mouth, eyes, brows and beard mask swapped for these
#   ears(b, s, ...) an ear
extends RefCounted

static var pick := "A"
# xr, yr / xl, yl: the corners, his right and his left (y from MOUTH_Y); y0: the line's height at the middle of the face.
# gap: how far the lips part at most; g0, g1: from where to where (0 his right corner .. 1 his left); ge: how gently
# the opening starts; up, low: the lips' thickness; cheek: how far his left cheek bunches; brow: which brow is cocked (+1 left)
const P := {
	"A": {"xr": -0.0315, "yr": 0.0012, "y0": -0.0042, "xl": 0.0425, "yl": 0.0142, "gap": 0.0088, "g0": 0.03, "g1": 0.965, "ge": 0.85,
			"up": 0.0044, "low": 0.0066, "cheek": 0.0052, "brow": -1.0},
	"B": {"xr": -0.0285, "yr": 0.0, "y0": -0.0024, "xl": 0.041, "yl": 0.0135, "gap": 0.0062, "g0": 0.36, "g1": 0.965, "ge": 1.25,
			"up": 0.0044, "low": 0.0056, "cheek": 0.0046, "brow": 1.0},
}
const MOUTH_Y := -0.0715
const NOSE_Y := -0.0353


static func _k(n: String) -> float:
	return P[pick][n]


# The line's parabola through the two corners and the middle: y = MOUTH_Y + y0 + b x + c x^2.
static func _bc() -> Vector2:
	var xr := _k("xr")
	var xl := _k("xl")
	var a := _k("yr") - _k("y0")
	var d := _k("yl") - _k("y0")
	var c := (a / xr - d / xl) / (xr - xl)
	return Vector2(a / xr - c * xr, c)


static func _t(x: float) -> float:
	return clampf((x - _k("xr")) / (_k("xl") - _k("xr")), 0.0, 1.0)


static func line(x: float) -> float:
	var bc := _bc()
	var xx := clampf(x, _k("xr"), _k("xl"))
	return MOUTH_Y + _k("y0") + bc.x * xx + bc.y * xx * xx


static func _part(x: float) -> float:
	var u := clampf((_t(x) - _k("g0")) / (_k("g1") - _k("g0")), 0.0, 1.0)
	return _k("gap") * pow(4.0 * u * (1.0 - u), _k("ge")) * (0.78 + 0.44 * u)


# The four edges at x: the upper lip's top and bottom, the lower lip's top and bottom.
static func edges(x: float) -> Vector4:
	var t := _t(x)
	var y := line(x)
	var g := _part(x)
	var full := pow(maxf(4.0 * t * (1.0 - t), 0.0), 0.6)
	var bow := 0.0008 * exp(-pow((absf(x) - 0.0056) / 0.0034, 2.0)) - 0.0006 * exp(-pow(x / 0.0024, 2.0))
	var iu := y + g * 0.4
	var il := y - g * 0.6
	return Vector4(iu + (_k("up") + bow) * full, iu, il, il - _k("low") * full)


static func g2(x: float, y: float, sx: float, sy: float) -> float:
	return exp(-(x / sx) * (x / sx) - (y / sy) * (y / sy))


# The fold from the nose's wing round the corner of the mouth, as three points (his left; the right by its own corner).
static func fold(left: bool) -> Array:
	var cx: float = _k("xl") if left else -_k("xr")
	var cy: float = MOUTH_Y + (_k("yl") if left else _k("yr"))
	return [Vector2(0.0175, NOSE_Y - 0.002), Vector2(cx + 0.0035, NOSE_Y - 0.0085), Vector2(cx + 0.0095, cy - 0.0075)]


static func _bez(f: Array, t: float) -> Vector2:
	return (f[0] as Vector2) * (1.0 - t) * (1.0 - t) + (f[1] as Vector2) * 2.0 * t * (1.0 - t) + (f[2] as Vector2) * t * t


# [distance from the fold's line, how far along it]
static func _fold_d(p: Vector2, f: Array) -> Vector2:
	var best := Vector2(1.0, 0.0)
	for i in 6:
		var a := _bez(f, i / 6.0)
		var b := _bez(f, (i + 1) / 6.0)
		var h := clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
		var d := p.distance_to(a + (b - a) * h)
		if d < best.x:
			best = Vector2(d, (i + h) / 6.0)
	return best


static func push(p: Vector3) -> float:
	var x := p.x
	var y := p.y
	var ax := absf(x)
	var z := 0.0
	var e := edges(x)
	var t := _t(x)
	var inm := smoothstep(0.0, 0.1, t) * smoothstep(1.0, 0.9, t)
	# the lips, drawn a little flat against the teeth by the grin, rolling in at their inner edges
	var hu := maxf((e.x - e.y) * 0.5, 0.0008)
	var hl := maxf((e.z - e.w) * 0.5, 0.0008)
	# (thinning away to nothing toward the corners, or the ridge there is a wall)
	inm *= smoothstep(0.0, 0.75, pow(maxf(4.0 * t * (1.0 - t), 0.0), 0.6))
	z += 0.0021 * exp(-pow((y - e.y - hu) / (hu + 0.0016), 2.0)) * inm
	z += 0.0026 * exp(-pow((y - e.z + hl) / (hl + 0.0022), 2.0)) * inm
	# the teeth lie back between them
	var g := e.y - e.z
	if g > 0.0:
		var mid := (e.y + e.z) * 0.5
		z -= 0.0011 * smoothstep(0.0, 0.003, g) * (1.0 - smoothstep(0.0, g * 0.5 + 0.0014, absf(y - mid))) * inm
	# the corners tucked in, softly
	z -= 0.002 * g2(x - _k("xl") - 0.001, y - line(_k("xl")), 0.0055, 0.005)
	z -= 0.0013 * g2(x - _k("xr") + 0.001, y - line(_k("xr")), 0.005, 0.0046)
	# under the lower lip
	z -= 0.0013 * g2(x - 0.003, y - edges(0.003).w + 0.005, 0.016, 0.0036)
	# the cheeks: his left bunched up high under the eye by the grin, the right a little
	z += _k("cheek") * g2(x - 0.05, y + 0.031, 0.02, 0.0165)
	z += _k("cheek") * 0.35 * g2(x + 0.047, y + 0.035, 0.018, 0.015)
	# the folds: a soft valley, the cheek rounding over it
	for left: bool in [true, false]:
		if (x > 0.0) != left:
			continue
		var fd := _fold_d(Vector2(ax, y), fold(left))
		z -= (0.0019 if left else 0.0009) * exp(-pow(fd.x / 0.0042, 2.0)) * sin(PI * clampf(fd.y * 0.86 + 0.1, 0.0, 1.0))
	return z


# sysop_head.gd's beard ring round this mouth: how far out along it a point is (1 on its outer edge).
static func ring(x: float, y: float) -> float:
	var low := smoothstep(-0.075, -0.108, y)
	var cx := (_k("xl") + _k("xr")) * 0.5 * (1.0 - low)
	var w := (_k("xl") - _k("xr")) * 0.5 + 0.0075
	var ex := (x - cx) / lerpf(w, 0.039, low)
	var ey := (y - MOUTH_Y + 0.006) / 0.052
	return sqrt(ex * ex + ey * ey)


# How far outside the lips a point is (< 0 on them).
static func off_lips(x: float, y: float) -> float:
	var e := edges(x)
	return maxf(maxf(y - e.x, e.w - y), maxf(x - _k("xl"), _k("xr") - x))


# ---------------- the paint ----------------

static func shader(code: String) -> String:
	code = code.replace("\r", "")
	var bc := _bc()
	var c := "const float XR = %.5f;\nconst float XL = %.5f;\nconst float LB = %.6f;\nconst float LC = %.6f;\nconst float LY = %.6f;\n" \
			% [_k("xr"), _k("xl"), bc.x, bc.y, MOUTH_Y + _k("y0")]
	c += "const float GAP = %.5f;\nconst float G0 = %.4f;\nconst float G1 = %.4f;\nconst float GE = %.4f;\nconst float LUP = %.5f;\nconst float LLO = %.5f;\n" \
			% [_k("gap"), _k("g0"), _k("g1"), _k("ge"), _k("up"), _k("low")]
	c += "const float COCK = %.1f;\n" % _k("brow")
	for left: bool in [true, false]:
		var f := fold(left)
		for i in 3:
			c += "const vec2 F%s%d = vec2(%.5f, %.5f);\n" % ["L" if left else "R", i, f[i].x, f[i].y]
	code = _swap(code, "// ---- the mouth (sysop_head.gd's curves)", "vec3 skin_base(", c + LIPS)
	code = _one(code, "	float mtop = min(NOSE_Y - 0.0115, lip_top(q.x) + 0.0095);\n	float ex = ax / (MOUTH_W + 0.0085);\n	float ey = (y - MOUTH_Y + 0.006) / 0.052;\n	sd = max(sd, min(mtop - y, (1.0 - sqrt(ex * ex + ey * ey)) * 0.035));\n	float dy = max(y - lip_top(q.x), lip_bot(q.x) - y);\n	float dl = max(dy, ax - MOUTH_W);\n",
			"	float mtop = min(NOSE_Y - 0.0115, lip_top(q.x) + 0.0095);\n	sd = max(sd, min(mtop - y, (1.0 - ring(q.x, y)) * 0.035));\n	float dl = off_lips(q.x, y);\n")
	code = _one(code, "	float dy = max(q.y - lip_top(q.x), lip_bot(q.x) - q.y);\n	float dl = max(dy, abs(q.x) - MOUTH_W - 0.0006);\n",
			"	float dl = off_lips(q.x, q.y) - 0.0006;\n")
	code = _swap(code, "float lid_up(float t)", "vec4 eye(", LIDS)
	code = _one(code, "	float up = lid_up(t);\n	float lo = lid_lo(t);\n", "	float up = lid_up(t, side);\n	float lo = lid_lo(t, side);\n")
	# (the lid's crease stays where the open eye had it: the lowered lid shows under it)
	code = _one(code, "band(q.y - up - 0.0036 + 0.0014 * t * t, 0.0005)", "band(q.y - 0.0118 + 0.0042 * t * t, 0.0006)")
	code = _one(code, "	float ly = q.y - lid_up(lt);\n", "	float ly = q.y - lid_up(lt, side);\n")
	code = _one(code, "	vec2 bq = vec2(ax - EYE.x + 0.0012, f.y - EYE.y - 0.0212);\n	float bt = bq.x / 0.0285;\n	float arch = 0.0008 * exp(-pw((bt - 0.3) / 0.7, 2.0)) - 0.0014 * smoothstep(0.6, 1.1, bt) + 0.0003 * bt;\n",
			BROWS)
	# (the ears, COLOR.a 0.85, are skin all over, darker down in the hollow: no hair, no beard on them)
	code = _one(code, "	bool neck = vcol.a < 0.75;\n", "	bool neck = vcol.a < 0.75;\n	bool ear_skin = vcol.a > 0.75 && vcol.a < 0.95;\n")
	code = _one(code, "		float st = stubble(q);\n", "		if (ear_skin) { c = skin_base(rp) * mix(vec3(0.62, 0.42, 0.42), vec3(1.0), vcol.g); }\n		float st = ear_skin ? 0.0 : stubble(q);\n")
	code = _one(code, "		if (bd.a > 0.0) {", "		if (bd.a > 0.0 && !ear_skin) {")
	code = _one(code, "	if (part < 1.5 && !neck && q.y > -0.15) {", "	if (part < 1.5 && !neck && !ear_skin && q.y > -0.15) {")
	return _swap(code, "	// the mouth: closed, the lips meeting along mline", "	spec = mix(spec, 0.5, exp(-pw((ax - 0.068)", MOUTH)


static func _one(code: String, a: String, b: String) -> String:
	a = a.replace("\r", "")
	if code.count(a) != 1:
		push_error("gloat_face.gd: sysop_head.gd's shader no longer has: " + a.left(60))
		return code
	return code.replace(a, b.replace("\r", ""))


# Everything from `a` up to `b` (not itself) replaced.
static func _swap(code: String, a: String, b: String, with: String) -> String:
	var i := code.find(a)
	var j := code.find(b, i + 1)
	if i < 0 or j < 0:
		push_error("gloat_face.gd: sysop_head.gd's shader no longer has: " + a.left(60))
		return code
	return code.substr(0, i) + with.replace("\r", "") + code.substr(j)


const LIPS := """
float mt(float x) { return clamp((x - XR) / (XL - XR), 0.0, 1.0); }
float mline(float x) { float xx = clamp(x, XR, XL); return LY + LB * xx + LC * xx * xx; }
float part_(float x) {
	float u = clamp((mt(x) - G0) / (G1 - G0), 0.0, 1.0);
	return GAP * pw(4.0 * u * (1.0 - u), GE) * (0.78 + 0.44 * u);
}
vec4 edges(float x) {
	float t = mt(x);
	float y = mline(x);
	float g = part_(x);
	float full = pw(max(4.0 * t * (1.0 - t), 0.0), 0.6);
	float bow = 0.0008 * exp(-pw((abs(x) - 0.0056) / 0.0034, 2.0)) - 0.0006 * exp(-pw(x / 0.0024, 2.0));
	float iu = y + g * 0.4;
	float il = y - g * 0.6;
	return vec4(iu + (LUP + bow) * full, iu, il, il - LLO * full);
}
float lip_top(float x) { return edges(x).x; }
float lip_bot(float x) { return edges(x).w; }
float off_lips(float x, float y) { vec4 e = edges(x); return max(max(y - e.x, e.w - y), max(x - XL, XR - x)); }
float ring(float x, float y) {
	float low = smoothstep(-0.075, -0.108, y);
	float cx = (XL + XR) * 0.5 * (1.0 - low);
	float ex = (x - cx) / mix((XL - XR) * 0.5 + 0.0075, 0.039, low);
	float ey = (y - MOUTH_Y + 0.006) / 0.052;
	return sqrt(ex * ex + ey * ey);
}
// the fold beside the mouth: (distance from it, how far along)
vec2 fold_d(vec2 p, vec2 a, vec2 b, vec2 c) {
	vec2 best = vec2(1.0, 0.0);
	vec2 q0 = a;
	for (int i = 1; i <= 6; i++) {
		float t = float(i) / 6.0;
		vec2 q1 = a * (1.0 - t) * (1.0 - t) + b * 2.0 * t * (1.0 - t) + c * t * t;
		vec2 d = q1 - q0;
		float h = clamp(dot(p - q0, d) / dot(d, d), 0.0, 1.0);
		float l = length(p - q0 - d * h);
		if (l < best.x) { best = vec2(l, (float(i) - 1.0 + h) / 6.0); }
		q0 = q1;
	}
	return best;
}

"""

# Hooded: the upper lids lowered over the iris, a straighter line; under his left eye the cheek pushes the lower lid up.
const LIDS := """
float lid_up(float t, float side) {
	float k = max(1.0 - t * t, 0.0);
	float open = side == COCK ? 0.0067 : 0.0054;
	return open * pw(k, 0.55) + 0.0008 * t - 0.0004;
}
float lid_lo(float t, float side) {
	float k = max(1.0 - t * t, 0.0);
	return (side > 0.0 ? -0.0027 : -0.0036) * pw(k, 0.85) + 0.0012 * t + 0.0008;
}

"""

# One brow cocked (raised and arched), the other low and level over its eye.
const BROWS := """	float cock = side == COCK ? 1.0 : 0.0;
	vec2 bq = vec2(ax - EYE.x + 0.0012, f.y - EYE.y - mix(0.019, 0.0266, cock));
	float bt = bq.x / 0.0285;
	float arch = 0.0008 * exp(-pw((bt - 0.3) / 0.7, 2.0)) - 0.0014 * smoothstep(0.6, 1.1, bt) + 0.0003 * bt;
	arch += cock * (0.0058 * exp(-pw((bt - 0.3) / 0.48, 2.0)) - 0.002) - (1.0 - cock) * 0.0018 * smoothstep(0.0, -1.0, bt);
"""

const MOUTH := """	// the mouth: a grin, his upper teeth between the lips, his left end longer and higher (gloat_face.gd's curves)
	vec4 le = edges(f.x);
	float mtt = mt(f.x);
	float in_m = smoothstep(0.0, 0.03, mtt) * smoothstep(1.0, 0.97, mtt) * step(XR, f.x) * step(f.x, XL);
	float g = le.y - le.z;
	// inside: the teeth, whiter in the middle, falling into shade toward the corners and under the upper lip
	float inn = soft_in(f.y - le.y, 0.0002) * soft_in(le.z - f.y, 0.0002) * in_m * smoothstep(0.0002, 0.0012, g);
	if (inn > 0.0) {
		float tx = abs(f.x - 0.0012);
		float n0 = 0.0;
		float n1 = 0.0098;
		float len = 0.0112;
		float tone = 1.0;
		if (tx > 0.0098) { n0 = 0.0098; n1 = 0.0175; len = 0.0109; tone = 0.975; }
		if (tx > 0.0175) { n0 = 0.0175; n1 = 0.0253; len = 0.0118; tone = 0.94; }
		if (tx > 0.0253) { n0 = 0.0253; n1 = 0.0318; len = 0.0098; tone = 0.9; }
		if (tx > 0.0318) { n0 = 0.0318; n1 = 0.0375; len = 0.0092; tone = 0.85; }
		if (tx > 0.0375) { n0 = 0.0375; n1 = 0.0425; len = 0.0088; tone = 0.8; }
		float tu = (tx - n0) / (n1 - n0);
		float round_ = 1.0 - 0.1 * pw(abs(tu * 2.0 - 1.0), 3.0);
		vec3 tooth = vec3(0.86, 0.81, 0.72) * tone * round_;
		float near = min(tx - n0, n1 - tx);
		tooth *= 1.0 - 0.3 * exp(-pw(near / 0.00042, 2.0));
		// their lower ends, a little uneven, dark behind them
		float yb = le.y + 0.0012 - len + 0.0016 * pw(abs(tu * 2.0 - 1.0), 2.5);
		vec3 dark = mouth_col * 0.35;
		vec3 ic = mix(dark, tooth, smoothstep(-0.0003, 0.0003, f.y - yb));
		ic *= 1.0 - 0.42 * smoothstep(0.0026, 0.0, le.y - f.y);
		ic *= 1.0 - 0.2 * smoothstep(0.0014, 0.0, f.y - le.z);
		ic = mix(ic, dark, smoothstep(0.86, 0.99, mtt) * 0.75 + smoothstep(0.14, 0.02, mtt) * 0.75);
		c = mix(c, ic, inn);
		if (inn > 0.5) { rough = 0.3; spec = 0.4; }
	}
	float up_l = soft_in(f.y - le.x, 0.0004) * inside(le.y - f.y) * in_m;
	float lo_l = soft_in(le.w - f.y, 0.0006) * inside(f.y - le.z) * in_m;
	vec3 lu = lips_col * (0.86 + 0.14 * smoothstep(le.y, le.x, f.y));
	c = mix(c, lu, up_l * 0.8);
	vec3 ll = mix(lips_low_col, lips_col, smoothstep(le.z - 0.002, le.z, f.y) * 0.5);
	ll = mix(ll, ll * 1.16, exp(-pw((f.x - 0.003) / 0.012, 2.0) - pw((f.y - (le.z + le.w) * 0.5 - 0.0004) / 0.0017, 2.0)) * 0.5);
	c = mix(c, ll, lo_l * 0.8);
	if (lo_l > 0.4 || up_l > 0.4) { rough = 0.36; spec = 0.42; }
	c = mix(c, c * 1.04, exp(-pw((f.y - le.x - 0.0007) / 0.0008, 2.0)) * in_m * 0.5);
	// where they are shut: a fine line between them
	c = mix(c, mouth_col, band(f.y - mline(f.x), 0.0004) * in_m * (1.0 - smoothstep(0.0004, 0.0014, g)) * 0.6);
	// the corners: a soft shade, no hard dot
	vec2 cl = vec2(f.x - XL, f.y - mline(XL));
	vec2 cr = vec2(f.x - XR, f.y - mline(XR));
	c *= 1.0 - 0.3 * exp(-pw(length(cl) / 0.0026, 2.0)) - 0.2 * exp(-pw(length(cl - vec2(0.002, 0.0)) / 0.0055, 2.0));
	c *= 1.0 - 0.25 * exp(-pw(length(cr) / 0.0024, 2.0)) - 0.14 * exp(-pw(length(cr + vec2(0.002, 0.0)) / 0.005, 2.0));
	// the folds from the nose round the corners, and the bunched cheek above his left one catching the light
	vec2 fd = f.x > 0.0 ? fold_d(vec2(ax, f.y), FL0, FL1, FL2) : fold_d(vec2(ax, f.y), FR0, FR1, FR2);
	float fk = (f.x > 0.0 ? 0.17 : 0.08) * sin(3.1416 * clamp(fd.y * 0.86 + 0.1, 0.0, 1.0));
	c = mix(c, c * vec3(0.62, 0.46, 0.44), exp(-pw(fd.x / 0.0021, 2.0)) * fk * 1.6);
	c = mix(c, c * vec3(1.1, 1.06, 1.04), exp(-pw((f.x - 0.05) / 0.013, 2.0) - pw((f.y + 0.027) / 0.009, 2.0)) * 0.7);
	c = mix(c, blush_col, exp(-pw((f.x - 0.05) / 0.018, 2.0) - pw((f.y + 0.031) / 0.014, 2.0)) * 0.16);
	// (no gloss in the soft hollow under the eyes)
	rough = mix(rough, 0.8, exp(-pw((ax - 0.055) / 0.022, 2.0) - pw((f.y + 0.012) / 0.013, 2.0)) * (1.0 - e.a));
	// the soft shade under the lower lip
	c *= 1.0 - 0.08 * exp(-pw((f.x - 0.003) / 0.016, 2.0) - pw((f.y - le.w + 0.0035) / 0.0025, 2.0));
"""


# ---------------- the ears ----------------

# Short, broad and thick (Ted, Dec 20: the last ones were too long, and thin): a leaf from the skull standing up and out
# over the headset's cup, its face to the front, a rolled rim round a deep hollow (COLOR.g: how deep, for the paint), a
# blunt point. `base`: the ear's root on the skull (model space, his left's; s -1 mirrors it).
const EAR_AT := Vector3(0.008, 0.021, 0.027)       # from the man's ear (in front of the headset's yoke, or that hides it)
const EAR_TIP := Vector3(0.068, 0.055, -0.006)      # the tip from the root
const EAR_HALF := 0.0245                            # half its width at the widest
const EAR_THICK := 0.0145


static func ear(b, ear0: Vector3, s: float, part: float) -> void:
	var m := Vector3(s, 1.0, 1.0)
	var root := ear0 + EAR_AT
	var axis := EAR_TIP.normalized()
	var face := Vector3(0.25, 0.0, 0.97)
	face = (face - axis * face.dot(axis)).normalized()
	var wide := axis.cross(face).normalized()        # (toward the head's middle and front edge ... the far edge)
	var rows := 15
	var n := 18
	var ids := []
	var cens := []
	for i in rows + 1:
		var t := float(i) / rows
		# along: sunk in the skull, widest a third up, drawing in to a blunt point that hooks back a little
		var at := root + axis * EAR_TIP.length() * lerpf(-0.22, 1.0, t) - face * 0.007 * t * t
		var w := EAR_HALF * (0.62 + 0.38 * smoothstep(0.0, 0.34, t)) * pow(maxf(1.0 - pow(maxf(t - 0.3, 0.0) / 0.7, 1.9), 0.0), 0.72)
		w = maxf(w, 0.0012)
		var th := EAR_THICK * (1.0 - 0.55 * t)
		var row := []
		for j in n:
			var a := TAU * j / n
			var u := cos(a)
			var v := sin(a)
			var p := at + wide * w * u
			var deep := 0.0
			if v >= 0.0:
				# the front: a fat rim, the hollow inside it
				deep = smoothstep(0.8, 0.4, absf(u)) * smoothstep(0.96, 0.7, t)
				p += face * (th * 0.5 * pow(maxf(v, 0.0), 0.45) - deep * minf(th * 1.05, w * 0.5))
			else:
				p += face * th * 0.62 * v
			b.paint(Color(1.0, 1.0 - deep, 1.0, 0.85), part)
			row.append(b.add(p * m))
		ids.append(row)
		cens.append((at - face * 0.004) * m)
	for i in rows:
		for j in n:
			var j2 := (j + 1) % n
			var mid: Vector3 = (b.v[ids[i][j]] + b.v[ids[i + 1][j2]]) * 0.5
			var up := sin(TAU * (j + 0.5) / n) >= 0.0
			var out: Vector3 = (face * m) if up and absf(cos(TAU * (j + 0.5) / n)) < 0.9 else mid - (cens[i] as Vector3)
			b.tri(ids[i][j], ids[i][j2], ids[i + 1][j2], out)
			b.tri(ids[i][j], ids[i + 1][j2], ids[i + 1][j], out)
