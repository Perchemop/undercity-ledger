extends RefCounted
## Pure Way-kit rules for the three prototype Ways (greybox App A step 4,
## tickets GB-15 and GB-17; guide §III.33 roster, §III.34.4 tag loop,
## §III.35 resources; spec docs/specs/greybox-step-4-way-kits.md). Each Way
## declares an attribute lean, resource bases and six core abilities
## unlocked one per Way level. Resolution reuses the step-3 maths unchanged
## (combat_dice, damage_pipeline, tag_system); a prime/detonation goes
## through tag_system.prime / tag_system.detonate only. Original
## terminology only (guide Appendix B). Hostile inputs clamp to safe
## values and unknown Ways/levels are rejected, never propagated
## (guide §2.6).
##
## Contract notes (greybox scope, recorded in DECISIONS 2026-12-28):
## - The caller supplies relation ("self" | "companion" | "cross_way");
##   when absent it is derived from the tag owner.
## - A detonation is attempted only on a hit or graze; a missed attack
##   reports "missed_attack" and consumes nothing. The detonator's own
##   6 s cooldown is enforced by tag_system on real attempts (the guide's
##   "cooldown starts even on a miss" is the combat loop's concern, step 5).
## - Critical threats are reported in the attack record; confirmation is
##   the combat loop's job (no second d20 exists in a resolve context).
## - Resource costs are reported, not deducted: no pools exist at this
##   layer (guide §III.35 wiring is step 5).
## - Unstated costs in the spec table are 0.
## - Spec's (I) marker maps to the instant path only when the ability
##   rolls an attack; an instant without one (Cleanse) resolves through
##   the active path. Kind here models resolution shape, not cast time.

const WAYS := ["doorward", "lanternwright", "vaultshot"]
const LEVEL_MIN := 1
const LEVEL_MAX := 6

const _DICE_FACES_MIN := 2
const _DICE_FACES_MAX := 20
const _DICE_COUNT_MAX := 12

## _KITS[way] = {name, attributes: {lean: [...]}, resources: {health,
## stamina, focus}, abilities: [6 entries, index = level - 1]}.
## Ability entry keys: id, name, kind (instant|active|passive), level,
## cooldown_ms, and optional: primes, detonates, dice, attribute, cost,
## control, aim_ms, area_m, passive.
const _KITS := {
	"doorward": {
		"name": "Doorward",
		"attributes": {"lean": ["might", "vitality"]},
		"resources": {"health": 110, "stamina": 90, "focus": 40},
		"abilities": [
			{
				"id": "doorward.1", "name": "Shieldline Brace", "kind": "active",
				"level": 1, "cooldown_ms": 8000,
				"effect": {"effect": "brace", "armour_bonus": 2, "duration_ms": 6000},
				"cost": {"stamina": 10},
			},
			{
				"id": "doorward.2", "name": "Chain Haul", "kind": "instant",
				"level": 2, "cooldown_ms": 5000,
				"dice": "2d4", "attribute": "might", "primes": "cracked",
				"control": {"pull_m": 3},
			},
			{
				"id": "doorward.3", "name": "Shove", "kind": "instant",
				"level": 3, "cooldown_ms": 6000,
				"attribute": "might", "primes": "exposed",
				"control": {"push_m": 4, "stamina_drain": 15},
			},
			{
				"id": "doorward.4", "name": "Counter-hit", "kind": "passive",
				"level": 4, "cooldown_ms": 0,
				"passive": {"trigger": "brace_blocked_hit", "riposte_dice": "1d6",
					"attribute": "might", "primes": "cracked"},
			},
			{
				"id": "doorward.5", "name": "Door Holder", "kind": "active",
				"level": 5, "cooldown_ms": 12000,
				"effect": {"effect": "root_self", "duration_ms": 3000,
					"armour_bonus": 4, "aura": "snare_free_zone"},
			},
			{
				"id": "doorward.6", "name": "Bulwark Slam", "kind": "instant",
				"level": 6, "cooldown_ms": 9000,
				"dice": "3d6", "attribute": "might", "detonates": "resonant",
			},
		],
	},
	"lanternwright": {
		"name": "Lanternwright",
		"attributes": {"lean": ["intellect", "spirit"]},
		"resources": {"health": 90, "stamina": 60, "focus": 110},
		"abilities": [
			{
				"id": "lanternwright.1", "name": "Light Lance", "kind": "instant",
				"level": 1, "cooldown_ms": 4000,
				"dice": "2d6", "attribute": "intellect", "primes": "lit",
			},
			{
				"id": "lanternwright.2", "name": "Kindled Mend", "kind": "active",
				"level": 2, "cooldown_ms": 8000,
				"dice": "2d8", "attribute": "spirit", "heals": true,
				"cost": {"focus": 12},
			},
			{
				"id": "lanternwright.3", "name": "Flare", "kind": "active",
				"level": 3, "cooldown_ms": 9000,
				"dice": "1d6", "attribute": "intellect", "primes": "lit",
				"area_m": 3,
				"effect": {"effect": "obscurement", "duration_ms": 2000},
			},
			{
				"id": "lanternwright.4", "name": "Lamp Ward", "kind": "active",
				"level": 4, "cooldown_ms": 14000,
				"effect": {"effect": "ward", "ward_bonus": 6, "duration_ms": 12000},
				"cost": {"focus": 8},
			},
			{
				"id": "lanternwright.5", "name": "Cleanse", "kind": "active",
				"level": 5, "cooldown_ms": 10000,
				"dice": "1d6", "attribute": "spirit", "heals": true,
				"effect": {"effect": "cleanse", "control_stripped": 1},
				"cost": {"focus": 6},
			},
			{
				"id": "lanternwright.6", "name": "Radiant Verdict", "kind": "instant",
				"level": 6, "cooldown_ms": 9000,
				"dice": "4d6", "attribute": "intellect", "detonates": "exposed",
			},
		],
	},
	"vaultshot": {
		"name": "Vaultshot",
		"attributes": {"lean": ["agility", "perception"]},
		"resources": {"health": 95, "stamina": 100, "focus": 60},
		"abilities": [
			{
				"id": "vaultshot.1", "name": "Manual-aim Bolt", "kind": "instant",
				"level": 1, "cooldown_ms": 4000,
				"dice": "2d6", "attribute": "agility", "primes": "cracked",
				"aim_ms": 900,
			},
			{
				"id": "vaultshot.2", "name": "Harpoon Pin", "kind": "instant",
				"level": 2, "cooldown_ms": 8000,
				"attribute": "agility",
				"control": {"immobilise_ms": 2500},
			},
			{
				"id": "vaultshot.3", "name": "Weak-point Read", "kind": "passive",
				"level": 3, "cooldown_ms": 0,
				"passive": {"trigger": "always", "damage_pct_vs": ["cracked", "exposed"],
					"damage_pct": 30, "consumes_tag": false},
			},
			{
				"id": "vaultshot.4", "name": "Resonant Tip", "kind": "instant",
				"level": 4, "cooldown_ms": 6000,
				"dice": "1d8", "attribute": "agility", "detonates": "resonant",
			},
			{
				"id": "vaultshot.5", "name": "Winch Retreat", "kind": "active",
				"level": 5, "cooldown_ms": 9000,
				"effect": {"effect": "dash", "distance_m": 6},
				"cost": {"stamina": 12},
			},
			{
				"id": "vaultshot.6", "name": "Tidal Volley", "kind": "instant",
				"level": 6, "cooldown_ms": 10000,
				"dice": "3d6", "attribute": "agility", "detonates": "soaked",
				"area_m": 2,
			},
		],
	},
}

var _dice = preload("res://scripts/domain/combat_dice.gd").new()
var _pipeline = preload("res://scripts/domain/damage_pipeline.gd").new()
var _tags = preload("res://scripts/domain/tag_system.gd").new()


## True only for the three prototype Ways; empty or unknown names reject.
func is_known_way(way: String) -> bool:
	return WAYS.has(way)


## The full kit record for a Way: attributes, resources and the six-level
## ability table. Unknown Ways return an empty Dictionary.
func kit_for(way: String) -> Dictionary:
	if not is_known_way(way):
		return {}
	var kit: Dictionary = _KITS[way]
	return kit.duplicate(true)


## One ability from the table. Levels outside 1..6 and unknown Ways return
## an empty Dictionary (rejected, never propagated).
func ability_for(way: String, level: int) -> Dictionary:
	if not is_known_way(way):
		return {}
	if level < LEVEL_MIN or level > LEVEL_MAX:
		return {}
	var abilities: Array = (_KITS[way] as Dictionary).get("abilities", [])
	var ability: Dictionary = abilities[level - 1]
	return ability.duplicate(true)


## Resolves one ability use against the step-3 combat maths. ctx keys:
## actor (attributes), target (defensive layers), tag_state, now_ms,
## is_boss, d20, rng, relation. Returns {"error", "way", "level",
## "ability", "attack"?, "damage"?, "heal"?, "effect"?, "control"?,
## "prime"?, "detonation"?, "tag_state", "cost"?}. Unknown Way/level
## resolve as {"error": ...} and never crash (guide §2.6).
func resolve(way: String, level: int, ctx: Dictionary) -> Dictionary:
	if not is_known_way(way):
		return {"error": "unknown_way: %s" % way}
	var ability := ability_for(way, level)
	if ability.is_empty():
		return {"error": "level_out_of_range: %d" % level}

	var result := {
		"error": "",
		"way": way,
		"level": level,
		"ability": ability.get("name", ""),
	}

	match ability.get("kind", ""):
		"passive":
			result["passive"] = (ability.get("passive", {}) as Dictionary).duplicate(true)
			result["tag_state"] = _state_of(ctx)
			return result
		"active":
			return _resolve_active(way, ability, ctx, result)
		"instant":
			return _resolve_instant(way, ability, ctx, result)
	result["error"] = "unknown_kind: %s" % str(ability.get("kind", ""))
	return result


## Activated abilities: self-buffs, heals and area effects. No attack roll;
## Flare still rolls damage and primes; Kindled Mend and Cleanse heal.
func _resolve_active(way: String, ability: Dictionary, ctx: Dictionary, result: Dictionary) -> Dictionary:
	var rng := _rng_of(ctx)
	var state := _state_of(ctx)
	if ability.get("heals", false):
		var heal_attr: String = ability.get("attribute", "spirit")
		var amount := _roll(ability.get("dice", "1d6"), _attr(ctx, heal_attr), rng)
		result["heal"] = {"health_restored": amount, "attribute": heal_attr}
	var dice_spec: String = ability.get("dice", "")
	if dice_spec != "" and not ability.get("heals", false):
		var damage_attr: String = ability.get("attribute", "intellect")
		var raw := _roll(dice_spec, _attr(ctx, damage_attr), rng)
		result["damage"] = _pipeline.resolve(raw, _damage_context(ctx, {}), rng)
	var effect: Dictionary = ability.get("effect", {})
	if not effect.is_empty():
		result["effect"] = effect.duplicate(true)
	if ability.get("primes", "") != "":
		var prime := _tags.prime(state, ability.get("primes", ""), _now(ctx), _is_boss(ctx), way)
		state = prime.get("state", state)
		result["prime"] = {"result": prime.get("result", ""), "tag": ability.get("primes", "")}
	result["tag_state"] = state
	var cost: Dictionary = ability.get("cost", {})
	if not cost.is_empty():
		result["cost"] = cost.duplicate(true)
	return result


## Instant abilities: the check decides first (guide §III.31 pillar 1),
## execution second — attack roll, then damage, then control / prime /
## detonate in that order. Control and prime require a connect (hit or
## graze); a miss is a clean miss with no control, no prime, and no tag.
func _resolve_instant(way: String, ability: Dictionary, ctx: Dictionary, result: Dictionary) -> Dictionary:
	var rng := _rng_of(ctx)
	var state := _state_of(ctx)
	var d20 := clampi(CombatTypes.safe_int(ctx, "d20", 1), 1, 20)
	var attr: String = ability.get("attribute", "might")
	var attack: Dictionary = _dice.resolve_attack({
		"attack_bonus": 0,
		"weapon_bonus": 0,
		"attribute_modifier": _attr(ctx, attr),
		"armour_rating": _target(ctx).get("armour_rating", 0),
		"base_damage": 0,
	}, d20)
	result["attack"] = attack

	var raw := 0
	if attack.get("outcome") != CombatTypes.OUTCOME_MISS and ability.get("dice", "") != "":
		raw = _roll(ability.get("dice", ""), _attr(ctx, attr), rng)
		result["damage"] = _pipeline.resolve(raw, _damage_context(ctx, attack), rng)

	var connected: bool = attack.get("outcome") != CombatTypes.OUTCOME_MISS
	var control: Dictionary = ability.get("control", {})
	if connected and not control.is_empty():
		result["control"] = control.duplicate(true)
	if ability.get("aim_ms", 0) > 0:
		result["aim_ms"] = CombatTypes.safe_int(ability, "aim_ms", 0)
	if ability.get("area_m", 0) > 0:
		result["area_m"] = CombatTypes.safe_int(ability, "area_m", 0)

	if connected and ability.get("primes", "") != "":
		var prime := _tags.prime(state, ability.get("primes", ""), _now(ctx), _is_boss(ctx), way)
		state = prime.get("state", state)
		result["prime"] = {"result": prime.get("result", ""), "tag": ability.get("primes", "")}

	if ability.get("detonates", "") != "":
		var detonation := _attempt_detonation(way, ability, ctx, state, attack, raw)
		state = detonation.get("tag_state", state)
		result["detonation"] = detonation.get("detonation", {})

	result["tag_state"] = state
	return result


## One detonation attempt through tag_system.detonate (single source of
## truth for payoff multipliers, per-Way cooldowns and boss scaling). The
## base damage is the ability's raw roll; the payoff applies on top of the
## pipeline layers at the combat loop (step 5).
func _attempt_detonation(way: String, ability: Dictionary, ctx: Dictionary, state: Dictionary, attack: Dictionary, raw: int) -> Dictionary:
	var tag: String = ability.get("detonates", "")
	if attack.get("outcome") == CombatTypes.OUTCOME_MISS:
		return {"tag_state": state, "detonation": {"result": "missed_attack", "payoff_multiplier": 1.0}}
	var owner := _tag_owner(state, tag, _now(ctx))
	var relation_raw = ctx.get("relation", "")
	var relation: String = str(relation_raw) if relation_raw is String else ""
	if relation == "":
		relation = "self" if owner == way else "cross_way"
	var detonation := _tags.detonate(state, tag, way, owner if owner != "" else way, relation, _now(ctx), _is_boss(ctx), raw)
	return {
		"tag_state": detonation.get("state", state),
		"detonation": {
			"result": detonation.get("result", ""),
			"payoff_multiplier": detonation.get("payoff_multiplier", 1.0),
			"payoff_damage": detonation.get("payoff_damage", 0),
			"boss_scale": detonation.get("boss_scale", 1.0),
		},
	}


## The owning Way of a live `tag`, or "" when absent (used to derive the
## detonation relation).
func _tag_owner(state: Dictionary, tag: String, now_ms: int) -> String:
	for entry in state.get("tags", []):
		if not (entry is Dictionary):
			continue
		var entry_dict: Dictionary = entry
		if entry_dict.get("tag") == tag and now_ms < CombatTypes.safe_int(entry_dict, "expires_at", 0):
			return str(entry_dict.get("way", ""))
	return ""


## NdM dice with the attribute bonus; hostile specs clamp to 1..12 dice of
## 2..20 faces (guide §2.6).
func _roll(spec: String, bonus: int, rng: RandomNumberGenerator) -> int:
	var parts := spec.split("d")
	if parts.size() != 2:
		return maxi(0, bonus)
	var count := clampi(parts[0].to_int(), 1, _DICE_COUNT_MAX)
	var faces := clampi(parts[1].to_int(), _DICE_FACES_MIN, _DICE_FACES_MAX)
	var total := maxi(0, bonus)
	for i in count:
		total += rng.randi_range(1, faces)
	return total


func _damage_context(ctx: Dictionary, attack: Dictionary) -> Dictionary:
	var target := _target(ctx)
	return {
		"armour_rating": CombatTypes.safe_int(target, "armour_rating", 0),
		"ward_hp": CombatTypes.safe_int(target, "ward_hp", 0),
		"obscurement_miss_chance": CombatTypes.safe_float(target, "obscurement_miss_chance", 0.0),
		"type_reduction": CombatTypes.safe_float(target, "type_reduction", 0.0),
		"energy_resistance": CombatTypes.safe_int(target, "energy_resistance", 0),
		"graze": attack.get("graze", false),
		"is_critical": attack.get("critical_threat", false),
	}


func _attr(ctx: Dictionary, key: String) -> int:
	return CombatTypes.safe_int(_actor(ctx), key, 0)


func _actor(ctx: Dictionary) -> Dictionary:
	var actor = ctx.get("actor", {})
	return actor if actor is Dictionary else {}


func _target(ctx: Dictionary) -> Dictionary:
	var target = ctx.get("target", {})
	return target if target is Dictionary else {}


func _state_of(ctx: Dictionary) -> Dictionary:
	var state = ctx.get("tag_state", null)
	if state is Dictionary:
		return state
	return _tags.new_state()


func _rng_of(ctx: Dictionary) -> RandomNumberGenerator:
	var rng = ctx.get("rng", null)
	if rng is RandomNumberGenerator:
		return rng
	var fallback := RandomNumberGenerator.new()
	fallback.seed = 0
	return fallback


func _now(ctx: Dictionary) -> int:
	return maxi(0, CombatTypes.safe_int(ctx, "now_ms", 0))


func _is_boss(ctx: Dictionary) -> bool:
	return CombatTypes.safe_bool(ctx, "is_boss", false)
