extends Node2D

var increase_damage_amount = 2
var increase_pierce_amount = 2
var time_remaining = 6
var money = 0

var starting_pops = 0
var pops_while_buffed = 0

func _ready():
	starting_pops = get_parent().pops
	get_parent().damage += increase_damage_amount
	get_parent().pierce += increase_pierce_amount
	$timer.start()
	$timer.connect("timeout", Callable(self, "timer_timeout"))

func _process(_delta):
	global_rotation_degrees = 0

func timer_timeout():
	get_parent().damage -= increase_damage_amount
	get_parent().pierce -= increase_pierce_amount
	queue_free()
