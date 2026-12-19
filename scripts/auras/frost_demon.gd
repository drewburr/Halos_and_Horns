# The full-set aura of the FrostDemon (set_auras.gd; Ted, Dec 16). Moved out of set_auras.gd's LOOK 4 on Dec 17 so it
# has a file of its own like the rest. Reworked on Dec 17 (Ted: "The ice crystals floating around don't look like
# crystals at all. Can you increase the resolution of them a bit?", with a picture of the shapes he meant: long
# six-sided prisms of ice standing on end, tapering to a point below, a bevelled point on top, flat facets in a few
# blues, light cyan on top, a white star of a glint):
#   - 0 snowflakes drifting down round him, swaying and turning (left where they fell from, so running he trails them);
#   - 1 ice crystals forming round him at his middle, each turning slowly about its own long axis (so its facets
#     slide across it, a face at a time catching the light), rocking a little: drawn in the sprite as a real six-sided
#     prism seen from the side, flat cel-shaded facets (light cyan, pale blue, mid blue, deep blue by how each faces
#     the light), a pale line along each edge, a white star glinting on its top that brightens and dims slowly (about
#     5 s). Each has a life of about 4 s (Dec 18; Ted: "too large and kinda boring. Can we have them first appear
#     small, then grow to about 65% (maximum) as big as they do now, and then shrink and disappear?"), then forms
#     again elsewhere; their ages are mixed round the ring. Running, they stay where they formed and shrink there;
#   - 2 cold mist rolling off him along the ground, spreading and thinning (left behind as he runs).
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

const LABEL := "Rime"
const PARTS := [28, 16, 8]   # snowflakes, ice crystals, mist (52)

const HELPERS := """
// An ice crystal (Ted's picture, Dec 17) in its sprite, q in its own height units (y -1..1 up, x across): a long
// six-sided prism standing on end, widest at yc, tapering almost to a point at the bottom and to a bevelled point on
// top (six facets), turned `spin` radians about its long axis. Seen from the side, the faces turned toward the camera
// tile its outline; each is flat-shaded by how it faces the light (from the left; the top facets face up into it).
// px: a pixel, in q units. Returns its colour (linear) and coverage.
vec4 fd_crystal(vec2 q, float spin, float wm, float yc, float px) {
	float yb = -0.94;
	float yt = 0.94;
	float cap = step(yc, q.y);
	float w = cap > 0.5 ? wm * mix(1.0, 0.3, (q.y - yc) / (yt - yc)) : wm * mix(0.16, 1.0, (q.y - yb) / (yc - yb));
	float xn = q.x / max(w, 1e-4);
	float lit = 0.0;
	float edge = 9.0;
	float xl = 0.0;
	float xr = 0.0;
	for (int k = 0; k < 6; k++) {
		float n = spin + (float(k) + 0.5) * 1.0472;
		if (cos(n) > 0.0) {
			float x0 = sin(n - 0.5236);
			float x1 = sin(n + 0.5236);
			xl = min(xl, min(x0, x1));
			xr = max(xr, max(x0, x1));
			if (xn >= min(x0, x1) && xn <= max(x0, x1)) {
				lit = dot(vec2(sin(n), cos(n)), vec2(-0.95, 0.3));
				// (only the edges between two faces both turned this way: not its outline)
				float e0 = cos(n - 0.5236) > 0.5 ? abs(xn - x0) : 9.0;
				float e1 = cos(n + 0.5236) > 0.5 ? abs(xn - x1) : 9.0;
				edge = min(e0, e1) * w;
			}
		}
	}
	// its outline, smoothed over a pixel: the sides, the bottom point, the top
	float in_x = min(xn - xl, xr - xn) * w;
	float a = smoothstep(-0.5 * px, 0.5 * px, in_x) * smoothstep(yb - 0.5 * px, yb + 0.5 * px, q.y) * (1.0 - smoothstep(yt - 0.5 * px, yt + 0.5 * px, q.y));
	// the top's facets face up into the light: a step lighter all round
	float l = lit + cap * 0.6;
	vec3 deep = lin(vec3(0.06, 0.3, 0.74)) * 0.75;
	vec3 mid = lin(vec3(0.13, 0.48, 0.88)) * 0.8;
	vec3 pale = lin(vec3(0.3, 0.72, 0.95)) * 0.85;
	vec3 cyan = lin(vec3(0.58, 0.9, 1.0)) * 0.9;
	vec3 c = mix(deep, mid, smoothstep(-0.5, -0.1, l));
	c = mix(c, pale, smoothstep(0.45, 0.75, l));
	c = mix(c, cyan, smoothstep(0.85, 1.1, l));
	// a pale line along each edge between two faces, and where the top meets the sides
	float ln = max(1.0 - smoothstep(0.4 * px, 1.4 * px, edge), (1.0 - smoothstep(0.4 * px, 1.4 * px, abs(q.y - yc))) * 0.7);
	c = mix(c, cyan * 1.15, ln * 0.55);
	return vec4(c, a);
}
"""

const VERTEX := """
		if (part == 0) {
			// snowflakes drifting down round him, swaying and turning
			P = mix(4.5, 6.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0 + age * 0.6;
			float r = 0.26 + 0.34 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r + sin(age * 7.0 + rnd * 9.0) * 0.07, 2.05 - age * 2.0, sin(an) * r);
			sz = 0.06 + 0.035 * hf(cy, s3 + 0.6);
			ex = tm * (0.4 + 0.5 * rnd) + rnd * 6.0;
			fade = smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.82, 1.0, age));
		} else if (part == 1) {
			// ice crystals forming in the air round him at his middle: each grows from a speck, hangs a moment, then
			// shrinks away and forms again somewhere else, turning about its own long axis all the while
			P = mix(3.4, 4.6, s2); t = tm / P + fract(s1 * 5.0); cy = floor(t); age = fract(t);
			rnd = hf(cy, s3 + 0.17);   // (its shape and lean too: another crystal every life)
			float an = s1 * 6.2832 + tm * 0.26 + (rnd - 0.5) * 1.1;
			float r = 0.5 + 0.2 * hf(cy, s3 + 0.41);
			pc = vec3(cos(an) * r, 0.5 + 1.05 * hf(cy, s3 + 0.73) + 0.1 * age, sin(an) * r);
			// (one formed on the run grows quicker: at the standing pace it was full size only 10 m behind him)
			float quick = smoothstep(0.5, 1.5, aura_speed(age * P));
			float grown = smoothstep(0.0, mix(0.42, 0.13, quick), age) * (1.0 - smoothstep(mix(0.6, 0.3, quick), 1.0, age));
			sz = (0.25 + 0.1 * s2) * 0.65 * grown;   // (at most 65% of the first ones: Ted, Dec 17)
			asp = vec2(0.6, 1.0);   // (narrow, so the pixels go on the crystal: the fragment's 0.6 matches)
			ex = tm * (0.3 + 0.25 * s3) + s2 * 6.0;   // its turn about its long axis (a whole turn in 13-20 s)
			fade = smoothstep(0.0, 0.05, age) * (1.0 - smoothstep(0.95, 1.0, age));   // (a speck never pops)
		} else {
			// cold mist rolling off him along the ground, spreading and thinning
			P = mix(3.2, 4.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + rnd;
			float r = 0.22 + 0.4 * age;
			pc = vec3(cos(an) * r, 0.1 + 0.05 * rnd, sin(an) * r);
			sz = 0.32 + 0.3 * age;
			asp = vec2(1.0, 0.6);
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.5, 1.0, age));
		}
		"""

const FRAGMENT := """
		if (part == 0) {
			// a snowflake: six fine arms with a little bar across each, turning
			float ang = md.z;
			a = exp(-r2 * 30.0) * 0.6;
			for (int i = 0; i < 3; i++) {
				vec2 d = vec2(cos(ang + float(i) * 1.0472), sin(ang + float(i) * 1.0472));
				float al = dot(p, d);
				float ac = dot(p, vec2(-d.y, d.x));
				a += exp(-abs(ac) * 24.0 - abs(al) * 2.2) * 0.8;
				a += exp(-abs(abs(al) - 0.42) * 22.0 - abs(ac) * 8.0) * 0.35;   // (the bars)
			}
			a = min(a, 1.0) * (1.0 - smoothstep(0.7, 0.98, length(p)));
			col = frost_ramp(0.85);
			glow = 0.6;
		} else if (part == 1) {
			// an ice crystal (fd_crystal), leaning its own way and rocking a little; some fat, some slim; a white
			// four-pointed star glinting on its top's light side, brightening and dimming over about 5 s
			float ang = (rnd - 0.5) * 0.28 + 0.08 * sin(tm * 0.45 + rnd * 20.0);
			vec2 qq = vec2(p.x * 0.6, p.y);   // (its sprite is 0.6 as wide as it is tall)
			vec2 q = vec2(qq.x * cos(ang) + qq.y * sin(ang), -qq.x * sin(ang) + qq.y * cos(ang));
			float wm = mix(0.17, 0.27, fract(rnd * 7.31));
			float yc = mix(0.42, 0.58, fract(rnd * 3.17));
			float px = max(fwidth(p.y), 1e-4);
			vec4 cr = fd_crystal(q, md.z, wm, yc, px);
			vec2 g = q - vec2(-0.42 * wm, yc + 0.12);
			float tw = 0.5 + 0.5 * sin(tm * 1.25 + rnd * 30.0);
			float star = (exp(-abs(g.x) * 70.0 - abs(g.y) * (16.0 - 7.0 * tw)) + exp(-abs(g.y) * 70.0 - abs(g.x) * (16.0 - 7.0 * tw))) * (0.35 + 0.65 * tw) + exp(-dot(g, g) * 900.0) * (0.5 + 0.5 * tw);
			star = min(star, 1.0);
			a = max(cr.a, star);
			col = mix(cr.rgb, vec3(1.6, 1.75, 1.85), star);
			glow = 0.06 + 0.84 * star;   // (solid ice: it covers what is behind it)
		} else {
			// cold mist: a soft pale billow
			float b = vnoise(vec3(p * 1.6 + rnd * 20.0, tm * 0.35 + rnd * 3.0)) * 0.65 + vnoise(vec3(p * 3.8 + 7.0, tm * 0.5)) * 0.35;
			float e = length(p) * 1.35 + (b - 0.5) * 0.8;
			a = (1.0 - smoothstep(0.2, 0.95, e)) * 0.35;
			col = lin(vec3(0.7, 0.82, 0.96)) * (0.5 + 0.2 * b);   // (unshaded: kept dim, or it glows white at night)
			glow = 0.15;
		}
		"""
