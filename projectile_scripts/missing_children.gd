extends projectile_base

var buffed_characters = []
var wait_time = 6

var buff_amount = 1

func _process(_delta):
	for character_area in $buff_area.get_overlapping_areas():
		var buff_character = character_area.get_parent()
		if buff_character not in buffed_characters and "damage" in buff_character:
			buff_character.damage *= buff_amount
			buff_character.attack_speed *= buff_amount
			buffed_characters.append(buff_character)

func _on_delete_timer_timeout() -> void:
	for buff_character in buffed_characters:
		if not is_instance_valid(buff_character) or buff_character == null:
			continue
		
		buff_character.damage /= buff_amount
		buff_character.attack_speed /= buff_amount
	queue_free()
