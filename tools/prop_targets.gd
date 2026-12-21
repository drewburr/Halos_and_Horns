# How big a target every possessable prop is to an angel (Ted, Dec 20: props "around the size of the single coin, or the
# single key" can't be hit reliably): its real collision box or cylinder as made (grown, scale 1), the area it shows averaged
# over eight directions round it, level and from 35 degrees up. Prints them smallest first.
#   godot --headless -s res://tools/prop_targets.gd [-- --below=0.2]
extends SceneTree

const PropLib = preload("res://scripts/prop_library.gd")
const Sizes = preload("res://tools/prop_sizes.gd")


# How much of itself it shows, averaged the same way over fewer looks: its own triangles drawn onto a 1.5 cm grid. A key fills little of its
# box, and its box is only what the shot meets: you aim at what you see.
static func seen(t: String) -> float:
	var root := PropLib.make_visual(t)
	var pts := PackedVector3Array()
	Sizes._tris(root, Transform3D.IDENTITY, pts)
	root.free()
	var sum := 0.0
	for look: Array in [[0.0, 0.2], [0.0, 1.0], [0.0, 1.77], [0.61, 0.6], [0.61, 2.2]]:
		var b := Basis(Vector3.RIGHT, float(look[0])) * Basis(Vector3.UP, float(look[1]))
		var g := {}
		for i in range(0, pts.size(), 3):
			var q := [b * pts[i] / 0.015, b * pts[i + 1] / 0.015, b * pts[i + 2] / 0.015]
			var p0 := Vector2(q[0].x, q[0].y)
			var p1 := Vector2(q[1].x, q[1].y)
			var p2 := Vector2(q[2].x, q[2].y)
			for x in range(int(floor(minf(p0.x, minf(p1.x, p2.x)))), int(floor(maxf(p0.x, maxf(p1.x, p2.x)))) + 1):
				for y in range(int(floor(minf(p0.y, minf(p1.y, p2.y)))), int(floor(maxf(p0.y, maxf(p1.y, p2.y)))) + 1):
					var k := Vector2i(x, y)
					if not g.has(k) and Geometry2D.point_is_inside_triangle(Vector2(x + 0.5, y + 0.5), p0, p1, p2):
						g[k] = true
		sum += g.size() * 0.015 * 0.015
	return sum / 5.0


static func shows(d: Dictionary) -> float:   # m2
	var s := PropLib.dims_of(d)
	var sum := 0.0
	for up: float in [0.0, deg_to_rad(35.0)]:
		for i in 8:
			var a := TAU * i / 8.0 + 0.2
			var v := Vector3(cos(a) * cos(up), sin(up), sin(a) * cos(up)).abs()
			if d["shape"] == "box":
				sum += v.x * s.y * s.z + v.y * s.x * s.z + v.z * s.x * s.y
			else:
				sum += s.x * s.y * cos(up) + PI * s.x * s.x * 0.25 * sin(up)
	return sum / 16.0


func _initialize() -> void:
	var below := 0.2
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--below="):
			below = float(a.substr(8))
	var rows := []
	for t: String in PropLib.TYPES:
		if not ("@" in t or "!" in t or "#" in t or "^" in t):
			rows.append([shows(PropLib.TYPES[t]), t])
	rows.sort()
	for r: Array in rows:
		if r[0] < below:
			var d: Dictionary = PropLib.TYPES[r[1]]
			print("%.4f hit  %.4f seen  %s  %s  %s" % [r[0], seen(r[1]), r[1], PropLib.dims_of(d).snapped(Vector3.ONE * 0.01), d["shape"]])
	print("%d props, %d shown" % [rows.size(), rows.filter(func(r): return r[0] < below).size()])
	quit()
