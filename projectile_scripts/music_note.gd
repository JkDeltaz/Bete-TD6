extends projectile_base

var textures = [
	"res://assets/hero_assets/heitor/musical_notes/note1.png", 
	"res://assets/hero_assets/heitor/musical_notes/note2.png",
	"res://assets/hero_assets/heitor/musical_notes/note3.png",
	]

func _ready():
	super()
	var random = randi_range(0, 2)
	$sprite.texture = load(textures[random])
	match random:
		0:
			SoundManager.play_sound("note_01")
		1:
			SoundManager.play_sound("note_02")
		2:
			SoundManager.play_sound("note_03")
	var random_color = Color(randf(), randf(), randf())
	modulate = random_color

var target
func _process(delta):
	var bloons: Array = get_tree().current_scene.get_child(0).get_node("map_path").get_children()
	if bloons:
		bloons.reverse()
		for bloon in bloons:
			if bloon.get_node("anim").current_animation != "pop":
				target = bloon
	else:
		queue_free()
	if target:
		var dir = (target.global_position - global_position).normalized()
		
		var horizontal_velocity = dir * speed * 3
		
		var wave_height = 10   # altura do arco
		var wave_speed = 30.0      # velocidade do movimento curvo
		var vertical_offset = Vector2(0, -sin(Time.get_ticks_msec() / 1000.0 * wave_speed) * wave_height)
		
		velocity = horizontal_velocity + vertical_offset * delta
		move_and_slide()
	
	if pierce <= 0:
		queue_free()

func pierced_bloon(bloon):
	pierce -= 1
	if bloon.ovni == true:
		queue_free()
