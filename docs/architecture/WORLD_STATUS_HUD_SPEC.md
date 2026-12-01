# World Status HUD — Architecture & Integration Specification

**Status:** Implemented in PR #17; automated tests added; Godot runtime and visual validation pending.  
**Engine:** Godot 4.7.2 Standard / GDScript  
**Scene:** `res://scenes/ui/world_status_hud.tscn`  
**Implementation:** `res://scripts/ui/world_status_hud.gd`  
**Class:** `WorldStatusHUD`

## 1. Purpose and ownership

The World Status HUD is a reusable presentation component mounted under the main scene's `HUDLayer`. It is independent of `PlayerHUD`.

It presents state supplied by authoritative gameplay systems. It does **not** own or simulate:
- World clock or day/night progression.
- Weather simulation or weather transitions.
- Area/biome transitions or visited-location discovery state.
- Quest selection, tracking, or objective progression.
- Combat, inventory, skills, item use, or other gameplay rules.

The owning system calls the relevant public method when its authoritative state changes. This API-first boundary allows those systems to be implemented later without coupling them to the HUD internals.

## 2. Scene integration

The reusable scene is mounted as a child of the main `HUDLayer`:

```text
Main
└── HUDLayer (CanvasLayer)
    ├── PlayerHUD
    ├── WorldStatusHUD
    ├── BossHealthBar
    └── PointerPresenter
```

The HUD fills the available CanvasLayer viewport and ignores mouse input. Its content is constructed by `WorldStatusHUD._build_hud()`.

The camera is resolved from the exported `camera_path`, whose default is `../../CameraRig/Camera3D` relative to the HUD. Integrators with a different scene hierarchy must set this path or call `set_camera()`.

## 3. Public API

All methods below are public integration points on the `WorldStatusHUD` node.

### Day/night

```gdscript
set_day_night_state(state: int, animate: bool = true) -> void
```

- `state` must be `WorldStatusHUD.DayNightState.DAY` or `WorldStatusHUD.DayNightState.NIGHT`.
- Crossfades the day and night illustrations over `celestial_crossfade_seconds` (default 0.45 seconds) when `animate` is true.
- Existing celestial transition tween is killed before a new transition begins.
- Invalid enum values are rejected with a warning.
- Emits `day_night_state_changed(state)`.

The HUD initializes to DAY without animation. The world clock must publish its actual state after initialization if the world begins at night.

### Weather

```gdscript
set_weather_state(weather_id: String) -> void
```

Supported keys: `cloudy`, `rain`, `snow`, `storm`.

- Keys are trimmed and lowercased.
- Empty or unsupported keys hide the weather indicator.
- Emits `weather_state_changed(weather_id)` with the normalized key (including an empty or unsupported key).

### Current location indicator

```gdscript
set_location(location_name: String, location_texture: Texture2D = null) -> void
```

- Displays the supplied region name beside the compass.
- Uses the generic `icon_location.png` when no texture is supplied.
- An optional caller-provided texture supports future biome-specific small indicator icons.
- Empty names hide both icon and label.
- Emits `location_changed(location_name)`.

This compact indicator is distinct from the large location discovery illustrations described in section 6.

### Compass camera binding

```gdscript
set_camera(camera: Camera3D) -> void
```

- Replaces the camera observed by the HUD and resets the cached heading.
- The HUD never rotates or controls the camera.
- Each process frame, the HUD projects world north into camera space, rotates the compass texture accordingly, and emits `compass_heading_changed(screen_angle)` when the computed angle changes.
- The default camera is resolved from `camera_path`.

### Current objective

```gdscript
set_current_objective(objective: String, quest_title: String = "") -> void
```

- Displays the objective and optional quest title in the persistent Current Objective panel.
- An empty objective hides the panel and quest title.
- Emits `objective_changed(objective, quest_title)` after trimming surrounding whitespace.

### Contextual indicators

```gdscript
set_contextual_indicator(identifier: String, texture: Texture2D, tooltip: String = "") -> void
clear_contextual_indicator(identifier: String) -> void
```

- Adds or updates a dynamic icon in the contextual indicator row.
- The identifier is trimmed and is used as the in-memory key.
- A blank identifier or null texture is ignored.
- Clearing hides the icon but retains its node for reuse.
- The caller owns the texture resource and the meaning/lifetime of the indicator.

### General notification/event feed

```gdscript
publish_event(
    category: int,
    priority: int,
    message: String,
    duration_override: float = -1.0,
    aggregation_key: String = ""
) -> void

clear_events() -> void
```

Categories:
- `EventCategory.NOTIFICATION`
- `EventCategory.POSITIVE`
- `EventCategory.IMPORTANT`
- `EventCategory.DISCOVERY`
- `EventCategory.MAGIC`
- `EventCategory.CRITICAL`

Priorities:
- `EventPriority.NORMAL`
- `EventPriority.IMPORTANT`
- `EventPriority.CRITICAL`

Behavior:
- Blank messages, invalid categories/priorities, and non-finite/non-positive effective durations are ignored.
- Default duration is 4 seconds for NORMAL, 6 seconds for IMPORTANT, and 8 seconds for CRITICAL.
- A positive `duration_override` replaces the default. A non-positive override uses the priority default.
- Higher priority events sort first; newer events sort first within equal priority.
- `visible_event_capacity` defaults to 4 and is exported with a range of 1–4. Excess lower-ranked entries are discarded.
- The feed panel is hidden when the queue is empty.
- `aggregation_key` optionally prevents duplicate entries with the same key and message from being appended; a duplicate extends the existing remaining lifetime to the greater duration.
- `clear_events()` clears the queue and rebuilds the feed.
- Emits `event_published(category, priority, message)` for a newly enqueued event. Aggregated duplicates do not emit a second event.

### Location discovery notification

```gdscript
publish_location_discovery(
    location_id: String,
    location_name: String,
    subtitle: String = "",
    duration_override: float = 8.0
) -> void
```

Supported location IDs:
- `sand_desert`
- `snow`
- `city`
- `forest`
- `mountains`
- `ruins_dungeon`

The method:
1. Trims and lowercases the location ID.
2. Resolves the corresponding authored illustration under `assets/ui/world_status/locations/`.
3. Rejects unknown IDs, missing image resources, and blank location names.
4. Enqueues an IMPORTANT-priority DISCOVERY event in the existing Recent Events feed.
5. Displays the location illustration, location name, and optional subtitle in the event row.

The default duration is 8 seconds. If a caller explicitly passes a non-positive duration, the queue's priority default is used instead (6 seconds for IMPORTANT).

The location event uses `location:<location_id>` as its aggregation key. Re-publishing the same location ID and same name while it remains queued extends its lifetime rather than adding another row. A different name for the same location ID is a distinct event.

**Discovery policy belongs to the area system:** the area/biome owner decides whether an entry is a first discovery and when to publish. The HUD does not persist visited locations, detect area entry, or suppress repeat visits across sessions.

## 4. Signals

| Signal | Emitted when |
|---|---|
| `day_night_state_changed(state)` | A valid day/night state is applied |
| `weather_state_changed(weather_id)` | A weather key is applied, including empty/unsupported normalized keys |
| `location_changed(location_name)` | The compact location indicator is updated |
| `compass_heading_changed(screen_angle)` | The observed camera heading changes |
| `objective_changed(objective, quest_title)` | The current objective is updated |
| `event_published(category, priority, message)` | A new event is enqueued (not for an aggregated duplicate) |

## 5. Assets

All current World Status assets are stored under `assets/ui/world_status/`.

### Icons

| File | Usage |
|---|---|
| `icons/icon_day_sun.png` | Day state |
| `icons/icon_night_moon.png` | Night state |
| `icons/icon_weather_cloudy.png` | Cloudy weather |
| `icons/icon_weather_rain.png` | Rain |
| `icons/icon_weather_snow.png` | Snow |
| `icons/icon_weather_storm.png` | Storm |
| `icons/icon_location.png` | Compact location indicator fallback |
| `icons/icon_compass.png` | Rotating compass |
| `icons/icon_warning.png` | Notification, important, and critical event glyph |
| `icons/icon_discovery_star.png` | Positive and discovery event glyph |
| `icons/icon_magic.png` | Magic event glyph |

Other supplied icons (`icon_chest.png`, `icon_combat_swords.png`, `icon_currency.png`, `icon_defense_shield.png`, `icon_healing.png`, `icon_quest_book.png`, `icon_quest_scroll.png`) are retained in the shared asset folder but are not currently consumed by this component.

### Panels

| File | Usage |
|---|---|
| `panels/panel_current_objective.png` | Persistent objective panel |
| `panels/panel_recent_events.png` | Recent Events feed background |
| `panels/panel_event_notification.png` | Normal notification |
| `panels/panel_event_positive.png` | Positive event |
| `panels/panel_event_important.png` | Important event |
| `panels/panel_event_discovery.png` | Discovery, including location discovery |
| `panels/panel_event_magic.png` | Magic event |
| `panels/panel_event_critical.png` | Critical event |

### Location illustrations

| ID | File |
|---|---|
| `sand_desert` | `locations/location_sand_desert.png` |
| `snow` | `locations/location_snow.png` |
| `city` | `locations/location_city.png` |
| `forest` | `locations/location_forest.png` |
| `mountains` | `locations/location_mountains.png` |
| `ruins_dungeon` | `locations/location_ruins_dungeon.png` |

For the complete designer handoff and exact asset directory structure, see [World Status HUD Asset Installation](../ui/WORLD_STATUS_HUD_ASSETS.md).

## 6. Exported configuration

| Property | Default | Purpose |
|---|---:|---|
| `camera_path` | `../../CameraRig/Camera3D` | Camera observed for compass rotation |
| `celestial_crossfade_seconds` | 0.45 | Day/night crossfade duration |
| `visible_event_capacity` | 4 | Maximum number of retained event rows (1–4) |
| `objective_panel_size` | 480 × 45 | Objective panel minimum size |
| `event_feed_size` | 480 × 220 | Recent Events panel minimum size |
| `indicator_icon_size` | 42 × 42 | Weather/location/context icon size |
| `compass_icon_size` | 42 × 42 | Compass icon size |

These are implementation defaults, not final art-direction constraints. Runtime visual review may tune them.

## 7. Automated coverage and validation

The test runner is `res://tests/ui/world_status_hud_test.gd`. It covers:
- Objective content and empty-state visibility.
- Supported and unsupported weather state behavior.
- Event queue capacity and priority ordering.
- Empty-message and invalid-category rejection.
- Supported location discovery event creation and illustration-path mapping.
- Unsupported location ID and empty location-name rejection.

The GitHub Actions workflow runs this test after importing project resources with Godot 4.7.2.

**Validation status:** Tests have been added to CI, but this specification does not claim a passing run. Runtime visual validation remains pending, including:
- Main-scene startup and texture import.
- HUD placement at 1920 × 1080 and a smaller window size.
- Day/night crossfade and weather/location indicator legibility.
- Compass orientation while rotating the camera.
- Objective and event panel sizing.
- Location illustration cropping, subtitle readability, event priority, and fade timing.

## 8. Known boundaries

- No world clock, weather simulation, quest manager, area discovery persistence, or combat event producer is implemented by this HUD.
- Contextual indicator IDs and tooltips are caller-defined; no fixed semantic registry exists yet.
- Location discovery supports the six listed illustrations. Adding a new biome illustration requires adding the PNG and extending `LOCATION_IMAGE_PATHS`.
- The current event feed is a short-lived notification queue, not a persistent quest log or message history.
- Floating damage numbers and combat hit feedback are outside this component.
- Final layout, responsive behavior, and artwork scaling require in-engine review.
