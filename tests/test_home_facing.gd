# Holding Shift as a prop turns its front to you (Ted, Dec 20; player._face_home, PropLib.front). Run:
#   godot --headless --fixed-fps 60 -s res://tests/test_home_facing.gd
extends SceneTree

const PropLib = preload("res://scripts/prop_library.gd")
const ORG := Vector3(300, 0, 300)
const GRAVE := "halloween/gravestone"

var main: Node
var player: CharacterBody3D
var failures := 0


func _initialize() -> void:
	seed(20261220)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func _slab(at: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	(cs.shape as BoxShape3D).size = size
	body.add_child(cs)
	main.world_root.add_child(body)
	body.global_position = at
	return body


# Which way its front looks, as everyone sees it (flat, world).
func _front() -> Vector3:
	var f = PropLib.front(player.possessed_type)
	return Basis(Vector3.UP, player.shown_yaw() + float(f if f != null else 0.0)) * Vector3.BACK


# How far (degrees) its front is off facing back along `going`.
func _off(going: Vector3) -> float:
	return rad_to_deg(_front().angle_to(-going.normalized()))


func _be(t: String, yaw: float) -> void:
	player.test_input = {}
	if player.possessed_type != "":
		player.unpossess()
	player.global_position = ORG + Vector3(0, 0.05, 0)
	player.velocity = Vector3.ZERO
	player.force_possess(t)
	player.rotation.y = 0.0
	player.pivot.rotation.y = 0.0
	player.visual_root.rotation.y = yaw
	await frames(10)


# Hold these keys for n frames; the biggest single-step turn (radians).
func _hold(dir: Vector2, shift: bool, n: int) -> float:
	var most := 0.0
	for i in n:
		var was: float = player.shown_yaw()
		player.test_input = {"dir": dir, "run": shift}
		await frames(1)
		most = maxf(most, absf(wrapf(player.shown_yaw() - was, -PI, PI)))
	return most


func _run() -> void:
	await frames(5)
	main.start_practice()
	main.role = "demon"
	main.start_round()
	main.rescue_off = true
	player = main.player
	_slab(ORG - Vector3(0, 0.5, 0), Vector3(80, 1, 80))
	await frames(5)

	# ---- knocked over, then Shift: upright, and its writing to your camera ----
	await _be(GRAVE, 2.0)
	player.pivot.rotation.y = 0.8   # (looking from somewhere else)
	player.shoved(Vector3(3, 0, 1))
	await frames(40)
	check(player.is_tipped(), "a gravestone knocked over lies down")
	var lying: float = player.shown_yaw()
	await frames(20)
	check(is_equal_approx(player.shown_yaw(), lying), "...and nothing turns it without Shift")
	var jolt: float = await _hold(Vector2.ZERO, true, 90)
	var view: Vector3 = Basis(Vector3.UP, player.rotation.y + player.pivot.rotation.y) * Vector3.FORWARD
	check(not player.is_tipped() and _off(view) < 3.0, "Shift stands it up with its writing to your camera (%.1f degrees off)" % _off(view))
	check(jolt < 0.15, "...swinging round smoothly (%.2f rad at most in a step)" % jolt)
	# it stays put; Shift and the mouse turn you and your view together, as ever
	var stood: float = player.shown_yaw()
	await _hold(Vector2.ZERO, true, 30)
	check(is_equal_approx(player.shown_yaw(), stood), "...and then stays put")
	player.rotate_y(0.7)   # (what look() does with Shift held)
	await _hold(Vector2.ZERO, true, 30)
	check(absf(wrapf(player.shown_yaw() - stood - 0.7, -PI, PI)) < 0.01, "Shift and the mouse still turn it any way you like")

	# ---- moving with Shift: its front straight back from the way it goes ----
	for w: Array in [[Vector2(0, -1), 0.0, "away from you (W)"], [Vector2(-1, 0), 0.0, "sideways (A)"], [Vector2(1, 0), 0.9, "sideways (D), looking elsewhere"], [Vector2(0.7, -0.7), -2.2, "at a slant"]]:
		await _be(GRAVE, 2.4)
		player.pivot.rotation.y = w[1]
		var before := player.global_position
		await _hold(w[0], true, 60)
		var going := player.global_position - before
		going.y = 0.0
		check(_off(player.velocity) < 4.0, "moving %s with Shift, its writing faces straight back (%.1f degrees off)" % [w[2], _off(player.velocity)])
	# looking round while moving: it follows the new way
	var top := 0.0
	for i in 60:
		player.pivot.rotation.y += 0.03
		top = maxf(top, await _hold(Vector2(0, -1), true, 1))
	await _hold(Vector2(0, -1), true, 20)
	check(_off(player.velocity) < 6.0 and top < 0.15, "looking round while it goes, it keeps facing back along the way it goes (%.1f degrees off, %.2f rad a step)" % [_off(player.velocity), top])
	var last: float = player.shown_yaw()
	await _hold(Vector2.ZERO, true, 40)
	check(absf(wrapf(player.shown_yaw() - last, -PI, PI)) < 0.12, "stopping with Shift held, it stays the way it was")

	# ---- without Shift, as before ----
	await _be(GRAVE, 1.3)
	await _hold(Vector2(-1, 0), false, 60)
	check(absf(wrapf(player.shown_yaw() - 1.3, -PI, PI)) < 0.001, "without Shift it slides along at whatever angle it had")

	# ---- its front, prop by prop ----
	await _be("medieval/flag_red", 0.4)
	await _hold(Vector2(0, -1), true, 60)
	check(_off(player.velocity) < 4.0 and absf(wrapf(player.shown_yaw() + PI * 0.5, -PI, PI)) < 0.1, "a flag flies side on to you")
	await _be("barrel", 0.4)
	await _hold(Vector2(-1, 0), true, 60)
	check(absf(wrapf(player.shown_yaw() - 0.4, -PI, PI)) < 0.001 and PropLib.front("barrel") == null, "a barrel looks the same all round: it doesn't spin for nothing")
	await _be(PropLib.scaled(GRAVE, 1.5), 2.0)
	await _hold(Vector2(0, -1), true, 60)
	check(player.possessed_type.contains("@") and _off(player.velocity) < 4.0, "one resized in Creative has the same front")
	var lost := []
	for t: String in PropLib.ALL_ROUND + PropLib.FRONT_TURN.keys():
		if not PropLib.TYPES.has(t):
			lost.append(t)
	check(lost.is_empty(), "every prop in the tables is one (%s)" % ", ".join(lost))

	# ---- never into a wall, and it still squeezes through gaps ----
	await _be("furniture/couch", 0.0)
	var d: Vector3 = PropLib.dims("furniture/couch")
	var walls := [_slab(ORG + Vector3(0, 1, d.z * 0.5 + 0.2), Vector3(8, 2, 0.2)), _slab(ORG + Vector3(0, 1, -d.z * 0.5 - 0.2), Vector3(8, 2, 0.2))]
	await frames(3)
	await _hold(Vector2(-1, 0), true, 40)
	check(player.global_position.x < ORG.x - 1.0 and absf(player.global_position.z - ORG.z) < 0.2, "a couch in a corridor its own width goes along it, not turned into the walls (%s)" % (player.global_position - ORG).snapped(Vector3.ONE * 0.01))
	for w: Node in walls:
		w.queue_free()

	player.test_input = {}
	player.unpossess()
	print("\n%s: %d failure(s)" % ["ALL PASSED" if failures == 0 else "SOME FAILED", failures])
	quit(1 if failures > 0 else 0)
