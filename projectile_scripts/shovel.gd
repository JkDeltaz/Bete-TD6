extends projectile_base

var stun = false
var stun_time = 0.5

var slow_amount = 0

var go_back = false
var going_back = false

var ricochet = false
var slowing = false
var remove_camo = false

func _ready():
	
	if ricochet:
		$go_back_timer.wait_time = 2
		speed *= 2.5
	
	if go_back:
		$go_back_timer.start()

func _process(delta):
	if not going_back:
		velocity = dir * speed * 7
	else:
		if is_instance_valid(character) and character != null:
			dir = global_position.direction_to(character.global_position)
			velocity = dir * speed * 7
	
	move_and_slide()
	
	if pierce <= 0:
		$hitbox/collision.disabled = true

func pierced_bloon(bloon: base_bloon):
	pierce -= 1
	var vfx_load = load("res://visual_effects/capture_stille.tscn")
	
	if ricochet and not going_back:
		await get_tree().create_timer(0.1).timeout
		dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
		pierce += 10
	
	if not is_instance_valid(bloon) or bloon == null:
		return
	
	if bloon.ovni:
		stun_time /= 3.0
	
	if slowing:
		bloon.set_debuff("slow", 0.6, 2, null)
	if stun:
		bloon.set_debuff("stun", 0.6, 2, null)
		bloon.set_debuff("remove_regrow", 1, 3, null)
	if remove_camo and bloon.camo == true:
		bloon.set_camo(false)
	
func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	
	if ricochet:
		going_back = true
	
	if not go_back:
		queue_free()


func _on_go_back_timer_timeout() -> void:
	going_back = true
	pierce += 5


func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.get_parent() == character and going_back:
		queue_free()
