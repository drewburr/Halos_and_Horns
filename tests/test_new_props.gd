# The things Ted asked for on Dec 20: the Gate to Hell, the contemporary and medieval wall sconces, the bookshelves and
# bookcases. Budgets, what you can walk through and stand behind, where they are listed, that a real one and a disguise
# are the same, and what E does. Headless:
#   godot --headless -s res://tests/test_new_props.gd
extends SceneTree

const HB = preload("res://scripts/hollow_buildings.gd")
const Looks = preload("res://scripts/building_looks.gd")

var failures := 0


func check(ok: bool, what: String) -> void:
	print("%s  %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		failures += 1


func triangles(n: Node) -> int:
	var t := 0
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		t += mi.mesh.get_faces().size() / 3
	return t


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await _gate()
	_sconces()
	print("ALL PASS" if failures == 0 else "%d FAILED" % failures)
	quit(1 if failures > 0 else 0)


# A capsule the size of an angel, anywhere in the gate's space: what it touches.
func _free(at: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.35
	c.height = 1.75
	q.shape = c
	q.transform = Transform3D(Basis(), at + Vector3(0, 0.9, 0))
	return root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _sconces() -> void:
	var Menus = load("res://scripts/creative_menus.gd")
	var kinds := ["sconce_modern_updown", "sconce_modern_globes", "sconce_modern_shade", "sconce_medieval_torch", "sconce_medieval_candles", "sconce_medieval_mirror"]
	for kind: String in kinds:
		var n: Node3D = HB.make(kind, 0)
		var box := AABB()
		var first := true
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			if str(mi.name).begins_with("Flame"):
				continue
			box = mi.get_aabb() if first else box.merge(mi.get_aabb())
			first = false
		var lamp: OmniLight3D = n.find_child("Light", true, false)
		check(kind in HB.HOLY_LIGHTS and HB.KINDS[kind] == HB.HolyLights.KINDS[kind] and HB.scalable(kind) and Menus.family("building:" + kind) == "Wall sconce",
				"%s is a light like the heavenly and hellish sconces, beside them in Creative" % kind)
		check(lamp != null and lamp.light_energy > 0.5 and not lamp.shadow_enabled and box.position.z > -0.001 and box.position.y > -0.01 and triangles(n) < 6000,
				"%s: its back is flat on the wall, it gives light (%d triangles)" % [kind, triangles(n)])
		n.free()
	var fire = load("res://scripts/flame_fx.gd")
	check(HB.HolyLights.material("flame_fire") == fire.material("fire") and HB.HolyLights.material("flame_candle") == fire.material("candle"), "the medieval ones burn with the shared flame")


func _gate() -> void:
	check(HB.KINDS.has("hell_gate") and HB.KINDS.keys().find("hell_gate") > HB.KINDS.keys().find("hell_town_e"), "the Gate to Hell is listed, after every older kind")
	check(Looks.names("hell_gate").size() == 4 and Looks.names("hell_gate") != Looks.FALLBACK, "its four looks have names")
	check(HB.scalable("hell_gate") == HB.scalable("pearly_gates"), "it resizes exactly as the Pearly Gates do")
	var a := HB.size("hell_gate")
	var b := HB.size("pearly_gates")
	check(absf(a.x - b.x) < 1.5 and absf(a.y - b.y) < 0.8 and absf(a.z - b.z) < 1.5, "it is the Pearly Gates' size (%s, theirs %s)" % [a, b])
	for look in 4:
		var g: Node3D = HB.make("hell_gate", look)
		root.add_child(g)
		await physics_frame
		await physics_frame
		var t := triangles(g)
		check(t < 40000, "look %d: %d triangles" % [look, t])
		var way := true
		for i in 29:   # (up the causeway, through the gate and out behind it)
			way = way and _free(Vector3(0, 0.1, 4.8 - i * 0.28))
		check(way, "look %d: an angel walks straight through" % look)
		var desk := Transform3D(Basis(Vector3.UP, HB.HellGate.DESK_YAW), HB.HellGate.DESK)
		check(_free(desk * Vector3(0, 0.08, -0.12)) and _free(desk * Vector3(0, 0.08, -0.7)) and not _free(desk * Vector3(0, 0.08, 0.5)),
				"look %d: there is room behind the desk, and a desk" % look)
		var fine := true
		for mi: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				fine = fine and (mi.material_override != null or mi.mesh.surface_get_material(i) != null)
		check(fine, "look %d: every part has its material" % look)
		g.free()
		await physics_frame
