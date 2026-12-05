# ALDERWISH — Developer Console Commands

**Status:** Current command contract  
**Engine:** Godot 4.7.2 Standard / GDScript  
**Implementation:** `scripts/tools/developer_console.gd`

This document is the canonical reference for commands accepted by the in-game Developer Console. Update it whenever command syntax, behavior, supported IDs, or availability changes.

## Opening the console

- The console is visible on startup while developer mode is enabled.
- Press the backtick/tilde key (`~`, `KEY_QUOTELEFT`) to hide or show it.
- Press Escape to close the console and return keyboard control to gameplay.
- Left-click anywhere outside the console to close it and return control to gameplay; the click itself is not swallowed by the console.
- The command input receives focus when the console opens.
- Press Enter to execute a command.
- Use Up/Down to navigate command history.
- While the command input is focused, text-entry keys are reserved for the console. Player movement and keyboard gameplay actions (skills, item use, inventory, and pause) are suppressed.
- The console does not pause the game.

## Command status

| Status | Meaning |
|---|---|
| **Implemented** | Executes through an existing gameplay or presentation API. |
| **Reserved** | Syntax is recognized, but the owning gameplay system/API does not exist yet. The command returns an unavailable-system message. |

## Implemented commands

### `help`

Prints the command names and the path to this reference.

```text
help
```

### `heal <amount>`

Restores health to the player through the player's `HealthComponent`.

```text
heal 25
heal 100
```

- `amount` must be a positive finite number.
- Healing is clamped by the health component's own rules.
- Returns an error if the player health component is unavailable or no health is restored.

### `heal <enemy_id> <amount>`

Restores health to a supported enemy through its `HealthComponent`.

```text
heal dummy_regular_enemy 25
heal dummy_boss_enemy 100
```

Supported enemy IDs:

| ID | Target |
|---|---|
| `dummy_regular_enemy` | Main-scene regular dummy enemy |
| `dummy_boss_enemy` | Main-scene boss dummy enemy |

The ID resolves to the corresponding pre-placed main-scene enemy. Arbitrary node paths and dynamically spawned-instance selection are not supported.

### `spawn <enemy_id>`

Instantiates an allowlisted dummy enemy 2.5 world units in front of the player.

```text
spawn dummy_regular_enemy
spawn dummy_boss_enemy
```

Supported enemy IDs are `dummy_regular_enemy` and `dummy_boss_enemy`.

The implementation uses an explicit scene allowlist. It does not accept arbitrary resource paths.

### `notification <type> <text>`

Publishes a World Status HUD notification. The text may contain spaces.

```text
notification notification The wind grows stronger
notification positive Quest completed
notification important A dangerous presence approaches
notification discovery Ancient ruins discovered
notification magic A portal opens nearby
notification critical You are badly wounded
```

Supported notification types:

- `notification`
- `positive`
- `important`
- `discovery`
- `magic`
- `critical`

### `day` and `night`

Changes the day/night presentation in the World Status HUD.

```text
day
night
```

These commands currently change HUD presentation only. They do not advance, persist, or simulate authoritative world time.

### `weather <type>`

Changes the weather presentation in the World Status HUD.

```text
weather cloudy
weather rain
weather snow
weather storm
```

Supported weather types: `cloudy`, `rain`, `snow`, `storm`.

This command currently changes HUD presentation only. It does not simulate or persist authoritative world weather.

### `spell add <spell_id>` and `spell add_all`

Discovers spells through the player's authoritative `PlayerSpellProgression` component. The command does not equip spells.

```text
spell add fireball
spell add chain_lightning
spell add_all
```

Supported initial spell IDs:

- `fireball`
- `fire_breath`
- `ice_pick`
- `radial_ice`
- `bolt`
- `chain_lightning`
- `poison_cloud`
- `venom_dart`

Unknown IDs are rejected. Discovering a spell that is already known returns a clear message. `spell add_all` discovers every spell currently registered in the catalogue.

## Reserved commands

These commands are part of the intended command vocabulary, but currently return an explicit unavailable-system response. Do not create temporary inventory, item, skill, or progression state inside the console to make them appear functional.

### `spawn <item_id>`

**Reserved.** Ground item spawning is unavailable until item definitions and world-item spawning APIs exist.

Intended usage:

```text
spawn health_potion
```

### `give <item_id>`

**Reserved.** Adding items to the player's inventory is unavailable until the inventory and item-definition systems expose an authoritative API.

Intended usage:

```text
give health_potion
```

### `level_up <amount>` and `level_down <amount>`

**Reserved.** Player progression is unavailable until its authoritative system exists.

Intended usage:

```text
level_up 1
level_down 1
```

### `skill <skill_id>`

**Reserved.** Skill unlocking/activation through developer commands is unavailable until the skill system exposes an authoritative API.

Intended usage:

```text
skill fireball
```

## Errors and input rules

- Unknown commands return an error and suggest `help`.
- Invalid or missing arguments return a usage message.
- IDs are matched against the supported identifiers listed above; they are not interpreted as file paths or arbitrary node names.
- Commands are development tools. Developer mode disables achievement eligibility through `GameSettings.achievements_allowed`.

## Adding or changing commands

1. Route the command to an existing public gameplay-system API; do not duplicate gameplay state in `DeveloperConsole`.
2. Validate argument count, numeric values, and identifiers before calling the owning system.
3. Return clear success or failure feedback.
4. Add or update automated coverage in `tests/tools/developer_console_test.gd`.
5. Update this reference and the architecture summary in `docs/architecture/DEVELOPER_CONSOLE_SPEC.md`.
