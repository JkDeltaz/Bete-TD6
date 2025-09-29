extends base_bloon

func _ready():
	super()
	immune_to_explosion = true
	child_bloon = [[["res://bloons/pink_bloon.tscn", 1], ["res://bloons/pink_bloon.tscn", 1]], [["res://bloons/yellow_bloon.tscn", 1]], [["res://bloons/green_bloon.tscn", 1]], [["res://bloons/blue_bloon.tscn", 1]], [["res://bloons/red_bloon.tscn", 1]]]
	speed = 1.8
	health = 1
