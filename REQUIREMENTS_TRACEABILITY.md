# REQUIREMENTS_TRACEABILITY.md

Maps requirement IDs to source (guide section), implementation location and
verification. Every task PR links requirement IDs; every implemented
requirement has at least one test or recorded verification (guide §8.2).

## Bootstrap requirements (phase 1)

| ID | Requirement | Source | Implementation | Verification | Status |
|----|-------------|--------|----------------|--------------|--------|
| BOOT-1 | Directory skeleton per guide §12 | guide §12 | repo tree | this commit; CI marker check | DONE |
| BOOT-2 | Discovery docs committed, no private guide | guide §0 | docs/project-brief.md, scope, inspiration, product-name, assumptions-and-questions | CI marker check; human review | DONE |
| BOOT-3 | Tracking files present | guide §11 | README, AGENTS, DECISIONS, ROADMAP, PROGRESS, REQUIREMENTS_TRACEABILITY, CHANGELOG, ATTRIBUTION, docs/* | CI marker check | DONE |
| BOOT-4 | PR template per guide §8.3 | guide §8.3 | .github/PULL_REQUEST_TEMPLATE.md | file exists (CI marker check) | DONE |
| BOOT-5 | CI workflow early: import smoke, scene load, domain tests, licence manifest, terminology, asset size, export smoke | guide §4 | .github/workflows/ci.yml | CI run on push; game-code jobs scaffolded, not yet required | DONE (scaffold) |
| BOOT-6 | Release workflow: semver tags, artefacts, release notes, checksums | guide §4 | .github/workflows/release.yml | workflow validates on push; real run at first tag | DONE (scaffold) |
| BOOT-7 | Legal gates: secrets, personal data, terminology scans | guide §2.5, II.29, App B | scripts/scan-*.sh + CI jobs | CI run on push; self-tests in workflow | DONE |
| BOOT-8 | Licence placeholder | guide §8.1.1 | LICENSE-MIT, LICENSE-APACHE-2.0, README licence section | human review; owner Q3 answered 27/12/2026 (MIT + CC BY 4.0) | DONE |

## Game requirements

Greybox requirement IDs opened after owner build-start approval Q7
(27/12/2026). Each task PR links its IDs; verification is CI or a
recorded run (guide §8.2).

| ID | Requirement | Source | Implementation | Verification | Status |
|----|-------------|--------|----------------|--------------|--------|
| GB-1 | Pin exact Godot version before greybox | guide §3, owner Q4 | project.godot `config/features` "4.8"; CI container barichello/godot-ci:4.8; export_presets.cfg | CI godot-import job runs headless import under the pinned image (first run 52069503790 showed godotengine/godot is not a published Docker image; switched to barichello/godot-ci:4.8) | DONE |
| GB-2 | Project scaffold: main scene, Compatibility renderer, 720p base | guide App A step 1 | project.godot (gl_compatibility, 1280x720 canvas_items/expand, main scene debug overlay), icon.svg | CI godot-import job passes on the scaffold | DONE |
| GB-3 | Debug overlay | guide App A step 1 | scenes/ui/debug_overlay.tscn + scripts/presentation/debug_overlay.gd (version/renderer/FPS, F3 toggle, dev builds only) | script loads during headless import; visible check on owner machine | DONE |
| GB-4 | Export preset for export smoke test | guide App A step 1 | export_presets.cfg (Windows Desktop x86_64 preset, build/ gitignored) | preset parses in CI import job; real export smoke at its App A step | DONE (preset) |
| GB-5 | Player movement: WASD/arrows + gamepad stick, camera-relative, acceleration, 6 m/s speed clamp, idle deceleration (AC1) | guide App A step 2, §6.2 | scripts/domain/movement.gd (pure resolve) + scripts/presentation/player_controller.gd + scenes/greybox/player.tscn (CharacterBody3D) | tests/scene_load_test.gd asserts Movement.resolve invariants (idle decel, clamp, normalize); CI check "Headless scene load test" | DONE (CI run 52104947897, squash c9a020c) |
| GB-6 | Third-person camera: SpringArm3D boom (4.5 m, margin 0.1) with collision push-out, mouse-look, pitch clamp ±75° (AC2) | guide App A step 2, §6.2, §13 | scenes/greybox/player.tscn (SpringArm3D + Camera3D camera pyramid) + scripts/presentation/player_controller.gd | tests/scene_load_test.gd asserts player node tree (CharacterBody3D + CollisionShape3D + SpringArm3D + Camera3D); CI check "Headless scene load test" | DONE (CI run 52104947897, squash c9a020c) |
| GB-7 | First-person offset test: F1 toggles camera to 0.25 m forward / 1.6 m up offset and back; no gameplay difference (AC3) | guide App A step 2, §6.2 | scripts/presentation/player_controller.gd (camera_toggle_view action; offset test only) | tests/scene_load_test.gd asserts camera_toggle_view exists in InputMap; CI check "Headless scene load test"; F1 exercised on owner machine | DONE (CI run 52104947897, squash c9a020c) |
| GB-8 | Input remap stub: five named actions, get_bindings/rebind, ConfigFile persistence to user://, reload restores (AC4) | guide App A step 2, §12 | scripts/presentation/input_remapper.gd + project.godot input actions (move_forward/back/left/right, camera_toggle_view); debug overlay bindings readout | tests/scene_load_test.gd asserts five actions in InputMap; CI check "Headless scene load test" | DONE (CI run 52104947897, squash c9a020c) |
| GB-9 | Test room arena (24x24 floor, four 4 m walls, three obstacles, one light) + CI scene-load job goes real as required check (AC5; AC6/AC7 scans) | guide App A step 2, §13 | scenes/greybox/test_room.tscn + tests/scene_load_test.gd + .github/workflows/ci.yml scene-load job + .ci-required.txt; F2 overlay<->room switch in debug_overlay.gd | tests/scene_load_test.gd loads both scenes headless and asserts node tree; CI check "Headless scene load test" required from this PR; terminology/asset scans (AC6, AC7) | DONE (CI run 52104947897, squash c9a020c) |
| GB-10 | Attack resolution: d20 + bonuses vs armour rating; hit (margin >= 0), graze (-1..-4), miss (<= -5); natural 1 always misses, natural 20 is an automatic hit plus a critical threat, threat range only threatens on a clean hit; confirmation roll (nat-1 always fails) | guide §III.34.1, App A step 3 | scripts/domain/combat_dice.gd (resolve_attack, confirm_critical) + scripts/domain/combat_types.gd (shared constants) | tests/run_domain_tests.gd asserts band edges, nat-1/nat-20, confirmation; CI check "Domain unit tests (dice, tags, damage)" | DONE (CI run 52246680837, squash 76294ee) |
| GB-11 | Damage pipeline: obscurement pre-layer miss chance; saved critical guard strips bonuses; layer order armour rating -> type reduction -> energy resistance -> ward; layers_applied records active layers only; blocked hits never silent | guide §III.34.2, App A step 3 | scripts/domain/damage_pipeline.gd (resolve) | tests/run_domain_tests.gd asserts layer order, ward absorption, guard thud, obscurement shimmer; CI check "Domain unit tests (dice, tags, damage)" | DONE (CI run 52246680837, squash 76294ee) |
| GB-12 | Tag system: prime / refresh / expiry; six known tags; 8 s standard and 5 s boss lifetimes; max 3 distinct tags; a same-Way chain is not a detonation | guide §III.34.4, App A step 3 | scripts/domain/tag_system.gd (new_state, prime, tick, detonate) | tests/run_domain_tests.gd asserts refresh-never-stacks, full cap, expiry at expires_at, way rules; CI check "Domain unit tests (dice, tags, damage)" | DONE (CI run 52246680837, squash 76294ee) |
| GB-13 | Detonation: per-Way 6 s cooldown; payoff self 1.2 / companion 1.35 / cross-Way 1.5; boss diminishing 100/80/60 on a 10 s sliding window + tag conversion | guide §III.34.4, App A step 3 | scripts/domain/tag_system.gd (detonate); DECISIONS 2026-12-28 (per-Way cooldown) | tests/run_domain_tests.gd asserts cooldown window, payoff multipliers, boss chain + conversion; CI check "Domain unit tests (dice, tags, damage)" | DONE (CI run 52246680837, squash 76294ee) |
| GB-14 | Input remap affects the camera view toggle: rebinding camera_toggle_view moves the toggle, the old key stops toggling (regression) | guide §12 App A step 2 remediation, advisor flag 2026-12-28 | scripts/presentation/player_controller.gd action-based toggle + tests/camera_toggle_remap_test.gd | the remap regression test; CI check "Camera remap regression test (GB-14)" | REVIEW (green CI run 52254358198; squash pending) |

Bootstrap requirements BOOT-1..8 remain in the phase-1 table above.
