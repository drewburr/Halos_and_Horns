# Shows one of hud_relief.gd's pictures by drawing it into a picture of its own only when it changed; on every other frame
# the screen just gets that picture again, one textured square. What flows (lava, holy light, blood) is redrawn FLOW_FPS
# times a second while there is any, and not at all on Low and Potato.
#   var p := HudPicture.new(); p.show_picture(relief); add_child(p)
#   p.put(place, size)        # in the parent's units
#   p.tick(seconds, flowing)  # once a frame: redraws if something changed
extends Control

const Relief = preload("res://scripts/hud_relief.gd")
const Graphics = preload("res://scripts/graphics.gd")
const FLOW_FPS := 15.0

static var _blend: CanvasItemMaterial
var pic: Relief
var redraws := 0             # (counted for the tests)
var _view: SubViewport
var _flowed := 0.0
var _px := Vector2i.ZERO


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _blend == null:
		_blend = CanvasItemMaterial.new()
		_blend.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	material = _blend


func show_picture(p: Relief) -> void:
	pic = p
	_view = SubViewport.new()
	_view.transparent_bg = true
	_view.disable_3d = true
	_view.gui_disable_input = true
	_view.size = Vector2i(8, 8)
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	_view.add_child(pic)


func put(at: Vector2, s: Vector2) -> void:
	position = at.round()
	size = s


func tick(seconds: float, flowing := false) -> void:
	if pic == null or not is_visible_in_tree():
		return
	# (as many real pixels as it covers: the interface can be scaled in Settings)
	var k := get_viewport().get_final_transform().get_scale().x
	var px := Vector2i((size * k).round()).max(Vector2i(4, 4))
	if px != _px:
		_px = px
		_view.size = px
		pic.size = Vector2(px)
		pic.stale = true
		queue_redraw()
	var flow := flowing and Graphics.quality > 0 and seconds - _flowed >= 1.0 / FLOW_FPS
	if not pic.stale and not flow:
		return
	if flowing:
		_flowed = seconds
		pic.set_param("clock", fmod(seconds, 600.0))
	pic.stale = false
	redraws += 1
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _draw() -> void:
	if _view != null:
		draw_texture_rect(_view.get_texture(), Rect2(Vector2.ZERO, size), false)
