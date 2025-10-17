extends hero_base

var current_pierce = 2
var attack_counter = 0

var golden = false
var fnaf = false

var damage_buff = 2
var crit_rate = 0

var buff_yokai = false
var niver_buff = false

var meu_tempo_acabou_wait_time = 6

var rodada = 0

var missing_children_buff = 1.9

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
	can_pop_lead = true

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
		
		if not "ability" in $anim.current_animation:
			if !bloons:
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
		elif !bloons:
			return
		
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

	if buff_yokai:
		for bloon in get_tree().current_scene.get_child(0).get_node("map_path").get_children():
			if not "child_bloon" in bloon and bloon.buffed == false:
				bloon.damage += 6
				bloon.buffed = true
	
	if niver_buff:
		for character_area in $detect_characters.get_overlapping_areas():
			var character = character_area.get_parent()
			if character.variable_dict.has("bete_buff") == false:
				character.damage *= 2
				character.variable_dict["bete_buff"] = true

func give_exp(exp):
	var last_level = current_level
	super(exp)
	
	if current_level == last_level:
		return
	
	if current_level == 2:
		damage += 3
		pierce += 2
	if current_level == 3:
		var meu_tempo_acabou: ability_base = load("res://abilities/meu_tempo_acabou.tscn").instantiate()
		meu_tempo_acabou.character = self
		get_node("/root/Gui").get_node("left_side/abilities_node").add_child(meu_tempo_acabou)
	if current_level == 4:
		get_tree().current_scene.connect("round_ended", Callable(self, "trem_das_onze"))
	if current_level == 5:
		attack_speed += 0.3
	if current_level == 6:
		damage += 2
	if current_level == 7:
		$meu_tempo_acabou_timer.wait_time = 10
	if current_level == 8:
		can_pop_camo = true
	if current_level == 9:
		missing_children_buff *= 1.2
	if current_level == 10:
		var golden_bete: ability_base = load("res://abilities/golden_bete.tscn").instantiate()
		golden_bete.character = self
		get_node("/root/Gui").get_node("left_side/abilities_node").add_child(golden_bete)
	if current_level == 11:
		pass
	if current_level == 12:
		damage *= 1.19
		pierce *= 1.19
		attack_speed *= 1.19
	if current_level == 13:
		crit_rate = 0.19
	if current_level == 14:
		get_node("/root/Gui").get_node("left_side/abilities_node/golden_bete/cd_timer").wait_time -= 8
		get_node("/root/Gui").get_node("left_side/abilities_node/meu_tempo_acabou/cd_timer").wait_time -= 5
	if current_level == 15:
		damage_buff = 5
	if current_level == 16:
		attack_speed += 0.2
		pierce += 2
	if current_level == 17:
		buff_yokai = true
	if current_level == 18:
		damage += 5
		pierce += 5
	if current_level == 19:
		$tia_anne_timer.start()
	if current_level == 20:
		niver_buff = true

func trem_das_onze():
	rodada += 1
	if rodada >= 11:
		if current_level < 11:
			Global.action_points += 110
			Global.current_hp += 1
		else:
			Global.action_points += 1810
			Global.current_hp += 1
		rodada = 0

func meu_tempo_acabou():
	var children_instance: projectile_base = load("res://projectiles/missing_children.tscn").instantiate()
	children_instance.define_stats(0, 0, Vector2(), 0)
	children_instance.character = self
	children_instance.global_position = global_position
	children_instance.wait_time = meu_tempo_acabou_wait_time
	children_instance.buff_amount = missing_children_buff
	fnaf = true
	$meu_tempo_acabou_timer.wait_time = meu_tempo_acabou_wait_time
	$meu_tempo_acabou_timer.start()
	$anim.play("fnaf_ability")
	
	
	get_parent().add_child(children_instance)

func golden_bete():
	$anim.play("golden_ability")
	$golden_bete_timer.wait_time = 10
	$golden_bete_timer.start()
	golden = true
	
	damage *= 5
	attack_speed *= 3
	range *= 10

func update_upgrades():
	if current_level == 2:
		damage += 3
		pierce += 2
	if current_level == 3:
		var meu_tempo_acabou: ability_base = load("res://abilities/meu_tempo_acabou.tscn").instantiate()
		meu_tempo_acabou.character = self
		get_node("/root/Gui").get_node("left_side/abilities_node").add_child(meu_tempo_acabou)
	if current_level == 4:
		get_tree().current_scene.connect("round_ended", Callable(self, "trem_das_onze"))
	if current_level == 5:
		attack_speed += 0.3
	if current_level == 6:
		damage += 2
	if current_level == 7:
		$meu_tempo_acabou_timer.wait_time = 10
	if current_level == 8:
		can_pop_camo = true
	if current_level == 9:
		missing_children_buff *= 1.2
	if current_level == 10:
		var golden_bete: ability_base = load("res://abilities/golden_bete.tscn").instantiate()
		golden_bete.character = self
		get_node("/root/Gui").get_node("left_side/abilities_node").add_child(golden_bete)
	if current_level == 11:
		pass
	if current_level == 12:
		damage *= 1.19
		pierce *= 1.19
		attack_speed *= 1.19
	if current_level == 13:
		crit_rate = 0.19
	if current_level == 14:
		get_node("/root/Gui").get_node("left_side/abilities_node/golden_bete/cd_timer").wait_time -= 8
		get_node("/root/Gui").get_node("left_side/abilities_node/meu_tempo_acabou/cd_timer").wait_time -= 5
	if current_level == 15:
		damage_buff = 5
	if current_level == 16:
		attack_speed += 0.2
		pierce += 2
	if current_level == 17:
		buff_yokai = true
	if current_level == 18:
		damage += 5
		pierce += 5
	if current_level == 19:
		$tia_anne_timer.start()
	if current_level == 20:
		niver_buff = true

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
	bullet_instance.crit_rate = crit_rate
	bullet_instance.golden = golden
	get_parent().add_child(bullet_instance)


func _on_meu_tempo_acabou_timer_timeout() -> void:
	fnaf = false


func _on_golden_bete_timer_timeout() -> void:
	golden = false
	
	damage /= 5
	attack_speed /= 3
	range /= 10


func _on_tia_anne_timer_timeout() -> void:
	$camera.visible = true
	$camera/anim.play("photo")
	for bloon in get_tree().current_scene.get_child(0).get_node("map_path").get_children():
		if not "is_ally" in bloon:
			bloon.set_debuff("stun", 4, 4, null)
