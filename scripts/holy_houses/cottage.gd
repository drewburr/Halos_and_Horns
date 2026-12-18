# Heavenly / Hellish Cottage: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: cottage.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"g": [[Vector3(3.0, 6.6, 0), Vector3(1, 0, 0), 1.0], [Vector3(-3.0, 6.6, 0), Vector3(-1, 0, 0), 1.0]],
	"r": [[Vector3(-2.7, 6.62, 0), Vector3(2.7, 6.62, 0), 0.7]],
	"p": [[Vector3(2.95, 6.77, -2.35), 0.6]],
	"d": [[Vector3(-1.3, 2.98, 3.05), Vector3(0, 0, 1), 0.7]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
