# Spec — Greybox App A step 4: Way kits (Doorward, Lanternwright, Vaultshot) level 1–6

Source of truth: game-guide.md (owner-owned, repo-external). Sections used:
III.33 (six Ways, prototype roster), III.33.2 (attributes, skill thresholds),
III.34.4 (tag synergy loop), III.34.2/III.34.3 (checks, parry, resistance),
III.35 (health/stamina/focus), Appendix A item 4, §14 item 6.
Numbers below are the implementation contract; the guide fixes the frame
(payoff multipliers, tag durations, cooldowns, AP economy) and this spec fills
original values inside that frame.

## Scope

Pure domain layer only, mirroring step 3's discipline:

- `scripts/domain/way_kits.gd` — the three prototype Way kits: per-Way
  attribute lean, resource model, and six core abilities unlocked one per
  Way level (1–6). Each ability declares: damage dice/flat, focus or stamina
  cost, cooldown ms, whether it primes a tag, whether it detonates a tag,
  and any non-tag control effect (pin, shove, brace).
- `scripts/domain/way_tree.gd` — prototype skill tree: Offence / Defence /
  Utility branches per Way, node cost 1–3 action points, branch mastery at
  6 action points spent in one branch, prestige tier I gate at 8 action
  points spent in the Way. 4 action points per character level (24 by level
  6). Nodes modify abilities (damage, cooldown, duration, payoff); no node
  is mandatory for any test path.
- Headless tests under `tests/` (SceneTree style, tabs, `_fail`/`_expect`,
  exit 0/1) wired as a new required CI job.

Ability design (one row per level, I = instant, A = activated, P = passive):

| Way | L1 | L2 | L3 | L4 | L5 | L6 |
|-----|----|----|----|----|----|----|
| Doorward | Shieldline Brace (A): armour +2 for 6000 ms, stamina 10 | Chain Haul (I): pull target 3 m, damage 2d4+Might, primes Cracked | Shove (I): push 4 m + stamina drain 15, primes Exposed | Counter-hit (P): brace-blocked hit ripostes 1d6+Might, primes Cracked | Door Holder (A): root self 3000 ms, armour +4, aura snare-free zone | Bulwark Slam (I): 3d6+Might, detonates Resonant |
| Lanternwright | Light Lance (I): 2d6+Intellect ranged, primes Lit | Kindled Mend (A): heal 2d8+Spirit, focus 12, cooldown 8000 ms | Flare (A): 1d6+Intellect area 3 m, primes Lit, obscurement 2000 ms | Lamp Ward (A): ward +6 for 12000 ms, focus 8 | Cleanse (I): strip one control effect + heal 1d6, focus 6 | Radiant Verdict (I): 4d6+Intellect, detonates Exposed |
| Vaultshot | Manual-aim Bolt (I): 2d6+Agility, primes Cracked, aim 900 ms | Harpoon Pin (I): immobilise 2500 ms, no tag | Weak-point Read (P): +30% damage vs Cracked/Exposed targets, no tag consumed | Resonant Tip (I): 1d8+Agility, detonates Resonant | Winch Retreat (A): self-dash 6 m away, stamina 12 | Tidal Volley (I): 3d6+Agility area 2 m, detonates Soaked |

Tag contract (reuses step-3 `tag_system.gd` unchanged): primes/detonations go
through `tag_system.prime` / `tag_system.detonate`; detonator cooldown 6000 ms
starts even on a miss, tag remains; duration 8000 ms standard (5000 ms boss);
max 3 distinct tags; same tag refreshes, no stacking; one detonation consumes
one tag. Detonation payoffs: self 120%, companion 135%, cross-Way 150%; boss
diminishing 100%/80%/60% within 10 s; boss conversions per step-3 constants.
"Same-Way ability chain is not detonation" — an ability whose prime and
detonate list the same tag in one use resolves as prime only.

Non-tag control effects (brace, shove, pin, dash) are plain state on the
actor/enemy record; they never create or consume tags.

## Non-goals

- Enemy dummy, armour-rating feedback loop, combat log (step 5).
- Any UI: skill-tree screen, belt slots, ability icons, respec screen.
- Talents (character levels 1/3/6/9/12/15/18), refinements beyond the AP
  ledger, prestige tiers II–III, companion kits (steps 7–8).
- Presentation wiring of abilities to input; the player controller is
  untouched by this slice.

## Requirements (traceability GB-15..GB-18)

- **GB-15 Way roster and kits.** `way_kits.gd` exposes the three prototype
  Ways with: attribute lean (Doorward Might/Vitality, Lanternwright
  Intellect/Spirit, Vaultshot Agility/Perception-skill lean), resource bases
  (health/stamina/focus), and the six-level ability table above. Unknown Way
  or level outside 1–6 is rejected, never propagated.
- **GB-16 Skill tree ledger.** `way_tree.gd`: spend(ledger, node, ap_pool) with node
  cost 1–3, reject over-spend and unknown nodes, branch mastery flag at 6 AP
  in a branch, prestige-tier-I eligibility at 8 AP in the Way, refunds only
  via the respec entry point (prototype: free, full refund).
- **GB-17 Ability resolution against step-3 combat maths.** Resolving an
  ability produces: an attack/damage record via `combat_dice` +
  `damage_pipeline`, tag primes/detonations via `tag_system` with correct
  payoff multiplier selection (self/companion/cross-Way), and non-tag control
  state. A detonator on cooldown resolves as no-detonation, tag retained.
- **GB-18 CI goes real.** New required workflow job "Way kit unit tests
  (GB-15..GB-18)" running `godot --headless --script tests/run_way_tests.gd`;
  `.ci-required.txt` gains the exact job name.

## Acceptance criteria

1. AC1 (GB-15): kit table for all three Ways × levels 1–6 resolves; unknown
   Way and level 0/7 rejected without script error.
2. AC2 (GB-16): a 24-AP ledger can buy a full branch (6 AP) + mastery, an
   8-AP Way total flags prestige tier I, and an over-spend or 0-cost/4-cost
   node is rejected.
3. AC3 (GB-17): a Doorward Chain Haul on a fresh state primes Cracked; a
   Resonant detonation by Doorward pays self 120%; a Lanternwright
   detonation of a Vaultshot-primed tag pays cross-Way 150%; a detonator
   inside its 6000 ms cooldown resolves with tag retained.
4. AC4 (GB-18): CI green with the new required job present and listed in
   `.ci-required.txt`.

## Verification

Headless only: `tests/run_way_tests.gd` (SceneTree harness, dynamic
`load(path).new()`, no `class_name` coupling in tests, tabs, exit 0/1).
New CI job; all scans unchanged and must stay green. Records follow the
two-stage flow: REVIEW (green CI run pending) then DONE with the squash ID.
