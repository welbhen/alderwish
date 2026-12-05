# ALDERWISH — Developer Console Architecture

**Status:** Initial development implementation  
**Engine:** Godot 4.7.2 Standard / GDScript

## Purpose

The developer console is a development-only command surface for exercising gameplay and presentation systems. It is mounted in the main HUD layer, appears on startup while developer mode is enabled, and can be toggled with the backtick/tilde key (`~`).

The console must call public APIs owned by gameplay systems. It must not duplicate health, inventory, progression, spawning, or world simulation rules.

## Ownership

- `GameSettings` owns the persisted `developer_console_enabled` preference.
- `GameSettings.achievements_allowed` is false while developer mode is enabled. Achievement-awarding systems must check this property before awarding. No achievement system currently exists.
- `DeveloperConsole` owns the input surface, command parsing, command history, user feedback, and routing to supported public APIs.
- The player, enemy, inventory, skill, progression, and world systems remain authoritative for their own state.

## Presentation and input

- Top-left anchored panel, 438 px wide.
- Rounded corners and the World Status notifications surface color (`#233030`, 30% opacity).
- The custom game pointer renders above the console. Hovering the command input switches to the native I-beam cursor.
- Console history is retained in a fixed-height scroll viewport sized to show approximately two text lines; new output scrolls into view without growing the panel.
- Visible by default when developer mode is enabled.
- Backtick/tilde toggles visibility; the input receives focus when opened.
- Escape closes the console and releases command-input focus.
- A left-click outside the console closes it and releases command-input focus; the click is allowed to continue to the underlying gameplay/UI input path.
- Up/down navigate command history.
- While a `LineEdit` or `TextEdit` owns GUI focus, player movement and keyboard gameplay actions are suppressed. This prevents typed characters (including skill, item, inventory, and pause bindings) from triggering gameplay.
- The console does not pause the game.

## Command reference

The complete command contract, argument formats, examples, supported identifiers, and current availability are maintained in [Developer Console Commands](../development/DEVELOPER_CONSOLE_COMMANDS.md). Keep that reference synchronized whenever a command is added, changed, or removed.

## Implemented commands

| Command | Current behavior |
|---|---|
| `help` | Lists available command names |
| `heal <amount>` | Heals the player through HealthComponent |
| `heal <enemy_id> <amount>` | Heals a registered dummy enemy |
| `spawn <enemy_id>` | Spawns a registered dummy enemy in front of the player |
| `notification <type> <text>` | Publishes a World Status HUD event |
| `day` / `night` | Changes the World Status HUD celestial presentation |
| `weather <type>` | Changes the World Status HUD weather presentation |
| `spell add <spell_id>` | Discovers a catalogue spell through PlayerSpellProgression |
| `spell add_all` | Discovers all catalogue spells through PlayerSpellProgression |

Registered development enemy IDs: `dummy_regular_enemy`, `dummy_boss_enemy`.

Notification types: `notification`, `positive`, `important`, `discovery`, `magic`, `critical`.

Weather types: `cloudy`, `rain`, `snow`, `storm`.

## Reserved commands

The following requested commands are recognized but intentionally return a clear unavailable-system response until their authoritative gameplay systems exist:

- `spawn <item_id>`
- `give <item_id>`
- `level_up <amount>`
- `level_down <amount>`
- `skill <skill_id>`

Do not implement temporary parallel inventory, item, skill, or progression state inside the console. Add adapters when the corresponding production APIs are available.

## Spell progression command

The `spell` command routes to the player's `PlayerSpellProgression` component. It bypasses normal story-unlock requirements, does not create state in the console, does not bypass catalogue validation, and does not equip spells. See the canonical command reference for supported spell IDs.

## Scope and limitations

- `day`, `night`, and `weather` currently change HUD presentation only. They do not simulate or persist world time/weather.
- Enemy spawning currently uses an explicit allowlist of temporary dummy scenes.
- Enemy health commands use stable developer IDs mapped to scene paths; they do not accept arbitrary node paths.
- Developer mode suppresses future achievement awarding through a settings eligibility property. Existing achievements are not deleted or reset.
- The future Settings UI can call `GameSettings.set_developer_console_enabled()`; the current implementation exposes the setting through the service only.

## Validation

Automated integration coverage is in `tests/tools/developer_console_test.gd`; settings persistence and achievement eligibility are covered by `tests/core/game_settings_test.gd`. Both run in the Godot 4.7.2 GitHub Actions workflow.
