extends Node2D

func _ready() -> void:
	SoundManager.stop_music()

func _on_audio_finished() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
