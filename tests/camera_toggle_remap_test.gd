extends SceneTree
## Headless camera-toggle remap regression test (GB-14, advisor flag
## 2026-12-28). Run:
##   godot --headless --script tests/camera_toggle_remap_test.gd
## Exit 0 = all checks pass; 1 = any failure. Every check runs (no early
## abort) so one red run lists every failing piece.
##
## TDD regression contract (guide §5.6.4; repo adaptation: CI is the
## referee): the player's view toggle must follow the camera_toggle_view
## ACTION, never a hardcoded key. The bug this pins: _unhandled_input
## compared the raw F1 keycode, so rebinding the action had no effect on
## the toggle. After camera_toggle_view is rebound to physical KEY_F9
## (InputMap.action_erase_events + action_add_event, mirroring
## input_remapper.gd's rebind), a physical F1 press must be ignored and
## F9 must toggle the view and toggle it back. The shipped default
## binding of the action must stay physical F1 (GB-7).
##
## The toggle state is asserted on the observable camera .current flags
## (ThirdPersonCamera vs FirstPersonCamera), not on private script state.

const PLAYER_SCENE := "res://scenes/greybox/player.tscn"
const TOGGLE_ACTION := "camera_toggle_view"

var _failures := 0

func _init() -> void:
	var packed: PackedScene = load(PLAYER_SCENE)
	if packed == null:
		_fail("player scene missing: %s" % PLAYER_SCENE)
		_finish()
		return
	var player = packed.instantiate()
	if player == null:
		_fail("player scene failed to instantiate")
		_finish()
		return
	# Camera references are wired in _ready(); the instance is never added
	# to the scene tree, so _ready is invoked directly (headless, no frame
	# loop, no physics step — deterministic).
	player._ready()
	var third_person = player.get_node("CameraPivot/SpringArm3D/ThirdPersonCamera")
	var first_person = player.get_node("CameraPivot/FirstPersonCamera")
	_expect(third_person.current and not first_person.current,
			"third-person camera must be current before any toggle")
	# Capture the shipped default bindings before rebinding (asserted last).
	var default_events: Array = InputMap.action_get_events(TOGGLE_ACTION)
	# Rebind camera_toggle_view to physical F9 exactly the way
	# input_remapper.gd's rebind does: erase all events, add one.
	InputMap.action_erase_events(TOGGLE_ACTION)
	var f9_binding := InputEventKey.new()
	f9_binding.keycode = 0
	f9_binding.physical_keycode = KEY_F9
	InputMap.action_add_event(TOGGLE_ACTION, f9_binding)
	# (a) The OLD key must no longer toggle: a physical F1 press.
	var f1_event := InputEventKey.new()
	f1_event.keycode = KEY_F1
	f1_event.physical_keycode = KEY_F1
	f1_event.pressed = true
	player._unhandled_input(f1_event)
	_expect(not first_person.current,
			"F1 must NOT toggle the view after camera_toggle_view was rebound to F9 (raw-key toggle bypassed the remap)")
	# (b) The NEW key must toggle: a physical F9 press.
	var f9_event := InputEventKey.new()
	f9_event.keycode = 0
	f9_event.physical_keycode = KEY_F9
	f9_event.pressed = true
	player._unhandled_input(f9_event)
	_expect(first_person.current and not third_person.current,
			"the rebound key (F9) must toggle the view to first-person")
	# (c) The NEW key must toggle back.
	player._unhandled_input(f9_event)
	_expect(not first_person.current and third_person.current,
			"the rebound key (F9) must toggle the view back to third-person")
	# (d) The shipped default binding of the action stays physical F1.
	var has_f1_default := false
	for event in default_events:
		if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_F1:
			has_f1_default = true
	_expect(has_f1_default,
			"shipped camera_toggle_view default binding must be physical F1 (GB-7), got %s" % _bindings_text(default_events))
	_finish()

func _finish() -> void:
	if _failures > 0:
		push_error("camera_toggle_remap_test: %d check(s) failed" % _failures)
		quit(1)
	else:
		print("camera_toggle_remap_test: all checks passed")
		quit(0)

func _fail(message: String) -> void:
	_failures += 1
	push_error("camera_toggle_remap_test FAIL: %s" % message)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)

func _bindings_text(events: Array) -> String:
	var parts := PackedStringArray()
	for event in events:
		if event is InputEventKey:
			parts.append(OS.get_keycode_string((event as InputEventKey).physical_keycode))
		else:
			parts.append(event.as_text())
	return ", ".join(parts)
