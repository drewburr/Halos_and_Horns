# Heavenly / Hellish Town building A: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: city/building_A_withoutBase.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"g": [[Vector3(0, 6.97, 2.35), Vector3(0, 0, 1), 1.7]],
	"p": [[Vector3(-2.6, 6.97, 2.25), 0.55], [Vector3(2.6, 6.97, 2.25), 0.55], [Vector3(-2.6, 6.97, -2.95), 0.55], [Vector3(2.6, 6.97, -2.95), 0.55]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
