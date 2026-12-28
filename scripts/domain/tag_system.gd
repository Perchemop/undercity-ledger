extends RefCounted
## Pure tag / detonation rules (greybox App A step 3, tickets GB-12 and
## GB-13; guide §III.34.3-34.4). Tags prime on a target, expire on a
## timer, and detonate for payoff when a different Way detonates them.
## A same-Way chain is not a detonation (guide line 763). Cooldown is
## tracked per detonating Way (DECISIONS 2026-12-28). Boss detonations
## diminish on a sliding window and convert their tag (guide lines
## 766-767). Deterministic: explicit millisecond time, no rng. Original
## terminology only (guide Appendix B). Every method returns a fresh state
## and never mutates its input; hostile inputs clamp to safe values.


## A fresh, empty tag state.
func new_state() -> Dictionary:
	return {
		"tags": [],
		"cooldowns": {},
		"boss_log": [],
	}


## Primes `tag` on the state at now_ms. Returns {"result", "state"}.
## result: prime_new | prime_refresh | rejected_full | rejected_unknown.
## An unknown tag is rejected outright; a refresh never stacks; at most
## TAG_MAX_DISTINCT distinct tags live at once; boss tags are shorter.
func prime(state: Dictionary, tag: String, now_ms: int, is_boss: bool, way: String) -> Dictionary:
	if not CombatTypes.KNOWN_TAGS.has(tag):
		return {"result": "rejected_unknown", "state": state}

	var duration := CombatTypes.TAG_DURATION_BOSS_MS if is_boss else CombatTypes.TAG_DURATION_STD_MS
	var expires_at := now_ms + duration
	var kept: Array = []
	var refreshed := false

	for entry in state.get("tags", []):
		if not (entry is Dictionary):
			continue
		var entry_dict: Dictionary = entry
		# Drop stale tags first.
		if now_ms >= CombatTypes.safe_int(entry_dict, "expires_at", 0):
			continue
		if entry_dict.get("tag") == tag:
			# Refresh: extend the existing tag, do not stack a second.
			var new_entry := entry_dict.duplicate()
			new_entry["expires_at"] = expires_at
			kept.append(new_entry)
			refreshed = true
		else:
			kept.append(entry_dict)

	if refreshed:
		return {"result": "prime_refresh", "state": _assemble(kept, state)}
	if kept.size() >= CombatTypes.TAG_MAX_DISTINCT:
		return {"result": "rejected_full", "state": _assemble(kept, state)}

	kept.append({"tag": tag, "expires_at": expires_at, "way": way})
	return {"result": "prime_new", "state": _assemble(kept, state)}


## Removes expired tags at now_ms; a tag expires exactly at its
## expires_at. Returns the new state.
func tick(state: Dictionary, now_ms: int) -> Dictionary:
	var kept: Array = []
	for entry in state.get("tags", []):
		if not (entry is Dictionary):
			continue
		var entry_dict: Dictionary = entry
		if now_ms < CombatTypes.safe_int(entry_dict, "expires_at", 0):
			kept.append(entry_dict)
	return _assemble(kept, state)


## Attempts to detonate `tag` (owned by target_way) with source_way at
## now_ms. Returns {"result", "state", "payoff_multiplier", "boss_scale",
## "payoff_damage", "converted_effect"}.
## result: detonated | not_a_detonation | rejected_cooldown |
##         missed_cooldown | no_active_tags.
func detonate(state: Dictionary, tag: String, source_way: String, target_way: String, source: String, now_ms: int, is_boss: bool, base_damage: int) -> Dictionary:
	# Expire stale tags first.
	var tags: Array = []
	for entry in state.get("tags", []):
		if not (entry is Dictionary):
			continue
		var entry_dict: Dictionary = entry
		if now_ms < CombatTypes.safe_int(entry_dict, "expires_at", 0):
			tags.append(entry_dict)

	var cooldowns: Dictionary = (state.get("cooldowns", {}) as Dictionary).duplicate()
	var boss_log: Array = (state.get("boss_log", []) as Array).duplicate()

	# No tags at all: the attempt starts the Way cooldown and changes
	# nothing else.
	if tags.is_empty():
		cooldowns[source_way] = now_ms
		return _pack("no_active_tags", tags, cooldowns, boss_log, 1.0, 1.0, 0, null)

	# Find the target tag; it must belong to target_way.
	var match_index := -1
	for i in tags.size():
		var candidate: Dictionary = tags[i]
		if candidate.get("tag") == tag and candidate.get("way") == target_way:
			match_index = i
			break
	if match_index < 0:
		# Missed detonator: the cooldown starts, the tags remain.
		cooldowns[source_way] = now_ms
		return _pack("missed_cooldown", tags, cooldowns, boss_log, 1.0, 1.0, 0, null)

	var entry: Dictionary = tags[match_index]

	# A same-Way chain is not a detonation: no consumption, no cooldown.
	if source_way == entry.get("way"):
		return _pack("not_a_detonation", tags, cooldowns, boss_log, 1.0, 1.0, 0, null)

	# Per-Way cooldown: rejected strictly inside the window, allowed at
	# the edge (guide line 765).
	if cooldowns.has(source_way):
		var last: int = cooldowns[source_way]
		if now_ms - last < CombatTypes.DETONATION_COOLDOWN_MS:
			return _pack("rejected_cooldown", tags, cooldowns, boss_log, 1.0, 1.0, 0, null)

	# Consume exactly one tag (guide line 764).
	tags.remove_at(match_index)

	var multiplier := 1.0
	match source:
		"self":
			multiplier = CombatTypes.PAYOFF_SELF
		"companion":
			multiplier = CombatTypes.PAYOFF_COMPANION
		"cross_way":
			multiplier = CombatTypes.PAYOFF_CROSS_WAY

	# Boss diminishing payoff on a 10 s sliding window: count the prior
	# detonations inside the window, clamp to the 100/80/60 steps, then
	# record this one and prune what fell out of the window (guide line
	# 766).
	var scale := 1.0
	var conversion = null
	if is_boss:
		var window_start := now_ms - CombatTypes.BOSS_WINDOW_MS
		var prior_count := 0
		for ts in boss_log:
			if ts is int and ts >= window_start and ts <= now_ms:
				prior_count += 1
		scale = CombatTypes.BOSS_SCALE_STEPS[clampi(prior_count, 0, 2)]
		boss_log.append(now_ms)
		var pruned: Array = []
		for ts in boss_log:
			if ts is int and ts >= window_start:
				pruned.append(ts)
		boss_log = pruned
		conversion = CombatTypes.BOSS_CONVERSIONS.get(tag, null)

	var payoff := floori(base_damage * multiplier * scale)
	# A successful detonation starts the per-Way cooldown.
	cooldowns[source_way] = now_ms
	return _pack("detonated", tags, cooldowns, boss_log, multiplier, scale, payoff, conversion)


## Rebuilds a state with the given tags array, copying cooldowns and
## boss_log so the input state is never mutated.
func _assemble(tags: Array, state: Dictionary) -> Dictionary:
	return {
		"tags": tags,
		"cooldowns": (state.get("cooldowns", {}) as Dictionary).duplicate(),
		"boss_log": (state.get("boss_log", []) as Array).duplicate(),
	}


## Bundles one detonate result.
func _pack(result: String, tags: Array, cooldowns: Dictionary, boss_log: Array, multiplier: float, scale: float, payoff: int, conversion) -> Dictionary:
	return {
		"result": result,
		"state": {"tags": tags, "cooldowns": cooldowns, "boss_log": boss_log},
		"payoff_multiplier": multiplier,
		"boss_scale": scale,
		"payoff_damage": payoff,
		"converted_effect": conversion,
	}