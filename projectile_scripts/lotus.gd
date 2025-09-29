extends CharacterBody2D

var speed = 300
var damage = 1
var character

var pierce_left: int
var pierce = 5000

var dir = Vector2.RIGHT

var parent_traveler: Node2D
var buffed = []
var buff_amount = 1


func define_stats(damage: int, pierce: int, direction: Vector2, parent_rotation: float):
	self.damage = damage
	self.dir = direction
	self.pierce = pierce
	self.rotation_degrees = parent_rotation

func _ready():
	pierce_left -= 1
	if character.can_pop_camo:
		$hitbox.set_collision_mask_value(7, true)
	if character.can_pop_lead:
		$hitbox.set_collision_mask_value(8, true)

func _process(delta):
	move_and_slide()
	
	for character in buffed:
		if not is_instance_valid(character) or character == null:
			buffed.erase(character)
	
	if not is_instance_valid(parent_traveler) or parent_traveler == null:
		for character in buffed:
			character.damage -= buff_amount
			character.pierce -= buff_amount
		queue_free()

func pierced_bloon(bloon):
	pierce -= 1

func _on_buff_area_area_entered(area: Area2D) -> void:
	for character in buffed:
		if character == area.get_parent():
			return
	area.get_parent().damage += buff_amount
	area.get_parent().pierce += buff_amount
	print(area.get_parent())
	buffed.append(area.get_parent())

func increase_buff(amount):
	for character in buffed:
		character.damage += amount
		character.pierce += amount
	buff_amount = amount
