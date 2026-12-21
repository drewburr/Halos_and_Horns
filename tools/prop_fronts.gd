# Every prop seen from its front, the side it shows you when you hold Shift as it (PropLib.front, Dec 20): a grid of
# numbered pictures, `--per` to a page, for spotting one whose front is wrong. Run hidden:
#   tools/render_hidden.ps1 -s res://tools/prop_fronts.gd '--' '--dir=C:/some/folder' [--raw] [--ids=a,b] [--turn=90]
# writes fronts_NN.png and fronts.txt (number, id, front). --raw: +z of the model, whatever the table says.
extends SceneTree

const PropLib = preload("res://scripts/prop_library.gd")
const COLS := 10
const ROWS := 6
const CELL := 190


func _initialize() -> void:
	_go.call_deferred()


func _box(n: Node, xf: Transform3D, out: Array) -> void:
	if n is Node3D:
		if not (n as Node3D).visible:
			return
		xf = xf * (n as Node3D).transform
	if n is VisualInstance3D and not n is Light3D:
		var b: AABB = xf * (n as VisualInstance3D).get_aabb()
		if b.size.length() < 12.0:
			out.append(b)
	for c in n.get_children():
		_box(c, xf, out)


func _go() -> void:
	var opt := {"dir": "", "ids": "", "turn": "0"}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		opt[kv[0]] = kv[1] if kv.size() > 1 else "true"
	RenderingServer.global_shader_parameter_set("snow_cover", 0.0)
	var ids := []
	for t: String in PropLib.TYPES:
		if PropLib.in_palette(t):
			ids.append(t)
	if opt["ids"] != "":
		ids = Array((opt["ids"] as String).split(","))
	var vp := SubViewport.new()
	vp.size = Vector2i(COLS * CELL, ROWS * CELL)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.42, 0.45, 0.5)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.85, 0.87, 0.95)
	env.environment.ambient_light_energy = 0.7
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.7, 0.5, 0)
	sun.light_energy = 1.1
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = ROWS * 1.3
	cam.position = Vector3(0, 0, 60)
	cam.far = 200.0
	vp.add_child(cam)
	cam.make_current()
	var list := PackedStringArray()
	var per := COLS * ROWS
	for page in ceili(ids.size() / float(per)):
		var made := []
		for i in range(page * per, mini((page + 1) * per, ids.size())):
			var id: String = ids[i]
			var v: Node3D = PropLib.make_visual(id)
			var boxes := []
			_box(v, Transform3D.IDENTITY, boxes)
			var b: AABB = boxes[0] if not boxes.is_empty() else AABB(Vector3.ZERO, Vector3.ONE)
			for x: AABB in boxes:
				b = b.merge(x)
			var d := PropLib.dims(id)
			b = AABB(Vector3(-d.x, 0, -d.z) * 0.5, d) if b.size.length() > d.length() * 1.6 else b
			var front = null if opt.has("raw") else PropLib.front(id)
			var turn: float = (0.0 if front == null else -float(front)) + deg_to_rad(float(opt["turn"]))
			var hold := Node3D.new()
			var tip := Basis(Vector3.RIGHT, 0.3)   # (from a little above)
			var k: float = 1.02 / maxf(b.size.length() * 0.8, 0.02)
			var c := i - page * per
			hold.transform = Transform3D(tip.scaled(Vector3.ONE * k), Vector3((c % COLS - (COLS - 1) * 0.5) * 1.3, ((ROWS - 1) * 0.5 - c / COLS) * 1.3 + 0.06, 0))
			vp.add_child(hold)
			var spin := Node3D.new()
			spin.rotation.y = turn
			hold.add_child(spin)
			spin.add_child(v)
			v.position -= b.get_center()
			made.append(hold)
			list.append("%d|%s|%s|%s" % [i + 1, id, PropLib.label(id), "all round" if not opt.has("raw") and front == null else ("0" if front == null else str(roundi(rad_to_deg(front))))])
		for f in 14:
			await process_frame
		vp.get_texture().get_image().save_png("%s/fronts_%02d.png" % [opt["dir"], page])
		for h: Node in made:
			h.queue_free()
		for f in 2:
			await process_frame
	var fa := FileAccess.open(opt["dir"] + "/fronts.txt", FileAccess.WRITE)
	fa.store_string("\n".join(list))
	fa.close()
	print("fronts: %d props" % ids.size())
	quit(0)
