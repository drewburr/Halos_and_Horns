# Heavenly / Hellish Town building C: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: city/building_C_withoutBase.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"g": [[Vector3(0, 10.12, 2.8), Vector3(0, 0, 1), 1.8]],
	"p": [[Vector3(-2.6, 10.12, 2.7), 0.55], [Vector3(2.6, 10.12, 2.7), 0.55], [Vector3(-2.6, 10.12, -2.7), 0.55], [Vector3(2.6, 10.12, -2.7), 0.55]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
