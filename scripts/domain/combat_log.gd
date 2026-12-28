class_name CombatLog
extends Node
## Combat log with dice maths — records attack entries with full breakdown.
##
## AC4: Each attack appends an entry with dice roll, outcome, layers, damage

var entries: Array = []

func append(entry: Dictionary) -> void:
	if entry == null or entry.is_empty():
		return  # Reject null or empty entries
	entries.append(entry)

func clear() -> void:
	entries.clear()

func get_last() -> Dictionary:
	if entries.is_empty():
		return {}
	return entries[entries.size() - 1]

func size() -> int:
	return entries.size()