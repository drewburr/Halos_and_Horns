# A stained-glass window that is a gauge (HUD mock-up B, Dec 20). Everything is worked out in the shader: the leading,
# the panes, the light behind them. Three kinds: ROSE (ten petals, lit one after another clockwise), LANCET (a pointed
# church window whose panes are smashed out from the top as it empties), FAN (a half rose like two spread wings that
# goes dark from the tips inward). `evil` gives it iron, twisted petals and bat-wing edges; otherwise gilt and round.
# Cost: one quad, three small distance sums a pixel, no textures.
extends Control

enum { ROSE, LANCET, FAN }
const CODE := """
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
uniform int kind = 0;
uniform bool evil = true;
uniform float level = 1.0;
uniform float hurt = 0.0;
uniform float dull = 0.0;      // tired, or too little to throw: the light behind it goes grey and red
uniform float full = 0.0;      // blazing
uniform vec4 view;
uniform vec4 glass_a : source_color;
uniform vec4 glass_b : source_color;
uniform vec4 back : source_color;
uniform vec4 frame_a : source_color;
uniform vec4 frame_b : source_color;
uniform float clock = -1.0;
varying vec2 pp;

float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = p - i; f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float vesica(vec2 p, vec2 a, vec2 b, float w) {
	float r = 0.5 * length(b - a); float d = 0.5 * (r * r - w * w) / w;
	vec2 v = (b - a) / r; vec2 c = (b + a) * 0.5; vec2 e = p - c;
	vec2 q = 0.5 * abs(vec2(dot(e, vec2(v.y, -v.x)), dot(e, v)));
	vec3 h = (r * q.x < d * (q.y - r)) ? vec3(0.0, r, 0.0) : vec3(-d, 0.0, d + w);
	return length(q - h.xy) - h.z;
}
float heart(vec2 p) {   // (about 1 high, point at the bottom at 0)
	p.x = abs(p.x);
	if (p.y + p.x > 1.0) return length(p - vec2(0.25, 0.75)) - 0.3535534;
	vec2 a = p - vec2(0.0, 1.0); float m = 0.5 * max(p.x + p.y, 0.0); vec2 b = p - m;
	return sqrt(min(dot(a, a), dot(b, b))) * sign(p.x - p.y);
}
// Leading (distance to the nearest lead), the outside, what pane this is (sort, number), and where in it (0..1).
void plan(vec2 p, out float lead, out float outer, out vec3 pane) {
	if (kind == 0) {
		float r = length(p);
		float a = atan(p.x, -p.y) / TAU; 
		if (evil) a -= (r - 34.0) * 0.0011;
		a = fract(a + 1.0);
		float c = a * 10.0; float i = floor(c); float u = c - i - 0.5; float g = u * TAU / 10.0;
		vec2 q = r * vec2(cos(g), sin(g));
		float pd = vesica(q, vec2(29.0, 0.0), vec2(87.0, 0.0), evil ? 11.5 : 13.2);
		float g2 = (abs(u) - 0.5) * TAU / 10.0; vec2 q2 = r * vec2(cos(g2), sin(g2));
		float cd = length(q2 - vec2(77.0, 0.0)) - 7.6;
		float hub = r - 25.0;
		outer = r - 98.0;
		lead = min(min(abs(pd), abs(hub)), min(abs(cd), abs(r - 90.0)));
		if (pd > 0.0 && cd > 0.0 && hub > 0.0 && r < 70.0) lead = min(lead, abs(q2.y));
		pane = pd < 0.0 ? vec3(0.0, i, (q.x - 31.0) / 54.0) : (hub < 0.0 ? vec3(2.0, 0.0, 0.0) : (cd < 0.0 ? vec3(3.0, mod(floor(c + 0.5), 10.0), 0.0) : vec3(1.0, i + 10.0 * step(0.0, u), 0.0)));
		if (hub < 0.0) {
			if (evil) { float e = vesica(p, vec2(0.0, -17.0), vec2(0.0, 17.0), 6.5); lead = min(lead, abs(e)); pane = vec3(e < 0.0 ? 5.0 : 2.0, 0.0, 0.0); }
			else { float e = abs(r - 12.0) - 4.2; lead = min(lead, abs(e)); pane = vec3(e < 0.0 ? 5.0 : 2.0, 0.0, 0.0); }
		}
	} else if (kind == 1) {
		float ax = abs(p.x);
		float d = p.y < 112.0 ? ax - 52.0 : length(vec2(ax + 52.0, p.y - 112.0)) - 104.0;
		outer = max(d, -p.y);
		vec2 k = vec2(1.0 / 23.0, 1.0 / 34.0);
		float u = p.x * k.x + p.y * k.y; float v = p.x * k.x - p.y * k.y;
		float fu = abs(fract(u) - 0.5); float fv = abs(fract(v) - 0.5);
		lead = min(0.5 - fu, 0.5 - fv) / length(k);
		vec2 id = vec2(floor(u), floor(v));
		vec2 mid = vec2((id.x + id.y + 1.0) * 0.5 / k.x, (id.x - id.y) * 0.5 / k.y);
		pane = vec3(1.0, id.x * 7.0 + id.y, (mid.y - 6.0) / 176.0);
		float h = heart((p - vec2(0.0, 74.0)) / 56.0) * 56.0;
		if (h < 0.0) { lead = -h; pane = vec3(0.0, 0.0, 0.0); }
		else lead = min(lead, h);
		lead = min(lead, abs(outer + 7.0));
	} else {
		float r = length(p); float a = atan(p.x, p.y) / (PI * 0.5);   // 0 straight up, +-1 along the bottom
		float c = abs(a) * 6.0; float i = min(floor(c), 5.0); float u = clamp(c - i - 0.5, -0.5, 0.5);
		float edge = evil ? 128.0 - 19.0 * (1.0 - pow(abs(u) * 2.0, 1.6)) - i * 1.5 : 128.0 - 15.0 * u * u * 4.0;
		outer = max((r - edge) * 0.94, -p.y);
		float g = (0.5 - abs(u)) * PI / 12.0;
		lead = r > 30.0 ? r * sin(g) : 99.0;
		float s = evil ? 74.0 - 8.0 * (1.0 - pow(abs(u) * 2.0, 1.6)) : 80.0 - 40.0 * u * u;
		lead = min(lead, min(abs(r - 30.0), abs(r - s) * 0.95));
		lead = min(lead, abs(outer + 5.0));
		pane = r < 30.0 ? vec3(2.0, 0.0, 0.0) : vec3(r < s ? 1.0 : 0.0, i + 6.0 * step(0.0, p.x), (r - 30.0) / 98.0);
	}
}
void vertex() { pp = view.xy + UV * view.zw; }
void fragment() {
	float now = clock < 0.0 ? TIME : clock;
	vec2 p = pp; if (kind != 0) p.y = -p.y;
	float px = max(length(dFdx(pp)), length(dFdy(pp)));
	float lead; float outer; vec3 pane; plan(p, lead, outer, pane);
	float l1; float o1; vec3 n1; plan(p + vec2(0.35, 0.0), l1, o1, n1);
	float l2; float o2; vec3 n2; plan(p + vec2(0.0, 0.35), l2, o2, n2);
	vec2 gl = vec2(l1 - lead, l2 - lead) / 0.35; vec2 go = vec2(o1 - outer, o2 - outer) / 0.35;
	if (kind != 0) { gl.y = -gl.y; go.y = -go.y; }
	vec3 L = normalize(vec3(-0.5, -0.72, 0.62));
	float fw = kind == 0 ? 7.0 : (kind == 1 ? 7.0 : 5.0);
	// How lit is this pane?
	float lit = 0.0; float hole = 0.0; vec3 tone = mix(glass_a.rgb, glass_b.rgb, 0.5); float vary = hash(vec2(pane.y, pane.x * 3.1) + 2.7);
	if (kind == 0) {
		float k = level * 10.0;
		float mine = clamp(k - pane.y, 0.0, 1.0);
		if (pane.x < 0.5) { lit = mine <= 0.0 ? 0.0 : clamp((mine * 1.04 - pane.z) * 54.0 / px + 0.5, 0.0, 1.0); tone = mix(glass_b.rgb, glass_a.rgb, clamp(1.1 - pane.z + (vary - 0.5) * 0.3, 0.0, 1.0)); }
		else if (pane.x < 1.5) { lit = 0.55 * clamp(k - mod(pane.y, 10.0) + 0.2, 0.0, 1.0); tone = back.rgb * (0.7 + 0.6 * vary); }
		else if (pane.x < 2.5) { lit = 0.5; tone = back.rgb * 1.1; }
		else if (pane.x < 3.5) { lit = clamp(k - pane.y + 0.5, 0.0, 1.0); tone = mix(back.rgb, glass_a.rgb, 0.45); }
		else { lit = clamp(level * 6.0, 0.0, 1.0); tone = glass_a.rgb; }
	} else if (kind == 1) {
		if (pane.x < 0.5) { float y = (p.y - 74.0) / 62.0; lit = clamp((level * 1.02 - (p.y - 7.0) / 176.0) * 176.0 / px, 0.0, 1.0); lit = max(lit, 0.0); tone = mix(glass_a.rgb, glass_b.rgb, 0.0); vary = 0.6; }
		else {
			float cut = pane.z + (vary - 0.5) * 0.07;
			float there = step(cut, level + 0.02);
			lit = there; hole = 1.0 - there; tone = mix(glass_b.rgb, glass_a.rgb, vary * 0.75);
		}
	} else {
		float k = level * 6.0; float i = mod(pane.y, 6.0);
		float mine = clamp(k - i, 0.0, 1.0);
		float a = abs(atan(p.x, p.y)) / (PI * 0.5) * 6.0 - i;
		lit = clamp((mine - a) * 40.0, 0.0, 1.0) * step(0.001, mine);
		tone = mix(glass_b.rgb, glass_a.rgb, clamp(pane.x < 0.5 ? 0.2 + 0.4 * vary : 0.75 + 0.3 * vary, 0.0, 1.0));
		if (pane.x > 1.5) { lit = clamp(level * 8.0, 0.0, 1.0); tone = glass_a.rgb; }
	}
	vec3 grey = vec3(dot(tone, vec3(0.3, 0.5, 0.2)));
	tone = mix(tone, mix(grey, vec3(0.75, 0.2, 0.14), 0.55) * 0.9, dull);
	// The glass: streaky, brighter in its middle, darker against the lead, light moving slowly behind it.
	float streak = noise(p * vec2(0.09, 0.2) + pane.y * 3.0) * 0.6 + noise(p * vec2(0.3, 0.12) + 5.0) * 0.4;
	float in_pane = smoothstep(0.0, 9.0, lead);
	float move = 0.5 + 0.5 * sin(p.x * 0.035 + p.y * 0.05 - now * 1.3 + 2.0 * noise(p * 0.03 + now * 0.2));
	vec3 on = tone * (0.62 + 0.5 * streak + 0.28 * move) * mix(0.62, 1.1, in_pane) + vec3(1.0, 0.92, 0.75) * in_pane * in_pane * (0.1 + 0.2 * move * streak) * (1.0 - dull);
	on *= 1.0 + 0.28 * full;
	vec3 off = tone * (0.1 + 0.09 * streak) + vec3(0.03, 0.028, 0.04);
	// a dull reflection of the sky, on every pane at its own slant
	float sl = smoothstep(0.25, 0.0, abs(fract((p.x + p.y * 0.6) * 0.011 + vary) - 0.5) - 0.06);
	off += vec3(0.1, 0.11, 0.14) * sl; on += vec3(0.07) * sl;
	vec3 c = mix(off, on, lit); float alpha = mix(0.86, 1.0, lit);
	if (hole > 0.5) {   // smashed out: jagged teeth left in the lead, night behind
		float jag = 1.2 + 7.0 * pow(noise(p * 0.32 + pane.y), 1.5) + 3.0 * hash(floor(p * 0.22));
		float tooth = clamp((jag - lead) / px + 0.5, 0.0, 1.0);
		c = mix(vec3(0.03, 0.012, 0.025), tone * 0.42 + 0.1, tooth); alpha = mix(0.62, 1.0, tooth);
		c += vec3(0.5, 0.4, 0.4) * smoothstep(px * 1.6, 0.0, abs(jag - lead)) * 0.5;
	}
	if (hurt > 0.0 && kind == 1) {   // struck: cracks run through what is left
		vec2 q = p - vec2(12.0, 88.0); float a = atan(q.y, q.x); float r = length(q);
		float ray = abs(fract(a / TAU * 9.0 + 0.35 * noise(vec2(r * 0.08, 1.0))) - 0.5) * r * TAU / 9.0;
		float ring = abs(r - 26.0 - 7.0 * sin(a * 4.0)) + abs(r - 52.0 - 8.0 * sin(a * 5.0 + 1.0)) * 0.0;
		float ck = max(smoothstep(1.7, 0.4, ray) * step(4.0, r), smoothstep(1.4, 0.3, ring));
		c = mix(c, vec3(1.0, 0.95, 0.9), ck * hurt * 0.95); c += tone * hurt * 0.35 * exp(-r * 0.03);
	}
	// lead
	float lw = 1.9; float lh = clamp(lead / lw, 0.0, 1.0);
	float lc = clamp((lw - lead) / px + 0.5, 0.0, 1.0);
	vec3 N = normalize(vec3(gl * lh * 0.9, 0.7));
	vec3 metal = mix(vec3(0.16, 0.15, 0.18), frame_b.rgb, 0.35);
	vec3 lead_c = metal * (0.35 + 0.95 * max(dot(N, L), 0.0)) + vec3(0.4) * pow(max(dot(N, normalize(L + vec3(0, 0, 1))), 0.0), 24.0);
	lead_c += tone * lit * 0.28;   // (light creeping round the edge)
	c = mix(c, lead_c, lc); alpha = mix(alpha, 1.0, lc);
	// frame
	float fd = outer + fw; float fc = clamp(fd / px + 0.5, 0.0, 1.0);
	float across = clamp(fd / fw, 0.0, 1.0) * 2.0 - 1.0;
	N = normalize(vec3(go * across, 0.55));
	float along = kind == 1 ? p.y : atan(p.x, p.y) * 98.0;
	vec3 fb = mix(frame_a.rgb, frame_b.rgb, clamp(0.5 + pp.y / 200.0 + (kind == 1 ? 0.5 : (kind == 2 ? 0.3 : 0.0)), 0.0, 1.0));
	float bead = evil ? 1.0 : 0.82 + 0.25 * smoothstep(0.1, 0.5, abs(fract(along / 10.263) - 0.5));
	float sp = max(dot(N, normalize(L + vec3(0, 0, 1))), 0.0);
	vec3 frame_c = fb * bead * (0.25 + 0.9 * max(dot(N, L), 0.0)) + mix(fb, vec3(1.0), 0.5) * pow(sp, 26.0) * 0.65 + fb * 0.35 * max(dot(N.xy, vec2(0.6, 0.75)), 0.0);
	c = mix(c, frame_c, fc); alpha = mix(alpha, 1.0, fc);
	float cov = clamp(0.5 - outer / px, 0.0, 1.0);
	vec4 col = vec4(c * alpha * cov, alpha * cov);
	// an ink line round it, a soft shadow, and light when it blazes
	float ink = clamp(0.5 - (outer - 2.6) / px, 0.0, 1.0);
	col += vec4(vec3(0.03, 0.02, 0.035) * ink, ink) * (1.0 - col.a);
	float o = max(outer, 0.0);
	float glow = (0.12 * level + 0.75 * full) * (1.0 - dull) * exp(-o * 0.16) * smoothstep(26.0, 14.0, o);
	float sh = 0.4 * exp(-o * 0.2) * smoothstep(26.0, 14.0, o);
	vec3 gcol = kind == 0 ? mix(glass_a.rgb, glass_b.rgb, 0.4) : mix(glass_a.rgb, vec3(1.0, 0.82, 0.3), kind == 1 ? full : 0.0);   // (extra health: gold)
	col += vec4(gcol * glow, max(glow * 0.5, sh)) * (1.0 - col.a);
	COLOR = col * COLOR.a;
}
"""
static var _shader: Shader
var view := Rect2(-125, -125, 250, 250)
var _mat: ShaderMaterial
var _last := {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	_mat = ShaderMaterial.new()
	_mat.shader = _shader
	material = _mat


func setup(kind: int, evil: bool, a: Color, b: Color, back: Color) -> void:
	view = [Rect2(-125, -125, 250, 250), Rect2(-78, -226, 156, 252), Rect2(-156, -152, 312, 178)][kind]
	put("kind", kind)
	put("evil", evil)
	put("glass_a", a)
	put("glass_b", b)
	put("back", back)
	put("frame_a", Color(0.6, 0.53, 0.56) if evil else Color(1.0, 0.84, 0.44))
	put("frame_b", Color(0.2, 0.14, 0.17) if evil else Color(0.72, 0.43, 0.13))
	put("view", Vector4(view.position.x, view.position.y, view.size.x, view.size.y))


# Tells the shader a number, only when it moved.
func put(what: String, v) -> void:
	if not _last.has(what) or _last[what] != v:
		_last[what] = v
		_mat.set_shader_parameter(what, v)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)
