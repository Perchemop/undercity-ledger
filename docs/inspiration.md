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

## Mythic Valour clouds note (added 27/12/2026)

Reel claim: meshes/shaders instead of ray marching for clouds gave a
similar sky at about a quarter of the rendering time. Technique claim
only; funnel left. What we take: fake atmosphere with meshes,
billboards, shader bands, depth fog and baked gradients; benchmark
before/after frame time, draw calls and screenshot readability.
Underground equivalents: ceiling mist planes, dust sheets, god-ray
cards, smoke billboards, flooded-hall haze. Reject ray marching and
volumetric clouds for the low-spec Compatibility build.

## Game-feel nine words note (added 27/12/2026)

Reel list: anticipation, motion trail, hit stop, squash and stretch,
screen shake, particles, layered sound, knockback, slow motion.
Comment-keyword funnel rejected. Checklist only, translated:
anticipation telegraphs, cheap motion-trail sprites, outcome hit stop,
subtle squash on companion/enemy reaction, optional shake, pooled
particles, layered sound, knockback only where build/tag justifies,
slow motion only on perfect parry/boss Break with an accessibility
setting. Feel effects must never hide the dice outcome, telegraph shape
or tag state.

## Scary twelve words note (added 27/12/2026)

Reel techniques: L-systems, parallax occlusion mapping, skeletal
animation, marching cubes, behaviour trees. Comment-keyword funnel
rejected. Translated: seeded L-system dressing (roots, vines, cracks)
inside hand-built rooms; reject parallax occlusion mapping cost, use
normal maps/trim atlas/fake depth; shared skeletal rigs and animation
LOD; reject marching cubes terrain, use modular room kits/occluders;
behaviour trees/state machines for companion, boss phases and enemy
perception with tick budgets.

## Emberbound colour-pop note (added 27/12/2026)

Devlog lesson: a monochrome scene was fixed with a controlled accent
colour, fake depth in cracks, a detailed riverbed under clear water,
translucent crystal layering, recoloured vegetation and weather motion.
Translated: one accent colour per district against ink/bone stone;
fake-depth shader/decals for cracks, secret seams and engraved plates;
flooded halls as clear hazard water over a scattered stone/debris bed,
pale shallow edges, flow lines; translucent ward/seal layers sorted
carefully; dust/flood mist motion sells place. Screenshot test at 720p:
the accent guides the eye, combat tags/telegraphs still win.

## Bellfall magic VFX note (added 28/12/2026)

Reel ten words: anticipation, shockwave, flipbook simulation, dynamic
light, burn decals, branching bolts, curl noise, refraction, frost
spread, camera shake. Comment-keyword funnel rejected. Translated
low-spec: anticipation charge/telegraph, shockwave ring sprite,
flipbook/pixelfx sprite sheets, one pooled dynamic light or fake glow
decal, pooled scorch/frost decals with a cap, branching bolt line
sprites, curl-noise spark paths; reject refraction cost, use
translucent layered sprites; frost/soaked spread decals; optional
camera shake. VFX must encode tag/outcome, never hide the dice result.

## Multiplayer eight words note (added 28/12/2026)

Reel terms: WebSocket, authoritative server, client-side prediction,
interpolation, clock synchronisation, lag compensation, matchmaking,
spectator mode. Comment-keyword funnel rejected. Undercity rule
unchanged: no netcode in the base game. Future Steam co-op only after a
complete solo base and proven interest: host authority, private
lobbies, command routing, stable IDs, prediction/interpolation only
where movement/combat needs it, clock sync for boss telegraphs, no
dedicated server/paid relay/matchmaking service, spectator optional
later.

## Unslop castle siege note (added 28/12/2026)

Reel terms: procedural noise, photoscanned assets, skeletal animation,
procedural grass, golden hour, particle dust, projectile physics,
raymarched fire, inverse kinematics, Voronoi fracture. Paid kit funnel
rejected. Translated low-spec: seeded noise wear; reject photoscanned
assets; shared skeletal rigs; instanced rubble/grass only at hub edge;
lamp-gold district lighting; pooled dust; capped projectile simulation;
reject raymarched fire, use flipbook sprites; selective IK (feet/hands/
boss club); pre-fractured breakables pooled, not runtime Voronoi.

## Graphics thirteen terms note (added 28/12/2026)

Terms: procedural noise, normal mapping, roughness map, ambient
occlusion, soft directional shadows, subsurface scattering, planar
reflection, global illumination, water caustics, fresnel rim light,
volumetric fog, emissive bloom, ACES filmic tone mapping. Translated
for Compatibility low-spec: noise/normal/roughness shared atlas; baked
AO; soft shadows as a quality preset; fake subsurface wax/lamp glow;
reject planar reflection, GI and volumetric fog; fake caustics decals in
flooded halls; fresnel rim for boss/ward readability; limited emissive
bloom; ACES/tonemapping district palette tested at 720p.
