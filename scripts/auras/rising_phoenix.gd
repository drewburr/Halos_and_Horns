# The full-set aura of the Rising Phoenix (set_auras.gd; Ted, Dec 16: every complete set gets one): "Phoenix plumes", her
# holy fire (projectile.gd _make_holy_fire) round her. Looks only: no light, no sound, no gameplay.
#   - little tongues of holy fire round her hem, white-gold at the heart, gold, then orange at their ends (warmer and
#     paler than her twin the Infernal Dragon's crimson tongues, smaller and further out than her gown's own hem flames);
#   - now and then a pair of flame wings (her blessing's sprite shape 10: an arm curving out to the tip, six feathers of
#     fire hanging off it) flares open low at her side or behind her and rises away, fading;
#   - fiery feathers shed from her wings drifting down round her sides and back, rocking as a real feather falls (the
#     tilt following the swing), gold at the root through orange to crimson at a glowing tip, each burning away from
#     the tip near the ground with a bright edge;
#   - embers rising off her, white-gold cooling to orange, wandering; kept small and fading by her shoulders.
# Nothing in the front sector above her knees but small embers: her face and bodice stay clear. Twinkles 0.5 Hz, shallow.
# Sizes, counts and timings are first guesses, by eye.
#
# How an aura file works. set_auras.gd builds one shader per aura from its SHADER, with this file's code pasted into
# its LOOK 100 branch (vertex and fragment) and HELPERS before vertex(). One MultiMesh of camera-facing quads per body;
# each quad's part is its place in PARTS (PARTS = how many sprites of each part; Low graphics keeps about 55%).
#   VERTEX: in scope c (INSTANCE_CUSTOM), part (int), s1 its phase 0..1 spread evenly through its part, s2 and s3 its
#     own random numbers, tm (TIME). Set: pc (its middle, rig metres: feet at 0, about 1.84 m tall, facing -z), sz (its
#     size in m), asp (width and height, times sz), age (0..1 through this life), rnd (a random number for this life),
#     ex (anything else, reaches the fragment as md.z), fade (how much shows, 0..1). P, t, cy are declared for the
#     usual life loop: P = seconds a life; t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3).
#   Left behind (Dec 17): a sprite with a life is drawn where the body was when it was born (set_auras.gd header).
#     VERTEX may set ago (seconds since born) or trail = 0.0 (no life of its own, an orbit: standing it stays round the
#     body as built, moving it is shed along the path in lives of `shed` s) or trail = -1.0 (placed by hand: nothing
#     moves it); ground = 1.0 (lies on or comes out of the ground: only where the body stood on the ground then);
#     patch = R (a patch of radius R lying flat on the ground at pc). aura_ground(ago) 1 on the ground then, 0 in the
#     air; aura_speed(ago) and cur_speed are how fast the body went then / goes now (m/s).
#   FRAGMENT: in scope p (-1..1 across the sprite, y up), age, rnd, md (md.z = ex), tm, r2 = dot(p, p). Set a (its
#     coverage), col (its colour, linear; hexes through lin()), glow (the share that adds light, 0..1). The shader
#     fades every sprite to nothing by the square's edge, into what it touches and past ~35 m, and never lets it
#     shrink under ~2 px.
#   Shared helpers: ih, hf(cy, s), h3(vec3), vnoise(vec3), lin(vec3), spectrum(t), prism_ramp, dragon_ramp,
#     magma_ramp, frost_ramp, cells(vec2), tongue(p, rnd, tt, age, fork). Name any function of your own with a
#     prefix of this aura's (no clashes). No sin hash for noise; no flashes (anything that brightens does it over a
#     good part of a second, under 1 Hz).
extends RefCounted

const LABEL := "Phoenix plumes"
# hem tongues, flame wings, falling feathers, rising embers
const PARTS := [11, 3, 12, 18]   # (Dec 17, Ted: "a bit densely produced": thinned)

const HELPERS := """
// her holy fire, linear HDR: orange-red at the flames' ends, gold, white-gold at the heart (her blessing's ramp)
vec3 phx_ramp(float k) {
	vec3 c = mix(vec3(0.3, 0.035, 0.01), vec3(1.25, 0.3, 0.035), smoothstep(0.0, 0.3, k));
	c = mix(c, vec3(1.9, 0.95, 0.16), smoothstep(0.26, 0.6, k));
	c = mix(c, vec3(2.3, 1.75, 0.8), smoothstep(0.66, 0.92, k));
	return mix(c, vec3(2.5, 2.3, 1.75), smoothstep(0.95, 1.2, k));
}
// the flame wings (projectile.gd SPRITE_SHADER shape 10): x how much is wing, y how far out along it (0 middle .. 1 tip)
vec2 phx_wings(vec2 p, float tm, float rnd) {
	vec2 q = vec2(abs(p.x), p.y + 0.06);
	float arm = 9.0;
	vec2 prev = vec2(0.04, -0.05);
	for (int i = 1; i <= 8; i++) {
		float s = float(i) / 8.0;
		vec2 pt = mix(mix(vec2(0.04, -0.05), vec2(0.3, 0.6), s), mix(vec2(0.3, 0.6), vec2(0.62, 0.5), s), s);
		vec2 e = pt - prev;
		float h = clamp(dot(q - prev, e) / dot(e, e), 0.0, 1.0);
		arm = min(arm, length(q - prev - e * h) - mix(0.075, 0.035, s));
		prev = pt;
	}
	float w0 = 1.0 - smoothstep(-0.01, 0.015, arm);
	float out_k = 0.0;
	for (int i = 0; i < 6; i++) {
		float s = mix(0.22, 1.0, float(i) / 5.0);
		vec2 root = mix(mix(vec2(0.04, -0.05), vec2(0.3, 0.6), s), mix(vec2(0.3, 0.6), vec2(0.62, 0.5), s), s);
		float th = mix(-1.5, -0.95, s);
		vec2 dir = vec2(cos(th), sin(th));
		vec2 d = q - root;
		float along = dot(d, dir);
		float side = abs(d.x * dir.y - d.y * dir.x);
		float len = mix(0.38, 0.56, s) * (0.93 + 0.07 * sin(tm * 3.2 + s * 9.0 + rnd * 6.0));
		float hw = 0.085 * (1.0 - smoothstep(0.45 * len, len, along)) + 0.004;
		float f = (1.0 - smoothstep(hw * 0.65, hw, side)) * step(-0.02, along) * step(along, len);
		if (f > w0) { out_k = clamp(along / len, 0.0, 1.0); }
		w0 = max(w0, f);
	}
	return vec2(w0, out_k);
}
"""

const VERTEX := """
		if (part == 0) {
			// little tongues of holy fire licking up round her hem
			P = mix(1.3, 1.9, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + (rnd - 0.5) * 0.5;
			float r = 0.64 + 0.1 * hf(cy, s3 + 0.3);
			sz = 0.2 + 0.1 * hf(cy, s3 + 0.6);
			asp = vec2(0.7, 1.0);
			pc = vec3(cos(an) * r, sz * 0.36, sin(an) * r);   // (its round foot just under the ground: it grows out of it)
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.5, 1.0, age));
		} else if (part == 1) {
			// a pair of flame wings flaring open low at her side or behind her, rising away and fading
			P = mix(4.6, 5.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = 1.5708 + (rnd - 0.5) * 4.0;    // (her sides and back: never in front of her)
			float r = 0.64 + 0.1 * hf(cy, s3 + 0.4);
			pc = vec3(cos(an) * r, 0.22 + age * 0.55, sin(an) * r);
			sz = 0.48 + 0.24 * age;
			asp = vec2(1.0, 0.72);
			fade = smoothstep(0.0, 0.28, age) * (1.0 - smoothstep(0.38, 0.85, age)) * 0.85;
		} else if (part == 2) {
			// fiery feathers shed from her wings, drifting down round her sides and back, rocking as they fall
			P = mix(5.5, 7.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = 1.5708 + (s3 - 0.5) * 4.0 + (rnd - 0.5) * 0.5;
			float r = 0.6 + 0.2 * hf(cy, s3 + 0.3);
			float ph = age * P * 1.45 + rnd * 6.2832;    // (its swing: ~0.23 Hz)
			vec3 sd = vec3(-sin(an), 0.0, cos(an));
			pc = vec3(cos(an) * r, 1.78 - age * 1.6, sin(an) * r) + sd * sin(ph) * 0.1;
			pc.y += 0.03 * cos(ph * 2.0);                // (a little lift at each end of the swing)
			sz = 0.19 + 0.06 * hf(cy, s3 + 0.6);
			ex = 1.5708 + (hf(cy, s3 + 0.8) - 0.5) * 1.6 + 0.5 * cos(ph);   // its tilt, rocking with the swing
			fade = smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(0.86, 1.0, age));
		} else {
			// embers rising off her, wandering, white-gold cooling to orange
			P = mix(2.6, 3.8, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0;
			float h = age * 1.75;
			float r = 0.58 + 0.14 * hf(cy, s3 + 0.3) - h * 0.1;
			pc = vec3(cos(an) * r + sin(age * 5.0 + rnd * 9.0) * 0.05, 0.08 + h, sin(an) * r + cos(age * 4.0 + rnd * 7.0) * 0.05);
			sz = 0.028 + 0.016 * hf(cy, s3 + 0.8);
			fade = smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.5, 0.88, age)) * (0.86 + 0.14 * sin(tm * 3.1 + rnd * 40.0));
		}
"""

const FRAGMENT := """
		if (part == 0) {
			vec2 f = tongue(p, rnd, tm * (1.3 + 0.5 * rnd), age, 0.55);
			a = smoothstep(0.0, 0.3, f.x);
			col = phx_ramp(f.y + 0.08);
			glow = 0.55 + 0.4 * smoothstep(0.4, 1.0, f.y);
		} else if (part == 1) {
			vec2 w = phx_wings(p, tm, rnd);
			float fl = vnoise(vec3(abs(p.x) * 6.0, p.y * 6.0 - tm * 3.0, rnd * 7.0));
			float r = length(p);
			a = w.x * (0.7 + 0.3 * fl);
			a = max(a, pow(max(0.0, 1.0 - r * 3.0), 2.0));
			col = phx_ramp(1.05 - r * 1.05 - w.y * 0.5 + (fl - 0.5) * 0.2);
			glow = 0.75;
		} else if (part == 2) {
			// a feather: a curved vane either side of a fine shaft, its barbs ragged at the edge, gold at the root through
			// orange to crimson, the tip glowing; past the middle of its fall it burns away from the tip, edge glowing
			float ang = md.z;
			vec2 q = vec2(p.x * cos(ang) + p.y * sin(ang), -p.x * sin(ang) + p.y * cos(ang));
			float s = clamp((q.y + 0.86) / 1.72, 0.0, 1.0);
			float x = q.x - 0.1 * s * s;
			float barbs = vnoise(vec3(q.y * 11.0 + (x > 0.0 ? 3.0 : 0.0), x * 2.0, rnd * 9.0));
			float w = 0.3 * sqrt(smoothstep(0.06, 0.3, s) * max(1.0 - pow(s, 5.0), 0.0)) * (x > 0.0 ? 1.0 : 0.62) * (0.8 + 0.2 * barbs);
			float inside = step(-0.86, q.y) * (1.0 - smoothstep(0.8, 0.88, q.y));
			float vane = (1.0 - smoothstep(w - 0.05, w, abs(x))) * inside;
			float shaft = exp(-abs(x) * 38.0) * step(-0.97, q.y) * (1.0 - smoothstep(0.7, 0.86, q.y));
			float burn = vnoise(vec3(q * 3.5, rnd * 4.0 + 11.0));
			float edge = s * 0.65 + burn * 0.45 - (1.75 - smoothstep(0.55, 1.0, age) * 1.6);
			float gone = smoothstep(-0.02, 0.0, edge);
			float hot = (1.0 - smoothstep(0.0, 0.14, abs(edge + 0.07))) * smoothstep(0.55, 0.7, age);
			a = max(vane * 0.95, shaft * 0.9) * (1.0 - gone);
			vec3 c = mix(lin(vec3(0.94, 0.74, 0.3)), lin(vec3(1.0, 0.54, 0.12)), smoothstep(0.08, 0.4, s));
			c = mix(c, lin(vec3(0.64, 0.08, 0.1)), smoothstep(0.42, 0.85, s));
			c *= (0.75 + 0.25 * barbs) * (0.86 + 0.14 * sin(q.y * 34.0 - abs(x) * 26.0));
			float tip = smoothstep(0.8, 0.97, s);
			col = c + phx_ramp(0.35) * tip * 0.5 + phx_ramp(0.8) * hot * 1.1 + lin(vec3(1.0, 0.94, 0.7)) * shaft * (1.0 - s) * 0.4;
			glow = clamp(0.3 + 0.6 * max(tip, hot), 0.0, 1.0);
		} else {
			a = exp(-r2 * 6.0) * 0.4 + exp(-r2 * 26.0);
			col = phx_ramp(1.15 - age * 0.75);
			glow = 0.9;
		}
"""
