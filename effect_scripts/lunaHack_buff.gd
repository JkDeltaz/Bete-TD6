extends Node2D

var increase_damage_amount = 3
var increase_pierce_amount = 2
var time_remaining = 6
var money = 0


func _ready():
	get_parent().damage += increase_damage_amount
	get_parent().pierce += increase_pierce_amount
	get_parent().connect("pops_increased", Callable(self, "add_money"))
	$timer.wait_time = time_remaining
	$timer.start()
	$timer.connect("timeout", Callable(self, "timer_timeout"))

func _process(_delta):
	global_rotation_degrees = 0

func timer_timeout():
	get_parent().damage -= increase_damage_amount
	get_parent().pierce -= increase_pierce_amount
	queue_free()

func add_money(amount):
	Global.action_points += amount * money
