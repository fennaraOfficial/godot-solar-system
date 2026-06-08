extends Node3D

const SUN_POSITION: Vector3 = Vector3(-430000.0, 0.0, 0.0)
const DEFAULT_SPEED: float = 1.0
const MIN_SPEED: float = 0.125
const MAX_SPEED: float = 32.0

var running: bool = false
var speed_scale: float = DEFAULT_SPEED
var bodies: Array[Dictionary] = []
var elapsed: float = 0.0

@onready var status_label: Label = $SimulationControls/Panel/HBox/StatusLabel

func _ready() -> void:
	_setup_bodies()
	_connect_buttons()
	_update_body_lighting()
	_update_status()

func _process(delta: float) -> void:
	if running:
		elapsed += delta * speed_scale
		for body: Dictionary in bodies:
			var node: Node3D = body["node"] as Node3D
			if node == null:
				continue
			var orbit_radius: float = float(body["radius"])
			var angle: float = float(body["start_angle"]) + elapsed * float(body["angular_speed"])
			var height: float = float(body["height"])
			node.position = SUN_POSITION + Vector3(cos(angle) * orbit_radius, height, sin(angle) * orbit_radius)
			node.rotate_y(delta * speed_scale * float(body["spin_speed"]))
	_update_body_lighting()

func start_simulation() -> void:
	running = true
	_update_status()

func pause_simulation() -> void:
	running = false
	_update_status()

func slow_down() -> void:
	speed_scale = max(speed_scale * 0.5, MIN_SPEED)
	_update_status()

func speed_up() -> void:
	speed_scale = min(speed_scale * 2.0, MAX_SPEED)
	_update_status()

func reset_simulation() -> void:
	running = false
	speed_scale = DEFAULT_SPEED
	elapsed = 0.0
	for body: Dictionary in bodies:
		var node: Node3D = body["node"] as Node3D
		if node != null:
			node.position = body["initial_position"] as Vector3
			node.rotation = body["initial_rotation"] as Vector3
	_update_status()

func _setup_bodies() -> void:
	bodies.clear()
	_add_body("Mercury_Radius574", 4.15, 0.36)
	_add_body("Venus_Radius1425", 1.62, 0.18)
	_add_body("Earth_Radius1500_Center", 1.0, 0.24)
	_add_body("Mars_Radius798", 0.53, 0.20)
	_add_body("Jupiter_Radius16460", 0.084, 0.42)
	_add_body("Saturn_Radius13710", 0.034, 0.36)
	_add_body("Uranus_Radius5972", 0.012, 0.28)
	_add_body("Neptune_Radius5797", 0.006, 0.26)

func _add_body(node_name: String, relative_orbit_speed: float, spin_speed: float) -> void:
	var node: Node3D = get_node_or_null(NodePath(node_name)) as Node3D
	if node == null:
		return
	var offset: Vector3 = node.position - SUN_POSITION
	var orbit_radius: float = Vector2(offset.x, offset.z).length()
	if orbit_radius <= 0.001:
		return
	var start_angle: float = atan2(offset.z, offset.x)
	bodies.append({
		"node": node,
		"radius": orbit_radius,
		"height": node.position.y,
		"start_angle": start_angle,
		"angular_speed": 0.018 * relative_orbit_speed,
		"spin_speed": spin_speed,
		"materials": _collect_sunlit_materials(node),
		"initial_position": node.position,
		"initial_rotation": node.rotation
	})

func _collect_sunlit_materials(root_node: Node) -> Array[ShaderMaterial]:
	var materials: Array[ShaderMaterial] = []
	_collect_sunlit_materials_recursive(root_node, materials)
	return materials

func _collect_sunlit_materials_recursive(node: Node, materials: Array[ShaderMaterial]) -> void:
	if node is MeshInstance3D:
		var mesh_node: MeshInstance3D = node as MeshInstance3D
		var override_material: ShaderMaterial = mesh_node.material_override as ShaderMaterial
		if override_material != null and override_material.shader != null:
			materials.append(override_material)
		if mesh_node.mesh != null:
			var mesh_material: ShaderMaterial = mesh_node.mesh.material as ShaderMaterial
			if mesh_material != null and mesh_material.shader != null:
				materials.append(mesh_material)
	for child: Node in node.get_children():
		_collect_sunlit_materials_recursive(child, materials)

func _update_body_lighting() -> void:
	for body: Dictionary in bodies:
		var node: Node3D = body["node"] as Node3D
		if node == null:
			continue
		var world_sun_direction: Vector3 = (SUN_POSITION - node.global_position).normalized()
		var local_sun_direction: Vector3 = node.global_transform.basis.inverse() * world_sun_direction
		var materials: Array[ShaderMaterial] = body["materials"] as Array[ShaderMaterial]
		for material: ShaderMaterial in materials:
			material.set_shader_parameter("sun_direction", local_sun_direction)

func _connect_buttons() -> void:
	var start_button: Button = get_node_or_null("SimulationControls/Panel/HBox/StartButton") as Button
	var pause_button: Button = get_node_or_null("SimulationControls/Panel/HBox/PauseButton") as Button
	var slower_button: Button = get_node_or_null("SimulationControls/Panel/HBox/SlowerButton") as Button
	var faster_button: Button = get_node_or_null("SimulationControls/Panel/HBox/FasterButton") as Button
	var reset_button: Button = get_node_or_null("SimulationControls/Panel/HBox/ResetButton") as Button
	if start_button != null:
		start_button.pressed.connect(start_simulation)
	if pause_button != null:
		pause_button.pressed.connect(pause_simulation)
	if slower_button != null:
		slower_button.pressed.connect(slow_down)
	if faster_button != null:
		faster_button.pressed.connect(speed_up)
	if reset_button != null:
		reset_button.pressed.connect(reset_simulation)

func _update_status() -> void:
	if status_label == null:
		return
	var state_text: String = "Running" if running else "Paused"
	status_label.text = "%s  x%s" % [state_text, str(snappedf(speed_scale, 0.001))]
