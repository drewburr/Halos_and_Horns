# The hand-built things that were props till Dec 20 and are too small to be one (PropLib.SMALL): an apple, a coconut, a
# tambourine, the toy sifter and shovel, a hatchet. Scenery now: "building" kinds of the same names, looking just as the prop
# did (the size it was grown to), solid by the prop's own box. (Models of that size are the catalog's: kind "structure".)
extends RefCounted

const KINDS := ["apple", "coconut", "band_tambourine", "sandbox_sifter", "sandbox_shovel", "weapon_hatchet"]


static func _lib() -> GDScript:
	return load("res://scripts/prop_library.gd")


static func size(kind: String) -> Vector3:
	var lib := _lib()
	return lib.dims_of(lib.TYPES[kind])


static func make(kind: String) -> Node3D:
	var lib := _lib()
	var root := Node3D.new()
	root.name = "SmallThing"
	root.add_child(lib.make_visual(kind))
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = lib.make_shape(kind)
	cs.position.y = size(kind).y * 0.5
	body.add_child(cs)
	root.add_child(body)
	return root
