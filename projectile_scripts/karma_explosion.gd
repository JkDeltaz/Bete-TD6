extends projectile_base

var upgraded = false

func _process(delta):
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon: base_bloon):
	pierce -= 1
	bloon.set_debuff("stun", 1, 1, null)
	if upgraded:
		if not bloon.has_debuff("increase_damage"):
			bloon.set_debuff("increase_damage", 1.3, 3, null)
		bloon.set_debuff("remove_regrow", 1, 99, null)

func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()


func _on_anim_animation_finished(anim_name: StringName) -> void:
	queue_free()
