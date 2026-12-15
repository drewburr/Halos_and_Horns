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


# ---------------------------------------------------------------- broken pieces (Dec 14)
# Ted, Dec 14: "way too many of the chunks of bricks and stone are such 'perfect' breaks. There would be some perfect
# breaks, but there would also be plenty clipped, chipped, cut, jagged, etc different kinds of breakages, w cracks".
# `_stone` above knocks a box's eight corners in and splits each face through its middle: every piece the same
# soft pyramid-faced box. A broken piece starts from the same box and is CUT: planes take corners, edges and ends
# off (Sutherland-Hodgman, face by face, the cut itself closing the hole as a new face), so a break is a real flat
# or faceted surface with a hard edge where it meets the old face. Then:
#   - the old faces (weathered "skin") are each one smooth, slightly domed face (no four-facet pyramid);
#   - a break's faces are FRESH (vertex alpha, drawn paler and coarser by refined_masonry.gd's shader), dished in
#     a little (conchoidal), each triangle its own crisp facet, and their edges kinked: a midpoint pushed off the
#     line by a hash of the edge itself, so both faces that share it agree (no gaps);
#   - nothing is ever added outside the box, so whatever rested the box still rests the piece. Cuts that reach the
#     underside stay small (a piece keeps most of its footprint) and slanted ends lose more at the top than below.
# Kinds (`style`):
#   clean    a few corners just knocked, as before (some breaks ARE clean)
#   chipped  one to three corners or arrises taken off in flat scallops, and a nick or two
#   clipped  an end sheared off on a slant
#   jagged   an end snapped off rough: two or three planes meeting in a ridge, kinked edges, dished facets
#   stepped  an end broken in two levels, a step between (two cut pieces, the lower one let into the upper)
#   cracked  split right through, the halves a few mm apart, one tipped open a degree or two
#   slab     (plaster, flags) an irregular outline: upright cuts round the edge, a zigzag rim
const FRESH := 0.4

const STYLES := {
	"block": [["clean", 0.14], ["chipped", 0.3], ["clipped", 0.17], ["jagged", 0.17], ["stepped", 0.09], ["cracked", 0.13]],
	"half": [["jagged", 0.45], ["clipped", 0.3], ["stepped", 0.25]],
	"lump": [["clean", 0.1], ["chipped", 0.3], ["clipped", 0.2], ["jagged", 0.32], ["cracked", 0.08]],
	"rock": [["clean", 0.62], ["chipped", 0.18], ["cracked", 0.12], ["clipped", 0.08]],
	"spoil": [["jagged", 0.4], ["clipped", 0.25], ["chipped", 0.3], ["cracked", 0.05]],
	"brick": [["clean", 0.2], ["chipped", 0.4], ["clipped", 0.2], ["jagged", 0.2]],
	"slab": [["slab", 1.0]],
}


static func _pick_style(set_: String, rng: RandomNumberGenerator) -> String:
	var r := rng.randf()
	for e: Array in STYLES[set_]:
		r -= float(e[1])
		if r <= 0.0:
			return e[0]
	return STYLES[set_][0][0]


# A box (half size h) as faces: [points round it, outward normal, broken?, jag]
static func _box_faces(h: Vector3) -> Array:
	var c := []
	for i in 8:
		c.append(Vector3(h.x if i & 1 else -h.x, h.y if i & 2 else -h.y, h.z if i & 4 else -h.z))
	var out := []
	for f: Array in [[[0, 2, 3, 1], Vector3.FORWARD], [[4, 5, 7, 6], Vector3.BACK], [[0, 1, 5, 4], Vector3.DOWN],
			[[2, 6, 7, 3], Vector3.UP], [[0, 4, 6, 2], Vector3.LEFT], [[1, 3, 7, 5], Vector3.RIGHT]]:
		var pts := []
		for i: int in f[0]:
			pts.append(c[i])
		out.append([pts, f[1], false, 0.0])
	return out


# Keep what lies on the inside of a plane (n . p <= d); the cut closes as a broken face (`jag`: how kinked its edges).
static func _cut(faces: Array, n: Vector3, d: float, jag: float) -> Array:
	var out := []
	var on := []
	for f: Array in faces:
		var pts: Array = f[0]
		var res := []
		var m := pts.size()
		for i in m:
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[(i + 1) % m]
			var da := n.dot(a) - d
			var db := n.dot(b) - d
			if da <= 0.0:
				res.append(a)
			if (da <= 0.0) != (db <= 0.0):
				var p := a.lerp(b, da / (da - db))
				res.append(p)
				on.append(p)
		var clean := []
		for p: Vector3 in res:
			if clean.is_empty() or (clean[clean.size() - 1] as Vector3).distance_to(p) > 0.0005:
				clean.append(p)
		if clean.size() > 1 and (clean[0] as Vector3).distance_to(clean[clean.size() - 1]) <= 0.0005:
			clean.pop_back()
		if clean.size() >= 3:
			out.append([clean, f[1], f[2], f[3]])
	var uniq := []
	for p: Vector3 in on:
		var dup := false
		for q: Vector3 in uniq:
			if q.distance_to(p) <= 0.0005:
				dup = true
				break
		if not dup:
			uniq.append(p)
	if uniq.size() >= 3:
		var mid := Vector3.ZERO
		for p: Vector3 in uniq:
			mid += p / uniq.size()
		var u := ((uniq[0] as Vector3) - mid).normalized()
		var v := n.cross(u)
		uniq.sort_custom(func(a: Vector3, b: Vector3) -> bool: return atan2((a - mid).dot(v), (a - mid).dot(u)) < atan2((b - mid).dot(v), (b - mid).dot(u)))
		out.append([uniq, n, true, jag])
	return out


# The planes a style cuts a piece of size s with: [normal, d, jag]. Deterministic from rng.
static func _planes(s: Vector3, style: String, rng: RandomNumberGenerator) -> Array:
	var h := s * 0.5
	var mn := minf(s.x, minf(s.y, s.z))
	var out := []
	var corner := func(top_share: float, depth: float, jag: float) -> void:
		var sg := Vector3(1.0 if rng.randf() < 0.5 else -1.0, 1.0 if rng.randf() < top_share else -1.0, 1.0 if rng.randf() < 0.5 else -1.0)
		var w := Vector3(rng.randf_range(0.35, 1.0), rng.randf_range(0.35, 1.0), rng.randf_range(0.35, 1.0))
		var t := depth * (1.0 if sg.y > 0.0 else 0.45)   # (the underside loses little: it is what the piece rests on)
		var nn := (sg * w).normalized()
		out.append([nn, nn.dot(sg * h) - t, jag])
	var arris := func(depth: float, jag: float) -> void:
		# an arris (edge) taken off along its length: an upright one, or one along the top
		var nn: Vector3
		if rng.randf() < 0.4:
			nn = Vector3((1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(0.5, 1.0), 0.0, (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(0.5, 1.0))
		elif rng.randf() < 0.5:
			nn = Vector3((1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(0.5, 1.0), rng.randf_range(0.5, 1.0), rng.randf_range(-0.15, 0.15))
		else:
			nn = Vector3(rng.randf_range(-0.15, 0.15), rng.randf_range(0.5, 1.0), (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(0.5, 1.0))
		nn = nn.normalized()
		var far := absf(nn.x) * h.x + absf(nn.y) * h.y + absf(nn.z) * h.z
		out.append([nn, far - depth, jag])
	# an end broken off along the piece's length (x) at end e: the plane leans back so the top loses more than the foot
	var end_cut := func(e: float, lean: float, keep_foot: float, jag: float) -> void:
		var nn := Vector3(e * cos(lean), sin(lean), rng.randf_range(-0.3, 0.3)).normalized()
		var foot := Vector3(e * (h.x - keep_foot), -h.y, 0.0)
		out.append([nn, nn.dot(foot), jag])
	match style:
		"clean":
			for i in rng.randi_range(0, 2):
				corner.call(0.7, mn * rng.randf_range(0.06, 0.14), 0.0)
		"chipped":
			for i in rng.randi_range(1, 3):
				if rng.randf() < 0.6:
					corner.call(0.75, mn * rng.randf_range(0.18, 0.42), mn * 0.04)
				else:
					arris.call(mn * rng.randf_range(0.1, 0.26), mn * 0.04)
			for i in rng.randi_range(0, 2):   # nicks
				corner.call(0.6, mn * rng.randf_range(0.05, 0.1), 0.0)
		"clipped":
			var e := 1.0 if rng.randf() < 0.5 else -1.0
			end_cut.call(e, rng.randf_range(0.25, 0.95), s.x * rng.randf_range(0.0, 0.12), mn * 0.03)
			if rng.randf() < 0.5:
				corner.call(0.75, mn * rng.randf_range(0.12, 0.3), mn * 0.03)
		"jagged":
			var e := 1.0 if rng.randf() < 0.5 else -1.0
			var base := s.x * rng.randf_range(0.02, 0.14)
			var lean := rng.randf_range(-0.15, 0.5)
			for i in rng.randi_range(2, 3):   # planes meeting in ridges and points: a rough fracture
				var nn := Vector3(e * cos(lean), sin(lean), 0.0).rotated(Vector3.UP, rng.randf_range(-0.6, 0.6)).rotated(Vector3(0, 0, 1), rng.randf_range(-0.35, 0.35)).normalized()
				var foot := Vector3(e * (h.x - base - rng.randf_range(0.0, s.x * 0.08)), -h.y * rng.randf_range(0.2, 1.0), rng.randf_range(-h.z, h.z) * 0.5)
				out.append([nn, nn.dot(foot), mn * rng.randf_range(0.12, 0.22)])
			if rng.randf() < 0.6:
				corner.call(0.7, mn * rng.randf_range(0.15, 0.35), mn * 0.06)
		"cracked":
			for i in rng.randi_range(0, 2):
				corner.call(0.7, mn * rng.randf_range(0.08, 0.25), mn * 0.03)
		"slab":
			# upright cuts round the outline, every one with a kinked rim
			for i in rng.randi_range(3, 5):
				var a := rng.randf() * TAU
				var nn := Vector3(cos(a), rng.randf_range(-0.15, 0.15), sin(a)).normalized()
				var far := absf(nn.x) * h.x + absf(nn.z) * h.z
				out.append([nn, far - minf(h.x, h.z) * rng.randf_range(0.15, 0.6), minf(h.x, h.z) * 0.18])
	return out


# The faces of a piece (size s, centre at the origin) cut by `planes`, each vertex knocked in a little (`knock`).
static func _cut_faces(s: Vector3, planes: Array, knock: float, rng: RandomNumberGenerator) -> Array:
	var faces := _box_faces(s * 0.5)
	for pl: Array in planes:
		faces = _cut(faces, pl[0], pl[1], pl[2])
	# weld: a corner two faces worked out separately is ONE point (else the rounding below could key them apart and
	# their knocks and kinks differ: a crack between the faces; test_faces found it on the ruin)
	var welded: Array[Vector3] = []
	for f: Array in faces:
		var pts: Array = f[0]
		for i in pts.size():
			var p: Vector3 = pts[i]
			var hit := -1
			for w in welded.size():
				if welded[w].distance_to(p) <= 0.001:
					hit = w
					break
			if hit < 0:
				welded.append(p)
				hit = welded.size() - 1
			pts[i] = welded[hit]
	if knock > 0.0:
		# (the same point moves the same way on every face it belongs to: keyed by where it is)
		var moved := {}
		for f: Array in faces:
			var pts: Array = f[0]
			for i in pts.size():
				var p: Vector3 = pts[i]
				var key := Vector3i(roundi(p.x * 2000.0), roundi(p.y * 2000.0), roundi(p.z * 2000.0))
				if not moved.has(key):
					moved[key] = p - Vector3(signf(p.x) * rng.randf(), signf(p.y) * rng.randf() * 0.5, signf(p.z) * rng.randf()) * knock
				pts[i] = moved[key]
	return faces


# A hash of an edge (both faces that share it get the same number): -0.5..0.5 three ways.
static func _edge_jit(a: Vector3, b: Vector3, seed: int) -> Vector3:
	var ka := Vector3i(roundi(a.x * 2000.0), roundi(a.y * 2000.0), roundi(a.z * 2000.0))
	var kb := Vector3i(roundi(b.x * 2000.0), roundi(b.y * 2000.0), roundi(b.z * 2000.0))
	var s := 0
	for k: Vector3i in [ka, kb]:
		s += k.x * 73856093 ^ k.y * 19349663 ^ k.z * 83492791
	return Vector3(_hn(s, 1, seed) - 0.5, _hn(s, 2, seed) - 0.5, _hn(s, 3, seed) - 0.5)


# Draw cut faces through xf: skin faces one smooth dome each, broken faces crisp facets with kinked edges.
static func _draw_faces(st: SurfaceTool, xf: Transform3D, faces: Array, col: Color, rng: RandomNumberGenerator, bulge: float, seed: int, grp := Callable()) -> void:
	# the kinked edges: every edge of a broken face (and so the same edge of the skin face beside it) gets a midpoint
	var ctr := Vector3.ZERO
	var nall := 0
	for f: Array in faces:
		for p: Vector3 in f[0]:
			ctr += p
			nall += 1
	ctr /= maxf(nall, 1)
	# how wide the narrowest face along each edge is: a kink deeper than a fraction of that folds the face over
	# (test_faces saw folded, back-facing bits on the ruin's stones)
	var narrow := {}
	for f: Array in faces:
		var fp: Array = f[0]
		var fm := Vector3.ZERO
		for p: Vector3 in fp:
			fm += p / fp.size()
		var w := 9.0
		for i in fp.size():
			var a: Vector3 = fp[i]
			var b: Vector3 = fp[(i + 1) % fp.size()]
			var dd := (b - a).normalized()
			var off := (fm - a) - dd * (fm - a).dot(dd)
			w = minf(w, off.length())
		for i in fp.size():
			var key := _ekey(fp[i], fp[(i + 1) % fp.size()])
			narrow[key] = minf(narrow.get(key, 9.0), w)
	var kinks := {}
	for f: Array in faces:
		if not f[2] or float(f[3]) <= 0.0:
			continue
		var pts: Array = f[0]
		for i in pts.size():
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[(i + 1) % pts.size()]
			var ln := a.distance_to(b)
			if ln < 0.025:
				continue
			var key := _ekey(a, b)
			if kinks.has(key):
				continue
			var j := _edge_jit(a, b, seed)
			var dir := (b - a) / ln
			var m0 := (a + b) * 0.5
			var inward := ctr - m0
			inward -= dir * inward.dot(dir)
			inward = inward.normalized()
			j -= dir * j.dot(dir)
			j += inward * (absf(j.dot(inward)) - j.dot(inward))   # (always INTO the piece: it never grows out of its box)
			kinks[key] = m0 + dir * (j.x * 0.3 * ln) + j * minf(float(f[3]), minf(ln * 0.35, float(narrow.get(key, 9.0)) * 0.6))
	var flip := xf.basis.determinant() < 0.0
	for f: Array in faces:
		var pts: Array = f[0]
		var nrm: Vector3 = f[1]
		var brk: bool = f[2]
		var mid := Vector3.ZERO
		for p: Vector3 in pts:
			mid += p / pts.size()
		var span := 0.0
		for p: Vector3 in pts:
			span = maxf(span, p.distance_to(mid))
		var tone: Color
		var lift := 0.0
		if brk:
			lift = -span * rng.randf_range(0.0, 0.2)   # (dished: a conchoidal break)
			tone = _c(col.lightened(rng.randf_range(0.04, 0.12)).lerp(Color(0.62, 0.57, 0.5), 0.12), FRESH)
		else:
			lift = bulge * rng.randf_range(0.3, 1.0)
			tone = col.darkened(rng.randf() * 0.07)
			if grp.is_valid(): grp.call(st)
			else: P.grp(st)   # (one smooth face)
		mid += nrm * lift
		# the outline with its kinks, fanned round its middle in the outline's own turn (Dec 15, test_faces: each
		# triangle was wound by the face's normal on its own, so a kinked, dished face that folded over came out half
		# one way, half the other). A fan that would fold back is fanned from the kinked outline's own middle instead,
		# or cut into triangles flat.
		var ring: Array = []
		for i in pts.size():
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[(i + 1) % pts.size()]
			ring.append(a)
			var key := _ekey(a, b)
			if kinks.has(key):
				ring.append(kinks[key])
		var tris := _fan(ring, mid, nrm)
		if tris.is_empty():
			var rm := Vector3.ZERO
			for p: Vector3 in ring:
				rm += p / ring.size()
			tris = _fan(ring, rm + nrm * lift, nrm)
		if tris.is_empty():
			tris = _flat(ring, nrm)
		if tris.is_empty():
			# (an outline that crosses itself: fanned from its middle anyway, still in its own turn)
			for i in ring.size():
				tris.append([ring[i], ring[(i + 1) % ring.size()], mid])
		for t: Array in tris:
			if brk:
				if grp.is_valid(): grp.call(st)
				else: P.grp(st)   # (each its own facet)
			# (a -> b -> c runs counter-clockwise seen from outside: Godot's front is clockwise)
			var a: Vector3 = xf * (t[0] as Vector3)
			var b: Vector3 = xf * (t[1] as Vector3)
			var c: Vector3 = xf * (t[2] as Vector3)
			for p: Vector3 in ([a, c, b] if not flip else [a, b, c]):
				st.set_color(tone)
				st.add_vertex(p)


# The fan round `c` over the ring, in the ring's own turn (the cut faces run counter-clockwise seen from outside, so a
# face knocked over stays joined to its neighbours); empty if any triangle would fold back against nrm.
static func _fan(ring: Array, c: Vector3, nrm: Vector3) -> Array:
	var tris := []
	for i in ring.size():
		var a: Vector3 = ring[i]
		var b: Vector3 = ring[(i + 1) % ring.size()]
		var n := (b - a).cross(c - a)
		if n.dot(nrm) <= 0.0 and n.length() > 1e-9:
			return []
		tris.append([a, b, c])
	return tris


# The ring cut into triangles in its own plane (ear clipping), each turning the way the ring does.
static func _flat(ring: Array, nrm: Vector3) -> Array:
	var ax := nrm.cross(Vector3.UP if absf(nrm.y) < 0.9 else Vector3.RIGHT).normalized()
	var ay := nrm.cross(ax)
	var poly := PackedVector2Array()
	var area := 0.0
	for p: Vector3 in ring:
		poly.append(Vector2(p.dot(ax), p.dot(ay)))
	for i in poly.size():
		area += poly[i].cross(poly[(i + 1) % poly.size()])
	var idx := Geometry2D.triangulate_polygon(poly)
	var tris := []
	for t in range(0, idx.size() - 2, 3):
		var a: Vector3 = ring[idx[t]]
		var b: Vector3 = ring[idx[t + 1]]
		var c: Vector3 = ring[idx[t + 2]]
		if (poly[idx[t + 1]] - poly[idx[t]]).cross(poly[idx[t + 2]] - poly[idx[t]]) * area < 0.0:
			tris.append([b, a, c])
		else:
			tris.append([a, b, c])
	return tris


static func _ekey(a: Vector3, b: Vector3) -> String:
	var ka := Vector3i(roundi(a.x * 2000.0), roundi(a.y * 2000.0), roundi(a.z * 2000.0))
	var kb := Vector3i(roundi(b.x * 2000.0), roundi(b.y * 2000.0), roundi(b.z * 2000.0))
	if ka.x > kb.x or (ka.x == kb.x and (ka.y > kb.y or (ka.y == kb.y and ka.z > kb.z))):
		var t := ka
		ka = kb
		kb = t
	return "%d,%d,%d|%d,%d,%d" % [ka.x, ka.y, ka.z, kb.x, kb.y, kb.z]


# A broken piece (see above): size s (x its length), centre at the origin, landed by xf. `set_` picks the mix of
# styles ("block", "half", "lump", "rock", "spoil", "brick", "slab"), or `style` names one. Returns the style.
static func _broken(st: SurfaceTool, xf: Transform3D, s: Vector3, col: Color, rng: RandomNumberGenerator, chip: float, bulge := 0.0, set_ := "block", style := "", grp := Callable()) -> String:
	if style == "":
		style = _pick_style(set_, rng)
	var seed := rng.randi() % 100000
	var knock := chip * 0.35
	var planes := _planes(s, style, rng)
	var h := s * 0.5
	match style:
		"stepped":
			# the end broken in two levels: the upper part stops short, the lower runs on further (it keeps the foot)
			var e := 1.0 if rng.randf() < 0.5 else -1.0
			var at := h.x - s.x * rng.randf_range(0.16, 0.3)
			var lvl := -h.y + s.y * rng.randf_range(0.35, 0.6)
			var jag := minf(s.y, s.z) * 0.12
			var upper := planes.duplicate()
			upper.append([Vector3(e, rng.randf_range(-0.15, 0.05), rng.randf_range(-0.2, 0.2)).normalized(), at, jag])
			_draw_faces(st, xf, _cut_faces(s, upper, knock, rng), col, rng, bulge, seed, grp)
			var lower := planes.duplicate()
			lower.append([Vector3(-e, 0, 0), -(at - 0.012), 0.0])   # (let 12 mm into the upper part: its inner face is hidden)
			lower.append([Vector3(rng.randf_range(-0.12, 0.12), 1, rng.randf_range(-0.12, 0.12)).normalized(), lvl, jag])
			var en := Vector3(e, rng.randf_range(0.2, 0.7), rng.randf_range(-0.3, 0.3)).normalized()
			lower.append([en, en.dot(Vector3(e * (h.x - s.x * rng.randf_range(0.0, 0.08)), -h.y, 0)), jag])
			_draw_faces(st, xf, _cut_faces(s, lower, knock * 0.5, rng), col, rng, bulge, seed + 1, grp)
		"cracked":
			# split through, across its length a little off the middle; the far half tipped open about its foot
			var nn := Vector3(1.0, rng.randf_range(-0.35, 0.35), rng.randf_range(-0.5, 0.5)).normalized()
			var d := rng.randf_range(-0.22, 0.22) * s.x * nn.x
			var gap := clampf(minf(s.y, s.z) * 0.025, 0.003, 0.008)
			var jag := minf(s.y, s.z) * 0.06
			var a := planes.duplicate()
			a.append([nn, d - gap * 0.5, jag])
			_draw_faces(st, xf, _cut_faces(s, a, knock, rng), col, rng, bulge, seed, grp)
			var b := planes.duplicate()
			b.append([-nn, -(d + gap * 0.5), jag])
			var pivot := Vector3((d + nn.y * h.y) / nn.x, -h.y, 0.0)
			var tip := Transform3D(Basis(Vector3(0, 0, 1), -rng.randf_range(0.01, 0.03)), Vector3.ZERO)
			tip = Transform3D(Basis(), pivot) * tip * Transform3D(Basis(), -pivot)
			_draw_faces(st, xf * tip, _cut_faces(s, b, knock, rng), col, rng, bulge, seed + 1, grp)
		_:
			_draw_faces(st, xf, _cut_faces(s, planes, knock, rng), col, rng, bulge, seed, grp)
	return style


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
	# (Dec 15, test_faces: the mound stood open at a high end and underneath: drawn on its own, its open edge loops
	# closed, then copied in)
	P.into(st, Transform3D.IDENTITY, func(t: SurfaceTool) -> void:
		for i in gx:
			for j in gz:
				var p := []
				for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
					p.append(Vector3(hp.x0 + hp.size.x * c.x / gx, y.call(c.x, c.y), -hp.size.z * 0.5 + hp.size.z * c.y / gz))
				if p[0].y + p[1].y + p[2].y + p[3].y < 0.001:
					continue   # (flat on the ground: it drew a brown mat round the heap)
				P.grp0(t)
				CP._quad(t, p[0], p[1], p[2], p[3], col, Vector3.UP)
		_cap_holes(t, col))
	# fill the height map with it
	for i in hp.nx:
		for j in hp.nz:
			var x := hp.x0 + (i + 0.5) * CELL
			var z := -hp.size.z * 0.5 + (j + 0.5) * CELL
			hp.h[j * hp.nx + i] = maxf(_mound(hp, x, z, under) - 0.04, 0.0)


# Close every open edge loop in what `st` holds (Dec 14, from refined_village_b: the mound stands open at a high end and
# underneath). Each loop is fanned from its lowest level, under the middle of whatever of it stands higher (a cut end:
# so its fan is the end's own wall and the ground under the mound), wound against the faces beside it.
static func _cap_holes(st: SurfaceTool, col: Color) -> void:
	var arr: Array = st.commit_to_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX] if arr[Mesh.ARRAY_VERTEX] != null else PackedVector3Array()
	var ids := {}
	var pts: Array[Vector3] = []
	var vid := PackedInt32Array()
	for p in v:
		var key := Vector3i(roundi(p.x * 5000.0), roundi(p.y * 5000.0), roundi(p.z * 5000.0))
		if not ids.has(key):
			ids[key] = pts.size()
			pts.append(p)
		vid.append(ids[key])
	var edges := {}
	for t in range(0, vid.size() - 2, 3):
		for e in 3:
			var a := vid[t + e]
			var b := vid[t + (e + 1) % 3]
			if a != b:
				edges[Vector2i(a, b)] = true
	var nxt := {}
	for e: Vector2i in edges:
		if not edges.has(Vector2i(e.y, e.x)):
			nxt[e.x] = e.y
	var seen := {}
	for s: int in nxt:
		if seen.has(s):
			continue
		var loop: Array[int] = []
		var at := s
		while not seen.has(at) and nxt.has(at):
			seen[at] = true
			loop.append(at)
			at = nxt[at]
		if loop.size() < 3 or at != s:
			continue
		var lo := INF
		for i in loop:
			lo = minf(lo, pts[i].y)
		var c := Vector3.ZERO
		var n := 0
		for i in loop:
			if pts[i].y > lo + 0.05:
				c += pts[i]
				n += 1
		if n == 0:
			for i in loop:
				c += pts[i]
			n = loop.size()
		c /= n
		c.y = lo
		P.grp(st)
		for j in loop.size():
			var a := pts[loop[j]]
			var b := pts[loop[(j + 1) % loop.size()]]
			if (a - c).cross(b - c).length() < 1e-8:
				continue
			for p: Vector3 in [b, a, c]:
				st.set_color(col.darkened(0.15))
				st.add_vertex(p)
	P.grp0(st)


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
static func _chip(st: SurfaceTool, xf: Transform3D, s: Vector3, col: Color, rng: RandomNumberGenerator, chip: float, vary := false) -> void:
	var pts := []
	var box := []
	for c in 8:
		var sg := Vector3(1 if c & 1 else -1, 1 if c & 2 else -1, 1 if c & 4 else -1)
		box.append(sg * s * 0.5)
		pts.append(sg * s * 0.5 - sg * Vector3(rng.randf() * chip, rng.randf() * chip, rng.randf() * chip))
	var fresh := [false, false, false, false, false]
	if vary:
		# (Dec 14) not every chip a little box: wedges (the top drawn to a ridge), flakes (thin, tipped), shards (a
		# corner pulled right in), and on most a face or two of fresh break
		var r := rng.randf()
		if r < 0.28:
			var rz := rng.randf_range(-0.3, 0.3) * s.z
			for c: int in [2, 3, 6, 7]:
				var p: Vector3 = pts[c]
				pts[c] = Vector3(p.x, p.y, lerpf(p.z, rz, 0.82))
		elif r < 0.44:
			for c: int in [2, 3, 6, 7]:
				var p: Vector3 = pts[c]
				pts[c] = Vector3(p.x, lerpf(p.y, -s.y * 0.5, 0.5) + (0.15 * s.y if c & 1 else 0.0), p.z)
		elif r < 0.6:
			var c: int = [2, 3, 6, 7][rng.randi() % 4]
			pts[c] = (pts[c] as Vector3) * 0.25
		for i in 5:
			fresh[i] = rng.randf() < 0.35
	# (Dec 15, test_faces: on a thin chip the corners' jitter could carry a top corner under the one below it, and the
	# chip came out inside out: each top corner stays a fifth of the chip's height above its bottom one)
	for c: int in [0, 1, 4, 5]:
		var lo: Vector3 = pts[c]
		var hi: Vector3 = pts[c + 2]
		if hi.y < lo.y + s.y * 0.2:
			var mid := (hi.y + lo.y) * 0.5
			pts[c] = Vector3(lo.x, mid - s.y * 0.1, lo.z)
			pts[c + 2] = Vector3(hi.x, mid + s.y * 0.1, hi.z)
	# (Dec 15, test_faces: closed underneath now, a tipped chip showed its inside; and every face wound from the box it
	# started as, not each triangle by its own guess, which turned a shard's pulled-in corner the wrong way. The
	# underside draws no random number, so every chip lies as it did.)
	var flip := xf.basis.determinant() < 0.0
	for i in 8:
		pts[i] = xf * (pts[i] as Vector3)
	var fi := 0
	for f: Array in [[0, 1, 3, 2], [4, 5, 7, 6], [2, 3, 7, 6], [0, 2, 6, 4], [1, 3, 7, 5], [0, 1, 5, 4]]:
		var tone := col.darkened(0.04)
		if fi < 5:
			tone = col.darkened(rng.randf() * 0.08)
			if fresh[fi]:
				tone = _c(tone.lightened(0.08), FRESH)
		fi += 1
		# (Godot's front is clockwise: seen from outside the box, a -> b -> c runs clockwise)
		var q0: Vector3 = box[f[0]]
		var o0: Vector3 = (q0 + box[f[1]] + box[f[2]] + box[f[3]]) * 0.25
		var ccw := ((box[f[1]] as Vector3) - q0).cross((box[f[2]] as Vector3) - q0).dot(o0) > 0.0
		var ord: Array = [f[0], f[3], f[2], f[1]] if ccw != flip else f
		P.grp(st)
		for t: Array in [[0, 1, 2], [0, 2, 3]]:
			for j: int in t:
				st.set_color(tone)
				st.add_vertex(pts[ord[j]])


static func _burn(rng: RandomNumberGenerator, n: int) -> void:
	for i in n:
		rng.randf()


# A slab of plaster with a broken outline (style "slab"), its paint layer cut by the same planes a little inside.
static func _plaster_slab(st: SurfaceTool, xf: Transform3D, s: Vector3, col: Color, paint: Color, rng: RandomNumberGenerator) -> void:
	var planes := _planes(s, "slab", rng)
	var seed := rng.randi() % 100000
	_draw_faces(st, xf, _cut_faces(s, planes, 0.004, rng), col, rng, 0.0, seed)
	var o := Vector3(0, s.y * 0.5 + 0.003, 0)
	var inset := []
	for pl: Array in planes:
		var n: Vector3 = pl[0]
		inset.append([n, float(pl[1]) - n.dot(o) - 0.012 * rng.randf_range(0.3, 1.0), 0.0])
	# (the paint flakes: a corner or two of it gone, showing the plaster)
	for i in rng.randi_range(0, 2):
		var a := rng.randf() * TAU
		var n := Vector3(cos(a), 0.0, sin(a))
		inset.append([n, (absf(n.x) * s.x + absf(n.z) * s.z) * 0.45 * rng.randf_range(0.6, 0.95), 0.0])
	_draw_faces(st, xf * Transform3D(Basis(), o), _cut_faces(Vector3(s.x * 0.97, 0.005, s.z * 0.97), inset, 0.0, rng), paint, rng, 0.0, seed + 1)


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
			# (Dec 15: a corner square with three corners on the rim had one half lying flat at y = 0, in the plane of
			# the ground the heap stands on: it z-fought the ground. That half is left out: the ground is there)
			for tri: Array in [[0, 1, 2], [0, 2, 3]]:
				if p[tri[0]].y < 0.0005 and p[tri[1]].y < 0.0005 and p[tri[2]].y < 0.0005:
					continue
				CP._tri(st, p[tri[0]], p[tri[1]], p[tri[2]], Color(col.r * shade, col.g * shade, col.b * shade, col.a), Vector3.UP)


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
			# (Dec 14: each piece's break comes from its own generator, and the heap's own draws as many numbers as the
			# old `_stone` / `_chip` did, so every piece still lands exactly where Ted saw it)
			var brng := RandomNumberGenerator.new()
			brng.seed = seed * 7919 + stage * 100003 + placed
			if pc.get("board", false):
				var w := _wood(k)
				RM._board(w, at, s.x, s.z, s.y, pc["col"], rng.randf() * 50.0)
				if stage == 0 and rng.randf() < 0.4:
					_splinters(w, at, s.x, s.z, s.y, pc["col"], rng)
			elif pc.get("lath", false):
				RM._board(_wood(k), at, s.x, s.z, s.y, Color(0.6, 0.5, 0.36), rng.randf() * 50.0)
			elif pc.get("small", false):
				_burn(rng, 29)
				_chip(stone, at, s, _c(pc["col"], SLAB), brng, pc["chip"], true)
			elif pc.get("plaster", false):
				_burn(rng, 36)
				var paint: Color = [Color(0.86, 0.83, 0.74), Color(0.72, 0.78, 0.74), Color(0.83, 0.74, 0.6)][rng.randi() % 3]
				_burn(rng, 36)
				_plaster_slab(stone, at, s, _c(pc["col"], SLAB), _c(paint, SLAB), brng)
			else:
				_burn(rng, 36)
				var set_: String = {"blocks": "half" if stage == 0 and s.x < 0.26 else ("block" if stage == 0 else "lump"), "rocks": "rock", "spoil": "spoil", "plaster": "brick"}.get(kind, "block")
				_broken(stone, at, s, _c(pc["col"], SLAB), brng, pc["chip"], pc.get("bulge", 0.0), set_)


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
