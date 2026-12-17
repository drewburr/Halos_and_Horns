# Angel Theo's cat (Dec 15): the all-black cat with yellow-green eyes (Dec 16: were amber) that sits on his shoulder in the picture, a tiny gold halo
# of its own over its head. Sitting up, its front paws together, its tail curled round its feet. Built in its own frame
# (metres, its feet's middle at the origin, +Z the way it faces, +Y up) and put on his shoulder rigid on the chest bone
# (lantern_guide_eagle.gd's way: a BoneAttachment3D, the mesh committed rigid); alive in its shader on its own clock
# (`phase`, from its own fixed-seed RandomNumberGenerator, snapped to six values so the material cache stays small):
# it breathes, looks about and holds each look, flicks an ear now and then, swishes its tail's tip slowly and gives a
# slow cat's blink. Everything is gentle (no flashing; the halo's glow steady).
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")

const SIZE := 1.22             # (first guess: about two thirds of his head's height, as in the picture)
const YAW := -0.35             # turned this much toward his right (radians about up): it looks out past his shoulder
const SHIFT := Vector3(0.0, 0.004, -0.004)

# Colours as seen (first guesses from the picture; the shader turns them linear once).
const PALETTE := {
	"fur": "#161417", "fur_hi": "#4a4652", "inner_ear": "#4a3438", "nose": "#2c2427",
	"iris": "#b4d81e", "iris_out": "#5c8a0e", "iris_in": "#eef56a", "pupil": "#060505",
	"gold": "#e6bd5c", "gold_hi": "#fff0b8",
}

const P_BODY := 0.0
const P_HEAD := 1.0
const P_EAR := 2.0     # COLOR.r: its side (0 its right .. 1 its left); UV.y along (0 base, 1 tip)
const P_TAIL := 3.0    # UV.y along (0 root .. 1 tip)
const P_LEG := 4.0
const P_HALO := 5.0

const NECK := Vector3(0.0, 0.142, 0.018)    # the head turns about this
const EYE := Vector3(0.0158, 0.1815, 0.0)   # (x, y of its eyes; painted on the head)

static var _cache := {}
static var _count := 0


static func add(sk: Skeleton3D, perch: Vector3) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5150 + _count * 7919
	_count += 1
	var phase := snappedf(rng.randf() * 100.0, 100.0 / 6.0)
	var att := BoneAttachment3D.new()
	att.bone_name = "chest"
	att.name = "TA_CatMount"
	sk.add_child(att)
	var mi := MeshInstance3D.new()
	mi.name = "TA_Cat"
	mi.mesh = _mesh()
	mi.material_override = material(phase)
	mi.transform = K.space("chest") * Transform3D(Basis(Vector3.UP, YAW).scaled(Vector3.ONE * SIZE), perch + SHIFT)
	att.add_child(mi)


# ================================================================ the shape: signed distances, cast from a middle

static func _ell(q: Vector3, c: Vector3, r: Vector3) -> float:
	var d := (q - c) / r
	var k0 := d.length()
	var k1 := (d / r).length()
	return k0 * (k0 - 1.0) / maxf(k1, 1e-6)


static func _smin(a: float, b: float, k: float) -> float:
	var h := clampf(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
	return lerpf(b, a, h) - k * h * (1.0 - h)


# The body sitting up: the haunches wide and low, the chest narrower, leaning a little forward, the neck.
static func body_sd(q: Vector3) -> float:
	var d := _ell(q, Vector3(0, 0.042, -0.026), Vector3(0.05, 0.044, 0.056))
	d = _smin(d, _ell(q, Vector3(0, 0.064, 0.008), Vector3(0.042, 0.042, 0.042)), 0.02)
	d = _smin(d, _ell(q, Vector3(0, 0.104, 0.016), Vector3(0.033, 0.052, 0.034)), 0.02)
	d = _smin(d, _ell(q, Vector3(0, 0.14, 0.016), Vector3(0.024, 0.026, 0.024)), 0.012)
	return maxf(d, -q.y)


# The head: a round skull, full cheeks, a small muzzle and chin; the eyes a little domed.
static func head_sd(q: Vector3) -> float:
	var ax := absf(q.x)
	var a := Vector3(ax, q.y, q.z)
	var d := _ell(a, Vector3(0, 0.178, 0.03), Vector3(0.035, 0.031, 0.031))
	d = _smin(d, _ell(a, Vector3(0, 0.167, 0.04), Vector3(0.039, 0.021, 0.025)), 0.012)
	d = _smin(d, _ell(a, Vector3(0.006, 0.164, 0.06), Vector3(0.012, 0.011, 0.012)), 0.006)
	d = _smin(d, _ell(a, Vector3(0, 0.155, 0.055), Vector3(0.01, 0.008, 0.009)), 0.006)
	d = _smin(d, _ell(a, Vector3(EYE.x, EYE.y, 0.054), Vector3(0.0085, 0.0068, 0.0055)), 0.004)
	return d


# How far from c along dir the surface of sd is (from inside out: steps, then halving).
static func _cast(c: Vector3, dir: Vector3, sd: Callable, far := 0.12) -> float:
	var t := 0.0
	var step := 0.004
	while t < far:
		if float(sd.call(c + dir * (t + step))) > 0.0:
			var lo := t
			var hi := t + step
			for i in 14:
				var m := (lo + hi) * 0.5
				if float(sd.call(c + dir * m)) > 0.0:
					hi = m
				else:
					lo = m
			return (lo + hi) * 0.5
		t += step
	return far


static func _mesh() -> ArrayMesh:
	if _cache.has("mesh"):
		return _cache["mesh"]
	var b := K.Bag.new()
	b.use(["chest"])
	# the body
	b.group()
	b.paint(Color(1, 1, 1, 1), P_BODY)
	var bc := Vector3(0, 0.07, -0.006)
	b.blob(bc, 16, 24, func(d: Vector3) -> Vector3: return d * _cast(bc, d, body_sd))
	# the head
	b.group()
	b.paint(Color(1, 1, 1, 1), P_HEAD)
	var hc := Vector3(0, 0.172, 0.034)
	b.blob(hc, 20, 28, func(d: Vector3) -> Vector3: return d * _cast(hc, d, head_sd, 0.08))
	# the ears: tall rounded triangles, a little cupped, turned a touch outward
	for s: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(0.5 + 0.5 * s, 0, 0, 1), P_EAR)
		var base := Vector3(0.022 * s, 0.196, 0.026)
		var tip := Vector3(0.033 * s, 0.229, 0.019)
		var across := Vector3(cos(0.35) * s, -sin(0.35) * 0.4, 0.0).normalized()
		var fwd := Vector3(0.25 * s, 0.05, 1.0).normalized()
		var rings := []
		for i in 8:
			var t := float(i) / 7.0
			var c := base.lerp(tip, t) - fwd * 0.003 * sin(t * PI)
			var w := 0.0145 * pow(1.0 - t, 0.85) + 0.0008
			var th := 0.0045 * (1.0 - t) + 0.0008
			var ring := []
			for j in 10:
				var a := TAU * j / 10.0
				var cu := -0.0035 * (1.0 - t) * (1.0 - pow(cos(a), 2.0)) * step_f(sin(a))   # (the cup in its front)
				ring.append(c + across * cos(a) * w + fwd * (sin(a) * th + cu))
			rings.append(ring)
		b.tube(rings, true)
	# the front legs and paws: straight down from the chest, the paws together
	for s: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(1, 1, 1, 1), P_LEG)
		var top := Vector3(0.017 * s, 0.1, 0.03)
		var foot := Vector3(0.016 * s, 0.009, 0.05)
		b.round_tube([top, top.lerp(foot, 0.35) + Vector3(0, 0, 0.004), top.lerp(foot, 0.7) + Vector3(0, 0, 0.003), foot],
				Vector3.FORWARD, 10, func(t: float) -> float: return lerpf(0.0125, 0.009, t), false)
		b.group()
		var pc := Vector3(0.0165 * s, 0.009, 0.055)
		b.blob(pc, 8, 12, func(d: Vector3) -> Vector3:
			return Vector3(d.x * 0.0115, d.y * (0.009 if d.y > 0.0 else 0.0085), d.z * (0.016 if d.z > 0.0 else 0.01)))
	# the tail: from behind the haunch round its left side, its tip laid over the front paws
	b.group()
	b.paint(Color(1, 1, 1, 1), P_TAIL)
	var path := []
	for i in 19:
		var t := float(i) / 18.0
		var a := lerpf(-PI * 0.5, PI * 0.3, t)             # round from behind (-z) to the front, on its left (+x)
		var r := lerpf(0.058, 0.064, t)
		var y := 0.016 + 0.01 * (1.0 - t) * (1.0 - t) + 0.01 * smoothstep(0.75, 1.0, t)
		path.append(Vector3(cos(a) * r * 0.85, y, sin(a) * r - 0.012))
	path[0] = Vector3(0.0, 0.03, -0.074)
	b.round_tube(path, Vector3.UP, 8, func(t: float) -> float: return lerpf(0.0105, 0.0072, t) * (1.0 - 0.35 * smoothstep(0.88, 1.0, t)), true)
	# its halo: a tiny gold ring over its head, tipped back a little
	b.group()
	b.paint(Color(1, 1, 1, 1), P_HALO)
	var ring_c := Vector3(0.0, 0.248, 0.018)
	var ring_path := []
	for i in 31:
		var a := TAU * float(i % 30) / 30.0
		ring_path.append(ring_c + Basis(Vector3.RIGHT, -0.22) * Vector3(cos(a) * 0.023, 0.0, sin(a) * 0.023))
	b.round_tube(ring_path, Vector3.UP, 6, func(_t: float) -> float: return 0.0026, false)
	_cache["mesh"] = b.commit_rigid()
	return _cache["mesh"]


static func step_f(x: float) -> float:
	return 1.0 if x > 0.0 else 0.0


# ================================================================ the material

static func material(phase: float) -> ShaderMaterial:
	var params := {"phase": phase}
	for k in PALETTE:
		params[k + "_col"] = Color(PALETTE[k]).linear_to_srgb()
	return K.material("theo_angel_cat", SHADER, params)


const SHADER := """
shader_type spatial;
render_mode diffuse_burley;
uniform vec3 fur_col; uniform vec3 fur_hi_col; uniform vec3 inner_ear_col; uniform vec3 nose_col;
uniform vec3 iris_col; uniform vec3 iris_out_col; uniform vec3 iris_in_col; uniform vec3 pupil_col;
uniform vec3 gold_col; uniform vec3 gold_hi_col;
uniform float phase;
uniform vec4 pose = vec4(0.0);     // (review renders) w > 0.5 holds the head's yaw, pitch and the blink at x, y, z
varying vec3 lp;
varying float part;
varying vec4 vc;
varying vec2 fuv;

const vec3 NECK = vec3(0.0, 0.142, 0.018);
const vec2 EYE = vec2(0.0158, 0.1815);

uint hu(uint x) { x ^= x >> 16u; x *= 0x7feb352du; x ^= x >> 15u; x *= 0x846ca68bu; x ^= x >> 16u; return x; }
float hf(float n) { return float(hu(uint(int(floor(n)) + 100000))) / 4294967295.0; }
float h3(vec3 p) { ivec3 i = ivec3(floor(p)) + ivec3(50000); return float(hu(uint(i.x) * 73856093u ^ hu(uint(i.y) * 19349663u ^ hu(uint(i.z) * 83492791u)))) / 4294967295.0; }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
vec3 rot_x(vec3 v, float a) { float c = cos(a); float s = sin(a); return vec3(v.x, v.y * c - v.z * s, v.y * s + v.z * c); }
vec3 rot_y(vec3 v, float a) { float c = cos(a); float s = sin(a); return vec3(v.x * c + v.z * s, v.y, -v.x * s + v.z * c); }
vec3 rot_z(vec3 v, float a) { float c = cos(a); float s = sin(a); return vec3(v.x * c - v.y * s, v.x * s + v.y * c, v.z); }

// holds, then an unhurried turn to the next: one value (-1..1) a look, from a hash
float look(float t, float per, float seed) {
	float k = floor(t / per);
	float f = fract(t / per);
	float a0 = hf(k * 7.0 + seed) * 2.0 - 1.0;
	float a1 = hf((k + 1.0) * 7.0 + seed) * 2.0 - 1.0;
	return mix(a0, a1, smoothstep(0.8, 0.95, f));
}

// a slow cat's blink now and then (0 open .. 1 shut): about every 7 s, closing and opening over most of a second
float blink_at(float t) {
	float c = floor(t / 7.0);
	float bt = t - c * 7.0 - hf(c * 3.0 + 1.0) * 4.0;
	float shut = smoothstep(0.0, 0.35, bt) * (1.0 - smoothstep(0.55, 0.95, bt));
	return shut * step(0.35, hf(c * 5.0 + 2.0));
}

void vertex() {
	lp = CUSTOM0.xyz;
	part = CUSTOM0.w;
	vc = COLOR;
	fuv = UV;
	float t = TIME + phase;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	// breathing: the chest and flanks swell a little out from the middle
	float br = 0.5 + 0.5 * sin(t * 2.6);
	vec2 rd = vec2(lp.x, lp.z + 0.005);
	float rl = length(rd);
	vec2 rdir = rl > 0.0001 ? rd / rl : vec2(0.0);
	float wb = smoothstep(0.02, 0.06, lp.y) * (1.0 - smoothstep(0.11, 0.14, lp.y)) * step(part, 0.5);
	v.xz += rdir * 0.0009 * br * wb;
	// the tail's last third swishes slowly side to side, the very tip lifting
	if (part > 2.5 && part < 3.5) {
		float k = smoothstep(0.55, 1.0, fuv.y);
		float sw = sin(t * 1.3 + 0.6 * sin(t * 0.37)) * (0.6 + 0.4 * sin(t * 0.21));
		v.z += 0.012 * k * k * sw;
		v.y += 0.006 * k * k * (0.5 + 0.5 * sin(t * 0.9));
	}
	// an ear's flick now and then (each its own clock), about its base
	if (part > 1.5 && part < 2.5) {
		float side = vc.r * 2.0 - 1.0;
		float c = floor((t + side * 2.3) / 6.0);
		float ft = t + side * 2.3 - c * 6.0 - hf(c * 9.0 + side) * 3.5;
		float fl = smoothstep(0.0, 0.08, ft) * (1.0 - smoothstep(0.12, 0.3, ft)) * step(0.4, hf(c * 13.0 + side * 3.0));
		vec3 base = vec3(0.022 * side, 0.196, 0.026);
		vec3 q = rot_y(v - base, -side * 0.5 * fl);
		n = rot_y(n, -side * 0.5 * fl);
		v = base + q;
	}
	// the head: looks about and holds each look, a small tilt now and then (the ears and the halo with it)
	float tw = t + 0.4 * sin(t * 0.23);
	float yaw = 0.55 * look(tw, 3.6, 3.0);
	float pitch = 0.12 * look(tw + 1.7, 5.3, 17.0);
	float tilt = 0.14 * look(tw + 0.8, 7.1, 41.0) * smoothstep(0.3, 0.8, abs(look(tw + 0.8, 7.1, 41.0)));
	if (pose.w > 0.5) { yaw = pose.x; pitch = pose.y; tilt = 0.0; }
	float hw = (part > 0.5 && part < 2.5) || part > 4.5 ? 1.0 : 0.0;
	if (part < 0.5) { hw = smoothstep(0.128, 0.152, lp.y) * 0.5; }
	if (hw > 0.0) {
		vec3 q = v - NECK;
		q = rot_z(q, tilt * hw); n = rot_z(n, tilt * hw);
		q = rot_x(q, -pitch * hw); n = rot_x(n, -pitch * hw);
		q = rot_y(q, yaw * hw); n = rot_y(n, yaw * hw);
		v = NECK + q;
	}
	VERTEX = v;
	NORMAL = n;
}

void fragment() {
	float t = TIME + phase;
	vec3 nv = normalize(NORMAL);
	float facing = clamp(dot(nv, VIEW), 0.0, 1.0);
	float fres = pow(1.0 - facing, 2.5);
	vec3 wn = (INV_VIEW_MATRIX * vec4(nv, 0.0)).xyz;
	// black fur: a fine grain, a cool sheen where it faces up and round its outline
	float g = n3(lp * vec3(2600.0, 700.0, 2600.0));
	g = mix(g, 0.5, smoothstep(0.4, 1.2, fwidth(lp.y * 700.0)));
	vec3 c = fur_col * (0.85 + 0.3 * g);
	c = mix(c, fur_hi_col, fres * 0.55 + 0.18 * smoothstep(0.2, 0.9, wn.y) * (0.6 + 0.4 * g));
	float rough = 0.62;
	float spec = 0.35;
	float metal = 0.0;
	vec3 em = vec3(0.0);
	if (part > 0.5 && part < 1.5) {
		// the face: its yellow-green eyes (a slit pupil, a bright ring round it, a steady catch-light), a dark nose
		float ax = abs(lp.x);
		float blink = pose.w > 0.5 ? pose.z : blink_at(t);
		vec2 e = vec2(ax - EYE.x, lp.y - EYE.y);
		e = vec2(e.x * 0.94 + e.y * 0.34, -e.x * 0.34 + e.y * 0.94);       // (tipped up at the outer corner)
		float eh = 0.0062 * (1.0 - 0.95 * blink);
		vec2 ed = e / vec2(0.0083, eh);
		float er = length(ed);
		float fw = max(fwidth(er), 1e-4);
		float in_e = (1.0 - smoothstep(1.0 - fw, 1.0 + fw, er)) * step(0.045, lp.z);
		if (in_e > 0.0) {
			vec2 ir = vec2(ax - EYE.x, lp.y - EYE.y) / 0.0064;
			float r = length(ir);
			vec3 eye = mix(iris_in_col, iris_col, smoothstep(0.1, 0.55, r));
			eye = mix(eye, iris_out_col, smoothstep(0.6, 1.0, r));
			eye *= 0.92 + 0.12 * n3(vec3(atan(ir.y, ir.x) * 12.0, r * 6.0, 1.0));
			float sl = abs(lp.x - sign(lp.x) * EYE.x) / (0.0011 * (1.0 + 0.3 * sin(t * 0.13)));
			float pup = 1.0 - smoothstep(0.8, 1.2, sl + pow(abs(lp.y - EYE.y) / 0.0068, 4.0));
			eye = mix(eye, pupil_col, pup);
			eye *= 1.0 - 0.35 * smoothstep(0.55, 1.0, er);                    // (the lid's shadow round its rim)
			vec2 cl = vec2(ax - EYE.x + 0.0022 * sign(lp.x) * 0.0, lp.y - EYE.y - 0.0022);
			eye = mix(eye, vec3(1.0, 0.98, 0.92), (1.0 - smoothstep(0.0009, 0.0015, length(cl - vec2(-0.002, 0.0)))) * 0.9);
			c = mix(c, eye, in_e);
			em = mix(em, pow(iris_col, vec3(2.2)) * 0.12, in_e * (1.0 - pup));
			rough = mix(rough, 0.12, in_e);
			spec = mix(spec, 0.6, in_e);
		}
		// the nose: a small dark triangle at the muzzle's top, the line down to the mouth
		vec2 nq = vec2(ax, lp.y - 0.1688);
		float nose = step(nq.y, 0.0025) * step(-0.0035, nq.y) * step(nq.x, 0.0045 * (nq.y + 0.0035) / 0.006 + 0.0005) * step(0.062, lp.z);
		c = mix(c, nose_col, nose * 0.9);
		float mouth = (1.0 - smoothstep(0.0003, 0.0007, ax)) * step(lp.y, 0.1655) * step(0.1595, lp.y);
		mouth = max(mouth, (1.0 - smoothstep(0.0003, 0.0007, abs(lp.y - 0.1598 - 0.06 * pow(ax, 1.3)))) * step(ax, 0.008));
		c = mix(c, fur_col * 0.5, mouth * step(0.058, lp.z) * 0.8);
		// pale whisker spots on the muzzle
		float ws = step(0.058, lp.z) * step(0.003, ax) * step(ax, 0.013) * step(0.159, lp.y) * step(lp.y, 0.1665);
		c = mix(c, fur_hi_col, ws * 0.25 * smoothstep(0.6, 0.8, n3(lp * 1800.0)));
	} else if (part > 1.5 && part < 2.5) {
		// an ear: its inside dusky pink-grey, fur round its edge
		float side = vc.r * 2.0 - 1.0;
		vec3 fwd = normalize(vec3(0.25 * side, 0.05, 1.0));
		float front = smoothstep(0.1, 0.6, dot(nv, normalize((VIEW_MATRIX * vec4(fwd, 0.0)).xyz)));
		c = mix(c, inner_ear_col * (0.8 + 0.3 * g), front * (1.0 - smoothstep(0.55, 0.85, fuv.y)) * 0.85);
	} else if (part > 4.5) {
		// its halo: gold, a steady soft glow
		vec3 rv = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, nv), 0.0)).xyz;
		float sky = smoothstep(-0.3, 0.8, rv.y);
		c = mix(gold_col * 0.75, gold_col, sky);
		c = mix(c, gold_hi_col, fres * 0.5 + 0.3 * pow(sky, 6.0));
		metal = 0.6;
		rough = 0.28;
		spec = 0.6;
		em = pow(gold_col, vec3(2.2)) * 0.35;
	}
	ALBEDO = pow(clamp(c, 0.0, 1.0), vec3(2.2));
	ROUGHNESS = rough;
	SPECULAR = spec;
	METALLIC = metal;
	EMISSION = em;
	RIM = 0.3;
	RIM_TINT = 0.6;
}
"""
