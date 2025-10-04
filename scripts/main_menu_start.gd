extends Node2D

@onready var map_selection = get_parent().get_node("map_selection")

func _on_select_map_btn_pressed() -> void:
	visible = false
	map_selection.visible = true
