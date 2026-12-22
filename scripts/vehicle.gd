extends CharacterBody3D

var driving := false
var engine_force := 18.0
var reverse_force := 9.0
var braking_force := 28.0
var rolling_drag := 2.2
var max_speed := 34.0
var max_reverse_speed := 8.0
var steering_rate := 1.45


func _ready() -> void:
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.9, 1.1, 4.2)
	collision.shape = box
	collision.position.y = 0.72
	add_child(collision)
	_add_box_mesh(Vector3(0.0, 0.82, 0.0), Vector3(1.8, 0.68, 4.0), Color(0.47, 0.16, 0.1))
	_add_box_mesh(Vector3(0.0, 1.32, -0.25), Vector3(1.55, 0.58, 2.0), Color(0.19, 0.28, 0.31))
	_add_box_mesh(Vector3(0.0, 0.43, -1.9), Vector3(1.55, 0.18, 0.2), Color(0.92, 0.85, 0.63))
	_add_box_mesh(Vector3(0.0, 0.43, 1.9), Vector3(1.55, 0.18, 0.2), Color(0.55, 0.04, 0.035))
	for side in [-1.0, 1.0]:
		for axle in [-1.0, 1.0]:
			_add_wheel(Vector3(side * 0.94, 0.42, axle * 1.34))


func _physics_process(delta: float) -> void:
	if driving:
		_drive(delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, rolling_drag * delta)
		velocity.z = move_toward(velocity.z, 0.0, rolling_drag * delta)
		if not is_on_floor():
			velocity.y -= 24.0 * delta
		else:
			velocity.y = 0.0
		move_and_slide()


func _drive(delta: float) -> void:
	var throttle := Input.get_action_strength("move_forward") - Input.get_action_strength("move_backward")
	var steering := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var forward := -global_transform.basis.z
	var forward_speed := velocity.dot(forward)
	var lateral := global_transform.basis.x
	var lateral_speed := velocity.dot(lateral)
	var handbrake := Input.is_action_pressed("handbrake")
	velocity = forward * forward_speed + lateral * lateral_speed * (0.3 if handbrake else 0.06)
	if throttle > 0.0 and forward_speed < max_speed:
		velocity += forward * engine_force * throttle * delta
	elif throttle < 0.0:
		if forward_speed > 1.0:
			velocity = velocity.move_toward(Vector3.ZERO, braking_force * delta)
		elif forward_speed > -max_reverse_speed:
			velocity += forward * reverse_force * throttle * delta
	var drag := braking_force if handbrake else rolling_drag
	var current_speed := velocity.length()
	if current_speed > 0.0:
		velocity = velocity.move_toward(Vector3.ZERO, drag * delta)
	var speed_ratio := clampf(absf(forward_speed) / 8.0, 0.18, 1.0)
	if absf(forward_speed) > 0.35:
		rotate_y(-steering * steering_rate * speed_ratio * signf(forward_speed) * delta)
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()


func _add_box_mesh(mesh_position: Vector3, size: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = mesh_position
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.55
	mesh_instance.material_override = material
	add_child(mesh_instance)


func _add_wheel(wheel_position: Vector3) -> void:
	var wheel := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.36
	mesh.bottom_radius = 0.36
	mesh.height = 0.22
	mesh.radial_segments = 16
	wheel.mesh = mesh
	wheel.position = wheel_position
	wheel.rotation.z = PI / 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.075, 0.08, 0.082)
	material.roughness = 0.98
	wheel.material_override = material
	add_child(wheel)

