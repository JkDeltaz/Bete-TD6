extends ability_base


func _ready():
	cooldown = 30
	super()

func use_ability():
	character.meu_tempo_acabou()
