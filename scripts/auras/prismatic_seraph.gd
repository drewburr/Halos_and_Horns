# The full-set aura of the Prismatic Seraph (set_auras.gd; Ted, Dec 16: every complete set gets one). Looks only: no
# light, no sound, no gameplay. Built from her own look (prismatic_seraph.gd: pearlescent white plate with gold edges,
# a thin-film rainbow, diamond-cut gems whose fire flashes every colour; her crown three crossed rainbow orbits round a
# four-pointed star; her blessing prismatic, a tumbling crystal shedding rainbow sparkles and crystal chips). She shares
# the Prismatic pair's rainbow (`spectrum`) with her twin the Prismatic Fiend (set_auras.gd LOOK 3: saturated glints on
# three tilted rings at his middle, rainbow tongues of flame rising); hers is the heavenly side of it: pale, pearly,
# everything coming DOWN as light does, and the rainbows made by her crystals rather than burning:
#   - 0 crystal prisms floating slowly round her at her hands and hips, pearl-white facets with rainbow fire along their
#     edges, turning; each casts a small, pale rainbow fan of light down from it that comes and goes over ~9 seconds;
#   - 1 pearly stars falling softly round her like blessed snow: white with a pastel tint of the rainbow drifting through
#     them, eight thin rays (a slow, shallow twinkle under 0.6 Hz);
#   - 2 a halo of light on the ground round her feet (her crown's orbits, laid down): streaks gliding round one ring at
#     their own paces, pearl-white heads and pastel tails, the rainbow laid round the ring drifting slowly (50 s).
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

const LABEL := "Pearl prisms"
const PARTS := [9, 24, 16]   # crystal prisms with their rainbows, falling pearl stars, the halo at her feet (49)

const HELPERS := """
// her rainbow, pale and pearly (linear): the pair's spectrum washed toward pearl white
vec3 ps_pastel(float t, float wash) {
	return lin(mix(spectrum(t), vec3(1.0, 0.98, 1.0), wash));
}
"""

const VERTEX := """
		if (part == 0) {
			// crystal prisms floating slowly round her at her hands and hips, bobbing, turning
			float an = s1 * 6.2832 + tm * 0.16;
			float r = 0.66 + 0.06 * sin(tm * 0.4 + s2 * 6.0);
			sz = 0.26 + 0.06 * s2;
			asp = vec2(0.62, 1.0);
			// (the crystal sits in the top of its sprite, its rainbow spreading below)
			pc = vec3(cos(an) * r, 0.72 + 0.42 * s3 + 0.06 * sin(tm * 0.6 + s1 * 9.0) - sz * 0.5, sin(an) * r);
			ex = tm * (0.45 + 0.3 * s2) + s3 * 9.0;   // its turn
			rnd = s2;
			age = 0.5 + 0.5 * sin(tm * 0.7 + s2 * 20.0);   // its rainbow coming and going (9 s)
			fade = 1.0;
		} else if (part == 1) {
			// pearly stars falling softly round her, swaying
			P = mix(3.8, 5.2, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0 - age * 0.9;
			float r = 0.56 + 0.3 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r + sin(age * 5.0 + rnd * 9.0) * 0.05, 1.4 - age * 1.3 + 0.12 * hf(cy, s3 + 0.5), sin(an) * r);
			sz = 0.06 + 0.03 * hf(cy, s3 + 0.7);
			ex = fract(rnd + age * 0.5 + tm * 0.03);   // its tint, drifting through the rainbow as it falls
			fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.65, 1.0, age)) * (0.82 + 0.18 * sin(tm * 3.4 + rnd * 25.0));
		} else {
			// the halo on the ground round her feet: streaks of light gliding round one ring, each at its own pace, drawn
			// along the way the ring runs across the screen there
			float an = s1 * 6.2832 + tm * (0.22 + 0.16 * s2);
			float rr = 0.62;
			pc = vec3(cos(an) * rr, 0.07, sin(an) * rr);
			sz = 0.32;
			vec3 ps_tg = (MODELVIEW_MATRIX * vec4(-sin(an), 0.0, cos(an), 0.0)).xyz;
			vec3 ps_up = (MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
			vec2 ps_u = length(ps_up.xy) > 1e-4 ? normalize(ps_up.xy) : vec2(0.0, 1.0);
			vec2 ps_r = vec2(ps_u.y, -ps_u.x);
			ex = atan(dot(ps_tg.xy, ps_u), dot(ps_tg.xy, ps_r));   // which way the ring runs across its sprite
			// how long it looks: its own length, shorter where the ring runs away from you
			age = length(ps_tg.xy) / max(length(ps_tg), 1e-4) * (0.55 + 0.4 * s3);
			rnd = fract(an / 6.2832 + tm * 0.02);   // its hue: the rainbow laid round the ring, drifting (50 s)
			fade = 0.75;
		}
"""

const FRAGMENT := """
		if (part == 0) {
			// a crystal: a long diamond of pearl-white facets (lit a little differently each side, narrowing as it turns
			// edge-on), rainbow fire along its edges and its middle ridge; under it a pale fan of rainbow light
			vec2 m = vec2(p.x * 0.62, p.y) - vec2(0.0, 0.55);
			float cs = cos(md.z);
			float w = 0.15 * max(abs(cs), 0.3);
			float dd = abs(m.x) / w + abs(m.y) / 0.34;
			float body = 1.0 - smoothstep(0.9, 1.0, dd);
			float side = m.x * cs > 0.0 ? 1.0 : 0.0;
			float shade = 0.62 + 0.16 * side + 0.14 * (m.y > 0.0 ? 1.0 : 0.0);
			float edge = smoothstep(0.62, 0.95, dd) + exp(-abs(m.x) / w * 10.0) * 0.45;
			vec3 fire = lin(spectrum(fract(m.y * 1.3 + md.z * 0.08 + rnd)));
			vec3 cc = lin(vec3(0.96, 0.95, 0.98)) * shade + fire * edge * 1.1;
			// its rainbow: a fan spreading down from its lower point, red on one side to violet on the other
			float dy = -0.34 - m.y;
			float fan_an = atan(m.x, max(dy, 1e-3));
			float fa = smoothstep(0.0, 0.14, dy) * (1.0 - smoothstep(0.3, 0.82, dy)) * (1.0 - smoothstep(0.26, 0.38, abs(fan_an)));
			fa *= 0.15 + 0.3 * age;
			vec3 fc = ps_pastel(clamp((fan_an + 0.34) / 0.68, 0.0, 1.0), 0.25) * 1.5;
			a = body + fa * (1.0 - body);
			col = (cc * body + fc * fa * (1.0 - body)) / max(a, 0.001);
			glow = mix(0.95, 0.4, body / max(a, 0.001));
		} else if (part == 1) {
			// a pearly star: a soft white heart, four long thin rays and four short ones, a pastel tint
			a = exp(-r2 * 28.0) + exp(-r2 * 7.0) * 0.25;
			a += (exp(-abs(p.x) * 22.0 - abs(p.y) * 2.6) + exp(-abs(p.y) * 22.0 - abs(p.x) * 2.6)) * 0.5;
			vec2 q = vec2(p.x + p.y, p.x - p.y) * 0.7071;
			a += (exp(-abs(q.x) * 26.0 - abs(q.y) * 5.5) + exp(-abs(q.y) * 26.0 - abs(q.x) * 5.5)) * 0.35;
			a = min(a, 1.0);
			col = ps_pastel(md.z, 0.55) * 1.6 + vec3(0.3) * exp(-r2 * 30.0);
			glow = 0.85;
		} else {
			// a streak of the halo: a fine line along the ring in a soft glow, a pearl-white head going first and a
			// pastel tail fading behind it
			float ca = cos(md.z);
			float sa = sin(md.z);
			vec2 q = vec2(p.x * ca + p.y * sa, -p.x * sa + p.y * ca);
			float L = 0.9 * max(age, 0.06);
			float d = length(vec2(max(abs(q.x) - L, 0.0), q.y));
			float along = clamp((q.x + L) / (2.0 * L), 0.0, 1.0);   // 0 its tail .. 1 its head
			a = (exp(-d * d * 300.0) * 0.9 + exp(-d * 10.0) * 0.22) * (0.15 + 0.85 * along * along);
			a = min(a, 1.0);
			col = mix(ps_pastel(rnd, 0.5) * 1.5, vec3(1.9, 1.85, 1.95), smoothstep(0.75, 1.0, along) * 0.6);
			glow = 0.92;
		}
"""
