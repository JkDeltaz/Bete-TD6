extends projectile_base

var stun = false
var stun_time = 0.5

func _process(delta):
	velocity = dir * speed * 10
	move_and_slide()
	
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon: base_bloon):
	pierce -= 1
	var vfx_load = load("res://visual_effects/capture_stille.tscn")
	
	if bloon.ovni:
		stun_time /= 3.0
		if character.upgrade_path[2] < 4:
			return
	
	if stun:
		if stun_time == 0.5: # sem upgrade
			bloon.set_debuff("stun", stun_time, stun_time, vfx_load)
		else: #stun_time = 1, com upgrade
			bloon.set_debuff("dmg_stun", stun_time, stun_time, vfx_load)

func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()
