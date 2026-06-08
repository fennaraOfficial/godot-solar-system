extends Camera3D

@export var move_speed: float = 9000.0
@export var fast_multiplier: float = 5.0
@export var wheel_step: float = 3500.0
@export var mouse_sensitivity: float = 0.0022

var _yaw: float = 0.0
var _pitch: float = 0.0
var _home_position: Vector3
var _home_rotation: Vector3

func _ready() -> void:
	current = true
	near = 5.0
	far = 420000.0
	_home_position = global_position
	_home_rotation = rotation
	_yaw = rotation.y
	_pitch = rotation.x
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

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
				_reset_camera()

func _process(delta: float) -> void:
	if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
		return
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

func _reset_camera() -> void:
	global_position = _home_position
	rotation = _home_rotation
	_yaw = rotation.y
	_pitch = rotation.x

func _update_rotation() -> void:
	rotation = Vector3(_pitch, _yaw, 0.0)
