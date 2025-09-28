extends Node2D

signal all_bloons_popped
var bloon_spawned

func _process(_delta):
	if not bloon_spawned and $map_path.get_children() != []:
		bloon_spawned = true
	if bloon_spawned and $map_path.get_children() == []:
		bloon_spawned = false
		emit_signal("all_bloons_popped")
