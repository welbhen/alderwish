# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

# Regular Enemy Health Bar

**Status:** Design approved; reusable presentation component implemented pending runtime validation  
**Engine:** Godot 4.7.2 Standard / GDScript

## Approved presentation

- 112 × 10 screen pixels for the health bar at the 1920 × 1080 baseline.
- Enemy display name centered above the bar in Alderwish gold (#F0D9A8).
- Red fill (#C94B4B), thin bronze/gold frame (#B18A55), dark brown background (#30251F), and subtly rounded corners.
- Billboard facing the active camera while remaining upright.
- Positioned 0.25 world units above its parent head anchor.
- Health bar displays remaining-health proportion only; no numbers or statistics.
- Health reduction is animated smoothly.

The bar uses a 2D SubViewport rendered onto a Sprite3D. Its pixel size is derived from the active orthographic camera's vertical size and viewport height. The fallback size is configurable for scenes without an active orthographic camera.

## Identity and ownership

- The enemy actor or its data is the source of its display name.
- The owning actor supplies the name using the exported display_name property or bind_enemy(health_component, display_name).
- EnemyHealthBar owns only the name label and health presentation. It does not inspect enemy types or resolve identity through global lookups.
- The label is updated only when the name is assigned or changed, not every frame.
- Empty names hide the label.

## Lifecycle

- The bar is hidden until its bound HealthComponent reports positive damage.
- It remains visible after damage, including through subsequent healing, until death.
- Death hides the bar.
- GameSettings.show_enemy_health_bars gates presentation visibility. Disabling the preference hides an already revealed bar; reenabling it restores the bar if the actor has already taken damage and is alive.
- The bar observes HealthComponent; it never owns or changes health state.
- Boss bars are outside this component and are not affected by this preference.

Attach scenes/ui/enemy_health_bar.tscn beneath an enemy's dedicated head Marker3D. The component adds its 0.25-unit local Y offset. Bind the actor's HealthComponent through health_component_path or bind_health_component().

## Animation

The fill animates to the new health ratio using a configurable Tween. The initial implementation default is 0.2 seconds; this is a technical tuning default, not a separately approved design timing.

## Validation

Run with Godot 4.7.2:

    godot --headless --path . --script res://tests/ui/enemy_health_bar_test.gd

Automated coverage includes damage visibility lifecycle, preference changes, health-component rebinding, and display-name assignment/updates. Runtime rendering and readability still require manual review at the 1920 × 1080 baseline and common smaller resolutions/UI scales.
