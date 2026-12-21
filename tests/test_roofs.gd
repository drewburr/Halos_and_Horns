# Roofs with nothing of the walls through them, the town roofs' air conditioners, and the bakery's window goods clear of the
# window's inside ledge (Ted, Dec 21). Run:
#   godot --headless --fixed-fps 60 -s res://tests/test_roofs.gd
#   ... -- --kinds=city/building_F_withoutBase   (some buildings' roofs only)
# The roofs: straight down on every 4 cm of a building; a wall's stuff (brick, plaster, oak) with the roof on both sides of it,
# standing on or just over the roof's line, is a wall coming through. The Heavenly and Hellish versions are these same meshes.
extends SceneTree

const Models = preload("res://scripts/models.gd")
const HB = preload("res://scripts/hollow_buildings.gd")
const TB = preload("res://scripts/town_buildings.gd")
const Units = preload("res://scripts/rooftop_units.gd")
const Bodies = preload("res://scripts/bodies.gd")
const Bakery = preload("res://scripts/bakery.gd")

const DRAWN := 1 << 19
const CELL := 0.04
const REACH := [2, 3, 4, 6, 8, 11]   # how far either side the roof is looked for (cells)

# building -> [the walls' surfaces, the roof's]: a surface's name, and the kind in its vertex colour's alpha if one mesh holds both
const TOWN := [["Town_body|20", "Town_body|18", "Town_body|14"], ["Town_body|8"]]
const STONEY := [["Oak", "Plaster", "Planks"], ["Slate", "Shakes"]]
const FRAMED := [["m_lumber", "m_timber", "m_plaster", "m_planks"], ["m_slate"]]
const ROOFS := {
	"city/building_A_withoutBase": TOWN, "city/building_B_withoutBase": TOWN, "city/building_C_withoutBase": TOWN,
	"city/building_D_withoutBase": TOWN, "city/building_E_withoutBase": TOWN, "city/building_F_withoutBase": TOWN,
	"city/building_G_withoutBase": TOWN, "city/building_H_withoutBase": TOWN,
	"medieval/building_home_A_blue": STONEY, "medieval/building_home_B_blue": STONEY, "medieval/building_archeryrange_blue": STONEY,
	"medieval/building_blacksmith_blue": STONEY, "medieval/building_church_blue": STONEY,
	"medieval/building_lumbermill_blue": FRAMED, "medieval/building_watermill_blue": FRAMED,
}
# meant to be there: [building, a box round it, why]
const FINE := [
	["medieval/building_archeryrange_blue", AABB(Vector3(-0.6, 4.2, -4.0), Vector3(0.5, 1.1, 5.4)), "the hall's barge boards, beside the tower's skirt of slates"],
	["medieval/building_watermill_blue", AABB(Vector3(-3.2, 9.1, 1.2), Vector3(6.4, 0.5, 0.4)), "the finials at the ridge's ends"],
	["medieval/building_lumbermill_blue", AABB(Vector3(0.6, 5.3, -3.4), Vector3(0.5, 0.4, 3.0)), "the lean-to's top edge against the mill"],
]
const HAVE_UNITS := {"B": 1, "D": 1, "F": 2, "G": 2, "H": 2}   # (A, C and E: their Heavenly and Hellish twins are the same meshes)

var failures := 0
var tris := PackedVector3Array()
var sig := PackedStringArray()


func _initialize() -> void:
	_run.call_deferred()


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		failures += 1


func _run() -> void:
	var only := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--kinds="):
			only = Array(a.substr(8).split(","))
	for kind: String in ROOFS:
		if only.is_empty() or kind in only:
			await _roof(kind)
	if only.is_empty():
		await _units()
		_window()
	print("%d failures" % failures)
	quit(1 if failures else 0)


# Every drawn triangle under n, and what it is: "surface name|its colour's alpha in twentieths".
func _gather(n: Node, xf: Transform3D) -> void:
	if n is Node3D:
		if not (n as Node3D).visible:
			return
		xf = xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh is ArrayMesh:
		var mi := n as MeshInstance3D
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var c = a[Mesh.ARRAY_COLOR]
			var idx = a[Mesh.ARRAY_INDEX]
			var count: int = idx.size() if idx != null else v.size()
			for t in range(0, count - 2, 3):
				for k in 3:
					tris.append(xf * v[idx[t + k] if idx != null else t + k])
				var i0: int = idx[t] if idx != null else t
				sig.append("%s|%d" % [mi.name, roundi(c[i0].a * 20.0) if c != null and c.size() > i0 else 20])
	for ch in n.get_children():
		_gather(ch, xf)


func _is(s: String, list: Array) -> bool:
	for l: String in list:
		if s == l or ("|" not in l and s.begins_with(l + "|")):
			return true
	return false


func _roof(kind: String) -> void:
	var b: Node3D = Models.make_structure(kind)
	root.add_child(b)
	tris = PackedVector3Array()
	sig = PackedStringArray()
	_gather(b, Transform3D.IDENTITY)
	root.remove_child(b)
	b.free()
	var body := StaticBody3D.new()
	body.collision_layer = DRAWN
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := ConcavePolygonShape3D.new()
	sh.set_faces(tris)
	sh.backface_collision = true
	cs.shape = sh
	body.add_child(cs)
	root.add_child(body)
	await physics_frame
	await physics_frame
	var space := root.world_3d.direct_space_state
	var box := AABB(tris[0], Vector3.ZERO)
	for v in tris:
		box = box.expand(v)
	var wx := int(box.size.x / CELL) + 2
	var wz := int(box.size.z / CELL) + 2
	var what := PackedByteArray()   # 0 nothing of either, 1 the walls', 2 the roof's
	what.resize(wx * wz)
	var ys := PackedFloat32Array()
	ys.resize(wx * wz)
	var walls: Array = ROOFS[kind][0]
	var roof: Array = ROOFS[kind][1]
	var slates := 0
	for i in wx:
		for j in wz:
			var o := Vector3(box.position.x + (i - 0.5) * CELL, box.end.y + 1.0, box.position.z + (j - 0.5) * CELL)
			var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(o, Vector3(o.x, -1.0, o.z), DRAWN))
			if h.is_empty():
				continue
			var s := sig[h["face_index"]]
			ys[i * wz + j] = h["position"].y
			what[i * wz + j] = 1 if _is(s, walls) else (2 if _is(s, roof) else 0)
			slates += int(what[i * wz + j] == 2)
	var spots := 0
	var at := ""
	# a bare upright face has no top to see from above (F's fins of brick): from each bit of roof to the next, 3 cm over them
	for i in wx - 1:
		for j in wz - 1:
			if what[i * wz + j] != 2:
				continue
			for to: Vector2i in [Vector2i(i + 1, j), Vector2i(i, j + 1)]:
				if what[to.x * wz + to.y] != 2 or absf(ys[to.x * wz + to.y] - ys[i * wz + j]) > 0.12:
					continue
				var a := Vector3(box.position.x + (i - 0.5) * CELL, ys[i * wz + j] + 0.03, box.position.z + (j - 0.5) * CELL)
				var z := Vector3(box.position.x + (to.x - 0.5) * CELL, ys[to.x * wz + to.y] + 0.03, box.position.z + (to.y - 0.5) * CELL)
				var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(a, z, DRAWN))
				if not h.is_empty() and _is(sig[h["face_index"]], walls):
					spots += 1
					if at == "":
						at = " (the first an upright face at %.2v)" % [h["position"]]
	for i in wx:
		for j in wz:
			var y := ys[i * wz + j]
			if what[i * wz + j] != 1 or y < 1.8:
				continue
			for ax: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
				var got := []
				for sd: int in [-1, 1]:
					for r: int in REACH:
						var p := Vector2i(i, j) + ax * sd * r
						if p.x < 0 or p.y < 0 or p.x >= wx or p.y >= wz:
							continue
						if what[p.x * wz + p.y] == 2 and absf(ys[p.x * wz + p.y] - y) < 0.75:
							got.append(Vector2(ys[p.x * wz + p.y], r))
							break
				if got.size() < 2:
					continue
				var over: float = y - lerpf(got[0].x, got[1].x, got[0].y / (got[0].y + got[1].y))
				if over < -0.02 or over > 0.45:
					continue
				var p3 := Vector3(box.position.x + (i - 0.5) * CELL, y, box.position.z + (j - 0.5) * CELL)
				var fine := false
				for f: Array in FINE:
					fine = fine or (f[0] == kind and (f[1] as AABB).has_point(p3))
				if not fine:
					spots += 1
					if at == "":
						at = " (the first at %.2v, %.2f m over it)" % [p3, over]
				break
	check(slates > 500 and spots <= 1, "%s: nothing of its walls comes through its roof: %d spots%s, %d of roof" % [kind, spots, at, slates])
	body.free()


# ---------------------------------------------------------------- the air conditioners

func _units() -> void:
	for id: String in ["city/building_A_withoutBase", "city/building_B_withoutBase", "city/building_C_withoutBase", "city/building_D_withoutBase",
			"city/building_E_withoutBase", "city/building_F_withoutBase", "city/building_G_withoutBase", "city/building_H_withoutBase"]:
		var L := TB.letter(id)
		var places: Array = Units.PLACES.get(L, [])
		var b: Node3D = Models.make_structure(id)
		b.position = Vector3(500, 0, 0)
		root.add_child(b)
		await physics_frame
		await physics_frame
		tris = PackedVector3Array()
		sig = PackedStringArray()
		_gather(b, b.transform.affine_inverse())
		var drawn := PackedVector3Array()
		for t in sig.size():
			if sig[t].begins_with("Town_unit|"):
				drawn.append_array(tris.slice(t * 3, t * 3 + 3))
		check(places.size() == int(HAVE_UNITS.get(L, 0)) and (drawn.size() > 0) == HAVE_UNITS.has(L),
				"building %s has %d air conditioners (%d triangles of casing)" % [L, places.size(), drawn.size() / 3])
		if not places.is_empty():
			_solid(b, id, L, drawn)
			_pockets(L)
			await _stand(L)
		b.free()
		await physics_frame
	for kind in ["holy_town_a", "holy_town_c", "holy_town_e", "hell_town_a", "hell_town_c", "hell_town_e"]:
		var b: Node3D = HB.make(kind, 0)
		sig = PackedStringArray()
		tris = PackedVector3Array()
		_gather(b, Transform3D.IDENTITY)
		var n := 0
		for s in sig:
			n += int(s.begins_with("Town_unit"))
		check(n == 0, "%s has none" % kind)
		b.free()
	# stretched buildings: the solid boxes go with the drawing
	var one := TB.roof_boxes("city/building_D_withoutBase", Vector3.ONE)
	var big := TB.roof_boxes("city/building_D_withoutBase", Vector3(2, 1.5, 1))
	check((big[0] as AABB).size.is_equal_approx((one[0] as AABB).size * Vector3(2, 1.5, 1)), "a stretched building's units are solid where they are drawn")


func _deck(L: String, x: float) -> float:
	return TB._deck_at(x, L)


# The casings are inside the solid boxes, and the boxes stand on the roof, inside the parapets.
func _solid(b: Node3D, id: String, L: String, drawn: PackedVector3Array) -> void:
	var boxes := TB.roof_boxes(id, Vector3.ONE)
	var out := 0.0
	for v in drawn:
		var d := 99.0
		for ab: AABB in boxes:
			d = minf(d, v.distance_to(v.clamp(ab.position, ab.end)))
		out = maxf(out, d)
	check(out < 0.16, "%s: what is drawn of a unit is solid, to %.2f m" % [L, out])
	var shapes := 0
	for c in b.find_children("*", "CollisionShape3D", true, false):
		for ab: AABB in boxes:
			shapes += int((c as CollisionShape3D).shape is BoxShape3D and (c as CollisionShape3D).position.is_equal_approx(ab.get_center()))
	check(shapes == boxes.size(), "%s: %d solid boxes of %d" % [L, shapes, boxes.size()])
	var ok := true
	for ab: AABB in boxes:
		var c := ab.get_center()
		var blocks: Array = TB.SPEC[L]["blocks"]
		var zf := 99.0
		for bl: Array in blocks:
			if ab.end.x > float(bl[0]) and ab.position.x < float(bl[1]):   # (F: the pair stands across its narrow middle)
				zf = minf(zf, bl[2])
				ok = ok and absf(_deck(L, (float(bl[0]) + float(bl[1])) * 0.5) - _deck(L, c.x)) < 0.01
		ok = ok and ab.position.x > float(blocks[0][0]) + 0.27 and ab.end.x < float(blocks[-1][1]) - 0.27
		ok = ok and ab.position.z > float(TB.SPEC[L]["zb"]) + 0.27 and ab.end.z < zf - 0.27
		ok = ok and absf(ab.position.y - _deck(L, c.x)) < 0.05
	check(ok, "%s: they stand on the roof, clear of the parapets" % L)


func _capsule() -> CapsuleShape3D:
	var c := CapsuleShape3D.new()
	c.radius = Bodies.BODY_RADIUS
	c.height = 1.6
	return c


# Nowhere on the roof beside a unit where someone fits but cannot walk out of.
func _pockets(L: String) -> void:
	var space := root.world_3d.direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _capsule()
	var blocks: Array = TB.SPEC[L]["blocks"]
	var zb: float = TB.SPEC[L]["zb"]
	var step := 0.08
	var free := {}
	var levels := {}
	for i in int((float(blocks[-1][1]) - float(blocks[0][0])) / step):
		var x := float(blocks[0][0]) + (i + 0.5) * step
		var y := _deck(L, x)
		levels[y] = true
		var zf := 0.0
		for bl: Array in blocks:
			if x >= float(bl[0]) and x <= float(bl[1]):
				zf = bl[2]
		for j in int((zf - zb) / step):
			q.transform.origin = Vector3(500 + x, y + 0.8 + 0.32, zb + (j + 0.5) * step)   # (over the hatch and the parapets: a step up)
			if space.intersect_shape(q, 1).is_empty():
				free[Vector2i(i, j)] = y
	var parts := 0
	while not free.is_empty():
		parts += 1
		var todo: Array = [[free.keys()[0], free.values()[0]]]
		free.erase(todo[0][0])
		while not todo.is_empty():
			var p: Array = todo.pop_back()
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if free.has(p[0] + d) and is_equal_approx(free[p[0] + d], p[1]):
					free.erase(p[0] + d)
					todo.append([p[0] + d, p[1]])
	check(parts == levels.size(), "%s: nobody can get shut in beside one (%d separate places to stand on %d roofs)" % [L, parts, levels.size()])


# Someone dropped on each stays on top of it.
func _stand(L: String) -> void:
	for p: Array in Units.PLACES[L]:
		var main: Array = Units.SOLID[p[0]][0]
		var foot: Vector2 = p[1]
		var top := _deck(L, foot.x) + float(main[4])
		var c := CharacterBody3D.new()
		var cs := CollisionShape3D.new()
		cs.shape = _capsule()
		c.add_child(cs)
		root.add_child(c)
		c.global_position = Vector3(500 + foot.x, top + 0.8 + 0.6, foot.y)
		for i in 60:
			c.velocity.y -= 0.3
			c.move_and_slide()
			await physics_frame
		check(c.is_on_floor() and absf(c.global_position.y - 0.8 - top) < 0.05, "%s: you can stand on the %s (feet at %.2f, its top %.2f)" % [L, p[0], c.global_position.y - 0.8, top])
		c.free()


# ---------------------------------------------------------------- the bakery's windows

# (Ted, Dec 21: "The tiered cupcake-cake thingie is clipping through the windowsill".) Both windows, every look.
func _window() -> void:
	var inner := Bakery.D * 0.5 - Bakery.T
	for look in 4:
		var b: Node3D = HB.make("bakery", look)
		var goods := 0
		var hits := 0
		for mi: MeshInstance3D in b.find_children("*", "MeshInstance3D", true, false):
			if not mi.mesh is ArrayMesh or not str(mi.name).begins_with("Dressing"):
				continue
			for s in mi.mesh.get_surface_count():
				if (mi.mesh as ArrayMesh).surface_get_name(s).rstrip("0123456789") not in ["food", "china", "brass"]:
					continue
				var a := mi.mesh.surface_get_arrays(s)
				var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var idx = a[Mesh.ARRAY_INDEX]
				for t in range(0, (idx.size() if idx != null else v.size()) - 2, 3):
					var p := []
					for k in 3:
						p.append(v[idx[t + k] if idx != null else t + k])
					var c: Vector3 = (p[0] + p[1] + p[2]) / 3.0
					if c.z < inner - 1.04 or c.z > inner + 0.1 or c.y < Bakery.SHOW_Y - 0.05 or c.y > Bakery.SHOW_TOP:
						continue
					goods += 1
					for sh: Array in Bakery.DISPLAYS:
						var ledge := AABB(Vector3(sh[0], 0.70, inner - 0.14), Vector3(sh[1] - sh[0], 0.075, 0.2))
						if ledge.intersects_segment(p[0], p[1]) or ledge.intersects_segment(p[1], p[2]) or ledge.intersects_segment(p[2], p[0]):
							hits += 1
		check(goods > 1000 and hits == 0, "the bakery's window goods (look %d) clear the inside ledge: %d of %d triangles in it" % [look, hits, goods])
		b.free()
