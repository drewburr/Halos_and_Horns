# The one shader every cottage in the medieval world-border row is drawn with (border_cottages.gd, whose modes these are:
# FIELD 0, DAUB 1, OAK 2...). A vertex colour's alpha is the mode ((mode + 0.5) / 16), its colour is as seen; UV is metres
# over the surface (x along the grain or the course, y up it), so patterns bend with a sagging roof; UV2 is (a number of the
# surface's own, `k`: what the mode does with it).
# #define ROUGH: the run-down surfaces. #define LOW: Low graphics (no relief, no fuzzy moss, plainer stones).
extends RefCounted

const MossGlsl = preload("res://scripts/moss_glsl.gd")
const StoneGlsl = preload("res://scripts/stone_glsl.gd")
const WoodGrain = preload("res://scripts/wood_grain.gd")

const SHADER := """
shader_type spatial;
render_mode diffuse_burley;
//DEFINES
global uniform float snow_cover;
varying vec3 wn;
varying vec3 wp;
varying float ly;
varying flat float bmode;   // (flat, and + 0.5: world_border.gd's speckle lesson)
float h21(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
""" + StoneGlsl.LIB + WoodGrain.GLSL + MossGlsl.LIB + """
// woven hazel: rods lying level, over one stake and under the next (xyz colour, w height)
vec4 wattle(vec2 q, float px) {
	float rh = 0.034;
	float r = floor(q.y / rh);
	float fy = fract(q.y / rh);
	float over = sin(q.x / 0.3 * 3.14159 + 3.14159 * mod(r, 2.0) + (h21(vec2(r, 4.0)) - 0.5) * 0.7);
	float body = sqrt(max(0.0, 1.0 - pow(abs(2.0 * fy - 1.0), 2.0)));
	float far = smoothstep(0.006, 0.02, px);
	float sh = mix(body * (0.68 + 0.32 * over), 0.6, far);
	float stake = (1.0 - smoothstep(0.012, 0.02, abs(fract(q.x / 0.3) - 0.5) * 0.3)) * step(over, 0.1) * (1.0 - far);
	vec3 c = mix(vec3(0.36, 0.26, 0.17), vec3(0.5, 0.4, 0.28), h21(vec2(r, 7.0))) * (0.75 + 0.35 * vn(vec2(q.x * 6.0, q.y * 90.0)));
	c = mix(c, vec3(0.3, 0.21, 0.14), stake);
	return vec4(c * (0.3 + 0.8 * sh), sh * 0.012 * (1.0 - far));
}

void vertex() {
	bmode = floor(COLOR.a * 16.0) + 0.5;
	ly = VERTEX.y;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (int(bmode) == 10) {   // washing: the hem stirs, the line does not
		float t = TIME * 1.5 + UV2.x * 2.0 + dot(wp.xz, vec2(0.7, 0.4));
		vec3 off = normalize(vec3(NORMAL.x, 0.0, NORMAL.z) + vec3(0.0, 0.0, 1e-4));   // (out of the cloth, both its sides the same way, however the row bends)
		off *= dot(off, vec3(0.25, 0.0, 1.0)) < 0.0 ? -1.0 : 1.0;
		VERTEX += off * (sin(t) + 0.4 * sin(t * 2.3 + UV.x * 4.0)) * 0.05 * UV2.y;
	}
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	int m = int(bmode);
	vec2 q = UV;
	float sd = UV2.x;
	float k = UV2.y;
	vec2 qs = q + vec2(sd * 3.7, sd * 1.9);
	float px = max(max(fwidth(q.x), fwidth(q.y)), 1e-5);
	float fk = 1.0 - smoothstep(0.002, 0.007, px);     // (fine detail fades out before it is smaller than a pixel)
	float fm = 1.0 - smoothstep(0.01, 0.035, px);
	vec3 base = COLOR.rgb;
	vec3 col = base;
	float height = 0.0;
	float rough = 0.92;
	float spec = 0.25;
	float moss = 0.0;
	float n = vn(qs * 1.7) * 0.6 + vn(qs * 6.3) * 0.4;
	float low = smoothstep(1.0, 0.1, ly + 0.4 * (n - 0.5));
	vec3 nw = normalize(wn);
	if (m == 0) {
		// FIELD: stones of all sizes, laid flat, in a pale mortar
		vec2 sc = vec2(2.4, 3.7);
#ifdef LOW
		vec2 p = qs * sc;
		p.x += 0.5 * mod(floor(p.y), 2.0) + h21(vec2(floor(p.y), 3.0));
		vec2 f0 = fract(p);
		float id = h21(floor(p));
		float d = min(min(f0.x, 1.0 - f0.x) / sc.x, min(f0.y, 1.0 - f0.y) / sc.y);
#else
		vec2 p = qs * sc + (vec2(vn(qs * 4.0), vn(qs * 4.0 + 5.0)) - 0.5) * 0.3;
		vec2 i0 = floor(p);
		vec2 f0 = fract(p);
		float d1 = 9.0;
		float d2 = 9.0;
		vec2 best = vec2(0.0);
		for (int j = -1; j <= 1; j++) {
			for (int i = -1; i <= 1; i++) {
				vec2 g = vec2(float(i), float(j));
				float dd = length((g + st_h2(i0 + g) * 0.8 + 0.1 - f0) / sc);
				if (dd < d1) { d2 = d1; d1 = dd; best = i0 + g; } else if (dd < d2) { d2 = dd; }
			}
		}
		float d = (d2 - d1) * 0.5;
		float id = h21(best);
#endif
		float grain = mix(0.5, vn(qs * 15.0) * 0.55 + vn(qs * 41.0) * 0.45, fm);
		float face = smoothstep(0.004, 0.016 + px, d + (grain - 0.5) * 0.012);
		vec3 stone = base * (0.72 + 0.46 * id) * (0.8 + 0.4 * grain);
		stone *= mix(vec3(1.0), vec3(1.1, 1.0, 0.84), step(0.66, fract(id * 7.7)) * 0.7);
		stone *= mix(vec3(1.0), vec3(0.9, 0.96, 1.05), step(0.7, fract(id * 13.1)) * 0.7);
		vec3 mortar = mix(base, vec3(0.72, 0.68, 0.6), 0.6) * (0.72 + 0.3 * grain);
#ifdef ROUGH
		// joints washed out, stones gone from the face, soot and slime
		mortar *= 0.62;
		stone = mix(stone, stone * 0.22, step(0.955, fract(id * 23.7)));
		stone *= mix(vec3(1.0), vec3(0.62, 0.64, 0.56), smoothstep(0.42, 0.72, vn(vec2(qs.x * 1.6, q.y * 0.3)) * 0.6 + n * 0.4));
#endif
		col = mix(mortar, stone, face);
		height = face * 0.014 + smoothstep(0.01, 0.07, d) * 0.006 + (grain - 0.5) * 0.004 * fk;
		moss = smoothstep(0.5, 0.75, vn(qs * 2.7 + 5.0)) * (0.75 * low + 0.3 * (1.0 - face) + 0.5 * step(0.7, nw.y));
	} else if (m == 1) {
		// DAUB: lime-washed, soft undulations and brush marks, rain streaks, damp at the foot; where it has come away the
		// brown daub shows, and deeper in, the woven wattle it was thrown on
		float und = vn(qs * vec2(1.6, 2.2)) * 0.6 + vn(qs * 6.0) * 0.4;
		float brush = mix(0.5, vn(vec2(qs.x * 3.0 + q.y * 1.5, q.y * 40.0 - qs.x * 9.0)), fk);
		col = base * (0.88 + 0.12 * und + 0.05 * brush);
		float stk = vn(vec2(qs.x * 4.0, q.y * 0.3)) * 0.7 + vn(vec2(qs.x * 13.0, q.y * 0.5)) * 0.3;
		col *= 0.88 + 0.14 * stk;
		float sp = vn(qs * 0.85 + 5.0) * 0.62 + vn(qs * 2.9 + 2.0) * 0.26 + vn(qs * 9.0) * 0.12;
		float th = 0.86 - 0.3 * k;
		float bare = smoothstep(th, th + 0.012, sp);
		float rim = smoothstep(th - 0.03, th, sp) * (1.0 - bare);
		vec3 daub = vec3(0.47, 0.36, 0.25) * (0.7 + 0.45 * vn(qs * 21.0));
		height = und * 0.004 + rim * 0.003 - bare * 0.014;
#ifdef ROUGH
		col *= mix(vec3(1.0), vec3(0.6, 0.56, 0.46), smoothstep(0.36, 0.76, stk * 0.65 + 0.35 * n));   // (filthy with rain)
		col *= mix(vec3(1.0), vec3(0.55, 0.58, 0.42), low * smoothstep(0.25, 0.6, n));                 // (green damp at the foot)
		vec4 wt = wattle(q, px);
		float deep = smoothstep(th + 0.045, th + 0.06, sp);
		daub = mix(daub, wt.rgb, deep);
		height += deep * (wt.w - 0.012);
#endif
		col = mix(col, daub, bare);
		col *= 1.0 - 0.32 * rim;
#ifndef LOW
		float c = st_crack(qs + 7.0, 1.1, 0.25, 0.0018 + px * 0.4) * smoothstep(0.5 - 0.4 * k, 0.62 - 0.4 * k, vn(qs * 0.5 + 2.0)) * (1.0 - bare);
#ifdef ROUGH
		c = max(c, st_crack(qs * 0.5 + 17.0, 1.4, 0.4, 0.003 + px * 0.5) * (1.0 - bare));
#endif
		col *= 1.0 - 0.55 * c;
		height -= c * 0.002;
#endif
		col = mix(col, col * vec3(0.76, 0.75, 0.62), low * 0.6);
		rough = 0.95;
		spec = 0.2;
	} else if (m == 2) {
		// OAK: adzed timber, fibres and drying checks, silvered in patches
		vec2 g = q + vec2(sd * 3.7, sd * 1.3);
		float fib = vn(vec2(g.x * 1.3, g.y * 70.0)) * 0.55 + mix(0.5, vn(vec2(g.x * 5.0, g.y * 300.0)), fk) * 0.45;
		col = base * (0.74 + 0.4 * fib) * (0.88 + 0.24 * vn(vec2(g.x * 0.35, g.y * 10.0)));
		float grey = smoothstep(0.4, 0.85, vn(g * vec2(0.5, 2.5) + 4.0));
#ifdef ROUGH
		grey = 0.35 + 0.65 * grey;
#endif
		col = mix(col, vec3(0.45, 0.43, 0.39) * (0.7 + 0.4 * fib), grey * 0.5);
		float cl = abs(vn(vec2(g.x * 0.6, g.y * 26.0 + 3.0)) - 0.5);
		float ck = (1.0 - smoothstep(0.02, 0.07, cl)) * step(0.5, vn(vec2(g.x * 0.9 + 5.0, g.y * 2.0)));
		col *= 1.0 - 0.6 * ck;
		height = fib * 0.0015 * fk - ck * 0.004 + vn(vec2(g.x * 5.0, g.y * 2.0)) * 0.003;
		rough = 0.86;
	} else if (m == 3) {
		// THATCH: reed in courses down the slope, each course's butts a rough band, the stems running up and down it
		if (k > 0.5 && k < 1.5) {
			float s = mix(0.5, vn(q * 90.0) * 0.6 + vn(q * 30.0) * 0.4, fm);
			col = base * (0.42 + 0.5 * s) * (0.8 + 0.2 * smoothstep(0.0, 0.1, fract(q.y / 0.11)));
			height = s * 0.008 * fk;
		} else {
			float ch = k > 1.5 ? 0.6 : 0.34;
			float wob = (vn(vec2(q.x * 1.3 + sd, 2.0)) - 0.5) * 0.12;
			float row = floor((q.y + wob) / ch);
			float fy = fract((q.y + wob) / ch);
			float stem = mix(0.5, vn(vec2(q.x * 60.0 + row * 17.0, q.y * 4.0)) * 0.5 + vn(vec2(q.x * 170.0, q.y * 9.0)) * 0.5, fm);
			float clump = vn(vec2(q.x * 7.0 + row * 3.0, row * 1.7));
			float butt = smoothstep(0.0, 0.2 + 0.12 * clump, fy);
			col = base * (0.6 + 0.55 * stem) * (0.8 + 0.32 * clump) * (0.7 + 0.3 * butt);
			col = mix(col, vec3(0.44, 0.42, 0.37) * (0.75 + 0.4 * stem), 0.4 * smoothstep(0.35, 0.75, vn(qs * 0.7 + 9.0)));
#ifdef ROUGH
			// years without a thatcher: black with wet, slipped in tongues, green all over
			float rot = smoothstep(0.4, 0.68, vn(vec2(qs.x * 0.9, q.y * 0.45) + 3.0) * 0.7 + clump * 0.3);
			col = mix(col * 0.82, vec3(0.2, 0.17, 0.13) * (0.65 + 0.6 * stem), rot * 0.75);
			float gully = smoothstep(0.62, 0.8, vn(vec2(qs.x * 3.1, q.y * 0.5 + 7.0)));
			col *= 1.0 - 0.5 * gully;
			height -= gully * 0.03;
			moss = smoothstep(0.5, 0.72, vn(qs * 0.9 + 3.0) * 0.75 + clump * 0.25);
#else
			moss = smoothstep(0.72, 0.95, vn(qs * 0.8 + 3.0)) * 0.5;
#endif
			if (k > 1.5) {   // the ridge's straw: pinned with crossed hazel spars and two level liggers
				float zz = abs(fract(q.x / 0.5) * 2.0 - 1.0);
				float pin = 1.0 - smoothstep(0.008, 0.013 + px, min(abs(q.y - 0.24 - 0.17 * zz) * 0.8, min(abs(q.y - 0.23), abs(q.y - 0.42))));
				col = mix(col * 1.06, vec3(0.3, 0.21, 0.13), pin * 0.85);
				height += pin * 0.012;
			}
			height += (stem * 0.012 + butt * 0.02) * fm;
		}
		rough = 0.96;
		spec = 0.12;
	} else if (m == 4 || m == 5) {
		// SHAKE: split oak, no two one width. TILE: hand-made clay, each its own firing and lie
		bool sh = m == 4;
		float ex = sh ? 0.19 : 0.15;
		float row = floor(q.y / ex);
		float fy = fract(q.y / ex);
		float w = sh ? mix(0.13, 0.26, h21(vec2(row, 3.7))) : 0.17;
		float x = q.x / w + 0.5 * mod(row, 2.0) + (sh ? h21(vec2(row, 9.1)) * 3.0 : 0.0);
		float cell = floor(x);
		float fx = fract(x);
		float id = h21(vec2(cell, row + floor(sd)));
		float gone = 0.0;
#ifdef ROUGH
		gone = step(0.66, vn(vec2(cell * w, row * ex) * 1.1 + 60.0 + sd)) * step(0.3, fract(id * 17.0));
		float slip = step(0.84, fract(id * 5.7)) * (1.0 - gone);
		gone = max(gone, slip * step(0.68, fy));
		fy = fract(fy - slip * 0.3);
#endif
		float gap = 1.0 - smoothstep(0.0, 0.006 + px * 2.0, min(fx, 1.0 - fx) * w);
		gap *= clamp(0.012 / (0.006 + px * 2.0), 0.2, 1.0);   // (seen small, a wide faint joint, not a checkerboard)
		float butt = smoothstep(0.0, 0.12, fy);
		if (sh) {
			vec3 wg = wood_grain(vec2(q.y * 0.6 + id * 20.0, qs.x * 1.5), 0.85);
			float gr = mix(0.85, wg.x, fm);
			col = base * (0.7 + 0.5 * id) * gr;
			col = mix(col, vec3(0.47, 0.45, 0.42) * gr, smoothstep(0.35, 0.8, vn(qs * 0.7 + 2.0)) * 0.55);
			height = fy * 0.014 + wg.y * fk;
		} else {
			col = base * (0.68 + 0.5 * id) * (0.86 + 0.28 * vn(qs * 9.0));
			col = mix(col, vec3(0.34, 0.25, 0.22) * (0.8 + 0.4 * id), step(0.8, fract(id * 3.3)) * 0.7);
			height = fy * 0.012 + (fract(id * 9.0) - 0.5) * 0.004;
			rough = 0.82;
		}
		moss = smoothstep(0.62, 0.85, vn(qs * 0.9 + 6.0)) * 0.8 * (1.1 - 0.6 * fy);
#ifdef ROUGH
		col = mix(col * 0.8, vec3(0.24, 0.23, 0.2), 0.45 * smoothstep(0.3, 0.7, vn(vec2(qs.x * 1.5, q.y * 0.4))));
		moss = smoothstep(0.5, 0.74, vn(qs * 0.9 + 6.0)) * (1.15 - 0.6 * fy);
#endif
		col *= 0.55 + 0.45 * butt;
		col = mix(col, col * 0.28, gap);
		height -= gap * 0.004;
		float bat = step(0.2, fy) * step(fy, 0.5);
		col = mix(col, mix(vec3(0.025, 0.02, 0.017), vec3(0.2, 0.15, 0.1), bat), gone);
		moss *= 1.0 - gone;
	} else if (m == 6) {
		// GLASS: small greenish panes in lead, diamonds or squares
		vec2 u = k > 0.5 ? vec2(q.x / 0.13 + q.y / 0.19, q.y / 0.19 - q.x / 0.13) : vec2(q.x / 0.15, q.y / 0.19);
		vec2 cid = floor(u);
		vec2 f = fract(u);
		float e = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)) * (k > 0.5 ? 0.076 : 0.15);
		float lead = 1.0 - smoothstep(0.005, 0.007 + px, e);
		float pid = h21(cid + 4.0 + sd);
		col = mix(mix(base * 0.8, base * 1.25, pid), vec3(0.17, 0.17, 0.18), lead);
		rough = mix(0.06 + 0.1 * pid, 0.6, lead);
		spec = mix(0.75, 0.3, lead);
		height = lead * 0.003 + vn(u * 1.7 + pid * 9.0) * 0.0008 * (1.0 - lead);
#ifdef ROUGH
		float out_ = step(0.66, h21(cid + 31.0 + sd));   // (panes gone, the rest filthy)
		col = mix(col, vec3(0.015, 0.014, 0.013), out_ * (1.0 - lead));
		float grime = (1.0 - out_) * (0.45 + 0.4 * n);
		col = mix(col, vec3(0.33, 0.3, 0.22), grime * (1.0 - lead));
		rough = mix(rough, 0.75, max(grime, out_));
		spec *= 1.0 - 0.6 * max(grime, out_);
#endif
	} else if (m == 7) {
		// PLANK: boards side by side, butted, their grain, greyed; or painted and wearing
		float bw = 0.15;
		float bi = floor(q.y / bw);
		float fy = fract(q.y / bw);
		float gap = 1.0 - smoothstep(0.0, 0.005 + px * 1.5, min(fy, 1.0 - fy) * bw);
		vec3 wg = wood_grain(vec2(q.x + h21(vec2(bi, sd)) * 40.0, q.y + sd), 0.85);
		float gr = mix(0.85, wg.x, fm);
		col = base * (0.8 + 0.32 * h21(vec2(bi, sd + 2.0))) * gr;
		vec3 bare = mix(vec3(0.43, 0.36, 0.28), vec3(0.47, 0.45, 0.41), n) * (0.75 + 0.35 * h21(vec2(bi, sd + 5.0))) * gr;
		float worn = vn(vec2(q.x * 2.3 + sd, q.y * 9.0 + bi * 3.0)) * 0.6 + vn(vec2(q.x * 7.0, q.y * 30.0) + sd) * 0.4;
#ifdef ROUGH
		col = mix(col * 0.85, bare * 0.85, k > 0.5 ? smoothstep(0.4, 0.46, worn) : 0.75);
		col *= mix(vec3(1.0), vec3(0.66, 0.64, 0.52), low);
#else
		col = mix(col, bare, k > 0.5 ? smoothstep(0.66, 0.74, worn) : 0.4 * n);
#endif
		col = mix(col, col * 0.22, gap * 0.9);
		height = wg.y * fk - gap * 0.005;
		rough = k > 0.5 ? 0.75 : 0.9;
	} else if (m == 8) {
		// DRESSED: one cut stone, its own grain
		float g = vn(qs * 9.0) * 0.5 + mix(0.5, vn(qs * 34.0), fm) * 0.5;
		col = base * (0.76 + 0.42 * g) * (0.92 + 0.16 * n);
		height = (g - 0.5) * 0.006 * fk;
		moss = smoothstep(0.52, 0.76, vn(qs * 2.4 + 2.0)) * (0.35 + 0.6 * step(0.7, nw.y));
#ifdef ROUGH
		col *= vec3(0.74, 0.74, 0.68);
#endif
	} else if (m == 9) {
		col = mix(base * (0.8 + 0.4 * n), vec3(0.34, 0.19, 0.1), smoothstep(0.5, 0.8, vn(qs * 9.0)) * 0.7);
		rough = 0.6;
		spec = 0.45;
	} else if (m == 10) {
		// CLOTH
		float fold = vn(vec2(q.x * 7.0 + sd, q.y * 0.6));
		col = base * (0.78 + 0.3 * fold) * (0.96 + 0.06 * vn(q * 60.0));
#ifdef ROUGH
		col = mix(col, col * vec3(0.52, 0.46, 0.34), smoothstep(0.35, 0.7, vn(qs * 2.3) * 0.7 + 0.3 * n));
#endif
		rough = 0.97;
		spec = 0.1;
	} else if (m == 11) {
		// EARTH, or mud: wet where k says
		float g = vn(qs * 5.0) * 0.5 + vn(qs * 17.0) * 0.3 + mix(0.5, vn(qs * 60.0), fk) * 0.2;
		col = base * (0.6 + 0.75 * g);
		height = g * 0.03 * fm;
		if (k > 0.0) {
			float wet = smoothstep(0.4, 0.75, k + (vn(q * 2.6) - 0.5) * 0.5);
			col = mix(col, vec3(0.16, 0.13, 0.1), wet);
			height *= 1.0 - wet;
			rough = mix(0.8, 0.12, wet);
			spec = 0.5;
		}
	} else if (m == 12) {
		// LOG_END: rings, a split, bark round it (k: its radius)
		float rr = length(q) + (vn(q * 40.0 + sd) - 0.5) * 0.008;
		float ring = mix(0.5, 0.5 + 0.5 * sin(rr * 6.2832 / 0.014), fk);
		float bark = smoothstep(k - 0.016, k - 0.009, length(q));
		float chk = 1.0 - smoothstep(0.003, 0.006, abs(q.x * sin(sd * 9.0) + q.y * cos(sd * 9.0)));
		col = base * (0.82 + 0.22 * ring) * (0.8 + 0.4 * h21(vec2(sd, 1.0))) * (1.0 - 0.45 * chk * fk);
		col = mix(col, vec3(0.24, 0.18, 0.13), bark);
	} else if (m == 13) {
		col = base * (0.8 + 0.35 * n);
		rough = 0.8;
	} else if (m == 14) {
		vec4 wt = wattle(q, px);
		col = wt.rgb;
		height = wt.w;
	} else {
		// DARK, or water
		rough = k > 0.5 ? 0.05 : 1.0;
		spec = k > 0.5 ? 0.7 : 0.0;
	}
#ifndef LOW
	if (moss > 0.0) {
		float mh;
		vec4 mz = moss_fuzz(qs, clamp(moss, 0.0, 1.0), px, vec3(0.19, 0.25, 0.09), vec3(0.38, 0.45, 0.16), mh);
		col = mix(col, mz.rgb, mz.a * 0.8);
		height += mh * mz.a;
	}
#else
	col = mix(col, vec3(0.28, 0.34, 0.12), smoothstep(0.35, 0.65, moss) * 0.6);
#endif
	if (m != 15 && m != 6) {
		float sn = smoothstep(0.5, 0.85, nw.y + (vn(wp.xz * 2.5) - 0.5) * 0.3 - (1.0 - snow_cover) * 0.4) * clamp(snow_cover * 1.4, 0.0, 1.0);
		col = mix(col, vec3(0.86, 0.89, 0.95), sn);
	}
	ALBEDO = pow(clamp(col, vec3(0.0), vec3(1.0)), vec3(2.2));
	ROUGHNESS = rough;
	SPECULAR = spec;
#ifndef LOW
	// relief from `height` (metres) without tangents, held under about 30 degrees and gone far off
	vec3 dpx = dFdx(VERTEX);
	vec3 dpy = dFdy(VERTEX);
	vec3 r1 = cross(dpy, NORMAL);
	vec3 r2 = cross(NORMAL, dpx);
	float det = dot(dpx, r1);
	if (abs(det) > 1e-14) {
		vec3 grad = sign(det) * (dFdx(height) * r1 + dFdy(height) * r2);
		grad *= min(1.0, abs(det) * 0.6 / max(length(grad), 1e-12));
		NORMAL = normalize(abs(det) * NORMAL - grad * (1.0 - smoothstep(0.012, 0.045, px)));
	}
#endif
}
"""
