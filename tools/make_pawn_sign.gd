# Draws the Soul Exchange's neon (pawn_shop.gd `_tubes`, look 0, every letter lit) flat into PawnShop.PICTURE, which the
# sign shows (mipmapped, so it doesn't break up at a distance). Run hidden, then import:
#   tools\render_hidden.ps1 -s res://tools/make_pawn_sign.gd
extends SceneTree

const PS = preload("res://scripts/pawn_shop.gd")


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var st: SurfaceTool = PS.P.begin()
	PS._tubes(st, 0, PS.pal(0, load("res://scripts/hollow_buildings.gd")))
	var vp := SubViewport.new()
	vp.size = Vector2i(2816, 666)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_8X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_root().add_child(vp)
	var mi := MeshInstance3D.new()
	mi.mesh = PS.commit({"pw_neon": st})
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nrender_mode unshaded, cull_back;\nvoid fragment() { ALBEDO = pow(COLOR.rgb * 0.86, vec3(2.2)); }"
	var sm := ShaderMaterial.new()
	sm.shader = sh
	mi.material_override = sm
	vp.add_child(mi)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = PS.PIC_SIZE.y
	vp.add_child(cam)
	cam.position = Vector3((PS.SIGN[0] + PS.SIGN[1]) * 0.5, (PS.SIGN[2] + PS.SIGN[3]) * 0.5, 8.0)
	cam.current = true
	for i in 8:
		await process_frame
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.fix_alpha_edges()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PS.PICTURE.get_base_dir()))
	print("pawn sign: ", error_string(img.save_png(PS.PICTURE)))
	quit()
