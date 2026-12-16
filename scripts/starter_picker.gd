# The first-start choice (Ted, Dec 16): all four angel starter sets and all four demon ones, side by side with their baked
# Wardrobe pictures; the player keeps TWO of each team (Unlocks.STARTERS_KEPT), each a full set with its own crown,
# blessing or flame and colour. Sets already owned (players from v0.13.0-v0.13.8 had one a team) are ticked and fixed,
# so they pick one more. It comes up over the main menu whenever Unlocks.needs_starters() (main._show_menu), and can't be
# closed without choosing: it is a few seconds and there is nothing to wear until it's done. Headless runs never see it.
extends PanelContainer

const Unlocks = preload("res://scripts/unlocks.gd")
const Characters = preload("res://scripts/characters.gd")
const OutfitThumbs = preload("res://scripts/outfit_thumbs.gd")
const Pieces = preload("res://scripts/wardrobe_pieces.gd")

const GOLD := Color(1.0, 0.82, 0.38)

var _picked := {"angel": [], "demon": []}   # sets ticked this time (not the ones already owned)
var _cards := {"angel": {}, "demon": {}}     # role -> set -> Button
var _keep: Button
var _box: VBoxContainer


static func open_if_needed(anchor: Node) -> void:
	if not Unlocks.needs_starters():
		return
	var vp := anchor.get_viewport()
	if vp.has_meta("starter_picker") and is_instance_valid(vp.get_meta("starter_picker")):
		return
	var layer := CanvasLayer.new()
	layer.layer = 115
	vp.add_child(layer)
	var p: PanelContainer = load("res://scripts/starter_picker.gd").new()
	layer.add_child(p)
	vp.set_meta("starter_picker", p)


func _ready() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.1, 0.13, 0.98)
	sb.border_color = Color(GOLD, 0.5)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(18)
	add_theme_stylebox_override("panel", sb)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 10)
	add_child(_box)
	_box.add_child(_label("Pick your starting looks", 28, GOLD))
	_box.add_child(_label("Choose two full sets for each team. They're yours for good, and you can mix their pieces in the "
			+ "Wardrobe. Everything else comes from vouchers as you play.", 15, Color(1, 1, 1, 0.8), true))
	for role in ["angel", "demon"]:
		_team_row(role)
	_keep = Button.new()
	_keep.custom_minimum_size = Vector2(0, 44)
	_keep.pressed.connect(_on_keep)
	_box.add_child(_keep)
	_update()
	_center.call_deferred()


func _center() -> void:
	reset_size()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)


func _team_row(role: String) -> void:
	_box.add_child(HSeparator.new())
	_box.add_child(_label("Angels" if role == "angel" else "Demons", 20, Color(1, 1, 1)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_box.add_child(row)
	var owned := Unlocks.owned_starters(role)
	for s in Unlocks.STARTERS[role]:
		var b := Button.new()
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(160, 210)
		OutfitThumbs.dress_card(b)
		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(v)
		var tr := TextureRect.new()
		tr.texture = OutfitThumbs.baked("%s-set-%s-%s-%s" % [role, s, s, s])
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
		var nm := _label(Characters.head_label(s, role), 15, Color(1, 1, 1))
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(nm)
		if s in owned:
			b.button_pressed = true
			b.disabled = true
			b.tooltip_text = "Already yours"
			var mine := _label("Already yours", 12, GOLD)
			mine.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(mine)
		else:
			b.toggled.connect(func(on): _toggle(role, s, on))
		_cards[role][s] = b
		row.add_child(b)


func _toggle(role: String, s: String, on: bool) -> void:
	var have: Array = _picked[role]
	if on and not s in have:
		have.append(s)
		var limit := Unlocks.STARTERS_KEPT - Unlocks.owned_starters(role).size()
		while have.size() > limit:   # a third tick lets go of the oldest one (no dead clicks)
			var drop: String = have.pop_front()
			_cards[role][drop].set_pressed_no_signal(false)
	elif not on:
		have.erase(s)
	_update()


func _left(role: String) -> int:
	return maxi(0, Unlocks.STARTERS_KEPT - Unlocks.owned_starters(role).size() - _picked[role].size())


func _update() -> void:
	var a := _left("angel")
	var d := _left("demon")
	_keep.disabled = a + d > 0
	if a + d == 0:
		_keep.text = "Keep these"
	else:
		var parts := []
		if a > 0:
			parts.append("%d more angel set%s" % [a, "" if a == 1 else "s"])
		if d > 0:
			parts.append("%d more demon set%s" % [d, "" if d == 1 else "s"])
		_keep.text = "Pick " + " and ".join(parts)


func _on_keep() -> void:
	if _left("angel") + _left("demon") > 0:
		return
	for role in ["angel", "demon"]:
		Unlocks.choose_starters(role, _picked[role])
	var vp := get_viewport()
	if vp.has_meta("starter_picker"):
		vp.remove_meta("starter_picker")
	get_parent().queue_free()


static func _label(t: String, size: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = t
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 700
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
