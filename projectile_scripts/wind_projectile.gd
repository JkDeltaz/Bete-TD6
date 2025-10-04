extends CharacterBody2D

var speed = 300
var damage = 1
var character: character_base

var pierce_left: int
var pierce = 1

var dir = Vector2.RIGHT

func define_stats(damage: int, pierce: int, direction: Vector2, parent_rotation: float):
	self.damage = damage
	self.dir = direction
	self.pierce = pierce
	self.rotation_degrees = parent_rotation

func _ready():
	pierce_left -= 1
	var random_scale = randf_range(1.5, 2.7)
	scale = Vector2(random_scale, random_scale)
	if character.can_pop_camo:
		$hitbox.set_collision_mask_value(7, true)
	if character.can_pop_lead:
		$hitbox.set_collision_mask_value(8, true)

func _process(delta):
	velocity = dir * speed * 3
	move_and_slide()
	
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon):
	pierce -= 1


func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()
