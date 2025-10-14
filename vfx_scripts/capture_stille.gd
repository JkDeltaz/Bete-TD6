extends Node2D

var time_remaining: int = 3

func _ready():
	$timer.wait_time = time_remaining
	if get_parent().ovni == true:
		scale.x = 1.2
		scale.y = 0.6

func _on_timer_timeout() -> void:
	queue_free()
