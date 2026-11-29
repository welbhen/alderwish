# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

# Game Settings Foundation

**Status:** Initial technical implementation  
**Scope:** Persistent player preferences  
**Engine:** Godot 4.7.2 Standard / GDScript

## Purpose

Provide one Godot-native owner for player preferences that need to be read by multiple systems and persisted between game sessions. The first preference controls visibility of health bars above regular enemies.

This is a technical foundation, not a general gameplay configuration database. Add preferences deliberately as their requirements become approved.

## Ownership and access

- GameSettings is registered as an autoload so scenes and systems can access the same settings instance.
- The service owns preference loading, validation, persistence, and change notification.
- Consumers read the typed `show_enemy_health_bars` property.
- Consumers change it through `set_show_enemy_health_bars(enabled)`.
- A typed signal notifies interested systems after a successful persisted change.
- UI presentation and actor health state remain outside this service.

## Persistence

- Use Godot's ConfigFile at `user://settings.cfg`.
- Store the preference under section `ui`, key `show_enemy_health_bars`.
- The default is enabled.
- Missing settings files and missing keys retain the default.
- Invalid stored types are ignored and the default is retained.
- Failed reads or writes are reported; a failed write does not leave the in-memory value changed.
- Only successfully persisted changes emit the preference-changed signal.
- Existing installations are migrated from `ui/show_creature_health_bars` when the new key is absent. The boolean value is preserved, the new key is written, and the legacy key is removed after a successful save.
- If migration persistence fails, the migrated value is used for the current session and migration is retried on the next launch.

## First preference

| Property | Type | Default | Purpose |
| --- | --- | --- | --- |
| show_enemy_health_bars | bool | true | Controls visibility of health bars above regular enemies |

Boss health-bar visibility is not controlled by this preference; the approved requirement is that boss health is displayed independently while its encounter is active.

## Validation

The standalone SceneTree test runner covers:
- Enabled default value when no preference exists.
- Updating and persisting the preference.
- Reloading the preference in a new service instance.
- Change notification and avoiding duplicate notifications.
- Migration from the legacy creature-health-bar key, including preservation of its value and removal of the old key.
- Invalid stored value types falling back to the default.

Run with Godot 4.7.2:

    godot --headless --path . --script res://tests/core/game_settings_test.gd
