# Spec — Greybox App A step 5: Combat checks (playable combat proof)

Source of truth: game-guide.md (owner-owned, repo-external). Sections used:
III.34.1-34.4 (combat resolution), App A step 5.

Numbers below are the implementation contract; the guide fixes the frame
(combat maths, damage layers, feedback bands) and this spec fills original
values inside that frame.

## Scope

Playable combat proof in the test room, not turn order or initiative:

- **Enemy dummy** in test room — a stationary target with health and armour rating
- **Armour rating** — already implemented in step 3 (damage_pipeline.gd)
- **Graze/blocked/critical feedback** — visual and textual feedback for attack outcomes
- **Combat log** — records dice rolls, damage layers, and outcomes with full maths
- **Way kit abilities usable in sequence** — player can fire multiple abilities at the dummy
- **Health/death/reset state** — dummy tracks health, dies at 0 HP, can be reset for testing

## Out of scope (next slice unless trivial)

- Initiative system
- Parry/dodge mechanics
- Boss telegraph
- Break meter
- Multi-enemy combat
- Enemy AI
- Win/loss conditions beyond dummy death

## Acceptance criteria

### AC1: Enemy dummy in test room

- Dummy is a CharacterBody3D or StaticBody3D with CollisionShape3D
- Dummy has health (starts at 100 HP) and armour rating (starts at 12)
- Dummy is visible in the test room scene
- Dummy does not move or attack (stationary target)

### AC2: Armour rating integration

- Damage pipeline uses dummy's armour rating (already wired in step 3)
- Armour rating is displayed in debug overlay or combat log
- Armour rating can be modified (for testing different scenarios)

### AC3: Graze/blocked/critical feedback

- Attack outcomes (miss, graze, hit, critical) are displayed immediately
- Feedback includes:
  - Outcome text (e.g., "HIT", "CRITICAL", "MISS")
  - Dice roll result (e.g., "d20: 17 + 5 = 22 vs AR 12")
  - Damage dealt (e.g., "14 damage after 3 layers")
- Feedback is visible for at least 2 seconds before fading

### AC4: Combat log with dice maths

- Each attack appends an entry to the combat log:
  - Attack name (e.g., "Doorward strike")
  - Dice roll breakdown (d20 + attribute vs AR)
  - Outcome band (miss, graze, hit, critical)
  - Damage pipeline layers applied (in order)
  - Final damage dealt
- Log is visible in a UI panel or debug overlay
- Log can be cleared (for testing)

### AC5: Way kit abilities usable in sequence

- Player can fire multiple abilities at the dummy without reloading
- Abilities respect cooldowns (step 3 tag_system cooldowns)
- Abilities that prime tags can chain into detonations (step 3 detonation logic)
- No initiative or turn order — player fires whenever ready

### AC6: Health/death/reset state

- Dummy tracks health (0 to 100)
- When health reaches 0, dummy is marked as dead (visual or state change)
- Dead dummy can be reset to full health (for testing)
- Death does not end the game or scene (dummy is a test target)

### AC7: Required CI job

- New required workflow job "Combat checks unit tests (GB-19..GB-24)"
- Runs `godot --headless --script tests/run_combat_tests.gd`
- Tests assert:
  - Dummy initializes with correct health and armour
  - Attack resolution produces correct outcome bands
  - Damage pipeline applies layers in order
  - Combat log records full dice maths
  - Health decrements correctly
  - Death state triggers at 0 HP
  - Reset restores full health

## Hostile inputs (guide §2.6)

- Attack with unknown ability id → reject without crashing
- Attack with negative damage modifier → clamp to 0
- Dummy health set to negative → clamp to 0
- Dummy armour rating set to negative → clamp to 0
- Combat log append with null entry → reject without crashing

## TDD strategy

1. **Red run**: write failing tests for all AC1-AC7, confirm they fail for the
   expected reason (script missing or assertions not met)
2. **Green run**: implement minimal code to pass all tests, confirm all checks
   pass
3. **Review**: reviewer verifies test coverage and code correctness
4. **Merge**: squash merge to main, flip REQUIREMENTS_TRACEABILITY rows to DONE

## Evidence

- **CI evidence**: green run with all required checks passing
- **Screenshot/video evidence**: owner playtest on Windows export artefact showing:
  - Dummy visible in test room
  - Ability fired at dummy with feedback
  - Combat log showing dice maths
  - Health decrementing
  - Death state and reset