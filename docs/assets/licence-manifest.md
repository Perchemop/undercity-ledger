# Asset Licence Manifest — The Undercity Ledger

Per-asset licence record (guide §10, §2.2.8). Every asset file added under
`assets/` needs a row here and an entry in `ATTRIBUTION.md` in the same PR.

| Asset (path) | Type | Author/Source | Licence | Pinned version | Added (date, PR) |
|--------------|------|---------------|---------|----------------|------------------|
| (none yet) | | | | | |

## Rules

1. Original project assets (Blender/Krita/Audacity output by this project)
   get a row with "original, this project" and the applicable content
   licence once chosen (owner Q3).
2. Third-party assets: permissive licence only, pinned version, source
   URL, rollback path noted in the PR.
3. AI-generated mockups are never shipped without human redraw, licence
   review and this manifest entry (guide §2.7).
4. Export exclusion: this manifest is documentation; CI asset-size scan
   (when the engine exists) enforces size budgets per asset class.
