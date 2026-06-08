extends CanvasLayer

const PLANET_RADIUS: float = 1500.0
const PLANET_DIAMETER: float = 3000.0
const TERRAIN_HEIGHT: String = "0-120 above sea level"
const ATMOSPHERE_RADIUS: float = 1700.0

@onready var _label: Label = $Panel/MarginContainer/Readout
var camera_path: NodePath = NodePath("../OrbitCamera")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_delta: float) -> void:
	var distance_text: String = "n/a"
	var camera: Node = get_node_or_null(camera_path)
	if camera != null and camera.has_method("get_planet_distance"):
		var distance: float = float(camera.call("get_planet_distance"))
		distance_text = "%0.1f units above sea level" % distance
	_label.text = "Planet radius: %0.0f | diameter: %0.0f\nTerrain height: %s | atmosphere radius: %0.0f\nCamera distance: %s\nMouse look | WASD move | Q/E down/up | wheel fly | Shift fast | Esc release | click capture | R reset | 1/2/3 presets" % [PLANET_RADIUS, PLANET_DIAMETER, TERRAIN_HEIGHT, ATMOSPHERE_RADIUS, distance_text]
