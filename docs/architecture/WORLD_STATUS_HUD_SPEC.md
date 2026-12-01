# World Status HUD — Architecture & Integration Specification

**Status:** Phase 0 complete. Automated CI passed and the project owner completed final Godot 4.7.2 runtime and visual validation.  
**Engine:** Godot 4.7.2 Standard / GDScript  
**Scene:** `res://scenes/ui/world_status_hud.tscn`  
**Implementation:** `res://scripts/ui/world_status_hud.gd`  
**Class:** `WorldStatusHUD`

## 1. Purpose and ownership

The World Status HUD is a reusable presentation component mounted under the main scene's `HUDLayer`, independent of `PlayerHUD`. It presents authoritative world, weather, camera, quest, and gameplay-event state without owning gameplay progression or simulation.

## 2. Visual composition

The HUD is anchored to the top-right with two vertically stacked components, aligned to a common right edge:

1. **Main Badge** — persistent top-right composition, right-aligned with the viewport. The day/night card is 88×88 px and uses the PlayerHUD hero portrait styling (warm brown fill, 3 px gold border, 18 px corners, soft shadow). The sun/moon artwork is 62×62 px. Beside it, a 340×88 px status panel contains the Day X counter, a 48×48 px weather icon with its label to the right, and a 64×64 px compass. The combined Main Badge width is 438 px. Its contents are exactly:
   - Day/night icon (crossfaded sun/moon).
   - A textual `Day X` counter.
   - Current weather icon.
   - Camera-relative compass.
2. **Notifications Panel** — one shared rounded translucent green-charcoal surface (`#233030`, 30% opacity), 438 px wide to align exactly with the Main Badge, containing:
   - Persistent current quest row first, when an objective is active.
   - Temporary notification rows below the quest row, newest/highest priority first.

The Main Badge and Notifications Panel share the same 438 px width. The day/weather/compass panel and celestial card share an 88 px height. The weather icon and label are horizontally arranged. The compass texture rotates around a fixed 32×32 px center pivot inside a 64×64 px container; its position remains fixed while heading changes.

The main badge intentionally does not show location names or contextual indicators. Location is communicated through temporary discovery notifications.

The notification panel has no border, outline, or decorative frame. The quest row uses a subtle translucent forest-green tint (`#2A4E3E`) inside the shared surface and warm objective text (`#F0D9A8`). Temporary notification rows have no individual background panels or borders. Icons share a left column; text uses soft cream (`#E9E2CC`) with restrained category emphasis:
- Location/discovery/information: `#8EC9E8`
- Damage/danger: `#E67A7A`
- Positive/healing: `#8FD49A`
- Magic/special: `#C19AE8`
- General: `#E9E2CC`

All text and icons remain separate Godot UI nodes and textures, not baked into panel artwork.

## 3. Scene integration

```text
Main
└── HUDLayer (CanvasLayer)
    ├── PlayerHUD
    ├── WorldStatusHUD
    ├── BossHealthBar
    └── PointerPresenter
```

The HUD fills the viewport and ignores mouse input. The content is created by `WorldStatusHUD._build_hud()`. The camera defaults to `../../CameraRig/Camera3D`; alternate hierarchies can use `set_camera()`.

## 4. Public API and ownership

### Day/night

```gdscript
set_day_night_state(state: int, animate: bool = true) -> void
```

Accepts `WorldStatusHUD.DayNightState.DAY` or `NIGHT`, crossfades the matching icon over `celestial_crossfade_seconds` (0.45 seconds by default), and emits `day_night_state_changed(state)`. Invalid enum values are rejected.

### Day counter

```gdscript
set_day_count(day_count: int) -> void
```

The world/time system supplies the authoritative in-world day number. Values below one are rejected. The badge displays `Day X` and emits `day_count_changed(day_count)`. The prototype defaults to day 1 via `initial_day_count`; it does not advance the day itself.

### Weather

```gdscript
set_weather_state(weather_id: String) -> void
```

Supported keys: `cloudy`, `rain`, `snow`, `storm`. Keys are normalized to lowercase. Empty or unsupported weather values hide the weather indicator. Supported weather keys display their authored texture; if the texture cannot load, a large glyph fallback and label remain visible. Emits `weather_state_changed(weather_id)`.

### Location

```gdscript
set_location(location_name: String, location_texture: Texture2D = null) -> void
```

Retains the current location name as HUD state and emits `location_changed(location_name)`. It intentionally does not display a location icon or name in the Main Badge, in accordance with the design. The optional texture parameter remains for source compatibility but is not rendered. Discovery presentation uses `publish_location_discovery()`.

### Compass

```gdscript
set_camera(camera: Camera3D) -> void
```

The HUD observes but never controls the camera. It projects world north into camera space and rotates the compass texture when heading changes.

### Current quest

```gdscript
set_current_objective(objective: String, quest_title: String = "") -> void
```

Shows the persistent quest row at the top of the Notifications Panel. It never expires and is not part of the temporary queue. Empty objectives hide the row; quest selection/progression remains owned by the quest system. Emits `objective_changed(objective, quest_title)`.

### Temporary notifications

```gdscript
publish_event(category: int, priority: int, message: String,
    duration_override: float = -1.0, aggregation_key: String = "") -> void
clear_events() -> void
```

Categories: `NOTIFICATION`, `POSITIVE`, `IMPORTANT`, `DISCOVERY`, `MAGIC`, `CRITICAL`. Priorities: `NORMAL`, `IMPORTANT`, `CRITICAL`.

- Blank messages, invalid categories/priorities, and non-finite/non-positive effective durations are ignored.
- Default durations: 4 seconds NORMAL, 6 seconds IMPORTANT, 8 seconds CRITICAL. A positive override replaces the default.
- Higher-priority entries sort first; newer entries sort first within a priority.
- `visible_event_capacity` defaults to four (range 1–4).
- Matching aggregation keys and messages reuse an entry and extend its lifetime.
- The event feed is below the persistent quest row. It does not replace or expire the quest.
- Emits `event_published(category, priority, message)` for newly enqueued entries.

### Location discovery

```gdscript
publish_location_discovery(location_type: String, location_name: String,
    subtitle: String = "", duration_override: float = 8.0) -> void
```

Supported location types: `sand_desert`, `snow`, `city`, `forest`, `mountains`, `ruins_dungeon`. The type selects `assets/ui/world_status/locations/location_<type>.png`. The method rejects unknown/missing assets or blank names and enqueues an IMPORTANT-priority DISCOVERY notification. The area system decides whether a location is newly discovered; the HUD does not persist visited regions.

## 5. Assets

All approved icons and location illustrations remain in `assets/ui/world_status/`. The HUD uses separate PNG textures for sun/moon, weather, compass, quest scroll, notification categories, and location discovery illustrations. Location discovery artwork is selected by the `location_type` argument.

The former individual notification-panel textures are retained in the asset directory for possible future use, but this design intentionally uses a single shared runtime panel surface rather than a background texture per notification. The notification panel surface and quest-row tint are native `StyleBoxFlat` fills; text remains dynamic.

## 6. Validation

The automated test runner is `res://tests/ui/world_status_hud_test.gd`. It passed in GitHub Actions on the completed Phase 0 revision and covers:
- Main Badge and Notifications Panel hierarchy.
- Main Badge required content and absence of location indicator.
- Shared panel surface, quest-row placement, and temporary notification placement.
- Day count updates and invalid-value handling.
- Objective visibility and empty state.
- Weather icon visibility.
- Event capacity, priority, validation, aggregation, and lifetime refresh.
- Supported and unsupported location discovery.

The project owner completed in-engine visual review in Godot 4.7.2, including panel alignment/transparency, readable typography, weather layout, fixed compass rotation pivot, and type-specific discovery illustrations.

## 7. Ownership boundaries

The world clock owns day count and day/night state; weather simulation owns weather; player/camera systems supply orientation; quest systems own active objectives; gameplay systems publish transient notifications. The HUD is presentation-only. `show_preview_content` is enabled by default and displays cloudy weather, a sample quest, and three long-lived sample notifications (including a forest discovery using `location_forest.png`). Disable it when real world-clock, weather, quest, and notification publishers are integrated.
