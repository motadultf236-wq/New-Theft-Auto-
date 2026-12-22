extends Node3D

var velocity := Vector3.ZERO
var excluded_rids: Array[RID] = []
var homing_target
var effect := "explosive"
var damage := 0
var blast_radius := 0.0
var fuse := 2.0
var lifetime := 8.0
var sticky := false
var stuck := false
var guidance := false
var gravity := 9.8
var color := Color(0.85, 0.32, 0.12)
var effect_applied := false


func configure(weapon: Dictionary, exclusions: Array[RID], target = null) -> void:
	effect = weapon.get("effect", "explosive")
	damage = weapon.get("damage", 0)
	blast_radius = weapon.get("radius", 0.0)
	fuse = weapon.get("fuse", 2.0)
	sticky = weapon.get("sticky", false)
	guidance = weapon.get("guided", false)
	excluded_rids = exclusions
	homing_target = target
	match effect:
		"gas":
			color = Color(0.62, 0.74, 0.22)
		"fire", "fuel", "firework":
			color = Color(0.98, 0.48, 0.12)
		"distraction":
			color = Color(0.28, 0.68, 0.9)
		_:
			color = Color(0.34, 0.36, 0.38)


func _ready() -> void:
	var visual := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.16
	mesh.height = 0.32
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color * 0.25
	visual.material_override = material
	add_child(visual)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		_detonate()
		return
	if stuck:
		fuse -= delta
		if fuse <= 0.0:
			_detonate()
		return
	if guidance and is_instance_valid(homing_target):
		var desired: Vector3 = (homing_target.global_position + Vector3(0.0, 0.8, 0.0) - global_position).normalized()
		velocity = velocity.lerp(desired * maxf(velocity.length(), 1.0), minf(delta * 2.2, 1.0))

	var next_position := global_position + velocity * delta
	var query := PhysicsRayQueryParameters3D.create(global_position, next_position)
	query.exclude = excluded_rids
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		global_position = hit.position
		if sticky:
			stuck = true
			velocity = Vector3.ZERO
			return
		_detonate()
		return
	global_position = next_position
	velocity.y -= gravity * delta
	fuse -= delta
	if fuse <= 0.0:
		_detonate()


func _detonate() -> void:
	if effect_applied:
		return
	effect_applied = true
	for target in get_tree().get_nodes_in_group("hostiles"):
		if not is_instance_valid(target):
			continue
		var distance: float = global_position.distance_to(target.global_position)
		if distance > blast_radius:
			continue
		if effect == "gas":
			target.apply_stun(2.4)
		elif effect == "distraction":
			target.apply_stun(0.35)
		elif damage > 0:
			var falloff := clampf(1.0 - distance / maxf(blast_radius, 0.1), 0.2, 1.0)
			target.take_damage(maxi(1, int(round(float(damage) * falloff))))
	queue_free()
