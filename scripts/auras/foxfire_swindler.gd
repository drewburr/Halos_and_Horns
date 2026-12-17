# The full-set aura of the Foxfire Swindler (set_auras.gd; Ted, Dec 16: every complete set gets one). "Foxfire sleight":
# gold coins flipped up out of his hands that tumble down beside him and vanish as they land (and now and then a
# banknote fluttering off), as his Coin Toss flame tosses them (effects.gd FLY_FIRE_SHADER LOOK 4: the same gold ramp,
# the spin slowed under 1 Hz); a fanned deck of playing cards circling his hips, turning over slowly to show his
# waistcoat's suits on one side and a crimson and gold back on the other; and gold glints twinkling slowly about him.
# Looks only: no light, no sound, no gameplay. Counts and sizes are first guesses, by eye.
# Ted, Dec 17: "What are the little 'burning things'? They can go. Can the cards get any more resolution without
# killing our triangles? Same goes for the coins and bills." So the fox-fire wisps going round him (and the sparks
# they shed) are gone, and the cards, coins and bills are drawn bigger and in far more detail (they're sprites: the
# same two triangles each, only the drawing is finer, every edge anti-aliased to a pixel with fwidth): a card's face
# has a corner index (its rank and a small pip, top left and, upside down, bottom right), a thin inked frame and a
# big pip in the middle (an ace) or a pip in a gold-ruled panel (a court card); its back a lattice, a gold border
# and a gold lozenge. A coin has a raised milled rim, a ring of beads and an embossed fox's head (a star on its back),
# lit from the top left, and its reeded edge shows as it turns. A banknote has an inked double border with a wavy
# guilloche band between, a portrait oval with a fox's head in it, hatched side panels and denomination marks in its
# corners. All invented designs: no real money or deck.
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

const LABEL := "Foxfire sleight"
# tossed coins (and banknotes), circling cards, gold glints (34; were 47 with the fox-fires and their sparks)
const PARTS := [14, 10, 10]

const HELPERS := """
// his Coin Toss flame's ramp (effects.gd FLY_FIRE_SHADER gold_ramp)
vec3 fx_gold_ramp(float k) {
	vec3 c = mix(vec3(0.16, 0.05, 0.0), vec3(0.95, 0.42, 0.02), smoothstep(0.0, 0.3, k));
	c = mix(c, vec3(1.75, 1.05, 0.12), smoothstep(0.3, 0.65, k));
	return mix(c, vec3(2.6, 2.2, 1.1), smoothstep(0.75, 1.1, k));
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
// how far from the line a..b
float fx_seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}
// an equilateral triangle, point up, half a side r (iq's)
float fx_tri(vec2 p, float r) {
	p.x = abs(p.x) - r;
	p.y = p.y + r / 1.7320508;
	if (p.x + 1.7320508 * p.y > 0.0) {
		p = vec2(p.x - 1.7320508 * p.y, -1.7320508 * p.x - p.y) / 2.0;
	}
	p.x -= clamp(p.x, -2.0 * r, 0.0);
	return -length(p) * sign(p.y);
}
// a fox's head, about 1 across: a broad face drawn to a point at the muzzle, two tall ears
float fx_fox(vec2 q) {
	float face = fx_tri(vec2(q.x, -(q.y + 0.08)) * vec2(1.0, 1.3), 0.42) / 1.3;
	vec2 e = vec2(abs(q.x) - 0.27, q.y - 0.3);
	float ear = fx_tri(fx_rot(e, -0.25) * vec2(1.0, 0.75), 0.14);
	return min(face, ear);
}
// a five-pointed star, its points r out (iq's)
float fx_star(vec2 p, float r) {
	vec2 k1 = vec2(0.809016994, -0.587785252);
	vec2 k2 = vec2(-k1.x, k1.y);
	p.x = abs(p.x);
	p -= 2.0 * max(dot(k1, p), 0.0) * k1;
	p -= 2.0 * max(dot(k2, p), 0.0) * k2;
	p.x = abs(p.x);
	p.y -= r;
	vec2 ba = 0.45 * vec2(-k1.y, k1.x) - vec2(0.0, 1.0);
	float h = clamp(dot(p, ba) / dot(ba, ba), 0.0, r);
	return length(p - ba * h) * sign(p.y * ba.x - p.x * ba.y);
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
// a rank's letter, about 1.2 tall (0 A, 1 K, 2 Q, 3 J): how far from its strokes (draw them 0.1 thick)
float fx_rank(vec2 q, float rk) {
	if (rk < 0.5) {
		return min(min(fx_seg(q, vec2(-0.42, -0.6), vec2(0.0, 0.6)), fx_seg(q, vec2(0.0, 0.6), vec2(0.42, -0.6))),
				fx_seg(q, vec2(-0.22, -0.12), vec2(0.22, -0.12)));
	} else if (rk < 1.5) {
		return min(min(fx_seg(q, vec2(-0.36, -0.6), vec2(-0.36, 0.6)), fx_seg(q, vec2(-0.36, -0.06), vec2(0.38, 0.6))),
				fx_seg(q, vec2(-0.12, 0.16), vec2(0.4, -0.6)));
	} else if (rk < 2.5) {
		return min(abs(length(q * vec2(1.0, 0.72)) - 0.4), fx_seg(q, vec2(0.08, -0.26), vec2(0.42, -0.64)));
	}
	float hook = q.y < -0.28 ? abs(length(q - vec2(0.0, -0.28)) - 0.28) : 9.0;
	return min(min(fx_seg(q, vec2(0.28, 0.6), vec2(0.28, -0.28)), fx_seg(q, vec2(-0.02, 0.6), vec2(0.46, 0.6))), hook);
}
// a coin's face, embossed (q: its radius 1): x how far from the raised parts (< 0 on them), y the beads
vec2 fx_coin(vec2 q, float back) {
	float r = length(q);
	float rim = 0.86 - r;
	float d = back > 0.5 ? fx_star(q, 0.56) : fx_fox(q * 1.25 + vec2(0.0, 0.06)) / 1.25;
	float an = atan(q.y, q.x);
	float bead = length(vec2((fract(an / 6.2832 * 18.0) - 0.5) * 6.2832 / 18.0 * 0.72, r - 0.72)) - 0.035;
	return vec2(min(d, rim), bead);   // (rim < 0 out on the rim)
}
"""

const VERTEX := """
		if (part == 0) {
			// a gold coin flipped up out of one of his hands, tumbling down beside him and gone as it lands; now and
			// then a banknote instead, fluttering off and fading
			P = mix(2.1, 2.7, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float side = hf(cy, s3 + 0.2) < 0.5 ? -1.0 : 1.0;
			float tt = age * P;
			if (rnd < 0.25) {
				float up = min(tt, 0.6);
				float y = 0.95 + 1.6 * up - 1.33 * up * up - 0.32 * max(tt - 0.6, 0.0);
				pc = vec3(side * (0.36 + 0.2 * tt) + sin(tt * 2.6 + rnd * 9.0) * 0.08, y, -0.05 + (hf(cy, s3 + 0.4) - 0.5) * 0.4 * tt);
				sz = 0.2;
				ex = tt;
				fade = smoothstep(0.0, 0.08, age) * (1.0 - smoothstep(0.55, 1.0, age));
			} else {
				float y = 0.92 + 2.0 * tt - 2.0 * tt * tt;
				float fl = min(tt / 1.33, 1.0);
				pc = vec3(side * (0.32 + 0.3 * fl), max(y, 0.05), -0.05 + (hf(cy, s3 + 0.4) - 0.5) * 0.45 * fl);
				sz = 0.1 + 0.015 * hf(cy, s3 + 0.6);
				ex = tt * 2.7 + rnd * 6.0;   // its spin (a face to you under once a second)
				fade = smoothstep(0.0, 0.03, age) * (1.0 - smoothstep(1.2, 1.42, tt));
			}
		} else if (part == 1) {
			// a fanned deck of playing cards circling his hips, rising and dipping, each turning over slowly
			trail = 0.0;    // (no life of its own: standing as built, moving shed along the path)
			float an = s1 * 6.2832 - tm * 0.35;
			float r = 0.56 + 0.04 * sin(tm * 0.8 + s1 * 12.0);
			pc = vec3(cos(an) * r, 0.86 + 0.07 * sin(an * 2.0 + tm * 0.9) + 0.05 * s2, sin(an) * r);
			sz = 0.18;
			asp = vec2(0.72, 1.0);
			ex = tm * (0.7 + 0.3 * s2) + s3 * 6.2832;   // its turn over (under 1 a second)
			rnd = floor(s1 * 10.0);                     // (which card: its suit and rank)
			fade = 1.0;
		} else {
			// gold glints twinkling slowly about him (his flame's)
			P = mix(1.8, 2.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = fx_round(hf(cy, s3 + 0.1));
			float r = 0.3 + 0.35 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r, 0.4 + 1.15 * hf(cy, s3 + 0.5) + age * 0.08, sin(an) * r);
			sz = 0.07 + 0.045 * hf(cy, s3 + 0.6);
			fade = sin(3.1416 * age);
			fade *= fade;
		}
"""

const FRAGMENT := """
		if (part == 0) {
			if (rnd < 0.25) {
				// a banknote fluttering as it tumbles (q: the note's own, 1.56 x 0.68; its fold flattens it as it
				// flutters, its far side a little darker): pale green paper, an inked double border with a wavy
				// guilloche band between, hatched side panels, a portrait oval with a fox's head in it, and its marks
				// in the corners (a ringed 7 top left and bottom right, a rosette in the other two)
				float fl = sin(md.z * 4.2 + rnd * 40.0);
				vec2 q = fx_rot(p, rnd * 28.0 + md.z * (rnd - 0.1) * 2.0);
				q.y /= max(abs(fl), 0.25);
				float aa = max(max(fwidth(q.x), fwidth(q.y)), 0.004) * 0.8;
				float note = fx_box(q, vec2(0.78, 0.34), 0.02);
				a = 1.0 - smoothstep(-aa, aa, note);
				float ink = 1.0 - smoothstep(0.012, 0.012 + aa, abs(note + 0.05));
				ink = max(ink, (1.0 - smoothstep(0.007, 0.007 + aa, abs(note + 0.12))) * 0.8);
				float band = step(-0.12, note) * step(note, -0.05);
				float wav = abs(fract((q.x + q.y) * 9.0 + 0.25 * sin(q.x * 40.0)) - 0.5);
				ink = max(ink, band * (1.0 - smoothstep(0.12, 0.12 + aa * 9.0, wav)) * 0.45);
				vec2 oc = q * vec2(1.0, 0.82);
				float oval = length(oc) - 0.21;
				ink = max(ink, 1.0 - smoothstep(0.014, 0.014 + aa, abs(oval)));
				float fox = fx_fox((q - vec2(0.0, -0.01)) * 4.2) / 4.2;
				ink = max(ink, (1.0 - smoothstep(-aa, aa, fox)) * step(oval, 0.0) * 0.9);
				float hatch = abs(fract(q.x * 26.0) - 0.5);
				float panel = step(0.27, abs(q.x)) * step(abs(q.x), 0.48) * step(note, -0.14);
				ink = max(ink, panel * (1.0 - smoothstep(0.2, 0.2 + aa * 26.0, hatch)) * 0.3);
				vec2 lq = vec2(q.x - sign(q.x) * 0.6, q.y - sign(q.y) * 0.155);
				float ringm = abs(length(lq) - 0.085) - 0.012;
				float seven = min(fx_seg(lq, vec2(-0.035, 0.045), vec2(0.035, 0.045)), fx_seg(lq, vec2(0.035, 0.045), vec2(-0.012, -0.05))) - 0.011;
				float rose = abs(length(lq) - 0.045 - 0.022 * cos(atan(lq.y, lq.x) * 6.0)) - 0.01;
				float mark = q.x * q.y < 0.0 ? min(ringm, seven) : min(rose, abs(length(lq) - 0.095) - 0.006);
				ink = max(ink, 1.0 - smoothstep(-aa, aa, mark));
				vec3 paper = mix(lin(vec3(0.62, 0.74, 0.56)), lin(vec3(0.8, 0.88, 0.72)), 1.0 - smoothstep(0.0, 0.25, length(oc))) * 0.62;
				col = mix(paper, lin(vec3(0.09, 0.27, 0.15)) * 0.8, ink) * (0.72 + 0.28 * abs(fl)) * (fl > 0.0 ? 1.0 : 0.8);
				glow = 0.03;
			} else {
				// a gold coin spinning end over end (q: its face, radius 1; edge-on a thin sliver): a raised milled rim,
				// a ring of beads and an embossed fox's head (its back a star), their edges lit from the top left and
				// shaded on the far side; its reeded edge showing beside it as it turns; a little brighter as its face
				// turns to you
				float sp = md.z;
				float cs = cos(sp);
				float cx = max(abs(cs), 0.1);
				float th = sin(sp) * 0.1;                     // (its thickness, seen as it turns)
				vec2 q = vec2(p.x / cx, p.y) / 0.82;
				vec2 qb = vec2((p.x + th) / cx, p.y) / 0.82;  // (its other face, just behind)
				float cf = length(q) - 1.0;
				float cb = length(qb) - 1.0;
				float bd = max(abs(p.x + th * 0.5) - abs(th) * 0.5, abs(p.y) - 0.82);
				float onface = 1.0 - smoothstep(-fwidth(cf), fwidth(cf), cf);
				a = max(max(onface, 1.0 - smoothstep(-fwidth(cb), fwidth(cb), cb)), 1.0 - smoothstep(-fwidth(bd), fwidth(bd), bd));
				float aa = max(fwidth(q.y), 0.004);
				float back = cs < 0.0 ? 1.0 : 0.0;
				vec2 f = fx_coin(q, back);
				vec2 L = vec2(-0.6, 0.8);
				float fa = fx_coin(q + L * 0.035, back).x;
				float up = 1.0 - smoothstep(-aa, aa, f.x);
				float slope = clamp((fa - f.x) / 0.035, -1.0, 1.0);   // (> 0: this bit of edge faces the light)
				float bevel = up * (1.0 - smoothstep(0.0, 0.08, -f.x));
				float shadow = (1.0 - up) * (1.0 - smoothstep(0.0, 0.06, f.x)) * max(-slope, 0.0);
				float bead = 1.0 - smoothstep(-aa, aa, f.y);
				// (its own metal shades, not the flame's ramp: the ramp's HDR gold burnt the coins out to flat yellow
				// discs, every bit of relief lost)
				float h = 0.38 + 0.3 * up + 0.24 * bead + 0.5 * slope * bevel - 0.25 * shadow + 0.08 * p.y + 0.16 * pow(abs(cs), 6.0);
				float mill = 0.5 + 0.5 * sin(p.y * 46.0) * (1.0 - smoothstep(0.02, 0.05, fwidth(p.y)));
				vec3 metal = mix(lin(vec3(0.36, 0.2, 0.03)), lin(vec3(0.86, 0.62, 0.16)), smoothstep(0.0, 0.75, h));
				metal = mix(metal, lin(vec3(1.0, 0.92, 0.6)) * 1.4, smoothstep(0.72, 1.1, h));
				vec3 rimm = mix(lin(vec3(0.3, 0.17, 0.03)), lin(vec3(0.7, 0.5, 0.12)), mill);
				col = mix(rimm, metal, onface);
				glow = 0.08 + 0.6 * smoothstep(0.8, 1.1, h) * onface;
			}
		} else if (part == 1) {
			// a playing card turning over about its upright (q: the card's own, 1.24 x 1.8 with rounded corners, a dark
			// edge; a little darker as it turns away). Its face: cream, a thin inked frame, its rank (A, K, Q or J)
			// and a small pip in the top left corner and again upside down in the bottom right, and in the middle
			// an ace's big pip, or a court card's pip in a gold-ruled panel. Its back: crimson, a gold border, a fine
			// lattice and a gold lozenge in the middle.
			float fl = cos(md.z);
			vec2 q = vec2(p.x * 0.72 / max(abs(fl), 0.06), p.y);
			float aa = max(max(fwidth(q.x), fwidth(q.y)), 0.004) * 0.85;
			float d = fx_box(q, vec2(0.62, 0.9), 0.1);
			float inside = 1.0 - smoothstep(-aa, aa, d + 0.03);
			float edge = 1.0 - smoothstep(-aa, aa, d);
			vec3 face = vec3(0.0);
			if (fl > 0.0) {
				float suit = mod(rnd, 4.0);
				float rk = mod(floor(rnd / 4.0) + rnd, 4.0);
				vec3 ink = (suit > 0.5 && suit < 2.5) ? lin(vec3(0.753, 0.078, 0.118)) : lin(vec3(0.078, 0.07, 0.078));
				vec2 cq = q.y < 0.0 ? -q : q;   // (the bottom right corner's index: the top left's, turned round)
				float rank = fx_rank((cq - vec2(-0.47, 0.7)) / 0.14, rk) * 0.14 - 0.016;
				float small = fx_pip((cq - vec2(-0.47, 0.47)) / 0.25, suit) * 0.25;
				float big = rk < 0.5 ? fx_pip(q / 0.85, suit) * 0.85 : fx_pip(q / 0.5, suit) * 0.5;
				float frame = abs(fx_box(q, vec2(0.33, 0.62), 0.03)) - 0.007;
				float panel = rk < 0.5 ? 9.0 : abs(fx_box(q, vec2(0.25, 0.36), 0.05)) - 0.014;
				vec3 paper = lin(vec3(0.957, 0.933, 0.878)) * 0.72;
				face = mix(paper, ink * 0.8 + paper * 0.2, (1.0 - smoothstep(-aa, aa, frame)) * 0.6);
				face = mix(face, lin(vec3(0.84, 0.64, 0.24)) * 0.8, 1.0 - smoothstep(-aa, aa, panel));
				face = mix(face, ink, 1.0 - smoothstep(-aa, aa, min(min(rank, small), big)));
			} else {
				float border = 1.0 - smoothstep(-aa, aa, abs(d + 0.1) - 0.03);
				float lat = min(abs(fract((q.x + q.y) * 4.0) - 0.5), abs(fract((q.x - q.y) * 4.0) - 0.5));
				float line = (1.0 - smoothstep(0.06, 0.06 + aa * 4.0, lat)) * step(d, -0.14);
				vec3 back = mix(lin(vec3(0.478, 0.063, 0.125)), lin(vec3(0.27, 0.025, 0.06)), line);
				float loz = (abs(q.x) / 0.22 + abs(q.y) / 0.34 - 1.0) * 0.16;
				float ring = 1.0 - smoothstep(-aa, aa, abs(loz + 0.02) - 0.018);
				float dot2 = 1.0 - smoothstep(-aa, aa, loz + 0.09);
				face = mix(back, lin(vec3(0.84, 0.64, 0.24)), max(border, max(ring, dot2)));
			}
			face *= 0.78 + 0.22 * abs(fl);
			a = edge;
			col = mix(lin(vec3(0.08, 0.05, 0.04)), face, inside);
			glow = 0.04;
		} else {
			// a glint of gold, four-pointed
			a = exp(-r2 * 9.0) * 0.35 + exp(-r2 * 40.0) + (exp(-abs(p.x) * 18.0 - abs(p.y) * 2.4) + exp(-abs(p.y) * 18.0 - abs(p.x) * 2.4)) * 0.7;
			a = min(a, 1.0);
			col = fx_gold_ramp(0.82 + exp(-r2 * 40.0) * 0.3);
			glow = 0.8;
		}
"""
