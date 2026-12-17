# The women's long hair as ONE draping sheet (the Prismatic Seraph's, Dec 8, made shared on Dec 17 for the owner's
# note: "many of them have what looks like a toupee on top of their long hair... like a candy shell was added on top",
# and "the flowy part of the hair above the wings goes in toward the angels' neck instead of draping down").
#
# Why it fixes both:
#   - the sheet starts up by the crown, lying a hair outside the head's own hair (the cap), so there is no line where a
#     shell ends and locks begin: from behind it is one fall of hair from the crown down;
#   - below the head's widest it hangs straight down and out over the shoulders and shoulder blades (never drawn in
#     toward the spine or the neck), in front of each shoulder it follows GUIDES onto the chest.
#
# A head uses it with its own cap:
#   DH.sheet(cap_at, head_c, opts)  ->  ArrayMesh (Bag-skinned: head / chest / spine by height; CUSTOM0.w = opts.part)
#     cap_at(y, az) -> Vector3   the head's hair surface (model space) at height y, az round from her front toward her left
#     head_c                     the head's centre (model space, grown)
#     opts (all optional): see DEFAULTS
# What the head's shader gets (as prismatic_seraph_head.gd's "fall && vcol.a > 0.85" branch reads it):
#   COLOR = opts.paint (alpha 0.9: "the one sheet"), UV.x across in metres (a strand follows a column all the way
#   down), UV.y 0 at the top .. 1 at the ends, UV2.x the wave's crest (0 trough .. 1 crest).
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const F = preload("res://scripts/tall/tall_figure.gd")

const DEFAULTS := {
	"part": 2.0,             # CUSTOM0.w part id the head's shader paints the long hair by
	"paint": Color(0.5, 0, 0, 0.9),
	"top": 2.24,             # where the sheet starts (by the crown, on the cap: no edge to see)
	"fall_y": 2.045,         # below this it leaves the head and hangs
	"back_end": 1.40,        # its ends down the middle of her back (model y)
	"back_side_end": 1.46,   # ...at the sides of her back
	"front_end": 1.565,      # ...in front of the shoulders
	"wave_l": 0.135,         # the big soft waves' length down the fall
	"wave": 0.013,           # ...and their depth
	"hang": 0.062,           # how far out from her back it hangs (on top of the body's own width)
	"cols": 60,
	"rows": 34,
	"front": true,           # hair in front of the shoulders (false: all of it down her back)
}

# The guides for the hair in front of her shoulder (her left; x mirrored for her right), s 0 by her face .. 2 behind
# the shoulder: each a line from her temple down past her cheek, over the collarbone onto her chest.
const GUIDES := [
	[Vector3(0.08, 2.175, 0.062), Vector3(0.114, 2.09, 0.066), Vector3(0.126, 2.0, 0.069), Vector3(0.126, 1.91, 0.086),
		Vector3(0.117, 1.82, 0.114), Vector3(0.106, 1.73, 0.14), Vector3(0.098, 1.65, 0.152), Vector3(0.093, 1.57, 0.154),
		Vector3(0.09, 1.5, 0.15), Vector3(0.088, 1.44, 0.146)],
	[Vector3(0.1, 2.17, 0.03), Vector3(0.134, 2.06, 0.04), Vector3(0.149, 1.97, 0.042), Vector3(0.156, 1.89, 0.062),
		Vector3(0.154, 1.8, 0.09), Vector3(0.146, 1.72, 0.106), Vector3(0.137, 1.65, 0.11), Vector3(0.128, 1.58, 0.11),
		Vector3(0.122, 1.51, 0.108), Vector3(0.118, 1.45, 0.106)],
	[Vector3(0.11, 2.165, -0.02), Vector3(0.15, 2.05, -0.012), Vector3(0.169, 1.96, -0.03), Vector3(0.18, 1.87, -0.074),
		Vector3(0.172, 1.77, -0.1), Vector3(0.156, 1.67, -0.112), Vector3(0.14, 1.58, -0.116), Vector3(0.126, 1.5, -0.118),
		Vector3(0.118, 1.44, -0.118), Vector3(0.114, 1.4, -0.118)],
]
const FRONT_C := 0.62      # |c| from here out: in front of the shoulder
const BACK_C := 0.42       # |c| up to here: down her back
const FRONT_S := 1.15      # how far round the front guides reach (0 by her face, 2 behind the shoulder)
const BACK_A := 1.32       # how far round from straight back the back hair reaches


# Head to chest by height: the long hair hangs from the head and lies on the back and chest.
static func weights(p: Vector3) -> Dictionary:
	var h := smoothstep(1.9, 2.06, p.y)
	if h > 0.999:
		return {"head": 1.0}
	var s := (1.0 - h) * smoothstep(1.62, 1.42, p.y) * 0.5
	return {"head": h, "chest": (1.0 - h) - s, "spine": s}


# Keep a point at least `clr` out from her torso (bust, shoulders, back).
static func clear(p: Vector3, clr: float) -> Vector3:
	if p.y > 1.93 or p.y < 1.2:
		return p
	var y := p.y
	var hw := K.curve(F._col(F.TORSO, 1), y)
	var hd := K.curve(F._col(F.TORSO, 2), y)
	var zc := K.curve(F._col(F.TORSO, 3), y)
	var a := atan2((p.z - zc) / hd, p.x / hw)
	var s := F.torso_out(y, a, clr, 1.0)
	var c := Vector2(0.0, zc)
	var pr := Vector2(p.x, p.z) - c
	var sr := Vector2(s.x, s.z) - c
	if pr.length() < sr.length():
		return Vector3(s.x, y, s.z)
	return p


static func _guide_path(side: float, s: float) -> Array:
	var gi := mini(int(s), 1)
	var g0: Array = GUIDES[gi]
	var g1: Array = GUIDES[gi + 1]
	var f := s - gi
	var pts := []
	for k in g0.size():
		var q: Vector3 = (g0[k] as Vector3).lerp(g1[k], f)
		# (in front her hair ends a little below the bust's fullest: the guides drawn up below the neck)
		if q.y < 1.84:
			q.y = 1.84 - (1.84 - q.y) * lerpf(0.68, 1.0, smoothstep(1.2, 1.6, s))
		pts.append(Vector3(q.x * side, q.y, q.z))
	return K.spline(pts, 40)


# A path's point at height y (the paths fall steadily); carried straight on past either end.
static func _path_at(path: Array, y: float) -> Vector3:
	var p0: Vector3 = path[0]
	if y >= p0.y:
		return p0 + Vector3(0, y - p0.y, 0)
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		if y >= b.y:
			return a.lerp(b, (a.y - y) / maxf(a.y - b.y, 1e-6))
	var pl: Vector3 = path[path.size() - 1]
	return pl + Vector3(0, y - pl.y, 0)


static func _smooth_path(path: Array, passes: int) -> void:
	for k in passes:
		var src := path.duplicate()
		for i in range(1, path.size() - 1):
			path[i] = (src[i - 1] as Vector3) * 0.25 + (src[i] as Vector3) * 0.5 + (src[i + 1] as Vector3) * 0.25


# A cap_at for a head whose hair surface is given by direction instead (surf(d) -> the offset from c the way unit
# vector d points, as treetopper.gd's _cap_r): the point at height y round az, found by halving the elevation.
static func cap_from(surf: Callable, c: Vector3) -> Callable:
	return func(y: float, az: float) -> Vector3:
		var lo := -1.5
		var hi := 1.5
		var p := c
		for i in 22:
			var el := (lo + hi) * 0.5
			var d := Vector3(cos(el) * sin(az), sin(el), cos(el) * cos(az))
			p = c + (surf.call(d) as Vector3)
			if p.y < y:
				lo = el
			else:
				hi = el
		return p


static func sheet(cap_at: Callable, head_c: Vector3, opts := {}) -> ArrayMesh:
	var o := DEFAULTS.duplicate()
	o.merge(opts, true)
	var fall_y: float = o["fall_y"]
	var top0: float = o["top"]
	var front: bool = o["front"]
	var b := K.Bag.new()
	b.use(weights)
	b.paint(o["paint"], o["part"])
	var cols: int = o["cols"]
	var nc := cols + 1
	var nr: int = o["rows"]
	var outer := []
	var crest := []
	var outs := []
	var ts := []
	for i in nr:
		outer.append([])
		crest.append([])
		outs.append([])
		ts.append(float(i) / (nr - 1))
	# where column c ends: longest down the middle of her back, a soft U across it, up over each shoulder where the hair
	# parts (the notch), down again in front; the ends in soft rounded points
	var sheet_end := func(c: float) -> float:
		var ac := absf(c)
		var be: float = o["back_end"]
		var bs: float = o["back_side_end"]
		var fe: float = o["front_end"]
		if not front:
			return lerpf(be, bs, pow(ac, 2.0)) - 0.018 * (0.5 + 0.5 * cos(c * PI * 9.0))
		var base := lerpf(lerpf(be, bs, pow(clampf(ac / BACK_C, 0.0, 1.0), 2.0)), fe - 0.02 * smoothstep(FRONT_C, 1.0, ac),
				smoothstep(BACK_C, FRONT_C, ac))
		var notch := exp(-pow((ac - 0.52) / 0.06, 2.0))
		return lerpf(base, 1.9, notch) - 0.018 * (0.5 + 0.5 * cos(c * PI * 9.0)) * (1.0 - notch)
	var back_body := func(y: float, a: float, r0: float, out: float) -> Vector3:
		var az := PI - a
		var dir := Vector3(sin(az), 0, cos(az))
		var k := smoothstep(fall_y, 1.8, y)
		var r := lerpf(r0, Vector2(dir.x * 0.19, dir.z * 0.112).length() + float(o["hang"]), k) + out
		var p := Vector3(dir.x * r, y, head_c.z * (1.0 - k) + dir.z * r)
		return clear(p, 0.028 + out)
	for j in nc:
		var c := -1.0 + 2.0 * j / cols
		var ac := absf(c)
		var side := 1.0 if c >= 0.0 else -1.0
		var gpath := []
		var a := 0.0
		var f := 0.0
		var back_a := BACK_A
		if not front:
			a = c * (BACK_A + 0.55)
			back_a = absf(a)
		elif ac >= FRONT_C:
			gpath = _guide_path(side, (1.0 - ac) / (1.0 - FRONT_C) * FRONT_S)
		elif ac <= BACK_C:
			a = c / BACK_C * BACK_A
		else:
			f = smoothstep(0.0, 1.0, (ac - BACK_C) / (FRONT_C - BACK_C))
			gpath = _guide_path(side, FRONT_S)
		var bside := absf(a) if (not front or ac <= BACK_C) else back_a
		var az_back := PI - side * bside
		var az_front := 0.0
		if not gpath.is_empty():
			var g0: Vector3 = gpath[0]
			az_front = atan2(g0.x, g0.z - head_c.z)
		var az := az_back
		if front and ac >= FRONT_C:
			az = az_front
		elif front and ac > BACK_C:
			az = lerp_angle(az_back, az_front, f)
		var y1: float = sheet_end.call(c)
		var rmax := 0.0
		var prev_z := -1.0
		var col := []
		var top := lerpf(top0, top0 - 0.04, smoothstep(0.75, 1.0, ac))
		for i in nr:
			var t: float = ts[i]
			var y := lerpf(top, y1, t)
			# over the head: on the hair over her head, a hair outside it, easing out; below its widest, straight down
			if y > 1.96:
				var cp: Vector3 = cap_at.call(y, az)
				rmax = maxf(rmax, Vector2(cp.x, cp.z - head_c.z).length())
			var lift := 0.0012 + 0.0072 * smoothstep(top, top - 0.13, y)
			var dir := Vector3(sin(az), 0.0, cos(az))
			var hp := Vector3(dir.x * (rmax + lift), y, head_c.z + dir.z * (rmax + lift))
			var body := hp
			if y < 2.06:
				var bb: Vector3 = back_body.call(y, side * bside, rmax + lift, 0.004)
				if not front or ac <= BACK_C:
					body = bb
				elif ac >= FRONT_C:
					body = _path_at(gpath, y)
				else:
					body = bb.lerp(_path_at(gpath, y), f)
			var p := hp.lerp(body, smoothstep(2.05, 1.9, y))
			# the waves: big soft ones, out from her and a little sideways, growing as the hair falls
			var zc := lerpf(head_c.z, 0.0, smoothstep(fall_y, 1.8, y))
			var on := Vector3(p.x, 0.0, p.z - zc).normalized()
			var lat := Vector3.UP.cross(on).normalized()
			var ph := TAU * (top0 - y) / float(o["wave_l"]) + c * 2.4
			var amp := float(o["wave"]) * smoothstep(2.04, 1.8, y)
			var cr := 0.5 + 0.5 * sin(ph)
			p += on * amp * cr + lat * amp * 0.35 * cos(ph)
			p -= on * 0.005 * pow(smoothstep(0.86, 1.0, t), 1.5)
			p = clear(p, 0.022)
			if y > 1.96 and y < top - 0.02:
				p = _off_head(cap_at, head_c, p, lift)
			if front and ac > 0.7 and y < 1.64 and p.z < prev_z - 0.002:
				p.z = prev_z - 0.002
			prev_z = p.z
			col.append(p)
			crest[i].append(cr if y < 2.02 else 0.5)
			outs[i].append(on)
		_smooth_path(col, 2)
		for i in nr:
			outer[i].append(col[i])
	for k in 2:
		for i in range(1, nr):
			var src: Array = outer[i].duplicate()
			for j in range(1, nc - 1):
				var sm: Vector3 = (src[j - 1] as Vector3) * 0.25 + (src[j] as Vector3) * 0.5 + (src[j + 1] as Vector3) * 0.25
				outer[i][j] = (src[j] as Vector3).lerp(sm, smoothstep(0.08, 0.3, float(ts[i])))
	var inner := []
	for i in nr:
		var t: float = ts[i]
		var th := lerpf(0.006, 0.011, smoothstep(0.0, 0.3, t)) * (1.0 - 0.8 * smoothstep(0.7, 1.0, t))
		var row := []
		for j in nc:
			var ae := absf(-1.0 + 2.0 * j / cols)
			var te := th * lerpf(0.35, 1.0, smoothstep(1.0, 0.88, ae))
			row.append((outer[i][j] as Vector3) - (outs[i][j] as Vector3) * te)
		inner.append(row)
	var ucol := []
	ucol.resize(nc)
	ucol.fill(0.0)
	for i in nr:
		var acc := 0.0
		for j in range(1, nc):
			acc += (outer[i][j] as Vector3).distance_to(outer[i][j - 1])
			ucol[j] = float(ucol[j]) + acc / nr
	var mid: float = ucol[nc / 2]
	var uvs := []
	var uv2s := []
	for i in nr:
		var ur := []
		var u2 := []
		for j in nc:
			ur.append(Vector2(float(ucol[j]) - mid, ts[i]))
			u2.append(Vector2(crest[i][j], 0.0))
		uvs.append(ur)
		uv2s.append(u2)
	var out_fn := func(p: Vector3) -> Vector3:
		return Vector3(p.x, 0.0, p.z - lerpf(head_c.z, 0.0, smoothstep(fall_y, 1.8, p.y)))
	b.grid(outer, out_fn, false, uvs, uv2s)
	b.grid(inner, func(p: Vector3) -> Vector3: return -out_fn.call(p), false, uvs, uv2s)
	for j in [0, nc - 1]:
		var rows := []
		var ru := []
		var r2 := []
		for i in nr:
			rows.append([outer[i][j], inner[i][j]])
			ru.append([uvs[i][j], uvs[i][j]])
			r2.append([uv2s[i][j], uv2s[i][j]])
		var away: Vector3 = (outer[nr / 2][j] as Vector3) - (outer[nr / 2][j + (1 if j == 0 else -1)] as Vector3)
		b.grid(rows, func(_p: Vector3) -> Vector3: return away, false, ru, r2)
	b.grid([outer[nr - 1], inner[nr - 1]], func(_p: Vector3) -> Vector3: return Vector3.DOWN, false,
			[uvs[nr - 1], uvs[nr - 1]], [uv2s[nr - 1], uv2s[nr - 1]])
	return renormal(b.commit())


# Keep a point near the head at least `need` outside the hair's cap (and so off her face).
static func _off_head(cap_at: Callable, head_c: Vector3, q: Vector3, need: float) -> Vector3:
	if q.y <= 1.96:
		return q
	var az := atan2(q.x, q.z - head_c.z)
	var cp: Vector3 = cap_at.call(q.y, az)
	var want := Vector2(cp.x, cp.z - head_c.z).length() + need
	var have := Vector2(q.x, q.z - head_c.z)
	if have.length() < want:
		have = have.normalized() * want
		return Vector3(have.x, q.y, have.y + head_c.z)
	return q


# (as the heads' own: no normal may blend to zero across a triangle)
static func renormal(m: ArrayMesh) -> ArrayMesh:
	var arr := m.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var own := PackedVector3Array()
	own.resize(v.size())
	for t in idx.size() / 3:
		var a := idx[t * 3]
		var b := idx[t * 3 + 1]
		var c := idx[t * 3 + 2]
		var fn := (v[c] - v[a]).cross(v[b] - v[a])
		own[a] += fn
		own[b] += fn
		own[c] += fn
	for i in v.size():
		var o := own[i]
		if o.length_squared() > 1e-24:
			o = o.normalized()
			if n[i].dot(o) < 0.3:
				n[i] = o
	for pass_i in 6:
		var fixed := 0
		for t in idx.size() / 3:
			var a := idx[t * 3]
			var b := idx[t * 3 + 1]
			var c := idx[t * 3 + 2]
			if _hull_min(n[a], n[b], n[c]) > 0.3:
				continue
			var fn := (v[c] - v[a]).cross(v[b] - v[a])
			if fn.length_squared() < 1e-24:
				continue
			fn = fn.normalized()
			for i in [a, b, c]:
				n[i] = (n[i] + fn * 2.0).normalized()
			fixed += 1
		if fixed == 0:
			break
	arr[Mesh.ARRAY_NORMAL] = n
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return out


# The shortest normal blended across a triangle (zero means the shading turns over inside it).
static func _hull_min(a: Vector3, b: Vector3, c: Vector3) -> float:
	var best := 1e9
	for i in 9:
		for j in 9 - i:
			var u := i / 8.0
			var w := j / 8.0
			best = minf(best, (a * (1.0 - u - w) + b * u + c * w).length())
	return best
