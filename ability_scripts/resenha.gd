extends ability_base

var summon_allies = false

func _ready():
	cooldown = 20
	super()

func use_ability():
	character.resenha()
