extends Node2D

@onready var main_menu_start = get_parent().get_node("main_menu_start")
var selected_hero = "bete"

var file = "res://data/"+selected_hero+"_upgrades.json"
var json_as_text = FileAccess.get_file_as_string(file)
var hero_upgrades = JSON.parse_string(json_as_text)

var hero_list = ["caio", "bete", "miguel", "heitor"]

func _ready():
	Gui.visible = false

func _on_go_back_pressed() -> void:
	main_menu_start.visible = true
	visible = false
	SoundManager.play_sound("click_02")

func show_selection():
	visible = true
	var file = "res://data/"+selected_hero+"_upgrades.json"
	var json_as_text = FileAccess.get_file_as_string(file)
	var hero_upgrades = JSON.parse_string(json_as_text)
	
	for portrait in $portraits.get_children():
		if selected_hero in portrait.name:
			portrait.visible = true
		else:
			portrait.visible = false
	
	$name_text.text = selected_hero
	
	for i in range(1, 21):
		$scroll_container/container.get_child(i-1).text = "Nível " + str(i) + ": " + hero_upgrades.get(str(i))


func _on_next_hero_pressed() -> void:
	selected_hero = hero_list[hero_list.find(selected_hero)+1] if hero_list.find(selected_hero) != 3 else hero_list[0]
	Global.selected_hero = self.selected_hero
	show_selection()
	SoundManager.play_sound("click_02")
