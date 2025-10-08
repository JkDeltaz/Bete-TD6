extends character_base

var current_pierce = 2
var attack_counter = 0

var zoltraak_size_multiplier = 1

var mana_buffed = false

@onready var zoltraak_preload = preload("res://projectiles/zoltraak.tscn")

# Frieren
func _ready():
	super()
	damage = 1
	pierce = 2
	current_pierce = pierce
	attack_speed = 1
	range = 80
	character_name = "frieren"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 200
	projectile = preload("res://projectiles/zoltraak.tscn")
	
	file = "res://data/frieren_upgrades.json"
	json_as_text = FileAccess.get_file_as_string(file)
	upgrades = JSON.parse_string(json_as_text)


func enable_special_attack(attacks):
	if attacks == null:
		return
	for attack in attacks:
		match attack:
			"mana_liberation":
				$mana_timer.connect("timeout", Callable(self, "mana_buff"))
				$mana_timer.start()
			"judradjim":
				$judradjim_timer.connect("timeout", Callable(self, "summon_judradjim"))
				$judradjim_timer.start()
			"vollzanbel":
				pass
			"black_hole":
				pass
			"godess_magic":
				pass
			"capture_stille":
				pass
			"slowing_area":
				pass


func fix_zoltraak_pos(_arg):
	$zoltraak_position.position.x += 200

func buff_capture_stille():
	pass

func mana_buff():
	if not mana_buffed:
		attack_speed += 0.5
		damage += 3
		pierce += 3
		mana_buffed = true
		$aura_sprite.visible = true
	else:
		attack_speed -= 0.5
		damage -= 3
		pierce -= 3
		mana_buffed = false
		$aura_sprite.visible = false

func summon_judradjim():
	var judradjim_load = load("res://projectiles/judradjim.tscn")
	for i in range(1, 5):
		var judradjim_instance: projectile_base = judradjim_load.instantiate()
		judradjim_instance.define_stats(3, 2, global_transform.x.normalized(), rotation_degrees-90)
		get_parent().add_child(judradjim_instance)
		judradjim_instance.global_position = get_node("judradjim_pos_0"+str(i)).global_position



func shoot():
	var zoltraak_instance: projectile_base = zoltraak_preload.instantiate()
	zoltraak_instance.define_stats(damage, pierce, global_transform.x.normalized(), rotation_degrees+90)
	zoltraak_instance.character = self
	zoltraak_instance.global_position = $zoltraak_position.global_position
	zoltraak_instance.scale *= zoltraak_size_multiplier
	get_parent().add_child(zoltraak_instance)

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
