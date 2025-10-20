extends character_base

var current_pierce = 2
var attack_counter = 0

var karma_explosion = false
var fireball = false
var double_attack = false
var slow = false
var energy_absorption = false
var karma_mirror = false
var perfect_vessel = false

var fireball_load

var sealing_amount = 0

# Kawaki
func _ready():
	super()
	damage = 1
	pierce = 2
	current_pierce = pierce
	attack_speed = 1
	range = 80
	character_name = "kawaki"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 200
	projectile = preload("res://projectiles/zoltraak.tscn")
	
	file = "res://data/kawaki_upgrades.json"
	json_as_text = FileAccess.get_file_as_string(file)
	upgrades = JSON.parse_string(json_as_text)

func reset_sealing():
	sealing_amount = 0
	if pierce > int(sealing_amount/3)*5:
		pierce -= int(sealing_amount/3)*5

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
			rotation = rotate_toward(rotation, 0, 0.5)
			$sprite.rotation = rotate_toward($sprite.rotation, 0, 0.5)
			return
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
		else:
			queue_free()

func enable_special_attack(attacks):
	if attacks == null:
		return
	for attack in attacks:
		match attack:
			"karma_explosion":
				karma_explosion = true
			"double_attack":
				double_attack = true
			"fireball":
				fireball = true
				fireball_load = load("res://projectiles/fireball.tscn")
				$fireball_timer.start()
			"slow":
				slow = true
			"energy_absorption":
				energy_absorption = true
				get_tree().current_scene.connect("round_ended", Callable(self, "reset_sealing"))
			"karma_mirror":
				karma_mirror = true
			"perfect_vessel":
				perfect_vessel = true

func shoot():
	var extra_damage = int(sealing_amount/3)*5
	pierce = extra_damage if extra_damage > pierce else pierce 
	if double_attack:
		var first_projectile_instance: projectile_base = projectile.instantiate()
		first_projectile_instance.define_stats(damage+extra_damage, pierce, global_transform.x.normalized(), rotation_degrees+90)
		first_projectile_instance.character = self
		first_projectile_instance.global_position = $bullet_pos2.global_position
		first_projectile_instance.karma_explosion = karma_explosion
		first_projectile_instance.slow = slow
		get_parent().add_child(first_projectile_instance)
		
		var second_projectile_instance: projectile_base = projectile.instantiate()
		second_projectile_instance.define_stats(damage+extra_damage, pierce, global_transform.x.normalized(), rotation_degrees+90)
		second_projectile_instance.character = self
		second_projectile_instance.global_position = $bullet_pos3.global_position
		second_projectile_instance.karma_explosion = karma_explosion
		second_projectile_instance.slow = slow
		get_parent().add_child(second_projectile_instance)
		return
	
	var projectile_instance: projectile_base = projectile.instantiate()
	projectile_instance.define_stats(damage+extra_damage, pierce, global_transform.x.normalized(), rotation_degrees+90)
	projectile_instance.character = self
	projectile_instance.global_position = $bullet_pos.global_position
	projectile_instance.karma_explosion = karma_explosion
	projectile_instance.slow = slow
	get_parent().add_child(projectile_instance)
	
	if energy_absorption:
		sealing_amount += 1
		if sealing_amount % 20 == 0 and karma_mirror:
			sealing_amount -= 20
			summon_karma_mirror()

func summon_karma_mirror():
	var karma_mirror_instance: projectile_base = load("res://projectiles/karma_mirror.tscn").instantiate()
	karma_mirror_instance.character = self
	karma_mirror_instance.upgraded = perfect_vessel
	karma_mirror_instance.define_stats(20, 999, Vector2(), 90)
	karma_mirror_instance.global_position = global_position
	get_parent().add_child(karma_mirror_instance)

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

func _on_fireball_timer_timeout() -> void:
	if $range_area.get_overlapping_areas() != []:
		var fireball_instance: projectile_base = fireball_load.instantiate()
		fireball_instance.define_stats(12, 99, global_transform.x.normalized(), rotation_degrees+90)
		fireball_instance.character = self
		fireball_instance.global_position = global_position
		get_parent().add_child(fireball_instance)
