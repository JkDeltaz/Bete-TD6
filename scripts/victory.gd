extends Node2D

func victory():
	match Global.difficulty:
		"easy":
			Global.golds += 100
		"medium":
			Global.golds += 200
		"hard":
			Global.golds += 300
	visible = true
	get_tree().paused = true
	$round_text.text = "Rodada " + str(Global.current_round-1)
	SoundManager.play_sound("victory")
	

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

func match_hp():
	match Global.difficulty:
		"easy":
			Global.max_hp = 200
		"medium":
			Global.max_hp = 150
		"hard":
			Global.max_hp = 100
	Global.current_hp = Global.max_hp
