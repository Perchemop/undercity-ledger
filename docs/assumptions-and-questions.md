# Assumptions and Questions — The Undercity Ledger

Living register of assumptions and open questions. Update, do not rewrite
history. Resolved items move to `DECISIONS.md` with the owner decision.

## Assumptions

| # | Assumption | Basis | Risk if wrong |
|---|------------|-------|---------------|
| A1 | Godot 4 with Compatibility renderer is the right engine target for 720p60 on integrated graphics and this machine's resources | [Assumption] recorded at discovery; low-spec budgets in guide §3 | Wrong renderer/perf model discovered at greybox; mitigation: performance scene test is greybox gate 7 |
| A2 | GDScript is fast enough for domain rules; C# only if profiling proves need | Guide §3 default | Hot-loop rework late; mitigation: central systems tick, data-oriented tags where profiler proves need |
| A3 | Blender/Krita/Audacity are the art/audio tools | Guide §3 | Toolchain switch mid-project; mitigation: art direction docs stay tool-agnostic |
| A4 | The development machine (Linux, aarch64 container, 2.7 GiB RAM, virtual display GPU) can edit scenes but must not run heavy builds locally | Machine record | Editor OOM/crash; mitigation: hard build rule, CI does export/heavy verification |
| A5 | Exact test PC is a desktop with 4 GB VRAM GPU; CPU/RAM/model unstated | Guide §3 [Open] | Performance budget unverifiable; must record before greybox (Q6) |
| A6 | Free CI minutes on GitHub Actions public repo suffice for import smoke, headless scene load, domain tests and export smoke | Guide §4.6 | Minutes exhausted; mitigation: early export presets kept minimal |
| A7 | Trail learnings (`.trail/`) are committed and useful for multi-session continuity | Owner directive 27/12/2026 | None; process only |

## Open questions for the project owner

| # | Question | Blocks | Needed by |
|---|----------|--------|-----------|
| Q1 | Approve working title *The Undercity Ledger*, or rename? | Public launch, marketing | Before first public release |
| Q2 | Approve Way names (Doorward, Trapwise, Lanternwright, Floodcaller, Bellringer, Vaultshot), or rename? | Ability kits, docs | Before greybox Way kits (guide App A step 4) |
| Q3 | Choose licence: recommendation is MIT (code) + CC BY 4.0 (original assets/design docs), name/trademark reserved; alternative GPL-3.0 | Repo licence files | Before first public release |
| Q4 | Confirm exact Godot 4.x version to pin | project.godot, CI image, export presets | Before greybox scaffold (App A step 1) |
| Q5 | Confirm jcode version and skill format in use | docs/current-model-map.md | Before first Task cycle |
| Q6 | Record exact test PC CPU/RAM/GPU | Performance budgets, greybox gate 7 | Before greybox performance scene |
| Q7 | Approve greybox build start (no code before this gate) | Everything in greybox phase | Now |
| Q8 | Confirm primary local platform (this Linux machine?) and Dev git identity (Perchemop account, "Ledger Dev" commit identity?) | Commits, CI authorship gate | Before first push |
| Q9 | Approve the six-Way table as the canon kit list (guide III.33) | Character system | Before greybox Way kits |

## Resolved (log)

- 2026-12-27: Repo bootstrap executed from design v6 (approved 26/12/2026)
  per guide §0 after-discovery list. Discovery answers were already
  recorded in the guide; no new questions were raised during bootstrap.
