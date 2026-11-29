# Copyright 2026 Welberth Marques
# github.com/welbhen/alderwish
# SPDX-License-Identifier: LicenseRef-Alderwish-Proprietary

# Game Settings Foundation

**Status:** Initial technical implementation  
**Scope:** Persistent player preferences  
**Engine:** Godot 4.7.2 Standard / GDScript

## Purpose

Provide one Godot-native owner for player preferences that need to be read by multiple systems and persisted between game sessions. The first preference is whether ordinary creature health bars are visible.

This is a technical foundation, not a general gameplay configuration database. Add preferences deliberately as their requirements become approved.

## Ownership and access

- GameSettings is registered as an autoload so scenes and systems can access the same settings instance.
- The service owns preference loading, validation, persistence, and change notification.
- Consumers read the typed show_creature_health_bars property.
- Consumers change it through set_show_creature_health_bars(enabled).
- A typed signal notifies interested systems after a successful persisted change.
- UI presentation and actor health state remain outside this service.

## Persistence

- Use Godot's ConfigFile at user://settings.cfg.
- Store the preference under section ui, key show_creature_health_bars.
- The initial default is disabled.
- Missing settings files and missing keys retain defaults.
- Invalid stored types are ignored and defaults are retained.
- Failed reads or writes are reported; a failed write does not leave the in-memory value changed.
- Only successfully persisted changes emit the preference-changed signal.

## First preference

| Property | Type | Default | Purpose |
| --- | --- | --- | --- |
| show_creature_health_bars | bool | false | Controls visibility of health bars above ordinary creatures |

Boss health-bar visibility is not controlled by this preference; the approved requirement is that boss health is displayed.

## Validation

The standalone SceneTree test runner covers:
- Default value when no settings file exists.
- Updating and persisting the preference.
- Reloading the preference in a new service instance.
- Change notification and avoiding duplicate notifications.
- Invalid stored value types falling back to the default.

Run with Godot 4.7.2:

    godot --headless --path . --script res://tests/core/game_settings_test.gd
