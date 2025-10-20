extends hero_base

var current_pierce = 2
var attack_counter = 0

var shotgun_knockback = 0.2

var crit_rate = 0

var resenha_active = false
var resenha_damage = 3
var resenha_attack_speed = 0.3
var resenha_knockback = 0.2
var resenha_duration = 6

var ally_speed = 1
var ally_health = 10
var ally_damage = 1
var ally_camo = false
var ally_lead = false

var can_look = true

var money_chance = 0

# Miguel
func _ready():
	damage = 2
	pierce = 50
	current_pierce = pierce
	attack_speed = 0.7
	range = 40
	character_name = "miguel"
	current_level = 1

	can_pop_camo = false
	can_pop_lead = true

	current_priority = "first"

	cost = 500
	super()


func _process(_delta):
	$range_area.get_node("collision").shape.radius = range*5
	$circle_sprite.scale = Vector2(range*0.075, range*0.075)
	if $anim.current_animation != "default_idle" and $anim.current_animation != "max_idle":
		$anim.speed_scale = attack_speed
	else:
		$anim.speed_scale = 1
	
	if not buying:
		var bloons = range_area.get_overlapping_areas()
		if !bloons and "ability" not in $anim.current_animation:
			await get_tree().create_timer(0.02).timeout
			play_anim("idle")
			if get_tree().current_scene.get_child(0).get_node("map_path").get_children() == []:
				rotation = rotate_toward(rotation, 0, 0.5)
				$sprite.rotation = rotate_toward($sprite.rotation, 0, 0.5)
			return
		else:
			if resenha_active:
				$anim.play("ability_shoot")
			else:
				play_anim("shoot")
			$sprite.rotation = -89.5
		
		if not attacking and bloons != [] and can_look:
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
		else:
			queue_free()

func give_exp(exp):
	var last_level = current_level
	super(exp)
	
	if current_level == last_level:
		return
	
	if current_level == 2:
		damage += 2
		shotgun_knockback += 0.18
	if current_level == 3:
		var resenha_instance: ability_base = load("res://abilities/resenha.tscn").instantiate()
		resenha_instance.character = self
		get_node("/root/Gui").get_node("left_side/abilities_node").add_child(resenha_instance)
		
		$resenha_timer.connect("timeout", Callable(self, "resenha"))
	if current_level == 4:
		range *= 1.2
		$hitbox.scale *= 1.2
		$shotgun.scale *= 1.2
	if current_level == 5:
		attack_speed += 0.2
	if current_level == 6:
		shotgun_knockback += 0.25
	if current_level == 7:
		damage += 2
	if current_level == 8:
		crit_rate = 0.1
	if current_level == 9:
		pass
	if current_level == 10:
		money_chance = 0.2
	if current_level == 11:
		buff_resenha_allies()
	if current_level == 12:
		shotgun_knockback += 0.3
	if current_level == 13:
		crit_rate = 0.2
	if current_level == 14:
		damage += 2
	if current_level == 15:
		resenha_duration = 10
	if current_level == 16:
		buff_resenha_allies()
	if current_level == 17:
		range *= 1.2
		$hitbox.scale *= 1.2
		$shotgun.scale *= 1.2
	if current_level == 18:
		crit_rate = 0.3
	if current_level == 19:
		money_chance = 0.4
	if current_level == 20:
		pass

func update_upgrades():
	if current_level == 2:
		damage += 2
		shotgun_knockback += 0.18
	if current_level == 3:
		var resenha_instance: ability_base = load("res://abilities/resenha.tscn").instantiate()
		resenha_instance.character = self
		get_node("/root/Gui").get_node("left_side/abilities_node").add_child(resenha_instance)
		
		$resenha_timer.connect("timeout", Callable(self, "resenha"))
	if current_level == 4:
		range *= 1.2
		$hitbox.scale *= 1.2
		$shotgun.scale *= 1.2
	if current_level == 5:
		attack_speed += 0.2
	if current_level == 6:
		shotgun_knockback += 0.2
	if current_level == 7:
		damage += 2
	if current_level == 8:
		crit_rate = 0.1
	if current_level == 9:
		pass
	if current_level == 10:
		money_chance = 0.2
	if current_level == 11:
		buff_resenha_allies()
	if current_level == 12:
		shotgun_knockback += 0.1
	if current_level == 13:
		crit_rate = 0.2
	if current_level == 14:
		damage += 2
	if current_level == 15:
		resenha_duration = 10
	if current_level == 16:
		buff_resenha_allies()
	if current_level == 17:
		range *= 1.2
		$hitbox.scale *= 1.2
		$shotgun.scale *= 1.2
	if current_level == 18:
		crit_rate = 0.3
	if current_level == 19:
		money_chance = 0.4
	if current_level == 20:
		pass

func resenha():
	resenha_active = !resenha_active
	
	if current_level == 20:
		
		if not resenha_active:
			damage -= damage*2
			attack_speed -= attack_speed*2
			shotgun_knockback -= shotgun_knockback
			crit_rate -= crit_rate*2
			money_chance = 0.4
			return
		
		damage *= 3
		#damage *= 3
		attack_speed *= 3
		shotgun_knockback *= 2
		crit_rate *= 3
		money_chance = 0.96
		$resenha_timer.wait_time = 10
		$resenha_timer.start()
		$anim.play("default_ability")
		summon_allies()
		
		return
	
	if not resenha_active:
		damage -= 3 if current_level < 15 else damage
		attack_speed -= 0.5 if current_level < 15 else attack_speed
		shotgun_knockback -= 0.12 if current_level < 15 else shotgun_knockback
		return
	
	damage += resenha_damage if current_level < 15 else damage
	attack_speed += resenha_attack_speed if current_level < 15 else damage
	shotgun_knockback += resenha_knockback if current_level < 15 else damage
	summon_allies()
	$anim.play("default_ability")
	$resenha_timer.wait_time = resenha_duration
	$resenha_timer.start()

func summon_allies():
	for i in range(current_level):
		var ally_instance: ally_base = load("res://allies/miguel_ally.tscn").instantiate()
		ally_instance.speed = ally_speed
		ally_instance.health = ally_health
		ally_instance.damage = ally_damage
		ally_instance.character = self
		ally_instance.can_pop_camo = ally_camo
		ally_instance.can_pop_lead = ally_lead
		
		get_tree().current_scene.get_child(0).get_node("map_path").add_child(ally_instance)
		await get_tree().create_timer(0.6).timeout

func buff_resenha_allies():
	if current_level == 11:
		ally_damage += 2
		ally_health += 5
		ally_camo = true
	else:
		ally_lead = true


func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "default_ability":
		$anim.play("default_idle")
		attack_speed = last_speed
	elif anim_name == "max_ability":
		$anim.play("max_idle")

func shoot():
	if not $range_area.get_overlapping_areas():
		return
	
	$shotgun/anim.play("default_shoot")


func _on_hitbox_area_entered(area: Area2D) -> void:
	var bloon: base_bloon = area.get_parent()
	current_pierce -= 1
	if current_pierce <= 0:
		$hitbox/collision.call_deferred("set", "disabled", true)
	
	if randf() <= money_chance:
		Global.action_points += current_level
	
	if randf() <= crit_rate:
		bloon.damage_bloon(null, damage)
	
	bloon.set_debuff("knockback", shotgun_knockback, 0.1, null)

var last_speed
func _on_anim_animation_started(anim_name: StringName) -> void:
	last_speed = attack_speed
	if anim_name == "default_ability":
		attack_speed = 1
