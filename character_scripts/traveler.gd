extends character_base

var current_pierce = 2
var vortex = false
var wind_projectile = false
var tornado = false
var raikage = false
var rugido = false
var leaf_blade = false
var group_buff = false
var lotus = false

var travelers_in_area = 0
var extra_damage = 0
var mimic_in_area = 0

var raikage_damage = 1
var raikage_pierce = 2
var raikage_speed = 40

var wind_projectile_preload = preload("res://projectiles/wind_projectile.tscn")
var tornado_preload = preload("res://projectiles/tornado.tscn")
var raikage_preload = preload("res://projectiles/raikage.tscn")
var rugido_preload = preload("res://projectiles/rugido.tscn")
var leaf_blade_preload = preload("res://projectiles/leaf_blade.tscn")
var lotus_path = "res://projectiles/lotus.tscn"

var vortex_vfx = preload("res://visual_effects/vortex_debuff.tscn")

var attack_counter = 0

# Viajante
func _ready():
	super()
	damage = 1
	pierce = 1
	current_pierce = pierce
	attack_speed = 0.95
	range = 32
	character_name = "traveler"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 200
	projectile = preload("res://projectiles/placeholder_projectile.tscn")
	
	file = "res://data/traveler_upgrades.json"
	json_as_text = FileAccess.get_file_as_string(file)
	upgrades = JSON.parse_string(json_as_text)
	$group_buff_indicator.visible = false

func _process(_delta):
	super(_delta)
	$detect_travelers/collision.shape.radius = range*5
	
	
	
	travelers_in_area = 0
	if group_buff:
		$group_buff_indicator.visible = selected
		for area in $detect_travelers.get_overlapping_areas():
			if area.get_parent().has_method("summon_slash"):
				travelers_in_area += 1
		$group_buff_indicator/buff_indicator_text.text = str(travelers_in_area)+"x"
		$group_buff_indicator.global_position = Vector2(global_position.x-10, global_position.y - 90)
		apply_group_buff()

func enable_special_attack(attacks):
	if attacks == null:
		return
	for attack in attacks:
		match attack:
			"vortex":
				vortex = true
			"wind_projectile":
				wind_projectile = true
			"tornado":
				tornado = true
				$tornado_timer.start()
			"raikage":
				raikage = true
			"rugido":
				rugido = true
			"leaf_blade":
				leaf_blade = true
			"group_buff":
				group_buff = true
			"lotus":
				lotus = true
				summon_lotus()

func summon_lotus():
	
	for child in get_parent().get_children():
		if child.has_method("increase_buff"):
			child.increase_buff(1)
			child.damage += 1
			return
	
	var lotus_instance = load(lotus_path).instantiate()
	lotus_instance.global_position = $lotus_position.global_position
	lotus_instance.parent_traveler = self
	lotus_instance.character = self
	get_parent().add_child(lotus_instance)


func summon_slash():
	if wind_projectile:
		var wind_projectile_instance = wind_projectile_preload.instantiate()
		wind_projectile_instance.define_stats(1, 2, global_transform.x.normalized(), rotation_degrees-120)
		wind_projectile_instance.global_position = $slash_pos.global_position
		wind_projectile_instance.character = self
		get_parent().add_child(wind_projectile_instance)
		SoundManager.play_sound_with_speed("sword_swing", attack_speed)

func summon_raikage():
	var raikage_blade_01 = raikage_preload.instantiate()
	var raikage_blade_02 = raikage_preload.instantiate()
	var raikage_blade_03 = raikage_preload.instantiate()
	
	var raikage_blades = [raikage_blade_01, raikage_blade_02, raikage_blade_03]
	
	raikage_blade_01.define_stats(raikage_damage, raikage_pierce, (global_transform.x+Vector2(0, 10)).normalized(), 0)
	raikage_blade_02.define_stats(raikage_damage, raikage_pierce, global_transform.x.normalized(), 0)
	raikage_blade_03.define_stats(raikage_damage, raikage_pierce, (global_transform.x+Vector2(20, 0)).normalized(), 0)
	
	for blade in raikage_blades:
		blade.global_position = $raikage_pos.global_position
		blade.speed = raikage_speed
		blade.character = self
		get_parent().add_child(blade)

func buff_raikage(_parameter):
	raikage_damage += 1
	raikage_pierce += 300
	raikage_speed += 50

func summon_leaf_blade():
	var leaf_blade_instances = []
	
	for i in range(randi_range(5, 8)):
		leaf_blade_instances.append(leaf_blade_preload.instantiate())
	
	for leaf_blade in leaf_blade_instances:
		leaf_blade.define_stats(1, 3, (global_transform.x+Vector2(randi_range(1, 20), randi_range(1, 20))).normalized(), 0)
		leaf_blade.global_position = $leaf_pos.global_position
		leaf_blade.character = self
		get_parent().add_child(leaf_blade)

func increase_hitbox(parameter):
	var increase_amount = parameter[0]
	$hitbox/collision.shape.size.x += increase_amount*5
	$hitbox/collision.position.x += increase_amount*6

func apply_group_buff():
	$anim.speed_scale = float(travelers_in_area)/15 + attack_speed
	extra_damage = travelers_in_area/2

func _on_hitbox_area_entered(area: Area2D) -> void:
	current_pierce -= 1
	if current_pierce <= 0:
		$hitbox/collision.call_deferred("set", "disabled", true)
	
	if vortex:
		for debuff in area.get_parent().debuffs:
			if debuff.get("effect") == "dmg_over_time":
				return
		area.get_parent().set_debuff("dmg_over_time", 1, 3, vortex_vfx) #Tipo, dano, tempo, vfx

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attacking = !attacking

func _on_anim_animation_changed(_old_name: StringName, new_name: StringName) -> void:
	if new_name == "shoot":
		attacking = true

func attack_finished():
	current_pierce = pierce
	attack_counter += 1
	if raikage and attack_counter % 3 == 0:
		summon_raikage()
	if leaf_blade and attack_counter % 3 == 0:
		summon_leaf_blade()

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_started(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attack_finished()

func _on_tornado_timer_timeout() -> void:
	if tornado and is_instance_valid(looking_at):
		var tornado_instance = tornado_preload.instantiate()
		tornado_instance.global_position = looking_at.global_position
		tornado_instance.character = self
		get_parent().add_child(tornado_instance)

var initial_attack_speed = attack_speed
func _on_rugido_timer_timeout() -> void:
	initial_attack_speed = attack_speed
	if rugido:
		var rugido_instance = rugido_preload.instantiate()
		rugido_instance.define_stats(2, 100, Vector2.ZERO, 0)
		rugido_instance.global_position = self.global_position
		rugido_instance.character = self
		get_parent().add_child(rugido_instance)
		$rugido_buff_timer.start()
		attack_speed += 0.5

func _on_rugido_buff_timer_timeout() -> void:
	attack_speed -= 0.5
