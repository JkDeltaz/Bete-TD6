extends Node

@onready var pop_01 = load("res://assets/sfx/bloon/pop_01.wav")
@onready var pop_02 = load("res://assets/sfx/bloon/pop_02.wav")
@onready var pop_03 = load("res://assets/sfx/bloon/pop_03.wav")
@onready var pop_04 = load("res://assets/sfx/bloon/pop_04.wav")

@onready var hitmetal_01 = load("res://assets/sfx/bloon/hitmetal_01.wav")
@onready var hitmetal_02 = load("res://assets/sfx/bloon/hitmetal_02.wav")
@onready var hitmetal_03 = load("res://assets/sfx/bloon/hitmetal_03.wav")
@onready var hitmetal_04 = load("res://assets/sfx/bloon/hitmetal_04.wav")

@onready var hitceramic_01 = load("res://assets/sfx/bloon/hitceramic_01.wav")
@onready var hitceramic_02 = load("res://assets/sfx/bloon/hitceramic_02.wav")
@onready var hitceramic_03 = load("res://assets/sfx/bloon/hitceramic_03.wav")
@onready var hitceramic_04 = load("res://assets/sfx/bloon/hitceramic_04.wav")

@onready var sword_swing = load("res://assets/sfx/sword_swing.mp3")

@onready var click_01 = load("res://assets/sfx/UI/UIClick03.wav")
@onready var click_02 = load("res://assets/sfx/UI/UIClick02.wav")

@onready var item_bought = load("res://assets/sfx/UI/UIChestOpen.wav")

@onready var defeat = "res://assets/sfx/UI/UIDefeat.wav"
@onready var victory = "res://assets/sfx/UI/UIVictory.wav"

@onready var tower_upgrade = load("res://assets/sfx/tower_upgrade.wav")
@onready var tower_levelup = load("res://assets/sfx/tower_levelup.wav")

@onready var note_01 = load("res://assets/sfx/heitor/note_01.mp3")
@onready var note_02 = load("res://assets/sfx/heitor/note_02.mp3")
@onready var note_03 = load("res://assets/sfx/heitor/note_03.mp3")
@onready var thunder = load("res://assets/sfx/heitor/thunder.mp3")


@onready var place = load("res://assets/sfx/place.wav")

@onready var current_music
var currently_playing = []

var volume = 100

# MUSIC

var fade_in_tween: Tween
var fade_out_tween: Tween
func play_music(music_name):
	fade_in_tween = create_tween()
	fade_out_tween = create_tween()
	for music in get_children():
		if music.name == music_name and music.playing:
			return
	
	var true_volume = linear_to_db(clamp(volume / 100.0, 0.0, 1.0))
	get_node(str(music_name)).play()
	if not current_music:
		fade_in_tween.tween_property(get_node(music_name), "volume_db", true_volume, 3)
		current_music = get_node(music_name)
		return
	
	fade_out_tween.tween_property(current_music, "volume_db", -80, 2)
	fade_out_tween.tween_callback(current_music.stop)
	fade_in_tween.tween_property(get_node(str(music_name)), "volume_db", true_volume, 2)
	current_music = get_node(str(music_name))

func stop_music():
	current_music.stop()

func _process(delta: float) -> void:
	var linear = clamp(volume / 100.0, 0.0, 1.0)
	if not fade_in_tween.is_running() and not fade_out_tween.is_running():
		current_music.volume_db = linear_to_db(linear)

# SFX
func play_sound(sound_name):
	var sound
	
	if currently_playing.count(sound_name) >= 2:
		return
	
	if get(sound_name) is String:
		sound = load(get(sound_name))
	else:
		sound = get(sound_name)
	
	var audio_player = AudioStreamPlayer.new()
	audio_player.stream = sound
	add_child(audio_player)
	audio_player.play()
	audio_player.connect("finished", remove_sound.bind(audio_player, sound_name))
	currently_playing.append(sound_name)
	adjust_sound(audio_player, sound_name)

func play_sound_with_speed(sound_name, speed):
	if currently_playing.count(sound_name) >= 4:
		return
	
	var sound_instance = get(sound_name)
	var audio_player = AudioStreamPlayer.new()
	audio_player.stream = sound_instance
	audio_player.pitch_scale = speed
	add_child(audio_player)
	audio_player.play()
	audio_player.connect("finished", remove_sound.bind(audio_player, sound_name))
	currently_playing.append(sound_name)
	adjust_sound(audio_player, sound_name)

func remove_sound(sound, sound_name):
	currently_playing.pop_at(currently_playing.find(sound))
	sound.queue_free()

func adjust_sound(sound_instance: AudioStreamPlayer, sound_name):
	var true_volume = linear_to_db(clamp(volume / 100.0, 0.0, 1.0))
	if "pop" in sound_name:
			sound_instance.volume_db = true_volume
	if "note" in sound_name:
			sound_instance.volume_db = true_volume
