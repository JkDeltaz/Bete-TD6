extends Node

var golds = 1000

var current_hp = 200
var max_hp = 200
var fullscreen = true

var action_points = 650000

var current_round = 1
var current_max_round = 60

var current_hero: Node2D
var selected_hero: String = "bete"

var autoplay = false
var difficulty = "medium"

var beaten_maps = []
var unlocked_music = ["BeteTD6"]

var current_map

func _process(_delta):
	if Input.is_action_just_pressed("f11"):
		if !fullscreen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			fullscreen = true
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			fullscreen = false
	
	if Input.is_action_pressed("left_mouse"):
		Input.set_custom_mouse_cursor(load("res://assets/cursor/down.png"), Input.CURSOR_ARROW)
		Input.set_custom_mouse_cursor(load("res://assets/cursor/down.png"), Input.CURSOR_POINTING_HAND)
	else:
		Input.set_custom_mouse_cursor(load("res://assets/cursor/normal.png"), Input.CURSOR_ARROW)
		Input.set_custom_mouse_cursor(load("res://assets/cursor/normal.png"), Input.CURSOR_POINTING_HAND)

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
