# DECISIONS.md

Significant decisions with rationale. Newest first. Decisions require
project-owner approval; agents propose via `docs/process-feedback.md` or a
PR discussion. Labels `[Decision]` / `[Open]` / `[Assumption]` per the
guide.

## 2026-12-28: commit identity supersedes bootstrap entry — "Undercity Ledger Dev" <dev@example.com>

- **Decision**: repository-local git identity becomes
  `user.name "Undercity Ledger Dev"`, `user.email dev@example.com`,
  superseding the 2026-12-27 bootstrap entry ("Commit identity is the
  Dev account (Perchemop)"). The pushing GitHub account is unchanged
  (Perchemop), so the branch-protection authorship gate (Dev account +
  Dependabot only) is unaffected. Owner-directed during the step-4
  slice after `ci.sh` refused the old identity (guide II.26.7 requires
  `<App Name> Dev`, the app name — not the account name).
- **Rationale**: ci.sh's identity gate enforces guide II.26.7 literally
  (`user.name` must end in `Dev`); the bootstrap deviation predates that
  enforcement being exercised in this repo. Guide wins on conflicts;
  the deviation is recorded here rather than waived silently. The two
  unpushed step-4 branch commits were rewritten to the new identity
  (no pushed history was modified).
- **Scope**: git metadata only; no runtime code, no pushed-history
  rewrite (earlier commits keep their original authorship).

## 2026-12-28: repo commands require explicit cd preflight (owner-directed)

- **Decision**: every repository command in agent sessions starts with
  the preflight `cd ~/undercity-ledger && pwd && git rev-parse
  --show-toplevel && git remote -v && ci.sh status` before any `ci.sh`
  run; the OpenCode shell tool's `workdir` parameter is not trusted.
  Recorded in docs/process-feedback.md (2026-12-28 entry) and as a trail
  learning.
- **Rationale**: ~40 identical failed `ci.sh` calls ran from the home
  directory ("not inside a git repository") because the runtime dropped
  the workdir option; the owner stopped the retry loop and mandated the
  explicit-cd rule.
- **Scope**: session process only; no repo code affected.

## 2026-12-28: step-3 domain rules — per-Way detonation cooldown, CombatTypes shared constants, deterministic time

- **Decision**: (1) The 6 s detonation cooldown is tracked per source
  Way (`state.cooldowns[source_way]`), not as one global cooldown.
  (2) Shared constants and hostile-input helpers live in
  scripts/domain/combat_types.gd as `class_name CombatTypes` (a global
  class registered during CI import); the three rule modules carry no
  `class_name` and are loaded by path from tests, so the harness
  compiles while the implementation is absent (TDD red). (3) All time
  is explicit milliseconds injected by the caller — the domain never
  reads the clock. (4) `detonate()` takes `target_way` and matches the
  tag by (tag, way); a same-Way chain returns `not_a_detonation` with
  no consumption and no cooldown.
- **Rationale**: (1) A single global timer would make the boss 100/80/60
  chain unreachable — a second boss detonation inside 6 s would be
  rejected before the window logic runs; per-Way cooldowns satisfy the
  guide's cooldown rule and the diminishing-payoff chain together.
  (2) Path-loading kept the red phase honest: run 52243146889 failed
  with exactly three "script missing" errors. (3) Determinism: the
  harness and future replay tests must be reproducible; the damage
  pipeline receives an injected RandomNumberGenerator only for
  obscurement. (4) Matches the harness contract exactly; `target_way`
  removes the dead-parameter ambiguity.
- **Scope**: scripts/domain/*.gd, tests/run_domain_tests.gd,
  docs/tickets/GB-10-domain-dice-tag-damage.md.

## 2026-12-28: step-3 review round 1 — six tag kinds restored, natural-20 auto-hit, finite guards, contract errata recorded

- **Decision**: Reviewer round 1 (REQUEST CHANGES) resolved: (1) Soaked
  restored as the sixth primable tag (KNOWN_TAGS in the guide's listed
  order); (2) natural 20 is an automatic hit regardless of armour
  rating, judged before the margin bands (critical threat unchanged);
  (3) safe_int/safe_float reject non-finite floats — INF/NaN fall back
  to the default instead of propagating; (4) the four traceability rows
  return to REVIEW (green CI run pending) until the merge records the
  squash ID. Contract errata are recorded (and in the spec's new Errata
  section) rather than silently diverged: flag-based blocked outcome
  (no OUTCOME_BLOCKED — a fully blocked hit keeps outcome "hit" with
  blocked true), scalar type_reduction/energy_resistance pre-resolved
  by the caller, detonate signature taking base_damage instead of rng,
  state shape {tags, cooldowns, boss_log} with per-entry way and a way
  parameter on prime, no_active_tags also starting the Way cooldown,
  unknown source paying 1.0x, the consumed tag not echoed, and graze
  feedback coming from the dice stage.
- **Rationale**: AC1 and AC3 are the guide's binding contract — the
  initial implementation dropped a tag kind and let natural 20 degrade
  to a graze; the reviewer caught both plus an NaN propagation path
  (floori over NaN is platform garbage). OUTCOME_BLOCKED is deferred to
  the step 7-8 combat-check slice if a distinct outcome value proves
  needed; the harness pins the flag semantics meanwhile.
- **Scope**: scripts/domain/combat_types.gd, combat_dice.gd;
  tests/run_domain_tests.gd; REQUIREMENTS_TRACEABILITY.md;
  docs/specs/greybox-step-3-domain-dice-tag-damage.md (Errata).

## 2026-12-28: game-guide.md 28/12 update reviewed; repo records synced

- **Decision**: The project owner updated `~/game-guide.md` on
  28/12/2026 (1198 lines; design v6 unchanged). Full review done; deltas
  applied to the repo: (1) agent runtime is **OpenCode**, not jcode —
  the owner switched back on 27/12/2026 because jcode kept stalling and
  locking out use (guide §Runtime); AGENTS.md and
  docs/current-model-map.md updated, the Q5 jcode record kept as
  history. (2) The guide's "Status" line ("No build approved. Greybox
  starts only after the project owner approves build start") is stale
  relative to the recorded Q7 approval (entry below, 2026-12-27); the
  repo AGENTS.md status section now reflects the approval and steps 1–2
  complete. The guide file itself is owner-owned; the proposed
  replacement text is below for owner approval — agents do not edit the
  guide. (3) The 28/12 inspiration notes (Bellfall VFX, multiplayer
  eight words, unslop castle siege, graphics thirteen terms) and four
  27/12 notes not yet recorded (Mythic Valour clouds, game-feel nine
  words, scary twelve words, Emberbound colour-pop) are recorded at
  capability level in docs/inspiration.md. (4) The workflow-polish
  audit package (repo-local skills, `tools/verify`, evidence loop) is
  deferred: guide §19 requires zero marketplace skills/plugins for
  greybox and §15 forbids installing skills without owner approval plus
  licence/security check; tracked as backlog in PROGRESS.md to revisit
  when a slice needs rendered-evidence tooling. (5) CI coverage
  confirmed compliant as-is: the phased scaffold policy (2026-12-27
  entry) stands; the asset-size scan activates at the first greybox
  asset commit; export verification runs through release-export.yml
  plus the scaffolded export-smoke job. (6) Trail adoption completed
  for the OpenCode runtime: the previously uncommitted AGENTS.md trail
  context block and the new `opencode.json` (trail MCP via `trail mcp`;
  no machine-specific paths, house rule 12) are committed here;
  `.claude/settings.json`, `.trail/hook.cjs` and the learnings were
  already tracked; per-user/generated artefacts stay ignored
  (`.git/info/exclude`, `.trail/.gitignore`).
- **Proposed guide text** (owner may apply or reject): replace the
  Status line with "Status. Design v6 approved 26/12/2026. Greybox build
  start approved by the owner 27/12/2026 (Q7, conditional on gates
  passing). Steps 1–2 merged; next: owner playtest, then Appendix A
  step 3."
- **Rationale**: the guide is the single source of truth but is
  owner-owned ("changes go through project-owner approval and
  DECISIONS.md"); the repo tracking files are the working record and
  must not contradict the recorded decisions. Runtime and status drift
  between guide and repo would confuse every future session (guide
  §5.4.6).
- **Scope**: AGENTS.md (edits + trail block), docs/current-model-map.md,
  docs/inspiration.md, this file, PROGRESS.md, CHANGELOG.md,
  opencode.json. No code, no CI, no guide edit.

## 2026-12-27: Debug overlay visible in greybox builds

- **Decision**: `scripts/presentation/debug_overlay.gd` sets
  `visible = true` unconditionally for the greybox phase, replacing the
  step-1 dev-builds-only gate (GB-3). Re-gate to debug-builds-only
  before v0.1.0.
- **Rationale**: CI release exports are not debug builds, so an
  `OS.is_debug_build()` gate would hide telemetry from anyone
  installing the export artefact; greybox builds are internal test
  artefacts, so visibility wins over fidelity. The overlay is also the
  greybox verification instrument (guide §17), and the owner's
  playtest pass on the Windows desktop target installs export
  artefacts.
- **Scope**: `scripts/presentation/debug_overlay.gd`; ticket GB-5. The
  pre-v0.1.0 re-gate is a recorded follow-up, not done here.

## 2026-12-27: Step-2 test strategy: dynamic load, no class_name in tests

- **Decision**: `tests/scene_load_test.gd` reaches `Movement` and
  `InputRemapper` via `load(path).new()` and dynamic calls, never by
  class name, so the test script compiles and runs while the
  implementation files are absent — that is what makes a true TDD red
  run possible. The implementation scripts do use `class_name`
  (`Movement`, `InputRemapper`); the global class cache they rely on is
  built by `godot --headless --import` in the CI scene-load job before
  the test runs.
- **Rationale**: repo adaptation of guide §5.6.4 — CI is the referee;
  no local Godot runs (hard build rule). A test that referenced the
  classes by name could not even compile before the implementation
  existed, so the red run could not be recorded; dynamic loading keeps
  red and green in one headless test file.
- **Scope**: `tests/scene_load_test.gd`, `scripts/domain/movement.gd`,
  `scripts/presentation/input_remapper.gd`,
  `.github/workflows/ci.yml` (scene-load job); ticket GB-5.

## 2026-12-27: Hand-written scenes reference resources by path, not uid

- **Decision**: `scenes/greybox/player.tscn` and
  `scenes/greybox/test_room.tscn` omit `uid=` headers and reference
  `ext_resource`s by path only. The pre-existing
  `scenes/ui/debug_overlay.tscn` keeps its uid.
- **Rationale**: Godot assigns uids on first editor open; path-only
  references are stable for CI import and headless tests, and avoid uid
  collisions between hand-written files. No agent runs the Godot editor
  locally (hard build rule), so uids cannot be generated or reconciled
  deterministically on this machine.
- **Scope**: `scenes/greybox/player.tscn`,
  `scenes/greybox/test_room.tscn`; ticket GB-5.

## 2026-12-27: F2 test-room switch satisfies the spec's launch requirement

- **Decision**: the step-2 spec lists launching the test room "via
  scene argument or run target"; the debug overlay's F2 switch (overlay
  main scene <-> test room, which carries its own overlay instance) is
  the greybox equivalent, so no separate run target or launch argument
  machinery is needed.
- **Rationale**: keeps the slice bounded — the overlay is already the
  main scene (project.godot unchanged), and F2 gives a keyboard path
  into the test room for the owner's readability check (guide §6.2)
  without new launch plumbing; the test room carries its own overlay
  instance so telemetry survives the switch.
- **Scope**: `scripts/presentation/debug_overlay.gd`,
  `scenes/greybox/test_room.tscn`; ticket GB-5.

## 2026-12-27: Owner decisions Q1-Q9 and greybox start approval

- **Decision**: The project owner answered all nine open questions on
  27/12/2026 and approved the greybox build start. Recorded verbatim:
  Q1 working title *The Undercity Ledger* approved; Q2 Way names approved
  (Doorward, Trapwise, Lanternwright, Floodcaller, Bellringer, Vaultshot);
  Q3 licence MIT (code) + CC BY 4.0 (original assets/design docs); Q4 pin
  Godot 4.8 stable; Q5 jcode v1.12.0 (770a7a7be), 91 skills, recorded in
  docs/current-model-map.md; Q6 test/authoring PC recorded (this aarch64
  container: Kryo-4XX-Gold/Silver 8-core, 2.7 GiB RAM, virtual display
  GPU) plus owner-stated Windows desktop for play; Q7 greybox build start
  approved conditional on gates passing; Q8 primary platform this Linux
  machine, Windows desktop as play target, Dev identity unchanged
  (Perchemop); Q9 six-Way table approved as canon, greybox order
  Doorward, Lanternwright, Vaultshot first.
- **Rationale**: closes every blocker in docs/assumptions-and-questions.md
  Q1-Q9; Q7 approval lifts the guide §0 no-code gate for the greybox
  phase. Godot 4.8-stable exists on the official archive, so Q4 is
  directly actionable.
- **Scope**: title, Way names, licence choice, engine pin, environment
  records, greybox authorisation, canon kit order.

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
