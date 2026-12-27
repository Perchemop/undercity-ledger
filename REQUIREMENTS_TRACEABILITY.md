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

Bootstrap requirements BOOT-1..8 remain in the phase-1 table above.
