extends Camera3D

const PLANET_RADIUS: float = 1500.0
const PRESET_FULL_DAY: Transform3D = Transform3D(Basis(), Vector3(0.0, 760.0, 4650.0))

@export var move_speed: float = 2000.0
@export var fast_multiplier: float = 5.0
@export var wheel_step: float = 180.0
@export var mouse_sensitivity: float = 0.0022

var _yaw: float = 0.0
var _pitch: float = 0.0
var _preset_index: int = 1

func _ready() -> void:
	far = 12000.0
	near = 1.0
	fov = 47.0
	current = true
	_apply_preset(1)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		_yaw -= motion.relative.x * mouse_sensitivity
		_pitch -= motion.relative.y * mouse_sensitivity
		_pitch = clamp(_pitch, deg_to_rad(-88.0), deg_to_rad(88.0))
		_update_rotation()
	elif event is InputEventMouseButton:
		var mouse_button: InputEventMouseButton = event as InputEventMouseButton
		if mouse_button.pressed:
			if mouse_button.button_index == MOUSE_BUTTON_LEFT:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			elif mouse_button.button_index == MOUSE_BUTTON_WHEEL_UP:
				global_position -= global_transform.basis.z * wheel_step
			elif mouse_button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				global_position += global_transform.basis.z * wheel_step
	elif event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if key_event.pressed and not key_event.echo:
			if key_event.keycode == KEY_ESCAPE:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			elif key_event.keycode == KEY_R:
				_apply_preset(_preset_index)
			elif key_event.keycode == KEY_1:
				_apply_preset(1)
			elif key_event.keycode == KEY_2:
				_apply_preset(2)
			elif key_event.keycode == KEY_3:
				_apply_preset(3)

func _process(delta: float) -> void:
	var direction: Vector3 = Vector3.ZERO
	if Input.is_key_pressed(KEY_W):
		direction -= global_transform.basis.z
	if Input.is_key_pressed(KEY_S):
		direction += global_transform.basis.z
	if Input.is_key_pressed(KEY_A):
		direction -= global_transform.basis.x
	if Input.is_key_pressed(KEY_D):
		direction += global_transform.basis.x
	if Input.is_key_pressed(KEY_E):
		direction += Vector3.UP
	if Input.is_key_pressed(KEY_Q):
		direction -= Vector3.UP
	if direction.length_squared() > 0.0:
		var speed: float = move_speed
		if Input.is_key_pressed(KEY_SHIFT):
			speed *= fast_multiplier
		global_position += direction.normalized() * speed * delta

func get_planet_distance() -> float:
	return max(global_position.length() - PLANET_RADIUS, 0.0)

func _apply_preset(index: int) -> void:
	_preset_index = index
	if index == 1:
		global_position = Vector3(-410.0, 520.0, 4480.0)
		_look_at_origin_with_roll(Vector3.ZERO)
	elif index == 2:
		global_position = Vector3(0.0, 1632.0, 610.0)
		_look_at_origin_with_roll(Vector3(0.0, 1510.0, -2600.0))
	elif index == 3:
		global_position = Vector3(-3780.0, 280.0, -1680.0)
		_look_at_origin_with_roll(Vector3.ZERO)

func _look_at_origin_with_roll(target: Vector3) -> void:
	look_at(target, Vector3.UP)
	var forward: Vector3 = -global_transform.basis.z
	_yaw = atan2(-forward.x, -forward.z)
	_pitch = asin(clamp(forward.y, -1.0, 1.0))
	_update_rotation()

func _update_rotation() -> void:
	rotation = Vector3(_pitch, _yaw, 0.0)
