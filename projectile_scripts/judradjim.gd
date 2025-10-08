extends projectile_base

func _ready():
	set_process(false)

func _process(delta):
	velocity = dir * speed * 10
	move_and_slide()
	
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon):
	pierce -= 1


func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()


func _on_anim_animation_finished(_anim_name: StringName) -> void:
	set_process(true)
