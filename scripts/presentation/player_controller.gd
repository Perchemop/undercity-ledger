extends CharacterBody3D
## Greybox player controller (guide Appendix A step 2, GB-5..GB-7).
## Thin presentation shell: reads raw input and wires nodes; all domain
## movement math lives in Movement (scripts/domain/movement.gd).
## Camera pyramid = CameraPivot (yaw) -> SpringArm3D (third-person boom)
## -> ThirdPersonCamera, plus FirstPersonCamera as a direct CameraPivot
## child (0.25 m forward offset, toggled with F1).

const MOUSE_SENSITIVITY := 0.0025
const PITCH_LIMIT := 1.309
const GAMEPAD_DEADZONE := 0.2
const FLOOR_SNAP_LENGTH := 0.15
## View toggle follows the input action, not a hardcoded key (GB-14):
## rebinding camera_toggle_view (input_remapper.gd) moves the toggle.
const TOGGLE_VIEW_ACTION := "camera_toggle_view"

@export var max_speed := Movement.DEFAULT_MAX_SPEED
@export var acceleration := Movement.DEFAULT_ACCELERATION
@export var deceleration := Movement.DEFAULT_DECELERATION
@export var gravity := Movement.DEFAULT_GRAVITY

var _movement := Movement.new()
var _remapper := InputRemapper.new()
var _third_person_camera: Camera3D
var _first_person_camera: Camera3D
var _camera_pivot: Node3D
var _spring_arm: SpringArm3D
var _first_person_active := false
var _mouse_captured := false

func _ready() -> void:
	_third_person_camera = get_node("CameraPivot/SpringArm3D/ThirdPersonCamera") as Camera3D
	_first_person_camera = get_node("CameraPivot/FirstPersonCamera") as Camera3D
	_camera_pivot = get_node("CameraPivot") as Node3D
	_spring_arm = get_node("CameraPivot/SpringArm3D") as SpringArm3D
	floor_snap_length = FLOOR_SNAP_LENGTH
	# The pivot sits 1.6 m up inside the 1.8 m capsule; without excluding the
	# owner's own collision the spring arm jams at near-zero length.
	_spring_arm.add_excluded_object(get_rid())
	_remapper.ensure_defaults()
	# Capture the mouse so look input flows from frame one.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_mouse_captured = true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key := event as InputEventKey
		if event.is_action_pressed(TOGGLE_VIEW_ACTION, true):
			_toggle_view()
		elif key.physical_keycode == KEY_ESCAPE or key.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			_mouse_captured = false
	elif event is InputEventMouseMotion and _mouse_captured:
		_handle_look(event as InputEventMouseMotion)
	elif event is InputEventMouseButton and event.pressed and not _mouse_captured:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_mouse_captured = true

func _toggle_view() -> void:
	_first_person_active = not _first_person_active
	_third_person_camera.current = not _first_person_active
	_first_person_camera.current = _first_person_active

func _handle_look(motion: InputEventMouseMotion) -> void:
	if _first_person_active:
		_first_person_camera.rotation.x = clampf(
			_first_person_camera.rotation.x - motion.relative.y * MOUSE_SENSITIVITY,
			-PITCH_LIMIT, PITCH_LIMIT)
		_camera_pivot.rotate_y(-motion.relative.x * MOUSE_SENSITIVITY)
	else:
		# Third-person pitch orbits on the spring arm so the camera swings
		# around the player; the camera child keeps identity rotation. Yaw
		# turns the pivot; the camera follows through the spring.
		_spring_arm.rotation.x = clampf(
			_spring_arm.rotation.x + motion.relative.y * MOUSE_SENSITIVITY,
			-PITCH_LIMIT, PITCH_LIMIT)
		_camera_pivot.rotate_y(-motion.relative.x * MOUSE_SENSITIVITY)

func _read_input_axis() -> Vector2:
	# Gamepad left-stick stub (GB-8); the deadzone covers stick drift; the
	# stick wins when pushed further than the keyboard.
	var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if stick.length() < GAMEPAD_DEADZONE:
		stick = Vector2.ZERO
	var axis := keyboard if keyboard.length() >= stick.length() else stick
	return axis.limit_length(1.0)

func _wish_direction(axis: Vector2) -> Vector2:
	var camera: Camera3D = _first_person_camera if _first_person_active else _third_person_camera
	var forward := -camera.global_basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.0001:
		forward = Vector3(0.0, 0.0, -1.0)
	forward = forward.normalized()
	var right := camera.global_basis.x
	right.y = 0.0
	if right.length_squared() < 0.0001:
		right = Vector3(1.0, 0.0, 0.0)
	right = right.normalized()
	var wish := forward * -axis.y + right * axis.x
	return Vector2(wish.x, wish.z).limit_length(1.0)

func _physics_process(delta: float) -> void:
	var axis := _read_input_axis()
	var wish := _wish_direction(axis)
	var horizontal := _movement.resolve_horizontal(wish, velocity, delta, max_speed, acceleration, deceleration)
	velocity = _movement.apply_gravity(horizontal, is_on_floor(), delta, gravity)
	move_and_slide()