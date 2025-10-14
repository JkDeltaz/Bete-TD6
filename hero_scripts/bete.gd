extends hero_base

var current_pierce = 2
var attack_counter = 0

var golden = false
var fnaf = false

@onready var bullet = preload("res://projectiles/bete_bullet.tscn")

# Bete
func _ready():
	damage = 4
	pierce = 4
	current_pierce = pierce
	attack_speed = 1
	range = 64
	character_name = "bete"
	current_level = 1

	can_pop_camo = false
	can_pop_lead = false

	current_priority = "first"

	cost = 1810
	super()

func _process(_delta):
	$range_area.get_node("collision").shape.radius = range*5
	$circle_sprite.scale = Vector2(range*0.075, range*0.075)
	if $anim.current_animation != "default_idle" and $anim.current_animation != "max_idle":
		$anim.speed_scale = attack_speed
	else:
		$anim.speed_scale = 1
	
	if not buying:
		var bloons = range_area.get_overlapping_areas()
		range_area.get_node("collision").shape.radius = range*5

		if !bloons and "ability" not in $anim.current_animation:
			if golden: $anim.play("golden_idle")
			elif fnaf: $anim.play("fnaf_idle")
			else: $anim.play("default_idle")
			rotation = rotate_toward(rotation, 0, 0.5)
			$sprite.rotation = rotate_toward($sprite.rotation, 0, 0.5)
			return
		else:
			if golden: $anim.play("golden_shoot")
			elif fnaf: $anim.play("fnaf_shoot")
			else: $anim.play("default_shoot")
			$sprite.rotation = -89.5
		
		if not attacking and bloons != []:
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
		else:
			queue_free()

func give_exp(exp):
	var last_level = current_level
	super(exp)
	
	if current_level == last_level:
		return
	
	if current_level == 2:
		pass
	if current_level == 3:
		pass
	if current_level == 4:
		pass
	if current_level == 5:
		pass
	if current_level == 6:
		pass
	if current_level == 7:
		pass
	if current_level == 8:
		pass
	if current_level == 9:
		pass
	if current_level == 10:
		pass
	if current_level == 11:
		pass
	if current_level == 12:
		pass
	if current_level == 13:
		pass
	if current_level == 14:
		pass
	if current_level == 15:
		pass
	if current_level == 16:
		pass
	if current_level == 17:
		pass
	if current_level == 18:
		pass
	if current_level == 19:
		pass
	if current_level == 20:
		pass

func update_upgrades():
	if current_level == 2:
		pass
	if current_level == 3:
		pass
	if current_level == 4:
		pass
	if current_level == 5:
		pass
	if current_level == 6:
		pass
	if current_level == 7:
		pass
	if current_level == 8:
		pass
	if current_level == 9:
		pass
	if current_level == 10:
		pass
	if current_level == 11:
		pass
	if current_level == 12:
		pass
	if current_level == 13:
		pass
	if current_level == 14:
		pass
	if current_level == 15:
		pass
	if current_level == 16:
		pass
	if current_level == 17:
		pass
	if current_level == 18:
		pass
	if current_level == 19:
		pass
	if current_level == 20:
		pass

func _on_select_btn_pressed() -> void:
	Gui.show_character_menu(self)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "default_ability":
		$anim.play("default_idle")
	elif anim_name == "max_ability":
		$anim.play("max_idle")

func shoot():
	if not $range_area.get_overlapping_areas():
		return
	
	var bullet_instance: projectile_base = bullet.instantiate()
	bullet_instance.define_stats(damage, pierce, (global_transform.x).normalized(), rotation_degrees)
	bullet_instance.character = self
	bullet_instance.global_position = $bullet_position.global_position
	get_parent().add_child(bullet_instance)
	
