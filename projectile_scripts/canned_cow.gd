extends Area2D

var random_pos = Vector2()
var random_rotation_value = 0
var random_speed_multiplier = 1

func _ready():
	random_pos.x = randf_range(-1, 1)
	random_pos.y = randf_range(-1, 1)
	random_rotation_value = randi_range(1, 20)
	random_speed_multiplier = randi_range(1, 1.5)
	get_tree().current_scene.connect("round_ended", Callable(self, "despawn"))

func _process(delta):
	position += random_pos.normalized()*delta*300*random_speed_multiplier
	rotation_degrees += random_rotation_value

func _on_mouse_entered() -> void:
	var visualizer_instance = load("res://projectiles/action_point_sprite.tscn").instantiate()
	visualizer_instance.global_position = self.global_position
	visualizer_instance.get_node("text").text = "+ 500"
	Global.action_points += 500
	get_parent().add_child(visualizer_instance)
	$anim.play("fade_out")

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fade_out":
		queue_free()


func _on_move_timer_timeout() -> void:
	set_process(false)

func despawn():
	$anim.play("fade_out")

func _on_despawn_timer_timeout() -> void:
	$anim.play("fade_out")
