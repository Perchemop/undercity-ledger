---
title: Contract tests outrank ticket briefs
author: Perchemop
date: 2026-12-27
branch: greybox/step-2-movement-camera-input
id: l-efaa77a8
scope: repo
status: active
src: agent
touches:
  - tests/scene_load_test.gd
---

The greybox step-2 brief said `extends Node` for scripts/presentation/player_controller.gd, but the already-committed contract test tests/scene_load_test.gd pins the player root as CharacterBody3D and requires the attached script to parse (attached.is_valid()). A Node-based controller fails both: velocity, move_and_slide() and get_rid() do not exist on Node, so the script would not parse, and the root-type assertion would fail. Resolution: the contract test wins over the brief's wording — the controller extends CharacterBody3D and the deviation is flagged in the worker report instead of being silently absorbed. Rule: when a brief and a committed test conflict, satisfy the test; the red run is the referee. Related hand-written scene discipline: load_steps must equal exactly 1 + ext_resources + sub_resources (player.tscn is 7, test_room.tscn is 18), and because Godot assigns uids on first editor open, ext_resources are referenced by path only (DECISIONS.md 2026-12-27).
