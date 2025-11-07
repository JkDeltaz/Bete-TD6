extends Node2D

func _ready():
	Gui.visible = false
	if self.name == "menu":
		SoundManager.play_music("main_music")
	else:
		SoundManager.play_music("Nelson Fight")

func _process(delta):
	if self.name == "false_menu":
		$armarios.global_position.x += 500*delta
		if $armarios.global_position.x >= 1760:
			$armarios.global_position.x = 0

func _on_play_btn_pressed() -> void:
	if self.name == "menu":
		await get_tree().create_timer(0.1).timeout
		SoundManager.play_sound("click_01")
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	else:
		await get_tree().create_timer(0.1).timeout
		SoundManager.play_sound("click_01")
		get_tree().change_scene_to_file("res://scenes/cutscene.tscn")
