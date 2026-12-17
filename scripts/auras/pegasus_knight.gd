# The full-set aura of the Pegasus Maiden (set_auras.gd; Ted, Dec 16: every complete set gets one): "Pixie-dust canter",
# built from her own colours (pegasus_knight.gd: pearl, gold, a pearly rainbow) and her blessing (projectile.gd
# _make_horn: pastel stars shaken out of a mane of light, golden hoof prints where it lands). Looks only: no light, no
# sound, no gameplay.
#   - 0 every 1.6 s one of her hooves "stamps": a little gold horseshoe print glows on the ground in front of that hoof
#     (drawn squashed, as a print lying on the ground is seen from standing height) and fades, and
#   - 1 a spray of gold and pastel sparks kicks up off it and falls back;
#   - 2 pixie dust: a fine glittering dust in her mane's pastels (lilac, pink, aqua, pale gold), sprinkling off her wings
#     and shoulders at her back and sides and off her skirt below the knee, drifting down, swaying a little, and
#     settling on the ground, where it lies glittering a moment before it fades; most grains soft points of light, one
#     in three a little four-pointed glint (a slow, shallow twinkle under 0.5 Hz, so the whole cloud glitters without
#     anything flashing). A grain shed while she runs is a little sprinkle of four (three smaller grains round it), so
#     the wake she leaves reads as a trail of dust, not a few lone sparks, with no more sprites.
# (Ted, Dec 17: "horseshoes on the ground are great, especially if she leaves them briefly behind as she runs, but drop
# the feathers and stars, and let's have her spread pixie dust or some shit": the falling five-pointed stars and the
# down feathers are gone, and the stardust that wheeled round her legs is folded into the pixie dust.) Every part has a
# life, so as she runs each is left behind where it was born (set_auras.gd): the prints lie a moment on the ground
# behind her and the dust falls in a glittering wake. Standing, nothing changes. Nothing above her knees in front of
# her: her face and bodice stay clear. Sizes, counts and timings are first guesses, by eye.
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

const LABEL := "Pixie-dust canter"
# hoof prints (one a side), hoof sparks, pixie dust
const PARTS := [8, 16, 34]   # prints, sparks, dust (58; prints 2 and sparks 12 before v0.15.1)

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
			// a gold horseshoe print glowing on the ground beside the hoof that stamped, fading. Standing, the first two
			// in turn (one every 1.6 s, as before v0.15.1); moving, all eight: one every 0.4 s, left and right in turn,
			// left along her path; only where she stood on the ground (none in the air)
			float j = floor(s1 * 8.0);
			float side = mod(j, 2.0);
			P = 3.2; t = tm / P + j / 8.0 + side * 0.5; cy = floor(t); age = fract(t); rnd = hf(cy, j + 0.5);
			ground = 1.0;
			pc = peg_hoof(side) + vec3(0.0, 0.06, 0.0);
			sz = 0.24;
			asp = vec2(1.0, 0.42);
			ex = side;
			fade = smoothstep(0.0, 0.1, age) * (1.0 - smoothstep(0.22, 0.7, age)) * 0.85;
			fade *= j < 1.5 ? 1.0 : smoothstep(1.0, 2.5, aura_speed(age * P));
		} else if (part == 1) {
			// sparks kicked up off it, gold and pastel, falling back (two to each print)
			float j = mod(floor(s1 * 16.0), 8.0);
			float side = mod(j, 2.0);
			P = 3.2; t = tm / P + j / 8.0 + side * 0.5; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			ground = 1.0;
			float tl = age * P;
			float an = rnd * 6.2832;
			float out_v = 0.25 + 0.3 * hf(cy, s3 + 0.3);
			float up_v = 0.9 + 0.6 * hf(cy, s3 + 0.5);
			pc = peg_hoof(side) + vec3(cos(an) * out_v * tl, 0.03 + up_v * tl - 2.4 * tl * tl, sin(an) * out_v * tl);
			pc.y = max(pc.y, 0.02);
			sz = 0.04 + 0.02 * hf(cy, s3 + 0.7);
			ex = tl * (1.5 + 2.0 * rnd);   // its turn
			fade = smoothstep(0.0, 0.06, age) * (1.0 - smoothstep(0.1, 0.24, age));
			fade *= j < 1.5 ? 1.0 : smoothstep(1.0, 2.5, aura_speed(age * P));
		} else {
			// pixie dust sprinkling off her: two grains in three off her wings and shoulders (behind her and out to her
			// sides, from shoulder height down to her waist), the rest off her skirt below the knee all round; each
			// drifts down at its own slow pace, swaying a little, and settles on the ground (a grain still falling when
			// its life ends just fades in the air)
			P = mix(2.8, 3.8, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float tl = age * P;
			float u = hf(cy, s3 + 0.2);
			float v = hf(cy, s3 + 0.3);
			float w = hf(cy, s3 + 0.4);
			vec3 p0;
			if (hf(cy, s3 + 0.1) < 0.66) {
				// (her wings: out to either side behind her, lower toward their tips)
				float sd = v < 0.5 ? -1.0 : 1.0;
				p0 = vec3(sd * (0.18 + 0.72 * u), 1.05 + 0.6 * w * (1.0 - 0.45 * u), 0.18 + 0.2 * fract(v * 2.0));
			} else {
				float an = u * 6.2832;
				float r = 0.4 + 0.14 * v;
				p0 = vec3(cos(an) * r, 0.12 + 0.38 * w, sin(an) * r);
			}
			float fall = 0.38 + 0.22 * hf(cy, s3 + 0.5);                // m/s (a first guess: a slow, floaty fall)
			float tland = max(p0.y - 0.025, 0.0) / fall;
			if (aura_ground(tl) < 0.5) {
				tland = 1e3;   // (shaken off in the air: it drifts on down and fades, never lying on nothing)
			}
			float ts = min(tl, tland);                                 // (it stops swaying once it lies on the ground)
			pc = p0 + vec3(sin(ts * 1.7 + rnd * 9.0) * 0.06, -fall * ts, cos(ts * 1.3 + rnd * 7.0) * 0.06);
			float glint = step(0.66, hf(cy, s3 + 0.8));                // 1: a four-pointed glint
			sz = glint > 0.5 ? 0.13 + 0.04 * hf(cy, s3 + 0.7) : 0.07 + 0.03 * hf(cy, s3 + 0.7);
			// (born while she runs, a grain is a little sprinkle of four, so the wake she leaves reads as a trail of
			// dust rather than a few lone sparks: the sprite grows to hold them, each grain keeps its size)
			float run = smoothstep(1.5, 3.0, aura_speed(tl));
			sz *= 1.0 + 1.6 * run;
			ex = (glint > 0.5 ? -1.0 : 1.0) * (1.0 + run);              // (its sign: a glint; its size: how much it ran)
			fade = smoothstep(0.0, 0.1, age) * (1.0 - smoothstep(0.7, 1.0, age)) * (0.72 + 0.28 * sin(tm * 2.5 + rnd * 40.0));
		}
"""

const FRAGMENT := """
		if (part == 0) {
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
		} else if (part == 1) {
			// a spark: a little four-pointed glint, gold, or now and then one of her pastels
			float ang = md.z;
			vec2 q = vec2(p.x * cos(ang) - p.y * sin(ang), p.x * sin(ang) + p.y * cos(ang));
			a = exp(-r2 * 9.0) * 0.35 + exp(-r2 * 40.0) + (exp(-abs(q.x) * 14.0 - abs(q.y) * 2.6) + exp(-abs(q.y) * 14.0 - abs(q.x) * 2.6)) * 0.6;
			col = (rnd < 0.6 ? lin(vec3(1.0, 0.85, 0.45)) : peg_pastel(fract(rnd * 7.0))) * 1.6;
			glow = 0.9;
		} else {
			// a grain of pixie dust: a bright point in one of her pastels, white at its heart, in a faint haze of its
			// colour; or a little four-pointed glint. Born while she ran, three smaller grains round it in other pastels,
			// each with its own slow, shallow twinkle (under 0.4 Hz)
			float run = abs(md.z) - 1.0;
			vec2 g = p * (1.0 + 1.6 * run);
			float gr = dot(g, g);
			if (md.z < 0.0) {
				a = exp(-gr * 14.0) * 0.35 + exp(-gr * 60.0) + (exp(-abs(g.x) * 22.0 - abs(g.y) * 3.0) + exp(-abs(g.y) * 22.0 - abs(g.x) * 3.0)) * 0.7;
			} else {
				a = exp(-gr * 7.0) * 0.4 + exp(-gr * 30.0);
			}
			a = min(a, 1.0);
			col = mix(peg_pastel(rnd) * 1.9, vec3(1.5, 1.45, 1.4), exp(-gr * 40.0)) * a;
			for (int i = 0; i < 3; i++) {
				float fi = float(i);
				vec2 o = vec2(hf(fi, rnd) - 0.5, hf(fi + 5.0, rnd) - 0.5) * 1.3;
				vec2 h = (p - o) * (1.0 + 1.6 * run) * 1.15;
				float hr = dot(h, h);
				float ga = (exp(-hr * 7.0) * 0.35 + exp(-hr * 30.0)) * run * (0.75 + 0.25 * sin(tm * 2.2 + fi * 2.1 + rnd * 30.0));
				col += mix(peg_pastel(fract(rnd + 0.25 * (fi + 1.0))) * 1.9, vec3(1.5, 1.45, 1.4), exp(-hr * 40.0)) * ga;
				a += ga;
			}
			a = min(a, 1.0);
			col /= max(a, 0.001);
			glow = 0.45;   // (much of it covers, so her pastels still show against a bright day)
		}
"""
