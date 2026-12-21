# A drop-down that opens a short list of groups, each with its own sub-menu (Creative's ground Kind and effect kind:
# Ted, RL 27). Looks like an OptionButton (the chosen item's name and a ▾); `picked(id)` when one is chosen.
# The group the current item is in is marked ●, and opening the menu puts the mouse's first stop on it.
extends Button

signal picked(id: String)

var groups := []            # [[group name, [[id, label], ...]], ...] (creative_menus.picker_groups)
var current := ""
var _menu: PopupMenu
var _subs := []             # one PopupMenu per group
var _built_for := ""


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	clip_text = true
	text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size.x = 150
	pressed.connect(open)


func set_groups(g: Array) -> void:
	groups = g
	_built_for = ""


func select_id(id: String) -> void:
	current = id
	text = label_of(id) + "  ▾"
	tooltip_text = label_of(id) + ("\n(%s)" % group_of(id) if group_of(id) != "" else "")


func label_of(id: String) -> String:
	for g in groups:
		for it in g[1]:
			if str(it[0]) == id:
				return str(it[1])
	return id


func group_of(id: String) -> String:
	for g in groups:
		for it in g[1]:
			if str(it[0]) == id:
				return str(g[0])
	return ""


func _build() -> void:
	var sig := str(groups) + "|" + current
	if sig == _built_for and _menu != null:
		return
	_built_for = sig
	if _menu != null:
		_menu.queue_free()
	_subs.clear()
	_menu = PopupMenu.new()
	_menu.name = "Groups"
	add_child(_menu)
	var cur_group := group_of(current)
	for gi in groups.size():
		var g: Array = groups[gi]
		var sub := PopupMenu.new()
		sub.name = "Group%d" % gi
		for ii in (g[1] as Array).size():
			var it: Array = g[1][ii]
			sub.add_radio_check_item(str(it[1]), ii)
			sub.set_item_checked(ii, str(it[0]) == current)
			sub.set_item_metadata(ii, str(it[0]))
		sub.index_pressed.connect(func(ii): _choose(str(sub.get_item_metadata(ii))))
		_subs.append(sub)
		_menu.add_submenu_node_item(("● " if str(g[0]) == cur_group else "    ") + "%s  (%d)" % [g[0], (g[1] as Array).size()], sub)


func _choose(id: String) -> void:
	_menu.hide()
	if id == current:
		return
	select_id(id)
	picked.emit(id)


# Opens under the button (also what tests and the screenshot tool call).
func open() -> void:
	_build()
	var at := get_screen_position() + Vector2(0, size.y)
	_menu.popup(Rect2i(Vector2i(at), Vector2i(int(size.x), 0)))
	var cg := group_of(current)
	for gi in groups.size():
		if str(groups[gi][0]) == cg:
			_menu.set_focused_item(gi)


# For tests and the screenshot tool: open one group's sub-menu too.
func open_group(name: String) -> void:
	open()
	for gi in groups.size():
		if str(groups[gi][0]) == name:
			_menu.set_focused_item(gi)
			# (beside its row, the way hovering it opens it)
			var row_h := float(_menu.size.y) / maxf(1.0, float(groups.size()))
			var sub: PopupMenu = _subs[gi]
			sub.popup(Rect2i(_menu.position + Vector2i(_menu.size.x - 4, int(row_h * gi)), Vector2i.ZERO))


func close() -> void:
	if _menu != null:
		for s in _subs:
			(s as PopupMenu).hide()
		_menu.hide()


# Picks as if clicked (tests).
func pick(id: String) -> void:
	_build()
	_choose(id)
