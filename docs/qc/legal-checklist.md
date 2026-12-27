# Legal Checklist — The Undercity Ledger

Confirm before every public release (guide §2.5). This file is process
guidance, not legal advice; obtain qualified counsel before Steam
commercial release, trademark-adjacent naming or large public launch.

| Area | Check | Verified (date / evidence) |
|------|-------|----------------------------|
| Copyright | No proprietary source, assets or substantial copied text in tree | pending first release |
| Clean-room | No RE tools/output used as implementation input | pending first release |
| Trademarks | Product name/logo original; no vendor marks in UI or installers; title search current (docs/product-name.md) | pending first release |
| Trade dress | UI/art original expression; not slavish visual copy | pending first release |
| Patents | No known patented techniques where a public non-infringing alternative exists | pending first release |
| Licence | Game licence clear; NOTICE/ATTRIBUTION complete; contributor terms stated | pending first release |
| Secrets | No API keys, tokens or credentials in git or release binaries | CI gate: Secret scan |
| Privacy | Crash reports only with consent; documented scrub | pending feature |
| GitHub API | User-supplied token only; no embedded privileged bot token | CI gate: Secret scan |
| Research files | Public research = summaries + URLs; no scraped corpora | CI review + human gate |
| Claims | README/roadmap make no false certification, affiliation or clone claim | per release review |
| Export/crypto | If crypto/export-controlled code appears, document and comply | n/a (none planned) |
| Contributors | CONTRIBUTING.md states licence terms for PRs | README Contributing section (stand-in until CONTRIBUTING.md) |

## Terminology drift (guide §2.7, Appendix B)

The forbidden-terminology scan must pass for every release. Research notes
may name inspirations only in `docs/inspiration.md` at capability level;
shipped game, docs and marketing must not.
