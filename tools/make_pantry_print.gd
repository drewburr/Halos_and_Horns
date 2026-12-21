# Draws what is printed on the kitchen's and dungeon's small goods flat into FineKit.PRINT: the menu, the bottles' and jars'
# labels, the sauces' wraps and the relief of the coin's two faces (grey: how high). Where each goes: FineKit.SHEET.
# Run hidden, then import:   tools\render_hidden.ps1 -s res://tools/make_pantry_print.gd
extends SceneTree

const FK = preload("res://scripts/fine_kit.gd")


class Sheet extends Control:
	var rocker: Font = load("res://assets/fonts/NewRocker-Regular.ttf")
	var inter: Font = load("res://assets/fonts/Inter-Regular.otf")
	var bold: Font = load("res://assets/fonts/Inter-SemiBold.otf")

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 2048, 2048), Color(0.9, 0.88, 0.8))
		_menu(FK.SHEET["menu"])
		_wine(FK.SHEET["wine_brown"], Color(0.93, 0.88, 0.74), Color(0.42, 0.08, 0.08), "Old Brimstone", "RED, BUT ANGRY", "Est. before anyone asked", false)
		_wine(FK.SHEET["wine_green"], Color(0.94, 0.93, 0.84), Color(0.1, 0.27, 0.2), "Cloud Nine", "A HEAVENLY WHITE", "Hints of pear and harp", true)
		_jar(FK.SHEET["jar_A"], Color(0.95, 0.96, 0.98), Color(0.16, 0.36, 0.62), "Manna", "SELF-RAISING", "Falls from the sky, mostly")
		_jar(FK.SHEET["jar_B"], Color(0.96, 0.92, 0.82), Color(0.62, 0.12, 0.08), "Hellfire", "PEPPERCORNS", "One is plenty")
		_jar(FK.SHEET["jar_C"], Color(0.93, 0.87, 0.72), Color(0.32, 0.2, 0.1), "Pickled", "PITCHFORKS", "Mind the points")
		_jar(FK.SHEET["jar_D"], Color(0.99, 0.94, 0.74), Color(0.55, 0.32, 0.04), "Bee Nice", "HOLY HONEY", "From well-behaved bees")
		_sauce(FK.SHEET["ketchup"], Color(0.98, 0.95, 0.88), Color(0.72, 0.05, 0.04), "Sinfully Red", "TOMATO KETCHUP", true)
		_sauce(FK.SHEET["mustard"], Color(0.24, 0.3, 0.12), Color(0.99, 0.86, 0.3), "Halo Yellow", "ENGLISH MUSTARD", false)
		_note(FK.SHEET["note_1"], Color(0.98, 0.93, 0.6), ["Milk", "Eggs", "Souls", "(free range)"])
		_note(FK.SHEET["note_2"], Color(0.96, 0.95, 0.92), ["WHOEVER ATE MY HAM:", "I will find you.", "- Management"])
		_note(FK.SHEET["note_3"], Color(0.75, 0.88, 0.98), ["This is", "NOT a", "fridge.", "Shhh."])
		draw_rect(FK.SHEET["display"], Color(0.03, 0.05, 0.04))
		mid(bold, FK.SHEET["display"].get_center() + Vector2(0, 21), "6:66", 60, Color(0.35, 1.0, 0.55))
		draw_rect(FK.SHEET["badge"], Color(0.93, 0.94, 0.95))
		frame(FK.SHEET["badge"], 5, Color(0.45, 0.47, 0.5), 4)
		mid(rocker, FK.SHEET["badge"].get_center() + Vector2(0, 18), "Hell Freezer", 50, Color(0.12, 0.3, 0.3), 270)
		_coin(FK.SHEET["coin_halo"], true)
		_coin(FK.SHEET["coin_horns"], false)

	func mid(f: Font, at: Vector2, s: String, size: int, col: Color, wide := 0.0) -> void:
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		if wide > 0.0 and w > wide:
			size = int(size * wide / w)
			w = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string(f, at - Vector2(w * 0.5, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

	func frame(r: Rect2, ins: float, col: Color, w: float) -> void:
		draw_rect(r.grow(-ins), col, false, w)

	func halo(c: Vector2, r: float, col: Color, w: float) -> void:
		var p := PackedVector2Array()
		for i in 49:
			var a := TAU * i / 48.0
			p.append(c + Vector2(cos(a) * r, sin(a) * r * 0.36))
		draw_polyline(p, col, w, true)

	func horns(c: Vector2, r: float, col: Color) -> void:
		for s: float in [-1.0, 1.0]:
			var outer := []
			var inner := []
			for i in 13:
				var t := i / 12.0
				var mid_p := Vector2(s * r * (0.32 + 0.52 * sin(t * 1.75)), r * (0.35 - 1.15 * t))
				var th := r * 0.23 * pow(1.0 - t, 0.75) + 0.6
				outer.append(c + mid_p + Vector2(s * th, 0))
				inner.push_front(c + mid_p - Vector2(s * th, 0))
			draw_colored_polygon(PackedVector2Array(outer + inner), col)

	func wing(c: Vector2, s: float, r: float, col: Color) -> void:
		for i in 5:
			var a := -0.75 + 0.34 * i
			var d := Vector2(s * cos(a), sin(a))
			var L := r * (1.0 - 0.13 * i)
			var p := PackedVector2Array()
			for j in 13:
				var t := j / 12.0
				p.append(c + d * L * t + d.orthogonal() * sin(PI * t) * r * 0.1)
			for j in range(11, 0, -1):
				var t := j / 12.0
				p.append(c + d * L * t - d.orthogonal() * sin(PI * t) * r * 0.1)
			draw_colored_polygon(p, col)

	func _menu(r: Rect2) -> void:
		var ink := Color(0.2, 0.12, 0.09)
		var red := Color(0.6, 0.1, 0.08)
		var gold := Color(0.72, 0.52, 0.18)
		draw_rect(r, Color(0.97, 0.94, 0.86))
		frame(r, 26, red, 7)
		frame(r, 40, gold, 3)
		var x := r.get_center().x
		halo(Vector2(x - 66, 152), 40, gold, 9)
		horns(Vector2(x + 66, 160), 40, red)
		mid(rocker, Vector2(x, 292), "The Halo & Hoof", 84, ink, 680)
		mid(inter, Vector2(x, 340), "GOOD FOOD FOR GOOD AND BAD", 27, red, 640)
		draw_line(Vector2(x - 250, 366), Vector2(x + 250, 366), gold, 4)
		var y := 430.0
		var rows := [["To begin", ""], ["Soup of the Damp", "3"], ["Halo Rings, battered", "4"], ["Deviled Eggs (they started it)", "5"],
				["Mains", ""], ["Holy Cheeseburger", "8"], ["Ham on the Lam", "11"], ["T-Bone of Contention", "13"], ["Angel Hair, combed", "7"],
				["Afters", ""], ["Sinnamon Bun", "4"], ["Macarons, tower of", "9"]]
		for q: Array in rows:
			if q[1] == "":
				y += 18
				mid(rocker, Vector2(x, y + 10), q[0], 58, red)
				y += 66
				continue
			draw_string(bold, Vector2(r.position.x + 78, y), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 36, ink)
			var w := bold.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x
			var pw := bold.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x
			var dx := r.position.x + 78 + w + 16
			while dx < r.end.x - 120 - pw:
				draw_circle(Vector2(dx, y - 4), 2.4, Color(ink.r, ink.g, ink.b, 0.6))
				dx += 15
			draw_string(bold, Vector2(r.end.x - 78 - pw, y), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 36, ink)
			y += 56
		draw_line(Vector2(x - 250, 1218), Vector2(x + 250, 1218), gold, 4)
		mid(inter, Vector2(x, 1260), "Prices in gold coin. Tips in heaven.", 30, ink, 640)
		mid(bold, Vector2(x, 1300), "Please do not hide as the cutlery.", 30, red, 640)

	func _wine(r: Rect2, paper: Color, ink: Color, name: String, what: String, small: String, holy: bool) -> void:
		draw_rect(r, paper)
		frame(r, 18, ink, 6)
		frame(r, 30, Color(0.72, 0.55, 0.22), 3)
		var c := r.get_center()
		if holy:
			halo(c + Vector2(0, -150), 58, Color(0.76, 0.57, 0.16), 10)
			wing(c + Vector2(-16, -112), -1.0, 90, ink)
			wing(c + Vector2(16, -112), 1.0, 90, ink)
		else:
			horns(c + Vector2(0, -132), 72, ink)
		mid(rocker, c + Vector2(0, 22), name, 104, ink, 530)
		draw_line(c + Vector2(-190, 48), c + Vector2(190, 48), Color(0.72, 0.55, 0.22), 4)
		mid(bold, c + Vector2(0, 100), what, 44, Color(0.18, 0.14, 0.12), 480)
		mid(inter, c + Vector2(0, 152), small, 32, Color(0.3, 0.25, 0.2), 480)

	func _jar(r: Rect2, paper: Color, ink: Color, name: String, what: String, small: String) -> void:
		draw_rect(r, paper)
		frame(r, 16, ink, 10)
		frame(r, 32, ink, 3)
		var c := r.get_center()
		mid(rocker, c + Vector2(0, -22), name, 130, ink, 500)
		draw_rect(Rect2(c + Vector2(-238, 8), Vector2(476, 74)), ink)
		mid(bold, c + Vector2(0, 62), what, 50, paper, 440)
		mid(inter, c + Vector2(0, 132), small, 34, Color(0.22, 0.18, 0.15), 480)

	func _note(r: Rect2, paper: Color, lines: Array) -> void:
		draw_rect(r, paper)
		var y := r.position.y + 62
		for s: String in lines:
			mid(bold, Vector2(r.get_center().x, y), s, 30, Color(0.14, 0.14, 0.24), r.size.x - 14)
			y += 34

	func _sauce(r: Rect2, paper: Color, ink: Color, name: String, what: String, hot: bool) -> void:
		draw_rect(r, paper)
		draw_rect(Rect2(r.position, Vector2(r.size.x, 22)), ink)
		draw_rect(Rect2(r.position + Vector2(0, r.size.y - 22), Vector2(r.size.x, 22)), ink)
		var c := r.get_center()
		if hot:
			horns(c + Vector2(0, -78), 46, ink)
		else:
			halo(c + Vector2(0, -88), 52, ink, 11)
		mid(rocker, c + Vector2(0, 52), name, 104, ink, 420)
		mid(bold, c + Vector2(0, 106), what, 36, ink, 380)
		for s: float in [-1.0, 1.0]:   # round the sides: what is in it
			var q := c + Vector2(s * 380, -60)
			mid(bold, q, "INGREDIENTS" if s < 0.0 else "WARNING", 24, ink)
			var ls := (["Tomatoes, sugar,", "more sugar, a small", "amount of regret"] if hot else ["Mustard seed, water,", "sunshine, vinegar,", "a clear conscience"]) if s < 0.0 \
					else (["May cause horns.", "Shake before", "being shaken."] if hot else ["Not for polishing", "halos. We checked."])
			for i in ls.size():
				mid(inter, q + Vector2(0, 36 + 30 * i), ls[i], 21, ink)

	# The relief: 0.5 the field, 1 the highest, 0 cut deepest. Soft shoulders, from many thin passes.
	func _coin(r: Rect2, holy: bool) -> void:
		var c := r.get_center()
		draw_rect(r, Color(0.42, 0.42, 0.42))
		for i in 10:
			draw_arc(c, 232 - i, 0, TAU, 120, Color.from_hsv(0, 0, 0.55 + 0.45 * sin(PI * i / 10.0)), 3.0, true)
		for i in 60:   # the beads inside the rim
			var a := TAU * i / 60.0
			for j in 4:
				draw_circle(c + Vector2(cos(a), sin(a)) * 208, 7.0 - j * 1.6, Color.from_hsv(0, 0, 0.5 + 0.13 * j))
		var words := "IN HALO WE TRUST" if holy else "HELL HATH NO REFUND"
		var gap := 5.0
		var total := 0.0
		for ch in words:
			total += bold.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x + gap
		var run := -total * 0.5
		for ch in words:
			var cw := bold.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x + gap
			var a := -PI * 0.5 + (run + cw * 0.5) / 172.0
			run += cw
			draw_set_transform(c + Vector2(cos(a), sin(a)) * 166, a + PI * 0.5, Vector2.ONE)
			var w := bold.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
			draw_string(bold, Vector2(-w * 0.5, 14), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(0.9, 0.9, 0.9))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for i in 7:
			var v := Color.from_hsv(0, 0, 0.5 + 0.075 * i)
			if holy:
				halo(c + Vector2(0, -52), 74, v, 28.0 - 3.6 * i)
				wing(c + Vector2(-20, 44), -1.0, 138 - 3 * i, v)
				wing(c + Vector2(20, 44), 1.0, 138 - 3 * i, v)
				draw_circle(c + Vector2(0, 38), 46 - 5.2 * i, v)
			else:
				horns(c + Vector2(0, 40), 128 - 5.0 * i, v)
				draw_circle(c + Vector2(0, 72), 58 - 6.0 * i, v)
		if holy:
			mid(bold, c + Vector2(0, 142), "1", 60, Color(0.9, 0.9, 0.9))
		else:
			mid(bold, c + Vector2(0, 182), "1", 44, Color(0.9, 0.9, 0.9))
			for s: float in [-1.0, 1.0]:   # a face: two eyes and a grin
				draw_colored_polygon(PackedVector2Array([c + Vector2(s * 9, 74), c + Vector2(s * 34, 60), c + Vector2(s * 28, 80)]), Color(0.2, 0.2, 0.2))
			draw_arc(c + Vector2(0, 82), 26, 0.35, PI - 0.35, 24, Color(0.22, 0.22, 0.22), 6.0, true)


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(2048, 2048)
	vp.msaa_2d = Viewport.MSAA_8X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_root().add_child(vp)
	var c := Sheet.new()
	c.size = Vector2(2048, 2048)
	vp.add_child(c)
	for i in 6:
		await process_frame
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FK.PRINT.get_base_dir()))
	print("pantry print: ", error_string(img.save_png(FK.PRINT)))
	quit()
