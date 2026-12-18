# Heavenly / Hellish Watermill: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: medieval/building_watermill_blue.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"g": [[Vector3(2.95, 9.2, 1.42), Vector3(1, 0, 0), 0.9], [Vector3(-2.95, 9.2, 1.42), Vector3(-1, 0, 0), 0.9]],
	"r": [[Vector3(-2.65, 9.2, 1.42), Vector3(2.65, 9.2, 1.42), 0.65]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
