# The full-set aura of the Lantern Ghost (set_auras.gd; Ted, Dec 16: every complete set gets one; "remember to factor
# flame into the demon's auras"). Looks only: no light, no sound, no gameplay. Built from its own look
# (scripts/tall/lantern_ghost*.gd: see-through cold cyan-white ghost flesh fading into mist from the knees down, slate-teal
# rag cloth with glowing frayed edges, broken shackles and chains, an iron lantern at its left hip) and its own flame,
# Ghostfire (effects.gd FLY_FIRE_SHADER LOOK 9: tall thin wisps swaying, see-through, `ghost_ramp`):
#   0  wisps of ghostfire curling up round where its legs thin away into mist (LOOK 9's wisp and ramp);
#   1  cold lights drifting out of the lantern at its left hip, wandering slowly round it and up, fading;
#   2  scraps of its rag cloth torn loose, fluttering up and away, their frayed edges glowing, eaten away into glow;
#   3  a few links of broken chain floating up off its shackled wrists, turning over, frost on their rims.
# Kept apart from the Air Elemental (dark violet smoke) and the Storm Seraph (storm cloud, lightning): no smoke, no
# bolts, nothing violet; everything here is cold cyan-white, cloth and iron.
# How an aura file works: see set_auras.gd's header and the shader's LOOK 100 branch (VERTEX / FRAGMENT pasted there).
extends RefCounted

const LABEL := "Lantern-lit wisps"
const PARTS := [20, 12, 12, 6]   # (50: wisps, lantern lights, rag scraps, chain links; first guesses, by eye)

const HELPERS := """
// the Ghostfire's colours (effects.gd ghost_ramp): deep teal .. cyan .. white
vec3 lg_ghost_ramp(float k) {
	vec3 c = mix(vec3(0.02, 0.07, 0.1), vec3(0.08, 0.5, 0.5), smoothstep(0.0, 0.4, k));
	c = mix(c, vec3(0.3, 1.3, 1.05), smoothstep(0.4, 0.8, k));
	return mix(c, vec3(1.5, 2.3, 2.0), smoothstep(0.9, 1.25, k));
}
vec2 lg_rot(vec2 q, float an) { return vec2(q.x * cos(an) - q.y * sin(an), q.x * sin(an) + q.y * cos(an)); }
// a wisp of ghostfire (FLY_FIRE_SHADER LOOK 9): drawn tall and thin, swaying slowly, cooling to nothing. x its value, y heat
vec2 lg_wisp(vec2 p, float rnd, float tt, float age) {
	float n1 = vnoise(vec3(p.x * 1.6 + rnd * 13.0, p.y * 1.4 - tt * 3.2, rnd * 5.0));
	float n2 = vnoise(vec3(p.x * 3.6 - rnd * 7.0, p.y * 3.0 - tt * 5.4, 2.0 + rnd * 3.0));
	float y2 = (p.y + 0.95) / 1.9;
	float sw = sin(tt * 2.2 + y2 * 4.0 + rnd * 9.0) * 0.35 * y2;
	float w9 = 0.5 * pow(sin(3.14159 * pow(clamp(y2, 0.0, 1.0), 0.5)), 1.2) * (1.0 - 0.3 * age);
	float v = 1.0 - abs(p.x * 1.4 + sw + (n1 - 0.5) * 0.5 * y2) / max(w9, 0.02) - (n2 - 0.4) * 0.8 * y2 - age * 0.35;
	return vec2(v, v * 0.6 + (1.0 - y2) * 0.3 + 0.15 - age * 0.45);
}
"""

const VERTEX := """
		if (part == 0) {
			// wisps of ghostfire curling up round where its legs thin away into mist
			P = mix(2.4, 3.4, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + (rnd - 0.5) * 1.2 + age * 0.6;
			float r = 0.22 + 0.16 * hf(cy, s3 + 0.3) + 0.1 * age;
			sz = 0.32 + 0.16 * hf(cy, s3 + 0.6);
			asp = vec2(0.55, 1.0);
			pc = vec3(cos(an) * r, 0.02 + sz * 0.42 + age * 0.4, sin(an) * r);
			fade = smoothstep(0.0, 0.25, age) * (1.0 - smoothstep(0.5, 1.0, age));
		} else if (part == 1) {
			// cold lights drifting out of the lantern at its left hip (-x), wandering round it and up, fading
			P = mix(5.5, 7.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float dir = hf(cy, s3 + 0.2) < 0.5 ? -1.0 : 1.0;
			float an = 3.1416 + dir * age * (1.0 + 1.4 * rnd) + 0.2 * sin(age * 6.0 + rnd * 9.0);
			float r = 0.27 + 0.28 * smoothstep(0.0, 0.45, age) + 0.05 * sin(age * 9.0 + rnd * 6.0);
			float y = 0.86 + age * (0.3 + 0.25 * hf(cy, s3 + 0.5)) + 0.05 * sin(age * 7.0 + rnd * 11.0);
			pc = vec3(cos(an) * r, y, sin(an) * r);
			sz = 0.055 + 0.025 * hf(cy, s3 + 0.7);
			fade = smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(0.55, 1.0, age));
		} else if (part == 2) {
			// scraps of its rags torn loose from its shroud's hem, fluttering up and out round it
			P = mix(4.0, 5.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + rnd * 1.2 + age * (0.7 + 0.4 * rnd);
			float r = 0.3 + 0.08 * hf(cy, s3 + 0.3) + 0.28 * age;
			pc = vec3(cos(an) * r, 0.4 + 0.25 * hf(cy, s3 + 0.5) + age * 0.6 + 0.04 * sin(age * 8.0 + rnd * 9.0), sin(an) * r);
			sz = 0.13 + 0.05 * hf(cy, s3 + 0.7);
			asp = vec2(0.6, 1.0);
			ex = tm * (1.5 + 1.5 * rnd) + rnd * 20.0;   // its flutter, turning over (a quarter to half a turn a second)
			fade = smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.6, 1.0, age));
		} else {
			// links of broken chain floating up off its shackled wrists, turning over slowly
			P = mix(5.0, 6.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float side = s3 < 0.5 ? -1.0 : 1.0;
			pc = vec3(side * (0.36 + 0.14 * age) + 0.04 * sin(age * 5.0 + rnd * 7.0), 0.7 + 0.1 * rnd + age * 0.55,
					(rnd - 0.5) * 0.2 + 0.05 * cos(age * 4.0 + rnd * 5.0));
			sz = 0.075 + 0.02 * hf(cy, s3 + 0.6);
			ex = tm * (0.7 + 0.6 * rnd) + rnd * 30.0;   // its turn
			fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.55, 1.0, age));
		}
"""

const FRAGMENT := """
		if (part == 0) {
			vec2 f = lg_wisp(p, rnd, tm * (1.1 + 0.6 * rnd), age);
			a = smoothstep(0.0, 0.5, f.x) * 0.8;
			col = lg_ghost_ramp(f.y * 0.9 + 0.05);
			glow = 0.5 + 0.4 * smoothstep(0.3, 1.0, f.y);
		} else if (part == 1) {
			// a lantern's cold light: a white heart in a cyan glow, breathing slowly (0.27 Hz, shallow)
			float pl = 0.82 + 0.18 * sin(tm * 1.7 + rnd * 40.0);
			float hot = exp(-r2 * 24.0);
			a = (exp(-r2 * 4.0) * 0.45 + hot) * pl;
			col = mix(lin(vec3(0.31, 0.85, 0.96)) * 1.3, vec3(1.6, 2.0, 2.0), hot);
			glow = 0.72 + 0.2 * hot;
		} else if (part == 2) {
			// a rag of its slate-teal cloth: torn at both ends, ragged along its sides, holes eaten into it as it goes, the
			// ghost's glow seeping through at every frayed edge; turning over as it flutters (the far side darker)
			float cs = cos(md.z);
			vec2 q = lg_rot(p, (rnd - 0.5) * 1.4 + 0.25 * sin(md.z * 0.7));
			q.x /= max(abs(cs), 0.2);
			float jx = (vnoise(vec3(q.y * 5.0 + rnd * 7.0, rnd * 3.0, 1.0)) - 0.5) * 0.2;
			float across = 0.4 - abs(q.x + jx);
			float top = 0.82 - vnoise(vec3(q.x * 7.0 + rnd * 4.0, rnd * 5.0, 2.0)) * 0.4 - q.y;
			float bot = q.y + 0.82 - vnoise(vec3(q.x * 7.0 - rnd * 4.0, rnd * 5.0, 3.0)) * 0.4;
			float eaten = (0.95 - age * 0.6) - vnoise(vec3(q * 2.6 + rnd * 11.0, 4.0));
			float d = min(min(across, eaten * 0.8), min(top, bot));
			a = smoothstep(0.0, 0.03, d) * 0.95;
			float edge = 1.0 - smoothstep(0.0, 0.055, d);
			float fold = 0.85 + 0.15 * sin(q.y * 9.0 + rnd * 6.0);
			vec3 cloth = mix(lin(vec3(0.15, 0.2, 0.22)), lin(vec3(0.36, 0.44, 0.47)), (cs > 0.0 ? 0.8 : 0.3) * fold) * 0.55;   // (unshaded: kept dim, or it reads lit at night)
			col = mix(cloth, lg_ghost_ramp(1.0), edge * 0.9);
			glow = edge * 0.85;
		} else {
			// a link of iron chain: a stadium ring, turning over, dark iron with frost along its rims and a cold glow
			float cs = cos(md.z);
			vec2 q = lg_rot(p, rnd * 6.2832 + 0.3 * sin(md.z * 0.5));
			q.y /= max(abs(cs), 0.18);
			float ring = length(vec2(max(abs(q.x) - 0.26, 0.0), q.y)) - 0.32;
			float d = abs(ring) - 0.15;
			a = 1.0 - smoothstep(-0.03, 0.02, d);
			float rim = exp(-abs(d + 0.015) * 30.0) * (0.5 + 0.5 * smoothstep(-0.2, 0.4, q.y));
			float shade = clamp(0.35 + 0.4 * (-ring / 0.15) * sign(q.y + 0.001) + 0.25 * cs, 0.0, 1.0);
			col = mix(lin(vec3(0.082, 0.098, 0.11)), lin(vec3(0.29, 0.32, 0.345)), shade) + lin(vec3(0.784, 0.953, 1.0)) * rim * 0.35
					+ lg_ghost_ramp(0.7) * rim * 0.3;
			glow = rim * 0.55;
		}
"""
