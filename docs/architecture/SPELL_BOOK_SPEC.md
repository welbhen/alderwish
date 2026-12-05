# ALDERWISH — Spell Catalogue, Progression & Spell Book

**Status:** Initial implementation foundation  
**Engine:** Godot 4.7.2 Standard / GDScript  
**Scope:** Catalogue, player discovery, five-slot loadout, Spell Book UI, hotbar presentation, and developer grants

## Design decisions

- The Spell Book is a menu feature, not a literal book or tome interface.
- The presentation is a refined magical archive using the approved parchment-oriented menu direction.
- The Spell Book displays the complete spell catalogue from the start. Discovered spells are marked as learned; undiscovered spells remain visible but cannot be equipped. The collection header shows the learned count against the total catalogue size.
- A single type dropdown filters the catalogue by All Types, Fire, Ice, Spark, or Poison. There is no category sidebar.
- The catalogue contains the eight initial spells and is the source of truth for spell IDs, names, categories, descriptions, combat explanations, and icon references.
- Categories are Fire, Ice, Spark, and Poison. The Spark presentation category maps to the existing `bolt_spark` damage type. Spell definitions store the existing damage type separately from the player-facing category and describe delivery as projectile, cone area, radial area, chain, or placed area.
- The hotbar contains exactly five spell slots. Assigned slots display the spell icon without its name; the spell name remains available as tooltip text. Empty slots retain their number label.
- Duplicate assignments are allowed.
- Only discovered spells can be equipped. Assigning to an occupied slot replaces that slot's assignment; the previous spell remains discovered.
- Empty hotbar slots produce no cast request.
- Number keys `1`–`5` are reserved exclusively for the five spell hotbar slots; temporary combat UI test shortcuts must not consume these inputs.
- The Spell Book opens through the existing `inventory_toggle_requested` signal (keyboard bindings: `Tab` and `I`) and pauses gameplay. Its UI remains interactive while the SceneTree is paused. The native mouse cursor is shown while the Spell Book is open; the custom gameplay pointer is restored when it closes. Closing restores the prior pause state. The repository has no shared pause/menu manager yet, so the Spell Book is the current single pause owner; if more pause-capable overlays are added, pause ownership should move to a shared coordinator rather than being duplicated.
- The last selected type filter and selected spell remain available when the menu is reopened.
- Active spell artwork is reserved for a spell currently being cast. The supplied active PNG already contains the 2 px rounded Golden Sand (`#F0D9A8`) border; the UI must not add another runtime border. Selection and equipped state do not use the active artwork.
- The minimum supported UI resolution is 1280 × 720.

## Initial catalogue

| Category | Spell ID | Display name |
|---|---|---|
| Fire | `fireball` | Fireball |
| Fire | `fire_breath` | Fire Breath |
| Ice | `ice_pick` | Ice Pick |
| Ice | `radial_ice` | Radial Ice |
| Spark | `bolt` | Bolt |
| Spark | `chain_lightning` | Chain Lightning |
| Poison | `poison_cloud` | Poison Cloud |
| Poison | `venom_dart` | Venom Dart |

The initial short descriptions and combat explanations use the approved copy from ALDERWISH_SPELL_COLLECTION_UI_DESIGN.md. They are presentation data, not numeric balance specifications. Spell damage, cooldowns, resource costs, ranges, and story unlock requirements are intentionally not defined here.

## Ownership

### SpellDefinition and SpellCatalogue

- `SpellDefinition` is a Resource containing stable ID, display name, player-facing category, existing damage type, delivery type, short description, combat explanation, idle icon, and active icon.
- Each spell is authored as a separate Resource under `resources/spells/`.
- `SpellCatalogue` provides read-only lookup across the registered definitions.
- Adding a spell requires a definition Resource and registration in the catalogue; UI code does not need spell-specific branches.

### PlayerSpellProgression

- Owns the player's discovered spell IDs.
- Starts with an empty collection.
- Validates discovery against the catalogue.
- Emits `spell_discovered` and `spell_revoked`.
- Story progression should call `discover_spell(spell_id)` when the relevant story unlock is authored.
- Revoking a spell causes matching loadout slots to clear.

### SpellLoadout

- Owns exactly five assignments, indexed from 0 to 4 in its API.
- Validates slot bounds, catalogue membership, and discovery state.
- Allows duplicate spell assignments.
- Replacing a slot does not revoke the previous spell.
- Clears assignments when their spell is revoked.

### SpellCastingController

- Listens to the existing `PlayerInteractionController.skill_requested` signal, whose hotbar slots are numbered 1 to 5.
- Resolves the assigned spell from the corresponding zero-based loadout index.
- Emits `spell_cast_requested(spell_id, slot)` for a future spell runtime.
- Does not implement damage, projectiles, targeting, status effects, cooldowns, or resource costs.
- Exposes cast-state notifications so the HUD can display the active icon when a runtime reports casting start/end.

### SpellBookRow, SpellBookUI, and PlayerHUD

- `SpellBookRow` owns one row's presentation and emits selection/equip requests; it does not own progression or loadout state.
- Spell Book displays all catalogue entries in one scrollable list, with the learned count shown above it.
- A type dropdown filters the list without hiding the catalogue permanently.
- Each row includes the spell icon, name, short description, combat explanation, learned/undiscovered state, equipped-slot indicators, and an Equip action.
- Undiscovered rows remain visible, but their slot selector and Equip action are disabled.
- The Equip action requires an explicit target slot; it never silently chooses or overwrites a slot.
- The menu's hotbar preview and gameplay HUD both reflect the authoritative SpellLoadout.
- Assigned hotbar slots show only the spell icon; the name is available through tooltip text.
- The HUD uses idle icons by default and the supplied active PNG only while the corresponding slot is marked as casting. The active PNG already contains the approved 2 px Golden Sand border; do not add a second runtime border.

## Developer commands

- `spell add <spell_id>` discovers one registered spell.
- `spell add_all` discovers every registered spell.
- Both commands route through PlayerSpellProgression.
- Developer grants bypass normal story-unlock requirements, do not auto-equip spells, and do not bypass catalogue validation.

## Persistence

The current repository does not yet contain a gameplay save/load system. Spell discovery and loadout state are runtime-only in this implementation. Do not store them in GameSettings or create a parallel save mechanism. Integrate them with the authoritative save system when that system is implemented, without changing the save system's scope in this feature.

## Explicitly out of scope

- Numeric spell balance.
- Spell runtime behavior, damage, projectiles, hit detection, AoE, damage-over-time, or status-effect implementation.
- Story quests, trainers, levels, costs, or other normal unlock conditions.
- Mana/resource ownership or costs.
- Drag-and-drop.
- New damage categories or parallel damage/status systems.
- Save/load implementation.
