# The HUD mock-ups as pictures (Dec 20): the three styles side by side, the skill icons, and each style over the game.
#   tools/render_hidden.ps1 --audio-driver Dummy -s res://tools/hud_sheets.gd '--' --bg=<folder of world renders> --out=<folder> [--only=1,2,3,4]
# The world renders (D_0, A_0 at 1920x1080 and Dw_0, Aw_0 at 2560x1080, .png) are pictures of the game with no HUD.
extends SceneTree

const Icon = preload("res://scripts/hud_skill_icon.gd")
const Skills = preload("res://scripts/skills.gd")
const EffectIcons = preload("res://scripts/effect_icons.gd")
const FONT := preload("res://assets/fonts/Inter-SemiBold.otf")
const TITLE := preload("res://assets/fonts/NewRocker-Regular.ttf")
const STYLES := [
	["A", "Relics", "relics", "Demon: horned heart = health, tail = sprint, molten horn = Hatred", "Angel: quill feather = sprint, winged vial = Blessing (ten marks)"],
	["B", "Stained glass", "windows", "Demon: ruby window = health, bat fan = sprint, iron rose = Hatred", "Angel: feather fan = sprint, gilt rose = Blessing (ten petals)"],
	["C", "The mask", "masks", "Demon: face = health, flame ruff = sprint, horns = Hatred", "Angel: wings = sprint, sun rays = Blessing (ten rays)"],
]
const KEYS := ["Q", "RMB"]
var a := {}


func _initialize() -> void:
	create_timer(100.0).timeout.connect(func(): OS.kill(OS.get_process_id()))
	_go.call_deferred()


func _go() -> void:
	for s in OS.get_cmdline_user_args():
		var kv := s.trim_prefix("--").split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "true"
	var only := str(a.get("only", "1,2,3,4")).split(",")
	if "1" in only:
		await _sheet_styles()
	if "2" in only:
		await _sheet_icons()
	if "3" in only:
		for st in STYLES:
			await _in_game("3_in_game_%s" % st[0], [[st, "demon", "D_0"], [st, "angel", "A_0"]], Vector2i(1920, 1080))
	if "4" in only:
		await _in_game("4_ultrawide", [[STYLES[0], "demon", "Dw_0"], [STYLES[1], "angel", "Aw_0"], [STYLES[2], "demon", "Dw_0"]], Vector2i(2560, 1080))
	if "cost" in only:
		await _cost()
	print("sheets done")
	OS.kill(OS.get_process_id())


func _page(size: Vector2i, c: Color) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = size
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	_box(vp, Rect2(Vector2.ZERO, size), c)
	return vp


func _box(p: Node, r: Rect2, c: Color, c2 := Color.TRANSPARENT) -> Control:
	var t := TextureRect.new()
	var g := Gradient.new()
	g.colors = PackedColorArray([c, c2 if c2.a > 0.0 else c])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(0, 1)
	t.texture = gt
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = r.position
	t.size = r.size
	t.clip_contents = true
	p.add_child(t)
	return t


func _say(p: Node, t: String, at: Vector2, px: int, c := Color.WHITE, font: Font = FONT, align := 0.0) -> void:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", c)
	p.add_child(l)
	var w := font.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	l.position = at - Vector2(w * align, 0)


func _save(vp: SubViewport, name: String) -> void:
	for f in 6:
		await process_frame
	vp.get_texture().get_image().save_png("%s/%s.png" % [a["out"], name])
	print(name)
	vp.queue_free()


func _style(st: Array, team: String, loadout: Array, bare: bool) -> Control:
	var h = load("res://scripts/hud_style_%s.gd" % st[2]).new()
	h.bare = bare
	h.fixed_clock = 3.0
	h.set_meta("go", func(): h.setup(team, loadout, KEYS))
	return h


func _sheet_styles() -> void:
	var rows := [
		["demon", "Full", "Hatred full: it blazes", {"health": 1.0, "hp": "100 / 100", "sprint": 1.0, "power": 1.0}],
		["demon", "Extra health", "over 100: gold round it", {"health": 1.3, "hp": "130 / 100", "sprint": 0.9, "power": 0.8}],
		["demon", "Half", "", {"health": 0.5, "hp": "50 / 100", "sprint": 0.5, "power": 0.5}],
		["demon", "Nearly empty", "", {"health": 0.1, "hp": "10 / 100", "sprint": 0.12, "power": 0.1}],
		["demon", "Hurt!", "the moment a blessing lands", {"health": 0.68, "hp": "68 / 100", "sprint": 0.75, "power": 0.62, "hurt": 1.0}],
		["demon", "Out of sprint", "until it has recovered", {"health": 0.8, "hp": "80 / 100", "sprint": 0.18, "tired": true, "power": 0.42}],
		["angel", "Full", "", {"sprint": 1.0, "power": 1.0}],
		["angel", "Half", "", {"sprint": 0.5, "power": 0.5}],
		["angel", "Nearly empty", "too little left to throw", {"sprint": 0.12, "power": 0.07, "low": true}],
		["angel", "Out of sprint", "until it has recovered", {"sprint": 0.18, "tired": true, "power": 0.8}],
	]
	var cw := 660
	var ch := 236
	var left := 210
	var top := 250
	var size := Vector2i(left + cw * 3 + 40, top + ch * 10 + 70)
	var vp := _page(size, Color(0.075, 0.065, 0.095))
	_say(vp, "Halos & Horns: three looks for the gauges", Vector2(30, 14), 46, Color(1.0, 0.9, 0.7), TITLE)
	for i in 3:
		var x := left + cw * i
		_say(vp, "%s   %s" % [STYLES[i][0], STYLES[i][1]], Vector2(x + cw * 0.5, 92), 44, Color.WHITE, TITLE, 0.5)
		_say(vp, STYLES[i][3], Vector2(x + cw * 0.5, 164), 18, Color(1.0, 0.68, 0.58), FONT, 0.5)
		_say(vp, STYLES[i][4], Vector2(x + cw * 0.5, 194), 18, Color(0.72, 0.87, 1.0), FONT, 0.5)
	for r in rows.size():
		var y := top + ch * r + (40 if r >= 6 else 0)
		var evil: bool = rows[r][0] == "demon"
		if r == 0 or r == 6:
			_say(vp, "DEMON" if evil else "ANGEL", Vector2(24, y + 2), 30, Color(1.0, 0.55, 0.45) if evil else Color(1.0, 0.88, 0.5), TITLE)
		_say(vp, rows[r][1], Vector2(24, y + 92), 24)
		if rows[r][2] != "":
			_say(vp, str(rows[r][2]).replace(" a blessing", "\na blessing").replace("full: ", "full:\n").replace("100: ", "100:\n").replace("until it ", "until it\n").replace("little ", "little\n"), Vector2(24, y + 126), 17, Color(0.75, 0.74, 0.8))
		for i in 3:
			var cell := _box(vp, Rect2(left + cw * i + 4, y + 3, cw - 8, ch - 6), Color(0.2, 0.085, 0.09) if evil else Color(0.6, 0.66, 0.76), Color(0.085, 0.04, 0.06) if evil else Color(0.38, 0.42, 0.5))
			var h := _style(STYLES[i], rows[r][0], ["pour", "teleport"], true)
			cell.add_child(h)
			var hh := 1080.0 * 0.74
			h.size = Vector2(cw - 8, hh)
			h.position = Vector2(0, ch - 8 - hh)
			(h.get_meta("go") as Callable).call()
			h.show_values(rows[r][3])
	await _save(vp, "1_styles_side_by_side")


func _icon(p: Node, id: String, mid: Vector2, s: float) -> Icon:
	var i: Icon = Icon.new()
	p.add_child(i)
	i.size = Vector2(s, s)
	i.position = (mid - i.size * 0.5).round()
	i.set_skill(id)
	i.set_ready()
	return i


func _sheet_icons() -> void:
	var rh := 146
	var top := 200
	var vp := _page(Vector2i(2400, top + rh * 9 + 30), Color(0.075, 0.065, 0.095))
	_say(vp, "Skill icons", Vector2(30, 14), 46, Color(1.0, 0.9, 0.7), TITLE)
	_say(vp, "128, 64 and 40 pixels; then cooling down two ways (and both at once), and what a demon sees without enough Hatred or caught by a Vacuum Orb", Vector2(330, 34), 22, Color(0.8, 0.8, 0.86))
	for t in 2:
		var x0 := 20.0 if t == 0 else 1090.0
		var w := 1050.0 if t == 0 else 1290.0
		_box(vp, Rect2(x0, 92, w, top - 92 + rh * 9 + 14), Color(0.24, 0.29, 0.4) if t == 0 else Color(0.2, 0.1, 0.11), Color(0.15, 0.18, 0.26) if t == 0 else Color(0.1, 0.05, 0.07))
		_say(vp, "ANGELS" if t == 0 else "DEMONS", Vector2(x0 + 20, 104), 36, Color(1.0, 0.88, 0.5) if t == 0 else Color(1.0, 0.55, 0.45), TITLE)
		var cols := [340, 460, 540, 660, 790, 920] if t == 0 else [340, 460, 540, 660, 790, 920, 1055, 1190]
		var heads := ["ready", "", "", "shade", "number", "both", "too little\nHatred", "Vacuum\nlock"]
		for c in cols.size():
			if heads[c] != "":
				var many: bool = "\n" in heads[c]
				for li in heads[c].split("\n").size():
					_say(vp, heads[c].split("\n")[li], Vector2(x0 + cols[c], (142 if many else 162) + li * 21), 18, Color(0.85, 0.85, 0.9), FONT, 0.5)
		var ids: Array = Icon.ANGELS if t == 0 else Icon.DEMONS
		for r in ids.size():
			var id: String = ids[r]
			var y := top + rh * r + rh * 0.5
			var info: Dictionary = Skills.SKILLS[id]
			_say(vp, info["label"], Vector2(x0 + 20, y - 17), 26)
			if info.has("part_of"):
				_say(vp, "(Leap of Faith, in the air)", Vector2(x0 + 20, y + 16), 15, Color(0.8, 0.82, 0.9))
			for k in 3:
				_icon(vp, id, Vector2(x0 + cols[k], y), [128, 64, 40][k])
			var cd: float = info["cooldown"]
			if cd > 0.0:
				_icon(vp, id, Vector2(x0 + cols[3], y), 88).set_cooldown(cd * 0.62, cd, true, false)
				_icon(vp, id, Vector2(x0 + cols[4], y), 88).set_cooldown(cd * 0.62, cd, false, true)
				_icon(vp, id, Vector2(x0 + cols[5], y), 88).set_cooldown(cd * 0.62, cd)
			else:
				_say(vp, "no cooldown", Vector2(x0 + cols[4], y - 12), 17, Color(0.72, 0.7, 0.76), FONT, 0.5)
			if t == 1:
				var cost: float = info.get("hatred", 0.0)
				if cost > 0.0:
					_icon(vp, id, Vector2(x0 + cols[6], y), 88).set_afford(cost * 0.45, cost)
				elif id == "fly":
					_icon(vp, id, Vector2(x0 + cols[6], y), 88).set_afford(0.0, 0.0)
				else:
					_say(vp, "free", Vector2(x0 + cols[6], y - 12), 17, Color(0.72, 0.7, 0.76), FONT, 0.5)
				_icon(vp, id, Vector2(x0 + cols[7], y), 88).set_locked(2)
	await _save(vp, "2_skill_icons")


# What a style costs: graphics card time for its whole 1920x1080 layer, and the script time of a frame where all moved.
func _cost() -> void:
	for st in STYLES + [["-", "nothing", "", "", ""]]:
		for team in ["demon", "angel"]:
			var vp := _page(Vector2i(1920, 1080), Color.BLACK)
			RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
			var us := 0
			if st[2] != "":
				var h := _style(st, team, ["pour", "teleport"] if team == "demon" else ["scripture", "leap"], false)
				vp.add_child(h)
				h.size = vp.size
				(h.get_meta("go") as Callable).call()
				for f in 10:
					await process_frame
				var t0 := Time.get_ticks_usec()
				for i in 300:
					h.show_values({"sprint": 0.3 + i * 0.001, "power": 0.3 + i * 0.002, "health": 0.9 - i * 0.001})
				us = (Time.get_ticks_usec() - t0) / 300
			var sum := 0.0
			for f in 60:
				await process_frame
				sum += RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid())
			print("cost %s %s: gpu %.3f ms, a frame of changes %d us" % [st[1], team, sum / 60.0, us])
			vp.queue_free()


func _in_game(name: String, shots: Array, size: Vector2i) -> void:
	var gap := 12
	var vp := _page(Vector2i(size.x, (size.y + gap) * shots.size() - gap), Color.BLACK)
	for i in shots.size():
		var st: Array = shots[i][0]
		var team: String = shots[i][1]
		var frame := TextureRect.new()
		frame.texture = ImageTexture.create_from_image(Image.load_from_file("%s/%s.png" % [a["bg"], shots[i][2]]))
		frame.position = Vector2(0, (size.y + gap) * i)
		frame.size = size
		frame.clip_contents = true
		vp.add_child(frame)
		_say(frame, "+", Vector2(size.x * 0.5, size.y * 0.5 - 20), 28, Color.WHITE, FONT, 0.5)
		var h := _style(st, team, ["pour", "teleport"] if team == "demon" else ["scripture", "leap"], false)
		frame.add_child(h)
		h.size = size
		(h.get_meta("go") as Callable).call()
		var v := {"phase": "Hunting", "clock": "3:53", "room": "4YQ2P", "sprint": 0.78, "power": 0.52, "health": 0.72, "hp": "72 / 100", "skills": [{"left": 5.6, "whole": 9.0, "cost": 40.0}, {"cost": 60.0}]}
		if team == "angel":
			v = {"phase": "Hunting", "clock": "3:53", "room": "4YQ2P", "sprint": 0.68, "power": 0.7, "skills": [{"left": 2.6, "whole": 7.0}, {}]}
		h.show_values(v)
		var e := EffectIcons.new()
		frame.add_child(e)
		e.show_effects({"fast_hatred": 14.0} if team == "demon" else {"sense": 9.0, "burning": 1.6})
		await process_frame
		e.position = Vector2(size.x - 16 - e.size.x, 46)
	await _save(vp, name)
