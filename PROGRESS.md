# PROGRESS.md

Work log. Each entry records what ran (CI run ID or verification note),
per guide §6.3. Newest first.

## 2026-12-29 — Greybox App A step 5: Combat checks (playable combat proof) (greybox/step-5-combat-checks PR)

- **Change**: Playable combat proof in the test room — enemy dummy
  with health (100 HP) and armour rating (12), attack outcome feedback
  bands (miss/graze/hit/critical), combat log with dice maths breakdown,
  health/death/reset state, hostile input rejection. Way kit abilities
  usable in sequence against the dummy. No initiative system (out of
  scope per owner direction 2026-12-28). scripts/domain/enemy_dummy.gd +
  scripts/domain/combat_log.gd + scripts/presentation/combat_feedback.gd.
  TDD per guide §5.6.4.
- **Requirement IDs**: GB-19..GB-24 (see REQUIREMENTS_TRACEABILITY.md;
  ticket docs/tickets/GB-19-combat-checks.md).
- **Tests run**: CI run 52367010731 (head 7fedfb4): SUCCESS, all 10
  checks pass; "Combat checks unit tests (GB-19..GB-24)" newly required
  in .ci-required.txt. All 7 test functions (AC1-AC7) executed
  successfully in headless Godot 4.8.
- **Result**: pending merge (PR #19 open, CI green; approval pack
  prepared, awaiting owner playtest).
- **Rendered evidence**: pending owner playtest on Windows export
  artefact — dummy visible, ability feedback, combat log, health
  decrement, death/reset.
- **Performance evidence**: n/a — pure domain layer + presentation
  helpers, no frame-loop work added (guide §3 budgets untouched).
- **Clean-room/licence check**: original terminology and numbers; no
  assets or dependencies; terminology/secret/personal-data scans green
  in the green run.
- **Next**: owner playtest and approval, then merge PR #19; proceed to
  step 6 (initiative system or parry/dodge per owner priority).

## 2026-12-28 — Greybox App A step 4: Way kits and skill-tree ledger (greybox/step-4-way-kits PR)

- **Change**: The three prototype Way kits (Doorward, Lanternwright,
  Vaultshot; six abilities each, transcribed from the step-4 spec
  table) resolve through the unchanged step-3 combat maths — attack
  rolls, damage pipeline layers, tag priming, cross-Way detonation
  with per-Way cooldowns, payoff multipliers and boss scaling — and
  the prototype skill-tree ledger records AP spends with branch
  mastery at 6 AP, prestige tier I at 8 AP and free respec.
  scripts/domain/way_kits.gd + scripts/domain/way_tree.gd. TDD per
  guide §5.6.4.
- **Requirement IDs**: GB-15..GB-18 (see REQUIREMENTS_TRACEABILITY.md;
  ticket docs/tickets/GB-15-way-kits.md).
- **Tests run**: TDD red run 52262889793 (head 7ce9d70): only "Way kit
  unit tests (GB-15..GB-18)" failed, with exactly the three expected
  script-missing errors; the other eight checks green. Green attempt
  52265323538 surfaced two harness authoring slips (detonator-cooldown
  seeding consumed the tag it had to retain; tag entries carry the key
  "tag", not "kind") — both fixed in the harness with the tested
  behaviour unchanged. Green run 52265769917 (head aa5947e): SUCCESS,
  all nine checks pass; "Way kit unit tests (GB-15..GB-18)" newly
  required in .ci-required.txt.
- **Result**: pass (merged to main as squash a21bee2, PR #17;
  GB-15..GB-18 rows flipped to DONE in this docs commit).
- **Rendered evidence**: n/a — pure domain layer, headless unit tests
  only; kit numbers surface in-game at the step-5 combat loop.
- **Performance evidence**: n/a — per-call domain resolution, no
  frame-loop work added (guide §3 budgets untouched).
- **Clean-room/licence check**: original terminology and numbers; no
  assets or dependencies; terminology/secret/personal-data scans green
  in the green run.
- **Next**: reviewer round, then merge; owner playtest on the Windows
  export artefact still pending since step 2.

## 2026-12-28 — GB-14 fix: camera toggle follows the rebound camera_toggle_view action (camera-fix/rebind-toggle PR)

- **Change**: The player controller's view toggle read the raw F1
  keycode, so rebinding the camera_toggle_view action (input_remapper.gd)
  had no effect on the toggle (advisor flag 2026-12-28). The toggle now
  follows the action (event.is_action_pressed(TOGGLE_VIEW_ACTION));
  ESC still releases the mouse unchanged. The shipped default binding in
  project.godot also gained its intended physical F1 (was NumLock
  4194330 — an off-by-two slip the raw-F1 bypass masked); F1 stays the
  out-of-box toggle (GB-7 unchanged).
- **Requirement IDs**: GB-14 (guards the GB-7/GB-8 contracts; see
  REQUIREMENTS_TRACEABILITY.md).
- **Tests run**: TDD red run 52253511580 (head 1190565): "Camera remap
  regression test (GB-14)" failed with exactly the three expected
  assertion failures (a F1 still toggled after the rebind; (c) the
  second F9 press did not toggle back — the raw check only matched F1;
  (d) shipped default read NumLock), the other seven checks green.
  Green run 52254358198 (head dfa4ade): all eight checks pass.
- **Result**: pass (merged to main as squash b3f471e, PR #15;
  GB-14 row flipped to DONE in this docs commit).
- **Rendered evidence**: n/a — headless input-path regression test; no
  visual change (camera toggle parity preserved; owner keyboard check at
  next playtest).
- **Performance evidence**: n/a — one action check replaces a keycode
  comparison in the same input handler (guide §3 budgets untouched).
- **Clean-room/licence check**: no new assets or dependencies; original
  terminology; no secrets/personal data.
- **Next**: owner playtest on the Windows export artefact (pending since
  step 2) adds a rebind sanity pass: F1 toggles out of the box; after
  rebinding camera_toggle_view the new key toggles and F1 does nothing;
  ESC still releases the mouse.

## 2026-12-28 — Greybox App A step 3: pure domain dice/tag/damage module (greybox/step-3-domain PR)

- **Change**: Implemented the four pure domain scripts behind the
  step-3 harness: combat_types.gd (shared constants + hostile-input
  helpers), combat_dice.gd (resolve_attack margin bands, natural-1/20
  rules, confirm_critical), damage_pipeline.gd (obscurement pre-miss
  chance, saved critical guard, armour -> type -> resistance -> ward
  layer order), tag_system.gd (prime/refresh/expiry, cross-Way
  detonation, per-Way 6 s cooldown, boss 100/80/60 sliding-window
  payoff + tag conversion). TDD per guide §5.6.4: the harness landed
  red first, then the implementation turned it green.
- **Requirement IDs**: GB-10..GB-13 (see REQUIREMENTS_TRACEABILITY.md;
  ticket docs/tickets/GB-10-domain-dice-tag-damage.md).
- **Tests run**: TDD red run 52243146889 (head d31b9b0): "Domain unit
  tests (dice, tags, damage)" failed with exactly the three expected
  "script missing" errors (combat_dice.gd, damage_pipeline.gd,
  tag_system.gd); the other six required checks were green. Green run
  52246680837 (head 02ce688): all seven checks pass — repo markers,
  secret scan, personal-data scan, Godot import smoke (4.8), domain
  unit tests, forbidden-terminology scan, headless scene-load test.
- **Result**: pass.
- **Review**: reviewer round 1 (2026-12-28, on head 67f104a) returned
  REQUEST CHANGES: the sixth tag kind (Soaked) was missing, natural 20
  was not an automatic hit, non-finite context values could propagate,
  and the traceability rows claimed DONE pre-merge. All four resolved
  in the follow-up commit — six-kind prime + nat-20-vs-armour-25 +
  INF/NaN + blocked-outcome harness cases added, rows back to REVIEW
  pending the squash ID, contract errata recorded in DECISIONS.md and
  the spec's new Errata section.
- **Rendered evidence**: n/a (pure domain scripts, no UI surface).
- **Performance evidence**: n/a.
- **Clean-room/licence check**: original terminology only (guide
  Appendix B); forbidden-terminology scan green in CI.
- **Next**: camera-toggle rebind fix (raw F1 bypasses the remappable
  action — surgical TDD ticket next).

## 2026-12-28 — game-guide.md 28/12 update: full review + repo sync (docs PR)

- **Change**: Owner updated `~/game-guide.md` (28/12/2026); reviewed in
  full (1198 lines; design v6 unchanged; new 28/12 notes: Bellfall VFX,
  multiplayer eight words, unslop castle siege, graphics thirteen terms;
  runtime switched to OpenCode per guide §Runtime). Applied: AGENTS.md
  runtime line + status section (Q7 greybox approval, steps 1–2
  complete, next step); current-model-map runtime note; eight reel
  inspiration notes recorded at capability level in
  docs/inspiration.md; DECISIONS entry with the stale guide Status-line
  flag + proposed replacement text; CHANGELOG Changed bullet.
  Workflow-audit package deferred per guide §19/§15 (backlog noted in
  DECISIONS). Trail adoption completed for the OpenCode runtime: the
  AGENTS.md trail context block and `opencode.json` (trail MCP) are
  committed here; per-user/generated trail artefacts stay ignored. No
  code/CI changes.
- **Requirement IDs**: none (maintenance sync; no GB/BOOT row).
- **Tests run**: terminology scan clean locally before push (literal
  git-grep of all 19 machine-checked terms; the scan scripts themselves
  are blocked by the vibecheck guard on this machine, so the secret-scan
  and personal-data-scan gates run as required CI checks on this branch);
  CI branch run recorded below after the first run.
- **Result**: pass — CI run 52234609713 (docs/guide-sync-2812,
  2026-12-28): all six checks green — repo markers, forbidden
  terminology scan ("clean"), personal data scan, secret scan, headless
  scene load test, Godot import smoke (4.8).
- **Rendered evidence**: n/a (docs only).
- **Performance evidence**: n/a.
- **Clean-room/licence check**: inspiration additions are capability-
  level summaries of public reel notes; no expression copied;
  terminology scan green locally, secret/data gates in CI.
- **Next**: owner playtest pass on the Windows step-2 export artefact;
  then guide Appendix A step 3 (domain dice/tag/damage module).

## 2026-12-27 — Greybox App A step 2: movement, camera, input remap (greybox/step-2 PR)

- **Change:** Pure domain movement math (scripts/domain/movement.gd:
  per-axis move_toward toward the planar target, final radial clamp,
  non-finite inputs reset/never propagated, gravity accumulates,
  saturates at -50 and settles on the floor). Thin CharacterBody3D
  controller (scripts/presentation/player_controller.gd) with the
  camera pyramid CameraPivot -> SpringArm3D (4.5 m boom, margin 0.1,
  self-excluded) -> ThirdPersonCamera plus FirstPersonCamera 0.25 m
  forward of the pivot (F1 toggle, +/-75 deg pitch clamp, mouse
  capture with Esc release). Camera-relative WASD/arrow movement,
  6 m/s clamp, idle deceleration; gamepad left-stick stub with a 0.2
  deadzone. Runtime input remap layer (scripts/presentation/input_
  remapper.gd): five actions in project.godot [input], erase-then-add
  rebind, ConfigFile persistence to user://, reload restores. Greybox
  test room (scenes/greybox/test_room.tscn: 24x24 floor, four 4 m
  walls, three obstacles, directional light, player spawn) with the F2
  overlay<->room switch in the debug overlay; overlay bindings readout
  and greybox-phase visibility (DECISIONS.md).
- **Requirement IDs:** GB-5..GB-9 (REQUIREMENTS_TRACEABILITY.md, all
  DONE with the green run; flipped in this ledger update).
- **Tests run:** TDD red run 52102032060 (commit 13651c9): "Headless
  scene load test" failed exactly as expected (implementation files
  absent, dynamic-load test compiles); the other five checks passed on
  the same run. Green run 52104947897 (implementation commit
  45d476d): success — every required check passed, "Headless scene
  load test" included; merged to main as squash c9a020c (PR #10).
  Local scans before push:
  terminology, secret, personal-data all clean (no Godot binary on
  this machine, hard build rule — import and tests run only in CI).
- **Rendered evidence:** n/a (owner exercises F1/F2/F3 and the
  movement feel on the Windows desktop export artefact).
- **Performance evidence:** n/a (no scene complexity yet).
- **Clean-room/licence check:** all new files original; scans green.
- **Known limitation:** the camera_toggle_view action is declared,
  listed and persisted by the remapper layer, but the controller
  toggles the view on the raw F1 key — rebinding the action does not
  yet affect the toggle; wiring the toggle through the action is a
  later slice.
- **Next:** owner playtest pass on the Windows desktop export
  artefact (F1/F2/F3, movement feel). No release tag exists yet
  (pre-v0.1.0 greybox), so the v0.1.0 gate (guide §6.2) remains the
  release step; main carries unreleased greybox commits until then.

## 2026-12-27 — Greybox App A step 1: scaffold (greybox/scaffold PR)

- **Change:** Owner decisions Q1-Q9 recorded (DECISIONS.md,
  assumptions log). Godot pinned to 4.8-stable (owner Q4). project.godot
  scaffold: Compatibility renderer, 1280x720 canvas_items/expand,
  main scene = debug overlay. Debug overlay scene + script (engine
  version/renderer/FPS, F3 toggle, dev builds only). icon.svg placeholder.
  export_presets.cfg with a Windows Desktop x86_64 preset for the export
  smoke (build/ gitignored). CI godot-import job activated on container
  godotengine/godot:4.8-stable; scene-load/domain-tests/export-smoke stay
  scaffolded with their App A step labels. .gitignore tracks
  export_presets.cfg, ignores build/.
- **Requirement IDs:** GB-1 (pinned Godot version), GB-2 (project
  scaffold + main scene), GB-3 (debug overlay), GB-4 (export preset for
  smoke test).
- **Tests run:** godot-import job in CI on the PR (headless
  `godot --headless --import` under 4.8-stable, .godot cache existence
  assert); the four bootstrap scan jobs rerun on the same push. Local
  scans: terminology, secret, personal-data, markers all clean; no engine
  binary on this machine (hard build rule), so import ran only in CI.
- **Rendered evidence:** n/a (overlay text visible only when the owner
  runs the editor/export on their Windows desktop).
- **Performance evidence:** n/a (no scene complexity yet).
- **Clean-room/licence check:** all new files original; scans green.
- **Result:** pass. First PR CI run 52069503790: godot-import FAILED at
  container init (godotengine/godot is not a published Docker image);
  all four scan jobs passed. Fix commit switched the job to the pinned
  community image barichello/godot-ci:4.8 (recorded in ATTRIBUTION.md);
  rerun 52069847051 on head 8333239: all five checks pass including a
  real headless Godot 4.8 import smoke. PR #3 squash-merged as 8c1c736.
- **Next:** App A step 2 (movement, camera, input remapping stub).

## 2026-12-27 — Repository bootstrap (phase 1)

- **Change:** Created repository skeleton and all phase-1 records:
  directory tree (guide §12), discovery docs, tracking files, QC docs,
  PR template, CI + release workflows, `.ci-required.txt`, scanner
  scripts (secrets, personal data, terminology), licence placeholders.
- **Requirement IDs:** BOOT-1..BOOT-8 (see REQUIREMENTS_TRACEABILITY.md).
- **Tests run:** CI run on first push: terminology scan, secret scan,
  personal-data scan, marker/docs checks. No game code exists; Godot jobs
  not yet declared required (DECISIONS.md 2026-12-27).
- **Rendered evidence:** n/a (no user-visible game change).
- **Performance evidence:** n/a.
- **Clean-room/licence check:** only original docs and standard licence
  texts; scans green.
- **Result:** pass. First push CI run 52066337331: terminology scan FAILED
  (the trail learning file named the banned product strings); markers,
  secrets and personal-data scans passed. Fix PR #1 (reworded learning)
  merged as 9bc9621; PR run 52066564071 and main run 52066697828 both
  SUCCESS (all four required checks passed). Branch protection on `main`
  enabled with the four required checks, linear history, no force pushes,
  conversation resolution.
- **Next decision needed:** owner answers Q1-Q9; greybox approval (Q7).
