# The full-set aura of the Stained-glass Saint (set_auras.gd; Ted, Dec 16: every complete set gets one). Looks only: no
# light, no sound, no gameplay. Built from her own look (glass_saint.gd: a gown of leaded jewel glass, emerald and jade
# at the skirt since Dec 10, sapphire, ruby, gold and amethyst, dark lead cames #1b1920; her crown the rose window; her
# blessing stained_glass, a spinning rose window shedding motes of coloured light, JEWEL_LIGHT in projectile.gd):
#   - 0 shards of leaded glass, each a jewel-coloured pane in a dark lead came, rising slowly round her in a lazy spiral
#     from her hem to her middle, turning over (a soft gleam sliding across each as it turns);
#   - 1 pools of coloured light on the ground round her feet, as if the sun were shining through a rose window: a
#     quatrefoil of glass light that comes and goes over several seconds and turns slowly;
#   - 2 motes of coloured light drifting down round her, as her blessing sheds them, some of them little four-pointed
#     sparkles (a slow, shallow twinkle under 0.5 Hz).
# Sizes, counts and speeds are first guesses, by eye.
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

const LABEL := "Sunlit glass"
const PARTS := [14, 7, 24]   # glass shards, pools of window light, motes of coloured light (45)

const HELPERS := """
// her glass, as seen (glass_saint.gd PALETTE), picked by k 0..1: emerald most of all (her skirt since Dec 10), then
// jade, sapphire, ruby, gold and amethyst
vec3 gs_glass(float k) {
	vec3 c = k < 0.3 ? vec3(0.102, 0.659, 0.376) : (k < 0.42 ? vec3(0.208, 0.769, 0.643) : (k < 0.58 ? vec3(0.165, 0.373, 0.851)
			: (k < 0.72 ? vec3(0.851, 0.173, 0.282) : (k < 0.88 ? vec3(0.965, 0.745, 0.22) : vec3(0.553, 0.333, 0.847)))));
	return lin(c);
}
// a shard: a convex pane of three to five uneven sides (q -1..1): how far inside its edge (> 0 inside)
float gs_pane(vec2 q, float rnd) {
	float d = 1.0;
	float a0 = rnd * 6.2832;
	int n = 3 + int(rnd * 97.0) % 3;
	for (int i = 0; i < 5; i++) {
		if (i >= n) {
			break;
		}
		float an = a0 + float(i) * 6.2832 / float(n) + (hf(float(i), rnd) - 0.5) * 0.8;
		float rr = 0.6 + 0.28 * hf(float(i) + 11.0, rnd);
		d = min(d, rr - dot(q, vec2(cos(an), sin(an))));
	}
	return d;
}
"""

const VERTEX := """
		if (part == 0) {
			// shards of leaded glass rising slowly round her in a lazy spiral, turning over
			P = mix(7.0, 9.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0 + age * 1.6;
			float r = 0.64 + 0.14 * hf(cy, s3 + 0.3) - 0.05 * age;
			pc = vec3(cos(an) * r, 0.2 + age * 0.9 + 0.04 * sin(tm * 0.8 + rnd * 9.0), sin(an) * r);
			sz = 0.1 + 0.05 * hf(cy, s3 + 0.6);
			ex = tm * (0.5 + 0.4 * rnd) + rnd * 12.0;   // its turn (under 1 turn in 6 s)
			fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.68, 1.0, age));
		} else if (part == 1) {
			// pools of window light on the ground round her feet, lying flat (squashed as the ground is seen)
			P = mix(5.5, 7.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + rnd * 0.7 + tm * 0.05;
			float r = 0.62 + 0.3 * hf(cy, s3 + 0.3);
			sz = 0.4 + 0.14 * hf(cy, s3 + 0.6);
			vec3 gs_g0 = vec3(cos(an) * r, 0.0, sin(an) * r);
			vec3 gs_vv = normalize((MODELVIEW_MATRIX * vec4(gs_g0, 1.0)).xyz);
			vec3 gs_vu = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
			float gs_el = clamp(abs(dot(gs_vv, gs_vu)), 0.2, 1.0);
			asp = vec2(1.0, gs_el);
			pc = gs_g0 + vec3(0.0, sz * gs_el * 0.5 + 0.01, 0.0);
			ex = tm * 0.12 + rnd * 6.2832;   // its turn
			fade = smoothstep(0.0, 0.35, age) * (1.0 - smoothstep(0.6, 1.0, age));
		} else {
			// motes of coloured light drifting down round her, swaying
			P = mix(3.5, 5.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0 + age * 0.7;
			float r = 0.55 + 0.3 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r + sin(age * 6.0 + rnd * 9.0) * 0.05, 1.3 - age * 1.2 + 0.15 * hf(cy, s3 + 0.5), sin(an) * r);
			sz = 0.05 + 0.025 * hf(cy, s3 + 0.7);
			ex = hf(cy, s3 + 0.9);   // its colour
			fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.65, 1.0, age)) * (0.85 + 0.15 * sin(tm * 2.6 + rnd * 20.0));
		}
"""

const FRAGMENT := """
		if (part == 0) {
			// a shard: jewel glass glowing with the light through it, a little ripple in it, in a dark lead came; tilted
			// its own way, narrowing as it turns edge-on, a soft gleam sliding across as it turns
			float cs = cos(md.z);
			float tl = rnd * 6.2832;
			vec2 q = vec2(p.x * cos(tl) - p.y * sin(tl), p.x * sin(tl) + p.y * cos(tl));
			q.x /= max(abs(cs), 0.22);
			float d = gs_pane(q, rnd);
			float inner = smoothstep(0.1, 0.14, d);
			float ripple = vnoise(vec3(q * 3.5 + rnd * 30.0, 1.0));
			float sheen = exp(-pow(q.x * 0.8 + q.y * 0.6 - sin(md.z * 0.7) * 1.3, 2.0) * 5.0);
			vec3 g = gs_glass(fract(rnd * 7.31));
			a = smoothstep(0.0, 0.03, d) * mix(1.0, 0.88, inner);
			col = mix(lin(vec3(0.106, 0.098, 0.125)), g * (1.15 + 0.4 * ripple) + lin(vec3(1.0, 0.96, 0.85)) * sheen * 0.6, inner);
			glow = inner * (0.5 + 0.3 * sheen);
		} else if (part == 1) {
			// a pool of window light: a round rose window thrown on the floor, its eight panes two colours turn about
			// round a gold heart, faint darker lines where the leads fall, soft at its edge as light on a floor is
			float tl = md.z;
			vec2 q = vec2(p.x * cos(tl) - p.y * sin(tl), p.x * sin(tl) + p.y * cos(tl));
			float rr = length(q);
			float an = atan(q.y, q.x);
			float inside = 1.0 - smoothstep(0.45, 0.9, rr);
			float heart = 1.0 - smoothstep(0.2, 0.28, rr);
			float sec = mod(floor((an + 3.14159) / 0.7854), 2.0);
			float leads = 1.0 - 0.35 * exp(-pow((rr - 0.25) * 20.0, 2.0)) - 0.3 * exp(-pow(abs(sin(4.0 * an)) * rr * 12.0, 2.0)) * step(0.27, rr);
			vec3 c1 = gs_glass(fract(rnd * 5.17));
			vec3 c2 = gs_glass(fract(rnd * 3.71 + 0.43));
			a = inside * leads * 0.38;
			col = mix(mix(c1, c2, sec), lin(vec3(0.965, 0.8, 0.35)), heart) * 1.6;
			glow = 0.9;
		} else {
			// a mote of coloured light; three in ten a little four-pointed sparkle
			if (rnd < 0.3) {
				a = exp(-r2 * 9.0) * 0.35 + exp(-r2 * 40.0) + (exp(-abs(p.x) * 16.0 - abs(p.y) * 2.8) + exp(-abs(p.y) * 16.0 - abs(p.x) * 2.8)) * 0.55;
			} else {
				a = exp(-r2 * 6.0) * 0.45 + exp(-r2 * 24.0);
			}
			a = min(a, 1.0);
			col = gs_glass(md.z) * 1.8 + lin(vec3(1.0, 0.95, 0.82)) * exp(-r2 * 30.0) * 0.8;
			glow = 0.85;
		}
"""
