extends base_bloon

func _ready():
	super()
	child_bloon = [[["res://bloons/red_bloon.tscn", 1]]]
	speed = 1.4
	health = 1
