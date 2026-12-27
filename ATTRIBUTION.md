# ATTRIBUTION

Third-party material in this repository, with licences. Every asset and
external code addition must appear here and in
`docs/assets/licence-manifest.md` (guide §2.2.8, §10).

## Code

| Item | Licence | Notes |
|------|---------|-------|
| (project code) | MIT | All current game code and text is original project work |
| CI container image `barichello/godot-ci:4.8` | MIT (abarichello/godot-ci) | Runtime-only: Docker image used by the godot-import CI job; contains Godot 4.8 (MIT) and export templates. Not distributed in game builds. Pinned tag, third-party community image (guide §5.6 runtime dependency) |

## Assets

| Item | Path | Licence | Source |
|------|------|---------|--------|
| (none yet) | | | |

## Licence texts

| File | Licence |
|------|---------|
| `LICENSE-MIT` | MIT License (standard text) |
| `LICENSE-APACHE-2.0` | Apache License 2.0 (standard text) |

## Rules for additions

1. Identify the primary source before adding external material (guide §25).
2. Check licence and security; permissive licences only unless the owner
   approves otherwise.
3. Record the pinned version and the rollback path.
4. Add an entry here and in the licence manifest in the same PR.
5. AI-generated mockups are reference only; never ship as final assets
   without human redraw, licence review and a manifest entry (guide §2.7).
