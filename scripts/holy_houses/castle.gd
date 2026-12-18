# Heavenly / Hellish Castle: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: medieval/building_castle_blue.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"p": [[Vector3(-0.15, 23.25, -0.05), 1.4], [Vector3(2.65, 19.5, -0.05), 0.7], [Vector3(-2.95, 19.5, -0.05), 0.7],
			[Vector3(1.25, 19.5, 2.35), 0.7], [Vector3(-1.55, 19.5, 2.35), 0.7], [Vector3(1.25, 19.5, -2.45), 0.7], [Vector3(-1.55, 19.5, -2.45), 0.7]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
