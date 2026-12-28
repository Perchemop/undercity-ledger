# Ticket GB-15..GB-18 — Way kits (Doorward, Lanternwright, Vaultshot) level 1–6

Spec: `docs/specs/greybox-step-4-way-kits.md`

## Objective

Pure domain Way-kit layer: kit tables, skill-tree ledger, ability resolution
through the step-3 combat maths, headless tests + required CI job.

## Target files

- `scripts/domain/way_kits.gd` (new)
- `scripts/domain/way_tree.gd` (new)
- `tests/run_way_tests.gd` (new; SceneTree harness, tabs)
- `.github/workflows/ci.yml` (new required job)
- `.ci-required.txt` (exact job name)
- `REQUIREMENTS_TRACEABILITY.md`, `PROGRESS.md`, `CHANGELOG.md`,
  `DECISIONS.md` (records, two-stage status flow)

## Dependencies

Step 3 merged (GB-10..GB-13 DONE, squash `76294ee`); camera fix merged
(GB-14, squash `b3f471e`). No blocking dependencies.

## Acceptance criteria

Verbatim from the spec (AC1–AC4). TDD: red run must show the new way-kit
tests failing for the expected reason (script missing), then green with all
checks passing; red/green run IDs recorded in PROGRESS.

## Out of scope

Enemy dummy, UI, talents, refinements beyond the AP ledger, prestige II–III,
companion kits, presentation wiring.
