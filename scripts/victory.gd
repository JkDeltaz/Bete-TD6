extends Node2D

var falas_heitor_vitoria = [
	"Eu vou [REDACTED] para todo mundo\n\nJunqueira, Heitor - 2025",
	"Seis me lembraram de uma história com meu pai\n\nJunqueira, Heitor - 2025",
	"Tá ouvindo? É um fá maior :D\n\nJunqueira, Heitor - 2025"
]

var falas_miguel_vitoria = [
	"mais de 800 dias de Duolingo!\n\nDuarte, Miguel - 2025", 
	"Bora no Beto lanches?\n\nDuarte, Miguel - 2025",
	"We are living in yellow submarine\n\nDuarte, Miguel - 2024",
	"E eu sinto o shadow!\n\nDuarte, Miguel - 2025",
	"Te digo verdade!!\n\nDuarte, Miguel - 2025",
	"O que vocês geralmente vêem no celular?\nHomens sarados.\nDuarte, Miguel - 2023"
	]

var falas_caio_vitoria = [
	"Parabéns você ganhou!! Tá aqui meu pix:\ncaiocesar.santos1511@gmail.com\nTá me devendo R$17.000 :)",
	"Já ouviu a piada do abacaxi?\n\nSantos, Caio - 2024",
	"Tá, agora bora build battle?\n\nSantos, Caio - 2025",
	"Já tá podendo?\n\nSantos, Caio - 2024"
]

var falas_bete_vitoria = [
	"Ó\n\nBaltazar, Elizabete - 202X"
]

func victory():
	match Global.difficulty:
		"easy":
			Global.golds += 300
		"medium":
			Global.golds += 450
		"hard":
			Global.golds += 600
	visible = true
	get_tree().paused = true
	$round_text.text = "Rodada " + str(Global.current_round-1)
	SoundManager.play_sound("victory")
	
	if is_instance_valid(Global.current_hero) and Global.current_hero != null:
		match Global.current_hero.character_name:
			"caio":
				$random_text.text = falas_caio_vitoria[randi_range(0, len(falas_caio_vitoria)-1)]
			"heitor":
				$random_text.text = falas_heitor_vitoria[randi_range(0, len(falas_heitor_vitoria)-1)]
			"miguel":
				$random_text.text = falas_miguel_vitoria[randi_range(0, len(falas_miguel_vitoria)-1)]
			"bete":
				$random_text.text = falas_bete_vitoria[randi_range(0, len(falas_bete_vitoria)-1)]
	Global.save_game()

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

func match_hp():
	match Global.difficulty:
		"easy":
			Global.max_hp = 200
		"medium":
			Global.max_hp = 150
		"hard":
			Global.max_hp = 100
	Global.current_hp = Global.max_hp
