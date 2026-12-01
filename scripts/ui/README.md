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

The World Status HUD is independent of PlayerHUD and is mounted under the main scene's `HUDLayer`. It is a presentation-only component: world time, weather, area, quest, and other gameplay owners publish authoritative state through its public API. The HUD does not simulate or own those systems.

**Implementation:** `scripts/ui/world_status_hud.gd` (`WorldStatusHUD`)  
**Scene:** `scenes/ui/world_status_hud.tscn`  
**Architecture/API specification:** [WORLD_STATUS_HUD_SPEC.md](../../docs/architecture/WORLD_STATUS_HUD_SPEC.md)  
**Asset handoff:** [WORLD_STATUS_HUD_ASSETS.md](../../docs/ui/WORLD_STATUS_HUD_ASSETS.md)

### Public integration API

| Method | Intended publisher / purpose |
|---|---|
| `set_day_night_state(state, animate)` | World clock publishes DAY/NIGHT |
| `set_weather_state(weather_id)` | Weather system publishes cloudy/rain/snow/storm or empty |
| `set_location(name, texture)` | Area system publishes current location state; name is retained/signaled but not shown in the badge |
| `set_camera(camera)` | Camera owner replaces observed compass camera |
| `set_current_objective(objective, quest_title)` | Quest/tracking system updates persistent objective |
| `set_contextual_indicator(id, texture, tooltip)` | Gameplay/UI owner adds or updates a contextual icon |
| `clear_contextual_indicator(id)` | Owner hides its contextual icon |
| `publish_event(category, priority, message, duration, aggregation_key)` | Any gameplay owner publishes a short-lived feed event |
| `publish_location_discovery(location_type, name, subtitle, duration)` | Area/biome owner publishes a location discovery card using its typed illustration |
| `clear_events()` | Owner clears the transient event feed |

Signals:
- `day_night_state_changed(state)`
- `weather_state_changed(weather_id)`
- `location_changed(location_name)`
- `compass_heading_changed(screen_angle)`
- `objective_changed(objective, quest_title)`
- `event_published(category, priority, message)`

### Location discovery

Location discoveries appear inside the existing Recent Events feed, not in a separate popup. The publisher supplies a location type: `sand_desert`, `snow`, `city`, `forest`, `mountains`, or `ruins_dungeon`. The card shows the corresponding large illustration, location name, and optional subtitle. The default duration is eight seconds.

The area system—not the HUD—decides whether an entry is a first discovery and when to publish it. The HUD does not persist visited locations.

### Ownership and constraints

- The HUD observes the active camera and rotates the compass; it never controls camera movement.
- The area system owns region transitions and discovery rules.
- The quest system owns objective selection and progression.
- The event feed is transient, prioritized, and capacity-limited; it is not a quest log or persistent history.
- Floating damage numbers and combat hit feedback are outside this component.

## Validation

Automated contract tests are in `tests/ui/world_status_hud_test.gd` and are included in `.github/workflows/godot-tests.yml`. The test runner covers visual hierarchy/layout contracts, compass heading and fixed pivot, objective and weather states, event queue capacity/priority/validation/aggregation, preview content, and typed location discovery artwork. The completed Phase 0 revision passed GitHub Actions. The project owner also completed Godot 4.7.2 runtime and visual validation.
