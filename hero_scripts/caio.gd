extends hero_base

var current_pierce = 2
var attack_counter = 0

var lunahack_duration = 6
var lunahack_money = 0
var lunahack_connected = false
var single_bloon_connected = false

var first_lb_buff = false
var second_lb_buff = false

var nalaBloon_money = 1

var connected_round_ended = false

@onready var lunaHack_preload = preload("res://abilities/luna_hack.tscn")
@onready var lunaHackBuff_preload = preload("res://effects/lunaHack_buff.tscn")

@onready var nalaBloon_vfx = preload("res://visual_effects/nala_debuff.tscn")


# Caio
func _ready():
	damage = 1
	pierce = 1
	current_pierce = pierce
	attack_speed = 0.95
	range = 64
	character_name = "caio"
	current_level = 1

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 500
	super()

func _process(_delta):
	super(_delta)
	if get_tree() != null and not connected_round_ended:
		get_tree().current_scene.connect("round_ended", Callable(self, "round_ended"))
		connected_round_ended = true
		
	if current_level >= 3 and not lunahack_connected:
		lunahack_connected = true
		var lunaHack_instance = lunaHack_preload.instantiate()
		lunaHack_instance.character = self
		get_node("/root/Gui").get_node("left_side/abilities_node").add_child(lunaHack_instance)
	
	if current_level >= 5 and not first_lb_buff:
		lb_buff(1)
		first_lb_buff = true
	if current_level >= 9 and not second_lb_buff:
		lb_buff(2)
		second_lb_buff = true
	
	if current_level >= 10 and not single_bloon_connected:
		single_bloon_connected = true
		get_tree().current_scene.connect("single_bloon_spawned", Callable(self, "bloon_spawned"))
		lunahack_duration = 10
		lunahack_money = 1
	if current_level >= 7 and $nala_debuff_timer.is_stopped():
		$nala_debuff_timer.start()
	if current_level >= 16:
		$nala_debuff_timer.wait_time = 1
		nalaBloon_money = 2
	if current_level >= 20:
		lunahack_duration = 20
		lunahack_money = 3

func look_at_bloon(bloon):
	pass

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "default_ability":
		$anim.play("default_idle")
	elif anim_name == "max_ability":
		$anim.play("max_idle")

func round_ended():
	play_anim("ability")
	if current_level >= 1 and current_level < 2:
		Global.action_points += 70
	elif current_level >= 2 and current_level < 8:
		Global.action_points += 100
	elif current_level >= 8 and current_level < 11:
		Global.action_points += 250
	elif current_level >= 11 and current_level < 15:
		Global.action_points += 1000
	elif current_level >= 15 and current_level < 17:
		Global.action_points += 2500
	elif current_level >= 17 and current_level < 19:
		Global.action_points += 5000
	else:
		Global.action_points += 6000
	
	if current_level >= 4 and current_level < 14:
		Global.current_hp += 5
	elif current_level >= 14:
		Global.current_hp += 10

func lb_buff(level):
	for character in get_parent().get_children():
		if character.name == "locomotive_breath":
			character.value *= 1.1 if level == 5 else 1.2

func lunaHack():
	var close_characters = $detect_characters.get_overlapping_areas()
	for character_area in close_characters:
		var lunaHackBuff_instance = lunaHackBuff_preload.instantiate() 
		lunaHackBuff_instance.time_remaining = lunahack_duration
		lunaHackBuff_instance.money = lunahack_money
		character_area.get_parent().add_child(lunaHackBuff_instance)

func bloon_spawned():
	if current_level >= 6 and current_level < 12:
		Global.action_points += 1
	elif current_level == 12:
		Global.action_points += 2
	elif current_level == 13: 
		Global.action_points += 3


func _on_nala_debuff_timer_timeout() -> void:
	var bloons_in_screen = get_tree().current_scene.get_child(0).get_node("map_path").get_children()
	if bloons_in_screen != []:
		var random_int = randi_range(0, len(bloons_in_screen)-1)
		var debuffed_bloon: base_bloon = bloons_in_screen[random_int]
		
		debuffed_bloon.set_debuff("remove_layers", nalaBloon_money, 9999, nalaBloon_vfx)
