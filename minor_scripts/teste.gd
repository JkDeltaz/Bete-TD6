extends CanvasLayer

func _process(_delta):
	if Input.is_action_just_pressed("left_mouse"):
		$Control/Sprite2D.global_position.x += 50
		$Control/Sprite2D.rotation_degrees += 180
