extends Node2D

var file = "res://data/rounds.json"
var json_as_text = FileAccess.get_file_as_string(file)
var rounds = JSON.parse_string(json_as_text)

var round_started = false
var ongoing_round = false

func _process(_delta):
	if round_started:
		spawn_bloons()

func spawn_bloons():
	round_started = false
	ongoing_round = true
	for bloon_group in rounds.get(str(Global.current_round)):
		for i in range(bloon_group[1]):
			await get_tree().create_timer(0.45).timeout
			var bloon_instance = load(get_bloon(bloon_group[0])).instantiate()
			$placeholder_background/map_path.add_child(bloon_instance)
	Global.current_round += 1
	ongoing_round = false
	if Global.autoplay:
		start_round()

func start_round():
	if not round_started and not ongoing_round:
		round_started = true

# UTILS

func get_bloon(bloon_name):
	return "res://bloons/"+bloon_name+".tscn"
