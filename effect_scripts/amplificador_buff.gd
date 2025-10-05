extends Node2D

var increase_damage_amount = 0
var increase_pierce_amount = 0
var increase_speed_amount = 0.2 # porcentagem

@onready var initial_attack_speed = get_parent().attack_speed

var character

func _ready():
	get_parent().damage += increase_damage_amount
	get_parent().pierce += increase_pierce_amount
	get_parent().attack_speed *= 1+increase_speed_amount

func _process(_delta):
	if character == null:
		queue_free()

func update(attack, pierce, speed):
	increase_damage_amount = attack
	increase_pierce_amount = pierce
	increase_speed_amount = speed
	remove()
	_ready()

func remove():
	get_parent().damage -= increase_damage_amount
	get_parent().pierce -= increase_pierce_amount
	get_parent().attack_speed = initial_attack_speed
