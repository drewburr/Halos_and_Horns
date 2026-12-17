extends SceneTree
# Files for Ted's "Halos & Horns loot tiers" board (a claude.ai artifact): items.json and one small picture a card.
#
#   godot --headless --path . -s tools/make_tier_board.gd -- <out_dir> [previous items.json]
#
# Every item from Unlocks.every_item(), at its tier in loot_tiers.gd (which already holds Ted's synced moves).
# With the board's previous items.json, each card keeps "first" (Claude's first-draft tier, so the board's gold
# "moved" dot stays on Ted's moves) and cards that weren't on it get "new": true. Pictures are named by item id, so
# an added or renamed item only adds a file. Read the board back with tools/make_loot_tiers.py --moves.
#
# Card fields: id, name, team, kind, tier, first, new?, pic (p/<id>.webp) and/or color (trails and skins).
# Blessings and flames get a picture only after tools/make_blessing_stills.gd has drawn them (a windowed tool).

const PIC_H := 150


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("usage: -- <out_dir> [previous items.json]")
		quit(1)
		return
	var out_dir: String = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir + "/p")
	var before := {}
	if args.size() > 1 and FileAccess.file_exists(args[1]):
		var old = JSON.parse_string(FileAccess.get_file_as_string(args[1]))
		if old is Array:
			for r in old:
				before[str(r["id"])] = r
	var U = load("res://scripts/unlocks.gd")
	var LT = load("res://scripts/loot_table.gd")
	var C = load("res://scripts/characters.gd")
	var VP = load("res://scripts/voucher_panel.gd")
	var rows := []
	var pics := 0
	var added := []
	for it in U.every_item():
		var id: String = it["id"]
		var role: String = it["role"]
		var k: String = it["kind"]
		var v: String = it["value"]
		var tier: int = LT.tier_of(id)
		var r := {"id": id, "name": it["label"], "team": role,
			"kind": VP.kind_text(it).get_slice("·", 1).strip_edges(), "tier": tier}
		if before.has(id):
			var b: Dictionary = before[id]
			r["first"] = int(b.get("first", b.get("tier", tier)))
		else:
			r["first"] = tier
			r["new"] = true
			added.append(id)
		var files := []
		if k == "body":
			files = ["%s-set-%s-%s-%s" % [role, v, v, v], "%s-head-%s" % [role, v]]
		elif k in ["head", "upper", "lower", "crown"]:
			files = ["%s-%s-%s" % [role, k, v]]
		elif k == "trail":   # (stills of the Wardrobe's live card, from tools/make_blessing_stills.gd; Dec 17)
			files = ["../../tools/previews/blessings/%s-trail-%s" % [role, v]]
		for f in files:
			var p := ("res://assets/wardrobe_thumbs/%s.png" % f).simplify_path()
			if FileAccess.file_exists(p):
				var img := Image.load_from_file(ProjectSettings.globalize_path(p))
				img.resize(int(img.get_width() * float(PIC_H) / img.get_height()), PIC_H, Image.INTERPOLATE_LANCZOS)
				var name := "p/%s.webp" % id.replace(":", "_")
				img.save_webp(out_dir + "/" + name, true, 0.8)
				r["pic"] = name
				pics += 1
				break
		if k == "trail":
			r["color"] = "#" + C.trail_color(role, {"trail": v}).to_html(false)
		elif k == "skin":
			var hex: String = C.skin_hex_of(v)
			r["color"] = hex if hex != "" else "#888888"
		rows.append(r)
	var gone := []
	for id in before:
		if not U.item(id).size():
			gone.append(id)
	var f := FileAccess.open(out_dir + "/items.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(rows))
	f.close()
	print("items %d, pictures %d, new %d: %s" % [rows.size(), pics, added.size(), ", ".join(added)])
	if gone.size():
		print("no longer in the game (renamed or removed) %d: %s" % [gone.size(), ", ".join(gone)])
	quit()
