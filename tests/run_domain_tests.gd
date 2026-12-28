extends SceneTree
## Headless pure-domain test for the greybox App A step 3 combat rules
## (guide §III.34.1-34.4, ticket GB-10..GB-13). Run:
##   godot --headless --script tests/run_domain_tests.gd
## Exit 0 = all checks pass; 1 = any failure. Every check runs (no early
## abort) so one red run lists every missing piece. Modules are reached
## through load(path).new() with dynamic method calls, so this script
## compiles while the implementation files are still absent (TDD red
## phase; repo adaptation of guide §5.6.4: CI is the referee).
## Assertions use the obvious string values the domain constants mirror
## ("lit", "hit", "armour_clang", ...) — no coupling to constant names.
## Determinism: injected d20 values, fixed rng seeds, explicit ms time.

const COMBAT_DICE := "res://scripts/domain/combat_dice.gd"
const DAMAGE_PIPELINE := "res://scripts/domain/damage_pipeline.gd"
const TAG_SYSTEM := "res://scripts/domain/tag_system.gd"

var _failures := 0

func _init() -> void:
	_check_combat_dice()
	_check_damage_pipeline()
	_check_tag_system()
	if _failures > 0:
		push_error("run_domain_tests: %d check(s) failed" % _failures)
		quit(1)
	else:
		print("run_domain_tests: all checks passed")
		quit(0)

func _fail(message: String) -> void:
	_failures += 1
	push_error("run_domain_tests FAIL: %s" % message)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)

func _attack_params(overrides: Dictionary = {}) -> Dictionary:
	var params := {
		"attack_bonus": 0,
		"weapon_bonus": 0,
		"attribute_modifier": 0,
		"armour_rating": 0,
		"threat_range": 20,
		"base_damage": 0,
	}
	for key in overrides:
		params[key] = overrides[key]
	return params

func _pipeline_context(overrides: Dictionary = {}) -> Dictionary:
	var context := {
		"obscurement_miss_chance": 0.0,
		"armour_rating": 0,
		"type_reduction": 0.0,
		"critical_guard": false,
		"critical_guard_roll": 0,
		"critical_guard_threshold": 20,
		"energy_resistance": 0,
		"ward_hp": 0,
		"blindside_bonus": 0,
		"blindside_blocked": false,
		"graze": false,
		"is_critical": false,
		"critical_bonus": 0,
	}
	for key in overrides:
		context[key] = overrides[key]
	return context

func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng

func _check_combat_dice() -> void:
	var script: GDScript = load(COMBAT_DICE)
	if script == null:
		_fail("combat_dice script missing: %s" % COMBAT_DICE)
		return
	var dice = script.new()
	# Natural 1: automatic miss, never silent (guide line 724).
	var nat1: Dictionary = dice.resolve_attack(_attack_params(), 1)
	_expect(nat1.get("outcome") == "miss", "natural 1 must be a miss (got %s)" % nat1.get("outcome"))
	_expect(nat1.get("feedback_reason") == "armour_clang", "natural 1 feedback must be armour_clang (got %s)" % nat1.get("feedback_reason"))
	# Natural 20: hit plus a critical threat.
	var nat20: Dictionary = dice.resolve_attack(_attack_params(), 20)
	_expect(nat20.get("outcome") == "hit", "natural 20 must be a hit (got %s)" % nat20.get("outcome"))
	_expect(nat20.get("critical_threat") == true, "natural 20 must carry a critical threat")
	# Natural 20 is an automatic hit even against impossible armour
	# (guide line 723; AC1) — it must never degrade to graze or miss.
	var nat20_hard: Dictionary = dice.resolve_attack(_attack_params({"armour_rating": 25}), 20)
	_expect(nat20_hard.get("outcome") == "hit", "natural 20 vs armour 25 must still be an automatic hit (got %s)" % nat20_hard.get("outcome"))
	_expect(nat20_hard.get("critical_threat") == true, "natural 20 vs armour 25 must carry a critical threat")
	# Confirmation roll against armour: success, failure, natural-1 failure.
	var confirm_ok: Dictionary = dice.confirm_critical(_attack_params({"armour_rating": 10}), 15)
	_expect(confirm_ok.get("confirmed") == true, "confirmation total 15 vs armour 10 must confirm")
	var confirm_low: Dictionary = dice.confirm_critical(_attack_params({"armour_rating": 18}), 5)
	_expect(confirm_low.get("confirmed") == false, "confirmation total 5 vs armour 18 must fail")
	var confirm_nat1: Dictionary = dice.confirm_critical(_attack_params({"armour_rating": 0}), 1)
	_expect(confirm_nat1.get("confirmed") == false, "natural 1 on confirmation must fail even vs armour 0")
	# Custom threat range: 19-20 weapons threaten on 19.
	var threat19: Dictionary = dice.resolve_attack(_attack_params({"threat_range": 19}), 19)
	_expect(threat19.get("critical_threat") == true, "d20 19 with threat_range 19 must be a critical threat")
	# Graze band edges: margin 0 hit, 1-4 graze, 5+ miss (guide line 725).
	var hit_edge: Dictionary = dice.resolve_attack(_attack_params({"armour_rating": 10}), 10)
	_expect(hit_edge.get("outcome") == "hit", "margin 0 must be a hit (got %s)" % hit_edge.get("outcome"))
	var graze1: Dictionary = dice.resolve_attack(_attack_params({"armour_rating": 10}), 9)
	_expect(graze1.get("outcome") == "graze", "margin -1 must be a graze (got %s)" % graze1.get("outcome"))
	_expect(graze1.get("feedback_reason") == "graze_spark", "graze feedback must be graze_spark")
	var graze4: Dictionary = dice.resolve_attack(_attack_params({"armour_rating": 10}), 6)
	_expect(graze4.get("outcome") == "graze", "margin -4 must be a graze (got %s)" % graze4.get("outcome"))
	var miss5: Dictionary = dice.resolve_attack(_attack_params({"armour_rating": 10}), 5)
	_expect(miss5.get("outcome") == "miss", "margin -5 must be a miss (got %s)" % miss5.get("outcome"))
	# Bonuses stack into the total.
	var stacked: Dictionary = dice.resolve_attack(_attack_params({"attack_bonus": 2, "weapon_bonus": 1, "attribute_modifier": 3, "armour_rating": 10}), 4)
	_expect(stacked.get("outcome") == "hit", "2+1+3+4=10 vs armour 10 must hit (got %s)" % stacked.get("outcome"))
	# Graze carries base damage only, never a critical.
	var graze_base: Dictionary = dice.resolve_attack(_attack_params({"armour_rating": 10, "base_damage": 7}), 8)
	_expect(graze_base.get("outcome") == "graze", "margin -2 must be a graze")
	_expect(graze_base.get("base_damage") == 7, "graze must carry the weapon base damage")
	_expect(graze_base.get("critical_threat") == false, "a graze can never be a critical threat")
	# Hostile d20 values are clamped, never propagated.
	var hostile_high: Dictionary = dice.resolve_attack(_attack_params(), 999)
	_expect(hostile_high.get("outcome") == "hit", "d20 999 must clamp to 20 (got %s)" % hostile_high.get("outcome"))
	var hostile_low: Dictionary = dice.resolve_attack(_attack_params({"armour_rating": 50}), -5)
	_expect(hostile_low.get("outcome") == "miss", "d20 -5 must clamp to 1 (natural 1 miss)")

func _check_damage_pipeline() -> void:
	var script: GDScript = load(DAMAGE_PIPELINE)
	if script == null:
		_fail("damage_pipeline script missing: %s" % DAMAGE_PIPELINE)
		return
	var pipeline = script.new()
	# Plain hit: armour subtracts, layers recorded.
	var plain: Dictionary = pipeline.resolve(10, _pipeline_context({"armour_rating": 3}), _rng(1))
	_expect(plain.get("health_damage") == 7, "10 - armour 3 must leave 7 (got %s)" % plain.get("health_damage"))
	_expect((plain.get("layers_applied") as Array).has("armour_rating"), "layers must record armour_rating")
	# Layer order: armour before type reduction before energy before ward.
	var ordered: Dictionary = pipeline.resolve(20, _pipeline_context({"armour_rating": 2, "type_reduction": 0.5, "energy_resistance": 1, "ward_hp": 3}), _rng(2))
	var layers: Array = ordered.get("layers_applied")
	_expect(layers.find("armour_rating") < layers.find("type_reduction"), "armour must apply before type reduction")
	_expect(layers.find("type_reduction") < layers.find("energy_resistance"), "type reduction must apply before energy resistance")
	_expect(layers.find("energy_resistance") < layers.find("ward"), "energy resistance must apply before ward")
	# 20 - 2 = 18; halved = 9; - 1 = 8; ward 3 absorbs -> 5 health.
	_expect(ordered.get("ward_damage") == 3, "ward must absorb 3 (got %s)" % ordered.get("ward_damage"))
	_expect(ordered.get("health_damage") == 5, "final health damage must be 5 (got %s)" % ordered.get("health_damage"))
	# Ward absorbs before health; health damage never negative.
	var ward_only: Dictionary = pipeline.resolve(4, _pipeline_context({"ward_hp": 10}), _rng(3))
	_expect(ward_only.get("ward_damage") == 4, "ward must absorb all 4 (got %s)" % ward_only.get("ward_damage"))
	_expect(ward_only.get("health_damage") == 0, "health damage must be 0 when ward covers it")
	# Obscurement miss chance: chance 1.0 always misses, never silent.
	var obscured: Dictionary = pipeline.resolve(10, _pipeline_context({"obscurement_miss_chance": 1.0}), _rng(4))
	_expect(obscured.get("outcome") == "miss", "obscurement chance 1.0 must miss (got %s)" % obscured.get("outcome"))
	_expect(obscured.get("feedback_reason") == "obscurement_shimmer", "obscurement miss must shimmer (got %s)" % obscured.get("feedback_reason"))
	_expect(obscured.get("health_damage") == 0, "obscured hit must deal no damage")
	var clear_hit: Dictionary = pipeline.resolve(10, _pipeline_context({"obscurement_miss_chance": 0.0}), _rng(5))
	_expect(clear_hit.get("health_damage") == 10, "obscurement chance 0.0 must not miss")
	# Critical guard negates critical AND blindside bonus; saved guard on
	# bonus-only damage fully blocks (guide line 726).
	var guarded: Dictionary = pipeline.resolve(0, _pipeline_context({"critical_guard": true, "is_critical": true, "critical_bonus": 5, "blindside_bonus": 5, "critical_guard_roll": 20, "critical_guard_threshold": 20}), _rng(6))
	_expect(guarded.get("blocked") == true, "a saved critical guard must fully block bonus damage (got %s)" % guarded.get("blocked"))
	_expect(guarded.get("feedback_reason") == "critical_guard_thud", "guard block must thud (got %s)" % guarded.get("feedback_reason"))
	_expect(guarded.get("outcome") == "hit", "a guard block is resolved, not missed: outcome stays hit (got %s)" % guarded.get("outcome"))
	var guard_fail: Dictionary = pipeline.resolve(5, _pipeline_context({"critical_guard": true, "is_critical": true, "critical_bonus": 5, "critical_guard_roll": 5, "critical_guard_threshold": 20}), _rng(7))
	_expect(guard_fail.get("health_damage") == 10, "a failed guard roll keeps critical bonus: 5+5=10 (got %s)" % guard_fail.get("health_damage"))
	# Blindside blocked by construct/ooze/guard/boss-immunity flags (line 735).
	var blind_blocked: Dictionary = pipeline.resolve(10, _pipeline_context({"blindside_bonus": 5, "blindside_blocked": true}), _rng(8))
	_expect(blind_blocked.get("health_damage") == 10, "blocked blindside must not add damage (got %s)" % blind_blocked.get("health_damage"))
	var blind_ok: Dictionary = pipeline.resolve(10, _pipeline_context({"blindside_bonus": 5, "blindside_blocked": false}), _rng(9))
	_expect(blind_ok.get("health_damage") == 15, "unblocked blindside adds 5 (got %s)" % blind_ok.get("health_damage"))
	# Graze contract: critical and blindside bonuses refused (line 725).
	var grazed: Dictionary = pipeline.resolve(6, _pipeline_context({"graze": true, "is_critical": true, "critical_bonus": 10, "blindside_bonus": 10}), _rng(10))
	_expect(grazed.get("health_damage") == 6, "graze input must carry base damage only (got %s)" % grazed.get("health_damage"))
	# Energy resistance and type reduction.
	var resistant: Dictionary = pipeline.resolve(10, _pipeline_context({"energy_resistance": 3}), _rng(11))
	_expect(resistant.get("health_damage") == 7, "energy resistance 3 must subtract flat (got %s)" % resistant.get("health_damage"))
	var reduced: Dictionary = pipeline.resolve(10, _pipeline_context({"type_reduction": 0.5}), _rng(12))
	_expect(reduced.get("health_damage") == 5, "type reduction 0.5 must halve (got %s)" % reduced.get("health_damage"))
	# Never crash: negative and hostile inputs clamp to safe values.
	var negative: Dictionary = pipeline.resolve(-5, {}, _rng(13))
	_expect(negative.get("health_damage") == 0, "negative raw damage must clamp to 0 (got %s)" % negative.get("health_damage"))
	var hostile_ctx: Dictionary = pipeline.resolve(10, {"armour_rating": "not-a-number", "ward_hp": null}, _rng(14))
	_expect(hostile_ctx.get("health_damage") == 10, "hostile context keys must fall back to defaults (got %s)" % hostile_ctx.get("health_damage"))
	# Non-finite context values fall back to defaults, never propagate
	# (spec in-scope item 3; guide §2.6 never-crash).
	var nan_reduction: Dictionary = pipeline.resolve(10, {"type_reduction": NAN}, _rng(15))
	_expect(nan_reduction.get("health_damage") == 10, "NaN type reduction must fall back to 0 (no NaN damage; got %s)" % nan_reduction.get("health_damage"))
	var inf_reduction: Dictionary = pipeline.resolve(10, {"type_reduction": INF}, _rng(16))
	_expect(inf_reduction.get("health_damage") == 10, "infinite type reduction must fall back to 0 (got %s)" % inf_reduction.get("health_damage"))
	var inf_obscure: Dictionary = pipeline.resolve(10, {"obscurement_miss_chance": INF}, _rng(17))
	_expect(inf_obscure.get("health_damage") == 10, "infinite obscurement must fall back to no miss (got %s)" % inf_obscure.get("health_damage"))
	var nan_armour: Dictionary = pipeline.resolve(10, {"armour_rating": NAN}, _rng(18))
	_expect(nan_armour.get("health_damage") == 10, "NaN armour rating must fall back to 0 (got %s)" % nan_armour.get("health_damage"))
	_expect((nan_armour.get("layers_applied") as Array).is_empty(), "NaN armour must not record a layer")

func _check_tag_system() -> void:
	var script: GDScript = load(TAG_SYSTEM)
	if script == null:
		_fail("tag_system script missing: %s" % TAG_SYSTEM)
		return
	var tags = script.new()
	var empty: Dictionary = tags.new_state()
	# Prime: new tag, refresh (no stacking), max 3, boss duration.
	var p1: Dictionary = tags.prime(empty, "lit", 0, false, "doorward")
	_expect(p1.get("result") == "prime_new", "first prime must be prime_new (got %s)" % p1.get("result"))
	var state1: Dictionary = p1.get("state")
	_expect((state1.get("tags") as Array).size() == 1, "prime_new must add one tag")
	var p2: Dictionary = tags.prime(state1, "lit", 1000, false, "doorward")
	_expect(p2.get("result") == "prime_refresh", "same tag must refresh (got %s)" % p2.get("result"))
	_expect(((p2.get("state") as Dictionary).get("tags") as Array).size() == 1, "refresh must not stack (still 1 tag)")
	var p3: Dictionary = tags.prime(p2.get("state"), "snared", 2000, false, "doorward")
	var p4: Dictionary = tags.prime(p3.get("state"), "cracked", 3000, false, "doorward")
	var p5: Dictionary = tags.prime(p4.get("state"), "exposed", 4000, false, "doorward")
	_expect(p5.get("result") == "rejected_full", "4th distinct tag must be rejected_full (got %s)" % p5.get("result"))
	# Expiry: 8 s standard, 5 s boss (guide line 764).
	var boss_state: Dictionary = tags.prime(tags.new_state(), "lit", 0, true, "doorward").get("state")
	var boss_entry: Dictionary = (boss_state.get("tags") as Array)[0]
	_expect(boss_entry.get("expires_at") == 5000, "boss tag must expire at 5000 ms (got %s)" % boss_entry.get("expires_at"))
	var std_state: Dictionary = tags.prime(tags.new_state(), "lit", 0, false, "doorward").get("state")
	var std_entry: Dictionary = (std_state.get("tags") as Array)[0]
	_expect(std_entry.get("expires_at") == 8000, "standard tag must expire at 8000 ms (got %s)" % std_entry.get("expires_at"))
	var ticked: Dictionary = tags.tick(std_state, 8000)
	_expect(((ticked as Dictionary).get("tags") as Array).is_empty(), "tag must expire exactly at expires_at")
	var kept: Dictionary = tags.tick(std_state, 7999)
	_expect(((kept as Dictionary).get("tags") as Array).size() == 1, "tag must survive one ms before expiry")
	# All six tag kinds prime (AC3; guide line 758).
	var kinds := ["soaked", "lit", "cracked", "exposed", "resonant", "snared"]
	for kind in kinds:
		var primed_kind: Dictionary = tags.prime(tags.new_state(), kind, 0, false, "doorward")
		_expect(primed_kind.get("result") == "prime_new", "tag kind '%s' must prime (got %s)" % [kind, primed_kind.get("result")])
	# Same-Way chain is not a detonation (guide line 763).
	var primed: Dictionary = tags.prime(tags.new_state(), "lit", 0, false, "doorward").get("state")
	var same_way: Dictionary = tags.detonate(primed, "lit", "doorward", "doorward", "self", 1000, false, 0)
	_expect(same_way.get("result") == "not_a_detonation", "same-Way chain must not detonate (got %s)" % same_way.get("result"))
	_expect((((same_way.get("state") as Dictionary).get("tags")) as Array).size() == 1, "non-detonation must not consume the tag")
	# Payoffs: self 1.20, companion 1.35, cross-Way 1.50 (lines 760-762).
	var d_self: Dictionary = tags.detonate(primed, "lit", "lanternwright", "doorward", "self", 1000, false, 10)
	_expect(d_self.get("result") == "detonated", "different-Way detonation must fire (got %s)" % d_self.get("result"))
	_expect(is_equal_approx(d_self.get("payoff_multiplier"), 1.2), "self payoff must be 1.20 (got %s)" % d_self.get("payoff_multiplier"))
	_expect(d_self.get("payoff_damage") == 12, "base 10 x 1.20 must be 12 (got %s)" % d_self.get("payoff_damage"))
	var d_comp: Dictionary = tags.detonate(primed, "lit", "lanternwright", "doorward", "companion", 1000, false, 10)
	_expect(is_equal_approx(d_comp.get("payoff_multiplier"), 1.35), "companion payoff must be 1.35 (got %s)" % d_comp.get("payoff_multiplier"))
	_expect(d_comp.get("payoff_damage") == 13, "base 10 x 1.35 must floor to 13 (got %s)" % d_comp.get("payoff_damage"))
	var d_cross: Dictionary = tags.detonate(primed, "lit", "vaultshot", "doorward", "cross_way", 1000, false, 10)
	_expect(is_equal_approx(d_cross.get("payoff_multiplier"), 1.5), "cross-Way payoff must be 1.50 (got %s)" % d_cross.get("payoff_multiplier"))
	# One detonation consumes exactly one tag (line 764).
	var two_tags: Dictionary = tags.prime(tags.prime(tags.new_state(), "lit", 0, false, "doorward").get("state"), "snared", 0, false, "doorward").get("state")
	var consumed: Dictionary = tags.detonate(two_tags, "lit", "lanternwright", "doorward", "self", 1000, false, 0)
	_expect((((consumed.get("state") as Dictionary).get("tags")) as Array).size() == 1, "detonation must consume exactly one tag")
	# Missed detonator: cooldown starts, tags remain (line 765).
	var missed: Dictionary = tags.detonate(primed, "snared", "lanternwright", "doorward", "self", 1000, false, 0)
	_expect(missed.get("result") == "missed_cooldown", "wrong tag must be a missed detonator (got %s)" % missed.get("result"))
	_expect((((missed.get("state") as Dictionary).get("tags")) as Array).size() == 1, "missed detonator must leave tags intact")
	var empty_miss: Dictionary = tags.detonate(tags.new_state(), "lit", "lanternwright", "doorward", "self", 0, false, 0)
	_expect(empty_miss.get("result") == "no_active_tags", "empty state must be no_active_tags (got %s)" % empty_miss.get("result"))
	# Cooldown: 6 s per detonating Way; rejected inside, allowed at the edge.
	var rejected: Dictionary = tags.detonate(missed.get("state"), "lit", "lanternwright", "doorward", "self", 6999, false, 0)
	_expect(rejected.get("result") == "rejected_cooldown", "detonation 5999 ms into the Way cooldown must be rejected (got %s)" % rejected.get("result"))
	var allowed: Dictionary = tags.detonate(missed.get("state"), "lit", "lanternwright", "doorward", "self", 7000, false, 0)
	_expect(allowed.get("result") == "detonated", "detonation 6000 ms into the Way cooldown must fire (got %s)" % allowed.get("result"))
	# Boss diminishing payoff: 100/80/60 % within a 10 s sliding window
	# (line 766); distinct Ways keep the per-Way cooldown legal.
	var b1: Dictionary = tags.detonate(tags.prime(tags.new_state(), "lit", 0, true, "doorward").get("state"), "lit", "lanternwright", "doorward", "self", 0, true, 10)
	_expect(is_equal_approx(b1.get("boss_scale"), 1.0), "first boss detonation scale must be 1.0 (got %s)" % b1.get("boss_scale"))
	var b2: Dictionary = tags.detonate(tags.prime(b1.get("state"), "lit", 1000, true, "doorward").get("state"), "lit", "vaultshot", "doorward", "self", 1000, true, 10)
	_expect(is_equal_approx(b2.get("boss_scale"), 0.8), "second boss detonation within 10 s must scale 0.8 (got %s)" % b2.get("boss_scale"))
	var b3: Dictionary = tags.detonate(tags.prime(b2.get("state"), "lit", 2000, true, "doorward").get("state"), "lit", "lanternwright", "doorward", "self", 6000, true, 10)
	_expect(is_equal_approx(b3.get("boss_scale"), 0.6), "third boss detonation within 10 s must scale 0.6 (got %s)" % b3.get("boss_scale"))
	var b4: Dictionary = tags.detonate(tags.prime(b3.get("state"), "lit", 6000, true, "doorward").get("state"), "lit", "vaultshot", "doorward", "self", 7000, true, 10)
	_expect(is_equal_approx(b4.get("boss_scale"), 0.6), "fourth boss detonation must clamp at 0.6 (got %s)" % b4.get("boss_scale"))
	# Boss conversion mapping (line 767).
	var conv_snared: Dictionary = tags.detonate(tags.prime(tags.new_state(), "snared", 0, true, "doorward").get("state"), "snared", "lanternwright", "doorward", "self", 0, true, 0)
	_expect(conv_snared.get("converted_effect") == "slow", "boss Snared must convert to slow (got %s)" % conv_snared.get("converted_effect"))
	var conv_resonant: Dictionary = tags.detonate(tags.prime(tags.new_state(), "resonant", 0, true, "doorward").get("state"), "resonant", "lanternwright", "doorward", "self", 0, true, 0)
	_expect(conv_resonant.get("converted_effect") == "break", "boss Resonant must convert to Break (got %s)" % conv_resonant.get("converted_effect"))
	var conv_lit: Dictionary = tags.detonate(tags.prime(tags.new_state(), "lit", 0, true, "doorward").get("state"), "lit", "lanternwright", "doorward", "self", 0, true, 0)
	_expect(conv_lit.get("converted_effect") == "damage_reduction", "boss Lit must convert to damage reduction (got %s)" % conv_lit.get("converted_effect"))
	var conv_exposed: Dictionary = tags.detonate(tags.prime(tags.new_state(), "exposed", 0, true, "doorward").get("state"), "exposed", "lanternwright", "doorward", "self", 0, true, 0)
	_expect(conv_exposed.get("converted_effect") == "weak_point", "boss Exposed must convert to weak point (got %s)" % conv_exposed.get("converted_effect"))
	var no_conv: Dictionary = tags.detonate(tags.prime(tags.new_state(), "lit", 0, false, "doorward").get("state"), "lit", "lanternwright", "doorward", "self", 0, false, 0)
	_expect(no_conv.get("converted_effect") == null, "non-boss detonation must not convert (got %s)" % no_conv.get("converted_effect"))
	# Hostile inputs never crash: unknown tag, negative time, bad source.
	var hostile_prime: Dictionary = tags.prime(tags.new_state(), "not-a-tag", 0, false, "doorward")
	_expect(hostile_prime.get("result") == "rejected_unknown", "unknown tag must be rejected_unknown (got %s)" % hostile_prime.get("result"))
	var hostile_det: Dictionary = tags.detonate(primed, "not-a-tag", "lanternwright", "doorward", "self", 1000, false, 0)
	_expect(hostile_det.get("result") == "missed_cooldown", "unknown tag detonation must be a missed detonator (got %s)" % hostile_det.get("result"))
	var negative_time: Dictionary = tags.prime(tags.new_state(), "lit", -5000, false, "doorward")
	_expect(negative_time.get("result") == "prime_new", "negative time must still prime (got %s)" % negative_time.get("result"))
