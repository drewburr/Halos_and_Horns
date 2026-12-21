# Pictures, frames and timings of foam and walk-through clouds (foam_bank.gd, cloud_bank.gd), under the game's own
# sky and light. Hidden, like every tool that draws:
#   tools\render_hidden.ps1 --fixed-fps 20 -s res://tools/foam_cloud_view.gd '--' --shots=falls_near,tub --out=E:/somewhere
#   --shots=all, or a comma list of SHOTS below; --size=1280x720; --q=0..2 (graphics quality)
#   --frames=40 --every=2   a run of frames instead of one picture (for a moving one)
#   --weather=fog --time=dusk   whatever graphics.gd knows
#   --cost                  milliseconds a frame on this graphics card (add --gpu-index before -s to pick another)
extends SceneTree

const Graphics = preload("res://scripts/graphics.gd")
const Surfaces = preload("res://scripts/surfaces.gd")
const GroundBlock = preload("res://scripts/ground_block.gd")
const Waterfall = preload("res://scripts/waterfall.gd")
const PropLib = preload("res://scripts/prop_library.gd")
const Bodies = preload("res://scripts/bodies.gd")
const Characters = preload("res://scripts/characters.gd")
const Models = preload("res://scripts/models.gd")

# name: [scene, camera, looking at, field of view]
const SHOTS := {
	"falls_far": ["falls", Vector3(3.6, 1.75, 9.5), Vector3(0, 1.9, 0.5), 60.0],
	"falls_near": ["falls", Vector3(1.5, 1.15, 4.6), Vector3(-0.1, 0.15, 1.9), 50.0],
	"falls_macro": ["falls", Vector3(0.5, 0.75, 3.3), Vector3(0.1, 0.12, 2.35), 45.0],
	"tub": ["tub", Vector3(1.35, 1.6, 1.9), Vector3(0, 0.5, 0), 45.0],
	"tub_macro": ["tub", Vector3(0.35, 1.02, 0.75), Vector3(0.0, 0.62, 0.0), 45.0],
	"tub_far": ["tub", Vector3(3.2, 1.7, 5.2), Vector3(0, 0.5, 0), 60.0],
	"sink": ["sink", Vector3(0.6, 1.9, 1.75), Vector3(0, 0.95, 0.1), 45.0],
	"foam_sizes": ["foam_sizes", Vector3(0.0, 2.7, 6.6), Vector3(0.1, 0, 1.4), 62.0],
	"cloud_out": ["cloud", Vector3(1.4, 1.7, 5.4), Vector3(0.75, 1.0, 0), 58.0],
	"cloud_sizes": ["cloud_sizes", Vector3(0, 3.0, 11.5), Vector3(0, 0.6, 0), 62.0],
	"cloud_looks": ["cloud_looks", Vector3(0, 1.7, 6.6), Vector3(0, 1.0, 0), 62.0],
	"cloud_in": ["cloud_big", Vector3(-3.0, 1.55, 0.1), Vector3(2.5, 1.2, -0.3), 75.0],
	"cloud_in_third": ["cloud_big", Vector3(-4.4, 1.9, 0.4), Vector3(1.0, 1.0, 0.0), 70.0],
	"check": ["check", Vector3(-0.4, 1.65, 7.6), Vector3(-0.2, 1.05, 0), 60.0],
	"check_bare": ["check_bare", Vector3(-0.4, 1.65, 7.6), Vector3(-0.2, 1.05, 0), 60.0],
	"check_in": ["check", Vector3(-1.6, 1.6, -0.9), Vector3(2.0, 0.9, 0.2), 75.0],
	"through": ["cloud_big", Vector3(-8.5, 1.6, 0.9), Vector3(0, 1.35, 0.3), 75.0],   # (with --frames: the camera walks through it)
	# a demon and a barrel in the middle of a cloud, from 3, 10 and 30 m, drawn the same size
	"hide_3": ["hide", Vector3(0, 1.5, 3), Vector3(0, 1.0, 0), 80.0],
	"hide_10": ["hide", Vector3(0, 1.7, 10), Vector3(0, 1.0, 0), 26.0],
	"hide_30": ["hide", Vector3(0, 3.0, 30), Vector3(0, 1.0, 0), 8.8],
	"hide_end": ["hide", Vector3(10, 1.7, 1.0), Vector3(0, 1.0, 0), 26.0],
	"hide_in": ["hide", Vector3(-3.3, 1.5, 0.2), Vector3(0, 1.0, 0), 80.0],
	"hide_none": ["hide_none", Vector3(0, 1.7, 10), Vector3(0, 1.0, 0), 26.0],
	"looks_all": ["looks_all", Vector3(0, 2.6, 10.5), Vector3(0, 0.7, 0), 60.0],
	"falls_clear": ["falls0", Vector3(2.6, 1.7, 6.6), Vector3(0, 1.1, 1.0), 55.0],
	"falls_glacier": ["falls1", Vector3(2.6, 1.7, 6.6), Vector3(0, 1.1, 1.0), 55.0],
	"falls_heaven": ["falls2", Vector3(2.6, 1.7, 6.6), Vector3(0, 1.1, 1.0), 55.0],
	"falls_lava": ["falls3", Vector3(2.6, 1.7, 6.6), Vector3(0, 1.1, 1.0), 55.0],
	"walk": ["walk", Vector3(1.0, 1.65, 5.6), Vector3(0.0, 0.95, 0), 60.0],
}

var args := {}
var world: Node3D
var walker: Node3D = null


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_go.call_deferred()


func _go() -> void:
	Graphics.quality = int(args.get("q", "2"))
	var wh := str(args.get("size", "1280x720")).split("x")
	var vp := SubViewport.new()
	vp.size = Vector2i(int(wh[0]), int(wh[1]))
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.own_world_3d = true
	get_root().add_child(vp)
	var g := Graphics.new()
	vp.add_child(g)
	g.set_time_of_day(args.get("time", "day"))
	g.set_weather(args.get("weather", "sunny_cloudy"))
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][Graphics.quality]
	world = Node3D.new()
	vp.add_child(world)
	var cam := Camera3D.new()
	vp.add_child(cam)
	cam.current = true
	if args.has("cost"):
		await _cost(vp, cam)
		quit()
		return
	var out := str(args.get("out", "res://tools/previews"))
	DirAccess.make_dir_recursive_absolute(out)
	var last := ""
	for s: String in (SHOTS.keys() if args.get("shots", "all") == "all" else Array(str(args["shots"]).split(","))):
		var shot: Array = SHOTS[s]
		if shot[0] != last:
			_scene(shot[0])
			last = shot[0]
		cam.fov = shot[3]
		cam.position = shot[1]
		cam.look_at(shot[2])
		for f in 24:
			await process_frame
		var tag := s + str(args.get("tag", ""))
		var frames := int(args.get("frames", "1"))
		for f in frames:
			if walker != null and frames > 1:
				_step(float(f) / (frames - 1))
			if s == "through" and frames > 1:
				cam.position.x = lerpf(-8.5, 6.5, float(f) / (frames - 1))
				cam.rotation_degrees = Vector3(-6, -90, 0)
			for k in (int(args.get("every", "2")) if frames > 1 else 1):
				await process_frame
			vp.get_texture().get_image().save_png("%s/%s%s.png" % [out, tag, "_%03d" % f if frames > 1 else ""])
		print("drew %s" % tag)
	quit()


func _ground(kind := "grass", at := Vector3.ZERO, size := Vector2(120, 120)) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size
	mi.mesh = pm
	mi.position = at
	var m := StandardMaterial3D.new()
	m.albedo_color = {"grass": Color(0.33, 0.47, 0.26), "tile": Color(0.62, 0.66, 0.70), "water": Color(0.10, 0.30, 0.38)}[kind]
	if kind == "grass":
		Surfaces.apply(m, "ground")
	elif kind == "water":
		m.roughness = 0.06
		m.metallic_specular = 0.7
	else:
		m.roughness = 0.5
	mi.material_override = m
	world.add_child(mi)


func _put(n: Node3D, at := Vector3.ZERO, turn := 0.0) -> Node3D:
	n.position += at
	n.rotation_degrees.y = turn
	world.add_child(n)
	return n


func _person(role: String, at: Vector3, turn: float) -> Node3D:
	return _put(Bodies.make_now(role, Characters.default_outfit(role)), at, turn)


func _scene(name: String) -> void:
	for c in world.get_children():
		c.free()
	walker = null
	match name:
		"falls":
			_ground()
			_put(Waterfall.make("waterfall", 0))
		"falls0", "falls1", "falls2", "falls3":
			_ground()
			var fall := Waterfall.make("waterfall", int(name.right(1)))
			if args.has("nofoam"):   # (as it was before)
				for part in ["Foam", "FoamBubbles"]:
					if fall.has_node(part):
						fall.get_node(part).free()
			_put(fall)
		"hide", "hide_none":
			_ground()
			if name == "hide":
				_put(GroundBlock.make("cloud_" + str(args.get("look", "white")), Vector3(8.0, 2.6, 3.4)))
			_person("demon", Vector3(-0.8, 0, 0), 180)
			_put(PropLib.make_visual("barrel"), Vector3(0.8, 0, 0))
		"looks_all":
			_ground()
			_put(GroundBlock.make("cloud_white", Vector3(4.2, 2.0, 2.6)), Vector3(-5.2, 0, -0.5))
			_put(GroundBlock.make("cloud_sunset", Vector3(4.2, 2.0, 2.6)), Vector3(0, 0, -0.5))
			_put(GroundBlock.make("cloud_storm", Vector3(4.2, 2.0, 2.6)), Vector3(5.2, 0, -0.5))
			_put(GroundBlock.make("foam_falls", Vector3(3.6, 0.25, 1.4)), Vector3(-2.4, 0, 3.4))
			_put(GroundBlock.make("foam_suds", Vector3(3.6, 0.4, 1.4)), Vector3(2.4, 0, 3.4))
		"tub":
			_ground("tile")
			_tub(Vector3.ZERO)
			_put(GroundBlock.make("foam_suds", Vector3(1.72, 0.27, 0.86)), Vector3(0, 0.52, 0))
		"sink":
			_ground("tile")
			_put(Models.make_structure("restaurant/kitchencounter_sink") if Models.is_structure("restaurant/kitchencounter_sink") else Models.instance("restaurant/kitchencounter_sink"))
			print("sink size ", Models.size("restaurant/kitchencounter_sink"))
			_put(GroundBlock.make("foam_suds", Vector3(0.84, 0.17, 0.74)), Vector3(0, 0.88, 0.2))
		"foam_sizes":
			_ground()
			_ground("water", Vector3(0, 0.02, 1.2), Vector2(9.6, 5.6))
			_put(GroundBlock.make("foam_falls", Vector3(1.2, 0.25, 1.0)), Vector3(-3.9, 0.02, 2.9))
			_put(GroundBlock.make("foam_falls", Vector3(6.4, 0.3, 1.2)), Vector3(1.0, 0.02, 2.9))
			_put(GroundBlock.make("foam_suds", Vector3(1.2, 0.35, 1.0)), Vector3(-3.9, 0.02, 0.3))
			_put(GroundBlock.make("foam_suds", Vector3(6.4, 0.45, 1.8)), Vector3(1.0, 0.02, 0.1))
			_put(PropLib.make_visual("barrel"), Vector3(5.6, 0, 1.0))
		"cloud":
			_ground()
			_put(GroundBlock.make("cloud_white", Vector3(5.0, 2.0, 2.6)))
			_put(PropLib.make_visual("barrel"), Vector3(3.6, 0, 1.2))
		"cloud_sizes":
			_ground()
			_put(GroundBlock.make("cloud_white", Vector3(2.6, 1.3, 2.2)), Vector3(-7.2, 0, 3))
			_put(GroundBlock.make("cloud_white", Vector3(4.5, 2.2, 3.0)), Vector3(-2.6, 0, 2.5))
			_put(GroundBlock.make("cloud_white", Vector3(20.0, 2.2, 3.0)), Vector3(0, 0, -3.5))
			_person("angel", Vector3(2.0, 0, 3.2), 200)
		"cloud_looks":
			_ground()
			_put(GroundBlock.make("cloud_white", Vector3(4.2, 2.0, 2.6)), Vector3(-4.6, 0, 0))
			_put(GroundBlock.make("cloud_sunset", Vector3(4.2, 2.0, 2.6)), Vector3(0, 0, 0))
			_put(GroundBlock.make("cloud_storm", Vector3(4.2, 2.0, 2.6)), Vector3(4.6, 0, 0))
		"cloud_big":
			_ground()
			_put(GroundBlock.make("cloud_white", Vector3(12.0, 2.6, 5.0)))
			_person("angel", Vector3(-1.6, 0, 0.0), 110)
			_put(PropLib.make_visual("barrel"), Vector3(0.6, 0, -1.0))
			_put(PropLib.make_visual("barrel"), Vector3(9.0, 0, -2.0))
		"check", "check_bare":
			# the same angel and barrel: in front of the cloud, just inside, in its middle, and behind it
			_ground()
			if name == "check":
				_put(GroundBlock.make("cloud_white", Vector3(14.0, 2.5, 3.4)))
			var z := [2.0, 0.75, 0.0, -2.1]
			for i in 4:
				_person("angel", Vector3(-5.0 + i * 3.0, 0, z[i]), 200)
				_put(PropLib.make_visual("barrel"), Vector3(-4.0 + i * 3.0, 0, z[i]))
		"walk":
			_ground()
			_put(GroundBlock.make("cloud_white", Vector3(6.0, 2.1, 2.8)))
			walker = _person("angel", Vector3(0.2, 0, 0.35), -90)


func _step(k: float) -> void:
	walker.position.x = lerpf(-4.2, 4.2, k)
	for a: AnimationPlayer in walker.find_children("*", "AnimationPlayer", true, false):
		for want in ["Walking_A", "Walk"]:
			if a.has_animation(want) and a.current_animation != want:
				a.get_animation(want).loop_mode = Animation.LOOP_LINEAR
				a.play(want)


# A plain enamel bath, for the picture only.
func _tub(at: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# [half length, half width, height] of each ring: up the outside, over the rolled rim, down the inside
	var prof := [[0.62, 0.26, 0.10], [0.74, 0.35, 0.16], [0.82, 0.41, 0.32], [0.86, 0.44, 0.56], [0.90, 0.48, 0.62], [0.905, 0.485, 0.645],
			[0.89, 0.47, 0.665], [0.86, 0.44, 0.665], [0.835, 0.415, 0.645], [0.82, 0.40, 0.58], [0.78, 0.37, 0.3], [0.6, 0.25, 0.2], [0.01, 0.01, 0.19]]
	var seg := 48
	for i in prof.size() - 1:
		for j in seg:
			var q := []
			for c in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]:
				var p: Array = prof[c[0]]
				var a := TAU * float(c[1]) / seg
				var ca := cos(a)
				var sa := sin(a)
				q.append(Vector3(signf(ca) * pow(absf(ca), 0.7) * float(p[0]), p[2], signf(sa) * pow(absf(sa), 0.7) * float(p[1])))
			for k in [0, 2, 1, 0, 3, 2]:
				st.add_vertex(q[k])
	st.index()
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.55, 0.70, 0.72)
	m.roughness = 0.2
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	_put(mi, at)
	for x in [-0.55, 0.55]:
		for z in [-0.22, 0.22]:
			var foot := MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = 0.07
			s.height = 0.14
			foot.mesh = s
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(0.8, 0.65, 0.35)
			fm.metallic = 0.8
			fm.roughness = 0.35
			foot.material_override = fm
			_put(foot, at + Vector3(x, 0.07, z))


# What each costs: the same view with and without it.
func _cost(vp: SubViewport, cam: Camera3D) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
	print("on ", RenderingServer.get_video_adapter_name(), " at ", vp.size, " quality ", Graphics.quality)
	cam.fov = 75
	var rows := [
		["foam 2 x 1.2 m, from 3 m", func(): return GroundBlock.make("foam_suds", Vector3(2, 0.35, 1.2)), Vector3(0, 1.6, 3), Vector3(0, 0.1, 0)],
		["foam falls 3.6 x 1.9 m, from 4 m", func(): return GroundBlock.make("foam_falls", Vector3(3.6, 0.3, 1.9)), Vector3(0, 1.6, 4), Vector3(0, 0.1, 0)],
		["foam 12 x 3 m, from 5 m", func(): return GroundBlock.make("foam_suds", Vector3(12, 0.45, 3)), Vector3(0, 1.6, 5), Vector3(0, 0.1, 0)],
		["foam 12 x 3 m, standing in it", func(): return GroundBlock.make("foam_suds", Vector3(12, 0.45, 3)), Vector3(-5, 1.6, 0), Vector3(-2.5, 0, 0)],
		["cloud 5 x 2 x 2.6 m, from 8 m", func(): return GroundBlock.make("cloud_white", Vector3(5, 2, 2.6)), Vector3(0, 1.6, 8), Vector3(0, 1, 0)],
		["cloud 20 x 2.2 x 3 m, from 8 m", func(): return GroundBlock.make("cloud_white", Vector3(20, 2.2, 3)), Vector3(0, 1.6, 8), Vector3(0, 1, 0)],
		["cloud 20 x 2.2 x 3 m, inside it, full screen", func(): return GroundBlock.make("cloud_white", Vector3(20, 2.2, 3)), Vector3(-4, 1.2, 0), Vector3(5, 1.0, 0)],
	]
	rows.append(["three 20 m clouds in one spot, inside them", func():
		var all := Node3D.new()
		for i in 3:
			var c := GroundBlock.make("cloud_white", Vector3(20, 2.2, 3 + i))
			all.add_child(c)
		return all, Vector3(-4, 1.2, 0), Vector3(5, 1.0, 0)])
	_ground()
	if args.has("only"):   # (just the rows with this in their name)
		rows = rows.filter(func(r): return str(args["only"]) in r[0])
	for r: Array in rows:
		cam.position = r[2]
		cam.look_at(r[3])
		var bare := await _time(vp)
		var n: Node3D = r[1].call()
		world.add_child(n)
		var with := await _time(vp)
		var tris := 0
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			for sf in mi.mesh.get_surface_count():
				tris += (mi.mesh as ArrayMesh).surface_get_array_index_len(sf) / 3 if mi.mesh is ArrayMesh else 12
		print("%s: %.2f ms (view alone %.2f), %d triangles" % [r[0], with - bare, bare, tris])
		n.free()


func _time(vp: SubViewport) -> float:
	var times := []
	for f in 150:
		await process_frame
		if f > 60:
			times.append(RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid()))
	times.sort()
	return times[times.size() / 2]
