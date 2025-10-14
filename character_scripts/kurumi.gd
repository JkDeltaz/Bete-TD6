extends character_base

var current_pierce = 2

var attack_counter = 0

var infection = false
var throw = false

# Kurumi
func _ready():
	super()
	damage = 1
	pierce = 2
	current_pierce = pierce
	attack_speed = 0.8
	range = 32
	character_name = "kurumi"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 300
	
	file = "res://data/kurumi_upgrades.json"
	json_as_text = FileAccess.get_file_as_string(file)
	upgrades = JSON.parse_string(json_as_text)

func _process(_delta):
	super(_delta)

func enable_special_attack(attacks):
	if attacks == null:
		return
	for attack in attacks:
		match attack:
			"infection":
				infection = true
			"allow_throwing":
				throw = true


func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attacking = !attacking

func _on_anim_animation_changed(_old_name: StringName, new_name: StringName) -> void:
	if new_name == "shoot":
		attacking = true

var initial_attack_speed = attack_speed
func attack_finished():
	current_pierce = pierce
	attack_counter += 1
	
	if attack_counter >= 10 and infection and $infection_timer.is_stopped():
		$infection_timer.start()
		initial_attack_speed = attack_speed
		attack_speed += attack_speed*0.5
		attack_counter = 0

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)


func _on_infection_timer_timeout() -> void:
	attack_speed -= (attack_speed - initial_attack_speed)
