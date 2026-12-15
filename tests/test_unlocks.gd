# Earned looks (v0.13.0: scripts/progress.gd, scripts/unlocks.gd): the sealed progress file (a tampered or foreign
# one starts fresh), the XP maths (pro-rating, bonuses, the 3-player rule), the level curve, vouchers that never
# offer what you own, linked bodies that grant their three pieces and nothing else, tester codes (signed with a
# throwaway key made here: it verifies with its own public half, a tampered one or another key fails), fallbacks to
# owned pieces, quests from the date, and headless runs seeing everything unlocked. Dec 14: finished quests wait for a
# claim (paid once, kept past midnight), the quest panel's claim button, the round-end "No XP" line, an "all" code's flag
# surviving a reload, and the saved looks' daily backups (look_backups.gd).
#   godot --headless -s res://tests/test_unlocks.gd
extends SceneTree

const Characters = preload("res://scripts/characters.gd")
const SaraSet = preload("res://scripts/sara/sara_set.gd")
const Progress = preload("res://scripts/progress.gd")
const Unlocks = preload("res://scripts/unlocks.gd")
const LookBackups = preload("res://scripts/look_backups.gd")
const QuestPanel = preload("res://scripts/quest_panel.gd")

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		failures += 1


func _run() -> void:
	SaraSet.force_owned = false
	_headless()
	_sealing()
	_xp()
	_levels()
	_owned()
	_vouchers()
	_linked()
	_codes()
	_quests()
	_claims()
	_no_xp()
	await _panel()
	_backups()
	Unlocks.force_all = null
	print("test_unlocks: %d failure(s)" % failures)
	quit(1 if failures > 0 else 0)


func _headless() -> void:
	Unlocks.force_all = null
	check(Unlocks.all_unlocked(), "a headless run sees everything unlocked")
	var o := Characters.default_outfit("angel")
	check(Unlocks.owned_outfit(o, "angel") == o, "headless: an outfit passes through untouched")
	check(Characters.own_outfit(o, "angel") == Characters.clean_outfit(o, "angel"), "headless: own_outfit is clean_outfit as before")


func _sealing() -> void:
	var secret := Crypto.new().generate_random_bytes(32)
	var d := Progress.fresh()
	d["xp"] = 123
	d["owned"] = ["angel:crown:halo"]
	var b := Progress.seal(d, secret)
	var back := Progress.unseal(b, secret)
	check(int(back.get("xp", -1)) == 123 and back.get("owned") == ["angel:crown:halo"], "sealed progress opens with its secret")
	check(not b.slice(0, b.size()).get_string_from_ascii().contains("halo"), "nothing readable in the sealed file")
	var t := b.duplicate()
	t[30] = t[30] ^ 1
	check(Progress.unseal(t, secret).is_empty(), "one flipped bit: refused")
	check(Progress.unseal(b, Crypto.new().generate_random_bytes(32)).is_empty(), "another install's secret: refused")
	check(Progress.unseal(b.slice(0, b.size() - 5), secret).is_empty(), "cut short: refused")
	# through a file: a tampered file is a fresh start
	Progress.path_override = "user://test_unlocks_progress.dat"
	Progress.secret_override = secret
	Progress._loaded = false
	var live := Progress.data()
	live["xp"] = 77
	Progress.save()
	Progress._loaded = false
	check(int(Progress.data()["xp"]) == 77, "saved and read back from a file")
	Progress.data()["all_items"] = true
	Progress.save()
	Progress._loaded = false
	check(bool(Progress.data().get("all_items", false)), "an 'all' code's flag survives a reload (it was dropped before Dec 14)")
	Progress.save()
	Progress._loaded = false
	check(bool(Progress.data().get("all_items", false)), "...and the save after that")
	Progress.data()["all_items"] = false
	var raw := FileAccess.get_file_as_bytes(Progress.path_override)
	raw[raw.size() - 40] = raw[raw.size() - 40] ^ 0x20
	var f := FileAccess.open(Progress.path_override, FileAccess.WRITE)
	f.store_buffer(raw)
	f.close()
	Progress._loaded = false
	check(int(Progress.data()["xp"]) == 0 and Progress.data()["owned"].is_empty(), "an edited file: a fresh start")
	DirAccess.remove_absolute(Progress.path_override)
	Progress.path_override = ""
	Progress.secret_override = PackedByteArray()


func _xp() -> void:
	check(not Progress.round_counts(2, false, false), "two players: no XP")
	check(Progress.round_counts(3, false, false), "three players: XP")
	check(not Progress.round_counts(5, true, false) and not Progress.round_counts(5, false, true), "a Creative test round or a solo round: no XP")
	var a := Progress.round_award(1.0, 200.0, true, 2, "angel", false)
	check(int(a["xp"]) == Progress.ROUND_XP + Progress.WIN_XP + 2 * Progress.CATCH_XP, "full round, a win and 2 catches: %d XP" % int(a["xp"]))
	var h := Progress.round_award(0.5, 200.0, false, 0, "demon", false)
	check(int(h["xp"]) == roundi(Progress.ROUND_XP * 0.5), "half the round (a late joiner): half the round XP (%d)" % int(h["xp"]))
	var w := Progress.round_award(0.5, 200.0, true, 0, "demon", true)
	check(int(w["xp"]) == roundi(Progress.ROUND_XP * 0.5) + roundi(Progress.WIN_XP * 0.5), "the win bonus is pro-rated too")
	check(Progress.round_award(0.05, 200.0, true, 3, "angel", false).is_empty(), "present for 5%: nothing")
	var s := Progress.round_award(1.0, Progress.FULL_ROUND_SECONDS / 2.0, false, 0, "angel", false)
	check(int(s["xp"]) == Progress.ROUND_XP / 2, "a short round pays less")
	var c := Progress.round_award(1.0, 200.0, false, 50, "angel", false)
	check(int(c["xp"]) == Progress.ROUND_XP + Progress.CATCH_CAP * Progress.CATCH_XP, "catches are capped")
	check(int(w["ev"]["survived"]) == 1 and int(w["ev"]["demon"]) == 1 and not w["ev"].has("name"), "the award's events are the player's own only")
	Progress.reset_memory()
	var r := Progress.apply_award({"v": 1, "xp": 999999, "why": [["Round", 999999]], "ev": {}}, 0)
	check(int(r["xp"]) == Progress.AWARD_MAX, "an award too big is cut to AWARD_MAX")
	check(Progress.apply_award("junk", 0).is_empty() and Progress.apply_award({"v": 9}, 0).is_empty(), "junk awards are ignored")


func _levels() -> void:
	check(Progress.level_cost(0) == Progress.LEVEL_XP_FIRST, "the first level costs %d" % Progress.LEVEL_XP_FIRST)
	check(Progress.level_cost(5) > Progress.level_cost(1), "levels get slower as you own more")
	check(Progress.level_cost(1000) == Progress.LEVEL_XP_MAX, "and stop at %d" % Progress.LEVEL_XP_MAX)
	var rounds := ceili(float(Progress.LEVEL_XP_FIRST) / (Progress.ROUND_XP + Progress.WIN_XP / 2.0))
	check(rounds >= 2 and rounds <= 4, "the first unlock after about 3 average rounds (%d)" % rounds)
	Progress.reset_memory()
	Progress.add_xp(Progress.LEVEL_XP_FIRST + 10, 0)
	check(int(Progress.data()["vouchers"]) == 1 and int(Progress.data()["xp"]) == 10 and int(Progress.data()["level"]) == 1, "a full level is a voucher, the rest carries over")
	Progress.add_xp(Progress.level_cost(1) - 10, 0)
	check(int(Progress.data()["vouchers"]) == 2, "an unspent voucher counts toward the next level's cost")


func _owned() -> void:
	Unlocks.force_all = false
	Progress.reset_memory()
	Unlocks.ensure_started()
	var home: Dictionary = Progress.data()["home"]
	check(home.get("angel", "") in Unlocks.STARTERS["angel"] and home.get("demon", "") in Unlocks.STARTERS["demon"], "a fresh start has an angel and a demon starter set (%s, %s)" % [home.get("angel"), home.get("demon")])
	for role in ["angel", "demon"]:
		var ho := Unlocks.home_outfit(role)
		check(Unlocks.owned_outfit(ho, role) == ho, "%s: the starter set is owned whole (crown, blessing/flame, colour)" % role)
		var d := Characters.default_outfit(role)
		var w := Characters.own_outfit(d, role)
		check(Unlocks.look_owned(w, role) and w["head"] == ho["head"], "%s: the old default (%s) falls back to the starter set" % [role, d["head"]])
	var mix := Unlocks.home_outfit("angel")
	mix["crown"] = "halo_thorn" if mix["crown"] != "halo_thorn" else "halo_star"
	mix["trail"] = "storm_bolt"
	var keep := Unlocks.home_outfit("angel")
	check(Unlocks.owned_outfit(mix, "angel", keep)["trail"] == keep["trail"], "a blessing you don't own falls back")
	var all_items := Unlocks.every_item()
	var hers := [SaraSet.NAME] + SaraSet.TALL_BODY.values() + SaraSet.TALL_CROWN.values() + [SaraSet.CROWN, SaraSet.SKIN]
	check(not all_items.any(func(i): return hers.any(func(n): return str(n) != "" and str(i["id"]).ends_with(":" + str(n)))), "the owner-only set is never an item")
	var counts := {}
	for i in all_items:
		counts[i["kind"]] = counts.get(i["kind"], 0) + 1
	print("      items: %d (%s)" % [all_items.size(), ", ".join(counts.keys().map(func(k): return "%s %d" % [k, counts[k]]))])


func _vouchers() -> void:
	Unlocks.force_all = false
	Progress.reset_memory()
	Unlocks.ensure_started()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var bad := 0
	for n in 40:
		var offer := Unlocks.roll_offer(rng)
		if offer.size() != 3 or offer.any(func(i): return Unlocks.owns_id(i)) or offer.size() != _unique(offer):
			bad += 1
		Unlocks.grant([offer[0]], false)   # (own more each time)
	check(bad == 0, "40 vouchers: always 3 different things, none owned")
	Progress.data()["vouchers"] = 1
	var offer := Unlocks.voucher_offer()
	check(offer.size() == 3 and Unlocks.voucher_offer() == offer, "a voucher's choices stay the same until one is picked")
	var before: int = Progress.data()["owned"].size()
	check(not Unlocks.pick("angel:crown:not_offered"), "only an offered thing can be picked")
	check(Unlocks.pick(offer[1]["id"]) and Unlocks.owns_id(offer[1]["id"]) and Progress.data()["owned"].size() == before + 1 and int(Progress.data()["vouchers"]) == 0, "picking one grants it and spends the voucher")


func _unique(a: Array) -> int:
	var d := {}
	for x in a:
		d[x] = true
	return d.size()


func _linked() -> void:
	Unlocks.force_all = false
	Progress.reset_memory()
	Unlocks.ensure_started()
	var bodies := Unlocks.catalogue("demon").filter(func(i): return i["kind"] == "body")
	check(bodies.size() > 0, "demons have linked bodies (%d)" % bodies.size())
	check(not Unlocks.catalogue("demon").any(func(i): return i["kind"] in ["head", "upper", "lower"] and not Characters.TALL_FIGURE.has(i["value"])), "no single piece of a body of its own is an item")
	var k := "Krampus"
	var before: Array = Progress.data()["owned"].duplicate()
	check(not Unlocks.owns("demon", "head", k), "Krampus not owned to begin with")
	Unlocks.grant(["demon:body:" + k], false)
	check(Unlocks.owns("demon", "head", k) and Unlocks.owns("demon", "upper", k) and Unlocks.owns("demon", "lower", k), "the linked body grants head, upper and lower")
	check(Progress.data()["owned"].size() == before.size() + 1, "and nothing else")
	var crown := str(Characters.tall_info(k)[2])
	check(crown == "" or not Unlocks.owns("demon", "crown", crown), "its crown is not included (%s)" % crown)
	var o := Characters.default_outfit("demon")   # (Krampus whole, his crown)
	var w := Unlocks.owned_outfit(o, "demon")
	check(w["head"] == k and w["upper"] == k and w["lower"] == k and Unlocks.owns("demon", "crown", w["crown"]), "wearing him: his body, an owned crown")


func _codes() -> void:
	Unlocks.force_all = false
	Progress.reset_memory()
	Unlocks.ensure_started()
	var key := Crypto.new().generate_rsa(2048)   # (a throwaway key, made here and gone with this run)
	var pub := CryptoKey.new()
	pub.load_from_string(key.save_to_string(true), true)
	var ids := ["demon:crown:horns_four", "angel:skin:gold"]
	var text := Unlocks.payload("tester", ",".join(ids), "2026-12-13")
	var code := Unlocks.make_code(text, key)
	var r := Unlocks.read_code(code, pub)
	check(r.get("items", []) == ids and r.get("label") == "tester", "a code verifies with its key's public half")
	check(Unlocks.read_code(code).is_empty(), "the same code fails against the game's own key")
	var parts := code.split(".")
	var forged := Unlocks._b64url(text.replace("horns_four", "horns_ram").to_utf8_buffer()) + "." + parts[1]
	check(Unlocks.read_code(forged, pub).is_empty(), "a code with its items changed fails")
	var update := "Halos & Horns update\nversion 1.0.0\nfile x\nsha256 00\n"
	var upd := Unlocks.make_code(update, key)
	check(Unlocks.read_code(upd, pub).is_empty(), "a signed update statement never passes as a code")
	var res := Unlocks.redeem_code(" " + code.insert(40, "\n") + " ", pub)
	check(res[0] and Unlocks.owns_id(ids[0]) and Unlocks.owns_id(ids[1]), "redeemed: %s" % res[1])
	check(not Unlocks.redeem_code(code, pub)[0], "a code works once")
	var everything := Unlocks.make_code(Unlocks.payload("all", "all", "2026-12-13"), key)
	check(Unlocks.redeem_code(everything, pub)[0] and Unlocks.every_item().all(func(i): return Unlocks.owns_id(i["id"])), "an 'all' code unlocks everything")
	Unlocks._ids["angel:crown:_test_later"] = {"id": "angel:crown:_test_later", "role": "angel", "kind": "crown", "value": "_test_later", "label": "Later"}
	check(Unlocks.owns_id("angel:crown:_test_later"), "an 'all' code also owns things added in later updates")
	Unlocks._ids.erase("angel:crown:_test_later")
	Progress.data().erase("all_items")   # (as an "all" code redeemed before v0.13.1 left it)
	check(Unlocks.redeem_code(everything, pub)[0] and bool(Progress.data().get("all_items", false)), "re-pasting an old 'all' code turns on 'everything, later too'")
	check(not Unlocks.redeem_code(everything, pub)[0], "after that it says already used")
	Progress.data()["vouchers"] = 1
	Progress.data()["offer"] = []
	check(Unlocks.voucher_offer().is_empty(), "owning everything: a voucher has nothing to offer (and isn't spent)")


# Dec 14 (Ted: "the player can just click a verification button... and then they'll get whatever the reward is").
func _claims() -> void:
	Progress.reset_memory()
	var ev := {"round": 1, "angel": 1, "demon": 1, "catches": 6, "survived": 1, "won": 1}
	for n in 20:
		Progress.apply_award({"v": 1, "xp": 0, "why": [], "ev": ev}, 0)
	check(Progress.claimable() == Progress.DAILY_QUESTS + Progress.WEEKLY_QUESTS, "every finished quest waits for its claim (%d)" % Progress.claimable())
	var q: Array = Progress.quest_status(false)[0]
	check(Progress.claim(q[5], 0) == Progress.DAILY_QUEST_XP and int(Progress.data()["total_xp"]) == Progress.DAILY_QUEST_XP, "claiming a daily pays %d XP" % Progress.DAILY_QUEST_XP)
	check(Progress.claim(q[5], 0) == 0 and int(Progress.data()["total_xp"]) == Progress.DAILY_QUEST_XP, "...once")
	check(Progress.quest_status(false)[0][4], "...and it shows as claimed")
	var w: Array = Progress.quest_status(true)[0]
	check(Progress.claim(w[5], 0) == Progress.WEEKLY_QUEST_XP, "claiming a weekly pays %d XP" % Progress.WEEKLY_QUEST_XP)
	check(Progress.claim("d:not_a_quest", 0) == 0 and Progress.claim("late:nothing", 0) == 0 and Progress.claim("junk", 0) == 0, "nothing else can be claimed")
	Progress.reset_memory()
	check(Progress.claim("d:" + str(Progress.quests(false)[0][0]), 0) == 0, "an unfinished quest can't be claimed")
	# midnight comes before the claim: it's kept, not lost
	for n in 20:
		Progress.apply_award({"v": 1, "xp": 0, "why": [], "ev": ev}, 0)
	Progress.data()["qday"] = Progress.today() - 1
	Progress.data()["qd_done"] = Progress.quests(false, Progress.today() - 1).map(func(x): return x[0])
	Progress.data()["qd_claimed"] = []
	var late := Progress.late_quests()
	check(late.size() == Progress.DAILY_QUESTS and Progress.quest_status(false).all(func(x): return not x[3]), "yesterday's unclaimed quests wait under 'Finished earlier'; today's start over")
	check(Progress.claim(late[0][2], 0) == Progress.DAILY_QUEST_XP and Progress.late_quests().size() == Progress.DAILY_QUESTS - 1, "a late one claims once")
	# a file saved before claiming existed: its finished quests were already paid
	var secret := Crypto.new().generate_random_bytes(32)
	var old := Progress.fresh()
	for k in ["qd_claimed", "qw_claimed", "late", "all_items"]:
		old.erase(k)
	old["qday"] = Progress.today()
	old["qd_done"] = [Progress.quests(false)[0][0]]
	var back := Progress.unseal(Progress.seal(old, secret), secret)
	check(back["qd_claimed"] == back["qd_done"] and not back["qd_done"].is_empty(), "an older save's finished quests count as claimed (no double pay)")


func _no_xp() -> void:
	check(Progress.no_xp_note(2, false, false).contains("1 more person"), "2 players: the round-end line asks for 1 more person (%s)" % Progress.no_xp_note(2, false, false))
	check(Progress.no_xp_note(1, false, true).contains("2 more people"), "alone: 2 more people")
	check(Progress.no_xp_note(3, false, false) == "" and Progress.no_xp_note(5, true, false) == "", "a paying round or a Creative test round: no line")


# The quest panel (main menu and lobby): a finished quest's Claim button pays it.
func _panel() -> void:
	Unlocks.force_all = false
	Progress.reset_memory()
	Unlocks.ensure_started()
	var p := QuestPanel.new()
	root.add_child(p)
	await process_frame
	await process_frame
	check(p.visible and _find(p, "Claim").is_empty(), "the panel shows with nothing to claim yet")
	for n in 20:
		Progress.apply_award({"v": 1, "xp": 0, "why": [], "ev": {"round": 1, "angel": 1, "demon": 1, "catches": 6, "survived": 1, "won": 1}}, 0)
	p.refresh()
	await process_frame
	var buttons := _find(p, "Claim")
	check(buttons.size() == Progress.DAILY_QUESTS + Progress.WEEKLY_QUESTS, "a Claim button for each finished quest (%d)" % buttons.size())
	(buttons[0] as Button).pressed.emit()
	await process_frame
	await process_frame
	check(int(Progress.data()["total_xp"]) == Progress.DAILY_QUEST_XP and _find(p, "Claim").size() == buttons.size() - 1, "pressing Claim pays it and the button goes")
	Progress.data()["vouchers"] = 1
	p.refresh()
	await process_frame
	check(not _find(p, "Voucher").is_empty(), "a voucher shows as 'Voucher ready'")
	p.queue_free()


func _find(n: Node, what: String) -> Array:
	var out := []
	for c in n.get_children():
		if c is Button and c.name.begins_with(what) and c.is_inside_tree() and not c.is_queued_for_deletion():
			out.append(c)
		out += _find(c, what)
	return out


# Saved looks (Ted, Dec 14: "I lost my Saved looks"): daily backups, kept as saved, restored beside yours.
func _backups() -> void:
	LookBackups.dir_override = "user://test_unlocks_backups"
	for n in LookBackups._files():
		DirAccess.remove_absolute(LookBackups.dir().path_join(n))
	var a := {"name": "Look 1", "team": "angel", "outfit": {"head": "NotASkinAnyMore", "upper": "AngelNovice", "lower": "AngelNovice", "crown": "halo", "trail": "holy_light", "skin": "natural"}}
	var b := {"name": "Look 2", "team": "demon", "outfit": Characters.default_outfit("demon")}
	var day := 86400.0
	var t0 := Time.get_unix_time_from_system() - 20 * day
	LookBackups.keep([a, b], t0)
	var l := LookBackups.list()
	check(l.size() == 1 and int(l[0]["count"]) == 2, "a day's backup is made (%s)" % str(l))
	LookBackups.keep([a], t0 + 60)
	check(int(LookBackups.list()[0]["count"]) == 2, "a delete never shrinks that day's backup")
	var c := {"name": "Look 3", "team": "angel", "outfit": Characters.default_outfit("angel")}
	LookBackups.keep([a, c], t0 + 120)
	check(int(LookBackups.list()[0]["count"]) == 3, "a look added that day goes in too")
	for i in range(1, 14):
		LookBackups.keep([a, b, c], t0 + i * day)
	check(LookBackups.list().size() == LookBackups.KEEP, "only the newest %d days are kept" % LookBackups.KEEP)
	LookBackups.keep([], t0 + 15 * day)
	check(LookBackups.list().size() == LookBackups.KEEP and LookBackups.list()[0]["day"] != "", "no looks: nothing written")
	var r := LookBackups.restore(LookBackups.list()[0]["path"], [b])
	check(int(r[1]) == 2 and r[0].size() == 3 and r[0][0] == b, "restoring adds the missing looks beside yours (%d)" % int(r[1]))
	check(r[0].any(func(x): return x["outfit"].get("head") == "NotASkinAnyMore"), "a look with a piece the game doesn't know is kept as saved")
	check(int(LookBackups.restore(LookBackups.list()[0]["path"], r[0])[1]) == 0, "restoring again adds nothing")
	var names := {}
	for x in r[0]:
		names[x["name"]] = true
	check(names.size() == r[0].size(), "restored looks get names of their own")
	check(Characters.own_outfit(a["outfit"], "angel")["head"] != "NotASkinAnyMore", "...and it's worn with a stand-in for the unknown piece")
	for n in LookBackups._files():
		DirAccess.remove_absolute(LookBackups.dir().path_join(n))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(LookBackups.dir()))
	LookBackups.dir_override = ""


func _quests() -> void:
	var a := Progress.quests(false, 20000)
	check(a == Progress.quests(false, 20000) and a.size() == Progress.DAILY_QUESTS, "a day's quests are the same for everyone")
	check(_unique(a.map(func(q): return q[0])) == a.size(), "no quest twice in a day")
	check(Progress.quests(true, 3000).size() == Progress.WEEKLY_QUESTS, "a week has %d quests" % Progress.WEEKLY_QUESTS)
	Progress.reset_memory()
	var ev := {"round": 1, "angel": 1, "demon": 1, "catches": 6, "survived": 1, "won": 1}
	var got := []
	var paid := 0
	for n in 20:
		var r := Progress.apply_award({"v": 1, "xp": 0, "why": [], "ev": ev}, 0)
		got += r["quests"]
		paid += int(r["xp"])
	check(got.size() == Progress.DAILY_QUESTS + Progress.WEEKLY_QUESTS, "every quest finishes once (%d), from host events only" % got.size())
	check(Progress.quest_status(false).all(func(q): return q[3]), "today's quests show as done")
	check(paid == 0 and int(Progress.data()["total_xp"]) == 0, "a finished quest pays nothing until it's claimed")
