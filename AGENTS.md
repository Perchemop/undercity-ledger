# AGENTS.md — The Undercity Ledger

Guidance for AI coding agents (jcode and others) working on **The
Undercity Ledger**.

## Purpose

Build a free, open-source, solo-first, low-spec dungeon action RPG
(Godot 4, Compatibility renderer, GDScript first). The project guide
`game-guide.md` is the **single source of truth** for rules, scope and
discipline. Where this file and the guide conflict, the guide wins. No
agent may waive, weaken or "interpret around" a rule; changes go through
the project owner and `DECISIONS.md`.

## Current status

- Design v6 approved 26/12/2026. **No build approved.**
- Greybox (any game code) starts only after the project owner approves
  build start (guide §0, `docs/assumptions-and-questions.md` Q7).
- Repository bootstrap (discovery records, docs, CI, PR template) is the
  only phase-1 work. See `ROADMAP.md` and `PROGRESS.md`.

## Operating model

Every unit of work follows one cycle:

    Chat (plan + research) → Task (execute) → Pull Request (review) → CI →
    Merge → semver Release + release notes → update ROADMAP

- **Chat (Orchestrator):** discovery, public research, architecture, task
  briefs, roadmap. No large code dumps, no heavy local builds.
- **Task (Coder):** one bounded vertical slice; implement, test, commit,
  push, PR.
- **Main through PR only.** No direct pushes to `main` after bootstrap
  (bootstrap commit is the exception by construction).
- **GitHub Actions authored by the Dev identity** (Perchemop account).
  Models credited separately, never as people.
- **Verification result interpretation:** wait for CI completion; report
  SUCCESS/FAILURE/TIMEOUT/NO CHECKS honestly. Skipped or cancelled jobs
  are **not run**, never pass (guide §4).

## Hard build rule (adapted, guide §4.5)

No agent may run resource-intensive export/build/test batches locally
without project-owner approval. Local work is limited to: edit, read,
read-only git, small Godot editor checks, requested playtest builds. Heavy
verification runs in GitHub Actions.

## Clean-room rules (absolute, guide §2)

- Public black-box research only; original behavioural summaries + URLs on
  GitHub. No decompilation, no proprietary source/assets/text, no RE
  reports as implementation input.
- Implementation inspired only by public behaviour, public specs and
  `docs/inspiration.md` / `docs/scope.md`.
- All data models, commands, UI, fiction and interaction design are
  original. Third-party assets permissively licensed and listed in
  `ATTRIBUTION.md` + `docs/assets/licence-manifest.md`.
- **Terminology drift ban:** the scan-listed legacy tabletop/MMO
  vocabulary (guide Appendix B) is forbidden in shipped
  text, code comments, repo docs and marketing (scan list: guide Appendix
  B; enforced by CI `terminology-scan` job). Use the original terms
  (armour rating, Body/Reflex/Mind check, talent, refinement, prestige
  tier, Way, marks, and so on).
- Human gate: research notes need project-owner approval before large
  dependent Tasks (guide §2.3, §8.4).

## Engineering rules

- **Architecture:** command-centric simulation. Domain rules live in
  `scripts/domain/` as pure, headless-testable GDScript. Scenes present
  simulation, never own hidden rules. Stable snake_case IDs, never display
  names. Seeded loot. Save version field; separate character/world saves.
- **Never crash discipline:** invalid save/asset/data shows a recoverable
  error, never a silent wipe. Hostile numbers checked/saturating; bounded
  recursion. Crash fix ⇒ regression test that fails before the fix.
- **TDD where practical:** failing test first, minimum code to pass,
  refactor green. Verification through CI or a recorded script, never
  assertion.
- **Keep fixes narrow and tested.** One ticket, bounded files, no
  unrelated changes.
- **Secrets never committed.** No keys/tokens/credentials/personal data/
  absolute home paths in tree, history or release artefacts (CI gates:
  `Secret scan`, `Personal data scan`).
- **CI stays shared.** Feature PRs must not alter shared CI definitions
  without a separate issue/PR.
- **Track work on disk.** Specs in `docs/specs/`, tickets in
  `docs/tickets/`, team dialogue in `docs/team-log/`. Session history is
  never the source of truth.
- **Session prompt** (from guide §15): read game-guide.md, DECISIONS.md,
  ROADMAP.md, PROGRESS.md and the current task brief; state phase, scope
  lock, open decisions and assumptions; pick one bounded vertical slice;
  list requirement IDs, files, acceptance criteria, tests and definition
  of done; implement, test, record evidence, update tracking files, then
  stop for review.

## Godot notes (guide §17)

- Pin the exact Godot version before greybox; Compatibility renderer
  default; GDScript first.
- Debug overlay for FPS, draw calls, AI count, tag state, dice log.
- No netcode in the base game. Keep command routing / stable IDs /
  simulation separation as future co-op guardrails.

## Trail

`.trail/learnings/` holds what past sessions decided, tried and ruled out;
read it before exploring, and save new learnings with `trail note`
committed alongside their change. Run `trail check` before commit, push or
PR.
