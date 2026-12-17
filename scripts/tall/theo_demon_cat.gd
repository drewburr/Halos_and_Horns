# Demon Theo's black cat (theo_demon.gd): a small all-black cat with yellow-green eyes (Dec 16: were amber), sitting up on the flat block of armour
# over his right shoulder by his neck, tail curled round its front paws. An ordinary house cat (no demon about it but
# the company it keeps).
#   - Body, neck and head are ONE smooth surface: an SDF (smooth-unioned ellipsoids: a pear-shaped sitting body, the
#     chest, a round head with full cheeks and a small muzzle, cut flat underneath where it sits) sampled by rays from a
#     point in its chest (the outermost crossing each way). Ears (pointed, a dusky inside), front legs and paws, the hind
#     paws' toes and the tail are their own small shapes.
#   - The shader draws short black fur (fine streaks, a cool blue-grey sheen where it turns from the light, a soft fuzz
#     at the silhouette), yellow-green eyes with slit pupils and a small glint, a dark nose and mouth, dusky ear insides.
#   - Alive in its shader, from TIME on its own clock: it breathes, turns its head to look about (slow turns and long
#     holds) and cocks it, blinks, flicks an ear now and then, and swishes the end of its tail lazily. Every motion is
#     movement, not light: nothing flashes. The head turn twists the neck above the shoulders only (one field by rest
#     height), so nothing passes through anything. Each cat gets its own time (`phase`, from a fixed-seed
#     RandomNumberGenerator stepped once a cat, a material per phase, six at most).
# Rigid on the chest bone (as lantern_guide_eagle.gd's eagle is): the block it sits on is all chest there, so it never
# sinks in as he runs. Built in its own frame (y up from its seat, +z its front, +x its left), then set on the perch.
# About 4,000 triangles.
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")

const SIZE := 1.0
const YAW := 0.25             # turned this much toward his middle (radians about up): looking a little across his front

# Written as seen (sRGB); sent as plain vectors and turned linear once in the shader.
const PALETTE := {
	"fur": "#141416", "fur_hi": "#3a3d46", "skin": "#3b2b2e", "nose": "#2a2022",
	"iris": "#b4d81e", "iris_hi": "#eef56a", "iris_rim": "#46680a", "pupil": "#050404",
}

const P_FUR := 0.0       # the body and head surface
const P_EAR := 1.0       # COLOR.g 1 the ear's inside
const P_EYE := 2.0
const P_LIMB := 3.0      # legs and paws
const P_TAIL := 4.0      # UV2.x along (0 root .. 1 tip)

const CORE := Vector3(0.0, 0.09, 0.008)
const NECK := Vector3(0.0, 0.118, 0.016)
const HEAD := Vector3(0.0, 0.156, 0.03)
const EYE := Vector3(0.0168, 0.161, 0.0605)     # its left eye's middle (x mirrored)
const EAR_BASE := Vector3(0.0225, 0.181, 0.022)
const EAR_UP := Vector3(0.36, 1.0, -0.12)
const TAIL := [Vector3(0.0, 0.016, -0.055), Vector3(-0.022, 0.009, -0.07), Vector3(-0.052, 0.007, -0.05),
		Vector3(-0.066, 0.006, -0.01), Vector3(-0.058, 0.007, 0.032), Vector3(-0.032, 0.009, 0.058), Vector3(-0.004, 0.012, 0.068)]

static var _cache := {}
static var _count := 0


static func add(sk: Skeleton3D, perch: Vector3, side := -1.0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7331 + _count * 6007
	_count += 1
	var phase := snappedf(rng.randf() * 100.0, 100.0 / 6.0)
	var att := BoneAttachment3D.new()
	att.bone_name = "chest"
	att.name = "TheoDemon_CatMount"
	sk.add_child(att)
	var mi := MeshInstance3D.new()
	mi.name = "TheoDemon_Cat"
	mi.mesh = mesh()
	mi.material_override = material(phase)
	mi.transform = K.space("chest") * Transform3D(Basis(Vector3.UP, YAW * -side).scaled(Vector3.ONE * SIZE), perch)
	att.add_child(mi)


# ================================================================ the shape (its own frame)

static func _ell(q: Vector3, r: Vector3) -> float:
	var k0 := Vector3(q.x / r.x, q.y / r.y, q.z / r.z).length()
	var k1 := Vector3(q.x / (r.x * r.x), q.y / (r.y * r.y), q.z / (r.z * r.z)).length()
	return k0 * (k0 - 1.0) / maxf(k1, 1e-9)


static func _smin(a: float, b: float, k: float) -> float:
	var h := clampf(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
	return lerpf(b, a, h) - k * h * (1.0 - h)


static func sdf(p: Vector3) -> float:
	var ax := Vector3(absf(p.x), p.y, p.z)
	var d := _ell(p - Vector3(0.0, 0.05, -0.014), Vector3(0.045, 0.052, 0.054))           # the body, sitting
	d = _smin(d, _ell(p - Vector3(0.0, 0.026, -0.024), Vector3(0.05, 0.03, 0.05)), 0.02)   # haunches spread under it
	d = _smin(d, _ell(p - Vector3(0.0, 0.086, 0.02), Vector3(0.032, 0.044, 0.03)), 0.016)  # the chest
	d = _smin(d, _ell(p - Vector3(0.0, 0.122, 0.022), Vector3(0.026, 0.028, 0.026)), 0.014)   # the neck
	var hd := _ell(p - HEAD, Vector3(0.039, 0.032, 0.034))                                  # the head
	hd = _smin(hd, _ell(ax - Vector3(0.019, 0.147, 0.043), Vector3(0.021, 0.017, 0.019)), 0.008)   # cheeks
	hd = _smin(hd, _ell(p - Vector3(0.0, 0.143, 0.062), Vector3(0.0155, 0.0115, 0.012)), 0.006)   # the muzzle
	hd = _smin(hd, _ell(p - Vector3(0.0, 0.166, 0.05), Vector3(0.022, 0.012, 0.016)), 0.008)      # the brow
	d = _smin(d, hd, 0.012)
	return maxf(d, -p.y)        # (flat where it sits)


static func _ray(dir: Vector3) -> float:
	var r := 0.16
	while r > 0.0 and sdf(CORE + dir * r) > 0.0:
		r -= 0.0015
	var lo := maxf(r, 0.0)
	var hi := r + 0.0015
	for i in 18:
		var mid := (lo + hi) * 0.5
		if sdf(CORE + dir * mid) < 0.0:
			lo = mid
		else:
			hi = mid
	return (lo + hi) * 0.5


# The head's surface the way `dir` points from HEAD (for the eyes).
static func _head_hit(dir: Vector3) -> Vector3:
	var lo := 0.0
	var hi := 0.08
	for i in 22:
		var mid := (lo + hi) * 0.5
		if sdf(HEAD + dir * mid) < 0.0:
			lo = mid
		else:
			hi = mid
	return HEAD + dir * (lo + hi) * 0.5


static func mesh() -> ArrayMesh:
	if _cache.has("cat"):
		return _cache["cat"]
	var b := K.Bag.new()
	b.use(["chest"])
	# the body and head: rows by angle from straight down, columns round; closer through the head
	b.group()
	b.paint(Color(1, 1, 1, 1), P_FUR)
	var lat := 30
	var lon := 36
	var rows := []
	for i in lat + 1:
		var u := float(i) / lat
		var th := PI * (u - 0.12 * sin(TAU * u) / TAU * 2.0)
		var row := []
		for j in lon:
			var ph := TAU * j / lon
			var d := Vector3(sin(th) * sin(ph), -cos(th), sin(th) * cos(ph))
			row.append(CORE + d * _ray(d))
		rows.append(row)
	b.grid(rows, func(p: Vector3) -> Vector3: return p - CORE, true)
	# the ears
	for s: float in [-1.0, 1.0]:
		_ear(b, s)
	# the eyes: flattened almonds set into the face
	for s: float in [-1.0, 1.0]:
		var e := Vector3(EYE.x * s, EYE.y, EYE.z)
		var dir := (e - HEAD).normalized()
		var c := _head_hit(dir) - dir * 0.0026
		var nz := dir
		var xa := Vector3.UP.cross(nz).normalized() * -1.0
		var ya := nz.cross(xa).normalized()
		b.group()
		b.paint(Color(1, 1, 1, 1), P_EYE)
		b.blob(c, 8, 12, func(dv: Vector3) -> Vector3:
			return xa * dv.x * 0.0088 + ya * dv.y * 0.0068 + nz * dv.z * 0.0042)
	# the front legs and paws, the hind paws' toes
	b.paint(Color(1, 1, 1, 1), P_LIMB)
	for s: float in [-1.0, 1.0]:
		var top := Vector3(0.016 * s, 0.072, 0.03)
		var bot := Vector3(0.0175 * s, 0.008, 0.044)
		b.group()
		b.round_tube(K.spline([top, top.lerp(bot, 0.5) + Vector3(0, 0, 0.004), bot], 8), Vector3.FORWARD, 8, func(t: float) -> float:
			return lerpf(0.0105, 0.0078, t))
		b.group()
		b.blob(Vector3(0.0175 * s, 0.0066, 0.05), 5, 10, func(dv: Vector3) -> Vector3:
			return Vector3(dv.x * 0.0105, maxf(dv.y, -0.62) * 0.0068, dv.z * 0.0135))
		b.group()
		b.blob(Vector3(0.042 * s, 0.006, 0.018), 5, 10, func(dv: Vector3) -> Vector3:
			return Vector3(dv.x * 0.012, maxf(dv.y, -0.6) * 0.0065, dv.z * 0.016))
	# the tail: round its right side and over the front of its paws
	var path := K.spline(TAIL, 30)
	var cnt := path.size()
	var fr: Array = K.frames(path, Vector3.UP)
	var rings := []
	var u2 := []
	for i in cnt:
		var t := float(i) / (cnt - 1)
		var r := lerpf(0.0105, 0.0078, t) * (1.0 - 0.55 * pow(smoothstep(0.86, 1.0, t), 2.0))
		var ring := []
		for j in 8:
			var a := TAU * j / 8.0
			ring.append((path[i] as Vector3) + ((fr[i][0] as Vector3) * cos(a) + (fr[i][1] as Vector3) * sin(a)) * r)
		rings.append(ring)
		u2.append(Vector2(t, 0.0))
	b.group()
	b.paint(Color(1, 1, 1, 1), P_TAIL)
	b.tube(rings, true, u2)
	_cache["cat"] = b.commit_rigid()
	return _cache["cat"]


# An ear: a pointed cone, wide at the base, flattened front to back, its front hollowed (the inside, COLOR.g 1).
static func _ear(b, s: float) -> void:
	var base := Vector3(EAR_BASE.x * s, EAR_BASE.y, EAR_BASE.z)
	var up := Vector3(EAR_UP.x * s, EAR_UP.y, EAR_UP.z).normalized()
	var fw := Vector3(0.0, 0.0, 1.0)
	fw = (fw - up * fw.dot(up)).normalized()
	var sd := up.cross(fw).normalized()
	var h := 0.034
	var rings := []
	var cols := []
	var n := 10
	for i in 6:
		var t := float(i) / 5.0
		var w := 0.0165 * (1.0 - t) + 0.0006
		var th := 0.0068 * (1.0 - t) + 0.0004
		var ring := []
		for j in n:
			var a := TAU * j / n
			var x := cos(a) * w
			var z := sin(a) * th
			if z > 0.0:
				z *= 0.35                 # (the front hollowed: nearly flat, the inside)
			ring.append(base - up * 0.006 + up * (t * h) + sd * x + fw * z)
		rings.append(ring)
	b.group()
	var start: int = b.v.size()
	b.paint(Color(1, 1, 1, 1), P_EAR)
	b.tube(rings, true)
	# (the inside: front-facing vertices take COLOR.g 1)
	for k in range(start, b.v.size()):
		var q: Vector3 = b.v[k] - base
		if q.dot(fw) > 0.0006:
			b.col[k] = Color(1, 1, 1, 1)
		else:
			b.col[k] = Color(1, 0, 1, 1)


# ================================================================ the material

static func material(phase: float) -> ShaderMaterial:
	var params := {"phase": phase}
	for k in PALETTE:
		var c := Color(PALETTE[k])
		params[k + "_col"] = Vector3(c.r, c.g, c.b)
	return K.material("theo_demon_cat", SHADER.replace("$EYE", "vec3(%.5f, %.5f, %.5f)" % [EYE.x, EYE.y, EYE.z]) \
			.replace("$NECK", "vec3(%.5f, %.5f, %.5f)" % [NECK.x, NECK.y, NECK.z]) \
			.replace("$EAR", "vec3(%.5f, %.5f, %.5f)" % [EAR_BASE.x, EAR_BASE.y, EAR_BASE.z]) \
			.replace("$TAIL0", "vec3(%.5f, %.5f, %.5f)" % [TAIL[0].x, TAIL[0].y, TAIL[0].z]), params)


const SHADER := """
shader_type spatial;
render_mode diffuse_burley;
uniform vec3 fur_col; uniform vec3 fur_hi_col; uniform vec3 skin_col; uniform vec3 nose_col;
uniform vec3 iris_col; uniform vec3 iris_hi_col; uniform vec3 iris_rim_col; uniform vec3 pupil_col;
uniform float phase;
uniform vec4 pose = vec4(0.0);     // (review renders) w > 0.5 holds the head's yaw and cock at x, y and the blink at z
varying vec3 lp;
varying float part;
varying vec2 fuv2;
varying vec4 vc;
varying float blink;

const vec3 EYE = $EYE;
const vec3 NECK = $NECK;
const vec3 EAR = $EAR;
const vec3 TAIL0 = $TAIL0;

uint hu(uint x) { x ^= x >> 16u; x *= 0x7feb352du; x ^= x >> 15u; x *= 0x846ca68bu; x ^= x >> 16u; return x; }
float hf(float n) { return float(hu(uint(int(floor(n)) + 100000))) / 4294967295.0; }
float h3(vec3 p) { ivec3 i = ivec3(floor(p)) + ivec3(50000); return float(hu(uint(i.x) * 73856093u ^ hu(uint(i.y) * 19349663u ^ hu(uint(i.z) * 83492791u)))) / 4294967295.0; }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
vec3 rot_y(vec3 v, float a) { float c = cos(a); float s = sin(a); return vec3(v.x * c + v.z * s, v.y, -v.x * s + v.z * c); }
vec3 rot_z(vec3 v, float a) { float c = cos(a); float s = sin(a); return vec3(v.x * c - v.y * s, v.x * s + v.y * c, v.z); }
vec3 rot_x(vec3 v, float a) { float c = cos(a); float s = sin(a); return vec3(v.x, v.y * c - v.z * s, v.y * s + v.z * c); }

// holds, then a slow turn to the next: one value (-1..1) a look, from a hash
float look(float t, float per, float seed) {
	float k = floor(t / per);
	float f = fract(t / per);
	float a0 = hf(k * 7.0 + seed) * 2.0 - 1.0;
	float a1 = hf((k + 1.0) * 7.0 + seed) * 2.0 - 1.0;
	return mix(a0, a1, smoothstep(0.78, 0.95, f));
}

void vertex() {
	lp = CUSTOM0.xyz;
	part = CUSTOM0.w;
	fuv2 = UV2;
	vc = COLOR;
	float t = TIME + phase;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	float yaw = 0.55 * look(t, 4.3, 3.0);
	float cock = 0.16 * look(t + 1.7, 5.9, 17.0);
	// a blink every few seconds (a quick close and open: the lid is painted, nothing moves)
	float bt = fract(t / 4.7 + hf(floor(t / 4.7) * 3.0 + 1.0) * 0.4);
	blink = smoothstep(0.0, 0.03, bt) * (1.0 - smoothstep(0.05, 0.09, bt));
	if (pose.w > 0.5) { yaw = pose.x; cock = pose.y; blink = pose.z; }
	// breathing: the body swells a little from its middle
	float br = 0.5 + 0.5 * sin(t * 2.1);
	float body_w = 1.0 - smoothstep(0.1, 0.13, lp.y);
	if (part < 0.5 || part > 2.5 && part < 3.5) {
		vec2 rd = vec2(lp.x, lp.z + 0.01);
		v.xz += rd * 0.025 * br * body_w * smoothstep(0.02, 0.06, lp.y);
	}
	// an ear flicked back now and then (one at a time)
	if (part > 0.5 && part < 1.5) {
		float side = lp.x > 0.0 ? 1.0 : -1.0;
		float et = fract(t / 6.3 + (side > 0.0 ? 0.0 : 0.5));
		float flick = smoothstep(0.0, 0.03, et) * (1.0 - smoothstep(0.06, 0.12, et)) * step(0.4, hf(floor(t / 6.3) * 5.0 + side));
		vec3 eb = vec3(EAR.x * side, EAR.y, EAR.z);
		v = eb + rot_x(rot_z(v - eb, -0.35 * flick * side), -0.3 * flick);
		n = rot_x(rot_z(n, -0.35 * flick * side), -0.3 * flick);
	}
	// the tail's end swishes lazily from side to side, the tip lifting with it
	if (part > 3.5) {
		float s = fuv2.x;
		float sw = 0.3 * sin(t * 0.85) + 0.12 * sin(t * 2.3 + 1.0);
		float a = sw * smoothstep(0.35, 1.0, s) * s;
		vec3 piv = TAIL0 + vec3(-0.058, 0.0, -0.01);
		v = piv + rot_y(v - piv, a);
		n = rot_y(n, a);
		v.y += 0.012 * smoothstep(0.75, 1.0, s) * (0.5 + 0.5 * sin(t * 0.85 + 1.2));
	}
	// the head: turned and cocked about the top of the neck (weighted up the neck, so it twists, never shears)
	float hw = (part > 0.5 && part < 2.5) ? 1.0 : smoothstep(0.108, 0.132, lp.y) * (part < 0.5 ? 1.0 : 0.0);
	if (hw > 0.0) {
		vec3 q = v - NECK;
		q = rot_y(rot_z(q, cock * hw), yaw * hw);
		v = NECK + q;
		n = rot_y(rot_z(n, cock * hw), yaw * hw);
	}
	VERTEX = v;
	NORMAL = normalize(n);
}

void fragment() {
	vec3 nv = normalize(NORMAL);
	vec3 vv = normalize(VIEW);
	float facing = clamp(dot(nv, vv), 0.0, 1.0);
	vec3 c = fur_col;
	float rough = 0.7;
	float spec = 0.3;
	vec3 emit = vec3(0.0);
	if (part < 1.5 || part > 2.5) {
		// short black fur: fine streaks lying back and down, a cool sheen where it turns away, fuzz at the edge
		float k = 900.0;
		float st = n3(vec3(lp.x * k, lp.y * 260.0, lp.z * k));
		st = mix(st, 0.5, smoothstep(0.3, 1.0, length(fwidth(lp)) * k));
		c = fur_col * (0.8 + 0.45 * st);
		float sheen = pow(1.0 - facing, 2.0);
		c = mix(c, fur_hi_col, sheen * 0.55);
		if (part > 0.5 && part < 1.5 && vc.g > 0.5) {
			// inside the ear: dusky skin, a few pale hairs at its edge
			c = mix(skin_col, fur_hi_col, 0.25 * st);
		}
		// the nose and mouth on the muzzle
		vec3 q = lp - vec3(0.0, 0.1475, 0.0735);
		float nose = 1.0 - smoothstep(0.0, 0.0012, max(abs(q.x) - 0.0042 + q.y * 0.9, abs(q.y + 0.0012) - 0.0024));
		c = mix(c, nose_col, nose * step(0.06, lp.z) * (part < 0.5 ? 1.0 : 0.0));
		vec3 mq = lp - vec3(0.0, 0.139, 0.071);
		float mouth = exp(-pow(mq.x / 0.0006, 2.0)) * step(0.0, mq.y) * step(mq.y, 0.004);
		mouth += exp(-pow((mq.y + 0.0006 * pow(abs(mq.x) / 0.004, 2.0) * 4.0) / 0.0006, 2.0)) * step(abs(mq.x), 0.0055);
		c = mix(c, vec3(0.0), clamp(mouth, 0.0, 1.0) * 0.6 * step(0.064, lp.z) * (part < 0.5 ? 1.0 : 0.0));
		rough = 0.62;
		spec = 0.35;
	} else {
		// an eye: yellow-green, paler round a slit pupil, a dark rim, a glint; the lid comes down over it in a blink
		float side = lp.x > 0.0 ? 1.0 : -1.0;
		vec3 q = lp - vec3(EYE.x * side, EYE.y, EYE.z);
		vec2 e = vec2(q.x * side, q.y);
		float r = length(e / vec2(0.0074, 0.0062));
		vec3 ic = mix(iris_hi_col, iris_col, smoothstep(0.1, 0.65, r));
		ic = mix(ic, iris_rim_col, smoothstep(0.75, 1.05, r));
		float slit = 1.0 - smoothstep(0.0009, 0.0015, abs(e.x) + 0.12 * max(abs(e.y) - 0.002, 0.0));
		c = mix(ic, pupil_col, slit);
		float glint = 1.0 - smoothstep(0.0009, 0.0014, length(e - vec2(-0.0022, 0.0022)));
		c = mix(c, vec3(1.0), glint * 0.9);
		emit = pow(ic, vec3(2.2)) * 0.35 * (1.0 - slit);
		rough = 0.12;
		spec = 0.6;
		float lid = 0.0068 - 0.0136 * blink;
		if (e.y > lid) {
			c = fur_col * 1.1;
			emit = vec3(0.0);
			rough = 0.65;
			spec = 0.3;
		}
	}
	ALBEDO = pow(clamp(c, 0.0, 1.0), vec3(2.2));
	ROUGHNESS = rough;
	SPECULAR = spec;
	EMISSION = emit;
	RIM = 0.35;
	RIM_TINT = 0.6;
}
"""
