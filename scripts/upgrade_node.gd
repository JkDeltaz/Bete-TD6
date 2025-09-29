extends Node2D

var character
var mouse_inside = false

var selling_value: int

func _ready() -> void:
	visible = false

func _process(_delta):
	manage_selling_money()
	if Input.is_action_just_pressed("left_mouse") and not mouse_inside:
		hide_menu()

func show_character_menu(character):
	visible = true
	self.character = character
	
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
		selling_value = (character.cost * 0.75)
		$sell_node/selling_value_text.text = str(selling_value)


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
	Global.action_points += character.cost * 0.75
	hide_menu()
	character.queue_free()
