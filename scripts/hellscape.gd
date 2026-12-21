# The "Hellscape" scenery (backdrop kind "hellscape"; an RL note, built from the mock-up Ted picked on Dec 19: "I like A
# and D best. Lava falls in the distance would be a nice touch, but no green slime pools, please. If the lava moat could
# have lava bubbles that come up periodically and pop (like the moat is slowly boiling), that'd be amazing.").
# The map's square floor is a platform of rock standing in lava: its top carries on a couple of metres past the walls
# (iron posts with chains between them along the edge, a brazier on each corner), then a cliff drops LAVA_DROP metres to
# a lava moat, which boils now and then (bubbles rise, swell and pop: one MultiMesh, none on Low). Past the moat: broken
# banks of basalt with lava channels and a few horn-like spires, then a lava sea crusting over as it goes, mesas with
# lava falls pouring off them, smoking volcanoes, a gothic castle with fires on its towers, and jagged mountains round
# the horizon, all in a glowing haze. The sky turns stormy dark red (Graphics.set_scenery_hell; main.gd sets it).
# Looks only: nothing collides (the walls stop you, as on every map). No drips or runs on anything (Ted, Dec 19).
# Every number here is a first guess.
extends RefCounted

const Graphics = preload("res://scripts/graphics.gd")
const Surfaces = preload("res://scripts/surfaces.gd")
const FlameFX = preload("res://scripts/flame_fx.gd")

const LAVA_DROP := 4.0      # m from the floor down to the lava
const EDGE := 3.2           # the platform's edge, past half (the walls' outer faces are at half + 1.5)
const POSTS_AT := 2.3       # the posts and braziers stand this far past half
const MOAT := 14.0          # m of lava between the platform's edge and the banks
const POST_GAP := 3.2       # m between posts (about)

static func _low() -> bool:
	return Graphics.quality <= 0


# Rock: vertex colour (sRGB) with a grain from world-space noise; 1 - COLOR.a glows (windows, craters, coals: `_glow`); the rock
# just over the lava is scorched and glows from below. //FOG: the far pieces' own haze (Backdrop.HAZE_FOG).
const ROCK_SHADER := """
shader_type spatial;
render_mode specular_disabled;
uniform float lava_y = -4.0;
uniform float detail = 1.0;
uniform vec3 haze : source_color = vec3(0.85, 0.62, 0.62);
uniform float haze_density = 0.0;
varying vec3 wp;
float hv(vec3 p) {
	uvec3 u = uvec3(ivec3(floor(p)) + 65536);
	uint h = u.x * 1597334677u ^ u.y * 3812015801u ^ u.z * 2798796415u;
	h = (h ^ (h >> 15u)) * 2246822519u;
	h ^= h >> 13u;
	return float(h & 16777215u) / 16777215.0;
}
float n3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hv(i), hv(i + vec3(1, 0, 0)), f.x), mix(hv(i + vec3(0, 1, 0)), hv(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(hv(i + vec3(0, 0, 1)), hv(i + vec3(1, 0, 1)), f.x), mix(hv(i + vec3(0, 1, 1)), hv(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	float n = n3(wp * 0.45);
	if (detail > 0.5) {
		// (the fine grain fades out before it gets smaller than a pixel: no shimmer far off)
		float px = length(fwidth(wp)) * 1.8;
		n = mix(n * 0.6 + n3(wp * 1.8 + 7.0) * 0.4, n, smoothstep(0.3, 0.9, px));
	}
	c *= 0.68 + 0.64 * n;
	float heat = 1.0 - smoothstep(0.0, 1.8, wp.y - lava_y);
	heat *= heat;
	ALBEDO = c * (1.0 - 0.55 * heat);
	float glow = max(1.0 - COLOR.a, heat * (0.5 + 0.5 * n));
	EMISSION = mix(vec3(0.3, 0.03, 0.006), vec3(1.0, 0.36, 0.06), glow) * glow * 1.1;
	ROUGHNESS = 0.93;
	//FOG
}
"""

# The lava, one big sheet at LAVA_Y under everything (no UV: world places). Molten near the platform: slow swirling
# flow, plates of dark crust drifting on it with glowing seams; further out the crust closes up (a cracked orange sea
# crusting over), hazed in the fog's colour. Seams finer than a pixel become an even glow (never a shimmer).
const LAVA_SHADER := """
shader_type spatial;
render_mode specular_disabled, shadows_disabled;   // (a sheen on it read as pink patches: the sky and sun mirrored)
uniform float plat = 33.0;       // the platform's half-size (its edge)
uniform float moat = 14.0;
uniform float detail = 1.0;
uniform vec3 haze : source_color = vec3(0.85, 0.62, 0.62);
uniform float haze_density = 0.0;
varying vec3 wp;
float hh(vec2 p) {
	uvec2 q = uvec2(ivec2(floor(p)) + 32768);
	uint h = q.x * 1597334677u ^ q.y * 3812015801u;
	h = (h ^ (h >> 16u)) * 2246822519u;
	return float(h ^ (h >> 13u)) / 4294967295.0;
}
vec2 h2(vec2 p) {
	uvec2 q = uvec2(ivec2(floor(p)) + 32768);
	uint a = q.x * 1597334677u ^ q.y * 3812015801u;
	a = (a ^ (a >> 16u)) * 2246822519u;
	uint b = a * 747796405u + 2891336453u;
	return vec2(float(a & 65535u), float(b & 65535u)) / 65535.0;
}
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hh(i), hh(i + vec2(1.0, 0.0)), f.x), mix(hh(i + vec2(0.0, 1.0)), hh(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = wp.xz;
	float t = TIME;
	float d = max(abs(p.x), abs(p.y)) - plat;                       // m past the platform's edge
	float far = smoothstep(moat * 0.8, moat * 6.0, d);              // 0 in the moat, 1 out in the lava sea
	// the molten flow: two layers of noise drifting different ways, one warping the other (slow: under 3 cm a second)
	vec2 w = vec2(vn(p * 0.09 + vec2(t * 0.011, 0.0)), vn(p * 0.09 + vec2(5.2, t * 0.009)));
	float flow = vn(p * 0.21 + w * 2.6 + vec2(0.0, t * 0.02));
	if (detail > 0.5) {
		flow = flow * 0.7 + vn(p * 0.6 - w * 1.5 + vec2(t * 0.03, 3.1)) * 0.3;
	}
	// crust plates: a cell pattern drifting very slowly; a share of the cells is crust (more of it further out)
	float cell = mix(2.4, 6.5, far);
	vec2 cp = p / cell + vec2(t * 0.004, t * 0.003) + w * 0.9;
	vec2 i0 = floor(cp);
	vec2 f0 = fract(cp);
	float d1 = 9.0;
	float d2 = 9.0;
	vec2 best = vec2(0.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = h2(i0 + g) * 0.8 + 0.1;
			float dd = length(g + o - f0);
			if (dd < d1) { d2 = d1; d1 = dd; best = i0 + g; } else if (dd < d2) { d2 = dd; }
		}
	}
	float px = (fwidth(cp.x) + fwidth(cp.y));
	float seam = 1.0 - smoothstep(0.02, 0.1 + px, d2 - d1);
	seam = mix(seam, 0.35, smoothstep(0.25, 0.9, px));
	float id = h2(best + 17.0).x;
	float cover = mix(0.24, 0.0, far);                               // share of the cells crusted (rafts in the moat)
	float inner = (d2 - d1) + (vn(p * 1.4 + id * 40.0) - 0.5) * 0.22;   // (ragged, rounded edges, not the cells' straight ones)
	float raft = smoothstep(0.1, 0.3 + px, inner);
	float crust = smoothstep(cover + 0.04, cover - 0.04, id) * raft * mix(0.55, 1.0, smoothstep(0.3, 0.7, inner));
	// out in the sea: dark cracks along the cells' seams and big cooling smudges
	float smudge = smoothstep(0.5, 0.85, vn(p * 0.025 + w * 1.5)) * far;
	crust = max(crust, max(seam * far * 0.85, smudge * 0.8));
	// heat: the flow, hotter right under the platform's cliff and in the seams
	float heat = 0.45 + 0.55 * flow + 0.25 * (1.0 - smoothstep(0.0, 3.0, d));
	vec3 molten = mix(vec3(0.62, 0.07, 0.01), vec3(1.0, 0.38, 0.04), smoothstep(0.35, 0.8, heat));
	molten = mix(molten, vec3(1.0, 0.72, 0.2), smoothstep(0.85, 1.15, heat));
	vec3 cr = mix(vec3(0.075, 0.05, 0.045), vec3(0.32, 0.11, 0.05), far * 0.6) * (0.7 + 0.6 * h2(best + 3.0).y);
	float glow = 1.0 - crust;
	ALBEDO = pow(cr, vec3(2.2)) * crust + pow(molten, vec3(2.2)) * 0.25 * glow;
	EMISSION = pow(molten, vec3(2.2)) * glow * mix(1.25, 0.95, far) + pow(vec3(0.5, 0.07, 0.01), vec3(2.2)) * 0.25 * crust;
	ROUGHNESS = mix(0.35, 0.9, crust);
	SPECULAR = 0.3;
	FOG = vec4(haze, 1.0 - exp(-haze_density * length(VERTEX)));
}
"""

# A bubble in the moat (one MultiMesh of domes; INSTANCE_CUSTOM: phase, period s, size m, seed). Each cycle a bubble
# comes up somewhere near its spot (a little dome swelling out of the lava as its middle rises), stretches thinner and
# brighter, wobbles, then its skin tears open from the top, the torn rim spreading and sinking back in. Then the lava
# is calm there for the rest of the cycle. UV.y: 0 at the dome's foot (under the lava) to 1 at its top.
const BUBBLE_SHADER := """
shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, shadows_disabled;
uniform vec3 haze : source_color = vec3(0.85, 0.62, 0.62);
uniform float haze_density = 0.0;
varying float open;
varying float swell;
varying float lat;
varying vec3 lp;
varying float sd;
float hv(vec3 p) {
	uvec3 u = uvec3(ivec3(floor(p)) + 65536);
	uint h = u.x * 1597334677u ^ u.y * 3812015801u ^ u.z * 2798796415u;
	h = (h ^ (h >> 15u)) * 2246822519u;
	h ^= h >> 13u;
	return float(h & 16777215u) / 16777215.0;
}
float n3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hv(i), hv(i + vec3(1, 0, 0)), f.x), mix(hv(i + vec3(0, 1, 0)), hv(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(hv(i + vec3(0, 0, 1)), hv(i + vec3(1, 0, 1)), f.x), mix(hv(i + vec3(0, 1, 1)), hv(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float hu(uint x) {   // (a whole-number hash: TIME grows, and a sin hash loses its precision)
	x ^= x >> 16u;
	x *= 2246822519u;
	x ^= x >> 13u;
	x *= 3266489917u;
	x ^= x >> 16u;
	return float(x & 16777215u) / 16777215.0;
}
void vertex() {
	vec4 ic = INSTANCE_CUSTOM;
	float tt = TIME / ic.y + ic.x;
	float cyc = floor(tt);
	float u = fract(tt) / 0.42;                        // (the bubble's life is the first 42% of its cycle)
	uint k = uint(int(cyc) + 100000) * 747796405u + uint(ic.w * 65535.0) * 2891336453u;
	float size = ic.z * (0.7 + 0.6 * hu(k));
	vec3 jit = vec3(hu(k + 1u) - 0.5, 0.0, hu(k + 2u) - 0.5) * 2.4;
	swell = smoothstep(0.0, 0.72, u);
	open = smoothstep(0.74, 0.96, u);
	float r = size * (0.12 + 0.88 * pow(swell, 0.7)) * (1.0 + 0.05 * sin(TIME * 8.0 + ic.w * 40.0) * swell * (1.0 - open));
	r *= 1.0 + 0.35 * open;
	float cy = -r * mix(0.85, 0.3, swell) - open * r * 0.75;
	lat = UV.y;
	lp = VERTEX;
	sd = hu(k + 5u) * 50.0;
	VERTEX = jit + vec3(0.0, cy, 0.0) + VERTEX * r;
	if (u >= 1.0) {
		VERTEX = vec3(0.0, -3.0, 0.0);              // (between bubbles: folded away under the lava)
	}
}
void fragment() {
	if (open > 0.0 && lat > 1.0 - open * 0.92) {
		discard;
	}
	float thin = swell * smoothstep(0.2, 1.0, lat);
	float rim = open * smoothstep(1.0 - open * 0.92 - 0.12, 1.0 - open * 0.92, lat);
	vec3 skin = mix(vec3(0.62, 0.08, 0.01), vec3(1.0, 0.45, 0.06), thin);
	float streak = smoothstep(0.5, 0.72, n3(lp * vec3(3.0, 1.5, 3.0) + sd)) * (1.0 - 0.7 * thin) * (1.0 - rim);
	skin *= 1.0 - 0.75 * streak;
	skin = mix(skin, vec3(1.0, 0.75, 0.25), rim);
	ALBEDO = pow(vec3(0.2, 0.05, 0.02), vec3(2.2));
	EMISSION = pow(skin, vec3(2.2)) * (1.1 + 0.4 * thin + 0.6 * rim);
	ROUGHNESS = 0.25;
	SPECULAR = 0.5;
	FOG = vec4(haze, 1.0 - exp(-haze_density * length(VERTEX)));
}
"""

# A lava fall: a ribbon from the lip down into the lava sea (UV.x across 0..1, UV.y metres down from the lip). Bright
# streaks run down it (noise stretched along the fall, moving down ~2.5 m a second), its edges cooler and darker,
# fading out at its sides. Hazed like the far rock.
const FALL_SHADER := """
shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;
uniform vec3 haze : source_color = vec3(0.85, 0.62, 0.62);
uniform float haze_density = 0.0;
float hh(vec2 p) {
	uvec2 q = uvec2(ivec2(floor(p)) + 32768);
	uint h = q.x * 1597334677u ^ q.y * 3812015801u;
	h = (h ^ (h >> 16u)) * 2246822519u;
	return float(h ^ (h >> 13u)) / 4294967295.0;
}
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hh(i), hh(i + vec2(1.0, 0.0)), f.x), mix(hh(i + vec2(0.0, 1.0)), hh(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	float x = UV.x;
	float edge = smoothstep(0.0, 0.12, x) * smoothstep(1.0, 0.88, x);
	float s = vn(vec2(x * 9.0 + COLOR.r * 50.0, UV.y * 0.12 - TIME * 0.3)) * 0.6 + vn(vec2(x * 23.0, UV.y * 0.3 - TIME * 0.75)) * 0.4;
	float heat = clamp(s * 1.2 * (0.55 + 0.45 * edge), 0.0, 1.0);
	if (edge * (0.6 + 0.6 * s) < 0.25) {
		discard;
	}
	vec3 c = mix(vec3(0.45, 0.05, 0.01), vec3(1.0, 0.42, 0.06), smoothstep(0.25, 0.7, heat));
	c = mix(c, vec3(1.0, 0.75, 0.3), smoothstep(0.8, 1.0, heat));
	ALBEDO = pow(vec3(0.12, 0.04, 0.02), vec3(2.2));
	EMISSION = pow(c, vec3(2.2)) * 1.3;
	ROUGHNESS = 0.6;
	FOG = vec4(haze, 1.0 - exp(-haze_density * length(VERTEX)));
}
"""

# A chain as two crossed ribbons (one lying flat, one on edge) with the links drawn on them: each ribbon draws every
# other link (UV.x metres along, UV.y metres across, COLOR.r 1 on the upright ribbon: its links sit between the flat
# one's). Two triangles a segment instead of a mesh per link. Far off (links under a couple of pixels) it becomes a
# plain strip, never a shimmer.
const CHAIN_SHADER := """
shader_type spatial;
render_mode cull_disabled;
const float PITCH = 0.1;
void fragment() {
	float s = UV.x + COLOR.r * PITCH;
	float c = (floor(s / (2.0 * PITCH)) + 0.5) * 2.0 * PITCH;
	vec2 q = vec2(s - c, UV.y);
	float a = PITCH * 0.98;
	float b = 0.03;
	float w = 0.011;
	float o = length(q / vec2(a, b));
	float i = length(q / vec2(a - w, b - w));
	float ring = step(o, 1.0) * step(1.0, i);
	float strip = step(abs(UV.y), b * 0.45);
	float px = fwidth(UV.x);
	float keep = mix(ring, strip, smoothstep(0.004, 0.012, px));
	if (keep < 0.5) {
		discard;
	}
	ALBEDO = pow(vec3(0.075, 0.065, 0.06), vec3(2.2));
	METALLIC = 0.55;
	ROUGHNESS = 0.5;
}
"""

static var _shaders := {}


static func _shader(key: String, code: String) -> Shader:
	if not _shaders.has(key):
		var sh := Shader.new()
		sh.code = code
		_shaders[key] = sh
	return _shaders[key]


static func _rock_mat(far: bool, haze, haze_k: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	var fog := "FOG = vec4(haze, 1.0 - exp(-haze_density * length(VERTEX)));" if far else ""
	m.shader = _shader("rock_far" if far else "rock", ROCK_SHADER.replace("//FOG", fog))
	m.set_shader_parameter("lava_y", -LAVA_DROP)
	m.set_shader_parameter("detail", 0.0 if _low() else 1.0)
	if far:
		haze.mats.append([m, haze_k])
	return m


# The scenery, into `n` (Backdrop.make's node). `B` is backdrop.gd (its noise, haze and cloud helpers); `hole` is how
# far a land map keeps clear (0 on a flat map); `ground` the map's floor colour (the platform's top carries it on).
static func build(n: Node3D, half: float, rng: RandomNumberGenerator, ground: Color, hole: float, B) -> void:
	var low := _low()
	var s := rng.randi()
	var y0 := 0.0 if hole <= 0.0 else -0.05
	var sq := half + 1.0 if hole <= 0.0 else hole
	var edge := half + EDGE
	var lava_y := -LAVA_DROP
	var haze = B.Haze.new()
	haze.name = "Haze"
	n.add_child(haze)
	_platform(n, half, s, y0, sq, edge, ground, B)
	_posts(n, half, y0, low)
	var bank_in := edge + MOAT
	var bank_out := maxf(150.0, bank_in + 95.0)
	_banks(n, rng, s, bank_in, bank_out, low, B, haze)
	_moat_bubbles(n, rng, half, edge, low, haze)
	# the lava, under everything (the platform's cliff and the banks stand in it)
	var lava := MeshInstance3D.new()
	lava.name = "Lava"
	var lp := PlaneMesh.new()
	lp.size = Vector2(2200, 2200)
	lava.mesh = lp
	var lm := ShaderMaterial.new()
	lm.shader = _shader("lava", LAVA_SHADER)
	lm.set_shader_parameter("plat", edge)
	lm.set_shader_parameter("moat", MOAT)
	lm.set_shader_parameter("detail", 0.0 if low else 1.0)
	lava.material_override = lm
	lava.position.y = lava_y
	n.add_child(lava)
	haze.mats.append([lm, 0.35])
	# far off: mesas with lava falls, volcanoes, the castle, mountains round the horizon (one hazed rock mesh)
	var far := SurfaceTool.new()
	far.begin(Mesh.PRIMITIVE_TRIANGLES)
	var falls := SurfaceTool.new()
	falls.begin(Mesh.PRIMITIVE_TRIANGLES)
	var smoke := []
	var fires := FlameFX.begin()
	var castle_a := rng.randf() * TAU
	var castle_d := maxf(215.0, bank_out + 65.0)
	_castle(far, fires, Vector3(cos(castle_a) * castle_d, lava_y, sin(castle_a) * castle_d), castle_a, rng, low)
	n.set_meta("castle_at", Vector3(cos(castle_a) * castle_d, lava_y, sin(castle_a) * castle_d))   # (for previews and tests)
	var used := [castle_a]
	for k in 3:   # mesas with a lava fall each, away from the castle
		var a := _free_angle(rng, used, 0.75)
		used.append(a)
		var d := rng.randf_range(bank_out + 25.0, bank_out + 110.0)
		_mesa_fall(far, falls, Vector3(cos(a) * d, lava_y, sin(a) * d), rng, s + k, low, B)
	for k in 3:   # volcanoes, further out
		var a := _free_angle(rng, used, 0.6)
		used.append(a)
		var d := rng.randf_range(330.0, 470.0)
		_volcano(far, smoke, Vector3(cos(a) * d, lava_y, sin(a) * d), rng, s + 10 + k, low, B)
	_far_ring(far, s, low, B)
	far.index()
	far.generate_normals()
	var far_mi := MeshInstance3D.new()
	far_mi.name = "FarRock"
	far_mi.mesh = far.commit()
	far_mi.material_override = _rock_mat(true, haze, 0.22)
	n.add_child(far_mi)
	var falls_mi := MeshInstance3D.new()
	falls_mi.name = "LavaFalls"
	falls_mi.mesh = falls.commit()
	var fm := ShaderMaterial.new()
	fm.shader = _shader("fall", FALL_SHADER)
	falls_mi.material_override = fm
	n.add_child(falls_mi)
	haze.mats.append([fm, 0.3])
	var tower_fires: MeshInstance3D = FlameFX.commit(fires, "hell", "CastleFires")
	if tower_fires != null:
		n.add_child(tower_fires)
	B._billow_field(n, "Smoke", smoke, haze, 0.3, true)


static func _free_angle(rng: RandomNumberGenerator, used: Array, gap: float) -> float:
	var a := 0.0
	for tries in 40:
		a = rng.randf() * TAU
		var ok := true
		for u: float in used:
			if absf(angle_difference(a, u)) < gap:
				ok = false
				break
		if ok:
			return a
	return a


# Points round a square of half-size 1, `per_side` to a side (corners included once), counter-clockwise from (1, -1).
static func _square_ring(per_side: int) -> Array:
	var out := []
	var corners := [Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]
	for c in 4:
		var a: Vector2 = corners[c]
		var b: Vector2 = corners[(c + 1) % 4]
		for i in per_side:
			out.append(a.lerp(b, float(i) / per_side))
	return out


# Emits a, b, c facing `out` (Godot's front faces wind clockwise as seen: see Backdrop._terrain).
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, out: Vector3) -> void:
	if (b - a).cross(c - a).dot(out) > 0.0:
		st.add_vertex(a)
		st.add_vertex(c)
		st.add_vertex(b)
	else:
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)


# A flat-shaded triangle in one colour (hard-edged pieces: posts, braziers, the castle).
static func _ftri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, out: Vector3, col: Color) -> void:
	var nrm := (b - a).cross(c - a).normalized()
	if nrm.dot(out) < 0.0:
		nrm = -nrm
	st.set_color(col)
	st.set_normal(nrm)
	_tri(st, a, b, c, out)


static func _fquad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3, col: Color) -> void:
	_ftri(st, a, b, c, out, col)
	_ftri(st, a, c, d, out, col)


# A box (centre, half sizes, turned by `yaw`), no bottom.
static func _box(st: SurfaceTool, c: Vector3, hs: Vector3, col: Color, yaw := 0.0, bottom := false) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var p := func(x: float, y: float, z: float) -> Vector3: return c + bs * Vector3(x * hs.x, y * hs.y, z * hs.z)
	var faces := [[Vector3(1, 0, 0)], [Vector3(-1, 0, 0)], [Vector3(0, 0, 1)], [Vector3(0, 0, -1)], [Vector3(0, 1, 0)]]
	if bottom:
		faces.append([Vector3(0, -1, 0)])
	for f: Array in faces:
		var nv: Vector3 = f[0]
		var u := Vector3(nv.y, nv.z, nv.x)
		var v := nv.cross(u)
		var q := []
		for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var l := nv + u * k.x + v * k.y
			q.append(p.call(l.x, l.y, l.z))
		_fquad(st, q[0], q[1], q[2], q[3], bs * nv, col)


# An upright prism from y0 to y1 (radius r0 at the foot, r1 at the top; r1 0 is a spire), `sides` round, a flat top.
static func _prism(st: SurfaceTool, c: Vector3, r0: float, r1: float, h: float, sides: int, col: Color, rot := 0.0, top := true) -> void:
	for i in sides:
		var a0 := rot + TAU * i / sides
		var a1 := rot + TAU * (i + 1) / sides
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var out := (d0 + d1).normalized()
		var b0 := c + d0 * r0
		var b1 := c + d1 * r0
		var t0 := c + d0 * r1 + Vector3(0, h, 0)
		var t1 := c + d1 * r1 + Vector3(0, h, 0)
		if r1 <= 0.0001:
			_ftri(st, b0, b1, c + Vector3(0, h, 0), out + Vector3(0, r0 / h, 0), col)
		else:
			_fquad(st, b0, b1, t1, t0, out, col)
			if top:
				_ftri(st, c + Vector3(0, h, 0), t0, t1, Vector3.UP, col)


# ---------------------------------------------------------------- the platform

# Its top from the floor's edge out to a crumbling edge, in the floor's own colour and ground texture, scorched
# darker toward the edge; then the cliff down into the lava (rows pulled in and out by noise, wider under the lava).
static func _platform(n: Node3D, half: float, s: int, y0: float, sq: float, edge: float, ground: Color, B) -> void:
	var per := clampi(int(edge * 2.0 / 1.1), 24, 110)
	var ring := _square_ring(per)
	var cnt := ring.size()
	var jag: FastNoiseLite = B._noise(s + 21, 0.35, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 2)
	var crag: FastNoiseLite = B._noise(s + 22, 0.25, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 3)
	var edges := PackedFloat32Array()
	for i in cnt:
		var u: Vector2 = ring[i]
		edges.append(edge + jag.get_noise_2d(u.x * edge, u.y * edge) * 0.45)
	var top := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	# rings: the floor's edge, past the posts, just short of the edge (scorched), the edge itself (a little lower)
	var rows := []
	for j in 4:
		var row := []
		for i in cnt:
			var u: Vector2 = ring[i]
			var e: float = edges[i]
			var r: float
			var y := y0
			var col := Color.WHITE
			match j:
				0: r = sq
				1: r = lerpf(sq, e, 0.62)
				2:
					r = e - 0.4
					y = y0 - 0.03
					col = Color(0.62, 0.55, 0.52)
				_:
					r = e
					y = y0 - 0.16
					col = Color(0.4, 0.33, 0.3)
			row.append([Vector3(u.x * r, y, u.y * r), col])
		rows.append(row)
	for j in 3:
		for i in cnt:
			var i1 := (i + 1) % cnt
			var q := [rows[j][i], rows[j][i1], rows[j + 1][i1], rows[j + 1][i]]
			for k in [[0, 1, 2], [0, 2, 3]]:
				var a: Array = q[k[0]]
				var b: Array = q[k[1]]
				var c: Array = q[k[2]]
				var order := [a, b, c]
				if ((b[0] as Vector3) - (a[0] as Vector3)).cross((c[0] as Vector3) - (a[0] as Vector3)).y > 0.0:
					order = [a, c, b]
				for e: Array in order:
					top.set_color(e[1])
					top.set_normal(Vector3.UP)
					top.add_vertex(e[0])
	var tm := StandardMaterial3D.new()
	tm.albedo_color = ground
	Surfaces.apply(tm, "ground")
	tm.uv1_world_triplanar = true   # (the same pattern as the floor it carries on from)
	tm.vertex_color_use_as_albedo = true
	tm.vertex_color_is_srgb = true
	var top_mi := MeshInstance3D.new()
	top_mi.name = "PlatformTop"
	top_mi.mesh = top.commit()
	top_mi.material_override = tm
	n.add_child(top_mi)
	# the cliff: [how far out past the edge, height] going down; under the lava it spreads out
	var profile := [[0.0, y0 - 0.16], [0.12, -0.75], [-0.1, -1.5], [0.2, -2.3], [0.05, -3.1], [0.3, -3.75], [0.9, -4.5], [2.2, -6.5]]
	var cl := []
	for j in profile.size():
		var row := []
		for i in cnt:
			var u: Vector2 = ring[i]
			var dir := Vector3(u.x, 0, u.y)
			var e: float = edges[i]
			var y: float = profile[j][1]
			var p := dir * e + Vector3(0, y, 0)
			var o: float = profile[j][0]
			if j > 0:
				o += crag.get_noise_3d(p.x, p.y * 1.6, p.z) * 0.55
			p = dir * (e + o) + Vector3(0, y, 0)
			var band := 0.5 + 0.5 * sin(y * 2.3 + crag.get_noise_2d(p.x * 0.5, p.z * 0.5) * 3.0)
			var c := Color(0.13, 0.1, 0.095).lerp(Color(0.24, 0.19, 0.17), band * band)
			if j == 0:
				c = Color(0.3, 0.25, 0.22)
			row.append([p, c])
		cl.append(row)
	var cliff := SurfaceTool.new()
	cliff.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in cl.size() - 1:
		for i in cnt:
			var i1 := (i + 1) % cnt
			var u: Vector2 = ring[i]
			var out := Vector3(u.x, 0, u.y)
			var q := [cl[j][i], cl[j][i1], cl[j + 1][i1], cl[j + 1][i]]
			for k in [[0, 1, 2], [0, 2, 3]]:
				var a: Array = q[k[0]]
				var b: Array = q[k[1]]
				var c: Array = q[k[2]]
				var order := [a, b, c]
				if ((b[0] as Vector3) - (a[0] as Vector3)).cross((c[0] as Vector3) - (a[0] as Vector3)).dot(out) > 0.0:
					order = [a, c, b]
				for e: Array in order:
					cliff.set_color(e[1])
					cliff.add_vertex(e[0])
	cliff.index()
	cliff.generate_normals()
	var cliff_mi := MeshInstance3D.new()
	cliff_mi.name = "PlatformCliff"
	cliff_mi.mesh = cliff.commit()
	cliff_mi.material_override = _rock_mat(false, null, 0.0)
	n.add_child(cliff_mi)


# Iron-capped stone posts along the edge with chains slung between them, and a brazier on each corner.
static func _posts(n: Node3D, half: float, y0: float, low: bool) -> void:
	var P := half + POSTS_AT
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var chain := SurfaceTool.new()
	chain.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stone := Color(0.17, 0.14, 0.13)
	var iron := Color(0.07, 0.06, 0.06)
	var count := maxi(int(ceil(P * 2.0 / POST_GAP)), 2)
	var hook := 0.86   # (where the chains hang from)
	var corners := [Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]
	for c in 4:
		var a: Vector2 = corners[c] * P
		var b: Vector2 = corners[(c + 1) % 4] * P
		var prev := Vector3(a.x, y0 + 1.25, a.y)   # (the first span hangs from the brazier's column)
		for k in range(1, count + 1):
			var at2 := a.lerp(b, float(k) / count)
			var at := Vector3(at2.x, y0, at2.y)
			var hang := at + Vector3(0, hook, 0)
			if k < count:
				# a post: a plinth, a tapering shaft, an iron collar and a pointed iron cap
				_box(st, at + Vector3(0, 0.08, 0), Vector3(0.2, 0.08, 0.2), stone)
				_prism(st, at + Vector3(0, 0.16, 0), 0.19, 0.15, 0.72, 4, stone, PI / 4.0, false)
				_prism(st, at + Vector3(0, 0.82, 0), 0.155, 0.155, 0.08, 4, iron, PI / 4.0, false)
				_prism(st, at + Vector3(0, 0.9, 0), 0.17, 0.0, 0.2, 4, iron, PI / 4.0)
			else:
				hang = Vector3(at2.x, y0 + 1.25, at2.y)
			_chain(chain, prev, hang, 0.22)
			prev = hang
		_brazier(st, Vector3(a.x, y0, a.y), stone, iron)
	var mi := MeshInstance3D.new()
	mi.name = "EdgePosts"
	mi.mesh = st.commit()
	mi.material_override = _rock_mat(false, null, 0.0)
	n.add_child(mi)
	var cm := MeshInstance3D.new()
	cm.name = "Chains"
	cm.mesh = chain.commit()
	var mat := ShaderMaterial.new()
	mat.shader = _shader("chain", CHAIN_SHADER)
	cm.material_override = mat
	n.add_child(cm)
	# the corner fires (FlameFX's hell palette, like every fire in the game) and, above Low, a light each
	var fire := FlameFX.begin()
	for c in 4:
		var at: Vector2 = corners[c] * P
		FlameFX.bed(fire, Vector3(at.x, y0 + 1.66, at.y), 0.36, 0.36, 0.95, 0.17 * c, {"n": 5, "embers": 0.5})
		if not low:
			var l := OmniLight3D.new()
			l.name = "BrazierLight%d" % c
			l.position = Vector3(at.x, y0 + 2.2, at.y)
			l.light_color = Color(1.0, 0.5, 0.2)
			l.light_energy = 1.3
			l.omni_range = 9.0
			l.light_specular = 0.0              # (no orb mirrored in glossy things: main.make_lamp)
			l.light_volumetric_fog_energy = 0.0
			l.shadow_enabled = false
			n.add_child(l)
	var fm: MeshInstance3D = FlameFX.commit(fire, "hell", "BrazierFires")
	if fm != null:
		n.add_child(fm)


# A catenary-ish sag from a to b, two crossed ribbons.
static func _chain(st: SurfaceTool, a: Vector3, b: Vector3, sag: float) -> void:
	var segs := 10
	var along := b - a
	along.y = 0.0
	var side := along.normalized().cross(Vector3.UP)
	var w := 0.03
	var run := 0.0
	var pts := []
	for i in segs + 1:
		var t := float(i) / segs
		pts.append(a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0))
	for i in segs:
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var l0 := run
		run += p0.distance_to(p1)
		var dirv := (p1 - p0).normalized()
		var upv := side.cross(dirv).normalized()
		for rb in 2:
			var acr: Vector3 = side if rb == 0 else upv
			var nrm: Vector3 = upv if rb == 0 else side
			var col := Color(float(rb), 0, 0)
			var q := [[p0 - acr * w, Vector2(l0, -w)], [p1 - acr * w, Vector2(run, -w)], [p1 + acr * w, Vector2(run, w)], [p0 + acr * w, Vector2(l0, w)]]
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_color(col)
				st.set_normal(nrm)
				st.set_uv(q[k][1])
				st.add_vertex(q[k][0])


# A corner brazier: a stepped plinth, an eight-sided column, an iron bowl full of glowing coals.
static func _brazier(st: SurfaceTool, at: Vector3, stone: Color, iron: Color) -> void:
	_box(st, at + Vector3(0, 0.14, 0), Vector3(0.5, 0.14, 0.5), stone)
	_box(st, at + Vector3(0, 0.36, 0), Vector3(0.38, 0.08, 0.38), stone)
	_prism(st, at + Vector3(0, 0.44, 0), 0.24, 0.2, 0.86, 8, stone, PI / 8.0, false)
	_prism(st, at + Vector3(0, 1.3, 0), 0.24, 0.26, 0.1, 8, iron, PI / 8.0, false)
	# the bowl: a lathe of 10 sides, out from the column's top to a rolled rim, coals inside
	var prof := [[0.2, 1.4], [0.42, 1.52], [0.52, 1.68], [0.56, 1.74], [0.5, 1.74]]
	for j in prof.size() - 1:
		for i in 10:
			var a0 := TAU * i / 10.0
			var a1 := TAU * (i + 1) / 10.0
			var d0 := Vector3(cos(a0), 0, sin(a0))
			var d1 := Vector3(cos(a1), 0, sin(a1))
			var p00: Vector3 = at + d0 * float(prof[j][0]) + Vector3(0, prof[j][1], 0)
			var p01: Vector3 = at + d1 * float(prof[j][0]) + Vector3(0, prof[j][1], 0)
			var p10: Vector3 = at + d0 * float(prof[j + 1][0]) + Vector3(0, prof[j + 1][1], 0)
			var p11: Vector3 = at + d1 * float(prof[j + 1][0]) + Vector3(0, prof[j + 1][1], 0)
			var out := (d0 + d1).normalized() + Vector3(0, -0.5 if j < 3 else 1.0, 0)
			_fquad(st, p00, p01, p11, p10, out, iron)
	for i in 10:
		var a0 := TAU * i / 10.0
		var a1 := TAU * (i + 1) / 10.0
		_ftri(st, at + Vector3(0, 1.68, 0), at + Vector3(cos(a0) * 0.5, 1.66, sin(a0) * 0.5), at + Vector3(cos(a1) * 0.5, 1.66, sin(a1) * 0.5),
				Vector3.UP, _glow(Color(0.35, 0.08, 0.03), 0.9))


# ---------------------------------------------------------------- past the moat

# Broken banks of basalt from the moat out to `r1`: a steep shore out of the lava, rocky ground a few metres over it,
# lava channels winding through, breaking up into islands toward the lava sea. Horn-like spires here and there.
static func _banks(n: Node3D, rng: RandomNumberGenerator, s: int, r0: float, r1: float, low: bool, B, haze) -> void:
	var lava_y := -LAVA_DROP
	var rough: FastNoiseLite = B._noise(s + 31, 0.045, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 4)
	var chan: FastNoiseLite = B._noise(s + 32, 0.012, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 2)
	var isl: FastNoiseLite = B._noise(s + 33, 0.02, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 2)
	var shore: FastNoiseLite = B._noise(s + 34, 0.08, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 2)
	var around := 140 if low else 220
	var radial := 18 if low else 30
	var inner := PackedFloat32Array()
	var dirs := []
	for j in around:
		var a := TAU * j / around
		var d := Vector2(cos(a), sin(a))
		dirs.append(d)
		inner.append(B._rounded_square(d, r0 - 8.0, 8.0))
	var height := func(x: float, z: float, t: float) -> float:
		# t: metres past the shore line
		var tt := t + shore.get_noise_2d(x, z) * 2.5
		var land := lava_y + 2.2 + rough.get_noise_2d(x, z) * 4.5 + absf(rough.get_noise_2d(x * 2.1, z * 2.1)) * 2.0
		var up := smoothstep(-1.0, 3.5, tt)   # (the shore: a steep bank out of the lava)
		var c := absf(chan.get_noise_2d(x, z))
		var river := smoothstep(0.1, 0.05, c) * smoothstep(4.0, 12.0, tt)   # (channels, not right at the shore)
		var out := smoothstep(r1 - 70.0, r1, Vector2(x, z).length())
		var gone := smoothstep(-0.25, 0.25, out * 1.3 - 0.35 - isl.get_noise_2d(x, z))   # (islands toward the sea)
		var h := lerpf(lava_y - 2.5, land, up)
		h = lerpf(h, lava_y - 2.0, river)
		return lerpf(h, lava_y - 3.0, gone)
	var pts := []
	for i in radial + 1:
		var k := float(i) / radial
		var row := []
		for j in around:
			var d: Vector2 = dirs[j]
			var ri: float = inner[j] - 3.0
			var r := ri + (r1 - ri) * pow(k, 1.6)
			var x := d.x * r
			var z := d.y * r
			var h: float = height.call(x, z, r - inner[j])
			row.append(Vector3(x, h, z))
		pts.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in radial:
		for j in around:
			var j1 := (j + 1) % around
			var q := [pts[i][j], pts[i + 1][j], pts[i + 1][j1], pts[i][j1]]
			for tri in [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]:
				var a: Vector3 = tri[0]
				var b: Vector3 = tri[1]
				var c: Vector3 = tri[2]
				if a.y < lava_y - 0.6 and b.y < lava_y - 0.6 and c.y < lava_y - 0.6:
					continue   # (all under the lava: nobody sees it)
				var order := [a, b, c]
				if (b - a).cross(c - a).y > 0.0:
					order = [a, c, b]
				for p: Vector3 in order:
					var hgt := p.y - lava_y
					var col := Color(0.12, 0.095, 0.09).lerp(Color(0.22, 0.17, 0.15), clampf(hgt / 6.0, 0.0, 1.0))
					col = col.lerp(Color(0.3, 0.12, 0.07), (1.0 - smoothstep(0.0, 1.2, hgt)) * 0.6)
					st.set_color(col)
					st.add_vertex(p)
	# horns: curved spires of rock standing out of the banks, leaning and curling (6 sides, tapering to a point)
	var spires := 8 if low else 14
	for k in spires:
		var j := rng.randi_range(0, around - 1)
		var d: Vector2 = dirs[j]
		var r: float = inner[j] + rng.randf_range(10.0, 55.0)
		var base := Vector3(d.x * r, 0, d.y * r)
		base.y = height.call(base.x, base.z, r - inner[j])
		if base.y < lava_y + 0.5:
			continue
		var h := rng.randf_range(7.0, 18.0)
		var lean := Vector3(-d.x, 0, -d.y).rotated(Vector3.UP, rng.randf_range(-0.8, 0.8)) * h * rng.randf_range(0.25, 0.55)
		_horn(st, base - Vector3(0, 1.0, 0), h, rng.randf_range(1.2, 2.6), lean, low)
	st.index()
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "Banks"
	mi.mesh = st.commit()
	mi.material_override = _rock_mat(true, haze, 0.15)
	n.add_child(mi)


# A horn of rock: a 6-sided section swept up a bending path (its top curling over along `lean`), tapering to a point.
static func _horn(st: SurfaceTool, base: Vector3, h: float, r: float, lean: Vector3, low: bool) -> void:
	var segs := 4 if low else 6
	var sides := 5 if low else 6
	var rings := []
	for i in segs + 1:
		var t := float(i) / segs
		var c := base + Vector3(0, h * t, 0) + lean * t * t
		var rr := r * pow(1.0 - t, 0.9) * (1.0 if i < segs else 0.0)
		var ring := []
		for k in sides:
			var a := TAU * k / sides + t * 0.6
			ring.append(c + Vector3(cos(a) * rr, 0, sin(a) * rr))
		rings.append([c, ring])
	var col := Color(0.15, 0.115, 0.105)
	for i in segs:
		var c0: Vector3 = rings[i][0]
		for k in sides:
			var k1 := (k + 1) % sides
			var a: Vector3 = rings[i][1][k]
			var b: Vector3 = rings[i][1][k1]
			var c: Vector3 = rings[i + 1][1][k1]
			var d: Vector3 = rings[i + 1][1][k]
			var out := ((a + b) * 0.5 - c0).normalized()
			st.set_color(col)
			_tri(st, a, b, c, out)
			if i < segs - 1:
				st.set_color(col)
				_tri(st, a, c, d, out)


# The moat's bubbles: spots round the moat (kept off the cliff's foot and the bank), each its own clock and size.
static func _moat_bubbles(n: Node3D, rng: RandomNumberGenerator, half: float, edge: float, low: bool, haze) -> void:
	if low:
		return
	var count := 60 if Graphics.quality >= 2 else 32
	var mesh := _dome_mesh()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = count
	var per := edge * 8.0
	for i in count:
		# round the square's outline, evenly with a little jitter, out into the moat
		var t := (float(i) + rng.randf_range(0.0, 0.8)) / count * per
		var side := int(t / (edge * 2.0))
		var along := fmod(t, edge * 2.0) - edge
		var out := edge + rng.randf_range(3.2, MOAT - 3.5)
		var p := Vector2(along, -out)
		match side:
			1: p = Vector2(out, along)
			2: p = Vector2(-along, out)
			3: p = Vector2(-out, -along)
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(p.x, -LAVA_DROP, p.y)))
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf_range(5.0, 10.0), rng.randf_range(0.5, 1.0), rng.randf()))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "LavaBubbles"
	mmi.multimesh = mm
	mmi.extra_cull_margin = 3.0   # (each bubble wanders up to 1.2 m from its spot and grows past the unit dome)
	var m := ShaderMaterial.new()
	m.shader = _shader("bubble", BUBBLE_SHADER)
	mmi.material_override = m
	n.add_child(mmi)
	haze.mats.append([m, 0.35])


static var _dome: ArrayMesh


# A unit dome: 10 round, from a little under its equator to the top. UV.y 0 at the foot, 1 at the top.
static func _dome_mesh() -> ArrayMesh:
	if _dome != null:
		return _dome
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 5
	var sides := 10
	var lat0 := -0.35
	var pt := func(i: int, k: int) -> Vector3:
		var la := lerpf(lat0, PI * 0.5, float(i) / rings)
		var a := TAU * k / sides
		return Vector3(cos(la) * cos(a), sin(la), cos(la) * sin(a))
	for i in rings:
		for k in sides:
			var q := [pt.call(i, k), pt.call(i, k + 1), pt.call(i + 1, k + 1), pt.call(i + 1, k)]
			var v := [float(i) / rings, float(i) / rings, float(i + 1) / rings, float(i + 1) / rings]
			var idx := [[0, 1, 2], [0, 2, 3]] if i < rings - 1 else [[0, 1, 2]]
			for tri: Array in idx:
				var a: Vector3 = q[tri[0]]
				var b: Vector3 = q[tri[1]]
				var c: Vector3 = q[tri[2]]
				var order: Array = tri
				if (b - a).cross(c - a).dot(a + b + c) > 0.0:
					order = [tri[0], tri[2], tri[1]]
				for e: int in order:
					var p: Vector3 = q[e]
					st.set_normal(p.normalized())
					st.set_uv(Vector2(0.0, v[e]))
					st.add_vertex(p)
	_dome = st.commit()
	return _dome


# A mesa of basalt standing out of the lava sea, with a lava fall pouring off its face toward the middle.
static func _mesa_fall(st: SurfaceTool, falls: SurfaceTool, at: Vector3, rng: RandomNumberGenerator, s: int, low: bool, B) -> void:
	var sides := 16 if low else 24
	var r := rng.randf_range(16.0, 26.0)
	var h := rng.randf_range(24.0, 42.0)
	var jag: FastNoiseLite = B._noise(s + 41, 0.4, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 2)
	var face := atan2(-at.z, -at.x)   # (toward the platform)
	var prof := [[1.35, -3.0], [1.12, 0.4], [1.0, h * 0.35], [0.96, h * 0.75], [0.9, h]]
	var rings := []
	for j in prof.size():
		var ring := []
		for i in sides:
			var a := face + TAU * i / sides
			var rr: float = r * float(prof[j][0]) * (1.0 + jag.get_noise_2d(float(i) * 3.0, float(j) * 5.0) * 0.18)
			ring.append(at + Vector3(cos(a) * rr, float(prof[j][1]), sin(a) * rr))
		rings.append(ring)
	var rock := Color(0.14, 0.11, 0.1)
	for j in prof.size() - 1:
		for i in sides:
			var i1 := (i + 1) % sides
			var a: Vector3 = rings[j][i]
			var b: Vector3 = rings[j][i1]
			var c: Vector3 = rings[j + 1][i1]
			var d: Vector3 = rings[j + 1][i]
			var out := ((a + b) * 0.5 - at)
			out.y = 0.0
			for tri in [[a, b, c], [a, c, d]]:
				_colored_tri(st, tri[0], tri[1], tri[2], out, rock.lerp(Color(0.24, 0.18, 0.15), float(j) / prof.size()))
	var top_c := at + Vector3(0, h + 0.5, 0)
	var last: Array = rings[prof.size() - 1]
	for i in sides:
		_colored_tri(st, top_c, last[i], last[(i + 1) % sides], Vector3.UP, Color(0.2, 0.15, 0.13))
	# the fall: off the lip facing the platform, a parabola out from the face and down into the lava
	var lip: Vector3 = last[0]
	var outd := Vector3(cos(face), 0, sin(face))
	var across := outd.cross(Vector3.UP)
	var w := rng.randf_range(4.0, 7.0)
	var segs := 10 if low else 16
	var drop := h + 4.0
	var prev_l := 0.0
	var pts := []
	for k in segs + 1:
		var t := float(k) / segs
		var y := -drop * t
		var o := 1.2 + sqrt(t) * 4.5   # (it leaves the lip and falls clear of the face)
		pts.append(lip + outd * o + Vector3(0, y, 0))
	var sd := rng.randf()
	for k in segs:
		var p0: Vector3 = pts[k]
		var p1: Vector3 = pts[k + 1]
		var l1 := prev_l + p0.distance_to(p1)
		var ww0 := w * (1.0 + float(k) / segs * 0.35)
		var ww1 := w * (1.0 + float(k + 1) / segs * 0.35)
		var q := [[p0 - across * ww0 * 0.5, Vector2(0, prev_l)], [p0 + across * ww0 * 0.5, Vector2(1, prev_l)],
				[p1 + across * ww1 * 0.5, Vector2(1, l1)], [p1 - across * ww1 * 0.5, Vector2(0, l1)]]
		for e in [0, 1, 2, 0, 2, 3]:
			falls.set_color(Color(sd, 0, 0))
			falls.set_normal(outd)
			falls.set_uv(q[e][1])
			falls.add_vertex(q[e][0])
		prev_l = l1
	# a glowing channel across the top to the lip (the fall's source): a strip just over the top, glowing
	var ch0 := top_c + Vector3(0, 0.15, 0)
	var ch1 := lip + Vector3(0, 0.6, 0) - outd * 0.5
	var ca := (ch1 - ch0).cross(Vector3.UP).normalized() * w * 0.4
	_colored_tri(st, ch0 - ca, ch1 - ca, ch1 + ca, Vector3.UP, _glow(Color(0.5, 0.15, 0.05)))
	_colored_tri(st, ch0 - ca, ch1 + ca, ch0 + ca, Vector3.UP, _glow(Color(0.5, 0.15, 0.05)))


# A colour that glows (ROCK_SHADER: 1 - alpha is the glow).
static func _glow(c: Color, amount := 1.0) -> Color:
	return Color(c.r, c.g, c.b, 1.0 - amount)


static func _colored_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, out: Vector3, col: Color) -> void:
	st.set_color(col)
	_tri(st, a, b, c, out)


# A volcano: a noisy cone out of the lava sea with a crater whose inside glows, and a column of dark smoke leaning
# with the wind (billows, Backdrop's cloud shader in dark tints, the low ones lit red from below).
static func _volcano(st: SurfaceTool, smoke: Array, at: Vector3, rng: RandomNumberGenerator, s: int, low: bool, B) -> void:
	var sides := 22 if low else 36
	var R := rng.randf_range(85.0, 140.0)
	var H := rng.randf_range(80.0, 135.0)
	var cr := R * rng.randf_range(0.12, 0.17)
	var rough: FastNoiseLite = B._noise(s + 51, 0.5, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 3)
	# profile: [radius share, height share]: a concave cone to the rim, down into the crater
	var prof := [[1.05, -0.03], [0.8, 0.08], [0.6, 0.22], [0.42, 0.45], [0.27, 0.72], [0.17, 0.92], [0.13, 1.0], [0.1, 0.93], [0.05, 0.86]]
	var rings := []
	for j in prof.size():
		var ring := []
		for i in sides:
			var a := TAU * i / sides
			var k: float = prof[j][0]
			var rr := R * k
			if j >= 6:
				rr = cr * (k / 0.13)
			var nz := rough.get_noise_2d(float(i) * 1.7, float(j) * 2.3)
			rr *= 1.0 + nz * (0.12 if j < 6 else 0.05)
			var y: float = H * float(prof[j][1]) + nz * H * 0.03 * (1.0 if j > 0 and j < 6 else 0.0)
			ring.append(at + Vector3(cos(a) * rr, y, sin(a) * rr))
		rings.append(ring)
	for j in prof.size() - 1:
		var glow := 0.0 if j < 6 else (0.6 if j == 6 else 1.0)
		var col := Color(0.13, 0.1, 0.095).lerp(Color(0.2, 0.14, 0.12), float(j) / 6.0)
		if j >= 6:
			col = Color(0.4, 0.12, 0.05)
		col.a = 1.0 - glow
		for i in sides:
			var i1 := (i + 1) % sides
			var a: Vector3 = rings[j][i]
			var b: Vector3 = rings[j][i1]
			var c: Vector3 = rings[j + 1][i1]
			var d: Vector3 = rings[j + 1][i]
			var out := ((a + b) * 0.5 - at)
			out.y = 0.0
			if j >= 6:
				out = -out + Vector3(0, R, 0)   # (inside the crater: facing in and up)
			_colored_tri(st, a, b, c, out, col)
			_colored_tri(st, a, c, d, out, col)
	var floor_c := at + Vector3(0, H * 0.84, 0)
	var last: Array = rings[prof.size() - 1]
	for i in sides:
		_colored_tri(st, floor_c, last[i], last[(i + 1) % sides], Vector3.UP, _glow(Color(0.6, 0.2, 0.06)))
	# the smoke: billows rising out of the crater, growing and leaning off with the wind
	var wind := Vector3(1.0, 0, 0.35).normalized()
	var puffs := 10 if low else 18
	var top := at + Vector3(0, H, 0)
	for k in puffs:
		var t := float(k) / puffs
		var c := top + Vector3(0, 6.0 + t * 120.0, 0) + wind * t * t * 190.0 + Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * (3.0 + t * 18.0)
		var sz := cr * (0.7 + t * 0.9) * rng.randf_range(0.85, 1.15)
		var tint := Color(0.3, 0.12, 0.08).lerp(Color(0.2, 0.17, 0.17), smoothstep(0.0, 0.35, t))
		B._heap(smoke, c, sz, 3, 0.8, tint, rng, 1.2)


# The castle (D): a dark gothic pile on a rock plinth out of the lava, facing the platform: a curtain wall with a
# gatehouse (a pointed doorway glowing red), round towers with spires, a great hall with a steep roof, and a tall
# central tower with a spire; narrow windows glow red. Fires burn on three tower tops.
static func _castle(st: SurfaceTool, fires: SurfaceTool, at: Vector3, ang: float, rng: RandomNumberGenerator, low: bool) -> void:
	var yaw := -ang - PI * 0.5   # (its front, +z, faces the middle)
	var bs := Basis(Vector3.UP, yaw)
	var face := bs * Vector3(0, 0, 1)
	var P := func(x: float, y: float, z: float) -> Vector3: return at + bs * Vector3(x, y, z)
	var dark := Color(0.085, 0.075, 0.08)
	var mid := Color(0.12, 0.1, 0.105)
	var roof := Color(0.06, 0.05, 0.055)
	var win := _glow(Color(0.6, 0.12, 0.04))
	# the plinth: a rough block of rock out of the lava
	_prism(st, P.call(0, -3, -6), 72.0, 62.0, 15.0, 10, Color(0.13, 0.1, 0.095), yaw + 0.1)
	var g := 12.0   # (ground level on the plinth)
	# the curtain wall: front, two sides, with merlons
	for w: Array in [[Vector3(0, 0, 22), 46.0, 0.0], [Vector3(-44, 0, -4), 26.0, PI * 0.5], [Vector3(44, 0, -4), 26.0, PI * 0.5]]:
		var c: Vector3 = w[0]
		var hl: float = w[1]
		var wy: float = w[2]
		var lo := 0.0 if wy == 0.0 else 0.12   # (the side walls a little lower: their tops and merlons met the front's in one plane)
		_box(st, P.call(c.x, g + 7.0 - lo * 0.5, c.z), Vector3(hl, 7.0 - lo * 0.5, 2.2), mid, yaw + wy)
		var mn := int(hl * 2.0 / 3.0)
		if not low:
			for k in mn:
				var x := -hl + (k + 0.5) * hl * 2.0 / mn
				var lp := Vector3(x, 0, 0).rotated(Vector3.UP, -wy) if wy != 0.0 else Vector3(x, 0, 0)
				_box(st, P.call(c.x + lp.x, g + 14.8 - lo, c.z + lp.z), Vector3(0.7, 0.8, 1.9), mid, yaw + wy)
	# the gatehouse: a tall block in the front wall, its pointed doorway glowing
	_box(st, P.call(0, g + 13.0, 23.0), Vector3(10.0, 13.0, 4.0), dark, yaw)
	_prism(st, P.call(-8.5, g + 26.0, 23.0), 2.4, 0.0, 9.0, 8, roof, yaw)
	_prism(st, P.call(8.5, g + 26.0, 23.0), 2.4, 0.0, 9.0, 8, roof, yaw)
	var door := []   # (a pointed arch, 7.2 m wide: two arcs, each centred on the other side's springing at 8 m)
	for k in 7:
		var th := PI - (PI / 3.0) * k / 6.0
		door.append(Vector3(3.6 + 7.2 * cos(th), 8.0 + 7.2 * sin(th), 0))
	for k in range(5, -1, -1):
		var th := PI - (PI / 3.0) * k / 6.0
		door.append(Vector3(-3.6 - 7.2 * cos(th), 8.0 + 7.2 * sin(th), 0))
	var dc: Vector3 = P.call(0, g, 27.1)
	for k in door.size() - 1:
		var a: Vector3 = door[k]
		var b: Vector3 = door[k + 1]
		_ftri(st, dc + bs * Vector3(a.x, a.y, 0), dc + bs * Vector3(b.x, b.y, 0), dc + bs * Vector3(0, 8.0, 0), face, win)
	_fquad(st, dc + bs * Vector3(-3.6, 0, 0), dc + bs * Vector3(3.6, 0, 0), dc + bs * Vector3(3.6, 8.0, 0), dc + bs * Vector3(-3.6, 8.0, 0), face, win)
	# round towers on the corners, taller at the back, each with a spire (8 sides)
	var towers := [[-46, 22, 5.5, 32], [46, 22, 5.5, 32], [-46, -30, 6.0, 44], [46, -30, 6.0, 44]]
	for tw: Array in towers:
		var c: Vector3 = P.call(tw[0], g - 2.0, tw[1])
		var th: float = tw[3]
		var tr: float = tw[2]
		_prism(st, c, tr, tr * 0.92, th, 8, dark, yaw)
		_prism(st, c + Vector3(0, th, 0), tr * 1.15, tr * 1.15, 2.2, 8, mid, yaw)
		if tw[1] > 0:   # (the front two have spires; the back two burn: their fires are below)
			_prism(st, c + Vector3(0, th + 2.2, 0), tr * 1.1, 0.0, th * 0.6, 8, roof, yaw)
		else:
			_prism(st, c + Vector3(0, th + 2.2, 0), tr * 0.8, tr * 0.8, 0.6, 8, _glow(Color(0.4, 0.12, 0.05)), yaw)
		for k in (3 if low else 5):
			var a := yaw + PI * 0.5 + TAU * k / 5.0
			var wp: Vector3 = c + Vector3(0, th * (0.35 + 0.12 * k), 0) + Vector3(cos(a), 0, sin(a)) * (tr + 0.15)
			if (wp - c).dot(face) > -0.5:
				_window(st, wp, Vector3(cos(a), 0, sin(a)), 0.8, 3.4, win)
	# the great hall behind: a long block with a steep roof and buttresses with pinnacles
	_box(st, P.call(0, g + 14.0, -12.0), Vector3(22.0, 14.0, 14.0), dark, yaw)
	_fquad(st, P.call(-22.5, g + 28.0, 2.5), P.call(22.5, g + 28.0, 2.5), P.call(22.5, g + 44.0, -12.0), P.call(-22.5, g + 44.0, -12.0), face + Vector3(0, 1, 0), roof)
	_fquad(st, P.call(-22.5, g + 28.0, -26.5), P.call(22.5, g + 28.0, -26.5), P.call(22.5, g + 44.0, -12.0), P.call(-22.5, g + 44.0, -12.0), -face + Vector3(0, 1, 0), roof)
	for sx in [-1.0, 1.0]:
		_ftri(st, P.call(sx * 22.0, g + 28.0, 2.0), P.call(sx * 22.0, g + 28.0, -26.0), P.call(sx * 22.0, g + 43.5, -12.0), bs * Vector3(sx, 0, 0), dark)
	for k in 5:
		var x := -18.0 + k * 9.0
		_box(st, P.call(x, g + 11.0, 3.2), Vector3(1.3, 11.0, 1.4), mid, yaw)
		_prism(st, P.call(x, g + 22.0, 3.2), 1.3, 0.0, 9.0, 4, roof, yaw + PI / 4.0)
		if k < 4:
			_window(st, P.call(x + 4.5, g + 10.0, 2.15), face, 1.2, 9.0, win)
			_window(st, P.call(x + 4.5, g + 21.0, 2.15), face, 0.9, 4.0, win)
	# the great tower in the middle at the back: square, an eight-sided lantern on top and a tall spire, pinnacles
	var tc: Vector3 = P.call(0, g, -16.0)
	_box(st, tc + Vector3(0, 30.0, 0), Vector3(8.0, 30.0, 8.0), dark, yaw)
	for k in 4:
		var cx := 7.5 if k % 2 == 0 else -7.5
		var cz := 7.5 if k < 2 else -7.5
		_prism(st, tc + bs * Vector3(cx, 60.0, cz), 1.2, 0.0, 10.0, 6, roof, yaw)
	_prism(st, tc + Vector3(0, 60.0, 0), 5.5, 5.0, 12.0, 8, mid, yaw + PI / 8.0)
	_prism(st, tc + Vector3(0, 72.0, 0), 5.6, 0.0, 30.0, 8, roof, yaw + PI / 8.0)
	for k in 4:
		var wy := g + 22.0 + k * 9.0
		_window(st, tc + bs * Vector3(0, wy - g, 8.15), face, 1.0, 5.0, win)
	_window(st, tc + bs * Vector3(0, 64.0, 4.95), face, 1.2, 5.0, win)
	# gothic spikes: pinnacles along the curtain wall, two slender towers by the great one, spirelets on the hall's ridge
	var nk := 5 if low else 9
	for k in nk:
		var x := -40.0 + k * 80.0 / (nk - 1)
		if absf(x) > 11.0:
			_prism(st, P.call(x, g + 14.0, 22.0), 0.9, 0.0, 6.0, 4, roof, yaw + PI / 4.0)
	for sx in [-1.0, 1.0]:
		var c2: Vector3 = P.call(sx * 15.0, g, -24.0)
		_prism(st, c2, 3.2, 3.0, 52.0, 8, dark, yaw)
		_prism(st, c2 + Vector3(0, 52.0, 0), 3.6, 3.6, 1.5, 8, mid, yaw)
		_prism(st, c2 + Vector3(0, 53.5, 0), 3.4, 0.0, 26.0, 8, roof, yaw)
		for k in 3:
			_window(st, c2 + bs * Vector3(0, 20.0 + k * 10.0, 3.2), face, 0.7, 3.6, win)
	for k in 3:
		_prism(st, P.call(-12.0 + k * 12.0, g + 43.0, -12.0), 1.0, 0.0, 8.0, 4, roof, yaw + PI / 4.0)
	# fires on the two back towers and the gatehouse's top
	for tw: Array in [towers[2], towers[3]]:
		var c: Vector3 = P.call(tw[0], g - 2.0, tw[1])
		FlameFX.add(fires, c + Vector3(0, float(tw[3]) + 2.6, 0), 9.0, 2.6, {"seed": rng.randf(), "wild": 1.0})
	FlameFX.add(fires, P.call(0, g + 26.2, 23.0), 7.0, 2.4, {"seed": rng.randf(), "wild": 1.0})


# A glowing lancet window (a tall pointed slit) standing just off a face: `out` the face's outward direction.
static func _window(st: SurfaceTool, c: Vector3, out: Vector3, w: float, h: float, col: Color) -> void:
	var o := out.normalized()
	var across := o.cross(Vector3.UP).normalized() * w * 0.5
	var p := c + o * 0.15
	var up := Vector3(0, h * 0.5, 0)
	_fquad(st, p - across - up, p + across - up, p + across + up * 0.7, p - across + up * 0.7, o, col)
	_ftri(st, p - across + up * 0.7, p + across + up * 0.7, p + up, o, col)


# Jagged mountains round the horizon, 520 to 950 m out, black against the glow (hazed).
static func _far_ring(st: SurfaceTool, s: int, low: bool, B) -> void:
	var ridge: FastNoiseLite = B._noise(s + 61, 0.006, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 3)
	var spikes: FastNoiseLite = B._noise(s + 62, 0.02, FastNoiseLite.TYPE_CELLULAR, 1)
	spikes.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
	var r0 := 520.0
	var r1 := 950.0
	var base := -LAVA_DROP - 3.0
	var around := 130 if low else 220
	var radial := 7 if low else 11
	var height := func(x: float, z: float) -> float:
		var d := Vector2(x, z).length()
		var t := clampf((d - r0) / (r1 - r0), 0.0, 1.0)
		var pk := smoothstep(0.1, 0.9, ridge.get_noise_2d(x, z) * 0.5 + 0.5)
		var sp := 1.0 - clampf(spikes.get_noise_2d(x, z) * 1.6, 0.0, 1.0)
		return base + smoothstep(0.0, 0.7, t) * (20.0 + pk * 150.0 + sp * sp * 70.0)
	var pts := []
	for i in radial + 1:
		var t := float(i) / radial
		var r := lerpf(r0, r1, pow(t, 0.8))
		var row := []
		for j in around:
			var a := TAU * j / around
			row.append(Vector3(cos(a) * r, height.call(cos(a) * r, sin(a) * r), sin(a) * r))
		pts.append(row)
	for i in radial:
		for j in around:
			var j1 := (j + 1) % around
			var q := [pts[i][j], pts[i + 1][j], pts[i + 1][j1], pts[i][j1]]
			for tri in [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]:
				var a: Vector3 = tri[0]
				var b: Vector3 = tri[1]
				var c: Vector3 = tri[2]
				var col := Color(0.1, 0.08, 0.08).lerp(Color(0.16, 0.12, 0.11), clampf((a.y - base) / 160.0, 0.0, 1.0))
				_colored_tri(st, a, b, c, Vector3.UP, col)
