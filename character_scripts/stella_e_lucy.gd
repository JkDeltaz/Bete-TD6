extends character_base

var current_pierce = 2
var attack_counter = 0

var fireball_load = load("res://projectiles/stella_fireball.tscn")

var burn = false
var explosion = false
var lucy = false
var lucy_tentacles = false
var lucy_transformation = false

var tentacle_on_screen = false

# Stella e Lucy
func _ready():
	super()
	damage = 1
	pierce = 1
	current_pierce = pierce
	attack_speed = 1
	range = 80
	character_name = "stella"
	$lucy_sprite.visible = false
	
	
	can_pop_camo = false
	can_pop_lead = true

	current_priority = "first"

	cost = 500
	projectile = preload("res://projectiles/zoltraak.tscn")
	
	file = "res://data/stella_upgrades.json"
	json_as_text = FileAccess.get_file_as_string(file)
	upgrades = JSON.parse_string(json_as_text)
	$hitbox/collision.disabled = true
	$tentacles.visible = false
	$lumos.visible = false

func _process(_delta):
	manage_popping_types()
	$range_area.get_node("collision").shape.radius = range*5
	$circle_sprite.scale = Vector2(range*0.075, range*0.075)
	if $anim.current_animation != "idle":
		$anim.speed_scale = attack_speed
	else:
		$anim.speed_scale = 1
	
	if $lumos.visible:
		for bloon_area in $range_area.get_overlapping_areas():
			var bloon = bloon_area.get_parent()
			if bloon.camo:
				bloon.set_camo(false)
	
	if not lucy_tentacles:
		$hitbox/collision.disabled = true
	
	if tentacle_on_screen:
		$tentacles.visible = $range_area.get_overlapping_areas() != []
	
	
	if lucy and not lucy_transformation:
		$lucy_sprite.visible = true
	else:
		$lucy_sprite.visible = false
	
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
			#$lucy_sprite.rotation = rotate_toward($lucy_sprite.rotation, 0, 0.5)
			return
		else:
			$anim.play("shoot")
			$lucy_sprite.rotation = -89.5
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
			"burn":
				burn = true
			"explosion":
				explosion = true
			"fire_serpent":
				var boitata: ability_base = load("res://abilities/boitata.tscn").instantiate()
				boitata.character = self
				get_node("/root/Gui").get_node("left_side/abilities_node").add_child(boitata)
			"enable_lucy":
				lucy = true
			"lucy_tentacles":
				lucy_tentacles = true
				$tentacle_timer.start()
			"lucy_transformation":
				lucy_transformation = true
				summon_dog()
			"petrificus":
				$petrificus_timer.start()
			"lumos":
				$lumos_timer.start()
				lumos()
			"expulso":
				$expulso_timer.start()
			"avada_kedavra":
				$avada_kedavra_timer.start()

func shoot():
	var fireball_instance: projectile_base = fireball_load.instantiate()
	fireball_instance.define_stats(damage, pierce, global_transform.x.normalized(), rotation_degrees)
	fireball_instance.character = self
	fireball_instance.global_position = $fire_pos.global_position
	fireball_instance.burn = burn
	fireball_instance.explosion = explosion
	get_parent().add_child(fireball_instance)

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


func _on_tentacle_timer_timeout() -> void:
	if $range_area.get_overlapping_areas() == []:
		return
	$tentacles.visible = true
	$tentacles/anim.play("default")
	tentacle_on_screen = true


func summon_dog() -> void:
	if not get_tree().current_scene.ongoing_round:
		return
	var dog_instance: projectile_base = load("res://projectiles/dog.tscn").instantiate()
	dog_instance.define_stats(20, 200, global_transform.x.normalized(), 0)
	dog_instance.character = self
	dog_instance.global_position = global_position
	$lucy_sprite.visible = false
	get_parent().add_child(dog_instance)
	


func tentacle_finished(_anim_name: StringName) -> void:
	tentacle_on_screen = false


func _on_petrificus_timer_timeout() -> void:
	if $range_area.get_overlapping_areas() == []:
		return
	
	var petrificus_instance: projectile_base = load("res://projectiles/spell.tscn").instantiate()
	petrificus_instance.define_stats(0, 50, global_transform.x.normalized(), rotation_degrees)
	petrificus_instance.global_position = $spell_pos.global_position
	petrificus_instance.effect = "petrificus"
	petrificus_instance.character = self
	get_parent().add_child(petrificus_instance)


func lumos():
	$lumos.global_position = Vector2(global_position.x, global_position.y-150)
	if $lumos.visible:
		$lumos/lumos_anim.play("fade_out")
	else:
		$lumos.visible = true
		$lumos/lumos_anim.play("fade_in")
	

func _on_range_area_area_entered(area: Area2D) -> void:
	var bloon: base_bloon = area.get_parent()
	if $lumos.visible:
		bloon.set_camo(false)


func _on_lumos_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fade_in":
		$lumos/lumos_anim.play("default")
	if anim_name == "fade_out":
		$lumos.visible = false


func _on_expulso_timer_timeout() -> void:
	if $range_area.get_overlapping_areas() == []:
		return
	
	var expulso_instance: projectile_base = load("res://projectiles/spell.tscn").instantiate()
	expulso_instance.define_stats(0, 50, global_transform.x.normalized(), rotation_degrees)
	expulso_instance.global_position = $spell_pos.global_position
	expulso_instance.effect = "expulso"
	expulso_instance.character = self
	get_parent().add_child(expulso_instance)

# AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
func _on_avada_kedavra_timer_timeout() -> void:
	if $range_area.get_overlapping_areas() == []:
		return
	
	var avada_kedavra_instance: projectile_base = load("res://projectiles/spell.tscn").instantiate()
	avada_kedavra_instance.define_stats(1810, 1, global_transform.x.normalized(), rotation_degrees)
	avada_kedavra_instance.global_position = $spell_pos.global_position
	avada_kedavra_instance.effect = "avada_kedavra"
	avada_kedavra_instance.character = self
	get_parent().add_child(avada_kedavra_instance)
