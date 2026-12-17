# The full-set aura of Demon Theo (set_auras.gd; Ted, Dec 16: every complete set gets one; "remember to factor flame
# into the demon's auras"). Looks only: no light, no sound, no gameplay. Built from his own look
# (scripts/tall/theo_demon*.gd; Dec 16, reworked: steel armour of square blocks whose seams are lines of redstone-red
# light, red-lit squares, red "Rift horns" with fine glowing cracks, calm red lightning that grows along its path, holds
# and draws back, a green coat with redstone lines) and his own flame, the green flame (effects.gd FLY_FIRE_SHADER's usual fire tinted #5aff5a: flame_ramp):
#   0  green flame licking up round his feet (the usual fire's tongue, in his green, through flame_ramp);
#   1  rifts: straight-edged tears in the air round him that run open along their length, gape a little to show the
#      dark behind them rimmed in redstone-red light, hold, and seal again (his horns' and lightning's way: they grow, they
#      never flash);
#   2  steel blocks of his armour tumbling slowly up round him, their seams glowing red, one face lit with a square;
#   3  little square motes of redstone-red light drifting up and fading.
# Calm on purpose: about as busy as the four built demon auras, no brighter.
# How an aura file works: see set_auras.gd's header and the shader's LOOK 100 branch (VERTEX / FRAGMENT pasted there).
extends RefCounted

const LABEL := "Rift walker"
const PARTS := [12, 8, 14, 12]   # (46: flames, rifts, blocks, motes; first guesses, by eye)

const HELPERS := """
// the green flame's colours: effects.gd flame_ramp with his flame's tint (#5aff5a, as the flames pass it)
vec3 td_flame_ramp(float h, vec3 t) {
	vec3 deep = t * t * 0.85 + vec3(0.015);
	vec3 c = mix(deep * 0.6, deep * 1.15, smoothstep(0.0, 0.3, h));
	c = mix(c, t * 1.45, smoothstep(0.28, 0.62, h));
	return mix(c, mix(t, vec3(1.0, 0.93, 0.72), 0.55) * 2.6, smoothstep(0.7, 1.05, h));
}
// his glow (redstone red, #ff3a22) from its deep edge to a pale-hot core, linear HDR
vec3 td_glow(float k) {
	vec3 c = mix(vec3(0.12, 0.004, 0.002), vec3(1.0, 0.045, 0.016), smoothstep(0.0, 0.5, k));
	return mix(c, vec3(2.0, 0.8, 0.5), smoothstep(0.6, 1.0, k));
}
vec3 td_rot3(vec3 v, vec3 ax, float an) {
	return v * cos(an) + cross(ax, v) * sin(an) + ax * dot(ax, v) * (1.0 - cos(an));
}
"""

const VERTEX := """
		if (part == 0) {
			// tongues of green flame licking up round his feet
			ground = 1.0;   // (out of / on the ground: none in the air)
			P = mix(1.4, 2.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + (rnd - 0.5) * 0.6;
			float r = 0.3 + 0.12 * hf(cy, s3 + 0.3);
			sz = 0.2 + 0.14 * hf(cy, s3 + 0.6);
			asp = vec2(0.6, 1.0);
			pc = vec3(cos(an) * r, sz * 0.46, sin(an) * r);
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.5, 1.0, age));
		} else if (part == 1) {
			// a rift in the air round him: it runs open, gapes, holds and seals (ex: how far open, 0..1)
			P = mix(5.0, 7.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + (rnd - 0.5) * 1.6;
			float r = 0.5 + 0.12 * hf(cy, s3 + 0.3);
			sz = 0.3 + 0.12 * hf(cy, s3 + 0.6);
			asp = vec2(0.5, 1.0);
			pc = vec3(cos(an) * r, 0.28 + 0.8 * hf(cy, s3 + 0.5), sin(an) * r);
			ex = smoothstep(0.04, 0.4, age) * (1.0 - smoothstep(0.68, 0.94, age));
			fade = smoothstep(0.0, 0.06, age) * (1.0 - smoothstep(0.94, 1.0, age));
		} else if (part == 2) {
			// a dark block of his armour tumbling slowly up round him
			P = mix(4.0, 5.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 1.5 + age * (0.5 + 0.3 * rnd);
			float r = 0.34 + 0.14 * hf(cy, s3 + 0.3) + 0.12 * age;
			pc = vec3(cos(an) * r, 0.08 + age * 1.0 + 0.1 * hf(cy, s3 + 0.5), sin(an) * r);
			// (it is solid: it grows in and shrinks away rather than going see-through)
			sz = (0.065 + 0.035 * hf(cy, s3 + 0.7)) * (0.35 + 0.65 * smoothstep(0.0, 0.18, age)) * (1.0 - 0.7 * smoothstep(0.5, 1.0, age));
			ex = tm * (0.5 + 0.45 * rnd) + rnd * 30.0;   // its tumble (under a sixth of a turn a second)
			fade = smoothstep(0.0, 0.08, age) * (1.0 - smoothstep(0.88, 1.0, age));
		} else {
			// a little square of red light drifting up and fading
			P = mix(3.0, 4.2, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0 + 0.3 * sin(age * 5.0 + rnd * 7.0);
			float r = 0.36 + 0.24 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r, 0.15 + age * 1.15 + 0.2 * hf(cy, s3 + 0.5), sin(an) * r);
			sz = 0.026 + 0.012 * hf(cy, s3 + 0.7);
			ex = (rnd - 0.5) * 0.8 + age * (rnd - 0.5);   // its slant
			fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.55, 1.0, age));
		}
"""

const FRAGMENT := """
		if (part == 0) {
			vec2 f = tongue(p, rnd, tm * (1.1 + 0.5 * rnd), age, 0.0);
			a = smoothstep(0.0, 0.3, f.x);
			col = td_flame_ramp(f.y, vec3(0.353, 1.0, 0.353));
			glow = 0.55 + 0.4 * smoothstep(0.3, 1.0, f.y);
		} else if (part == 1) {
			// a rift: a crack of straight segments (never a noise's level line), running open from its middle along its
			// length, then gaping into a lens of darkness rimmed with red light; a faint red haze round it
			float open = md.z;
			float yy = p.y / 0.9;
			float kk = (yy + 1.0) * 3.0;
			float ki = floor(kk);
			float cx = mix(hf(ki, rnd) - 0.5, hf(ki + 1.0, rnd) - 0.5, kk - ki) * 0.32;
			float len = max(smoothstep(0.0, 0.55, open), 0.001);
			float along = 1.0 - smoothstep(len - 0.12, len, abs(yy));
			float wy = pow(max(1.0 - abs(yy) / len, 0.0), 0.7);
			float w = (0.012 + 0.22 * smoothstep(0.3, 1.0, open)) * wy;
			float inside = w - abs(p.x - cx);
			float voidA = smoothstep(-0.008, 0.008, inside) * smoothstep(0.02, 0.05, w) * along;
			float rim = exp(-abs(inside) * 40.0) * along;
			float haze = exp(-max(-inside, 0.0) * 9.0) * 0.28 * along * open;
			float swirl = vnoise(vec3(p * 7.0 + rnd * 9.0, tm * 0.5));
			vec3 vcol = vec3(0.006, 0.003, 0.003) + vec3(0.05, 0.006, 0.004) * swirl;
			float lightA = clamp(rim * 0.95 + haze, 0.0, 1.0);
			vec3 lcol = td_glow(0.55 + 0.45 * rim);
			a = clamp(voidA + lightA, 0.0, 1.0);
			col = (vcol * voidA + lcol * lightA) / max(a, 1e-4);
			glow = clamp(lightA / max(a, 1e-4), 0.0, 1.0);
		} else if (part == 2) {
			// a block: a little steel cube of his armour cast through, turning over (its axis this life's own); its faces lit
			// from above, its edges seams of red light, one face with a lit square in it (as his chest's)
			vec3 ax = normalize(vec3(cos(rnd * 6.2832), 0.8, sin(rnd * 6.2832)));
			vec3 o = vec3(p, -3.0);
			vec3 dr = vec3(0.0, 0.0, 1.0);
			// (into the block's own space: undo its tumble, then a fixed tilt that shows three faces)
			o = td_rot3(td_rot3(o, ax, -md.z), vec3(1.0, 0.0, 0.0), -0.62);
			dr = td_rot3(td_rot3(dr, ax, -md.z), vec3(1.0, 0.0, 0.0), -0.62);
			o = td_rot3(o, vec3(0.0, 1.0, 0.0), -0.78);
			dr = td_rot3(dr, vec3(0.0, 1.0, 0.0), -0.78);
			vec3 db = vec3(abs(dr.x) < 1e-4 ? 1e-4 : dr.x, abs(dr.y) < 1e-4 ? 1e-4 : dr.y, abs(dr.z) < 1e-4 ? 1e-4 : dr.z);
			float hs = 0.48;
			vec3 t1 = (vec3(-hs) - o) / db;
			vec3 t2 = (vec3(hs) - o) / db;
			vec3 tn3 = min(t1, t2);
			vec3 tf3 = max(t1, t2);
			float tn = max(max(tn3.x, tn3.y), tn3.z);
			float tfar = min(min(tf3.x, tf3.y), tf3.z);
			float th = tfar - tn;
			a = smoothstep(0.0, max(fwidth(th) * 1.5, 1e-4), th);
			vec3 hp = (o + dr * tn) / hs;
			vec3 nb = tn == tn3.x ? vec3(sign(hp.x), 0.0, 0.0) : (tn == tn3.y ? vec3(0.0, sign(hp.y), 0.0) : vec3(0.0, 0.0, sign(hp.z)));
			vec2 uv = tn == tn3.x ? hp.yz : (tn == tn3.y ? hp.xz : hp.xy);
			float edge = 1.0 - max(abs(uv.x), abs(uv.y));
			// (the face's normal back in the sprite's space, for its light)
			vec3 n = td_rot3(td_rot3(td_rot3(nb, vec3(0.0, 1.0, 0.0), 0.78), vec3(1.0, 0.0, 0.0), 0.62), ax, md.z);
			float shade = 0.3 + 0.7 * clamp(dot(n, normalize(vec3(-0.35, 0.75, -0.55))), 0.0, 1.0);
			float lit_face = float(int(abs(dot(nb, vec3(1.0, 2.0, 3.0))) + 0.5) == 1 + int(rnd * 3.0));
			float sq = lit_face * (1.0 - smoothstep(0.26, 0.32, max(abs(uv.x), abs(uv.y))));
			float seam = 1.0 - smoothstep(0.02, 0.2, edge);
			vec3 armour = mix(lin(vec3(0.2, 0.21, 0.23)), lin(vec3(0.62, 0.65, 0.69)), shade);
			float g = max(seam, sq * 0.85);
			col = mix(armour, td_glow(0.55 + 0.4 * seam), g);
			glow = g * 0.85;
		} else {
			// a square of red light, slanted its own way, a soft glow round it
			vec2 q = vec2(p.x * cos(md.z) - p.y * sin(md.z), p.x * sin(md.z) + p.y * cos(md.z));
			float box = max(abs(q.x), abs(q.y));
			float core = 1.0 - smoothstep(0.26, 0.34, box);
			a = core + exp(-r2 * 6.0) * 0.3;
			col = mix(td_glow(0.55), td_glow(0.85), core);
			glow = 0.9;
		}
"""
