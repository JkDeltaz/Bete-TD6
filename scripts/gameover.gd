extends Node2D

var retry_cost = 300

var falas_heitor_derrota = [
	"Isso é uma questão que parte de princípios éticos e morais\n\nJunqueira, Heitor - 2024",
	"A MMC ME DEU GHOST\n\nJunqueira, Heitor - 2024",
	"Dai o rato foi na casa do meu pai e...\n\nJunqueira, Heitor - 2023"
]

var falas_miguel_derrota = [
	"opinião é igual cookie?\n\nDuarte, Miguel - 2023", 
	"maldita bola de cristal do Elder!\n\nDuarte, Miguel - 2024",
	"mentira!?\n\nDuarte, Miguel - 2025",
	]

var falas_caio_derrota = [
	"Não sobrou nem o osso pro beta\n\nSantos, Caio - 2025",
	"O arakaki é um fudido mesmo né\n\nSantos, Caio - 2025",
	"Destruiram a cama...\n\nSantos, Caio - 2025"
]

var falas_bete_derrota = [
	"Fudeeeeuuuu\n\nBaltazar, Elizabete - 202X"
]

func gameover():
	visible = true
	get_tree().paused = true
	$round_text.text = "Rodada " + str(Global.current_round)
	SoundManager.play_sound("defeat")
	
	if is_instance_valid(Global.current_hero) and Global.current_hero != null:
		match Global.current_hero.character_name:
			"caio":
				$random_text.text = falas_caio_derrota[randi_range(0, len(falas_caio_derrota)-1)]
			"heitor":
				$random_text.text = falas_heitor_derrota[randi_range(0, len(falas_heitor_derrota)-1)]
			"miguel":
				$random_text.text = falas_miguel_derrota[randi_range(0, len(falas_miguel_derrota)-1)]
			"bete":
				$random_text.text = falas_bete_derrota[randi_range(0, len(falas_bete_derrota)-1)]


func _on_home_button_pressed() -> void:
	Global.current_round = 1
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	visible = false
	match_hp()
	SoundManager.play_sound("click_01")

func _on_reset_button_pressed() -> void:
	Global.current_round = 1
	get_tree().paused = false
	get_tree().reload_current_scene()
	visible = false
	match_hp()
	SoundManager.play_sound("click_01")
 
func _on_continue_button_pressed() -> void:
	if Global.golds >= retry_cost:
		get_tree().paused = false
		visible = false
		for bloon in get_tree().current_scene.get_child(0).get_node("map_path").get_children():
			if is_instance_valid(bloon) and bloon != null:
				bloon.delete()
		Global.current_round -= 1
		match_hp()
		SoundManager.play_sound("click_01")
		Global.golds -= retry_cost
		retry_cost *= 2
		Global.save_game()

func match_hp():
	match Global.difficulty:
		"easy":
			Global.max_hp = 200
		"medium":
			Global.max_hp = 150
		"hard":
			Global.max_hp = 100
	Global.current_hp = Global.max_hp
