# Foam and walk-through clouds (Dec 21: foam_bank.gd, cloud_bank.gd, ground_block.gd SOFT). Run:
#   godot --headless --fixed-fps 60 -s res://tests/test_foam_cloud.gd
# Everyone and everything goes through them; what a map may hold of them, saved and loaded; the same on every machine and
# at every graphics quality (a cloud is a hiding place); what Creative does with them; the foam under the waterfalls.
extends SceneTree

const GroundBlock = preload("res://scripts/ground_block.gd")
const CloudBank = preload("res://scripts/cloud_bank.gd")
const FoamBank = preload("res://scripts/foam_bank.gd")
const Graphics = preload("res://scripts/graphics.gd")
const MapData = preload("res://scripts/map_data.gd")
const PropLib = preload("res://scripts/prop_library.gd")
const HB = preload("res://scripts/hollow_buildings.gd")
const Drape = preload("res://scripts/drape.gd")
const Terrain = preload("res://scripts/terrain.gd")
const ORG := Vector3(300, 0, 300)   # (a floor of its own, well off the map)

var main: Node
var player: CharacterBody3D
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


func _slab(at: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	(cs.shape as BoxShape3D).size = size
	body.add_child(cs)
	main.world_root.add_child(body)
	body.global_position = at
	return body


func _role(r: String, form := "") -> void:
	if player.possessed_type != "":
		player.unpossess()
	if player.role != r:
		main.role = r
		player.set_role(r)
	player.frozen = false
	if form != "":
		player.global_position = ORG + Vector3(0, 30, 0)
		player.force_possess(form)


# Walk across (along z) from 5 m short of the middle: how far, and the slowest on the way.
func _cross(n := 110) -> Array:
	player.test_input = {}
	player.global_position = ORG + Vector3(0, 0.05, 5.0)
	player.velocity = Vector3.ZERO
	await frames(3)
	var slowest := INF
	var last := player.global_position.z
	for i in n:
		player.frozen = false
		player.pivot.rotation.y = wrapf(-player.rotation.y, -PI, PI)
		player.test_input = {"dir": Vector2(0, -1)}
		await frames(1)
		if i > 20:
			slowest = minf(slowest, (last - player.global_position.z) * 60.0)
		last = player.global_position.z
	player.test_input = {}
	return [5.0 - (player.global_position.z - ORG.z), slowest]


func _look(kind: String) -> int:
	return GroundBlock.KINDS.keys().find(kind)


func _piece(kind: String, size: Array, extra := {}) -> Dictionary:
	var p := {"type": "ground", "look": _look(kind), "size": size, "pos": [0, 0, 0]}
	p.merge(extra)
	return p


# Everything that decides what a node looks like, as text.
func _print_of(n: Node) -> String:
	var out := []
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		out.append(["" if "@" in mi.name else String(mi.name), mi.transform, mi.visibility_range_end])
		if mi.mesh is ArrayMesh:
			for s in mi.mesh.get_surface_count():
				out.append(var_to_bytes(mi.mesh.surface_get_arrays(s)).hex_encode().md5_text())
		elif mi.mesh is BoxMesh:
			out.append((mi.mesh as BoxMesh).size)
		var m := mi.material_override as ShaderMaterial
		out.append(m.shader.code.md5_text())
		for u: Dictionary in m.shader.get_shader_uniform_list():
			var v = m.get_shader_parameter(u["name"])
			out.append([u["name"], _picture(v) if v is ImageTexture3D else v])
	return str(out)


func _picture(t: ImageTexture3D) -> String:
	var all := PackedByteArray()
	for i in t.get_data():
		all.append_array(i.get_data())
	return all.hex_encode().md5_text()


func _run() -> void:
	await frames(5)
	# ---- what a map may hold ----
	var m := MapData.clean({"pieces": [
		_piece("cloud_storm", [90, 30, 40], {"color": "#ffd0d0", "rot": [0, 30, 0], "id": "c1"}), _piece("cloud_white", [2, 0.3, 11]),
		_piece("foam_suds", [80, 3, 50]), _piece("grass", [80, 3, 50])]})
	var ps: Array = m["pieces"].filter(func(p): return p["type"] == "ground")
	check(ps.size() == 4 and ps[0]["size"] == [20.0, 4.0, 6.0] and ps[1]["size"] == [2.0, 0.6, 11.0], "a cloud is held to its limits (%s, %s)" % [ps[0]["size"], ps[1]["size"]])
	check(ps[2]["size"] == [24.0, 0.6, 12.0] and ps[3]["size"] == [80.0, 3.0, 50.0], "...and foam to its own; other ground is as it was (%s, %s)" % [ps[2]["size"], ps[3]["size"]])
	check(ps[0]["color"] == "#ffd0d0" and ps[0]["rot"] == [0.0, 30.0, 0.0] and GroundBlock.kind_of(ps[0]) == "cloud_storm", "its look, colour and turn are kept")
	var again := MapData.from_text(MapData.to_text(m))
	var ground := func(d: Dictionary) -> String: return JSON.stringify(d["pieces"].filter(func(p): return p["type"] == "ground"))
	check(ground.call(again) == ground.call(m), "saved and loaded, the same pieces")
	var many := []
	for i in 20:
		many.append(_piece(CloudBank.KINDS[i % 3], [6, 2, 3], {"id": "k%d" % i}))
		many.append(_piece("foam_falls", [2, 0.2, 1], {"id": "f%d" % i}))
	var cut: Array = MapData.clean({"pieces": many})["pieces"]
	check(MapData.clouds_in(cut) == CloudBank.MAX_PER_MAP and cut.filter(func(p): return GroundBlock.kind_of(p) == "foam_falls").size() == 20,
			"a map holds %d clouds at most, the first ones, and any foam (%d)" % [CloudBank.MAX_PER_MAP, MapData.clouds_in(cut)])
	check(GroundBlock.KINDS.keys().slice(_look("edge_hellfire") + 1, _look("edge_hellfire") + 6) == GroundBlock.SOFT, "the new kinds are at the end: old maps keep theirs")

	# ---- the same everywhere ----
	var q0: int = Graphics.quality
	var prints := {}
	for kind: String in GroundBlock.SOFT:
		for q in 3:
			for round in 2:   # (made afresh, whatever this run has made before; and never from the game's shared random numbers)
				Graphics.quality = q
				GroundBlock._edge_cache.clear()
				CloudBank._puffs = null
				FoamBank._mats.clear()
				seed(round * 77 + 5)
				var want := randi()
				seed(round * 77 + 5)
				var n := GroundBlock.make(kind, Vector3(7.3, 0.4 if kind.begins_with("foam") else 2.2, 2.6))
				if randi() != want:
					prints["%s used the shared random numbers" % kind] = true
				prints["%s|%d|%d" % [kind, q, round]] = _print_of(n)
				if kind.begins_with("foam"):
					prints["%s|mound|%d|%d" % [kind, q, round]] = var_to_bytes((n.get_child(1) as MeshInstance3D).mesh.surface_get_arrays(0)).hex_encode().md5_text()
				n.free()
	Graphics.quality = q0
	GroundBlock._edge_cache.clear()
	check(GroundBlock.SOFT.all(func(k): return range(3).all(func(q): return prints["%s|%d|0" % [k, q]] == prints["%s|%d|1" % [k, q]])), "made twice, foam and clouds come out the same to the last corner")
	check(CloudBank.KINDS.all(func(k): return prints[k + "|0|0"] == prints[k + "|1|0"] and prints[k + "|1|0"] == prints[k + "|2|0"]),
			"a cloud is the very same thing on Low, Medium and High: nobody sees into it better by turning graphics down")
	check(["foam_falls", "foam_suds"].all(func(k): return prints[k + "|mound|0|0"] == prints[k + "|mound|2|0"]), "...and foam is the same heap")
	check(not prints.keys().any(func(k): return "shared" in k), "...without touching the game's shared random numbers")
	check(not "TIME" in CloudBank.CODE, "a cloud stands still (its shader never asks the time)")
	check(FoamBank.material("foam_suds|solid|0|ffffff").get_shader_parameter("moving") == 0.0 and FoamBank.material("foam_suds|solid|1|ffffff").get_shader_parameter("moving") == 1.0, "...so does foam on Low")
	for code: String in [CloudBank.CODE, FoamBank.SOLID, FoamBank.FILM]:
		check(not "instance uniform" in code, "no per-instance shader values")
	var far := GroundBlock.make("cloud_white", Vector3(1.2, 0.6, 1.2))
	check((far.get_node("Cloud") as Node).has_meta("keep_far"), "a cloud never fades out far off")
	far.free()

	# ---- through them ----
	main.start_practice()
	main.role = "demon"
	main.start_round()
	main.rescue_off = true
	player = main.player
	await frames(5)
	_slab(ORG - Vector3(0, 0.5, 0), Vector3(80, 1, 80))
	await frames(3)
	_role("demon")
	var free_speed: float = (await _cross())[1]
	for kind: String in GroundBlock.SOFT:
		var n := GroundBlock.make(kind, Vector3(8, 0.6 if kind.begins_with("foam") else 3.0, 4))
		main.world_root.add_child(n)
		n.global_position = ORG
		await frames(2)
		var bad := []
		for who: Array in [["angel", ""], ["demon", ""], ["demon", "crate"]]:
			_role(who[0], who[1])
			var got: Array = await _cross(130)
			if got[0] < 6.0 or (who == ["demon", ""] and got[1] < free_speed * 0.95):
				bad.append("%s %.1f m at %.1f" % [who, got[0], got[1]])
		_role("demon")
		player.test_input = {}
		player.global_position = ORG + Vector3(0, 5.0, 0)
		player.velocity = Vector3.ZERO
		await frames(120)
		if player.global_position.y > ORG.y + 0.1:
			bad.append("stood on it (%.2f)" % player.global_position.y)
		check(bad.is_empty(), "%s: angels, demons and a disguise go straight through, at full speed, and nobody stands on it %s" % [kind, bad])
		# whatever a ray, a sweep or a loose thing might hit
		var hit := root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ORG + Vector3(0.3, 0.3, 6), ORG + Vector3(0.3, 0.3, -6), 0x7fffffff, [player.get_rid()]))
		check(hit.is_empty(), "...nor does any ray meet it (bots, minions and the camera go by those) %s" % [hit.get("collider")])
		var ended := []
		var p = load("res://scripts/projectile.gd").new()
		p.velocity = Vector3(0, 0, -30)
		p.gravity = 0.0
		p.on_impact = func(at: Vector3) -> void: ended.append(at - ORG)
		main.world_root.add_child(p)
		p.global_position = ORG + Vector3(2, 0.4, 5)
		var wall := _slab(ORG + Vector3(2, 1.5, -8), Vector3(6, 3, 0.4))
		await frames(60)
		wall.queue_free()
		check(ended.size() == 1 and ended[0].z < -7.0, "...a blessing flies on through (%s)" % [ended])
		main._spawn_prop("barrel", ORG + Vector3(-2, 4.0, 0), Vector3.ZERO)
		var b: Node3D = main.props[main.props.size() - 1]
		await frames(2)
		main.knock_prop(b.get_meta("prop_index"), Vector3(0, 0, -0.5) * PropLib.shove_mass("barrel"))
		await frames(200)
		check(b.global_position.y < 0.6, "...a knocked prop falls through it to the ground (y %.2f)" % b.global_position.y)
		b.global_position.y -= 60.0
		n.queue_free()
		await frames(2)

	# ---- names over it ----
	var RP = load("res://scripts/remote_player.gd").new()
	root.add_child(RP)
	check(RP._nameplate.outline_render_priority > 0 and RP._nameplate.render_priority > RP._nameplate.outline_render_priority, "names are drawn over a cloud, wherever it is")
	RP.queue_free()
	var cam := root.get_camera_3d()
	var bank := GroundBlock.make("cloud_white", Vector3(12, 2.4, 3))
	main.world_root.add_child(bank)
	bank.global_position = cam.global_position + Vector3(-5.5, -1.0, 0)   # (the camera in its end)
	var cl: MeshInstance3D = bank.get_node("Cloud")
	cl._process(0.0)
	var counts := (cl.global_transform * cl.get_aabb().get_center()).distance_to(cam.global_position) - cl.sorting_offset
	check(counts < 0.05, "from inside, a cloud is drawn after everything see-through round you (counts as %.2f m off)" % counts)
	bank.global_position = cam.global_position + Vector3(0, -1.0, -10)
	cl._process(0.0)
	counts = (cl.global_transform * cl.get_aabb().get_center()).distance_to(cam.global_position) - cl.sorting_offset
	check(absf(counts - 8.5) < 0.1, "...and from outside it counts from its near side (%.2f m, wanted 8.5)" % counts)
	bank.queue_free()

	# ---- on hills ----
	var hills: Dictionary = Terrain.generate("highlands", 28.0, 5)
	var hc := GroundBlock.make("cloud_white", Vector3(14, 2.4, 4))
	var flat_size: Vector3 = ((hc.get_node("Cloud") as MeshInstance3D).mesh as BoxMesh).size
	Drape.ground(hc, Transform3D(Basis(), Vector3(6, 0, 4)), hills)
	var hm := (hc.get_node("Cloud") as MeshInstance3D)
	check((hm.mesh as BoxMesh).size.y > flat_size.y and hm.material_override.get_shader_parameter("dip") > 0.0, "on hills it leans with the land and reaches down into the dips (%.1f m deeper, lean %s)" % [hm.material_override.get_shader_parameter("dip"), hm.material_override.get_shader_parameter("lean")])
	hc.free()

	# ---- waterfalls ----
	var falls := []
	for look in 4:
		var w: Node3D = HB.make("waterfall", look)
		falls.append(w.has_node("Foam"))
		if look == 0:
			check((w.get_node("Foam") as Node).get_meta("no_collide", false), "a waterfall's foam is nothing to bump into")
		w.free()
	check(falls == [true, true, true, false], "clear, glacier and heavenly waterfalls have foam at their foot, lava none %s" % [falls])

	# ---- Creative ----
	main.open_editor()
	await frames(5)
	var ed = main.editor
	if ed == null:
		check(false, "Creative opens")
		quit(1)
		return
	var shown: Array = ed._palette_buttons.filter(func(e): return str(e[4]).substr(7) in GroundBlock.SOFT).map(func(e): return e[4])
	check(GroundBlock.SOFT.all(func(k): return ("ground:" + k) in shown), "all five are in the palette")
	check(GroundBlock.SOFT.all(func(k): return FileAccess.file_exists("res://assets/thumbs/ground_%s.png" % k)), "...with pictures")
	var ci: int = ed.place("ground:cloud_white", Vector3(6, 0, 6))
	var cid: String = ed.piece_id(ci)
	await frames(2)
	ed.set_view(Vector3(6, 6.0, 16), 0.0, -0.5)
	await frames(2)
	var at: Vector2 = ed.camera.unproject_position(Vector3(6, 0.0, 6))
	check(ed._place_point(at).y < 0.05, "what is placed goes to the ground under a cloud, not onto it (y %.2f)" % ed._place_point(at).y)
	check(ed._piece_under(at) == ed.index_of(cid), "...a click on the cloud picks the cloud")
	var bi: int = ed.place("prop:barrel", Vector3(6, 0, 6))
	var bid: String = ed.piece_id(bi)
	await frames(2)
	check(ed._piece_under(ed.camera.unproject_position(Vector3(6, 0.5, 6.0))) == ed.index_of(bid), "...and a click on a prop standing in it picks the prop")
	ed.set_value(ed.index_of(bid), "pos", Vector3(6, 6, 6))
	ed.select(ed.index_of(bid))
	await frames(2)
	ed.settle_selected()
	check(float(ed.piece(ed.index_of(bid))["pos"][1]) < 0.05, "Drop lets a prop fall through a cloud to the ground (y %.2f)" % float(ed.piece(ed.index_of(bid))["pos"][1]))
	ed.select(ed.index_of(cid))
	ed._pick_ground_kind("cloud_storm")
	check(GroundBlock.kind_of(ed.piece(ed.index_of(cid))) == "cloud_storm" and ed._kind_pick.group_of("cloud_storm") == "Foam and clouds", "its Kind list changes the look")
	ed._pick_ground_kind("grass")
	var gs: Array = ed.piece(ed.index_of(cid))["size"]
	ed._pick_ground_kind("cloud_white")
	check(float(gs[1]) < 0.5 and float(ed.piece(ed.index_of(cid))["size"][1]) > 2.0, "...and turned into something else it takes that one's height (%s)" % [gs])
	# pulled longer than it may be
	ed.select(ed.index_of(cid))
	ed.pull_tab(2, 1)
	var from := Vector3(6, 20, 6)
	ed.drag_update(from, (Vector3(60, 2.4, 6) - from).normalized(), Vector2.ZERO)
	ed._end_drag(true)
	var long: float = ed.piece(ed.index_of(cid))["size"][0]
	check(is_equal_approx(long, CloudBank.BIGGEST.x), "pulled by its tab it grows as far as it may (%.1f m)" % long)
	for i in 20:
		ed.place("ground:cloud_sunset", Vector3(i - 10, 0, -6))
	check(MapData.clouds_in(ed.map["pieces"]) == CloudBank.MAX_PER_MAP and ed.nodes.size() == ed.map["pieces"].size(), "no more than %d can be placed (%d)" % [CloudBank.MAX_PER_MAP, MapData.clouds_in(ed.map["pieces"])])
	ed.select(ed.index_of(cid))
	var had: int = ed.map["pieces"].size()
	check(ed.duplicate_selected() == -1 and ed.map["pieces"].size() == had, "...nor copied past it")
	var gi: int = ed.place("ground:grass", Vector3(-12, 0, 12))
	ed.select(gi)
	ed._pick_ground_kind("cloud_white")
	check(GroundBlock.kind_of(ed.piece(gi)) == "grass", "...nor made out of another block")
	ed.select(ed.index_of(cid))
	ed.delete_selected()   # (room for one)
	gi = ed.place("ground:grass", Vector3(-12, 0, 12))
	var g2: int = ed.place("ground:grass", Vector3(-12, 0, 6))
	ed.select(gi)
	ed.members = [g2]
	ed._pick_ground_kind("cloud_white")
	check(MapData.clouds_in(ed.map["pieces"]) == CloudBank.MAX_PER_MAP - 1, "...nor two at once where there is room for one")
	ed.members = []
	ed._pick_ground_kind("cloud_white")
	check(MapData.clouds_in(ed.map["pieces"]) == CloudBank.MAX_PER_MAP, "...while one still fits")
	cid = ed.piece_id(gi)
	# building together: the host refuses one too many, and takes a change to one that is there
	var net = load("res://scripts/net_game.gd").new()
	net.main = main
	# Ctrl + wheel goes through the kinds of ground without cutting a big block down to a cloud's size
	ed.place("ground:grass", Vector3(40, 0, 40))
	ed.set_value(ed.selected, "size", Vector3(40, 0.3, 40))
	# (from the cottage backs: the tile floors after them, Dec 21, have an Appearance, which the wheel goes through instead)
	ed._kind_pick.pick("border_cottages")
	var whole: Array = (ed.piece(ed.selected)["size"] as Array).duplicate()
	var soft_seen := 0
	for i in 12:
		ed.cycle_look(-1)
		soft_seen += 1 if GroundBlock.kind_of(ed.piece(ed.selected)) in GroundBlock.SOFT else 0
	for i in 12:
		ed.cycle_look(1)
	check(soft_seen == 0 and ed.piece(ed.selected)["size"] == whole and GroundBlock.kind_of(ed.piece(ed.selected)) == "border_cottages", "the wheel goes past foam and clouds, and a big block stays as big (%s)" % [ed.piece(ed.selected)["size"]])
	ed.delete_selected()
	# a foam corner pulled further than foam may be: held to it, and still joined on
	ed.place("ground:foam_suds", Vector3(60, 0, 60))
	ed.set_value(ed.selected, "size", Vector3(6, 0.3, 2))
	var first: String = ed.piece(ed.selected)["id"]
	var before_pull: int = ed.map["pieces"].size()
	ed.pull_tab(2, 1)
	ed.drag_update(Vector3(63, 30, 100), Vector3.DOWN, Vector2.ZERO)
	ed._end_drag(true)
	check(ed.map["pieces"].size() == before_pull + 1, "(a corner was pulled)")
	var f0: Dictionary = ed.piece(ed.index_of(first))
	var f1: Dictionary = ed.map["pieces"][-1]
	var edge_: float = float(f1["pos"][2]) - float(f1["size"][2]) * 0.5 - (float(f0["pos"][2]) + float(f0["size"][2]) * 0.5)
	check(absf(edge_) < 0.02 and float(f1["size"][2]) == FoamBank.BIGGEST.x, "a corner pulled too far is held to foam's longest and still meets the first (gap %.3f m, %s)" % [edge_, f1["size"]])
	var extra: Dictionary = MapData.clean_piece(_piece("cloud_white", [6, 2, 3], {"id": "zz1"}))
	check(net._build_check(2, {"o": "put", "id": "zz1", "p": extra}).is_empty(), "building together, the host refuses a cloud too many")
	var same: Dictionary = ed.piece(ed.index_of(cid)).duplicate(true)
	same["pos"] = [1.0, 0.0, 1.0]
	check(not net._build_check(2, {"o": "put", "id": cid, "p": same}).is_empty(), "...and lets one that is there be moved")
	net.free()

	print("\n%s: %d failure(s)" % ["ALL PASSED" if failures == 0 else "SOME FAILED", failures])
	quit(1 if failures > 0 else 0)
