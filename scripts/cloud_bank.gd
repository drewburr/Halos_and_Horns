# PROTOTYPE (not used by the game yet): a cloud lying on the ground that you can walk through, stretched to any length,
# height and width as one long bank (its puffs stay the same size, there are only more of them).
#
# ONE box (12 triangles). Its shader walks each line of sight through the cloud inside the box (a few steps, stopping
# at whatever solid thing is in the way), so there are no cards to slice through a player, no hard line at the ground,
# and it is the same cloud from outside and from inside. The puffs come from one small tiling 3-D noise picture made
# by the engine at the first cloud (seeded: the same on every machine).
# Hiding-game rules, the same on every graphics setting:
#   * MOST: the cloud never covers more than this much, so there is always a trace of what stands in or behind it;
#   * it clears within three or four metres of the camera, so somebody inside it isn't blinded.
# Low graphics gets the same cloud, just as thick, standing still and drawn in fewer steps. (Before it goes in the game:
# the drift runs on each player's own clock, so where its thin spots are differs a little between screens. Run it on the
# round's shared clock, or keep every screen still.)
# No particles, no instance uniforms, no per-frame script: the drift comes from TIME.
extends RefCounted

const LOOKS := {
	# lit: in the sun, shade: turned away from it, low: down in the folds and near the ground
	"white": {"lit": Color(1.0, 0.99, 0.97), "shade": Color(0.93, 0.95, 1.0), "low": Color(0.74, 0.79, 0.95), "thick": 1.5},
	"sunset": {"lit": Color(1.0, 0.88, 0.70), "shade": Color(0.96, 0.66, 0.68), "low": Color(0.72, 0.52, 0.72), "thick": 1.5},
	"storm": {"lit": Color(0.70, 0.72, 0.78), "shade": Color(0.42, 0.45, 0.53), "low": Color(0.27, 0.29, 0.37), "thick": 1.7},
}
const MOST := 0.74
const STEPS := [9, 22]     # Low, and the rest
const TILE := 3.9           # metres across which the puffs repeat

static var _shader: Shader = null
static var _puffs: ImageTexture3D = null


static func make(look: String, size: Vector3, lite := false) -> MeshInstance3D:
	var d: Dictionary = LOOKS[look]
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("size", size)
	m.set_shader_parameter("puffs", puffs())
	m.set_shader_parameter("tile", TILE)
	m.set_shader_parameter("most", MOST)
	m.set_shader_parameter("steps", STEPS[0 if lite else 1])
	m.set_shader_parameter("moving", 0.0 if lite else 1.0)
	m.set_shader_parameter("thick", float(d["thick"]))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([snappedf(size.x, 0.01), snappedf(size.y, 0.01), snappedf(size.z, 0.01)])
	m.set_shader_parameter("seed", Vector3(rng.randf(), rng.randf(), rng.randf()) * 10.0)
	for k in ["lit", "shade", "low"]:
		var c: Color = d[k]
		m.set_shader_parameter(k, Vector3(c.r, c.g, c.b))
	var box := BoxMesh.new()
	box.size = size
	box.material = m
	var mi := MeshInstance3D.new()
	mi.name = "Cloud"
	mi.mesh = box
	mi.position.y = size.y * 0.5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


# The puffs: a 48 x 48 x 48 tile. Red the round heaps (cells, each with a smaller one on it), green the fine curls.
static func puffs() -> ImageTexture3D:
	if _puffs != null:
		return _puffs
	var n := 48
	var big := _cells(4711, 3.2 / n, 2, n)
	var fine := _cells(1174, 10.0 / n, 2, n)
	var out: Array[Image] = []
	for i in n:
		var a := (big[i] as Image).get_data()
		var b := (fine[i] as Image).get_data()
		var o := PackedByteArray()
		o.resize(n * n * 2)
		for k in n * n:
			o[k * 2] = a[k]
			o[k * 2 + 1] = b[k]
		out.append(Image.create_from_data(n, n, false, Image.FORMAT_RG8, o))
	_puffs = ImageTexture3D.new()
	_puffs.create(Image.FORMAT_RG8, n, n, n, false, out)
	return _puffs


static func _cells(seed: int, freq: float, octaves: int, n: int) -> Array:
	var f := FastNoiseLite.new()
	f.seed = seed
	f.noise_type = FastNoiseLite.TYPE_CELLULAR
	f.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN
	f.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
	f.cellular_jitter = 0.9
	f.frequency = freq
	f.fractal_type = FastNoiseLite.FRACTAL_FBM
	f.fractal_octaves = octaves
	f.fractal_gain = 0.4
	return f.get_seamless_image_3d(n, n, n, true, 0.25, true)   # (inverted: each cell a round puff, bright in its middle)


const CODE := """
shader_type spatial;
render_mode blend_mix, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, specular_disabled;
uniform vec3 size;
uniform sampler3D puffs : filter_linear, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform float tile = 3.4;
uniform float most = 0.9;
uniform float thick = 1.5;
uniform int steps = 22;
uniform float moving = 1.0;
uniform vec3 seed;
uniform vec3 lit;
uniform vec3 shade;
uniform vec3 low;
varying vec3 eye;       // the camera, in the cloud's own metres (its middle at 0)
varying vec3 to;
varying vec3 seen;      // the spot in the cloud this dot of the screen mostly shows, and how near it is (0..1)
varying float close;
varying flat float within;   // 1 with the camera inside the cloud, 0 from 1.2 m outside it

// A cheap sine (a parabola each way): the outline is asked for many times a dot
float wave(float x) {
	x = fract(x * 0.1591549) * 2.0 - 1.0;
	return -4.0 * x * (1.0 - abs(x));
}
// How far inside the bank's outline a spot is (metres; below 0 outside): a long low rounded heap, wavering along its
// length so a stretched one is a row of swells and not a sausage.
float body(vec3 p) {
	float h = p.y + size.y * 0.5;
	float s = p.x + seed.x * 7.0;
	float slow = wave(s * 0.83);
	float swell = 0.5 + 0.25 * slow + 0.25 * wave(s * 2.1 + seed.y);
	float r = size.z * 0.5;
	float tall = size.y * (0.86 + 0.14 * swell);
	tall *= 1.0 - 0.38 * smoothstep(size.x * 0.5 - r * 1.3, size.x * 0.5, abs(p.x));      // (lower toward its ends)
	vec3 q = vec3(max(abs(p.x) - max(size.x * 0.5 - r, 0.0), 0.0) * r / min(r, size.x * 0.5), h * r / tall, p.z - 0.10 * r * slow);
	float flat_way = dot(q.xz, q.xz);
	float round_by = sqrt(flat_way + q.y * q.y) * 0.5 + sqrt(sqrt(flat_way * flat_way + q.y * q.y * q.y * q.y)) * 0.5;   // (fuller shoulders than an ellipse)
	return (r - round_by) * min(tall / r, 1.0);
}
vec3 drifted(vec3 p) {
	return (p + seed * 3.0) / tile + moving * TIME * vec3(0.006, -0.004, 0.003);
}
// how the puffs swell round a spot, for their shading (never flat, so it always has a direction)
float swelling(vec3 p) {
	vec2 raw = textureLod(puffs, drifted(p), 0.0).rg;
	return body(p) * 0.6 + raw.r * 0.9 + raw.g * 0.22;
}
float puff(vec3 p, out vec2 raw) {
	raw = textureLod(puffs, drifted(p), 0.0).rg;
	return smoothstep(0.12, 0.88, raw.r * 0.72 + raw.g * 0.28);
}
// How thick the cloud is at a spot, 0..1: the outline eaten into between the puffs.
float cloud(vec3 p, float b, out vec2 raw) {
	float eat = min(min(size.y, size.z) * 0.30, 0.95);
	float d = b - (0.95 - puff(p, raw)) * eat;
	return smoothstep(0.0, 0.18, d);
}

void vertex() {
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	to = VERTEX - eye;
	within = 1.0 - smoothstep(0.0, 1.2, -body(eye));
}

void fragment() {
	vec3 dir = normalize(to);
	vec3 inv = 1.0 / (dir + vec3(equal(dir, vec3(0.0))) * 1e-5);
	vec3 a = (-size * 0.5 - eye) * inv;
	vec3 b = (size * 0.5 - eye) * inv;
	vec3 lo = min(a, b);
	vec3 hi = max(a, b);
	float t0 = max(max(lo.x, max(lo.y, lo.z)), 0.6);   // (the first half metre is always clear)
	float t1 = min(hi.x, min(hi.y, hi.z));
	// ...as far as whatever solid thing is in the way
	float raw_d = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec4 sv = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	vec3 solid = sv.xyz / sv.w;
	float along = length(solid);
	t1 = min(t1, along);
	if (t1 <= t0) { discard; }

	// a different start for each dot of the screen, so the steps don't show as layers
	float jit = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	int most_steps = t0 > 0.61 ? steps : (steps * 2) / 3;     // (inside it everything is softer: fewer will do)
	float dt = max((t1 - t0) / float(most_steps), 0.07);
	float t = t0 + dt * jit;
	float left = 1.0;       // how much of what is behind still shows
	vec3 sum = vec3(0.0);
	float mean = 0.0;
	for (int i = 0; i < most_steps + 3; i++) {
		if (t >= t1 || left < 0.03) { break; }
		vec3 p = eye + dir * t;
		float in_by = body(p);
		if (in_by <= 0.0) { t += max(dt, -in_by * 0.8); continue; }
		vec2 raw;
		float d = cloud(p, in_by, raw);
		if (d > 0.002) {
			d *= smoothstep(0.5, 4.0, t);                       // clear round the camera
			float x = d * thick * min(dt, t1 - t + dt * 0.5);
			float gone = 1.0 - 1.0 / (1.0 + x + 0.5 * x * x);
			// folds between the puffs and the underside are darker
			float up = clamp((p.y + size.y * 0.5) / size.y, 0.0, 1.0);
			float open = clamp(smoothstep(0.2, 0.8, raw.r) * 0.5 + up * 0.7, 0.0, 1.0);
			sum += vec3(open, t, 1.0) * gone * left;
			left *= 1.0 - gone;
		}
		t += dt;
	}
	float got = 1.0 - left;
	if (got < 0.004) { discard; }
	float open = sum.x / sum.z;
	mean = sum.y / sum.z;
	// which way the puff we mostly see faces: from the cloud's thickness round that spot
	vec3 p = eye + dir * mean;
	seen = p;
	close = within * (1.0 - smoothstep(3.0, 9.0, mean));
	vec3 n = vec3(0.0, 1.0, 0.0);
	if (close < 0.95) {
		float e = 0.30;
		vec3 g = vec3(swelling(p + vec3(e, 0.0, 0.0)), swelling(p + vec3(0.0, e, 0.0)), swelling(p + vec3(0.0, 0.0, e))) - swelling(p);
		// close to the camera only soft light: no blotches sliding over the view of somebody walking inside it
		// (leaning a little up and toward you, so a fold between puffs is a soft shade and never a dark hole)
		vec3 face = normalize(-g + vec3(0.0, 0.02, 0.0));
		face -= dir * max(dot(face, dir) + 0.1, 0.0);
		n = normalize(mix(normalize(face + vec3(0.0, 0.30, 0.0) - dir * 0.45), n, close * 0.85));
	}
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n, 0.0)).xyz);
	LIGHT_VERTEX = (VIEW_MATRIX * MODEL_MATRIX * vec4(p, 1.0)).xyz;
	vec3 col = mix(low, shade, mix(smoothstep(0.05, 0.7, open), 0.9, close * 0.8));
	ALBEDO = pow(col, vec3(2.2));
	ALPHA = got * most;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float w = clamp(dot(NORMAL, LIGHT) * 0.6 + 0.4, 0.0, 1.0);
	// the puffs between this spot and the light shade it
	vec3 way = transpose(mat3(VIEW_MATRIX * MODEL_MATRIX)) * LIGHT;
	float self = 0.0;
	if (LIGHT_IS_DIRECTIONAL && close < 0.95) {
		vec3 p = seen + way * 0.42;
		vec2 r0;
		float b = body(p);
		if (b > 0.0) { self = cloud(p, b, r0) * 0.38; }
	}
	w *= mix(1.0 - self, 0.8, close);
	// light also comes through the thin parts toward you when the sun is behind the cloud
	float through = pow(clamp(dot(-VIEW, LIGHT), 0.0, 1.0), 4.0) * 0.3 * (1.0 - ALPHA * 0.6);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * (w * pow(lit, vec3(2.2)) / max(ALBEDO, vec3(0.05)) * 0.98 + through) / PI;
}
"""
