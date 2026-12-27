---
title: "Terminology scan bans the scan-listed legacy product names even in rule prose"
author: Perchemop
date: 2026-12-27
id: l-53c29fbf
scope: repo
status: active
src: agent
touches:
  - ".ci-required.txt"
  - ".github/PULL_REQUEST_TEMPLATE.md"
  - ".github/workflows/ci.yml"
  - ".github/workflows/release.yml"
  - AGENTS.md
  - ATTRIBUTION.md
  - CHANGELOG.md
  - DECISIONS.md
  - LICENSE-APACHE
  - LICENSE-MIT
---

## Decided
- The forbidden-terminology scan is a literal substring match, so even a sentence *describing* the ban (a sentence naming the banned terms directly) trips it. Rule prose must refer to "the scan-listed legacy tabletop/MMO vocabulary (guide Appendix B)" instead of naming the terms. docs/inspiration.md is the single exempt file (capability-level naming allowed there).
## In the code:
- scripts/scan-terminology.sh (TERMS array, exclusions: ':!*scan-terminology.sh' ':!docs/inspiration.md')
- AGENTS.md line ~59 uses the indirect wording.
## Watch out
- Any new doc that names the legacy products outside docs/inspiration.md will fail CI at push time, not at write time. Run `bash scripts/scan-terminology.sh` before committing docs.
