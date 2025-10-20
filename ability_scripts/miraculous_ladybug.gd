extends ability_base

@onready var last_health = Global.current_hp

func _ready():
	cooldown = 60
	get_tree().current_scene.connect("round_started_signal", Callable(self, "save_health"))
	super()
	

func use_ability():
	Global.current_hp = last_health

func save_health():
	last_health = Global.current_hp
