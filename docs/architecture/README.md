# Architecture Documentation

This directory contains the technical architecture and decision records for ALDERWISH.

## Current foundation

- Engine: Godot 4.7.2 Standard
- Language: GDScript, typed where practical
- World: 3D with a fixed orthographic isometric presentation
- Primary architecture: Godot-native scenes, nodes, and Resources
- Communication: direct calls for close collaborators; signals for observable events
- Global services: only when genuinely required

## Initial implementation sequence

1. Project configuration and repository conventions.
2. Input actions.
3. Isometric camera.
4. Camera-relative player movement.
5. Mouse-directed aiming.
6. First playable validation.

Phase 0 — Pointer & Interaction Foundation is complete: pointer/input contracts, designer assets, and the API-first World Status HUD are implemented; automated CI passed and the project owner completed Godot runtime/visual validation. Phase 1 — Technical Foundation is active. The initial movement and aiming foundation is implemented and runtime-validated; production character asset integration remains pending.

## Combat Foundation

The approved gameplay rules and proposed technical boundaries for health, damage modifiers, damage categories, healing, buffs, debuffs, and death are documented in [Health & Damage Foundation](HEALTH_AND_DAMAGE_SPEC.md).

The specification has been implemented as a reusable HealthComponent foundation with automated tests and CI validation. Weapon attacks, hit detection, and the first complete combat loop remain future work.

Keep decisions explicit. Do not add frameworks or global singletons without a concrete need.

## World Environment

The first forest clearing blockout is documented in [Forest Ground Prototype](FOREST_GROUND_PROTOTYPE.md). Its implementation is complete on the current feature branch: a continuous generated terrain mesh, matching collision, vertex-colored grass/moss/soil zones, a denser procedural grass surface, a defined dirt path, provisional perimeter trees, and authored nature details. The project owner has accepted the current grass density and HUD text contrast. Godot 4.7.2 import, automated tests, traversal/collision checks, and the remaining path/tree composition review are pending; production environment asset integration remains future work.
