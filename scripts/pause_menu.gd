extends Node2D

@onready var music_control = $music_control
var radio_on = false

func _ready():
	$music_control/right_arrow.visible = false
	$music_control/left_arrow.visible = false

func _process(_delta):
	$difficulty_text.text = "dificuldade " + match_difficulty()
	if Input.is_action_just_pressed("esc"):
		_on_continue_button_pressed()
	
	$volume_number_text.text = str(SoundManager.volume)
	
	manageDecrease()
	manageIncrease()
	
	if radio_on:
		music_control.get_node("currentMusic_text").text = "Agora Tocando: "+SoundManager.current_music.name
	else:
		music_control.get_node("currentMusic_text").text = "Rádio Desligado"

func manageDecrease():
	if $decreaseVolume_btn.button_pressed and SoundManager.volume > 0:
		SoundManager.volume -= 1
	await get_tree().create_timer(0.1).timeout

func manageIncrease():
	if $increaseVolume_btn.button_pressed and SoundManager.volume < 100:
		SoundManager.volume += 1
	await get_tree().create_timer(0.1).timeout

func pause():
	visible = true
	get_tree().paused = true
	get_tree().current_scene.connect("tree_entered", update_music)

func update_music():
	radio_on = false

func _on_continue_button_pressed() -> void:
	visible = false
	get_tree().paused = false
	SoundManager.play_sound("click_01")

func _on_reset_button_pressed() -> void:
	visible = false
	Global.current_round = 1
	get_tree().paused = false
	get_tree().reload_current_scene()
	match_hp()
	SoundManager.play_sound("click_01")

func _on_home_button_pressed() -> void:
	visible = false
	Global.current_round = 1
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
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

func match_difficulty():
	match Global.difficulty:
		"easy":
			return "fácil"
		"medium":
			return "médio"
		"hard":
			return "difícil"

func _on_radio_btn_pressed() -> void:
	
	if not Global.unlocked_music:
		return
	
	if radio_on:
		music_control.get_node("radio_sprite/anim").play("off")
		SoundManager.play_music("battle_music")
		radio_on = false
		$music_control/left_arrow.visible = false
		$music_control/right_arrow.visible = false
	else:
		music_control.get_node("radio_sprite/anim").play("on")
		SoundManager.play_music(Global.unlocked_music[0])
		radio_on = true
		$music_control/left_arrow.visible = true
		$music_control/right_arrow.visible = true


func _on_left_arrow_pressed() -> void:
	if Global.unlocked_music.find(SoundManager.current_music.name) == 0:
		SoundManager.play_music(Global.unlocked_music[-1])
	else:
		SoundManager.play_music(Global.unlocked_music[Global.unlocked_music.find(SoundManager.current_music.name)-1])

func _on_right_arrow_pressed() -> void:
	if Global.unlocked_music.find(SoundManager.current_music.name) == len(Global.unlocked_music) or len(Global.unlocked_music) == 1:
		SoundManager.play_music(Global.unlocked_music[0])
	else:
		SoundManager.play_music(Global.unlocked_music[Global.unlocked_music.find(SoundManager.current_music.name)+1])
