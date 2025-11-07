extends Node2D

var hero_path_dict = {
	"caio": "res://shop_items/shop_caio.tscn",
	"bete": "res://shop_items/shop_bete.tscn",
	"miguel": "res://shop_items/shop_miguel.tscn",
	"heitor": "res://shop_items/shop_heitor.tscn",
	"julio": "res://shop_items/shop_julio.tscn",
	"tiago": "res://shop_items/shop_tiago.tscn"
	}

func _ready():
	var shop_item_instance = load(hero_path_dict.get(Global.selected_hero)).instantiate()
	$scroll/shop_items.add_child(shop_item_instance)
	shop_item_instance.global_position = $scroll/shop_items/hero_pos.global_position

func _process(_delta):
	if is_instance_valid(Global.current_hero) and Global.current_hero != null:
		if $character_thought/anim.current_animation != Global.current_hero.character_name:
			$character_thought/anim.play(Global.current_hero.character_name)

func change_character_name(name):
	$character_name.text = name
