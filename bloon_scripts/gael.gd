extends base_bloon

func _ready():
	super()
	child_bloon = [[["res://bloons/OVNI.tscn", 200], ["res://bloons/BILU.tscn", 200], ["res://bloons/BILU.tscn", 200], ["res://bloons/BILU.tscn", 200]], [["res://bloons/OVNI.tscn", 200], ["res://bloons/OVNI.tscn", 200], ["res://bloons/OVNI.tscn", 200], ["res://bloons/OVNI.tscn", 200]], [["res://bloons/ceramic_bloon.tscn", 1], ["res://bloons/ceramic_bloon.tscn", 1], ["res://bloons/ceramic_bloon.tscn", 1]], [["res://bloons/rainbow_bloon.tscn", 1]], [["res://bloons/zebra_bloon.tscn", 1]], [["res://bloons/black_bloon.tscn", 1]], [["res://bloons/pink_bloon.tscn", 1]], [["res://bloons/yellow_bloon.tscn", 1]], [["res://bloons/green_bloon.tscn", 1]], [["res://bloons/blue_bloon.tscn", 1]], [["res://bloons/red_bloon.tscn", 1]]]
	speed = 1
	health = 700
	ovni = true

func _process(delta):
	super(delta)
	if health <= 0:
		$anim.play("pop")
	elif health < 80:
		$anim.play("low_health")
	elif health < 160:
		$anim.play("half_health")
