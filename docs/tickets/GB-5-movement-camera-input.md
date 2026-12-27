# Ticket GB-5 — Greybox App A step 2: movement, camera, input remap stub

Spec: `docs/specs/greybox-step-2-movement-camera-input.md`
Requirement IDs: GB-5 (movement), GB-6 (third-person camera), GB-7
(first-person offset test), GB-8 (input remap stub), GB-9 (test room arena
+ CI scene-load job real).

## Objective

One bounded vertical slice: a player that moves camera-relatively in a
greybox test room under a third-person SpringArm camera, with an F1
first-person offset test and a callable input-remap stub; headless
scene-load test wired into CI as a required check.

## Target files

- `scripts/domain/movement.gd` (new, pure)
- `scripts/presentation/player_controller.gd` (new)
- `scripts/presentation/input_remapper.gd` (new)
- `scripts/presentation/debug_overlay.gd` (edit: bindings readout line; F2
  scene switch into the test room and back; visible in all greybox builds —
  DECISIONS.md) and `scenes/ui/debug_overlay.tscn` (label widened)
- `scenes/greybox/player.tscn`, `scenes/greybox/test_room.tscn` (new)
- `project.godot` (edit: input actions map; keep main scene = overlay)
- `tests/scene_load_test.gd` (new)
- `.github/workflows/ci.yml` (edit: scene-load job real)
- `.ci-required.txt` (edit: add scene-load)
- `REQUIREMENTS_TRACEABILITY.md`, `ROADMAP.md`, `PROGRESS.md`,
  `CHANGELOG.md`, `DECISIONS.md` (records)

## Dependencies

None (step 1 merged). Independent of PR #9 scan fix except both touch CI
records; sequence after #9 merges.

## Acceptance criteria

Spec AC1–AC7.

## Verification plan

- TDD where practical: scene-load test first (red: scenes absent), then
  implementation (green). Red run ID recorded in PROGRESS per §5.6.4-style
  discipline (repo adaptation: CI is the referee; no local Godot binary).
- Pure `Movement.resolve` invariants asserted inside the same headless test
  (no separate domain-test job until step 3).
- Local: scan scripts only (terminology, personal data) — hard build rule
  keeps Godot out of this machine.