extends Node2D
class_name hero_base

var character_name: String
var damage: int
var pierce: int
var attack_speed: float
var range: int
var pops: int

var can_pop_camo: bool
var can_pop_lead: bool

var current_priority: String = "last"

var cost: int

var projectile: PackedScene # Preload

var current_exp = 0
var current_level = 1

var exp_dict = {
	1: 180,
	2: 460,
	3: 1000,
	4: 1860,
	5: 3280,
	6: 5180,
	7: 8320,
	8: 9380,
	9: 13620,
	10: 16380,
	11: 14400,
	12: 16650,
	13: 14940,
	14: 16380,
	15: 17820,
	16: 19260,
	17: 20700,
	18: 16470,
	19: 17280,
	20: 9999999999999
}

var buying = false
var can_place = false
var selected = false

@onready var range_area: Area2D = get_node("range_area")
@onready var space_occupied: Area2D = get_node("space_occupied")

@onready var file: String
@onready var json_as_text
@onready var upgrades

var upgrade_path = [0, 0, 0] 

var current_target

var attacking: bool = false
var looking_at

func _ready() -> void:
	Global.current_hero = self
	if not $selectBtn.is_connected("pressed", Callable(self, "selectBtn_pressed")):
		$selectBtn.connect("pressed", Callable(self, "selectBtn_pressed"))
	$range_area.get_node("collision").shape.radius = range

func selectBtn_pressed():
	Gui.show_character_menu(self)
	$circle_sprite.visible = true
	selected = true

func deselect():
	$circle_sprite.visible = false
	selected = false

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
			play_anim("idle")
			rotation = rotate_toward(rotation, 0, 0.5)
			$sprite.rotation = rotate_toward($sprite.rotation, 0, 0.5)
			return
		#else:
			#play_anim("shoot")
			#$sprite.rotation = -90
		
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

func look_at_bloon(bloon):
	if bloon != looking_at and attacking:
		return
	look_at(bloon.global_position)
	looking_at = bloon

func base_attack():
	var p = projectile.instantiate()
	get_parent().get_node("projectiles").add_child(p)
	p.global_position = global_position
	p.define_stats(damage, pierce, global_transform.x.normalized())

func set_buying():
	buying = true
	$circle_sprite.visible = true

func placement():
	can_place = space_occupied.get_overlapping_areas() == [] # Checa se a área ocupada tá vazia
	if can_place:
		$circle_sprite.modulate = Color(0, 0.86, 1, 0.5)
	else:
		$circle_sprite.modulate = Color(1, 0, 0, 0.5)

func give_exp(amount):
	current_exp += amount
	if current_exp >= exp_dict.get(current_level):
		var exp_remaining = current_exp - exp_dict.get(current_level)
		current_exp = 0
		current_level += 1
		play_anim("ability")
		give_exp(exp_remaining)

#character.bought_upgrade(effects, function_called, parameters)
func bought_upgrade(effects, function_called, parameters):
	
	for effect in effects:
		var effect_dict = effects.get(effect)
		for effect_type in effect_dict:
			match_effects(effect, effect_type, effect_dict.get(effect_type))

	
	if function_called != "":
		call(function_called, parameters)

func match_effects(effect, effect_type, amount):
	var last_range = range
	
	match effect:
		"increase":
			set(effect_type, get(effect_type)+amount)
	
	if effect_type == "range":
		var ratio = float(range) / float(last_range)
		$circle_sprite.scale.x *= ratio
		$circle_sprite.scale.y *= ratio

func play_anim(anim):
	if anim == "ability":
		if current_level == 20:
			$anim.play("max_ability")
		else:
			$anim.play("default_ability")
	if anim == "idle" and $anim.current_animation != "default_ability" and $anim.current_animation != "max_ability":
		if current_level == 20:
			$anim.play("max_idle")
		else:
			$anim.play("default_idle")

signal pops_increased
func add_pops(amount):
	pops += amount
	emit_signal("pops_increased", amount)

func delete():
	Global.current_hero = null
	queue_free()
