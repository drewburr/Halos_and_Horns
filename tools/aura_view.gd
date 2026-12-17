# Looks at a full set's aura (set_auras.gd): the matching set built as the game builds it, standing, at a few moments.
#   tools\render_hidden.ps1 -s res://tools/aura_view.gd '--' --set=InfernalDragon --out=dragon
#   --set     the character (Characters.body_piece of its head: InfernalDragon, StormSeraph, ...); several, comma
#             separated, or "all" (every aura): one sheet each, in one run
#   --out     name: tools/previews/aura_<out>_sheet.png (several sets: <out>_<set>)
#   --run     m/s: the trail laid as if the body had run (forward) up to where it stands (default 0: standing)
#   --air     s: with --run, it left the ground this long ago and is --lift m up now (the ground is drawn that far
#             below it; default 0: on the ground);
#             ground marks must not show where it was in the air
#   --lift    m (default 1.2)
#   --light   day | dusk | night (default: day then night side by side: an aura must read in both)
#   --shots   front,three,close,side (default front,three,close)
#   --gap     seconds of game time between the pictures in a row (default 0.6): the sprites move with TIME
#   --sheetscale (default 0.5)
# Prints SHADER ERROR lines through render_hidden.ps1 if the aura's shader doesn't compile.
extends SceneTree

const Characters = preload("res://scripts/characters.gd")
const SetAuras = preload("res://scripts/set_auras.gd")
const Bodies = preload("res://scripts/bodies.gd")


func _initialize() -> void:
	_go.call_deferred()


func _arg(name: String, def: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + name + "="):
			return a.get_slice("=", 1)
	return def


func _set_of(t: String) -> Array:
	for role in ["angel", "demon"]:
		for e in Characters.matching_sets(role):
			if Characters.body_piece(str(e[1]["head"])) == t:
				return [role, (e[1] as Dictionary).duplicate()]
	return []


func _go() -> void:
	load("res://scripts/sara/sara_set.gd").force_owned = true
	SetAuras.preview = true
	SetAuras.fake_run = Vector3(0, 0, -float(_arg("run", "0")))
	SetAuras.fake_air = float(_arg("air", "0"))
	SetAuras.fake_lift = float(_arg("lift", "1.2")) if SetAuras.fake_air > 0.0 else 0.0
	var whos := _arg("set", "InfernalDragon").split(",")
	if whos[0] == "all":
		whos = PackedStringArray(SetAuras.AURAS.keys())
	for who in whos:
		await _one(who, whos.size() > 1)
	quit()


func _one(who: String, many: bool) -> void:
	var found := _set_of(who)
	if found.is_empty():
		print("no matching set for ", who)
		return
	var role: String = found[0]
	var outfit: Dictionary = found[1]
	print("set: ", outfit, "  aura: ", SetAuras.aura_of(outfit, role))
	var lights := _arg("light", "day,night").split(",")
	var shots := _arg("shots", "front,three,close").split(",")
	var vp := SubViewport.new()
	vp.size = Vector2i(700, 900)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_4X
	get_root().add_child(vp)
	var root := Node3D.new()
	vp.add_child(root)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sky.sky_material = sm
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.glow_enabled = true
	e.glow_intensity = 0.4
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 160, 0)
	sun.shadow_enabled = true
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30, 30)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.47, 0.4)
	ground.material_override = gm
	root.add_child(ground)
	var body: Node3D = Characters._build(role, outfit, Bodies.BODY_HEIGHT)
	body.scale = Vector3.ONE * Bodies.scale_for(role)
	root.add_child(body)
	ground.position.y = -SetAuras.fake_lift   # (--air: the body in frame, the ground --lift below it)
	var k := Bodies.scale_for(role)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.current = true
	for f in 10:
		await process_frame
	var gap := float(_arg("gap", "0.6"))
	var imgs: Array[Image] = []
	var row := 0
	for li in lights:
		match li:
			"night":
				sm.sky_top_color = Color(0.02, 0.025, 0.05); sm.sky_horizon_color = Color(0.05, 0.05, 0.08)
				sm.ground_horizon_color = Color(0.04, 0.04, 0.05); sm.ground_bottom_color = Color(0.02, 0.02, 0.02)
				e.ambient_light_energy = 0.35; sun.light_energy = 0.05
			"dusk":
				sm.sky_top_color = Color(0.2, 0.22, 0.4); sm.sky_horizon_color = Color(0.85, 0.5, 0.35)
				sm.ground_horizon_color = Color(0.3, 0.25, 0.25); sm.ground_bottom_color = Color(0.1, 0.1, 0.1)
				e.ambient_light_energy = 0.6; sun.light_energy = 0.5
			_:
				sm.sky_top_color = Color(0.36, 0.5, 0.72); sm.sky_horizon_color = Color(0.72, 0.76, 0.82)
				sm.ground_horizon_color = Color(0.6, 0.6, 0.6); sm.ground_bottom_color = Color(0.3, 0.3, 0.32)
				e.ambient_light_energy = 0.8; sun.light_energy = 1.1
		row += 1
		for s in shots:
			match s:
				"three":
					cam.position = Vector3(2.4, 1.5, -2.6) * k + Vector3(0, 0.3, 0); cam.fov = 40
					cam.look_at(Vector3(0, 0.95 * k, 0))
				"side":
					# (running: from the side and a little ahead, the trail streaming off behind)
					cam.position = Vector3(4.6, 1.6, -1.2) * k + Vector3(0, 0.3, 0); cam.fov = 45
					cam.look_at(Vector3(0, 0.8 * k, 1.4 * k))
				"close":
					cam.position = Vector3(0.0, 1.5, -1.7) * k + Vector3(0, 0.1, 0); cam.fov = 40
					cam.look_at(Vector3(0, 1.2 * k, 0))
				_:
					cam.position = Vector3(0, 1.3, -4.2) * k + Vector3(0, 0.3, -0.6); cam.fov = 40
					cam.look_at(Vector3(0, 0.95 * k, 0))
			var until := Time.get_ticks_msec() + int(gap * 1000.0)
			while Time.get_ticks_msec() < until:
				await process_frame
			imgs.append(vp.get_texture().get_image())
	var w := imgs[0].get_width()
	var h := imgs[0].get_height()
	var cols := shots.size()
	var big := Image.create(w * cols, h * row, false, Image.FORMAT_RGBA8)
	for i in imgs.size():
		imgs[i].convert(Image.FORMAT_RGBA8)
		big.blit_rect(imgs[i], Rect2i(0, 0, w, h), Vector2i((i % cols) * w, (i / cols) * h))
	var sc := float(_arg("sheetscale", "0.5"))
	big.resize(int(big.get_width() * sc), int(big.get_height() * sc), Image.INTERPOLATE_LANCZOS)
	var nm := _arg("out", who.to_lower())
	if many:
		nm = "%s_%s" % [_arg("out", "aura"), who.to_lower()]
	var out := "res://tools/previews/aura_%s_sheet.png" % nm
	big.save_png(out)
	print("saved ", ProjectSettings.globalize_path(out))
	vp.queue_free()
	await process_frame
