extends hero_base

var current_pierce = 2
var attack_counter = 0

# Heitor
func _ready():
	damage = 1
	pierce = 1
	current_pierce = pierce
	attack_speed = 0.95
	range = 64
	character_name = "heitor"
	current_level = 1

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 500
	super()

func _process(_delta):
	super(_delta)

func look_at_bloon(bloon):
	pass

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "default_ability":
		$anim.play("default_idle")
	elif anim_name == "max_ability":
		$anim.play("max_idle")

	if current_level >= 4 and current_level < 14:
		Global.current_hp += 5
	elif current_level >= 14:
		Global.current_hp += 10
