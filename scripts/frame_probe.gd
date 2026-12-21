# Opt-in timing of the loading screens (Dec 20, Ted's RL #5: "it's jittery"). Off unless HH_FRAME_LOG=1 is set.
# Long main-thread work is marked with `FrameProbe.note("what")`; the loading screen calls `frame()` once a frame. At the
# end (`report()`, when a loading screen goes) it prints the longest frames, each with the longest piece of marked work
# in it, and the longest pieces of work overall (headless runs have no real frames, so those are what count there).
#   HH_FRAME_LOG=1 godot ...      (then look for "frames:" in the log)
# (No class_name: use it through `const FrameProbe = preload("res://scripts/frame_probe.gd")`.)
extends RefCounted

static var on := OS.get_environment("HH_FRAME_LOG") == "1"
static var _seg_label := ""
static var _seg_us := 0
static var _frame_us := 0
static var _frame_top := ""
static var _frame_top_us := 0
static var _frame_sum_us := 0
static var _frames: Array = []     # [ms, top label, top ms]
static var _segs: Array = []       # [ms, label]
static var _start_us := 0
static var _hooked := false


# Main-thread work called `what` starts now (and whatever was marked before ends).
static func note(what: String) -> void:
	if not on:
		return
	var now := Time.get_ticks_usec()
	if _seg_label != "":
		var d := now - _seg_us
		_segs.append([d / 1000.0, _seg_label])
		_frame_sum_us += d
		if d > _frame_top_us:
			_frame_top_us = d
			_frame_top = _seg_label
	_seg_label = what
	_seg_us = now


# Once a frame, from the loading screen's _process.
static func frame() -> void:
	if not on:
		return
	if not _hooked:
		_hooked = true
		RenderingServer.frame_pre_draw.connect(func(): note("drawing"))
		RenderingServer.frame_post_draw.connect(func(): note(""))
	var now := Time.get_ticks_usec()
	note("")
	if _frame_us == 0:
		_start_us = now
	else:
		_frames.append([(now - _frame_us) / 1000.0, _frame_top, _frame_top_us / 1000.0, (now - _frame_us - _frame_sum_us) / 1000.0])
	_frame_us = now
	_frame_top = ""
	_frame_top_us = 0
	_frame_sum_us = 0


static func report(title: String) -> void:
	if not on or (_frames.is_empty() and _segs.is_empty()):
		return
	note("")
	var total := (_frame_us - _start_us) / 1000.0
	_frames.sort_custom(func(a, b): return a[0] > b[0])
	_segs.sort_custom(func(a, b): return a[0] > b[0])
	var over := 0
	for f in _frames:
		if f[0] > 33.4:
			over += 1
	print("frames: %s: %d frames in %.0f ms, %d over 33 ms" % [title, _frames.size(), total, over])
	for f in _frames.slice(0, 8):
		print("frames:   %7.1f ms  (longest work in it: %s %.1f ms; unmarked %.1f ms)" % [f[0], f[1] if f[1] != "" else "-", f[2], f[3]])
	for s in _segs.slice(0, 25).filter(func(s): return s[0] > 40.0):
		print("frames:   work %7.1f ms  %s" % [s[0], s[1]])
	_frames.clear()
	_segs.clear()
	_frame_us = 0
