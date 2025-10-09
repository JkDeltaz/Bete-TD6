extends projectile_base

var target
func _ready():
	$hitbox.set_collision_mask_value(8, true)
	$hitbox.set_collision_mask_value(7, true)

	var bloons = get_tree().current_scene.get_child(0).get_node("map_path").get_children()
	
	for bloon: base_bloon in bloons:
		bloon.set_debuff("stun", 4, 4, null)

func _process(delta):
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon):
	pierce -= 1

func _on_anim_animation_finished(anim_name: StringName) -> void:
	queue_free()
