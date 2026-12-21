# Paints the angel's portrait that hangs in the angel picture frames (refined_furniture.gd PAINTING, scene 3): one of the
# game's own angels, sat before a morning sky, then gone over in brush strokes, broad to fine, that follow the forms.
# Run hidden, then import:   tools\render_hidden.ps1 -s res://tools/make_angel_painting.gd   (--head=<one of characters.gd OUTFITS> --raw --out=path)
extends SceneTree

const OUT := "res://assets/textures/furniture/angel_portrait.png"
const SIZE := Vector2i(640, 768)
const SKY := """
shader_type spatial;
render_mode unshaded, fog_disabled;
float h(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
float fbm(vec2 p) { float v = 0.0; float a = 0.5; for (int i = 0; i < 5; i++) { v += a * n2(p); p *= 2.03; a *= 0.5; } return v; }
void fragment() {
	vec2 u = vec2(UV.x, 1.0 - UV.y);
	vec3 c = mix(vec3(0.93, 0.72, 0.55), vec3(0.32, 0.47, 0.7), smoothstep(0.1, 0.9, u.y + 0.15 * (u.x - 0.5)));
	float cl = smoothstep(0.42, 0.7, fbm(u * vec2(3.0, 5.0) + 3.0) + 0.3 * (0.55 - u.y));
	c = mix(c, mix(vec3(0.78, 0.6, 0.62), vec3(1.0, 0.94, 0.84), fbm(u * vec2(6.0, 9.0))), cl * 0.9);
	vec2 d = u - vec2(0.5, 0.74);
	float r = length(d * vec2(1.0, 1.15));
	c += vec3(1.0, 0.82, 0.5) * (0.4 * exp(-r * 5.0) + 0.08 * (0.5 + 0.5 * sin(atan(d.y, d.x) * 22.0)) * exp(-r * 2.5));
	c *= 1.0 - 0.45 * smoothstep(0.35, 0.8, length(u - 0.5));
	ALBEDO = pow(c, vec3(2.2));
}
"""


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var args := {"head": "StormSeraph", "out": OUT}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "true"
	var vp := SubViewport.new()
	vp.size = SIZE * 2
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_root().add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.62, 0.62, 0.8)
	env.environment.ambient_light_energy = 0.55
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	vp.add_child(env)
	for l: Array in [[Vector3(-32, -138, 0), Color(1.0, 0.9, 0.74), 1.15], [Vector3(-14, 28, 0), Color(1.0, 0.8, 0.55), 0.8]]:   # (morning from her left; the glow behind her)
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = l[0]
		sun.light_color = l[1]
		sun.light_energy = l[2]
		sun.shadow_enabled = true
		vp.add_child(sun)
	var ch = load("res://scripts/characters.gd")
	var outfit: Dictionary = ch.default_outfit("angel")
	outfit["head"] = args["head"]
	outfit["upper"] = args["head"]
	outfit["lower"] = args["head"]
	outfit = ch.clean_outfit(outfit, "angel")
	var model: Node3D = ch.build("angel", outfit, 1.7)
	vp.add_child(model)
	model.rotation.y = 0.42
	var cam := Camera3D.new()
	cam.fov = 24.0
	vp.add_child(cam)
	cam.current = true
	cam.position = Vector3(0.02, 1.56, -1.85)
	cam.look_at(Vector3(0.0, 1.5, 0))
	var back := MeshInstance3D.new()
	var qm := QuadMesh.new()
	var far := 5.0
	qm.size = Vector2(1.0, 1.2) * 2.0 * far * tan(deg_to_rad(12.0)) / 1.2 * 1.02
	back.mesh = qm
	var sm := ShaderMaterial.new()
	sm.shader = Shader.new()
	sm.shader.code = SKY
	back.material_override = sm
	cam.add_child(back)
	back.position = Vector3(0, 0, -far)
	for i in 30:
		await process_frame
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	if not args.has("raw"):   # (painted half as big again, so the brush's edges come out soft)
		img.resize(SIZE.x * 3 / 2, SIZE.y * 3 / 2, Image.INTERPOLATE_LANCZOS)
		img = paint(img)
	img.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(String(args["out"]).get_base_dir()))
	print("portrait: ", error_string(img.save_png(args["out"])))
	quit()


# The brushwork: layers of strokes, broad first, each laid only where the picture so far is still off from the subject.
static func paint(src: Image) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1218
	var pr := PackedFloat32Array()
	var pg := PackedFloat32Array()
	var pb := PackedFloat32Array()
	pr.resize(w * h)
	pg.resize(w * h)
	pb.resize(w * h)
	pr.fill(0.52)
	pg.fill(0.4)
	pb.fill(0.3)   # (the ground: a warm brown wash, showing between strokes)
	for rad: float in [15.0, 8.0, 4.6, 2.7, 1.7]:
		var ref: Image = src.duplicate()   # (blurred to this brush's size)
		var k := maxi(1, int(rad * 0.7))
		ref.resize(maxi(8, w / k), maxi(8, h / k), Image.INTERPOLATE_TRILINEAR if k > 2 else Image.INTERPOLATE_BILINEAR)
		ref.resize(w, h, Image.INTERPOLATE_CUBIC)
		var step := maxf(rad * 0.85, 1.6)
		var spots := []
		var y := 0.0
		while y < h:
			var x := 0.0
			while x < w:
				spots.append(Vector2(x + rng.randf_range(-1, 1) * step * 0.5, y + rng.randf_range(-1, 1) * step * 0.5))
				x += step
			y += step
		for i in range(spots.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var t: Vector2 = spots[i]
			spots[i] = spots[j]
			spots[j] = t
		var tol: float = {15.0: -1.0, 8.0: 0.05, 4.6: 0.045, 2.7: 0.05, 1.7: 0.06}[rad]
		for s: Vector2 in spots:
			var sx := clampi(int(s.x), 2, w - 3)
			var sy := clampi(int(s.y), 2, h - 3)
			var c := ref.get_pixel(sx, sy)
			var at := sy * w + sx
			if absf(c.r - pr[at]) + absf(c.g - pg[at]) + absf(c.b - pb[at]) < tol * 3.0:
				continue
			var e := maxi(1, int(rad * 0.6))
			var gx := ref.get_pixel(mini(sx + e, w - 1), sy).get_luminance() - ref.get_pixel(maxi(sx - e, 0), sy).get_luminance()
			var gy := ref.get_pixel(sx, mini(sy + e, h - 1)).get_luminance() - ref.get_pixel(sx, maxi(sy - e, 0)).get_luminance()
			var dir := Vector2(-gy, gx)
			dir = dir.normalized() if dir.length() > 0.012 else Vector2.from_angle(0.5 + 0.7 * sin(s.x * 0.011 + s.y * 0.017))
			var half := rad * rng.randf_range(2.0, 3.2)
			var tint := rng.randf_range(-0.035, 0.035)
			var bend := rng.randf_range(-0.25, 0.25) / half
			var seed := rng.randf() * 90.0
			var sd := dir.orthogonal()
			var ext := int(ceil(half + 1.0))
			for py in range(maxi(sy - ext, 0), mini(sy + ext + 1, h)):
				for px in range(maxi(sx - ext, 0), mini(sx + ext + 1, w)):
					var d := Vector2(px - s.x, py - s.y)
					var u := d.dot(dir)
					if absf(u) > half:
						continue
					var v := (d.dot(sd) + bend * u * u) / rad
					if absf(v) > 1.0:
						continue
					var ends := 1.0 - pow(absf(u) / half, 6.0)
					var hair := 0.5 + 0.5 * sin(v * 9.0 + seed) * sin(v * 23.0 + seed * 1.7)   # (the bristles)
					var al := clampf((1.0 - pow(absf(v), 5.0)) * ends * (0.72 + 0.3 * hair), 0.0, 1.0)
					var lit := tint + (hair - 0.5) * 0.05 + (0.022 if v < -0.6 else -0.018 if v > 0.7 else 0.0)   # (a ridge of paint along its edge)
					var q := py * w + px
					pr[q] = lerpf(pr[q], c.r + lit, al)
					pg[q] = lerpf(pg[q], c.g + lit, al)
					pb[q] = lerpf(pb[q], c.b + lit * 0.9, al)
	var out := Image.create(w, h, false, Image.FORMAT_RGB8)
	for y2 in h:
		for x2 in w:
			var q := y2 * w + x2
			# (varnish: a touch warmer and deeper)
			out.set_pixel(x2, y2, Color(clampf(pr[q] * 1.02, 0, 1), clampf(pg[q], 0, 1), clampf(pb[q] * 0.95, 0, 1)))
	return out
