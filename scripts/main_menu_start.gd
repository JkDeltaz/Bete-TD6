extends Node2D

@onready var map_selection = get_parent().get_node("map_selection")
@onready var hero_selection = get_parent().get_node("hero_selection")

func _process(_delta):
	for portrait in $selectHero/hero_portraits.get_children():
		if Global.selected_hero in portrait.name:
			portrait.visible = true
		else:
			portrait.visible = false

func _on_select_map_btn_pressed() -> void:
	visible = false
	map_selection.visible = true
	SoundManager.play_sound("click_02")

func _on_select_hero_pressed() -> void:
	visible = false
	hero_selection.visible = true
	hero_selection.show_selection()
	SoundManager.play_sound("click_02")
