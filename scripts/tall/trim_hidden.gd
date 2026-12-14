# Dropping triangles nobody can see from a skin's finished mesh (Dec 14, the triangle trim: five skins were over the
# ~60k a character). What is dropped was measured first: every triangle drawn in its own ID colour, from all round and
# from above down to 35 degrees below level, in every pose the game plays (idle, walk, run, sprint, sneak, crouch, jump,
# throw, cast, hit, the dash punch, cheer, the title's fall and sit; see-through materials drawn as they cut), and only
# what was never seen in any of them goes: stocking tops inside a gown or skirt, shins inside closed greaves, the skull
# well under a hair cap, a head's neck foot under the body's skin, mail under a cuirass. Not what lies at another
# surface's own depth: the ID render z-fights there (the Frost Demon's eyes looked covered to it and are not). Each skin
# gives its own rule (a region in rest space, by part id), and every triangle a rule drops was checked against that
# measurement, so a mesh built again the same way loses the same faces. Moving a piece over or off what hides it means
# checking its rule again. Never used on mouths: demons' jaws open at rest (mouth_rig.gd) and show what is inside.
#   tools/_tt/vis.gd (scratch, untracked) is the measuring tool.
extends RefCounted


# `m` (surface 0, a tall_kit Bag mesh: CUSTOM0 = rest position + part id) without the triangles for which
# drop.call(centre, part, corners) is true (centre and corners in rest space); unused vertices removed.
static func cull(m: ArrayMesh, drop: Callable) -> ArrayMesh:
	var arr := m.surface_get_arrays(0)
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var cu = arr[Mesh.ARRAY_CUSTOM0]
	var keep := PackedInt32Array()
	for t in idx.size() / 3:
		var cs := []
		var c := Vector3.ZERO
		var part := -1.0
		for k in 3:
			var i := idx[t * 3 + k]
			var p := Vector3(cu[i * 4], cu[i * 4 + 1], cu[i * 4 + 2]) if cu else v[i]
			cs.append(p)
			c += p / 3.0
			if cu:
				part = cu[i * 4 + 3]
		if not bool(drop.call(c, part, cs)):
			keep.append_array([idx[t * 3], idx[t * 3 + 1], idx[t * 3 + 2]])
	if keep.size() == idx.size():
		return m
	# (compact: only the vertices still used, every per-vertex array remapped)
	var nv := v.size()
	var remap := PackedInt32Array()
	remap.resize(nv)
	remap.fill(-1)
	var order := PackedInt32Array()
	for i in keep:
		if remap[i] < 0:
			remap[i] = order.size()
			order.append(i)
	for k in keep.size():
		keep[k] = remap[keep[k]]
	for a in Mesh.ARRAY_MAX:
		if a == Mesh.ARRAY_INDEX or arr[a] == null:
			continue
		arr[a] = _pick(arr[a], order, nv)
	arr[Mesh.ARRAY_INDEX] = keep
	var out := ArrayMesh.new()
	# (the custom channels' formats and the bone count as the mesh had them)
	var fmt := m.surface_get_format(0)
	var flags := fmt & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
	for sh in [Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT]:
		flags |= fmt & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << sh)
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, flags)
	return out


static func _pick(src, order: PackedInt32Array, nv: int):
	var n: int = src.size()
	var stride: int = n / nv
	var out = src.duplicate()
	out.resize(order.size() * stride)
	for i in order.size():
		for s in stride:
			out[i * stride + s] = src[order[i] * stride + s]
	return out


# `m` without its flat triangles: two corners at the same point (a blob's or lathe's pole, a ring's closing seam drawn
# twice) that also share their skin weights, colour and CUSTOM0 (rest position, part), so neither a pose nor a shader
# that moves vertices by those ever pulls them apart. They cover no pixel, ever: dropping them changes nothing drawn.
# (Not for a mesh whose shader pushes vertices along their normals, as the Pegasus Knight's skirt sways: such corners
# can differ in normal.)
static func drop_flat(m: ArrayMesh) -> ArrayMesh:
	var arr := m.surface_get_arrays(0)
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var bones = arr[Mesh.ARRAY_BONES]
	var wts = arr[Mesh.ARRAY_WEIGHTS]
	var col = arr[Mesh.ARRAY_COLOR]
	var cu = arr[Mesh.ARRAY_CUSTOM0]
	var bw: int = (bones.size() / v.size()) if bones else 0
	var flat := {}
	for t in idx.size() / 3:
		for k in 3:
			var a := idx[t * 3 + k]
			var b := idx[t * 3 + (k + 1) % 3]
			if a != b and v[a].distance_squared_to(v[b]) > 1e-14:
				continue
			var same := true
			if col and col[a] != col[b]:
				same = false
			if cu:
				for s in 4:
					if absf(cu[a * 4 + s] - cu[b * 4 + s]) > 1e-6:
						same = false
			for s in bw:
				if bones[a * bw + s] != bones[b * bw + s] or absf(wts[a * bw + s] - wts[b * bw + s]) > 1e-6:
					same = false
					break
			if same:
				flat[t] = true
				break
	if flat.is_empty():
		return m
	var tri := [-1]
	return cull(m, func(_c: Vector3, _part: float, _cs: Array) -> bool:
		tri[0] += 1
		return flat.has(tri[0]))
