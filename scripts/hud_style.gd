# What every HUD mock-up style shares (Dec 20): the clock at the top, the room code, the two skill icons with their keys,
# and the plain numbers a style is fed. Each style (hud_style_relics / _windows / _masks) adds its own gauges.
#   var h := HudRelics.new(); h.setup("demon", ["pour", "fly"], ["Q", "RMB"]); add_child(h)
#   h.show_values({"health": 0.7, "hp": "70 / 100", "sprint": 1.0, "tired": false, "power": 0.4, "clock": "3:53", ...})
# Nothing is redrawn unless a number moved. Sizes are for a screen 1080 high and scale with its height; on very wide
# screens everything stays within WIDEST of the height, so nothing is out at the far edge of your sight.
extends Control

const Relief = preload("res://scripts/hud_relief.gd")
const SkillIcon = preload("res://scripts/hud_skill_icon.gd")
const FONT := preload("res://assets/fonts/Inter-SemiBold.otf")
const WIDEST := 1.95
const COSTS := {"minion": 30.0, "teleport": 60.0, "fire": 35.0, "fear": 55.0, "pour": 40.0, "powder": 35.0}

var team := "demon"
var skills := []
var keys := []
var now := {"health": 1.0, "hp": "", "sprint": 1.0, "tired": false, "power": 1.0, "hurt": 0.0, "low": false,
		"phase": "Hunting", "clock": "4:00", "room": "", "skills": [{}, {}]}
var bare := false          # only the gauges (for the comparison sheet)
var fixed_clock := -1.0
var _icons := []
var _parts := []           # [control, anchor (0..1, 0..1 in the safe box), offset at 1080, size at 1080]
var _text: Control


func setup(new_team: String, loadout: Array, key_names: Array) -> void:
	team = new_team
	skills = loadout
	keys = key_names
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	if not bare:
		for i in skills.size():
			var ic: SkillIcon = SkillIcon.new()
			ic.set_skill(skills[i])
			part(ic, Vector2(1, 1), Vector2(-206 + i * 98, -146), Vector2(88, 88))
			_icons.append(ic)
	_text = Control.new()
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_text.draw.connect(_draw_text)
	add_child(_text)
	resized.connect(_layout)
	_layout()
	_apply()


func _build() -> void:
	pass


func _apply() -> void:
	pass


func _write() -> void:   # a style's own words and numbers, drawn on _text
	pass


func part(c: Control, anchor: Vector2, offset: Vector2, s: Vector2) -> void:
	if bare and anchor.x > 0.9:
		offset.x += 190.0   # (no skill icons beside it)
	_parts.append([c, anchor, offset, s])
	add_child(c)


func safe() -> Rect2:
	var w := minf(size.x, size.y * WIDEST)
	return Rect2((size.x - w) * 0.5, 0, w, size.y)


func unit() -> float:
	return size.y / 1080.0


func spot(anchor: Vector2, offset: Vector2) -> Vector2:
	var b := safe()
	return b.position + b.size * anchor + offset * unit()


func _layout() -> void:
	for p in _parts:
		p[0].position = spot(p[1], p[2])
		p[0].size = p[3] * unit()
		if fixed_clock >= 0.0 and p[0] is Relief:
			p[0].set_param("clock", fixed_clock)
	if _text != null:
		_text.queue_redraw()


func show_values(v: Dictionary) -> void:
	var moved := false
	for k in v:
		if now.get(k) != v[k]:
			now[k] = v[k]
			moved = true
	if not moved:
		return
	_apply()
	for i in _icons.size():
		var s: Dictionary = now["skills"][i] if i < now["skills"].size() else {}
		if s.get("locked", 0.0) > 0.0:
			_icons[i].set_locked(s["locked"])
		elif s.get("left", 0.0) > 0.0:
			_icons[i].set_cooldown(s["left"], s["whole"])
		elif s.get("cost", 0.0) > 0.0 and now["power"] * 100.0 < s["cost"]:
			_icons[i].set_afford(now["power"] * 100.0, s["cost"])
		else:
			_icons[i].set_ready()
	_text.queue_redraw()


func write(t: String, at: Vector2, px: float, c: Color, align := 0.5, outline := 0.24) -> void:
	var fs := int(px * unit())
	var w := FONT.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := at - Vector2(w * align, 0)
	_text.draw_string_outline(FONT, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(maxf(3.0, fs * outline)), Color(0.03, 0.02, 0.05, 0.9 * c.a))
	_text.draw_string(FONT, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)


func _draw_text() -> void:
	_write()
	if bare:
		return
	var u := unit()
	var top := Vector2(size.x * 0.5, 48 * u)
	var fs := int(32 * u)
	var a: String = now["phase"] + "  "
	var wa := FONT.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var wb := FONT.get_string_size(now["clock"], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	write(a, top - Vector2((wa + wb) * 0.5, 0), 32, Color(0.96, 0.92, 0.86), 0.0)
	write(now["clock"], top + Vector2((wa - wb) * 0.5, 0), 32, Color.WHITE, 0.0)
	if now["room"] != "":
		write("Room  %s" % now["room"], Vector2(size.x - 20 * u, 30 * u), 17, Color(1, 1, 1, 0.78), 1.0, 0.24)
	for i in _icons.size():
		_key(_icons[i].position + Vector2(_icons[i].size.x * 0.5, _icons[i].size.y + 21 * u), keys[i])


# The key under a skill: a little key cap, or a mouse with the button to press lit.
func _key(c: Vector2, k: String) -> void:
	var u := unit()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.05, 0.09, 0.88)
	sb.border_color = Color(1, 1, 1, 0.75)
	sb.anti_aliasing_size = 0.8
	sb.set_border_width_all(int(maxf(1, 1.6 * u)))
	if k in ["LMB", "RMB"]:
		var r := Rect2(c - Vector2(10, 14) * u, Vector2(20, 28) * u)
		sb.set_corner_radius_all(int(10 * u))
		_text.draw_style_box(sb, r)
		var lit := StyleBoxFlat.new()
		lit.bg_color = Color(1.0, 0.86, 0.5)
		if k == "RMB":
			lit.corner_radius_top_right = int(8 * u)
		else:
			lit.corner_radius_top_left = int(8 * u)
		_text.draw_style_box(lit, Rect2(c + Vector2(1.0 if k == "RMB" else -8.0, -12) * u, Vector2(7, 10) * u))
		_text.draw_line(c + Vector2(0, -12) * u, c + Vector2(0, -2) * u, Color(1, 1, 1, 0.75), 1.4 * u, true)
		_text.draw_line(c + Vector2(-9, -2) * u, c + Vector2(9, -2) * u, Color(1, 1, 1, 0.75), 1.4 * u, true)
	else:
		var fs := int(17 * u)
		var w := maxf(FONT.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 14 * u, 27 * u)
		sb.set_corner_radius_all(int(6 * u))
		sb.border_width_bottom = int(3.4 * u)
		_text.draw_style_box(sb, Rect2(c - Vector2(w * 0.5, 13.5 * u), Vector2(w, 27 * u)))
		write(k, c + Vector2(0, 5.2 * u), 17, Color.WHITE, 0.5, 0.0)


# How far along a path (0..1) each point lies, for putting things on it: [place, direction].
static func on_path(line: PackedVector2Array, t: float) -> Array:
	var total := 0.0
	for i in range(1, line.size()):
		total += line[i].distance_to(line[i - 1])
	var want := total * t
	for i in range(1, line.size()):
		var d := line[i].distance_to(line[i - 1])
		if want <= d or i == line.size() - 1:
			return [line[i - 1].lerp(line[i], clampf(want / maxf(d, 0.001), 0, 1)), (line[i] - line[i - 1]).normalized()]
		want -= d
	return [line[0], Vector2.RIGHT]
