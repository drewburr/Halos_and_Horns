# Demon Theo's crown, "horns_theo" (theo_demon.gd): a pair of curved horns, a deep green since v0.15 (Dec 17, the owner-only
# set's note: green horns with animated features; Dec 16 a devil's red, before that near black). Each grows from the top of his head
# at the side, out through his swept-back hair, sweeps up and out and then turns up and a little in, the tips pointing
# skyward over his brow. Built of segments like stacked plates (his blocky armour's theme): square-ish in section, each
# segment swelling a little and pinched where it meets the next, so the ridges stand proud; the grooves between them glow
# bright green, and fine straight-edged cracks in the horn glow too, with a soft band of light climbing each horn from
# root to tip every 2.5 s like a signal along a powered line (a gentle swell: nothing flashes). Built on his own head (theo_demon_head.gd: the roots sunk into his hair) and fitted to any other head the
# hull describes (scaled to its width, set on its top), as pan_trickster_horns.gd's are. Model space, then the head
# bone's space (the crown rides a BoneAttachment3D).
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const H = preload("res://scripts/tall/theo_demon_head.gd")

# The root's direction from HEAD_C (his left; x mirrored), and the path from the root (his left)
const ROOT_DIR := Vector3(0.58, 0.74, 0.1)
const PATH := [Vector3(0.0, 0.0, 0.0), Vector3(0.028, 0.022, -0.004), Vector3(0.063, 0.055, -0.014), Vector3(0.09, 0.103, -0.022),
		Vector3(0.099, 0.158, -0.022), Vector3(0.088, 0.208, -0.01), Vector3(0.064, 0.246, 0.008), Vector3(0.042, 0.266, 0.02)]
const R0 := 0.031
const R1 := 0.0028
const SEGS := 9.0           # segments along it
const SIDES := 12
const SQUARE := 3.2         # the section's superellipse exponent (2 round, higher squarer)

static var _cache := {}


static func crown(hull: PackedVector3Array) -> Node3D:
	var n := Node3D.new()
	n.name = "TheoHorns"
	var mi := MeshInstance3D.new()
	mi.name = "Horns"
	mi.mesh = horn_mesh()
	mi.material_override = K.material("theo_horns", SHADER)
	var own := H.hull()
	var top0 := -INF
	var hs0 := 0.0
	for p in own:
		top0 = maxf(top0, p.y)
		hs0 = maxf(hs0, absf(p.x))
	var top := -INF
	var hs := 0.0
	for p in hull:
		top = maxf(top, p.y)
		hs = maxf(hs, absf(p.x))
	var k := clampf(hs / hs0, 0.5, 2.5) if hs0 > 0.0 and hs > 0.0 else 1.0
	mi.scale = Vector3.ONE * k
	mi.position = Vector3(0, top - top0 * k, 0) if top > -INF else Vector3.ZERO
	n.add_child(mi)
	return n


# The radius along it (t 0 root .. 1 tip): tapering, each segment swelling and pinched at its joints.
static func radius(t: float) -> float:
	var r := lerpf(R0, R1, pow(t, 1.15))
	var f := fposmod(t * SEGS, 1.0)
	var swell := 0.075 * pow(sin(PI * f), 0.6) - 0.05 * exp(-pow((f - 0.0) / 0.06, 2.0)) - 0.05 * exp(-pow((f - 1.0) / 0.06, 2.0))
	return r * (1.0 + swell * (1.0 - 0.6 * t)) * (1.0 - 0.3 * pow(smoothstep(0.88, 1.0, t), 2.0))


# UV2.x along the horn (0 root .. 1 tip), UV.x round it; COLOR.r the side (1 his left).
static func horn_mesh() -> ArrayMesh:
	if _cache.has("horns"):
		return _cache["horns"]
	var b := K.Bag.new()
	b.use(K.HEAD)
	var to_bone := K.space("head")
	for side: float in [-1.0, 1.0]:
		var d := Vector3(ROOT_DIR.x * side, ROOT_DIR.y, ROOT_DIR.z).normalized()
		# (sunk well into his hair: the hair shell's surface that way, in)
		var root: Vector3 = H.HEAD_C + H._cap_r(d) - d * 0.018
		var pts := []
		for q: Vector3 in PATH:
			pts.append(to_bone * (root + Vector3(q.x * side, q.y, q.z)))
		var path := K.spline(pts, 64)
		var cnt := path.size()
		var fr: Array = K.frames(path, to_bone.basis * Vector3(0, 0, 1))
		var acc := [0.0]
		for i in range(1, cnt):
			acc.append(float(acc[i - 1]) + (path[i] as Vector3).distance_to(path[i - 1]))
		var total: float = acc[cnt - 1]
		var rings := []
		var uv2s := []
		for i in cnt:
			var t := float(acc[i]) / total
			var r := radius(t)
			var ring := []
			for j in SIDES:
				var a := TAU * (j + 0.5) / SIDES
				var c := cos(a)
				var s := sin(a)
				var e := 2.0 / lerpf(SQUARE, 2.0, smoothstep(0.75, 1.0, t))
				var q := Vector2(signf(c) * pow(absf(c), e), signf(s) * pow(absf(s), e))
				ring.append((path[i] as Vector3) + ((fr[i][0] as Vector3) * q.x + (fr[i][1] as Vector3) * q.y) * r)
			rings.append(ring)
			uv2s.append(Vector2(t, 0.0))
		b.group()
		b.paint(Color(0.5 + 0.5 * side, 0, 0, 1), 0.0)
		b.tube(rings, true, uv2s)
	_cache["horns"] = b.commit_rigid()
	return _cache["horns"]


const SHADER := """
shader_type spatial;
render_mode diffuse_burley;
varying vec2 u2;
varying vec2 uvr;
varying vec3 lp;
varying float sd;
void vertex() {
	u2 = UV2;
	uvr = UV;
	lp = VERTEX;
	sd = COLOR.r;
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
// straight-edged cracks: the edges between jittered cells (distance to the nearest edge), every cell its own seed
vec2 cells(vec2 p, float seed) {
	vec2 ip = floor(p);
	vec2 fp = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	vec2 best = vec2(0.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			ivec3 c = ivec3(ivec2(ip + g), int(seed));
			vec2 o = vec2(hi(c), hi(c + ivec3(0, 0, 7)));
			vec2 r = g + o - fp;
			float d = dot(r, r);
			if (d < d1) { d2 = d1; d1 = d; best = ip + g; } else if (d < d2) { d2 = d; }
		}
	}
	return vec2(sqrt(d2) - sqrt(d1), hi(ivec3(ivec2(best), int(seed) + 3)));
}
void fragment() {
	float t = u2.x;
	float segs = 9.0;
	float f = fract(t * segs);
	// the joints between the segments: a glowing red groove (narrower toward the tip)
	float jd = min(f, 1.0 - f) / segs;
	float jw = mix(0.006, 0.0025, t);
	float joint = 1.0 - smoothstep(jw * 0.4, jw, jd);
	float far_j = smoothstep(0.3, 1.0, fwidth(t * segs) * 2.0);
	// red horn: a deep crimson, each segment's ridge (its middle) lighter and smoother, fine growth lines across
	float g = n3(lp * 90.0);
	vec3 c = mix(vec3(0.03, 0.2, 0.06), vec3(0.1, 0.46, 0.16), 0.35 + 0.4 * g);
	float ridge = pow(sin(3.14159 * f), 2.0);
	c *= 0.8 + 0.35 * mix(ridge, 0.5, far_j);
	float lines = 0.5 + 0.5 * sin(t * 520.0 + 3.0 * n3(lp * 40.0));
	lines = mix(lines, 0.5, smoothstep(0.3, 1.0, fwidth(t * 520.0)));
	c *= 0.92 + 0.12 * lines;
	c = mix(c, c * 0.6, smoothstep(0.15, 0.0, t));
	// the cracks: a few cells cracked open along each segment, straight edges glowing red-orange
	vec2 cq = vec2(uvr.x * 7.0, t * 46.0);
	vec2 cl = cells(cq, sd > 0.5 ? 11.0 : 23.0);
	float open = step(0.45, cl.y) * (1.0 - smoothstep(0.85, 0.98, t));
	float cw = 0.06;
	float crack = (1.0 - smoothstep(cw * 0.35, cw, cl.x)) * open;
	crack = mix(crack, crack * 0.4, smoothstep(0.3, 1.0, length(fwidth(cq))));
	float lit = max(joint * mix(1.0, 0.6, far_j), crack);
	// a very slow, gentle swell in the glow (one breath every ~9 s, never dark, never bright: no flashing)
	float swell = 0.88 + 0.12 * sin(TIME * 0.7 + t * 3.0 + sd * 2.0);
	// a signal climbing root to tip every 2.5 s, like a powered redstone line (a soft band, never a flash)
	float pulse = exp(-pow((t - fract(TIME * 0.4) * 1.3 + 0.15) / 0.08, 2.0));
	swell += 0.9 * pulse;
	lit = max(lit, 0.55 * pulse);
	vec3 green = vec3(0.45, 1.0, 0.3);    // (the glow: green since v0.15; redstone red-orange Dec 16)
	c = mix(c, green * 0.7, lit * 0.85);
	ALBEDO = pow(clamp(c, 0.0, 1.0), vec3(2.2));
	ROUGHNESS = mix(mix(0.5, 0.3, ridge), 0.6, lit);
	SPECULAR = 0.45;
	EMISSION = pow(green, vec3(2.2)) * lit * 1.3 * swell;
}
"""
