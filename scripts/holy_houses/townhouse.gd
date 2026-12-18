# Heavenly / Hellish Townhouse: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: townhouse.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"p": [[Vector3(0, 9.62, 0), 1.0], [Vector3(3.35, 9.32, -2.3), 0.55], [Vector3(-3.35, 9.32, -2.3), 0.55]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
