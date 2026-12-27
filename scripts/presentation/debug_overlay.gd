extends CanvasLayer
## Dev HUD for the greybox phase: engine/version/renderer + current input
## bindings + FPS; F2 switches between the overlay scene and the greybox
## test room; F3 toggles visibility.

const OVERLAY_SCENE := "res://scenes/ui/debug_overlay.tscn"
const TEST_ROOM_SCENE := "res://scenes/greybox/test_room.tscn"

var _label: Label
var _remapper := InputRemapper.new()

func _ready() -> void:
	_label = get_node("Info") as Label
	# Greybox phase — the overlay must be visible in CI release exports (which
	# are NOT debug builds, so an OS.is_debug_build() gate would hide telemetry
	# from anyone installing the export artefact); re-gate to debug-builds-only
	# before v0.1.0 (DECISIONS.md).
	visible = true
	var renderer := "unknown"
	match ProjectSettings.get_setting("rendering/renderer/rendering_method", "gl_compatibility"):
		"gl_compatibility":
			renderer = "Compatibility"
		"mobile":
			renderer = "Mobile"
		"forward_plus":
			renderer = "Forward+"
	_label.text = "%s | Godot %s | %s\n%s\nF2 test room | F3 toggle overlay\nFPS 0" % [
		ProjectSettings.get_setting("application/config/name", "The Undercity Ledger"),
		Engine.get_version_info().string,
		renderer,
		_remapper.bindings_summary(),
	]

func _process(_delta: float) -> void:
	# The bindings line sits ABOVE the FPS segment, so rfind("FPS") keeps it intact.
	if visible and _label != null:
		_label.text = _label.text.substr(0, _label.text.rfind("FPS")) + "FPS %d" % Engine.get_frames_per_second()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key := event as InputEventKey
		if key.physical_keycode == KEY_F2 or key.keycode == KEY_F2:
			_switch_test_room()
		elif key.physical_keycode == KEY_F3 or key.keycode == KEY_F3:
			visible = not visible

func _switch_test_room() -> void:
	# F2 is the greybox equivalent of the spec's "launched via scene argument or
	# run target" — the overlay is the main scene; F2 loads the test room, which
	# carries its own overlay instance.
	var tree := get_tree()
	if tree == null:
		return
	var current_path := ""
	if tree.current_scene != null:
		current_path = tree.current_scene.scene_file_path
	if current_path == TEST_ROOM_SCENE:
		tree.change_scene_to_file(OVERLAY_SCENE)
	else:
		tree.change_scene_to_file(TEST_ROOM_SCENE)