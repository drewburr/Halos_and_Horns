# Heavenly / Hellish Town building E: this pair's own dressing (holy_houses.gd calls build(); see its header for the API).
# First pass: the core's generic anchors (winged halos or horns at the gables, cresting or spikes on the ridges,
# finials or spikes on the peaks, a winged halo or a horned skull over the door). Base: city/building_E_withoutBase.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ANCHORS := {
	"g": [[Vector3(0, 10.12, 2.35), Vector3(0, 0, 1), 2.0]],
	"p": [[Vector3(-4.4, 10.12, 2.25), 0.6], [Vector3(4.4, 10.12, 2.25), 0.6], [Vector3(-4.4, 10.12, -2.95), 0.6], [Vector3(4.4, 10.12, -2.95), 0.6]],
}


static func build(k, hv: bool, look: int) -> void:
	HH.dress_anchors(k, hv, ANCHORS)
