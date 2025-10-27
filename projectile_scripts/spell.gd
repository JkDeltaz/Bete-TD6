extends projectile_base

var effect
var stunned = false

func _ready():
	match effect:
		"petrificus":
			$sprite.modulate = Color(20, 20, 200, 255)
		"expulso":
			$sprite.modulate = Color(255, 0, 0, 255)
		"avada_kedavra":
			$sprite.modulate = Color(0, 255, 0, 255)
			$sprite.scale *= 1.2

func _process(delta):
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon: base_bloon):
	if effect == "petrificus" and not stunned and not bloon.ovni:
		bloon.set_debuff("stun", 999, 999, null)
		stunned = true
	if effect == "expulso":
		if not bloon.ovni:
			bloon.set_debuff("knockback", 5, 0.3, null)
		else:
			bloon.set_debuff("knockback", 1, 0.3, null)

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "default":
		$anim.play("fade_out")
	else:
		queue_free()
