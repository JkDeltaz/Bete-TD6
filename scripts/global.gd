extends Node


var current_hp = 200
var max_hp = 200
var fullscreen = true

var action_points = 650000

var current_round = 1
var current_max_round = 60

var current_hero: String

var autoplay = false

func _process(_delta):
	if Input.is_action_just_pressed("esc"):
		if !fullscreen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			fullscreen = true
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			fullscreen = false

func set_fast_foward(value):
	if value == true:
		Engine.time_scale = 2
	else:
		Engine.time_scale = 1

func damage(damage_amount): 
	current_hp -= damage_amount
	if current_hp <= 0:
		print("MORREU")
