extends ability_base


func _ready():
	cooldown = 20
	super()

func use_ability():
	character.lunaHack()
