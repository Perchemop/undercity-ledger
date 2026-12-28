# Changelog

All notable changes to this project will be documented in this file.
Format: Keep a Changelog; semver per guide §6.1. While the major version
is 0, minor bumps may break save format and balance.

## [Unreleased]

### Added

- Greybox App A step 1 scaffold: Godot 4.8-stable pin (owner decision
  Q4), project.godot with Compatibility renderer and 1280x720
  canvas_items stretch, debug overlay scene/script (F3 toggle),
  placeholder icon, Windows Desktop export preset, CI godot-import job
  running the pinned 4.8-stable container.
- Greybox App A step 2: third-person and first-person camera with F1
  toggle (camera pyramid: CameraPivot, SpringArm3D boom at 4.5 m,
  first-person camera at a 0.25 m offset).
- WASD/arrow-key movement with acceleration, a 6 m/s speed clamp, and
  idle deceleration; pure domain math in scripts/domain/movement.gd,
  tested headless.
- Runtime input remap layer (scripts/presentation/input_remapper.gd)
  with default bindings in project.godot and ConfigFile persistence.
- Greybox test room (scenes/greybox/test_room.tscn): 24x24 floor, four
  walls, three obstacles, directional light, player spawn.
- Headless scene-load test (tests/scene_load_test.gd) wired as the
  required CI check "Headless scene load test".
- F2 scene switch between the debug overlay and the test room; overlay
  info label widened; gamepad left-stick stub with a 0.2 deadzone.
- Greybox App A step 3: pure domain combat rules — attack resolution
  with hit/graze/miss margin bands and critical threat confirmation
  (scripts/domain/combat_dice.gd), damage pipeline with obscurement
  miss chance, saved critical guard, and armour -> type reduction ->
  energy resistance -> ward layer order
  (scripts/domain/damage_pipeline.gd), and tag priming with expiry,
  cross-Way detonation, per-Way cooldown and boss diminishing payoff
  (scripts/domain/tag_system.gd); headless unit tests
  (tests/run_domain_tests.gd) run as the required CI check "Domain
  unit tests (dice, tags, damage)".
- Greybox App A step 4: the three prototype Way kits — Doorward,
  Lanternwright and Vaultshot, six abilities each
  (scripts/domain/way_kits.gd) — resolving through the step-3 combat
  maths, and the prototype skill-tree ledger with immutable AP spends,
  branch mastery at 6 AP, prestige tier I at 8 AP and free respec
  (scripts/domain/way_tree.gd); headless unit tests
  (tests/run_way_tests.gd) run as the required CI check "Way kit unit
  tests (GB-15..GB-18)".
- Greybox App A step 5: playable combat proof — enemy dummy with health
  (100 HP) and armour rating (12), attack outcome feedback bands
  (miss/graze/hit/critical), combat log with dice maths breakdown,
  health/death/reset state, hostile input rejection
  (scripts/domain/enemy_dummy.gd + scripts/domain/combat_log.gd +
  scripts/presentation/combat_feedback.gd); headless unit tests
  (tests/run_combat_tests.gd) run as the required CI check "Combat
  checks unit tests (GB-19..GB-24)".

### Changed

- Synced repo records with the 28/12/2026 game-guide update: agent
  runtime is OpenCode (was jcode); status reflects the recorded Q7
  greybox approval and steps 1–2 complete; eight reel inspiration notes
  recorded at capability level (docs/inspiration.md).
- Owner decisions Q1-Q9 recorded: title, Way names, MIT + CC BY 4.0
  licence choice, Godot 4.8-stable, environment records, greybox start
  approval (conditional on gates), six-Way canon with
  Doorward/Lanternwright/Vaultshot first.

### Fixed

- GB-14: the camera view toggle follows the rebound
  `camera_toggle_view` action instead of the raw F1 key, so remapping
  the action moves the toggle and the old key stops toggling (ESC
  release-mouse unchanged). The shipped default binding is physical F1
  as intended (project.godot carried a NumLock off-by-two slip the
  raw-key bypass had masked).

### Added (bootstrap)

- Repository bootstrap (phase 1): directory skeleton, discovery docs
  (project brief, scope, inspiration, product name, assumptions),
  tracking files, QC docs, PR template, CI and release workflows,
  secret/personal-data/terminology scanner gates, licence placeholders.
