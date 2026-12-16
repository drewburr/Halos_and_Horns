# The full-set aura of the Foxfire Swindler (set_auras.gd; Ted, Dec 16: every complete set gets one). "Foxfire sleight":
# will-o'-wisp fox-fires in his tail flame's ember orange going slowly round him at hand and hip height, bobbing, each a
# glowing bulb with a flickering tongue, shedding sparks as they go; gold coins flipped up out of his hands that tumble
# down beside him and vanish as they land (and now and then a banknote fluttering off), as his Coin Toss flame tosses
# them (effects.gd FLY_FIRE_SHADER LOOK 4: the same gold ramp, rim, mark and glint, the spin slowed under 1 Hz); a fanned
# deck of playing cards circling his hips, turning over slowly to show his waistcoat's suits on one side and a crimson
# and gold back on the other; and gold glints twinkling slowly about him. Looks only: no light, no sound, no gameplay.
# Counts and sizes are first guesses, by eye.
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

const LABEL := "Foxfire sleight"
# fox-fire wisps, tossed coins (and banknotes), circling cards, gold glints, sparks off the wisps
const PARTS := [7, 10, 8, 12, 10]

const HELPERS := """
// his Coin Toss flame's ramp (effects.gd FLY_FIRE_SHADER gold_ramp)
vec3 fx_gold_ramp(float k) {
	vec3 c = mix(vec3(0.16, 0.05, 0.0), vec3(0.95, 0.42, 0.02), smoothstep(0.0, 0.3, k));
	c = mix(c, vec3(1.75, 1.05, 0.12), smoothstep(0.3, 0.65, k));
	return mix(c, vec3(2.6, 2.2, 1.1), smoothstep(0.75, 1.1, k));
}
// fox-fire: his tail flame's deep red (#a8240a), ember (#ff6a14) and hot gold (#ffd070), a cream-white heart
vec3 fx_fox_ramp(float k) {
	vec3 c = mix(vec3(0.2, 0.02, 0.004), vec3(0.75, 0.08, 0.01), smoothstep(0.0, 0.3, k));
	c = mix(c, vec3(1.7, 0.4, 0.04), smoothstep(0.28, 0.6, k));
	c = mix(c, vec3(2.1, 1.3, 0.35), smoothstep(0.62, 0.9, k));
	return mix(c, vec3(2.4, 2.15, 1.5), smoothstep(0.92, 1.15, k));
}
// where fox-fire i (0..6) is at time tm: going slowly round him (odd ones the other way), bobbing, hand to shoulder high
vec3 fx_wisp(float i, float tm) {
	float dir = mod(i, 2.0) < 0.5 ? 1.0 : -1.0;
	float an = i * 0.8976 + tm * (0.2 + 0.06 * hf(i, 0.21)) * dir;
	float r = 0.6 + 0.12 * hf(i, 0.31);
	float y = 0.5 + 0.78 * hf(i, 0.57) + 0.07 * sin(tm * (0.7 + 0.3 * hf(i, 0.73)) + i * 2.0);
	return vec3(cos(an) * r, y, sin(an) * r);
}
// an angle round him that keeps out of the 80 degrees in front of his face (he faces -z: sin = -1)
float fx_round(float h) { return -0.87 + 4.88 * h; }
vec2 fx_rot(vec2 p, float a) { return vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a)); }
float fx_heart(vec2 p) {
	p.x = abs(p.x);
	p.y += 0.55;
	if (p.y + p.x > 1.0) {
		return length(p - vec2(0.25, 0.75)) - 0.35355;
	}
	return sqrt(min(dot(p - vec2(0.0, 1.0), p - vec2(0.0, 1.0)), dot(p - 0.5 * max(p.x + p.y, 0.0), p - 0.5 * max(p.x + p.y, 0.0)))) * sign(p.x - p.y);
}
float fx_box(vec2 p, vec2 hw, float rr) {
	vec2 d = abs(p) - hw + rr;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - rr;
}
// a card's suit pip (0 spades, 1 hearts, 2 diamonds, 3 clubs), about 0.6 across, as a rough distance
float fx_pip(vec2 q, float suit) {
	if (suit < 0.5) {
		float d = fx_heart(vec2(q.x, -q.y + 0.08) * 2.2) / 2.2;
		return min(d, max(abs(q.x) - 0.04 - (-0.1 - q.y) * 0.45, max(q.y + 0.38, -0.1 - q.y)));
	} else if (suit < 1.5) {
		return fx_heart(q * 2.0) / 2.0;
	} else if (suit < 2.5) {
		return (abs(q.x) / 0.24 + abs(q.y) / 0.34 - 1.0) * 0.18;
	}
	float d = min(length(q - vec2(0.0, 0.14)) - 0.12, min(length(q - vec2(-0.13, -0.06)) - 0.12, length(q - vec2(0.13, -0.06)) - 0.12));
	return min(d, max(abs(q.x) - 0.035 - (-0.08 - q.y) * 0.4, max(q.y + 0.34, -0.08 - q.y)));
}
"""

const VERTEX := """
		if (part == 0) {
			// a fox-fire going slowly round him, bobbing
			float i = floor(s1 * 7.0);
			pc = fx_wisp(i, tm);
			sz = 0.21 + 0.03 * hf(i, 0.83);
			asp = vec2(0.85, 1.0);
			rnd = hf(i, 0.91);
			fade = 1.0;
		} else if (part == 1) {
			// a gold coin flipped up out of one of his hands, tumbling down beside him and gone as it lands; now and
			// then a banknote instead, fluttering off and fading
			P = mix(2.1, 2.7, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float side = hf(cy, s3 + 0.2) < 0.5 ? -1.0 : 1.0;
			float tt = age * P;
			if (rnd < 0.22) {
				float up = min(tt, 0.6);
				float y = 0.95 + 1.6 * up - 1.33 * up * up - 0.32 * max(tt - 0.6, 0.0);
				pc = vec3(side * (0.34 + 0.2 * tt) + sin(tt * 2.6 + rnd * 9.0) * 0.08, y, -0.05 + (hf(cy, s3 + 0.4) - 0.5) * 0.4 * tt);
				sz = 0.13;
				ex = tt;
				fade = smoothstep(0.0, 0.08, age) * (1.0 - smoothstep(0.55, 1.0, age));
			} else {
				float y = 0.92 + 2.0 * tt - 2.0 * tt * tt;
				float fl = min(tt / 1.33, 1.0);
				pc = vec3(side * (0.32 + 0.3 * fl), max(y, 0.04), -0.05 + (hf(cy, s3 + 0.4) - 0.5) * 0.45 * fl);
				sz = 0.08 + 0.015 * hf(cy, s3 + 0.6);
				ex = tt * 2.7 + rnd * 6.0;   // its spin (a face to you under once a second)
				fade = smoothstep(0.0, 0.03, age) * (1.0 - smoothstep(1.2, 1.42, tt));
			}
		} else if (part == 2) {
			// a fanned deck of playing cards circling his hips, rising and dipping, each turning over slowly
			float an = s1 * 6.2832 - tm * 0.35;
			float r = 0.54 + 0.04 * sin(tm * 0.8 + s1 * 12.0);
			pc = vec3(cos(an) * r, 0.84 + 0.07 * sin(an * 2.0 + tm * 0.9) + 0.05 * s2, sin(an) * r);
			sz = 0.13;
			asp = vec2(0.72, 1.0);
			ex = tm * (0.7 + 0.3 * s2) + s3 * 6.2832;   // its turn over (under 1 a second)
			rnd = floor(s1 * 8.0);
			fade = 1.0;
		} else if (part == 3) {
			// gold glints twinkling slowly about him (his flame's)
			P = mix(1.8, 2.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = fx_round(hf(cy, s3 + 0.1));
			float r = 0.3 + 0.35 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r, 0.4 + 1.15 * hf(cy, s3 + 0.5) + age * 0.08, sin(an) * r);
			sz = 0.07 + 0.045 * hf(cy, s3 + 0.6);
			fade = sin(3.1416 * age);
			fade *= fade;
		} else {
			// sparks shed by the fox-fires, rising off where it was and cooling
			P = mix(1.4, 2.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float i = floor(hf(cy, s3 + 0.1) * 7.0);
			vec3 w0 = fx_wisp(i, tm - age * P);
			pc = w0 + vec3(sin(age * 6.0 + rnd * 9.0) * 0.05, 0.06 + age * 0.42, cos(age * 5.0 + rnd * 7.0) * 0.05);
			sz = 0.035 + 0.015 * hf(cy, s3 + 0.6);
			fade = smoothstep(0.0, 0.1, age) * (1.0 - smoothstep(0.5, 1.0, age));
		}
"""

const FRAGMENT := """
		if (part == 0) {
			// a fox-fire: a round glowing orb, a cream-white heart, a wisp of flame licking up off it and a soft light
			// round it
			vec2 bq = vec2(p.x * 0.85, p.y + 0.36);
			vec2 f = tongue(vec2(p.x * 1.7, p.y * 1.05 + 0.2), rnd, tm * (0.9 + 0.4 * rnd), 0.15, 0.0);
			float wob = (vnoise(vec3(p * 2.4 + rnd * 9.0, tm * 1.1)) - 0.5) * 0.14;
			float vb = 1.0 - length(bq) / 0.36 + wob;
			float v = max(f.x * 0.85, vb);
			float h = max(f.y * 0.9, 0.5 + vb * 0.75);
			float halo = exp(-dot(bq, bq) * 5.0) * 0.4;
			float core = smoothstep(0.0, 0.3, v);
			a = core + halo * (1.0 - core);
			col = mix(fx_fox_ramp(0.55), fx_fox_ramp(h), core);
			glow = mix(1.0, 0.45 + 0.5 * smoothstep(0.3, 1.0, h), core);
		} else if (part == 1) {
			if (rnd < 0.22) {
				// a banknote fluttering as it tumbles: a border, a darker oval in the middle (his flame's)
				float fl = sin(md.z * 4.2 + rnd * 40.0);
				vec2 q = fx_rot(p, rnd * 28.0 + md.z * (rnd - 0.1) * 2.0);
				q.y /= max(abs(fl), 0.25);
				float inner = (1.0 - smoothstep(0.5, 0.55, abs(q.x))) * (1.0 - smoothstep(0.2, 0.24, abs(q.y)));
				float oval = 1.0 - smoothstep(0.12, 0.16, length(q * vec2(1.0, 1.6)));
				a = (1.0 - smoothstep(0.62, 0.67, abs(q.x))) * (1.0 - smoothstep(0.3, 0.35, abs(q.y)));
				float lt = clamp(0.4 + 0.35 * inner - 0.3 * oval + 0.15 * fl, 0.0, 1.0);
				col = mix(vec3(0.03, 0.1, 0.03), vec3(0.32, 0.62, 0.26), lt);
				glow = 0.04;
			} else {
				// a gold coin spinning end over end: a raised rim and a mark, brightening as its face turns to you
				float sp = md.z;
				float cx = max(abs(cos(sp)), 0.12);
				float r = length(vec2(p.x / cx, p.y)) / 0.78;
				float rim = smoothstep(0.72, 0.8, r) * (1.0 - smoothstep(0.9, 0.98, r));
				float mark = 1.0 - smoothstep(0.3, 0.38, r);
				float face = pow(abs(cos(sp)), 6.0);
				a = 1.0 - smoothstep(0.92, 1.0, r);
				float h = 0.48 + rim * 0.22 + mark * 0.12 + face * 0.22 + p.y * 0.1;
				col = fx_gold_ramp(h);
				glow = 0.3 + 0.55 * smoothstep(0.5, 1.0, h);
			}
		} else if (part == 2) {
			// a playing card turning over about its upright: his suits on cream, or a crimson back with a gold border
			// and a lattice; a dark edge
			float fl = cos(md.z);
			vec2 q = vec2(p.x / max(abs(fl), 0.08), p.y);
			float d = fx_box(q, vec2(0.8, 0.86), 0.16);
			float inside = 1.0 - smoothstep(-0.03, 0.0, d);
			float edge = 1.0 - smoothstep(0.0, 0.05 / max(abs(fl), 0.3), d);
			vec3 face = vec3(0.0);
			if (fl > 0.0) {
				float suit = mod(rnd, 4.0);
				float dp = fx_pip(vec2(q.x * 0.72, q.y), suit);
				vec3 ink = (suit > 0.5 && suit < 2.5) ? lin(vec3(0.753, 0.078, 0.118)) : lin(vec3(0.078, 0.07, 0.078));
				face = mix(lin(vec3(0.957, 0.933, 0.878)) * 0.72, ink, 1.0 - smoothstep(-0.01, 0.02, dp));
			} else {
				float border = smoothstep(-0.16, -0.12, d) * (1.0 - smoothstep(-0.08, -0.05, d));
				float lat = min(abs(fract((q.x * 0.72 + q.y) * 3.0) - 0.5), abs(fract((q.x * 0.72 - q.y) * 3.0) - 0.5));
				vec3 back = mix(lin(vec3(0.478, 0.063, 0.125)), lin(vec3(0.3, 0.03, 0.07)), smoothstep(0.08, 0.02, lat));
				face = mix(back, lin(vec3(0.84, 0.64, 0.24)), border);
			}
			a = edge;
			col = mix(lin(vec3(0.08, 0.05, 0.04)), face, inside);
			glow = 0.05;
		} else if (part == 3) {
			// a glint of gold, four-pointed
			a = exp(-r2 * 9.0) * 0.35 + exp(-r2 * 40.0) + (exp(-abs(p.x) * 18.0 - abs(p.y) * 2.4) + exp(-abs(p.y) * 18.0 - abs(p.x) * 2.4)) * 0.7;
			a = min(a, 1.0);
			col = fx_gold_ramp(0.82 + exp(-r2 * 40.0) * 0.3);
			glow = 0.8;
		} else {
			// a spark off a fox-fire, cooling as it rises
			a = exp(-r2 * 7.0) * 0.45 + exp(-r2 * 30.0);
			col = fx_fox_ramp(1.0 - age * 0.55);
			glow = 0.9;
		}
"""
