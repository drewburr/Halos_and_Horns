# The Infernal Dragon's fire breath (dragon_breath.gd; Ted, Dec 16):
#   godot --headless -s res://tests/test_breath.gd
# Any demon wearing his head breathes in the colour of the flame he wears, never anyone else; the breath never shows on a
# disguised or invisible player, or on a hidden body, and with no player round it only in the Wardrobe's preview; it
# starts only once his jaw is open and his wait has run out, and stops when his jaw shuts. Nothing in it is networked.
extends SceneTree

const Characters = preload("res://scripts/characters.gd")
const DragonBreath = preload("res://scripts/dragon_breath.gd")

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		failures += 1


func set_of(t: String, role: String) -> Dictionary:
	for e in Characters.matching_sets(role):
		if Characters.body_piece(str(e[1]["head"])) == t:
			return (e[1] as Dictionary).duplicate()
	return {}


# A stand-in player: the fields the breath reads (as the aura's), in the "snow_walker" group.
func walker() -> Node3D:
	var s := GDScript.new()
	s.source_code = "extends Node3D\nvar possessed_type := \"\"\nvar form := \"\"\nvar vanish_time := 0.0\nvar _vanished := false\n"
	s.reload()
	var w: Node3D = s.new()
	w.add_to_group("snow_walker")
	return w


func _run() -> void:
	var dragon := set_of("InfernalDragon", "demon")
	check(not dragon.is_empty(), "the Infernal Dragon has a matching set")
	# ---- who breathes ----
	var body := Characters.build("demon", dragon, 1.7)
	var br = body.get_node_or_null("DragonBreath")
	check(br != null, "Characters.build gives the Infernal Dragon his breath")
	check(br != null and br.color.is_equal_approx(Characters.trail_color("demon", dragon)), "in the colour of the flame he wears")
	var blue := dragon.duplicate()
	blue["trail"] = "blue"
	var body_b := Characters.build("demon", blue, 1.7)
	check(body_b.get_node("DragonBreath").color.is_equal_approx(Color("#4aa8ff")), "a blue-flame dragon breathes blue")
	body_b.free()
	var golem := Characters.build("demon", set_of("MagmaGolem", "demon"), 1.7)
	check(golem.get_node_or_null("DragonBreath") == null, "no other demon breathes fire")
	golem.free()
	var bare := Node3D.new()
	DragonBreath.dress(bare, dragon, "angel")
	check(bare.get_node_or_null("DragonBreath") == null, "and no angel")
	bare.free()
	check(not FileAccess.get_file_as_string("res://scripts/dragon_breath.gd").contains("@rpc"), "nothing in it is sent")
	# ---- on a player ----
	var w = walker()
	root.add_child(w)
	w.add_child(body)
	var mouth := Node.new()
	mouth.set_script(_mouth_script())
	mouth.name = "Mouth"
	var old := body.get_node_or_null("Mouth")
	if old != null:
		old.free()
	body.add_child(mouth)
	await process_frame
	await process_frame
	var sprites := body.find_child("Sprites", true, false) as MultiMeshInstance3D
	var sp_ok := false
	for s in body.find_children("Sprites", "MultiMeshInstance3D", true, false):
		if s.get_parent() is BoneAttachment3D and (s.get_parent() as BoneAttachment3D).bone_name == "head":
			sprites = s
			sp_ok = true
	check(sp_ok, "the jet hangs on his head bone")
	check(sprites.material_override is ShaderMaterial and sprites.multimesh.use_custom_data and not sprites.multimesh.use_colors,
			"one MultiMesh (custom data only) and its own material")
	br.step(0.016)
	check(sprites.visible, "it shows on a player in body form")
	w.possessed_type = "crate"
	br.step(0.016)
	check(not sprites.visible, "never while the player is disguised as a prop")
	w.possessed_type = ""
	w.form = "barrel"
	br.step(0.016)
	check(not sprites.visible, "never while a remote copy is in prop form")
	w.form = ""
	w.vanish_time = 4.0
	br.step(0.016)
	check(not sprites.visible, "never while the player is invisible")
	w.vanish_time = 0.0
	w._vanished = true
	br.step(0.016)
	check(not sprites.visible, "never while a remote player has vanished")
	w._vanished = false
	body.visible = false
	br.step(0.016)
	check(not sprites.visible, "never on a hidden body")
	body.visible = true
	br.step(0.016)
	check(sprites.visible, "back once the player is themselves again")
	# ---- when ----
	var mat := sprites.material_override as ShaderMaterial
	mouth.mouth = 0.0
	for i in 60 * 25:
		br.step(1.0 / 60.0)
	check(float(mat.get_shader_parameter("off_t")) >= 0.0, "with his jaw shut he never breathes, however long he waits")
	mouth.mouth = 0.9
	br.step(1.0 / 60.0)
	check(float(mat.get_shader_parameter("off_t")) < 0.0 and float(mat.get_shader_parameter("on_t")) < 0.1,
			"his wait run out, an open jaw starts one")
	for i in 30:
		br.step(1.0 / 60.0)
	mouth.mouth = 0.1
	br.step(1.0 / 60.0)
	check(float(mat.get_shader_parameter("off_t")) >= 0.0, "his jaw shutting stops it")
	mouth.mouth = 0.9
	for i in 60:
		br.step(1.0 / 60.0)
	check(float(mat.get_shader_parameter("off_t")) >= 0.0, "and the next waits its turn")
	w.possessed_type = "crate"
	br.step(0.016)
	check(float(mat.get_shader_parameter("off_t")) >= 0.0, "disguised, nothing is breathing either")
	w.free()
	# ---- no player round it ----
	var lone := Characters.build("demon", dragon, 1.7)
	root.add_child(lone)
	await process_frame
	await process_frame
	var br2 = lone.get_node("DragonBreath")
	br2.step(0.016)
	var sp2 := lone.find_children("Sprites", "MultiMeshInstance3D", true, false).filter(func(s): return s.get_parent() is BoneAttachment3D)
	check(not sp2.is_empty() and not (sp2[0] as Node3D).visible, "not on a body with no player and no Wardrobe round it")
	var stage := Node3D.new()
	stage.set_meta("set_aura_stage", true)
	root.add_child(stage)
	lone.reparent(stage)
	await process_frame
	br2.step(0.016)
	check((sp2[0] as Node3D).visible, "in the Wardrobe's preview it shows")
	stage.free()
	print("%d failure(s)" % failures)
	quit(1 if failures > 0 else 0)


func _mouth_script() -> GDScript:
	var s := GDScript.new()
	s.source_code = "extends Node\nvar mouth := 0.0\n"
	s.reload()
	return s
