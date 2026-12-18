# Heavenly / Hellish Well: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: medieval/building_well_blue.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"g": [[Vector3(1.7, 4.9, 0), Vector3(1, 0, 0), 0.6], [Vector3(-1.7, 4.9, 0), Vector3(-1, 0, 0), 0.6]],
	"r": [[Vector3(-1.4, 4.9, 0), Vector3(1.4, 4.9, 0), 0.55]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
