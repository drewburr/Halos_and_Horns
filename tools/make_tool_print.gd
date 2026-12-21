# Draws what is printed on the tools flat into ToolProps.PRINT: paint labels, the tape's inches, plates and stamps. Where each
# goes: tool_shapes.gd SHEET. Run hidden, then import:   tools\render_hidden.ps1 -s res://tools/make_tool_print.gd
extends SceneTree

const TS = preload("res://scripts/tool_shapes.gd")
const OUT := "res://assets/textures/tools/print.png"


class Sheet extends Control:
	var rocker: Font = load("res://assets/fonts/NewRocker-Regular.ttf")
	var inter: Font = load("res://assets/fonts/Inter-Regular.otf")
	var bold: Font = load("res://assets/fonts/Inter-SemiBold.otf")

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1024, 1024), Color(0.5, 0.5, 0.5))
		_paint(TS.SHEET["white"], Color(0.95, 0.96, 0.98), Color(0.16, 0.34, 0.6), Color(0.78, 0.86, 0.95), "Cloud White", "HEAVENLY MATT, FOR HALOS AND CEILINGS", "Two coats. Angels: three, you'll look")
		_paint(TS.SHEET["red"], Color(0.14, 0.09, 0.09), Color(0.96, 0.8, 0.5), Color(0.68, 0.06, 0.05), "Sinner's Scarlet", "HIGH GLOSS, LOW MORALS", "Never quite dries. Neither do your tears")
		var r: Rect2 = TS.SHEET["tape"]
		draw_rect(r, Color(0.98, 0.83, 0.2))
		for i in 65:
			var x := r.position.x + r.size.x * i / 64.0
			var h := 40.0 if i % 8 == 0 else 26.0 if i % 4 == 0 else 15.0
			draw_line(Vector2(x, r.position.y), Vector2(x, r.position.y + h), Color(0.08, 0.07, 0.06), 3.0 if i % 8 == 0 else 2.0)
			draw_line(Vector2(x, r.end.y), Vector2(x, r.end.y - h * 0.3), Color(0.08, 0.07, 0.06), 2.0)
		for i in 8:
			_text(bold, r.position + Vector2(r.size.x * (i + 0.5) / 8.0, 54), "666" if i == 5 else str(i + 1), 34, Color(0.75, 0.05, 0.04) if i == 5 else Color(0.08, 0.07, 0.06))
		r = TS.SHEET["box"]
		draw_rect(r, Color(0.93, 0.9, 0.82))
		draw_rect(r.grow(-7), Color(0.12, 0.1, 0.1), false, 5)
		_text(rocker, r.get_center() + Vector2(0, 8), "Nuts & Bolts", 72, Color(0.1, 0.09, 0.09), 380)
		_text(bold, r.get_center() + Vector2(0, 46), "OF GOOD AND EVIL", 27, Color(0.62, 0.08, 0.06), 380)
		r = TS.SHEET["level"]
		draw_rect(r, Color(0.09, 0.09, 0.1))
		_text(rocker, r.get_center() + Vector2(0, 20), "On the Level", 62, Color(0.98, 0.8, 0.14), 390)
		r = TS.SHEET["drill"]
		draw_rect(r, Color(0.09, 0.09, 0.1))
		_text(rocker, r.get_center() + Vector2(0, 4), "Drill Sergeant", 46, Color(0.97, 0.94, 0.88), 280)
		_text(bold, r.get_center() + Vector2(0, 38), "66.6 V  NO BACKTALK", 20, Color(0.98, 0.5, 0.12), 280)
		r = TS.SHEET["reel"]
		draw_rect(r, Color(0.8, 0.81, 0.84))
		var c := r.get_center()
		draw_circle(c, 112, Color(0.12, 0.12, 0.14))
		draw_circle(c, 103, Color(0.72, 0.08, 0.06))
		_text(rocker, c + Vector2(0, -12), "Inch", 66, Color(0.98, 0.93, 0.85), 180)
		_text(rocker, c + Vector2(0, 40), "& a Mile", 46, Color(0.98, 0.82, 0.3), 180)
		_text(bold, c + Vector2(0, 74), "26 FT", 26, Color(0.98, 0.93, 0.85))
		r = TS.SHEET["saw"]
		draw_rect(r, Color(0.8, 0.81, 0.83))
		_text(rocker, r.get_center() + Vector2(0, 6), "Old Sawbones", 60, Color(0.25, 0.26, 0.3), 380)
		_text(bold, r.get_center() + Vector2(0, 44), "8 POINTS  NO REGRETS", 24, Color(0.25, 0.26, 0.3), 380)
		r = TS.SHEET["axe"]
		draw_rect(r, Color(0.96, 0.72, 0.08))
		draw_rect(r.grow(-5), Color(0.08, 0.07, 0.07), false, 4)
		_text(rocker, r.get_center() + Vector2(0, -2), "Split", 54, Color(0.08, 0.07, 0.07), 180)
		_text(rocker, r.get_center() + Vector2(0, 42), "Decision", 40, Color(0.7, 0.07, 0.05), 180)
		r = TS.SHEET["nails"]
		draw_rect(r, Color(0.94, 0.9, 0.78))
		draw_rect(r.grow(-7), Color(0.2, 0.17, 0.14), false, 4)
		_text(rocker, r.get_center() + Vector2(0, -8), "Nailed It", 66, Color(0.15, 0.12, 0.1), 270)
		_text(bold, r.get_center() + Vector2(0, 30), "ASSORTED, ALL POINTY", 23, Color(0.62, 0.08, 0.06), 270)
		_text(inter, r.get_center() + Vector2(0, 62), "Hats not included", 21, Color(0.25, 0.2, 0.17), 270)
		r = TS.SHEET["brush"]
		draw_rect(r, Color(0.72, 0.09, 0.07))
		_text(rocker, r.get_center() + Vector2(0, 18), "Close Shave No. 6", 50, Color(0.98, 0.85, 0.5), 400)
		r = TS.SHEET["vial"]
		draw_rect(r, Color(0.09, 0.09, 0.1))
		_text(bold, r.get_center() + Vector2(0, 12), "HONEST", 34, Color(0.8, 0.95, 0.35), 150)

	func _text(f: Font, at: Vector2, s: String, size: int, col: Color, wide := 0.0) -> void:
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		if wide > 0.0 and w > wide:
			size = int(size * wide / w)
			w = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string(f, at - Vector2(w * 0.5, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

	func _paint(r: Rect2, paper: Color, ink: Color, band: Color, name: String, what: String, small: String) -> void:
		draw_rect(r, paper)
		draw_rect(Rect2(r.position, Vector2(r.size.x, 26)), band)
		draw_rect(Rect2(r.position + Vector2(0, r.size.y - 26), Vector2(r.size.x, 26)), band)
		var c := r.get_center()
		_text(rocker, c + Vector2(0, 14), name, 92, ink, 440)
		_text(bold, c + Vector2(0, 52), what, 21, ink, 420)
		_text(inter, c + Vector2(0, 82), small, 18, ink, 400)


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(1024, 1024)
	vp.msaa_2d = Viewport.MSAA_8X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_root().add_child(vp)
	var c := Sheet.new()
	c.size = Vector2(1024, 1024)
	vp.add_child(c)
	for i in 6:
		await process_frame
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()))
	print("tool print: ", error_string(img.save_png(OUT)))
	quit()
