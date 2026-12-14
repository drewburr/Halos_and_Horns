# Earned looks (Ted, Dec 13, v0.13.0): XP from online rounds fills levels, each level gives a voucher, a voucher shows
# three things you don't own and you keep one. This file is the numbers, the XP maths, the quests and the saved
# progress; unlocks.gd says what there is to own; voucher_panel.gd is what the player sees.
#
# Who counts (Ted: "I'm not really keen on people being able to just edit their own sets of skins"):
#   - The HOST counts everyone's XP (net_game.gd, the lines marked "(unlocks)") and sends each player only their own
#     award after the round, by a reliable rpc to that player alone. A player's own game never adds XP by itself: the
#     only way in is apply_award(), called with what the host sent (or, on the host, what it worked out for itself).
#   - XP only counts in an online round with at least MIN_PLAYERS real players (no bots exist online; no solo round,
#     no practice, no test round from Creative).
#   - Quests are tracked from the events in those awards only, so they follow the host's count too.
#   - The progress file is sealed: AES-256 (CBC) with a key made from a random secret kept beside it and this PC's id,
#     plus an HMAC over it all. A file that fails its check (edited, copied from another PC, its secret gone) is a
#     fresh start.
# Being honest: with no server of our own, a modified game can still cheat (a hacked host can award itself anything,
# and anyone who reads this code can rebuild the key on their own PC). This keeps out casual editing of a save file,
# not a determined cheat. A cheat only changes what that cheater wears.
extends RefCounted

# ---------------- the numbers (all first guesses: Ted, "every number is a first guess") ----------------
const MIN_PLAYERS := 3              # real players in the round for any XP
const ROUND_XP := 100               # a full round, present all of it
const FULL_ROUND_SECONDS := 150.0   # a round this long or longer pays the whole ROUND_XP (a 40 s round pays less)
const MIN_SHARE := 0.1              # present for less than this share of the round: nothing
const WIN_XP := 50                  # on the winning side at the end (pro-rated like the round, and by its length)
const CATCH_XP := 25                # each demon you redeemed
const CATCH_CAP := 6                # catches paid per round at most
const AWARD_MAX := 1000             # an award bigger than this is cut down (a bad host)
const DAILY_QUEST_XP := 120
const WEEKLY_QUEST_XP := 500
const DAILY_QUESTS := 3
const WEEKLY_QUESTS := 3
# What a level costs: LEVEL_XP_FIRST, then LEVEL_XP_STEP more for each thing you've unlocked past your starting
# looks (vouchers not yet spent count too), up to LEVEL_XP_MAX. About 130 XP a round on average: the first unlock
# after ~3 rounds; at the top about one an evening (~30 rounds of ~4.5 minutes, plus the day's quests).
const LEVEL_XP_FIRST := 350
const LEVEL_XP_STEP := 150
const LEVEL_XP_MAX := 3600

# Quests: [id, text (%d = how many), event counted, daily count, weekly count]. Picked from the date (UTC), so everyone
# has the same ones today and this week.
const QUESTS := [
	["rounds", "Play %d online rounds", "round", 3, 15],
	["angel_rounds", "Play %d rounds as an angel", "angel", 2, 8],
	["demon_rounds", "Play %d rounds as a demon", "demon", 2, 8],
	["catches", "Redeem %d demons", "catches", 2, 10],
	["survive", "Survive %d rounds as a demon", "survived", 1, 5],
	["wins", "Win %d rounds", "won", 2, 10],
]

const FILE := "user://progress.dat"
const SECRET_FILE := "user://progress.key"
const MAGIC := "HHP1"

static var _data := {}
static var _loaded := false
static var _memory := false          # headless and tool runs: nothing read or written (Ted's real progress untouched)
static var path_override := ""       # tests: seal to this file instead
static var secret_override := PackedByteArray()   # tests: this secret instead of the one on disk


# ---------------- XP maths (the host's side) ----------------

# Does this round pay XP at all? (`players`: real players in it when it started)
static func round_counts(players: int, test_round: bool, solo_round: bool) -> bool:
	return players >= MIN_PLAYERS and not test_round and not solo_round


# One player's award for a round. `share` the part of the round they were in (0..1), `seconds` how long it ran,
# `role` the team they started it on, `survived` a demon at the end, never caught.
static func round_award(share: float, seconds: float, won: bool, catches: int, role: String, survived: bool) -> Dictionary:
	share = clampf(share, 0.0, 1.0)
	if share < MIN_SHARE:
		return {}
	var length := clampf(seconds / FULL_ROUND_SECONDS, 0.0, 1.0)
	var why := []
	var base := roundi(ROUND_XP * share * length)
	why.append(["Round", base] if share > 0.95 else ["Round (%d%% of it)" % roundi(share * 100.0), base])
	if won:
		why.append(["Win", roundi(WIN_XP * share * length)])   # (a 20 s round pays a sliver of it too)
	var c := mini(maxi(catches, 0), CATCH_CAP)
	if c > 0:
		why.append(["%d catch%s" % [c, "" if c == 1 else "es"], c * CATCH_XP])
	var xp := 0
	for w in why:
		xp += int(w[1])
	return {"v": 1, "xp": xp, "why": why,
			"ev": {"round": 1, "angel": int(role == "angel"), "demon": int(role == "demon"), "catches": c,
					"survived": int(survived), "won": int(won)}}


# What a level costs, `owned_extra` things owned past the starting looks.
static func level_cost(owned_extra: int) -> int:
	return mini(LEVEL_XP_MAX, LEVEL_XP_FIRST + LEVEL_XP_STEP * maxi(owned_extra, 0))


# ---------------- quests ----------------

static func today() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)


static func this_week(day := -1) -> int:
	return int(floor(((today() if day < 0 else day) + 3) / 7.0))   # (weeks from Monday: 1 Jan 1970 was a Thursday)


# The quests for a day or a week: [[id, text, event, need], ...]. The same for everyone (seeded from the date).
static func quests(weekly: bool, when := -1) -> Array:
	var n := (this_week() if weekly else today()) if when < 0 else when
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(("week" if weekly else "day") + str(n))
	var pool := range(QUESTS.size())
	var out := []
	for i in (WEEKLY_QUESTS if weekly else DAILY_QUESTS):
		var k: int = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		var q: Array = QUESTS[k]
		var need: int = q[4] if weekly else q[3]
		out.append([q[0], (q[1] % need).replace(" 1 rounds", " 1 round").replace(" 1 demons", " 1 demon"), q[2], need])
	return out


# ---------------- the progress itself ----------------

static func data() -> Dictionary:
	if not _loaded:
		_load()
	return _data


static func fresh() -> Dictionary:
	return {"v": 1, "xp": 0, "total_xp": 0, "level": 0, "vouchers": 0, "offer": [], "owned": [], "home": {},
			"start": 0, "codes": [], "qday": -1, "qd": {}, "qd_done": [], "qweek": -1, "qw": {}, "qw_done": []}


# Start over in memory (tests; and the headless and tool runs never touch the file at all).
static func reset_memory() -> void:
	_data = fresh()
	_loaded = true
	_memory = true


static func _load() -> void:
	_loaded = true
	_memory = path_override == "" and (DisplayServer.get_name() == "headless" or _tool_run())
	_data = fresh()
	if _memory:
		return
	var p := _path()
	if not FileAccess.file_exists(p):
		return
	var got := unseal(FileAccess.get_file_as_bytes(p), _secret())
	if got.is_empty():
		push_warning("Progress: the saved progress failed its check, so it starts fresh.")
		return
	_data = got


static func save() -> void:
	if _memory or not _loaded:
		return
	var f := FileAccess.open(_path(), FileAccess.WRITE)
	if f:
		f.store_buffer(seal(_data, _secret()))
		f.close()


static func _path() -> String:
	return path_override if path_override != "" else FILE


static func _tool_run() -> bool:
	var a := OS.get_cmdline_args()
	return ("-s" in a or "--script" in a) and not OS.has_feature("template")


# This install's own random secret (made once, kept beside the progress).
static func _secret() -> PackedByteArray:
	if not secret_override.is_empty():
		return secret_override
	if FileAccess.file_exists(SECRET_FILE):
		var b := FileAccess.get_file_as_bytes(SECRET_FILE)
		if b.size() == 32:
			return b
	var s := Crypto.new().generate_random_bytes(32)
	var f := FileAccess.open(SECRET_FILE, FileAccess.WRITE)
	if f:
		f.store_buffer(s)
		f.close()
	return s


static func _keys(secret: PackedByteArray) -> Array:
	var base := secret.duplicate()
	base.append_array(("|" + OS.get_unique_id() + "|halos-and-horns-progress").to_utf8_buffer())
	var enc := base.duplicate()
	enc.append_array("enc".to_utf8_buffer())
	var mac := base.duplicate()
	mac.append_array("mac".to_utf8_buffer())
	return [_sha(enc), _sha(mac)]


static func _sha(b: PackedByteArray) -> PackedByteArray:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(b)
	return h.finish()


# The progress as sealed bytes: MAGIC, a random IV, AES-256-CBC of the JSON (PKCS#7 padded), an HMAC-SHA256 of it all.
static func seal(d: Dictionary, secret: PackedByteArray) -> PackedByteArray:
	var keys := _keys(secret)
	var plain := JSON.stringify(d).to_utf8_buffer()
	var pad := 16 - plain.size() % 16
	for i in pad:
		plain.append(pad)
	var iv := Crypto.new().generate_random_bytes(16)
	var aes := AESContext.new()
	aes.start(AESContext.MODE_CBC_ENCRYPT, keys[0], iv)
	var ct := aes.update(plain)
	aes.finish()
	var out := MAGIC.to_ascii_buffer()
	out.append_array(iv)
	out.append_array(ct)
	out.append_array(Crypto.new().hmac_digest(HashingContext.HASH_SHA256, keys[1], out))
	return out


# The progress from sealed bytes, or {} when anything about it is wrong.
static func unseal(b: PackedByteArray, secret: PackedByteArray) -> Dictionary:
	if b.size() < 4 + 16 + 16 + 32 or b.slice(0, 4).get_string_from_ascii() != MAGIC or (b.size() - 52) % 16 != 0:
		return {}
	var keys := _keys(secret)
	var body := b.slice(0, b.size() - 32)
	if not Crypto.new().constant_time_compare(Crypto.new().hmac_digest(HashingContext.HASH_SHA256, keys[1], body), b.slice(b.size() - 32)):
		return {}
	var aes := AESContext.new()
	aes.start(AESContext.MODE_CBC_DECRYPT, keys[0], b.slice(4, 20))
	var plain := aes.update(b.slice(20, b.size() - 32))
	aes.finish()
	var pad := plain[plain.size() - 1] if plain.size() > 0 else 0
	if pad < 1 or pad > 16:
		return {}
	var parsed = JSON.parse_string(plain.slice(0, plain.size() - pad).get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY or int(parsed.get("v", 0)) != 1:
		return {}
	var d := fresh()
	for k in d:   # (only the keys we know, each its own type)
		if not parsed.has(k):
			continue
		var v = parsed[k]
		if typeof(d[k]) == TYPE_INT and typeof(v) in [TYPE_INT, TYPE_FLOAT]:
			d[k] = int(v)
		elif typeof(v) == typeof(d[k]):
			d[k] = v
	return d


# ---------------- applying what the host sent ----------------

# An award from the host (net_game.s_award, or the host's own). Adds the XP, counts the quests, turns full levels into
# vouchers, saves. Returns what to show: {"xp", "lines": [[text, xp]...], "vouchers_new"}; {} for nothing.
static func apply_award(a, owned_extra: int) -> Dictionary:
	if typeof(a) != TYPE_DICTIONARY or int(a.get("v", 0)) != 1:
		return {}
	var d := data()
	var lines := []
	var xp := 0
	if typeof(a.get("why")) == TYPE_ARRAY:
		for w in a["why"]:
			if typeof(w) == TYPE_ARRAY and w.size() == 2:
				lines.append([str(w[0]).substr(0, 40), clampi(int(w[1]), 0, AWARD_MAX)])
	xp = clampi(int(a.get("xp", 0)), 0, AWARD_MAX)
	var ev = a.get("ev", {})
	if typeof(ev) == TYPE_DICTIONARY:
		for q in _count_quests(ev):
			lines.append(["Quest: " + q[0], q[1]])
			xp += int(q[1])
	var before := int(d["vouchers"])
	add_xp(xp, owned_extra)
	save()
	return {"xp": xp, "lines": lines, "vouchers_new": int(d["vouchers"]) - before}


# XP in, levels out (each a voucher). Only apply_award calls this in the game.
static func add_xp(xp: int, owned_extra: int) -> void:
	var d := data()
	d["xp"] = int(d["xp"]) + maxi(xp, 0)
	d["total_xp"] = int(d["total_xp"]) + maxi(xp, 0)
	while int(d["xp"]) >= level_cost(owned_extra + int(d["vouchers"])):
		d["xp"] = int(d["xp"]) - level_cost(owned_extra + int(d["vouchers"]))
		d["level"] = int(d["level"]) + 1
		d["vouchers"] = int(d["vouchers"]) + 1


# Counts the round's events toward today's and this week's quests; returns the ones just finished: [[text, xp]...].
static func _count_quests(ev: Dictionary) -> Array:
	var d := data()
	if int(d["qday"]) != today():
		d["qday"] = today()
		d["qd"] = {}
		d["qd_done"] = []
	if int(d["qweek"]) != this_week():
		d["qweek"] = this_week()
		d["qw"] = {}
		d["qw_done"] = []
	var done := []
	for pair in [[false, "qd", "qd_done", DAILY_QUEST_XP], [true, "qw", "qw_done", WEEKLY_QUEST_XP]]:
		for q in quests(pair[0]):
			var n := clampi(int(ev.get(q[2], 0)), 0, CATCH_CAP)
			if n <= 0 or q[0] in d[pair[2]]:
				continue
			d[pair[1]][q[0]] = int(d[pair[1]].get(q[0], 0)) + n
			if int(d[pair[1]][q[0]]) >= int(q[3]):
				d[pair[2]].append(q[0])
				done.append([q[1], pair[3]])
	return done


# Today's or this week's quests with how far along you are: [[text, have, need, done], ...].
static func quest_status(weekly: bool) -> Array:
	var d := data()
	var current := int(d["qweek"] if weekly else d["qday"]) == (this_week() if weekly else today())
	var counts: Dictionary = (d["qw"] if weekly else d["qd"]) if current else {}
	var finished: Array = (d["qw_done"] if weekly else d["qd_done"]) if current else []
	var out := []
	for q in quests(weekly):
		out.append([q[1], mini(int(counts.get(q[0], 0)), int(q[3])), q[3], q[0] in finished])
	return out
