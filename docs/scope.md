# Scope — The Undercity Ledger

Labels: `[Fact]` verified, `[Assumption]` unverified belief, `[Decision]`
owner-approved choice, `[Open]` unanswered question, `[Risk]` known danger.

## Capability levels

Inspiration is consumed at **capability level only** (see
`docs/inspiration.md`). All expression (names, fiction, art, text, UI, music,
level design) is original.

## In scope — base game (solo, offline, free)

### Core systems
- Three Ways at prototype depth: Doorward, Lanternwright, Vaultshot (levels 1-6 greybox)
- Six Ways total at base-game depth: + Trapwise, Floodcaller, Bellringer
- Multiclass: up to three Ways, character level cap 20, prestige tiers at Way level 6/12/18, pure mastery at Way level 20
- Attributes: Might, Agility, Vitality, Intellect, Spirit, Presence (28-point buy, base 8, max starting 16)
- Skills (14), skill threshold bands (easy 12 / standard 16 / hard 20 / elite 24 / boss 28)
- Talents at character levels 1, 3, 6, 9, 12, 15, 18
- Refinements (action points: 4 per level, 80 at cap)
- Respec in hub (prototype: free)
- Dice-driven combat: d20 attack check vs armour rating, graze band, critical threat + confirmation, critical guard
- Defence layers: obscurement, armour rating, damage reduction, critical guard, energy resistance, ward
- Parry/dodge as hybrid active-input + character-skill checks
- Tag synergy system: Soaked, Lit, Cracked, Exposed, Resonant, Snared (prime → detonate, self 120% / companion 135% / cross-Way 150% test payoffs)
- Boss counters: readable telegraphs, 300-350 ms counter window, Break meter
- Resources: health, stamina, focus; rest points and revive points separate
- Quick-use belt (6 slots), 2 reusable tool slots, stack caps, flask saturation anti-chug
- Surges (20 s, shared 30 s cooldown)
- Toolkit deterministic unlocks; checks only under combat pressure

### World and content
- Hub: Barrowgate (contract boards, guild halls, companion hall, crafting yards, reputation patrons, fast travel gates)
- Dungeon districts: tombs, vaults, sewers, foundries, flooded halls, trap corridors, shrine complexes, engine rooms, noble crypts, prison blocks
- Greybox district: Tomb of First Charter (target 12 rooms, cut to 8 if needed)
- Bosses: Ledger Keeper auditor (greybox), faction bosses (Act 2), final collector (Act 3)
- Traps, locks, secret doors, rest points, revive points, optional objectives
- Companion contracts (greybox: follow / attack / revive; later: guard, lamp keeper, trap runner, flood caller)
- Quests: XP on completion, optional XP, first-completion bonus, repeat decay, narrator text, objectives panel
- Reputation: unlocks vendor tiers, companion contracts, crafting stations, fast travel, storage, titles. Never gates Ways or core abilities
- Difficulty: Story, Standard, Hard, Elite
- Loot: random prefix/suffix, signature items, end-reward choice of three, chest fatigue, minimum level
- Crafting (post-greybox): deconstruct, chosen affix, signature upgrade with boss material, no random failure
- Story: three-act structure per project brief; base ending (burn the contract archive)

### Presentation
- Engraved low-poly 3D, ink/brass/bone/blood-red/lamp-gold/flood-green palette
- Strong silhouettes, engraved-plate district entrances, landmark silhouettes
- HUD: health/stamina/focus + tags (bottom left), 6 belt slots (bottom centre), boss bar (top centre, boss only), objectives (top right), collapsible combat log with dice maths (bottom right), crosshair + weak point marker (centre)
- 2D pixel sprite VFX over low-poly 3D, whole-pixel snap, limited colours
- Original audio; distinct boss telegraph / trap warning / secret reveal sounds

### Platforms and performance
- Primary local platform first, then all practical platforms via CI
- Budgets: 720p60 on integrated graphics (1080p30 floor), ≤150 draw calls, ≤250k visible triangles, ≤24 active AI, ≤1.5 GB RAM, ≤2 GB install, one district loaded at a time
- Quality presets Low/Medium/High that never change combat timing or readability

### Operations
- Godot import/headless scene tests, domain unit tests in CI
- Licence manifest, forbidden-terminology scan, asset-size scan in CI
- Semver GitHub Releases with release notes, checksums
- Crash/bug report and update check: optional, consent-based, scrubbed payloads, never auto-send
- Accessibility: remappable controls, scalable UI, colour-blind tag icons, telegraph shape + colour, subtitles, reduced shake/flash, solo pause; Story difficulty completable without perfect parry

## Out of scope — base game

[Decision] Explicitly excluded from the base game:

- Reincarnation, epic levels/destinies
- Iconics (preset characters)
- Post-expansion enhancement overhaul
- Reaper-mode equivalent
- True open world
- Online play, dedicated server, cloud database, paid relay, paid matchmaking
- Microtransactions, auction house, haggle tax, store
- Full fluid simulation (hazard cells only)
- Netcode of any kind (co-op guardrails = command routing, stable IDs, simulation separation only)
- Steam code/achievements (optional co-op prototype only after base complete + proven interest)

## Greybox v0.1.0 lock

[Decision] Greybox proves the core loop only (§6.2 of the guide): three
Ways, one hub corner, one district (Tomb of First Charter), one boss, one
companion contract, third-person camera. No crafting, faction war, ending
branch, Steam code, netcode or full talent/refinement table. Greybox
pass/fail gates are in the guide; failing any two requires combat redesign
before content expansion.

## Deferred (not decided)

[Open] Steam co-op after base completion, if interest is proven.
[Open] Post-base content expansion order (decided by project owner after v0.1.0).
