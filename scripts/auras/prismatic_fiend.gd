# The full-set aura of the PrismaticFiend (set_auras.gd; Ted, Dec 16). Moved out of set_auras.gd's LOOK 3 on Dec 17 so it
# has a file of its own like the rest. Reworked on Dec 17 (Ted: "I don't like the rising flames for this effect, they
# block too much of the amazing skin. But I like the little floating sparkle things. Can we keep that effect, and maybe,
# when he moves, he leaves an oily-rainbow residue briefly?"):
#   - 0 glints of every colour going round him on three tilted rings, each ring a rainbow, turning slowly; moving,
#     they are shed along his path and fade there (v0.15.1, Ted: "I wanted his little colored floaty things to trail
#     behind him when he moves");
#   - 1 an oily-rainbow residue: slicks laid on the ground under him only while he moves, each a dark wet film swirled
#     through with the bands of colour oil shows on a puddle, left where it was laid and fading over about two
#     seconds. Each lies flat on the ground: drawn as the ellipse a patch on the ground makes from where the camera is,
#     and pulled toward the camera so the ground never cuts it (elemental_water.gd's puddle). Standing still he lays
#     none, and none while he is in the air (v0.15.1, Ted: "they stay floating in the air when the demon is in the air";
#     set_auras.gd `ground`, `patch`). (The rainbow tongues rising off him are gone.)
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

const LABEL := "Prism orbits"
const PARTS := [36, 14]   # glints, oil slicks (50)

const HELPERS := """
// the colours a thin film of oil shows on water as it gets thicker (th, cycles over and over): magenta, gold, green,
// blue... (a cosine palette, linear)
vec3 pf_film(float th) {
	vec3 c = 0.5 + 0.5 * cos(6.2832 * (th + vec3(0.0, 0.33, 0.67)));
	return c * c;
}
"""

const VERTEX := """
		if (part == 0) {
			// glints of every colour going round him on three tilted rings, each ring a rainbow, turning slowly
			int ring = int(s3 * 3.0);
			float w = ring == 0 ? 0.45 : (ring == 1 ? -0.36 : 0.28);
			float an = s1 * 6.2832 + tm * w;
			float r = ring == 0 ? 0.55 : (ring == 1 ? 0.6 : 0.5);
			vec3 q = vec3(cos(an) * r, 0.0, sin(an) * r);
			float ti = ring == 0 ? 0.42 : (ring == 1 ? -0.38 : 0.16);
			if (ring == 1) { q = vec3(q.x * cos(ti) - q.y * sin(ti), q.x * sin(ti) + q.y * cos(ti), q.z); }
			else { q = vec3(q.x, q.y * cos(ti) - q.z * sin(ti), q.y * sin(ti) + q.z * cos(ti)); }
			pc = q + vec3(0.0, ring == 0 ? 1.05 : (ring == 1 ? 1.2 : 0.7), 0.0);
			sz = 0.075 + 0.035 * s2;
			ex = fract(s1 + tm * 0.025);   // its hue: the ring's rainbow drifting round it (40 s)
			rnd = s2;
			fade = 0.85 + 0.15 * sin(tm * 3.6 + s2 * 40.0);   // (a slow, shallow twinkle: 0.6 Hz)
			trail = 0.0;   // (no life of their own: standing the rings go round him, moving they are shed)
		} else {
			// a slick of oily residue laid on the ground just behind his feet as he steps along it, left where it was
			// laid, spreading a little as it settles and fading away; only where he stood on the ground (none in the
			// air), drawn flat on the ground from where the camera is (`patch`)
			P = mix(2.2, 2.8, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			pc = vec3((hf(cy, s3 + 0.4) - 0.5) * 0.5, 0.012, 0.12 + (hf(cy, s3 + 0.5) - 0.5) * 0.3);
			patch = (0.36 + 0.14 * hf(cy, s3 + 0.2)) * (0.8 + 0.25 * smoothstep(0.0, 0.5, age));
			ground = 1.0;
			fade = smoothstep(0.0, 0.08, age) * (1.0 - smoothstep(0.4, 1.0, age)) * smoothstep(1.0, 2.0, aura_speed(age * P));
		}
		"""

const FRAGMENT := """
		if (part == 0) {
			// a four-pointed glint of one colour of the rainbow
			a = exp(-r2 * 9.0) * 0.35 + exp(-r2 * 40.0) + (exp(-abs(p.x) * 16.0 - abs(p.y) * 2.6) + exp(-abs(p.y) * 16.0 - abs(p.x) * 2.6)) * 0.6;
			col = prism_ramp(0.62 + exp(-r2 * 40.0) * 0.4, md.z);
			glow = 0.9;
		} else {
			// an oily slick, as oil on a puddle: a dark wet film with a ragged edge, swirled through with bands of
			// rainbow where the film thins and thickens (its swirls drift very slowly); the colours thin out first
			float n = vnoise(vec3(p * 1.7 + rnd * 23.0, rnd * 5.0));
			float e = length(p) + (n - 0.5) * 0.45;
			float body = 1.0 - smoothstep(0.55, 0.92, e);
			vec2 w = p * 1.8 + rnd * 41.0;
			w += vec2(vnoise(vec3(w * 0.9, tm * 0.12 + rnd * 3.0)), vnoise(vec3(w * 0.9 + 5.2, tm * 0.12 + rnd * 3.0))) * 1.8;
			float th = vnoise(vec3(w, rnd * 7.0)) * 2.4 + e * 0.9 + rnd;
			float sheen = smoothstep(0.2, 0.65, vnoise(vec3(w * 1.2 + 9.0, rnd * 2.0))) * (1.0 - smoothstep(0.35, 0.95, age));
			a = body * 0.7;
			col = mix(vec3(0.004, 0.004, 0.01), pf_film(th) * 0.8, 0.2 + 0.6 * sheen);
			glow = 0.3 * sheen;
		}
		"""
