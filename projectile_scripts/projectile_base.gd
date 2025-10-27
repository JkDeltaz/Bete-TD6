extends CharacterBody2D
class_name projectile_base

var speed = 150
var damage = 1
var character

var pierce_left: int
var pierce = 1
var dir = Vector2.RIGHT

var stop_moving = false

func define_stats(damage: int, pierce: int, direction: Vector2, parent_rotation: float):
	self.damage = damage
	self.dir = direction
	self.pierce = pierce
	self.rotation_degrees = parent_rotation

func _ready():
	for node in get_children():
		if node is Area2D and is_instance_valid(character) and character != null:
			if character.can_pop_camo:
				node.set_collision_mask_value(7, true)
			if character.can_pop_lead:
				node.set_collision_mask_value(8, true)
