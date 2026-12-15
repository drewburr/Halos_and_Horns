# DJ Sqrltail_'s wings (Dec 15; Ted: his gold wings "won't belong on him after update, so please save them for the next
# angel we make, and let's get him some new wings to match as well": the gold ones are kept, loaded by nothing, in
# scripts/tall/archive/gold_shimmer_wings.gd). To go with the House DJ look (black camp shirt with orange records, the spectrum
# Equalizer halo):
#   - a lower, swept-back falcon's wing instead of the Knight's tall rounded one: the wrist low, long narrow primaries
#     fanned out behind to a pointed tip (the third and fourth from the outside the longest), the secondaries hanging in
#     a straight trailing edge, coverts above and beneath, a rounded leading edge;
#   - matte charcoal feathers (soft black, a little warm) going Dutch orange toward every flight feather's tip, a fine
#     orange quill, the coverts charcoal with an orange rim;
#   - a thin LED strip along the leading edge (its rounded tube) and a hairline along each primary's outer edge, in the
#     halo's spectrum: the colour runs along the wing and drifts slowly (one lap every LED_PERIOD seconds), its
#     brightness never changes (nothing flashes); modest glow, under WingMotion.glow_guard's caps anyway.
# Built as the Alchemist's wings are (alchemist_wings.gd: the Pearly-gates Bouncer's structure): span sections
# Arm > Forearm > Hand, which wing_motion.gd turns. Colours are written as seen and converted once at the end.
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")

static var _cache := {}


const WING_ROOT := Vector3(0.088, 1.715, -0.158)   # (just behind his shirt's back, under the shoulder blades)
const WING_SCALE := 1.22
const G_ELBOW := Vector2(0.21, 0.24)
const G_WRIST := Vector2(0.45, 0.47)
const G_HAND := Vector2(0.72, 0.41)
const T_WRIST := 2.0 / 3.0
const LED_PERIOD := 14.0


static func wings(_skin := "") -> Node3D:
	var n := Node3D.new()
	n.name = "Wings"
	var mat := K.material("squirrel_dj_wing", WING_SHADER.replace("$PERIOD", "%.1f" % LED_PERIOD), {})
	for side: float in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.name = "L" if side < 0 else "R"
		wing.position = Vector3(WING_ROOT.x * side, WING_ROOT.y, WING_ROOT.z)
		n.add_child(wing)
		var meshes := _wing_meshes(side)
		var joints := [Vector3.ZERO, _wj(G_ELBOW, side), _wj(G_WRIST, side)]
		var parent: Node3D = wing
		var at := Vector3.ZERO
		for k in 3:
			var sec := Node3D.new()
			sec.name = ["Arm", "Forearm", "Hand"][k]
			sec.position = (joints[k] as Vector3) - at
			at = joints[k]
			parent.add_child(sec)
			var mi := MeshInstance3D.new()
			mi.name = "Feathers"
			mi.mesh = meshes[k]
			mi.material_override = mat
			mi.position = -(joints[k] as Vector3)
			sec.add_child(mi)
			parent = sec
	return n


static func _wj(q: Vector2, side: float) -> Vector3:
	return _wing_warp(Vector3(q.x * side, q.y, 0.0)) * WING_SCALE


# The wing's plane bent back as it goes out (swept), and its lower feathers a little further back still.
static func _wing_warp(p: Vector3) -> Vector3:
	var out := absf(p.x)
	return Vector3(p.x, p.y, p.z - 0.16 * out * out - 0.05 * maxf(-p.y, 0.0) * out)


static func _edge(t: float) -> Vector2:
	var pts := [Vector2.ZERO, G_ELBOW, G_WRIST, G_HAND]
	var f := clampf(t, 0.0, 1.0) * 3.0
	var i := mini(int(f), 2)
	var s := f - i
	var p0: Vector2 = pts[i - 1] if i > 0 else (pts[0] as Vector2) * 2.0 - pts[1]
	var p1: Vector2 = pts[i]
	var p2: Vector2 = pts[i + 1]
	var p3: Vector2 = pts[i + 2] if i + 2 < 4 else (pts[3] as Vector2) * 2.0 - pts[2]
	return 0.5 * (2.0 * p1 + (p2 - p0) * s + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * s * s + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * s * s * s)


static func _edge_dn(t: float) -> Vector2:
	var tg := (_edge(minf(t + 0.01, 1.0)) - _edge(maxf(t - 0.01, 0.0))).normalized()
	var dn := Vector2(tg.y, -tg.x)
	return dn if dn.y <= 0.0 else -dn


# The flight feathers' direction (radians in the wing's plane, -PI/2 straight down): the secondaries hang down and a
# little back, the primaries sweep out behind toward the tip.
static func _dir_a(t: float) -> float:
	if t < T_WRIST:
		return lerpf(-1.58, -1.4, t / T_WRIST)
	return lerpf(-1.4, -0.32, pow((t - T_WRIST) / (1.0 - T_WRIST), 0.9))


static func _sec(t: float) -> int:
	return 0 if t < 1.0 / 3.0 else (1 if t < T_WRIST else 2)


static func _thick(t: float) -> float:
	return 0.6 * lerpf(1.0, 0.5, smoothstep(0.5, 1.0, t))


static func _stagger(t: float, face: float) -> float:
	return (-0.006 + 0.008 * t) * face


static var _edge_pts := PackedVector2Array()


# [closeness to the leading edge (0..1), depth into the wing from it (0..1)] at a point in the wing's plane.
static func _fields(q: Vector2) -> Vector2:
	if _edge_pts.is_empty():
		for i in 61:
			_edge_pts.append(_edge(float(i) / 60.0))
	var d := INF
	for i in 60:
		var a := _edge_pts[i]
		var ab := _edge_pts[i + 1] - a
		var h := clampf((q - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		d = minf(d, q.distance_to(a + ab * h))
	return Vector2(1.0 - smoothstep(0.015, 0.13, d), smoothstep(0.02, 0.7, d))


# One feather: UV = (across -1..1, along 0..1), UV2 = (seed, length), COLOR = (place along the wing, near the edge,
# depth in the wing, 1), part = kind (0 primary, 1 secondary, 2 covert, 3 the leading edge).
static func _vane(b, side: float, root: Vector2, dir: Vector2, len: float, hw: float, outer: float, z: float, shape: int,
		kind: float, seed: float, pos: float, us: Array, vs: Array, cup: float, drop: float, curve := 0.0, em := 0.0) -> void:
	b.group()
	var perp := Vector2(-dir.y, dir.x)
	var idx := []
	for u: float in us:
		var w: float
		if shape == 0:
			# a primary: narrow, its outer vane cut back (emarginated) toward a pointed tip
			w = hw * (0.5 + 0.5 * smoothstep(0.0, 0.16, u)) * (1.0 - 0.34 * em * smoothstep(0.4, 0.7, u))
			w *= sqrt(maxf(0.0, 1.0 - pow(maxf(u - 0.62, 0.0) / 0.38, 2.0))) * (1.0 - 0.25 * smoothstep(0.7, 1.0, u))
		elif shape == 1:
			w = hw * (0.55 + 0.45 * smoothstep(0.0, 0.14, u))
			w *= sqrt(maxf(0.0, 1.0 - pow(maxf(u - 0.78, 0.0) / 0.22, 2.0)))
		else:
			w = hw * (0.62 + 0.38 * smoothstep(0.0, 0.3, u))
			w *= sqrt(maxf(0.0, 1.0 - pow(maxf(u - 0.5, 0.0) / 0.5, 2.0)))
		var c := root + dir * len * u - perp * len * curve * u * u
		var row := []
		for v: float in vs:
			var q: Vector2 = c + perp * w * v * (outer if v > 0.0 else 1.0)
			var zz := z - cup * len * (1.0 - v * v) + drop * pow(u, 1.5)
			var f := _fields(q)
			b.paint(Color(pos, f.x, f.y, 1.0), kind)
			row.append(b.add(_wing_warp(Vector3(q.x * side, q.y, zz)) * WING_SCALE, Vector2(v, u), Vector2(seed, len)))
		idx.append(row)
	for i in us.size() - 1:
		for j in vs.size() - 1:
			b.tri(idx[i][j], idx[i][j + 1], idx[i + 1][j + 1], Vector3.FORWARD)
			b.tri(idx[i][j], idx[i + 1][j + 1], idx[i + 1][j], Vector3.FORWARD)


const US_PRIMARY := [0.0, 0.12, 0.28, 0.44, 0.58, 0.7, 0.8, 0.88, 0.94, 0.98, 1.0]
const US_SECONDARY := [0.0, 0.22, 0.44, 0.64, 0.8, 0.9, 0.96, 1.0]
const US_COVERT := [0.0, 0.55, 0.86, 1.0]
const VS_FLIGHT := [-1.0, -0.3, 0.3, 1.0]
const VS_COVERT := [-1.0, 0.0, 1.0]


static func _wing_meshes(side: float) -> Array:
	var key := "wing_%d" % int(side)
	if _cache.has(key):
		return _cache[key]
	var bags := [K.Bag.new(), K.Bag.new(), K.Bag.new()]
	for bg in bags:
		bg.use(["chest"])
	# ---- primaries: ten from the hand, fanned out behind; the third and fourth from the outside longest (a pointed tip)
	for i in 10:
		var s := float(i) / 9.0
		var t := lerpf(T_WRIST + 0.01, 0.985, s)
		var root := _edge(t) + _edge_dn(t) * 0.02
		var a := lerpf(-1.36, -0.3, pow(s, 0.9))
		var len := lerpf(0.48, 0.86, smoothstep(0.0, 0.75, s)) - 0.16 * smoothstep(0.75, 1.0, s)
		var z := (0.001 + 0.007 * s) * _thick(t)
		_vane(bags[2], side, root, Vector2(cos(a), sin(a)), len, 0.04, 0.45, z, 0, 0.0, K.hash1(i + 0.5), s, US_PRIMARY, VS_FLIGHT,
				0.008, 0.04 * len * _thick(t), 0.05, smoothstep(0.5, 1.0, s))
	# ---- secondaries and tertials: a straight trailing edge
	for i in 19:
		var f := float(i) / 18.0
		var t := lerpf(T_WRIST - 0.015, 0.025, f)
		var root := _edge(t) + _edge_dn(t) * 0.042
		var a := _dir_a(t)
		var len := lerpf(0.42, 0.4, smoothstep(0.0, 0.6, f)) + 0.06 * smoothstep(0.75, 1.0, f)
		var out := smoothstep(0.06, 0.3, root.x)
		var z := (-0.002 + _stagger(t, 1.0)) * _thick(t)
		_vane(bags[_sec(t)], side, root, Vector2(cos(a), sin(a)), len, 0.048, 0.78, z, 1, 1.0, K.hash1(i + 20.5), f,
				US_SECONDARY, VS_FLIGHT, 0.006, 0.03 * len * out, 0.012)
	# ---- coverts, above (face 1) and beneath (face -1)
	for face: float in [1.0, -1.0]:
		var rows := [
			["greater", 0.1, 0.19, 0.034, 19, 0.01, T_WRIST - 0.01, 0.013],
			["primary", 0.045, 0.2, 0.026, 10, T_WRIST + 0.005, 0.97, 0.016],
			["median", 0.068, 0.12, 0.03, 17, 0.0, T_WRIST - 0.02, 0.021],
			["lesser", 0.036, 0.08, 0.027, 16, 0.0, T_WRIST - 0.02, 0.029],
			["marginal", 0.012, 0.055, 0.021, 24, 0.0, 0.975, 0.037],
		]
		for r: Array in rows:
			if face < 0.0 and r[0] == "median":
				continue
			var cnt: int = r[4]
			for i in cnt:
				var t := lerpf(float(r[5]), float(r[6]), (float(i) + 0.5) / cnt)
				var dn := _edge_dn(t)
				var root := _edge(t) + dn * float(r[1])
				var a := _dir_a(t) + (0.12 if r[0] == "marginal" else 0.0)
				var len: float = float(r[2]) * lerpf(1.0, 0.8, smoothstep(T_WRIST, 1.0, t))
				var z := (-float(r[7]) * face + _stagger(t, face)) * _thick(t)
				_vane(bags[_sec(t)], side, root, Vector2(cos(a), sin(a)), len, float(r[3]), 0.9, z, 2, 2.0,
						K.hash1(i * 7.3 + float(r[1]) * 131.0 + face), t, US_COVERT, VS_COVERT, 0.008 * face, 0.002 * face)
		# (the alula: three small feathers at the wrist)
		for i in 3:
			var t := T_WRIST + 0.01
			var a := -0.18 - 0.12 * i
			_vane(bags[2], side, _edge(t) + _edge_dn(t) * (0.006 + 0.006 * i), Vector2(cos(a), sin(a)), 0.075 - 0.012 * i, 0.014,
					0.6, (-0.05 * face - 0.002 * i * face) * _thick(t), 2, 2.0, K.hash1(i + 40.0 + face), t, US_COVERT, VS_COVERT,
					0.01 * face, 0.002 * face)
	_edge_tube(bags, side)
	var out := []
	for bg in bags:
		out.append(bg.commit_rigid())
	_cache[key] = out
	return out


# The leading edge: a rounded tube along it, one per span section (kind 3). COLOR.a: 1 on its top, 0 beneath.
static func _edge_tube(bags: Array, side: float) -> void:
	var sides := 8
	var n := 8
	for k in 3:
		var b = bags[k]
		b.group()
		var ids := []
		var cens := []
		for i in n:
			var t := (float(k) + float(i) / (n - 1)) / 3.0
			var e := _edge(t)
			var dn := _edge_dn(t)
			var endk := sqrt(1.0 - smoothstep(0.9, 1.0, t))
			var aw := 0.02 * lerpf(1.0, 0.6, smoothstep(0.5, 1.0, t)) * endk
			var az := 0.045 * _thick(t) * endk
			var cen := e + dn * 0.012
			var row := []
			for j in sides:
				var ph := TAU * j / sides
				var q := cen + dn * aw * cos(ph)
				var f := _fields(q)
				b.paint(Color(t, f.x, f.y, smoothstep(0.35, -0.35, sin(ph))), 3.0)
				row.append(b.add(_wing_warp(Vector3(q.x * side, q.y, az * sin(ph))) * WING_SCALE, Vector2(float(j) / sides, t),
						Vector2(0.37 + 0.1 * k, 0.1)))
			ids.append(row)
			cens.append(_wing_warp(Vector3(cen.x * side, cen.y, 0.0)) * WING_SCALE)
		for i in n - 1:
			for j in sides:
				var j2 := (j + 1) % sides
				var o: Vector3 = (b.v[ids[i][j]] as Vector3) - (cens[i] as Vector3)
				b.tri(ids[i][j], ids[i][j2], ids[i + 1][j2], o)
				b.tri(ids[i][j], ids[i + 1][j2], ids[i + 1][j], o)


# Charcoal feathers going Dutch orange toward the flight feathers' tips; the coverts charcoal with an orange rim; the
# leading edge's LED strip and a hairline on each primary's outer edge in the spectrum (the Prismatic pair's rainbow,
# hue(h)), running along the wing and drifting one lap every $PERIOD s at a steady brightness. Integer hashes only.
const WING_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
varying float kind;
varying vec2 sl;
varying vec4 vc;

const vec3 CHAR = vec3(0.115, 0.105, 0.115);
const vec3 CHAR_HI = vec3(0.2, 0.185, 0.19);
const vec3 ORANGE = vec3(1.0, 0.478, 0.078);
const vec3 ORANGE_DEEP = vec3(0.78, 0.29, 0.03);

void vertex() {
	kind = CUSTOM0.w;
	sl = UV2;
	vc = COLOR;
}

uint ih(uint x) { x ^= x >> 16u; x *= 2146121005u; x ^= x >> 15u; x *= 2221713035u; x ^= x >> 16u; return x; }
float hs(float n) { return float(ih(uint(int(floor(n * 1000.0)) + 50000)) & 16777215u) / 16777215.0; }
vec3 hue(float h) { return clamp(abs(fract(h + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); }
vec3 spectrum(float t) { return hue(t * 0.8); }

void fragment() {
	float v = UV.x;
	float u = UV.y;
	float seed = sl.x;
	float len = sl.y;
	float pos = vc.r;
	float deep = vc.b;
	vec3 nv = normalize(NORMAL);
	float facing = clamp(abs(dot(nv, VIEW)), 0.0, 1.0);
	float drift = fract(TIME / $PERIOD);
	vec3 col = CHAR;
	vec3 emit = vec3(0.0);
	float av = abs(v);
	if (kind < 2.5) {
		// charcoal, warming to Dutch orange over a flight feather's outer part (more on the primaries, deeper in the wing)
		float o = smoothstep(kind < 0.5 ? 0.42 : 0.55, 0.95, u + 0.1 * deep);
		if (kind > 1.5) { o = 0.0; }
		col = mix(CHAR, mix(ORANGE_DEEP, ORANGE, smoothstep(0.6, 1.0, u)), o);
		float ph = (u * len - av * 0.025) * 650.0;
		float barbs = 0.5 + 0.5 * sin(ph + seed * 40.0);
		barbs = mix(barbs, 0.5, smoothstep(0.2, 0.7, fwidth(ph) / 6.2832));
		col *= 0.93 + 0.1 * barbs;
		// the quill: a fine orange line fading toward the tip
		float rw = mix(0.03, 0.008, u);
		float rl = (1.0 - smoothstep(rw, rw + 2.0 * fwidth(v), av)) * (1.0 - smoothstep(0.7, 0.95, u));
		col = mix(col, ORANGE * 0.85, rl * 0.55 * (1.0 - o));
		if (kind > 1.5) {
			// a covert's rounded rim, orange
			col = mix(col, ORANGE_DEEP, smoothstep(0.78, 0.95, max(av, smoothstep(0.75, 1.0, u))) * 0.55);
		}
		if (kind < 0.5) {
			// a primary's outer edge: a hairline of LED light, its colour by its place along the wing
			float e = smoothstep(0.84, 0.95, v) * smoothstep(0.1, 0.25, u) * (1.0 - smoothstep(0.85, 0.97, u));
			e *= 1.0 - smoothstep(0.3, 0.8, fwidth(v) * 6.0);
			vec3 led = spectrum(fract(pos * 0.55 + u * 0.2 - drift));
			col = mix(col, led, e * 0.85);
			emit += led * e * 0.55;
		}
		col *= 1.0 - 0.12 * (1.0 - smoothstep(0.0, 0.45, u));
		col *= 0.96 + 0.06 * hs(seed * 29.0);
	} else {
		// the leading edge: charcoal, its top carrying the LED strip (along the edge, UV.y), its underside dark
		float t = u;
		vec3 led = spectrum(fract(t * 0.9 - drift));
		float strip = smoothstep(0.35, 0.75, vc.a) * smoothstep(0.98, 0.9, t);
		col = mix(CHAR_HI, led, strip * 0.9);
		emit += led * strip * 0.6;
	}
	if (!FRONT_FACING) { col *= 0.85; }
	// matte feathers with a faint sheen toward glancing angles
	col += CHAR_HI * pow(1.0 - facing, 3.0) * 0.35;
	ALBEDO = pow(clamp(col, 0.0, 1.0), vec3(2.2));
	ROUGHNESS = 0.72;
	SPECULAR = 0.3;
	METALLIC = 0.0;
	EMISSION = pow(clamp(emit, 0.0, 1.0), vec3(2.2));
	BACKLIGHT = vec3(0.18, 0.09, 0.03);
}
"""
