extends Control
class_name ability_base

var character
var cooldown

@onready var progress_bar: TextureProgressBar = get_node("progress_bar")
@onready var cd_timer: Timer = get_node("cd_timer")
@onready var button: Button = get_node("button")

func _ready():
	cd_timer.connect("timeout", Callable(self, "allow_ability"))
	button.connect("pressed", Callable(self, "start_timer"))
	button.connect("pressed", Callable(self, "use_ability"))
	cd_timer.wait_time = cooldown

func _process(_delta: float):
	progress_bar.value = lerp(progress_bar.value, cd_timer.time_left, 0.1)
	if not is_instance_valid(character) or character == null:
		queue_free()

func start_timer():
	button.disabled = true
	progress_bar.max_value = cooldown
	progress_bar.value = cooldown
	cd_timer.start()

func allow_ability():
	button.disabled = false

func use_ability():
	print("habilidade não implementada: ", character)
