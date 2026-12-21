# HUD mock-up C, "The mask": one creature in the lower left wears all your gauges, and its face tells you how you are.
#   Demon: an imp's lacquer mask. Its two horns fill with molten Hatred, its face is your health (the red lacquer burns
#   away to ash from the brow down), and a ruff of witch-fire under the chin is your sprint.
#   Angel: a porcelain angel's face. Ten sun rays behind the head are your ten blessings, the feathers either side sprint.
#   Moods: easy, hurt, winded (tongue out), blazing (Hatred full). A mood only rebuilds the picture when it changes.
extends "res://scripts/hud_style.gd"

const FACE := "M150 252 C124 246 100 224 92 190 C78 186 62 176 50 154 C44 142 42 130 44 116 C60 122 76 128 88 140 C90 112 114 98 150 98 C186 98 210 112 212 140 C224 128 240 122 256 116 C258 130 256 142 250 154 C238 176 222 186 208 190 C200 224 176 246 150 252 Z"
const HORN := "M112 116 C78 106 46 82 48 46 C50 26 62 12 80 6"
const PITCH := Color(0.09, 0.02, 0.04)
const SHADOW := Color(0, 0, 0, 0.5)
const RAYS := 10

var _pic: Relief
var _id := {}
var _mood := ""


func _build() -> void:
	_pic = Relief.new()
	_pic.view = Rect2(-20, -34, 340, 324)
	# (lower left: at the bottom middle it covered your own legs)
	part(_pic, Vector2(0.5 if bare else 0.0, 1), Vector2(-140 if bare else 20, -275), Vector2(282, 268.7))
	_paint("easy")


func _paint(mood: String) -> void:
	_mood = mood
	_pic.clear()
	_id = {}
	if team == "demon":
		_imp(mood)
	else:
		_angel(mood)


func _both(f: Callable) -> void:
	for m in [false, true]:
		_pic.xf = Transform2D(0, Vector2(-1 if m else 1, 1), 0, Vector2(300 if m else 0, 0))
		f.call(m)
	_pic.xf = Transform2D.IDENTITY


func _imp(mood: String) -> void:
	var h := _pic
	var winded := mood == "winded"
	# the ruff of witch-fire: thirteen tongues round the chin, lit from the middle out
	for i in 13:
		var k := i - 6
		var a := PI / 2.0 - k * 0.215
		var c := Vector2(150, 140) + Vector2(cos(a) * 128.0, sin(a) * 108.0)
		h.xf = Transform2D(a - PI / 2.0, Vector2(1, 1), 0, c)
		_id["s%d" % i] = h.poly("M-13 -24 C-17 -8 -15 6 -5 16 C-5 10 -2 10 0 30 C5 24 4 14 7 14 C16 4 17 -8 13 -24 Z",
				{"c1": Color(0.12, 0.2, 0.23), "c2": Color(0.06, 0.1, 0.13), "l1": Color(0.05, 0.62, 0.58) if not winded else Color(0.5, 0.16, 0.14), "l2": Color(0.42, 1.0, 0.82) if not winded else Color(0.85, 0.42, 0.34),
				"mat": Relief.GLOW, "bevel": 13.0, "fill": Relief.FILL_ALL, "line": 2.6, "reach": 10.0, "glow": Color(0.1, 0.9, 0.7, 0.5 if not winded else 0.0)}, 4)
	h.xf = Transform2D.IDENTITY
	_both(func(m: bool):
		_id["horn%d" % int(m)] = h.stroke(HORN, [21, 21, 18.5, 15, 10, 2], {"c1": Color(0.37, 0.28, 0.27), "c2": Color(0.17, 0.1, 0.11), "l1": Color(1.0, 0.62, 0.12), "l2": Color(1.0, 0.36, 0.04), "mat": Relief.BONE,
				"pat": Relief.RIDGES, "wave": 9.0, "fill": Relief.FILL_ALONG, "line": 3.0, "reach": 15.0, "glow": Color(1.0, 0.42, 0.05, 0.75)}, 14))
	_id["back"] = h.poly(FACE, {"c1": Color(0.2, 0.05, 0.06), "c2": Color(0.12, 0.02, 0.04), "bevel": 8.0, "line": 3.2, "reach": 34.0, "glow": SHADOW, "mat": Relief.MATTE}, 8)
	_id["face"] = h.poly(FACE, {"c1": Color(0.34, 0.31, 0.32), "c2": Color(0.2, 0.17, 0.18), "l1": Color(0.98, 0.16, 0.2), "l2": Color(0.62, 0.01, 0.1), "mat": Relief.GLASS, "bevel": 34.0, "fill": Relief.FILL_UP, "wave": 0.0}, 8)
	_both(_imp_side.bind(mood))
	# nose, mouth
	h.poly("M150 164 C156 176 164 184 160 192 C156 196 144 196 140 192 C136 184 144 176 150 164 Z", {"c1": Color(0.75, 0.06, 0.1, 0.55), "c2": Color(0.3, 0.0, 0.05, 0.9), "bevel": 8.0}, 6)
	match mood:
		"easy", "blaze":
			var y := 0.0 if mood == "easy" else 4.0
			h.poly("M106 198 C124 208 176 208 194 198 C190 %f 172 %f 150 %f C128 %f 110 %f 106 198 Z" % [220 + y, 236 + y, 237 + y, 236 + y, 220 + y], {"c1": PITCH, "c2": Color(0.5, 0.06, 0.04) if mood == "easy" else Color(1.0, 0.5, 0.1), "mat": Relief.FLAT, "line": 2.4}, 9)
			h.poly("M111 201 L121 217 L128 205 L137 220 L145 207 L150 207 L155 207 L163 220 L172 205 L179 217 L189 201 C172 208 128 208 111 201 Z", {"c1": Color(1.0, 0.96, 0.84), "c2": Color(0.85, 0.72, 0.52), "bevel": 5.0, "line": 1.6}, 1)
		"hurt":
			h.poly("M116 206 C130 198 170 198 184 206 C186 222 176 230 150 230 C124 230 114 222 116 206 Z", {"c1": PITCH, "mat": Relief.FLAT, "line": 2.4}, 8)
			h.poly("M119 206 C134 201 166 201 181 206 L180 214 C164 212 136 212 120 214 Z M121 222 C138 219 162 219 179 222 C172 228 128 228 121 222 Z", {"c1": Color(1.0, 0.96, 0.84), "c2": Color(0.85, 0.72, 0.52), "bevel": 3.0}, 6)
			h.stroke("M134 202 L134 228 M150 201 L150 229 M166 202 L166 228", 1.1, {"c1": PITCH}, 1)
			h.stroke("M176 100 L164 122 L182 134 L170 148 M164 122 L148 130", [3.2, 1.0], {"c1": Color(1, 0.96, 0.85), "mat": Relief.FLAT, "reach": 9.0, "glow": Color(1.0, 0.5, 0.3, 0.9), "line": 1.0}, 1)
		"winded":
			h.poly("M122 202 C138 210 162 210 178 202 C180 222 168 230 150 230 C132 230 120 222 122 202 Z", {"c1": PITCH, "mat": Relief.FLAT, "line": 2.4}, 8)
			h.poly("M136 216 C142 212 152 212 158 216 C164 232 166 250 154 258 C142 262 136 250 136 216 Z", {"c1": Color(1.0, 0.5, 0.5), "c2": Color(0.86, 0.24, 0.32), "bevel": 9.0, "line": 2.2}, 7)
			h.stroke("M148 220 Q152 236 150 248", [1.6, 0.6], {"c1": Color(0.6, 0.08, 0.16)}, 5)
	if mood == "blaze":
		_both(func(_m: bool):
			h.poly("M70 14 C58 8 58 -4 66 -12 C68 -4 74 -6 76 -14 C84 -12 86 -2 98 -6 C96 6 88 14 82 16 C78 18 74 17 70 14 Z", {"c1": Color(1.0, 0.92, 0.45), "c2": Color(1.0, 0.42, 0.08), "mat": Relief.GLOW, "bevel": 8.0, "reach": 10.0, "glow": Color(1.0, 0.45, 0.08, 0.8), "line": 1.6}, 6))


# One side of the imp's face: inside of the ear, brow, eye.
func _imp_side(_m: bool, mood: String) -> void:
	var h := _pic
	h.poly("M56 128 C66 132 78 138 86 150 L88 174 C74 168 60 152 56 128 Z", {"c1": Color(0.24, 0.02, 0.06, 0.75), "c2": Color(0.12, 0.0, 0.03, 0.75), "bevel": 6.0, "mat": Relief.FLAT}, 6)
	var drop := {"easy": 0.0, "blaze": 5.0, "hurt": -4.0, "winded": -9.0}[mood] as float
	h.stroke("M96 %f C108 %f 126 %f 143 %f" % [136 - drop * 0.6, 126 - drop * 0.2, 136 + drop * 0.5, 156 + drop], [3, 7.5, 7.5, 3], {"c1": Color(0.34, 0.03, 0.07), "c2": Color(0.2, 0.0, 0.04), "line": 1.6}, 8)
	match mood:
		"easy":
			h.poly("M100 158 C112 148 130 154 140 172 C124 180 106 176 100 158 Z", {"c1": Color(1.0, 0.96, 0.6), "c2": Color(1.0, 0.72, 0.2), "mat": Relief.GLOW, "bevel": 9.0, "line": 3.0, "reach": 8.0, "glow": Color(1.0, 0.6, 0.1, 0.6)}, 6)
			h.stroke("M123 160 L123 173", [1.0, 3.4, 1.0], {"c1": PITCH}, 4)
		"blaze":
			h.poly("M94 158 C100 140 96 134 104 122 C106 134 112 134 114 128 C120 138 126 140 140 172 C124 182 100 180 94 158 Z", {"c1": Color(1.0, 0.75, 0.2), "c2": Color(1.0, 0.95, 0.6), "mat": Relief.GLOW, "bevel": 9.0, "line": 2.6, "reach": 16.0, "glow": Color(1.0, 0.5, 0.05, 0.95)}, 6)
		"hurt":
			h.stroke("M102 154 L136 166 L104 178", [4.5, 5.0, 4.5], {"c1": Color(1.0, 0.95, 0.6), "c2": Color(1.0, 0.75, 0.3), "line": 3.0, "mat": Relief.GLOW}, 1)
		"winded":
			h.poly("M100 166 L141 168 C134 180 108 182 100 166 Z", {"c1": Color(1.0, 0.9, 0.55), "c2": Color(0.9, 0.6, 0.2), "mat": Relief.GLOW, "bevel": 8.0, "line": 3.0}, 6)
			h.stroke("M98 165 L142 167", 2.6, {"c1": PITCH}, 1)


func _angel(mood: String) -> void:
	var h := _pic
	var winded := mood == "winded"
	# ten rays, ten blessings
	for i in RAYS:
		var a := -PI + 0.36 + (PI - 0.72) * i / (RAYS - 1)
		h.xf = Transform2D(a + PI / 2.0, Vector2(1, 1), 0, Vector2(150, 158))
		_id["r%d" % i] = h.poly("M-7 -84 L-13 -130 L0 -168 L13 -130 L7 -84 Z", {"c1": Color(0.4, 0.36, 0.4), "c2": Color(0.24, 0.21, 0.27), "l1": Color(1.0, 0.94, 0.58), "l2": Color(1.0, 0.68, 0.14),
				"mat": Relief.METAL, "bevel": 9.0, "fill": Relief.FILL_ALL, "line": 2.6, "reach": 12.0, "glow": Color(1.0, 0.8, 0.3, 0.65)}, 1)
	h.xf = Transform2D.IDENTITY
	h.stroke([Relief.ring(Vector2(150, 158), 84, -1, 30, PI + 0.1, TAU - 0.1)], 5.5, {"c1": Color(1.0, 0.86, 0.46), "c2": Color(0.78, 0.48, 0.15), "mat": Relief.METAL, "line": 2.6})
	h.poly(Relief.ring(Vector2(150, 158), 80, -1, 30), {"c1": Color(0.2, 0.42, 0.8), "c2": Color(0.08, 0.18, 0.45), "mat": Relief.GLASS, "bevel": 8.0})
	# wings: six feathers a side, lit from the shortest up, so they go dark from the longest down
	for k in 6:
		_both(_feather.bind(k, winded))
	# a round head with a heap of curls
	h.poly(Relief.ring(Vector2(150, 176), 66, 64, 34), {"c1": Color(0.86, 0.56, 0.2), "c2": Color(0.62, 0.34, 0.1), "bevel": 20.0, "line": 3.0, "reach": 12.0, "glow": SHADOW})
	h.poly("M150 124 C188 122 206 150 205 178 C204 212 180 238 150 238 C120 238 96 212 95 178 C94 150 112 122 150 124 Z", {"c1": Color(1.0, 0.97, 0.9), "c2": Color(1.0, 0.8, 0.7), "bevel": 20.0, "line": 2.6}, 8)
	_both(_angel_side.bind(mood))
	h.stroke("M150 138 C138 142 132 130 140 122 C150 114 164 122 160 134", [4.0, 10.0, 11.0, 7.0], {"c1": Color(1.0, 0.9, 0.52), "c2": Color(0.86, 0.56, 0.2), "line": 2.4}, 6)
	h.poly(Relief.ring(Vector2(150, 194), 5.5, 4.5, 14), {"c1": Color(1.0, 0.7, 0.6), "c2": Color(0.9, 0.5, 0.44), "bevel": 5.0})
	match mood:
		"winded":
			h.poly(Relief.ring(Vector2(150, 217), 12, 10, 20), {"c1": Color(0.5, 0.1, 0.16), "bevel": 5.0, "line": 1.8})
			h.poly("M142 221 C146 216 154 216 158 221 C156 227 144 227 142 221 Z", {"c1": Color(1.0, 0.55, 0.55), "bevel": 4.0}, 4)
			h.poly("M204 128 C212 142 217 150 210 158 C202 164 194 156 197 146 Z", {"c1": Color(0.85, 0.97, 1.0), "c2": Color(0.35, 0.7, 1.0), "mat": Relief.GLASS, "bevel": 7.0, "line": 2.2}, 6)
		"low":
			h.stroke("M138 219 Q150 209 162 219", [1.6, 3.2, 1.6], {"c1": Color(0.66, 0.2, 0.22)}, 7)
		_:
			h.poly("M130 207 Q150 215 170 207 Q166 230 150 230 Q134 230 130 207 Z", {"c1": Color(0.62, 0.12, 0.18), "bevel": 5.0, "line": 1.8}, 7)
			h.poly("M134 209.5 Q150 215.5 166 209.5 L164 215 Q150 219 136 215 Z", {"c1": Color(1, 1, 0.97), "bevel": 3.0}, 5)


func _feather(m: bool, k: int, winded: bool) -> void:
	var base: Transform2D = _pic.xf
	var a := PI - 0.66 + k * 0.205 - (0.22 if winded else 0.0)
	_pic.xf = base * Transform2D(a, Vector2(1, 1), 0, Vector2(112, 208 - k * 4.0))
	var l := 70.0 + k * 13.0
	_id["w%d%d" % [k, int(m)]] = _pic.poly("M0 -10 C%f -17 %f -16 %f 0 C%f 15 %f 14 0 10 Z" % [l * 0.4, l * 0.9, l, l * 0.86, l * 0.4], {"c1": Color(0.4, 0.45, 0.56), "c2": Color(0.22, 0.25, 0.36),
			"l1": Color(0.97, 1.0, 1.0) if not winded else Color(0.85, 0.52, 0.46), "l2": Color(0.36, 0.72, 1.0) if not winded else Color(0.55, 0.26, 0.26),
			"bevel": 10.0, "fill": Relief.FILL_ALL, "line": 2.6, "reach": 9.0, "glow": Color(0.4, 0.8, 1.0, 0.4 if not winded else 0.0)}, 5)


func _angel_side(_m: bool, mood: String) -> void:
	var h := _pic
	var curl := {"c1": Color(1.0, 0.9, 0.52), "c2": Color(0.86, 0.56, 0.2), "line": 2.4}
	h.stroke("M98 204 C84 206 78 192 88 186 C96 182 102 190 97 195", [4.0, 9.0, 9.0, 4.0], curl, 6)
	h.stroke("M94 184 C76 184 72 164 86 158 C97 155 102 166 95 172", [4.0, 10.0, 10.0, 4.0], curl, 6)
	h.stroke("M100 160 C82 156 84 134 100 134 C112 136 112 150 104 152", [4.0, 11.0, 11.0, 4.0], curl, 6)
	h.stroke("M128 142 C110 144 104 126 118 118 C130 114 138 126 130 134", [4.0, 11.0, 11.0, 4.0], curl, 6)
	h.poly(Relief.ring(Vector2(112, 202), 11, 8, 16), {"c1": Color(1.0, 0.42, 0.4, 0.5), "mat": Relief.FLAT})
	var ink := {"c1": Color(0.22, 0.13, 0.26)}
	match mood:
		"winded":
			h.stroke("M112 176 L134 185 L113 194", [3.2, 4.0, 3.2], ink, 1)
		"low":
			h.stroke("M110 184 Q122 194 136 188", [2.2, 4.4, 2.4], ink, 7)
			h.stroke("M110 170 Q122 160 136 160", [1.6, 3.2, 1.6], {"c1": Color(0.7, 0.42, 0.16)}, 6)
		_:
			h.stroke("M110 190 Q123 172 136 190", [2.4, 4.6, 2.4], ink, 8)
			h.stroke("M112 167 Q123 158 134 163", [1.6, 3.2, 1.6], {"c1": Color(0.7, 0.42, 0.16)}, 6)


func _apply() -> void:
	var mood := "easy"
	if now["tired"]:
		mood = "winded"
	if team == "demon":
		if now["hurt"] > 0.05:
			mood = "hurt"
		elif now["power"] > 0.995 and not now["tired"]:
			mood = "blaze"
	elif now["low"] and not now["tired"]:
		mood = "low"
	if mood != _mood:
		_paint(mood)
	if team == "demon":
		for m in 2:
			_pic.set_level(_id["horn%d" % m], 0.1 + 0.9 * now["power"] if now["power"] > 0.001 else 0.0)
		_pic.set_level(_id["face"], minf(now["health"], 1.0))
		_pic.set_glow(_id["back"], Color(1.0, 0.82, 0.3, 1.0) if now["health"] > 1.001 else SHADOW)
		for i in 13:
			_pic.set_level(_id["s%d" % i], clampf(now["sprint"] * 7.0 - absf(i - 6), 0.0, 1.0))
	else:
		for i in RAYS:
			_pic.set_level(_id["r%d" % i], clampf(now["power"] * RAYS - i, 0.0, 1.0))
		for k in 6:
			for m in 2:
				_pic.set_level(_id["w%d%d" % [k, m]], clampf(now["sprint"] * 6.0 - k, 0.0, 1.0))


func _write() -> void:
	if team == "demon" and now["hp"] != "":
		write(now["hp"], _pic.position + Vector2(_pic.size.x - 22 * unit(), _pic.size.y - 22 * unit()), 21, Color(1.0, 0.9, 0.88), 0.0)
