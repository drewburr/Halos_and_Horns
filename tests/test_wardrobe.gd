# The Wardrobe's baked pictures (Ted, Dec 9, notes 1 and 4: wardrobe_pieces.gd, tools/bake_wardrobe.ps1): every listed
# piece and outfit has its picture, none drawn from sources that have changed since ("re-bake: <ids>"), none of the
# owner-only set; every card but your saved looks is there the moment a tab opens; a matching set with a blessing of
# its own brings it.
#   godot --headless -s res://tests/test_wardrobe.gd
extends SceneTree

const Characters = preload("res://scripts/characters.gd")
const SaraSet = preload("res://scripts/sara/sara_set.gd")
const Pieces = preload("res://scripts/wardrobe_pieces.gd")
const OutfitThumbs = preload("res://scripts/outfit_thumbs.gd")

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		failures += 1


func _run() -> void:
	SaraSet.force_owned = false
	var every: Array = Pieces.jobs()
	var stale: Array = Pieces.stale(every)
	check(stale.is_empty(), "every Wardrobe picture is baked from today's sources (%d pictures)%s" % [every.size(),
			"" if stale.is_empty() else "; re-bake: %s  (powershell -File tools/bake_wardrobe.ps1)" % ", ".join(stale)])
	var orphans: Array = Pieces.orphans(every)
	check(orphans.is_empty(), "no baked picture of something no longer listed%s" % ("" if orphans.is_empty() else " (re-bake removes: %s)" % ", ".join(orphans)))
	var hers := ["sara", SaraSet.NAME.to_lower()] + SaraSet.TALL_BODY.values().map(func(s): return str(s).to_lower()) \
			+ SaraSet.TALL_CROWN.values().map(func(s): return str(s).to_lower()) + [SaraSet.CROWN.to_lower()]
	var leak := []
	for f in DirAccess.get_files_at(Pieces.DIR):
		for h in hers:
			if f.to_lower().contains(h):
				leak.append(f)
	for id in Pieces.manifest():
		for h in hers:
			if str(id).to_lower().contains(h):
				leak.append(id)
	SaraSet.force_owned = true
	var owner_jobs: Array = Pieces.jobs()
	SaraSet.force_owned = false
	for j in owner_jobs:
		if SaraSet.worn(j["outfit"]):
			leak.append(j["id"])
	check(leak.is_empty(), "the owner-only set is never baked or shipped, even when baked on its owner's machine %s" % [leak])
	# the ids of single pieces, and the whole outfit a piece for another body swaps to
	var swap := Pieces.swap_outfit("demon", "upper", "MagmaGolem")
	check(swap["head"] == "MagmaGolem" and Pieces.is_set("demon", swap) and Pieces.item_id("angel", "upper", "TallKnightAmari") == "angel-upper-TallKnight",
			"a FULL OUTFIT SWAP card shows that outfit's own set; a listed head standing for a piece is that piece (%s)" % Pieces.set_id("demon", swap))

	# every card at once: the Wardrobe opened, each tab's pictures there straight away (all but your saved looks)
	var w = load("res://scripts/wardrobe.gd").new()
	get_root().add_child(w)
	var presets := [{"name": "Look 1", "team": "demon", "outfit": Characters.with_body(Characters.default_outfit("demon"), "crown", "horns_goat", "demon")}]
	for team in ["angel", "demon"]:
		w.team = team
		w.open({"angel": Characters.default_outfit("angel"), "demon": Characters.default_outfit("demon")}, presets)
		var missing := []
		for t in [0, 1, 2, 3, 6]:
			w._tabs.current_tab = t
			w._fill_tab()
			var slot: String = (w.SLOTS + [["looks", ""]])[t][0]
			for c in w._grids[slot].get_children():
				if not c is Button or (slot == "looks" and not str(c.tooltip_text).begins_with("Matching")):
					continue
				var tr: TextureRect = c.find_children("*", "TextureRect", true, false)[0]
				if tr.texture == null or tr.texture.get_width() <= 4:
					missing.append("%s %s" % [slot, c.tooltip_text.get_slice("\n", 0)])
		check(missing.is_empty(), "%s: every halo/horns, head, upper, lower and matching-set card has its picture the moment its tab opens %s" % [team, missing])
	# a matching set with a blessing of its own brings it; one without keeps yours
	var own_ok := true
	var any_own := false
	for team in ["angel", "demon"]:
		w.team = team
		var start: Dictionary = Characters.default_outfit(team)
		start["trail"] = Characters.TRAILS[team][1][0]
		w.open({"angel": start if team == "angel" else Characters.default_outfit("angel"), "demon": start if team == "demon" else Characters.default_outfit("demon")}, [])
		w._tabs.current_tab = 6
		w._fill_tab()
		var cards: Array = w._grids["looks"].get_children().filter(func(c): return c is Button and str(c.tooltip_text).begins_with("Matching"))
		for c in cards:
			var before: String = w.outfits[team]["trail"]
			c.pressed.emit()
			var head := str(w.outfits[team]["head"])
			var own := Characters.own_trail(head, team)
			any_own = any_own or own != ""
			own_ok = own_ok and w.outfits[team]["trail"] == (own if own != "" else before)
			w.outfits[team]["trail"] = start["trail"]
			w._tabs.current_tab = 6
			w._fill_tab()
	check(own_ok and any_own, "a matching set with its own blessing or flame brings it; one without keeps yours")
	# a head click keeps the skin you see (Ted, Dec 11: in Jess's set, Karen's head changed the skin colour too)
	var jess: Dictionary = Characters.clean_outfit(Characters.matching_sets("demon").filter(func(m): return m[1]["head"] == "Jess")[0][1], "demon")
	w.team = "demon"
	w.open({"angel": Characters.default_outfit("angel"), "demon": jess}, [])
	w._tabs.current_tab = 1
	w._pick("head", "HellReceptionist")
	var karen: Dictionary = w.outfits["demon"].duplicate()
	w._pick("head", "Jess")
	var back: String = w.outfits["demon"]["skin"]
	var picked := Characters.with_body(Characters.with_body(jess, "skin", "violet", "demon"), "head", "HellReceptionist", "demon")
	var garg: Dictionary = Characters.clean_outfit(Characters.matching_sets("demon").filter(func(m): return m[1]["head"] == "Gargoyle")[0][1], "demon")
	var bare := Characters.with_body(garg, "head", "Jess", "demon")
	check(jess["skin"] == "natural" and karen["head"] == "HellReceptionist" and karen["skin"] == Characters.natural_card("Jess", "demon")
			and preload("res://scripts/skin_cycle.gd").delta_e(Color(Characters.skin_hex_of(str(karen["skin"]))), Color(Characters.natural_skin_of("Jess"))) < 2.5 and back == karen["skin"]   # (Jess's own tone folds into Peach since Dec 15: CIEDE2000 1.6)
			and picked["skin"] == "violet" and bare["skin"] == "natural",
		"a head click never changes the skin: \"natural\" stays the colour its card showed (%s), a picked one stays picked, none from a head with none" % karen["skin"])
	# the Veiled Warden always throws his orb (Ted's call, Dec 11); other angels may still pick it
	var warden: Dictionary = Characters.clean_outfit(Characters.matching_sets("angel").filter(func(m): return m[1]["head"] == "VeiledWarden")[0][1], "angel")
	var saved := warden.duplicate()
	saved["trail"] = "feather"
	var off := Characters.with_body(Characters.with_body(warden, "head", "TallKnightAmari", "angel"), "upper", "TallKnightAmari", "angel")
	var amari_orb := Characters.with_body(Characters.default_outfit("angel"), "trail", "warden_orb", "angel")
	w.team = "angel"
	w.open({"angel": warden, "demon": Characters.default_outfit("demon")}, [])
	w._tabs.current_tab = 5
	w._fill_tab()
	var tcards: Array = w._grids["trail"].get_children().filter(func(c): return c is Button)
	var locked_ok := tcards.size() > 1 and tcards.all(func(c): return c.disabled != str(c.tooltip_text).contains("The Warden's own")) \
			and tcards.filter(func(c): return not c.disabled).size() == 1
	check(warden["trail"] == "warden_orb" and Characters.with_body(warden, "trail", "feather", "angel")["trail"] == "warden_orb"
			and Characters.clean_outfit(saved, "angel")["trail"] == "warden_orb" and Characters.own_outfit(saved, "angel")["trail"] == "warden_orb"
			and Characters.with_body(warden, "lower", "TallKnightAmari", "angel")["trail"] == "warden_orb"
			and Characters.with_body(off, "trail", "feather", "angel")["trail"] == "feather" and amari_orb["trail"] == "warden_orb" and locked_ok,
		"the Veiled Warden's head or robes lock his orb blessing (Wardrobe card locked, saved looks load with it); other angels pick it freely")
	# Dec 14 (Ted 10, 11): the Rewards button is just "Redeem code"; a saved look with a piece the game doesn't know (or
	# you don't own) is shown with a stand-in and kept exactly as saved; Saved looks has Restore... for the daily backups
	var texts: Array = w.find_children("*", "Button", true, false).map(func(b): return str(b.text))
	check("Redeem code" in texts and not texts.any(func(t): return t.begins_with("Rewards")) and "Restore..." in texts,
			"the Wardrobe has Redeem code (no Rewards) and Saved looks has Restore...")
	var odd := {"name": "Look 9", "team": "angel", "outfit": {"head": "SkinFromTheFuture", "upper": "SkinFromTheFuture", "lower": "SkinFromTheFuture", "crown": "halo", "trail": "holy_light", "skin": "natural"}}
	w.team = "angel"
	w.open({"angel": Characters.default_outfit("angel"), "demon": Characters.default_outfit("demon")}, [odd])
	w._tabs.current_tab = w.SLOTS.size()
	w._fill_tab()
	var shown: Array = w._grids["looks"].get_children().filter(func(c): return c is Button and c.has_meta("look") and not str(c.tooltip_text).begins_with("Matching"))
	w._save_preset()
	check(shown.size() == 1 and w.presets.size() >= 1 and w.presets[0]["outfit"]["head"] == "SkinFromTheFuture",
			"a saved look with an unknown piece is shown (with a stand-in) and kept as saved, never dropped")
	_skin_cards()
	w.queue_free()
	await process_frame
	quit(1 if failures > 0 else 0)


# Dec 15 (Ted 5: fewer demon reds, flesh tones, Ghostly white, one that glows, no near-twin darks; Ted 2: a cycling
# rainbow skin for anyone): every Skin card looks different from every other (CIEDE2000, the measure SKIN_TWINS was
# made with), a hidden outfit colour becomes its nearest card, and the moving skins move gently.
func _skin_cards() -> void:
	const SkinCycle = preload("res://scripts/skin_cycle.gd")
	# (the formula against Sharma, Wu & Dalal's published test pairs)
	var ref := [SkinCycle.delta_e_lab(Vector3(50, 2.6772, -79.7751), Vector3(50, 0, -82.7485)),
			SkinCycle.delta_e_lab(Vector3(50, 0, 0), Vector3(50, -1, 2)), SkinCycle.delta_e_lab(Vector3(2.0776, 0.0795, -1.135), Vector3(0.9033, -0.0636, -0.5514))]
	check(absf(ref[0] - 2.0425) < 0.001 and absf(ref[1] - 2.3669) < 0.001 and absf(ref[2] - 0.9082) < 0.001, "CIEDE2000 matches the published test pairs %s" % [ref])
	for team in ["angel", "demon"]:
		var cards := []
		for o in Characters.options("skin", team):
			var id := str(o[0])
			if id != "natural" and not SkinCycle.is_cycle(id) and not Characters.SaraSet.accepts("skin", id, team):
				cards.append([id, Color(Characters.skin_hex_of(id))])
		var worst := [999.0, "", ""]
		for i in cards.size():
			for j in range(i + 1, cards.size()):
				var d := SkinCycle.delta_e(cards[i][1], cards[j][1])
				if d < worst[0]:
					worst = [d, cards[i][0], cards[j][0]]
		check(worst[0] >= SkinCycle.CARD_GAP, "%s Skin cards all look different: the closest two are %s and %s, CIEDE2000 %.1f (%d cards)" % [team, worst[1], worst[2], worst[0], cards.size()])
		# a colour hidden as a twin: a saved or sent one becomes its card, and (the demons', Dec 15) that card is the
		# nearest one; the angels' were folded by hand on Dec 9 (DJ Sqrltail_ into Tan, though Brown is nearer)
		var near_ok := true
		var bad := []
		for k in Characters.SKIN_TWINS:
			var head := str(k).trim_prefix(Characters.OWN_SKIN)
			if not Characters.tall_names(team).has(head):
				continue
			var hex := Characters.natural_skin_of(head)
			var best := ""
			var best_d := 999.0
			for c in cards:
				var d := SkinCycle.delta_e(Color(hex), c[1])
				if d < best_d:
					best_d = d
					best = c[0]
			var got := str(Characters.clean_outfit({"skin": k}, team)["skin"])
			if got != Characters.SKIN_TWINS[k] or (team == "demon" and got != best):
				near_ok = false
				bad.append("%s -> %s (nearest %s)" % [k, got, best])
		check(near_ok, "%s: a hidden outfit colour, saved or sent, becomes its nearest kept card %s" % [team, bad])
		check(Characters.options("skin", team).any(func(o): return o[0] == "rainbow"), "%s Skin tab has the cycling rainbow" % team)
	var demon_ids: Array = Characters.options("skin", "demon").map(func(o): return o[0])
	check(["pale", "peach", "tan", "bronze", "brown", "dark", "ghost", "ember"].all(func(i): return i in demon_ids)
			and not "ember" in Characters.options("skin", "angel").map(func(o): return o[0]),
		"demons have the Fair -> Dark flesh tones, Ghostly white and the Ember glow")
	check(Characters.clean_outfit({"skin": "a_colour_from_the_future"}, "demon")["skin"] == Characters.default_outfit("demon")["skin"]
			and Characters.clean_outfit({"skin": "rainbow"}, "angel")["skin"] == "rainbow",
		"an unknown skin (a newer game's) becomes the default, never an error; the rainbow is kept")
	check(Characters.skin_hex_of("rainbow") == SkinCycle.KEY and Characters.skin_hex_of("ember") == SkinCycle.KEY,
		"moving skins are built in SkinCycle.KEY")
	# gentle: no step between two frames (1/30 s) more than a just-noticeable difference, and it really moves
	var worst_step := 0.0
	for id in SkinCycle.CYCLES:
		var t := 0.0
		while t < SkinCycle.PERIOD:
			worst_step = maxf(worst_step, SkinCycle.delta_e(SkinCycle.colour(id, t), SkinCycle.colour(id, t + 1.0 / 30.0)))
			t += 0.25
	var far := SkinCycle.delta_e(SkinCycle.colour("rainbow", 0.0), SkinCycle.colour("rainbow", SkinCycle.PERIOD / 2.0))
	check(worst_step < 1.0 and far > 40.0, "moving skins fade slowly: at most %.2f CIEDE2000 a frame, %.0f across half the rainbow" % [worst_step, far])
	# a body in the rainbow: its skin's materials are driven, and a hidden body (a disguised demon's) is left alone
	var o := Characters.default_outfit("angel")
	o["skin"] = "rainbow"
	var b: Node3D = Characters.build("angel", o, 1.0)
	var cov := SkinCycle.covers(b)
	var node = b.get_node_or_null("SkinCycle")
	get_root().add_child(b)
	b.visible = false
	var before: Array = node.drive.map(func(d): return d[0].get_shader_parameter(d[1]) if d[0] is ShaderMaterial else null) if node else []
	node._now.clear()
	node._frame = -1
	node._process(0.0)
	var after: Array = node.drive.map(func(d): return d[0].get_shader_parameter(d[1]) if d[0] is ShaderMaterial else null) if node else []
	check(node != null and cov > 0 and str(before) == str(after) and node.get_children().is_empty(),
		"a rainbow body's skin is driven (%d driven), adds no nodes, and a hidden one isn't touched" % cov)
	b.free()
