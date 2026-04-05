extends Camera2D

#var desired_offset: Vector2
#var min_offset = -40
#var max_offset = 40
#
#func _process(delta: float) -> void:
	#desired_offset = (get_global_mouse_position() - position) *0.5
	#desired_offset.x = clamp(desired_offset.x, min_offset, max_offset)
	#desired_offset.y = clamp(desired_offset.y, min_offset / 2.0, max_offset / 2.0)
	#global_position = $"..".global_position + desired_offset
