extends hero_base

var current_pierce = 2
var attack_counter = 0

var shotgun_knockback = 0.1

# Miguel
func _ready():
	damage = 1
	pierce = 5
	current_pierce = pierce
	attack_speed = 0.7
	range = 40
	character_name = "miguel"
	current_level = 1

	can_pop_camo = false
	can_pop_lead = true

	current_priority = "first"

	cost = 500
	super()


func _process(_delta):
	$range_area.get_node("collision").shape.radius = range
	if $anim.current_animation != "default_idle" and $anim.current_animation != "max_idle":
		$anim.speed_scale = attack_speed
	else:
		$anim.speed_scale = 1
	
	if not buying:
		var bloons = range_area.get_overlapping_areas()
		range_area.get_node("collision").shape.radius = range*5

		if !bloons and "ability" not in $anim.current_animation:
			await get_tree().create_timer(0.02).timeout
			play_anim("idle")
			rotation = rotate_toward(rotation, 0, 0.5)
			$sprite.rotation = rotate_toward($sprite.rotation, 0, 0.5)
			return
		else:
			play_anim("shoot")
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
	


func update_upgrades():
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
	
	$shotgun/anim.play("default_shoot")


func _on_hitbox_area_entered(area: Area2D) -> void:
	current_pierce -= 1
	if current_pierce <= 0:
		$hitbox/collision.call_deferred("set", "disabled", true)
	
	
	var bloon: base_bloon = area.get_parent()
	bloon.set_debuff("knockback", shotgun_knockback, 0.1, null)
