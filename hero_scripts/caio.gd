extends hero_base

var current_pierce = 2
var attack_counter = 0

var connected_round_ended = false

# Caio
func _ready():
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
	super()

func _process(_delta):
	super(_delta)
	if get_tree() != null and not connected_round_ended:
		get_tree().current_scene.connect("round_ended", Callable(self, "round_ended"))
		connected_round_ended = true

func look_at_bloon(bloon):
	pass

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "default_ability":
		$anim.play("default_idle")
	elif anim_name == "max_ability":
		$anim.play("max_idle")

func round_ended():
	play_anim("ability")
	if current_level == 1:
		Global.action_points += 70
	elif current_level == 2:
		Global.action_points += 100
