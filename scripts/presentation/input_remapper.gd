class_name InputRemapper
extends RefCounted
## Runtime input remap layer over InputMap (greybox step 2, GB-8).
## The project ships default bindings in project.godot's [input] section;
## this layer lets a player rebind at runtime and persists the result to
## a ConfigFile. Bindings are stored as plain dictionaries (type +
## keycode/physical_keycode, button_index, or axis/axis_value) so the
## config file stays readable and version-stable. Bindings are replaced
## wholesale — rebind erases then adds, load erases then re-adds — so the
## dict roundtrip preserves every binding exactly, including
## physical_keycode.

const REMAP_PATH := "user://input_remaps.cfg"
const SECTION := "input_remaps"
const _DEFAULT_ACTIONS := ["move_forward", "move_back", "move_left", "move_right", "camera_toggle_view"]
const _DEFAULT_KEYS := {"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN], "move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT], "camera_toggle_view": [KEY_F1]}


## Returns a fresh Array[String] with the five actions this layer manages,
## in declaration order.
func declared_actions() -> Array[String]:
	var actions: Array[String] = []
	for action in _DEFAULT_ACTIONS:
		actions.append(action)
	return actions


## Human-readable binding list for the debug overlay (display only).
## Unknown or missing actions yield an empty array.
func get_bindings(action: String) -> Array[String]:
	var texts: Array[String] = []
	if not InputMap.has_action(action):
		return texts
	for event in InputMap.action_get_events(action):
		texts.append(_event_to_text(event))
	return texts


## One "action=Binding, Binding" segment per declared action, segments
## joined with two spaces. Built with PackedStringArray explicitly because
## String.join requires it.
func bindings_summary() -> String:
	var parts := PackedStringArray()
	for action in declared_actions():
		var texts := PackedStringArray()
		for binding in get_bindings(action):
			texts.append(binding)
		parts.append("%s=%s" % [action, ", ".join(texts)])
	return "  ".join(parts)


## Replaces ALL bindings of `action` with the single `event` (erase-then-
## add). Returns false for a null event or an action InputMap does not
## know.
func rebind(action: String, event: InputEvent) -> bool:
	if event == null or not InputMap.has_action(action):
		return false
	InputMap.action_erase_events(action)
	InputMap.action_add_event(action, event)
	return true


## Ensures every default action exists in InputMap and, only when it has
## NO events, fills it in from the hardcoded defaults (W/S/A/D/arrows and
## F1). Actions that already carry bindings — the project.godot defaults —
## are left untouched.
func ensure_defaults() -> void:
	for action in _DEFAULT_KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		if InputMap.action_get_events(action).is_empty():
			for key_code in _DEFAULT_KEYS[action]:
				var key_event := InputEventKey.new()
				key_event.keycode = 0
				key_event.physical_keycode = key_code
				InputMap.action_add_event(action, key_event)


## Persists the current InputMap bindings of every declared action to
## `path` as arrays of plain dictionaries. Returns the ConfigFile save
## Error.
func save_remaps(path: String = REMAP_PATH) -> Error:
	var config := ConfigFile.new()
	for action in declared_actions():
		var events: Array = []
		for event in InputMap.action_get_events(action):
			var entry := _event_to_dict(event)
			if not entry.is_empty():
				events.append(entry)
		config.set_value(SECTION, action, events)
	return config.save(path)


## Restores saved bindings from `path`: for every declared action present
## in the file, erase the current bindings and re-add the stored ones. A
## missing or unreadable file returns its Error (not fatal for callers);
## a file without the expected section returns OK.
func load_remaps(path: String = REMAP_PATH) -> Error:
	var config := ConfigFile.new()
	var err := config.load(path)
	if err != OK:
		return err
	if not config.has_section(SECTION):
		return OK
	for action in declared_actions():
		if not config.has_section_key(SECTION, action):
			continue
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		var stored: Variant = config.get_value(SECTION, action, [])
		if stored is Array:
			for entry in stored:
				var event := _dict_to_event(entry)
				if event != null:
					InputMap.action_add_event(action, event)
	return OK


## Serializes one InputEvent to a plain, version-stable dictionary.
## Unsupported event types yield an empty dictionary (skipped by callers).
func _event_to_dict(event: InputEvent) -> Dictionary:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		return {"type": "key", "keycode": key_event.keycode, "physical_keycode": key_event.physical_keycode}
	if event is InputEventJoypadButton:
		var button_event := event as InputEventJoypadButton
		return {"type": "joypad_button", "button_index": button_event.button_index}
	if event is InputEventJoypadMotion:
		var motion_event := event as InputEventJoypadMotion
		return {"type": "joypad_motion", "axis": motion_event.axis, "axis_value": motion_event.axis_value}
	return {}


## Human-readable label for one event, for the debug overlay.
func _event_to_text(event: InputEvent) -> String:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		return OS.get_keycode_string(key_event.physical_keycode)
	if event is InputEventJoypadButton:
		var button_event := event as InputEventJoypadButton
		return "Joypad %d" % button_event.button_index
	if event is InputEventJoypadMotion:
		var motion_event := event as InputEventJoypadMotion
		return "Axis %d" % motion_event.axis
	return event.as_text()


## Rebuilds one InputEvent from a stored dictionary. Non-dictionary
## entries and unknown types yield null (skipped by callers).
func _dict_to_event(entry: Variant) -> InputEvent:
	if not (entry is Dictionary):
		return null
	var dict: Dictionary = entry
	match String(dict.get("type", "")):
		"key":
			var key_event := InputEventKey.new()
			key_event.keycode = int(dict.get("keycode", 0))
			key_event.physical_keycode = int(dict.get("physical_keycode", 0))
			return key_event
		"joypad_button":
			var button_event := InputEventJoypadButton.new()
			button_event.button_index = int(dict.get("button_index", 0))
			return button_event
		"joypad_motion":
			var motion_event := InputEventJoypadMotion.new()
			motion_event.axis = int(dict.get("axis", 0))
			motion_event.axis_value = float(dict.get("axis_value", 0.0))
			return motion_event
	return null