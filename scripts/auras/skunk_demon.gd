# The full-set aura of the Skunk Diva (set_auras.gd; Ted, Dec 16: every complete set gets one). "Eau de Diva": her Swamp
# Gas flame (effects.gd FLY_FIRE_SHADER LOOK 6: murky green clouds rolling over themselves with a sickly glow deep in
# them, glowing flecks pulsing slowly) rolling off her feet and her raised tail, cartoon stink lines wiggling up beside
# and behind her (the comic part), and the diva's glamour through it: sequin sparkles in her halter's lilac, her gem's
# pink and her tutu's green twinkling slowly round her hips and shoulders, and little plum hearts floating up out of the
# stink. Everything keeps to her sides and back (the clouds low), clear of her face and her outfit. Looks only: no
# light, no sound, no gameplay. Counts and sizes are first guesses, by eye.
# Ted, Dec 17: "The helical stink lines coming off don't really match in quality with the rest of the game in general.
# Can those be improved a bit?" The stink lines are redrawn: each sprite is now a little trio of cartoon stink wisps,
# each a smooth S-curve (a chain of short segments, so no stair-steps) waving gently and leaning over a little at its
# top, rounded in at its foot, even along its length and drawn to a fine tip, anti-aliased to a pixel (fwidth), a soft
# tube of swamp green blushing to her halter's lilac toward its tip in a faint glow; it grows up out of the gas, then
# its foot lifts away and it fades from the bottom up. Six trios now (eight single lines before), bigger.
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

const LABEL := "Eau de Diva"
# swamp-gas clouds, stink wisps (trios), sequin sparkles, hearts, glowing flecks (46)
const PARTS := [9, 6, 16, 7, 8]

const HELPERS := """
// her flame's ramp (effects.gd FLY_FIRE_SHADER swamp_ramp): murk, swamp green, a sickly glowing yellow-green
vec3 sk_swamp_ramp(float k) {
	vec3 c = mix(vec3(0.03, 0.05, 0.015), vec3(0.12, 0.3, 0.04), smoothstep(0.0, 0.4, k));
	c = mix(c, vec3(0.45, 1.0, 0.1), smoothstep(0.4, 0.75, k));
	return mix(c, vec3(1.3, 1.9, 0.45), smoothstep(0.8, 1.15, k));
}
// an angle round her that keeps out of the 100 degrees in front of her (she faces -z: sin = -1)
float sk_round(float h) { return -0.7 + 4.54 * h; }
// beside or behind her: one side or the other, from her flank round to just off her back
float sk_flank(float h, float side) { float an = 0.05 + 1.25 * h; return side > 0.0 ? an : 3.1416 - an; }
vec2 sk_rot(vec2 p, float a) { return vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a)); }
// a cartoon stink wisp (q: x across, y up, its foot at (x0, -0.88)): a smooth curve of 16 short segments, 1.7 long,
// its heading waving along it in an S (ph moves the wave up it) and leaning over (curl, radians, + to the right) at
// its top. x how far q is from it, y how far along it the nearest point is (0 its foot .. 1 its tip)
vec2 sk_wisp(vec2 q, float x0, float ph, float curl) {
	vec2 pt = vec2(x0, -0.88);
	float best = 9.0;
	float bt = 0.0;
	for (int i = 0; i < 16; i++) {
		float u = (float(i) + 0.5) / 16.0;
		float th = 0.75 * sin(u * 9.4 + ph) * (0.6 + 0.4 * u) + curl * smoothstep(0.6, 1.0, u);
		vec2 nx = pt + vec2(sin(th), cos(th)) * (1.7 / 16.0);
		vec2 pa = q - pt;
		vec2 ba = nx - pt;
		float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
		float d = length(pa - ba * h);
		if (d < best) {
			best = d;
			bt = (float(i) + h) / 16.0;
		}
		pt = nx;
	}
	return vec2(best, bt);
}
// a heart, point down, about 1.2 across, centred (effects.gd sd_heart)
float sk_heart(vec2 p) {
	p.x = abs(p.x);
	p.y += 0.55;
	if (p.y + p.x > 1.0) {
		return length(p - vec2(0.25, 0.75)) - 0.35355;
	}
	return sqrt(min(dot(p - vec2(0.0, 1.0), p - vec2(0.0, 1.0)), dot(p - 0.5 * max(p.x + p.y, 0.0), p - 0.5 * max(p.x + p.y, 0.0)))) * sign(p.x - p.y);
}
"""

const VERTEX := """
		if (part == 0) {
			// swamp gas rolling off her: most of it low round her feet and out behind, some off her raised tail
			P = mix(3.6, 5.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			if (hf(cy, s3 + 0.7) < 0.62) {
				float an = sk_round(hf(cy, s3 + 0.1));
				float r = 0.3 + 0.32 * age + 0.1 * hf(cy, s3 + 0.3);
				pc = vec3(cos(an) * r, 0.14 + 0.22 * age, sin(an) * r);
				sz = 0.3 + 0.32 * age;
			} else {
				float x = (hf(cy, s3 + 0.2) - 0.5) * 0.4;
				pc = vec3(x * (1.0 + age), 0.95 + 0.25 * hf(cy, s3 + 0.4) + 0.55 * age, 0.42 + 0.2 * age);
				sz = 0.22 + 0.26 * age;
			}
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.5, 1.0, age)) * 0.85;
		} else if (part == 1) {
			// a trio of cartoon stink wisps rising beside and behind her (each grows and thins away in the fragment;
			// this only fades the sprite in and out at the very ends of its life)
			P = mix(2.8, 3.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = sk_flank(hf(cy, s3 + 0.1), hf(cy, s3 + 0.2) < 0.5 ? -1.0 : 1.0);
			float r = 0.44 + 0.14 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r, 0.72 + 0.55 * hf(cy, s3 + 0.5) + age * 0.35, sin(an) * r);
			sz = 0.42 + 0.08 * hf(cy, s3 + 0.6);
			asp = vec2(0.8, 1.0);
			ex = (hf(cy, s3 + 0.8) < 0.5 ? -1.0 : 1.0) * (0.5 + 0.5 * hf(cy, s3 + 0.9));   // its curl (radians, which way)
			fade = smoothstep(0.0, 0.1, age) * (1.0 - smoothstep(0.85, 1.0, age));
		} else if (part == 2) {
			// sequin sparkles round her hips and shoulders, each fading in and out slowly where it is
			P = mix(2.0, 3.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = sk_round(hf(cy, s3 + 0.1));
			float r = 0.36 + 0.24 * hf(cy, s3 + 0.3);
			float hips = hf(cy, s3 + 0.4) < 0.6 ? 1.0 : 0.0;
			pc = vec3(cos(an) * r, mix(1.3 + 0.35 * hf(cy, s3 + 0.5), 0.62 + 0.4 * hf(cy, s3 + 0.5), hips) + age * 0.1, sin(an) * r);
			sz = 0.07 + 0.045 * hf(cy, s3 + 0.6);
			ex = hf(cy, s3 + 0.9);   // its colour
			fade = sin(3.1416 * age);
			fade *= fade;
		} else if (part == 3) {
			// little plum hearts floating up out of the stink beside her, wobbling
			P = mix(3.2, 4.2, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = sk_flank(hf(cy, s3 + 0.1), hf(cy, s3 + 0.2) < 0.5 ? -1.0 : 1.0);
			float r = 0.4 + 0.16 * hf(cy, s3 + 0.3) + 0.08 * age;
			pc = vec3(cos(an) * r + sin(age * 6.0 + rnd * 9.0) * 0.05, 0.85 + age * 1.0, sin(an) * r);
			sz = 0.09 + 0.035 * hf(cy, s3 + 0.6);
			ex = sin(age * 5.0 + rnd * 7.0) * 0.3;   // its wobble
			fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.6, 1.0, age));
		} else {
			// glowing flecks of the gas drifting up and wandering (her flame's embers), pulsing slowly
			P = mix(2.8, 4.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = sk_round(hf(cy, s3 + 0.1));
			float r = 0.3 + 0.26 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r + sin(age * 5.0 + rnd * 9.0) * 0.07, 0.15 + age * 1.3, sin(an) * r + cos(age * 4.0 + rnd * 7.0) * 0.07);
			sz = 0.05 + 0.02 * hf(cy, s3 + 0.6);
			fade = smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.6, 1.0, age));
		}
"""

const FRAGMENT := """
		if (part == 0) {
			// a cloud of swamp gas rolling over itself, a sickly glow deep in it (her flame's puff)
			float tt = tm * (1.1 + 0.6 * rnd);
			vec2 q = sk_rot(p, rnd * 6.2832 + tt * 0.35 * (rnd - 0.5));
			float b1 = vnoise(vec3(q * 1.8 + rnd * 20.0, tt * 0.45 + rnd * 3.0)) * 0.62
					+ vnoise(vec3(q * 4.0 + 7.0, tt * 0.7 + rnd * 5.0)) * 0.38;
			float e = length(p) * 1.4 + (b1 - 0.5) * 0.9;
			a = (1.0 - smoothstep(0.2, 0.95, e)) * 0.95;
			float h = (0.46 - age * 0.36) * (1.0 - smoothstep(0.0, 0.95, e)) + (b1 - 0.5) * 0.16 + 0.1
					+ smoothstep(0.62, 0.8, b1) * (1.0 - smoothstep(0.2, 0.6, e)) * (0.42 - 0.3 * age);   // (pockets of sickly glow deep in it)
			col = sk_swamp_ramp(h) * mix(0.42, 1.0, smoothstep(0.5, 0.85, h));   // (unshaded: its murk kept dim, or it glows at night)
			glow = 0.12 + 0.55 * smoothstep(0.5, 1.0, h);
		} else if (part == 1) {
			// a trio of stink wisps side by side (q: x across, y up, the sprite's own metres-ish), the middle one the
			// longest, each its own wave, a little behind the last in time and leaning over a little its own amount. Each
			// grows up out of the gas (its tip drawn up over the first ~40% of its life), then its foot lifts away and
			// it thins from the bottom up until it's gone. A soft tube: rounded in at its foot, even, a fine tip,
			// lighter down its middle, swamp green blushing to lilac toward its tip, a faint glow round it.
			vec2 q = vec2(p.x * 0.8, p.y);
			float aa = max(fwidth(q.y), 0.003);
			float cov = 0.0;
			float hal = 0.0;
			float along = 0.0;
			float tube = 0.0;
			for (int k = 0; k < 3; k++) {
				float fk = float(k) - 1.0;
				float rk = hf(float(k) + 3.0, rnd);
				float sc = k == 1 ? 1.0 : 0.78 + 0.08 * rk;
				float ak = clamp(age * 1.2 - 0.07 * abs(fk) - 0.05 * rk, 0.0, 1.0);
				float grow = smoothstep(0.0, 0.42, ak);
				float tail = smoothstep(0.5, 1.0, ak);
				vec2 qk = (q - vec2(fk * 0.21, -0.88 + 0.14 * rk)) / sc + vec2(0.0, -0.88);
				vec2 w2 = sk_wisp(qk, -md.z * 0.12, rnd * 6.2832 + rk * 2.0 - tm * 1.4, md.z * (0.85 + 0.3 * rk));
				float d = w2.x * sc;
				float bt = w2.y;
				float vis = (1.0 - smoothstep(grow - 0.12, grow, bt)) * smoothstep(tail * 1.05, tail * 1.05 + 0.2, bt);
				float w = 0.05 * sc * smoothstep(0.0, 0.18, bt) * (1.0 - 0.75 * smoothstep(0.6, 1.0, bt)) * vis;   // (rounding in at its foot, even up its length, a fine tip)
				float ck = clamp((w - d) / aa + 0.5, 0.0, 1.0) * min(w * 2.0 / aa, 1.0);
				if (ck > cov) {
					cov = ck;
					along = bt;
					tube = clamp(1.0 - d / max(w, 1e-4), 0.0, 1.0);
				}
				hal = max(hal, exp(-max(d - w, 0.0) * 32.0) * vis * (1.0 - 0.6 * bt) * 0.22);
			}
			vec3 body = mix(lin(vec3(0.5, 0.8, 0.16)), lin(vec3(0.74, 0.45, 0.9)), smoothstep(0.2, 0.95, along));
			body *= 0.45 + 0.6 * tube;
			a = cov + hal * (1.0 - cov);
			col = mix(lin(vec3(0.55, 0.75, 0.4)) * 0.7, body, cov / max(a, 0.001));
			glow = mix(1.0, 0.12 + 0.2 * tube, cov / max(a, 0.001));
		} else if (part == 2) {
			// a sequin sparkle: a four-pointed glint with a fainter diagonal cross; lilac-white, pink or green
			float dg = (exp(-abs(p.x + p.y) * 16.0 - abs(p.x - p.y) * 3.2) + exp(-abs(p.x - p.y) * 16.0 - abs(p.x + p.y) * 3.2)) * 0.28;
			a = exp(-r2 * 9.0) * 0.35 + exp(-r2 * 40.0) + (exp(-abs(p.x) * 16.0 - abs(p.y) * 2.6) + exp(-abs(p.y) * 16.0 - abs(p.x) * 2.6)) * 0.6 + dg;
			a = min(a, 1.0);
			vec3 tone = md.z < 0.45 ? vec3(0.95, 0.886, 1.0) : (md.z < 0.75 ? vec3(1.0, 0.478, 0.9) : vec3(0.784, 1.0, 0.478));
			col = lin(tone) * (1.1 + 0.8 * exp(-r2 * 30.0));
			glow = 0.72;
		} else if (part == 3) {
			// a little heart: her gem's pink at the top to plum below, a dark plum edge, a highlight
			vec2 q = sk_rot(p, md.z);
			float d = sk_heart(q * 1.3 + vec2(0.0, 0.05)) / 1.3;
			float body = 1.0 - smoothstep(-0.02, 0.02, d);
			float rim = 1.0 - smoothstep(0.05, 0.09, d);
			float halo = exp(-max(d, 0.0) * 8.0) * 0.25;
			vec3 fill = mix(lin(vec3(0.54, 0.1, 0.54)), lin(vec3(1.0, 0.48, 0.9)), smoothstep(-0.6, 0.5, q.y));
			fill += lin(vec3(1.0, 0.92, 1.0)) * exp(-dot(q - vec2(-0.3, 0.28), q - vec2(-0.3, 0.28)) * 40.0) * 0.6;
			a = max(rim, halo);
			col = mix(lin(vec3(1.0, 0.48, 0.9)) * 0.6, mix(lin(vec3(0.16, 0.03, 0.17)), fill * 1.1, body), rim);
			glow = mix(1.0, 0.3 * body, rim);
		} else {
			// a fleck of glowing gas, slowly pulsing (under half a beat a second)
			float tw = 0.75 + 0.25 * sin(tm * (2.0 + rnd * 1.2) + rnd * 40.0);
			a = (exp(-r2 * 5.0) * 0.55 + exp(-r2 * 26.0)) * tw;
			col = sk_swamp_ramp(1.05 - age * 0.45);
			glow = 0.88;
		}
"""
