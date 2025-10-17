extends projectile_base

var buffed_characters = []
var wait_time = 6

var buff_amount = 1

func _process(_delta):
	for character_area in $buff_area.get_overlapping_areas():
		var character = character_area.get_parent()
		if character not in buffed_characters:
			character.damage *= buff_amount
			character.attack_speed *= buff_amount
			buffed_characters.append(character)

func _on_delete_timer_timeout() -> void:
	for character in buffed_characters:
		if not is_instance_valid(character) or character == null:
			continue
		
		character.damage /= 1.9
		character.attack_speed /= 1.9
	queue_free()
