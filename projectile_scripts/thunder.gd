extends projectile_base

var lead_camo = false
var paralysis = 1

var electric_effect = preload("res://visual_effects/electric_effect.tscn")

func _ready():
	super()
	if lead_camo:
		$hitbox.set_collision_mask_value(7, true)
		$hitbox.set_collision_mask_value(8, true)

func pierced_bloon(bloon: base_bloon):
	bloon.set_debuff("stun", paralysis, paralysis, electric_effect)
	pierce -= 1

func _on_anim_animation_finished(anim_name: StringName) -> void:
	queue_free()
