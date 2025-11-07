extends Node

var golds = 300

var current_hp = 200
var max_hp = 200
var fullscreen = true

var action_points = 650

var current_round = 1
var current_max_round = 60

var current_hero: Node2D
var selected_hero: String = "bete"

var autoplay = false
var difficulty = "medium"

var beaten_maps = []
var unlocked_music = []

var current_map

var save_path := "user://savegame.json"

func _ready():
	load_game()

func save_game():
	var data = {
		"unlocked_music": unlocked_music,
		"golds": golds,
	}

	var file = FileAccess.open(save_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	print("Jogo salvo com sucesso!")


func load_game():
	if not FileAccess.file_exists(save_path):
		print("Nenhum save encontrado.")
		return

	var file = FileAccess.open(save_path, FileAccess.READ)
	var content = file.get_as_text()
	file.close()

	var result = JSON.parse_string(content)
	if typeof(result) == TYPE_DICTIONARY:
		unlocked_music = result.get("unlocked_music")
		golds = result.get("golds")
		print("Jogo carregado com sucesso!")
	else:
		print("Erro ao carregar o save.")

func _process(_delta):
	if Input.is_action_just_pressed("f11"):
		if !fullscreen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			fullscreen = true
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			fullscreen = false
	
	if Input.is_action_pressed("add_gold"):
		golds += 1
	
	if Input.is_action_pressed("left_mouse") and get_tree().current_scene != null and get_tree().current_scene.name != "false_menu":
		Input.set_custom_mouse_cursor(load("res://assets/cursor/down.png"), Input.CURSOR_ARROW)
		Input.set_custom_mouse_cursor(load("res://assets/cursor/down.png"), Input.CURSOR_POINTING_HAND)
	elif get_tree().current_scene != null and get_tree().current_scene.name != "false_menu":
		Input.set_custom_mouse_cursor(load("res://assets/cursor/normal.png"), Input.CURSOR_ARROW)
		Input.set_custom_mouse_cursor(load("res://assets/cursor/normal.png"), Input.CURSOR_POINTING_HAND)
	else:
		Input.set_custom_mouse_cursor(null, Input.CURSOR_ARROW)
		Input.set_custom_mouse_cursor(null, Input.CURSOR_POINTING_HAND)

	if Input.is_action_just_pressed("t"):
		if Engine.time_scale >= 25:
			Engine.time_scale = 1
		else:
			Engine.time_scale = 25

func set_fast_foward(value):
	if value == true:
		Engine.time_scale = 2
	else:
		Engine.time_scale = 1

func damage(damage_amount): 
	current_hp -= damage_amount
	if current_hp <= 0:
		Gui.get_node("gameover").gameover()
