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

The initial movement and aiming foundation is implemented and runtime-validated. The next planned milestone is the combat foundation, starting with health and damage contracts.

Keep decisions explicit. Do not add frameworks or global singletons without a concrete need.
