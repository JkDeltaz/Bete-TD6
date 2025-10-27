extends ability_base

var boitata_load = load("res://projectiles/fire_serpent.tscn")

func _ready():
	cooldown = 35
	super()

func use_ability():
	var boitata_instance: projectile_base = boitata_load.instantiate()
	boitata_instance.define_stats(50, 100, Vector2.ZERO, 0)
	boitata_instance.character = character
	boitata_instance.global_position = Vector2(-1800, 495)
	get_tree().current_scene.get_node("character_holder").add_child(boitata_instance)
