# Ticket GB-19..GB-24 — Combat checks (playable combat proof)

Spec: `docs/specs/greybox-step-5-combat-checks.md`

## Objective

Playable combat proof in the test room: enemy dummy with health/armour,
attack feedback, combat log with dice maths, way kit abilities usable in
sequence, health/death/reset state. No initiative system.

## Target files

- `scripts/domain/enemy_dummy.gd` (new) — dummy health, armour, death state
- `scripts/domain/combat_log.gd` (new) — log entries with dice breakdown
- `scripts/presentation/combat_feedback.gd` (new) — visual/textual feedback
- `scenes/greybox/test_room.tscn` (modify) — add dummy node
- `tests/run_combat_tests.gd` (new; SceneTree harness, tabs)
- `.github/workflows/ci.yml` (new required job)
- `.ci-required.txt` (exact job name)
- `REQUIREMENTS_TRACEABILITY.md`, `PROGRESS.md`, `CHANGELOG.md`,
  `DECISIONS.md` (records, two-stage status flow)

## Dependencies

Step 4 merged (GB-15..GB-18 DONE, squash `a21bee2`); step 3 domain maths
merged (GB-10..GB-13 DONE, squash `76294ee`). No blocking dependencies.

## Acceptance criteria

Verbatim from the spec (AC1–AC7). TDD: red run must show the new combat
tests failing for the expected reason (script missing or assertions not met),
then green with all checks passing; red/green run IDs recorded in PROGRESS.

## Out of scope

Initiative system, parry/dodge mechanics, boss telegraph, Break meter,
multi-enemy combat, enemy AI, win/loss conditions beyond dummy death.

## TDD strategy

1. Write failing tests for all AC1-AC7 (enemy dummy, armour integration,
   feedback, combat log, ability sequence, health/death/reset, CI job)
2. Confirm red run fails for expected reasons
3. Implement minimal code to pass all tests
4. Confirm green run with all required checks passing
5. Reviewer verifies test coverage and code correctness
6. Squash merge to main, flip REQUIREMENTS_TRACEABILITY rows to DONE

## Evidence

- **CI evidence**: green run with all required checks passing
- **Screenshot/video evidence**: owner playtest on Windows export artefact
  showing dummy, ability feedback, combat log, health decrement, death/reset