# The full-set aura of the Doom Herald (set_auras.gd; Ted, Dec 16: every complete set gets one): "Ring of blades", built
# from his crown (doom_herald_halo.gd, the Halo of blades: a sunburst of small swords, long and short), his blessing
# (herald_dagger.gd: a blackened dagger with a gold winged guard, a violet grip and his cold blue runes; motes of rune
# light, gold specks and violet wisps behind it) and his skin (doom_herald.gd: near-black gunmetal, gold trim, royal
# violet, an invented script of curves and dots). Looks only: no light, no sound, no gameplay.
#   - ten small ghostly swords circling him slowly round his hips and thighs, each pointing outward and a little down,
#     like his halo laid round him (a turn about every 30 s, each at its own height, bobbing gently): blackened blades
#     with a cold blue edge and a rune glowing down the fuller, gold winged guards, violet grips, gold pommels. Drawn
#     turned to where the blade points on screen and foreshortened when it points at the camera;
#   - glyphs of his holy script (open rings, an inner arc, a dot: curves only, never staves) rising slowly from the
#     ground round him in cold blue light and fading by his waist;
#   - a low dark-violet dread curling off the ground round his feet;
#   - gold specks drifting up round him, twinkling slowly and shallowly.
# Nothing reaches his face; the blades pass in front of his tabard small and dark-bodied. Sizes, counts and timings are
# first guesses, by eye.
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

const LABEL := "Ring of blades"
# circling blades, rising glyphs, violet dread, gold specks
const PARTS := [10, 12, 9, 14]

const HELPERS := """
float dhr_ink(float d, float w) { return 1.0 - smoothstep(w * 0.45, w, d); }
// a glyph of his holy script (doom_herald.gd hglyph): an open ring at a hashed turn, sometimes a smaller arc inside it
// opening the other way, and a dot. g the glyph's own -1..1 square, h its number 0..1.
float dhr_glyph(vec2 g, float h) {
	float a0 = h * 6.2832;
	float r = 0.62 + 0.16 * fract(h * 7.31);
	vec2 c = vec2(0.0, 0.12 * (fract(h * 3.7) - 0.5));
	float ang = atan(g.y - c.y, g.x - c.x);
	float gap = abs(mod(ang - a0 + 3.1416, 6.2832) - 3.1416);
	float f = dhr_ink(abs(length(g - c) - r), 0.13) * smoothstep(0.55, 0.75, gap);
	float gap2 = abs(mod(ang - a0, 6.2832) - 3.1416);
	f = max(f, dhr_ink(abs(length(g - c) - r * 0.42), 0.11) * smoothstep(1.9, 1.6, gap2) * step(0.35, fract(h * 5.3)));
	f = max(f, dhr_ink(length(g - c + vec2(cos(a0), sin(a0)) * r * 0.05), 0.15) * step(fract(h * 11.7), 0.6));
	return f;
}
"""

const VERTEX := """
		if (part == 0) {
			// a small sword circling him, pointing outward and a little down
			float an = s1 * 6.2832 + tm * 0.21;
			pc = vec3(cos(an) * 0.66, 0.66 + 0.4 * s3 + 0.035 * sin(tm * 0.7 + s2 * 6.2832), sin(an) * 0.66);
			sz = s2 < 0.5 ? 0.39 : 0.3;    // (long and short, as on his halo)
			vec3 dir = normalize(vec3(cos(an), -0.32, sin(an)));
			vec3 vd = (MODELVIEW_MATRIX * vec4(dir, 0.0)).xyz;
			vec3 vu = (MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
			vec2 dh_u = length(vu.xy) > 1e-4 ? normalize(vu.xy) : vec2(0.0, 1.0);
			vec2 dh_r = vec2(dh_u.y, -dh_u.x);
			vec2 d2 = vec2(dot(vd.xy, dh_r), dot(vd.xy, dh_u));
			ex = atan(d2.y, d2.x);                                    // where the blade points on the sprite
			rnd = clamp(length(d2) / max(length(vd), 1e-4), 0.0, 1.0);   // how much of its length shows
			age = s2;
			fade = 0.92;
		} else if (part == 1) {
			// a glyph of his script rising slowly from the ground in cold light, fading by his waist
			P = mix(4.2, 5.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0;
			float r = 0.5 + 0.22 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r, 0.1 + age * 0.95, sin(an) * r);
			sz = 0.08 + 0.03 * hf(cy, s3 + 0.6);
			fade = smoothstep(0.0, 0.25, age) * (1.0 - smoothstep(0.55, 1.0, age)) * 0.9;
		} else if (part == 2) {
			// a low dark-violet dread curling off the ground round his feet
			P = mix(3.6, 5.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + rnd;
			float r = 0.2 + 0.42 * age;
			pc = vec3(cos(an) * r, 0.09 + 0.05 * rnd, sin(an) * r);
			sz = 0.3 + 0.3 * age;
			asp = vec2(1.0, 0.55);
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.5, 1.0, age));
		} else {
			// gold specks drifting up round him
			P = mix(3.2, 4.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0 + age * 0.8;
			float r = 0.42 + 0.3 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r, 0.15 + age * 1.25 + 0.3 * hf(cy, s3 + 0.5), sin(an) * r);
			sz = 0.03 + 0.015 * hf(cy, s3 + 0.7);
			fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.6, 1.0, age)) * (0.84 + 0.16 * sin(tm * 3.0 + rnd * 40.0));
		}
"""

const FRAGMENT := """
		if (part == 0) {
			// the sword, laid along u (pommel -1 .. point +1) and v across it; foreshortened along u
			float ang = md.z;
			vec2 q = vec2(p.x * cos(ang) + p.y * sin(ang), -p.x * sin(ang) + p.y * cos(ang));
			float u = q.x / max(rnd, 0.28);
			float v = q.y;
			float av = abs(v);
			// blade: from the guard (u -0.42) to the point (0.88), tapering over its last quarter
			float bw = 0.085 * clamp((0.88 - u) / 0.3, 0.0, 1.0);
			float blade = max(av - bw, max(-0.42 - u, u - 0.88));
			float fill = 1.0 - smoothstep(-0.012, 0.012, blade);
			float edge = fill * smoothstep(-0.045, -0.008, blade);
			float fuller = fill * (1.0 - smoothstep(0.012, 0.03, av)) * smoothstep(-0.36, -0.3, u) * (1.0 - smoothstep(0.45, 0.55, u));
			// guard: a gold bar with its wing tips swept back toward the grip
			float gw = 0.2;
			float gy = -0.46 - 0.12 * pow(clamp(av / gw, 0.0, 1.0), 2.0);
			float guard = (1.0 - smoothstep(0.025, 0.045, abs(u - gy))) * (1.0 - smoothstep(gw - 0.02, gw + 0.01, av));
			// grip, wrapped in violet; gold pommel
			float grip = (1.0 - smoothstep(0.03, 0.045, av)) * step(-0.74, u) * step(u, -0.48);
			float wrap = 0.75 + 0.25 * sin(u * 120.0);
			float pom = 1.0 - smoothstep(0.05, 0.075, length(vec2(u + 0.79, v)));
			float runes = fuller * (0.55 + 0.45 * sin(u * 46.0)) * (0.8 + 0.2 * sin(tm * 2.2 + md.z * 3.0 + age * 20.0));
			vec3 steel = lin(vec3(0.25, 0.27, 0.31)) * (0.75 + 0.3 * smoothstep(0.0, 0.08, v));
			vec3 cold = lin(vec3(0.66, 0.86, 1.0));
			vec3 gold = lin(vec3(0.9, 0.69, 0.29));
			col = steel;
			col = mix(col, cold * 1.4, edge * 0.8);
			col = mix(col, cold * 2.0, runes);
			col = mix(col, lin(vec3(0.17, 0.11, 0.37)) * wrap, grip);
			col = mix(col, gold * 1.25, max(guard, pom));
			a = max(max(fill, guard), max(grip, pom)) * 0.95;
			a = max(a, 0.16 * exp(-pow(av / 0.16, 2.0)) * smoothstep(-0.5, -0.3, u) * (1.0 - smoothstep(0.8, 0.95, u)));   // (a cold haze)
			glow = clamp(0.12 + 0.75 * max(edge, runes) + 0.2 * max(guard, pom) + 0.6 * (1.0 - max(fill, max(guard, max(grip, pom)))), 0.0, 1.0);
			col = mix(cold * 0.9, col, max(fill, max(guard, max(grip, pom))));
		} else if (part == 1) {
			float f = dhr_glyph(p * 1.2, rnd);
			a = f + 0.18 * exp(-r2 * 2.5);
			col = mix(lin(vec3(0.66, 0.86, 1.0)) * 0.9, lin(vec3(0.86, 0.95, 1.0)) * 1.8, f);
			glow = 0.88;
		} else if (part == 2) {
			float b = vnoise(vec3(p * 1.7 + rnd * 20.0, tm * 0.35 + rnd * 3.0)) * 0.65 + vnoise(vec3(p * 3.6 + 5.0, tm * 0.5 + rnd)) * 0.35;
			float e = length(p) * 1.35 + (b - 0.5) * 0.85;
			a = (1.0 - smoothstep(0.2, 0.95, e)) * 0.42;
			col = lin(vec3(0.17, 0.11, 0.37)) * (0.5 + 0.4 * b) + lin(vec3(0.55, 0.49, 1.0)) * 0.12 * (1.0 - smoothstep(0.0, 0.7, e));
			glow = 0.2;
		} else {
			a = exp(-r2 * 7.0) * 0.35 + exp(-r2 * 28.0) + (exp(-abs(p.x) * 18.0 - abs(p.y) * 3.0) + exp(-abs(p.y) * 18.0 - abs(p.x) * 3.0)) * 0.4;
			col = lin(vec3(1.0, 0.85, 0.48)) * 1.6;
			glow = 0.9;
		}
"""
