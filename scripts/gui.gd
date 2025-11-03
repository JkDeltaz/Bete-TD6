extends CanvasLayer

@onready var hp_text = $left_side/hp_node/hp_text
@onready var action_points_text = $left_side/action_points_node/action_points_text
@onready var current_round_text = $right_side/round_node/current_round_text

func _ready():
	$gameover.visible = false
	$victory.visible = false
	$pause_menu.visible = false

func _process(_delta):
	hp_text.text = str(Global.current_hp)+"/"+str(Global.max_hp)
	action_points_text.text = "PA: " + str(int(Global.action_points))
	current_round_text.text = str(Global.current_round)+"/"+str(Global.current_max_round)
	
	if $right_side/nextRoundBtn.button_pressed:
		$right_side/nextRoundBtn.scale = Vector2(0.4, 0.4)
	else:
		$right_side/nextRoundBtn.scale = Vector2(0.5, 0.5)
	
	if Input.is_action_pressed("esc") and get_tree().current_scene.name == "main" and get_tree().paused == false:
		$pause_menu.pause()

func show_character_menu(character):
	if character.character_name in ["bete", "caio", "heitor", "miguel", "tiago", "julio"]:
		$right_side/hero_upgrade_node.show_character_menu(character)
	else:
		$right_side/upgrade_node.show_character_menu(character)

func _on_open_shop_pressed() -> void:
	pass

func _on_next_round_btn_pressed() -> void:
	get_tree().current_scene.start_round()
	SoundManager.play_sound("click_02")

func _on_auto_play_btn_toggled(toggled_on: bool) -> void:
	Global.autoplay = toggled_on
	if toggled_on:
		$right_side/autoPlayBtn.modulate = "57cc00"
	else:
		$right_side/autoPlayBtn.modulate = "ffffff"
	SoundManager.play_sound("click_01")


func _on_fast_foward_btn_toggled(toggled_on: bool) -> void:
	Global.set_fast_foward(toggled_on)
	SoundManager.play_sound("click_01")


func _on_show_btn_toggled(toggled_on: bool) -> void:
	if toggled_on:
		$left_side/abilities_node/abilities_group.visible = false
		$left_side/abilities_node/showBtn_sprite/anim.play("up")
		$left_side/abilities_node/showBtn_sprite.global_position.x += 50
	else:
		$left_side/abilities_node/abilities_group.visible = true
		$left_side/abilities_node/showBtn_sprite/anim.play("down")
		$left_side/abilities_node/showBtn_sprite.global_position.x += 50
	SoundManager.play_sound("click_02")

#func _on_config_btn_pressed() -> void:
	#$pause_menu.visible = !$pause_menu.visible
