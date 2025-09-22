extends character_base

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
	character_name = "frieren"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 200
	projectile = preload("res://projectiles/placeholder_projectile.tscn")
	
	file = "res://data/frieren_upgrades.json"
	json_as_text = FileAccess.get_file_as_string(file)
	upgrades = JSON.parse_string(json_as_text)


func enable_special_attack(attacks):
	if attacks == null:
		return
	for attack in attacks:
		match attack:
			pass


func _on_hitbox_area_entered(area: Area2D) -> void:
	current_pierce -= 1
	if current_pierce <= 0:
		$hitbox/collision.call_deferred("set", "disabled", true)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attacking = !attacking

func _on_anim_animation_changed(_old_name: StringName, new_name: StringName) -> void:
	if new_name == "shoot":
		attacking = true

func attack_finished():
	current_pierce = pierce
	attack_counter += 1

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_started(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attack_finished()
