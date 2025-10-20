extends projectile_base


func _ready():
	super()
	$hitbox.set_collision_mask_value(8, true)

func _process(delta):
	velocity = dir * speed * 8
	move_and_slide()
	
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon: base_bloon):
	pierce -= 1

func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()
