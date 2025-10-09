extends projectile_base

func _ready():
	$hitbox.set_collision_mask_value(8, true)
	$hitbox.set_collision_mask_value(7, true)

func _process(delta):
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon):
	pierce -= 1


func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()


func _on_anim_animation_finished(anim_name: StringName) -> void:
	queue_free()
