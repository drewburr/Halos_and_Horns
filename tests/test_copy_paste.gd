# Creative's Ctrl+D (duplicate: carried, then placed) and Ctrl+C / Ctrl+V (kept, pasted later or in another map).
#   godot --headless -s res://tests/test_copy_paste.gd
extends SceneTree

const MapData = preload("res://scripts/map_data.gd")

var main: Node
var ed
var failures := 0


func _initialize() -> void:
	seed(20261221)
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


func key(k: int, ctrl := false) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.ctrl_pressed = ctrl
	ev.pressed = true
	ed._key(ev)


func count() -> int:
	return ed.map["pieces"].size()


func _run() -> void:
	await frames(5)
	main.open_editor()
	await frames(5)
	ed = main.editor
	ed.enter(MapData.clean({"name": "One", "pieces": []}))
	key(KEY_V, true)
	check(ed.placing == "", "nothing copied yet: Ctrl+V does nothing")
	var a: int = ed.place("prop:barrel", Vector3(2, 0, 2))
	var b: int = ed.place("prop:barrel", Vector3(3, 0, 2))
	ed.placing = ""
	ed.select(a)
	ed.set_locked(true)
	var had := count()
	# duplicate
	key(KEY_D, true)
	check(ed.placing == "copy" and count() == had, "Ctrl+D picks up a see-through copy, nothing placed yet")
	ed._put_copy(Vector3(6, 0, 6))
	check(count() == had + 1 and ed.placing == "", "...and one click places it")
	check(not ed.piece(ed.selected).get("locked", false) and ed.piece(ed.selected)["id"] != ed.piece(a)["id"], "...unlocked, with an id of its own")
	key(KEY_V, true)
	check(ed.placing == "", "a duplicate isn't kept for Ctrl+V")
	ed.flying = true
	key(KEY_D, true)
	check(ed.placing == "", "flying down and to the right (Ctrl + D) duplicates nothing")
	ed.flying = false
	# copy, then paste elsewhere
	ed.select(a)
	ed.members = [b]
	key(KEY_C, true)
	check(ed.placing == "" and ed.selected == a, "Ctrl+C keeps the two without picking anything up")
	ed.select(-1)
	had = count()
	key(KEY_V, true)
	check(ed.placing == "copy" and count() == had, "Ctrl+V carries them, with nothing selected")
	ed._put_copy(Vector3(-5, 0, -5))
	check(count() == had + 2, "...and a click puts both down")
	var p1: Vector3 = MapData.vec(ed.piece(ed.selected)["pos"])
	var p2: Vector3 = MapData.vec(ed.piece(ed.members[0])["pos"])
	check((p2 - p1).is_equal_approx(Vector3(1, 0, 0)), "...standing as they stood (%s)" % (p2 - p1))
	key(KEY_V, true)
	key(KEY_ESCAPE)
	check(ed.placing == "" and count() == had + 2, "Esc lets a paste go")
	key(KEY_V, true)
	check(ed.placing == "copy", "...and it can still be pasted again")
	ed._put_copy(Vector3(-8, 0, -8))
	ed.undo()
	check(count() == had + 2, "one Ctrl+Z takes a paste back")
	# another map
	ed.sleep()
	ed.enter(MapData.clean({"name": "Two", "pieces": []}))
	had = count()
	key(KEY_V, true)
	ed._put_copy(Vector3(1, 0, 1))
	check(count() == had + 2 and ed.piece(ed.selected).get("prop", "") == "barrel", "it can be pasted into another map")
	var ids := {}
	for q in ed.map["pieces"].slice(had):
		ids[q["id"]] = true
	check(ids.size() == 2, "every piece has an id of its own")
	ed.select(ed.selected)
	var words: Array = ed.shortcuts().map(func(s): return s[0])
	check("Ctrl-D" in words and "Ctrl-C / V" in words, "the hint bar names the keys")
	print("%d failure(s)" % failures)
	quit(1 if failures > 0 else 0)
