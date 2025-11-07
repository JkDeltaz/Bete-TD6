extends Node2D


var character
var upgrades_json

var visibility = false
var max_upgrade = false

func _ready():
	for child in get_children():
		child.get_node("upgrade_index").frame = 4
		child.get_node("upgrade_index").hframes = 5
		child.get_node("upgrade_index").scale = Vector2(0.28, -0.28)
		
		child.get_node("backgrounds/max_upgrade").visible = false
	$top_path_node/top_upgradeBtn.disabled = false
	$middle_path_node/middle_upgradeBtn.disabled = false
	$bottom_path_node/bottom_upgradeBtn.disabled = false
	max_upgrade = false

func _process(_delta):
	
	if get_parent().visible != visibility:
		visibility = get_parent().visible
		_ready()
	
	if get_parent().character != null:
		character = get_parent().character
		upgrades_json = character.upgrades
	
	if character != null:
		manage_upgrade_icons()

func manage_upgrade_icons():
	manage_top_upgrades()
	manage_middle_upgrades()
	manage_bottom_upgrades()

	
	var upgrade_path = character.upgrade_path
	
	var counter = 0
	for upgrade in upgrade_path:
		if upgrade >= 3:
			max_upgrade = true
		if max_upgrade and upgrade > 1 and upgrade < 3:
			block_upgrades(counter)
		counter += 1
		
	$top_path_node/path_blocked.visible = (upgrade_path[1] and upgrade_path[2])
	$middle_path_node/path_blocked.visible = (upgrade_path[0] and upgrade_path[2])
	$bottom_path_node/path_blocked.visible = (upgrade_path[0] and upgrade_path[1])

func block_upgrades(index):
	match index:
		0:
			$top_path_node/top_upgradeBtn.disabled = true
			$top_path_node/backgrounds/max_upgrade.visible = true
		1:
			$middle_path_node/middle_upgradeBtn.disabled = true
			$middle_path_node/backgrounds/max_upgrade.visible = true
		2:
			$bottom_path_node/bottom_upgradeBtn.disabled = true
			$bottom_path_node/backgrounds/max_upgrade.visible = true

func manage_top_upgrades():
	var top_path = upgrades_json.get("top_path")
	
	$top_path_node/last_upgrade_icon.visible = false
	$top_path_node/not_upgraded_text.visible = true
	$top_path_node/price_text.visible = true
	$top_path_node/possuido_text.visible = false
	$top_path_node/backgrounds/description_bg.visible = false
	$top_path_node/description_name_text.visible = false
	$top_path_node/description_text.visible = false
	$top_path_node/last_name_text.visible = false
	
	$top_path_node/upgrade_index.frame = 4 - character.upgrade_path[0]
	if character.upgrade_path[0] > 0:
		var last_top_upgrade = top_path.get(str(character.upgrade_path[0]))
		$top_path_node/last_upgrade_icon.visible = true
		$top_path_node/not_upgraded_text.visible = false
		$top_path_node/possuido_text.visible = true
		$top_path_node/last_name_text.visible = true
		$top_path_node/last_name_text.text = last_top_upgrade.get("name")
		$top_path_node/last_upgrade_icon.texture = load(last_top_upgrade.get("icon"))
		$top_path_node/last_upgrade_icon.scale = Vector2(last_top_upgrade.get("scale")[0], last_top_upgrade.get("scale")[1])

	if $top_path_node/check_hover.is_hovered() and character.upgrade_path[0] > 0:
		$top_path_node/description_name_text.visible = true
		$top_path_node/backgrounds/description_bg.visible = true
		$top_path_node/description_name_text.visible = true
		$top_path_node/description_text.visible = true
		$top_path_node/description_name_text.text = top_path.get(str(character.upgrade_path[0])).get("name")
		$top_path_node/description_text.text = top_path.get(str(character.upgrade_path[0])).get("description")
	if character.upgrade_path[0] >= 4:
		$top_path_node/backgrounds/icon_bg.color = "585a58"
		$top_path_node/top_upgradeBtn.mouse_default_cursor_shape = 0
		$top_path_node/next_upgrade_icon.texture = null
		$top_path_node/max_upgrades_text.visible = true
		$top_path_node/price_text.visible = false
		return
	
	
	
	$top_path_node/price_text.text = str(int(top_path.get(str(character.upgrade_path[0]+1)).get("cost")))
	$top_path_node/max_upgrades_text.visible = false
	$top_path_node/backgrounds/icon_bg.color = "10d80d"
	var next_top_upgrade = top_path.get(str(character.upgrade_path[0]+1))

	if $top_path_node/top_upgradeBtn.is_hovered() and character.upgrade_path[0] < 4:
		$top_path_node/description_name_text.visible = true
		$top_path_node/backgrounds/description_bg.visible = true
		$top_path_node/description_name_text.visible = true
		$top_path_node/description_text.visible = true
		$top_path_node/description_name_text.text = next_top_upgrade.get("name")
		$top_path_node/description_text.text = next_top_upgrade.get("description")

	$top_path_node/next_upgrade_icon.texture = load(next_top_upgrade.get("icon"))
	$top_path_node/next_upgrade_icon.scale = Vector2(next_top_upgrade.get("scale")[0], next_top_upgrade.get("scale")[1])

func manage_middle_upgrades():
	var middle_path = upgrades_json.get("middle_path")
	
	$middle_path_node/last_upgrade_icon.visible = false
	$middle_path_node/not_upgraded_text.visible = true
	$middle_path_node/price_text.visible = true
	$middle_path_node/possuido_text.visible = false
	$middle_path_node/backgrounds/description_bg.visible = false
	$middle_path_node/description_name_text.visible = false
	$middle_path_node/description_text.visible = false
	$middle_path_node/last_name_text.visible = false
	
	$middle_path_node/upgrade_index.frame = 4 - character.upgrade_path[1]
	if character.upgrade_path[1] > 0:
		var last_middle_upgrade = middle_path.get(str(character.upgrade_path[1]))
		$middle_path_node/last_upgrade_icon.visible = true
		$middle_path_node/not_upgraded_text.visible = false
		$middle_path_node/possuido_text.visible = true
		$middle_path_node/last_name_text.visible = true
		$middle_path_node/last_name_text.text = last_middle_upgrade.get("name")
		$middle_path_node/last_upgrade_icon.texture = load(last_middle_upgrade.get("icon"))
		$middle_path_node/last_upgrade_icon.scale = Vector2(last_middle_upgrade.get("scale")[0], last_middle_upgrade.get("scale")[1])

	if $middle_path_node/check_hover.is_hovered() and character.upgrade_path[1] > 0:
		$middle_path_node/description_name_text.visible = true
		$middle_path_node/backgrounds/description_bg.visible = true
		$middle_path_node/description_name_text.visible = true
		$middle_path_node/description_text.visible = true
		$middle_path_node/description_name_text.text = middle_path.get(str(character.upgrade_path[1])).get("name")
		$middle_path_node/description_text.text = middle_path.get(str(character.upgrade_path[1])).get("description")
		
	if character.upgrade_path[1] >= 4:
		$middle_path_node/backgrounds/icon_bg.color = "585a58"
		$middle_path_node/middle_upgradeBtn.mouse_default_cursor_shape = 0
		$middle_path_node/next_upgrade_icon.texture = null
		$middle_path_node/max_upgrades_text.visible = true
		$middle_path_node/price_text.visible = false
		return
	
	
	$middle_path_node/price_text.text = str(int(middle_path.get(str(character.upgrade_path[1]+1)).get("cost")))
	$middle_path_node/max_upgrades_text.visible = false
	$middle_path_node/backgrounds/icon_bg.color = "10d80d"
	var next_middle_upgrade = middle_path.get(str(character.upgrade_path[1]+1))

	$middle_path_node/next_upgrade_icon.texture = load(next_middle_upgrade.get("icon"))
	$middle_path_node/next_upgrade_icon.scale = Vector2(next_middle_upgrade.get("scale")[0], next_middle_upgrade.get("scale")[1])

	if $middle_path_node/middle_upgradeBtn.is_hovered() and character.upgrade_path[1] < 4:
		$middle_path_node/description_name_text.visible = true
		$middle_path_node/backgrounds/description_bg.visible = true
		$middle_path_node/description_name_text.visible = true
		$middle_path_node/description_text.visible = true
		$middle_path_node/description_name_text.text = next_middle_upgrade.get("name")
		$middle_path_node/description_text.text = next_middle_upgrade.get("description")

func manage_bottom_upgrades():
	var bottom_path = upgrades_json.get("bottom_path")
	
	$bottom_path_node/last_upgrade_icon.visible = false
	$bottom_path_node/not_upgraded_text.visible = true
	$bottom_path_node/price_text.visible = true
	$bottom_path_node/possuido_text.visible = false
	$bottom_path_node/backgrounds/description_bg.visible = false
	$bottom_path_node/description_name_text.visible = false
	$bottom_path_node/description_text.visible = false
	$bottom_path_node/last_name_text.visible = false
	
	$bottom_path_node/upgrade_index.frame = 4 - character.upgrade_path[2]
	if character.upgrade_path[2] > 0:
		var last_bottom_upgrade = bottom_path.get(str(character.upgrade_path[2]))
		$bottom_path_node/last_upgrade_icon.visible = true
		$bottom_path_node/not_upgraded_text.visible = false
		$bottom_path_node/possuido_text.visible = true
		$bottom_path_node/last_name_text.visible = true
		$bottom_path_node/last_name_text.text = last_bottom_upgrade.get("name")
		$bottom_path_node/last_upgrade_icon.texture = load(last_bottom_upgrade.get("icon"))
		$bottom_path_node/last_upgrade_icon.scale = Vector2(last_bottom_upgrade.get("scale")[0], last_bottom_upgrade.get("scale")[1])

	if $bottom_path_node/check_hover.is_hovered() and character.upgrade_path[2] > 0:
		$bottom_path_node/description_name_text.visible = true
		$bottom_path_node/backgrounds/description_bg.visible = true
		$bottom_path_node/description_name_text.visible = true
		$bottom_path_node/description_text.visible = true
		$bottom_path_node/description_name_text.text = bottom_path.get(str(character.upgrade_path[2])).get("name")
		$bottom_path_node/description_text.text = bottom_path.get(str(character.upgrade_path[2])).get("description")
	if character.upgrade_path[2] >= 4:
		$bottom_path_node/backgrounds/icon_bg.color = "585a58"
		$bottom_path_node/bottom_upgradeBtn.mouse_default_cursor_shape = 0
		$bottom_path_node/next_upgrade_icon.texture = null
		$bottom_path_node/max_upgrades_text.visible = true
		$bottom_path_node/price_text.visible = false
		return
	
	
	$bottom_path_node/price_text.text = str(int(bottom_path.get(str(character.upgrade_path[2]+1)).get("cost")))
	$bottom_path_node/max_upgrades_text.visible = false
	$bottom_path_node/backgrounds/icon_bg.color = "10d80d"
	var next_bottom_upgrade = bottom_path.get(str(character.upgrade_path[2]+1))

	$bottom_path_node/next_upgrade_icon.texture = load(next_bottom_upgrade.get("icon"))
	$bottom_path_node/next_upgrade_icon.scale = Vector2(next_bottom_upgrade.get("scale")[0], next_bottom_upgrade.get("scale")[1])

	if $bottom_path_node/bottom_upgradeBtn.is_hovered() and character.upgrade_path[2] < 4:
		$bottom_path_node/description_name_text.visible = true
		$bottom_path_node/backgrounds/description_bg.visible = true
		$bottom_path_node/description_name_text.visible = true
		$bottom_path_node/description_text.visible = true
		$bottom_path_node/description_name_text.text = next_bottom_upgrade.get("name")
		$bottom_path_node/description_text.text = next_bottom_upgrade.get("description")

func _on_top_upgrade_btn_pressed() -> void:
	if character.upgrade_path[0] >= 4:
		return
		
	var top_path = upgrades_json.get("top_path")
	var cost = top_path.get(str(character.upgrade_path[0]+1)).get("cost")
	var effects = top_path.get(str(character.upgrade_path[0]+1)).get("effects")
	var function_called = top_path.get(str(character.upgrade_path[0]+1)).get("function_called")
	var parameters = top_path.get(str(character.upgrade_path[0]+1)).get("parameters")
	
	if Global.action_points >= cost:
		character.upgrade_path[0] += 1
		character.bought_upgrade(effects, function_called, parameters)
		Global.action_points -= cost
		character.cost += cost
		SoundManager.play_sound("tower_upgrade")

func _on_middle_upgrade_btn_pressed() -> void:
	if is_instance_valid(character) and character.upgrade_path[1] >= 4:
		return
		
	var middle_path = upgrades_json.get("middle_path")
	var cost = middle_path.get(str(character.upgrade_path[1]+1)).get("cost")
	var effects = middle_path.get(str(character.upgrade_path[1]+1)).get("effects")
	var function_called = middle_path.get(str(character.upgrade_path[1]+1)).get("function_called")
	var parameters = middle_path.get(str(character.upgrade_path[1]+1)).get("parameters")
	
	if Global.action_points >= cost:
		character.upgrade_path[1] += 1
		character.bought_upgrade(effects, function_called, parameters)
		Global.action_points -= cost
		character.cost += cost
		SoundManager.play_sound("tower_upgrade")

func _on_bottom_upgrade_btn_pressed() -> void:
	if character.upgrade_path[2] >= 4:
		return
		
	var bottom_path = upgrades_json.get("bottom_path")
	var cost = bottom_path.get(str(character.upgrade_path[2]+1)).get("cost")
	var effects = bottom_path.get(str(character.upgrade_path[2]+1)).get("effects")
	var function_called = bottom_path.get(str(character.upgrade_path[2]+1)).get("function_called")
	var parameters = bottom_path.get(str(character.upgrade_path[2]+1)).get("parameters")
	
	if Global.action_points >= cost:
		character.upgrade_path[2] += 1
		character.bought_upgrade(effects, function_called, parameters)
		Global.action_points -= cost
		character.cost += cost
		SoundManager.play_sound("tower_upgrade")
