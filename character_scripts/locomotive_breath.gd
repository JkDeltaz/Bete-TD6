extends character_base

var current_pierce = 2
var attack_counter = 0

var value = 50
var efficiency = 0

var catwo_load
var canned_cow_load

var gnosis = false

# Locomotive Breath
func _ready():
	super()
	damage = 0
	pierce = 0
	current_pierce = pierce
	attack_speed = 1
	range = 30
	character_name = "Locomotive Breath"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 1200
	projectile = preload("res://projectiles/zoltraak.tscn")
	
	file = "res://data/locomotive_breath_upgrades.json"
	json_as_text = FileAccess.get_file_as_string(file)
	upgrades = JSON.parse_string(json_as_text)

func _process(_delta):
	if efficiency < 5:
		$actionPoint_timer.wait_time = (5-efficiency)
	elif not gnosis:
		$actionPoint_timer.wait_time = 0.5
	else:
		$actionPoint_timer.wait_time = 0.05
	
	manage_popping_types()
	$range_area.get_node("collision").shape.radius = range*5
	$circle_sprite.scale = Vector2(range*0.075, range*0.075)
	if $anim.current_animation != "idle":
		$anim.speed_scale = attack_speed
	else:
		$anim.speed_scale = 1
	
	if not buying:
		var bloons = range_area.get_overlapping_areas()
		
		for bloon in bloons:
			if bloon.get_parent().camo == true and not can_pop_camo:
				bloons.erase(bloon) 
		
		range_area.get_node("collision").shape.radius = range*5

		if !bloons:
			$anim.play("idle")
			rotation = rotate_toward(rotation, 0, 0.5)
			$sprite.rotation = rotate_toward($sprite.rotation, 0, 0.5)
			return
		#else:
			#$anim.play("shoot")
			#$sprite.rotation = -89.5
		
		if not attacking:
			match current_priority:
				"first":
					look_at_bloon(bloons[0])
					current_target = bloons[0]
				"last":
					look_at_bloon(bloons[-1])
					current_target = bloons[-1]
				"strong":
					var strongest = bloons[0].get_parent()
					for bloon in bloons:
						if bloon.get_parent().health > strongest.health:
							strongest = bloon.get_parent()
					look_at_bloon(strongest)
					current_target = strongest
	elif buying and Input.is_action_pressed("left_mouse"):
		global_position = get_global_mouse_position()
		placement()
	else:
		if can_place:
			buying = false
			$circle_sprite.visible = false
			Global.action_points -= cost
			reparent(get_tree().current_scene.get_node("character_holder"), true)
			if character_name in ["caio", "elizabete", "miguel", "heitor", "julio", "tiago"]:
				Global.current_hero.character_name = character_name
			get_tree().current_scene.connect("round_ended", Callable(self, "spawn_canned_cow"))
		else:
			queue_free()

func activate_gnosis(_args):
	gnosis = true

func half_time(_args):
	efficiency *= 2

func decrease_speed(_args):
	efficiency /= 2

func decrease_value(_args):
	value /= 2
	value = int(value)

func enable_catwo(_args):
	catwo_load = load("res://projectiles/catwo.tscn")
	$catwo_timer.start()

func enable_canned_cow(_args):
	canned_cow_load = load("res://projectiles/canned_cow.tscn")

func look_at_bloon(bloon):
	pass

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


func _on_action_point_timer_timeout() -> void:
	if not can_place or get_tree().current_scene.ongoing_round == false:
		return
	
	Global.action_points += value
	var visualizer_instance = load("res://projectiles/action_point_sprite.tscn").instantiate()
	visualizer_instance.get_node("text").text = "+ " + str(value)
	add_child(visualizer_instance)
	visualizer_instance.visible = true

func _on_catwo_timer_timeout() -> void:
	if get_tree().current_scene.ongoing_round:
		var catwo_instance = catwo_load.instantiate()
		
		add_child(catwo_instance)

func spawn_canned_cow():
	if canned_cow_load == null:
		return
	
	var canned_cow_instance = canned_cow_load.instantiate()
	add_child(canned_cow_instance)
