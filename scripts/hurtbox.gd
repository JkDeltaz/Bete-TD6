extends Area2D

func _ready():
	connect("area_entered", Callable(self, "_on_area_entered"))


func _on_area_entered(area: Area2D) -> void:
	
	if not area.get_collision_mask_value(7) and get_parent().camo == true:
		return
	if not area.get_collision_mask_value(8) and get_parent().lead == true:
		SoundManager.play_sound("hitmetal_0"+str(randi_range(1, 4)))
		return
	
	
	if "extra_damage" in area.get_parent():
		get_parent().damage_bloon(area, area.get_parent().damage+area.get_parent().extra_damage)
	else:
		get_parent().damage_bloon(area, area.get_parent().damage)
