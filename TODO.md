# ALDERWISH — Development TODO

**Project:** ALDERWISH  
**Document:** Development Progress Tracker  
**Status:** Active Development  
**Engine:** Godot 4.7.2 Standard / GDScript  
**Target Platform:** Windows PC

This document tracks implementation progress across the project's development phases. Tasks should only be marked complete after implementation and appropriate validation.

---

## Current Status

- [x] Repository initialized and available on GitHub.
- [x] Godot project foundation established.
- [x] Initial player movement prototype implemented and merged.
- [x] Isometric camera implemented.
- [x] Mouse-directed aiming implemented.
- [x] Initial movement prototype validated in Godot 4.7.2 (runtime validation reported by the project owner).
- [x] GDScript static typing issue in the aiming controller fixed.
- [x] Health & Damage gameplay rules documented and approved.
- [x] Health & Damage foundation implemented, automated tests added, and CI validated.
- [x] Player HealthComponent integrated with the gameplay HUD health display.
- [x] Initial gameplay HUD prototype implemented and visually reviewed in Godot.
- [x] Persistent GameSettings service implemented with automated tests.
- [x] Add persisted developer-console setting and achievement eligibility gate.
- [x] Migrate the creature health-bar preference to the designer-approved enemy health-bar preference.
- [x] Implement reusable regular enemy health-bar UI component with configurable display names (runtime rendering validation pending).
- [x] Implement reusable screen-space boss health-bar UI component with configurable display names (runtime rendering validation pending).
- [x] Add temporary regular-enemy and boss dummy scenes for combat UI testing.
- [x] Remove temporary dummy damage/heal keyboard controls after assigning number keys 1–5 to the spell hotbar.
- [ ] First combat prototype implemented.
- [ ] First complete gameplay loop implemented.
- [ ] First vertical slice completed.

**Current milestone:** Forest Ground Prototype — implementation complete; Godot import, automated tests, and traversal validation pending  
**Completed milestone:** Phase 0 — Pointer & Interaction Foundation. Implementation, automated CI checks, asset integration, and project-owner Godot runtime/visual validation are complete.  
**Next recommended task:** Complete the pending developer-console and forest-ground validation; then proceed with Phase 1 production character asset integration.

## Player Movement, Camera Rotation & Animation Foundation

- [x] Add horizontal camera rotation using middle-mouse drag (runtime feel validation pending).
- [x] Preserve camera-relative movement with a rotated camera basis and add deterministic movement tests.
- [x] Add a dedicated player animation-parameter controller for idle/walk/run classification and local movement direction.
- [x] Add automated camera and animation-controller tests to CI (CI execution pending).
- [ ] Validate camera drag, movement, and independent mouse aiming in the running Godot scene.
- [ ] Integrate AnimationPlayer/AnimationTree after production animation assets and design requirements are available.

Specification: [Player Movement, Camera Rotation & Animation Foundation](docs/architecture/PLAYER_MOVEMENT_ANIMATION_FOUNDATION.md).

---

# Phase 0 — Pointer & Interaction Foundation

**Goal:** Establish the approved keyboard/mouse interaction foundation before Phase 1.

**Status:** COMPLETE. Pointer/input foundation and World Status HUD are implemented, designer assets are integrated, automated CI checks passed, and the project owner has completed Godot runtime and visual validation.

- [x] Consolidate approved point-and-click controls from the v2.0 design handoff.
- [x] Add skill slots 1–5, item slots R/T, inventory TAB/I, pause ESC/P input actions.
- [x] Add typed pointer target categories for enemies, interactables, NPCs, and items.
- [x] Add mouse-to-world target resolver using the active camera and configurable physics collision mask.
- [x] Add primary-action request dispatch for enemy attacks and non-enemy interactions.
- [x] Keep target resolution and pointer presentation separate from gameplay execution.
- [x] Add Godot-rendered contextual pointer presenter and separate combat-reticle presentation API.
- [x] Add target markers to the temporary regular and boss test actors.
- [x] Add initial automated target/action-dispatch tests.
- [x] Add the six approved pointer PNG files to `assets/ui/cursor/`.
- [x] Run automated tests and validate the main scene in Godot 4.7.2 (CI passed; project-owner runtime/visual validation completed).
- [x] Implement API-first World Status HUD presenter and mount it independently in the main HUD layer.
- [x] Add day/night crossfade, compact 88×88 day/night card, 340×88 day/weather/compass panel, Day X counter, persistent quest, and temporary notification feed.
- [x] Add World Status HUD contract tests and CI step (passed on the completed Phase 0 revision).
- [x] Add all supplied World Status HUD icon, panel, and six location illustration PNG assets to the documented asset paths.
- [x] Add location discovery notifications to the Recent Events feed with illustration, name, optional subtitle, priority, aggregation, and timed dismissal.
- [x] Document World Status HUD ownership boundaries, scene integration, public APIs, signals, event behavior, asset mapping, and validation status in [World Status HUD Specification](docs/architecture/WORLD_STATUS_HUD_SPEC.md).
- [x] Verify final HUD layout, weather fallback, compass direction/pivot, quest/notification readability and alignment, and location discovery artwork in Godot 4.7.2 (project-owner validation).

**Deliverable:** A validated, replaceable pointer and input-request foundation plus an API-first World Status HUD. Phase 0 is complete. It does not implement weapon attacks, object behavior, inventory, pause UI, skill execution, item consumption, world simulation, quest progression, or area-discovery persistence.

### Deferred integrations (owned by later gameplay phases)

These are intentionally outside the completed Phase 0 deliverable because their authoritative owners are not implemented yet:
- Combat/interaction systems provide authoritative range and availability validation.
- Pointer resolver overlap priority and world-geometry occlusion receive a dedicated design decision before production interaction complexity.
- Combat attack lifecycle drives `PointerPresenter.set_attack_active()`.
- Skill, item-use, inventory, and pause request signals connect to their respective owning systems.

Do not treat these deferred integrations as unfinished Phase 0 validation; implement them alongside their owning systems in the relevant later phase.

World Status HUD specification: [World Status HUD Architecture & Integration](docs/architecture/WORLD_STATUS_HUD_SPEC.md).  
Pointer specification: [Pointer & Interaction Foundation](docs/architecture/POINTER_INTERACTION_FOUNDATION.md).

---

# Pre-Phase 1 — Developer Tools Foundation

**Goal:** Establish a reusable developer command surface before production character integration.

**Status:** Implementation added; automated and in-engine validation pending.

- [x] Add persisted developer-console setting to GameSettings (enabled by default).
- [x] Expose achievement eligibility as disabled while developer mode is enabled.
- [x] Add top-left developer console panel matching World Status notification transparency.
- [x] Add backtick/tilde visibility toggle and command history navigation.
- [x] Suppress movement and gameplay keyboard actions while console text input is focused.
- [x] Implement command parsing, help, feedback, and validation.
- [x] Implement player/enemy healing, allowlisted dummy enemy spawning, notification publishing, and HUD day/night/weather controls.
- [x] Reserve inventory, item spawning, skill, and level commands with explicit unavailable-system responses until their owning systems exist.
- [x] Add automated settings and console integration tests to CI.
- [x] Document developer console architecture and command ownership.
- [x] Add a canonical Markdown command reference with syntax, examples, IDs, and availability.

**Validation remaining:** Run the Godot 4.7.2 CI workflow and verify console focus, tilde toggling, panel placement, and command execution in the running game.

Specification: [Developer Console Architecture](docs/architecture/DEVELOPER_CONSOLE_SPEC.md).

---

# Phase 1 — Technical Foundation

**Goal:** Establish a playable technical foundation.

**Status:** ACTIVE. Phase 0 is complete. Initial movement foundation is implemented; production character asset integration remains pending.

- [x] Create GitHub repository.
- [x] Configure Godot project.
- [x] Establish initial folder structure.
- [x] Configure player input actions.
- [x] Implement isometric camera.
- [x] Implement player movement.
- [x] Implement mouse aiming.
- [ ] Import initial production character assets.
- [x] Validate basic playable environment.

**Deliverable:** Basic playable environment.


---

# Forest Ground Prototype

**Goal:** Build the first playable forest clearing as the environment foundation for the Forgotten Forest.

**Status:** Implementation complete on `feature/forest-ground-prototype`; Godot import, automated tests, and traversal/collision validation pending.

- [x] Confirm the prototype footprint: 30 × 30 meters.
- [x] Add a dedicated forest-ground scene and replace the oversized placeholder plane in the main scene.
- [x] Generate one continuous terrain mesh with subtle height variation.
- [x] Blend grass, moss, and exposed soil with a defined dirt path.
- [x] Generate terrain collision from the same mesh geometry.
- [x] Add a small group of provisional tree blockouts around the clearing.
- [x] Add automated forest-ground scene coverage and a CI test step.
- [x] Add a readable procedural grass surface pattern with moss mottling and dirt-path grain/pebble detail.
- [x] Strengthen shared HUD text contrast with dark outlines and drop shadows across player, world-status, enemy, and boss labels.
- [x] Increase world-status panel opacity to reduce background interference while preserving the existing HUD layout.
- [ ] Run Godot 4.7.2 project import and forest-ground automated test.
- [ ] Validate player traversal and collision in the running game.
- [ ] Review the clearing and path in the orthographic isometric camera.
- [x] Review grass/moss/soil readability and HUD text contrast in the orthographic isometric camera (project-owner visual review accepted the current density and contrast).
- [ ] Review the provisional tree framing and visual readability.
- [ ] Select and integrate approved production environment assets after license review.

Specification: [Forest Ground Prototype](docs/architecture/FOREST_GROUND_PROTOTYPE.md).

**Deliverable:** A traversable, readable 30 × 30 meter forest clearing blockout. Production art and environment polish remain separate follow-up work.

---

# Phase 2 — Combat Foundation

**Goal:** Allow the player to fight an enemy.

**Status:** Health & Damage foundation implemented and tested; weapon, hit detection, and enemy combat integration remain pending.

## Health and Damage

- [x] Define and approve health and damage gameplay rules.
- [x] Document the Health & Damage technical specification.
- [x] Implement shared one-decimal rounding and damage calculations.
- [x] Define and validate extensible damage categories.
- [x] Implement reusable HealthComponent.
- [x] Implement direct damage reception and category modifiers.
- [x] Implement healing and maximum-health capping.
- [x] Implement health depletion and death notification.
- [x] Implement BUFF/DEBUFF effect lifecycle.
- [x] Implement healing-over-time and damage-over-time.
- [x] Implement effect replacement, potency refresh, and duration reset.
- [x] Add automated health, damage, modifier, and effect tests.
- [x] Integrate the component into the player and validate automated behavior through CI.

Specification: [Health & Damage Foundation](docs/architecture/HEALTH_AND_DAMAGE_SPEC.md).

## Enemy Health UI

- [x] Implement regular enemy health-bar presentation (runtime rendering validation pending).
- [x] Implement boss health-bar presentation and encounter lifecycle binding (runtime rendering validation pending).
- [x] Add automated boss health-bar lifecycle, name presentation, and health-ratio tests.
- [x] Align the portrait/resource group and hotbar to a shared bottom baseline (automated layout validation added).

Specifications: [Regular Enemy Health Bar](docs/architecture/ENEMY_HEALTH_BAR_SPEC.md), [Boss Health Bar](docs/architecture/BOSS_HEALTH_BAR_SPEC.md).

## Weapons

- [ ] Implement WeaponData resources.
- [ ] Implement WeaponController.
- [ ] Implement weapon attack lifecycle.
- [ ] Implement attack cooldown handling.
- [ ] Implement initial sword attack.

## Hit Detection

- [ ] Implement hitbox architecture.
- [ ] Implement hurtbox architecture.
- [ ] Configure collision layers and masks.
- [ ] Integrate hit detection with damage reception.
- [ ] Validate attack detection and damage application.

## First Combatant

- [ ] Implement production enemy scene (temporary dummy actors exist only for UI testing).
- [x] Integrate HealthComponent into temporary regular and boss dummy actors.
- [ ] Integrate health and damage components into the first production enemy.
- [ ] Connect player attacks to enemy damage.
- [ ] Implement basic combat feedback.
- [ ] Validate the complete player-versus-enemy combat loop.

**Deliverable:** Player can fight an enemy.

---

# Phase 3 — Enemy AI

**Goal:** Create a functional combat encounter.

- [ ] Implement enemy detection.
- [ ] Implement enemy navigation.
- [ ] Implement enemy state machine.
- [ ] Implement enemy attack behavior.
- [ ] Implement damage reactions.
- [ ] Implement enemy death.
- [ ] Implement loot functionality.
- [ ] Validate enemy combat behavior.

**Deliverable:** Functional combat encounter.

---

# Phase 4 — RPG Foundation

**Goal:** Establish the first complete gameplay loop.

- [ ] Implement inventory system.
- [ ] Implement equipment system.
- [ ] Implement interaction system.
- [ ] Implement initial NPC.
- [ ] Implement quest foundation.
- [ ] Implement save/load system.
- [x] Implement initial gameplay HUD prototype.
- [ ] Connect HUD resource bars to their gameplay systems (health is connected; mana and energy remain presentation placeholders).
- [ ] Connect hotbar slots to skill and action-item systems.
- [ ] Validate the initial gameplay loop.

**HUD prototype scope:** Square hero portrait placeholder with overlapping level badge; health, mana, and energy bars; five skill slots and two action-item slots. Mana/energy values and hotbar contents are still placeholders. The layout has been visually reviewed by the project owner; final production assets and gameplay bindings remain pending.

**Deliverable:** First complete gameplay loop.

---

## Spell Book & Spell Progression

**Status:** Initial implementation added on `feature/spell-book-progression`; Godot import, automated tests, and in-engine UI validation pending.

- [x] Add the data-driven catalogue for the eight initial spells and their existing idle/active icons.
- [x] Add player spell discovery and revocation APIs; new players start with an empty collection.
- [x] Add the five-slot loadout with discovery validation, duplicate assignments, and replacement behavior.
- [x] Route hotbar input to a spell-cast request without implementing spell effects.
- [x] Remove the temporary `1`, `2`, and `3` dummy damage/heal shortcuts so number keys are reserved for spell slots.
- [x] Add the Spell Book UI, category navigation, discovered-only collection, equip controls, and pause/resume behavior.
- [x] Bind the gameplay hotbar to the authoritative spell loadout and casting presentation state.
- [x] Add `spell add <spell_id>` and `spell add_all` developer commands.
- [x] Add architecture documentation and automated test coverage.
- [ ] Run Godot 4.7.2 project import and the new spell progression, loadout, developer-console, and Spell Book UI tests.
- [ ] Validate the Spell Book at 1280 × 720 and 16:10 resolutions.
- [ ] Integrate progression and loadout with the gameplay save/load system when that system exists.
- [ ] Connect story progression events to spell discovery after the relevant unlock beats are authored.
- [ ] Connect a spell runtime to `spell_cast_requested` after spell targeting and balance decisions are approved.

Specification: [Spell Catalogue, Progression & Spell Book](docs/architecture/SPELL_BOOK_SPEC.md).

# Phase 5 — Vertical Slice Polish

**Goal:** Produce a presentable vertical slice.

- [ ] Refine art direction implementation.
- [ ] Polish character animations.
- [ ] Integrate audio.
- [ ] Refine lighting.
- [ ] Improve UI.
- [ ] Validate gameplay balance.
- [ ] Profile and optimize performance.
- [ ] Perform regression testing.
- [ ] Validate the vertical slice on target hardware.

**Deliverable:** Presentable vertical slice.

---

# Engineering Quality Checklist

## Architecture

- [ ] Keep systems modular and responsibilities clearly separated.
- [ ] Prefer composition over unnecessary inheritance.
- [ ] Use typed GDScript where practical.
- [ ] Keep gameplay data separate from behavior.
- [ ] Prefer Godot-native capabilities.
- [ ] Avoid unnecessary autoloads and external dependencies.
- [ ] Preserve compatibility when changing existing systems.

## Testing

- [ ] Add unit tests for reusable gameplay logic.
- [ ] Add integration tests for interactions between systems.
- [ ] Validate important gameplay behavior manually.
- [ ] Cover edge cases and failure scenarios.
- [ ] Run relevant tests before merging changes.

## Performance and Reliability

- [ ] Monitor frame-time stability.
- [ ] Profile before optimizing.
- [ ] Validate resource loading and scene initialization.
- [ ] Avoid unnecessary allocations in frequently executed code.
- [ ] Check runtime errors and warnings.

## Repository and Documentation

- [ ] Keep generated Godot cache files out of version control.
- [ ] Preserve relevant Godot resource UID files.
- [x] Document significant architectural decisions for implemented systems.
- [x] Keep documentation synchronized with the current Phase 0 implementation; continue updating docs as APIs evolve.
- [ ] Review Git diffs before committing.
- [ ] Use meaningful commit messages.
- [x] Establish a reliable write-capable GitHub workflow for repository changes and pull request creation.

---

# Development Rules

1. Only mark tasks complete after implementation and validation.
2. Do not introduce unapproved gameplay or product features.
3. Do not make independent art-direction or game-design decisions.
4. Keep implementation within the agreed project scope.
5. Ask for clarification when requirements are ambiguous.
6. Document significant technical decisions.
7. Do not claim tests or builds passed unless they were actually executed.
8. Update this tracker whenever a milestone or task is completed.

---

**Last update:** 2026-12-02  
**Project status:** Active Development
