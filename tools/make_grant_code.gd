# Makes a tester code for earned looks (v0.13.0; scripts/unlocks.gd "Tester codes"). Headless, on Ted's PC only:
#
#   <godot console exe> --headless -s res://tools/make_grant_code.gd -- --key=C:/path/to/update-key.pem --label=<text> --items=<ids>
#
#   --key=    the update signing key's private half (.pem). Read only here, only to sign; never copied or printed.
#   --label=  free text, shown to no one but kept in the code (who it's for, why). Don't put it in the repo.
#   --items=  item ids, comma-separated ("demon:crown:horns_four,angel:skin:gold"), or "all" (everything there is;
#             the owner-only set is never an item, so "all" never includes it).
#   --sets=   characters, comma-separated ("DoomHerald,PanTrickster"): each one's whole set (Unlocks.set_items: head,
#             upper, lower, its set crown, its own blessing or flame, its colour), everything its full-set aura needs.
#             Use it for "their skins": a code with the pieces alone leaves the blessing locked and the aura off (Dec 16).
#             Works with --items= or on its own.
#   --date=   optional, defaults to today.
#   --list    print every item id there is, and stop (no key needed).
#   --pub=    optional: also check the code against this public key (.pem), for trying it with a test key.
#
# It prints one line: the code to paste into the game's Rewards > "Have a code?" box. A code grants its items once
# on each install. Codes signed with any other key are refused by the game.
extends SceneTree

const Unlocks = preload("res://scripts/unlocks.gd")
const Characters = preload("res://scripts/characters.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var opt := {}
	for a in OS.get_cmdline_user_args():
		var s := str(a)
		if s.begins_with("--") and s.contains("="):
			opt[s.substr(2, s.find("=") - 2)] = s.substr(s.find("=") + 1)
		elif s.begins_with("--"):
			opt[s.substr(2)] = true
	if opt.has("list"):
		for it in Unlocks.every_item():
			print("%-44s %s" % [it["id"], it["label"]])
		quit(0)
		return
	for k in ["key", "label"]:
		if not opt.has(k) or str(opt[k]).strip_edges() == "":
			printerr("make_grant_code: need --key=, --label= and --items= or --sets= (or --list)")
			quit(2)
			return
	var items := str(opt.get("items", "")).replace(" ", "")
	var unknown := []
	for c in str(opt.get("sets", "")).replace(" ", "").split(",", false):
		var role := str(Characters.tall_info(c)[0])
		var ids: Array = Unlocks.set_items(role, c) if role != "" else []
		if ids.is_empty():
			unknown.append("set " + c)
			continue
		printerr("%s: %s" % [c, ", ".join(ids)])
		for i in ids:
			if not i in items.split(",", false):
				items += ("," if items != "" else "") + str(i)
	if items == "" and unknown.is_empty():
		printerr("make_grant_code: need --items= or --sets=")
		quit(2)
		return
	for i in items.split(",", false):
		if not i in ["all", "all-but-owner"] and Unlocks.item(i) == {}:
			unknown.append(i)
	if not unknown.is_empty():
		printerr("make_grant_code: not items: %s (see --list)" % ", ".join(unknown))
		quit(2)
		return
	var key := CryptoKey.new()
	if key.load(str(opt["key"])) != OK:
		printerr("make_grant_code: couldn't read the key")
		quit(2)
		return
	var date := str(opt.get("date", Time.get_date_string_from_system()))
	var code := Unlocks.make_code(Unlocks.payload(str(opt["label"]), items, date), key)
	key = null
	var game_ok := not Unlocks.read_code(code).is_empty()
	print(code)
	if opt.has("pub"):
		var pub := CryptoKey.new()
		var ok := pub.load(str(opt["pub"]), true) == OK and not Unlocks.read_code(code, pub).is_empty()
		printerr("checks out against --pub: %s" % ("yes" if ok else "NO"))
	printerr("the game will accept it: %s" % ("yes" if game_ok else "NO (signed with a different key than update_key.gd's)"))
	quit(0)
