# Still pictures of every blessing and demon flame, for Ted's loot tiers board (Dec 17: "I just have a solid color
# patch"). Each is the Wardrobe's own live card (BlessingPreview: the real throw, or the real flying fire) caught
# mid-flight on a dark stage, written to tools/previews/blessings/<role>-trail-<value>.png, where
# tools/make_tier_board.gd picks them up.
#   tools\render_hidden.ps1 -s res://tools/make_blessing_stills.gd
extends SceneTree

const BlessingPreview = preload("res://scripts/blessing_preview.gd")
const OUT := "res://tools/previews/blessings"
const SIZE := Vector2i(400, 400)   # (square: the board's picture slot)
const BACK := Color("#0d0b1c")   # (the board's picture background, so no box shows round it)
const CATCH_AT := 0.62     # an angel's throw: this far across (its trail streams out behind it)
const BURN_FOR := 1.6      # a demon's flame: burning this long first (the fire has built up and trails off)


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var U = load("res://scripts/unlocks.gd")
	var C = load("res://scripts/characters.gd")
	var n := 0
	for it in U.every_item():
		if it["kind"] != "trail":
			continue
		var role: String = it["role"]
		var v: String = it["value"]
		var vp: SubViewport
		if role == "demon":
			vp = BlessingPreview.new(v, "demon", C.trail_color(role, {"trail": v}))
		else:
			vp = BlessingPreview.new(v)
		get_root().add_child(vp)   # (_ready builds its stage at 176 x 200)
		vp.size = SIZE
		vp.transparent_bg = false
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS   # (it draws "when visible": no card here)
		for c in vp.get_children():
			if c is WorldEnvironment:
				c.environment.background_mode = Environment.BG_COLOR
				c.environment.background_color = BACK
		# (the card's clock stepped by hand at 60 a second: a slow first frame (a shader compiling) would otherwise
		# jump the throw on or off the card; an angel's first throw starts on the first step)
		vp.set_process(false)
		var until := BURN_FOR if role == "demon" else BlessingPreview.FLIGHT * CATCH_AT
		var steps := 0
		while steps < 1 or float(vp.get("_t")) < until:
			await process_frame
			vp._process(1.0 / 60.0)
			steps += 1
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		img.save_png(ProjectSettings.globalize_path("%s/%s-trail-%s.png" % [OUT, role, v]))
		n += 1
		vp.queue_free()
		await process_frame
	print("blessing stills: %d" % n)
	quit()
