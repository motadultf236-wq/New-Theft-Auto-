extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const VehicleScript = preload("res://scripts/vehicle.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const StoryScript = preload("res://scripts/story_mode.gd")
const WeaponCatalog = preload("res://scripts/weapon_catalog.gd")
const ProjectileScript = preload("res://scripts/weapon_projectile.gd")
const MineScript = preload("res://scripts/proximity_mine.gd")

const BLOCK_SPACING := 48.0
const CITY_RADIUS := 2

var player
var vehicle
var camera: Camera3D
var hud_label: Label
var hint_label: Label
var combat_label: Label
var story_label: Label
var dialogue_label: Label
var crosshair: Label
var story_mode
var driving := false
var camera_yaw := 0.0
var camera_pitch := -0.16
var fire_cooldown := 0.0
var active_weapon := 0
var weapons: Array[Dictionary] = WeaponCatalog.all()
var enemies: Array[Node3D] = []
var random := RandomNumberGenerator.new()


func _ready() -> void:
	_setup_input()
	_setup_environment()
	camera = get_node("FollowCamera")
	_build_city()
	_create_vehicle()
	_create_player()
	_create_enemies()
	_create_story_mode()
	_create_hud()
	random.randomize()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	var target: Node3D = vehicle if driving else player
	if not is_instance_valid(target):
		return
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	if is_instance_valid(story_mode):
		story_mode.update_story(delta)
	var camera_distance := 7.0 if driving else 5.8
	var camera_offset := Vector3(0.0, 0.0, camera_distance).rotated(Vector3.RIGHT, camera_pitch).rotated(Vector3.UP, camera_yaw)
	var desired_position := target.global_position + Vector3(0.0, 1.2, 0.0) + camera_offset
	camera.global_position = camera.global_position.lerp(desired_position, 1.0 - exp(-5.0 * delta))
	camera.look_at(target.global_position + Vector3(0.0, 1.2, 0.0), Vector3.UP)
	if not driving and Input.is_action_pressed("fire"):
		_fire_weapon()
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if driving:
			_exit_vehicle()
		else:
			_enter_vehicle_if_close()
	elif event.is_action_pressed("reload"):
		_reload_weapon()
	elif event.is_action_pressed("story_interact"):
		story_mode.interact(player, driving)
	elif event.is_action_pressed("weapon_previous"):
		_select_weapon(active_weapon - 1)
	elif event.is_action_pressed("weapon_next"):
		_select_weapon(active_weapon + 1)
	elif event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_yaw -= event.relative.x * 0.003
		camera_pitch = clampf(camera_pitch - event.relative.y * 0.002, -0.85, 0.18)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_select_weapon(active_weapon - 1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_select_weapon(active_weapon + 1)
	else:
		for slot in range(weapons.size()):
			if slot < 9 and event.is_action_pressed("weapon_slot_%d" % (slot + 1)):
				_select_weapon(slot)
				break


func _setup_input() -> void:
	_bind_key("move_forward", KEY_W)
	_bind_key("move_backward", KEY_S)
	_bind_key("move_left", KEY_A)
	_bind_key("move_right", KEY_D)
	_bind_key("sprint", KEY_SHIFT)
	_bind_key("handbrake", KEY_SPACE)
	_bind_key("interact", KEY_E)
	_bind_key("pause", KEY_ESCAPE)
	_bind_key("reload", KEY_R)
	_bind_key("story_interact", KEY_F)
	_bind_key("weapon_previous", KEY_Q)
	_bind_key("weapon_next", KEY_G)
	for slot in range(mini(weapons.size(), 9)):
		_bind_key("weapon_slot_%d" % (slot + 1), KEY_1 + slot)
	if not InputMap.has_action("fire"):
		InputMap.add_action("fire")
	var fire_event := InputEventMouseButton.new()
	fire_event.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("fire", fire_event)


func _bind_key(action_name: StringName, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action_name, event)


func _setup_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.18, 0.36, 0.55)
	sky_material.sky_horizon_color = Color(0.72, 0.78, 0.8)
	sky_material.ground_bottom_color = Color(0.16, 0.18, 0.19)
	sky_material.ground_horizon_color = Color(0.55, 0.59, 0.58)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.68, 0.76)
	environment.ambient_light_energy = 0.7
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.62, 0.7, 0.75)
	environment.fog_density = 0.0015
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)


func _build_city() -> void:
	_add_box("CityBase", Vector3(0.0, -0.5, 0.0), Vector3(260.0, 1.0, 260.0), Color(0.21, 0.27, 0.22), true)
	var asphalt := Color(0.13, 0.15, 0.16)
	var sidewalk := Color(0.43, 0.45, 0.44)
	for block in range(-CITY_RADIUS, CITY_RADIUS + 1):
		var street_position := float(block) * BLOCK_SPACING
		_add_box("EastWestRoad", Vector3(0.0, 0.015, street_position), Vector3(260.0, 0.08, 12.0), asphalt, false)
		_add_box("NorthSouthRoad", Vector3(street_position, 0.016, 0.0), Vector3(12.0, 0.08, 260.0), asphalt, false)
		_add_lane_marks(street_position)

	for block_x in range(-CITY_RADIUS, CITY_RADIUS):
		for block_z in range(-CITY_RADIUS, CITY_RADIUS):
			var center := Vector3((block_x + 0.5) * BLOCK_SPACING, 0.0, (block_z + 0.5) * BLOCK_SPACING)
			_add_box("Sidewalk", center + Vector3(0.0, 0.09, 0.0), Vector3(33.0, 0.18, 33.0), sidewalk, false)
			_add_building_block(center, block_x, block_z)

	for street in range(-CITY_RADIUS, CITY_RADIUS + 1):
		var p := float(street) * BLOCK_SPACING
		_add_streetlight(Vector3(7.5, 0.0, p + 8.0))
		_add_streetlight(Vector3(p + 8.0, 0.0, -7.5))

	_add_tree(Vector3(-16.0, 0.0, -15.0))
	_add_tree(Vector3(17.0, 0.0, 16.0))
	_add_tree(Vector3(-63.0, 0.0, 39.0))


func _add_lane_marks(street_position: float) -> void:
	for mark in range(-10, 11):
		var x := float(mark) * 11.0
		if absf(x - street_position) > 7.0:
			_add_box("RoadDash", Vector3(x, 0.07, street_position), Vector3(3.0, 0.025, 0.14), Color(0.84, 0.78, 0.55), false)
		var z := float(mark) * 11.0
		if absf(z - street_position) > 7.0:
			_add_box("RoadDash", Vector3(street_position, 0.07, z), Vector3(0.14, 0.025, 3.0), Color(0.84, 0.78, 0.55), false)


func _add_building_block(center: Vector3, block_x: int, block_z: int) -> void:
	var seed_value := absi(block_x * 37 + block_z * 91 + 173)
	var palette := [
		Color(0.57, 0.52, 0.45),
		Color(0.47, 0.52, 0.53),
		Color(0.62, 0.59, 0.52),
		Color(0.38, 0.44, 0.47),
		Color(0.66, 0.63, 0.56)
	]
	for part in range(3):
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value * 13 + part * 71
		var width := rng.randf_range(8.0, 12.5)
		var depth := rng.randf_range(8.0, 12.0)
		var height := rng.randf_range(9.0, 25.0)
		var local_position := Vector3(rng.randf_range(-8.0, 8.0), height * 0.5 + 0.18, rng.randf_range(-8.0, 8.0))
		var facade: Color = palette[rng.randi_range(0, palette.size() - 1)]
		_add_box("Building", center + local_position, Vector3(width, height, depth), facade, true)
		_add_box("Roof", center + local_position + Vector3(0.0, height * 0.5 + 0.2, 0.0), Vector3(width + 0.18, 0.35, depth + 0.18), facade.darkened(0.18), false)
		for floor_index in range(1, int(height / 3.2)):
			var y := local_position.y - height * 0.5 + float(floor_index) * 3.2
			for window_index in range(3):
				var window_x := local_position.x + (float(window_index) - 1.0) * width * 0.27
				var window_z := local_position.z + (float(window_index) - 1.0) * depth * 0.27
				var glass := Color(0.17, 0.26, 0.3)
				_add_box("Window", center + Vector3(window_x, y, local_position.z - depth * 0.5 - 0.025), Vector3(width * 0.16, 1.15, 0.06), glass, false)
				_add_box("Window", center + Vector3(window_x, y, local_position.z + depth * 0.5 + 0.025), Vector3(width * 0.16, 1.15, 0.06), glass, false)
				_add_box("Window", center + Vector3(local_position.x - width * 0.5 - 0.025, y, window_z), Vector3(0.06, 1.15, depth * 0.16), glass, false)
				_add_box("Window", center + Vector3(local_position.x + width * 0.5 + 0.025, y, window_z), Vector3(0.06, 1.15, depth * 0.16), glass, false)
		_add_rooftop_unit(center + local_position + Vector3(width * 0.22, height * 0.5 + 0.55, depth * 0.15))


func _add_rooftop_unit(position: Vector3) -> void:
	_add_box("RooftopVent", position, Vector3(1.7, 0.55, 1.2), Color(0.35, 0.37, 0.36), false)
	_add_box("VentCap", position + Vector3(0.0, 0.34, 0.0), Vector3(1.9, 0.12, 1.4), Color(0.26, 0.28, 0.28), false)


func _add_streetlight(position: Vector3) -> void:
	_add_box("LampPost", position + Vector3(0.0, 2.5, 0.0), Vector3(0.12, 5.0, 0.12), Color(0.16, 0.18, 0.19), false)
	_add_box("LampArm", position + Vector3(0.0, 4.8, -0.8), Vector3(0.12, 0.12, 1.7), Color(0.16, 0.18, 0.19), false)
	_add_box("Lamp", position + Vector3(0.0, 4.72, -1.5), Vector3(0.5, 0.13, 0.38), Color(0.92, 0.82, 0.59), false)


func _add_tree(position: Vector3) -> void:
	_add_box("TreeTrunk", position + Vector3(0.0, 1.5, 0.0), Vector3(0.45, 3.0, 0.45), Color(0.29, 0.21, 0.15), false)
	var crown := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 2.4
	mesh.height = 4.5
	crown.mesh = mesh
	crown.position = position + Vector3(0.0, 4.0, 0.0)
	crown.material_override = _material(Color(0.17, 0.3, 0.19))
	add_child(crown)


func _add_box(node_name: String, position: Vector3, size: Vector3, color: Color, solid: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = _material(color)
	mesh_instance.position = position
	if not solid:
		add_child(mesh_instance)
		return
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	body.add_child(mesh_instance)
	mesh_instance.position = Vector3.ZERO
	add_child(body)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material


func _create_vehicle() -> void:
	vehicle = VehicleScript.new()
	vehicle.name = "PlayerVehicle"
	vehicle.position = Vector3(7.0, 0.0, 2.0)
	add_child(vehicle)


func _create_player() -> void:
	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector3(-7.0, 0.0, 2.0)
	add_child(player)
	player.set_weapon_type(weapons[active_weapon].type)


func _create_enemies() -> void:
	for spawn_position in [Vector3(1.0, 0.0, -4.0), Vector3(18.0, 0.0, 4.0), Vector3(-22.0, 0.0, 3.0)]:
		var enemy = EnemyScript.new()
		enemy.target = player
		enemy.position = spawn_position
		add_child(enemy)
		enemies.append(enemy)


func _create_story_mode() -> void:
	story_mode = StoryScript.new()
	story_mode.configure(player, enemies)
	for enemy in enemies:
		enemy.defeated.connect(story_mode.enemy_defeated)
	add_child(story_mode)


func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud_label = Label.new()
	hud_label.position = Vector2(28.0, 22.0)
	hud_label.add_theme_font_size_override("font_size", 19)
	hud_label.add_theme_color_override("font_color", Color(0.96, 0.96, 0.91))
	hud_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	hud_label.add_theme_constant_override("shadow_offset_x", 2)
	hud_label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(hud_label)
	hint_label = Label.new()
	hint_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint_label.offset_left = 28.0
	hint_label.offset_top = -52.0
	hint_label.offset_bottom = -18.0
	hint_label.add_theme_font_size_override("font_size", 16)
	hint_label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.88))
	layer.add_child(hint_label)
	combat_label = Label.new()
	combat_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	combat_label.offset_left = -290.0
	combat_label.offset_top = 22.0
	combat_label.offset_right = -28.0
	combat_label.offset_bottom = 110.0
	combat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	combat_label.add_theme_font_size_override("font_size", 19)
	combat_label.add_theme_color_override("font_color", Color(0.96, 0.96, 0.91))
	layer.add_child(combat_label)
	story_label = Label.new()
	story_label.position = Vector2(28.0, 92.0)
	story_label.add_theme_font_size_override("font_size", 17)
	story_label.add_theme_color_override("font_color", Color(0.98, 0.87, 0.62))
	layer.add_child(story_label)
	dialogue_label = Label.new()
	dialogue_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue_label.offset_left = 180.0
	dialogue_label.offset_top = -112.0
	dialogue_label.offset_right = -180.0
	dialogue_label.offset_bottom = -68.0
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_label.add_theme_font_size_override("font_size", 18)
	dialogue_label.add_theme_color_override("font_color", Color(0.96, 0.96, 0.91))
	layer.add_child(dialogue_label)
	crosshair = Label.new()
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.offset_left = -14.0
	crosshair.offset_top = -20.0
	crosshair.offset_right = 14.0
	crosshair.offset_bottom = 20.0
	crosshair.text = "+"
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	crosshair.add_theme_font_size_override("font_size", 24)
	crosshair.add_theme_color_override("font_color", Color(1.0, 0.88, 0.64))
	layer.add_child(crosshair)


func _update_hud() -> void:
	if driving:
		var speed_kmh := int(round(vehicle.velocity.length() * 3.6))
		hud_label.text = "NEW THEFT AUTO  /  CITY DISTRICT\nDRIVE  %03d km/h" % speed_kmh
		hint_label.text = "WASD  Drive     SPACE  Handbrake     E  Exit vehicle     F  Mission     Q/G or wheel  Weapon"
		combat_label.text = ""
		story_label.text = story_mode.status_text()
		dialogue_label.text = story_mode.current_message()
		crosshair.visible = false
	else:
		hud_label.text = "NEW THEFT AUTO  /  CITY DISTRICT\nON FOOT   |   HEALTH %03d" % player.health
		hint_label.text = "WASD  Move     SHIFT  Sprint     LMB  Use     R  Reload     1-9  Quick select     Q/G or wheel  Cycle     F  Story/secret"
		var weapon: Dictionary = weapons[active_weapon]
		if weapon.type == "melee" or weapon.type == "unarmed":
			combat_label.text = "%02d / %02d   %s\nMELEE\nHOSTILES  %d" % [active_weapon + 1, weapons.size(), weapon.name, _count_living_enemies()]
		elif weapon.type == "scanner":
			combat_label.text = "%02d / %02d   %s\nSCANNER\nHOSTILES  %d" % [active_weapon + 1, weapons.size(), weapon.name, _count_living_enemies()]
		else:
			combat_label.text = "%02d / %02d   %s\nAMMO  %02d / %03d\nHOSTILES  %d" % [
				active_weapon + 1, weapons.size(), weapon.name, weapon.ammo, weapon.reserve, _count_living_enemies()
			]
		story_label.text = story_mode.status_text()
		dialogue_label.text = story_mode.current_message()
		crosshair.visible = true
	if story_mode.completed:
		story_label.text += "\nSECRETS FOUND  %d / %d" % [story_mode.secrets_found, story_mode.secret_count()]


func _fire_weapon() -> void:
	if fire_cooldown > 0.0:
		return
	var weapon: Dictionary = weapons[active_weapon]
	var weapon_type: String = weapon.type
	var is_melee := weapon_type == "melee" or weapon_type == "unarmed"
	var uses_ammo := weapon.has("capacity")
	if uses_ammo and weapon.ammo <= 0:
		fire_cooldown = 0.2
		return
	if uses_ammo:
		weapon.ammo -= 1
	fire_cooldown = weapon.interval
	if is_melee:
		_swing_melee(weapon)
		return
	if weapon_type == "scanner":
		_scan_area()
		return
	if weapon_type == "mine":
		_deploy_mine(weapon)
		return
	if weapon_type == "projectile":
		_launch_projectile(weapon)
		return
	var pellets: int = weapon.get("pellets", 1)
	for pellet in range(pellets):
		var direction := -camera.global_transform.basis.z
		var spread: float = weapon.get("spread", 0.0)
		direction = (direction + camera.global_transform.basis.x * random.randf_range(-spread, spread) + camera.global_transform.basis.y * random.randf_range(-spread, spread)).normalized()
		var origin := camera.global_position
		var destination: Vector3 = origin + direction * weapon.range
		var query := PhysicsRayQueryParameters3D.create(origin, destination)
		query.exclude = [player.get_rid(), vehicle.get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty():
			continue
		var collider: Object = hit.collider
		if weapon_type == "stun" and collider.has_method("apply_stun"):
			collider.apply_stun(2.5)
		elif collider.has_method("take_damage"):
			collider.take_damage(weapon.damage)


func _launch_projectile(weapon: Dictionary) -> void:
	var direction := -camera.global_transform.basis.z
	if weapon.get("thrown", false):
		direction = (direction + Vector3.UP * 0.28).normalized()
	var projectile = ProjectileScript.new()
	projectile.name = weapon.name
	projectile.configure(weapon, [player.get_rid(), vehicle.get_rid()], _nearest_enemy() if weapon.get("guided", false) else null)
	add_child(projectile)
	projectile.global_position = player.global_position + Vector3(0.0, 1.25, 0.0) + direction * 0.8
	projectile.velocity = direction * weapon.get("speed", 16.0)
	if weapon.get("thrown", false):
		projectile.velocity.y += 2.0


func _deploy_mine(weapon: Dictionary) -> void:
	var mine = MineScript.new()
	mine.name = weapon.name
	mine.damage = weapon.damage
	mine.blast_radius = weapon.radius
	add_child(mine)
	var forward := -camera.global_transform.basis.z
	forward.y = 0.0
	mine.global_position = player.global_position + forward.normalized() * 1.4 + Vector3(0.0, 0.05, 0.0)


func _nearest_enemy():
	var nearest = null
	var nearest_distance := INF
	for enemy in enemies:
		if not is_instance_valid(enemy) or enemy.health <= 0:
			continue
		var distance: float = player.global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest = enemy
			nearest_distance = distance
	return nearest


func _scan_area() -> void:
	var visible_secrets := 0
	for secret in story_mode.secrets:
		if player.global_position.distance_to(secret.position) <= 35.0:
			visible_secrets += 1
	story_mode.announce("Scanner pulse: %d hostiles nearby, %d secret signals." % [_count_living_enemies(), visible_secrets])


func _select_weapon(index: int) -> void:
	active_weapon = posmod(index, weapons.size())
	player.set_weapon_type(weapons[active_weapon].type)


func _swing_melee(weapon: Dictionary) -> void:
	var forward := -camera.global_transform.basis.z
	for enemy in enemies:
		if not is_instance_valid(enemy) or enemy.health <= 0:
			continue
		var offset: Vector3 = enemy.global_position + Vector3(0.0, 0.9, 0.0) - (player.global_position + Vector3(0.0, 1.0, 0.0))
		if offset.length() <= weapon.range and forward.dot(offset.normalized()) > 0.45:
			enemy.take_damage(weapon.damage)
			return


func _reload_weapon() -> void:
	var weapon: Dictionary = weapons[active_weapon]
	if not weapon.has("capacity"):
		return
	var needed: int = weapon.capacity - weapon.ammo
	var loaded: int = mini(needed, weapon.reserve)
	weapon.ammo += loaded
	weapon.reserve -= loaded
	if weapon.type == "stun" and weapon.ammo == 0 and weapon.reserve > 0:
		weapon.ammo = 1
		weapon.reserve -= 1


func _count_living_enemies() -> int:
	var living := 0
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.health > 0:
			living += 1
	return living


func _enter_vehicle_if_close() -> void:
	if player.global_position.distance_to(vehicle.global_position) > 4.5:
		return
	driving = true
	player.input_enabled = false
	player.visible = false
	player.collision_layer = 0
	player.collision_mask = 0
	vehicle.driving = true


func _exit_vehicle() -> void:
	driving = false
	vehicle.driving = false
	player.global_position = vehicle.global_position + vehicle.global_transform.basis.x * 2.2
	player.velocity = Vector3.ZERO
	player.collision_layer = 1
	player.collision_mask = 1
	player.visible = true
	player.input_enabled = true

