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
- [x] Migrate the creature health-bar preference to the designer-approved enemy health-bar preference.
- [x] Implement reusable regular enemy health-bar UI component with configurable display names (runtime rendering validation pending).
- [x] Implement reusable screen-space boss health-bar UI component with configurable display names (runtime rendering validation pending).
- [x] Add temporary regular-enemy and boss dummy scenes for combat UI testing.
- [x] Add temporary keyboard controls for damaging/healing the dummy actors.
- [ ] First combat prototype implemented.
- [ ] First complete gameplay loop implemented.
- [ ] First vertical slice completed.

**Current milestone:** Phase 0 — Pointer & Interaction Foundation  
**Next recommended task:** Install the approved pointer and World Status HUD PNG assets, then review both HUDs in Godot 4.7.2.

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

**Status:** Implementation and designer asset integration are in PR #17. Pointer and World Status PNG assets are present in the branch; Godot runtime validation and remaining integrations are pending.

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
- [ ] Add authoritative range/availability providers from combat and interaction systems.
- [ ] Define overlap priority and occlusion behavior after a focused prototype/design decision.
- [ ] Connect combat lifecycle to `PointerPresenter.set_attack_active()` so the reticle appears during active attacks.
- [ ] Integrate skill, item-use, inventory, and pause requests with their owning gameplay/UI systems.
- [ ] Run automated tests and validate the main scene in Godot 4.7.2.
- [x] Implement API-first World Status HUD presenter and mount it independently in the main HUD layer.
- [x] Add day/night crossfade, hero-matched 112×112 day/night card, enlarged weather/compass indicators, Day X counter, persistent quest, and temporary notification feed.
- [x] Add World Status HUD contract tests and CI step (execution pending).
- [x] Add all supplied World Status HUD icon, panel, and six location illustration PNG assets to the documented asset paths.
- [x] Add location discovery notifications to the Recent Events feed with illustration, name, optional subtitle, priority, aggregation, and timed dismissal.
- [x] Document World Status HUD ownership boundaries, scene integration, public APIs, signals, event behavior, asset mapping, and validation status in [World Status HUD Specification](docs/architecture/WORLD_STATUS_HUD_SPEC.md).
- [ ] Verify enlarged HUD at 1920×1080 and smaller window sizes, including weather fallback, compass legibility, quest/notification layout, and discovery illustration cropping in Godot 4.7.2.

**Deliverable:** A functional, replaceable pointer and input-request foundation plus an API-first World Status HUD. It does not implement weapon attacks, object behavior, inventory, pause UI, skill execution, item consumption, world simulation, quest progression, or area-discovery persistence.

World Status HUD specification: [World Status HUD Architecture & Integration](docs/architecture/WORLD_STATUS_HUD_SPEC.md).  
Pointer specification: [Pointer & Interaction Foundation](docs/architecture/POINTER_INTERACTION_FOUNDATION.md).

---

# Phase 1 — Technical Foundation

**Goal:** Establish a playable technical foundation.

**Status:** Not the active milestone. Initial movement foundation is implemented; production character asset integration remains pending. Resume after Phase 0 is closed.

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

## Enemy Health UI\n\n- [x] Implement regular enemy health-bar presentation (runtime rendering validation pending).\n- [x] Implement boss health-bar presentation and encounter lifecycle binding (runtime rendering validation pending).\n- [x] Add automated boss health-bar lifecycle, name presentation, and health-ratio tests.\n- [x] Align the portrait/resource group and hotbar to a shared bottom baseline (automated layout validation added).\n\nSpecifications: [Regular Enemy Health Bar](docs/architecture/ENEMY_HEALTH_BAR_SPEC.md), [Boss Health Bar](docs/architecture/BOSS_HEALTH_BAR_SPEC.md).\n\n## Weapons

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

**Last update:** 2026-12-01  
**Project status:** Active Development
