extends CharacterBody3D

signal defeated

var target
var health := 100
var move_speed := 2.5
var attack_cooldown := 0.0
var stun_timer := 0.0
var body_material: StandardMaterial3D


func _ready() -> void:
	add_to_group("hostiles")
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.4
	body_mesh.height = 1.8
	body.mesh = body_mesh
	body.position.y = 0.9
	body_material = StandardMaterial3D.new()
	body_material.albedo_color = Color(0.43, 0.19, 0.15)
	body_material.roughness = 0.92
	body.material_override = body_material
	add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.25
	head_mesh.height = 0.5
	head.mesh = head_mesh
	head.position.y = 1.95
	var head_material := StandardMaterial3D.new()
	head_material.albedo_color = Color(0.63, 0.48, 0.37)
	head_material.roughness = 0.95
	head.material_override = head_material
	add_child(head)


func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	stun_timer = maxf(0.0, stun_timer - delta)
	if stun_timer > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
		if not is_on_floor():
			velocity.y -= 24.0 * delta
		else:
			velocity.y = 0.0
		move_and_slide()
		return
	if not is_instance_valid(target) or not target.visible:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta)
		move_and_slide()
		return

	var to_target: Vector3 = target.global_position - global_position
	to_target.y = 0.0
	var distance := to_target.length()
	if distance > 1.55 and distance < 45.0:
		var direction := to_target.normalized()
		velocity.x = move_toward(velocity.x, direction.x * move_speed, move_speed * 4.0 * delta)
		velocity.z = move_toward(velocity.z, direction.z * move_speed, move_speed * 4.0 * delta)
		rotation.y = atan2(-direction.x, -direction.z)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 3.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 3.0 * delta)
		if distance <= 1.8 and attack_cooldown <= 0.0:
			target.take_damage(10)
			attack_cooldown = 1.25

	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()


func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(0, health - amount)
	body_material.albedo_color = Color(0.82, 0.27, 0.18)
	var hit_flash := create_tween()
	hit_flash.tween_property(body_material, "albedo_color", Color(0.43, 0.19, 0.15), 0.16)
	if health == 0:
		defeated.emit()
		queue_free()


func apply_stun(duration: float) -> void:
	stun_timer = maxf(stun_timer, duration)
