# The full-set aura of the Doom Herald (set_auras.gd; Ted, Dec 16: every complete set gets one): "Ring of blades", built
# from his crown (doom_herald_halo.gd, the Halo of blades: a sunburst of small swords, long and short), his blessing
# (herald_dagger.gd: a blackened dagger with a gold winged guard, a violet grip and his cold blue runes; motes of rune
# light, gold specks and violet wisps behind it) and his skin (doom_herald.gd: near-black gunmetal, gold trim, royal
# violet, an invented script of curves and dots). Looks only: no light, no sound, no gameplay.
#   - ten small ghostly swords circling him slowly round his hips and thighs, each pointing outward and a little down,
#     like his halo laid round him (a turn about every 30 s, each at its own height, bobbing gently): blackened blades
#     with a cold blue edge and a rune glowing down the fuller, gold winged guards, violet grips, gold pommels. Drawn
#     turned to where the blade points on screen and foreshortened when it points at the camera. They go round with
#     him (his ring, never left behind), spaced nearly evenly (Dec 17: two could bunch up before);
#   - (Ted, Dec 17: "Maybe they shoot out, at their current angle, probably just when stationary and just once in a
#     while?") every DHR_SHOT_EVERY seconds one of them, drawn by lot, shoots straight out the way it points, fast,
#     fading as it goes, and a new one fades back into its place in the ring over about a second. Only when he stood
#     still as it was loosed (a blade already in flight finishes, left where it was loosed if he moves off). No flash:
#     nothing brightens, the blade only goes;
#   - a low dark-violet dread curling off the ground round his feet, fainter than before;
#   - a few gold specks drifting up round him, twinkling slowly and shallowly.
# (Ted, Dec 17: "Please remove the rising symbols, and just keep the awesome swords": the glyphs of his script that
# rose round him are gone; the dread and the specks stay, fewer and fainter, so the swords are the show. Both are left
# behind where they rose when he runs.)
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
#     trail (1 left where it was born, 0 shed while moving, -1 by hand: his ring) and ago (seconds since born).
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
#     magma_ramp, frost_ramp, cells(vec2), tongue(p, rnd, tt, age, fork), aura_speed(ago). Name any function of your
#     own with a prefix of this aura's (no clashes). No sin hash for noise; no flashes (anything that brightens does it
#     over a good part of a second, under 1 Hz).
extends RefCounted

const LABEL := "Ring of blades"
const PARTS := [10, 6, 8]   # circling blades, violet dread, gold specks (24; 45 before Dec 17, with the glyphs)

const HELPERS := """
const float DHR_SHOT_EVERY = 3.4;   // seconds between two blades shooting out ("just once in a while": a first guess)
const float DHR_FLY = 0.55;         // seconds a loosed blade flies, fading
"""

const VERTEX := """
		if (part == 0) {
			// a small sword circling him, pointing outward and a little down. Its place in the ring: its phase pulled
			// most of the way to the middle of its tenth of the ring (s1 is spread evenly with a jitter of up to a whole
			// step, which let two bunch up; this keeps them in order and nearly even, on Low graphics too)
			float slot = floor(s1 * 10.0);
			float sh = (s1 - 0.75 * (fract(s1 * 10.0) - 0.5) / 10.0) * 6.2832;
			// now and then one shoots out: each DHR_SHOT_EVERY seconds a blade drawn by lot, only if he stood still
			// when it was loosed (ts: seconds since this round's blade was loosed)
			float k = floor(tm / DHR_SHOT_EVERY);
			float ts = tm - k * DHR_SHOT_EVERY;
			bool mine = floor(hf(k, 0.713) * 10.0) == slot && aura_speed(ts) < 0.5;
			bool flying = mine && ts < DHR_FLY;
			float tw = tm - (flying ? ts : 0.0);   // (in flight: where it was in the ring when it was loosed)
			float an = sh + tw * 0.21;
			vec3 dir = normalize(vec3(cos(an), -0.32, sin(an)));
			pc = vec3(cos(an) * 0.66, 0.66 + 0.4 * s3 + 0.035 * sin(tw * 0.7 + s2 * 6.2832), sin(an) * 0.66);
			sz = s2 < 0.5 ? 0.39 : 0.3;    // (long and short, as on his halo)
			fade = 0.92;
			trail = -1.0;                  // (his ring goes round with him wherever he runs: Ted, Dec 17, "already good as-is")
			if (flying) {
				// straight out the way it points, fast and quickening (about 2.6 m in DHR_FLY), fading as it goes;
				// left where it was loosed if he moves off meanwhile
				float x = ts / DHR_FLY;
				pc += dir * 2.6 * x * (0.45 + 0.55 * x);
				fade *= 1.0 - smoothstep(0.2, 1.0, x);
				trail = 1.0;
				ago = ts;
			} else if (mine) {
				// its place in the ring empty a moment, then a new blade fading in over about a second
				fade *= smoothstep(DHR_FLY + 0.45, DHR_FLY + 1.45, ts);
			}
			vec3 vd = (MODELVIEW_MATRIX * vec4(dir, 0.0)).xyz;
			vec3 vu = (MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
			vec2 dh_u = length(vu.xy) > 1e-4 ? normalize(vu.xy) : vec2(0.0, 1.0);
			vec2 dh_r = vec2(dh_u.y, -dh_u.x);
			vec2 d2 = vec2(dot(vd.xy, dh_r), dot(vd.xy, dh_u));
			ex = atan(d2.y, d2.x);                                    // where the blade points on the sprite
			rnd = clamp(length(d2) / max(length(vd), 1e-4), 0.0, 1.0);   // how much of its length shows
			age = s2;
		} else if (part == 1) {
			// a low dark-violet dread curling off the ground round his feet (fainter since Dec 17)
			P = mix(3.6, 5.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + rnd;
			float r = 0.2 + 0.42 * age;
			pc = vec3(cos(an) * r, 0.09 + 0.05 * rnd, sin(an) * r);
			sz = 0.3 + 0.3 * age;
			asp = vec2(1.0, 0.55);
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.5, 1.0, age)) * 0.75;
		} else {
			// a few gold specks drifting up round him (smaller and fainter since Dec 17)
			P = mix(3.2, 4.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0 + age * 0.8;
			float r = 0.42 + 0.3 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r, 0.15 + age * 1.25 + 0.3 * hf(cy, s3 + 0.5), sin(an) * r);
			sz = 0.026 + 0.012 * hf(cy, s3 + 0.7);
			fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.6, 1.0, age)) * (0.84 + 0.16 * sin(tm * 3.0 + rnd * 40.0)) * 0.75;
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
			// the dread: a soft violet billow, churning slowly
			float b = vnoise(vec3(p * 1.7 + rnd * 20.0, tm * 0.35 + rnd * 3.0)) * 0.65 + vnoise(vec3(p * 3.6 + 5.0, tm * 0.5 + rnd)) * 0.35;
			float e = length(p) * 1.35 + (b - 0.5) * 0.85;
			a = (1.0 - smoothstep(0.2, 0.95, e)) * 0.42;
			col = lin(vec3(0.17, 0.11, 0.37)) * (0.5 + 0.4 * b) + lin(vec3(0.55, 0.49, 1.0)) * 0.12 * (1.0 - smoothstep(0.0, 0.7, e));
			glow = 0.2;
		} else {
			// a gold speck: a soft point, a faint four-pointed glint
			a = exp(-r2 * 7.0) * 0.35 + exp(-r2 * 28.0) + (exp(-abs(p.x) * 18.0 - abs(p.y) * 3.0) + exp(-abs(p.y) * 18.0 - abs(p.x) * 3.0)) * 0.4;
			col = lin(vec3(1.0, 0.85, 0.48)) * 1.6;
			glow = 0.9;
		}
"""
