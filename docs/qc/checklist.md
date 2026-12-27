# QC Checklist — The Undercity Ledger

Run for every task PR and every release. Evidence beats assertion: record
run IDs, not intentions (guide §8.2, App C).

## Per-task PR checklist

- [ ] Requirement IDs listed and linked in REQUIREMENTS_TRACEABILITY.md
- [ ] Acceptance criteria testable and met (real behaviour, no fake states)
- [ ] Tests added/updated; verified in CI (or named as not-run with reason)
- [ ] Rendered evidence attached for user-visible change (screenshot/video,
      720p check, controller/keyboard check, colour-blind check where
      relevant; guide II.30)
- [ ] Performance impact stated against guide §3 budgets
- [ ] Clean-room check passed: no proprietary material, no forbidden
      terminology, no unlicensed assets
- [ ] Licence/attribution updated (ATTRIBUTION.md +
      docs/assets/licence-manifest.md) when third-party material appears
- [ ] No secrets/personal data/absolute home paths
- [ ] Tracking files updated (ROADMAP, PROGRESS, CHANGELOG when user-visible)
- [ ] PR checklist in .github/PULL_REQUEST_TEMPLATE.md complete

## Greybox pass/fail (v0.1.0, guide §6.2)

- [ ] Movement/camera feel readable
- [ ] Manual aim + attack-check feedback understandable
- [ ] Counter fairness at 300-350 ms telegraph
- [ ] Pure Way solo clear: free flasks, paid flasks, no flasks
- [ ] Cross-Way faster, not safer
- [ ] Performance scene meets low-end budgets
- [ ] Attack feedback explanation test passes 9/10

Fail any two ⇒ redesign combat before content expansion.

## Release gates (every release, guide §2.5, §9.4)

- [ ] Full legal checklist (docs/qc/legal-checklist.md) confirmed
- [ ] Clean install from artefact; save migration tested if save version changed
- [ ] Licence manifest accurate; checksums published; no secrets in binaries
- [ ] Changelog + release notes (summary, Added/Changed/Fixed, known
      limitations, roadmap progress, artefacts + checksums, token metrics)
- [ ] Terminology scan green; asset-size budget scan green
- [ ] Title/trademark status unchanged or re-verified
