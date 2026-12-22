extends Node3D

var player
var enemies: Array = []
var step_index := 0
var completed := false
var enemies_remaining := 0
var secrets_found := 0
var message := ""
var message_time := 0.0
var marker: MeshInstance3D
var secret_nodes: Array[MeshInstance3D] = []
var found_secrets: Array[bool] = [false, false, false]

var steps := [
	{
		"title": "The Missing Ledger",
		"objective": "Meet Mara at the payphone",
		"position": Vector3(-15.0, 0.0, -15.0),
		"type": "interact",
		"message": "Mara: The ferry ledger vanished. Find it before the night crew does."
	},
	{
		"title": "The Missing Ledger",
		"objective": "Recover the ledger from the west block",
		"position": Vector3(29.0, 0.0, 0.0),
		"type": "interact",
		"message": "Mara: The route notes point to an old signal box at the floodwall."
	},
	{
		"title": "Unwelcome Company",
		"objective": "Deal with the hostiles in the district",
		"position": Vector3.ZERO,
		"type": "clear",
		"message": "Mara: Those people are looking for the ledger. Make sure they can't follow."
	},
	{
		"title": "A Quiet Crossing",
		"objective": "Deliver the ledger to the north floodgate",
		"position": Vector3(96.0, 0.0, -96.0),
		"type": "interact",
		"message": "Mara: The gate is clear. Leave the ledger in the signal locker."
	}
]

var secrets := [
	{
		"name": "Tomorrow's Broadcast",
		"position": Vector3(-109.0, 0.0, -105.0),
		"message": "A pocket radio crackles out tomorrow's weather report."
	},
	{
		"name": "The Tin Bird",
		"position": Vector3(108.0, 0.0, 106.0),
		"message": "A tiny brass bird is warm to the touch and humming softly."
	},
	{
		"name": "Unmapped Street",
		"position": Vector3(-107.0, 0.0, 108.0),
		"message": "Someone circled a street that does not appear on any city map."
	}
]


func configure(player_ref, enemy_refs: Array) -> void:
	player = player_ref
	enemies = enemy_refs


func _ready() -> void:
	_create_marker()
	_create_secret_objects()
	_set_message(steps[0].message)


func update_story(delta: float) -> void:
	message_time = maxf(0.0, message_time - delta)
	if completed:
		marker.visible = false
		return
	var current_step: Dictionary = steps[step_index]
	if current_step.type == "clear":
		if enemies_remaining == 0:
			_advance()
		else:
			marker.visible = false
	else:
		marker.visible = true
		var marker_position: Vector3 = current_step.position
		marker.position = marker_position + Vector3(0.0, 1.5 + sin(Time.get_ticks_msec() * 0.003) * 0.18, 0.0)


func interact(active_player, is_driving: bool) -> void:
	if is_driving:
		return
	for index in range(secrets.size()):
		if found_secrets[index]:
			continue
		var secret: Dictionary = secrets[index]
		if active_player.global_position.distance_to(secret.position) <= 3.0:
			found_secrets[index] = true
			secrets_found += 1
			secret_nodes[index].visible = false
			_set_message("%s  —  Secret discovered %d/%d." % [secret.message, secrets_found, secrets.size()])
			return
	if completed:
		return
	var current_step: Dictionary = steps[step_index]
	if current_step.type == "interact" and active_player.global_position.distance_to(current_step.position) <= 3.5:
		_advance()


func enemy_defeated() -> void:
	if not completed and steps[step_index].type == "clear":
		enemies_remaining = maxi(0, enemies_remaining - 1)


func status_text() -> String:
	if completed:
		return "STORY COMPLETE  |  Secrets %d / %d" % [secrets_found, secrets.size()]
	var current_step: Dictionary = steps[step_index]
	if current_step.type == "clear":
		return "%s\n%s: %d remaining" % [current_step.title, current_step.objective, enemies_remaining]
	return "%s\nObjective: %s" % [current_step.title, current_step.objective]


func current_message() -> String:
	return message if message_time > 0.0 else ""


func announce(value: String) -> void:
	_set_message(value)


func secret_count() -> int:
	return secrets.size()


func _advance() -> void:
	step_index += 1
	if step_index >= steps.size():
		completed = true
		_set_message("Mara: The route is closed for good. Greyhaven gets one quiet night.")
		return
	var current_step: Dictionary = steps[step_index]
	if current_step.type == "clear":
		enemies_remaining = 0
		for enemy in enemies:
			if is_instance_valid(enemy) and enemy.health > 0:
				enemies_remaining += 1
	_set_message(current_step.message)


func _set_message(value: String) -> void:
	message = value
	message_time = 6.0


func _create_marker() -> void:
	marker = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.42
	sphere.height = 0.84
	marker.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.95, 0.7, 0.22, 0.8)
	material.emission_enabled = true
	material.emission = Color(0.95, 0.46, 0.08)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	marker.material_override = material
	add_child(marker)


func _create_secret_objects() -> void:
	for index in range(secrets.size()):
		var secret: Dictionary = secrets[index]
		var object := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.34
		mesh.height = 0.68
		object.mesh = mesh
		object.position = secret.position + Vector3(0.0, 0.55, 0.0)
		var material := StandardMaterial3D.new()
		material.albedo_color = [Color(0.24, 0.78, 0.86), Color(0.82, 0.67, 0.28), Color(0.68, 0.45, 0.83)][index]
		material.emission_enabled = true
		material.emission = material.albedo_color * 0.4
		object.material_override = material
		add_child(object)
		secret_nodes.append(object)
