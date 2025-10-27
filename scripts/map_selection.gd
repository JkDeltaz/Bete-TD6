extends Node2D

@onready var main_menu_start = get_parent().get_node("main_menu_start")
var current_map

func _ready():
	Gui.visible = false
	$selection.visible = true
	$difficulty_selection.visible = false
	for map in $selection/maps.get_children():
		map.connect("pressed", Callable(self, "go_to_difficulty_settings").bind(map))

func go_to_difficulty_settings(map):
	$selection.visible = false
	$difficulty_selection.visible = true
	current_map = map
	SoundManager.play_sound("click_02")

func _on_go_back_pressed() -> void:
	if $selection.visible:
		main_menu_start.visible = true
		visible = false
	else:
		$selection.visible = true
		$difficulty_selection.visible = false
	SoundManager.play_sound("click_02")

func _on_easy_button_pressed() -> void:
	Global.difficulty = "easy"
	Global.current_max_round = 40
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	SoundManager.play_sound("click_02")

func _on_medium_button_pressed() -> void:
	Global.difficulty = "medium"
	Global.current_max_round = 60
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	SoundManager.play_sound("click_02")

func _on_hard_button_pressed() -> void:
	Global.difficulty = "hard"
	Global.current_max_round = 80
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	SoundManager.play_sound("click_02")
