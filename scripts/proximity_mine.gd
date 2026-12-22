extends Node3D

var damage := 75
var blast_radius := 5.0
var arm_time := 0.8
var lifetime := 45.0
var armed := false


func _ready() -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.5, 0.18, 0.5)
	mesh_instance.mesh = box
	mesh_instance.position.y = 0.1
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.25, 0.27, 0.28)
	mesh_instance.material_override = material
	add_child(mesh_instance)


func _process(delta: float) -> void:
	lifetime -= delta
	arm_time -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	if arm_time > 0.0:
		return
	armed = true
	for target in get_tree().get_nodes_in_group("hostiles"):
		if is_instance_valid(target) and global_position.distance_to(target.global_position) <= blast_radius:
			_detonate()
			return


func _detonate() -> void:
	for target in get_tree().get_nodes_in_group("hostiles"):
		if not is_instance_valid(target):
			continue
		var distance: float = global_position.distance_to(target.global_position)
		if distance <= blast_radius:
			var falloff := clampf(1.0 - distance / blast_radius, 0.2, 1.0)
			target.take_damage(maxi(1, int(round(float(damage) * falloff))))
	queue_free()
