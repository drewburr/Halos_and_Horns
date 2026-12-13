# Rubble heaps (Ted, Dec 6: the two dungeon rubble piles' "bricks don't match the set, lots of clipping... make a couple
# more from different materials"; Dec 13, the third look: rebuilt as a settled heap, see `build`). Same boxes as before.
#
#   "blocks"   the dungeon walls' own cut stones (courses 25 cm, blocks 37.5 / 50 cm long, 30 cm deep) and halves
#   "wood"     snapped beams, planks and a few laths, splintered at the break, in the lumber pile's grain
#   "rocks"    field stones of every size, and grit between them
#   "spoil"    angular broken rock out of a mine (refined_village_b.gd's mine)
#   "plaster"  slabs of lime plaster (painted on one face), lath, and the bricks from behind it
extends RefCounted

const CP = preload("res://scripts/classic_props.gd")
const P = preload("res://scripts/kitchen_parts.gd")
const M = preload("res://scripts/refined_masonry.gd")
const RM = preload("res://scripts/refined_models.gd")

const SLAB := 0.5   # (the stone shader: one piece of stone, no courses)
const CELL := 0.06


# ---------------------------------------------------------------- the Dec 6 heap's kit (the burnt house's heaps,
# refined_village_b.gd `_heap`, still grow this way; `_stone` and `_jiggle` are used all over the village)

class Heap:
	var x0: float
	var nx: int
	var nz: int
	var size: Vector3
	var ridge: Array
	var h := PackedFloat32Array()

	func tall(x: float) -> float:
		for i in ridge.size() - 1:
			if x <= float(ridge[i + 1][0]):
				return lerpf(ridge[i][1], ridge[i + 1][1], clampf((x - float(ridge[i][0])) / (float(ridge[i + 1][0]) - float(ridge[i][0])), 0.0, 1.0))
		return float(ridge[ridge.size() - 1][1])

	# how high the heap should be at (x, z): its ridge, falling away to both sides
	func target(x: float, z: float) -> float:
		var t := clampf(absf(z) / (size.z * 0.5), 0.0, 1.0)
		return tall(x) * (1.0 - pow(t, 1.5))

	func at(x: float, z: float) -> float:
		var i := clampi(int((x - x0) / CELL), 0, nx - 1)
		var j := clampi(int((z + size.z * 0.5) / CELL), 0, nz - 1)
		return h[j * nx + i]

	func raise(x: float, z: float, y: float) -> void:
		var i := int((x - x0) / CELL)
		var j := int((z + size.z * 0.5) / CELL)
		if i < 0 or j < 0 or i >= nx or j >= nz:
			return
		h[j * nx + i] = maxf(h[j * nx + i], y)


# A piece rocked a few degrees about its own length and width: pieces resting the same way on one surface lay faces in
# one plane, and those flicker where they cross (the flicker check found hundreds in the wood heap).
static func _jiggle(xf: Variant, rng: RandomNumberGenerator) -> Variant:
	if xf == null:
		return null
	var t: Transform3D = xf
	var a := rng.randf_range(0.03, 0.06) * (1.0 if rng.randf() < 0.5 else -1.0)
	var b := rng.randf_range(0.03, 0.06) * (1.0 if rng.randf() < 0.5 else -1.0)
	return Transform3D(t.basis * Basis(Vector3.RIGHT, a) * Basis(Vector3.BACK, b), t.origin)


static func _c(col: Color, a: float) -> Color:
	return Color(col.r, col.g, col.b, a)


# An irregular box: its eight corners each knocked in a little (`chip` metres at most), the faces kept flat-ish by
# splitting each through its own middle. Centre at the origin; `xf` lands it.
static func _stone(st: SurfaceTool, xf: Transform3D, s: Vector3, col: Color, rng: RandomNumberGenerator, chip: float, bulge := 0.0) -> void:
	var pts := []
	for c in 8:
		var sg := Vector3(1 if c & 1 else -1, 1 if c & 2 else -1, 1 if c & 4 else -1)
		var p := sg * s * 0.5 - sg * Vector3(rng.randf() * chip, rng.randf() * chip, rng.randf() * chip)
		pts.append(xf * p)
	var ctr := xf * Vector3.ZERO
	for f: Array in [[0, 1, 3, 2], [4, 5, 7, 6], [0, 1, 5, 4], [2, 3, 7, 6], [0, 2, 6, 4], [1, 3, 7, 5]]:
		var mid: Vector3 = (pts[f[0]] + pts[f[1]] + pts[f[2]] + pts[f[3]]) * 0.25
		var out := mid - ctr
		mid += out.normalized() * bulge * rng.randf_range(0.3, 1.0)
		var tone := col.darkened(rng.randf() * 0.07)
		for j in 4:
			P.grp(st)
			CP._tri(st, pts[f[j]], pts[f[(j + 1) % 4]], mid, tone, out)


# Drop a piece of footprint (length, width) and height `ht` at (x, z) turned `yaw`: where it would rest, tipped to the
# heap under it. Returns the transform for its middle, or null if it would stand above the heap's outline.
static func _drop(hp: Heap, x: float, z: float, yaw: float, ln: float, wd: float, ht: float, slack := 0.12, sink := 0.0) -> Variant:
	var ax := Vector2(cos(yaw), -sin(yaw))
	var az := Vector2(-ax.y, ax.x)
	var samples := []
	var nl := maxi(2, int(ln / CELL) + 1)
	var nw := maxi(2, int(wd / CELL) + 1)
	for i in nl:
		for j in nw:
			var u := (float(i) / (nl - 1) - 0.5) * ln
			var v := (float(j) / (nw - 1) - 0.5) * wd
			var p := Vector2(x, z) + ax * u + az * v
			if p.x < hp.x0 or p.x > hp.x0 + hp.size.x or absf(p.y) > hp.size.z * 0.5:
				return null   # (the heap keeps inside its box)
			samples.append([u, v, hp.at(p.x, p.y), p])
	# a plane through the highest points of each half, then raised until nothing under it pokes through
	var hu := [-INF, -INF]
	var hv := [-INF, -INF]
	for s: Array in samples:
		hu[0 if float(s[0]) < 0.0 else 1] = maxf(hu[0 if float(s[0]) < 0.0 else 1], s[2])
		hv[0 if float(s[1]) < 0.0 else 1] = maxf(hv[0 if float(s[1]) < 0.0 else 1], s[2])
	var su := clampf((float(hu[1]) - float(hu[0])) / (ln * 0.5), -1.5, 1.5)
	var sv := clampf((float(hv[1]) - float(hv[0])) / (wd * 0.5), -1.5, 1.5)
	# Tipped, the piece covers less ground than its length (cos of the tip): it may only rest on what lies under it
	# (Dec 10, Ted: "mid explosion... floating debris": resting on the far end of the full footprint left steeply tipped
	# pieces hanging in the air beside their support). Sampled again over what it really covers, every 3 cm.
	var lu := ln * 0.5 / sqrt(1.0 + su * su)
	var lv := wd * 0.5 / sqrt(1.0 + sv * sv)
	var mu := maxi(2, int(2.0 * lu / (CELL * 0.5)) + 1)
	var mv := maxi(2, int(2.0 * lv / (CELL * 0.5)) + 1)
	var under := []
	var base := -INF
	for i in mu:
		for j in mv:
			var u := (float(i) / (mu - 1) - 0.5) * 2.0 * lu
			var v := (float(j) / (mv - 1) - 0.5) * 2.0 * lv
			var p := Vector2(x, z) + ax * u + az * v
			under.append([u, v, p])
			base = maxf(base, hp.at(p.x, p.y) - su * u - sv * v)
	for s: Array in under:
		var p: Vector2 = s[2]
		if base + su * float(s[0]) + sv * float(s[1]) + ht > hp.target(p.x, p.y) + slack:
			return null
	# What it leaves for the next piece to land on is only the cells whose middle lies half a cell INSIDE what it covers
	# (a cell is 6 cm: marking every cell its edge touched let a chip rest on air beside a block), at its top less what
	# `sink` knocks off. A piece smaller than a cell holds nothing up.
	var hu_ := lu - CELL * 0.5
	var hv_ := lv - CELL * 0.5
	if hu_ > 0.0 and hv_ > 0.0:
		var r := sqrt(lu * lu + lv * lv)
		var i0 := maxi(0, int((x - r - hp.x0) / CELL))
		var i1 := mini(hp.nx - 1, int((x + r - hp.x0) / CELL))
		var j0 := maxi(0, int((z - r + hp.size.z * 0.5) / CELL))
		var j1 := mini(hp.nz - 1, int((z + r + hp.size.z * 0.5) / CELL))
		for i in range(i0, i1 + 1):
			for j in range(j0, j1 + 1):
				var c := Vector2(hp.x0 + (i + 0.5) * CELL - x, -hp.size.z * 0.5 + (j + 0.5) * CELL - z)
				var u := c.dot(ax)
				var v := c.dot(az)
				if absf(u) <= hu_ and absf(v) <= hv_:
					hp.h[j * hp.nx + i] = maxf(hp.h[j * hp.nx + i], base + su * u + sv * v + ht - 2.0 * sink)
	var tx := Vector3(ax.x, su, ax.y).normalized()
	var tz := Vector3(az.x, sv, az.y).normalized()
	var ty := tz.cross(tx).normalized()
	tz = tx.cross(ty).normalized()
	# sunk by `sink` (about half how far _stone knocks its corners in), so its rough underside meets what it rests on
	return Transform3D(Basis(tx, ty, tz), Vector3(x, base, z) + ty * (ht * 0.5 - sink))


# The core: a mound a little under the outline, drawn as dusty fill where the pieces leave gaps. Pieces rest on it 4 cm
# below its drawn face (its flat facets cut under the true curve): nested in the dust, never hovering over it.
static func _core(st: SurfaceTool, hp: Heap, col: Color, under := 0.8) -> void:
	var gx := maxi(4, int(hp.size.x / 0.2))
	var gz := maxi(4, int(hp.size.z / 0.2))
	var y := func(i: int, j: int) -> float:
		var x := hp.x0 + hp.size.x * i / gx
		var z := -hp.size.z * 0.5 + hp.size.z * j / gz
		return _mound(hp, x, z, under)
	for i in gx:
		for j in gz:
			var p := []
			for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				p.append(Vector3(hp.x0 + hp.size.x * c.x / gx, y.call(c.x, c.y), -hp.size.z * 0.5 + hp.size.z * c.y / gz))
			if p[0].y + p[1].y + p[2].y + p[3].y < 0.001:
				continue   # (flat on the ground: it drew a brown mat round the heap)
			P.grp0(st)
			CP._quad(st, p[0], p[1], p[2], p[3], col, Vector3.UP)
	# fill the height map with it
	for i in hp.nx:
		for j in hp.nz:
			var x := hp.x0 + (i + 0.5) * CELL
			var z := -hp.size.z * 0.5 + (j + 0.5) * CELL
			hp.h[j * hp.nx + i] = maxf(_mound(hp, x, z, under) - 0.04, 0.0)


# The mound's height at (x, z): a share of the outline, and at a low end it runs down to the ground over 40 cm (it
# stood there as a cut edge).
static func _mound(hp: Heap, x: float, z: float, under: float) -> float:
	var e := 1.0
	if float(hp.ridge[0][1]) < 1.0:
		e = minf(e, smoothstep(0.0, 0.4, x - hp.x0))
	if float(hp.ridge[hp.ridge.size() - 1][1]) < 1.0:
		e = minf(e, smoothstep(0.0, 0.4, hp.x0 + hp.size.x - x))
	return maxf(hp.target(x, z) * under * e - 0.05, 0.0)


static func _heap(size: Vector3, x0: float, ridge: Array) -> Heap:
	var hp := Heap.new()
	hp.x0 = x0
	hp.size = size
	hp.ridge = ridge
	hp.nx = int(ceil(size.x / CELL))
	hp.nz = int(ceil(size.z / CELL))
	hp.h.resize(hp.nx * hp.nz)
	return hp


# ---------------------------------------------------------------- the settled heap (Dec 13, third time)
# Ted, Dec 13: "like physics was in the middle of something and this is a flash freeze... stone blocks, sticking out
# impossibly and hovering". Rebuilt from scratch: the old heap's core stood at 70 degrees and every piece rested on the
# highest point under it, tipped toward the next one. Now:
#   1. A mound of grit and small broken stone, no steeper than rubble can stand (`REPOSE`: ~37 degrees), rounded on
#      top, inside the piece's old box. It is drawn as the dust that shows in the gaps ("earth").
#   2. Pieces are let down onto it one at a time, biggest first, onto a height map of everything so far (`Pile`).
#      Each comes to rest in the lowest pose it can find (its middle as low as it will go: what gravity does), and
#      that pose is only kept if what it touches surrounds its middle (supported under its centre of mass). On the
#      mound a piece beds in (a share of its height buried); on another piece it sits on it, nothing through it.
#   3. What it leaves on top is what the next piece lands on. Few big pieces, more middling lumps, many chips.
# Where the old outline rose higher than a heap can stand (the two dungeon piles: 2.6 m in a 2.4 m width), only
# pieces stacked on pieces climb above the mound, each resting flat on the ones under it. Deterministic per seed.

const PC := 0.04            # the pile's height map: one cell
const REPOSE := 0.76        # rise over run of the mound's flanks (37 degrees)
const TOUCH := 0.015        # a piece touches what lies within this of its underside
const TIER := 0.34     # how far above the grit a stone may be and still carry another


class Pile:
	var x0: float
	var z0: float
	var nx: int
	var nz: int
	var size: Vector3
	var ridge: Array
	var h := PackedFloat32Array()     # what a piece let down here lands on (the mound, or pieces on it)
	var m := PackedFloat32Array()     # the mound alone
	var top := PackedFloat32Array()   # the outline nothing may stand above

	func tall(x: float) -> float:
		for i in ridge.size() - 1:
			if x <= float(ridge[i + 1][0]):
				return lerpf(ridge[i][1], ridge[i + 1][1], clampf((x - float(ridge[i][0])) / (float(ridge[i + 1][0]) - float(ridge[i][0])), 0.0, 1.0))
		return float(ridge[ridge.size() - 1][1])

	func cell(x: float, z: float) -> int:
		var i := int((x - x0) / PC)
		var j := int((z - z0) / PC)
		if i < 0 or j < 0 or i >= nx or j >= nz:
			return -1
		return j * nx + i


static func _hn(i: int, j: int, s: int) -> float:
	var n := (i * 374761393 + j * 668265263 + s * 1442695041) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	return float((n ^ (n >> 16)) & 0xffff) / 65535.0


static func _vnoise(x: float, z: float, s: int) -> float:
	var i := floori(x)
	var j := floori(z)
	var fx := x - i
	var fz := z - j
	fx = fx * fx * (3.0 - 2.0 * fx)
	fz = fz * fz * (3.0 - 2.0 * fz)
	return lerpf(lerpf(_hn(i, j, s), _hn(i + 1, j, s), fx), lerpf(_hn(i, j + 1, s), _hn(i + 1, j + 1, s), fx), fz)


# The mound: the outline's ridge, cut down to what can stand (REPOSE from the box's edges and from any lower ground),
# a little uneven, its crest rounded. `fixed` cells (a stack of whole blocks against the other half) keep their height.
static func _pile(size: Vector3, ridge: Array, seed: int, fixed: Dictionary) -> Pile:
	var pl := Pile.new()
	pl.x0 = float(ridge[0][0])
	pl.z0 = -size.z * 0.5
	pl.size = size
	pl.ridge = ridge
	pl.nx = int(ceil(size.x / PC))
	pl.nz = int(ceil(size.z / PC))
	var n := pl.nx * pl.nz
	pl.m.resize(n)
	pl.top.resize(n)
	for j in pl.nz:
		var z := pl.z0 + (j + 0.5) * PC
		var t := clampf(absf(z) / (size.z * 0.5), 0.0, 1.0)
		for i in pl.nx:
			var x := pl.x0 + (i + 0.5) * PC
			var c := j * pl.nx + i
			pl.m[c] = fixed.get(c, pl.tall(x))
			pl.top[c] = pl.tall(x) * (1.0 - pow(t, 1.5))
	# repose: two sweeps each way, every cell no higher than a neighbour plus the slope over the step (outside the
	# box is the ground). Fixed cells are never cut down.
	var d1 := REPOSE * PC
	var d2 := REPOSE * PC * 1.4142
	for sweep in 4:
		var rev := sweep % 2 == 1
		for jj in pl.nz:
			var j := pl.nz - 1 - jj if rev else jj
			for ii in pl.nx:
				var i := pl.nx - 1 - ii if rev else ii
				var c := j * pl.nx + i
				if fixed.has(c):
					continue
				var s := -1 if not rev else 1
				var v: float = pl.m[c]
				v = minf(v, _mv(pl, i + s, j) + d1)
				v = minf(v, _mv(pl, i, j + s) + d1)
				v = minf(v, _mv(pl, i + s, j + s) + d2)
				v = minf(v, _mv(pl, i - s, j + s) + d2)
				pl.m[c] = v
	# uneven: lumps of 30-50 cm, a few centimetres, more on the flanks than at the foot
	for j in pl.nz:
		for i in pl.nx:
			var c := j * pl.nx + i
			if fixed.has(c):
				continue
			var x := pl.x0 + (i + 0.5) * PC
			var z := pl.z0 + (j + 0.5) * PC
			var nz := _vnoise(x * 2.6, z * 2.6, seed) * 0.7 + _vnoise(x * 7.0, z * 7.0, seed + 5) * 0.3 - 0.5
			pl.m[c] = maxf(pl.m[c] + nz * 0.09 * clampf(pl.m[c] / 0.3, 0.0, 1.0), 0.0)
	# the crest rounded: a 3 x 3 blur, twice
	for pass_ in 2:
		var src := pl.m.duplicate()
		for j in pl.nz:
			for i in pl.nx:
				var c := j * pl.nx + i
				if fixed.has(c):
					continue
				var sum := 0.0
				for dj in [-1, 0, 1]:
					for di in [-1, 0, 1]:
						var a: int = i + di
						var b: int = j + dj
						sum += 0.0 if a < 0 or b < 0 or a >= pl.nx or b >= pl.nz else src[b * pl.nx + a]
				pl.m[c] = minf(src[c], sum / 9.0 + 0.01)
	pl.h = pl.m.duplicate()
	for c: int in fixed:
		pl.h[c] = float(fixed[c]) + 0.002   # (a block stack, not mound: pieces sit on it)
	for c in n:
		pl.top[c] = maxf(pl.top[c], pl.m[c] + 0.2)
	return pl


static func _mv(pl: Pile, i: int, j: int) -> float:
	if i < 0 or j < 0 or i >= pl.nx or j >= pl.nz:
		return 0.0
	return pl.m[j * pl.nx + i]


# The mound at (x, z), between cells (for drawing it).
static func _m_at(pl: Pile, x: float, z: float) -> float:
	var fx := (x - pl.x0) / PC - 0.5
	var fz := (z - pl.z0) / PC - 0.5
	var i := floori(fx)
	var j := floori(fz)
	var tx := fx - i
	var tz := fz - j
	return lerpf(lerpf(_mv(pl, i, j), _mv(pl, i + 1, j), tx), lerpf(_mv(pl, i, j + 1), _mv(pl, i + 1, j + 1), tx), tz)


# Let a piece of footprint (ln along its own x, wd along z) and height ht down at (x, z) turned `yaw`. Returns where its
# middle comes to rest (a Transform3D), or null where it can't rest (outside the box, above the outline, or no pose in
# which what it touches surrounds its middle). `bed`: the share of its height it sinks into the mound.
static func _settle(pl: Pile, x: float, z: float, yaw: float, ln: float, wd: float, ht: float, bed: float, slack := 0.08, grit_only := false) -> Variant:
	var c0 := pl.cell(x, z)
	if c0 < 0 or pl.h[c0] + ht * 0.5 > pl.top[c0] + slack:
		return null
	var ax := Vector2(cos(yaw), -sin(yaw))
	var az := Vector2(-ax.y, ax.x)
	var step := clampf(minf(ln, wd) / 4.0, PC * 0.75, 0.07)
	var nu := maxi(3, int(ceil(ln / step)) + 1)
	var nv := maxi(3, int(ceil(wd / step)) + 1)
	var n := nu * nv
	var sink := ht * bed
	var us := PackedFloat32Array()
	var vs := PackedFloat32Array()
	var hs := PackedFloat32Array()   # a piece's top there, or the mound less what the piece beds into it
	var on := PackedByteArray()      # 1: a piece lies there
	us.resize(n)
	vs.resize(n)
	hs.resize(n)
	on.resize(n)
	# the lowest pose: coarse, then finer round the best. Tipped, a piece covers less ground (its length times the
	# cosine of the tip), so what lies under it is looked up again for every pose.
	# (first guess: the slope of what lies under it, by least squares; then 3 x 3 poses round that, and round the best)
	var g := _slope(pl, x, z, ax, az, ln, wd)
	var best := [INF, g.x, g.y, 0.0]
	for pass_ in 3:
		var s0: float = best[1]
		var t0: float = best[2]
		var stp: float = [0.22, 0.09, 0.035][pass_]
		for a in 3:
			for b in 3:
				if pass_ > 0 and a == 1 and b == 1:
					continue
				var su := clampf(s0 + (a - 1) * stp, -0.72, 0.72)
				var sv := clampf(t0 + (b - 1) * stp, -0.72, 0.72)
				var lu := ln / sqrt(1.0 + su * su)
				var lv := wd / sqrt(1.0 + sv * sv)
				var c := -INF
				var q := 0
				for i in nu:
					var u := (float(i) / (nu - 1) - 0.5) * lu
					for j in nv:
						var v := (float(j) / (nv - 1) - 0.5) * lv
						var cell := pl.cell(x + ax.x * u + az.x * v, z + ax.y * u + az.y * v)
						if cell < 0:
							return null   # (the heap keeps inside its box)
						var piece := pl.h[cell] > pl.m[cell] + 0.001
						if piece and grit_only:
							return null   # (chips lie in the grit between the stones, never perched on one)
						if piece and pl.h[cell] - pl.m[cell] > TIER:
							return null   # (two deep at most: a stone on a stone on the grit, never a tower)
						var hh: float = pl.h[cell] if piece else pl.m[cell] - sink
						us[q] = u
						vs[q] = v
						hs[q] = hh
						on[q] = 1 if piece else 0
						c = maxf(c, hh - su * u - sv * v)
						q += 1
				var com := c + ht * 0.5 / sqrt(1.0 + su * su + sv * sv)
				if com < float(best[0]) - 0.0005 and _held(us, vs, hs, on, n, su, sv, c, sink):
					best = [com, su, sv, c]
		if pass_ == 0 and best[0] == INF:
			best = [INF, 0.0, 0.0, 0.0]   # (nothing held round the guess: try round lying flat)
	if best[0] == INF:
		return null
	var bsu: float = best[1]
	var bsv: float = best[2]
	var bc: float = best[3]
	var L := sqrt(1.0 + bsu * bsu + bsv * bsv)
	var blu := ln * 0.5 / sqrt(1.0 + bsu * bsu)
	var blv := wd * 0.5 / sqrt(1.0 + bsv * bsv)
	# the outline: its top may stand above it nowhere
	for i in nu:
		var u := (float(i) / (nu - 1) - 0.5) * 2.0 * blu
		for j in nv:
			var v := (float(j) / (nv - 1) - 0.5) * 2.0 * blv
			var cell := pl.cell(x + ax.x * u + az.x * v, z + ax.y * u + az.y * v)
			if bc + bsu * u + bsv * v + ht * L > pl.top[cell] + slack:
				return null
	# what it leaves for the next: the cells whose middles lie half a cell inside it, at its top
	var hu := blu - PC * 0.5
	var hv := blv - PC * 0.5
	var marked := false
	if hu > 0.0 and hv > 0.0:
		var r := sqrt(blu * blu + blv * blv)
		var i0 := maxi(0, int((x - r - pl.x0) / PC))
		var i1 := mini(pl.nx - 1, int((x + r - pl.x0) / PC))
		var j0 := maxi(0, int((z - r - pl.z0) / PC))
		var j1 := mini(pl.nz - 1, int((z + r - pl.z0) / PC))
		for i in range(i0, i1 + 1):
			for j in range(j0, j1 + 1):
				var d := Vector2(pl.x0 + (i + 0.5) * PC - x, pl.z0 + (j + 0.5) * PC - z)
				var u := d.dot(ax)
				var v := d.dot(az)
				if absf(u) <= hu and absf(v) <= hv:
					var c := j * pl.nx + i
					pl.h[c] = maxf(pl.h[c], bc + bsu * u + bsv * v + ht * L)
					marked = true
	if not marked:
		pl.h[c0] = maxf(pl.h[c0], bc + ht * L)
	var tx := Vector3(ax.x, bsu, ax.y).normalized()
	var tz := Vector3(az.x, bsv, az.y).normalized()
	var ty := tz.cross(tx).normalized()
	tz = tx.cross(ty).normalized()
	return Transform3D(Basis(tx, ty, tz), Vector3(x, bc, z) + ty * (ht * 0.5))


# The slope under a footprint (along its own two axes), fitted by least squares to the height map at nine points.
static func _slope(pl: Pile, x: float, z: float, ax: Vector2, az: Vector2, ln: float, wd: float) -> Vector2:
	var suh := 0.0
	var svh := 0.0
	var suu := 0.0
	var svv := 0.0
	var mean := 0.0
	var hs := []
	for i in 3:
		for j in 3:
			var u := (i - 1) * ln * 0.45
			var v := (j - 1) * wd * 0.45
			var c := pl.cell(x + ax.x * u + az.x * v, z + ax.y * u + az.y * v)
			var h: float = pl.h[c] if c >= 0 else 0.0
			hs.append([u, v, h])
			mean += h / 9.0
	for e: Array in hs:
		suh += float(e[0]) * (float(e[2]) - mean)
		svh += float(e[1]) * (float(e[2]) - mean)
		suu += float(e[0]) * float(e[0])
		svv += float(e[1]) * float(e[1])
	return Vector2(clampf(suh / maxf(suu, 1e-6), -0.8, 0.8), clampf(svh / maxf(svv, 1e-6), -0.8, 0.8))


# Does a piece whose underside is the plane (su, sv, c) rest there? What holds it up (pieces within TOUCH of its
# underside, the mound wherever it reaches up to it) must surround its middle with room to spare: in every direction
# some support lies at least 30% of the way out to its edge (two patches on a line through it are not enough: it
# would tip about that line).
static func _held(us: PackedFloat32Array, vs: PackedFloat32Array, hs: PackedFloat32Array, on: PackedByteArray, n: int, su: float, sv: float, c: float, sink: float) -> bool:
	var cu := PackedFloat32Array()
	var cv := PackedFloat32Array()
	var hu := 0.0
	var hv := 0.0
	for q in n:
		hu = maxf(hu, absf(us[q]))
		hv = maxf(hv, absf(vs[q]))
		var gap := c + su * us[q] + sv * vs[q] - hs[q]
		if gap > (TOUCH if on[q] == 1 else sink + 0.006):   # (grit within 6 mm of its underside holds it too)
			continue
		cu.append(us[q])
		cv.append(vs[q])
	if cu.size() < 3:
		return false
	# (measured in the footprint's own proportions: its edge is 1 every way)
	for k in 12:
		var dx := cos(TAU * k / 12.0) / maxf(hu, 0.001)
		var dy := sin(TAU * k / 12.0) / maxf(hv, 0.001)
		var far := -INF
		for q in cu.size():
			far = maxf(far, cu[q] * dx + cv[q] * dy)
		if far < 0.3:
			return false
	return true


# A small irregular box with its corners knocked in (ten triangles: no underside, it is bedded or lying on something).
static func _chip(st: SurfaceTool, xf: Transform3D, s: Vector3, col: Color, rng: RandomNumberGenerator, chip: float) -> void:
	var pts := []
	for c in 8:
		var sg := Vector3(1 if c & 1 else -1, 1 if c & 2 else -1, 1 if c & 4 else -1)
		pts.append(xf * (sg * s * 0.5 - sg * Vector3(rng.randf() * chip, rng.randf() * chip, rng.randf() * chip)))
	var ctr := xf.origin
	for f: Array in [[0, 1, 3, 2], [4, 5, 7, 6], [2, 3, 7, 6], [0, 2, 6, 4], [1, 3, 7, 5]]:
		var out: Vector3 = (pts[f[0]] + pts[f[1]] + pts[f[2]] + pts[f[3]]) * 0.25 - ctr
		var tone := col.darkened(rng.randf() * 0.08)
		P.grp(st)
		CP._tri(st, pts[f[0]], pts[f[1]], pts[f[2]], tone, out)
		CP._tri(st, pts[f[0]], pts[f[2]], pts[f[3]], tone, out)


# The mound drawn: the dust and grit between the pieces, its edge down to the ground at the box's sides.
static func _dust(st: SurfaceTool, pl: Pile, col: Color, from_x := -INF) -> void:
	var g := 0.15
	var flat := from_x > pl.x0
	var xs := from_x if flat else pl.x0
	var wx := pl.x0 + pl.size.x - xs
	var gx := maxi(4, int(ceil(wx / g)))
	var gz := maxi(4, int(ceil(pl.size.z / g)))
	var y := func(i: int, j: int) -> float:
		if j == 0 or j == gz or (i == 0 and not flat) or i == gx:
			return 0.0
		return _m_at(pl, maxf(xs + wx * i / gx, xs + (0.07 if flat else 0.0)), pl.z0 + pl.size.z * j / gz) + 0.012
	P.grp0(st)
	for i in gx:
		for j in gz:
			var p := []
			for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				p.append(Vector3(xs + wx * c.x / gx, y.call(c.x, c.y), pl.z0 + pl.size.z * c.y / gz))
			if p[0].y + p[1].y + p[2].y + p[3].y < 0.02:
				continue
			var shade := 1.0 - 0.12 * _vnoise(p[0].x * 3.0, p[0].z * 3.0, 31)
			CP._quad(st, p[0], p[1], p[2], p[3], Color(col.r * shade, col.g * shade, col.b * shade, col.a), Vector3.UP)


# One piece of a kind at a stage (0 big, 1 middling, 2 chips): "s" its size (x long, y high, z wide), how far its corners
# are knocked in ("chip"), its colour, the share of its height that beds into the mound ("bed"), what it is drawn as.
static func _piece(kind: String, stage: int, rng: RandomNumberGenerator) -> Dictionary:
	match kind:
		"blocks":
			if stage == 0:   # the walls' own cut blocks, whole or halved (courses 25 cm, 37.5 / 50 cm long, 30 deep)
				var half := rng.randf() < 0.3
				var ln := (0.375 if rng.randf() < 0.55 else 0.5) * (0.5 if half else 1.0)
				var s := Vector3(ln, 0.24, 0.3)
				if rng.randf() < 0.2:
					s = Vector3(ln, 0.3, 0.24)   # (on its side)
				return {"s": s, "chip": 0.04 if half else 0.025, "bulge": 0.006, "col": M.STONE.darkened(rng.randf_range(-0.06, 0.16)), "bed": rng.randf_range(0.3, 0.5)}
			if stage == 1:   # broken lumps of them
				var s := Vector3(rng.randf_range(0.12, 0.26), rng.randf_range(0.08, 0.15), rng.randf_range(0.1, 0.22))
				return {"s": s, "chip": minf(s.x, s.z) * 0.35, "bulge": 0.015, "col": M.STONE.darkened(rng.randf_range(-0.04, 0.2)), "bed": rng.randf_range(0.3, 0.5)}
			var r := rng.randf_range(0.03, 0.08)   # chips and grit
			return {"s": Vector3(r * rng.randf_range(1.0, 1.7), r * rng.randf_range(0.5, 0.9), r), "chip": r * 0.35, "small": true,
				"col": M.STONE.darkened(rng.randf_range(-0.05, 0.28)) if rng.randf() < 0.85 else Color(0.62, 0.6, 0.55), "bed": rng.randf_range(0.35, 0.6)}
		"rocks", "spoil":
			var spoil := kind == "spoil"
			var r: float = [rng.randf_range(0.2, 0.36), rng.randf_range(0.09, 0.18), rng.randf_range(0.03, 0.07)][stage]
			var s := Vector3(r * rng.randf_range(1.5, 2.2), r * rng.randf_range(0.9, 1.3), r * rng.randf_range(1.3, 1.9))
			var col := Color(0.5, 0.47, 0.42).darkened(rng.randf_range(-0.1, 0.25))
			if spoil:
				col = Color(0.44, 0.42, 0.4).darkened(rng.randf_range(-0.08, 0.3))
				if rng.randf() < 0.2:
					col = Color(0.46, 0.36, 0.28).darkened(rng.randf_range(0.0, 0.25))   # (iron-stained)
			elif rng.randf() < 0.25:
				col = Color(0.47, 0.42, 0.36).darkened(rng.randf_range(0.0, 0.2))
			return {"s": s, "chip": r * (0.5 if spoil else 0.4), "bulge": 0.0 if spoil else r * 0.22, "col": col, "small": stage == 2,
				"bed": rng.randf_range(0.25, 0.45) if stage < 2 else rng.randf_range(0.35, 0.6)}
		"plaster":
			if stage == 0:   # a slab of plaster, painted one side
				return {"s": Vector3(rng.randf_range(0.2, 0.5), 0.03, rng.randf_range(0.16, 0.36)), "plaster": true, "chip": 0.03, "col": Color(0.74, 0.71, 0.65), "bed": rng.randf_range(0.0, 0.4)}
			if stage == 1:
				if rng.randf() < 0.3:
					return {"s": Vector3(rng.randf_range(0.5, 1.1), 0.01, 0.035), "lath": true, "bed": 0.2}
				return {"s": Vector3(0.215, 0.065, 0.1025), "chip": 0.012, "col": Color(0.5, 0.31, 0.24).darkened(rng.randf_range(-0.05, 0.25)), "bed": rng.randf_range(0.2, 0.5)}
			var r := rng.randf_range(0.025, 0.06)
			return {"s": Vector3(r * 1.5, r * 0.5, r), "chip": r * 0.3, "small": true, "col": Color(0.74, 0.71, 0.65).darkened(rng.randf_range(0.0, 0.2)) if rng.randf() < 0.6 else Color(0.5, 0.31, 0.24).darkened(rng.randf_range(0.0, 0.2)), "bed": 0.45}
		"wood":
			if stage < 2:
				var pick := rng.randf()
				var ln := rng.randf_range(0.8, 1.7) if stage == 0 else rng.randf_range(0.35, 0.9)
				var wd := 0.2 if pick < 0.5 else (0.15 if pick < 0.8 else 0.05)
				var th := 0.04 if pick < 0.5 else (0.15 if pick < 0.8 else 0.025)
				return {"s": Vector3(ln, th, wd), "board": true, "col": Color(0.52, 0.47, 0.4).darkened(rng.randf_range(0.05, 0.4)), "bed": rng.randf_range(0.0, 0.3)}
			var r := rng.randf_range(0.03, 0.07)   # splinters, bark and bits
			return {"s": Vector3(r * 2.5, r * 0.4, r * 0.8), "chip": r * 0.2, "small": true, "col": Color(0.4, 0.35, 0.28).darkened(rng.randf_range(0.0, 0.3)), "bed": 0.4}
	return {}


# Grow a heap of `kind` ("blocks", "rocks", "spoil", "wood", "plaster") into the buckets of k ("stone", "earth",
# "lumber"). size: its box; ridge: [[x, height], ...] along x from ridge[0][0], the outline's crest (z = 0).
# flat_left: that end goes against the other half: a stepped face of whole blocks, cut flush.
static func build(k: Dictionary, kind: String, size: Vector3, ridge: Array, seed: int, flat_left := false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var x0 := float(ridge[0][0])
	if not k.has("stone"):
		k["stone"] = P.begin()
	var stone: SurfaceTool = k["stone"]
	if not k.has("earth"):
		k["earth"] = P.begin()
	# the stepped face: courses of whole blocks, each on the one under it, narrowing upward
	var fixed := {}
	var face_x := -INF
	if flat_left:
		face_x = x0 + 0.36
		var y := 0.0
		var nzc := int(ceil(size.z / PC))
		# (no higher than the heap it is cut from could stand beside it)
		var fh := minf(float(ridge[0][1]) * 0.9, size.z * 0.5 * REPOSE + 0.35)
		var nc := clampi(roundi(fh / 0.25), 2, 9)
		for j in nc:
			var top := fh * (j + 1) / nc
			var dz := size.z * lerpf(0.86, 0.45, (j + 0.5) / nc)
			var nb := maxi(1, int(dz / 0.5))
			for b in nb:
				var z := (b + 0.5) / nb * dz - dz * 0.5
				_stone(stone, Transform3D(Basis(Vector3.UP, rng.randf_range(-0.02, 0.02)), Vector3(x0 + 0.19, (y + top) * 0.5, z)), Vector3(0.36, top - y - 0.012, dz / nb - 0.014), _c(M.STONE.darkened(rng.randf_range(0.0, 0.18)), SLAB), rng, 0.012)
			for jj in nzc:
				var zc := -size.z * 0.5 + (jj + 0.5) * PC
				if absf(zc) <= dz * 0.5 - 0.02:
					for ii in int(0.36 / PC):
						fixed[jj * int(ceil(size.x / PC)) + ii] = top
			y = top
	var pl := _pile(size, ridge, seed, fixed)
	var fill: Color = {"blocks": Color(0.34, 0.32, 0.29), "rocks": Color(0.33, 0.3, 0.26), "spoil": Color(0.3, 0.28, 0.26), "wood": Color(0.27, 0.23, 0.18), "plaster": Color(0.42, 0.4, 0.36)}[kind]
	_dust(k["earth"], pl, fill, face_x - 0.02 if flat_left else -INF)
	# how many of each, by the box's floor area: few big ones, more lumps, many chips
	var area := size.x * size.z
	var want: Array = {"blocks": [5.0, 12.0, 60.0], "rocks": [5.0, 12.0, 40.0], "spoil": [4.0, 14.0, 52.0], "wood": [5.0, 7.0, 22.0], "plaster": [6.0, 16.0, 36.0]}[kind]
	var climb := pl.tall(x0 + size.x * 0.5) > size.z * 0.5 * REPOSE + 0.3   # (the outline rises above the mound: stack)
	for stage in 3:
		var goal := int(area * float(want[stage]))
		var placed := 0
		var tries := goal * (8 if stage == 0 else 5) * (3 if kind == "wood" else 1)
		for t in tries:
			if placed >= goal:
				break
			var x := rng.randf_range(x0 + 0.12, x0 + size.x - 0.12)
			var z := rng.randf_range(-0.5, 0.5) * (size.z - 0.24)
			if stage == 0 and climb and t % 2 == 0:
				z *= 0.35   # (half the big ones go to the crest, where they stack)
			var pc := _piece(kind, stage, rng)
			var s: Vector3 = pc["s"]
			var xf = _settle(pl, x, z, rng.randf() * TAU, s.x * 0.92, s.z * 0.92, s.y * 0.95, float(pc["bed"]), 0.06 if pc.get("small", false) else 0.1, pc.get("small", false))
			if xf == null:
				continue
			var at: Transform3D = xf
			at = Transform3D(at.basis * Basis(Vector3.RIGHT, rng.randf_range(-0.015, 0.015)) * Basis(Vector3.BACK, rng.randf_range(-0.015, 0.015)), at.origin)
			placed += 1
			if pc.get("board", false):
				var w := _wood(k)
				RM._board(w, at, s.x, s.z, s.y, pc["col"], rng.randf() * 50.0)
				if stage == 0 and rng.randf() < 0.4:
					_splinters(w, at, s.x, s.z, s.y, pc["col"], rng)
			elif pc.get("lath", false):
				RM._board(_wood(k), at, s.x, s.z, s.y, Color(0.6, 0.5, 0.36), rng.randf() * 50.0)
			elif pc.get("small", false):
				_chip(stone, at, s, _c(pc["col"], SLAB), rng, pc["chip"])
			else:
				_stone(stone, at, s, _c(pc["col"], SLAB), rng, pc["chip"], pc.get("bulge", 0.0))
				if pc.get("plaster", false):
					var paint: Color = [Color(0.86, 0.83, 0.74), Color(0.72, 0.78, 0.74), Color(0.83, 0.74, 0.6)][rng.randi() % 3]
					_stone(stone, at * Transform3D(Basis(), Vector3(0, s.y * 0.5 + 0.003, 0)), Vector3(s.x * 0.9, 0.005, s.z * 0.9), _c(paint, SLAB), rng, 0.04)


# (shared by both heaps)
static func _wood(k: Dictionary) -> SurfaceTool:
	if not k.has("lumber"):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		k["lumber"] = st
	return k["lumber"]


# A snapped end: long thin slivers sticking out of one end of a board, along its grain.
static func _splinters(st: SurfaceTool, xf: Transform3D, ln: float, wd: float, th: float, tint: Color, rng: RandomNumberGenerator) -> void:
	var e := 1.0 if rng.randf() < 0.5 else -1.0
	for i in rng.randi_range(2, 4):
		var sl := rng.randf_range(0.05, 0.16)
		var sw := wd * rng.randf_range(0.15, 0.3)
		var st_ := th * rng.randf_range(0.3, 0.6)
		var z := rng.randf_range(-0.5, 0.5) * (wd - sw)
		var y := rng.randf_range(-0.5, 0.5) * (th - st_)
		RM._board(st, xf * Transform3D(Basis(Vector3.UP, rng.randf_range(-0.08, 0.08)), Vector3(e * (ln * 0.5 + sl * 0.5 - 0.01), y, z)), sl, sw, st_, tint.lightened(0.08), rng.randf() * 50.0)
