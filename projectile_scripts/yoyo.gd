extends projectile_base

var default_max = Vector2(5, -200)

func _ready():
	pass

func define_stats(damage: int, pierce: int, direction: Vector2, parent_rotation: float):
	self.damage = damage
	self.dir = direction
	self.pierce = pierce

func _process(delta):
	#velocity = dir * speed * 10
	move_and_slide()
	
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon: base_bloon):
	pierce -= 1


func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "extend":
		$anim.play("maintain")
		$timer.start()


func _on_timer_timeout() -> void:
	$anim.play("retract")
