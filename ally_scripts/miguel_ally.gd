extends ally_base

var can_pop_camo = false
var can_pop_lead = false

func _ready():
	super()
	
	if can_pop_camo:
		$hitbox.set_collision_mask_value(7, true)
	if can_pop_lead:
		$hitbox.set_collision_mask_value(8, true)
	
	var random = randi_range(0, 2)
	match random:
		0:
			$anim.play("brenno")
		1:
			$anim.play("carlinhos")
		2:
			$anim.play("baiano")
