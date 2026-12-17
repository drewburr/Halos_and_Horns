# Her demon's head on the tall body (the owner-only set, Dec 13: "adjust... demon's head to match the Vesper's. Instead
# of the Vesper's golden eyes, please give her vibrant blue-green eyes. Keep [her] original hair color, but please give
# her low pig tails like you did with the... angel", and the hair "just past shoulder length"). Vesper's head
# (vesper_head.gd, shared, not copied, so the two stay one face): her face on the women's shared skull, her sleek hair
# over the head from its deep side parting, in this set's violet; her eyes a vibrant blue-green with the same faint glow
# of their own; no long fall: the rest of her hair is gathered into the angel head's two LOW pigtails and teal polka-dot
# bows (angel_head.gd's pigtails and bows, shared), tied behind her ears and falling forward over her shoulders to
# just past them. Her skin is the outfit's.
#
#   add(sk, role, palette)  the head, neck, hair, pigtails and bows on the skeleton (palette overrides PALETTE keys)
#   hull()                  head and hair points above y 1.97 in head-bone space (her horns fit to it)
#   ANCHORS                 model-space rest points for the outfit (earlobes, ties, crown, nape)
#   NECK                    the neck table (the outfit's choker and collar are fitted to it)
extends RefCounted

const K = preload("res://scripts/tall/tall_kit.gd")
const WF = preload("res://scripts/tall/woman_face.gd")
const VH = preload("res://scripts/tall/vesper_head.gd")
const AH = preload("res://scripts/sara/tall/angel_head.gd")

const NECK := [[1.84, 0.083], [1.9, 0.078], [1.918, 0.0665], [1.95, 0.0635], [2.04, 0.063]]   # (VH.NECK)
const DC := VH.DC
const GROW := VH.GROW
const PIVOT := VH.PIVOT
const HEAD_C := VH.HEAD_C

# Colours as seen (vesper_head.gd's keys: its shader paints her). The hair is the set's demon violet; the eyes the classic
# set's green-grey (Dec 17, its owner's note: they were a vibrant blue-green #13c9b4), with a faint green glow.
const PALETTE := {
	"skin": "#f2dcc8",
	"hair": "#8f4fd0", "hair_dark": "#3f1f66", "hair_light": "#c79bf2", "hair_teal": "#a36ae6",
	"eyes": "#7f9c8a", "eyes_ring": "#33493f", "amber": "#d6e6cf", "eye_glow": "#a8d6b4",
	"brows": "#3a1f55",
	"teal": "#b45cc8",
}

const ANCHORS := {
	"ear_l": PIVOT + (Vector3(0.0932, 2.0582, -0.0068) - PIVOT) * GROW,
	"ear_r": PIVOT + (Vector3(-0.0932, 2.0582, -0.0068) - PIVOT) * GROW,
	"tie_l": AH.ANCHORS["tie_l"],
	"tie_r": AH.ANCHORS["tie_r"],
	"crown": PIVOT + (Vector3(0.0, 2.2833, 0.0003) - PIVOT) * GROW,
	"nape": PIVOT + (Vector3(0.0, 2.022, -0.0755) - PIVOT) * GROW,
}

static var _cache := {}


static func add(sk: Skeleton3D, role: String, palette := {}) -> void:
	var _r := role
	var pal := PALETTE.duplicate()
	for k in palette:
		pal[k] = palette[k]
	var one := VH.material(false, pal)
	# (the lower face casts no shadow on her neck and chest, as every women's head: woman_face.gd put_skin)
	WF.put_skin(sk, "SaraDHead_Skin", VH._skin_mesh(), one)
	K.put(sk, "SaraDHead_Hair", VH._hair_mesh(), one)
	var ap := {}
	for k in ["skin", "hair", "hair_dark", "hair_light"]:
		ap[k] = pal[k]
	# (the angel head's hair shader draws a colour lighter than the Vesper cap's, which caps and darkens it: the
	# pigtails are given deeper colours so they read as the same hair as her cap, measured on hidden renders)
	ap["hair"] = "#" + Color(pal["hair"]).darkened(0.3).to_html(false)
	ap["hair_light"] = "#" + Color(pal["hair_light"]).darkened(0.35).to_html(false)
	K.put(sk, "SaraDHead_Pigtails", AH.pig_mesh(), AH.material(false, ap))
	K.put(sk, "SaraDHead_Bows", AH._bow_mesh(), AH.material(true, ap))


static func hull() -> PackedVector3Array:
	if _cache.has("hull"):
		return _cache["hull"]
	var out := PackedVector3Array()
	var to_bone := K.space("head")
	for m in [VH._skin_mesh(), VH._hair_mesh()]:
		for p: Vector3 in (m as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if p.y > 1.97:
				out.append(to_bone * p)
	_cache["hull"] = out
	return out
