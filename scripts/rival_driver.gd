extends CharacterBody3D
class_name ROPRivalDriver

var target: Node3D
var route_points: Array[Vector3] = []
var waypoint_index := 0
var chase_target := false
var driver_name := "SHADOW"
var paint_color := Color(0.12, 0.18, 0.25)
var cruise_speed := 34.0
var steering_rate := 2.0

func configure(name_value: String, color_value: Color, speed_value: float, points: Array[Vector3] = [], chase: Node3D = null) -> void:
	driver_name = name_value
	paint_color = color_value
	cruise_speed = speed_value
	route_points = points.duplicate()
	target = chase
	chase_target = chase != null

func _ready() -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.9, 0.85, 4.1)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 0.48
	add_child(collision)
	_build_vehicle_visual()

func _physics_process(delta: float) -> void:
	var destination := global_position
	if chase_target and is_instance_valid(target):
		destination = target.global_position
	elif route_points.size() > 0:
		destination = route_points[waypoint_index]
		if global_position.distance_to(destination) < 14.0:
			waypoint_index = (waypoint_index + 1) % route_points.size()
			destination = route_points[waypoint_index]
	else:
		return
	var direction := destination - global_position
	direction.y = 0.0
	if direction.length() > 0.5:
		var desired_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, desired_yaw, clampf(steering_rate * delta, 0.0, 1.0))
	var forward := -global_transform.basis.z
	var desired_speed := cruise_speed
	if chase_target and is_instance_valid(target):
		var distance := global_position.distance_to(target.global_position)
		desired_speed = clampf(distance * 0.42, 20.0, cruise_speed)
	velocity.x = move_toward(velocity.x, forward.x * desired_speed, delta * 16.0)
	velocity.z = move_toward(velocity.z, forward.z * desired_speed, delta * 16.0)
	velocity.y -= 22.0 * delta
	move_and_slide()

func _build_vehicle_visual() -> void:
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.85, 0.55, 4.0)
	var body := MeshInstance3D.new()
	body.name = "RivalBody"
	body.mesh = body_mesh
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = paint_color
	body_material.metallic = 0.42
	body_material.roughness = 0.32
	body.material_override = body_material
	body.position.y = 0.72
	add_child(body)
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.45, 0.58, 1.8)
	var cabin := MeshInstance3D.new()
	cabin.name = "RivalCabin"
	cabin.mesh = cabin_mesh
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.035, 0.075, 0.10)
	glass.metallic = 0.48
	glass.roughness = 0.16
	cabin.material_override = glass
	cabin.position = Vector3(0.0, 1.22, 0.35)
	add_child(cabin)
	for side in [-1.0, 1.0]:
		for axle in [-1.35, 1.35]:
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.39
			wheel_mesh.bottom_radius = 0.39
			wheel_mesh.height = 0.26
			var wheel := MeshInstance3D.new()
			wheel.name = "RivalWheel"
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(side * 0.96, 0.42, axle)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.025, 0.027, 0.03)
			wheel.material_override = rubber
			add_child(wheel)
	var tag := Label3D.new()
	tag.text = driver_name
	tag.font_size = 20
	tag.position = Vector3(0.0, 2.0, 0.0)
	tag.modulate = Color(1.0, 0.88, 0.48)
	add_child(tag)
