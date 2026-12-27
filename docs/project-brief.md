# Project Brief — The Undercity Ledger

[Decision] Original solo-first dungeon action RPG. Licensed delvers loot the
buried city Vesskar beneath Barrowgate; every salvage contract renews an old
debt.

## One-sentence purpose

A free, open-source, low-spec dungeon action RPG where solo players build
deep multiclass characters, aim attacks by hand, answer timed boss counters,
and clear hand-built dungeon districts for guilds, patrons and the town
council of Barrowgate.

## Primary player

[Decision] A solo player who enjoys:

- deep multiclass builds (up to three Ways, level cap 20, prestige tiers)
- manual aim that selects target, weak point and line of sight
- timed boss counters (300-350 ms telegraph windows in greybox)
- traps, locks, secrets and hand-built compact dungeons
- meaningful solo completion with an optional companion, never a required one

## Core fantasy and player promise

You are a licensed delver under contract. Barrowgate grew rich selling
salvage rights to Vesskar, a sealed city below. Districts open without keys,
traps reset, constructs patrol, and dead delvers return as marked husks.
The Ledger Keepers audit intruders, mark debts on skin, and collect payment
in memory, years or bodies.

Player promise: build check first, execution second. Your build decides hit
quality, damage, defence, counter power and quest access. Your hands decide
aim and timing. Failure is always explained by readable feedback (combat log
dice maths, graze spark, armour clang, telegraph shapes), never by silent
dice.

## Standalone game

[Decision] Standalone free-to-play open-source game on GitHub. Optional
Steam co-op only after the complete solo base game ships and interest is
proven. The base game is fully offline; any network feature (crash report,
update check) is optional, consent-based and never auto-sends.

## Engine and stack

[Assumption] Godot 4 (Compatibility renderer), GDScript first, Blender
low-poly art, Krita textures/UI, Audacity audio, Git/GitHub, jcode as the
coding agent. Exact Godot version is pinned before greybox starts
(`docs/assumptions-and-questions.md` Q4).

## Scope pointer

In-scope and out-of-scope capabilities are listed in `docs/scope.md`.
Design pillars, combat rules, economy and progression numbers live in the
project guide (game-guide.md) and are tracked in
`REQUIREMENTS_TRACEABILITY.md` as they are implemented.

## Status

Design v6 approved 26/12/2026. No build approved. Greybox starts only after
the project owner approves build start.
