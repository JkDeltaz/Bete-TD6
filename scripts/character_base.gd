extends Node2D
class_name character_base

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

var buying = false
var can_place = false
var selected = false

@onready var range_area: Area2D = get_node("range_area")
@onready var range_area_collision: CollisionShape2D = range_area.get_node("collision")
@onready var space_occupied: Area2D = get_node("space_occupied")

@onready var file: String
@onready var json_as_text
@onready var upgrades

var upgrade_path = [0, 0, 0] 

var current_target

var attacking: bool = false
var looking_at

var variable_dict = {}

func _ready() -> void:
	range_area_collision.shape.resource_local_to_scene = true
	if not $selectBtn.is_connected("pressed", Callable(self, "selectBtn_pressed")):
		$selectBtn.connect("pressed", Callable(self, "selectBtn_pressed"))
	$range_area.get_node("collision").shape.radius = range*5

func selectBtn_pressed():
	Gui.show_character_menu(self)
	$circle_sprite.visible = true
	selected = true
	SoundManager.play_sound("click_02")

func deselect():
	$circle_sprite.visible = false
	selected = false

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

var played_placement_sound = false
func _physics_process(_delta: float) -> void:
	if not buying and not played_placement_sound:
		SoundManager.play_sound("place")
		played_placement_sound = true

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


#character.bought_upgrade(effects, function_called, parameters)
func bought_upgrade(effects, function_called, parameters):
	
	for effect in effects:
		var effect_dict = effects.get(effect)
		if effect_dict != {}:
			for effect_type in effect_dict:
				match_effects(effect, effect_type, effect_dict.get(effect_type))
		else:
			match_effects(effect, "", 0)

	
	if function_called != "":
		call(function_called, parameters)

func match_effects(effect, effect_type, amount):
	var last_range = range
	match effect:
		"increase":
			set(effect_type, get(effect_type)+amount)
		"allow_camo":
			can_pop_camo = true
		"allow_lead":
			can_pop_lead = true


signal pops_increased
func add_pops(amount):
	pops += amount
	emit_signal("pops_increased", amount)

func manage_popping_types():
	var hitbox: Area2D
	range_area.set_collision_mask_value(7, can_pop_camo)
	if has_node("hitbox"):
		hitbox = get_node("hitbox")
	
		hitbox.set_collision_mask_value(7, can_pop_camo)
		hitbox.set_collision_mask_value(8, can_pop_lead)

func delete():
	queue_free()
