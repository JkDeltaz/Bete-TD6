extends projectile_base

var default_max = Vector2(5, -200)

var string_extra_damage = 0
var yoyo_extra_damage = 0

var string_slow = false
var charm = false
var remove_camo = false

func _ready():
	super()
	$anim.play("extend")
	$anim.speed_scale = speed

func define_stats(damage: int, pierce: int, direction: Vector2, parent_rotation: float):
	self.damage = damage
	self.dir = direction
	self.pierce = pierce

func _process(delta):
	#velocity = dir * speed * 10
	move_and_slide()
	
	if pierce <= 0:
		$anim.play("retract")

func pierced_bloon(bloon: base_bloon):
	if is_instance_valid(bloon) and bloon != null:
		if charm and not bloon.has_debuff("increase_damage"):
			bloon.set_debuff("increase_damage", 1.5, 3, load("res://visual_effects/ladybug_debuff.tscn"))
		if remove_camo:
			bloon.set_camo(false)
	pierce -= 1


func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "extend":
		$anim.play("maintain")
		$timer.start()
	if anim_name == "retract":
		queue_free()

func _on_timer_timeout() -> void:
	$anim.play("retract")


func _on_yoyo_hitbox_area_entered(area: Area2D) -> void:
	var bloon: base_bloon = area.get_parent()
	
	bloon.damage_bloon(null, yoyo_extra_damage)

func _on_string_hitbox_area_entered(area: Area2D) -> void:
	var bloon: base_bloon = area.get_parent()
	
	bloon.damage_bloon(null, string_extra_damage)
	
	if string_slow:
		bloon.set_debuff("slow", 0.7, 2, null)
