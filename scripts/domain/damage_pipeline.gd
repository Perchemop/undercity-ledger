extends RefCounted
## Pure damage pipeline (greybox App A step 3, ticket GB-11; guide
## §III.34.2). Defensive layers apply in guide order: armour rating ->
## type reduction -> energy resistance -> ward. Obscurement is a pre-layer
## miss chance; the critical guard and blindside adjust the incoming bonus
## before the layers run. Deterministic and hostile-input-safe (guide
## §2.6): negative damage clamps to zero, bad context values fall back to
## defaults, and a miss or a fully blocked hit is never silent.

const _DEFAULT_GUARD_THRESHOLD := 20


## Resolves raw incoming damage through every defensive layer. Returns a
## Dictionary with health_damage, ward_damage, layers_applied,
## feedback_reason, blocked and outcome.
func resolve(raw_damage: int, context: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var raw := maxi(0, raw_damage)
	var obscurement := clampf(CombatTypes.safe_float(context, "obscurement_miss_chance", 0.0), 0.0, 1.0)
	var armour := CombatTypes.safe_int(context, "armour_rating", 0)
	var type_reduction := clampf(CombatTypes.safe_float(context, "type_reduction", 0.0), 0.0, 1.0)
	var critical_guard := CombatTypes.safe_bool(context, "critical_guard", false)
	var guard_roll := CombatTypes.safe_int(context, "critical_guard_roll", 0)
	var guard_threshold := CombatTypes.safe_int(context, "critical_guard_threshold", _DEFAULT_GUARD_THRESHOLD)
	var energy := CombatTypes.safe_int(context, "energy_resistance", 0)
	var ward_hp := CombatTypes.safe_int(context, "ward_hp", 0)
	var blindside_bonus := CombatTypes.safe_int(context, "blindside_bonus", 0)
	var blindside_blocked := CombatTypes.safe_bool(context, "blindside_blocked", false)
	var graze := CombatTypes.safe_bool(context, "graze", false)
	var is_critical := CombatTypes.safe_bool(context, "is_critical", false)
	var critical_bonus := CombatTypes.safe_int(context, "critical_bonus", 0)

	# Obscurement: a pre-layer miss chance. A miss shimmers, never silent.
	if rng.randf() < obscurement:
		return {
			"outcome": CombatTypes.OUTCOME_MISS,
			"feedback_reason": CombatTypes.REASON_OBSCUREMENT_SHIMMER,
			"health_damage": 0,
			"ward_damage": 0,
			"layers_applied": [],
			"blocked": false,
		}

	# Critical guard: a saved guard strips the critical and blindside
	# bonuses; a failed roll keeps them (guide line 726).
	var guard_saved := critical_guard and guard_roll >= guard_threshold
	# Bonuses only ride a clean hit: a graze and a saved guard refuse them.
	var bonuses_apply := not graze and not guard_saved
	var damage := raw
	if is_critical and bonuses_apply:
		damage += critical_bonus
	if blindside_bonus > 0 and not blindside_blocked and bonuses_apply:
		damage += blindside_bonus

	var layers: Array[String] = []
	var ward_damage := 0

	# 1. Armour rating: flat subtraction.
	if armour > 0:
		layers.append(CombatTypes.LAYER_ARMOUR)
		damage = maxi(0, damage - armour)
	# 2. Type reduction: fractional, after armour.
	if type_reduction > 0.0:
		layers.append(CombatTypes.LAYER_TYPE_REDUCTION)
		damage = floori(damage * (1.0 - type_reduction))
	# 3. Energy resistance: flat subtraction.
	if energy > 0:
		layers.append(CombatTypes.LAYER_ENERGY_RESISTANCE)
		damage = maxi(0, damage - energy)
	# 4. Ward: absorbs up to its remaining hit points, before health.
	if ward_hp > 0:
		layers.append(CombatTypes.LAYER_WARD)
		ward_damage = mini(ward_hp, damage)
		damage -= ward_damage

	# A saved guard that leaves no damage fully blocks the hit (guide line
	# 726); the thud is its feedback.
	var guard_blocked := guard_saved and damage == 0 and (raw > 0 or critical_bonus > 0 or blindside_bonus > 0)
	var feedback := CombatTypes.REASON_CLEAN_HIT
	if guard_blocked:
		feedback = CombatTypes.REASON_CRITICAL_GUARD_THUD

	return {
		"outcome": CombatTypes.OUTCOME_HIT,
		"feedback_reason": feedback,
		"health_damage": damage,
		"ward_damage": ward_damage,
		"layers_applied": layers,
		"blocked": guard_blocked,
	}