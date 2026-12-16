# Plays out many players' vouchers with loot_table.gd's real roll, next to a plain random roll (each slot on its own,
# no memory, no pity, no nudge: how crafting felt in other games), and prints what a player would feel:
#   godot --headless -s res://tools/sim_vouchers.gd -- [--players=1000] [--vouchers=300] [--seed=1] [--out=<file.md>]
#       [--weights=55,27,12,5,1] [--bias=3] [--pity=10] [--xp=500]   (try other numbers without changing the game's)
# Each simulated player starts with two random starter sets a team and, from each voucher, keeps something new if there
# is anything new (the rarest of those), else the rarest. XP per hour for the "hours" column: ROUND_XP + half of WIN_XP
# a round, ROUNDS_PER_HOUR rounds (a first guess, like everything here).
extends SceneTree

const Unlocks = preload("res://scripts/unlocks.gd")
const LT = preload("res://scripts/loot_table.gd")
const Progress = preload("res://scripts/progress.gd")

const ROUNDS_PER_HOUR := 6.0
const CHECKPOINTS := [10, 25, 50, 100, 200, 300]

var args := {"players": "1000", "vouchers": "300", "seed": "1", "out": "", "weights": "", "bias": "", "pity": "", "xp": ""}
var xp_per_voucher := float(Progress.LEVEL_XP)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			args[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	if args["weights"] != "":
		LT.weights = Array(args["weights"].split(",")).map(func(x): return float(x))
	if args["bias"] != "":
		LT.new_bias = float(args["bias"])
	if args["pity"] != "":
		LT.pity_after = int(args["pity"])
	if args["xp"] != "":
		xp_per_voucher = float(args["xp"])
	var ids: Array = Unlocks.every_item().map(func(i): return str(i["id"]))
	var players := int(args["players"])
	var vouchers := int(args["vouchers"])
	var t0 := Time.get_ticks_msec()
	var ours := _run(ids, players, vouchers, true)
	var plain := _run(ids, players, vouchers, false)
	var report := _report(ids, players, vouchers, ours, plain, (Time.get_ticks_msec() - t0) / 1000.0)
	print(report)
	if args["out"] != "":
		var f := FileAccess.open(args["out"], FileAccess.WRITE)
		f.store_string(report)
	quit()


func _starters(rng: RandomNumberGenerator) -> Dictionary:
	var owned := {}
	for role in ["angel", "demon"]:
		var sets: Array = Unlocks.STARTERS[role].duplicate()
		for k in 2:
			var s: String = sets.pop_at(rng.randi_range(0, sets.size() - 1))
			for id in Unlocks.starter_items(role, s):
				owned[id] = true
	return owned


func _plain_roll(by_tier: Array, rng: RandomNumberGenerator) -> Array:
	var out := []
	for slot in 3:
		var t := LT._roll_tier(rng)
		while by_tier[t].is_empty():
			t = (t + 1) % by_tier.size()
		out.append(by_tier[t][rng.randi_range(0, by_tier[t].size() - 1)])
	return out


func _run(ids: Array, players: int, vouchers: int, ours: bool) -> Dictionary:
	var by_tier := []
	for t in LT.TIER_NAMES.size():
		by_tier.append(ids.filter(func(i): return LT.tier_of(i) == t))
	var s := {"vouchers": 0, "any_owned": 0, "all_owned": 0, "same_twice": 0, "repeat_next": 0, "streak3": 0,
			"tier_shown": [0, 0, 0, 0, 0], "kept_new": 0, "dry_max": 0, "dry_sum": 0.0,
			"unique_at": {}, "tier_done_at": {}, "all_leg": []}
	for c in CHECKPOINTS:
		s["unique_at"][c] = 0.0
		s["tier_done_at"][c] = [0.0, 0.0, 0.0, 0.0, 0.0]
	var rng := RandomNumberGenerator.new()
	rng.seed = int(args["seed"]) * 7919 + (1 if ours else 2)
	var legend: Array = by_tier[4]
	for p in players:
		var owned := _starters(rng)
		var start := owned.size()
		var recent := []
		var dry := 0
		var dry_here := 0
		var dry_worst := 0
		var history := []   # last 4 vouchers' ids
		var got_all_leg := -1
		for v in vouchers:
			var offer: Array = LT.roll(ids, owned, recent, dry, rng) if ours else _plain_roll(by_tier, rng)
			s["vouchers"] += 1
			var own_n := offer.filter(func(i): return owned.has(i)).size()
			if own_n > 0:
				s["any_owned"] += 1
			if own_n == offer.size():
				s["all_owned"] += 1
			var u := {}
			for i in offer:
				u[i] = true
			if u.size() < offer.size():
				s["same_twice"] += 1
			if not history.is_empty() and offer.any(func(i): return i in history[history.size() - 1]):
				s["repeat_next"] += 1
			# Ted's Witch It moment: one thing turning up in 3 of the last 4 rolls
			var window := history.slice(maxi(0, history.size() - 3)) + [offer]
			for i in u:
				if window.filter(func(o): return i in o).size() >= 3:
					s["streak3"] += 1
					break
			history.append(offer)
			if history.size() > 4:
				history.pop_front()
			var rare := false
			for i in offer:
				var t := LT.tier_of(i)
				s["tier_shown"][t] += 1
				rare = rare or t >= LT.RARE
			dry_here = 0 if rare else dry_here + 1
			dry_worst = maxi(dry_worst, dry_here)
			if ours:
				LT.remember(recent, offer)
				dry = LT.next_dry(dry, offer)
			var news := offer.filter(func(i): return not owned.has(i))
			var pool := news if not news.is_empty() else offer
			var keep: String = pool[0]
			for i in pool:
				if LT.tier_of(i) > LT.tier_of(keep):
					keep = i
			if not owned.has(keep):
				s["kept_new"] += 1
			owned[keep] = true
			if ours:
				LT.remember(recent, [keep])
			if got_all_leg < 0 and legend.all(func(i): return owned.has(i)):
				got_all_leg = v + 1
			if (v + 1) in CHECKPOINTS:
				s["unique_at"][v + 1] += owned.size() - start
				for t in 5:
					var have: int = by_tier[t].filter(func(i): return owned.has(i)).size()
					s["tier_done_at"][v + 1][t] += float(have) / maxf(1.0, by_tier[t].size())
		s["dry_max"] = maxi(s["dry_max"], dry_worst)
		s["dry_sum"] += dry_worst
		s["all_leg"].append(got_all_leg if got_all_leg > 0 else 999999)
	s["all_leg"].sort()
	return s


func _pct(n, d) -> String:
	return "%.1f%%" % (100.0 * float(n) / maxf(1.0, float(d)))


func _report(ids: Array, players: int, vouchers: int, a: Dictionary, b: Dictionary, secs: float) -> String:
	var per_hour := (Progress.ROUND_XP + Progress.WIN_XP / 2.0) * ROUNDS_PER_HOUR / xp_per_voucher
	var counts := [0, 0, 0, 0, 0]
	for i in ids:
		counts[LT.tier_of(i)] += 1
	var L := []
	L.append("# Voucher simulation: %d players x %d vouchers each (%.0f s)" % [players, vouchers, secs])
	L.append("")
	L.append("Tiers: " + ", ".join(range(5).map(func(t): return "%s %d items (weight %s)" % [LT.TIER_NAMES[t], counts[t], LT.weights[t]])))
	L.append("Pity after %d, memory %d ids, new things x%.1f. A voucher costs %d XP: about %.1f vouchers an hour of play." % [LT.pity_after, LT.RECENT_MAX, LT.new_bias, xp_per_voucher, per_hour])
	L.append("")
	L.append("| What a player sees | Ours | Plain random |")
	L.append("|---|---|---|")
	L.append("| Same thing twice in one voucher | %s | %s |" % [_pct(a["same_twice"], a["vouchers"]), _pct(b["same_twice"], b["vouchers"])])
	L.append("| Something from the previous voucher again | %s | %s |" % [_pct(a["repeat_next"], a["vouchers"]), _pct(b["repeat_next"], b["vouchers"])])
	L.append("| One thing in 3 of the last 4 vouchers | %s | %s |" % [_pct(a["streak3"], a["vouchers"]), _pct(b["streak3"], b["vouchers"])])
	L.append("| At least one of the three already owned | %s | %s |" % [_pct(a["any_owned"], a["vouchers"]), _pct(b["any_owned"], b["vouchers"])])
	L.append("| All three already owned (nothing new to take) | %s | %s |" % [_pct(a["all_owned"], a["vouchers"]), _pct(b["all_owned"], b["vouchers"])])
	L.append("| Vouchers where something new was kept | %s | %s |" % [_pct(a["kept_new"], a["vouchers"]), _pct(b["kept_new"], b["vouchers"])])
	L.append("| Longest run without Rare+ (average player / worst) | %.1f / %d | %.1f / %d |" % [a["dry_sum"] / players, a["dry_max"], b["dry_sum"] / players, b["dry_max"]])
	var tot_a := float(a["vouchers"] * 3)
	var tot_b := float(b["vouchers"] * 3)
	for t in 5:
		L.append("| %s cards shown | %s | %s |" % [LT.TIER_NAMES[t], _pct(a["tier_shown"][t], tot_a), _pct(b["tier_shown"][t], tot_b)])
	L.append("")
	L.append("New things owned (past the starters) and share of each tier collected, average player:")
	L.append("")
	L.append("| Vouchers | ~Hours | Ours: new things | Ours: C / U / R / E / L | Plain: new things | Plain: C / U / R / E / L |")
	L.append("|---|---|---|---|---|---|")
	for c in CHECKPOINTS:
		if c > vouchers:
			continue
		var fa: Array = a["tier_done_at"][c].map(func(x): return "%d%%" % roundi(100.0 * x / players))
		var fb: Array = b["tier_done_at"][c].map(func(x): return "%d%%" % roundi(100.0 * x / players))
		L.append("| %d | %.0f | %.0f | %s | %.0f | %s |" % [c, c / per_hour, a["unique_at"][c] / players, " / ".join(fa), b["unique_at"][c] / players, " / ".join(fb)])
	L.append("")
	var med_a: int = a["all_leg"][players / 2]
	var med_b: int = b["all_leg"][players / 2]
	L.append("Every Legendary owned, median player: ours %s, plain %s." % [("%d vouchers (~%.0f h)" % [med_a, med_a / per_hour]) if med_a < 999999 else "not within %d vouchers" % vouchers,
			("%d vouchers (~%.0f h)" % [med_b, med_b / per_hour]) if med_b < 999999 else "not within %d vouchers" % vouchers])
	return "\n".join(L) + "\n"
