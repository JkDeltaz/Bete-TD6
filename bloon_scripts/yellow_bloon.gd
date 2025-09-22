extends base_bloon

func _ready():
	super()
	child_bloon = [[["res://bloons/green_bloon.tscn", 1]], [["res://bloons/blue_bloon.tscn", 1]], [["res://bloons/red_bloon.tscn", 1]]]
	speed = 3.2
	health = 1
