extends Node2D

func _ready() -> void:
	SoundManager.stop_music()

func _process(_delta):
	if Input.is_action_just_pressed("left_mouse"):
		_on_audio_finished()

func _on_audio_finished() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
