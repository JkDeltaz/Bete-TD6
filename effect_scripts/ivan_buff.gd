extends Node2D

var damage = 0
var attack_speed = 0
var pierce = 0
var range = 0
var allow_camo = false
var allow_lead = false

var could_pop_camo = false
var could_pop_lead = false

var character

@onready var initial_attack_speed = get_parent().attack_speed


func _ready():
	get_parent().damage += damage
	get_parent().attack_speed += attack_speed
	get_parent().pierce += pierce
	get_parent().range += range
	could_pop_camo = get_parent().can_pop_camo
	could_pop_lead = get_parent().can_pop_lead
	get_parent().can_pop_camo = allow_camo
	get_parent().can_pop_lead = allow_lead
	$sprite.global_position = get_parent().global_position

func _process(_delta):
	if character == null or not is_instance_valid(character) or character.chalice != get_parent():
		get_parent().variable_dict.erase("ivan_buff")
		remove()
		queue_free()

	

func update(up_damage, up_pierce, up_speed, up_range, camo, lead):
	remove()
	damage = up_damage
	pierce = up_pierce
	attack_speed = up_speed
	range = up_range
	allow_camo = camo
	allow_lead = lead
	_ready()

func remove():
	get_parent().damage -= damage
	get_parent().pierce -= pierce
	get_parent().attack_speed -= attack_speed
	get_parent().range -= range
	if not could_pop_camo:
		get_parent().can_pop_camo = false
	if not could_pop_lead:
		get_parent().can_pop_lead = false
