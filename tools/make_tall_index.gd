# Writes scripts/tall_index.gd: what the Wardrobe and every outfit check need to know about each tall character
# (Characters.TALL) without loading its script (Dec 9: start-up loaded all 69 of them to read ROLE, 3.5 s).
# Run it after adding a tall character or changing one's NAME, LABEL, ROLE, CROWN, CROWN_LABEL or PALETTE skin:
#   <godot console exe> --headless -s res://tools/make_tall_index.gd          (writes it)
#   <godot console exe> --headless -s res://tools/make_tall_index.gd -- --check   (exit code 1 if it is stale)
# A character missing from the index still works (its script is loaded to check it, as before), just not as quickly.
extends SceneTree

const Characters = preload("res://scripts/characters.gd")
const OUT := "res://scripts/tall_index.gd"
const OWN_SET := "res://scripts/sara/"


func _init() -> void:
	var made := index()
	var helpers := helper_list()
	if "--check" in OS.get_cmdline_user_args():
		var have: Dictionary = load(OUT).INDEX if ResourceLoader.exists(OUT) else {}
		var stale := []
		var hcm: Dictionary = (load(OUT) as GDScript).get_script_constant_map() if ResourceLoader.exists(OUT) else {}
		if str(hcm.get("HELPER_BASE", "")) != helpers[0] or var_to_str(hcm.get("HELPER_LIST", [])) != var_to_str(helpers[1]):
			stale.append("(helper bones)")
		for k in made:
			if not have.has(k) or str(have[k]) != str(made[k]):
				stale.append(k)
		for k in have:
			if not made.has(k):
				stale.append(k)
		print("[tall_index] %s" % ("up to date (%d)" % made.size() if stale.is_empty() else "STALE: " + ", ".join(stale)))
		quit(0 if stale.is_empty() else 1)
		return
	var lines := PackedStringArray([
		"# Made by tools/make_tall_index.gd (don't edit by hand: run it again). Each tall character (Characters.TALL) that",
		"# loads and is a character: [ROLE, LABEL, CROWN, CROWN_LABEL, its natural skin colour or \"\"].",
		"extends RefCounted",
		"",
		"const INDEX := {"])
	var keys := made.keys()
	for k in keys:
		var e: Array = made[k]
		lines.append("\t%s: [%s, %s, %s, %s, %s]," % [JSON.stringify(k), JSON.stringify(e[0]), JSON.stringify(e[1]),
				JSON.stringify(e[2]), JSON.stringify(e[3]), JSON.stringify(e[4])])
	lines.append("}")
	lines.append("")
	lines.append("# Every helper bone Characters.HELPER_BONES adds to a tall skeleton, in order: [name, parent, rest]. Characters._helper_bones")
	lines.append("# uses it when the skeleton's own bones match HELPER_BASE (so it needn't load the 19 scripts).")
	lines.append("const HELPER_BASE := %s" % JSON.stringify(helpers[0]))
	lines.append("const HELPER_LIST := [")
	for e in helpers[1]:
		lines.append("\t[%s, %s, %s]," % [JSON.stringify(e[0]), JSON.stringify(e[1]), _xf(e[2])])
	lines.append("]")
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()
	print("[tall_index] wrote %d characters to %s" % [made.size(), OUT])
	quit()


# A Transform3D as a constant GDScript can parse (var_to_str writes whole numbers, which no constructor takes).
static func _xf(t: Transform3D) -> String:
	var v := func(a: Vector3) -> String: return "Vector3(%.9f, %.9f, %.9f)" % [a.x, a.y, a.z]
	return "Transform3D(%s, %s, %s, %s)" % [v.call(t.basis.x), v.call(t.basis.y), v.call(t.basis.z), v.call(t.origin)]


# [the bare tall skeleton's bone_sig, [[name, parent, rest], ...] the helper bones the scripts add to it].
static func helper_list() -> Array:
	var base := Characters._new_base()
	var sk := Characters._skeleton_of(base)
	Characters.TallRig.apply(base, 0.0)
	var sig := Characters.bone_sig(sk)
	var n0 := sk.get_bone_count()
	Characters.helper_bones_from_scripts(sk)
	var out := []
	for i in range(n0, sk.get_bone_count()):
		out.append([sk.get_bone_name(i), sk.get_bone_name(sk.get_bone_parent(i)), sk.get_bone_rest(i)])
	base.free()
	return [sig, out]


static func index() -> Dictionary:
	var out := {}
	for k in Characters.TALL:
		var p: String = Characters.TALL[k]
		if not ResourceLoader.exists(p) or p.begins_with(OWN_SET):   # (the owner-only set stays out of it: loaded as before)
			continue
		var s = load(p)
		if not (s is GDScript and (s as GDScript).get_script_constant_map().has("ROLE")):
			continue
		var cm: Dictionary = (s as GDScript).get_script_constant_map()
		out[k] = [str(cm["ROLE"]), str(cm.get("LABEL", k)), str(cm.get("CROWN", "")), str(cm.get("CROWN_LABEL", "")),
				Characters._natural_skin(s)]
	return out
