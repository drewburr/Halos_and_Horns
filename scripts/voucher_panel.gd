# What the player sees of earned looks (v0.13.0; the numbers are progress.gd's, what there is unlocks.gd's):
#   - after an online round, a small quiet strip at the bottom: "+N XP" and why, a level bar, and "Voucher ready"
#     when a level was filled (show_award);
#   - the Rewards panel (the Wardrobe's Rewards button, or the strip's): your level, a voucher's three choices with
#     their baked Wardrobe pictures (pick one to keep), today's and this week's quests, and a box for a tester's code;
#   - locked Wardrobe cards stay in the list, dimmed, with a small drawn padlock; clicking one says how to get it
#     (lock_card).
extends PanelContainer

const Characters = preload("res://scripts/characters.gd")
const Unlocks = preload("res://scripts/unlocks.gd")
const Progress = preload("res://scripts/progress.gd")
const OutfitThumbs = preload("res://scripts/outfit_thumbs.gd")
const Pieces = preload("res://scripts/wardrobe_pieces.gd")

const GOLD := Color(1.0, 0.82, 0.38)
const STRIP_SECONDS := 25.0

var on_change: Callable          # something was unlocked (the Wardrobe refills its tab)
var _box: VBoxContainer
var _chosen := ""


# ---------------- the Rewards panel ----------------

static func open_panel(anchor: Node, changed := Callable()) -> PanelContainer:
	var vp := anchor.get_viewport()
	var p: PanelContainer = vp.get_meta("rewards_panel") if vp.has_meta("rewards_panel") else null
	if p == null or not is_instance_valid(p):
		var layer := CanvasLayer.new()
		layer.layer = 110
		vp.add_child(layer)
		p = load("res://scripts/voucher_panel.gd").new()
		layer.add_child(p)
		vp.set_meta("rewards_panel", p)
	p.on_change = changed
	p.refresh()
	p.visible = true
	return p


func _ready() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.1, 0.13, 0.98)
	sb.border_color = Color(GOLD, 0.5)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(18)
	add_theme_stylebox_override("panel", sb)
	set_anchors_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(720, clampf(get_viewport_rect().size.y * 0.8, 420.0, 820.0))
	add_child(scroll)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_box)


func _center() -> void:
	reset_size()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)


func refresh() -> void:
	if _box == null:
		return
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	var d := Progress.data()
	Unlocks.ensure_started()
	var top := HBoxContainer.new()
	_box.add_child(top)
	var title := _label("Rewards", 28)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var close := Button.new()
	close.text = "Close"
	close.custom_minimum_size = Vector2(100, 36)
	close.pressed.connect(func(): visible = false)
	top.add_child(close)
	_box.add_child(level_bar(true))
	_box.add_child(HSeparator.new())
	var offer := Unlocks.voucher_offer()
	if int(d["vouchers"]) > 0 and not offer.is_empty():
		_box.add_child(_label("Voucher ready%s: pick one to keep." % ("" if int(d["vouchers"]) == 1 else " (%d of them)" % int(d["vouchers"])), 20, GOLD, true))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		_box.add_child(row)
		var keep := Button.new()
		keep.disabled = true
		keep.text = "Click one of the three"
		keep.custom_minimum_size.y = 40
		var group := ButtonGroup.new()
		for it in offer:
			var b := _choice_card(it)
			b.button_group = group
			var id: String = it["id"]
			var nm: String = it["label"]
			b.pressed.connect(func():
				_chosen = id
				keep.disabled = false
				keep.text = "Keep %s" % nm)
			row.add_child(b)
		keep.pressed.connect(func():
			if Unlocks.pick(_chosen):
				_chosen = ""
				if on_change.is_valid():
					on_change.call()
				refresh())
		_box.add_child(keep)
	elif int(d["vouchers"]) > 0:
		_box.add_child(_label("You own everything there is! Your voucher keeps for whatever comes next.", 16, Color(1, 1, 1), true))
	else:
		_box.add_child(_label("No voucher right now: the next one comes with level %d." % (int(d["level"]) + 1), 16, Color(1, 1, 1, 0.7), true))
	_box.add_child(HSeparator.new())
	for pair in [[false, "Today's quests (+%d XP each)" % Progress.DAILY_QUEST_XP], [true, "This week's quests (+%d XP each)" % Progress.WEEKLY_QUEST_XP]]:
		_box.add_child(_label(pair[1], 18))
		for q in Progress.quest_status(pair[0]):
			var l := _label(("   done   " if q[3] else "   %d / %d   " % [q[1], q[2]]) + str(q[0]), 15, Color(0.6, 1.0, 0.6) if q[3] else Color(1, 1, 1, 0.85), true)
			_box.add_child(l)
	_box.add_child(_label("XP comes from online rounds with %d or more players: the round (by how much of it you were in), a win, each demon you redeem, and quests." % Progress.MIN_PLAYERS, 13, Color(1, 1, 1, 0.55), true))
	_box.add_child(HSeparator.new())
	var crow := HBoxContainer.new()
	_box.add_child(crow)
	crow.add_child(_label("Have a code?", 15))
	var edit := LineEdit.new()
	edit.placeholder_text = "Paste it here"
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.secret = false
	crow.add_child(edit)
	var redeem := Button.new()
	redeem.text = "Redeem code"
	crow.add_child(redeem)
	var said := _label("", 14, GOLD, true)
	_box.add_child(said)
	redeem.pressed.connect(func():
		var r := Unlocks.redeem_code(edit.text)
		said.text = r[1]
		if r[0]:
			edit.text = ""
			if on_change.is_valid():
				on_change.call())
	_center.call_deferred()


static func _label(t: String, size: int, col := Color(1, 1, 1), wrap := false) -> Label:
	var l := Label.new()
	l.text = t
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# "Level N", a bar, and how far to the next voucher.
static func level_bar(wide := false) -> Control:
	var d := Progress.data()
	var cost := Progress.level_cost(Unlocks.owned_extra() + int(d["vouchers"]))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	row.add_child(_label("Level %d" % int(d["level"]), 18 if wide else 15, GOLD))
	var bar := ProgressBar.new()
	bar.max_value = cost
	bar.value = int(d["xp"])
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(320 if wide else 200, 14)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := StyleBoxFlat.new()
	fill.bg_color = GOLD.darkened(0.15)
	fill.set_corner_radius_all(4)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(1, 1, 1, 0.1)
	back.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", back)
	row.add_child(bar)
	row.add_child(_label("%d / %d XP" % [int(d["xp"]), cost], 14 if wide else 13, Color(1, 1, 1, 0.7)))
	return row


func _choice_card(it: Dictionary) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(200, 270)
	OutfitThumbs.dress_card(b)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var tr := TextureRect.new()
	tr.texture = picture(it)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(tr)
	var nm := _label(str(it["label"]), 15, Color(1, 1, 1), true)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(nm)
	var what := _label(kind_text(it), 12, Color(1, 1, 1, 0.6), true)
	what.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(what)
	b.tooltip_text = "%s\n%s" % [it["label"], kind_text(it)]
	return b


# "Angel · Head", "Demon · Whole body (head, upper and lower)", "Angel · Halo"...
static func kind_text(it: Dictionary) -> String:
	var role: String = it["role"]
	var k: String = it["kind"]
	var t := ""
	match k:
		"crown":
			t = "Halo" if role == "angel" else "Horns"
		"trail":
			t = "Blessing" if role == "angel" else "Flame"
		"body":
			t = "Whole body (head, upper and lower)"
		_:
			t = Unlocks.KIND_LABELS[k]
	return "%s  ·  %s" % [role.capitalize(), t]


# Its baked Wardrobe picture (assets/wardrobe_thumbs, through the manifest's ids); a colour or flame drawn.
static func picture(it: Dictionary) -> Texture2D:
	var role: String = it["role"]
	var v: String = it["value"]
	match it["kind"]:
		"body":
			var whole := OutfitThumbs.baked("%s-set-%s-%s-%s" % [role, v, v, v])
			return whole if whole != null else OutfitThumbs.baked(Pieces.item_id(role, "head", v))
		"trail":
			return OutfitThumbs.swatch(Characters.trail_color(role, {"trail": v}), true)
		"skin":
			var hex := Characters.skin_hex_of(v)
			return OutfitThumbs.swatch(Color(hex).srgb_to_linear(), false, 0.3) if hex != "" else null
		"crown":
			if v == "none":
				return OutfitThumbs.no_crown()
	return OutfitThumbs.baked(Pieces.item_id(role, str(it["kind"]), v))


# ---------------- the strip after a round ----------------

static func show_award(main, shown: Dictionary) -> void:
	if main == null or not is_instance_valid(main) or DisplayServer.get_name() == "headless":
		return
	var vp: Viewport = main.get_viewport()
	var old = vp.get_meta("award_strip") if vp.has_meta("award_strip") else null
	if old != null and is_instance_valid(old):
		old.get_parent().queue_free()
	var layer := CanvasLayer.new()
	layer.layer = 105
	vp.add_child(layer)
	var strip := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.06, 0.08, 0.78)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(10)
	strip.add_theme_stylebox_override("panel", sb)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	strip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	strip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	strip.offset_top = -110.0
	strip.offset_bottom = -110.0
	layer.add_child(strip)
	vp.set_meta("award_strip", strip)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(col)
	var why := " · ".join(shown.get("lines", []).map(func(l): return "%s +%d" % [l[0], l[1]]))
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 12)
	col.add_child(top)
	top.add_child(_label("+%d XP" % int(shown.get("xp", 0)), 18, GOLD))
	top.add_child(_label(why, 13, Color(1, 1, 1, 0.7)))
	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_theme_constant_override("separation", 12)
	col.add_child(bottom)
	bottom.add_child(level_bar())
	if int(Progress.data()["vouchers"]) > 0:
		var b := Button.new()
		b.text = "Voucher ready"
		b.add_theme_color_override("font_color", GOLD)
		b.pressed.connect(func():
			open_panel(main)
			layer.queue_free())
		bottom.add_child(b)
	var close := Button.new()
	close.text = "×"
	close.flat = true
	close.pressed.connect(func(): layer.queue_free())
	bottom.add_child(close)
	strip.reset_size.call_deferred()
	main.get_tree().create_timer(STRIP_SECONDS).timeout.connect(func():
		if is_instance_valid(layer):
			layer.queue_free())


# ---------------- the Wardrobe's side ----------------

# The Wardrobe's Rewards button (its level and vouchers on it), put in `row`; opening the panel refills the tab.
static func add_button(row: Control, wardrobe: Control, changed: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(110, 38)
	b.tooltip_text = "Your level, vouchers, quests, and a box for codes"
	var label := func():
		var d := Progress.data()
		b.text = "Rewards" + (" (%d)" % int(d["vouchers"]) if int(d["vouchers"]) > 0 else "")
		b.add_theme_color_override("font_color", GOLD if int(d["vouchers"]) > 0 else Color(1, 1, 1))
	label.call()
	wardrobe.visibility_changed.connect(func():
		if wardrobe.visible:
			label.call())
	b.pressed.connect(func():
		open_panel(wardrobe, func():
			label.call()
			if changed.is_valid():
				changed.call()))
	row.add_child(b)
	return b


# A locked card: still there, dimmed, a small padlock in its corner; clicking it says how to get it (in `note`).
static func lock_card(card: Button, note: Label, text: String) -> void:
	for c in card.pressed.get_connections():
		card.pressed.disconnect(c["callable"])
	card.set_pressed_no_signal(false)
	card.pressed.connect(func():
		card.set_pressed_no_signal(false)
		if note != null and is_instance_valid(note):
			note.text = text)
	_append_tip.bind(card, text).call_deferred()   # (after the Wardrobe writes its own tooltip)
	if card.get_child_count() > 0 and card.get_child(0) is CanvasItem:
		(card.get_child(0) as CanvasItem).modulate = Color(0.55, 0.55, 0.6, 0.55)
	var lock := Control.new()   # (drawn, not a glyph: the fallback font has no padlock)
	lock.custom_minimum_size = Vector2(18, 22)
	lock.size = Vector2(18, 22)
	lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lock.position = Vector2(card.custom_minimum_size.x - 26, 32)   # (under a FULL OUTFIT SWAP tag)
	lock.draw.connect(func():
		var c := Color(0.95, 0.9, 0.78)
		lock.draw_rect(Rect2(-2, -2, 22, 26), Color(0.05, 0.05, 0.07, 0.75))
		lock.draw_arc(Vector2(9, 9), 4.5, PI, TAU, 12, c, 2.0, true)
		lock.draw_line(Vector2(4.5, 9), Vector2(4.5, 11.5), c, 2.0)
		lock.draw_line(Vector2(13.5, 9), Vector2(13.5, 11.5), c, 2.0)
		lock.draw_rect(Rect2(2, 11.5, 14, 9), c)
		lock.draw_rect(Rect2(8.1, 14, 1.8, 3.6), Color(0.05, 0.05, 0.07)))
	card.add_child(lock)


static func _append_tip(card: Control, text: String) -> void:
	if is_instance_valid(card):
		card.tooltip_text += "\n" + text
