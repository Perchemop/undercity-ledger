class_name CombatTypes
extends RefCounted
## Shared constants and safe-read helpers for the greybox App A step 3
## combat rules (guide §III.31, §III.34, Appendix A step 3; tickets
## GB-10..GB-13). Original terminology only (guide Appendix B). This is a
## data + static-helper script; the three rule modules (combat_dice,
## damage_pipeline, tag_system) read these through the global CombatTypes
## class so no value is duplicated or drifts between modules.

# --- Attack outcomes (combat_dice.resolve_attack) ---
const OUTCOME_HIT := "hit"
const OUTCOME_GRAZE := "graze"
const OUTCOME_MISS := "miss"

# --- The five feedback reasons the guide allows; there is no sixth ---
const REASON_CLEAN_HIT := "clean_hit"
const REASON_GRAZE_SPARK := "graze_spark"
const REASON_ARMOUR_CLANG := "armour_clang"
const REASON_OBSCUREMENT_SHIMMER := "obscurement_shimmer"
const REASON_CRITICAL_GUARD_THUD := "critical_guard_thud"

# --- Attack band edges (guide line 725): margin >= 0 hit, -1..-4 graze,
#     <= -5 miss. GRAZE_BAND_FLOOR is the most negative graze margin. ---
const GRAZE_BAND_FLOOR := -4

# --- Tag lifetimes and caps (guide line 764) ---
const TAG_DURATION_STD_MS := 8000
const TAG_DURATION_BOSS_MS := 5000
const TAG_MAX_DISTINCT := 3

# --- Per-Way detonation cooldown (guide line 765; DECISIONS 2026-12-28:
#     a single global cooldown would make the boss 100/80/60 chain
#     unreachable, so cooldown is tracked per detonating Way) ---
const DETONATION_COOLDOWN_MS := 6000
# --- Boss diminishing-payoff sliding window (guide line 766) ---
const BOSS_WINDOW_MS := 10000

# --- Detonation payoff multipliers (guide lines 760-762) ---
const PAYOFF_SELF := 1.2
const PAYOFF_COMPANION := 1.35
const PAYOFF_CROSS_WAY := 1.5

# --- Boss payoff scaling inside the window: 100 / 80 / 60 %, indexed by
#     the count of prior detonations clamped to 0..2 ---
const BOSS_SCALE_STEPS := [1.0, 0.8, 0.6]

# --- Boss tag conversion map (guide line 767) ---
const BOSS_CONVERSIONS := {
	"snared": "slow",
	"resonant": "break",
	"lit": "damage_reduction",
	"exposed": "weak_point",
}

# --- The primable tags; anything else is rejected_unknown. Six kinds
#     in the guide's listed order (guide §III.34.4 line 758; AC3). ---
const KNOWN_TAGS := ["soaked", "lit", "cracked", "exposed", "resonant", "snared"]

# --- Damage-layer names recorded by damage_pipeline.layers_applied, in
#     application order ---
const LAYER_ARMOUR := "armour_rating"
const LAYER_TYPE_REDUCTION := "type_reduction"
const LAYER_ENERGY_RESISTANCE := "energy_resistance"
const LAYER_WARD := "ward"


## Returns dict[key] when it is a real, finite number (int or finite
## float), otherwise default. Hostile values (String, null, bool,
## missing, INF, NaN) never propagate (guide §2.6 never-crash: non-finite
## values clamp to the default rather than poisoning the pipeline).
static func safe_int(dict: Dictionary, key: String, default: int) -> int:
	var value: Variant = dict.get(key, default)
	if value is int:
		return value
	if value is float and is_finite(value):
		return int(value)
	return default


static func safe_float(dict: Dictionary, key: String, default: float) -> float:
	var value: Variant = dict.get(key, default)
	if value is float and is_finite(value):
		return value
	if value is int:
		return float(value)
	return default


static func safe_bool(dict: Dictionary, key: String, default: bool) -> bool:
	var value: Variant = dict.get(key, default)
	if value is bool:
		return value
	return default