extends CanvasLayer

@onready var hp_text = $left_side/hp_node/hp_text
@onready var action_points_text = $left_side/action_points_node/action_points_text
@onready var current_round_text = $right_side/round_node/current_round_text

func _process(_delta):
	hp_text.text = str(Global.current_hp)+"/"+str(Global.max_hp)
	action_points_text.text = "PA: " + str(Global.action_points)
	current_round_text.text = str(Global.current_round)+"/"+str(Global.current_max_round)
	
	if $right_side/nextRoundBtn.button_pressed:
		$right_side/nextRoundBtn.scale = Vector2(0.4, 0.4)
	else:
		$right_side/nextRoundBtn.scale = Vector2(0.5, 0.5)

func show_character_menu(character):
	if character.character_name in ["elizabete", "caio", "heitor", "miguel", "tiago", "julio"]:
		$right_side/hero_upgrade_node.show_character_menu(character)
	else:
		$right_side/upgrade_node.show_character_menu(character)

func _on_open_shop_pressed() -> void:
	pass

func _on_next_round_btn_pressed() -> void:
	get_tree().current_scene.start_round()

func _on_auto_play_btn_toggled(toggled_on: bool) -> void:
	Global.autoplay = toggled_on
	if toggled_on:
		$right_side/autoPlayBtn.modulate = "57cc00"
	else:
		$right_side/autoPlayBtn.modulate = "ffffff"


func _on_fast_foward_btn_toggled(toggled_on: bool) -> void:
	Global.set_fast_foward(toggled_on)
