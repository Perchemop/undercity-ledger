# PROGRESS.md

Work log. Each entry records what ran (CI run ID or verification note),
per guide §6.3. Newest first.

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
- **Result:** pass / blocked (fill after first CI run completes)
- **Next decision needed:** owner answers Q1-Q9; greybox approval (Q7).
