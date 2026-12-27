# PROGRESS.md

Work log. Each entry records what ran (CI run ID or verification note),
per guide §6.3. Newest first.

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
