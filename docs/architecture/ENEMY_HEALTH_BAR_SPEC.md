# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

# Regular Enemy Health Bar

**Status:** Design approved; reusable presentation component implemented pending runtime validation  
**Engine:** Godot 4.7.2 Standard / GDScript

## Approved presentation

The regular enemy health bar follows `docs/ui` design handoff supplied for implementation:

- 112 × 10 screen pixels at the 1920 × 1080 baseline.
- Red fill `#C94B4B`.
- Thin bronze/gold frame `#B18A55`.
- Dark brown background `#30251F`.
- Subtly rounded corners.
- Billboard facing the active camera while remaining upright.
- Positioned 0.25 world units above its parent head anchor.
- Displays only the remaining-health proportion; no text or statistics.
- Health reduction is animated smoothly.

The bar uses a 2D `SubViewport` rendered onto a `Sprite3D`. Its pixel size is derived from the active orthographic camera's vertical size and viewport height, preserving the specified screen dimensions as the viewport resolution changes. The main project camera is orthographic; the fallback size is configurable for scenes without an active orthographic camera.

## Lifecycle and ownership

- The bar is hidden until its bound `HealthComponent` reports positive damage.
- It remains visible after damage, including through subsequent healing, until death.
- Death hides the bar.
- `GameSettings.show_enemy_health_bars` gates presentation visibility. Disabling the preference hides an already revealed bar; reenabling it restores the bar if the actor has already taken damage and is alive.
- The bar observes `HealthComponent`; it never owns or changes health state.
- Boss bars are outside this component and are not affected by this preference.

Attach the reusable `scenes/ui/enemy_health_bar.tscn` beneath an enemy's dedicated head `Marker3D`. The component adds its approved 0.25-unit local Y offset. Bind the actor's `HealthComponent` through `health_component_path` or `bind_health_component()`.

## Animation

The fill animates to the new health ratio using a configurable Tween. The initial implementation default is 0.2 seconds; this is a technical tuning default, not a separately approved design timing. Keep it configurable and request design review if visual validation indicates a change is needed.

## Validation

Run with Godot 4.7.2:

    godot --headless --path . --script res://tests/ui/enemy_health_bar_test.gd

The automated test covers initial hidden state, damage reveal, healing behavior, death hiding, preference changes, and health-component rebinding. Runtime rendering and readability still require manual review at the 1920 × 1080 baseline and common smaller resolutions/UI scales.
