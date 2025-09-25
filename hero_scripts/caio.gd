extends hero_base

var current_pierce = 2
var attack_counter = 0

var lunahack_duration = 6
var lunahack_money = 0

var connected_round_ended = false

@onready var lunaHack_preload = preload("res://abilities/luna_hack.tscn")
@onready var lunaHackBuff_preload = preload("res://effects/lunaHack_buff.tscn")

# Caio
func _ready():
	damage = 1
	pierce = 1
	current_pierce = pierce
	attack_speed = 0.95
	range = 64
	character_name = "caio"
	current_level = 2

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 200
	super()

func _process(_delta):
	super(_delta)
	if get_tree() != null and not connected_round_ended:
		get_tree().current_scene.connect("round_ended", Callable(self, "round_ended"))
		connected_round_ended = true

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

func give_exp(exp):
	var previous_level = current_level
	super(exp)
	if current_level > previous_level:
		level_up()

func level_up():
	if current_level == 3:
		var lunaHack_instance = lunaHack_preload.instantiate()
		lunaHack_instance.character = self
		get_node("/root/Gui").get_node("left_side/abilities_node").add_child(lunaHack_instance)
	if current_level == 10:
		get_tree().current_scene.connect("single_bloon_spawned", Callable(self, "bloon_spawned"))
		lunahack_duration = 10
		lunahack_money = 1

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
