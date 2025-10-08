extends ability_base


func _ready():
	cooldown = 5
	super()

func use_ability():
	character.thunder()
