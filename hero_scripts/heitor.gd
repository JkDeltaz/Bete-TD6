extends hero_base

var current_pierce = 2
var attack_counter = 0

var amplificador_damage = 0
var amplificador_pierce = 0
var amplificador_speed = 0.2 # Porcentagem

var melodia_damage = 2
var melodia_pierce = 1
var melodia_amount = 1

var thunder_damage = 4
var thunder_paralysis = 1
var thunder_speed_buff = 0.25
var thunder_lvl_9 = false # permite atingir bloons camuflados e chumbo
var thunder_full_map = false # permite atingir o mapa inteiro


var amplificador_buff = preload("res://effects/amplificador_buff.tscn")
var melody = preload("res://projectiles/music_note.tscn")

@onready var thunder_ability_preload = preload("res://abilities/thunder.tscn")
@onready var thunder_preload = preload("res://projectiles/thunder.tscn")

# Heitor
func _ready():
	damage = 1
	pierce = 1
	current_pierce = pierce
	attack_speed = 0.8
	range = 64
	character_name = "heitor"
	current_level = 1

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 500
	super()
	
	for character in $detect_characters.get_overlapping_areas():
		if character.has_node("amplificador_buff"):
			character.get_node("amplificador_buff").update(amplificador_damage, amplificador_pierce, amplificador_speed)
			continue
		var amplificador_instance = amplificador_buff.instantiate()
		amplificador_instance.name = "amplificador_buff"
		amplificador_instance.character = self
		amplificador_instance.increase_damage_amount = 0
		amplificador_instance.increase_pierce_amount = 0
		amplificador_instance.increase_speed_amount = 0.2 
		character.add_child(amplificador_instance)
		amplificador_buff.update(amplificador_damage, amplificador_pierce, amplificador_speed)


func _process(_delta):
	super(_delta)

func give_exp(exp):
	var last_level = current_level
	super(exp)
	
	if current_level == last_level:
		return
	
	if current_level == 2:
		melodia_damage += 1
	if current_level == 3:
		melodia_amount = 2
	if current_level == 4:
		melodia_pierce += 1
	if current_level == 5:
		var thunder_instance = thunder_ability_preload.instantiate()
		thunder_instance.character = self
		get_node("/root/Gui").get_node("left_side/abilities_node").add_child(thunder_instance)
	if current_level == 6:
		melodia_damage += 1
	if current_level == 7:
		$attack_timer.wait_time -= 0.1
	if current_level == 8:
		amplificador_pierce += 1
		update_amplificador()
	if current_level == 9:
		boost_thunder(9)
	if current_level == 10:
		amplificador_speed = 0.3
		update_amplificador()
	if current_level == 11:
		melodia_pierce += 1
	if current_level == 12:
		melodia_damage += 1
	if current_level == 13:
		$attack_timer.wait_time -= 0.05
	if current_level == 14:
		amplificador_damage += 1
		update_amplificador()
	if current_level == 15:
		boost_thunder(15)
	if current_level == 16:
		melodia_pierce += 1
	if current_level == 17:
		can_pop_lead = true
	if current_level == 18:
		amplificador_pierce += 1
		update_amplificador()
	if current_level == 19:
		melodia_amount = 3
	if current_level == 20:
		boost_thunder(20)

func update_upgrades():
	if current_level == 2:
		melodia_damage += 1
	if current_level == 3:
		melodia_amount = 2
	if current_level == 4:
		melodia_pierce += 1
	if current_level == 5:
		var thunder_instance = thunder_ability_preload.instantiate()
		thunder_instance.character = self
		get_node("/root/Gui").get_node("left_side/abilities_node").add_child(thunder_instance)
	if current_level == 6:
		melodia_damage += 1
	if current_level == 7:
		$attack_timer.wait_time -= 0.1
	if current_level == 8:
		amplificador_pierce += 1
		update_amplificador()
	if current_level == 9:
		boost_thunder(9)
	if current_level == 10:
		amplificador_speed = 0.3
		update_amplificador()
	if current_level == 11:
		melodia_pierce += 1
	if current_level == 12:
		melodia_damage += 1
	if current_level == 13:
		$attack_timer.wait_time -= 0.05
	if current_level == 14:
		amplificador_damage += 1
		update_amplificador()
	if current_level == 15:
		boost_thunder(15)
	if current_level == 16:
		melodia_pierce += 1
	if current_level == 17:
		can_pop_lead = true
	if current_level == 18:
		amplificador_pierce += 1
		update_amplificador()
	if current_level == 19:
		melodia_amount = 3
	if current_level == 20:
		boost_thunder(20)

func boost_thunder(level):
	if level == 9:
		thunder_lvl_9 = true
		thunder_damage = 12
	if level == 15:
		thunder_paralysis = 2
	if level == 20:
		range = 1000
		thunder_paralysis = 3
		thunder_speed_buff = 0.69

func look_at_bloon(bloon):
	pass

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "default_ability":
		$anim.play("default_idle")
	elif anim_name == "max_ability":
		$anim.play("max_idle")

func shoot():
	if not $range_area.get_overlapping_areas():
		return
	
	var melody_instance = melody.instantiate()
	melody_instance.define_stats(melodia_damage, melodia_pierce, global_transform.x.normalized(), 0)
	melody_instance.global_position = $first_melody.global_position
	melody_instance.character = self
	get_parent().add_child(melody_instance)
	
	if melodia_amount >= 2:
		melody_instance = melody.instantiate()
		melody_instance.define_stats(melodia_damage, melodia_pierce, global_transform.x.normalized(), 0)
		melody_instance.global_position = $second_melody.global_position
		melody_instance.character = self
		get_parent().add_child(melody_instance)
		await get_tree().create_timer(0.02).timeout
	if melodia_amount >= 3:
		melody_instance = melody.instantiate()
		melody_instance.define_stats(melodia_damage, melodia_pierce, global_transform.x.normalized(), 0)
		melody_instance.global_position = $third_melody.global_position
		melody_instance.character = self
		get_parent().add_child(melody_instance)
		await get_tree().create_timer(0.02).timeout

func _on_attack_timer_timeout() -> void:
	shoot()

func thunder():
	$range_area.set_collision_mask_value(7, true)
	await get_tree().create_timer(0.05).timeout
	for bloon_area in $range_area.get_overlapping_areas():
		var thunder_instance = thunder_preload.instantiate()
		thunder_instance.character = self
		thunder_instance.global_position = bloon_area.global_position
		thunder_instance.lead_camo = thunder_lvl_9
		thunder_instance.paralysis = thunder_paralysis
		
		thunder_instance.define_stats(thunder_damage, 30, global_transform.x.normalized(), 0)
		get_parent().add_child(thunder_instance)
	$range_area.set_collision_mask_value(7, false)


func _on_detect_characters_area_entered(area: Area2D) -> void:
	var character = area.get_parent()
	if character.has_node("amplificador_buff"):
		character.get_node("amplificador_buff").update(amplificador_damage, amplificador_pierce, amplificador_speed)
		return
	var amplificador_instance = amplificador_buff.instantiate()
	amplificador_instance.name = "amplificador_buff"
	amplificador_instance.character = self
	amplificador_instance.increase_damage_amount = 0
	amplificador_instance.increase_pierce_amount = 0
	amplificador_instance.increase_speed_amount = 0.2 
	character.add_child(amplificador_instance)
	amplificador_instance.update(amplificador_damage, amplificador_pierce, amplificador_speed)

func update_amplificador():
	for character in $detect_characters.get_overlapping_areas():
		character = character.get_parent()
		if character.has_node("amplificador_buff"):
			character.get_node("amplificador_buff").update(amplificador_damage, amplificador_pierce, amplificador_speed)
			continue
		var amplificador_instance = amplificador_buff.instantiate()
		amplificador_instance.name = "amplificador_buff"
		amplificador_instance.character = self
		amplificador_instance.increase_damage_amount = 0
		amplificador_instance.increase_pierce_amount = 0
		amplificador_instance.increase_speed_amount = 0.2 
		character.add_child(amplificador_instance)
		amplificador_buff.update(amplificador_damage, amplificador_pierce, amplificador_speed)
