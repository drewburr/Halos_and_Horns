# The Rainbow Keeper's trail (Ted, Dec 14: "Can the Rainbow Keeper leave a dissipating rainbow where she moves?"). While
# she moves, a soft ribbon of her six pastel bands (rainbow_keeper_head.gd RAINBOW_CODE: pink, peach, butter, mint, sky,
# lilac) streams out behind her at the height of her tiered skirt, as if the skirt's rainbow trailed off her. Each part
# of it dissipates where she left it: over LIFE (about a second) it widens a little, drifts up, sways, its bands melt
# into each other and it fades away. Nothing while she stands still (what is left fades out); nothing in the Wardrobe.
#   - ONE MultiMesh of up to MAX quads (one draw), top-level in the world: a quad per stretch between two points laid
#     along her way (and one more from the newest point to her, so the ribbon never lags behind her). Each instance's
#     transform carries its two ends and the way the ribbon runs at each (basis x the stretch, y and z the tangents,
#     their length the ribbon's half width there); custom data their ages and distances along. TRAIL_SHADER turns
#     the ribbon to face the camera about its own line in the vertex shader (so it never goes edge-on into a flickering
#     line, from any side), and draws the bands. No particle systems, no instance uniforms, no script per quad.
#   - **Flicker-safe** (Ted: the bus exhaust "will warrant an epilepsy warning"): blend_mix, not added light, so
#     overlaps never stack up; unshaded pastels at most ~0.8 linear (the glow threshold is 0.95); every change slow
#     and smooth (each part fades once, over a second; the sway is ~0.2 Hz); band edges soft, so no hard line shimmers
#     far off; it fades away where it turns edge-on and right in front of a camera.
#   - **Never a giveaway / never in the way:** as frost_trail.gd, laid only while the body belongs to a player (a
#     "snow_walker" up the tree: the player, everyone else's copy of her, a minion) who is not disguised, not invisible
#     and shown; any of those clears it at once. Each screen lays its own from what its copy of her does (cosmetic and
#     local, as frost_trail.gd and snow_tracks.gd: nothing sent), so everyone sees it as they see her.
#   - Cheap: at most MAX instances written a frame (a few vector sums each), nothing at all while nothing is left.
# Use: RainbowTrail.attach(sk) from the lower body's add(). Previews call step(dt) themselves (set_process(false)).
extends Node3D

const H = preload("res://scripts/tall/rainbow_keeper_head.gd")

const MAX := 64             # quads in the pool (sprinting ~10 m/s she lays ~60 points in a LIFE)
const LIFE := 1.05          # s from laid to gone (Ted: "dissipating"; the brief: about a second)
const MIN_SPEED := 1.2      # m/s before she leaves any (walking is ~3)
const SPACING := 0.16       # m between points (further when fast: MAX points must cover a LIFE)
const EVERY := 0.1          # s: and at least this often while moving (round a turn on the spot)
const TRAIL_Y := 1.0        # model units: the ribbon's middle (her tiered skirt runs 0.6 .. 1.4)
const BACK := -0.06         # model units: from her middle toward her back
const HALF_W := 0.24        # model units: half the ribbon's width when new (it grows 40% as it fades)

const NONE := Transform3D(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)

var _mmi: MultiMeshInstance3D
var _mm: MultiMesh
var _sk: Skeleton3D
# the laid points, oldest first (a plain queue: at most MAX + 1, popped from the front as they age out)
var _pts := []              # [world position, clock at laying, distance along, starts a new strand]
var _clock := 0.0
var _dist := 0.0
var _last_anchor := Vector3.INF
var _speed := 0.0
var _moving := false
var _break := true
var _shown := 0


static var _mat: ShaderMaterial = null


static func material() -> ShaderMaterial:
	if _mat == null:
		var sh := Shader.new()
		sh.code = TRAIL_SHADER.replace("$RAINBOW", H.RAINBOW_CODE)
		_mat = ShaderMaterial.new()
		_mat.shader = sh
		_mat.render_priority = 1
	return _mat


# One quad: x along (0 .. 1), y across (0 .. 1); the shader puts it where it goes.
static func _quad() -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(0, 1, 0)])
	arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func attach(sk: Skeleton3D) -> Node3D:
	var old := sk.get_node_or_null("RainbowTrail")
	if old != null:
		return old
	var t = load("res://scripts/tall/rainbow_trail.gd").new()
	t.name = "RainbowTrail"
	sk.add_child(t)
	return t


# A tiny MultiMesh drawing the shader once (fx_warmup.gd puts it in front of a new camera; the quad lands where the
# camera looks, a few millimetres across).
static func warm_node() -> Node3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _quad()
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D(Basis(Vector3(0.004, 0, 0), Vector3(0.002, 0, 0), Vector3(0.002, 0, 0)), Vector3.ZERO))
	mm.set_instance_custom_data(0, Color(0.3, 0.35, 0.0, 0.01))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = material()
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.extra_cull_margin = 4.0
	return mmi


func _ready() -> void:
	_sk = get_parent() as Skeleton3D
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = _quad()
	_mm.instance_count = MAX
	for i in MAX:
		_mm.set_instance_transform(i, NONE)
	_mm.visible_instance_count = 0
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "Ribbon"
	_mmi.multimesh = _mm
	_mmi.material_override = material()
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.top_level = true
	add_child(_mmi)
	_mmi.global_transform = Transform3D.IDENTITY


func _process(delta: float) -> void:
	step(delta)


# One step (the preview tools call it themselves at their own rate).
func step(delta: float) -> void:
	if _sk == null or _mm == null:
		return
	var dt := minf(delta, 0.1)
	_clock += dt
	var walker := _walker()
	if walker == null or not is_visible_in_tree() or _hidden(walker):
		_clear()
		return
	var g := _sk.global_transform
	var s := maxf(g.basis.get_scale().x, 1e-3)
	var anchor := g * Vector3(0.0, TRAIL_Y, BACK)
	if _last_anchor != Vector3.INF and dt > 0.0:
		var step_d := anchor.distance_to(_last_anchor)
		if step_d > 2.0:
			# (a portal, a respawn: the ribbon doesn't stretch across; what was left fades where it was)
			_break = true
			_speed = 0.0
		else:
			_speed = lerpf(_speed, step_d / dt, 1.0 - exp(-dt * 12.0))
	_last_anchor = anchor
	var moving := _speed >= MIN_SPEED
	if moving:
		var last: Array = _pts.back() if not _pts.is_empty() else []
		var gap := SPACING if _pts.is_empty() else maxf(SPACING, _speed * LIFE / (MAX - 6))
		if _break or not _moving or last.is_empty() or (last[0] as Vector3).distance_to(anchor) >= gap \
				or _clock - float(last[1]) >= EVERY:
			_lay(anchor, _break or not _moving or last.is_empty())
			_break = false
	elif _moving:
		_lay(anchor, false)   # (she stopped: the ribbon ends where she stands, and fades)
	_moving = moving
	# what has faded away goes
	while not _pts.is_empty() and _clock - float(_pts[0][1]) >= LIFE:
		_pts.pop_front()
	_draw(anchor, s)


func _lay(at: Vector3, starts: bool) -> void:
	if not _pts.is_empty() and not starts:
		var last: Vector3 = _pts.back()[0]
		if last.distance_to(at) < 0.01:
			return
		_dist += last.distance_to(at)
	_pts.append([at, _clock, _dist, starts])
	while _pts.size() > MAX:
		_pts.pop_front()


func _draw(anchor: Vector3, s: float) -> void:
	var hw := HALF_W * s
	var n := _pts.size()
	var k := 0
	var lo := Vector3.INF
	var hi := -Vector3.INF
	# the stretch from the newest point to her, while she moves
	var live := _moving and n > 0 and not _break and (_pts.back()[0] as Vector3).distance_to(anchor) > 0.005
	var cnt := n + (1 if live else 0)
	for i in cnt - 1:
		if k >= MAX:
			break
		var b := _point(i + 1, anchor)
		if bool(b[3]):
			continue   # (a new strand starts there)
		var a := _point(i, anchor)
		var p0: Vector3 = a[0]
		var p1: Vector3 = b[0]
		var seg := p1 - p0
		if seg.length_squared() < 1e-8:
			continue
		var t0 := _tangent(i, cnt, anchor) * hw
		var t1 := _tangent(i + 1, cnt, anchor) * hw
		_mm.set_instance_transform(k, Transform3D(Basis(seg, t0, t1), p0))
		var age0 := clampf((_clock - float(a[1])) / LIFE, 0.0, 1.0)
		var age1 := clampf((_clock - float(b[1])) / LIFE, 0.0, 1.0)
		_mm.set_instance_custom_data(k, Color(age0, age1, fmod(float(a[2]), 1000.0), fmod(float(b[2]), 1000.0)))
		lo = lo.min(p0.min(p1))
		hi = hi.max(p0.max(p1))
		k += 1
	for i in range(k, _shown):
		_mm.set_instance_transform(i, NONE)
	_shown = k
	_mm.visible_instance_count = k
	if k > 0:
		var grow := Vector3.ONE * (hw * 2.0 + 0.3)
		_mmi.custom_aabb = AABB(lo - grow, hi - lo + grow * 2.0)


# Point i of the ribbon: the laid ones, then (i == size) her, now.
func _point(i: int, anchor: Vector3) -> Array:
	if i < _pts.size():
		return _pts[i]
	return [anchor, _clock, _dist + ((_pts.back()[0] as Vector3).distance_to(anchor) if not _pts.is_empty() else 0.0), false]


# The way the ribbon runs at point i (its neighbours in the same strand).
func _tangent(i: int, cnt: int, anchor: Vector3) -> Vector3:
	var here: Vector3 = _point(i, anchor)[0]
	var prev := here
	var next := here
	if i > 0 and not bool(_point(i, anchor)[3]):
		prev = _point(i - 1, anchor)[0]
	if i + 1 < cnt and not bool(_point(i + 1, anchor)[3]):
		next = _point(i + 1, anchor)[0]
	var d := next - prev
	if d.length_squared() < 1e-10:
		return Vector3.FORWARD
	return d.normalized()


func _clear() -> void:
	_last_anchor = Vector3.INF
	_speed = 0.0
	_moving = false
	_break = true
	if _pts.is_empty() and _shown == 0:
		return
	_pts.clear()
	for i in _shown:
		_mm.set_instance_transform(i, NONE)
	_shown = 0
	_mm.visible_instance_count = 0


# Hidden from view, or looking like a prop: then she leaves nothing.
static func _hidden(w: Node) -> bool:
	for field in ["possessed_type", "form"]:
		var v = w.get(field)
		if v != null and str(v) != "":
			return true
	if w.get("_vanished") == true:
		return true
	var vt = w.get("vanish_time")
	return vt != null and float(vt) > 0.0


# The player (or remote player, or minion) this body belongs to: the nearest "snow_walker" up the tree.
func _walker() -> Node3D:
	var n := get_parent()
	while n != null:
		if n.is_in_group("snow_walker"):
			return n as Node3D
		n = n.get_parent()
	return null


# The ribbon. MODEL_MATRIX (an instance's, the node being the world's identity) carries a stretch: [3] its start, [0]
# the stretch itself, [1] and [2] the tangents at its two ends (their length the half width). INSTANCE_CUSTOM: the two
# ends' ages (0 new .. 1 gone) and distances along her way.
const TRAIL_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
varying float age;
varying float across;
varying float facing;
varying float near_cam;
$RAINBOW
vec3 lin(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }
void vertex() {
	vec3 p0 = MODEL_MATRIX[3].xyz;
	vec3 seg = MODEL_MATRIX[0].xyz;
	vec3 tg = mix(MODEL_MATRIX[1].xyz, MODEL_MATRIX[2].xyz, UV.x);
	age = clamp(mix(INSTANCE_CUSTOM.x, INSTANCE_CUSTOM.y, UV.x), 0.0, 1.0);
	float dist = mix(INSTANCE_CUSTOM.z, INSTANCE_CUSTOM.w, UV.x);
	across = UV.y;
	float hw = length(tg);
	vec3 tn = tg / max(hw, 1e-6);
	vec3 c = p0 + seg * UV.x;
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec3 vd = normalize(cam - c);
	// turned to face the camera about its own line: never edge-on (it narrows only where it runs straight at you)
	vec3 side = cross(tn, vd);
	float sl = length(side);
	side = sl > 1e-4 ? side / sl : vec3(0.0, 1.0, 0.0);
	facing = sl;
	near_cam = length(cam - c);
	// dissipating: wider, drifting up and swaying a little more as it ages (the sway ~0.2 Hz, by distance along)
	float spread = 1.0 + 0.4 * age;
	float rise = hw * 0.55 * age * age;
	float sway = sin(dist * 2.3 - TIME * 1.2) * hw * 0.22 * smoothstep(0.0, 0.7, age);
	vec3 wp = c + side * (UV.y * 2.0 - 1.0) * hw * spread + vec3(0.0, rise + sway, 0.0);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
}
void fragment() {
	// six soft bands across it, melting into each other as it fades
	// (band middles at whole numbers; each boundary a smooth step `melt` wide)
	float x = across * 6.0 - 0.5;
	float m = mix(0.12, 0.42, age);
	float t = floor(x) + smoothstep(0.5 - m, 0.5 + m, fract(x));
	vec3 col = rainbow(clamp(t / 5.0, 0.0, 1.0));
	// soft edges (softer as it fades), a gentle fade in where it leaves her and out over its life
	float soft = mix(0.2, 0.42, age);
	float edge = smoothstep(0.0, soft, across) * smoothstep(1.0, 1.0 - soft, across);
	// (every pow and divide guarded: a NaN here would bloom white, the one thing this must never do)
	float ag = clamp(age, 0.0, 1.0);
	float life = smoothstep(0.0, 0.06, ag) * pow(max(1.0 - ag, 0.0), 1.4);
	float a = 0.64 * edge * life;
	a *= smoothstep(0.06, 0.3, facing);       // (fades where it runs straight at the camera)
	a *= smoothstep(0.5, 1.4, near_cam);      // (and right in front of a camera: never a wash over the view)
	if (a < 0.003) { discard; }
	ALBEDO = clamp(lin(col) * 0.86, vec3(0.0), vec3(0.86));
	ALPHA = clamp(a, 0.0, 0.64);
}
"""
