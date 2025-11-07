extends PathFollow2D
class_name base_bloon

var speed: float

var immune_to_explosion: bool = false
var immune_to_ice: bool = false
var immune_to_magic: bool = false
var camo: bool = false
var lead: bool = false
var regrow: bool = false
var regrow_last: String
var regrow_parent

var health = 1

var child_bloon = []
var can_die = false
var to_die = false

var debuffs = []

var child_instances = []
var bloons_spawned: float = 0

var immunity_to: Area2D

var add_pop_to

signal finished_spawning

var immunity_timer: Timer

@onready var detect_area: Area2D = get_node("detect_area")
@onready var hurtbox: Area2D = get_node("hurtbox")

var ovni = false
var damage_multiplied = false

func _ready():
	self.loop = false
	if $anim.current_animation != "pop" and not camo and not regrow:
		$anim.play("default")
	if $anim.current_animation != "regrow" and regrow:
		$anim.play("regrow")
	
	immunity_timer = Timer.new()
	add_child(immunity_timer)
	immunity_timer.start(0.08)
	immunity_timer.one_shot = true
	immunity_timer.connect("timeout", Callable(self, "remove_immunity"))
	
	var one_sec_timer = Timer.new()
	one_sec_timer.autostart = true
	one_sec_timer.wait_time = 1
	add_child(one_sec_timer)
	one_sec_timer.connect("timeout", Callable(self, "one_sec_timeout"))
	
	get_node("camo_sprite").visible = camo and not regrow
	if has_node("regrow_camo"):
		get_node("regrow_camo").visible = camo and regrow
	if camo:
		detect_area.set_collision_layer_value(7, true)
		detect_area.set_collision_layer_value(2, false)
	
	if regrow:
		var regrow_timer = Timer.new()
		regrow_timer.wait_time = 1.5
		regrow_timer.connect("timeout", Callable(self, "regrow_bloon"))
		
		add_child(regrow_timer)
		regrow_timer.start()

func set_camo(value):
	camo = value
	get_node("camo_sprite").visible = camo and not regrow
	if has_node("regrow_camo"):
		get_node("regrow_camo").visible = camo and regrow
	detect_area.set_collision_layer_value(7, camo)
	detect_area.set_collision_layer_value(2, !camo)

func remove_immunity():
	immunity_to = null
	immunity_timer.queue_free()

func _process(delta):
	var total_speed_multiplier = 1
	for debuff in debuffs:
		if debuff.get("effect") == "knockback":
			self.progress_ratio = lerp(progress_ratio, progress_ratio-debuff.get("effect_amount")*delta, 0.2)
			return
		if debuff.get("effect") in ["stun", "dmg_stun"]:
			return
		if debuff.get("effect") == "slow":
			total_speed_multiplier = debuff.get("effect_amount") if total_speed_multiplier == 1 else total_speed_multiplier + debuff.get("effect_amount")
	
	if health > 0:
		self.progress_ratio += speed * delta * 0.05 * total_speed_multiplier
	if is_equal_approx(self.progress_ratio, 1.0):
		var damage = health
		for bloon_group in child_bloon:
			for bloon in bloon_group:
				damage += bloon[1]
		Global.damage(damage)
		queue_free()

func set_debuff(effect, effect_amount, time, vfx):
	var debuff_timer
	if time:
		debuff_timer = Timer.new()
		debuff_timer.autostart = true
		debuff_timer.wait_time = time
		add_child(debuff_timer)
		debuff_timer.connect("timeout", debuff_timeout.bind(debuff_timer))
	
	if vfx:
		var vfx_instance = vfx.instantiate()
		vfx_instance.time_remaining = time
		add_child(vfx.instantiate())
	
	if effect == "increase_damage":
		damage_multiplied = true
	
	debuffs.append({"effect": effect, "effect_amount": effect_amount, "time": time, "vfx": vfx, "timer": debuff_timer})

func has_debuff(debuff_name):
	for debuff in debuffs:
		if debuff.get("effect") == debuff_name:
			return true
	return false

func debuff_timeout(debuff_timer):
	for debuff in debuffs:
		if debuff.get("effect") == "increase_damage":
			damage_multiplied = false
		if debuff.get("timer") == debuff_timer:
			debuffs.erase(debuff)
	debuff_timer.queue_free()

func damage_bloon(projectile, damage):
	if projectile == immunity_to and projectile != null:
		return
	
	if projectile != null:
		if projectile.get_parent().has_method("pierced_bloon"):
			projectile.get_parent().pierced_bloon(self)
	
	for debuff in debuffs:
		if debuff.get("effect") == "dmg_stun":
			damage *= 1.5
		if debuff.get("effect") == "increase_damage" and not damage_multiplied:
			damage *= debuff.get("effect_amount")
	
	var remaining_damage = damage - health
	if remaining_damage < 1:
		remaining_damage = 0
	
	health -= damage
	if health <= 0:
		pop(projectile, remaining_damage)
	elif "ceramic" in name:
		SoundManager.play_sound("hitceramic_0"+str(randi_range(1, 4)))
	elif lead:
		SoundManager.play_sound("hitmetal_0"+str(randi_range(1, 4)))

func pop(projectile, remaining_damage):
	if $anim.current_animation == "pop":
		return
	$anim.play("pop")
	$camo_sprite.visible = false
	if has_node("regrow_camo"):
		get_node("regrow_camo").visible = false
	
	SoundManager.play_sound("pop_0"+str(randi_range(1, 4)))
	
	if projectile != null:
		if "character" in projectile.get_parent():
			add_pop_to = projectile.get_parent().character
		else:
			add_pop_to = projectile.get_parent()
	
	for debuff in debuffs:
		if debuff.get("effect") == "remove_layers":
			Global.action_points += len(child_bloon) * debuff.get("effect_amount")
			return
	
	for bloon_layer in child_bloon:
		bloons_spawned = 0 # bug: Spawnnando + amarelo
		for bloon in bloon_layer:
			if (bloon[1] - remaining_damage) <= 0:
				remaining_damage -= bloon[1]
				Global.action_points += 1
				if projectile != null:
					if "character" in projectile.get_parent() and is_instance_valid(projectile.get_parent().character):
						projectile.get_parent().character.add_pops(1)
					else:
						if has_method("add_pops"):
							projectile.get_parent().add_pops(1)
				continue
			
			var bloon_instance = load(bloon[0]).instantiate()
			bloon_instance.camo = self.camo
			bloon_instance.regrow = self.regrow
			if regrow_parent == null:
				bloon_instance.regrow_parent = self.scene_file_path
			bloon_instance.regrow_last = self.regrow_last
			get_parent().call_deferred("add_child", bloon_instance)
			bloons_spawned += 1
			bloon_instance.immunity_to = projectile
			bloon_instance.call_deferred("set", "progress_ratio", self.progress_ratio)
			
			for debuff in debuffs:
				var effect = debuff.get("effect")
				var effect_amount = debuff.get("effect_amount")
				var time_remaining
				if debuff.get("timer") != null:
					time_remaining = debuff.get("timer").time_left
				var vfx = debuff.get("vfx")
				bloon_instance.set_debuff(effect, effect_amount, time_remaining, vfx)
			
			child_instances.append(bloon_instance)
			if bloons_spawned:
				bloon_instance.call_deferred("set", "progress_ratio", self.progress_ratio+(bloons_spawned/100))
		if bloons_spawned >= len(bloon_layer):
			continue

func _on_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "pop":
		delete()

func delete():
	if add_pop_to != null and is_instance_valid(add_pop_to):
		add_pop_to.add_pops(1)
	Global.action_points += 1
	call_deferred("queue_free")

func one_sec_timeout():
	for debuff in debuffs:
		if debuff.get("effect") == "dmg_over_time":
			damage_bloon(null, debuff.get("effect_amount"))

func remove_camo():
	camo = false
	get_node("camo_sprite").visible = false
	if has_node("regrow_camo"):
		get_node("regrow_camo").visible = camo and regrow

func regrow_bloon():
	for debuff in debuffs:
		if debuff.get("effect") == "remove_regrow":
			return
	if regrow_parent == null:
		return
	
	var bloon_instance: base_bloon = load(regrow_parent).instantiate()
	if regrow_parent == regrow_last:
		bloon_instance.regrow_parent = null
	else:
		bloon_instance.regrow_last = self.regrow_last
	
	bloon_instance.camo = self.camo
	bloon_instance.regrow = self.regrow
	bloon_instance.lead = self.lead
	bloon_instance.call_deferred("set", "progress_ratio", self.progress_ratio)
	
	get_parent().add_child(bloon_instance)
	queue_free()
