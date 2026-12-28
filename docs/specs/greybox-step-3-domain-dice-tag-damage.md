# Spec — Greybox App A step 3: pure domain dice / tag / damage module

Guide sources (line numbers are the current game-guide.md):

- §14 item 5 (line 606): the step is the "domain dice/tag/damage
  module with tests" — the headless rules engine under `scripts/domain/`.
- §17 (line 645): domain rules are **pure and testable headlessly**;
  scenes present the simulation and never own hidden rules; the debug
  overlay will show tag state and a dice log (presentation wiring is a
  later step — see Non-goals).
- §III.34.1 (lines 721–728): attack check formula, natural 1 / natural
  20, graze band, critical threat/confirmation, critical guard, the
  no-silent-whiff feedback rule, and the five feedback reasons.
- §III.34.2 (lines 730–735): the defence-layer order and the blindside
  block list.
- §III.34.4 (lines 755–768): the tag loop, payoff multipliers, duration,
  max-3 cap, detonator cooldown, boss diminishing returns and boss
  conversion.
- §III.31 pillar 1 (line 661): build checks first, execution second —
  the check decides hit quality, damage, defence and counter power.
- Appendix B terminology (line 183): original terms only — armour
  rating, obscurement, critical guard, blindside, dodge rating. The
  watched/banned legacy vocabulary is enumerated in the guide's
  Appendix B and must never appear in code or docs; the terminology
  scan enforces it (this spec deliberately does not restate it).

## Scope

A pure headless rules engine under `scripts/domain/`, in the style of
`scripts/domain/movement.gd`: no node access, no `Input`, no scene-tree
dependency; instance methods on `RefCounted`; deterministic through an
injected `RandomNumberGenerator` seed and an explicit time parameter.
Three modules plus the test harness and the CI job that runs them.

### In scope

1. **Combat types** (`scripts/domain/combat_types.gd`) — shared enums
   and constants only, no logic:
   - `AttackOutcome`: `CRITICAL_THREAT`, `HIT`, `GRAZE`, `BLOCKED`,
     `MISS`.
   - `FeedbackReason` (no silent whiff, line 724): `CLEAN_HIT`,
     `GRAZE_SPARK`, `ARMOUR_CLANG`, `OBSCUREMENT_SHIMMER`,
     `CRITICAL_GUARD_THUD`. Every resolution result carries one.
   - `Tag`: `SOAKED`, `LIT`, `CRACKED`, `EXPOSED`, `RESONANT`,
     `SNARED` (line 758).
   - `DetonationSource`: `SELF`, `COMPANION`, `CROSS_WAY`.
   - `TagResult` codes: `PRIME_NEW`, `PRIME_REFRESH`,
     `REJECTED_FULL`, `DETONATED`, `NOT_A_DETONATION`,
     `MISSED_COOLDOWN`, `REJECTED_COOLDOWN`, `NO_ACTIVE_TAGS`.
   - Converted-effect kinds: `SLOW`, `BREAK`, `DAMAGE_REDUCTION`,
     `WEAK_POINT` (line 767). The module returns the descriptor;
     applying it belongs to the enemy simulation (later step).

2. **Dice and attack check** (`scripts/domain/combat_dice.gd`) —
   implements §III.34.1:
   - `resolve_attack(roll_params: Dictionary, d20_value: int) ->
     Dictionary` — pure, the d20 value is injected so tests are
     deterministic. Total = `d20 + attack_bonus + weapon_bonus +
     attribute_modifier` vs `armour_rating`.
   - Natural 1: `MISS`. Natural 20: `HIT` **and** a critical threat.
   - Threat range per weapon (`threat_range` param, default 20): a
     second `confirmation_roll` (d20 injected) against `armour_rating`
     confirms or fails the critical — a failed confirmation downgrades
     to a normal hit.
   - Margin = total − armour_rating. `GRAZE` when the attack fails by
     1–4 (line 725): graze carries weapon **base damage only** — no tag
     prime, no detonation, no critical (enforced by the `graze` flag
     contract in the pipeline, AC2).
   - `BLOCKED`: the defence layers stopped all damage (ward/critical
     guard path, AC2) — distinct from `MISS`.
   - Result dictionary carries: outcome, margin, feedback_reason,
     `critical_threat`/`critical_confirmed` flags, base damage.
   - `roll(rng, sides) -> int` and `roll_d20(rng)` helpers; the caller
     injects the seeded `RandomNumberGenerator` (§17 determinism).

3. **Damage pipeline** (`scripts/domain/damage_pipeline.gd`) —
   implements §III.34.2 in the guide's exact layer order:
   obscurement miss chance → armour rating → damage reduction by type →
   critical guard → energy resistance → ward temporary health.
   - `resolve(raw_damage: int, context: Dictionary, rng) ->
     Dictionary` where the context carries:
     `obscurement_miss_chance` (0.0–1.0, rolled against the injected
     rng; a miss yields `MISS` + `OBSCUREMENT_SHIMMER`, zero damage),
     `armour_rating` (flat subtraction, floored at 0),
     `type_reduction` (damage-type → fraction reduced),
     `critical_guard` (bool + guard roll vs critical — a saved guard
     negates the critical **bonus and the blindside bonus**, line 726,
     reason `CRITICAL_GUARD_THUD`, outcome `BLOCKED` when damage is
     fully stopped), `energy_resistance` (energy type → flat or
     fraction), `ward_hp` (absorbs damage before health),
     `blindside_blocked` (bool — constructs, oozes, critical guard,
     boss immunity flags, line 735), `graze` (bool), and the damage
     type/energy type keys.
   - Result dictionary: `health_damage`, `ward_damage`,
     `layers_applied` (ordered array — the audit trail for the future
     combat log), `feedback_reason`, `blocked`.
   - Graze contract: a `graze` context rejects critical bonuses and
     tag effects outright (line 725) — the pipeline refuses to prime,
     detonate or add critical damage on graze input.
   - Never-crash discipline (guide §2.6): non-finite or negative
     inputs are clamped/saturated, never propagated; hostile context
     keys fall back to defaults.

4. **Tag system** (`scripts/domain/tag_system.gd`) — implements
   §III.34.4:
   - State is a plain dictionary: `{ "tags": [ { "tag": Tag,
     "expires_at": ms } ], "last_detonate_at": int }`. Time is an
     explicit millisecond parameter — never a wall clock.
   - `prime(state, tag, now_ms, is_boss) -> Dictionary`: max **3**
     tags per enemy (4th rejected, `REJECTED_FULL`); same tag **refreshes**
     duration without stacking; duration **8000 ms** standard,
     **5000 ms** for bosses (line 764).
   - `tick(state, now_ms) -> Dictionary`: expires tags where
     `now_ms >= expires_at` (pure).
   - `detonate(state, tag, source_way, target_way, source, now_ms,
     is_boss, rng) -> Dictionary`:
     - detonates a **matching** active tag; one detonation consumes
       exactly one tag (line 764);
     - payoff multipliers: self-detonation **1.20** (line 760),
       companion **1.35** (line 761), cross-Way **1.50** (line 762);
       `source == target` (same-Way ability chain) is **not a
       detonation** — `NOT_A_DETONATION`, no consumption, no cooldown
       (line 763);
     - detonator cooldown **6000 ms** (line 765): a detonation within
       the cooldown is `REJECTED_COOLDOWN`; a detonation with **no
       matching tag** still starts the cooldown and leaves other tags
       intact — `MISSED_COOLDOWN` (line 765);
     - boss diminishing payoff **1.00 / 0.80 / 0.60** for successive
       boss detonations within **10000 ms** (line 766);
     - boss conversion mapping (line 767): `SNARED → SLOW`,
       `RESONANT → BREAK`, `LIT → DAMAGE_REDUCTION`,
       `EXPOSED → WEAK_POINT` — returned as an effect descriptor in
       the result; the BREAK counter itself is step 8 (Non-goals);
     - result carries: consumed tag, payoff multiplier, payoff damage
       bonus (base damage × multiplier, integer), converted effect,
       boss scale applied.
   - Tag expiry is checked inside `prime`/`detonate` as well as `tick`,
     so a stale state can never be acted on.

5. **Test harness and CI** (`tests/run_domain_tests.gd`,
   `.github/workflows/ci.yml`, `.ci-required.txt`):
   - Harness mirrors `tests/scene_load_test.gd`: `extends SceneTree`,
     every check runs (no early abort), `_fail`/`_expect` helpers,
     `quit(1)` on any failure. Modules are reached through
     `load(path).new()` with dynamic calls so the harness **compiles
     while the implementation files are still absent** — the TDD red
     phase prints an explicit `FAIL: <module> script missing` per module
     and exits non-zero (guide §5.6.4: CI is the referee).
   - All assertions deterministic: injected d20 values, fixed rng
     seeds, explicit `now_ms` values. No wall-clock reads, no
     dependence on frame timing.
   - Test groups: dice (natural 1, natural 20 threat, confirmation
     success/failure, graze band edges at margin 1 and 4 and 5, blocked
     vs miss), pipeline (layer order recorded, ward absorbs before
     health, critical guard negates critical+blindside, graze refuses
     critical/tag input, blindside block flags, non-finite clamping),
     tags (max 3, refresh-no-stack, 8 s/5 s expiry, one-detonation-one-
     tag, payoffs 120/135/150 %, same-Way not a detonation, missed
     detonator cooldown with tag intact, 6 s cooldown rejection, boss
     diminishing 100/80/60 %, all four conversion mappings).
   - CI: the scaffolded `domain-tests` job (`.github/workflows/ci.yml`
     lines 81–89, currently commented) goes real with the **pinned**
     checkout SHA the live jobs use
     (`8f4b7f84864484a7bf31766abe9204da3cbe65b3`, v4.2.2) and the job
     name is corrected to **"Domain unit tests (dice, tags, damage)"**
     — saves, loot, XP and economy modules are later steps and the name
     must not overstate what runs (house rule 7: report only what ran).
   - `.ci-required.txt` gains that exact check name the same day the
     job first runs for real (DECISIONS.md policy of 27/12/2026).

### Out of scope (recorded, later steps)

- Parry/dodge/tumble timing windows, perfect-parry margins, the Break
  counter (guide §14 item 8 / §III.34.3 lines 737–753, line 768) —
  step 8.
- Resistance checks (Body/Reflex/Mind), power thresholds,
  concentration — exercised at step 7 (enemy dummy, feedback, combat
  log).
- Obscurement, energy resistance and ward **sources** (darkness/fog/
  mud-veil systems, enemy gear): the pipeline consumes their numeric
  parameters; where they come from is level/enemy design.
- The companion system: payoff multipliers take `source` as a
  parameter; companion AI is step 10.
- Combat log and debug-overlay tag/dice readouts (guide line 645): the
  module returns reason codes and an ordered `layers_applied` trail
  ready for that wiring — step 7.
- Saves, loot, XP and economy domain modules (guide line 228 list):
  later steps; the CI job name reflects current reality, not ambition.
- Status effects beyond tag descriptors, enemy AI, any scene or
  presentation change. The repo stays asset-free (greybox).

## Acceptance criteria

- **AC1 (GB-10):** attack check resolution is pure and deterministic:
  d20 + attack bonus + weapon bonus + attribute modifier vs armour
  rating; natural 1 is a miss; natural 20 is a hit plus a critical
  threat; the confirmation roll confirms or downgrades; margin 1–4 is a
  graze carrying base damage only; every result carries a feedback
  reason — clean hit, graze spark, armour clang, obscurement shimmer or
  critical guard thud — so no resolution is ever silent (lines
  721–728).
- **AC2 (GB-11):** the damage pipeline applies the defence layers in
  the guide's exact order (obscurement miss chance → armour rating →
  type reduction → critical guard → energy resistance → ward temporary
  health); ward absorbs before health; a graze input can never carry
  critical or tag bonuses; the blindside bonus is blocked by critical
  guard, constructs, oozes and boss immunity flags (lines 730–735).
- **AC3 (GB-12):** the tag system enforces: six tag kinds; max 3 per
  enemy; same tag refreshes without stacking; 8 s standard / 5 s boss
  expiry; one detonation consumes exactly one tag; self/companion/
  cross-Way payoffs 120 %/135 %/150 %; a same-Way chain is not a
  detonation; a missed detonator starts the 6 s cooldown and leaves
  tags intact; boss payoffs diminish 100 %/80 %/60 % within 10 s; all
  four boss conversions map correctly (lines 755–768).
- **AC4 (GB-13):** `tests/run_domain_tests.gd` runs headless in CI on
  Godot 4.8, exits non-zero on any failure, is fully deterministic
  (injected rolls, fixed seeds, explicit time), and the `domain-tests`
  job is a required check from this PR onward.
- **AC5:** all code and docs use the guide's original terminology
  (armour rating, obscurement, critical guard, blindside, dodge
  rating); the terminology scan stays green; no watched/banned legacy
  term from the guide's Appendix B appears anywhere.
- **AC6:** no assets are added; the repo stays asset-free.

## Definition of done

- CI green on the PR head, head SHA verified, required checks include
  the domain-tests job.
- PROGRESS entry records the red run ID and the green run ID (§5.6.4:
  a batched TDD claim without a recorded red run is a defect).
- Traceability rows GB-10..GB-13 land in this PR (status
  `REVIEW (green CI run pending)` with run IDs), flipped to `DONE`
  with the merge squash ID in the follow-up ledger PR (the step-2
  pattern, PRs #10 → #11).
- ROADMAP: step 2 checked (it shipped unrecorded), step 3 ticked in
  the ledger PR, snapshot row updated.
- CHANGELOG bullet + DECISIONS entries for the design decisions
  (outcome mapping, millisecond time units, armour-rating flat
  subtraction model, CI job rename).
- Squash-merged to `main` as the Dev identity; post-merge CI green on
  `main`.

## Errata — implementation contract notes (review round 1, 2026-12-28)

The implementation resolves the following internal inconsistencies in
this spec as recorded in DECISIONS.md (2026-12-28, review round 1):

- AttackOutcome: the implementation ships hit/graze/miss; a fully
  blocked hit keeps outcome "hit" with blocked true and the
  critical-guard-thud feedback (a blocked hit is resolved, not
  missed). OUTCOME_BLOCKED is deferred to the step 7-8 combat-check
  slice if a distinct outcome value proves needed.
- type_reduction and energy_resistance are scalars pre-resolved by the
  caller from the damage type; the pipeline does not consume type keys
  itself.
- detonate() takes base_damage (the payoff input) instead of an rng
  parameter — tag rules stay rng-free; the spec's listed signature was
  self-inconsistent on this point.
- Tag state shape: {tags, cooldowns, boss_log} with a per-entry "way"
  field and a way parameter on prime(), replacing the listed
  {tags, last_detonate_at}; cooldowns maps Way to last detonation ms.
- no_active_tags also starts the Way cooldown; an unknown source pays
  1.0x; the detonate result does not echo the consumed tag (the caller
  knows its argument); a graze input's feedback_reason comes from the
  dice stage, which the caller prefers.
