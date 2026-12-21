# HUD mock-up B, "Stained glass": the gauges are church windows with light behind them.
#   Demon: a pointed ruby window with a heart in it, its panes smashed out from the top as health goes (lower left);
#   a bat-wing fanlight, dark from the tips inward (sprint, bottom middle); a twisted iron rose window whose ten petals
#   fill with Hatred, clockwise from the top (beside the skills).
#   Angel: a feathered fanlight (sprint) and a gilt rose window, one petal for each of the ten blessings.
extends "res://scripts/hud_style.gd"

const Window_ = preload("res://scripts/hud_window.gd")
const IRON := Color(0.56, 0.5, 0.53)
const IRON2 := Color(0.2, 0.14, 0.17)

var _life
var _run
var _rose


func _build() -> void:
	var evil := team == "demon"
	_run = Window_.new()
	_run.setup(Window_.FAN, evil, Color(0.35, 1.0, 0.8) if evil else Color(0.78, 0.94, 1.0), Color(0.02, 0.6, 0.56) if evil else Color(0.16, 0.5, 0.95), Color(0.1, 0.3, 0.4))
	part(_run, Vector2(0.5, 1), Vector2(-130, -132), Vector2(260, 148.3))
	if evil:
		_life = Window_.new()
		var deco := Relief.new()
		deco.view = Rect2(-78, -236, 156, 262)
		part(deco, Vector2(0, 1), Vector2(30, -292), Vector2(156, 262))
		for m in [-1, 1]:
			deco.xf = Transform2D(0, Vector2(m, 1), 0, Vector2.ZERO)
			deco.stroke("M46 -130 C66 -134 74 -152 66 -174", [9, 7, 1], {"c1": IRON, "c2": IRON2, "mat": Relief.METAL, "line": 2.6})
			deco.stroke("M46 -30 C58 -30 66 -38 68 -50", [6, 5, 1], {"c1": IRON, "c2": IRON2, "mat": Relief.METAL, "line": 2.6})
			deco.stroke("M14 -196 C24 -204 26 -216 20 -228", [6, 5, 1], {"c1": IRON, "c2": IRON2, "mat": Relief.METAL, "line": 2.6})
		_life.setup(Window_.LANCET, true, Color(1.0, 0.24, 0.34), Color(0.66, 0.02, 0.12), Color(0.3, 0.0, 0.1))
		part(_life, Vector2(0, 1), Vector2(30, -282), Vector2(156, 252))
	var ring := Relief.new()
	ring.view = Rect2(-140, -140, 280, 280)
	part(ring, Vector2(1, 1), Vector2(-464, -274), Vector2(246, 246))
	if evil:
		for m in [-1, 1]:
			ring.xf = Transform2D(0, Vector2(m, 1), 0, Vector2.ZERO)
			ring.stroke("M58 -72 C92 -78 108 -100 92 -132", [17, 15, 9, 1], {"c1": Color(0.66, 0.5, 0.46), "c2": IRON2, "mat": Relief.BONE, "pat": Relief.RIDGES, "wave": 8.0, "line": 3.0}, 12)
			for a in [0.0, 0.6, 1.2]:
				var d := Vector2.from_angle(a)
				ring.poly([PackedVector2Array([d * 92 + d.orthogonal() * 9, d * 118, d * 92 - d.orthogonal() * 9])], {"c1": IRON, "c2": IRON2, "mat": Relief.METAL, "bevel": 6.0, "line": 2.6})
	else:
		for i in 20:
			var d := Vector2.from_angle(TAU * i / 20.0 - PI / 2.0)
			ring.poly(Relief.ring(d * (103.0 if i % 2 == 0 else 101.0), 15.0 if i % 2 == 0 else 9.0, -1, 16), {"c1": Color(1.0, 0.86, 0.45), "c2": Color(0.8, 0.5, 0.16), "mat": Relief.METAL, "bevel": 11.0, "line": 2.6})
	_rose = Window_.new()
	if evil:
		_rose.setup(Window_.ROSE, true, Color(1.0, 0.74, 0.16), Color(1.0, 0.3, 0.03), Color(0.42, 0.04, 0.16))
	else:
		_rose.setup(Window_.ROSE, false, Color(1.0, 0.95, 0.62), Color(1.0, 0.7, 0.12), Color(0.12, 0.3, 0.78))
	part(_rose, Vector2(1, 1), Vector2(-450.8, -260.8), Vector2(219.6, 219.6))


func _layout() -> void:
	super()
	if fixed_clock >= 0.0:
		for w in [_life, _run, _rose]:
			if w != null:
				w.put("clock", fixed_clock)


func _apply() -> void:
	_run.put("level", now["sprint"])
	_run.put("dull", 1.0 if now["tired"] else 0.0)
	_rose.put("level", now["power"])
	_rose.put("full", 1.0 if now["power"] > 0.995 and team == "demon" else 0.0)
	_rose.put("dull", 0.7 if now["low"] and team == "angel" else 0.0)
	if _life != null:
		_life.put("level", minf(now["health"], 1.0))
		_life.put("full", 1.0 if now["health"] > 1.001 else 0.0)
		_life.put("hurt", now["hurt"])


func _write() -> void:
	if team == "demon" and now["hp"] != "":
		write(now["hp"], _life.position + Vector2(_life.size.x * 0.5, _life.size.y + 8 * unit()), 21, Color(1.0, 0.9, 0.88))
