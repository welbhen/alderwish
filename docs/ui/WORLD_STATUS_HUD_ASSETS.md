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
└── panels/
    ├── panel_current_objective.png
    ├── panel_recent_events.png
    ├── panel_event_notification.png
    ├── panel_event_positive.png
    ├── panel_event_important.png
    ├── panel_event_discovery.png
    ├── panel_event_magic.png
    └── panel_event_critical.png
```

The location icon is a fallback. Future biome/region variants from Design can be passed to `WorldStatusHUD.set_location(region_name, texture)`; no scene or source changes are required to swap them.

The supplied currency, chest, combat swords, defense shield, healing, and quest-book icons are not used by this World Status HUD. Keep them for their relevant future HUD/menu components rather than copying unused assets into this folder.

After copying, run the project once in Godot 4.7.2 to import the PNG textures. No icon or panel binaries are committed by this implementation PR; the project owner adds them separately using these paths.
