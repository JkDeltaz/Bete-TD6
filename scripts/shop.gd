extends Node2D

@onready var main_menu_start = get_parent().get_node("main_menu_start")

func _ready():
	Gui.visible = false
	for music in $shop_items.get_children():
		music.connect("pressed", music_bought.bind(music))
		if music.name in Global.unlocked_music:
			music.get_node("blocked").visible = false
			music.get_node("price").visible = false

func music_bought(music_btn: Button):
	if Global.golds >= music_btn.get_meta("price") and music_btn.name not in Global.unlocked_music:
		Global.unlocked_music.append(music_btn.name)
		music_btn.get_node("blocked").visible = false
		music_btn.get_node("price").visible = false
		Global.golds -= music_btn.get_meta("price")
		SoundManager.play_sound("item_bought")

func _on_go_back_pressed() -> void:
	main_menu_start.visible = true
	visible = false
	SoundManager.play_sound("click_02")
