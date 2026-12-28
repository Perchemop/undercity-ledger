class_name CombatFeedback
extends Node
## Combat feedback — visual/textual feedback for attack outcomes.
##
## AC3: Formats outcome bands (miss, graze, hit, critical) with dice maths

func format_outcome(outcome: String, d20_roll: int, armour_rating: int, damage: int) -> Dictionary:
	var total := d20_roll + 5  # Assume +5 attribute for now
	var text := ""
	
	match outcome:
		"miss":
			text = "MISS (d20: %d + 5 = %d vs AR %d)" % [d20_roll, total, armour_rating]
		"graze":
			text = "GRAZE (d20: %d + 5 = %d vs AR %d, %d damage)" % [d20_roll, total, armour_rating, damage]
		"hit":
			text = "HIT (d20: %d + 5 = %d vs AR %d, %d damage)" % [d20_roll, total, armour_rating, damage]
		"critical":
			text = "CRITICAL (d20: %d + 5 = %d vs AR %d, %d damage)" % [d20_roll, total, armour_rating, damage]
		_:
			text = "UNKNOWN (d20: %d)" % d20_roll
	
	return {
		"text": text,
		"outcome": outcome,
		"d20": d20_roll,
		"total": total,
		"armour_rating": armour_rating,
		"damage": damage
	}