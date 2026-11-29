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

## Regular enemy health bar

- `EnemyHealthBar` is a reusable world-space scene at `scenes/ui/enemy_health_bar.tscn`.
- It renders a 112 × 10 pixel UI surface through a SubViewport onto an upright camera-facing Sprite3D.
- It binds to an actor's HealthComponent and GameSettings; it does not own gameplay health.
- It remains hidden until damage, then stays visible until death while the preference is enabled.
- See `docs/architecture/ENEMY_HEALTH_BAR_SPEC.md` for the approved presentation and lifecycle contract.
