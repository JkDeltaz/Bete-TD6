extends Node2D

var retry_cost = 200

func gameover():
	visible = true
	get_tree().paused = true
	$round_text.text = "Rodada " + str(Global.current_round)
	SoundManager.play_sound("defeat")


func _on_home_button_pressed() -> void:
	Global.current_round = 1
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	visible = false
	match_hp()
	SoundManager.play_sound("click_01")


func _on_reset_button_pressed() -> void:
	Global.current_round = 1
	get_tree().paused = false
	get_tree().reload_current_scene()
	visible = false
	match_hp()
	SoundManager.play_sound("click_01")
 
func _on_continue_button_pressed() -> void:
	if Global.golds >= retry_cost:
		get_tree().paused = false
		visible = false
		for bloon in get_tree().current_scene.get_child(0).get_node("map_path").get_children():
			if is_instance_valid(bloon) and bloon != null:
				bloon.delete()
		Global.current_round -= 1
		match_hp()
		SoundManager.play_sound("click_01")
		Global.golds -= retry_cost
		retry_cost *= 2

func match_hp():
	match Global.difficulty:
		"easy":
			Global.max_hp = 200
		"medium":
			Global.max_hp = 150
		"hard":
			Global.max_hp = 100
	Global.current_hp = Global.max_hp
