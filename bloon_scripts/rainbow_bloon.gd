extends base_bloon


func _ready():
	super()
	child_bloon = [[["res://bloons/zebra_bloon.tscn", 1], ["res://bloons/zebra_bloon.tscn", 1]], [["res://bloons/black_bloon.tscn", 1]], [["res://bloons/pink_bloon.tscn", 1], ["res://bloons/pink_bloon.tscn", 1]], [["res://bloons/yellow_bloon.tscn", 1]], [["res://bloons/green_bloon.tscn", 1]], [["res://bloons/blue_bloon.tscn", 1]], [["res://bloons/red_bloon.tscn", 1]]]
	speed = 2.2
	health = 1
