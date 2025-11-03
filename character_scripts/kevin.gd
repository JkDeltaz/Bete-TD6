extends character_base

var current_pierce = 2
var attack_counter = 0

var explosion = preload("res://projectiles/stella_explosion.tscn")

var area_damage = false
var knockback = false

var critical_rate = false

var tadenita = false
var rubber = false
var kevin_11000 = false

# Kevin
func _ready():
	super()
	damage = 1
	pierce = 2
	current_pierce = pierce
	attack_speed = 2
	range = 30
	character_name = "kevin"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 400
	
	file = "res://data/kevin_upgrades.json"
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
			if $anim.current_animation != "ability":
				if get_tree().current_scene.ongoing_round:
					if rubber or kevin_11000 or tadenita:
						$anim.play("colourless_attack_idle")
					else:
						$anim.play("ability_idle")
				else:
					$anim.play("idle")
			if get_tree().current_scene.get_child(0).get_node("map_path").get_children() == []:
				rotation = rotate_toward(rotation, 0, 0.5)
				$sprite.rotation = rotate_toward($sprite.rotation, 0, 0.5)
			return
		else:
			if $anim.current_animation != "ability":
				if rubber or kevin_11000 or tadenita:
					$anim.play("colourless_shoot")
				else:
					$anim.play("shoot")
				$sprite.rotation = -89.5
		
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
			get_tree().current_scene.connect("round_started_signal", $anim.play.bind("ability"))
			
		else:
			queue_free()
	manage_color()

func manage_color():
	if rubber:
		$sprite.modulate = Color(0.148, 0.148, 0.148, 1)
	elif tadenita:
		$sprite.modulate = Color(0.455, 0.8, 0.557, 1.0)
	elif kevin_11000:
		$sprite.modulate = lerp($sprite.modulate, Color(randf(), randf(), randf(), 1), 0.05)

func enable_special_attack(attacks):
	if attacks == null:
		return
	for attack in attacks:
		match attack:
			"area_damage":
				area_damage = true
			"knockback":
				knockback = true
				rubber = true
			"enable_crits":
				critical_rate = true
			"kevin_11000":
				kevin_11000 = true
			"tadenita":
				tadenita = true

func absorb_dna(_args):
	for character_area in $detect_characters.get_overlapping_areas():
		var character = character_area.get_parent()
		if character == self:
			continue
		
		damage += character.damage*0.1
		attack_speed += character.attack_speed*0.1

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "shoot" or anim_name == "throw":
		attacking = !attacking

func _on_anim_animation_changed(_old_name: StringName, new_name: StringName) -> void:
	if new_name == "shoot" or new_name == "throw":
		attacking = true

var initial_attack_speed = attack_speed
func attack_finished():
	current_pierce = pierce
	attack_counter += 1


func _on_hitbox_area_entered(area: Area2D) -> void:
	var bloon: base_bloon = area.get_parent()
	
	if area_damage:
		var explosion_instance: projectile_base = explosion.instantiate()
		explosion_instance.character = self
		explosion_instance.define_stats(damage, 10, Vector2(), 0)
		explosion_instance.global_position = bloon.global_position
		explosion_instance.get_node("sprite").modulate = Color(0.3, 0.3, 0.3, 1)
		explosion_instance.remove_burn()
		get_parent().call_deferred("add_child", explosion_instance)

	if knockback:
		if not bloon.ovni:
			bloon.set_debuff("knockback", 0.1, 1, null)
		else:
			bloon.set_debuff("knockback", 0.01, 1, null)
	
	if critical_rate and randi_range(1, 100) < 20:
		bloon.damage_bloon(null, damage)
