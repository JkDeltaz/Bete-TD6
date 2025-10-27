extends Node2D

func _ready():
	Gui.visible = false
	SoundManager.play_music("main_music")


func _on_play_btn_pressed() -> void:
	await get_tree().create_timer(0.1).timeout
	SoundManager.play_sound("click_01")
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
