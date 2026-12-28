extends RefCounted
## Prototype skill-tree ledger for the three Ways (greybox App A step 4,
## ticket GB-16; guide §III.33 skill-tree frame, §III.35 progression; spec
## docs/specs/greybox-step-4-way-kits.md). Each Way holds Offence / Defence
## / Utility branches of three nodes costing 1-3 action points; a full
## branch (6 AP) flags branch mastery, 8 AP in the Way flags prestige
## tier I. 4 AP per character level (24 by level 6). Spending validates
## the node's cost against the tree (the tree is the price authority),
## rejects duplicates, unknown nodes and over-spend; refunds exist only
## through respec (prototype: free, full).
## Original terminology only (guide Appendix B). Hostile inputs clamp to
## safe values and unknown Ways are rejected, never propagated
## (guide §2.6).

const WAYS := ["doorward", "lanternwright", "vaultshot"]
const BRANCHES := ["offence", "defence", "utility"]
const COST_MIN := 1
const COST_MAX := 3
const NODES_PER_BRANCH := 3
const BRANCH_MASTERY_AP := 6
const PRESTIGE_I_AP := 8

## _TREES[way][branch] = [3 node dicts]. Every node: id (canonical
## "<way>.<branch>.<index>"), name, cost (branch order 1, 2, 3 — a full
## branch sums to exactly the 6-AP mastery bar) and modifies (what the
## node changes; applied by the equipment layer at step 5, never here).
const _TREES := {
	"doorward": {
		"offence": [
			{"id": "doorward.offence.0", "name": "Weighted Chain", "cost": 1,
				"modifies": {"stat": "ability_damage", "delta": 1}},
			{"id": "doorward.offence.1", "name": "Rampart Read", "cost": 2,
				"modifies": {"stat": "critical_bonus", "delta": 1}},
			{"id": "doorward.offence.2", "name": "Doorfall", "cost": 3,
				"modifies": {"stat": "payoff_multiplier", "delta": 0.05}},
		],
		"defence": [
			{"id": "doorward.defence.0", "name": "Plated Stance", "cost": 1,
				"modifies": {"stat": "armour_rating", "delta": 1}},
			{"id": "doorward.defence.1", "name": "Long Brace", "cost": 2,
				"modifies": {"stat": "brace_duration_ms", "pct": 0.25}},
			{"id": "doorward.defence.2", "name": "Anchor Step", "cost": 3,
				"modifies": {"stat": "ward_hp", "delta": 2}},
		],
		"utility": [
			{"id": "doorward.utility.0", "name": "Ledger Hand", "cost": 1,
				"modifies": {"stat": "cooldown_ms", "pct": -0.1}},
			{"id": "doorward.utility.1", "name": "Breath Drill", "cost": 2,
				"modifies": {"stat": "stamina_cost", "delta": -2}},
			{"id": "doorward.utility.2", "name": "Stair Map", "cost": 3,
				"modifies": {"stat": "focus_cost", "delta": -2}},
		],
	},
	"lanternwright": {
		"offence": [
			{"id": "lanternwright.offence.0", "name": "Focused Beam", "cost": 1,
				"modifies": {"stat": "ability_damage", "delta": 1}},
			{"id": "lanternwright.offence.1", "name": "Wick Trim", "cost": 2,
				"modifies": {"stat": "critical_bonus", "delta": 1}},
			{"id": "lanternwright.offence.2", "name": "Dawn Verdict", "cost": 3,
				"modifies": {"stat": "payoff_multiplier", "delta": 0.05}},
		],
		"defence": [
			{"id": "lanternwright.defence.0", "name": "Oilpaper Skin", "cost": 1,
				"modifies": {"stat": "armour_rating", "delta": 1}},
			{"id": "lanternwright.defence.1", "name": "Ward Weave", "cost": 2,
				"modifies": {"stat": "ward_hp", "delta": 2}},
			{"id": "lanternwright.defence.2", "name": "Lamp Bearer Poise", "cost": 3,
				"modifies": {"stat": "brace_duration_ms", "pct": 0.25}},
		],
		"utility": [
			{"id": "lanternwright.utility.0", "name": "Tallow Reserve", "cost": 1,
				"modifies": {"stat": "focus_cost", "delta": -2}},
			{"id": "lanternwright.utility.1", "name": "Bright Order", "cost": 2,
				"modifies": {"stat": "cooldown_ms", "pct": -0.1}},
			{"id": "lanternwright.utility.2", "name": "Night Route", "cost": 3,
				"modifies": {"stat": "stamina_cost", "delta": -2}},
		],
	},
	"vaultshot": {
		"offence": [
			{"id": "vaultshot.offence.0", "name": "Cranked Limb", "cost": 1,
				"modifies": {"stat": "ability_damage", "delta": 1}},
			{"id": "vaultshot.offence.1", "name": "Tide Sight", "cost": 2,
				"modifies": {"stat": "critical_bonus", "delta": 1}},
			{"id": "vaultshot.offence.2", "name": "Volley Discipline", "cost": 3,
				"modifies": {"stat": "payoff_multiplier", "delta": 0.05}},
		],
		"defence": [
			{"id": "vaultshot.defence.0", "name": "Reed Cover", "cost": 1,
				"modifies": {"stat": "armour_rating", "delta": 1}},
			{"id": "vaultshot.defence.1", "name": "Slip Line", "cost": 2,
				"modifies": {"stat": "brace_duration_ms", "pct": 0.25}},
			{"id": "vaultshot.defence.2", "name": "Harpoon Bracer", "cost": 3,
				"modifies": {"stat": "ward_hp", "delta": 2}},
		],
		"utility": [
			{"id": "vaultshot.utility.0", "name": "Winch Tune", "cost": 1,
				"modifies": {"stat": "cooldown_ms", "pct": -0.1}},
			{"id": "vaultshot.utility.1", "name": "Salt Reserve", "cost": 2,
				"modifies": {"stat": "stamina_cost", "delta": -2}},
			{"id": "vaultshot.utility.2", "name": "Current Chart", "cost": 3,
				"modifies": {"stat": "focus_cost", "delta": -2}},
		],
	},
}


## The full prototype tree for a Way. Unknown Ways return an empty
## Dictionary.
func nodes_for(way: String) -> Dictionary:
	if not WAYS.has(way):
		return {}
	var tree: Dictionary = _TREES[way]
	return tree.duplicate(true)


## A node's declared cost, hostile-safe: anything but 1-3 reads back as
## given so spend() can reject it (a 0- or 4-cost node is invalid even if
## the id is known).
func node_cost(node: Dictionary) -> int:
	return CombatTypes.safe_int(node, "cost", 0)


## A fresh ledger for a Way: nothing spent, no nodes. Unknown Ways yield
## an empty Dictionary (no ledger).
func new_ledger(way: String) -> Dictionary:
	if not WAYS.has(way):
		return {}
	return {"way": way, "ap_spent": 0, "nodes": []}


## Attempts to buy `node` into `ledger` from an `ap_pool` of unspent
## points. Rejection order: unknown node, bad cost, duplicate, then
## insufficient AP. The tree is the price authority; costs declared by the
## caller are ignored. Returns {"result", "ledger"}; a rejected spend leaves
## the ledger unchanged and the input is never mutated.
func spend(ledger: Dictionary, node: Dictionary, ap_pool: int) -> Dictionary:
	if ledger.is_empty() or not ledger.has("way"):
		return {"result": "rejected_unknown_ledger", "ledger": ledger}
	var node_id := str(node.get("id", ""))
	var branch := _branch_of(ledger.get("way", ""), node_id)
	if branch == "":
		return {"result": "rejected_unknown_node", "ledger": ledger}

	var canonical := _canonical_node(ledger.get("way", ""), node_id)
	var cost := node_cost(canonical)
	if cost < COST_MIN or cost > COST_MAX:
		return {"result": "rejected_bad_cost", "ledger": ledger}

	if _has_node(ledger, node_id):
		return {"result": "rejected_duplicate", "ledger": ledger}

	var available := ap_pool - CombatTypes.safe_int(ledger, "ap_spent", 0)
	if cost > available:
		return {"result": "rejected_insufficient_ap", "ledger": ledger}

	var new_ledger := ledger.duplicate(true)
	var nodes: Array = new_ledger.get("nodes", [])
	nodes.append({"id": node_id, "branch": branch, "cost": cost})
	new_ledger["nodes"] = nodes
	new_ledger["ap_spent"] = CombatTypes.safe_int(ledger, "ap_spent", 0) + cost
	return {"result": "spent", "ledger": new_ledger}


## True when at least BRANCH_MASTERY_AP points sit in one branch (a full
## three-node branch sums to exactly 6).
func has_branch_mastery(ledger: Dictionary, branch: String) -> bool:
	return _branch_ap(ledger, branch) >= BRANCH_MASTERY_AP


## True when the Way total reaches the prestige tier I gate (8 AP).
func prestige_tier_i(ledger: Dictionary) -> bool:
	return CombatTypes.safe_int(ledger, "ap_spent", 0) >= PRESTIGE_I_AP


## Refunds everything (prototype: free, full refund). Returns a fresh
## ledger for the same Way with no nodes bought.
func respec(ledger: Dictionary) -> Dictionary:
	var way := str(ledger.get("way", ""))
	return new_ledger(way)


func _branch_of(way: String, node_id: String) -> String:
	if not WAYS.has(way):
		return ""
	var tree: Dictionary = _TREES[way]
	for branch in BRANCHES:
		for node in tree.get(branch, []):
			if (node as Dictionary).get("id", "") == node_id:
				return branch
	return ""


## Returns the canonical node dict from the tree, or {} if not found.
## The tree is the price authority; callers cannot forge costs.
func _canonical_node(way: String, node_id: String) -> Dictionary:
	if not WAYS.has(way):
		return {}
	var tree: Dictionary = _TREES[way]
	for branch in BRANCHES:
		for node in tree.get(branch, []):
			if (node as Dictionary).get("id", "") == node_id:
				return node as Dictionary
	return {}


func _has_node(ledger: Dictionary, node_id: String) -> bool:
	for entry in ledger.get("nodes", []):
		if entry is Dictionary and (entry as Dictionary).get("id", "") == node_id:
			return true
	return false


func _branch_ap(ledger: Dictionary, branch: String) -> int:
	var total := 0
	for entry in ledger.get("nodes", []):
		if entry is Dictionary and (entry as Dictionary).get("branch", "") == branch:
			total += CombatTypes.safe_int(entry, "cost", 0)
	return total
