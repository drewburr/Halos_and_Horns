# Heavenly / Hellish Blacksmith: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: medieval/building_blacksmith_blue.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"g": [[Vector3(-3.8, 3.85, -1.25), Vector3(-1, 0, 0), 0.8], [Vector3(-0.4, 3.85, -1.25), Vector3(1, 0, 0), 0.7]],
	"r": [[Vector3(-3.5, 3.85, -1.25), Vector3(-0.7, 3.85, -1.25), 0.6]],
	"p": [[Vector3(1.7, 5.93, -1.05), 0.7]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
