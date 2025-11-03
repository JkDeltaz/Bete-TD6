extends Node2D

var file = "res://data/rounds.json"
var json_as_text = FileAccess.get_file_as_string(file)
var rounds = JSON.parse_string(json_as_text)

var round_started = false
var ongoing_round = false

var total_bloons = 0
var bloons_spawned = 0

signal single_bloon_spawned
signal round_ended
signal round_started_signal

var map

func _ready():
	Gui.visible = true
	Global.action_points = 650
	SoundManager.play_music("battle_music")
	
	map = Global.current_map.instantiate()
	add_child(map)
	move_child(map, 0)
	get_child(0).connect("all_bloons_popped", Callable(self, "end_round"))

func _process(_delta):
	
	if Input.is_action_just_pressed("tab"):
		Global.action_points += 10000
	if Input.is_action_just_pressed("next_round"):
		Global.current_round += 1
	if Input.is_action_just_pressed("previous_round"):
		Global.current_round -= 1
	
	if round_started:
		spawn_bloons()
	if get_child(0).get_node("map_path").get_children() == [] and ongoing_round:
		$bug_catcher.start()

func spawn_bloons():
	round_started = false
	ongoing_round = true
	var current_timer = 0.45
	
	for bloon_group in rounds.get(str(Global.current_round)):
		if type_string(typeof(bloon_group)) == "float":
			continue
		for i in range(bloon_group[1]):
			total_bloons += 1
	
	for bloon_group in rounds.get(str(Global.current_round)):
		if type_string(typeof(bloon_group)) == "float":
			current_timer = bloon_group
			continue
		
		if bloon_group[1] > 20:
			current_timer = 0.3
		if bloon_group[1] > 40:
			current_timer = 0.25
		if bloon_group[1] > 60:
			current_timer = 0.2
		if bloon_group[1] >= 90:
			current_timer = 0.1
		
		for i in range(bloon_group[1]):
			await get_tree().create_timer(current_timer).timeout
			
			var path_n_properties = get_bloon(bloon_group[0])
			var bloon_instance = load(path_n_properties[0]).instantiate()
			
			for property in path_n_properties.slice(1):
				bloon_instance.set(property, true)
				if property == "regrow":
					bloon_instance.regrow_last = path_n_properties[0]
					bloon_instance.regrow_parent = null
			
			get_child(0).get_node("map_path").add_child(bloon_instance)
			bloons_spawned += 1
			emit_signal("single_bloon_spawned")

func start_round():
	if not round_started and not ongoing_round:
		round_started = true
		emit_signal("round_started_signal")

func end_round():
	Global.current_round += 1
	ongoing_round = false
	if Global.current_hero != null and is_instance_valid(Global.current_hero) and total_bloons == bloons_spawned:
		Global.current_hero.give_exp(round_exp(Global.current_round))
	if Global.autoplay and Global.current_round != Global.current_max_round:
		start_round()
	emit_signal("round_ended")
	
	if Global.current_round > Global.current_max_round:
		Gui.get_node("victory").victory()

# UTILS

func get_bloon(bloon_name: String) -> Array:
	var bloon_n_property: Array = []
	var base_name := bloon_name
	var removed_property = false
	
	# --- Detecta e remove apenas o camo do path ---
	if "camo" in base_name:
		bloon_n_property.append("camo")
		base_name = base_name.replace("camo_", "")
		removed_property = true
	if "regrow" in base_name:
		bloon_n_property.append("regrow")
		base_name = base_name.replace("regrow_", "")
		removed_property = true
	
	# --- Mantém regrow e lead no path ---
	# (não removemos "regrow_" nem "lead_")
	
	# --- Path principal ---
	if removed_property and "_" not in base_name:
		bloon_n_property.insert(0, "res://bloons/%s_bloon.tscn" % base_name)
	else:
		bloon_n_property.insert(0, "res://bloons/%s.tscn" % base_name)
	
	return bloon_n_property

func round_exp(round):
	var total = 40
	for i in range(1, round):
		if i <= 20:
			total += 20
		elif i > 20 and i <= 50:
			total += 40
		elif i > 50 and i <= 100:
			total += 90
	return total


func _on_bug_catcher_timeout() -> void:
	if get_child(0).get_node("map_path").get_children() == []:
		ongoing_round = false
