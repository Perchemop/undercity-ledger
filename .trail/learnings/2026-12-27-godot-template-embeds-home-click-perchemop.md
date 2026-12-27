---
title: Godot template binaries embed upstream build path /home/click
author: Perchemop
date: 2026-12-27
branch: fix/export-output-dir
id: l-godot-home-click
scope: repo
status: active
src: agent
touches:
  - scripts/scan-release-assets.sh
---

The release-asset scan (guide II.29) failed run 52083468199 on
`/home/click` inside the exported ARM64 binary. Verified this string is
baked into the official upstream `Godot_v4.8-stable_linux.arm64`
template binary itself (godotengine/godot-builds 4.8-stable, byte
offset 113064062): it is the Godot project's own build machine path,
not build-host personal data. Every Godot export embeds the template
binary, so exports of any Godot project will contain it. Added
`/home/click` to the scan allowlist with a provenance comment. If a
future Godot upgrade introduces a different embedded path, the scan
will fail again and the new string needs the same upstream
verification before allowing it.
