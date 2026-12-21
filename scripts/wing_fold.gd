# A demon's wings shut (Ted, Dec 20: the folded wings "look weird in multiple models": the old fold only turned the
# wing's joints, so the membrane stayed one stiff sheet and swung over the head as a flat slab). This is the wing at
# rest as a bat or a dragon carries it: the arm down the back, the forearm back up to the shoulder with the wrist's claw
# standing just above it, the fingers closed side by side like an umbrella's ribs, hanging toward the hips or the calves
# (as long as they are), the skin gathered between them in soft pleats.
#
# HOW. Turning bones can't gather a sheet, so the shut wing is a SHAPE: every point of the wing's mesh gets a second
# place (a blend shape, "fold") worked out here from where it lies on the open wing: on which bone, how far along it, how
# far across the skin between two of them. wing_motion.gd raises the shape as the body stands or crouches and lowers it
# as the wing opens, while the joints turn as they always did. No more triangles, no more bones; the open wing
# and every moving pose are untouched (the shape is at 0 there).
#   - a tagged membrane (`shaped`): the skin by its UV (x along the fingers, y panel + across: demon_wings.gd's layout,
#     which every membrane here keeps), everything else (bones, claws, spurs, wraps, ice) as separate islands, each going
#     rigidly with the bone it is on; the thumb's claw at the wrist stays standing.
#   - a wing of feathers built in sections (`feathers`, the Plague Doctor's): every feather is an island, its quill moved
#     to the folded arm and the vane turned down beside its neighbours.
#
# FITTING. `FIT` is the shut wing on an ordinary back; a skin whose back, coat or tail needs otherwise says so on its
# "Wings" node: n.set_meta("fold", {"back": 0.05, ...}) (only what differs). All in model units, for the right wing (x out,
# y up, z to the front, from the wing's root).
extends RefCounted

const SHAPE := "fold"
const FIT := {
	"yaw": 0.2,                            # the wing's plane: 0 flat on the back, + its outer edge turned back from it
	"arm": Vector3(0.38, -0.86, -0.27),    # the way the upper arm goes (shoulder to elbow)
	"fore": Vector3(0.12, 0.98, -0.02),    # ...the forearm (elbow to wrist)
	"hand": Vector3(0.05, -0.99, -0.1),    # ...the closed fingers (wrist to tips)
	"back": 0.04,                          # how much further back than its root the wing lies
	"fan": 0.085,                          # the angle between one finger and the next (radians)
	"layer": 0.013,                        # each finger this much further out than the last
	"pleat": 0.05,                         # how deep the skin folds in between two fingers
	"reach": 1.0,                          # the fingers' length, shut (curled a little: under 1)
	"thumb": 0.0,                          # the wrist claw's lean outward (radians)
}

static var _cache := {}


# The shut wing's bones, worked out from the open one's joints (right wing, the mesh's scale in): every rib as points
# at even steps from the wrist, open and shut.
class Bones:
	const N := 12
	var fit: Dictionary
	var s: Vector3
	var e: Vector3
	var w: Vector3
	var e1: Vector3
	var w1: Vector3
	var o: Vector3               # the shut wing's plane: outward...
	var nn: Vector3              # ...and its front face
	var open: Array = []         # per rib (fingers from the leading one, then the arm): points from the wrist out
	var shut: Array = []
	var gap: Array = []          # per panel: how wide the open skin is, at each step
	var arm_i := 0

	func _init(joints: Array, fingers: Array, sc: float, f: Dictionary) -> void:
		fit = f
		s = (joints[0] as Vector3) * sc
		e = (joints[1] as Vector3) * sc
		w = (joints[2] as Vector3) * sc
		var yaw: float = f["yaw"]
		o = Vector3(cos(yaw), 0.0, -sin(yaw))
		nn = o.cross(Vector3.UP)
		e1 = s + (f["arm"] as Vector3).normalized() * s.distance_to(e) + Vector3(0, 0, -float(f["back"]))
		w1 = e1 + (f["fore"] as Vector3).normalized() * e.distance_to(w)
		var hd := (f["hand"] as Vector3).normalized()
		var n := fingers.size()
		for i in n:
			var mid: Vector3 = (fingers[i][0] as Vector3) * sc     # (as tagged: from the wing's root, not the wrist)
			var tip: Vector3 = (fingers[i][1] as Vector3) * sc
			var a := _curve3(w, mid, tip)
			open.append(a)
			# the leading finger outermost, the last one along the forearm
			var turn := (float(n - 1) * 0.5 - i) * float(f["fan"])
			var d := (hd * cos(turn) + o * sin(turn)).normalized()
			var lift := -nn * float(f["layer"]) * (n - 1 - i) + o * 0.006 * (n - 1 - i)
			var length := w.distance_to(tip)
			var b := PackedVector3Array()
			for k in N + 1:
				var r := (a[k] as Vector3).distance_to(w)
				var t := r / maxf(length, 0.001)
				# (a long, gentle curve: out from the back in the middle, the tips drawn in again)
				b.append(w1 + d * r * float(f["reach"]) + lift * smoothstep(0.0, 0.25, t) - nn * 0.05 * length * sin(PI * minf(t, 1.0)))
			shut.append(b)
		arm_i = n
		open.append(_curve3(w, e, s))
		var arm := PackedVector3Array()
		for k in N + 1:
			var u := float(k) / N * 2.0
			arm.append(w1.lerp(e1, u) if u <= 1.0 else e1.lerp(s, u - 1.0))
		shut.append(arm)
		for i in n:
			var g := PackedFloat32Array()
			for k in N + 1:
				g.append((open[i][k] as Vector3).distance_to(open[i + 1][k]))
			gap.append(g)

	# demon_wings.gd's curve through three points (even steps along each half)
	static func _curve3(a: Vector3, b: Vector3, c: Vector3) -> PackedVector3Array:
		var out := PackedVector3Array()
		var h := N / 2
		for seg in 2:
			var p0 := a
			var p1 := a if seg == 0 else b
			var p2 := b if seg == 0 else c
			var p3 := c
			for k in h:
				var t := float(k) / h
				out.append(0.5 * (2.0 * p1 + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t
						+ (3.0 * p1 - p0 - 3.0 * p2 + p3) * t * t * t))
		out.append(c)
		return out

	static func at(pts: PackedVector3Array, u: float) -> Vector3:
		var f := clampf(u, 0.0, 1.0) * N
		var i := mini(int(f), N - 1)
		return pts[i].lerp(pts[i + 1], f - i)

	# The shut skin: panel i (between rib i and the next), u from the wrist to the edge, v across.
	func skin(i: int, u: float, v: float) -> Vector3:
		var bow := sin(PI * v)
		var inner := i == arm_i - 1
		var uu := u * (1.0 - (0.16 if not inner else -0.03) * bow * u * u)
		var p := at(shut[i], uu).lerp(at(shut[i + 1], uu), v)
		if uu > 1.0:
			p.y -= (uu - 1.0) * 0.6
		var g: PackedFloat32Array = gap[i]
		var deep := minf(g[mini(int(uu * N), N)] * 0.4, float(fit["pleat"]))
		if inner:
			# the wide skin by the body: two soft folds
			return p + nn * deep * 0.8 * sin(PI * v * 3.0) * smoothstep(0.0, 0.5, u) - nn * 0.012 * bow
		return p + nn * deep * bow

	# The open wing's rib nearest a point: [rib, u, distance squared] (the arm rib's u: wrist 0, elbow 0.5, shoulder 1).
	func nearest(p: Vector3) -> Array:
		var bd := INF
		var br := 0
		var bu := 0.0
		for r in open.size():
			var pts: PackedVector3Array = open[r]
			var kb := 0
			var kd := INF
			for k in range(0, N + 1, 2):
				var d := p.distance_squared_to(pts[k])
				if d < kd:
					kd = d
					kb = k
			for k in range(maxi(kb - 2, 0), mini(kb + 2, N)):
				var ab := pts[k + 1] - pts[k]
				var t := clampf((p - pts[k]).dot(ab) / ab.length_squared(), 0.0, 1.0)
				var d := p.distance_squared_to(pts[k] + ab * t)
				if d < bd:
					bd = d
					br = r
					bu = (k + t) / N
		return [br, bu, bd]

	# Where along one rib a point is.
	func along(r: int, p: Vector3) -> float:
		var pts: PackedVector3Array = open[r]
		var bd := INF
		var bu := 0.0
		for k in N:
			var ab := pts[k + 1] - pts[k]
			var t := clampf((p - pts[k]).dot(ab) / ab.length_squared(), 0.0, 1.0)
			var d := p.distance_squared_to(pts[k] + ab * t)
			if d < bd:
				bd = d
				bu = (k + t) / N
		return bu

	# The turn a rib makes from open to shut, at u.
	func turn(r: int, u: float) -> Basis:
		if r == arm_i:
			# (each bone as a whole; the shoulder's flesh stays in the back and bends into the arm)
			var fore := u < 0.5
			var q := (_frame(e1, w1) * _frame0(e, w).transposed()) if fore else (_frame(s, e1) * _frame0(s, e).transposed())
			if u > 0.8:
				return Basis(q.get_rotation_quaternion().slerp(Quaternion.IDENTITY, smoothstep(0.8, 0.98, u)))
			return q
		var a: PackedVector3Array = open[r]
		var b: PackedVector3Array = shut[r]
		var k := clampi(int(u * N), 0, N - 1)
		var k0 := maxi(k - 1, 0)
		var k1 := mini(k + 2, N)
		return _frame(b[k0], b[k1]) * _frame0(a[k0], a[k1]).transposed()

	func _frame(a: Vector3, b: Vector3) -> Basis:
		var t := (b - a).normalized()
		var z := (nn - t * nn.dot(t)).normalized()
		return Basis(t, z.cross(t), z)

	func _frame0(a: Vector3, b: Vector3) -> Basis:
		var t := (b - a).normalized()
		var z := (Vector3.BACK - t * t.z).normalized()
		return Basis(t, z.cross(t), z)

	# The wrist's claw: standing as it does open, turned with the wing.
	func thumb() -> Basis:
		return Basis(o, Vector3.UP, nn) * Basis(Vector3.BACK, -float(fit["thumb"]))


# This wing's fit: the ordinary one, with whatever the skin's "Wings" node says.
static func fit_of(wings: Node) -> Dictionary:
	var f := FIT.duplicate()
	if wings != null and wings.has_meta("fold"):
		f.merge(wings.get_meta("fold"), true)
	return f


static func bones_of(desc: Dictionary, sc: float, fit: Dictionary) -> Bones:
	return Bones.new(desc["joints"], desc["fingers"], sc, fit)


# A skinned wing mesh (wing_motion.gd `_skinned`: the transform it hung by is in it already) with the shut shape added.
#   desc    its joints (as tagged); sc: the scale it hung by; side: 1 right, -1 left
#   poses   per bone: where the fold's joint pose carries it from its rest (the pose the shape is raised in)
#   root    the shoulder's turn in that pose (the wing node's basis)
static func shaped(src: ArrayMesh, desc: Dictionary, sc: float, side: float, fit: Dictionary, poses: Array, root: Basis) -> ArrayMesh:
	var key := "%d|%d|%s|%s" % [src.get_instance_id(), int(side), sc, var_to_str(fit)]
	if _cache.has(key):
		return _cache[key]
	var bones := bones_of(desc, sc, fit)
	var back := root.inverse()
	var out := ArrayMesh.new()
	out.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	out.add_blend_shape(SHAPE)
	var skins := {}      # an open skin point -> [shut place, shut normal] (what hangs on the skin finds itself here)
	for s in src.get_surface_count():
		var arr := src.surface_get_arrays(s)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var bi: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var bw: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var n := v.size()
		var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		# each place once (a wing's triangles share few points)
		var id := PackedInt32Array()
		id.resize(n)
		var first := PackedInt32Array()
		var seen := {}
		for i in n:
			var q := Vector3i(v[i] * 20000.0)
			var k = seen.get(q)
			if k == null:
				k = first.size()
				seen[q] = k
				first.append(i)
			id[i] = k
		var to := PackedVector3Array()       # the shut place of each
		var rot: Array = []                  # ...and how its normal turns (Basis), or its new normal (Vector3)
		to.resize(first.size())
		rot.resize(first.size())
		if _is_skin(uv):
			for k in first.size():
				var i := first[k]
				var pi := mini(int(uv[i].y), bones.arm_i - 1)
				var u := uv[i].x
				var x := clampf((uv[i].y - pi) / 0.999, 0.0, 1.0)
				var p := bones.skin(pi, u, x)
				var u0 := maxf(u - 0.04, 0.02)
				var u1 := maxf(u, 0.06)
				var x0 := maxf(x - 0.07, 0.0)
				var x1 := minf(x + 0.07, 1.0)
				var c := (bones.skin(pi, u1, x) - bones.skin(pi, u0, x)).cross(bones.skin(pi, maxf(u, 0.05), x1) - bones.skin(pi, maxf(u, 0.05), x0))
				# (the same face of the skin as it had open)
				var a0 := Bones.at(bones.open[pi], u1)
				var a1 := Bones.at(bones.open[pi + 1], u1)
				var c0 := (Bones.at(bones.open[pi], u1).lerp(a1, x) - Bones.at(bones.open[pi], u0).lerp(Bones.at(bones.open[pi + 1], u0), x)).cross(a1 - a0)
				var on := Vector3(nr[i].x * side, nr[i].y, nr[i].z)
				if c0.dot(on) < 0.0:
					c = -c
				to[k] = p
				rot[k] = c.normalized() if c.length_squared() > 1e-14 else on
				skins[Vector3i(v[i] * 20000.0)] = [p, rot[k]]
		else:
			_islands(v, arr[Mesh.ARRAY_INDEX], id, first, side, bones, skins, to, rot)
		# back through the joints: where the point must start for the fold's pose to carry it there
		var sv := PackedVector3Array()
		var sn := PackedVector3Array()
		sv.resize(n)
		sn.resize(n)
		var nb := bi.size() / maxi(n, 1)
		var place := PackedVector3Array()
		var inv: Array = []
		place.resize(first.size())
		inv.resize(first.size())
		var m := Vector3(side, 1.0, 1.0)
		for k in first.size():
			var i := first[k]
			var bx := Vector3.ZERO
			var by := Vector3.ZERO
			var bz := Vector3.ZERO
			var o := Vector3.ZERO
			for j in nb:
				var wt := bw[i * nb + j]
				if wt > 0.0:
					var t: Transform3D = poses[bi[i * nb + j]]
					bx += t.basis.x * wt
					by += t.basis.y * wt
					bz += t.basis.z * wt
					o += t.origin * wt
			var ib := Basis(bx, by, bz).inverse()
			place[k] = ib * (back * (to[k] * m) - o)
			inv[k] = ib * back
		for i in n:
			var k := id[i]
			sv[i] = place[k]
			var r = rot[k]
			var t: Vector3 = r if r is Vector3 else (r as Basis) * Vector3(nr[i].x * side, nr[i].y, nr[i].z)
			sn[i] = ((inv[k] as Basis) * (t * m)).normalized()
		var shape := []
		shape.resize(Mesh.ARRAY_MAX)
		shape[Mesh.ARRAY_VERTEX] = sv
		shape[Mesh.ARRAY_NORMAL] = sn
		if arr[Mesh.ARRAY_TANGENT] != null:
			shape[Mesh.ARRAY_TANGENT] = arr[Mesh.ARRAY_TANGENT]
		out.add_surface_from_arrays(src.surface_get_primitive_type(s), arr, [shape], {}, custom_flags(src, s, arr))
		out.surface_set_material(s, src.surface_get_material(s))
	_cache[key] = out
	return out


# Where the shut shape puts something hanging off a bone of the open wing (the Mummy's loose strips): `p` in the wing
# node's space, the answer too, in the SHUT pose (sk: the wing's joints, once the shape is on them).
static func carried(sk: Skeleton3D, side: float, p: Vector3) -> Vector3:
	if not sk.has_meta("fold_bones"):
		return p
	var f: Array = sk.get_meta("fold_bones")
	var bones: Bones = f[0]
	var q := Vector3(p.x * side, p.y, p.z)
	var near: Array = bones.nearest(q)
	var to := Bones.at(bones.shut[near[0]], near[1]) + bones.turn(near[0], near[1]) * (q - Bones.at(bones.open[near[0]], near[1]))
	return (f[1] as Basis).inverse() * Vector3(to.x * side, to.y, to.z)


# A surface's flags for its custom channels (add_surface_from_arrays has to be told their formats).
static func custom_flags(src: ArrayMesh, s: int, arr: Array) -> int:
	var fmt := src.surface_get_format(s)
	var flags := 0
	for c in 4:
		if arr[Mesh.ARRAY_CUSTOM0 + c] != null:
			var shift: int = Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + c * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> shift) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << shift
	return flags


# Is this surface the wing's skin (UV x 0..1 along the fingers, y panel + across, four panels)?
static func _is_skin(uv: PackedVector2Array) -> bool:
	var top := 0.0
	var wide := 0.0
	var low := 0.0
	for q in uv:
		top = maxf(top, q.y)
		wide = maxf(wide, q.x)
		low = minf(low, q.x)
	return top > 3.5 and top < 4.0 and wide < 1.01 and wide > 0.9 and low > -0.01


# Which separate piece of the mesh each place belongs to. (`joints`: places that join nothing: every finger's tube is
# capped at the wrist's very middle, which would make one piece of them all.)
static func _pieces(n: int, idx, id: PackedInt32Array, joints := {}) -> PackedInt32Array:
	var up := PackedInt32Array()
	up.resize(n)
	for i in n:
		up[i] = i
	var tri: int = (idx as PackedInt32Array).size() if idx != null else id.size()
	for t in range(0, tri, 3):
		var a := id[idx[t]] if idx != null else id[t]
		if joints.has(a):
			continue
		while up[a] != a:
			up[a] = up[up[a]]
			a = up[a]
		for d in [1, 2]:
			var b := id[idx[t + d]] if idx != null else id[t + d]
			if joints.has(b):
				continue
			while up[b] != b:
				up[b] = up[up[b]]
				b = up[b]
			if a != b:
				up[b] = a
	for i in n:
		var a := i
		while up[a] != a:
			a = up[a]
		up[i] = a
	return up


# The bones and what grows on them: each separate piece goes with one rib.
static func _islands(v: PackedVector3Array, idx, id: PackedInt32Array, first: PackedInt32Array, side: float, bones: Bones,
		skins: Dictionary, to: PackedVector3Array, rot: Array) -> void:
	var n := first.size()
	var joints := {}
	var tiny := bones.s.distance_to(bones.e) * 0.012
	for k in n:
		var p := v[first[k]]
		var q := Vector3(p.x * side, p.y, p.z)
		if q.distance_to(bones.w) < tiny or q.distance_to(bones.e) < tiny:
			joints[k] = true
	var up := _pieces(n, idx, id, joints)
	var votes := {}      # piece -> [votes per rib, nearest distance, its rib, its u, the middle of it, how many]
	var pr := PackedVector3Array()
	pr.resize(n)
	for k in n:
		var p := v[first[k]]
		pr[k] = Vector3(p.x * side, p.y, p.z)
		var near: Array = bones.nearest(pr[k])
		var e = votes.get(up[k])
		if e == null:
			e = [{}, INF, 0, 0.0, Vector3.ZERO, 0, 0.0]
			votes[up[k]] = e
		e[0][near[0]] = e[0].get(near[0], 0) + 1
		if near[2] < e[1]:
			e[1] = near[2]
			e[2] = near[0]
			e[3] = near[1]
		e[4] += pr[k]
		e[5] += 1
		e[6] += sqrt(near[2])
	var plan := {}
	var size := bones.s.distance_to(bones.e)
	for r in votes:
		var e: Array = votes[r]
		var rib := 0
		var most := -1
		for q in e[0]:
			if e[0][q] > most:
				most = e[0][q]
				rib = q
		var mid: Vector3 = e[4] / float(e[5])
		var off: float = e[6] / float(e[5])
		var kind := "along"
		if mid.distance_to(bones.w) < size * 0.15 or mid.distance_to(bones.e) < size * 0.15:
			# (a knuckle over the joint: its closed end up at the wrist, down at the elbow)
			kind = "rigid"
			var wrist := mid.distance_to(bones.w) < mid.distance_to(bones.e)
			plan[r] = [kind, 1 if wrist else bones.arm_i, 0.0 if wrist else 0.499]
			continue
		elif mid.distance_to(bones.w) < size * 0.42 and mid.y > bones.w.y + size * 0.04 and off > size * 0.06:
			kind = "thumb"       # (the wrist's claw, and whatever else stands on the wrist)
		elif off > size * 0.12 or int(e[5]) < 40:
			kind = "rigid"       # (a claw, a spur, a crystal: as one piece on the bone's nearest point)
			rib = e[2]
		plan[r] = [kind, rib, e[3]]
	for k in n:
		var hung = skins.get(Vector3i(v[first[k]] * 20000.0)) if not skins.is_empty() else null
		if hung != null and int(votes[up[k]][5]) <= 16:
			to[k] = hung[0]      # (something hanging on the skin itself: Jess's smoke)
			rot[k] = hung[1]
			continue
		var how: Array = plan[up[k]]
		var rib: int = how[1]
		var u: float = how[2] if how[0] != "along" else bones.along(rib, pr[k])
		if how[0] == "thumb":
			var b := bones.thumb()
			to[k] = bones.w1 + b * (pr[k] - bones.w - Vector3(0, size * 0.035, 0))
			rot[k] = b
			continue
		var b := bones.turn(rib, u)
		to[k] = Bones.at(bones.shut[rib], u) + b * (pr[k] - Bones.at(bones.open[rib], u))
		rot[k] = b


# ================================================================ a wing of feathers

# A crow's wing (the Plague Doctor's, built in sections "Arm" > "Forearm" > "Hand", each a "Feathers" mesh): folded, its
# arm bends the same way and every feather lies down along it, the secondaries over the primaries, all pointing at the
# ground. Each feather is an island of its section's mesh: its quill goes to the same place along the folded arm.
#   section: which (0 the arm, 1 the forearm, 2 the hand); place: where the SHUT pose has put its mesh (wing root space)
static func feathers(mesh: ArrayMesh, section: int, joints: Array, tip: Vector3, side: float, fit: Dictionary, place: Transform3D) -> ArrayMesh:
	var key := "feathers|%d|%s" % [mesh.get_instance_id(), var_to_str(fit)]
	if _cache.has(key):
		return _cache[key]
	var yaw: float = fit["yaw"]
	var o := Vector3(cos(yaw), 0.0, -sin(yaw))
	var nn := o.cross(Vector3.UP)
	var s: Vector3 = joints[0]
	var e: Vector3 = joints[1]
	var w: Vector3 = joints[2]
	var open := [s, e, w, tip]
	var hd := (fit["hand"] as Vector3).normalized()
	var e1 := s + (fit["arm"] as Vector3).normalized() * s.distance_to(e) + Vector3(0, 0, -float(fit["back"]))
	var w1 := e1 + (fit["fore"] as Vector3).normalized() * e.distance_to(w)
	var shut := [s, e1, w1, w1 + (hd + o * 0.12).normalized() * w.distance_to(tip) * 0.8]
	var out := ArrayMesh.new()
	out.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	out.add_blend_shape(SHAPE)
	var m := Vector3(side, 1.0, 1.0)
	var inv := place.affine_inverse()
	for sf in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(sf)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
		var id := PackedInt32Array()
		id.resize(v.size())
		for i in v.size():
			id[i] = i
		var up := _pieces(v.size(), arr[Mesh.ARRAY_INDEX], id)
		var ends := {}      # feather -> [quill sum, count, tip sum, count]
		for i in v.size():
			var q = ends.get(up[i])
			if q == null:
				q = [Vector3.ZERO, 0, Vector3.ZERO, 0]
				ends[up[i]] = q
			if uv[i].y < 0.01:
				q[0] += v[i] * m
				q[1] += 1
			elif uv[i].y > 0.99:
				q[2] += v[i] * m
				q[3] += 1
		var how := {}
		for r in ends:
			var q: Array = ends[r]
			var a: Vector3 = q[0] / maxf(q[1], 1)
			var b: Vector3 = q[2] / maxf(q[3], 1)
			if q[1] == 0 or q[3] == 0:
				how[r] = []      # (no quill and tip: the arm's own flesh)
				continue
			var bd := INF
			var bt := 0.0
			for k in 3:
				var ab: Vector3 = open[k + 1] - open[k]
				var t := clampf((a - open[k]).dot(ab) / ab.length_squared(), 0.0, 1.0)
				var d := a.distance_to(open[k] + ab * t)
				if d < bd:
					bd = d
					bt = k + t
			var k := mini(int(bt), 2)
			var on: Vector3 = (open[k] as Vector3).lerp(open[k + 1], bt - k)
			var to: Vector3 = (shut[k] as Vector3).lerp(shut[k + 1], bt - k)
			var turn := lerpf(-0.13, 0.12, bt / 3.0)
			var d1 := (hd * cos(turn) + o * sin(turn)).normalized()
			var z1 := (nn - d1 * nn.dot(d1)).normalized()
			var d0 := (b - a).normalized()
			var z0 := (Vector3.BACK - d0 * d0.z).normalized()
			var turned := Basis(d1, z1.cross(d1), z1) * Basis(d0, z0.cross(d0), z0).transposed()
			# (the quill a little below the folded arm's line, as it hung below the open one; the primaries underneath)
			var off := a - on
			to += d1 * absf(off.y) * 0.6 + nn * off.z - nn * 0.012 * (3.0 - bt)
			if (b - a).length() > 0.3:
				# (the long feathers: their quills drawn up toward the wrist, so their tips end about together)
				to += hd * (w1.y - to.y) / hd.y * 0.62
			how[r] = [a, to, turned]
		# the arm's flesh goes with this section's own bone, drawn in under the feathers
		var sec_i := int(section)
		var t0: Vector3 = ((open[sec_i + 1] as Vector3) - open[sec_i]).normalized()
		var t1: Vector3 = ((shut[sec_i + 1] as Vector3) - shut[sec_i]).normalized()
		var y0: Vector3 = (Vector3.BACK - t0 * t0.z).normalized()
		var y1: Vector3 = (nn - t1 * nn.dot(t1)).normalized()
		var bone := [open[sec_i], shut[sec_i], Basis(t1, y1.cross(t1) * 0.5, y1 * 0.5) * Basis(t0, y0.cross(t0), y0).transposed()]
		for r in how:
			if (how[r] as Array).is_empty():
				how[r] = bone
		var sv := PackedVector3Array()
		var sn := PackedVector3Array()
		sv.resize(v.size())
		sn.resize(v.size())
		for i in v.size():
			var h: Array = how[up[i]]
			var p: Vector3 = (h[1] as Vector3) + (h[2] as Basis) * (v[i] * m - (h[0] as Vector3))
			sv[i] = inv * (p * m)
			sn[i] = (inv.basis * (((h[2] as Basis) * (nr[i] * m)) * m)).normalized()
		var shape := []
		shape.resize(Mesh.ARRAY_MAX)
		shape[Mesh.ARRAY_VERTEX] = sv
		shape[Mesh.ARRAY_NORMAL] = sn
		if arr[Mesh.ARRAY_TANGENT] != null:
			shape[Mesh.ARRAY_TANGENT] = arr[Mesh.ARRAY_TANGENT]
		out.add_surface_from_arrays(mesh.surface_get_primitive_type(sf), arr, [shape], {}, custom_flags(mesh, sf, arr))
		out.surface_set_material(sf, mesh.surface_get_material(sf))
	_cache[key] = out
	return out


# ================================================================ fingers that close on the run
# Big wings (the Prismatic Fiend's, the Zombie Demon's: their wing nodes say so, meta "close_fingers") also close their
# fingers as they run and sprint: wing_motion folds a membrane only at the elbow and wrist, so there the tucked wing
# stayed a broad fan with its inner panel dragged over the forearm in a flat slab. Each finger gets a bone of its own
# (and a twin for the hand's far half) and the inner panel a "wing_sag" bone; Close turns the fingers back along the
# forearm, one beside the next, as the wing tucks. Standing, gliding and flying it does nothing.

static func close_fingers(sk: Skeleton3D, side: float, desc: Dictionary, sc: float) -> void:
	if sk.find_bone("finger0") >= 0:
		return
	var mi: MeshInstance3D = null
	for c in sk.get_children():
		if c is MeshInstance3D:
			mi = c
	var hand := sk.find_bone("hand")
	var hand_t := sk.find_bone("hand_t")
	if mi == null or hand < 0 or hand_t < 0 or not (mi.mesh is ArrayMesh):
		return
	var w: Vector3 = (desc["joints"][2] as Vector3)
	var e: Vector3 = (desc["joints"][1] as Vector3)
	var rel := []        # each finger's [middle, tip] from the wrist
	for f in desc["fingers"]:
		rel.append([(f[0] as Vector3) - w, (f[1] as Vector3) - w])
	var ht := sk.get_bone_rest(hand_t).origin
	var f0 := sk.get_bone_count()
	for i in 4:
		var b := sk.add_bone("finger%d" % i)
		sk.set_bone_parent(b, hand)
		sk.set_bone_rest(b, Transform3D.IDENTITY)
	for i in 4:
		var b := sk.add_bone("finger%d_t" % i)
		sk.set_bone_parent(b, f0 + i)
		sk.set_bone_rest(b, Transform3D(Basis(), ht))
	var sag := sk.add_bone("wing_sag")
	sk.set_bone_parent(sag, 0)
	sk.set_bone_rest(sag, Transform3D(Basis(), sk.get_bone_rest(sk.find_bone("fore")).origin))
	for i in 9:
		sk.reset_bone_pose(f0 + i)
	var skin := Skin.new()
	for b in sk.get_bone_count():
		skin.add_bind(b, Transform3D(Basis(), -sk.get_bone_global_rest(b).origin))
	var overrides := []
	for s in mi.get_surface_override_material_count():
		overrides.append(mi.get_surface_override_material(s))
	mi.mesh = _finger_mesh(mi.mesh as ArrayMesh, side, hand, hand_t, f0, w, e, rel)
	for s in mini(overrides.size(), mi.get_surface_override_material_count()):
		mi.set_surface_override_material(s, overrides[s])
	mi.skin = skin
	var mod := Close.new()
	mod.name = "Fold"
	mod.side = side
	mod.f0 = f0
	for fg in rel:
		mod.tip_ang.append(atan2((fg[1] as Vector3).y, (fg[1] as Vector3).x))
	sk.add_child(mod)


# The finger a point (right wing, from the wrist) lies on: {finger index: share}, and how much of the hand's hold goes
# to the fingers at all (none on the forearm side and over the thumb, none right at the wrist).
static func _fan(p: Vector3, rel: Array, fa: float) -> Array:
	var r := Vector2(p.x, p.y).length()
	var a := atan2(p.y, p.x)
	var ang := []
	for fg in rel:
		var m: Vector3 = fg[0]
		var t: Vector3 = fg[1]
		var k := clampf((r - Vector2(m.x, m.y).length()) / maxf(Vector2(t.x, t.y).length() - Vector2(m.x, m.y).length(), 0.01), 0.0, 1.0)
		ang.append(lerpf(atan2(m.y, m.x), atan2(t.y, t.x), k))
	var take := smoothstep(0.03, 0.14, r) * smoothstep(float(ang[0]) + 0.3, float(ang[0]) + 0.08, a)
	# (over the forearm's line, toward the elbow spur and the leading edge: the hand keeps it)
	take *= smoothstep(fa - 0.12, fa + 0.04, a)
	var w := {}
	if a >= float(ang[0]):
		w[0] = 1.0
	elif a <= float(ang[3]):
		# the inner panel goes with the last finger all the way to the forearm (on the hand it was swung out from
		# under the forearm by the wrist's turn: the slab)
		w[3] = 1.0
	else:
		for i in 3:
			if a >= float(ang[i + 1]):
				var s := (float(ang[i]) - a) / maxf(float(ang[i]) - float(ang[i + 1]), 1e-4)
				w[i] = 1.0 - s
				w[i + 1] = s
				break
	return [w, take]


static func _finger_mesh(src: ArrayMesh, side: float, hand: int, hand_t: int, f0: int, wrist: Vector3, elbow: Vector3, rel: Array) -> ArrayMesh:
	var key := "fingers|%d|%d" % [src.get_instance_id(), int(side)]
	if _cache.has(key):
		return _cache[key]
	var fa := atan2(elbow.y - wrist.y, elbow.x - wrist.x)      # the forearm's line, back from the wrist
	var out := ArrayMesh.new()
	for s in src.get_surface_count():
		var arr := src.surface_get_arrays(s)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var wts: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var nb := bones.size() / maxi(verts.size(), 1)
		var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		for i in verts.size():
			var fan := _fan(Vector3(verts[i].x * side, verts[i].y, verts[i].z) - wrist, rel, fa)
			var on: Dictionary = fan[0]
			var take: float = fan[1]
			var w := {}
			for k in nb:
				var b := bones[i * nb + k]
				var x := wts[i * nb + k]
				if x <= 0.0:
					continue
				if (b == hand or b == hand_t) and take > 0.0:
					var base := f0 if b == hand else f0 + 4
					w[b] = w.get(b, 0.0) + x * (1.0 - take)
					for fi in on:
						w[base + int(fi)] = w.get(base + int(fi), 0.0) + x * take * float(on[fi])
				else:
					w[b] = w.get(b, 0.0) + x
			# the inner panel's sag (the skin billowing down toward his hip) goes partly onto its own bone at the
			# elbow, which draws it in as he tucks
			if s == 0 and uvs.size() == verts.size() and uvs[i].y >= 3.0:
				var sg := clampf(sin(PI * (uvs[i].y - 3.0)) * pow(uvs[i].x, 1.2) * 1.4, 0.0, 1.0)
				if sg > 0.0:
					for kk in w.keys():
						w[kk] = float(w[kk]) * (1.0 - sg)
					w[f0 + 8] = w.get(f0 + 8, 0.0) + sg
			var ks := w.keys()
			ks.sort_custom(func(a, c): return w[a] > w[c])
			var tot := 0.0
			for k in mini(nb, ks.size()):
				tot += float(w[ks[k]])
			for k in nb:
				if k < ks.size() and tot > 0.0:
					bones[i * nb + k] = int(ks[k])
					wts[i * nb + k] = float(w[ks[k]]) / tot
				else:
					bones[i * nb + k] = 0
					wts[i * nb + k] = 0.0
		arr[Mesh.ARRAY_BONES] = bones
		arr[Mesh.ARRAY_WEIGHTS] = wts
		out.add_surface_from_arrays(src.surface_get_primitive_type(s), arr, [], {}, custom_flags(src, s, arr))
		out.surface_set_material(s, src.surface_get_material(s))
	_cache[key] = out
	return out


class Close extends SkeletonModifier3D:
	var side := 1.0
	var f0 := 6
	var tip_ang := []        # each finger's direction from the wrist (rest, right wing), radians

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null or sk.get_bone_count() < f0 + 9:
			return
		var wing := sk.get_parent() as Node3D
		if wing == null:
			return
		# how far tucked: the elbow folded and the wing swept back (the run and sprint; never in flight), and not by as
		# much as the wing is shut (standing, crouched: that is the shape's)
		var qf := sk.get_bone_pose_rotation(2)
		var elbow := 2.0 * atan2(qf.z * side, qf.w)
		var v := wing.basis * Vector3(side, 0.0, 0.0)
		var sweep := atan2(-v.z, absf(v.x))
		var k := smoothstep(0.2, 0.46, elbow) * smoothstep(0.5, 0.7, sweep) * (1.0 - float(sk.get_meta("shut", 0.0)))
		var qh := sk.get_bone_pose_rotation(4)
		var hw := 2.0 * atan2(qh.z * side, qh.w)
		var qt := sk.get_bone_pose_rotation(5)
		for i in 4:
			# each finger to just under the forearm's line (fore frame), the first nearest, the fan's order kept
			var want := deg_to_rad(-131.0 - 5.0 * i)
			var turn := k * (want - (float(tip_ang[i]) + hw))
			sk.set_bone_pose_rotation(f0 + i, Quaternion(Vector3.BACK, turn * side))
			sk.set_bone_pose_rotation(f0 + 4 + i, Quaternion.IDENTITY.slerp(qt, 1.0 - 0.8 * k))
			# (the fingers drawn in to about the forearm's length, so the folded hand lies along it)
			sk.set_bone_pose_scale(f0 + i, Vector3.ONE * (1.0 - 0.45 * k))
		sk.set_bone_pose_scale(0, Vector3.ONE * (1.0 - 0.18 * k))
		sk.set_bone_pose_scale(f0 + 8, Vector3.ONE * (1.0 - 0.8 * k))
