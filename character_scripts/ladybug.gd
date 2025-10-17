extends character_base

var current_pierce = 2
var attack_counter = 0

# Ladybug
func _ready():
	super()
	damage = 1
	pierce = 999
	current_pierce = pierce
	attack_speed = 1
	range = 80
	character_name = "ladybug"

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 200
	projectile = preload("res://projectiles/zoltraak.tscn")
	
	file = "res://data/ladybug_upgrades.json"
	json_as_text = FileAccess.get_file_as_string(file)
	upgrades = JSON.parse_string(json_as_text)


func _process(_delta):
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
		else:
			$anim.play("shoot")
			$sprite.rotation = -90
		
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
		else:
			queue_free()

func enable_special_attack(attacks):
	if attacks == null:
		return
	for attack in attacks:
		match attack:
			pass


func shoot():
	for node in get_children():
		if "yoyo" in node.name and is_instance_valid(node) and node != null:
			$yoyo/anim.play("extend")
			return
	
	var yoyo_instance: projectile_base = load("res://projectiles/yoyo.tscn").instantiate()
	yoyo_instance.character = self
	yoyo_instance.define_stats(damage, pierce, Vector2(), 0)
	yoyo_instance.position = $pos.position
	add_child(yoyo_instance)

func _on_hitbox_area_entered(area: Area2D) -> void:
	current_pierce -= 1
	if current_pierce <= 0:
		$hitbox/collision.call_deferred("set", "disabled", true)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attacking = !attacking
	if anim_name == "idle":
		for node in get_children():
			if "yoyo" in node.name:
				node.queue_free()


func _on_anim_animation_changed(_old_name: StringName, new_name: StringName) -> void:
	if new_name == "shoot":
		attacking = true
	if new_name == "idle":
		for node in get_children():
			if "yoyo" in node.name:
				node.queue_free()

func attack_finished():
	current_pierce = pierce
	attack_counter += 1

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_started(anim_name: StringName) -> void:
	if anim_name == "shoot":
		attack_finished()
	if anim_name == "idle":
		for node in get_children():
			if "yoyo" in node.name:
				node.queue_free()
