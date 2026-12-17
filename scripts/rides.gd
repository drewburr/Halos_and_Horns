# Playground rides (Dec 10, the map builder's notes S11 and S12): "building" kinds, placed, turned, resized,
# coloured and given a look in Creative like the waterfall.
#   merry_go_round   a classic playground roundabout that slowly spins (merry_go_round.gd)
#   carousel         a fairground carousel: it turns, its figures rise and fall on their poles (carousel.gd)
# Every copy's angle (and every figure's height) comes from the WALL CLOCK, as the band's songs and the day cycle
# do: the same angle on every screen with nothing sent, the same in Creative, a test round and a game. The bulbs
# chase from the same clock (ride_geo.gd's `clock` uniform, written here once a frame).
# Standing on them: player.gd never rides the engine's moving platforms (`platform_floor_layers = 0`: other players'
# bodies would carry you). The merry-go-round's collision is still: a static disc (it turns under your feet, you don't
# go round). The carousel (Dec 15) is walked onto: its deck and all that turns with it are a body under "Spin", each
# figure has a body of its own under its mesh (they turn, rise and fall with what you see), and `carry()` says where
# the ride has taken a point between two moments of the wall clock; player.gd moves you by it when you stand on a body
# with meta "ride_carry" (disguised or not: Dec 17, the loose props on the deck ride too, _carry_props, so a disguise is carried and turned like them and nothing gives it away). The host allows for it in
# its speed check (`carry_speed`). Bodies are posed in _physics_process, before the players (process_physics_priority).
# No particles, no instance uniforms: meshes are built once per look and shared (ride_geo.gd material()).
extends Node3D

const RideGeo = preload("res://scripts/ride_geo.gd")
const MerryGoRound = preload("res://scripts/merry_go_round.gd")
const Carousel = preload("res://scripts/carousel.gd")
const PropLib = preload("res://scripts/prop_library.gd")

const KINDS := {"merry_go_round": "Merry-go-round (spins)", "carousel": "Carousel (turns; figures rise and fall)"}

# Set by preview tools to draw a moment of their choosing (wall-clock seconds); < 0 = the real clock.
static var preview_time := -1.0
static var _offset := 0.0
static var _synced_at := -1.0e9
static var _clock_frame := -1

var period := 10.0
var bob_period := 3.0
var bob := 0.0
var still := false        # a piece's "still": true (Ted, Dec 10: "a toggle for whether they are actively moving"): posed at t = 0
var carries := false      # whoever stands on it goes round with it (the carousel: Dec 15)
var _spin: Node3D
var _figs: Array = []     # [node, rest y, phase]


func _init() -> void:
	process_physics_priority = -10   # (posed before the players move, so they stand on where it is this step)


static func looks(kind: String) -> Array:
	return Carousel.LOOKS if kind == "carousel" else MerryGoRound.LOOKS


static func size(kind: String) -> Vector3:
	return Carousel.size() if kind == "carousel" else MerryGoRound.size()


# Wall-clock seconds, smooth from frame to frame (the system clock read every 20 s, the steady tick in between).
static func now() -> float:
	if preview_time >= 0.0:
		return preview_time
	var tk := Time.get_ticks_usec() / 1000000.0
	if tk - _synced_at > 20.0:
		_offset = Time.get_unix_time_from_system() - tk
		_synced_at = tk
	return tk + _offset


static var _built := {}


static func _parts(kind: String, look: int) -> Dictionary:
	var key := "%s|%d" % [kind, look]
	if not _built.has(key):
		_built[key] = Carousel.build(look) if kind == "carousel" else MerryGoRound.build(look)
	return _built[key]


static func make(kind: String, look := 0) -> Node3D:
	if not KINDS.has(kind):
		kind = "merry_go_round"
	look = clampi(look, 0, looks(kind).size() - 1)
	var p := _parts(kind, look)
	var root = load("res://scripts/rides.gd").new()
	root.name = "Ride"
	root.set_meta("ride", kind)
	root.period = p["period"]
	root.bob_period = p.get("bob_period", 3.0)
	root.bob = p.get("bob", 0.0)
	root.carries = p.get("carry", false)
	var wear: float = p.get("wear", 0.0)
	root.set_meta("wear", wear)
	var base := MeshInstance3D.new()
	base.name = "Base"
	base.mesh = p["base"]
	RideGeo.dress(base, base.mesh, null, wear)
	root.add_child(base)
	var spin := Node3D.new()
	spin.name = "Spin"
	root.add_child(spin)
	root._spin = spin
	var deck := MeshInstance3D.new()
	deck.name = "Deck"
	deck.mesh = p["spin"]
	RideGeo.dress(deck, deck.mesh, null, wear)
	spin.add_child(deck)
	var i := 0
	for f: Array in p["figs"]:
		var fm := MeshInstance3D.new()
		fm.name = "Figure%d" % i
		fm.mesh = f[0]
		fm.transform = f[1]
		fm.visibility_range_end = 140.0
		RideGeo.dress(fm, fm.mesh, null, wear)
		spin.add_child(fm)
		var fig := -1
		if f[3]:
			fig = root._figs.size()
			root._figs.append([fm, (f[1] as Transform3D).origin.y, float(f[2])])
		if f.size() > 4 and not (f[4] as Array).is_empty():
			# (its own body under the figure: it goes where the figure goes, round and up and down)
			fm.add_child(_body("FigureBody", f[4], fig if root.carries else -2))
		i += 1
	if p["bulbs"] != null:
		var bl: Array = p["bulbs"]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = bl[0]
		mm.instance_count = (bl[1] as Array).size()
		for k in mm.instance_count:
			mm.set_instance_transform(k, bl[1][k])
			mm.set_instance_custom_data(k, Color(bl[2][k], 0, 0, 0))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Bulbs"
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 160.0
		RideGeo.dress(mmi, bl[0], null, 0.0)
		spin.add_child(mmi)
	root.add_child(_body("Body", p["shapes"], -2))
	if p.has("spin_shapes"):
		spin.add_child(_body("SpinBody", p["spin_shapes"], -1 if root.carries else -2))
	root.add_to_group("rides")
	root._pose(now())
	return root


# A body for a list of [shape, transform]. `carry`: -2 carries nobody, -1 the turning deck (and all that turns with
# it), 0+ the figure of that number in `_figs` (turning, rising and falling). player.gd reads it (meta "ride_carry").
static func _body(nm: String, shapes: Array, carry: int) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = nm
	body.collision_layer = 1
	if carry > -2:
		body.set_meta("ride_carry", carry)
	for s: Array in shapes:
		var cs := CollisionShape3D.new()
		cs.shape = s[0]
		cs.transform = s[1]
		body.add_child(cs)
	return body


# A placed piece's "color": the merry-go-round's main wedges, the carousel's canopy stripes, valance and dome.
# White = as the look has it (as the playground pieces do). Only the parts built to take it change (UV2.x).
static func recolor(root: Node, color: Color) -> void:
	var wear: float = root.get_meta("wear", 0.0)
	var tint = null if color.is_equal_approx(Color.WHITE) else Color(color.r, color.g, color.b)
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		RideGeo.dress(mi, mi.mesh, tint, wear)


# Turning or standing still (Creative's "Turning" box; the map piece's "still": true). A still ride stands at its
# t = 0 pose, so it's the same on every screen. Its bulbs still chase (lights, not motion).
static func set_still(root, on: bool) -> void:
	if root is Node and root.get_script() == load("res://scripts/rides.gd"):
		root.still = on
		root._pose(0.0 if on else now())


func _process(_delta: float) -> void:
	var t := now()
	if not still:
		_pose(t)
	var fr := Engine.get_process_frames()
	if fr != _clock_frame:   # (one write a frame for every ride on the map: they share their materials)
		_clock_frame = fr
		var c := fposmod(t, 3600.0)
		for m: ShaderMaterial in RideGeo.mats.values():
			m.set_shader_parameter("clock", c)


func _physics_process(delta: float) -> void:
	if not still:
		_pose(now())   # (the bodies too: where they are for this physics step)
		if carries:
			_carry_props(delta)


# Loose props standing on the deck go round with it (Sara, Dec 17: a disguised demon was carried round but the real
# props weren't, and the deck went through her; and a real prop that stayed put would have given a disguise away).
# Each rider is kept in the ride's own space at the deck's angle 0 (where the map placed it) and put at the deck's angle
# NOW every step: from the wall clock alone, the same on every screen, no drift, nothing sent. A prop that gets knocked,
# pulled by an orb or told where to rest (meta "moved_to", or a Knock node at work) stops riding and stays where it
# landed: the host's rest spot is a world position and screens would disagree on which angle it was taken at.
var _riders := {}            # prop instance id -> [prop, its origin in the ride's space, its basis (world, angle 0)]
var _scan_in := 0.0
var _scan_count := -1


func _carry_props(delta: float) -> void:
	if _spin == null or not is_inside_tree():
		return
	var tree := get_tree()
	_scan_in -= delta
	var group := tree.get_nodes_in_group("prop")
	if _scan_in <= 0.0 or group.size() != _scan_count:
		_scan_in = 1.0
		_scan_count = group.size()
		_find_riders(group)
	if _riders.is_empty():
		return
	var xf := global_transform
	var up := xf.basis.y.normalized()
	var ang := _spin.rotation.y
	var turn := Basis(Vector3.UP, ang)
	for id in _riders.keys():
		var r: Array = _riders[id]
		var prop = r[0]
		if not is_instance_valid(prop) or _no_longer_rides(prop):
			_riders.erase(id)
			continue
		(prop as Node3D).global_transform = Transform3D(Basis(up, ang) * (r[2] as Basis), xf * (turn * (r[1] as Vector3)))


func _no_longer_rides(prop: Node) -> bool:
	if prop.has_meta("moved_to"):
		return true
	var k := prop.get_node_or_null("Knock")
	return k != null and k.is_physics_processing()


# Props sitting on the deck (inside its rim, outside the drum, its lowest point on the deck's top), at the pose the map
# gave them: only ever called for ones that haven't moved, so that pose is the deck's angle 0.
func _find_riders(group: Array) -> void:
	var inv := global_transform.affine_inverse()
	for n in group:
		if not (n is StaticBody3D) or not n.has_meta("prop_index") or _riders.has(n.get_instance_id()) or _no_longer_rides(n):
			continue
		var b: Basis = (n as Node3D).global_transform.basis.orthonormalized()
		var o: Vector3 = inv * (n as Node3D).global_position
		var low := o.y - PropLib.origin_height(str(n.get_meta("prop_type", "")), b) * absf(inv.basis.y.y)
		var rr := Vector2(o.x, o.z).length()
		if rr < Carousel.DECK_R - 0.05 and rr > Carousel.COL_R and absf(low - Carousel.DECK_TOP) < 0.2:
			_riders[n.get_instance_id()] = [n, o, b]


# How far the deck turned between two moments of the wall clock (radians about the ride's upright): a disguised demon
# riding it turns by this much too (player.gd _ride_along).
func turned(t0: float, t1: float) -> float:
	return wrapf(_angle(t1) - _angle(t0), -PI, PI)


# The deck's surface: a body standing over the deck (not the drum) that has sunk below its top within a hand's breadth is
# put back on it. The deck turns by the clock and bodies are moved with it, so this should never need to act; it is the net
# under "never sink into it" (Sara, Dec 17: Theo fell into the carousel as a prop).
func lift_to_deck(p: Vector3) -> Vector3:
	if still or not carries or not is_inside_tree():
		return p
	var xf := global_transform
	var local := xf.affine_inverse() * p
	var rr := Vector2(local.x, local.z).length()
	if rr > Carousel.DECK_R or rr < Carousel.DRUM_HIT or local.y >= Carousel.DECK_TOP or local.y < Carousel.DECK_TOP - 0.45:
		return p
	local.y = Carousel.DECK_TOP
	return xf * local


func _pose(t: float) -> void:
	if _spin == null:
		return
	_spin.rotation.y = _angle(t)
	for f: Array in _figs:
		var fn: Node3D = f[0]
		fn.position.y = float(f[1]) + _rise(f, t)


func _angle(t: float) -> float:
	return TAU * fposmod(t, period) / period


func _rise(f: Array, t: float) -> float:
	return bob * sin(TAU * fposmod(t, bob_period) / bob_period + float(f[2]))


# Riding (Dec 15, the carousel): where a point standing on this ride (`fig` -1 the deck and all that turns with it, 0+
# that figure) is taken between two wall-clock moments: round the ride's upright by the angle it turned, and up or down
# by the figure's rise. Worked out from the same clock as the ride's pose, so it is the same on every screen; nothing is
# sent. In the ride's own space, so a turned or resized ride carries along its own (possibly oval) path.
func carry(p: Vector3, fig: int, t0: float, t1: float) -> Vector3:
	if still or not carries or not is_inside_tree():
		return p
	var xf := global_transform
	var turn := wrapf(_angle(t1) - _angle(t0), -PI, PI)
	var local := Basis(Vector3.UP, turn) * (xf.affine_inverse() * p)
	if fig >= 0 and fig < _figs.size():
		local.y += _rise(_figs[fig], t1) - _rise(_figs[fig], t0)
	return xf * local


# How fast a body standing at `at` is being taken along by a turning ride (m/s, flat, world space), Vector3.ZERO when
# it isn't over a turning deck. The animation rig takes this off the movement it sees (character_rig.gd): standing on
# the deck is standing still, and walking on it is walking, however fast the deck takes you round. Works the same for
# your own body and for everyone else's copy (it needs only where the body is, no physics and nothing sent). A body
# well above the deck (a jump over it) or outside its edge is not carried.
static func carried_velocity(tree: SceneTree, at: Vector3) -> Vector3:
	if tree == null or not tree.has_group("rides"):
		return Vector3.ZERO
	for r in tree.get_nodes_in_group("rides"):
		if not (r is Node3D) or not r.get("carries") or r.still or not (r as Node3D).is_inside_tree():
			continue
		var local: Vector3 = (r as Node3D).global_transform.affine_inverse() * at
		if Vector2(local.x, local.z).length() > Carousel.DECK_R or local.y < Carousel.DECK_TOP - 0.4 or local.y > Carousel.DECK_TOP + 2.6:
			continue
		var t := now()
		var v: Vector3 = (r.carry(at, -1, t, t + 0.05) - at) / 0.05
		return Vector3(v.x, 0.0, v.z)
	return Vector3.ZERO


# The host's speed check (net_game.c_state): how much faster than walking a player on a ride near `at` may seem to go
# (m/s): the ride's edge speed plus a figure's rise, times its size. 0 away from every turning ride.
static func carry_speed(tree: SceneTree, at: Vector3) -> float:
	var best := 0.0
	for r in tree.get_nodes_in_group("rides"):
		if not (r is Node3D) or not r.get("carries") or r.still:
			continue
		var xf: Transform3D = (r as Node3D).global_transform
		var k := maxf(xf.basis.get_scale().x, xf.basis.get_scale().z)
		var reach: float = size(str(r.get_meta("ride", ""))).x * 0.5 * k
		if Vector2(at.x - xf.origin.x, at.z - xf.origin.z).length() < reach + 1.5:
			best = maxf(best, TAU * reach / r.period + TAU * r.bob * xf.basis.get_scale().y / r.bob_period)
	return best
