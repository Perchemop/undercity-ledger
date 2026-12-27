# Inspiration — The Undercity Ledger

**Clean-room rule:** this file records capability-level inspiration from
public sources. It never copies expression (names, art, text, UI trade
dress, music, level layouts). Shipped game text must never name these
products (guide Appendix B scan list). Implementation is justified only by
the original behavioural summaries below plus `docs/scope.md`.

---

## Mature pre-expansion DDO structure (to 24/06/2012)

- **Source:** public knowledge of the game's structure up to its first major
  expansion (public wiki, patch notes, forums). No private material, no
  decompilation, no scraped manual text.
- **Capabilities observed:** multiclass character building with class-based
  level progression; prestige-style enhancement paths; traps, locks and
  secret doors as dungeon features with skill checks; rest/shrine recovery
  points; instanced hand-built dungeon districts; quest XP on completion
  with optional objectives; loot rarity tiers; solo play viable with
  hireling support.
- **What we take:** the structural capability set (multiclass, prestige
  tiers, dungeon feature verbs, quest completion model, hireling slot).
- **What we do not take:** setting, races, classes, spells, monsters,
  module names, UI, numbers tuning, any fiction. All renamed and renumbered
  in original terms (Ways, refinements, armour rating, marks, etc.).
- **Terminology risk:** high. The forbidden-terminology scan (guide
  Appendix B) blocks D&D/DDO vocabulary in shipped text, code comments and
  docs.

## Eldermere — engraving presentation

- **Source:** public screenshots and demo video of a hand-drawn/engraving
  styled game. Workflow understanding only.
- **Capabilities observed:** strong silhouette-first art; limited palette;
  landmark-first composition; journal pages as a progress artefact.
- **What we take:** the presentation *principle* (engraved look, silhouette
  before texture detail, limited palette, landmark silhouettes per
  district, journal-as-artefact).
- **What we do not take:** its scope, traversal systems, characters,
  landmarks, surreal imagery, specific compositions or any asset.

## Patch / pixelfx — code-drawn VFX loop

- **Source:** public repository of code-drawn pixel effects (procedural
  effects, seeded randomness, palette swaps, sprite-sheet export,
  render-check-fix loop).
- **Capabilities observed:** effects authored in code; deterministic seeded
  output; palette-swappable sheets; a render-inspect-fix verification loop.
- **What we take:** the loop and technique (code-drawn effects, seeded
  randomness, render-check-fix). Reuse of any actual code only after
  licence and security check with MIT/NOTICE retention (guide §2.7).
- **What we do not take:** its art identity or shipped effect sheets.

## MAGOS — persistent elemental battlefield state

- **Source:** public description/demo of persistent elemental state on the
  battlefield.
- **Capabilities observed:** elemental state (wet/burning/frozen style)
  persists on terrain and interacts between abilities; counterplay is
  readable.
- **What we take:** the principle of persistent readable battlefield state,
  implemented as cheap hazard cells in our own tag system (Soaked, Lit,
  etc.).
- **What we do not take:** full fluid simulation (out of scope for
  greybox), simultaneous duel structure, twelve-school magic, pixel-art
  identity.

## Reference reels (added 27/12/2026)

Shared prompt reels (realistic / jet / performance / snow rally) are
technique menus only, translated to the low-spec engraved style with
renderer limits (Compatibility). Per-technique translations and rejects are
recorded in the guide's inspiration notes: procedural instancing, shared
atlas PBR, fake volumetrics, capped particles, baked light, object pooling,
trim sheets, LOD, quality presets. Never ask "make it realistic": name
technique, budget, renderer limit, test scene and pass/fail screenshot.

## DEATH STEEL game-feel note (added 27/12/2026)

Layered hit feedback (anticipation, hit stop 30-70 ms by outcome, hit
reaction, sound transient, spark sprite, damage/tag UI, optional
shake/flash with settings). Distinct feedback per dice outcome (graze
scrape, block clang, parry ring, critical break, tag detonation). Do not
copy the duel format, art, blood level or Unreal effects.
