extends ability_base


func _ready():
	cooldown = 35
	super()

func use_ability():
	for bloon in get_tree().current_scene.get_child(0).get_node("map_path").get_children():
		bloon.set_debuff("stun", 4, 4, null)
