extends projectile_base

func _ready():
	set_process(false)

var target
func _process(delta):
	var bloons = get_tree().current_scene.get_child(0).get_node("map_path").get_children()
	if bloons:
		target = get_tree().current_scene.get_child(0).get_node("map_path").get_children()[0]
	else:
		queue_free()
	if target:
		look_at(target.global_position)
		rotation_degrees -= 90
		dir = (target.global_position - global_position).normalized()
		velocity = dir * speed * 10
	move_and_slide()
	
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon):
	pierce -= 1
	target = null
	if bloon.ovni:
		queue_free()


func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()


func _on_anim_animation_finished(_anim_name: StringName) -> void:
	set_process(true)
