extends CharacterBody2D

var speed = 30
var damage = 1
var character

var pierce_left: int
var pierce = 2
var dir = Vector2.RIGHT

var stop_moving = false

func define_stats(damage: int, pierce: int, direction: Vector2, parent_rotation: float):
	self.damage = damage
	self.dir = direction
	self.pierce = pierce
	self.rotation_degrees = parent_rotation

func _ready():
	pierce_left -= 1
	var random_scale = randf_range(0.1, 0.12)
	scale = Vector2(random_scale, random_scale)
	if character.can_pop_camo:
		$hitbox.set_collision_mask_value(7, true)
	if character.can_pop_lead:
		$hitbox.set_collision_mask_value(8, true)

func _process(delta):
	if not stop_moving:
		velocity = dir * speed * 3
	
	if $hitbox.get_overlapping_areas():
		stop_moving = true
		velocity = Vector2.ZERO
	
	move_and_slide()
	
	if pierce <= 0:
		$anim.play("fade")

func pierced_bloon(bloon):
	pierce -= 1

func _on_timer_timeout() -> void:
	$anim.play("fade")

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fade":
		queue_free()


func _on_delete_timer_timeout() -> void:
	if not stop_moving:
		$anim.play("fade")
