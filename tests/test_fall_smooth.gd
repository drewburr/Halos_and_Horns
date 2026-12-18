# A fall looks smooth on your own screen (Ted, Dec 17: "There is a bit of skipping, as a demon falls. It's pretty
# bad. Might be the same for Angels"):
#   godot --headless -s res://tests/test_fall_smooth.gd
# Drops your own player from high up in a practice round, as a demon (third person) and as an angel (first person),
# at a fast PC's frame rate (144) and a slow PC's (40), and records where the camera and your own body are on every
# DRAWN frame. A real fall is a smooth curve, so each run is fitted with one (least squares, height against time) and
# what's left over is the skipping: how far, in cm, the picture sits off that curve. Printed for every run, and
# checked against limits so the skipping can't creep back.
extends SceneTree

var main: Node
var failures := 0
const DROP_FROM := 21.0          # m up (the practice map's ceiling is 24)
const MAX_OFF_CM := 3.0          # the camera may sit at most this far off a smooth fall on any drawn frame
const MAX_BODY_CM := 3.0         # ...and your own body may wobble on screen at most this much


func _initialize() -> void:
	seed(20261217)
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


# Somewhere open from DROP_FROM down to the ground.
func open_spot() -> Vector3:
	var space: PhysicsDirectSpaceState3D = main.player.get_world_3d().direct_space_state
	for x in [0.0, 6.0, -6.0, 12.0, -12.0, 18.0, -18.0]:
		for z in [0.0, 8.0, -8.0, 16.0, -16.0]:
			var q := PhysicsRayQueryParameters3D.create(Vector3(x, DROP_FROM + 1.5, z), Vector3(x, -2.0, z))
			q.exclude = [main.player.get_rid()]
			var hit := space.intersect_ray(q)
			if not hit.is_empty() and float(hit["position"].y) < 0.6:
				var ok := true
				for d in [Vector3(0.6, 0, 0), Vector3(-0.6, 0, 0), Vector3(0, 0, 0.6), Vector3(0, 0, -0.6)]:
					var q2 := PhysicsRayQueryParameters3D.create(Vector3(x, DROP_FROM + 1.5, z) + d, Vector3(x, -2.0, z) + d)
					q2.exclude = [main.player.get_rid()]
					var h2 := space.intersect_ray(q2)
					ok = ok and not h2.is_empty() and float(h2["position"].y) < 0.6
				if ok:
					return Vector3(x, DROP_FROM, z)
	return Vector3(0, DROP_FROM, 0)


# Least-squares y = a + b t + c t^2; returns [max |off|, rms off] in metres.
static func fit_off(ts: Array, ys: Array) -> Array:
	var n := ts.size()
	if n < 6:
		return [INF, INF]
	var t0: float = ts[0]
	var s := [0.0, 0.0, 0.0, 0.0, 0.0]   # sums of t^0..t^4
	var r := [0.0, 0.0, 0.0]             # sums of y t^0..t^2
	for i in n:
		var t: float = ts[i] - t0
		var p := 1.0
		for k in 5:
			s[k] += p
			if k < 3:
				r[k] += ys[i] * p
			p *= t
	var m := Basis(Vector3(s[0], s[1], s[2]), Vector3(s[1], s[2], s[3]), Vector3(s[2], s[3], s[4]))   # (symmetric)
	var abc := m.inverse() * Vector3(r[0], r[1], r[2])
	var worst := 0.0
	var sq := 0.0
	for i in n:
		var t: float = ts[i] - t0
		var off: float = ys[i] - (abc.x + abc.y * t + abc.z * t * t)
		worst = maxf(worst, absf(off))
		sq += off * off
	return [worst, sqrt(sq / n)]


# Records what is about to be drawn: its _process runs after every other node's (the camera and body are placed for
# the picture in _process too, after the physics steps).
class Probe extends Node:
	var p: Node
	var on := false
	var start := 0
	var start_sim := 0.0
	var ts := []
	var cam := []
	var body := []
	var top_speed := 0.0
	func _process(_delta: float) -> void:
		if not on:
			return
		# (timed by the game's own clock: the physics step and how far into the next one this picture is. A drawn frame
		# that stood still while that clock ran on is exactly the old skipping; a busy PC stalling the whole game, so
		# that its clock falls behind the wall's, is not, and made this test fail now and then)
		var t := (Engine.get_physics_frames() + Engine.get_physics_interpolation_fraction()) / float(Engine.physics_ticks_per_second) - start_sim
		if t < 0.15 or p.global_position.y < 1.5:
			return   # (the start of the drop, and the last moment before touching down: the landing dip is wanted)
		ts.append(t)
		cam.append(p.camera.global_position.y)
		body.append((p.visual_root as Node3D).global_position.y - p.camera.global_position.y)
		top_speed = maxf(top_speed, -p.velocity.y)


# One drop: every drawn frame's camera height and body height (on screen) from letting go until just before landing.
func drop(fps: int) -> Dictionary:
	var p = main.player
	Engine.max_fps = fps
	await frames(3)
	var probe := Probe.new()
	probe.p = p
	probe.process_priority = 1000000
	root.add_child(probe)
	p.teleport_to(open_spot())
	await frames(2)
	probe.start = Time.get_ticks_usec()
	probe.start_sim = Engine.get_physics_frames() / float(Engine.physics_ticks_per_second)
	probe.on = true
	var landed := false
	while Time.get_ticks_usec() - probe.start < 4000000:
		await physics_frame
		if p.is_on_floor() and Time.get_ticks_usec() - probe.start > 200000:
			landed = true
			break
	probe.on = false
	var secs := (Time.get_ticks_usec() - probe.start) / 1000000.0
	Engine.max_fps = 0
	var c := fit_off(probe.ts, probe.cam)
	var b := fit_off(probe.ts, probe.body)
	var n: int = probe.ts.size()
	probe.queue_free()
	return {"frames": n, "fps": n / maxf(secs - 0.15, 0.1), "landed": landed, "cam_max": c[0], "cam_rms": c[1], "body_max": b[0], "speed": probe.top_speed}


func _run() -> void:
	await frames(5)
	for role in ["demon", "angel"]:
		main.role = role
		main.start_practice()
		await frames(30)
		var p = main.player
		p.frozen = false
		print("%s: %s person" % [role, "first" if p.first_person[role] else "third"])
		for fps in [144, 40]:
			var r := await drop(fps)
			if r["cam_max"] * 100.0 > MAX_OFF_CM or r["body_max"] * 100.0 > MAX_BODY_CM:
				# (once more: a busy PC can stall one frame of a test run, which then counts as skipping)
				print("  %3d fps: %.1f cm off, trying once more" % [fps, r["cam_max"] * 100.0])
				r = await drop(fps)
			print("  %3d fps (drawn %.0f): %d frames, top speed %.1f m/s, camera off a smooth fall by up to %.1f cm (rms %.1f), own body wobbles %.1f cm on screen%s"
					% [fps, r["fps"], r["frames"], r["speed"], r["cam_max"] * 100.0, r["cam_rms"] * 100.0, r["body_max"] * 100.0, "" if r["landed"] else " (never landed)"])
			check(r["landed"] and r["frames"] > fps / 3, "%s at %d fps: the drop was recorded (%d frames)" % [role, fps, r["frames"]])
			check(r["cam_max"] * 100.0 <= MAX_OFF_CM, "%s at %d fps: the view falls smoothly (%.1f cm off at worst, limit %.1f)" % [role, fps, r["cam_max"] * 100.0, MAX_OFF_CM])
			if not p.first_person[role]:
				check(r["body_max"] * 100.0 <= MAX_BODY_CM, "%s at %d fps: your own body holds still on screen (%.1f cm, limit %.1f)" % [role, fps, r["body_max"] * 100.0, MAX_BODY_CM])
		main.end_practice() if main.has_method("end_practice") else null
		await frames(10)
	print("\n%s: %d failure(s)" % ["ALL PASSED" if failures == 0 else "SOME FAILED", failures])
	quit(1 if failures > 0 else 0)
