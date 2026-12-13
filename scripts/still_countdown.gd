# The forced idle taunt's heads-up (the other note-writer, Dec 13: "remove all words and just show a 5 second
# countdown at the end of which a taunt just occurs"): a demon that has sat still nearly long enough gets a big,
# plain 5, 4, 3, 2, 1 in the middle of its own screen, and the taunt comes as it runs out. The host still decides
# when (net_game.gd `_check_still_demons`, STILL_WARNING before); this only counts down on the demon's own screen.
# Moving more than the host's half a metre stops it (the host starts its count again then too).
extends Label

const MOVE_LIMIT := 0.5    # metres: net_game.gd's still check

var _end := 0.0            # (ticks, in seconds) when the count reaches nothing
var _watch: Node3D         # our own player
var _from := Vector3.ZERO  # where they were when it started


func _init() -> void:
	name = "StillCountdown"
	add_theme_font_size_override("font_size", 120)
	add_theme_constant_override("outline_size", 14)
	add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	add_theme_color_override("font_color", Color(1.0, 0.96, 0.9))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	set_anchors_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	custom_minimum_size = Vector2(240, 160)
	position.y -= 150
	visible = false
	set_process(false)


func start(seconds: float, watch: Node3D) -> void:
	_end = Time.get_ticks_msec() / 1000.0 + clampf(seconds, 0.0, 10.0)
	_watch = watch
	_from = watch.global_position if is_instance_valid(watch) else Vector3.ZERO
	visible = true
	set_process(true)
	_tick()


func stop() -> void:
	visible = false
	text = ""
	set_process(false)


func counting() -> bool:
	return visible


func _process(_delta: float) -> void:
	_tick()


func _tick() -> void:
	var left := _end - Time.get_ticks_msec() / 1000.0
	if left <= 0.0 or not is_instance_valid(_watch) or not _watch.is_inside_tree() \
			or _watch.global_position.distance_to(_from) > MOVE_LIMIT:
		stop()
		return
	text = str(ceili(left))
