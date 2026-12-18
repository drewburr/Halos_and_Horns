# Heavenly / Hellish Home A: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: medieval/building_home_A_blue.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"g": [[Vector3(0, 4.72, 2.45), Vector3(0, 0, 1), 1.0], [Vector3(0, 4.72, -2.05), Vector3(0, 0, -1), 0.8]],
	"r": [[Vector3(0, 4.72, -1.75), Vector3(0, 4.72, 2.15), 0.65]],
	"p": [[Vector3(0, 5.6, -2.3), 0.6]],
	"d": [[Vector3(0, 2.62, 2.1), Vector3(0, 0, 1), 0.7]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
