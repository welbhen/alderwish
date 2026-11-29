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
- [ ] Health & Damage technical foundation implemented and tested.
- [ ] First combat prototype implemented.
- [ ] First complete gameplay loop implemented.
- [ ] First vertical slice completed.

**Current milestone:** Phase 2 — Combat Foundation  
**Next recommended task:** Implement the Health & Damage Foundation according to `docs/architecture/HEALTH_AND_DAMAGE_SPEC.md`.

---

# Phase 1 — Technical Foundation

**Goal:** Establish a playable technical foundation.

**Status:** Initial movement foundation implemented and validated; production asset work remains pending.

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

**Status:** Health & Damage gameplay rules approved and documented; implementation pending.

## Health and Damage

- [x] Define and approve health and damage gameplay rules.
- [x] Document the Health & Damage technical specification.
- [ ] Implement shared one-decimal rounding and damage calculations.
- [ ] Define and validate extensible damage categories.
- [ ] Implement reusable HealthComponent.
- [ ] Implement direct damage reception and category modifiers.
- [ ] Implement healing and maximum-health capping.
- [ ] Implement health depletion and death notification.
- [ ] Implement BUFF/DEBUFF effect lifecycle.
- [ ] Implement healing-over-time and damage-over-time.
- [ ] Implement effect replacement, potency refresh, and duration reset.
- [ ] Add automated health, damage, modifier, and effect tests.
- [ ] Integrate the component into a test actor and validate in Godot 4.7.2.

Specification: [Health & Damage Foundation](docs/architecture/HEALTH_AND_DAMAGE_SPEC.md).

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

- [ ] Implement initial enemy scene.
- [ ] Integrate health and damage components.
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
- [ ] Implement basic HUD.
- [ ] Validate the initial gameplay loop.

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
- [ ] Document significant architectural decisions.
- [ ] Keep documentation synchronized with implementation.
- [ ] Review Git diffs before committing.
- [ ] Use meaningful commit messages.
- [ ] Investigate and establish a reliable write-capable GitHub workflow for repository changes and pull request creation.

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

**Last update:** 2026-11-29  
**Project status:** Active Development
