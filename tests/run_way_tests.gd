extends SceneTree
## Headless pure-domain test for the greybox App A step 4 Way kits
## (guide §III.33/§III.34.4, spec docs/specs/greybox-step-4-way-kits.md,
## ticket GB-15..GB-18). Run:
##   godot --headless --script tests/run_way_tests.gd
## Exit 0 = all checks pass; 1 = any failure. Every check runs (no early
## abort) so one red run lists every missing piece. Modules are reached
## through load(path) with dynamic calls, so this script compiles while the
## implementation files are still absent (TDD red phase; repo adaptation of
## guide §5.6.4: CI is the referee). Determinism: injected d20 values, fixed
## rng seeds, explicit ms time.

const WAY_KITS := "res://scripts/domain/way_kits.gd"
const WAY_TREE := "res://scripts/domain/way_tree.gd"
const TAG_SYSTEM := "res://scripts/domain/tag_system.gd"

const WAYS := ["doorward", "lanternwright", "vaultshot"]
const KINDS := ["instant", "active", "passive"]

var _failures := 0

func _init() -> void:
	_check_way_kits()
	_check_way_tree()
	_check_ability_resolution()
	if _failures > 0:
		push_error("run_way_tests: %d check(s) failed" % _failures)
		quit(1)
	else:
		print("run_way_tests: all checks passed")
		quit(0)

func _fail(message: String) -> void:
	_failures += 1
	push_error("run_way_tests FAIL: %s" % message)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)

func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng

func _actor(overrides: Dictionary = {}) -> Dictionary:
	var actor := {
		"might": 0, "agility": 0, "vitality": 0,
		"intellect": 0, "spirit": 0, "presence": 0,
	}
	for key in overrides:
		actor[key] = overrides[key]
	return actor

func _resolve_context(overrides: Dictionary = {}) -> Dictionary:
	var ctx := {
		"actor": _actor(),
		"target": {"armour_rating": 0, "ward_hp": 0, "obscurement_miss_chance": 0.0, "type_reduction": 0.0, "energy_resistance": 0},
		"tag_state": null,
		"now_ms": 0,
		"is_boss": false,
		"d20": 20,
		"rng": _rng(1),
		"relation": "self",
	}
	for key in overrides:
		ctx[key] = overrides[key]
	return ctx

func _check_way_kits() -> void:
	# GB-15 / AC1: roster, kit table, level gates.
	var script: GDScript = load(WAY_KITS)
	if script == null:
		_fail("way_kits script missing: %s" % WAY_KITS)
		return
	var kits = script.new()
	for way in WAYS:
		_expect(kits.is_known_way(way), "roster must know '%s'" % way)
		var kit: Dictionary = kits.kit_for(way)
		_expect(not kit.is_empty(), "kit_for('%s') must return a kit" % way)
		var abilities: Array = kit.get("abilities", [])
		_expect(abilities.size() == 6, "'%s' must list exactly 6 abilities (got %d)" % [way, abilities.size()])
		_expect(kit.has("attributes") and not (kit.get("attributes") as Dictionary).is_empty(), "'%s' kit must declare attribute lean" % way)
		_expect(kit.has("resources") and not (kit.get("resources") as Dictionary).is_empty(), "'%s' kit must declare resource bases" % way)
		for level in range(1, 7):
			var ability: Dictionary = kits.ability_for(way, level)
			_expect(not ability.is_empty(), "ability_for('%s', %d) must resolve" % [way, level])
			_expect(KINDS.has(ability.get("kind", "")), "'%s' L%d kind must be instant/active/passive (got %s)" % [way, level, ability.get("kind")])
			_expect(ability.get("cooldown_ms", -1) >= 0, "'%s' L%d must declare a non-negative cooldown" % [way, level])
	# Unknown Way and out-of-range levels are rejected, never propagated.
	_expect(kits.is_known_way("mason") == false, "unknown Way must be rejected")
	_expect(kits.is_known_way("") == false, "empty Way must be rejected")
	_expect(kits.kit_for("mason").is_empty(), "kit_for unknown Way must return empty")
	_expect(kits.ability_for("mason", 1).is_empty(), "ability_for unknown Way must return empty")
	_expect(kits.ability_for("doorward", 0).is_empty(), "level 0 must be rejected")
	_expect(kits.ability_for("doorward", 7).is_empty(), "level 7 must be rejected")
	# Spot-check the spec table's primes/detonations.
	var haul: Dictionary = kits.ability_for("doorward", 2)
	_expect(haul.get("primes") == "cracked", "Chain Haul must prime Cracked (got %s)" % haul.get("primes"))
	var slam: Dictionary = kits.ability_for("doorward", 6)
	_expect(slam.get("detonates") == "resonant", "Bulwark Slam must detonate Resonant (got %s)" % slam.get("detonates"))
	var lance: Dictionary = kits.ability_for("lanternwright", 1)
	_expect(lance.get("primes") == "lit", "Light Lance must prime Lit (got %s)" % lance.get("primes"))
	var verdict: Dictionary = kits.ability_for("lanternwright", 6)
	_expect(verdict.get("detonates") == "exposed", "Radiant Verdict must detonate Exposed (got %s)" % verdict.get("detonates"))
	var bolt: Dictionary = kits.ability_for("vaultshot", 1)
	_expect(bolt.get("primes") == "cracked", "Manual-aim Bolt must prime Cracked (got %s)" % bolt.get("primes"))
	var volley: Dictionary = kits.ability_for("vaultshot", 6)
	_expect(volley.get("detonates") == "soaked", "Tidal Volley must detonate Soaked (got %s)" % volley.get("detonates"))
	# Doorward leans Might/Vitality, Lanternwright Intellect/Spirit, Vaultshot Agility.
	var door_attrs: Dictionary = (kits.kit_for("doorward") as Dictionary).get("attributes")
	_expect(door_attrs.get("lean", []).has("might"), "Doorward must lean Might")
	_expect(door_attrs.get("lean", []).has("vitality"), "Doorward must lean Vitality")
	var lantern_attrs: Dictionary = (kits.kit_for("lanternwright") as Dictionary).get("attributes")
	_expect(lantern_attrs.get("lean", []).has("intellect"), "Lanternwright must lean Intellect")
	_expect(lantern_attrs.get("lean", []).has("spirit"), "Lanternwright must lean Spirit")
	var vault_attrs: Dictionary = (kits.kit_for("vaultshot") as Dictionary).get("attributes")
	_expect(vault_attrs.get("lean", []).has("agility"), "Vaultshot must lean Agility")

func _check_way_tree() -> void:
	# GB-16 / AC2: node costs 1-3, spend ledger, mastery, prestige, respec.
	var script: GDScript = load(WAY_TREE)
	if script == null:
		_fail("way_tree script missing: %s" % WAY_TREE)
		return
	var tree = script.new()
	# Every declared node costs 1-3 action points and declares a modification.
	for way in WAYS:
		var nodes: Dictionary = tree.nodes_for(way)
		_expect(not nodes.is_empty(), "nodes_for('%s') must return the prototype tree" % way)
		for branch in ["offence", "defence", "utility"]:
			var branch_nodes: Array = nodes.get(branch, [])
			_expect(branch_nodes.size() == 3, "'%s' %s branch must hold 3 nodes (got %d)" % [way, branch, branch_nodes.size()])
			var total := 0
			for node in branch_nodes:
				var cost: int = tree.node_cost(node)
				_expect(cost >= 1 and cost <= 3, "'%s' %s node cost must be 1-3 (got %d)" % [way, branch, cost])
				_expect(not (node.get("modifies", {}) as Dictionary).is_empty(), "'%s' %s node must declare what it modifies" % [way, branch])
				total += cost
			_expect(total == 6, "'%s' %s full branch must sum to exactly 6 AP (got %d)" % [way, branch, total])
	# Ledger basics and rejection paths.
	var ledger: Dictionary = tree.new_ledger("doorward")
	_expect(not ledger.is_empty(), "new_ledger('doorward') must return a ledger")
	_expect(ledger.get("ap_spent", -1) == 0, "fresh ledger must have spent 0 AP")
	_expect(tree.new_ledger("mason").is_empty(), "unknown Way must not yield a ledger")
	var nodes: Dictionary = tree.nodes_for("doorward")
	var off: Array = nodes.get("offence")
	var spend1: Dictionary = tree.spend(ledger, off[0], 24)
	_expect(spend1.get("result") == "spent", "first node must be spendable (got %s)" % spend1.get("result"))
	ledger = spend1.get("ledger")
	# Duplicate purchase is rejected.
	var dup: Dictionary = tree.spend(ledger, off[0], 24)
	_expect(dup.get("result") != "spent", "duplicate node purchase must be rejected (got %s)" % dup.get("result"))
	# Insufficient AP is rejected and leaves the ledger unchanged.
	var broke: Dictionary = tree.spend(ledger, off[1], 0)
	_expect(broke.get("result") == "rejected_insufficient_ap", "0 AP must reject the spend (got %s)" % broke.get("result"))
	# Unknown node and duplicate node are rejected.
	var unknown: Dictionary = tree.spend(ledger, {"id": "ghost", "cost": 1}, 24)
	_expect(unknown.get("result") == "rejected_unknown_node", "unknown node must be rejected (got %s)" % unknown.get("result"))
	# Review round 1: the tree, not the caller, is the price authority —
	# declared costs are ignored; the canonical cost is used. A node already
	# spent is rejected as duplicate regardless of the declared cost.
	var free: Dictionary = tree.spend(ledger, {"id": "doorward.offence.0", "cost": 0}, 24)
	_expect(free.get("result") == "rejected_duplicate", "already-spent node with forged cost must be rejected as duplicate (got %s)" % free.get("result"))
	var greedy: Dictionary = tree.spend(ledger, {"id": "doorward.offence.0", "cost": 4}, 24)
	_expect(greedy.get("result") == "rejected_duplicate", "already-spent node with inflated cost must be rejected as duplicate (got %s)" % greedy.get("result"))
	# Review round 1: forged costs are ignored; canonical cost is used.
	# Spending off[2] with a forged cost of 1 succeeds at the canonical price.
	var off2: Dictionary = off[2] if off.size() > 2 and off[2] is Dictionary else {}
	var ap_before: int = ledger.get("ap_spent", -1)
	var forged: Dictionary = tree.spend(ledger, {"id": off2.get("id", ""), "cost": 1}, 24)
	_expect(forged.get("result") == "spent", "forged cost must be ignored; spend at canonical price (got %s)" % forged.get("result"))
	var forged_ledger: Dictionary = forged.get("ledger") if forged.get("ledger") is Dictionary else {}
	var canonical_cost := 0
	if off2.get("id") != null:
		canonical_cost = tree.node_cost(off2)
	_expect(forged_ledger.get("ap_spent", -1) == ap_before + canonical_cost, "forged spend must use canonical cost (%d), not declared cost (1)" % canonical_cost)
	# Full branch: 6 AP in offence flags branch mastery (guide line 715).
	var off1: Dictionary = off[1] if off.size() > 1 and off[1] is Dictionary else {}
	var step1: Dictionary = tree.spend(ledger, off1, 24)
	var ledger_after_off1: Dictionary = step1.get("ledger") if step1.get("ledger") is Dictionary else ledger
	var full_branch: Dictionary = tree.spend(ledger_after_off1, off2, 24)
	ledger = full_branch.get("ledger") if full_branch.get("ledger") is Dictionary else ledger_after_off1
	_expect(full_branch.get("result") == "spent", "branch nodes 2-3 must be spendable")
	_expect(tree.has_branch_mastery(ledger, "offence"), "6 AP in offence must flag branch mastery")
	_expect(tree.has_branch_mastery(ledger, "defence") == false, "untouched branch must not be mastered")
	# 8 AP in the Way flags prestige tier I (guide line 715).
	var defn: Array = nodes.get("defence") if nodes.get("defence") is Array else []
	var def0: Dictionary = defn[0] if defn.size() > 0 and defn[0] is Dictionary else {}
	var def_spend: Dictionary = tree.spend(ledger, def0, 24)
	ledger = def_spend.get("ledger") if def_spend.get("ledger") is Dictionary else ledger
	_expect(tree.prestige_tier_i(ledger) == false, "7 AP in the Way must not flag prestige tier I")
	var util: Array = (nodes.get("utility") as Array)
	ledger = (tree.spend(ledger, util[0], 24).get("ledger"))
	_expect(ledger.get("ap_spent", 0) == 8, "ledger must record 8 AP spent (got %s)" % ledger.get("ap_spent"))
	_expect(tree.prestige_tier_i(ledger), "8 AP in the Way must flag prestige tier I")
	# Respec refunds everything, prototype free (guide line 716).
	var refunded: Dictionary = tree.respec(ledger)
	_expect(refunded.get("ap_spent", -1) == 0, "respec must refund all AP")
	_expect(((refunded.get("nodes") as Array)).is_empty(), "respec must clear bought nodes")
	_expect(tree.has_branch_mastery(refunded, "offence") == false, "respec must clear branch mastery")

func _check_ability_resolution() -> void:
	# GB-17 / AC3: resolve against the step-3 combat maths.
	var script: GDScript = load(WAY_KITS)
	if script == null:
		_fail("way_kits script missing: %s" % WAY_KITS)
		return
	var tags_script: GDScript = load(TAG_SYSTEM)
	if tags_script == null:
		_fail("tag_system script missing: %s" % TAG_SYSTEM)
		return
	var kits = script.new()
	var tags = tags_script.new()
	# Doorward L2 Chain Haul primes Cracked on a fresh state (d20 20 = auto hit).
	var haul_ctx: Dictionary = _resolve_context({"actor": _actor({"might": 4}), "tag_state": tags.new_state(), "now_ms": 1000, "d20": 20, "rng": _rng(21)})
	var haul: Dictionary = kits.resolve("doorward", 2, haul_ctx)
	_expect(haul.get("error", "") == "", "Chain Haul must resolve without error (got %s)" % haul.get("error"))
	var haul_attack: Dictionary = haul.get("attack", {})
	_expect(haul_attack.get("outcome") == "hit", "Chain Haul at d20 20 must hit (got %s)" % haul_attack.get("outcome"))
	var haul_state: Dictionary = (haul.get("tag_state") as Dictionary)
	_expect(((haul_state.get("tags") as Array).size()) == 1, "primed Cracked must leave exactly one tag")
	_expect(((haul_state.get("tags") as Array)[0] as Dictionary).get("tag") == "cracked", "Chain Haul must leave a Cracked tag (got %s)" % ((haul_state.get("tags") as Array)[0] as Dictionary).get("tag"))
	# Damage band: 2d4 (2-8) + Might 4 vs armour 0.
	var haul_damage: Dictionary = haul.get("damage", {})
	var dealt: int = haul_damage.get("health_damage", -1)
	_expect(dealt >= 6 and dealt <= 12, "2d4+4 vs armour 0 must land in 6..12 (got %d)" % dealt)
	# Doorward L6 detonates a Resonant tag primed by another Way: self payoff 1.2.
	var resonant_state: Dictionary = (tags.prime(tags.new_state(), "resonant", 0, false, "trapwise") as Dictionary).get("state")
	var slam_ctx: Dictionary = _resolve_context({"actor": _actor({"might": 3}), "tag_state": resonant_state, "now_ms": 500, "d20": 15, "rng": _rng(22), "relation": "self"})
	var slam: Dictionary = kits.resolve("doorward", 6, slam_ctx)
	var slam_det: Dictionary = slam.get("detonation", {})
	_expect(slam_det.get("result") == "detonated", "Bulwark Slam on Resonant must detonate (got %s)" % slam_det.get("result"))
	_expect(is_equal_approx(slam_det.get("payoff_multiplier"), 1.2), "self detonation must pay 1.20 (got %s)" % slam_det.get("payoff_multiplier"))
	# Cross-Way: Lanternwright L6 detonates a Vaultshot-primed Exposed tag: 1.5.
	var exposed_state: Dictionary = (tags.prime(tags.new_state(), "exposed", 0, false, "vaultshot") as Dictionary).get("state")
	var verdict_ctx: Dictionary = _resolve_context({"actor": _actor({"intellect": 2}), "tag_state": exposed_state, "now_ms": 700, "d20": 18, "rng": _rng(23), "relation": "cross_way"})
	var verdict: Dictionary = kits.resolve("lanternwright", 6, verdict_ctx)
	var verdict_det: Dictionary = verdict.get("detonation", {})
	_expect(verdict_det.get("result") == "detonated", "Radiant Verdict on Exposed must detonate (got %s)" % verdict_det.get("result"))
	_expect(is_equal_approx(verdict_det.get("payoff_multiplier"), 1.5), "cross-Way detonation must pay 1.50 (got %s)" % verdict_det.get("payoff_multiplier"))
	# Detonator cooldown inside 6000 ms: no detonation, tag retained. The
	# cooldown is seeded by a MISSED detonator attempt (a tag the state
	# does not hold): tag_system starts the per-Way cooldown and keeps the
	# exposed tag in place (tag_system.gd "missed_cooldown" path).
	var primed_exposed: Dictionary = (tags.prime(tags.new_state(), "exposed", 0, false, "vaultshot") as Dictionary).get("state")
	var cooled: Dictionary = (tags.detonate(primed_exposed, "soaked", "lanternwright", "vaultshot", "companion", 1000, false, 0) as Dictionary)
	_expect(cooled.get("result") == "missed_cooldown", "seeding detonator cooldown via the tag system must resolve to missed_cooldown (got %s)" % cooled.get("result"))
	var cooled_state: Dictionary = (cooled.get("state") as Dictionary)
	var blocked_ctx: Dictionary = _resolve_context({"actor": _actor({"intellect": 2}), "tag_state": cooled_state, "now_ms": 3000, "d20": 12, "rng": _rng(24), "relation": "cross_way"})
	var blocked: Dictionary = kits.resolve("lanternwright", 6, blocked_ctx)
	var blocked_det: Dictionary = blocked.get("detonation", {})
	_expect(blocked_det.get("result") == "rejected_cooldown", "detonator inside its 6 s cooldown must be rejected (got %s)" % blocked_det.get("result"))
	_expect((((blocked.get("tag_state") as Dictionary).get("tags") as Array).is_empty()) == false, "rejected detonation must retain the tag")
	# Review round 1: a missed instant attack is a clean miss — no control
	# effect, no primed tag, nothing placed in the state (guide §III.31
	# pillar 1: the check decides first, execution second).
	var haul_miss_ctx: Dictionary = _resolve_context({"actor": _actor(), "tag_state": tags.new_state(), "now_ms": 1000, "d20": 1, "rng": _rng(25)})
	var haul_miss: Dictionary = kits.resolve("doorward", 2, haul_miss_ctx)
	_expect((haul_miss.get("attack", {}) as Dictionary).get("outcome") == "miss", "Chain Haul at d20 1 with no modifiers must miss (got %s)" % (haul_miss.get("attack", {}) as Dictionary).get("outcome"))
	_expect((haul_miss.get("control", {}) as Dictionary).is_empty(), "a missed instant attack must report no control effect")
	_expect((haul_miss.get("prime", {}) as Dictionary).is_empty(), "a missed instant attack must place no tag")
	_expect(((haul_miss.get("tag_state", {}) as Dictionary).get("tags", []) as Array).is_empty(), "a missed instant attack must leave no tag in the state")
	# Review round 1: the passive path returns a well-formed tag state.
	var passive_res: Dictionary = kits.resolve("doorward", 4, {"actor": _actor(), "now_ms": 0})
	_expect((passive_res.get("tag_state", {}) as Dictionary).has("tags"), "the passive path must return a well-formed tag state")
	# Unknown Way/level resolve as errors, never crash.
	var bad_way: Dictionary = kits.resolve("mason", 1, _resolve_context())
	_expect(bad_way.get("error", "") != "", "unknown Way must resolve as an error")
	var bad_level: Dictionary = kits.resolve("doorward", 7, _resolve_context())
	_expect(bad_level.get("error", "") != "", "level 7 must resolve as an error")
