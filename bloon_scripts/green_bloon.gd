extends base_bloon

func _ready():
	super()
	child_bloon = [[["res://bloons/blue_bloon.tscn", 1]], [["res://bloons/red_bloon.tscn", 1]]]
	speed = 1.8
	health = 1
