# Heavenly / Hellish Barracks: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: medieval/building_barracks_blue.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"p": [[Vector3(-2.5, 9.82, -2.9), 0.75], [Vector3(2.5, 9.82, -2.9), 0.75], [Vector3(-2.5, 9.82, 2.3), 0.75], [Vector3(2.5, 9.82, 2.3), 0.75]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
