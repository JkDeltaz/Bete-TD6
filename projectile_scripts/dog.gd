extends projectile_base

var moving = true

func _ready() -> void:
	if dir.x < 0:
		$sprite.scale.x = -2.5
	else:
		$sprite.scale.x = 2.5

func _process(delta):
	if moving:
		velocity = dir.normalized() * speed * 7
	else:
		if is_instance_valid(character) and character != null:
			dir = global_position.direction_to(character.global_position)
			if dir.x < 0:
				$sprite.scale.x = -2.5
			else:
				$sprite.scale.x = 2.5
			velocity = dir.normalized() * speed * 7

	move_and_slide()
	
	if pierce <= 0:
		$hitbox/collision.disabled = true

func pierced_bloon(bloon: base_bloon):
	pierce -= 1
	var vfx_load = load("res://visual_effects/capture_stille.tscn")
	
	#await get_tree().create_timer(0.1).timeout
	#dir = Vector2(randf_range(-1, 1), randf_range(-1, 1))
	#if dir.x < 0:
		#$sprite.scale.x = -2.5
	#else:
		#$sprite.scale.x = 2.5
	#pierce += 10
	
	if not is_instance_valid(bloon) or bloon == null:
		return


func _on_moving_timer_timeout() -> void:
	moving = false


func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	moving = false


func _on_hitbox_area_entered(area: Area2D) -> void:
	moving = true
	dir = Vector2(randf_range(-1, 1), randf_range(-1, 1))
	if dir.x < 0:
		$sprite.scale.x = -2.5
	else:
		$sprite.scale.x = 2.5
	pierce += 10
