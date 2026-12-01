# World Status HUD — Designer Asset Installation

Copy the supplied PNGs into these exact repository paths, preserving filenames:

```text
assets/ui/world_status/
├── icons/
│   ├── icon_day_sun.png
│   ├── icon_night_moon.png
│   ├── icon_weather_cloudy.png
│   ├── icon_weather_rain.png
│   ├── icon_weather_snow.png
│   ├── icon_weather_storm.png
│   ├── icon_location.png
│   ├── icon_compass.png
│   ├── icon_quest_scroll.png
│   ├── icon_warning.png
│   ├── icon_discovery_star.png
│   └── icon_magic.png
├── panels/
│   ├── panel_current_objective.png
│   ├── panel_recent_events.png
│   ├── panel_event_notification.png
│   ├── panel_event_positive.png
│   ├── panel_event_important.png
│   ├── panel_event_discovery.png
│   ├── panel_event_magic.png
│   └── panel_event_critical.png
└── locations/
    ├── location_sand_desert.png
    ├── location_snow.png
    ├── location_city.png
    ├── location_forest.png
    ├── location_mountains.png
    └── location_ruins_dungeon.png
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

Supported IDs are `sand_desert`, `snow`, `city`, `forest`, `mountains`, and `ruins_dungeon`. The event appears in the same prioritized queue as other recent events, using the discovery panel treatment, the matching location illustration, the location name, and an optional subtitle. Its default display duration is eight seconds.

The area system remains responsible for detecting first entry/discovery and deciding when to publish. The HUD only presents the event; it does not track visited locations or decide whether a region is new.

## Other supplied icons

The location icon beside the compass remains a small generic indicator. Future biome/region variants can be passed to `WorldStatusHUD.set_location(region_name, texture)`.

The supplied currency, chest, combat swords, defense shield, healing, and quest-book icons are not used by this World Status HUD. Keep them for their relevant future HUD/menu components rather than copying unused assets into this folder.

After copying new PNGs, run the project once in Godot 4.7.2 to import the textures. The location illustrations are already present under `assets/ui/world_status/locations/` in the current PR branch.
