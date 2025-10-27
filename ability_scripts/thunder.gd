extends ability_base


func _ready():
	cooldown = 15
	super()

func use_ability():
	SoundManager.play_sound("thunder")
	await get_tree().create_timer(1.8).timeout
	character.thunder()
