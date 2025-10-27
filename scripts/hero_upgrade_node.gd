extends Node2D

var character: hero_base
var mouse_inside = false

var selling_value: int

var file
var json_as_text
var hero_upgrades

func _ready() -> void:
	visible = false

func _process(_delta):
	if character != null and is_instance_valid(character):
		get_required_exp()
		manage_selling_money()
		manage_levelExp()
	
	if Input.is_action_just_pressed("left_mouse") and not mouse_inside:
		hide_menu()

func show_character_menu(character):
	visible = true
	self.character = character
	
	file = "res://data/"+character.character_name+"_upgrades.json"
	json_as_text = FileAccess.get_file_as_string(file)
	hero_upgrades = JSON.parse_string(json_as_text)
	
	$levelUp_node/description_text.text = hero_upgrades.get(str(character.current_level))
	if character.current_level < 20:
		$unlockUpgrade_node/description_text.text = hero_upgrades.get(str(character.current_level+1))
		$unlockUpgrade_node/currentLevel_text.text = "Liberar nível " + str(character.current_level+1)
	
	$character_name.text = character.character_name.capitalize()
	for portrait in $portraits.get_children():
		if character.character_name in portrait.name:
			portrait.visible = true
		else:
			portrait.visible = false

func hide_menu():
	visible = false
	if character != null:
		character.deselect()

func manage_selling_money():
	if character != null:
		selling_value = character.exp_dict.get(character.current_level) + (1+ratio)
		$sell_node/selling_value_text.text = str(selling_value)

func manage_levelExp():
	if is_instance_valid(character) and character != null:
		$levelUp_node/levelIndicator_text.text = "Nível " + str(character.current_level)
		$levelUp_node/currentLevel_text.text = str(character.current_level)
		$levelUp_node/expBar.value = character.current_exp
		$levelUp_node/expBar.max_value = character.exp_dict.get(character.current_level)

var cost
var ratio
func get_required_exp():
	if character.current_level == 20:
		$unlockUpgrade_node/description_text.visible = false
		$unlockUpgrade_node/buy_btn.visible = false
		$unlockUpgrade_node/buy_bg.visible = false
		$unlockUpgrade_node/pa_sprite.visible = false
		$unlockUpgrade_node/cost_text.visible = false
		$unlockUpgrade_node/currentLevel_text.text = "Nível Máximo Alcançado"
		return
	else:
		$unlockUpgrade_node/description_text.visible = true
		$unlockUpgrade_node/buy_btn.visible = true
		$unlockUpgrade_node/buy_bg.visible = true
		$unlockUpgrade_node/pa_sprite.visible = true
		$unlockUpgrade_node/cost_text.visible = true
		ratio = float(character.current_exp) / float(character.exp_dict.get(character.current_level))
		cost = 1.5 * character.exp_dict.get(character.current_level) * (1 - ratio)
		$unlockUpgrade_node/cost_text.text = str(cost)

# SIGNALS
func _on_click_off_area_mouse_entered() -> void:
	mouse_inside = true

func _on_click_off_area_mouse_exited() -> void:
	mouse_inside  = false


func _on_left_arrow_pressed() -> void:
	match character.current_priority:
		"first":
			character.current_priority = "strong"
			$priority_node/priority.text = "Forte"
		"last":
			character.current_priority = "first"
			$priority_node/priority.text = "Primeiro"
		"strong":
			character.current_priority = "last"
			$priority_node/priority.text = "Último"

func _on_right_arrow_pressed() -> void:
	match character.current_priority:
		"first":
			character.current_priority = "last"
			$priority_node/priority.text = "Último"
		"last":
			character.current_priority = "strong"
			$priority_node/priority.text = "Forte"
		"strong":
			character.current_priority = "first"
			$priority_node/priority.text = "Primeiro"

func _on_sell_btn_pressed() -> void:
	Global.action_points += character.cost * 1.5 * ratio
	hide_menu()
	character.delete()
	SoundManager.play_sound("click_01")


func _on_buy_btn_pressed() -> void:
	if character.current_level != 20 and Global.action_points >= cost:
		Global.action_points -= cost
		character.current_level += 1
		character.update_upgrades()
		show_character_menu(character)
		SoundManager.play_sound("tower_levelup")
