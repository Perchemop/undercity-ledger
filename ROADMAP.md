# ROADMAP — The Undercity Ledger

Readiness percentages move **only from verified evidence** (guide §6.3).
Feature breadth % = in-scope capabilities with passing acceptance tests /
total in-scope capabilities. Ready-for-work % = capabilities with
human-approved research and an unblocked task / remaining capabilities.
Stub until after v0.1.0 (guide §0).

## Status snapshot

| Metric | Value | Evidence |
|--------|-------|----------|
| Phase | 2: Greybox, App A step 1 (scaffold) | this commit |
| Feature breadth | 0% | no game capabilities implemented |
| Ready-for-work | 0% | step 2 tasks not yet speced |

## Milestones (staged)

### Phase 1 — Discovery records and repo bootstrap

- [x] Directory skeleton (guide §12)
- [x] Discovery docs: project-brief, scope, inspiration, product-name,
      assumptions-and-questions
- [x] Tracking files: README, AGENTS, DECISIONS, ROADMAP, PROGRESS,
      REQUIREMENTS_TRACEABILITY, CHANGELOG, ATTRIBUTION, docs/tokens.md
- [x] QC docs: checklist, legal-checklist, licence manifest placeholder
- [x] PR template, CI workflow, release workflow, `.ci-required.txt`
- [x] Scanner scripts: secrets, personal data, terminology
- [x] Public GitHub repository created and CI green
- [x] Owner answers Q1-Q9 in docs/assumptions-and-questions.md
      (all resolved 27/12/2026, DECISIONS.md; Q7 greybox approved)

### Phase 2 — Greybox (current, owner-approved Q7; App A order)

- [x] App A step 1: Godot 4.8-stable pin, project.godot scaffold,
      debug overlay, Windows export preset, CI godot-import job
- [ ] App A step 2: movement, third-person camera, first-person offset
      test, input remapping stub
- [ ] App A step 3: pure domain dice/tag/damage module with unit tests
- [ ] App A step 4: Doorward, Lanternwright, Vaultshot kits level 1-6
      (owner Q9: these three first)
- [ ] App A steps 5-11: combat checks, Tomb of First Charter rooms,
      companion, hub corner, Ledger Keeper boss, performance/accessibility
      pass and greybox pass/fail report

### Phase 3+ — Vertical slice, content, polish, release (expanded after v0.1.0)

Guide §8.1 phases 3-8. `ROADMAP.md` becomes the exhaustive completion plan
after v0.1.0 with per-capability research gates (guide §2.3, §6.3).
