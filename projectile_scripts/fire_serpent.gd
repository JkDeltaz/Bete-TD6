extends projectile_base

var effect = preload("res://visual_effects/fire_debuff.tscn")

func _process(delta):
	if pierce <= 0:
		queue_free()
	
	global_position.x += speed * delta * 5

func pierced_bloon(bloon: base_bloon):
	pierce -= 1
	bloon.set_debuff("dmg_over_time", 5, 6, effect)


func _on_timer_timeout() -> void:
	queue_free()
