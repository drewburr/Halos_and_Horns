# The tall Knight angel bare-headed (the KayKit Knight had a ":bare" head: his helmet is his hat): the same Knight as
# knight.gd, his own face and short fair hair (tall_head_m.gd's "crop"), bare (the gold circlet
# he wore was removed Dec 17: it read as a necklace). The team halos sit on his hair's own hull.
extends RefCounted

const Kn = preload("res://scripts/tall/knight.gd")
const NAME := "TallKnightBare"
const LABEL := "Knight (no helmet)"
const ROLE := "angel"
const CROWN := ""
const CROWN_LABEL := ""
const CROUCH = Kn.CROUCH


static func add(sk: Skeleton3D, slot: String, role: String, skin_hex: String) -> void:
	Kn.add_body(sk, slot, role, skin_hex, false)


static func hull() -> PackedVector3Array:
	return Kn.hull_for(false)


static func crown(h: PackedVector3Array) -> Node3D:
	return Kn.crown(h)


static func wings(skin := "") -> Node3D:
	return Kn.wings(skin)
