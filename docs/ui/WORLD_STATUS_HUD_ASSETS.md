# World Status HUD — Designer Asset Installation

All designer-supplied World Status HUD PNGs are committed under `assets/ui/world_status/`. Preserve these filenames and directory boundaries when replacing or adding artwork. Phase 0 asset integration and final in-engine visual review have been completed by the project owner.

```text
assets/ui/world_status/
├── icons/
│   ├── icon_chest.png
│   ├── icon_combat_swords.png
│   ├── icon_compass.png
│   ├── icon_currency.png
│   ├── icon_day_sun.png
│   ├── icon_defense_shield.png
│   ├── icon_discovery_star.png
│   ├── icon_healing.png
│   ├── icon_location.png
│   ├── icon_magic.png
│   ├── icon_night_moon.png
│   ├── icon_quest_book.png
│   ├── icon_quest_scroll.png
│   ├── icon_warning.png
│   ├── icon_weather_cloudy.png
│   ├── icon_weather_rain.png
│   ├── icon_weather_snow.png
│   └── icon_weather_storm.png
├── panels/
│   ├── panel_current_objective.png
│   ├── panel_event_critical.png
│   ├── panel_event_discovery.png
│   ├── panel_event_important.png
│   ├── panel_event_magic.png
│   ├── panel_event_notification.png
│   ├── panel_event_positive.png
│   └── panel_recent_events.png
└── locations/
    ├── location_city.png
    ├── location_forest.png
    ├── location_mountains.png
    ├── location_ruins_dungeon.png
    ├── location_sand_desert.png
    └── location_snow.png
```

## Location discovery illustrations

These six larger illustrations are used inside the existing **Recent Events** notification feed. They are not the small persistent location/compass indicator icons and do not create a separate screen popup.

The area/biome owner publishes a discovery using:

```gdscript
world_status_hud.publish_location_discovery(
	"forest",
	"The Whispering Woods",
	"Ancient paths awaken beneath the canopy"
)
```

Supported IDs and filenames:

| ID | Illustration |
|---|---|
| `sand_desert` | `locations/location_sand_desert.png` |
| `snow` | `locations/location_snow.png` |
| `city` | `locations/location_city.png` |
| `forest` | `locations/location_forest.png` |
| `mountains` | `locations/location_mountains.png` |
| `ruins_dungeon` | `locations/location_ruins_dungeon.png` |

The event appears in the same prioritized queue as other recent events, using the discovery panel, matching illustration, location name, and optional subtitle. Its default display duration is eight seconds. The event is an IMPORTANT-priority DISCOVERY. Re-publishing the same location ID and name while its event is still queued extends its lifetime instead of adding a duplicate.

The area system remains responsible for detecting first entry/discovery and deciding when to publish. The HUD only presents the event; it does not track visited locations or decide whether a region is new. The API argument is `location_type` (not a persistent location identifier); the supplied type selects the corresponding `location_<type>.png` artwork. See [World Status HUD Architecture & Integration Specification](../architecture/WORLD_STATUS_HUD_SPEC.md) for API contracts and ownership boundaries.

## Other supplied icons

Location names are not displayed in the Main Badge. Area discovery is presented through the matching location illustration in the shared temporary-notification feed. The `set_location()` API retains and signals the location name for integration, but does not render it in this HUD design.

The quest-scroll icon is used in the persistent quest row. The currency, chest, combat swords, defense shield, healing, and quest-book icons remain available for their relevant future HUD/menu components.

The six pointer PNGs are a separate asset group under `assets/ui/cursor/` and are documented in [Pointer & Interaction Foundation](../architecture/POINTER_INTERACTION_FOUNDATION.md).

## Import and visual review

Open the project in Godot 4.7.2 Standard and allow the editor to import the PNG textures. Then review:
- Day/night and weather icon clarity.
- Compass rotation against the active camera.
- Objective and Recent Events panel layout.
- Location illustration aspect ratio/cropping and subtitle legibility.
- Event queue ordering and fade timing.
- Main scene at 1920 × 1080 and a smaller window size.

The assets are integrated. The project owner has completed final Godot 4.7.2 visual verification, including the final aligned panel widths, reduced transparent surfaces, weather icon/label row, compass pivot, and type-specific location discovery artwork.
