extends PathFollow2D
class_name ally_base

var character

var speed: float
var damage: int
var health: int

var is_ally = true

var total_speed_multiplier: float = 1

var buffed = false

func _ready():
	var hitbox: Area2D = get_node("hitbox")
	hitbox.connect("area_entered", Callable(self, "remove_health"))
	self.progress_ratio = 1

func _process(delta):
	self.progress_ratio -= speed * delta * 0.05 * total_speed_multiplier
	if self.progress_ratio <= 0.01:
		queue_free()

func remove_health(area):
	var bloon: base_bloon = area.get_parent()
	var damage_self = 0
	
	if -bloon.health > 0:
		damage_self = -bloon.health
	else:
		damage_self = damage
	
	health -= damage_self
	if health <= 0:
		queue_free()

func set_debuff(a, b, c, d):
	pass
