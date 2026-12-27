---
title: Greybox scaffold decisions 2026-12-27
author: Perchemop
date: 2026-12-27
branch: greybox/scaffold
id: l-952521db
scope: repo
status: active
src: agent
touches:
  - project.godot
  - export_presets.cfg
---

Owner answered Q1-Q9 (greybox approved, Godot 4.8-stable pin, MIT + CC BY 4.0, six-Way canon with Doorward/Lanternwright/Vaultshot first). App A step 1: project.godot uses canvas_items/expand stretch and 1280x720 base (not viewport stretch; guide says 720p60 on low spec, canvas_items is the recommended non-pixel-art mode per Godot docs via context7). The terminology scan machine-checks only structurally distinctive terms; common words like feat/enhancement are review-time watch terms, which is why config/features PackedStringArray("4.8", "GL Compatibility") in project.godot does not trip the scan. export_presets.cfg must be tracked in git (it carries the export smoke preset) while build/ stays ignored. godot-import CI job runs godotengine/godot:4.8-stable container; no engine binary on the aarch64 dev machine per hard build rule, import verifies only in CI.
