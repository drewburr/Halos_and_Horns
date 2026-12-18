# Heavenly / Hellish Home B: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: medieval/building_home_B_blue.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"g": [[Vector3(2.55, 7.42, -0.35), Vector3(1, 0, 0), 1.0], [Vector3(-2.55, 7.42, -0.35), Vector3(-1, 0, 0), 1.0]],
	"r": [[Vector3(-2.25, 7.42, -0.35), Vector3(2.25, 7.42, -0.35), 0.65]],
	"p": [[Vector3(-0.25, 7.12, 2.0), 0.55]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
