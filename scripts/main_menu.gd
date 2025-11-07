extends Node2D

func _ready():
	Gui.visible = false
	$main_menu_start.visible = true
	$map_selection.visible = false
	$hero_selection.visible = false
	$shop.visible = false
	SoundManager.play_music("main_music")

func _process(_delta):
	$golds/golds_text.text = str(int(Global.golds))
