extends Node2D

var time_remaining: int = 3
var money = 0

func _ready():
	$timer.wait_time = time_remaining

func _on_timer_timeout() -> void:
	queue_free()
