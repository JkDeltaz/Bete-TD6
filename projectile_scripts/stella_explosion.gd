extends projectile_base

var effect = preload("res://visual_effects/fire_debuff.tscn")
var burn = true

func _process(delta):
	if pierce <= 0:
		queue_free()

func remove_burn():
	burn = false

func pierced_bloon(bloon: base_bloon):
	pierce -= 1
	if burn and not bloon.has_debuff("dmg_over_time"):
		bloon.set_debuff("dmg_over_time", 1, 6, effect)

func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()


func _on_anim_animation_finished(anim_name: StringName) -> void:
	queue_free()
