# Work done off the main thread so the loading screen keeps moving (Dec 20, Ted's RL #5: "divert one thread to this
# screen... Right now, it's jittery").
# Godot draws from the main thread, so a screen only moves while the main thread is free: the heavy building is what
# goes elsewhere. `run` puts `work` (which builds and returns something NOT in the tree: a node, a dictionary of sounds)
# on a worker through bg_tasks.gd, and the main thread waits for it a frame at a time, then gets what it returned:
#   var chapel: Node3D = await OffMain.run(func(): return HollowBuildings.make("chapel", 0), "title chapel")
# Headless runs (the tests) and the -s tools build on the spot (so a headless _ready still runs in one go, as before).
# Main-thread code that builds map pieces itself (main.load_map) calls `wait()` first, so the two never touch the
# building scripts' shared caches at the same time.
# A worker's graphics calls that give something back (surface_get_arrays, MultiMesh.get_instance_transform, a shader's
# uniform list) are answered by the main thread, which by itself looks once a frame: 16.7 ms a call instead of 0.004
# (measured Dec 20; a ground piece asks a thousand times). So while the main thread waits here it keeps answering, for
# `serve_ms` of every frame. Built so, a piece takes as long as on the main thread, and the frames go on.
# One piece of work at a time (`_one`): the building scripts share caches.
# (Its own file, not in bg_tasks.gd: that one feeds the crowns' piece hash, tools/make_piece_hashes.gd.)
# (No class_name: use it through `const OffMain = preload("res://scripts/off_main.gd")`.)
extends RefCounted

const BgTasks = preload("res://scripts/bg_tasks.gd")
const FrameProbe = preload("res://scripts/frame_probe.gd")

static var _busy := 0                  # run() tasks still going (the worker counts itself out: _lock)
static var _lock := Mutex.new()
static var _one := Mutex.new()         # held by the worker at work
static var serve_ms := 3.0             # (main.gd: more under a loading screen, when the main thread has nothing else to do)


# `always`: on a worker in headless runs and tools too (the map's pieces: tests/test_map_later.gd runs that path).
static func run(work: Callable, what := "", always := false) -> Variant:
	if OS.get_thread_caller_id() != OS.get_main_thread_id() or (not always and (DisplayServer.get_name() == "headless"
			or "-s" in OS.get_cmdline_args() or "--script" in OS.get_cmdline_args())):
		return work.call()
	var out := []   # [what work returned] once it is done
	_lock.lock()
	_busy += 1
	_lock.unlock()
	BgTasks.add(func():
		_one.lock()
		var got = work.call()
		_one.unlock()
		_lock.lock()
		out.append(got)
		_busy -= 1
		_lock.unlock(), what)
	var tree := Engine.get_main_loop() as SceneTree
	while true:
		var until := Time.get_ticks_usec() + int(serve_ms * 1000.0)
		while true:
			_lock.lock()
			var done := not out.is_empty()
			_lock.unlock()
			if done:
				return out[0]
			if Time.get_ticks_usec() >= until and DisplayServer.get_name() != "headless":
				break   # (headless, no frames till it is done: Godot's stand-in renderer there loses meshes made on two threads at once)
			RenderingServer.force_sync()
		FrameProbe.note("")
		await tree.process_frame
		FrameProbe.note("after " + what)
	return null


# Main thread, before building map pieces (or anything sharing their caches) itself: waits for any run() work.
static func wait() -> void:
	if OS.get_thread_caller_id() != OS.get_main_thread_id():
		return
	BgTasks.serve_until(func() -> bool:
		_lock.lock()
		var n := _busy
		_lock.unlock()
		return n > 0)
