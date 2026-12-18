# The Skunk Diva's props (Dec 17 rebuild, from scratch, to the owner's picture): her huge striped tail with teal smoke
# curling off it, the iron lantern of teal ghost fire on its chain in her right hand, the teal flame wreathing her left
# hand, and her crown (teal crescent horns carved with glowing runes). See skunk_demon.gd's header for the whole set.
#
# Model space at rest (tall_kit.gd): +Z her front, +X her LEFT (her right side is -X), the T-pose.
#   - The tail (rebuilt from scratch Dec 18): a round, soft plume rising behind her left side in an S, its surface soft
#     overlapping clumps, fine locks lying along its outline and a splayed brush at the tip; black with two clean white
#     stripes along it (see "the tail" below). Skinned to the Sway helper bones (written with the stand-ins
#     kneeIK.l/.r, elbowIK.l/.r, remapped by skunk_demon.gd's Sway.remapped). Its fur is skunk_fur.gd's, lying along it.
#   - Ghost fire and smoke (GHOST_SHADER): ribbons whose vertices all sit on one anchor point; the shader stands each
#     up in WORLD up from its anchor, turned to the camera, and draws a teal tongue of fire or a drifting wisp of
#     smoke on it. No particles, no instance uniforms, no lights (emission). Shadows off.
#   - The lantern hangs on its chain from her right fist (a rigid piece on hand.r) but the shader swings it about the
#     grip so it always hangs DOWN, whatever her hand is doing (a gentle sway on top). Its panes show the flickering
#     ghost fire inside (drawn on the glass), smoke rises off its roof.
#   - The horns are built in a unit frame (origin the top middle of the head, one unit its half-width) so crown()
#     can seat them on any head the hull describes.
# Colours are written as seen and turned linear once in the shaders. Integer-hash noise only.
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const SF = preload("res://scripts/tall/skunk_fur.gd")

static var _cache := {}

# ghost fire (as seen)
const FIRE_CORE := "#e9fffc"
const FIRE_BODY := "#3ce6d6"
const FIRE_TIP := "#0c6f92"
const SMOKE := "#58e3d6"
# the lantern
const IRON := "#2c2b31"
const GLASS := "#1d8f93"
const GLASS_GLOW := "#2fe3d3"
# the horns
const HORN := "#1f6a7e"
const HORN_DARK := "#0a2633"
const RUNE := "#8afff2"

# the Sway stand-in bones (tail0..3)
const STANDIN := ["kneeIK.l", "kneeIK.r", "elbowIK.l", "elbowIK.r"]


# ================================================================ the pieces

static func put_upper(sk: Skeleton3D) -> void:
	var att := K.hang(sk, "hand.r", "SkunkDemon_Lantern", _lantern_mesh(), _lantern_mat())
	var lm := att.get_child(0) as MeshInstance3D
	lm.extra_cull_margin = 0.8   # (the shader swings it about the grip)
	var fire := MeshInstance3D.new()
	fire.name = "SkunkDemon_LanternSmoke"
	fire.mesh = _lantern_smoke_mesh()
	fire.material_override = _ghost_mat(true)
	fire.transform = K.space("hand.r")
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fire.extra_cull_margin = 1.0
	att.add_child(fire)
	var hf := K.put(sk, "SkunkDemon_HandFlame", _hand_flame_mesh(), _ghost_mat(false))
	hf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hf.extra_cull_margin = 0.6


static func put_lower(sk: Skeleton3D, have_sway: bool) -> void:
	var SD = load("res://scripts/tall/skunk_demon.gd")
	K.put(sk, "SkunkDemon_Tail", SD.Sway.remapped(_tail_mesh(), sk, have_sway), _tail_mat())
	var w := K.put(sk, "SkunkDemon_TailSmoke", SD.Sway.remapped(_tail_smoke_mesh(), sk, have_sway), _ghost_mat(false))
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.extra_cull_margin = 1.0


# The Sway bones' pivots (model space at rest), one per skunk.tail0..3: the root, the low bend, the rise, the plume.
static func tail_pivots() -> Array:
	var sp := _spine()
	var pts: Array = sp[0]
	var out := [K.at("hips") + Vector3(0, -0.05, -0.12)]
	for k in range(1, 4):
		out.append(pts[int(round(float(T_P[k]) * (TAIL_N - 1)))])
	return out


# ================================================================ the tail (Dec 18: rebuilt from scratch)
#
# The picture: a soft, fluffy plume rising behind her left side in an S, black with clean white stripes running along
# it, fanning out at the tip. So:
#   - its spine lies in one upright plane behind her (z about -0.34): out of the small of her back, down and out to
#     her left to a low bend at her seat, up past her waist leaning in a little, out again over her shoulder, and over
#     at the top into a drooping, fanned tip;
#   - it is ROUND in section, never flattened; its surface is many soft overlapping clumps of fur (smooth 3D value noise
#     stretched along the tail, so they are long, rounded and set at random: no rows, no rings, no scales);
#   - the stripes are measured straight across the tail as seen from in front or behind (cos of the angle round it):
#     black at the outline, a white band, a black middle, a white band, black at the other outline. The same from in
#     front and from behind. Black at the root;
#   - its outline is broken by short, broad, soft locks lying almost flat along it (most at the outline, where they
#     show); the tip flares and rounds off under more of them, fanning out at the two edges in the tail's plane;
#   - never bigger than her body: about 0.33 across at its fullest (0.42 with the locks), 1.15 from the low bend to the
#     top. Under 9k triangles.
# Skinned to the Sway helper bones (the stand-ins in STANDIN, remapped by skunk_demon.gd's Sway.remapped).

const TAIL_PTS := [
	Vector3(0.0, 1.03, -0.09),
	Vector3(0.06, 0.95, -0.17),
	Vector3(0.18, 0.87, -0.25),
	Vector3(0.33, 0.845, -0.3),
	Vector3(0.46, 0.91, -0.33),
	Vector3(0.53, 1.07, -0.34),
	Vector3(0.53, 1.28, -0.345),
	Vector3(0.5, 1.48, -0.35),
	Vector3(0.51, 1.67, -0.35),
	Vector3(0.58, 1.84, -0.35),
	Vector3(0.69, 1.95, -0.37),
	Vector3(0.81, 1.985, -0.4),
	Vector3(0.9, 1.93, -0.44),
]
# [t along, radius]: slim at the root, a full round plume from the rise up, closing into the brush at the tip
const TAIL_R := [[0.0, 0.038], [0.06, 0.052], [0.15, 0.074], [0.3, 0.105], [0.5, 0.13], [0.7, 0.147], [0.84, 0.164],
		[0.91, 0.167], [0.96, 0.133], [0.99, 0.065], [1.0, 0.02]]
const TAIL_N := 60
const TAIL_SIDES := 30
# where each Sway bone takes over (t along the spine)
const T_P := [0.0, 0.2, 0.46, 0.72]
# fine locks along the outline, and the brush at the tip
const FRINGE := 66
const BRUSH := 22
const LOCK_RINGS := 5
const LOCK_SIDES := 6


static func _spine() -> Array:
	if _cache.has("spine"):
		return _cache["spine"]
	var raw := K.spline(TAIL_PTS, 240)
	var acc := [0.0]
	for i in range(1, raw.size()):
		acc.append(float(acc[i - 1]) + (raw[i] as Vector3).distance_to(raw[i - 1]))
	var total: float = acc[acc.size() - 1]
	var pts := []
	var k := 0
	for i in TAIL_N:
		var want := total * float(i) / (TAIL_N - 1)
		while k < raw.size() - 2 and float(acc[k + 1]) < want:
			k += 1
		var f := (want - float(acc[k])) / maxf(float(acc[k + 1]) - float(acc[k]), 1e-6)
		pts.append((raw[k] as Vector3).lerp(raw[k + 1], clampf(f, 0.0, 1.0)))
	var tans := []
	for i in TAIL_N:
		tans.append(((pts[mini(i + 1, TAIL_N - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized())
	_cache["spine"] = [pts, tans]
	return _cache["spine"]


# The frame round the spine: [side (in the tail's plane, across it), out (toward her back/front: +Z as near as the
# tail allows)]. A point round the tail at angle th is side * cos(th) + out * sin(th).
static func _frame(tg: Vector3) -> Array:
	var o := (Vector3.BACK - tg * tg.z).normalized()
	return [tg.cross(o).normalized(), o]


# The spine point, tangent and frame nearest t.
static func _at(t: float) -> Array:
	var sp := _spine()
	var i := clampi(int(round(t * (TAIL_N - 1))), 0, TAIL_N - 1)
	var tg: Vector3 = sp[1][i]
	var fr := _frame(tg)
	return [sp[0][i], tg, fr[0], fr[1]]


# How white the fur is at t along the tail, `x` straight across it as seen from in front or behind (-1..1, the
# outline at +-1): black outline, white band, black middle, white band, black outline. Black at the root.
static func _stripe(t: float, x: float) -> float:
	var a := absf(x)
	# (the bands widen a little up the plume: narrow white lines low down, broad up at the top, as in the picture)
	var i0 := lerpf(0.5, 0.36, smoothstep(0.2, 0.85, t))
	var o0 := lerpf(0.74, 0.82, smoothstep(0.2, 0.85, t))
	var w := smoothstep(i0 - 0.05, i0 + 0.05, a) * (1.0 - smoothstep(o0 - 0.05, o0 + 0.05, a))
	# (black again over the last of the rounded end: seen from the side the bands met at its pole like a pinwheel)
	return w * smoothstep(0.07, 0.17, t) * (1.0 - smoothstep(0.955, 0.99, t))


# Smooth 3D value noise, 0..1 (deterministic: every screen builds the same tail).
static func _vn3(p: Vector3) -> float:
	var i := p.floor()
	var f := p - i
	f = f * f * (Vector3(3, 3, 3) - 2.0 * f)
	var h := func(x: float, y: float, z: float) -> float: return K.hash1(x + y * 57.0 + z * 113.0)
	var a: float = lerpf(h.call(i.x, i.y, i.z), h.call(i.x + 1, i.y, i.z), f.x)
	var b: float = lerpf(h.call(i.x, i.y + 1, i.z), h.call(i.x + 1, i.y + 1, i.z), f.x)
	var c: float = lerpf(h.call(i.x, i.y, i.z + 1), h.call(i.x + 1, i.y, i.z + 1), f.x)
	var d: float = lerpf(h.call(i.x, i.y + 1, i.z + 1), h.call(i.x + 1, i.y + 1, i.z + 1), f.x)
	return lerpf(lerpf(a, b, f.y), lerpf(c, d, f.y), f.z)


# The soft clumps on the surface at (t, th): 0..1. Long along the tail (about 0.12), about seven round it, two sizes.
static func _clumps(t: float, th: float) -> float:
	var q := Vector3(cos(th) * 0.95, sin(th) * 0.95, t * 14.0 + sin(th * 2.0 + t * 9.0) * 0.25)
	var n := _vn3(q) * 0.7 + _vn3(q * 2.1 + Vector3(5.2, 1.3, 7.7)) * 0.3
	return smoothstep(0.25, 0.8, n)


# The weights for a point t along the tail: [hips, tail0..3].
static func _tail_w(t: float) -> Array:
	var ws := []
	for k in 4:
		var lo := 1.0 if k == 0 else smoothstep(float(T_P[k]) - 0.07, float(T_P[k]) + 0.07, t)
		var hi := 0.0 if k == 3 else smoothstep(float(T_P[k + 1]) - 0.07, float(T_P[k + 1]) + 0.07, t)
		ws.append(maxf(lo - hi, 0.0))
	var h := 1.0 - smoothstep(0.0, 0.07, t)
	var out := [h]
	for k in 4:
		out.append(float(ws[k]) * (1.0 - h))
	return out


static func _tail_mesh() -> ArrayMesh:
	if _cache.has("plume"):
		return _cache["plume"]
	var sp := _spine()
	var pts: Array = sp[0]
	var tans: Array = sp[1]
	var b := K.Bag.new()
	b.use(["hips"])
	var vt := PackedFloat32Array()        # t along the tail (the skin weights)
	var vf := PackedVector3Array()        # which way the fur lies
	var vc := PackedColorArray()          # r white, g fluff, b how exposed (dark down between clumps)
	# ---- the plume: one round tube, its surface soft clumps
	var rings := []
	var rc := []
	for i in TAIL_N:
		var t := float(i) / (TAIL_N - 1)
		var fr := _frame(tans[i])
		var R := K.curve(TAIL_R, t)
		var ring := []
		var cols := []
		for j in TAIL_SIDES:
			var th := TAU * j / TAIL_SIDES
			var cl := _clumps(t, th)
			var e: Vector3 = (fr[0] as Vector3) * cos(th) + (fr[1] as Vector3) * sin(th)
			# (clumps stand out up to a fifth of the radius; none at the root, which goes into her)
			ring.append((pts[i] as Vector3) + e * R * (0.92 + 0.3 * cl * smoothstep(0.03, 0.12, t)))
			cols.append(Color(_stripe(t, cos(th)), 1.0, lerpf(0.55, 1.0, cl), 1.0))
		rings.append(ring)
		rc.append(cols)
	b.group()
	var base := b.v.size()
	b.tube(rings, true)
	for k in range(base, b.v.size()):
		var q := k - base
		var i := q / TAIL_SIDES
		var j := q % TAIL_SIDES
		var cc := Color(0.0, 1.0, 0.6, 1.0)
		if q >= TAIL_N * TAIL_SIDES:
			i = 0 if q == TAIL_N * TAIL_SIDES else TAIL_N - 1
		else:
			cc = rc[i][j]
		vt.append(float(i) / (TAIL_N - 1))
		vf.append(tans[i])
		vc.append(cc)
	# ---- short, broad, soft locks lying along the outline (most at the two edges seen from in front, a few anywhere).
	# Each FOLLOWS the tail's curve (a straight lock left the outside of every bend as a point) and rises off it only a
	# little toward its end: a soft, broken outline, never spikes.
	for k in FRINGE:
		var t := lerpf(0.12, 0.88, (float(k) + K.hash1(k * 3.1)) / FRINGE)
		var th := _band_th(0 if k % 3 != 2 else 1, k)
		var R := K.curve(TAIL_R, t)
		_lock(b, vt, vf, vc, t, R * lerpf(0.7, 1.15, K.hash1(k * 9.7)), th, 0.86, 1.14, 0.0, R * 0.42, 0.55)
	# ---- the fanned tip: the plume flares (TAIL_R) and rounds off, and broader soft locks run on past its end, spreading
	# out at the two edges seen from in front (so it fans in the picture's plane); the stripes carry on over them
	for k in BRUSH:
		var t := lerpf(0.8, 0.96, (float(k) + K.hash1(k * 1.7)) / BRUSH)
		var th := _band_th(k % 3, k + 101)
		_lock(b, vt, vf, vc, t, lerpf(0.1, 0.15, K.hash1(k * 4.4)), th, 0.72, 1.18, 0.12, 0.062, 0.65)
	var m := b.commit()
	_cache["plume"] = SF.with_rest_normals(_tail_finish(m, vt, vf, vc))
	return _cache["plume"]


# An angle round the tail in the middle of one colour band, so a lock is the colour all round it (a lock across a
# band's edge read as a tab of white on black): band 0 the black outline, 1 a white band, 2 the black middle; either
# edge, front or back, picked by k.
static func _band_th(band: int, k: int) -> float:
	var x: float = [0.96, 0.62, 0.0][band] * (1.0 if K.hash1(k * 5.3) > 0.5 else -1.0)
	var a := acos(x) + (K.hash1(k * 7.9) - 0.5) * 0.12
	return a if K.hash1(k * 2.1) > 0.5 else -a


# The spine at t (between its samples; past the tip it runs on straight): [point, tangent, side, out].
static func _pt(t: float) -> Array:
	var sp := _spine()
	var pts: Array = sp[0]
	var tans: Array = sp[1]
	var f := clampf(t, 0.0, 1.0) * (TAIL_N - 1)
	var i := mini(int(f), TAIL_N - 2)
	var p: Vector3 = (pts[i] as Vector3).lerp(pts[i + 1], f - i)
	var tg: Vector3 = (tans[i] as Vector3).lerp(tans[i + 1], f - i).normalized()
	if t > 1.0:
		p += (tans[TAIL_N - 1] as Vector3) * (t - 1.0) * _length()
	var fr := _frame(tg)
	return [p, tg, fr[0], fr[1]]


static func _length() -> float:
	if not _cache.has("length"):
		var pts: Array = _spine()[0]
		var L := 0.0
		for i in range(1, pts.size()):
			L += (pts[i] as Vector3).distance_to(pts[i - 1])
		_cache["length"] = L
	return _cache["length"]


# One lock of fur from t along the tail, `len` long, at angle th round it: it rides the surface from r0 to r1 of the
# radius there (rising off it toward its end), turning `splay` of the way from along the tail toward its own side by
# its end (the fan at the tip). Wide across the surface, thin out of it, full most of its length and rounded off at
# the end: a clump of fur, not a spike. Its t at each ring goes to the skin, so it bends with the tail.
static func _lock(b, vt: PackedFloat32Array, vf: PackedVector3Array, vc: PackedColorArray, t: float, len: float,
		th: float, r0: float, r1: float, splay: float, rb: float, ex0: float) -> void:
	var path := []
	var ts := []
	var e0 := Vector3.ZERO
	var R0 := K.curve(TAIL_R, minf(t, 0.95))
	for s in LOCK_RINGS:
		var u := float(s) / (LOCK_RINGS - 1)
		var tt := t + u * len / _length()
		var at := _pt(tt)
		var e: Vector3 = (at[2] as Vector3) * cos(th) + (at[3] as Vector3) * sin(th)
		if s == 0:
			e0 = e
		# (past where the plume rounds off its radius is held at the flare's, so the brush spreads instead of closing)
		var R := maxf(K.curve(TAIL_R, minf(tt, 1.0)), R0 * lerpf(1.0, 0.9, u)) if tt > 0.9 else K.curve(TAIL_R, tt)
		var p: Vector3 = (at[0] as Vector3) + e * R * lerpf(r0, r1, u * u)
		p += e * splay * len * u * u
		path.append(p)
		ts.append(minf(tt, 1.0))
	# (one clean colour a lock: a lock on a band's edge took the fur's broken black/white edge all over and read as a
	# speckled, crumpled patch)
	var white := 1.0 if _stripe(minf(t, 1.0), cos(th)) > 0.5 else 0.0
	b.group()
	var b0: int = b.v.size()
	b.sweep(path, e0, LOCK_SIDES, func(si: int, sj: int) -> Vector2:
		var uu := float(si) / (LOCK_RINGS - 1)
		var rr := rb * sqrt(maxf(1.0 - uu * uu, 0.0)) * (1.0 - 0.3 * uu) + 0.003
		var aa := TAU * sj / LOCK_SIDES
		return Vector2(cos(aa) * rr, sin(aa) * rr * 0.55), true)
	var ring_vs := LOCK_RINGS * LOCK_SIDES
	for q in range(b0, b.v.size()):
		var ql: int = q - b0
		var ri := mini(ql / LOCK_SIDES, LOCK_RINGS - 1) if ql < ring_vs else (0 if ql == ring_vs else LOCK_RINGS - 1)
		vt.append(ts[ri])
		vf.append(((path[mini(ri + 1, LOCK_RINGS - 1)] as Vector3) - (path[maxi(ri - 1, 0)] as Vector3)).normalized())
		vc.append(Color(white, 1.0, lerpf(ex0, 1.0, float(ri) / (LOCK_RINGS - 1)), 1.0))

# Skin weights by t along the tail (the Sway stand-ins), the fur's lie in UV (x, y) and UV2.x (z), its colours.
static func _tail_finish(m: ArrayMesh, vt: PackedFloat32Array, vf: PackedVector3Array, vc: PackedColorArray) -> ArrayMesh:
	var arr := m.surface_get_arrays(0)
	var n: int = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var ids := [K.bone_index("hips")]
	for s in STANDIN:
		ids.append(K.bone_index(s))
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	bones.resize(n * 4)
	weights.resize(n * 4)
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	uv.resize(n)
	uv2.resize(n)
	for i in n:
		var w := _tail_w(vt[i])
		var slot := 0
		for k in 5:
			if float(w[k]) > 0.0005 and slot < 4:
				bones[i * 4 + slot] = ids[k]
				weights[i * 4 + slot] = w[k]
				slot += 1
		var sum := 0.0
		for s in 4:
			sum += weights[i * 4 + s]
		for s in 4:
			weights[i * 4 + s] /= maxf(sum, 1e-6)
		uv[i] = Vector2(vf[i].x, vf[i].y)
		uv2[i] = Vector2(vf[i].z, 0.0)
	arr[Mesh.ARRAY_BONES] = bones
	arr[Mesh.ARRAY_WEIGHTS] = weights
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_COLOR] = vc
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return out


static func _tail_mat() -> ShaderMaterial:
	return K.material("skunk_plume", "shader_type spatial;\nrender_mode diffuse_burley;\n" + SF.UNIFORMS + SF.FUR_GLSL
			+ TAIL_SHADER, SF.params().merged({"smoke_col": Color(SMOKE)}))


# skunk_fur.gd's fur, lying along the tail, fluffy; darker down between the clumps and at the roots of the locks.
const TAIL_SHADER := """
uniform vec3 smoke_col;
varying vec3 rp;
varying vec3 rn;
varying vec4 vcol;
varying vec3 fl;

void vertex() {
	rp = CUSTOM0.xyz;
	rn = CUSTOM1.xyz;
	vcol = COLOR;
	fl = vec3(UV.x, UV.y, UV2.x);
}

void fragment() {
	vec3 n = normalize(rn);
	float h;
	float r;
	vec3 c = skunk_fur(rp, n, normalize(fl + vec3(1e-5)), vcol.r, vcol.g, h, r);
	float ex = clamp(vcol.b, 0.0, 1.0);
	c *= mix(0.62, 1.0, ex);
	vec3 nb = bump(NORMAL, VERTEX, h * 1.4);
	// (where a lock draws to its point the bump has nothing to lean on: keep the plain normal there)
	if (any(isnan(nb)) || any(isinf(nb)) || dot(nb, nb) < 0.5) {
		nb = NORMAL;
	}
	NORMAL = nb;
	ALBEDO = pow(c, vec3(2.2));
	ROUGHNESS = r;
	SPECULAR = 0.3;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	// a cool soft sheen on the black at the edges (fur, not latex)
	ALBEDO += pow(sheen_col, vec3(2.2)) * fres * 0.14 * (1.0 - smoothstep(0.3, 0.7, vcol.r));
	// the ghost smoke's teal catching the fur at the top of the plume
	EMISSION = pow(smoke_col, vec3(2.2)) * fres * 0.025 * smoothstep(1.55, 2.0, rp.y);
}
"""


# ================================================================ ghost fire and smoke (ribbons on anchors)

# A ribbon: every vertex on its anchor; UV x across 0..1, y along 0..1; UV2 its width and length (model units);
# COLOR r seed, g brightness, b 0 fire / 1 smoke, a how wild a fire.
# spec: [anchor, width, length, seed, bright, smoke, wild, segments, weights {bone: w} or {}]
static func _ribbons(specs: Array, skinned: bool) -> ArrayMesh:
	var v := PackedVector3Array()
	var nrm := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var col := PackedColorArray()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var idx := PackedInt32Array()
	for e in specs:
		var segs: int = e[7]
		var b0 := v.size()
		for s in segs + 1:
			for x in 2:
				v.append(e[0])
				nrm.append(Vector3.UP)
				uv.append(Vector2(float(x), float(s) / segs))
				uv2.append(Vector2(e[1], e[2]))
				col.append(Color(e[3], e[4], e[5], e[6]))
				if skinned:
					var w: Dictionary = e[8]
					var k := 0
					for bn in w:
						if k < 4:
							bones.append(K.bone_index(bn))
							weights.append(w[bn])
							k += 1
					while k < 4:
						bones.append(0)
						weights.append(0.0)
						k += 1
		for s in segs:
			var a := b0 + s * 2
			idx.append_array([a, a + 1, a + 3, a, a + 3, a + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nrm
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_INDEX] = idx
	if skinned:
		arr[Mesh.ARRAY_BONES] = bones
		arr[Mesh.ARRAY_WEIGHTS] = weights
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _ghost_mat(pend: bool) -> ShaderMaterial:
	return K.material("skunk_ghost", GHOST_SHADER, {"c_core": Color(FIRE_CORE), "c_body": Color(FIRE_BODY),
		"c_tip": Color(FIRE_TIP), "c_smoke": Color(SMOKE), "pend": pend, "grip": _grip()})


# Teal smoke rising off the top of the plume and out of the brush at its tip (the picture: wisps streaming up off it).
static func _tail_smoke_mesh() -> ArrayMesh:
	if _cache.has("plume_smoke"):
		return _cache["plume_smoke"]
	var specs := []
	var n := 9
	for k in n:
		var t := lerpf(0.6, 1.0, float(k) / (n - 1)) + (K.hash1(k * 2.3) - 0.5) * 0.03
		var at := _at(clampf(t, 0.0, 1.0))
		# (off the upper, outer side of the plume, so a wisp rises into the air and not back through the tail)
		var th := (K.hash1(k * 5.9) - 0.5) * 1.6
		var e: Vector3 = (at[2] as Vector3) * cos(th) + (at[3] as Vector3) * sin(th)
		e = (e + Vector3.UP * maxf(0.5 - e.y, 0.0) * 1.6).normalized()
		var a: Vector3 = (at[0] as Vector3) + e * K.curve(TAIL_R, clampf(t, 0.0, 1.0)) * (1.1 if t < 0.97 else 0.6)
		var big := 1.0 + 0.5 * smoothstep(0.85, 1.0, t)
		var wd := _tail_w(clampf(t, 0.0, 1.0))
		var w := {}
		for q in 5:
			if float(wd[q]) > 0.001:
				w["hips" if q == 0 else STANDIN[q - 1]] = wd[q]
		specs.append([a, lerpf(0.09, 0.13, K.hash1(k * 6.1)) * big, lerpf(0.26, 0.4, K.hash1(k * 8.3)) * big, K.hash1(k * 4.7),
			lerpf(0.7, 1.0, K.hash1(k * 1.9)), 1.0, 0.0, 12, w])
	_cache["plume_smoke"] = _ribbons(specs, true)
	return _cache["plume_smoke"]


# Teal ghost fire wreathing her open left hand, a few wisps rising off it.
static func _hand_flame_mesh() -> ArrayMesh:
	if _cache.has("hand_flame"):
		return _cache["hand_flame"]
	var h := K.at("hand.l")
	var specs := []
	var w := {"hand.l": 1.0}
	for k in 11:
		var a := Vector3(lerpf(0.0, 0.12, K.hash1(k * 3.3)), (K.hash1(k * 5.1) - 0.5) * 0.06, (K.hash1(k * 7.9) - 0.5) * 0.07)
		specs.append([h + a, lerpf(0.06, 0.1, K.hash1(k * 2.2)), lerpf(0.12, 0.24, K.hash1(k * 4.4)), K.hash1(k * 6.6),
			lerpf(0.4, 0.62, K.hash1(k * 8.8)), 0.0, lerpf(0.5, 0.85, K.hash1(k * 1.1)), 6, w])
	for k in 3:
		var a := Vector3(0.03 + 0.03 * k, 0.0, (float(k) - 1.0) * 0.02)
		specs.append([h + a, 0.06, lerpf(0.3, 0.42, K.hash1(k * 9.1)), K.hash1(k * 3.9 + 1.0), 0.85, 1.0, 0.0, 10, w])
	_cache["hand_flame"] = _ribbons(specs, true)
	return _cache["hand_flame"]


const NOISE_GLSL := """
float h3(vec3 p) {
	uvec3 q = uvec3(ivec3(floor(p)) + ivec3(32768));
	uint h = q.x * 1597334677u ^ q.y * 3812015801u ^ q.z * 2798796415u;
	h = (h ^ (h >> 16u)) * 2246822519u;
	return float(h ^ (h >> 13u)) / 4294967295.0;
}
float n3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(h3(i), h3(i + vec3(1.0, 0.0, 0.0)), f.x), mix(h3(i + vec3(0.0, 1.0, 0.0)), h3(i + vec3(1.0, 1.0, 0.0)), f.x), f.y);
	float b = mix(mix(h3(i + vec3(0.0, 0.0, 1.0)), h3(i + vec3(1.0, 0.0, 1.0)), f.x), mix(h3(i + vec3(0.0, 1.0, 1.0)), h3(i + vec3(1.0, 1.0, 1.0)), f.x), f.y);
	return mix(a, b, f.z);
}
"""

# The lantern's swing: the turn that brings its up (model +Y as built) to the world's up (a gentle sway on top),
# about the grip in her fist.
const PEND_GLSL := """
mat3 pend_rot(mat4 m, float t) {
	vec3 a = normalize(mat3(m) * vec3(0.0, 1.0, 0.0));
	vec3 b = normalize(vec3(0.07 * sin(t * 1.3), 1.0, 0.05 * sin(t * 0.93 + 1.0)));
	vec3 ax = cross(a, b);
	float s = length(ax);
	float c = dot(a, b);
	if (s < 1e-4) {
		if (c > 0.0) {
			return mat3(1.0);
		}
		return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, -1.0, 0.0), vec3(0.0, 0.0, -1.0));
	}
	ax /= s;
	mat3 kx = mat3(vec3(0.0, ax.z, -ax.y), vec3(-ax.z, 0.0, ax.x), vec3(ax.y, -ax.x, 0.0));
	return mat3(1.0) * c + kx * s + outerProduct(ax, ax) * (1.0 - c);
}
"""

const GHOST_SHADER := """
shader_type spatial;
// premultiplied: the fire adds its light and hides a little of what is behind it
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 c_core;
uniform vec3 c_body;
uniform vec3 c_tip;
uniform vec3 c_smoke;
uniform float glow = 1.0;
uniform bool pend = false;
uniform vec3 grip;
varying vec4 gc;
varying vec2 gsz;
""" + NOISE_GLSL + PEND_GLSL + """
void vertex() {
	vec3 aw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (pend) {
		vec3 gw = (MODEL_MATRIX * vec4(grip, 1.0)).xyz;
		aw = gw + pend_rot(MODEL_MATRIX, TIME) * (aw - gw);
	}
	float s = length(MODEL_MATRIX[1].xyz);
	float w = UV2.x * s;
	float L = UV2.y * s;
	vec3 up = vec3(0.0, 1.0, 0.0);
	vec3 tn = normalize(CAMERA_POSITION_WORLD - aw + vec3(1e-6));
	vec3 side = cross(up, tn);
	if (dot(side, side) < 1e-6) {
		side = INV_VIEW_MATRIX[0].xyz;
	}
	side = normalize(side);
	vec3 dep = cross(side, up);
	float v = UV.y;
	float seed = COLOR.r * 97.0;
	float smoke = COLOR.b;
	float t = TIME;
	// a fire licks a little; smoke curls more and more as it rises
	float amp = mix(0.06, 0.45, smoke);
	float bx = (sin(v * mix(4.0, 3.2, smoke) - t * mix(3.4, 1.2, smoke) + seed) * 0.65
			+ sin(v * 8.0 - t * mix(4.6, 1.9, smoke) + seed * 1.7) * 0.35) * amp * v * v;
	float bz = sin(v * 2.7 - t * 0.9 + seed * 2.3) * amp * 0.8 * v * v;
	vec3 c = aw + up * v * L + (side * bx + dep * bz) * L;
	float wv = w * mix(1.0, mix(0.55, 1.9, v), smoke);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(c + side * (UV.x - 0.5) * wv, 1.0)).xyz;
	gc = COLOR;
	gsz = vec2(wv, L);
}

void fragment() {
	float seed = gc.r * 97.0;
	float t = TIME;
	float x0 = UV.x * 2.0 - 1.0;
	float f = UV.y;
	vec3 em;
	float cover;
	if (gc.b < 0.5) {
		float wild = gc.a;
		float rise = t * mix(0.9, 1.7, wild);
		vec3 q = vec3(x0 * mix(1.4, 2.4, wild), f * mix(1.6, 3.0, wild) - rise, seed + t * 0.3);
		float n = n3(q) * 0.62 + n3(vec3(q.x * 2.1 + 5.2, q.y * 2.2 - rise * 0.9, q.z * 1.7 + 2.7)) * 0.38;
		float x = x0 + (n - 0.5) * mix(0.25, 0.9, wild) * f;
		float wdt = mix(1.4, 1.15, wild) * pow(f + 0.015, 0.42) * pow(max(1.0 - f, 0.0), mix(0.8, 0.55, wild));
		float d = abs(x) / max(wdt, 0.001);
		float dens = 1.0 - smoothstep(mix(0.45, 0.3, wild), 1.0, d);
		float bite = (1.0 - n) * mix(0.3, 1.0, wild) * (0.2 + f);
		dens = clamp(dens * 1.3 - bite * (0.55 + 0.7 * d), 0.0, 1.0);
		dens *= smoothstep(0.0, 0.08, f) * (1.0 - smoothstep(mix(0.8, 0.62, wild), 1.0, f));
		float core = (1.0 - smoothstep(0.0, 0.6, d)) * (1.0 - smoothstep(0.1, 0.5, f));
		float temp = clamp(dens * (1.05 - 0.55 * f) + core * 0.45 - (1.0 - dens) * 0.2, 0.0, 1.0);
		vec3 col = mix(c_tip, c_body, smoothstep(0.12, 0.55, temp));
		col = mix(col, c_core, smoothstep(0.75, 1.0, temp) * 0.7);
		float a = smoothstep(0.03, 0.55, dens);
		float breath = 0.9 + 0.2 * (n3(vec3(t * 0.7, seed * 3.1, 8.0)) - 0.5);
		em = pow(col, vec3(2.2)) * a * (0.3 + 0.7 * smoothstep(0.02, 0.5, temp)) * glow * gc.g * breath * 1.2;
		cover = a * mix(0.08, 0.5, temp) * gc.g;
	} else {
		float rise = t * 0.5;
		float n = n3(vec3(x0 * 1.3 + seed, f * 5.0 - rise * 2.0, seed * 0.7 + t * 0.15)) * 0.6
				+ n3(vec3(x0 * 2.9 + 3.1, f * 11.0 - rise * 3.4, seed + 5.0)) * 0.4;
		float x = abs(x0 + (n - 0.5) * 0.9);
		float dens = 1.0 - smoothstep(0.15, 0.95, x);
		dens *= smoothstep(0.0, 0.22, f) * (1.0 - smoothstep(0.4, 1.0, f));
		dens *= smoothstep(0.3, 0.7, n + 0.25 * (1.0 - f));
		float thread = (1.0 - smoothstep(0.0, 0.25, x)) * dens;
		em = (pow(c_smoke, vec3(2.2)) * dens * 0.42 + pow(c_core, vec3(2.2)) * thread * 0.12) * glow * gc.g;
		cover = dens * 0.22 * gc.g;
	}
	// (never a runaway value: bloom would blow it up into a white disc)
	em = (any(isnan(em)) || any(isinf(em))) ? vec3(0.0) : min(em, vec3(3.0));
	ALBEDO = em;
	ALPHA = clamp(isnan(cover) ? 0.0 : cover, 0.0, 1.0);
}
"""


# ================================================================ the lantern (her right hand)

# Where the chain runs through her fist (model space at rest: the right hand, palm down, in the T-pose).
static func _grip() -> Vector3:
	return K.at("hand.r") + Vector3(-0.045, -0.03, 0.002)


# The lantern's middle (it hangs below the grip; the shader swings it to hang down).
static func _lamp_c() -> Vector3:
	return _grip() + Vector3(0, -0.275, 0)


# A chain link (a torus stretched along `along`): centre c, its plane's normal n.
static func _link(b, c: Vector3, n: Vector3, along: Vector3, R: float, r: float, long := 1.45) -> void:
	var u := along.normalized()
	var w := n.normalized().cross(u).normalized()
	var nn := u.cross(w).normalized()
	var rings := []
	for i in 8:
		var a := TAU * float(i) / 8.0
		var ctr := c + u * cos(a) * R * long + w * sin(a) * R
		var out := (u * cos(a) * long + w * sin(a)).normalized()
		var ring := []
		for j in 4:
			var tt := TAU * (float(j) + 0.5) / 4.0
			ring.append(ctr + out * cos(tt) * r + nn * sin(tt) * r)
		rings.append(ring)
	rings.append(rings[0])
	b.group()
	b.tube(rings, false)


# A chain from a to e: links turned alternately flat and edge-on.
static func _chain(b, a: Vector3, e: Vector3, step: float, R: float, r: float, seed: float) -> void:
	var along := e - a
	var n := maxi(int(round(along.length() / step)), 1)
	var u := along.normalized()
	var s1 := u.cross(Vector3.BACK if absf(u.z) < 0.9 else Vector3.RIGHT).normalized()
	var s2 := u.cross(s1).normalized()
	for k in n:
		b.paint(Color(0.55 + 0.4 * K.hash1(seed + k * 3.7), 0, 0, 1), 0.0)
		_link(b, a + along * ((float(k) + 0.5) / n), s1 if k % 2 == 0 else s2, u, R, r)


# A lathed shape round +Y through c: profile [radius, height] bottom to top, n sides (corner 0 on +X).
static func _lathe(b, c: Vector3, prof: Array, n: int, rot := 0.0) -> void:
	var rings := []
	for e in prof:
		var ring := []
		for k in n:
			var a := TAU * k / n + rot
			ring.append(c + Vector3(cos(a) * float(e[0]), float(e[1]), sin(a) * float(e[0])))
		rings.append(ring)
	b.group()
	b.tube(rings, true)


# An ornate octagonal iron lantern: a flared base drawn down to a spike with little feet at its corners, eight
# bowed panes of teal glass (the fire drawn on them) between iron posts, an eaved roof drawn up to a spiked finial,
# a three-chain bridle up to a ring, and the chain up into her fist (a loose end hanging beside it).
static func _lantern_mesh() -> ArrayMesh:
	if _cache.has("lantern"):
		return _cache["lantern"]
	var c := _lamp_c()
	var g := _grip()
	var b := K.Bag.new()
	b.use(["hand.r"])
	var rot := TAU / 16.0   # (corners between the bridle points)
	b.paint(Color(0.9, 0, 0, 1), 0.0)
	# the base, its spike below
	_lathe(b, c, [[0.0, -0.175], [0.005, -0.158], [0.01, -0.13], [0.015, -0.112], [0.024, -0.103], [0.042, -0.094],
			[0.06, -0.083], [0.073, -0.072], [0.077, -0.064], [0.072, -0.058], [0.064, -0.056]], 8, rot)
	# the roof and the finial
	_lathe(b, c, [[0.064, 0.054], [0.082, 0.058], [0.086, 0.065], [0.076, 0.071], [0.06, 0.079], [0.046, 0.092],
			[0.034, 0.108], [0.024, 0.122], [0.017, 0.13], [0.021, 0.136], [0.021, 0.142], [0.013, 0.149], [0.009, 0.158],
			[0.005, 0.172], [0.0, 0.188]], 8, rot)
	# a band round the panes' middle
	_lathe(b, c, [[0.068, -0.006], [0.076, -0.003], [0.076, 0.003], [0.068, 0.006]], 8, rot)
	# the panes: bowed out, each its own grid (UV 0..1 over it)
	var bow := func(y: float) -> float: return 0.062 + 0.012 * (1.0 - pow(y / 0.056, 2.0))
	for k in 8:
		var a0 := TAU * k / 8.0 + rot
		var a1 := TAU * (k + 1) / 8.0 + rot
		var rows := []
		for i in 5:
			var y := lerpf(-0.056, 0.054, float(i) / 4.0)
			var r: float = bow.call(y)
			var row := []
			for j in 3:
				var aa := lerpf(a0, a1, float(j) / 2.0)
				var rr := r * (1.0 if j != 1 else 1.0 / cos(PI / 8.0) * 0.97)
				row.append(c + Vector3(cos(aa) * rr, y, sin(aa) * rr))
			rows.append(row)
		var mid := Vector3(cos((a0 + a1) * 0.5), 0, sin((a0 + a1) * 0.5))
		b.group()
		b.paint(Color(float(k) / 8.0, 0, 0, 1), 1.0)
		b.grid(rows, func(_p: Vector3) -> Vector3: return mid, false)
	# the posts at the corners, following the bow
	for k in 8:
		var a := TAU * k / 8.0 + rot
		var path := []
		for i in 5:
			var y := lerpf(-0.06, 0.058, float(i) / 4.0)
			path.append(c + Vector3(cos(a), 0, sin(a)) * (float(bow.call(clampf(y, -0.056, 0.054))) + 0.004) + Vector3(0, y, 0))
		b.group()
		b.paint(Color(1.0, 0, 0, 1), 0.0)
		b.round_tube(path, Vector3.UP, 5, func(_t: float) -> float: return 0.0048, true)
		# a little foot at the base's corner, and a curled spur off the eave
		var od := Vector3(cos(a), 0, sin(a))
		b.group()
		b.round_tube([c + od * 0.07 + Vector3(0, -0.07, 0), c + od * 0.084 + Vector3(0, -0.088, 0), c + od * 0.09 + Vector3(0, -0.108, 0)],
				od, 4, func(t: float) -> float: return 0.007 * (1.0 - t) + 0.0008, true)
		b.group()
		b.round_tube([c + od * 0.08 + Vector3(0, 0.064, 0), c + od * 0.096 + Vector3(0, 0.062, 0), c + od * 0.104 + Vector3(0, 0.07, 0)],
				od, 4, func(t: float) -> float: return 0.0055 * (1.0 - t) + 0.0008, true)
	# the bridle: a ring above the finial, three chains down to the eave
	var ring := c + Vector3(0, 0.205, 0)
	b.paint(Color(1.0, 0, 0, 1), 0.0)
	_link(b, ring, Vector3.UP, Vector3.RIGHT, 0.013, 0.0032, 1.0)
	for k in 3:
		var a := TAU * k / 3.0
		var foot := c + Vector3(cos(a) * 0.06, 0.07, sin(a) * 0.06)
		_chain(b, ring + Vector3(cos(a), 0, sin(a)) * 0.011, foot, 0.03, 0.0075, 0.0022, k * 11.0)
	# up into her fist, and the loose end hanging out of it
	_chain(b, ring + Vector3(0, 0.012, 0), g, 0.028, 0.0095, 0.0027, 40.0)
	_chain(b, g + Vector3(0.0, -0.005, 0.02), g + Vector3(0.025, -0.12, 0.045), 0.028, 0.0095, 0.0027, 60.0)
	_cache["lantern"] = b.commit_rigid()
	return _cache["lantern"]


static func _lantern_mat() -> ShaderMaterial:
	return K.material("skunk_lantern", LANTERN_SHADER, {"grip": _grip(), "lamp_c": _lamp_c(), "iron_col": Color(IRON),
		"glass_col": Color(GLASS), "glow_col": Color(GLASS_GLOW), "core_col": Color(FIRE_CORE), "tip_col": Color(FIRE_TIP)})


# Smoke and a lick of fire off the lantern's roof (they swing with it).
static func _lantern_smoke_mesh() -> ArrayMesh:
	if _cache.has("lantern_smoke"):
		return _cache["lantern_smoke"]
	var c := _lamp_c()
	var specs := []
	for k in 3:
		var a := TAU * k / 3.0 + 0.5
		specs.append([c + Vector3(cos(a) * 0.05, 0.075, sin(a) * 0.05), 0.07, lerpf(0.28, 0.4, K.hash1(k * 3.3)), K.hash1(k * 7.7),
			0.9, 1.0, 0.0, 10, {}])
	for k in 2:
		var a := TAU * k / 2.0 + 1.2
		specs.append([c + Vector3(cos(a) * 0.04, 0.085, sin(a) * 0.04), 0.06, 0.1, K.hash1(k * 5.5 + 2.0), 0.9, 0.0, 0.6, 6, {}])
	_cache["lantern_smoke"] = _ribbons(specs, false)
	return _cache["lantern_smoke"]


const LANTERN_SHADER := """
shader_type spatial;
render_mode diffuse_burley;
uniform vec3 grip;
uniform vec3 lamp_c;
uniform vec3 iron_col;
uniform vec3 glass_col;
uniform vec3 glow_col;
uniform vec3 core_col;
uniform vec3 tip_col;
varying float part;
varying vec3 rp;
varying vec4 vc;
""" + NOISE_GLSL + PEND_GLSL + """
void vertex() {
	part = CUSTOM0.w;
	rp = CUSTOM0.xyz;
	vc = COLOR;
	mat3 r = pend_rot(MODEL_MATRIX, TIME);
	vec3 gw = (MODEL_MATRIX * vec4(grip, 1.0)).xyz;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(gw + r * (w - gw), 1.0)).xyz;
	mat3 m3 = mat3(MODEL_MATRIX);
	NORMAL = normalize(inverse(m3) * (r * (m3 * NORMAL)));
}

void fragment() {
	float t = TIME;
	float flick = 0.78 + 0.3 * n3(vec3(t * 3.3, 1.0, 2.0)) + 0.14 * n3(vec3(t * 9.0, 4.0, 1.0));
	float wear = n3(rp * 170.0);
	vec3 iron = iron_col * (0.7 + 0.45 * vc.r) * (0.85 + 0.3 * wear);
	if (part > 0.5) {
		vec2 q = (UV - 0.5) * 2.0;
		float e = length(q * vec2(1.0 / 0.74, 1.0 / 0.86));
		float fw = fwidth(e);
		float win = 1.0 - smoothstep(1.0 - fw, 1.0 + fw, e);
		// the ghost fire inside, seen through the glass
		float seed = vc.r * 31.0;
		float f = UV.y * 1.15 + 0.05;
		vec3 qq = vec3(q.x * 1.6, f * 2.2 - t * 1.4, seed + t * 0.3);
		float n = n3(qq) * 0.62 + n3(vec3(qq.x * 2.1 + 5.2, qq.y * 2.2 - t * 1.2, qq.z * 1.7)) * 0.38;
		float x = q.x + (n - 0.5) * 0.8 * f;
		float wdt = 1.2 * pow(f, 0.45) * pow(max(1.05 - f, 0.0), 0.6);
		float fire = clamp((1.0 - smoothstep(0.3, 1.0, abs(x) / max(wdt, 0.001))) * 1.3 - (1.0 - n) * 0.7 * f, 0.0, 1.0);
		vec3 glow = mix(glow_col, core_col, fire * 0.8) * (0.55 + 0.9 * fire);
		glow = mix(tip_col * 0.8, glow, smoothstep(0.0, 0.5, 0.35 + fire));
		ALBEDO = pow(mix(iron, glass_col * 0.4, win), vec3(2.2));
		EMISSION = pow(glow, vec3(2.2)) * win * flick * 2.0;
		METALLIC = mix(0.75, 0.0, win);
		ROUGHNESS = mix(0.42, 0.12, win);
	} else {
		ALBEDO = pow(iron, vec3(2.2));
		METALLIC = 0.75;
		ROUGHNESS = 0.38 + 0.22 * wear;
		// the panes' teal light catching the iron round them
		float near = 1.0 - smoothstep(0.07, 0.15, length(rp - lamp_c));
		EMISSION = pow(glow_col, vec3(2.2)) * near * 0.06 * flick;
	}
}
"""


# ================================================================ the horns (her crown)

# One horn (her left; the right is its mirror) in the unit frame: origin the top middle of the head, one unit its
# half-width, +Y up, +Z front. Rising from the top front of the head, out and up, then curving back in like a
# crescent moon, the tips toward each other.
const HORN_PTS := [
	Vector3(0.62, -0.5, 0.12),
	Vector3(0.8, -0.24, 0.0),
	Vector3(0.95, 0.06, -0.22),
	Vector3(1.02, 0.36, -0.38),
	Vector3(1.0, 0.62, -0.32),
	Vector3(0.92, 0.82, -0.1),
	Vector3(0.82, 0.9, 0.12),
	Vector3(0.72, 0.86, 0.28),
]
const HORN_RINGS := 44
const HORN_SIDES := 14


# Each horn: thick at the root, rising and sweeping BACK, then hooking FORWARD at the tip (a crescent seen from the
# side), flaring a little outward (a crescent from the front too). Smooth: the runes are carved by the shader.
# COLOR.r: 0 her right horn, 1 her left.
static func _horns_mesh() -> ArrayMesh:
	if _cache.has("horns"):
		return _cache["horns"]
	var b := K.Bag.new()
	b.use(["head"])
	for side: float in [-1.0, 1.0]:
		var pts := []
		for p: Vector3 in HORN_PTS:
			pts.append(Vector3(p.x * side, p.y, p.z))
		var path := K.spline(pts, HORN_RINGS - 1)
		var fr := K.frames(path, Vector3.BACK)
		var rings := []
		for i in path.size():
			var t := float(i) / (path.size() - 1)
			var r := 0.3 * pow(1.0 - t, 0.85) + 0.014
			var ring := []
			for j in HORN_SIDES:
				var a := TAU * j / HORN_SIDES
				ring.append((path[i] as Vector3) + ((fr[i][0] as Vector3) * cos(a) * 1.06 + (fr[i][1] as Vector3) * sin(a) * 0.94) * r)
			rings.append(ring)
		b.group()
		b.paint(Color(0.5 + 0.5 * side, 0, 0, 1), 0.0)
		b.tube(rings, true, [], true)
	_cache["horns"] = b.commit_rigid()
	return _cache["horns"]


# Faint smoke off the horn tips (unit frame).
static func _horn_smoke_mesh() -> ArrayMesh:
	if _cache.has("horn_smoke"):
		return _cache["horn_smoke"]
	var specs := []
	for side: float in [-1.0, 1.0]:
		var tip: Vector3 = HORN_PTS[HORN_PTS.size() - 1]
		specs.append([Vector3(tip.x * side, tip.y - 0.05, tip.z), 0.4, 2.2, 0.3 + 0.4 * side, 0.6, 1.0, 0.0, 8, {}])
	_cache["horn_smoke"] = _ribbons(specs, false)
	return _cache["horn_smoke"]


static func _horn_mat() -> ShaderMaterial:
	return K.material("skunk_horns", HORN_SHADER, {"horn_col": Color(HORN), "horn_dark": Color(HORN_DARK), "rune_col": Color(RUNE)})


const HORN_SHADER := """
shader_type spatial;
render_mode diffuse_burley;
uniform vec3 horn_col;
uniform vec3 horn_dark;
uniform vec3 rune_col;
varying vec2 hu;
varying vec3 mn;
varying vec3 mp;
varying float hside;
""" + NOISE_GLSL + """
float seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h);
}

void vertex() {
	hu = UV2;
	mn = NORMAL;
	mp = VERTEX;
	hside = COLOR.r * 2.0 - 1.0;
}

void fragment() {
	float t = hu.x;
	float a = hu.y;
	// dark teal, a little lighter toward the tip, a fine grain along the horn
	float grain = n3(vec3(t * 60.0, a * 9.0, hside * 5.0));
	vec3 base = mix(horn_dark, horn_col, 0.35 + 0.45 * smoothstep(0.0, 1.0, t) + 0.12 * grain);
	// carved runes: angular glyphs (a stem and two or three strokes), one to a cell, on the outer and front faces
	vec2 cell = vec2(t * 6.0, a * 5.0);
	vec2 id = floor(cell);
	vec2 f = fract(cell) - 0.5;
	uvec2 ui = uvec2(ivec2(id) + ivec2(64, 64 + int(hside * 20.0)));
	uint h = ui.x * 2654435761u ^ ui.y * 2246822519u;
	h = (h ^ (h >> 15u)) * 2221713035u;
	h ^= h >> 13u;
	float d = seg(f, vec2(0.0, -0.36), vec2(0.0, 0.36));
	if ((h & 1u) != 0u) { d = min(d, seg(f, vec2(0.0, 0.36), vec2(0.26, 0.12))); }
	if ((h & 2u) != 0u) { d = min(d, seg(f, vec2(0.0, 0.08), vec2(0.26, -0.16))); }
	if ((h & 4u) != 0u) { d = min(d, seg(f, vec2(0.0, 0.36), vec2(-0.26, 0.12))); }
	if ((h & 8u) != 0u) { d = min(d, seg(f, vec2(0.0, -0.1), vec2(-0.26, 0.14))); }
	if ((h & 16u) != 0u) { d = min(d, seg(f, vec2(-0.22, -0.3), vec2(0.22, 0.3))); }
	if ((h & 30u) == 0u) { d = min(d, seg(f, vec2(0.0, 0.0), vec2(0.24, 0.24))); }
	float px = max(fwidth(cell.x), fwidth(cell.y));
	float rune = 1.0 - smoothstep(0.045, 0.045 + px * 1.5, d);
	vec3 n = normalize(mn);
	float face = clamp(n.x * hside * 1.2 + n.z * 0.8 + 0.2, 0.0, 1.0);
	float keep = step(0.55, fract(float(h >> 8u) / 256.0));
	rune *= smoothstep(0.3, 0.6, face) * keep;
	rune *= smoothstep(0.04, 0.1, t) * (1.0 - smoothstep(0.84, 0.92, t)) * (1.0 - smoothstep(0.3, 0.6, px));
	// the carving: a dark groove round each glowing line
	float groove = (1.0 - smoothstep(0.045, 0.1 + px, d)) * keep;
	float pulse = 0.85 + 0.3 * n3(vec3(TIME * 0.8, id.x * 0.7, hside));
	base *= 1.0 - 0.45 * groove * smoothstep(0.3, 0.6, face);
	ALBEDO = pow(mix(base, rune_col, rune * 0.5), vec3(2.2));
	ROUGHNESS = 0.32 + 0.12 * grain;
	SPECULAR = 0.55;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	EMISSION = pow(rune_col, vec3(2.2)) * (rune * 2.2 * pulse + fres * 0.1 + 0.012);
}
"""


# Her crown, fitted to whatever head the hull (head-bone space points) describes: one unit of the horns' frame is the
# head's half-width, seated on the top middle of it.
static func crown(hull_pts: PackedVector3Array) -> Node3D:
	var n := Node3D.new()
	n.name = "SkunkDivaHorns"
	var lo := Vector3(INF, INF, INF)
	var hi := Vector3(-INF, -INF, -INF)
	for p in hull_pts:
		lo = lo.min(p)
		hi = hi.max(p)
	var top: Vector3
	var w: float
	if hull_pts.is_empty():
		top = K.space("head") * Vector3(0, 2.155, 0.02)
		w = 0.12
	else:
		top = Vector3((lo.x + hi.x) * 0.5, hi.y, (lo.z + hi.z) * 0.5)
		w = maxf((hi.x - lo.x) * 0.5, 0.02)
	var xf := Transform3D(K.space("head").basis.orthonormalized().scaled(Vector3.ONE * w), top)
	var mi := MeshInstance3D.new()
	mi.name = "Horns"
	mi.mesh = _horns_mesh()
	mi.material_override = _horn_mat()
	mi.transform = xf
	n.add_child(mi)
	var sm := MeshInstance3D.new()
	sm.name = "HornSmoke"
	sm.mesh = _horn_smoke_mesh()
	sm.material_override = _ghost_mat(false)
	sm.transform = xf
	sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sm.extra_cull_margin = 0.5
	n.add_child(sm)
	return n
