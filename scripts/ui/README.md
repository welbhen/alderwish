# Gameplay HUD Components

Reusable UI scenes:

- `scenes/ui/player_hud.tscn`: bottom-left player portrait, resources, and hotbar.
- `scenes/ui/world_status_hud.tscn`: top-right world status, objective, and recent events.
- `scenes/ui/enemy_health_bar.tscn`: world-space regular enemy health display.
- `scenes/ui/boss_health_bar.tscn`: screen-space boss encounter health display.

## Player HUD

- Health is connected to the player's HealthComponent signal and initial state.
- Mana and energy remain presentation-only placeholders.
- Five skill slots and two action-item slots are created from reusable slot components.
- Portrait and slot symbols are temporary placeholders.

## World Status HUD

The World Status HUD is independent of PlayerHUD. It observes authoritative gameplay state through presentation APIs. Future world/time, weather, area, quest, combat, inventory, and system owners call the HUD; it does not own or simulate those systems.

See `docs/ui/WORLD_STATUS_HUD_ASSETS.md` for designer PNG paths. Public integration methods and signal contracts are documented in `scripts/ui/world_status_hud.gd`.

## Validation

Run the project with Godot 4.7.2 Standard and inspect the main scene at 1920 × 1080 and a smaller window size. Automated tests cover state and queue contracts; runtime visual tuning requires in-engine review.
