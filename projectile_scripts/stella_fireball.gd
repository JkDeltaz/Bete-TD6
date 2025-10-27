extends projectile_base


var burn = false
var explosion = false
var explosion_load = load("res://projectiles/stella_explosion.tscn")
var explosion_spawned = false
var effect = preload("res://visual_effects/fire_debuff.tscn")

func _ready():
	super()

func _process(delta):
	velocity = dir * speed * 12
	move_and_slide()

	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon: base_bloon):
	pierce -= 1
	if burn:
		var count = 0
		for debuff in bloon.debuffs:
			if debuff.get("effect") == "dmg_over_time":
				count += 1
		if count < 2:
			bloon.set_debuff("dmg_over_time", 1, 6, effect)
	if explosion and not explosion_spawned:
		var explosion_instance: projectile_base = explosion_load.instantiate()
		explosion_instance.define_stats(damage*2, 10, Vector2.ZERO, 0)
		explosion_instance.character = self.character
		explosion_instance.global_position = self.global_position
		get_parent().call_deferred("add_child", explosion_instance)
		explosion_spawned = true

func _on_visible_on_screen_enabler_2d_screen_exited() -> void:
	queue_free()
