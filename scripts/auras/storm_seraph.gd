# The full-set aura of the Storm Seraph (set_auras.gd; Ted, Dec 16: every complete set gets one). Looks only: no light,
# no sound, no gameplay. Built from her own look (storm_seraph.gd: a gown of storm cloud from silver-white to slate,
# lightning veins in it, electric-blue glow #56b9ff with white-hot #e4f6ff; her halo a ring of lightning; her blessing
# storm_bolt, a crackling ball spitting blue-white sparks):
#   - 0 storm-cloud wisps rolling slowly round her hem, silver crowns and slate undersides; now and then one lights up
#     from inside, a soft blue glow swelling and fading over about a second (never a flash);
#   - 1 slow, soft arcs of lightning leaping between the wisps: each fades in over about a second, its kinks drifting
#     slowly (no flicker, no strobe), and fades away;
#   - 2 drizzle: little blue-white rain streaks drifting down round her from hand height;
#   - 3 static: a few tiny blue sparks wandering up off the cloud, a slow shallow twinkle (0.6 Hz).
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

const LABEL := "Gathering storm"
const PARTS := [18, 6, 18, 8]   # cloud wisps, arcs, drizzle, static (50)

const HELPERS := """
// a soft arc of lightning across a sprite (q -1..1, y up), bowed up in the middle, six kinked strokes whose corners
// drift slowly with tt (never jumping): how far q is from its line
float ss_arc(vec2 q, float rnd, float tt) {
	float xx = clamp(q.x, -0.85, 0.85);
	float u = (xx + 0.85) / 1.7 * 6.0;
	float i = min(floor(u), 5.0);
	float f = u - i;
	float n0 = (vnoise(vec3(i * 1.37, rnd * 41.0, tt)) - 0.5) * (i < 0.5 ? 0.0 : 0.85);
	float n1 = (vnoise(vec3((i + 1.0) * 1.37, rnd * 41.0, tt)) - 0.5) * (i > 4.5 ? 0.0 : 0.85);
	float bow = 0.55 * (1.0 - (xx / 0.85) * (xx / 0.85)) - 0.25;
	float sl = (n1 - n0) * 6.0 / 1.7 - 1.1 * xx / (0.85 * 0.85);
	float d = abs(q.y - (mix(n0, n1, f) + bow)) / sqrt(1.0 + sl * sl);
	return d + max(abs(q.x) - 0.85, 0.0);
}
"""

const VERTEX := """
		if (part == 0) {
			// storm-cloud wisps rolling slowly round her hem, swelling as they go and thinning away
			P = mix(5.5, 7.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + tm * 0.1 + rnd * 0.8 + age * 0.55;
			float r = 0.66 + 0.18 * hf(cy, s3 + 0.3) + 0.08 * age;
			pc = vec3(cos(an) * r, 0.1 + 0.12 * hf(cy, s3 + 0.5) + 0.06 * age, sin(an) * r);
			sz = 0.48 + 0.14 * hf(cy, s3 + 0.7) + 0.1 * age;
			asp = vec2(1.0, 0.6);
			ex = hf(cy, s3 + 0.9);   // (above 0.5: it lights up inside once this life, at a time set by it)
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.62, 1.0, age));
		} else if (part == 1) {
			// slow, soft arcs of lightning leaping between the wisps round her hem
			P = mix(3.4, 4.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + rnd * 1.2 + tm * 0.1;
			float r = 0.68 + 0.1 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r, 0.24 + 0.22 * hf(cy, s3 + 0.5), sin(an) * r);
			sz = 0.36 + 0.12 * hf(cy, s3 + 0.7);
			asp = vec2(1.0, 0.75);
			ex = (hf(cy, s3 + 0.9) - 0.5) * 1.3;   // its tilt
			fade = smoothstep(0.05, 0.35, age) * (1.0 - smoothstep(0.55, 0.92, age));
		} else if (part == 2) {
			// drizzle drifting down round her from hand height, a little wind in it
			P = mix(1.7, 2.3, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.5;
			float r = 0.6 + 0.3 * hf(cy, s3 + 0.3);
			float y0 = 1.0 + 0.35 * hf(cy, s3 + 0.5);
			pc = vec3(cos(an) * r + 0.08 * age, y0 - age * (y0 - 0.05), sin(an) * r);
			sz = 0.07 + 0.02 * hf(cy, s3 + 0.7);
			asp = vec2(0.24, 1.0);
			fade = smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.82, 1.0, age)) * 0.85;
		} else {
			// static: tiny blue sparks wandering up off the cloud
			P = mix(2.6, 3.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 3.0 + age * 0.8;
			float r = 0.62 + 0.18 * hf(cy, s3 + 0.4);
			pc = vec3(cos(an) * r + sin(age * 4.0 + rnd * 9.0) * 0.05, 0.4 + age * 0.75 + 0.12 * hf(cy, s3 + 0.6), sin(an) * r);
			sz = 0.05 + 0.02 * hf(cy, s3 + 0.8);
			ex = rnd * 6.2832;
			fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.55, 1.0, age)) * (0.8 + 0.2 * sin(tm * 3.8 + rnd * 30.0));
		}
"""

const FRAGMENT := """
		if (part == 0) {
			// a storm cloud: a soft billow, lit from above (silver crowns, slate undersides), a blue glow deep inside
			// swelling and fading over about a second in about half of them
			// (three heaped lobes, a flatter underside, churning slowly)
			float b = vnoise(vec3(p * 1.5 + rnd * 20.0, tm * 0.25 + rnd * 3.0)) * 0.6 + vnoise(vec3(p * 3.4 + 11.0 + rnd * 5.0, tm * 0.4)) * 0.4;
			float sh = (rnd - 0.5) * 0.3;
			vec2 q = vec2(p.x, p.y < -0.1 ? (p.y + 0.1) * 1.6 - 0.1 : p.y);
			float lob = min(min(length(q - vec2(-0.38 + sh, -0.12)) / 0.5, length(q - vec2(0.36 + sh, -0.1)) / 0.52), length(q - vec2(-0.02 - sh, 0.12)) / 0.62);
			float e = lob * 0.82 + (b - 0.5) * 0.7;
			a = (1.0 - smoothstep(0.45, 0.95, e)) * 0.8;
			float top = clamp(0.4 + p.y * 0.6 + (b - 0.5) * 0.8, 0.0, 1.0);
			col = mix(lin(vec3(0.2, 0.23, 0.31)), lin(vec3(0.72, 0.76, 0.84)), top * top) * 0.8;
			float when = 0.32 + (md.z - 0.5) * 0.6;
			float gl = md.z > 0.5 ? exp(-pow((age - when) / 0.085, 2.0)) : 0.0;
			float inner = (1.0 - smoothstep(0.0, 0.75, e)) * gl;
			col += lin(vec3(0.34, 0.73, 1.0)) * inner * 1.5;
			glow = 0.1 + 0.6 * inner;
		} else if (part == 1) {
			// an arc of lightning: a white-hot line in a soft electric-blue glow, its kinks drifting slowly
			float ca = cos(md.z);
			float sa = sin(md.z);
			vec2 q = vec2(p.x * ca + p.y * sa, -p.x * sa + p.y * ca);
			float d = ss_arc(q, rnd, tm * 0.45 + rnd * 7.0);
			float core = exp(-d * d * 700.0) * 0.85;
			float halo = exp(-d * 12.0) * 0.32;
			a = core + halo * (1.0 - core);
			col = mix(lin(vec3(0.34, 0.73, 1.0)) * 1.7, lin(vec3(0.78, 0.92, 1.0)) * 1.9, core / max(a, 0.001));
			glow = 0.95;
		} else if (part == 2) {
			// a rain streak, its drop at the bottom
			float y = p.y * 0.5 + 0.5;
			a = exp(-p.x * p.x * 5.0) * (1.0 - smoothstep(0.75, 1.0, abs(p.y))) * (0.3 + 0.7 * (1.0 - y)) * 0.6;
			col = lin(vec3(0.62, 0.8, 1.0)) * 1.1;
			glow = 0.7;
		} else {
			// a spark: a white-hot point, three short blue kinks off it
			a = exp(-r2 * 30.0) + exp(-r2 * 8.0) * 0.3;
			for (int i = 0; i < 3; i++) {
				float an = md.z + float(i) * 2.094;
				vec2 dd = vec2(cos(an), sin(an));
				float al = dot(p, dd);
				float ac = dot(p, vec2(-dd.y, dd.x)) - 0.12 * sin(al * 9.0);
				a += exp(-abs(ac) * 20.0 - abs(al) * 3.6) * 0.5 * step(0.0, al);
			}
			a = min(a, 1.0);
			col = mix(lin(vec3(0.34, 0.73, 1.0)) * 1.8, lin(vec3(0.89, 0.96, 1.0)) * 2.2, exp(-r2 * 20.0));
			glow = 0.9;
		}
"""
