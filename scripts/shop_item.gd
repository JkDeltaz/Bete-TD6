extends Control

@export var character_path: String = ""
@export var character_name: String = ""

@onready var shop_node = get_parent().get_parent().get_parent()

func _ready() -> void:
	$buy.connect("button_down", Callable(self, "_on_buy_pressed"))
	if has_node("gray_cover"):
		$gray_cover.visible = false
	
	var character_instance = load(character_path).instantiate()
	
	if not is_instance_valid(character_instance) or character_instance == null:
		character_instance = load("res://characters/traveler.tscn").instantiate()
	
	character_instance._ready()
	$price.text = str(character_instance.cost) + " PA"
	character_instance.queue_free()
	
	$price.size.x = 7467
	$price.position.x = -112

func _process(_delta):
	if Global.current_hero == null or not is_instance_valid(Global.current_hero):
		$portrait_sprite.modulate = Color(1, 1, 1, 1)
		$buy.disabled = false
		$portrait_sprite.modulate = Color(1, 1, 1, 1)
		if has_node("gray_cover"):
			$gray_cover.visible = false
	if Global.current_hero != null and is_instance_valid(Global.current_hero):
		if Global.current_hero.character_name == character_name.to_lower():
			$gray_cover.visible = true
			$buy.disabled = true
			$portrait_sprite.modulate = Color(0.198, 0.198, 0.198, 1)

func _on_buy_pressed() -> void:
	SoundManager.play_sound("click_01")
	shop_node.change_character_name(character_name)
	var character_instance = load(character_path).instantiate()
	character_instance._ready()
	var cost = character_instance.cost
	if Global.action_points >= cost:
		character_instance.set_buying()
		get_tree().current_scene.get_node("character_holder").add_child(character_instance)
	else:
		character_instance.queue_free()
