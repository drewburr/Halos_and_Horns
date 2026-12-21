# Draws assets/textures/village/cobwebs.png, the four webs of scripts/cobweb.gd (2 x 2, white on black: how much silk is
# there). Headless, about 20 s; run it again after changing anything here, then --import:
#   godot --headless -s res://tools/make_cobwebs.gd
# Each cell: the corner the web hangs in near its top left, one timber or wall along its top edge, the other down its
# left edge. Every thread ends on one of those two edges or on another thread. Cells 0 and 1 are orb webs (a hub off
# the corner, spokes, a sagging spiral), 2 and 3 fans spun from the corner itself.
extends SceneTree

const CELL := 1024
const PAD := 0.05     # (the cell's border: threads run on into it, so an edge can sit inside the timber)

var px := PackedFloat32Array()
var ox := 0
var oy := 0
var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	px.resize(CELL * CELL * 4)
	for c in 4:
		ox = (c % 2) * CELL
		oy = (c / 2) * CELL
		rng.seed = 4101 + c * 77
		if c < 2:
			_orb(c)
		else:
			_fan(c)
	var data := PackedByteArray()
	data.resize(px.size())
	for i in px.size():
		data[i] = int(clampf(px[i], 0.0, 1.0) * 255.0 + 0.5)
	Image.create_from_data(CELL * 2, CELL * 2, false, Image.FORMAT_L8, data).save_png("res://assets/textures/village/cobwebs.png")
	print("cobwebs.png")
	quit()


# A straight piece of thread, a and b in web space (0..1), w its half width in pixels, s how dense.
func _seg(a: Vector2, b: Vector2, w: float, s: float) -> void:
	var k := CELL * (1.0 - PAD)
	var o := CELL * PAD
	a = a * k + Vector2(o, o)
	b = b * k + Vector2(o, o)
	var e := w + 1.0
	var d := b - a
	var l2 := maxf(d.length_squared(), 0.0001)
	for y in range(maxi(0, int(minf(a.y, b.y) - e)), mini(CELL - 1, int(maxf(a.y, b.y) + e) + 1) + 1):
		for x in range(maxi(0, int(minf(a.x, b.x) - e)), mini(CELL - 1, int(maxf(a.x, b.x) + e) + 1) + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			var t := clampf((p - a).dot(d) / l2, 0.0, 1.0)
			var v := s * clampf(w + 0.5 - p.distance_to(a + d * t), 0.0, 1.0)
			var i := (oy + y) * CELL * 2 + ox + x
			if v > px[i]:
				px[i] = v


# A thread hanging from a to b, its middle pulled by `sag` (web space), its thickness uneven, dust caught on it.
func _thread(a: Vector2, b: Vector2, sag: Vector2, w: float, s: float) -> void:
	var n := clampi(int(a.distance_to(b) * CELL / 10.0), 6, 60)
	var q := a
	var ph := rng.randf() * TAU
	for i in n:
		var t := float(i + 1) / n
		var p := a.lerp(b, t) + sag * 4.0 * t * (1.0 - t)
		_seg(q, p, w * (0.85 + 0.25 * sin(t * 9.0 + ph)), s * (0.88 + 0.12 * sin(t * 23.0 + ph)))
		q = p
	if rng.randf() < 0.1:
		var t := rng.randf_range(0.2, 0.8)
		var p := a.lerp(b, t) + sag * 4.0 * t * (1.0 - t)
		_seg(p, p + Vector2(0.002, 0.003), w * 1.9, s * 0.75)


# The free side: one thread from the far end of one edge to the far end of the other, pulled in toward the corner.
func _free(th: float, inn: float) -> float:
	return 0.97 / (cos(th) + sin(th)) * (1.0 - inn * sin(2.0 * th))


func _orb(c: int) -> void:
	var hub: Vector2 = [Vector2(0.29, 0.31), Vector2(0.33, 0.26)][c]
	var inn := 0.06
	var n: int = [19, 17][c]
	var tips := []
	for i in n:
		var a := (i + rng.randf_range(-0.22, 0.22)) / n * TAU
		var d := Vector2(cos(a), sin(a))
		# out to whichever it meets first: the top edge, the left edge or the free thread
		var r := 0.02
		while r < 2.0:
			var p := hub + d * r
			if p.x <= 0.0 or p.y <= 0.0 or p.length() >= _free(atan2(p.y, p.x), inn):
				break
			r += 0.0015
		tips.append(hub + d * r)
	# the free thread in pieces between the spokes that hold it, doubled near its ends
	var hold := [Vector2(1.0, -0.04)]
	var mid := tips.filter(func(p: Vector2) -> bool: return p.x > 0.01 and p.y > 0.01)
	mid.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.angle() < q.angle())
	hold.append_array(mid)
	hold.append(Vector2(-0.04, 1.0))
	for i in hold.size() - 1:
		_thread(hold[i], hold[i + 1], -((hold[i] + hold[i + 1]) * 0.5).normalized() * 0.008, 1.15, 0.95)
	_thread(Vector2(0.8, -0.04), hold[1], Vector2(0, 0.01), 0.75, 0.7)
	_thread(Vector2(-0.04, 0.78), hold[hold.size() - 2], Vector2(0.01, 0), 0.75, 0.7)
	# the spokes (those that reach a timber run on into it)
	for p: Vector2 in tips:
		var on := p.x <= 0.01 or p.y <= 0.01
		_thread(hub, p + (p - hub).normalized() * (0.05 if on else 0.0), Vector2(0.0, rng.randf_range(0.0, 0.006)), 0.9, 0.85)
	# the hub: a little tight knot of turns
	for k in 4:
		for i in n:
			var a: Vector2 = hub.lerp(tips[i], 0.02) + (tips[i] - hub).normalized() * (0.004 + 0.007 * k)
			var b: Vector2 = hub.lerp(tips[(i + 1) % n], 0.02) + (tips[(i + 1) % n] - hub).normalized() * (0.0055 + 0.007 * k)
			_thread(a, b, Vector2.ZERO, 0.6, 0.6)
	# the spiral: one long thread winding out, sagging between the spokes, torn away in places
	var turns := 17
	var holes := [[rng.randi() % n, 0.55, 0.8], [rng.randi() % n, 0.35, 0.55], [rng.randi() % n, 0.75, 0.95]]
	for k in turns:
		for i in n:
			var f0 := 0.17 + 0.8 * (k + float(i) / n) / turns
			var f1 := 0.17 + 0.8 * (k + float(i + 1) / n) / turns
			var gone := rng.randf() < 0.02
			for h: Array in holes:
				if (i == h[0] or i == (int(h[0]) + 1) % n) and f0 > h[1] and f0 < h[2]:
					gone = true
			if gone or f1 > 0.975:
				continue
			var a: Vector2 = hub.lerp(tips[i], f0 + rng.randf_range(-0.005, 0.005))
			var b: Vector2 = hub.lerp(tips[(i + 1) % n], f1 + rng.randf_range(-0.005, 0.005))
			_thread(a, b, (hub - (a + b) * 0.5) * 0.05 + Vector2(0, 0.0015), 0.6, 0.62)
	_strays(3)


func _fan(c: int) -> void:
	var n: int = [10, 9][c - 2]
	var inn := 0.09
	var o := Vector2(-0.01, -0.01)
	var tips := [Vector2(1.0, -0.005)]
	for i in n:
		var th := PI * 0.5 * (i + 0.75 + rng.randf_range(-0.2, 0.2)) / (n + 0.5)
		tips.append(Vector2(cos(th), sin(th)) * _free(th, inn) * rng.randf_range(0.95, 1.0))
	tips.append(Vector2(-0.005, 1.0))
	for i in tips.size() - 1:
		_thread(tips[i], tips[i + 1], -((tips[i] + tips[i + 1]) * 0.5).normalized() * 0.1 * (tips[i] as Vector2).distance_to(tips[i + 1]), 1.1, 0.95)
	for i in range(1, tips.size() - 1):
		_thread(o, tips[i], Vector2(0, rng.randf_range(0.0, 0.008)), 0.95, 0.88)
	var rows := 19
	var hs := 1 + rng.randi() % (n - 1)
	for k in rows:
		var f := 0.07 + 0.9 * pow((k + 0.5) / rows, 0.92)
		for i in tips.size() - 1:
			if rng.randf() < 0.03 or (i == hs and k > 8 and k < 13):
				continue
			var a: Vector2 = o.lerp(tips[i], f + rng.randf_range(-0.007, 0.007))
			var b: Vector2 = o.lerp(tips[i + 1], f + rng.randf_range(-0.007, 0.007))
			_thread(a, b, -((a + b) * 0.5).normalized() * 0.11 * a.distance_to(b), 0.6, 0.62)
	_strays(5)


# Loose lines from one edge to the other, close in to the corner, where dust gathers.
func _strays(n: int) -> void:
	for i in n:
		var a := Vector2(rng.randf_range(0.06, 0.5), -0.04)
		var b := Vector2(-0.04, rng.randf_range(0.06, 0.5))
		_thread(a, b, Vector2(0.02, 0.03) * rng.randf_range(0.3, 1.2), 0.6, 0.5)
