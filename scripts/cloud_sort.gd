# A walk-through cloud's place in the order see-through things are drawn in (cloud_bank.gd). Godot draws them by how far
# their middles are, so glass in the near half of a cloud, or a flame just behind a long one's end, would have been drawn
# over it, clear as day, from some spots and not from others. A cloud counts from its nearest point instead: whatever
# is in it or behind it lies under it from everywhere, and whatever is in front of it is drawn over it.
extends MeshInstance3D


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or mesh == null:
		return
	var box := get_aabb()
	var eye := to_local(cam.global_position)
	var near := eye.clamp(box.position, box.end)
	sorting_offset = to_global(box.get_center()).distance_to(cam.global_position) - to_global(near).distance_to(cam.global_position)
