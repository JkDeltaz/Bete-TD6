extends hero_base

var current_pierce = 2
var attack_counter = 0

# Viajante
func _ready():
	super()
	damage = 1
	pierce = 1
	current_pierce = pierce
	attack_speed = 0.95
	range = 32
	character_name = "caio"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 200
	Global.current_hero = character_name

func _process(_delta):
	super(_delta)

func look_at_bloon(bloon):
	return null

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)
