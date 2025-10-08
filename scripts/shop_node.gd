extends Node2D

var caio_path = preload("res://shop_items/shop_caio.tscn")
var bete_path = preload("res://shop_items/shop_caio.tscn")
var miguel_path = preload("res://shop_items/shop_miguel.tscn")
var heitor_path = preload("res://shop_items/shop_heitor.tscn")
var julio_path = preload("res://shop_items/shop_caio.tscn")
var tiago_path = preload("res://shop_items/shop_caio.tscn")

var hero_path_dict = {
	"caio": "res://shop_items/shop_caio.tscn",
	"bete": "res://shop_items/shop_caio.tscn",
	"miguel": "res://shop_items/shop_miguel.tscn",
	"heitor": "res://shop_items/shop_heitor.tscn",
	"julio": "res://shop_items/shop_caio.tscn",
	"tiago": "res://shop_items/shop_caio.tscn"
	}

func _ready():
	var shop_item_instance = load(hero_path_dict.get(Global.selected_hero)).instantiate()
	$shop_items.add_child(shop_item_instance)
	shop_item_instance.global_position = $shop_items/hero_pos.global_position

func change_character_name(name):
	$character_name.text = name
