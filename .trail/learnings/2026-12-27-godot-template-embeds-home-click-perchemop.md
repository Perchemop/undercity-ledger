---
title: Godot template binaries embed an upstream build-machine home path
author: Perchemop
date: 2026-12-27
branch: fix/scan-godot-template-path
id: l-godot-home-click
scope: repo
status: active
src: agent
touches:
  - scripts/scan-release-assets.sh
---

The release-asset scan (guide II.29) failed run 52083468199 on an absolute
home path embedded inside the exported ARM64 binary. Verified this string is
baked into the official upstream `Godot_v4.8-stable_linux.arm64` template
binary itself (godotengine/godot-builds 4.8-stable, byte offset 113064062):
it is the Godot project's own build machine path, not build-host personal
data. Every Godot export embeds the template binary, so exports of any Godot
project will contain it.

The exact value lives only in the `HOME_ALLOW` entry of
`scripts/scan-release-assets.sh`, next to its provenance comment; that script
is excluded from the tracked-files personal-data scan because it carries the
patterns themselves. Do not reproduce the literal in tracked docs or
learnings — guide II.29.1: a document may describe the defect, it must not
reproduce the value (same precedent as PR #1, which reworded a trail
learning that tripped the terminology scan).

If a future Godot upgrade introduces a different embedded path, the scan
will fail again and the new string needs the same upstream verification
(official template binary from godotengine/godot-builds, byte-offset proof)
before it is allowlisted.