extends character_base

var current_pierce = 2
var attack_counter = 0

var chalice

# Ivan
func _ready():
	super()
	damage = 1
	pierce = 2
	current_pierce = pierce
	attack_speed = 1
	range = 51
	character_name = "ivan"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 500
	#projectile = preload("res://projectiles/zoltraak.tscn")
	
	file = "res://data/ivan_upgrades.json"
	json_as_text = FileAccess.get_file_as_string(file)
	upgrades = JSON.parse_string(json_as_text)

func _process(_delta):
	manage_popping_types()
	$range_area.get_node("collision").shape.radius = range*5
	$circle_sprite.scale = Vector2(range*0.075, range*0.075)
	if $anim.current_animation != "idle":
		$anim.speed_scale = attack_speed
	else:
		$anim.speed_scale = 1
	
	if not buying:
		var bloons = range_area.get_overlapping_areas()
		
		for bloon in bloons:
			if bloon.get_parent().camo == true and not can_pop_camo:
				bloons.erase(bloon) 
		
		range_area.get_node("collision").shape.radius = range*5
	elif buying and Input.is_action_pressed("left_mouse"):
		global_position = get_global_mouse_position()
		placement()
		return
	else:
		if can_place:
			buying = false
			$circle_sprite.visible = false
			Global.action_points -= cost
			reparent(get_tree().current_scene.get_node("character_holder"), true)
		else:
			queue_free()
		return
	
	
	if chalice == null or not is_instance_valid(chalice):
		var character_areas = $detect_characters.get_overlapping_areas()
		for character_area in $detect_characters.get_overlapping_areas():
			var character = character_area.get_parent()
			if character.character_name == character_name:
				continue
			if chalice == null:
				chalice = character
				continue
			if (global_position-character.global_position) > (global_position-chalice.global_position):
				chalice = character
	
	chalice = find_closest()
	if chalice != null and is_instance_valid(chalice):
		buff_chalice(null)
		look_at_character(chalice)
		$anim.play("shoot")
		$sprite.rotation = -89.8
	else:
		$anim.play("idle")
		rotation = rotate_toward(rotation, 0, 0.5)
		$sprite.rotation = rotate_toward($sprite.rotation, 0, 0.5)

func bought_upgrade(effects, function_called, parameters):
	super(effects, function_called, parameters)
	buff_chalice(null)

func buff_chalice(args):
	
	if args == null:
		for buff in chalice.variable_dict:
			if buff == "ivan_buff":
				chalice.get_node("ivan_buff").update(damage, pierce, attack_speed-1, range-51, can_pop_camo, can_pop_lead)
				return
		
		chalice.variable_dict["ivan_buff"] = true
		
		var buff_instance = load("res://effects/ivan_buff.tscn").instantiate()
		buff_instance.damage = damage
		buff_instance.attack_speed = attack_speed-1
		buff_instance.pierce = pierce
		buff_instance.range = range-51
		buff_instance.character = self
		
		chalice.add_child(buff_instance)
		return
	
	if not is_instance_valid(chalice) or chalice == null:
		return
	
	if args[0] == "1":
		chalice.damage *= 1.15
		chalice.attack_speed *= 1.15
	if args[0] == "2":
		chalice.damage *= 1.1
		chalice.attack_speed *= 1.1
	if args[0] == "3":
		chalice.damage *= 1.3
		chalice.attack_speed *= 1.3

func double_stats(_args):
	damage *= 2
	attack_speed *= 2
	pierce *= 2


func enable_special_attack(attacks):
	if attacks == null:
		return
	for attack in attacks:
		match attack:
			pass

func find_closest():
	var closest_distance 
	for character_area in $detect_characters.get_overlapping_areas():
		var character = character_area.get_parent()
		
		if character.character_name == character_name or character.buying:
			continue
		
		if closest_distance == null:
			closest_distance = character
			continue
		
		if global_position.distance_to(closest_distance.global_position) > global_position.distance_to(character.global_position) :
			closest_distance = character
	return closest_distance

func look_at_character(character):
	look_at(character.global_position)

func look_at_bloon(bloon):
	pass

func shoot():
	pass

func _on_hitbox_area_entered(area: Area2D) -> void:
	current_pierce -= 1
	if current_pierce <= 0:
		$hitbox/collision.call_deferred("set", "disabled", true)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attacking = !attacking

func _on_anim_animation_changed(_old_name: StringName, new_name: StringName) -> void:
	if new_name == "shoot":
		attacking = true

func attack_finished():
	current_pierce = pierce
	attack_counter += 1

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_started(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attack_finished()
