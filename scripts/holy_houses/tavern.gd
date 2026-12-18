# Heavenly / Hellish Tavern: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: medieval/building_tavern_blue.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"r": [[Vector3(1.35, 5.15, -2.75), Vector3(1.35, 5.15, 2.4), 0.65]],
	"p": [[Vector3(-0.7, 8.42, -0.15), 0.8]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
