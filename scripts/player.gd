extends CharacterBody3D

var input_enabled := true
var walk_speed := 5.0
var sprint_speed := 8.0
var acceleration := 24.0
var health := 100
var damage_cooldown := 0.0
var spawn_position := Vector3(-7.0, 0.0, 2.0)
var firearm_model: Node3D
var melee_model: MeshInstance3D


func _ready() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	var body_mesh := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.38
	mesh.height = 1.8
	body_mesh.mesh = mesh
	body_mesh.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.19, 0.29, 0.37)
	material.roughness = 0.95
	body_mesh.material_override = material
	add_child(body_mesh)
	firearm_model = Node3D.new()
	add_child(firearm_model)
	_add_weapon_part(Vector3(0.42, 1.08, -0.3), Vector3(0.16, 0.12, 0.48), Color(0.11, 0.12, 0.13))
	_add_weapon_part(Vector3(0.42, 0.98, -0.12), Vector3(0.18, 0.2, 0.16), Color(0.16, 0.16, 0.15))
	melee_model = MeshInstance3D.new()
	var melee_mesh := CylinderMesh.new()
	melee_mesh.top_radius = 0.07
	melee_mesh.bottom_radius = 0.07
	melee_mesh.height = 0.9
	melee_model.mesh = melee_mesh
	melee_model.position = Vector3(0.55, 1.0, -0.35)
	melee_model.rotation.z = PI / 2.0
	var melee_material := StandardMaterial3D.new()
	melee_material.albedo_color = Color(0.4, 0.29, 0.18)
	melee_material.roughness = 0.85
	melee_model.material_override = melee_material
	add_child(melee_model)
	set_weapon_type("hitscan")


func _physics_process(delta: float) -> void:
	damage_cooldown = maxf(0.0, damage_cooldown - delta)
	if not input_enabled:
		return
	var input_direction := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_backward") - Input.get_action_strength("move_forward")
	).normalized()
	var target_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var target_velocity := Vector3(input_direction.x, 0.0, input_direction.y) * target_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	if input_direction.length_squared() > 0.01:
		rotation.y = atan2(-input_direction.x, -input_direction.y)
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()


func take_damage(amount: int) -> void:
	if damage_cooldown > 0.0 or not input_enabled:
		return
	health = maxi(0, health - amount)
	damage_cooldown = 0.55
	if health == 0:
		health = 100
		global_position = spawn_position
		velocity = Vector3.ZERO


func set_weapon_type(weapon_type: String) -> void:
	firearm_model.visible = weapon_type == "hitscan" or weapon_type == "shotgun" or weapon_type == "stun"
	melee_model.visible = weapon_type == "melee"


func _add_weapon_part(mesh_position: Vector3, size: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.position = mesh_position
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.7
	mesh_instance.material_override = material
	firearm_model.add_child(mesh_instance)

