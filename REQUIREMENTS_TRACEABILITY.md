# REQUIREMENTS_TRACEABILITY.md

Maps requirement IDs to source (guide section), implementation location and
verification. Every task PR links requirement IDs; every implemented
requirement has at least one test or recorded verification (guide §8.2).

## Bootstrap requirements (phase 1)

| ID | Requirement | Source | Implementation | Verification | Status |
|----|-------------|--------|----------------|--------------|--------|
| BOOT-1 | Directory skeleton per guide §12 | guide §12 | repo tree | this commit; CI marker check | DONE |
| BOOT-2 | Discovery docs committed, no private guide | guide §0 | docs/project-brief.md, scope, inspiration, product-name, assumptions-and-questions | CI marker check; human review | DONE |
| BOOT-3 | Tracking files present | guide §11 | README, AGENTS, DECISIONS, ROADMAP, PROGRESS, REQUIREMENTS_TRACEABILITY, CHANGELOG, ATTRIBUTION, docs/* | CI marker check | DONE |
| BOOT-4 | PR template per guide §8.3 | guide §8.3 | .github/PULL_REQUEST_TEMPLATE.md | file exists (CI marker check) | DONE |
| BOOT-5 | CI workflow early: import smoke, scene load, domain tests, licence manifest, terminology, asset size, export smoke | guide §4 | .github/workflows/ci.yml | CI run on push; game-code jobs scaffolded, not yet required | DONE (scaffold) |
| BOOT-6 | Release workflow: semver tags, artefacts, release notes, checksums | guide §4 | .github/workflows/release.yml | workflow validates on push; real run at first tag | DONE (scaffold) |
| BOOT-7 | Legal gates: secrets, personal data, terminology scans | guide §2.5, II.29, App B | scripts/scan-*.sh + CI jobs | CI run on push; self-tests in workflow | DONE |
| BOOT-8 | Licence placeholder | guide §8.1.1 | LICENSE-MIT, LICENSE-APACHE-2.0, README licence section | human review; owner Q3 | DONE (placeholder) |

## Game requirements

Not yet opened. Greybox requirement IDs (GB-*) are created per task when
the owner approves build start (Q7). Guide §6.2 defines the v0.1.0 scope;
each task adds its requirement IDs here with test and evidence links.
