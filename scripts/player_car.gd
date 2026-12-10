extends CharacterBody3D
class_name PlayerCar
const MODEL_LOADER = preload("res://scripts/runtime_model_loader.gd")
@export var acceleration := 28.0
@export var braking := 42.0
@export var max_speed := 58.0
@export var reverse_speed := 13.0
@export var steering_strength := 1.9
@export var drag := 6.2
var speed_value := 0.0
var nitro_amount := 100.0
var gyro_enabled := false
var gyro_sensitivity := 0.55
var steering_mode := "Touch"
var selected_model_path := "res://yuz.js"
var visual_root: Node3D
var vehicle_model_loaded := false
var wheel_nodes: Array[Node3D] = []
var steer_smoothed := 0.0
var base_acceleration := 28.0
var base_braking := 42.0
var base_max_speed := 58.0
var base_steering := 1.9
var paint_tint := Color.WHITE

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size=Vector3(1.9,0.85,4.1)
	collision.shape=shape
	collision.position.y=0.48
	add_child(collision)
	if not set_vehicle_model(selected_model_path):
		_build_fallback()
		vehicle_model_loaded = false

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("steer_right")-Input.get_action_strength("steer_left")
	if gyro_enabled and OS.has_feature("mobile"):
		steer=clampf(steer+Input.get_gyroscope().y*gyro_sensitivity*0.75,-1.0,1.0)
	steer_smoothed=move_toward(steer_smoothed,steer,delta*5.5)
	var nitro := Input.is_action_pressed("nitro") and nitro_amount>0.0 and throttle>0.0
	var handbrake := Input.is_action_pressed("handbrake")
	if throttle>0.0:
		speed_value=move_toward(speed_value,max_speed*(1.22 if nitro else 1.0),acceleration*delta*(1.55 if nitro else 1.0))
	elif brake>0.0:
		if speed_value>0.8:
			speed_value=move_toward(speed_value,0.0,braking*delta)
		else:
			speed_value=move_toward(speed_value,-reverse_speed,acceleration*0.52*delta)
	else:
		speed_value=move_toward(speed_value,0.0,drag*(2.5 if handbrake else 1.0)*delta)
	nitro_amount=maxf(0.0,nitro_amount-22.0*delta) if nitro else minf(100.0,nitro_amount+7.5*delta)
	var factor := clampf(absf(speed_value)/10.0,0.2,1.0)
	rotate_y(-steer_smoothed*steering_strength*factor*(1.25 if handbrake else 1.0)*delta*signf(speed_value if absf(speed_value)>0.1 else 1.0))
	var forward := -global_transform.basis.z
	velocity.x=forward.x*speed_value
	velocity.z=forward.z*speed_value
	velocity.y-=22.0*delta
	move_and_slide()
	for wheel in wheel_nodes:
		if is_instance_valid(wheel):
			wheel.rotate_x(speed_value*delta*0.22)

func set_vehicle_model(path: String) -> bool:
	var model := MODEL_LOADER.load_module_model(path,"rop_"+path.get_file().get_basename())
	if model==null:
		return false
	if visual_root:
		visual_root.queue_free()
	visual_root=Node3D.new()
	visual_root.name="VehicleVisual"
	add_child(visual_root)
	MODEL_LOADER.repair_missing_materials(model)
	MODEL_LOADER.fit_model_to_length(model,4.9)
	model.position.y+=0.035
	_strip_brand_marks(model)
	_apply_paint_to_model(model, paint_tint)
	visual_root.add_child(model)
	wheel_nodes.clear()
	_collect_wheels(model)
	selected_model_path=path
	vehicle_model_loaded = true
	return true

func set_vehicle_specs(horsepower: float, weight_kg: float, max_speed_kmh: float, acceleration_0_100: float) -> void:
	base_max_speed = maxf(25.0, max_speed_kmh / 3.6)
	base_acceleration = clampf(27.78 / maxf(acceleration_0_100, 2.5), 5.0, 13.0)
	base_braking = clampf(40.0 * (1500.0 / maxf(weight_kg, 800.0)), 26.0, 52.0)
	base_steering = clampf(1.9 + horsepower / 1800.0, 1.7, 2.35)
	apply_tuning(1.0, 1.0, 1.0, 1.0)
func apply_tuning(power: float, braking_value: float, handling: float, top_speed: float) -> void:
	acceleration = base_acceleration * clampf(power, 0.75, 1.6)
	braking = base_braking * clampf(braking_value, 0.75, 1.6)
	steering_strength = base_steering * clampf(handling, 0.75, 1.5)
	max_speed = base_max_speed * clampf(top_speed, 0.85, 1.35)

func apply_paint(color: Color) -> void:
	paint_tint = color
	if is_instance_valid(visual_root):
		_apply_paint_to_model(visual_root, color)

func _apply_paint_to_model(node: Node, color: Color) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var node_name := node.name.to_lower()
		var protected_part := (
			"glass" in node_name or "window" in node_name or "wheel" in node_name
			or "tire" in node_name or "rubber" in node_name or "light" in node_name
			or "lamp" in node_name or "interior" in node_name or "seat" in node_name
			or "carbon" in node_name or "chrome" in node_name or "trim" in node_name
		)
		if not protected_part:
			if mesh_instance.mesh:
				for surface in range(mesh_instance.mesh.get_surface_count()):
					var source_material := mesh_instance.get_active_material(surface)
					if source_material is StandardMaterial3D:
						var material := (source_material as StandardMaterial3D).duplicate() as StandardMaterial3D
						material.albedo_color = color
						mesh_instance.set_surface_override_material(surface, material)
	for child in node.get_children():
		_apply_paint_to_model(child, color)

func _strip_brand_marks(root: Node) -> void:
	for child in root.get_children():
		var child_name := child.name.to_lower().replace("-", "_").replace(" ", "_")
		var is_brand_mark := (
			"logo" in child_name or "emblem" in child_name or "badge" in child_name
			or "brand_mark" in child_name or child_name == "r" or child_name == "rop_mark"
		)
		if is_brand_mark:
			child.queue_free()
		else:
			_strip_brand_marks(child)

func _collect_wheels(root: Node) -> void:
	for child in root.get_children():
		if child is Node3D:
			var n := child.name.to_lower()
			if "wheel" in n or "tire" in n:
				wheel_nodes.append(child)
			_collect_wheels(child)

func _build_fallback() -> void:
	visual_root=Node3D.new()
	add_child(visual_root)
	_box("Body",Vector3(0,0.72,0),Vector3(1.9,0.48,4.05),Color(0.68,0.055,0.035))
	_box("Cabin",Vector3(0,1.18,0.35),Vector3(1.48,0.62,1.85),Color(0.055,0.09,0.12))
	_box("Hood",Vector3(0,0.99,-1.35),Vector3(1.68,0.18,1.12),Color(0.82,0.08,0.045))
	for side in [-1.0,1.0]:
		for axle in [-1.35,1.35]:
			var wheel := MeshInstance3D.new()
			wheel.name="Wheel"
			var cm := CylinderMesh.new()
			cm.top_radius=0.42
			cm.bottom_radius=0.42
			cm.height=0.28
			wheel.mesh=cm
			wheel.rotation.z=PI/2
			wheel.position=Vector3(side*0.98,0.43,axle)
			visual_root.add_child(wheel)
			wheel_nodes.append(wheel)

func _box(label: String,pos: Vector3,size: Vector3,color: Color,glow := false) -> void:
	var node := MeshInstance3D.new()
	node.name=label
	var mesh := BoxMesh.new()
	mesh.size=size
	node.mesh=mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=0.3
	if glow:
		mat.emission_enabled=true
		mat.emission=color
	node.material_override=mat
	node.position=pos
	visual_root.add_child(node)
