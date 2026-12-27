extends SceneTree
## Headless scene-load + input + pure-domain test (guide App A step 2,
## GB-5..GB-9). Run: godot --headless --script tests/scene_load_test.gd
## Exit 0 = all checks pass; 1 = any failure. Every check runs (no early
## abort) so one red run lists every missing piece. Domain and remapper
## objects are reached through load(path).new() with dynamic method calls,
## so this script compiles while the implementation files are still absent
## (TDD red phase; repo adaptation of guide §5.6.4: CI is the referee).

const PLAYER_SCENE := "res://scenes/greybox/player.tscn"
const ROOM_SCENE := "res://scenes/greybox/test_room.tscn"
const MOVEMENT_SCRIPT := "res://scripts/domain/movement.gd"
const REMAPPER_SCRIPT := "res://scripts/presentation/input_remapper.gd"
const CONTROLLER_SCRIPT := "res://scripts/presentation/player_controller.gd"
const TEST_REMAP_FILE := "user://scene_load_test_remaps.cfg"
const EXPECTED_ACTIONS := ["move_forward", "move_back", "move_left", "move_right", "camera_toggle_view"]

var _failures := 0

func _init() -> void:
	_check_player_scene()
	_check_test_room_scene()
	_check_input_actions()
	_check_remapper_roundtrip()
	_check_movement_domain()
	if _failures > 0:
		push_error("scene_load_test: %d check(s) failed" % _failures)
		quit(1)
	else:
		print("scene_load_test: all checks passed")
		quit(0)

func _fail(message: String) -> void:
	_failures += 1
	push_error("scene_load_test FAIL: %s" % message)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)

func _check_player_scene() -> void:
	var packed: PackedScene = load(PLAYER_SCENE)
	if packed == null:
		_fail("player scene missing: %s" % PLAYER_SCENE)
		return
	var player = packed.instantiate()
	if player == null:
		_fail("player scene failed to instantiate")
		return
	_expect(player is CharacterBody3D, "player root must be CharacterBody3D")
	_expect(player.get_node_or_null("CollisionShape3D") is CollisionShape3D, "player needs a CollisionShape3D")
	var attached: Script = player.get_script()
	_expect(attached != null, "player root needs player_controller.gd attached")
	if attached != null:
		_expect(attached.resource_path == CONTROLLER_SCRIPT, "player script must be %s (got %s)" % [CONTROLLER_SCRIPT, attached.resource_path])
		_expect(attached.is_valid(), "player_controller.gd must parse without errors")
	var pivot = player.get_node_or_null("CameraPivot")
	if pivot == null:
		_fail("player needs a CameraPivot node")
		return
	var spring = pivot.get_node_or_null("SpringArm3D")
	if spring == null:
		_fail("CameraPivot needs a SpringArm3D")
		return
	_expect(is_equal_approx(spring.spring_length, 4.5), "SpringArm3D spring_length should be 4.5 (greybox default)")
	var third_person = spring.get_node_or_null("ThirdPersonCamera")
	_expect(third_person != null, "SpringArm3D needs a direct Camera3D child (camera pyramid shape)")
	_expect(third_person != null and third_person.current, "ThirdPersonCamera must be current at start")
	var first_person = pivot.get_node_or_null("FirstPersonCamera")
	_expect(first_person != null, "CameraPivot needs a FirstPersonCamera (offset test, guide §6.2)")
	_expect(first_person != null and not first_person.current, "FirstPersonCamera must NOT be current at start")
	if first_person != null:
		_expect(first_person.position.distance_to(Vector3(0.0, 0.0, -0.25)) < 0.001, "first-person offset must be 0.25 m forward of the pivot")

func _check_test_room_scene() -> void:
	var packed: PackedScene = load(ROOM_SCENE)
	if packed == null:
		_fail("test room scene missing: %s" % ROOM_SCENE)
		return
	var room = packed.instantiate()
	if room == null:
		_fail("test room scene failed to instantiate")
		return
	for node_name in ["Floor", "WallNorth", "WallSouth", "WallWest", "WallEast", "Obstacle1", "Obstacle2", "Obstacle3", "DirectionalLight3D", "Player", "DebugOverlay"]:
		_expect(room.get_node_or_null(node_name) != null, "test room missing node %s" % node_name)
	var player_node = room.get_node_or_null("Player")
	_expect(player_node is CharacterBody3D, "the room's Player instance must be CharacterBody3D")

func _check_input_actions() -> void:
	for action in EXPECTED_ACTIONS:
		_expect(InputMap.has_action(action), "input action missing from project.godot: %s" % action)
		if InputMap.has_action(action):
			_expect(not InputMap.action_get_events(action).is_empty(), "input action has no events: %s" % action)

func _check_remapper_roundtrip() -> void:
	var script: GDScript = load(REMAPPER_SCRIPT)
	if script == null:
		_fail("input remapper script missing: %s" % REMAPPER_SCRIPT)
		return
	var remapper = script.new()
	var declared: Array = remapper.declared_actions()
	_expect(declared.size() == EXPECTED_ACTIONS.size(), "declared_actions should list %d actions, got %d" % [EXPECTED_ACTIONS.size(), declared.size()])
	for action in EXPECTED_ACTIONS:
		_expect(declared.has(action), "declared_actions missing %s" % action)
		_expect(not remapper.get_bindings(action).is_empty(), "get_bindings empty for %s" % action)
	var original: Array = InputMap.action_get_events("move_forward")
	_expect(not original.is_empty(), "move_forward should carry project.godot bindings")
	var save_err: int = remapper.save_remaps(TEST_REMAP_FILE)
	_expect(save_err == OK, "save_remaps should return OK (got %d)" % save_err)
	var key_event := InputEventKey.new()
	key_event.keycode = 0
	key_event.physical_keycode = KEY_K
	var rebound: bool = remapper.rebind("move_forward", key_event)
	_expect(rebound, "rebind should accept a valid key event")
	var after_rebind: Array = InputMap.action_get_events("move_forward")
	_expect(after_rebind.size() == 1, "rebind should leave exactly one binding, got %d" % after_rebind.size())
	if after_rebind.size() == 1 and after_rebind[0] is InputEventKey:
		_expect((after_rebind[0] as InputEventKey).physical_keycode == KEY_K, "rebound binding should be KEY_K")
	var load_err: int = remapper.load_remaps(TEST_REMAP_FILE)
	_expect(load_err == OK, "load_remaps should return OK (got %d)" % load_err)
	var restored: Array = InputMap.action_get_events("move_forward")
	_expect(restored.size() == original.size(), "load_remaps should restore the original binding count (%d), got %d" % [original.size(), restored.size()])
	var has_w := false
	for entry in restored:
		if entry is InputEventKey and (entry as InputEventKey).physical_keycode == KEY_W:
			has_w = true
	_expect(has_w, "load_remaps should restore the W binding")

func _check_movement_domain() -> void:
	var script: GDScript = load(MOVEMENT_SCRIPT)
	if script == null:
		_fail("movement script missing: %s" % MOVEMENT_SCRIPT)
		return
	var movement = script.new()
	# Speed clamp: 100 diagonal steps never exceed max speed and reach it.
	var v := Vector3.ZERO
	for i in 100:
		v = movement.resolve_horizontal(Vector2(1.0, 1.0), v, 1.0 / 60.0)
		var planar := Vector2(v.x, v.z)
		_expect(planar.length() <= 6.0001, "speed clamp violated at step %d: %.4f" % [i, planar.length()])
	var final_planar := Vector2(v.x, v.z).length()
	_expect(absf(final_planar - 6.0) < 0.01, "speed should reach max speed after 100 steps (got %.4f)" % final_planar)
	_expect(absf(absf(v.x) - absf(v.z)) < 0.001, "diagonal input should stay symmetric (x=%.4f z=%.4f)" % [v.x, v.z])
	# Hostile magnitude saturates to the normalized direction.
	var hostile = movement.resolve_horizontal(Vector2(100.0, 100.0), Vector3.ZERO, 0.5)
	_expect(Vector2(hostile.x, hostile.z).length() <= 6.0001, "hostile magnitude should saturate (got %.4f)" % Vector2(hostile.x, hostile.z).length())
	_expect(absf(absf(hostile.x) - absf(hostile.z)) < 0.001, "hostile direction should stay symmetric")
	# Idle deceleration is per-axis toward zero.
	var decel = movement.resolve_horizontal(Vector2.ZERO, Vector3(4.0, 0.0, 3.0), 0.05, 6.0, 40.0, 30.0)
	_expect(is_equal_approx(decel.x, 2.5) and is_equal_approx(decel.z, 1.5), "idle decel step should give (2.5, 1.5), got (%.4f, %.4f)" % [decel.x, decel.z])
	var stopped = movement.resolve_horizontal(Vector2.ZERO, decel, 10.0, 6.0, 40.0, 30.0)
	_expect(Vector2(stopped.x, stopped.z).length() <= 0.0001, "idle should decelerate to zero (got %.4f)" % Vector2(stopped.x, stopped.z).length())
	# Non-finite input is handled safely, never propagated.
	var nan_wish = movement.resolve_horizontal(Vector2(NAN, 0.0), Vector3(1.0, 2.0, 3.0), 0.016)
	_expect(is_finite(nan_wish.x) and is_finite(nan_wish.y) and is_finite(nan_wish.z), "NaN wish direction must not propagate NaN")
	_expect(absf(nan_wish.y - 2.0) < 0.0001, "NaN wish direction should preserve y")
	_expect(Vector2(nan_wish.x, nan_wish.z).length() < Vector2(1.0, 3.0).length(), "NaN wish direction should decelerate")
	var reset = movement.resolve_horizontal(Vector2(1.0, 0.0), Vector3(NAN, 0.0, 0.0), 0.016)
	_expect(reset == Vector3.ZERO, "non-finite current velocity should reset to zero")
	# Gravity accumulates, saturates, and settles on the floor.
	var fall = movement.apply_gravity(Vector3.ZERO, false, 0.5)
	_expect(is_equal_approx(fall.y, -12.0), "gravity after 0.5 s should be -12 (got %.4f)" % fall.y)
	var saturated = movement.apply_gravity(Vector3(0.0, -1000.0, 0.0), false, 0.016)
	_expect(is_equal_approx(saturated.y, -50.0), "fall speed must saturate at -50 (got %.4f)" % saturated.y)
	var grounded = movement.apply_gravity(Vector3(3.0, 7.0, 4.0), true, 0.016)
	_expect(is_equal_approx(grounded.y, 0.0), "on-floor vertical velocity should settle to 0 (got %.4f)" % grounded.y)
	_expect(is_equal_approx(grounded.x, 3.0) and is_equal_approx(grounded.z, 4.0), "on-floor horizontal velocity must be untouched")
