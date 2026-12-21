# Writes assets/prop_solids.res: the true solid shape of every prop, which prop_settle.gd (Creative's Drop, and the props
# settling as a round starts) lets fall, tip, lean and rest, and knock.gd rests things on. In play a prop is still the plain
# box or cylinder it always was (PropLib.make_shape: what you bump into and shoot at); that box is far too rough for a cheese
# to lie in the hollow of a plate, or a paintbrush to tip onto its handle (Ted, Dec 21). Baked, so it costs nothing in play
# and is the same on every computer and every graphics setting. Run it again after adding or reshaping a prop, and commit it:
#   godot --headless -s res://tools/bake_prop_solids.gd              (all: a few minutes)
#   ... -- --only=dungeon/plate,tool_pickaxe    (those again, the rest kept)      -- --missing    (only what isn't in it)
# Needs the editor build of Godot (the console .exe), whose convex decomposition isn't in an exported game.
# Each: "size" the prop's box it was baked for (tests/test_drop.gd says when that is out of date); "com" its middle of mass;
# "parts" one to six convex hulls, for the prop that moves ([]: a plain box); "v" + "i" a coarse skin with its hollows
# ([]: its one hull, or a plain box, is all there is to it), for what others come to rest on.
extends SceneTree

const PropLib = preload("res://scripts/prop_library.gd")
const Faces = preload("res://tools/make_roof_solids.gd")
const OUT := "res://assets/prop_solids.res"
const PARTS := 6           # (and one more under its feet)
const BOXY := 0.95        # this much of its box filled: a box will do
const SINK := 0.006    # m: a thinned skin may lie this far below the real one, seen from above, and no further
const HOLLOW := 0.012     # m: a hollow this deep and 5 cm across, seen from any side, needs its skin (and its parts)
const MOST := 140         # triangles in a skin
const LARGEST := 300      # triangles at the most, for a skin that must be right: a dish's (other skins this big aren't kept)


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var only: PackedStringArray = []
	var missing := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
		missing = missing or a == "--missing"
	var kinds := {}
	if (missing or not only.is_empty()) and ResourceLoader.exists(OUT):
		kinds = (load(OUT) as Resource).get_meta("kinds")
	var n := 0
	for t: String in PropLib.type_names():
		if "#" in t or (not only.is_empty() and not t in only) or (missing and kinds.has(t)):
			continue
		kinds[t] = bake(t)
		n += 1
		var k: Dictionary = kinds[t]
		print("%s: %s, %d triangles, short %s" % [t, "box" if k["parts"].is_empty() else str((k["parts"] as Array).map(func(p): return p.size())), k["i"].size() / 3, str(Array(k.get("short", [])).map(func(f): return snappedf(f, 0.001)))])
	for t: String in kinds.keys():
		if not PropLib.TYPES.has(t):
			kinds.erase(t)
	var res := Resource.new()
	res.set_meta("kinds", kinds)
	var err := ResourceSaver.save(res, OUT, ResourceSaver.FLAG_COMPRESS)
	print("%d baked, %d in all, %d KB (%s)" % [n, kinds.size(), FileAccess.get_file_as_bytes(OUT).size() / 1024, error_string(err)])
	quit()


static func bake(t: String) -> Dictionary:
	var size: Vector3 = PropLib.dims(t)
	var out := {"size": size, "com": Vector3(0, size.y * 0.5, 0), "parts": [], "v": PackedVector3Array(), "i": PackedInt32Array()}
	var vis := PropLib.make_visual(t)
	var raw := PackedVector3Array()
	Faces.faces(vis, Transform3D(), raw)
	vis.free()
	if raw.is_empty():
		return out
	# (what sticks out of its box is flattened onto it: builders set props flush by their boxes, and flush they stay)
	var half := Vector3(size.x * 0.5, 0.0, size.z * 0.5)
	var lo := Vector3(-half.x, 0.0, -half.z)
	var hi := Vector3(half.x, size.y, half.z)
	var tris := PackedVector3Array()
	for i in range(0, raw.size() - 2, 3):
		var a := raw[i].clamp(lo, hi)
		var b := raw[i + 1].clamp(lo, hi)
		var c := raw[i + 2].clamp(lo, hi)
		if (b - a).cross(c - a).length() > 1e-8:
			tris.append_array([a, b, c])
	if tris.is_empty():
		return out
	var seen := {}
	for v in tris:
		seen[v.snapped(Vector3.ONE * 0.0005)] = v
	var pts := PackedVector3Array(seen.values())
	var box := AABB(pts[0], Vector3.ZERO)
	for v in pts:
		box = box.expand(v)
	var hull := grow(outline(pts, 20, 0.002), pts, box, 24)
	var whole := measure([hull], box)
	# how far short of its hull it falls, seen from above, below and the four sides (a plate's hollow, a table's legroom)
	var tm := TriangleMesh.new()
	tm.create_from_faces(tris)
	var short := shortfall(tm, planes_of(hull), box)
	var sides := Array(short)
	sides.remove_at(1)   # (what is under it, it lands on: a crate with no bottom is still a box)
	var skin: bool = sides.max() > HOLLOW
	var boxy: bool = not skin and whole[0] > BOXY * size.x * size.y * size.z
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in tris:
		st.add_vertex(v)
	st.index()
	var am := st.commit()
	var parts := []
	if sides.slice(1).max() > HOLLOW:   # (from above doesn't matter to how it falls itself)
		var mi := MeshInstance3D.new()
		mi.mesh = am
		var set := MeshConvexDecompositionSettings.new()
		set.max_convex_hulls = PARTS
		set.max_num_vertices_per_convex_hull = 24
		set.max_concavity = 0.002
		set.resolution = 60000
		mi.create_multiple_convex_collisions(set)
		if mi.get_child_count() > 0:
			for c in mi.get_child(0).get_children():
				var pp: PackedVector3Array = ((c as CollisionShape3D).shape as ConvexPolygonShape3D).points
				if pp.size() >= 4:
					for j in pp.size():
						pp[j] = pp[j].clamp(box.position, box.end)
					parts.append(grow(outline(pp, 12, 0.004), pp, box, 14))
		mi.free()
	var one := parts.size() < 2
	if not one:   # (what it stands on, as one: its parts reach the floor unevenly, a cabinet's by one foot of four)
		var feet := PackedVector3Array()
		var spread := Rect2()
		for v in pts:
			if v.y < box.position.y + 0.01:
				spread = Rect2(v.x, v.z, 0, 0) if feet.is_empty() else spread.expand(Vector2(v.x, v.z))
				feet.append(Vector3(v.x, box.position.y, v.z))
		if spread.size.x > box.size.x * 0.3 and spread.size.y > box.size.z * 0.3:
			var slab := feet.duplicate()
			for v in feet:
				slab.append(v + Vector3.UP * 0.02)
			parts.append(outline(slab, 12, 0.002))
	out["parts"] = [] if boxy else ([hull] if one else parts)
	out["short"] = short
	# the middle of its mass: of what it fills, a little lower (feet are heavier than tops), over what it stands on
	# (half way to the middle of its box: a sledgehammer's head is heavy, but it should still go over when stood leaning)
	var com: Vector3 = ((whole[1] if one else measure(parts, box)[1]) + box.get_center()) * 0.5
	var foot := Rect2()
	var first := true
	for v in pts:
		if v.y < box.position.y + 0.02:
			foot = Rect2(v.x, v.z, 0, 0) if first else foot.expand(Vector2(v.x, v.z))
			first = false
	var fm := foot.get_center()
	if foot.size.x > box.size.x * 0.3 and foot.size.y > box.size.z * 0.3:   # (a foot it was made to stand on: it stands on it)
		com.x = clampf(com.x, fm.x - foot.size.x * 0.3, fm.x + foot.size.x * 0.3)
		com.z = clampf(com.z, fm.y - foot.size.y * 0.3, fm.y + foot.size.y * 0.3)
	com.y = box.position.y + (com.y - box.position.y) * 0.9
	out["com"] = com
	if not skin:
		return out   # (no hollows to speak of: its hull will do)
	# (thinned to within 3 mm, or as near that as 400 triangles get)
	var arr := am.surface_get_arrays(0)
	var full: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var idx := full
	var rough := full   # (the thinnest within LARGEST triangles, right or not)
	for err: float in [0.002, 0.003, 0.005, 0.008, 0.013, 0.02, 0.04, 0.08]:
		if idx.size() <= 3 * MOST:
			break
		var st2 := SurfaceTool.new()
		st2.create_from_arrays(arr)
		var less := st2.generate_lod(err / maxf(box.size.x, maxf(box.size.y, box.size.z)), 3 * MOST)
		if less.size() >= 3 and less.size() < rough.size() and rough.size() > 3 * LARGEST:
			rough = less
		if less.size() >= 3 and less.size() < idx.size() and agrees(tm, arr[Mesh.ARRAY_VERTEX], less, box):
			idx = less
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var v_was := v
	var v_rough := v
	var cells := 24.0
	while idx.size() > 3 * MOST * 1.5 and cells >= 4.0:   # (many small loose bits, which the thinning won't join: gathered onto a grid)
		var lump := (box.size / cells).max(Vector3.ONE * 0.012)
		var all: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var sum := {}
		for p in all:
			var key := ((p - box.position) / lump).floor()
			var e: Array = sum.get(key, [Vector3.ZERO, 0, p, p])
			sum[key] = [e[0] + p, e[1] + 1, (e[2] as Vector3).min(p), (e[3] as Vector3).max(p)]
		var slot := {}
		v = PackedVector3Array()
		for key in sum:
			slot[key] = v.size()
			var m: Vector3 = sum[key][0] / sum[key][1]
			for j in 3:   # (a lump on the box's face stays on it: a table top isn't lowered by its edges)
				if sum[key][2][j] < box.position[j] + 0.001:
					m[j] = box.position[j]
				elif sum[key][3][j] > box.end[j] - 0.001:
					m[j] = box.end[j]
			v.append(m)
		var had := {}
		var grid := PackedInt32Array()
		for i in range(0, full.size(), 3):
			var tri := [0, 1, 2].map(func(j): return slot[((all[full[i + j]] - box.position) / lump).floor()])
			var same := tri.duplicate()
			same.sort()
			if tri[0] == tri[1] or tri[1] == tri[2] or tri[0] == tri[2] or had.has(same):
				continue
			had[same] = true
			grid.append_array(PackedInt32Array(tri))
		cells -= 4.0
		if not agrees(tm, v, grid, box):   # (thinned too far somewhere: as far as it went)
			if grid.size() < rough.size() and grid.size() >= 3:
				rough = grid
				v_rough = v
			v = v_was
			if rough.size() <= 3 * LARGEST:
				break
			continue
		idx = grid
		v_was = v
	if idx.size() > 3 * LARGEST:
		if short[0] < HOLLOW * 2.0:
			return out   # (nothing lies in it from above: what it is shaped like elsewhere its parts know well enough)
		v = v_rough
		idx = rough
	var at := {}
	var vv := PackedVector3Array()
	var ii := PackedInt32Array()
	for i in idx:
		if not at.has(i):
			at[i] = vv.size()
			vv.append(v[i])
		ii.append(at[i])
	out["v"] = vv
	out["i"] = ii
	return out


# Is a thinned skin still where the skin is, seen from above? (A plate's dish thinned away let a cheese sink 2 cm into it.)
static func agrees(tm: TriangleMesh, v: PackedVector3Array, idx: PackedInt32Array, box: AABB) -> bool:
	var f := PackedVector3Array()
	for i in idx:
		f.append(v[i])
	var thin := TriangleMesh.new()
	if f.size() < 3 or not thin.create_from_faces(f):
		return false
	const N := 16
	var was := PackedFloat32Array()
	var now := PackedFloat32Array()
	for gx in N:
		for gz in N:
			var o := Vector3(box.position.x + box.size.x * (gx + 0.5) / N, box.end.y + 1.0, box.position.z + box.size.z * (gz + 0.5) / N)
			var a := tm.intersect_ray(o, Vector3.DOWN)
			var b := thin.intersect_ray(o, Vector3.DOWN)
			was.append(NAN if a.is_empty() else (a["position"] as Vector3).y)
			now.append(NAN if b.is_empty() else (b["position"] as Vector3).y)
	for gx in N:
		for gz in N:
			if is_nan(was[gx * N + gz]):
				continue
			var lo := INF   # (the lowest round about: beside an edge, a hair to one side is a long way down)
			var all_in := true
			for dx in [-1, 0, 1]:
				for dz in [-1, 0, 1]:
					var x: int = clampi(gx + dx, 0, N - 1)
					var z: int = clampi(gz + dz, 0, N - 1)
					if is_nan(was[x * N + z]):
						all_in = false
					else:
						lo = minf(lo, was[x * N + z])
			var y := now[gx * N + gz]
			if (is_nan(y) and all_in) or (not is_nan(y) and y < lo - SINK):
				return false
	return true


# The points of a cloud that matter to its hull: the few furthest out, taken where the hull so far falls most short.
static func outline(pts: PackedVector3Array, most: int, near: float) -> PackedVector3Array:
	var dirs: Array[Vector3] = []
	for ax: Vector3 in [Vector3.UP, Vector3.DOWN, Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		var side := ax.cross(Vector3(ax.y, ax.z, ax.x)).normalized()
		dirs.append(ax)
		for k in 16:
			dirs.append((ax + side.rotated(ax, TAU * (k + 0.5) / 16.0) * 0.05).normalized())   # (the corners of a flat face)
	for k in 220:
		var y := 1.0 - 2.0 * (k + 0.5) / 220.0
		var a := k * 2.399963
		dirs.append(Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)))
	var far := PackedFloat32Array()
	var who := PackedInt32Array()
	for d in dirs:
		var best := -INF
		var bi := 0
		for i in pts.size():
			var s := d.dot(pts[i])
			if s > best + 1e-6:
				best = s
				bi = i
		far.append(best)
		who.append(bi)
	var got := PackedVector3Array()
	var reach := PackedFloat32Array()
	reach.resize(dirs.size())
	reach.fill(-INF)
	while got.size() < most:
		var worst := near
		var w := -1
		for i in dirs.size():
			var short := far[i] - reach[i]
			if short > worst:
				worst = short
				w = i
		if w < 0:
			break
		var p := pts[who[w]]
		got.append(p)
		for i in dirs.size():
			reach[i] = maxf(reach[i], dirs[i].dot(p))
	return got


# A hull of a few points lies inside what it was taken from (a pumpkin's sank 3 cm into the floor): each of its faces
# moved out to the furthest point beyond it, kept within the box, and thinned again to at most `most` corners.
static func grow(h: PackedVector3Array, pts: PackedVector3Array, box: AABB, most: int) -> PackedVector3Array:
	if h.size() < 4:
		return h
	var planes := planes_of(h)
	for i in planes.size():
		var pl: Plane = planes[i]
		var out_by := 0.0
		for q in pts:
			out_by = maxf(out_by, pl.distance_to(q))
		planes[i] = Plane(pl.normal, pl.d + out_by)
	for n in [Vector3.UP, Vector3.DOWN, Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		planes.append(Plane(n, n.dot(box.get_center()) + absf(n.dot(box.size)) * 0.5))
	var out := Geometry3D.compute_convex_mesh_points(planes)
	if out.size() < 4:
		return h
	return outline(out, most, 0.001) if out.size() > most else out


# How far short of its hull its skin is, seen from each of six sides ([from above, below, -x, +x, -z, +z]), on a 12 x 12 grid;
# each cell counts its shallowest neighbour (a hole a few cm across, like a cheese's, doesn't count).
static func shortfall(tm: TriangleMesh, planes: Array, box: AABB) -> PackedFloat32Array:
	const N := 12
	var out := PackedFloat32Array()
	for way: Vector3 in [Vector3.DOWN, Vector3.UP, Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		var ax := 0 if way.x != 0.0 else (1 if way.y != 0.0 else 2)
		var u := (ax + 1) % 3
		var w := (ax + 2) % 3
		var g := []
		for i in N:
			var row := []
			for j in N:
				var p := box.get_center()
				p[u] = box.position[u] + box.size[u] * (i + 0.5) / N
				p[w] = box.position[w] + box.size[w] * (j + 0.5) / N
				p[ax] = box.position[ax] - 0.01 if way[ax] > 0.0 else box.end[ax] + 0.01
				# where the ray goes into the hull
				var t0 := 0.0
				var t1 := INF
				for pl: Plane in planes:
					var dn := pl.normal.dot(way)
					var dist := pl.distance_to(p)
					if absf(dn) < 1e-6:
						if dist > 0.0:
							t1 = -1.0
						continue
					var t := -dist / dn
					if dn < 0.0:
						t0 = maxf(t0, t)
					else:
						t1 = minf(t1, t)
				if t1 < t0:
					row.append(0.0)
					continue
				var hit := tm.intersect_ray(p, way)
				var ts: float = box.size[ax] + 0.02 if hit.is_empty() else p.distance_to(hit["position"])
				row.append(maxf(0.0, minf(ts, t1) - t0))
			g.append(row)
		var worst := 0.0
		for i in N:
			for j in N:
				var least := INF
				for di in [-1, 0, 1]:
					for dj in [-1, 0, 1]:
						if i + di >= 0 and i + di < N and j + dj >= 0 and j + dj < N:
							least = minf(least, g[i + di][j + dj])
				worst = maxf(worst, least)
		out.append(worst)
	return out


static func planes_of(h: PackedVector3Array) -> Array:
	var planes := []
	for i in h.size():
		for j in range(i + 1, h.size()):
			for k in range(j + 1, h.size()):
				var nn := (h[j] - h[i]).cross(h[k] - h[i])
				if nn.length() < 1e-7:
					continue
				nn = nn.normalized()
				var d := nn.dot(h[i])
				var over := false
				var under := false
				for q in h:
					var s := nn.dot(q) - d
					over = over or s > 1e-5
					under = under or s < -1e-5
					if over and under:
						break
				if over != under:
					var pl := Plane(nn, d) if under else Plane(-nn, -d)
					if not planes.any(func(e: Plane): return e.normal.dot(pl.normal) > 0.99999 and absf(e.d - pl.d) < 1e-4):
						planes.append(pl)
	return planes


# [volume, middle] of some hulls together (counted over a few thousand spots in their box).
static func measure(hulls: Array, box: AABB) -> Array:
	var walls := hulls.map(func(h): return planes_of(h))
	const N := 3000
	var hit := 0
	var mid := Vector3.ZERO
	for i in N:
		var p := box.position + box.size * Vector3(fposmod(0.5 + i * 0.8191725134, 1.0), fposmod(0.5 + i * 0.6710436067, 1.0), fposmod(0.5 + i * 0.5497004779, 1.0))
		for planes: Array in walls:
			if not planes.is_empty() and planes.all(func(e: Plane): return e.distance_to(p) <= 0.0):
				hit += 1
				mid += p
				break
	if hit == 0:
		return [0.0, box.get_center()]
	return [box.size.x * box.size.y * box.size.z * hit / N, mid / hit]
