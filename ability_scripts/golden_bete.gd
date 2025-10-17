extends ability_base


func _ready():
	cooldown = 40
	super()

func use_ability():
	character.golden_bete()
