extends RefCounted
## Pure attack-resolution rules (greybox App A step 3, ticket GB-10;
## guide §III.34.1, §III.31 pillar 1: the check decides first, execution
## second). Deterministic: the d20 is injected, never rolled here. No node
## access, no Input, no scene tree. Original terminology only (guide
## Appendix B). All hostile inputs clamp to safe values (guide §2.6).


## Resolves one attack against armour rating. d20_value is injected and
## clamped to 1..20. Returns a Dictionary with outcome, margin,
## feedback_reason, critical_threat, base_damage and graze.
## A natural 1 is always a miss and never silent (guide line 724); a
## natural 20 always threatens; a graze can never be a critical threat.
func resolve_attack(params: Dictionary, d20_value: int) -> Dictionary:
	var d20 := clampi(d20_value, 1, 20)
	var attack_bonus := CombatTypes.safe_int(params, "attack_bonus", 0)
	var weapon_bonus := CombatTypes.safe_int(params, "weapon_bonus", 0)
	var attribute_modifier := CombatTypes.safe_int(params, "attribute_modifier", 0)
	var armour_rating := CombatTypes.safe_int(params, "armour_rating", 0)
	var threat_range := clampi(CombatTypes.safe_int(params, "threat_range", 20), 2, 20)
	var base_damage := CombatTypes.safe_int(params, "base_damage", 0)

	var total := d20 + attack_bonus + weapon_bonus + attribute_modifier
	var margin := total - armour_rating

	var outcome := CombatTypes.OUTCOME_MISS
	var feedback := CombatTypes.REASON_ARMOUR_CLANG
	if d20 == 1:
		# Natural 1: automatic miss with audible feedback, never silent.
		outcome = CombatTypes.OUTCOME_MISS
		feedback = CombatTypes.REASON_ARMOUR_CLANG
	elif d20 == 20 or margin >= 0:
		# Natural 20 is an automatic hit regardless of armour rating
		# (guide §III.34.1 line 723; AC1), in addition to the margin hit.
		outcome = CombatTypes.OUTCOME_HIT
		feedback = CombatTypes.REASON_CLEAN_HIT
	elif margin >= CombatTypes.GRAZE_BAND_FLOOR:
		outcome = CombatTypes.OUTCOME_GRAZE
		feedback = CombatTypes.REASON_GRAZE_SPARK
	else:
		outcome = CombatTypes.OUTCOME_MISS
		feedback = CombatTypes.REASON_ARMOUR_CLANG

	# Only a clean hit can carry a critical threat; a graze or miss never
	# does (guide line 725).
	var critical := false
	if outcome == CombatTypes.OUTCOME_HIT and (d20 == 20 or d20 >= threat_range):
		critical = true

	return {
		"outcome": outcome,
		"margin": margin,
		"feedback_reason": feedback,
		"critical_threat": critical,
		"base_damage": base_damage,
		"graze": outcome == CombatTypes.OUTCOME_GRAZE,
	}


## Rolls the confirmation for a threatened critical. A natural 1 on the
## confirmation always fails, even against armour rating 0 (guide line
## 724). Returns {"confirmed": bool}.
func confirm_critical(params: Dictionary, d20_value: int) -> Dictionary:
	var d20 := clampi(d20_value, 1, 20)
	var attack_bonus := CombatTypes.safe_int(params, "attack_bonus", 0)
	var weapon_bonus := CombatTypes.safe_int(params, "weapon_bonus", 0)
	var attribute_modifier := CombatTypes.safe_int(params, "attribute_modifier", 0)
	var armour_rating := CombatTypes.safe_int(params, "armour_rating", 0)
	if d20 == 1:
		return {"confirmed": false}
	var total := d20 + attack_bonus + weapon_bonus + attribute_modifier
	return {"confirmed": total >= armour_rating}