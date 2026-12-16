# The full-set aura of the Pegasus Maiden (set_auras.gd; Ted, Dec 16: every complete set gets one): "Stardust canter",
# built from her own colours (pegasus_knight.gd: pearl, gold, a pearly rainbow) and her blessing (projectile.gd
# _make_horn: pastel stars shaken out of a mane of light, golden hoof prints where it lands). Looks only: no light, no
# sound, no gameplay.
#   - little soft five-pointed stars in her mane's pastels (lilac, pink, aqua, pale gold) drifting down round her sides
#     and back in a slow spiral, turning, twinkling slowly and shallowly;
#   - a few white down feathers off her wings, rocking as they fall, a pearly rainbow sheen sliding over them as they tilt;
#   - every 1.6 s one of her hooves "stamps": a little gold horseshoe print glows on the ground in front of that hoof (drawn
#     squashed, as a print lying on the ground is seen from standing height) and fades, and a spray of gold and pastel
#     sparks kicks up off it and falls back;
#   - a fine stardust of pastel motes wheeling slowly round her legs and skirt.
# Nothing above her knees in front of her but the falling stars at her sides: her face and bodice stay clear. Sizes,
# counts and timings are first guesses, by eye.
#
# How an aura file works. set_auras.gd builds one shader per aura from its SHADER, with this file's code pasted into
# its LOOK 100 branch (vertex and fragment) and HELPERS before vertex(). One MultiMesh of camera-facing quads per body;
# each quad's part is its place in PARTS (PARTS = how many sprites of each part; Low graphics keeps about 55%).
#   VERTEX: in scope c (INSTANCE_CUSTOM), part (int), s1 its phase 0..1 spread evenly through its part, s2 and s3 its
#     own random numbers, tm (TIME). Set: pc (its middle, rig metres: feet at 0, about 1.84 m tall, facing -z), sz (its
#     size in m), asp (width and height, times sz), age (0..1 through this life), rnd (a random number for this life),
#     ex (anything else, reaches the fragment as md.z), fade (how much shows, 0..1). P, t, cy are declared for the
#     usual life loop: P = seconds a life; t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3).
#   FRAGMENT: in scope p (-1..1 across the sprite, y up), age, rnd, md (md.z = ex), tm, r2 = dot(p, p). Set a (its
#     coverage), col (its colour, linear; hexes through lin()), glow (the share that adds light, 0..1). The shader
#     fades every sprite to nothing by the square's edge, into what it touches and past ~35 m, and never lets it
#     shrink under ~2 px.
#   Shared helpers: ih, hf(cy, s), h3(vec3), vnoise(vec3), lin(vec3), spectrum(t), prism_ramp, dragon_ramp,
#     magma_ramp, frost_ramp, cells(vec2), tongue(p, rnd, tt, age, fork). Name any function of your own with a
#     prefix of this aura's (no clashes). No sin hash for noise; no flashes (anything that brightens does it over a
#     good part of a second, under 1 Hz).
extends RefCounted

const LABEL := "Stardust canter"
# falling stars, down feathers, hoof prints (one a side), hoof sparks, stardust
const PARTS := [16, 7, 2, 14, 13]

const HELPERS := """
// her mane's pastels as seen (projectile.gd MANE_COLOURS): lilac, pink, aqua, pale gold; i 0..1 picks one
vec3 peg_pastel(float i) {
	int k = int(clamp(i, 0.0, 0.999) * 4.0);
	vec3 c = k == 0 ? vec3(0.86, 0.72, 1.0) : (k == 1 ? vec3(1.0, 0.74, 0.9) : (k == 2 ? vec3(0.68, 0.96, 0.94) : vec3(1.0, 0.88, 0.58)));
	return lin(c);
}
// a stamping hoof: which side (0 her right, 1 her left) and where its print lies (rig metres)
vec3 peg_hoof(float side) {
	return vec3(side < 0.5 ? -0.11 : 0.11, 0.0, -0.3);
}
"""

const VERTEX := """
		if (part == 0) {
			// soft pastel stars drifting down round her sides and back in a slow spiral, turning
			P = mix(5.5, 7.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = 1.5708 + (s3 - 0.5) * 4.2 + (rnd - 0.5) * 0.4 + age * 0.9;
			float r = 0.5 + 0.22 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r, 1.74 - age * 1.55 + 0.03 * sin(age * 9.0 + rnd * 6.0), sin(an) * r);
			sz = 0.09 + 0.035 * hf(cy, s3 + 0.6);
			ex = rnd * 6.2832 + tm * (hf(cy, s3 + 0.8) - 0.5) * 1.2;   // its turn (under 0.1 turns a second)
			fade = smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.8, 1.0, age)) * (0.82 + 0.18 * sin(tm * 3.3 + rnd * 30.0));
		} else if (part == 1) {
			// white down feathers off her wings, rocking as they fall
			P = mix(6.5, 8.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = 1.5708 + (s3 - 0.5) * 4.0 + (rnd - 0.5) * 0.5;
			float r = 0.55 + 0.2 * hf(cy, s3 + 0.3);
			float ph = age * P * 1.35 + rnd * 6.2832;
			vec3 sd = vec3(-sin(an), 0.0, cos(an));
			pc = vec3(cos(an) * r, 1.8 - age * 1.65, sin(an) * r) + sd * sin(ph) * 0.1;
			pc.y += 0.03 * cos(ph * 2.0);
			sz = 0.16 + 0.05 * hf(cy, s3 + 0.6);
			ex = 1.5708 + (hf(cy, s3 + 0.8) - 0.5) * 1.6 + 0.5 * cos(ph);
			fade = smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(0.82, 1.0, age));
		} else if (part == 2) {
			// a gold horseshoe print glowing on the ground beside the hoof that stamped, fading
			float side = s1 < 0.5 ? 0.0 : 1.0;
			P = 3.2; t = tm / P + side * 0.5; cy = floor(t); age = fract(t); rnd = hf(cy, side + 0.5);
			pc = peg_hoof(side) + vec3(0.0, 0.06, 0.0);
			sz = 0.24;
			asp = vec2(1.0, 0.42);
			ex = side;
			fade = smoothstep(0.0, 0.1, age) * (1.0 - smoothstep(0.22, 0.7, age)) * 0.85;
		} else if (part == 3) {
			// sparks kicked up off it, gold and pastel, falling back
			float side = s1 < 0.5 ? 0.0 : 1.0;
			P = 3.2; t = tm / P + side * 0.5; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float tl = age * P;
			float an = rnd * 6.2832;
			float out_v = 0.25 + 0.3 * hf(cy, s3 + 0.3);
			float up_v = 0.9 + 0.6 * hf(cy, s3 + 0.5);
			pc = peg_hoof(side) + vec3(cos(an) * out_v * tl, 0.03 + up_v * tl - 2.4 * tl * tl, sin(an) * out_v * tl);
			pc.y = max(pc.y, 0.02);
			sz = 0.04 + 0.02 * hf(cy, s3 + 0.7);
			ex = tl * (1.5 + 2.0 * rnd);   // its turn
			fade = smoothstep(0.0, 0.06, age) * (1.0 - smoothstep(0.1, 0.24, age));
		} else {
			// stardust wheeling slowly round her legs and skirt
			P = mix(4.0, 6.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0 + tm * 0.35;
			float r = 0.42 + 0.16 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r, 0.12 + 0.55 * hf(cy, s3 + 0.5) + age * 0.35, sin(an) * r);
			sz = 0.022 + 0.012 * hf(cy, s3 + 0.7);
			fade = smoothstep(0.0, 0.25, age) * (1.0 - smoothstep(0.6, 1.0, age)) * (0.8 + 0.2 * sin(tm * 2.9 + rnd * 40.0));
		}
"""

const FRAGMENT := """
		if (part == 0) {
			// a soft little five-pointed star (her blessing's), pale at its heart
			float ang = md.z;
			vec2 q = vec2(p.x * cos(ang) - p.y * sin(ang), p.x * sin(ang) + p.y * cos(ang));
			float rr = length(q);
			float k = 0.5 + 0.5 * cos(atan(q.y, q.x) * 5.0);
			float d = rr - mix(0.3, 0.78, pow(k, 2.5));
			a = (1.0 - smoothstep(-0.06, 0.04, d)) * 0.9 + 0.35 * exp(-r2 * 4.0);
			col = mix(peg_pastel(rnd) * 1.3, vec3(1.25, 1.2, 1.15), exp(-r2 * 14.0));
			glow = 0.7;
		} else if (part == 1) {
			// a down feather: a soft plume either side of a fine shaft, its barbs wispy, round at the tip; pearl white
			// with a pastel rainbow sheen sliding along it as it tilts
			float ang = md.z;
			vec2 q = vec2(p.x * cos(ang) + p.y * sin(ang), -p.x * sin(ang) + p.y * cos(ang));
			float s = clamp((q.y + 0.86) / 1.72, 0.0, 1.0);
			float x = q.x - 0.12 * s * s;
			float wisp = vnoise(vec3(q.y * 9.0 + (x > 0.0 ? 5.0 : 0.0), abs(x) * 6.0, rnd * 9.0));
			float w = 0.34 * sqrt(smoothstep(0.04, 0.3, s) * max(1.0 - pow(s, 4.0), 0.0)) * (x > 0.0 ? 1.0 : 0.75);
			float soft = 0.08 + 0.12 * wisp;
			float vane = (1.0 - smoothstep(w - soft, w + 0.02, abs(x))) * step(-0.86, q.y) * (1.0 - smoothstep(0.8, 0.9, q.y));
			float shaft = exp(-abs(x) * 40.0) * step(-0.97, q.y) * (1.0 - smoothstep(0.65, 0.85, q.y));
			a = max(vane * (0.75 + 0.2 * wisp), shaft * 0.8);
			vec3 sheen = pow(spectrum(fract(s * 0.7 + md.z * 0.25 + rnd)), vec3(2.2));
			col = mix(lin(vec3(0.97, 0.95, 0.97)), sheen, 0.22 * smoothstep(0.1, 0.9, s)) * (0.8 + 0.12 * sin(q.y * 30.0 - abs(x) * 22.0));
			glow = 0.25;
		} else if (part == 2) {
			// a gold horseshoe, its toe toward her front (down the sprite), open at the heel, three nail holes a side
			vec2 q = vec2(p.x, -p.y * 1.05 - 0.02);
			float rq = length(q);
			float ang = atan(q.x, -q.y);
			float open = 1.0 - smoothstep(0.48, 0.66, abs(ang));
			float d = abs(rq - 0.55) - 0.15;
			float shoe = (1.0 - smoothstep(-0.03, 0.04, d)) * (1.0 - open);
			float holes = 0.0;
			for (int i = 0; i < 3; i++) {
				float h = 1.25 + float(i) * 0.6;
				holes += 1.0 - smoothstep(0.04, 0.07, length(vec2(abs(q.x), q.y) - 0.55 * vec2(sin(h), -cos(h))));
			}
			a = shoe * (1.0 - 0.7 * clamp(holes, 0.0, 1.0)) + 0.3 * pow(max(0.0, 1.0 - abs(d) * 3.0), 2.0) * (1.0 - open) + 0.2 * exp(-r2 * 3.0);
			col = mix(lin(vec3(0.94, 0.77, 0.36)) * 1.5, vec3(1.5, 1.35, 1.0), 0.4 * (1.0 - smoothstep(0.0, 0.08, abs(rq - 0.55))));
			glow = 0.5;
		} else if (part == 3) {
			// a spark: a little four-pointed glint, gold, or now and then one of her pastels
			float ang = md.z;
			vec2 q = vec2(p.x * cos(ang) - p.y * sin(ang), p.x * sin(ang) + p.y * cos(ang));
			a = exp(-r2 * 9.0) * 0.35 + exp(-r2 * 40.0) + (exp(-abs(q.x) * 14.0 - abs(q.y) * 2.6) + exp(-abs(q.y) * 14.0 - abs(q.x) * 2.6)) * 0.6;
			col = (rnd < 0.6 ? lin(vec3(1.0, 0.85, 0.45)) : peg_pastel(fract(rnd * 7.0))) * 1.6;
			glow = 0.9;
		} else {
			a = exp(-r2 * 6.0) * 0.4 + exp(-r2 * 26.0);
			col = peg_pastel(rnd) * 1.5;
			glow = 0.9;
		}
"""
