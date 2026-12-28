# Ticket GB-10 — Greybox App A step 3: pure domain dice / tag / damage module

**Spec:** `docs/specs/greybox-step-3-domain-dice-tag-damage.md`
**Requirement IDs:** GB-10 (attack check + dice), GB-11 (damage
pipeline), GB-12 (tag synergy), GB-13 (headless test harness + CI job
goes real and required).

## Objective

Land the headless rules engine for combat: attack checks, the ordered
defence-layer damage pipeline, and the tag prime/detonate system —
pure functions over plain values, deterministic, unit-tested in CI
before any scene consumes them (guide §17: scenes never own hidden
rules).

## Target files

- `scripts/domain/combat_types.gd` (new) — shared enums/constants
- `scripts/domain/combat_dice.gd` (new) — d20 resolution, §III.34.1
- `scripts/domain/damage_pipeline.gd` (new) — defence layers, §III.34.2
- `scripts/domain/tag_system.gd` (new) — tag state machine, §III.34.4
- `tests/run_domain_tests.gd` (new) — headless harness, mirrors
  `tests/scene_load_test.gd`
- `.github/workflows/ci.yml` — uncomment + fix the `domain-tests` job
  (pinned checkout SHA, honest job name)
- `.ci-required.txt` — add the exact job name (required from first
  real run, DECISIONS 27/12 policy)
- `ROADMAP.md` — step 2 checked (shipped unrecorded via PR #10),
  snapshot row updated
- `PROGRESS.md`, `REQUIREMENTS_TRACEABILITY.md`, `CHANGELOG.md`,
  `DECISIONS.md` — records

## Dependencies

- Step 2 merged (pattern: pure domain static methods, headless test
  harness). None of this ticket's modules import presentation code.

## Acceptance criteria

Spec AC1–AC6 verbatim.

## Verification plan

1. **Red first (TDD, guide §5.6.4):** commit the harness + CI wiring
   with the implementation files **absent**; the harness must print an
   explicit `FAIL: <module> script missing` per module and exit
   non-zero. Push, watch the run, record the red run ID.
2. **Green:** implement the three modules; push; CI green; record the
   green run ID.
3. Local checks only (vibecheck guard blocks script execution):
   terminology + secret + personal-data scans run as **required CI
   checks** — the local pass is a literal `git grep` over the diff.
4. Merge gate: all required checks green on the PR head, head SHA
   verified, squash-merge as the Dev identity; traceability rows
   `REVIEW (green CI run pending)` in this PR, flipped to `DONE` with
   the squash ID in the ledger PR.

## Out of scope

Spec "Out of scope" section verbatim (parry/dodge/Break, resistance
checks, effect sources, companion, combat log, saves/loot/XP/economy,
AI, scenes).
