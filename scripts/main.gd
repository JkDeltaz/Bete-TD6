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

func _ready():
	Gui.visible = true
	get_child(0).connect("all_bloons_popped", Callable(self, "end_round"))

func _process(_delta):
	if round_started:
		spawn_bloons()
	if $placeholder_background/map_path.get_children() == [] and ongoing_round:
		$bug_catcher.start()

func spawn_bloons():
	round_started = false
	ongoing_round = true
	
	for bloon_group in rounds.get(str(Global.current_round)):
		for i in range(bloon_group[1]):
			total_bloons += 1
	
	for bloon_group in rounds.get(str(Global.current_round)):
		for i in range(bloon_group[1]):
			await get_tree().create_timer(0.45).timeout
			var bloon_instance = load(get_bloon(bloon_group[0])).instantiate()
			$placeholder_background/map_path.add_child(bloon_instance)
			bloons_spawned += 1
			emit_signal("single_bloon_spawned")

func start_round():
	if not round_started and not ongoing_round:
		round_started = true

func end_round():
	if Global.current_hero != null and is_instance_valid(Global.current_hero) and total_bloons == bloons_spawned:
		Global.current_hero.give_exp(round_exp(Global.current_round))
		Global.current_round += 1
		ongoing_round = false
		if Global.autoplay:
			start_round()
		emit_signal("round_ended")

# UTILS

func get_bloon(bloon_name):
	return "res://bloons/"+bloon_name+".tscn"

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
	ongoing_round = false
