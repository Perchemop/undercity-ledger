# DECISIONS.md

Significant decisions with rationale. Newest first. Decisions require
project-owner approval; agents propose via `docs/process-feedback.md` or a
PR discussion. Labels `[Decision]` / `[Open]` / `[Assumption]` per the
guide.

## 2026-12-27: Repository bootstrap content and structure

- **Decision**: Bootstrap the public repository from design v6 (approved
  26/12/2026) with exactly the guide §0 after-discovery list: docs/
  discovery records, tracking files, PR template, CI and release
  workflows, and the guide §12 directory skeleton. No game code, no
  project.godot yet (greybox needs the owner's build-start approval,
  guide §0). Commit identity is the Dev account (Perchemop), matching the
  sibling-repo convention; the authorship gate workflow allows only the
  Dev account and Dependabot.
- **Rationale**: guide §0 requires the repo and records to exist and be
  committed before implementation; §5.5 rule 14 requires a Dev identity
  rather than personal attribution. A separate decision will record the
  Godot version pin and licence at the moment the owner answers
  assumptions-and-questions Q3/Q4.
- **Scope**: repo-wide bootstrap; no runtime code.

## 2026-12-27: Trail learnings committed in-repo

- **Decision**: Adopt trail (`.trail/learnings/`) as the cross-session
  learning log for this repository, committed with the changes they come
  from, per owner directive on 27/12/2026 ("use trail-code for this repo
  development").
- **Rationale**: multi-session agent development needs externalised state
  (guide §5.4.6); trail provides decision/ruled-out records next to the
  code without replacing the guide's authority.
- **Scope**: `.trail/` and `.claude/settings.json`; learnings are
  summaries only, never transcripts or secrets.

## 2026-12-27: CI authorship and scanner gates from bootstrap

- **Decision**: CI at bootstrap runs only what is meaningful without game
  code: terminology scan (guide Appendix B), secret scan, personal-data
  scan, marker/docs checks. Godot import/scene/domain-test jobs are
  scaffolded but skip (not pass) until the engine exists, and are declared
  in `.ci-required.txt` from the day they first run for real.
- **Rationale**: guide §4 requires the workflows to exist early and
  §5.5 rule 7 forbids reporting skipped jobs as runs; declaring
  not-yet-runnable jobs as required would block merges for a reason
  unrelated to the change.
- **Scope**: `.github/workflows/ci.yml`, `.github/workflows/release.yml`,
  `.ci-required.txt`, `scripts/scan-*.sh`, `scripts/scan-terminology.sh`.

## 2026-12-27: Licence placeholder pending owner choice

- **Decision**: Ship `LICENSE-MIT` and `LICENSE-APACHE-2.0` placeholders
  plus a README licence section that says "to be confirmed"; the dual
  licence choice (guide §2.2.9 recommendation: MIT OR Apache-2.0 for code)
  becomes final only with the owner's answer to Q3.
- **Rationale**: guide §8.1 phase 1 asks for a licence placeholder; the
  owner decides scope, licence and title (guide §18).
- **Scope**: `LICENSE-*`, `README.md`.
