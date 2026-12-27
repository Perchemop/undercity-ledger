extends CanvasLayer
## Debug overlay (guide Appendix A step 1).
## Minimal dev-only HUD: engine/version/renderer/FPS. Toggled with F3.
## Deliberately simple; real gameplay telemetry joins at App A step 2+.

var _label: Label

func _ready() -> void:
	_label = get_node("Info") as Label
	visible = OS.is_debug_build()
	var renderer := "unknown"
	match ProjectSettings.get_setting("rendering/renderer/rendering_method", "gl_compatibility"):
		"gl_compatibility":
			renderer = "Compatibility"
		"mobile":
			renderer = "Mobile"
		"forward_plus":
			renderer = "Forward+"
	_label.text = "%s | Godot %s | %s | FPS %d" % [
		ProjectSettings.get_setting("application/config/name", "The Undercity Ledger"),
		Engine.get_version_info().string,
		renderer,
		Engine.get_frames_per_second(),
	]

func _process(_delta: float) -> void:
	if visible and _label != null:
		_label.text = _label.text.substr(0, _label.text.rfind("FPS")) + "FPS %d" % Engine.get_frames_per_second()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_F3:
			visible = not visible
