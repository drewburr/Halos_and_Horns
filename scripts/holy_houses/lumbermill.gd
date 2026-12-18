# Heavenly / Hellish Lumber mill: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: medieval/building_lumbermill_blue.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"g": [[Vector3(-2.7, 9.6, -1.78), Vector3(-1, 0, 0), 0.8], [Vector3(0.5, 9.6, -1.78), Vector3(1, 0, 0), 0.8]],
	"r": [[Vector3(-2.4, 9.6, -1.78), Vector3(0.2, 9.6, -1.78), 0.6]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
