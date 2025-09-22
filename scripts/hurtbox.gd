extends Area2D

func _ready():
	connect("area_entered", Callable(self, "_on_area_entered"))


func _on_area_entered(area) -> void:
	if "extra_damage" in area.get_parent():
		get_parent().damage_bloon(area, area.get_parent().damage+area.get_parent().extra_damage)
	else:
		get_parent().damage_bloon(area, area.get_parent().damage)
