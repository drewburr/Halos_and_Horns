# The full-set aura of the InfernalDragon (set_auras.gd; Ted, Dec 16). Moved out of set_auras.gd's LOOK 1 on Dec 17 so it
# has a file of its own like the rest. Reworked on Dec 17 (Ted: "the particle effects are kinda lame. Can he have
# embers rising from wherever he stands (and trail behind him), much like the embers effect used for map-making? All
# that instead of the rising lips or whatever those are. And the ring of fire is a little sparse, maybe? Could you try
# making the circle just a little more densely fired? And maybe add a little hint of orange to the flames, with the
# tips a little darker-red than they are now?"):
#   - 0 a ring of crimson fire licking up round his feet, forked and sooty at the tips: more tongues, packed closer
#     (was 14), a hint of orange through their bodies and their tips a darker red (id_fire, his own ramp next to
#     dragon_ramp); running, the tongues are left burning along his path, and none comes up while he is in the air
#     (v0.15.1);
#   - 1 embers rising off the ground where he stands, as the map's Embers (map_fx.gd mode 7): thrown up fast and
#     slowing, the heavy ones arcing back down, a gusting draught taking them all and each jittering on its own,
#     white-hot to orange to a dull red as they cool. Left where they rose, so running he trails them. (They replace
#     the shed scales; the map's embers gutter many times a second, these gutter slowly: no flicker here.)
#   - 2 a breath of soot rising off his shoulders and thinning away.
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

const LABEL := "Smouldering embers"
const PARTS := [20, 26, 4]   # fire ring, embers, soot (50)

const HELPERS := """
// his ring's fire (dragon_ramp, Ted, Dec 17: "a little hint of orange to the flames, with the tips a little
// darker-red"): the cool tips a darker, duller red than dragon_ramp's, an orange-red through the body of the flame
vec3 id_fire(float k) {
	vec3 c = mix(vec3(0.008, 0.001, 0.002), vec3(0.15, 0.006, 0.008), smoothstep(0.0, 0.3, k));
	c = mix(c, vec3(0.7, 0.03, 0.02), smoothstep(0.22, 0.52, k));
	c = mix(c, vec3(1.3, 0.2, 0.03), smoothstep(0.48, 0.76, k));
	c = mix(c, vec3(1.9, 0.42, 0.05), smoothstep(0.76, 0.98, k));
	return mix(c, vec3(2.3, 1.45, 0.35), smoothstep(1.02, 1.25, k));
}
"""

const VERTEX := """
		if (part == 0) {
			// tongues of fire licking up round his feet: an even ring of them, close-packed so it reads as one circle
			// of fire, each one's place wavering a little from life to life
			P = mix(1.3, 1.9, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + (rnd - 0.5) * 0.3;
			float r = 0.36 + 0.08 * hf(cy, s3 + 0.3);
			sz = 0.28 + 0.18 * hf(cy, s3 + 0.6);
			asp = vec2(0.6, 1.0);
			pc = vec3(cos(an) * r, sz * 0.46, sin(an) * r);
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.5, 1.0, age));
			ground = 1.0;   // (out of the ground: running, left burning along his path; none in the air)
		} else if (part == 1) {
			// an ember thrown up off the ground where he stands: fast at first and slowing, the heavy ones arcing back
			// down; a gusting draught takes them all, each jitters on its own, and it gutters slowly as it cools
			P = mix(1.8, 2.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = hf(cy, s3 + 0.1) * 6.2832;
			float r = sqrt(hf(cy, s3 + 0.2)) * 0.5;
			float h = 2.1 * (0.4 + 0.6 * hf(cy, s3 + 0.3));
			float heavy = smoothstep(0.62, 1.0, hf(cy, s3 + 0.4));
			float rise = h * (1.0 - (1.0 - age) * (1.0 - age)) - h * 0.85 * heavy * age * age;
			vec2 wind = vec2(sin(tm * 0.37) + 0.6 * sin(tm * 0.83 + 1.7), cos(tm * 0.29) + 0.6 * sin(tm * 0.71)) * 0.3;
			vec2 jit = vec2(sin(tm * 2.3 + rnd * 40.0 + age * 9.0) + 0.5 * sin(tm * 5.1 + s3 * 60.0),
					cos(tm * 1.9 + s3 * 40.0 + age * 7.0) + 0.5 * cos(tm * 4.3 + rnd * 60.0)) * 0.1;
			pc = vec3(cos(an) * r + wind.x * age * age + jit.x * age, 0.04 + max(rise, 0.0), sin(an) * r + wind.y * age * age + jit.y * age);
			float gut = vnoise(vec3(tm * 0.9, rnd * 31.0, s3 * 17.0));   // (its slow gutter: under 1 Hz, no flicker)
			sz = 0.1 * (0.75 + 0.5 * gut) * (1.0 - 0.45 * age) * (0.7 + 0.6 * hf(cy, s3 + 0.5));
			fade = smoothstep(0.0, 0.05, age) * (1.0 - smoothstep(0.55, 1.0, age)) * (0.6 + 0.4 * gut);
			fade *= 1.0 - (1.0 - smoothstep(0.0, 0.06, rise)) * step(0.3, age);   // (a heavy one goes out where it lands)
		} else {
			// a breath of soot rising off his shoulders and thinning away
			P = mix(3.5, 5.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + rnd;
			float r = 0.16 + 0.12 * age;
			pc = vec3(cos(an) * r, 1.25 + 0.1 * rnd + age * 0.7, sin(an) * r);
			sz = 0.14 + 0.22 * age;
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.4, 0.9, age)) * 0.7;
		}
		"""

const FRAGMENT := """
		if (part == 0) {
			vec2 f = tongue(p, rnd, tm * (1.1 + 0.5 * rnd), age, 1.0);
			a = smoothstep(0.0, 0.3, f.x);
			col = id_fire(f.y);
			glow = 0.3 + 0.62 * smoothstep(0.5, 1.1, f.y);   // (as his flame: the crimson covers, deep red by day)
		} else if (part == 1) {
			// an ember (map_fx.gd's: a hard bright heart in a soft halo), white-hot as it leaves the ground, then
			// orange, then a dull dying red
			a = exp(-r2 * 42.0) + 0.28 * exp(-r2 * 7.0);
			vec3 hot = lin(vec3(1.0, 0.92, 0.55));
			vec3 body = lin(vec3(1.0, 0.5, 0.08));
			vec3 dull = lin(vec3(0.8, 0.1, 0.02));
			vec3 tint = mix(mix(hot, body, smoothstep(0.0, 0.3, age)), dull, smoothstep(0.45, 1.0, age));
			col = mix(tint, vec3(1.0), 0.5 * exp(-r2 * 125.0) * (1.0 - smoothstep(0.3, 0.8, age))) * 3.4;
			glow = 0.95;
		} else {
			// soot: a soft dark puff, a dull ember glow in its heart while it's young
			float b = vnoise(vec3(p * 1.8 + rnd * 20.0, tm * 0.4 + rnd * 3.0));
			float e = length(p) * 1.4 + (b - 0.5) * 0.8;
			a = (1.0 - smoothstep(0.25, 0.95, e)) * 0.45;
			col = mix(vec3(0.012, 0.008, 0.008), vec3(0.05, 0.03, 0.03), b) + vec3(0.6, 0.06, 0.02) * (1.0 - smoothstep(0.0, 0.35, age)) * (1.0 - smoothstep(0.0, 0.6, e)) * 0.4;
			glow = 0.08;
		}
		"""
