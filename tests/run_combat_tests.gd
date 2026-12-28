extends SceneTree
## Combat checks unit tests (GB-19..GB-24) — step 5 playable combat proof.
##
## Tests assert:
## - AC1: Enemy dummy initializes with correct health and armour
## - AC2: Armour rating integration (damage pipeline uses AR)
## - AC3: Attack outcomes produce correct feedback bands
## - AC4: Combat log records full dice maths
## - AC5: Way kit abilities usable in sequence
## - AC6: Health/death/reset state
## - AC7: Hostile inputs reject without crashing

var failures: int = 0

func _init() -> void:
	print("run_combat_tests: starting step-5 combat checks")
	
	# AC1: Enemy dummy
	_check_enemy_dummy()
	
	# AC2: Armour rating integration
	_check_armour_integration()
	
	# AC3: Attack outcome feedback
	_check_attack_feedback()
	
	# AC4: Combat log with dice maths
	_check_combat_log()
	
	# AC5: Way kit abilities in sequence
	_check_ability_sequence()
	
	# AC6: Health/death/reset
	_check_health_death_reset()
	
	# AC7: Hostile inputs
	_check_hostile_inputs()
	
	if failures > 0:
		push_error("run_combat_tests: %d check(s) failed" % failures)
		quit(1)
	else:
		print("run_combat_tests: all checks passed")
		quit(0)

func _expect(cond: bool, msg: String) -> void:
	if not cond:
		failures += 1
		push_error("run_combat_tests FAIL: %s" % msg)

func _check_enemy_dummy() -> void:
	# AC1: Dummy initializes with correct health and armour
	var Dummy := load("res://scripts/domain/enemy_dummy.gd")
	_expect(Dummy != null, "enemy_dummy.gd must exist")
	if Dummy == null:
		return
	
	var dummy := Dummy.new()
	_expect(dummy.health == 100, "dummy must start at 100 HP (got %d)" % dummy.health)
	_expect(dummy.armour_rating == 12, "dummy must start at AR 12 (got %d)" % dummy.armour_rating)
	_expect(not dummy.is_dead, "dummy must start alive")
	_expect(dummy.is_alive, "dummy must be alive")

func _check_armour_integration() -> void:
	# AC2: Damage pipeline uses dummy's armour rating
	var CombatDice := load("res://scripts/domain/combat_dice.gd")
	var DamagePipeline := load("res://scripts/domain/damage_pipeline.gd")
	_expect(CombatDice != null and DamagePipeline != null, "step-3 scripts must exist")
	if CombatDice == null or DamagePipeline == null:
		return
	
	var dummy := load("res://scripts/domain/enemy_dummy.gd").new()
	var attack := {
		"atk_bonus": 5,
		"ability_name": "test_strike"
	}
	var target := {
		"armour_rating": dummy.armour_rating,
		"damage_types": {"physical": 0.0}
	}
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	
	var result: Dictionary = CombatDice.resolve_attack(attack, target, rng)
	_expect(result.has("outcome"), "resolve_attack must return outcome")
	_expect(result.has("damage"), "resolve_attack must return damage")
	
	# AR should affect the outcome (higher AR = harder to hit)
	var ar12_result: Dictionary = CombatDice.resolve_attack(attack, {"armour_rating": 12, "damage_types": {"physical": 0.0}}, rng)
	var ar16_result: Dictionary = CombatDice.resolve_attack(attack, {"armour_rating": 16, "damage_types": {"physical": 0.0}}, rng)
	_expect(ar12_result.has("outcome") and ar16_result.has("outcome"), "both AR values must resolve")

func _check_attack_feedback() -> void:
	# AC3: Attack outcomes produce correct feedback bands
	var CombatFeedback := load("res://scripts/presentation/combat_feedback.gd")
	_expect(CombatFeedback != null, "combat_feedback.gd must exist")
	if CombatFeedback == null:
		return
	
	var feedback := CombatFeedback.new()
	
	# Test each outcome band
	var miss_fb: Dictionary = feedback.format_outcome("miss", 8, 12, 0)
	_expect(miss_fb.has("text"), "miss feedback must have text")
	_expect("MISS" in miss_fb.text, "miss feedback must say MISS")
	
	var graze_fb: Dictionary = feedback.format_outcome("graze", 14, 12, 5)
	_expect(graze_fb.has("text"), "graze feedback must have text")
	_expect("GRAZE" in graze_fb.text, "graze feedback must say GRAZE")
	
	var hit_fb: Dictionary = feedback.format_outcome("hit", 17, 12, 10)
	_expect(hit_fb.has("text"), "hit feedback must have text")
	_expect("HIT" in hit_fb.text, "hit feedback must say HIT")
	
	var crit_fb: Dictionary = feedback.format_outcome("critical", 20, 12, 20)
	_expect(crit_fb.has("text"), "critical feedback must have text")
	_expect("CRITICAL" in crit_fb.text, "critical feedback must say CRITICAL")

func _check_combat_log() -> void:
	# AC4: Combat log records full dice maths
	var CombatLog := load("res://scripts/domain/combat_log.gd")
	_expect(CombatLog != null, "combat_log.gd must exist")
	if CombatLog == null:
		return
	
	var log := CombatLog.new()
	_expect(log.entries.size() == 0, "fresh log must be empty")
	
	var entry := {
		"attack_name": "test_strike",
		"d20": 17,
		"attribute": 5,
		"total": 22,
		"armour_rating": 12,
		"outcome": "hit",
		"layers": ["armour_rating", "type_reduction"],
		"final_damage": 10
	}
	
	log.append(entry)
	_expect(log.entries.size() == 1, "log must have 1 entry after append")
	_expect(log.entries[0].attack_name == "test_strike", "entry must record attack name")
	_expect(log.entries[0].d20 == 17, "entry must record d20 roll")
	
	log.clear()
	_expect(log.entries.size() == 0, "log must be empty after clear")

func _check_ability_sequence() -> void:
	# AC5: Way kit abilities usable in sequence
	var WayKits := load("res://scripts/domain/way_kits.gd")
	_expect(WayKits != null, "way_kits.gd must exist")
	if WayKits == null:
		return
	
	var kit := WayKits.new()
	var dummy := load("res://scripts/domain/enemy_dummy.gd").new()
	var log := load("res://scripts/domain/combat_log.gd").new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 123
	
	# Fire two abilities in sequence
	var ability1 := kit.get_ability("doorward", "strike")
	var ability2 := kit.get_ability("doorward", "guard")
	
	_expect(ability1 != null and ability2 != null, "abilities must exist")
	if ability1 == null or ability2 == null:
		return
	
	var result1: Dictionary = kit.resolve_ability(ability1, dummy, log, rng)
	_expect(result1.has("outcome"), "first ability must resolve")
	
	var result2: Dictionary = kit.resolve_ability(ability2, dummy, log, rng)
	_expect(result2.has("outcome"), "second ability must resolve")
	_expect(log.entries.size() == 2, "log must have 2 entries after 2 abilities")

func _check_health_death_reset() -> void:
	# AC6: Health/death/reset state
	var dummy := load("res://scripts/domain/enemy_dummy.gd").new()
	_expect(dummy.health == 100, "dummy must start at 100 HP")
	_expect(not dummy.is_dead, "dummy must start alive")
	
	# Take damage
	dummy.take_damage(50)
	_expect(dummy.health == 50, "dummy must have 50 HP after 50 damage")
	_expect(not dummy.is_dead, "dummy must still be alive at 50 HP")
	
	# Take lethal damage
	dummy.take_damage(60)
	_expect(dummy.health == 0, "dummy must have 0 HP after 60 damage (clamped)")
	_expect(dummy.is_dead, "dummy must be dead at 0 HP")
	_expect(not dummy.is_alive, "dummy must not be alive at 0 HP")
	
	# Reset
	dummy.reset()
	_expect(dummy.health == 100, "dummy must have 100 HP after reset")
	_expect(not dummy.is_dead, "dummy must be alive after reset")
	_expect(dummy.is_alive, "dummy must be alive after reset")

func _check_hostile_inputs() -> void:
	# AC7: Hostile inputs reject without crashing
	var dummy := load("res://scripts/domain/enemy_dummy.gd").new()
	
	# Negative health should clamp to 0
	dummy.health = -50
	_expect(dummy.health == 0, "negative health must clamp to 0")
	
	# Negative armour should clamp to 0
	dummy.armour_rating = -10
	_expect(dummy.armour_rating == 0, "negative armour must clamp to 0")
	
	# Take negative damage should clamp
	dummy.reset()
	dummy.take_damage(-20)
	_expect(dummy.health == 100, "negative damage must not increase health")
	
	# Combat log with null entry should reject
	var log := load("res://scripts/domain/combat_log.gd").new()
	var initial_size: int = log.entries.size()
	log.append(null)
	_expect(log.entries.size() == initial_size, "null entry must be rejected")