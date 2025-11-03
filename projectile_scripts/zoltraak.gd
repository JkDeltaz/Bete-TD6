extends projectile_base

var stun = false
var karma_explosion = false
var stun_time = 0.5

var explosion_load
var explosion_summoned = false
var slow = false

func _ready():
	super()
	if karma_explosion:
		explosion_load = load("res://projectiles/karma_explosion.tscn")

func _process(delta):
	velocity = dir * speed * 10
	move_and_slide()
	
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon: base_bloon):
	pierce -= 1
	var vfx_load = load("res://visual_effects/capture_stille.tscn")
	
	
	if bloon.ovni:
		stun_time /= 6.0
		if character.upgrade_path[2] < 4:
			return
	
	if karma_explosion and pierce > 0 and explosion_summoned == false:
		var explosion_instance: projectile_base = explosion_load.instantiate()
		explosion_instance.character = character
		explosion_instance.define_stats(5, 999, Vector2(), 0)
		explosion_instance.global_position = self.global_position
		get_parent().call_deferred("add_child", explosion_instance)
		explosion_summoned = true
	
	
	if slow:
		bloon.set_debuff("slow", 0.7, 2, null)
	for debuff in bloon.debuffs:
		if debuff.get("effect") == "stun":
			return
	if stun:
		if stun_time == 0.5: # sem upgrade
			bloon.set_debuff("stun", stun_time, stun_time, vfx_load)
		else: #stun_time = 1, com upgrade
			bloon.set_debuff("dmg_stun", stun_time, stun_time, vfx_load)
	

func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()
