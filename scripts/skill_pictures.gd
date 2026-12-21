# Every skill's icon as a small texture, for buttons and lists (the lobby's skill pickers, the shrine): all drawn once into
# one picture by hud_skill_icon.gd, and never again. Ted, Dec 20: "The icons for the skills could also be applied to the
# Lobby screens where you choose your skills. Same with the Shrine."
#   SkillPictures.of(some_node_in_the_game, "dash")   -> Texture2D
extends RefCounted

const SkillIcon = preload("res://scripts/hud_skill_icon.gd")
const CELL := 64             # (shown at 32 to 36: still sharp with the interface scaled up)
const COLUMNS := 6

static var _view: SubViewport
static var _cut := {}        # id -> its AtlasTexture


static func ids() -> Array:
	return SkillIcon.ANGELS + SkillIcon.DEMONS


static func of(home: Node, id: String) -> Texture2D:
	if not is_instance_valid(_view):
		_draw_all(home)
	return _cut.get(id)


static func _draw_all(home: Node) -> void:
	_cut.clear()
	_view = SubViewport.new()
	_view.name = "SkillPictures"
	_view.transparent_bg = true
	_view.disable_3d = true
	_view.gui_disable_input = true
	_view.size = Vector2i(COLUMNS * CELL, ceili(float(ids().size()) / COLUMNS) * CELL)
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	home.add_child(_view)
	var n := 0
	for id in ids():
		var ic: SkillIcon = SkillIcon.new()
		_view.add_child(ic)
		var at := Vector2(n % COLUMNS, n / COLUMNS) * CELL
		ic.position = at + Vector2.ONE
		ic.size = Vector2(CELL - 2, CELL - 2)
		ic.set_skill(id)
		var t := AtlasTexture.new()
		t.atlas = _view.get_texture()
		t.region = Rect2(at, Vector2(CELL, CELL))
		_cut[id] = t
		n += 1
