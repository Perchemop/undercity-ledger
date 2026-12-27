# ROADMAP — The Undercity Ledger

Readiness percentages move **only from verified evidence** (guide §6.3).
Feature breadth % = in-scope capabilities with passing acceptance tests /
total in-scope capabilities. Ready-for-work % = capabilities with
human-approved research and an unblocked task / remaining capabilities.
Stub until after v0.1.0 (guide §0).

## Status snapshot

| Metric | Value | Evidence |
|--------|-------|----------|
| Phase | 1: Discovery records + repo bootstrap | this commit |
| Feature breadth | 0% | no game capabilities implemented |
| Ready-for-work | 0% | no greybox approval yet (Q7 open) |

## Milestones (staged)

### Phase 1 — Discovery records and repo bootstrap (current)

- [x] Directory skeleton (guide §12)
- [x] Discovery docs: project-brief, scope, inspiration, product-name,
      assumptions-and-questions
- [x] Tracking files: README, AGENTS, DECISIONS, ROADMAP, PROGRESS,
      REQUIREMENTS_TRACEABILITY, CHANGELOG, ATTRIBUTION, docs/tokens.md
- [x] QC docs: checklist, legal-checklist, licence manifest placeholder
- [x] PR template, CI workflow, release workflow, `.ci-required.txt`
- [x] Scanner scripts: secrets, personal data, terminology
- [x] Public GitHub repository created and CI green
- [ ] Owner answers Q1-Q9 in docs/assumptions-and-questions.md
- [ ] **Human gate: owner approves greybox build start (Q7)**

### Phase 2 — Greybox v0.1.0 (blocked on Q7; App A order)

1. Project scaffold: pinned Godot version, project.godot, export smoke
   test, debug overlay
2. Movement, third-person camera, first-person offset test, input remapping
   stub
3. Pure domain dice/tag/damage module with unit tests
4. Doorward, Lanternwright, Vaultshot ability kits (levels 1-6)
5. Enemy dummy, armour rating, graze/blocked/critical feedback, combat log
6. Parry/dodge hybrid checks, boss telegraph, Break meter
7. Tomb of First Charter greybox rooms: trap, lock, secret door, rest/revive
8. Companion follow/attack/revive
9. Hub corner: contract board, vendor, respec, save/load
10. Ledger Keeper auditor boss
11. Performance scene, accessibility pass, playtest script, pass/fail report

Greybox pass/fail gates and v0.1.0 release: guide §6.2. Failing any two
gates requires combat redesign before content expansion.

### Phase 3+ — Vertical slice, content, polish, release (expanded after v0.1.0)

Guide §8.1 phases 3-8. `ROADMAP.md` becomes the exhaustive completion plan
after v0.1.0 with per-capability research gates (guide §2.3, §6.3).
