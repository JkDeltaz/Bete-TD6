extends character_base

var current_pierce = 2
var attack_counter = 0

var yoyo_extra_damage = 0
var string_extra_damage = 0

var string_slow = false
var triple_yoyo = false
var charm = false
var dragon = false
var remove_camo = false
var miraculous_ladybug = false


# Ladybug
func _ready():
	super()
	damage = 1
	pierce = 999
	current_pierce = pierce
	attack_speed = 2
	range = 80
	character_name = "ladybug"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 200
	projectile = preload("res://projectiles/zoltraak.tscn")
	
	file = "res://data/ladybug_upgrades.json"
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

		if !bloons:
			$anim.play("idle")
			if get_tree().current_scene.get_child(0).get_node("map_path").get_children() == []:
				rotation = rotate_toward(rotation, 0, 0.5)
				$sprite.rotation = rotate_toward($sprite.rotation, 0, 0.5)
			return
		else:
			$anim.play("shoot")
			$sprite.rotation = -89.6
		
		if not attacking:
			match current_priority:
				"first":
					look_at_bloon(bloons[0])
					current_target = bloons[0]
				"last":
					look_at_bloon(bloons[-1])
					current_target = bloons[-1]
				"strong":
					var strongest = bloons[0].get_parent()
					for bloon in bloons:
						if bloon.get_parent().health > strongest.health:
							strongest = bloon.get_parent()
					look_at_bloon(strongest)
					current_target = strongest
	elif buying and Input.is_action_pressed("left_mouse"):
		global_position = get_global_mouse_position()
		placement()
	else:
		if can_place:
			buying = false
			$circle_sprite.visible = false
			Global.action_points -= cost
			reparent(get_tree().current_scene.get_node("character_holder"), true)
			if character_name in ["caio", "elizabete", "miguel", "heitor", "julio", "tiago"]:
				Global.current_hero.character_name = character_name
		else:
			queue_free()

func enable_special_attack(attacks):
	if attacks == null:
		return
	for attack in attacks:
		match attack:
			"string_slow":
				string_slow = true
			"triple_yoyo":
				triple_yoyo = true
			"charm":
				charm = true
			"remove_camo":
				remove_camo = true
			"miraculous_ladybug":
				var ability_instance: ability_base = load("res://abilities/miraculous_ladybug.tscn").instantiate()
				ability_instance.character = self
				Gui.get_node("left_side/abilities_node").add_child(ability_instance)
				miraculous_ladybug = true
			"bee":
				var ability_instance: ability_base = load("res://abilities/bee.tscn").instantiate()
				ability_instance.character = self
				Gui.get_node("left_side/abilities_node").add_child(ability_instance)
			"dragon":
				dragon = true
				$dragon_timer.start()


func increase_yoyo_damage(_args):
	yoyo_extra_damage += 3

func shoot():
	for node in get_children():
		if "yoyo" in node.name and is_instance_valid(node) and node != null:
			$yoyo/anim.play("extend")
			return
	
	var yoyo_instance: projectile_base = load("res://projectiles/yoyo.tscn").instantiate()
	yoyo_instance.character = self
	yoyo_instance.define_stats(damage, pierce, Vector2(), 0)
	yoyo_instance.position = $pos.position
	yoyo_instance.speed = attack_speed
	yoyo_instance.string_slow = string_slow
	yoyo_instance.charm = charm
	yoyo_instance.remove_camo = remove_camo
	add_child(yoyo_instance)
	
	if triple_yoyo:
		var left_yoyo_instance = load("res://projectiles/yoyo.tscn").instantiate()
		left_yoyo_instance.character = self
		left_yoyo_instance.define_stats(damage, pierce, Vector2(), 0)
		left_yoyo_instance.position = $pos.position
		left_yoyo_instance.speed = attack_speed
		left_yoyo_instance.string_slow = string_slow
		left_yoyo_instance.rotation_degrees -= 45
		left_yoyo_instance.charm = charm
		left_yoyo_instance.remove_camo = remove_camo
		
		var right_yoyo_instance = load("res://projectiles/yoyo.tscn").instantiate()
		right_yoyo_instance.character = self
		right_yoyo_instance.define_stats(damage, pierce, Vector2(), 0)
		right_yoyo_instance.position = $pos.position
		right_yoyo_instance.speed = attack_speed
		right_yoyo_instance.string_slow = string_slow
		right_yoyo_instance.rotation_degrees += 45
		right_yoyo_instance.charm = charm
		right_yoyo_instance.remove_camo = remove_camo
		
		add_child(left_yoyo_instance)
		add_child(right_yoyo_instance)

func _on_hitbox_area_entered(area: Area2D) -> void:
	current_pierce -= 1
	if current_pierce <= 0:
		$hitbox/collision.call_deferred("set", "disabled", true)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attacking = !attacking
	if anim_name == "idle":
		for node in get_children():
			if "yoyo" in node.name:
				node.queue_free()


func _on_anim_animation_changed(_old_name: StringName, new_name: StringName) -> void:
	if new_name == "shoot":
		attacking = true
	if new_name == "idle":
		for node in get_children():
			if "yoyo" in node.name:
				node.queue_free()

func attack_finished():
	current_pierce = pierce
	attack_counter += 1

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_started(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attack_finished()
	if anim_name == "idle":
		for node in get_children():
			if "yoyo" in node.name:
				node.queue_free()


func _on_dragon_timer_timeout() -> void:
	var dragon_instance: projectile_base = load("res://projectiles/dragon.tscn").instantiate()
	dragon_instance.character = self
	dragon_instance.define_stats(damage*2, 5, Vector2(), 0)
	dragon_instance.global_position = $dragon_pos.global_position
	get_parent().add_child(dragon_instance)
