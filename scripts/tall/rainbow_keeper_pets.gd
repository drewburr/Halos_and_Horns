# The Rainbow Keeper's little friends (Dec 13): a fluffy yellow duckling sitting on her left shoulder and a baby
# hedgehog peeking out of the satchel at her right hip. ORIGINAL designs, stylized (big heads, bead eyes, so they read
# from across the arena), and kept apart from Friskers' kitten, bunny and bluebird (friskers_pets.gd, friskers_halo.gd).
#   - Built as Friskers' pets are: each in its own frame (y up, +z its front) from smooth-unioned ellipsoids (an SDF
#     sampled along rays from a middle, _sdf_blob: one smooth surface per body and head), the hedgehog's spines little
#     cones; hung rigid on a bone (the duckling on the chest: her shoulder is all chest there; the hedgehog on the hips,
#     with the satchel it sits in), so neither sinks in as she runs.
#   - Alive in their shader, from TIME on their own clock (`phase`, from a fixed-seed RandomNumberGenerator stepped once
#     a pet): the duckling breathes, looks about in quick turns and holds, cocks its head, blinks, and now and then
#     gives its little wings a shake; the hedgehog sniffs (its snout wiggling), looks about, blinks, and now and then
#     ducks down into the satchel and comes back up. Every move is a rotation of a part about its own pivot or a small
#     slide, so nothing comes apart. Nothing faster than a gentle flutter, nothing that glows.
# No particles, no instance uniforms.
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")

const DUCK_SIZE := 1.3
const DUCK_YAW := 0.45         # turned this much toward her left (out over her shoulder)
const DUCK_ROLL := -0.12       # leaning in a little toward her neck, sat on the slope of her shoulder
const DUCK_SHIFT := Vector3(0.0, 0.002, -0.004)
const HOG_SIZE := 1.45

# Part ids (CUSTOM0.w)
const D_BODY := 0.0
const D_HEAD := 1.0
const D_WING := 2.0            # COLOR.r its side (0 its left .. 1 right)
const D_BEAK := 3.0
const D_EYE := 4.0             # COLOR.r its side
const D_FEET := 5.0
const G_HEAD := 10.0           # the face and the head's fur
const G_SPINE := 11.0          # UV2.x along it (0 root .. 1 tip)
const G_EAR := 12.0
const G_EYE := 13.0            # COLOR.r its side
const G_NOSE := 14.0
const G_PAW := 15.0

# The duckling's frame: its seat at the origin
const D_NECK := Vector3(0.0, 0.048, 0.008)
const D_EYEP := Vector3(0.0138, 0.0745, 0.0335)
const D_WINGP := Vector3(0.026, 0.04, 0.004)
# The hedgehog's frame: the satchel's mouth at the origin, +z out of her side
const G_NECK := Vector3(0.0, -0.004, -0.004)
const G_EYEP := Vector3(0.0112, 0.0225, 0.0225)
const G_SNOUT := Vector3(0.0, 0.0105, 0.0445)

static var _cache := {}
static var _count := 0


static func add(sk: Skeleton3D, perch: Vector3, seat: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90210 + _count * 104729
	_count += 1
	var att := BoneAttachment3D.new()
	att.bone_name = "chest"
	att.name = "Rainbow_DuckMount"
	sk.add_child(att)
	var duck := MeshInstance3D.new()
	duck.name = "Rainbow_Duckling"
	duck.mesh = _duck_mesh()
	duck.material_override = material(snappedf(rng.randf() * 100.0, 100.0 / 6.0))
	var db := Basis(Vector3.UP, DUCK_YAW) * Basis(Vector3(0, 0, 1), DUCK_ROLL)
	duck.transform = K.space("chest") * Transform3D(db.scaled(Vector3.ONE * DUCK_SIZE), perch + DUCK_SHIFT)
	att.add_child(duck)
	var att2 := BoneAttachment3D.new()
	att2.bone_name = "hips"
	att2.name = "Rainbow_HogMount"
	sk.add_child(att2)
	var hog := MeshInstance3D.new()
	hog.name = "Rainbow_Hedgehog"
	hog.mesh = _hog_mesh()
	hog.material_override = material(snappedf(rng.randf() * 100.0, 100.0 / 6.0) + 7.0)
	var n: Vector3 = seat[1]
	n = Vector3(n.x, 0.0, n.z).normalized()
	var bx := Vector3.UP.cross(n).normalized()
	var hb := Basis(bx, Vector3.UP, n)
	hog.transform = K.space("hips") * Transform3D(hb.scaled(Vector3.ONE * HOG_SIZE), seat[0])
	att2.add_child(hog)


static func material(phase: float) -> ShaderMaterial:
	return K.material("rainbow_keeper_pets", SHADER, {"phase": phase})


# ================================================================ shapes

static func _ell(p: Vector3, c: Vector3, r: Vector3) -> float:
	var q := (p - c) / r
	return (q.length() - 1.0) * minf(r.x, minf(r.y, r.z))


static func _smin(a: float, b: float, k: float) -> float:
	var h := clampf(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
	return lerpf(b, a, h) - k * h * (1.0 - h)


# A smooth surface round c: along each ray from c, where sdf crosses zero (sdf < 0 inside; c must be inside).
static func _sdf_blob(b, c: Vector3, lat: int, lon: int, sdf: Callable, far := 0.12) -> void:
	b.blob(c, lat, lon, func(d: Vector3) -> Vector3:
		var lo := 0.0
		var hi := far
		for k in 22:
			var mid := (lo + hi) * 0.5
			if float(sdf.call(c + d * mid)) < 0.0:
				lo = mid
			else:
				hi = mid
		return d * (lo + hi) * 0.5)


static func _ell_blob(b, c: Vector3, r: Vector3, lat := 6, lon := 10, bs := Basis()) -> void:
	b.blob(c, lat, lon, func(d: Vector3) -> Vector3: return bs * (d * r))


# ---------------------------------------------------------------- the duckling

static func _duck_body(p: Vector3) -> float:
	var d := _ell(p, Vector3(0, 0.024, -0.004), Vector3(0.028, 0.024, 0.034))
	d = _smin(d, _ell(p, Vector3(0, 0.032, 0.014), Vector3(0.022, 0.022, 0.02)), 0.012)
	# a fluffy little tail tuft, up behind
	d = _smin(d, _ell(p, Vector3(0, 0.036, -0.036), Vector3(0.011, 0.009, 0.012)), 0.008)
	return d


static func _duck_head(p: Vector3) -> float:
	var d := _ell(p, Vector3(0, 0.07, 0.014), Vector3(0.0235, 0.022, 0.0225))
	# full round cheeks, a fluffy crown
	for s: float in [-1.0, 1.0]:
		d = _smin(d, _ell(p, Vector3(0.011 * s, 0.063, 0.022), Vector3(0.013, 0.012, 0.012)), 0.008)
	d = _smin(d, _ell(p, Vector3(0, 0.088, 0.008), Vector3(0.008, 0.006, 0.01)), 0.008)
	return d


static func _duck_mesh() -> ArrayMesh:
	if _cache.has("duck"):
		return _cache["duck"]
	var b := K.Bag.new()
	b.use(["chest"])
	b.group()
	b.paint(Color(1, 1, 1, 1), D_BODY)
	_sdf_blob(b, Vector3(0, 0.028, 0.0), 10, 16, _duck_body)
	# feet: little flat orange paddles peeking out in front under its tummy
	b.paint(Color(1, 1, 1, 1), D_FEET)
	for s: float in [-1.0, 1.0]:
		b.group()
		_ell_blob(b, Vector3(0.012 * s, 0.003, 0.028), Vector3(0.0085, 0.0028, 0.011), 4, 10, Basis(Vector3.UP, 0.25 * s))
	# wings: soft stubby paddles at its sides
	for s: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(0.0 if s > 0.0 else 1.0, 1, 1, 1), D_WING)
		var c := Vector3(0.027 * s, 0.03, -0.006)
		_ell_blob(b, c, Vector3(0.0075, 0.015, 0.021), 6, 12, Basis(Vector3(1, 0, 0), 0.35) * Basis(Vector3(0, 0, 1), -0.18 * s))
	# the head
	b.group()
	b.paint(Color(1, 1, 1, 1), D_HEAD)
	_sdf_blob(b, Vector3(0, 0.07, 0.014), 12, 18, _duck_head)
	# the beak: a soft rounded bill, upper and lower
	b.group()
	b.paint(Color(1, 1, 1, 1), D_BEAK)
	_ell_blob(b, Vector3(0, 0.0655, 0.039), Vector3(0.0095, 0.0042, 0.0115), 5, 12, Basis(Vector3(1, 0, 0), 0.12))
	b.group()
	_ell_blob(b, Vector3(0, 0.0612, 0.0365), Vector3(0.0075, 0.003, 0.0085), 4, 10, Basis(Vector3(1, 0, 0), 0.2))
	# eyes: shiny black beads
	for s: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(0.0 if s > 0.0 else 1.0, 1, 1, 1), D_EYE)
		var ec := Vector3(D_EYEP.x * s, D_EYEP.y, D_EYEP.z)
		b.blob(ec, 6, 10, func(d: Vector3) -> Vector3: return Basis(Vector3.UP, 0.42 * s) * (d * Vector3(0.0042, 0.0048, 0.0028)))
	_cache["duck"] = b.commit_rigid()
	return _cache["duck"]


# ---------------------------------------------------------------- the hedgehog (its head and shoulders out of the bag)

static func _hog_head(p: Vector3) -> float:
	var d := _ell(p, Vector3(0, 0.016, 0.004), Vector3(0.024, 0.021, 0.022))
	# the snout: tapering forward to the nose
	d = _smin(d, _ell(p, Vector3(0, 0.011, 0.03), Vector3(0.0105, 0.0085, 0.017)), 0.01)
	# its shoulders, down into the bag
	d = _smin(d, _ell(p, Vector3(0, -0.004, -0.008), Vector3(0.031, 0.02, 0.027)), 0.012)
	return d


static func _hog_mesh() -> ArrayMesh:
	if _cache.has("hog"):
		return _cache["hog"]
	var b := K.Bag.new()
	b.use(["hips"])
	b.group()
	b.paint(Color(1, 1, 1, 1), G_HEAD)
	var hc := Vector3(0, 0.012, 0.0)
	_sdf_blob(b, hc, 12, 18, _hog_head)
	# the spines: little cones over its crown and back, combed back, out from the surface (a ray to the surface for
	# each, as the blob is found)
	b.paint(Color(1, 1, 1, 1), G_SPINE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var placed := 0
	var tries := 0
	while placed < 38 and tries < 600:
		tries += 1
		var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 1), rng.randf_range(-1, 0.55)).normalized()
		# (over the top and back, not the face: behind a line from the ears to the throat)
		if d.z > 0.35 - 0.5 * maxf(d.y, 0.0) or d.y < -0.05:
			continue
		var lo := 0.0
		var hi := 0.08
		for k in 20:
			var mid := (lo + hi) * 0.5
			if _hog_head(hc + d * mid) < 0.0:
				lo = mid
			else:
				hi = mid
		var root := hc + d * lo
		if root.y < -0.006:
			continue
		var out := (d + Vector3(0, 0.15, -0.55)).normalized()
		var len := rng.randf_range(0.011, 0.016)
		var r0 := 0.0028
		var tip := root + out * len
		var ax := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized()
		var ay := out.cross(ax)
		var ids := []
		b.group()
		for j in 5:
			var a := TAU * j / 5.0
			ids.append(b.add(root - out * 0.002 + (ax * cos(a) + ay * sin(a)) * r0, Vector2.ZERO, Vector2(0.0, 0.0)))
		var ti: int = b.add(tip, Vector2.ZERO, Vector2(1.0, 0.0))
		for j in 5:
			var mid2: Vector3 = ((b.v[ids[j]] as Vector3) + (b.v[ids[(j + 1) % 5]] as Vector3)) * 0.5
			b.tri(ids[j], ids[(j + 1) % 5], ti, mid2 - (root - out * 0.002))
		placed += 1
	# ears: small round ears just in front of the spines
	b.paint(Color(1, 1, 1, 1), G_EAR)
	for s: float in [-1.0, 1.0]:
		b.group()
		_ell_blob(b, Vector3(0.0175 * s, 0.031, 0.006), Vector3(0.0058, 0.0062, 0.0028), 5, 10, Basis(Vector3.UP, 0.5 * s))
	# eyes: black beads
	for s: float in [-1.0, 1.0]:
		b.group()
		b.paint(Color(0.0 if s > 0.0 else 1.0, 1, 1, 1), G_EYE)
		var ec := Vector3(G_EYEP.x * s, G_EYEP.y, G_EYEP.z)
		b.blob(ec, 6, 10, func(d: Vector3) -> Vector3: return Basis(Vector3.UP, 0.5 * s) * (d * Vector3(0.0036, 0.004, 0.0026)))
	# the nose: a shiny black button at the snout's tip
	b.group()
	b.paint(Color(1, 1, 1, 1), G_NOSE)
	b.blob(G_SNOUT, 5, 10, func(d: Vector3) -> Vector3: return d * Vector3(0.0042, 0.0036, 0.0034))
	# two little paws over the satchel's rim
	b.paint(Color(1, 1, 1, 1), G_PAW)
	for s: float in [-1.0, 1.0]:
		b.group()
		_ell_blob(b, Vector3(0.0135 * s, -0.001, 0.025), Vector3(0.0062, 0.0042, 0.0075), 5, 10)
	_cache["hog"] = b.commit_rigid()
	return _cache["hog"]


const SHADER := """
shader_type spatial;
render_mode diffuse_burley;
uniform float phase;
varying vec3 lp;
varying float part;
varying vec4 vc;
varying vec2 s2;

const vec3 D_NECK = vec3(0.0, 0.048, 0.008);
const vec3 D_EYEP = vec3(0.0138, 0.0745, 0.0335);
const vec3 D_WINGP = vec3(0.026, 0.04, 0.004);
const vec3 G_NECK = vec3(0.0, -0.004, -0.004);
const vec3 G_EYEP = vec3(0.0112, 0.0225, 0.0225);
const vec3 G_SNOUT = vec3(0.0, 0.0105, 0.0445);

// colours as seen
const vec3 YELLOW = vec3(1.0, 0.86, 0.36);
const vec3 YELLOW_PALE = vec3(1.0, 0.95, 0.7);
const vec3 ORANGE = vec3(0.98, 0.6, 0.2);
const vec3 BEAD = vec3(0.04, 0.03, 0.03);
const vec3 CREAM = vec3(0.95, 0.86, 0.74);
const vec3 SPINE = vec3(0.46, 0.31, 0.2);
const vec3 SPINE_TIP = vec3(0.93, 0.86, 0.74);
const vec3 EAR = vec3(0.88, 0.68, 0.6);
const vec3 PAW = vec3(0.86, 0.64, 0.54);
const vec3 HOG_FUR = vec3(0.7, 0.54, 0.4);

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

// holds, then a quick turn to the next: one value (-1..1), from a hash
float look(float t, float per, float seed) {
	float k = floor(t / per);
	float f = fract(t / per);
	return mix(hf(k * 7.0 + seed) * 2.0 - 1.0, hf((k + 1.0) * 7.0 + seed) * 2.0 - 1.0, smoothstep(0.86, 0.95, f));
}
// an event now and then (0..1 over `len` seconds): once a period, at a hashed moment
float now_and_then(float t, float per, float len, float seed) {
	float k = floor(t / per);
	float f = t - k * per - hf(k * 3.0 + seed) * (per - len - 0.2);
	return clamp(f / len, 0.0, 1.0) * step(0.0, f) * step(f, len);
}
float blink(float t, float per, float seed) {
	float k = floor(t / per);
	float f = t - k * per - hf(k * 5.0 + seed) * (per - 0.4);
	return smoothstep(0.0, 0.05, f) * (1.0 - smoothstep(0.08, 0.16, f));
}

void vertex() {
	lp = VERTEX;
	part = CUSTOM0.w;
	vc = COLOR;
	s2 = UV2;
	float t = TIME + phase;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	if (part < 9.5) {
		// ---- the duckling
		float br = 0.5 + 0.5 * sin(t * 2.4);
		if (part < 0.5) {
			v.x *= 1.0 + 0.025 * br * smoothstep(0.0, 0.03, v.y);
		}
		if (part > 1.5 && part < 2.5) {
			// a little wing shake now and then: out and back a few times, gently
			float side = vc.r > 0.5 ? -1.0 : 1.0;
			float e = now_and_then(t, 6.5, 0.9, 11.0);
			float shake = sin(e * 3.1416) * (0.5 + 0.5 * sin(e * 3.1416 * 6.0)) * 0.55;
			vec3 wp = vec3(D_WINGP.x * side, D_WINGP.y, D_WINGP.z);
			v = wp + rot_z(v - wp, shake * side);
			n = rot_z(n, shake * side);
		}
		if ((part > 0.5 && part < 1.5) || (part > 2.5 && part < 4.5)) {
			// the head and all on it: looks about in quick turns and holds, cocks now and then, a little bob; eyes blink
			if (part > 3.5 && part < 4.5) {
				float side = vc.r > 0.5 ? -1.0 : 1.0;
				vec3 ec = vec3(D_EYEP.x * side, D_EYEP.y, D_EYEP.z);
				float bl = blink(t, 3.4, 21.0);
				v.y = ec.y + (v.y - ec.y) * (1.0 - 0.85 * bl);
			}
			float yaw = 0.6 * look(t, 2.6, 3.0);
			float ck = look(t + 1.1, 3.9, 17.0);
			float cock = 0.3 * sign(ck) * ck * ck;
			float nod = 0.1 * look(t + 2.3, 3.1, 31.0) + 0.03 * sin(t * 2.4);
			vec3 q = v - D_NECK;
			q = rot_y(rot_x(rot_z(q, cock), nod), yaw);
			v = D_NECK + q;
			n = rot_y(rot_x(rot_z(n, cock), nod), yaw);
		}
	} else {
		// ---- the hedgehog: sniffs, looks about, ducks into the satchel now and then and comes back up
		float duck = 0.0;
		{
			float e = now_and_then(t, 10.0, 2.6, 2.0);
			duck = smoothstep(0.0, 0.12, e) * (1.0 - smoothstep(0.6, 0.95, e)) * step(0.001, e);
		}
		float wg = sin(t * 18.0) * smoothstep(0.3, 0.7, sin(t * 0.6) * 0.5 + 0.5);
		if (v.z > 0.022 && v.y > 0.0) {
			v.y += 0.0008 * wg * smoothstep(0.022, 0.044, v.z);
		}
		if (part > 12.5 && part < 13.5) {
			float side = vc.r > 0.5 ? -1.0 : 1.0;
			vec3 ec = vec3(G_EYEP.x * side, G_EYEP.y, G_EYEP.z);
			float bl = blink(t + 0.7, 4.2, 9.0);
			v.y = ec.y + (v.y - ec.y) * (1.0 - 0.85 * bl);
		}
		if (part < 14.5 && v.y > -0.012) {
			float tilt = 0.14 * look(t, 3.3, 41.0);
			float turn = 0.32 * look(t + 1.7, 4.1, 47.0);
			float k = smoothstep(-0.012, 0.004, v.y);
			vec3 q = v - G_NECK;
			v = mix(v, G_NECK + rot_y(rot_z(q, tilt), turn), k);
			n = mix(n, rot_y(rot_z(n, tilt), turn), k);
		}
		v.y -= 0.016 * duck;
		v.z -= 0.004 * duck;
	}
	VERTEX = v;
	NORMAL = n;
}

void fragment() {
	vec3 c = vec3(1.0);
	float rough = 0.9;
	float spec = 0.25;
	float rim = 0.5;
	vec3 back = vec3(0.0);
	vec3 p = lp;
	if (part < 9.5) {
		if (part < 1.5 || (part > 1.5 && part < 2.5)) {
			// soft yellow down, paler on the tummy and cheeks, a fluffy texture
			float fluff = n3(p * 900.0) * 0.6 + n3(p * 300.0) * 0.4;
			c = mix(YELLOW, YELLOW_PALE, smoothstep(0.0, 0.03, p.z - 0.005) * smoothstep(0.06, 0.03, p.y) * 0.6);
			if (part > 0.5 && part < 1.5) {
				c = mix(c, YELLOW_PALE, smoothstep(0.012, 0.03, p.z) * smoothstep(0.075, 0.06, p.y) * 0.5);
			}
			c *= 0.9 + 0.16 * fluff;
			back = YELLOW * 0.35;
			rim = 0.7;
		} else if (part < 3.5) {
			c = ORANGE * (0.95 + 0.08 * n3(p * 500.0));
			rough = 0.45;
			spec = 0.4;
			rim = 0.15;
		} else if (part < 4.5) {
			float side = vc.r > 0.5 ? -1.0 : 1.0;
			vec2 q = (p.xy - vec2(D_EYEP.x * side, D_EYEP.y)) / vec2(0.0042, 0.0048);
			c = BEAD;
			float gl = 1.0 - smoothstep(0.2, 0.3, length(q - vec2(-0.3 * side, 0.35)));
			c = mix(c, vec3(1.0), gl);
			rough = 0.08;
			spec = 0.8;
			rim = 0.0;
		} else {
			c = ORANGE;
			rough = 0.5;
			rim = 0.1;
		}
	} else {
		if (part < 10.5) {
			// the face cream, the crown and shoulders a soft brown under the spines
			float fur = n3(p * 800.0);
			float face = smoothstep(-0.005, 0.02, p.z + 0.4 * (p.y - 0.02));
			c = mix(HOG_FUR, CREAM, face) * (0.92 + 0.12 * fur);
			back = CREAM * 0.25;
		} else if (part < 11.5) {
			c = mix(SPINE * 0.85, SPINE_TIP, smoothstep(0.45, 0.95, s2.x));
			rough = 0.6;
			spec = 0.35;
			rim = 0.25;
		} else if (part < 12.5) {
			c = EAR;
			back = EAR * 0.3;
		} else if (part < 13.5) {
			float side = vc.r > 0.5 ? -1.0 : 1.0;
			vec2 q = (p.xy - vec2(G_EYEP.x * side, G_EYEP.y)) / vec2(0.0036, 0.004);
			c = BEAD;
			float gl = 1.0 - smoothstep(0.2, 0.32, length(q - vec2(-0.3 * side, 0.35)));
			c = mix(c, vec3(1.0), gl);
			rough = 0.08;
			spec = 0.8;
			rim = 0.0;
		} else if (part < 14.5) {
			c = BEAD * 1.4;
			rough = 0.15;
			spec = 0.7;
			rim = 0.05;
		} else {
			c = PAW;
			back = PAW * 0.2;
		}
	}
	ALBEDO = pow(clamp(c, 0.0, 1.0), vec3(2.2));
	ROUGHNESS = rough;
	SPECULAR = spec;
	RIM = rim;
	RIM_TINT = 0.6;
	BACKLIGHT = pow(clamp(back, 0.0, 1.0), vec3(2.2));
}
"""
