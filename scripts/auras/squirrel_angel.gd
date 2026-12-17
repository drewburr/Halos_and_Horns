# The full-set aura of the DJ Sqrltail_ (set_auras.gd; Ted, Dec 16: every complete set gets one). "Acorn groove": his
# acorns hopping round his feet to a slow beat (0.8 Hz; every other one on the off-beat, squashing as they land) and a
# few little Dutch-orange music notes rising off his shoulders either side of his head. While it shows, the equalizer
# bars printed on his tee bounce to the same beat (scripts/tall/squirrel_angel.gd, EqLive: his tee's own bars, drawn
# by his own shader, so they move with his chest). A nod to a DJ friend through theme only. Looks only: no light, no
# sound, no gameplay. Counts and sizes are first guesses, by eye.
# (Ted, Dec 17: "Let's drop the oak leaves completely, as well as the rainbow-equalizer bars that surround his feet.
# Please leave the acorns as they are, I like those. Would it be possible to make the equalizer bars on his shirt become
# animated as part of his aura?" and "tone down the super crazy ones like DJ Sqrl": the leaves and the ring of bars are
# gone, the notes are fewer and a little fainter, the acorns are as they were. When he runs the acorns scamper after
# him, each a moment behind (drawn where he was 0.1-0.3 s back); standing, they hop exactly as before.)
#
# How an aura file works. set_auras.gd builds one shader per aura from its SHADER, with this file's code pasted into
# its LOOK 100 branch (vertex and fragment) and HELPERS before vertex(). One MultiMesh of camera-facing quads per body;
# each quad's part is its place in PARTS (PARTS = how many sprites of each part; Low graphics keeps about 55%).
#   VERTEX: in scope c (INSTANCE_CUSTOM), part (int), s1 its phase 0..1 spread evenly through its part, s2 and s3 its
#     own random numbers, tm (TIME). Set: pc (its middle, rig metres: feet at 0, about 1.84 m tall, facing -z), sz (its
#     size in m), asp (width and height, times sz), age (0..1 through this life), rnd (a random number for this life),
#     ex (anything else, reaches the fragment as md.z), fade (how much shows, 0..1). P, t, cy are declared for the
#     usual life loop: P = seconds a life; t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3).
#     trail (1 left where it was born, 0 shed while moving, -1 by hand) and ago (seconds since born).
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

const LABEL := "Acorn groove"
const PARTS := [10, 6]   # hopping acorns, music notes (16; 48 before Dec 17, with the bars and the leaves)

const HELPERS := """
const float SQ_BEAT = 1.25;   // seconds a beat (0.8 Hz: slow, and nothing flashes on it; his tee's bars keep it too)
// the kick: up over the first sixth of a beat, easing away over the rest (moves things, not the light)
float sq_kick(float tm) {
	float f = fract(tm / SQ_BEAT);
	return smoothstep(0.0, 0.16, f) * exp(-max(f - 0.16, 0.0) * 3.2);
}
vec2 sq_rot(vec2 p, float a) { return vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a)); }
// an ellipse (centre c, radii rr, turned by a), as a rough distance
float sq_ell(vec2 p, vec2 c, vec2 rr, float a) {
	vec2 q = sq_rot(p - c, -a);
	return (length(q / rr) - 1.0) * min(rr.x, rr.y);
}
float sq_box(vec2 p, vec2 c, vec2 hw) {
	vec2 d = abs(p - c) - hw;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}
"""

const VERTEX := """
		if (part == 0) {
			// his acorns going round his feet, hopping on the beat (every other one on the off-beat), squashing as they
			// land and rocking side to side
			float an = s1 * 6.2832 - tm * 0.16;
			float off = mod(floor(s1 * 10.0), 2.0) * 0.5;
			float f = fract(tm / SQ_BEAT + off + 0.08);
			float hop = 4.0 * f * (1.0 - f);
			float land = 1.0 - smoothstep(0.0, 0.1, min(f, 1.0 - f));
			sz = 0.11 + 0.02 * s2;
			asp = vec2(0.82 * (1.0 + 0.14 * land), 1.0 - 0.14 * land);
			pc = vec3(cos(an) * (0.4 + 0.06 * s3), sz * 0.5 * asp.y + 0.012 + hop * (0.07 + 0.04 * s3), sin(an) * (0.4 + 0.06 * s3));
			ex = sin(tm * 3.1416 / SQ_BEAT + off * 3.1416) * 0.22;   // its rock (one way, then the other, each beat)
			rnd = s2;
			fade = 1.0;
			trail = 0.0;    // (no life of their own: standing they hop round his feet, running they are shed along his path)
			ground = 1.0;
		} else {
			// a few little music notes rising off his shoulders, either side of his head, swaying and bobbing on the beat
			P = mix(3.4, 4.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float side = hf(cy, s3 + 0.2) < 0.5 ? -1.0 : 1.0;
			float x = side * (0.3 + 0.3 * age + 0.06 * hf(cy, s3 + 0.4)) + sin(age * 5.0 + rnd * 9.0) * 0.045;
			pc = vec3(x, 1.28 + 0.82 * age + 0.035 * sq_kick(tm), (hf(cy, s3 + 0.6) - 0.3) * 0.45);
			sz = 0.1 + 0.03 * hf(cy, s3 + 0.8);
			ex = sin(age * 4.0 + rnd * 7.0) * 0.28 - side * 0.12;   // its sway (a tilt)
			fade = smoothstep(0.0, 0.18, age) * (1.0 - smoothstep(0.62, 1.0, age)) * 0.85;
		}
"""

const FRAGMENT := """
		if (part == 0) {
			// an acorn: a glossy chestnut nut with a blunt point, a scaly cap and a stalk, a dark edge, a faint gold
			// light about it (it's blessed)
			vec2 q = sq_rot(p, md.z);
			vec2 n = q - vec2(0.0, -0.28);
			float wn = mix(0.5, 0.3, smoothstep(-0.05, -0.6, n.y));
			float dn = (length(vec2(n.x / wn, n.y / 0.6)) - 1.0) * 0.4;
			dn = min(dn, length(q - vec2(0.0, -0.86)) - 0.07);
			float dc = (length(vec2(q.x / 0.56, (q.y - 0.16) / (q.y > 0.16 ? 0.3 : 0.11))) - 1.0) * 0.3;
			float dst = sq_box(sq_rot(q - vec2(0.05, 0.52), -0.25), vec2(0.0), vec2(0.045, 0.12));
			float d = min(min(dn, dc), dst);
			float inside = 1.0 - smoothstep(-0.015, 0.02, d);
			float edge = 1.0 - smoothstep(0.045, 0.08, d);
			float halo = exp(-max(d, 0.0) * 7.0) * 0.22;
			// the nut: lighter at its shoulder, darker to the point, streaks along it, a highlight up one side
			vec3 nut = mix(lin(vec3(0.36, 0.17, 0.06)), lin(vec3(0.66, 0.34, 0.13)), smoothstep(-0.85, 0.0, q.y));
			nut *= 0.9 + 0.1 * sin(q.x * 26.0);
			nut += lin(vec3(1.0, 0.9, 0.75)) * exp(-dot(q - vec2(-0.2, -0.2), q - vec2(-0.2, -0.2)) * 28.0) * 0.55;
			// the cap: woven scales, darker at its rim
			float sc1 = abs(fract((q.x + q.y) * 7.0) - 0.5);
			float sc2 = abs(fract((q.x - q.y) * 7.0) - 0.5);
			vec3 cap = mix(lin(vec3(0.3, 0.19, 0.09)), lin(vec3(0.58, 0.4, 0.2)), smoothstep(0.05, 0.3, min(sc1, sc2)));
			cap *= 0.75 + 0.25 * smoothstep(0.08, 0.3, q.y);
			vec3 body = dst < min(dn, dc) ? lin(vec3(0.26, 0.15, 0.08)) : (dc < dn ? cap : nut);
			a = max(edge, halo);
			col = mix(lin(vec3(1.0, 0.82, 0.4)) * 0.8, mix(lin(vec3(0.12, 0.06, 0.02)), body * 0.9, inside), edge);
			glow = mix(1.0, 0.06, edge);
		} else {
			// a music note: an eighth note, or two joined by a beam; Dutch orange (now and then gold) with a dark edge
			// so it reads against the sky, and a soft glow round it
			vec2 q = sq_rot(p, md.z);
			float d = 0.0;
			if (rnd < 0.55) {
				float dh = sq_ell(q, vec2(-0.18, -0.5), vec2(0.3, 0.21), 0.45);
				float ds = sq_box(q, vec2(0.08, 0.12), vec2(0.045, 0.62));
				float fx = q.x - 0.12;
				float df = max(abs(q.y - (0.66 - 1.15 * fx + 1.3 * fx * fx)) - 0.1 * (1.0 - fx / 0.46), max(-fx, fx - 0.46));
				d = min(min(dh, ds), df);
			} else {
				float dh = min(sq_ell(q, vec2(-0.46, -0.52), vec2(0.25, 0.18), 0.45), sq_ell(q, vec2(0.32, -0.4), vec2(0.25, 0.18), 0.45));
				float ds = min(sq_box(q, vec2(-0.255, 0.04), vec2(0.04, 0.55)), sq_box(q, vec2(0.525, 0.16), vec2(0.04, 0.55)));
				float db = max(abs(q.y - (0.56 + 0.15 * (q.x + 0.255) / 0.78)) - 0.1, abs(q.x - 0.135) - 0.43);
				d = min(min(dh, ds), db);
			}
			float body = 1.0 - smoothstep(-0.02, 0.03, d);
			float rim = 1.0 - smoothstep(0.06, 0.11, d);
			float halo = exp(-max(d, 0.0) * 8.0) * 0.24;
			vec3 tone = hf(rnd * 97.0, 0.3) < 0.3 ? lin(vec3(0.957, 0.773, 0.353)) : lin(vec3(1.0, 0.478, 0.078));
			a = max(rim, halo);
			col = mix(tone * 0.9, mix(lin(vec3(0.2, 0.08, 0.03)), tone * (1.15 + 0.3 * exp(-max(-d, 0.0) * 18.0)), body), rim);
			glow = mix(1.0, 0.4 * body, rim);
		}
"""
