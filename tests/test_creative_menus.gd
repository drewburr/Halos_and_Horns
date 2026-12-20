# Ted's Running Edits List, note 27 (Dec 18/20): the Creative menu overhaul and the notes that came with it.
#   godot --headless -s res://tests/test_creative_menus.gd
# The palette A to Z with its variants folded into one row (and a search listing them one by one), the grouped
# Kind / effect pickers, the top bar's drawers, names over effects on or off, padlocks over what a lock stops,
# curbs' pull tabs, the flickering street light as an option with a speed, water's flow, and dropping props.
extends SceneTree

const MapData = preload("res://scripts/map_data.gd")
const MapFx = preload("res://scripts/map_fx.gd")
const PropLib = preload("res://scripts/prop_library.gd")
const GroundBlock = preload("res://scripts/ground_block.gd")
const CreativeMenus = preload("res://scripts/creative_menus.gd")

var main: Node
var failures := 0


func _initialize() -> void:
	seed(20261220)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		failures += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func _run() -> void:
	await frames(5)
	# ---- the menus as data ----
	var names := ["Cabin log 10", "barrel", "Cabin log 2", "★ Anvil", "Crate"]
	names.sort_custom(CreativeMenus.before)
	check(names == ["★ Anvil", "barrel", "Cabin log 2", "Cabin log 10", "Crate"], "A to Z ignores case and the ★ mark and puts numbers in order %s" % [names])
	var rows: Array = CreativeMenus.rows([["Hellish Blacksmith", "building:hell_blacksmith"], ["Tavern", "model:medieval/building_tavern_blue"],
			["Blacksmith", "model:medieval/building_blacksmith_blue"], ["Heavenly Blacksmith", "building:holy_blacksmith"], ["Anvil", "prop:anvil"]])
	check(rows.map(func(r): return r["label"]) == ["Anvil", "Blacksmith", "Tavern"], "a category's rows are A to Z, the three blacksmiths one row %s" % [rows.map(func(r): return r["label"])])
	var smith: Dictionary = rows[1]
	check(smith.get("family", false) and smith["members"].map(func(m): return m[0]) == ["Blacksmith", "Heavenly Blacksmith", "Hellish Blacksmith"],
			"...whose fly-out lists plain, Heavenly, Hellish %s" % [smith.get("members", [])])
	var lone: Array = CreativeMenus.rows([["Heavenly Blacksmith", "building:holy_blacksmith"], ["Anvil", "prop:anvil"]])
	check(lone.all(func(r): return not r.get("family", false)), "...and a variant alone in a category is a plain row")
	var gnames := {}
	for k in GroundBlock.KINDS:
		gnames[k] = GroundBlock.KINDS[k]
	var gg: Array = CreativeMenus.picker_groups(CreativeMenus.GROUND_GROUPS, gnames)
	check(not gg.any(func(g): return g[0] == "More") and gg.reduce(func(a, g): return a + g[1].size(), 0) == GroundBlock.KINDS.size(),
			"every ground block kind is in one group of the Kind list (none left under More)")
	var fnames := {}
	for k in MapFx.KINDS:
		fnames[k] = str(k)
	var fg: Array = CreativeMenus.picker_groups(CreativeMenus.EFFECT_GROUPS, fnames)
	check(not fg.any(func(g): return g[0] == "More"), "...and every effect kind in one group of the effect list %s" % [fg.filter(func(g): return g[0] == "More")])

	# ---- in the editor ----
	main.open_editor()
	await frames(5)
	var ed = main.editor
	check(ed != null, "Creative opens")
	if ed == null:
		quit(1)
		return
	# the palette
	var fam: Array = []
	for f in ed._palette_families:
		if "Blacksmith" in (f[0] as Button).text:
			fam = f
	check(not fam.is_empty() and fam[2].size() == 3 and (fam[0] as Button).visible, "the palette shows the blacksmiths as one row (%s)" % [fam[0].text if not fam.is_empty() else "none"])
	var smiths: Array = ed._palette_buttons.filter(func(e): return "blacksmith" in e[4])
	check(smiths.size() >= 3 and smiths.all(func(e): return e[5] != "variant" or not e[0].visible), "...its variants tucked away at rest")
	if not fam.is_empty():
		ed.open_flyout(fam[0], fam[2])
		var col: VBoxContainer = ed._flyout.get_child(0)
		check(ed._flyout.visible and col.get_child_count() == 3 and "Heavenly" in (col.get_child(1) as Button).text, "...and opens a fly-out with the three of them")
		ed.close_flyout()
		check(not ed._flyout.visible, "...which shuts again")
	ed._filter_palette("blacksmith")
	var found: Array = ed._palette_buttons.filter(func(e): return e[0].visible).map(func(e): return e[4])
	check(found.has("building:holy_blacksmith") and found.has("building:hell_blacksmith") and found.has("model:medieval/building_blacksmith_blue")
			and not ed._palette_families.any(func(f): return f[0].visible), "a search lists every variant on its own %s" % [found])
	ed._filter_palette("")
	check(not fam.is_empty() and fam[0].visible and not ed._palette_buttons.any(func(e): return e[5] == "variant" and e[0].visible), "...and clearing it folds them back")
	check(not ed._palette_buttons.any(func(e): return e[4] == "model:city/streetlight_flicker"), "the flickering street light is no longer its own palette piece")
	var sect: Array = ed._palette_sections.filter(func(s): return s[2] == "Special structures")
	if not sect.is_empty():
		var labels: Array = (sect[0][1] as Control).get_children().filter(func(c): return c is Button and c.visible).map(func(c): return c.text.strip_edges())
		var sorted := labels.duplicate()
		sorted.sort_custom(CreativeMenus.before)
		check(labels == sorted, "Special structures are A to Z %s" % [labels])
	# the top bar's drawers
	ed.open_drawer("File")
	check(ed.drawer_open(), "the top bar's File drawer opens")
	ed._close_drawers()
	check(not ed.drawer_open(), "...and shuts")
	# names over effects
	var e1: int = ed.place("effect", Vector3(6, 1, 6))
	var e2: int = ed.place("effect", Vector3(9, 1, 6))
	ed.select(e1)
	ed.set_effect_names(false)
	var tag1: Label3D = ed.nodes[e1].find_child("Tag", true, false)
	var tag2: Label3D = ed.nodes[e2].find_child("Tag", true, false)
	check(tag1 != null and tag2 != null and tag1.visible and not tag2.visible, "names over effects off: only the selected one's shows")
	ed.set_effect_names(true)
	check(tag2 != null and tag2.visible, "...on: every effect's shows")
	ed.set_effect_names(false)
	ed._fx_kind.pick("fireflies")
	check(ed.map["pieces"][e1]["kind"] == "fireflies" and ed._fx_kind.group_of("fireflies") == "Nature", "an effect's kind comes from the grouped list (%s)" % ed.map["pieces"][e1]["kind"])
	# the ground block's Kind, in groups
	var gi: int = ed.place("ground", Vector3(-10, 0, -10))
	ed.select(gi)
	ed._kind_pick.pick("border_wall")
	check(int(ed.map["pieces"][gi].get("look", 0)) == GroundBlock.KINDS.keys().find("border_wall") and ed._kind_pick.group_of("border_wall") == "World borders",
			"a ground block's Kind comes from the grouped list (World borders > %s)" % GroundBlock.KINDS["border_wall"])
	# padlocks over what a lock stops
	ed.toggle_locked()
	check(ed._lock_covers.size() >= 2 and ed._lock_covers.all(func(c): return c.visible), "locked: a padlock box over the position / turn / size block and the move buttons (%d)" % ed._lock_covers.size())
	ed.toggle_locked()
	check(not ed._lock_covers.any(func(c): return c.visible), "...gone when unlocked")
	# curbs' pull tabs
	var ci: int = ed.place("building:curb", Vector3(20, 0, 0))
	ed.select(ci)
	var tabs: Array = ed._tabs()
	check(tabs.size() == 4 and tabs.filter(func(t): return t[0] == 4).size() == 2 and tabs.filter(func(t): return t[0] == 5).size() == 2, "a curb has green and blue pull tabs (%d)" % tabs.size())
	var box0: AABB = ed._local_box(ed.nodes[ci])
	var left0: float = ed.nodes[ci].position.x + box0.position.x
	var right0: float = ed.nodes[ci].position.x + box0.end.x
	ed.pull_tab(4, 1)
	ed.drag_update(Vector3(right0 + 2.0, 30, 0), Vector3.DOWN, Vector2.ZERO)
	ed._end_drag(true)
	var cp: Dictionary = ed.map["pieces"][ci]
	var box1: AABB = ed._local_box(ed.nodes[ci])
	var left1: float = ed.nodes[ci].position.x + box1.position.x
	var right1: float = ed.nodes[ci].position.x + box1.end.x
	check(MapData.vec(cp.get("size", [1, 1, 1])).x > 1.2 and absf(left1 - left0) < 0.05 and right1 > right0 + 1.0,
			"pulling its green tab stretches it that way, the other end staying put (%.2f..%.2f -> %.2f..%.2f)" % [left0, right0, left1, right1])
	# the street light: flickering is an option, with a speed
	var si: int = ed.place("model:city/streetlight", Vector3(0, 0, 20))
	ed.select(si)
	check(ed._rows["street_flicker"].visible, "a street light has a Flickering option")
	ed.set_street_flicker(true)
	check(ed.map["pieces"][si]["model"] == "city/streetlight_flicker", "...which makes it the flickering one")
	ed.set_value(si, "flicker", 4)
	check(int(MapData.clean({"pieces": [ed.map["pieces"][si]]})["pieces"][0].get("flicker", 0)) == 4, "...its speed is kept in the map")
	ed.set_street_flicker(false)
	check(ed.map["pieces"][si]["model"] == "city/streetlight", "...and unticking it makes it steady again")
	var old: Dictionary = MapData.clean({"pieces": [{"type": "model", "model": "city/streetlight_flicker", "pos": [1, 0, 1]}]})
	check(old["pieces"][0]["model"] == "city/streetlight_flicker" and not old["pieces"][0].has("flicker"), "an old map's flickering street light loads as the flickering option, at its old speed")
	# water's flow
	var wi: int = ed.place("water", Vector3(0, 0, -20))
	ed.select(wi)
	check(ed._rows.has("water_flow") and ed._rows["water_flow"].visible, "water has a Flow slider")
	ed.set_value(wi, "flow", 7)
	var wc: Dictionary = MapData.clean({"pieces": [ed.map["pieces"][wi], {"type": "water", "pos": [0, 0, 0], "flow": 99}, {"type": "water", "pos": [0, 0, 0]}]})
	check(int(wc["pieces"][0]["flow"]) == 7 and int(wc["pieces"][1]["flow"]) == 10 and not wc["pieces"][2].has("flow"), "...kept in the map, 10 at most, and still water stays as it was")
	# mid-air props and gravity
	ed._arm("prop:crate")
	ed.lift_placing(1)
	ed.lift_placing(1)
	check(is_equal_approx(ed.place_lift, 2.0 * ed.grid), "PageUp while placing lifts the piece off the ground (%.2f m)" % ed.place_lift)
	ed._arm("prop:barrel")
	check(ed.place_lift == 0.0, "...and a new piece starts on the ground again")
	ed.placing = ""
	var a: int = ed.place("prop:crate", Vector3(-20, 0, 20))
	var b: int = ed.place("prop:crate", Vector3(-20, 0, 20))
	ed.set_value(a, "pos", Vector3(-20, 4, 20))
	ed.set_value(b, "pos", Vector3(-20, 9, 20))
	ed.select(b)
	ed.members = [a]
	ed._sync_inspector()
	check(ed._rows["buttons2"].get_node("Drop").visible, "two props selected: the Drop (gravity) button shows")
	await frames(2)
	ed.settle_selected()
	var ya: float = ed.map["pieces"][a]["pos"][1]
	var yb: float = ed.map["pieces"][b]["pos"][1]
	var h: float = PropLib.height(PropLib.scaled("crate", 1.0, 0))
	check(ya < 0.3 and ya > -0.3, "Drop lets the lower crate fall to the ground (y %.2f)" % ya)
	check(absf(yb - ya - h) < 0.05, "...and the upper one lands on it (%.2f above, a crate is %.2f tall)" % [yb - ya, h])
	ed.undo()
	check(is_equal_approx(ed.map["pieces"][a]["pos"][1], 4.0) and is_equal_approx(ed.map["pieces"][b]["pos"][1], 9.0), "...and one Ctrl+Z hangs them both back up")
	ed.select(si)
	check(not ed._rows["buttons2"].get_node("Drop").visible, "...no Drop button for a street light")

	print("\n%s: %d failure(s)" % ["FAILED" if failures else "ALL PASS", failures])
	quit(1 if failures else 0)
