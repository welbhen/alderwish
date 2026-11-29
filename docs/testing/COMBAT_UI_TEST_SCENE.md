# Combat UI Test Scene

**Purpose:** Temporary development fixtures for validating the regular enemy health bar and exercising the shared health component.

The main scene includes two placeholder actors:

- **Dummy regular enemy:** green capsule with 100 health and the approved regular enemy health bar attached to its head anchor.
- **Dummy boss enemy:** larger purple capsule with 500 health. It currently has no boss health-bar presentation because the boss bar's visual specification is separate and has not yet been supplied.

## Keyboard controls

| Key | Action |
|---|---|
| `1` | Deal 15 Physical damage to the regular dummy |
| `2` | Deal 50 Physical damage to the boss dummy |
| `3` | Heal the regular dummy by 10 and the boss dummy by 25 |

The regular enemy bar should remain hidden until the regular dummy takes damage. It should then remain visible until the dummy dies, unless the player disables `show_enemy_health_bars` in settings.

These actors and controls are temporary test fixtures. They are not production enemies, combat AI, or final art assets.
