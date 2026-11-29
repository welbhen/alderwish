# Gameplay HUD Prototype

The first HUD prototype is a reusable Godot Control scene at
scenes/ui/player_hud.tscn.

## Components

- PlayerHUD: assembles the status panel and seven hotbar slots.
- HUDResourceBar: reusable labeled resource bar.
- HUDHotbarSlot: reusable hotbar slot presentation.

## Current behavior

- Health is connected to the player's HealthComponent signal and initial state.
- Mana and energy are explicitly marked as placeholders. Their values are presentation-only and do not imply implemented resource mechanics.
- Five skill slots and two action-item slots are created from reusable slot components.
- Portrait and slot symbols are temporary placeholders, not production art.

The composition follows the approved HUD reference's lower-left placement and
compact status-panel/hotbar grouping. Exact element dimensions are prototype
values because no authoritative per-element measurements were supplied.

## Validation

Run the project with Godot 4.7.2 Standard and inspect the main scene at the
1920 x 1080 baseline and a smaller window size. The HUD uses viewport anchors
and container sizing; final visual tuning remains subject to runtime review.
