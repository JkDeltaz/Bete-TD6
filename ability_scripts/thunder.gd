extends ability_base


func _ready():
	cooldown = 15
	super()

func use_ability():
	character.thunder()
