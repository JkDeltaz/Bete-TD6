extends character_base

var current_pierce = 2

var attack_counter = 0

var infection = false
var throw = false

var throwing_shovel = false
var only_throwing = false
var go_back = false
var slowing = false
var remove_camo = false
var controlled_impact = false
var stun = false

var ricochet = false

@onready var shovel_preload = preload("res://projectiles/shovel.tscn")

# Kurumi
func _ready():
	super()
	damage = 1
	pierce = 2
	current_pierce = pierce
	attack_speed = 0.8
	range = 32
	character_name = "kurumi"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 300
	
	file = "res://data/kurumi_upgrades.json"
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
	
	if only_throwing:
		$throw_timer.wait_time = attack_speed-0.1
	
	if controlled_impact:
		damage = 0
	
	if not buying:
		var bloons = range_area.get_overlapping_areas()
		
		for bloon in bloons:
			if bloon.get_parent().camo == true and not can_pop_camo:
				bloons.erase(bloon) 
		
		range_area.get_node("collision").shape.radius = range*5

		if !bloons:
			if not throwing_shovel:
				$anim.play("idle")
				rotation = rotate_toward(rotation, 0, 0.5)
				$sprite.rotation = rotate_toward($sprite.rotation, 0, 0.5)
			return
		elif not throwing_shovel:
			$anim.play("shoot")
			$sprite.rotation = -90
		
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
			"infection":
				infection = true
			"allow_throwing":
				throw = true
				$throw_timer.start()
			"go_back":
				go_back = true
			"ricochet":
				$throw_timer.wait_time = 2.5
				ricochet = true
			"only_throwing":
				only_throwing = true
			"slowing":
				slowing = true
			"remove_camo":
				remove_camo = true
			"controlled_impact":
				damage = 0
				controlled_impact = true
			"enable_stun":
				stun = true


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
	throwing_shovel = false
	
	if attack_counter >= 10 and infection and $infection_timer.is_stopped():
		$infection_timer.start()
		initial_attack_speed = attack_speed
		attack_speed += attack_speed*0.5
		attack_counter = 0

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)


func _on_infection_timer_timeout() -> void:
	attack_speed -= (attack_speed - initial_attack_speed)

func throw_shovel() -> void:
	if $range_area.get_overlapping_areas() != []:
		throwing_shovel = true
		$anim.play("throw")
	
		var shovel_instance: projectile_base = shovel_preload.instantiate()
		shovel_instance.character = self
		shovel_instance.define_stats(damage, pierce*5, global_transform.x.normalized(), rotation_degrees-90)
		shovel_instance.global_position = $shovel_pos.global_position
		shovel_instance.go_back = go_back
		shovel_instance.ricochet = ricochet
		shovel_instance.slowing = slowing
		shovel_instance.remove_camo = remove_camo
		shovel_instance.stun = stun
		
		
		get_parent().add_child(shovel_instance)


func _on_hitbox_area_entered(area: Area2D) -> void:
	var bloon: base_bloon = area.get_parent()
	if slowing:
		bloon.set_debuff("slow", 0.8, 2, null)
	if stun:
		bloon.set_debuff("remove_regrow", 1, 3, null)
		bloon.set_debuff("stun", 0.3, 0.1, null)
	if remove_camo and bloon.camo == true:
		bloon.set_camo(false)
